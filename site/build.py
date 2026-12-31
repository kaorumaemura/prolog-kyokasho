#!/usr/bin/env python3
"""ホームページを作る: kyokasho/*.md と site/ から docs/ へ。  python3 site/build.py
docs/ は手で直さない。章のプログラムは docs/rei/ に書き出す。最後にリンク切れを調べる。"""
import html, json, re, shutil, subprocess, sys, tempfile
from pathlib import Path
R = Path(__file__).resolve().parent.parent; K = R / 'kyokasho'; OUT = R / 'docs'
sys.path.insert(0, str(R)); sys.dont_write_bytecode = True
from check import progs
E = lambda s: html.escape(s, quote=False)
NAME = 'やさしい Prolog'

PARTS = [('きほん', '書いて、聞いて、さがし方を知る', range(1, 10)), ('道具', '自分のプログラムを書けるようになる', range(10, 16)),
         ('応用', 'パズル・計画・文・診断', range(16, 22)), ('付録', '', range(22, 24))]
DESC = {1: '入れ方と、最初の質問', 2: '知っていることを書いて、聞く', 3: '「もし〜なら」で、答えをふやす', 4: 'データの形と、= の意味', 5: 'Prolog のさがし方。地図の色ぬり',
        6: '自分を呼んで、くり返す', 7: '並んだものを、頭と残りで考える', 8: 'つなぐ・分ける・ためる', 9: 'is と、両方向の #=',
        10: 'むだなさがし直しを止める', 11: '「〜でない」の本当の意味', 12: '全部の答えを、リストや合計に', 13: '事実を変える。画面とファイル', 14: '止まるかどうかを考える', 15: 'エラーの読み方と、答え合わせ',
        16: '沖縄の道を、深さ優先でさがす', 17: 'LED のボタン、水はかり、川わたり', 18: '覆面算、クイーン、推理', 19: '時間割と、いちばんよい買い物', 20: '命令の文と、計算の式', 21: '故障を診断して、理由を言う',
        22: '記号・述語・言葉', 23: '参考にしたものと、つぎに読むもの'}

# ---- 図
def fig_kazoku():
    P = dict(ume=(300, 34, '梅'), ichiro=(180, 114, '一郎'), natsu=(420, 114, '夏'), taro=(110, 194, '太郎'), yuki=(250, 194, '雪'), ken=(420, 194, '健'), hana=(110, 274, '花'))
    L = [('ume', 'ichiro'), ('ume', 'natsu'), ('ichiro', 'taro'), ('ichiro', 'yuki'), ('natsu', 'ken'), ('taro', 'hana')]
    s = ''.join(f'<path class="sen" d="M{P[a][0]} {P[a][1] + 20}V{P[a][1] + 40}H{P[b][0]}V{P[b][1] - 20}"/>' for a, b in L)
    s += ''.join(f'<rect class="hako" x="{x - 58}" y="{y - 20}" width="116" height="40" rx="6"/><text x="{x}" y="{y + 5}">{j} {k}</text>' for k, (x, y, j) in P.items())
    return '0 0 540 306', s, '梅の子が一郎と夏。一郎の子が太郎と雪。夏の子が健。太郎の子が花', '線は、上が親、下が子ども'
def fig_kou():
    s = '<path class="sen" d="M270 54V76H130V96M270 76H410V96M130 136V158H75V178M130 158H185V178M410 136V158H355V178M410 158H465V178"/>'
    for x, y, w, t, c in [(270, 34, 100, 'sen', 'hako fuda'), (130, 116, 90, 'ten', 'hako fuda'), (410, 116, 90, 'ten', 'hako fuda'), (75, 198, 60, '3', 'hako'), (185, 198, 60, '0', 'hako'), (355, 198, 60, '3', 'hako'), (465, 198, 60, '8', 'hako')]:
        s += f'<rect class="{c}" x="{x - w / 2}" y="{y - 20}" width="{w}" height="40" rx="6"/><text class="{"f" if "fuda" in c else ""}" x="{x}" y="{y + 5}">{t}</text>'
    return '0 0 540 226', s, '札 sen の箱に、札 ten の箱が 2 つ入っている図', 'sen(ten(3, 0), ten(3, 8)) の形。色の付いたところが札'
