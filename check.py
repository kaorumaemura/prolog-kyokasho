#!/usr/bin/env python3
"""教科書（kyokasho/*.md）の例を本物の swipl で動かし、書いてある画面と同じか確かめる。
  python3 check.py [章...]        くらべる
  python3 check.py fill [章...]   今の画面で書きなおす（あとで必ず目で確かめる）
```prolog の箱 = プログラム（同じ章の前の箱とつなげて読みこむ）。`% ファイル: 名前` で始まる箱からは、新しいファイル。
「?- 」のある箱 = 画面（箱ごとに新しく起動）。行の終わりの「 ;」= ; を押す。答えが残っているときは Enter で終わる。"""
import fcntl, os, pty, re, select, struct, sys, tempfile, termios, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
R = Path(__file__).resolve().parent; K = R / 'kyokasho'
BOX = re.compile(r'^```(\w*)\n(.*?)^```$', re.S | re.M)

def screen(text, prog, name='rei.pl'):
    qs = []; L = text.split('\n'); i = 0
    while i < len(L):
        if re.match(r'(\[trace\] )?\?- ', L[i]):
            q = [L[i].split('?- ', 1)[1]]
            while not re.search(r'\.\s*$', q[-1]): i += 1; q.append(L[i].strip())
            qs.append([q, 0])
        elif re.search(r'(^| );$', L[i]) and qs: qs[-1][1] += 1
        i += 1
    with tempfile.TemporaryDirectory() as d:
        a = ['swipl', '-q', '-f', 'none', '--no-pce']
        if prog: Path(d, name).write_text(prog); a.append(name)
        pid, fd = pty.fork()
        if pid == 0:
            fcntl.ioctl(0, termios.TIOCSWINSZ, struct.pack('HHHH', 50, 400, 0, 0))
            os.chdir(d); os.environ.update(TERM='dumb', LC_ALL='C.UTF-8'); os.execvp('swipl', a)
        out = b''; shown = ''
        def wait(sec=30):
            nonlocal out
            n = len(out); end = time.time() + sec
            while time.time() < end:
                if select.select([fd], [], [], .25)[0]:
                    try: b = os.read(fd, 65536)
                    except OSError: return 'eof'
                    if not b: return 'eof'
                    out += b
                elif len(out) > n:
                    if out.endswith(b'?- '): return 'prompt'
                    if out.endswith(b' '): return 'more'
            return 'timeout'
        st = wait()
        for q, k in qs:
            os.write(fd, (' '.join(q) + '\n').encode()); st = wait()
            while st == 'more':
                os.write(fd, b';' if k > 0 else b'\n'); k -= 1; st = wait()
            if st != 'prompt': break
        try: os.kill(pid, 9)
        except OSError: pass
        os.close(fd); os.waitpid(pid, 0)
    s = out.decode('utf8', 'replace').replace('\r', '').replace('\x07', '')
    s = re.sub(r'(\[(trace|debug)\]  ?)?\d+ \?- $', '', s)
    s = re.sub(r'^((?:\[\w+\] )?) ?\d+ \?- ', r'\1?- ', s, flags=re.M)      # 質問の番号を取る
    s = re.sub(r'^(ERROR: +(In:|\[\d+\]).*|ERROR: *|ERROR: (?:Note: some|Re-run your).*|\^  Exception: .*)\n', '', s, flags=re.M)   # エラーのうしろの細かい行を省く
    s = re.sub(r'\n\n+', '\n', '\n'.join(l.rstrip() for l in s.split('\n'))).strip('\n').replace(d + '/', '')
    return s if st == 'prompt' else s + f'\n[{st}]'

norm = lambda s: re.sub(r'_[G]?\d+', '_', '\n'.join(l.rstrip() for l in s.strip().split('\n')))

def progs(md):
    """画面の箱と、そこまでのプログラムの組。最後に、章のプログラム全部"""
    p = ''; jobs = []; files = []
    for m in BOX.finditer(md):
        if m[1] == 'prolog':
            f = re.match(r'% ファイル: (\S+)', m[2])
            if f or not files: files.append([f[1] if f else '', '']); p = ''
            p += ('\n' if p else '') + m[2]; files[-1][1] = p
        elif not m[1] and re.search(r'^\?- ', m[2], re.M): jobs.append((m, p, files[-1][0] if files else ''))
    return jobs, files

def main():
    a = sys.argv[1:]; fill = a[:1] == ['fill']; a = a[fill:]; bad = n = 0
    F = [f for f in sorted(K.glob('*.md')) if not a or any(f.name.startswith(x) for x in a)]
    J = {f: progs(f.read_text())[0] for f in F}
    with ThreadPoolExecutor(min(10, os.cpu_count() or 4)) as ex:      # 章をまたいで、同時に動かす
        W = {f: [ex.submit(screen, m[2], p, nm or 'rei.pl') for m, p, nm in J[f]] for f in F}
        W = {f: [x.result() for x in v] for f, v in W.items()}
    for f in F:
        md = f.read_text(); n += len(J[f]); new = md
        for (m, *_), r in reversed(list(zip(J[f], W[f]))):
            if norm(r) != norm(m[2]):
                bad += 1
                if not fill: print(f'--- {f.name}: 書いてある画面\n{m[2]}--- 本当の画面\n{r}')
            if fill: new = new[:m.start(2)] + r + '\n' + new[m.end(2):]
            if re.search(r'Warning|\[timeout\]|\[eof\]', r): print(f'! {f.name}:', r[:400])
        if fill: f.write_text(new)
    print(f'画面 {n} 個、' + (f'書きなおし {bad}' if fill else f'ちがい {bad}')); sys.exit(bool(bad and not fill))
if __name__ == '__main__': main()
