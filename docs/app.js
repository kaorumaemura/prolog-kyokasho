// 入り口: ; を押すたびに、つぎの道を見せる
const ways = document.getElementById('ways');
if (ways) {
  const W = JSON.parse(ways.textContent), btn = document.getElementById('semi'), out = document.getElementById('kiku'), head = out.innerHTML.split('\n')[0];
  let i = 0;
  const draw = () => {
    const w = W[i] || [];
    document.querySelectorAll('.michi').forEach(e => e.classList.toggle('on', w.some((m, k) => m + '-' + w[k + 1] === e.dataset.e)));
    document.querySelectorAll('.machi').forEach(e => e.classList.toggle('on', w.includes(e.dataset.m)));
    out.innerHTML = head + '\n' + (w.length ? 'P = [' + w.join(', ') + ']' : 'false.   もう、ほかにはない');
    btn.innerHTML = w.length ? '<b>;</b> ほかの道は？' : 'もう一度';
  };
  btn.hidden = false; draw();
  btn.onclick = () => { i = (i + 1) % (W.length + 1); draw(); };
}
// 5 章: さがし方を 1 歩ずつ
document.querySelectorAll('.step').forEach(box => {
  const S = ['shiro', 'kuro'], Z = ['kuro', 'shiro', 'cha'], say = box.querySelector('.say'), vars = box.querySelector('.vars'), go = box.querySelector('[data-k=go]');
  const T = [{ t: 'fuku(S, Z) と聞かれました。S も Z も、まだ空です。', v: [] }];
  S.forEach((s, a) => {
    T.push({ n: 's' + a, v: [s], t: a ? 'zubon はもうないので、もっと前の分かれ道、shatsu にもどります。S = kuro にします。' : 'まず左の shatsu(S)。いちばん上の事実から、S = shiro にします。' });
    Z.forEach((z, b) => {
      const n = 'z' + (a * 3 + b);
      T.push({ n, v: [s, z], t: (b ? 'いちばん近い分かれ道の zubon にもどって、つぎの事実。' : 'つぎは zubon(Z)。上から順に、') + 'Z = ' + z + ' にします。' });
      T.push({ n, v: [s, z], end: 1, t: s === z ? `S \\= Z を調べます。${s} と ${z} は同じ。失敗です。` : `S \\= Z を調べます。${s} と ${z} はちがう。答えが 1 つ出ました。; を押されたら、つづけます。` });
    });
  });
  T.push({ v: [], t: 'shatsu も、もうありません。これで全部です。' });
  let i = 0;
  const draw = () => {
    box.querySelectorAll('g').forEach(g => g.classList.remove('mita', 'ima', 'owari'));
    T.slice(0, i + 1).forEach(x => { if (!x.n) return; const g = box.querySelector(`[data-n=${x.n}]`); g.classList.add('mita'); if (x.end) g.classList.add('owari'); });
    const x = T[i]; if (x.n) box.querySelector(`[data-n=${x.n}]`).classList.add('ima');
    say.textContent = x.t; vars.textContent = `S = ${x.v[0] || '_'}   Z = ${x.v[1] || '_'}`; go.disabled = i === T.length - 1;
  };
  box.classList.add('ugoku'); box.querySelector('.ctl').hidden = false; draw();
  go.onclick = () => { i++; draw(); };
  box.querySelector('[data-k=re]').onclick = () => { i = 0; draw(); };
});