def fig_list():
    s = ''
    for i, t in enumerate(['waltz', 'tango', 'rumba']):
        x = 20 + i * 140; s += f'<rect class="hako{" fuda" if i == 0 else ""}" x="{x}" y="50" width="110" height="44" rx="6"/><text class="{"f" if i == 0 else ""}" x="{x + 55}" y="77">{t}</text>'
        s += f'<path class="sen" d="M{x + 110} 72h30"/>'
    s += '<text x="455" y="77">[ ]</text><path class="sen" d="M20 112v8h110v-8M160 112v8h315v-8"/><text x="75" y="146">頭 H</text><text x="318" y="146">残り T（これもリスト）</text>'
    return '0 24 500 132', s, 'リストの、頭が waltz、残りが tango と rumba のリスト', '[waltz, tango, rumba] を [H|T] に分けたところ'

CITY = dict(naha=(150, 430, '那覇', 0), urasoe=(128, 372, '浦添', 0), ginowan=(142, 314, '宜野湾', 0), chatan=(130, 254, '北谷', 0), yomitan=(108, 190, '読谷', 0), onna=(200, 126, '恩納', 0), nago=(276, 44, '名護', 1),
            yonabaru=(262, 400, '与那原', 1), nakagusuku=(276, 332, '中城', 1), okinawashi=(258, 268, '沖縄市', 1), uruma=(322, 216, 'うるま', 1), kin=(330, 134, '金武', 1))
def chizu(k=''):
    edges = re.findall(r'^michi\((\w+), (\w+)\)\.', (K / '16-michi.md').read_text(), re.M); assert len(edges) == 14
    s = ''.join(f'<path class="michi" data-e="{a}-{b}" d="M{CITY[a][0]} {CITY[a][1]}L{CITY[b][0]} {CITY[b][1]}"/>' for a, b in edges)
    for n, (x, y, j, right) in CITY.items():
        d, an = (16, 'start') if right else (-16, 'end')
        u = -14 if n == 'onna' else 0      # 線に重ならないように上げる
        s += f'<g class="machi" data-m="{n}"><circle cx="{x}" cy="{y}" r="8"/><text x="{x + d}" y="{y - 1 + u}" text-anchor="{an}">{j}</text><text class="ro" x="{x + d}" y="{y + 15 + u}" text-anchor="{an}">{n}</text></g>'
    return '10 14 430 440', s, '那覇から名護までの道の図。西の道と東の道が、北谷と沖縄市、金武と恩納でつながっている', '形をかんたんにした図です'
FIG = dict(kazoku=fig_kazoku, kou=fig_kou, list=fig_list, michi=chizu)
def svg(f, cap=True):
    vb, s, alt, c = f(); w = vb.split()[2]
    return f'<figure class="zu"><svg viewBox="{vb}" style="max-width:{w}px" role="img" aria-label="{alt}">{s}</svg>' + (f'<figcaption>{E(c)}</figcaption>' if cap else '') + '</figure>'

def step():
    """5 章: さがし方を 1 歩ずつ見る。動く部分は app.js。JavaScript がなければ、全部調べ終わった木が見える"""
    x = [60, 150, 240, 340, 430, 520]; z = ['kuro', 'shiro', 'cha'] * 2; s = ''
    for i, (px, n) in enumerate([(150, 'shiro'), (430, 'kuro')]):
        s += f'<g data-n="s{i}"><path d="M290 42L{px} 92"/><rect x="{px - 38}" y="92" width="76" height="34" rx="6"/><text x="{px}" y="114">{n}</text></g>'
    for i in range(6):
        ok = z[i] != ('shiro' if i < 3 else 'kuro'); p = 150 if i < 3 else 430
        s += f'<g data-n="z{i}" class="{"ok" if ok else "ng"}"><path d="M{p} 126L{x[i]} 176"/><rect x="{x[i] - 36}" y="176" width="72" height="34" rx="6"/><text x="{x[i]}" y="198">{z[i]}</text><text class="mark" x="{x[i]}" y="236">{"○" if ok else "×"}</text></g>'
    return f'''<div class="step"><svg viewBox="16 6 548 240" role="img" aria-label="シャツとズボンの組み合わせを、左から順に調べる木の図"><rect class="ne" x="225" y="10" width="130" height="32" rx="6"/><text x="290" y="31">fuku(S, Z)</text>{s}</svg>
<div class="ctl" hidden><button type="button" class="btn main" data-k="go">1 歩進む</button><button type="button" class="btn" data-k="re">はじめから</button><span class="vars"></span></div><p class="say" aria-live="polite">上の段がシャツ、下の段がズボン。○ が答え、× が失敗です。左から順に調べます。</p></div>'''

