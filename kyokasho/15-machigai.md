# まちがいを見つける

プログラムは、書く時間より、直す時間の方が長いものです。直し方にも、こつがあります。

## まちがいは 3 種類
| 起きること | 意味 | まず見るところ |
|---|---|---|
| `ERROR` が出る | 「これはできない」 | 述語の名前と個数、決まっていない変数 |
| `false` になる | 合う答えがない | 質問を短く切ってためす |
| 終わらない | 同じところを回っている | 再帰の「終わり」と「小さくなるもの」 |

エラーは、いちばん親切なまちがいです。落ちついて、はじめの 1 行を読みます。

## エラーを読む
わざとまちがえてみます。

```prolog
nedan(ramen, 900).
nedan(soba, 700).

goukei(A, B, G) :- nedan(A, X), nedan(B, Y), G is X + Y.
```

```
?- goukei(ramen, soba).
ERROR: Unknown procedure: goukei/2
ERROR:     However, there are definitions for:
ERROR:         goukei/3
false.
?- gokei(ramen, soba, G).
Correct to: "goukei(ramen,soba,G)"? yes
G = 1600.
?- X is Y * 2.
ERROR: Arguments are not sufficiently instantiated
?- length(L, ramen).
ERROR: Type error: `integer' expected, found `ramen' (an atom)
```

| 言葉 | 意味 | よくある原因 |
|---|---|---|
| `Unknown procedure` | そんな述語はない | 引数の個数、つづり |
| `However, there are definitions for` | 似たものなら、ある | つづりか個数が、少しちがう |
| `Correct to: … ?` | 「これのこと？」と聞いている | つづりのまちがい。`y` で直して動く |
| `not sufficiently instantiated` | 中身が決まっていない | 変数の名前ちがい、順番が逆 |
| `Type error` | 種類がちがう | 数のところに、名前が来た |

## 注意も読む
```text
zeikomi(H, Z) :- nedan(H, N), Z is N * Zei // 100.
```

これをファイルに書いて読みこむと、注意が出ます。

```text
Warning: rei.pl:6:
Warning:    Singleton variables: [Zei]
```

「6 行目の `Zei` は、**1 回しか出てこない**」という意味です。1 回しか使わない変数は、たいてい打ちまちがいか、決め忘れです。本当にいらないなら `_` にします。

もう 1 つ、よく出る注意が `Clauses of …/2 are not together` です。同じ名前の規則が、はなれた場所に書いてあります。まとめて書きます。

## `false` のときは、切ってためす
長い質問が `false` なら、`,` のところで、前から順に短くします。

```prolog
suki(taro, ramen).
suki(hanako, soba).

isshoni(X, Y, H) :- suki(X, H), suki(Y, H), nedan(H, N), N < 800.
```

```
?- isshoni(taro, hanako, H).
false.
?- suki(taro, H).
H = ramen.
?- suki(taro, H), suki(hanako, H).
false.
```

1 つずつ足していって、はじめて `false` になったところが原因です。ここでは「2 人とも好きなもの」がないからで、値段のせいではありません。

## とちゅうを書き出す
```prolog
yasui(H) :-
    nedan(H, N),
    format("調べる: ~w ~w 円~n", [H, N]),
    N < 800.
```

```
?- yasui(H).
調べる: ramen 900 円
調べる: soba 700 円
H = soba.
```

`ramen` で失敗してもどり、`soba` に進んだのが見えます。直したら、書き出す行は消します。

## 1 歩ずつ見る
「800 円以上なら 1 割引き」のつもりです。うまく動きません。

```prolog
harau(H, G) :- nedan(H, N), N < 800, G is N * 9 // 10.
```

```
?- harau(ramen, G).
false.
?- trace, harau(ramen, G).
   Call: (13) harau(ramen, _4998) ? creep
   Call: (14) nedan(ramen, _6220) ? creep
   Exit: (14) nedan(ramen, 900) ? creep
   Call: (14) 900<800 ? creep
   Fail: (14) 900<800 ? creep
   Fail: (13) harau(ramen, _4998) ? creep
false.
```

はじめて `Fail` が出たところを見ます。`900<800` です。「800 円以上」なのに、くらべる向きが逆でした。`N >= 800` に直します。

長いプログラムでは、`spy(nedan/2).` と打つと、`nedan` に来たときだけ止まります。

## 答え合わせを書いておく
正しい答えを書いておき、いつでも全部ためせるようにします。

```prolog
tesuto(goukei(ramen, soba, 1600)).
tesuto(nedan(soba, 700)).
tesuto(\+ nedan(sushi, _)).
tesuto(goukei(soba, soba, 1500)).

shiken :-
    forall(tesuto(G),
           (   catch(G, _, fail)
           ->  format("OK  ~w~n", [G])
           ;   format("NG  ~w~n", [G])
           )).
```

```
?- shiken.
OK  goukei(ramen,soba,1600)
OK  nedan(soba,700)
OK  \+nedan(sushi,_3612)
NG  goukei(soba,soba,1500)
true.
```

4 つ目が NG です。700 + 700 は 1400 なので、まちがっていたのは**答え合わせの方**でした。NG が出たら、どちらがまちがっているかを考えます。

プログラムを直すたびに `shiken.` を動かせば、前に動いていたところをこわしても、すぐ気づきます。

## 練習
つぎの 2 つは、どちらもうまく動きません。原因を考えて、直してください。

```text
nagasa([], 0).
nagasa([_|T], N) :- nagasa(T, N), N is N + 1.

saigo([X], X).
saigo([H|T], X) :- saigo([T], X).
```

:::
- `nagasa`: `N is N + 1` は、成り立つことがありません。残りの長さを、別の変数 M で受けます
- `saigo`: `T` は、もうリストです。`[T]` と書くと「リストが 1 つ入ったリスト」になってしまいます。`H` は使わないので `_` にします

```prolog
nagasa([], 0).
nagasa([_|T], N) :- nagasa(T, M), N is M + 1.

saigo([X], X).
saigo([_|T], X) :- saigo(T, X).
```

```
?- nagasa([a, b, c], N).
N = 3.
?- saigo([a, b, c], X).
X = c .
```
:::
