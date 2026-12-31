# 作ってためす

答えになりそうなものを作り、条件に合うかためす。だめなら、後もどりして、つぎを作る。Prolog のパズルの、いちばん基本の形です。

## 覆面算
同じ文字には、同じ数字が入ります。ちがう文字には、ちがう数字が入ります。いちばん左の数字は 0 ではありません。

```text
    H A N A
+   H A N A
-----------
  D A N C E
```

花と花で、ダンスになりました。まず、すなおに書きます。

```prolog
erabu([], _).
erabu([X|Xs], L) :- select(X, L, R), erabu(Xs, R).

kotae1([H, A, N, D, C, E]) :-
    erabu([H, A, N, D, C, E], [0,1,2,3,4,5,6,7,8,9]),
    H > 0, D > 0,
    2 * (1000*H + 100*A + 10*N + A) =:=
        10000*D + 1000*A + 100*N + 10*C + E.
```

`select` で数字を 1 つずつ取ると、残りから、つぎを取ります。だから、同じ数字を 2 回使いません。

```
?- kotae1([H, A, N, D, C, E]).
H = 6,
A = 2,
N = 5,
D = 1,
C = 0,
E = 4 ;
false.
```

答えは 6252 + 6252 = 12504 の 1 通りだけです。

## 早くためす
`kotae1` は、6 つの数字を全部決めてから、まとめてためしました。最大で 15 万通りも作ります。

右のけたから順に決めれば、だめな組を早く捨てられます。

```prolog
kotae2([H, A, N, D, C, E]) :-
    L0 = [0,1,2,3,4,5,6,7,8,9],
    select(A, L0, L1),
    E is (A + A) mod 10, K1 is (A + A) // 10,
    select(E, L1, L2),
    select(N, L2, L3),
    C is (N + N + K1) mod 10, K2 is (N + N + K1) // 10,
    select(C, L3, L4),
    N =:= (A + A + K2) mod 10, K3 is (A + A + K2) // 10,
    select(H, L4, L5), H > 0,
    A =:= (H + H + K3) mod 10,
    D is (H + H + K3) // 10, D > 0,
    select(D, L5, _).

kaisuu(G, N) :-
    statistics(inferences, A), once(G), statistics(inferences, B),
    N is B - A.
```

`K1` から `K3` は、くり上がりです。

```
?- kotae2([H, A, N, D, C, E]).
H = 6,
A = 2,
N = 5,
D = 1,
C = 0,
E = 4 ;
false.
?- kaisuu(kotae1(_), N1), kaisuu(kotae2(_), N2).
N1 = 503817,
N2 = 191.
```

手間が、けたちがいにへりました。**作り終わってからためすのではなく、作りながらためす。** これがこつです。

## クイーンのパズル
チェスのクイーンは、たて・横・ななめに、どこまでも進めます。N × N の盤に、N 個のクイーンを、たがいに取れないように置きます。

i 番目の数を「i 列目のクイーンが、何行目にいるか」とします。`[2,4,1,3]` のような並べかえなら、たてと横は、はじめから重なりません。ななめだけを調べます。

```prolog
queen(N, Q) :- numlist(1, N, L), oku(L, [], Q).

oku([], Q, Q).
oku(L, Oita, Q) :-
    select(X, L, R),
    anzen(X, 1, Oita),
    oku(R, [X|Oita], Q).

anzen(_, _, []).
anzen(X, D, [Y|T]) :- abs(X - Y) =\= D, E is D + 1, anzen(X, E, T).
```

`anzen` は、1 つ置くたびに、もう置いたものとくらべます。`D` は、何列はなれているかです。

```
?- queen(4, Q).
Q = [3, 1, 4, 2] ;
Q = [2, 4, 1, 3] .
?- queen(3, Q).
false.
?- queen(8, Q).
Q = [4, 2, 7, 3, 6, 8, 5, 1] .
?- aggregate_all(count, queen(8, _), N).
N = 92.
```

## だれが、いつ、何を
4 人が、月・火・水・木に 1 人ずつ、ちがう種目を習います。

- 上原さんは、ワルツの人のつぎの日で、サンバを習う
- ルンバは水曜日
- 大城さんは、タンゴの人より前の日
- 宮里さんは、ワルツではない
- 大城さんは、ワルツではない

表を、穴のあいたリストで作り、手がかりで穴をうめていきます。

```prolog
% h(名前, 種目) を、月火水木の順に並べる
nazo(L) :-
    L = [_, _, h(_, rumba), _],
    tonari(h(_, waltz), h(uehara, samba), L),
    mae(h(oshiro, _), h(_, tango), L),
    member(h(miyazato, S), L), S \= waltz,
    member(h(aoki, _), L),
    member(h(oshiro, O), L), O \= waltz.

tonari(X, Y, L) :- append(_, [X, Y|_], L).
mae(X, Y, L) :- append(_, [X|T], L), member(Y, T).
```

```
?- nazo(L), print(L), nl.
[h(aoki,waltz),h(uehara,samba),h(oshiro,rumba),h(miyazato,tango)]
L = [h(aoki, waltz), h(uehara, samba), h(oshiro, rumba), h(miyazato, tango)] ;
false.
```

手がかりが、ほとんどそのまま 1 行ずつになりました。`h(…)` の中の空の `_` は、あとの手がかりでうまっていきます。はじめに全部を決めなくてよいのが、単一化のよいところです。

ただし、`S \= waltz` は、`S` が決まっていないと、正しく働きません（[11 章](11-hitei.md)）。ここでは、ワルツ・ルンバ・タンゴ・サンバの場所が、もう決まったあとなので大丈夫です。

## 練習
1. `TAKO + TAKO = KAWA`（たことたこで、川）を、`kotae1` の形で解いてください
2. 1 から 6 までの数を 1 回ずつ使い、`AB × C = DEF` になるものを全部さがしてください

:::
```prolog
tako([T, A, K, O, W]) :-
    erabu([T, A, K, O, W], [0,1,2,3,4,5,6,7,8,9]),
    T > 0, K > 0,
    2 * (1000*T + 100*A + 10*K + O) =:= 1000*K + 100*A + 10*W + A.

kakezan(X, C, Y) :-
    erabu([A, B, C, D, E, F], [1,2,3,4,5,6]),
    X is 10*A + B, Y is 100*D + 10*E + F,
    X * C =:= Y.
```

```
?- tako([T, A, K, O, W]).
T = 2,
A = 0,
K = 4,
O = 5,
W = 9 ;
false.
?- findall(X*C=Y, kakezan(X, C, Y), L).
L = [54*3=162].
```
:::