# ---- Markdown
def inline(s):
    C = []
    def keep(m): C.append('<code>' + E(m[1].replace('\\|', '|')) + '</code>'); return f'\0{len(C) - 1}\0'
    t = E(re.sub(r'`([^`]+)`', keep, s))
    t = re.sub(r'\[([^\]\[]+)\]\(((?:[^()]|\([^()]*\))+)\)', lambda m: f'<a href="{re.sub(r"[.]md$", ".html", m[2])}">{m[1]}</a>', t)
    t = re.sub(r'\*\*(.+?)\*\*', r'<strong>\1</strong>', t).replace('\\*', '*')
    return re.sub('\0(\\d+)\0', lambda m: C[int(m[1])], t)
def gamen(s):
    return '\n'.join(re.sub(r'^(\?- )(.*)$', lambda m: f'<i>{m[1]}</i><b>{E(m[2])}</b>', l) if l.startswith('?- ') else (E(l[:-1]) + '<b>;</b>' if l.endswith(' ;') else E(l)) for l in s.split('\n'))
def md(text):
    L = text.split('\n'); o = []; i = 0; START = r'```|\||#|- |\d+\. |:::|!'
    while i < len(L):
        l = L[i]; j = i + 1
        if l.startswith('```'):
            while not L[j].startswith('```'): j += 1
            s = '\n'.join(L[i + 1:j]); g = l == '```' or l == '```text' and re.match(r'\?- ', s)
            o.append(f'<pre class="gamen" tabindex="0">{gamen(s)}</pre>' if g else f'<pre class="{l[3:]}" tabindex="0"><code>{re.sub(r"(%.*)", r"<span class=memo>\1</span>", E(s)) if l == "```prolog" else E(s)}</code></pre>'); j += 1
        elif l.startswith('|'):
            while j < len(L) and L[j].startswith('|'): j += 1
            rows = [[c.strip() for c in re.split(r'(?<!\\)\|', x.strip())[1:-1]] for x in L[i:j]]
            assert len({len(r) for r in rows}) == 1, rows
            o.append('<div class="scroll"><table><thead><tr>' + ''.join(f'<th scope="col">{inline(c)}</th>' for c in rows[0]) + '</tr></thead><tbody>' + ''.join('<tr>' + ''.join(f'<td>{inline(c)}</td>' for c in r) + '</tr>' for r in rows[2:]) + '</tbody></table></div>')
        elif m := re.match(r'(#{1,3}) (.*)', l): o.append(f'<h{len(m[1])}>{inline(m[2])}</h{len(m[1])}>')
        elif re.match(r'- |\d+\. ', l):
            t = 'ul' if l[0] == '-' else 'ol'
            while j < len(L) and re.match(r'- ' if t == 'ul' else r'\d+\. ', L[j]): j += 1
            o.append(f'<{t}>' + ''.join('<li>' + inline(x.split(' ', 1)[1]) + '</li>' for x in L[i:j]) + f'</{t}>')
        elif l == ':::':
            j = L.index(':::', i + 1); o.append('<details class="kotae"><summary>答えを見る</summary>' + md('\n'.join(L[i + 1:j])) + '</details>'); j += 1
        elif l == '!step': o.append(step())
        elif l.startswith('!fig '): o.append(svg(FIG[l[5:]]))
        elif l.strip():
            while j < len(L) and L[j].strip() and not re.match(START, L[j]): j += 1
            o.append('<p>' + inline(''.join(L[i:j])) + '</p>')
        i = j
    return '\n'.join(o)

def page(name, title, desc, body):
    (OUT / name).write_text(f'''<!DOCTYPE html>
<html lang="ja"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{E(title)}</title><meta name="description" content="{E(desc)}"><link rel="icon" href="icon.svg" type="image/svg+xml"><link rel="stylesheet" href="style.css"></head>
<body><a class="skip" href="#main">本文へ</a>
{body}
<footer><div class="in"><p>作った人: kaorumaemura。AI の Claude Code といっしょに作りました。例は SWI-Prolog 9.2.9 で動かして確かめています。<a href="23-shiryou.html">参考にした資料</a></p></div></footer>
<script src="app.js"></script></body></html>
''')

