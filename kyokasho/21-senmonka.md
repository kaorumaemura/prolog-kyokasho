# 小さな専門家

最後の章では、知識をもとに故障の原因を考え、**理由も説明する**プログラムを作ります。専門家のかわりをするので、**エキスパートシステム**といいます。

## 知識をデータで書く
LED が光らないときの、調べ方です。規則を、Prolog の規則ではなく、`kisoku(番号, 答え, 条件のリスト)` という**データ**で書きます。

```prolog
kisoku(1, denchi_gire,   [hikaranai, tester(denchi, hikui)]).
kisoku(2, led_gyaku,     [hikaranai, denki_wa_kiteiru, muki(ashi_nagai, minus)]).
kisoku(3, handa_furyou,  [hikaranai, denki_wa_kiteiru, ugokasu(tsuku)]).
kisoku(4, denki_wa_kiteiru, [tester(denchi, futsuu), switch(on)]).

naosu(denchi_gire,  "電池をかえる").
naosu(led_gyaku,    "LED の向きを逆にする").
naosu(handa_furyou, "ハンダを付けなおす").
```

3 番は「光らない、電気は来ている、動かすと光ることがある」なら、「ハンダの不良」と読みます。

見たことは、事実で書きます。

```prolog
mita(hikaranai).
mita(tester(denchi, futsuu)).
mita(switch(on)).
mita(ugokasu(tsuku)).
```

## 考える部分
答えから条件へ、さかのぼって調べます。Prolog の動きと同じ考え方を、自分で書きます。

```prolog
% wakaru(+こと, -理由)
wakaru(K, mita(K)) :- mita(K).
wakaru(K, kara(K, N, Rs)) :- kisoku(N, K, Js), wakaru_zenbu(Js, Rs).

wakaru_zenbu([], []).
wakaru_zenbu([J|Js], [R|Rs]) :- wakaru(J, R), wakaru_zenbu(Js, Rs).
```

「見たなら、分かる。規則があって、条件が全部分かるなら、分かる。」これだけです。2 つ目の引数に、どうして分かったかを組み立てています。

## 理由を説明する
組み立てた理由を、字下げしながら書き出します。

```prolog
setsumei(R) :- setsumei(R, 0).

setsumei(mita(K), D) :- format("~*c~w: 見た~n", [D, 0' , K]).
setsumei(kara(K, N, Rs), D) :-
    format("~*c~w: 規則 ~w から~n", [D, 0' , K, N]),
    E is D + 4,
    forall(member(R, Rs), setsumei(R, E)).

shindan :-
    (   naosu(G, Houhou), wakaru(G, R)
    ->  format("~w~n理由~n", [Houhou]), setsumei(R)
    ;   format("分かりません~n")
    ).
```

`~*c` は、「文字を、その数だけ書く」です。`0' ` は、空白の文字を表します。

```
?- shindan.
ハンダを付けなおす
理由
handa_furyou: 規則 3 から
    hikaranai: 見た
    denki_wa_kiteiru: 規則 4 から
        tester(denchi,futsuu): 見た
        switch(on): 見た
    ugokasu(tsuku): 見た
true.
```

答えだけでなく、どの規則を使ったかも出ました。人が確かめられることは、こういうプログラムで、とても大切です。

## 知識だけを足す
部品を足すときは、`kisoku` を 1 行足すだけです。`wakaru` と `setsumei` は直しません。知識と、考える部分を分けたからです。知識をかえれば、パソコンでも、自転車でも、同じプログラムで診断できます。

## Prolog で Prolog を動かす
`wakaru` は、じつは、小さい Prolog です。`clause/2` を使うと、本物の Prolog の規則を取り出して、自分で動かせます。

```prolog
:- dynamic oya/2, sofubo/2.

oya(ume, ichiro).
oya(ichiro, taro).
sofubo(X, Z) :- oya(X, Y), oya(Y, Z).

ugokasu(true) :- !.
ugokasu((A, B)) :- !, ugokasu(A), ugokasu(B).
ugokasu(G) :- clause(G, Karada), ugokasu(Karada).
```

```
?- clause(sofubo(A, B), K).
K = (oya(A, _A), oya(_A, B)).
?- ugokasu(sofubo(ume, X)).
X = taro.
```

3 行の `ugokasu` が、事実と規則、`,`、後もどりを、ちゃんと動かしました。このようなものを**メタインタープリター**といいます。ここに 1 行足せば、通った道を書き出したり、深さを数えたり、自分だけの Prolog に変えられます。

プログラムもデータも、同じ「項」だから、できることです。

## 練習
1. `mita` を書きかえて、「電池がひくい」とき、どう答えるか見てください
2. `ugokasu` をもとに、使った規則の数を数える `kazoeru(G, N)` を書いてください

:::
1 は、`mita(tester(denchi, futsuu)).` を `mita(tester(denchi, hikui)).` に変えて、`make.` と打ちます。「電池をかえる」になります。

```prolog
kazoeru(true, 0) :- !.
kazoeru((A, B), N) :- !, kazoeru(A, X), kazoeru(B, Y), N is X + Y.
kazoeru(G, N) :- clause(G, K), kazoeru(K, M), N is M + 1.
```

```
?- kazoeru(sofubo(ume, taro), N).
N = 3.
```

`sofubo` を 1 回、`oya` を 2 回で、3 です。
:::

## ここまで来たら
これで、Prolog の大事なところは、ひととおり学びました。身の回りの「決まり」を 1 つ選んで、書いてみてください。料理の材料、部品の組み合わせ、旅行の道順。決まりを言葉で言えるなら、もう半分できています。

つぎに読むものは、[資料の章](23-shiryou.md)にあります。