def main():
    F = sorted(K.glob('*.md')); T = {}
    for f in F: T[int(f.name[:2])] = (f.stem, f.read_text().split('\n', 1)[0][2:])
    assert sorted(T) == sorted(DESC)
    (OUT / 'rei').mkdir(parents=True, exist_ok=True)
    for f in ('style.css', 'app.js', 'icon.svg'): shutil.copy(R / 'site' / f, OUT / f)
    num = lambda n: str(n) if n < 22 else '付'
    def toc(cur=0):
        return ''.join(f'<p>{p}</p><ol>' + ''.join(f'<li><a href="{T[n][0]}.html"{" aria-current=page" if n == cur else ""}><span>{num(n)}</span>{E(T[n][1])}</a></li>' for n in r) + '</ol>' for p, _, r in PARTS)
    for f in F:
        n = int(f.name[:2]); text = f.read_text(); title = T[n][1]; save = ''
        for nm, p in progs(text)[1]:
            (OUT / 'rei' / f'{f.stem}.pl').write_text(f'% {NAME} {n} 章 {title}\n% 使い方: swipl {f.stem}.pl\n\n' + p)
            save = f'<p class="save"><a class="btn" href="rei/{f.stem}.pl" download>この章のプログラムを保存する</a></p>'
        pn = ''.join(f'<a class="{c}" href="{T[m][0]}.html"><small>{w}</small>{E(T[m][1])}</a>' if m in T else '<span></span>' for m, w, c in [(n - 1, '前の章', 'mae'), (n + 1, 'つぎの章', 'tsugi')])
        part = next(p for p, _, r in PARTS if n in r)
        body = md(text).replace('<h1>', f'<p class="bu">{part}{f"　{n} 章" if n < 22 else ""}</p><h1>', 1)
        page(f'{f.stem}.html', f'{title} — {NAME}', DESC[n], f'''<header class="top"><div class="in"><a class="na" href="index.html">{NAME}</a><details class="mokuji"><summary>目次</summary><nav aria-label="目次（せまい画面）">{toc(n)}</nav></details></div></header>
<div class="hon"><nav class="yoko" aria-label="目次">{toc(n)}</nav><main id="main">{body}{save}<div class="pn">{pn}</div></main></div>''')
    # 入り口: 本物の swipl に、道を全部聞いて記録する
    with tempfile.TemporaryDirectory() as d:
        Path(d, 'm.pl').write_text(progs((K / '16-michi.md').read_text())[1][0][1])
        r = subprocess.run(['swipl', '-q', '-g', 'forall(kita(naha,nago,P),(print(P),nl))', '-t', 'halt', 'm.pl'], capture_output=True, text=True, cwd=d, timeout=30)
    ways = [l[1:-1].split(',') for l in r.stdout.split()]; assert len(ways) == 5 and not r.stderr, r
    cards = ''.join(f'<section class="bu{i}"><h2>{p}</h2>{f"<p>{d}</p>" if d else ""}<ol>' + ''.join(f'<li><a href="{T[n][0]}.html"><span>{num(n)}</span><b>{E(T[n][1])}</b><small>{DESC[n]}</small></a></li>' for n in r) + '</ol></section>' for i, (p, d, r) in enumerate(PARTS))
    page('index.html', f'{NAME} — はじめての人の教科書', 'はじめての人のための、やさしい日本語の Prolog の教科書。21 章と、練習問題と答え。', f'''<header class="hero"><div class="in"><div class="kotoba"><h1>{NAME}</h1>
<p>「やり方」ではなく「知っていること」を書くと、コンピューターが答えをさがします。そんな言葉、Prolog の教科書です。</p>
<div class="go"><a class="btn main" href="{T[1][0]}.html">1 章から読む</a><a class="btn" href="{T[22][0]}.html">早見表</a></div>
<div class="kiku"><p>那覇から名護まで、どう行ける？</p><pre class="gamen" id="kiku" aria-live="polite">{gamen("?- kita(naha, nago, P).")}
P = [{", ".join(ways[0])}]</pre><button type="button" class="btn" id="semi" hidden><b>;</b> ほかの道は？</button></div></div>
<div class="e">{svg(chizu, False)}</div></div></header>
<script type="application/json" id="ways">{json.dumps(ways)}</script>
<main id="main" class="in"><div class="bu-all">{cards}</div>
<section class="yomi"><h2>読み方</h2><p>1 章から順に読めるように作りました。1 つの章は、読むだけなら短い時間で終わります。例は、自分で打って、少し変えてためしてください。どの章にも練習問題と答えがあります。</p><p>必要なものは、無料の SWI-Prolog だけです。入れ方は <a href="{T[1][0]}.html">1 章</a>にあります。</p></section></main>''')
    n = 0
    for f in OUT.glob('*.html'):      # リンク切れを調べる
        t = f.read_text(); assert '\0' not in t and '**' not in re.sub(r'<(pre|code).*?</\1>', '', t, flags=re.S), f.name
        for u in re.findall(r'(?:href|src)="([^"]+)"', t):
            if u.startswith('http'): continue
            a, _, k = u.partition('#'); g = OUT / (a or f.name); n += 1
            assert g.exists() and (not k or f'id="{k}"' in g.read_text()), (f.name, u)
    print(f'OK: {len(list(OUT.glob("*.html")))} ページ、中のリンク {n} 個')
if __name__ == '__main__': main()
