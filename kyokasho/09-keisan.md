# 計算

`=` は形を合わせるだけで、計算はしませんでした。計算には、別の書き方があります。

## `is` で計算する
```
?- X = 1 + 2.
X = 1+2.
?- X is 1 + 2.
X = 3.
?- X is 17 // 5, Y is 17 mod 5.
X = 3,
Y = 2.
?- X is 2 ** 100.
X = 1267650600228229401496703205376.
?- X is 10 / 4, Y is 10 / 5.
X = 2.5,
Y = 2.
```

`is` は、**右側を計算して**、その答えを左と単一化します。整数は、何けたになってもかまいません。

| 書き方 | 意味 |
|---|---|
| `+` `-` `*` | たす・ひく・かける |
| `//` `mod` | 整数のわり算・あまり |
| `/` | わり算（わり切れれば整数、わり切れなければ小数） |
| `**` | 何乗 |
| `min(A,B)` `max(A,B)` `abs(A)` | 小さい方・大きい方・絶対値 |
| `sqrt(A)` `pi` `round(A)` | 平方根・円周率・四捨五入 |

## くらべる
左と右の両方を計算してから、くらべます。

| 書き方 | 意味 |
|---|---|
| `X < Y`・`X > Y` | 小さい・大きい |
| `X =< Y`・`X >= Y` | 以下・以上（`<=` とは書きません） |
| `X =:= Y`・`X =\= Y` | 値が等しい・ちがう |

## 使ってみる
```prolog
% shina(名前, 値段)
shina(ramen, 900).
shina(soba, 700).
shina(curry, 850).

kaeru(Okane, X, Otsuri) :-
    shina(X, N),
    N =< Okane,
    Otsuri is Okane - N.
```

```
?- kaeru(1000, X, O).
X = ramen,
O = 100 ;
X = soba,
O = 300 ;
X = curry,
O = 150.
?- kaeru(850, X, 0).
X = curry.
```

2 つ目は「850 円で、ちょうど買えるもの」です。

## 右側は、決まっていること
```
?- X is Y + 1.
ERROR: Arguments are not sufficiently instantiated
?- 3 is X + 1.
ERROR: Arguments are not sufficiently instantiated
?- X is ramen + 1.
ERROR: Arithmetic: `ramen/0' is not a function
```

- `Arguments are not sufficiently instantiated` は「中身が決まっていない変数がある」です。`is` は、右側の変数が全部決まってから呼びます
- `3 is X + 1` で X を求めることはできません。`is` は**一方通行**です
- 3 つ目は、`ramen` を計算しようとして、止まりました

また、変数の中身は、あとから変えられません。`N is N + 1` は「N は、N より 1 大きい」という意味になり、かならず失敗します。新しい変数を使って `M is N + 1` と書きます。

## くり返して計算する
1 から N までの合計です。

```prolog
goukei(0, 0).
goukei(N, S) :-
    N > 0,
    M is N - 1,
    goukei(M, T),
    S is T + N.
```

```
?- goukei(100, S).
S = 5050 ;
false.
```

`N > 0` が大切です。これがないと、`;` を押したときに、0 より下へ、いつまでも進みます。

数を 1 つずつ出すだけなら、`between` が便利です。

```
?- between(1, 3, X).
X = 1 ;
X = 2 ;
X = 3.
?- between(1, 20, X), X mod 7 =:= 0.
X = 7 ;
X = 14 .
```

## 直角三角形をさがす
数を作って、条件でためします。

```prolog
sankaku(Max, A, B, C) :-
    between(1, Max, C),
    between(1, C, B),
    between(1, B, A),
    A * A + B * B =:= C * C.
```

```
?- sankaku(15, A, B, C).
A = 3,
B = 4,
C = 5 ;
A = 6,
B = 8,
C = 10 ;
A = 5,
B = 12,
C = 13 ;
A = 9,
B = 12,
C = 15 .
```

## 両方向に計算したいとき: `#=`
整数なら、`#=` を使うと、どちらの向きにも計算できます。使う前に、ファイルのはじめに 1 行書きます。

```prolog
:- use_module(library(clpfd)).

bai(X, Y) :- Y #= X * 2.
```

```
?- bai(5, Y).
Y = 10.
?- bai(X, 10).
X = 5.
?- bai(X, 11).
false.
?- 3 #= X + 1.
X = 2.
```

「Y は X の 2 倍」という**関係**を書いただけなので、`bai` は両方に使えます。2 倍して 11 になる整数はないので、3 つ目は `false` です。

| | `is` | `#=` |
|---|---|---|
| 向き | 右から左だけ | どちらでも |
| 小数 | 使える | 使えない（整数だけ） |
| 速さ | 速い | 少しおそい |

SWI-Prolog の公式の説明書は、整数の計算には `#=` をすすめています。この教科書では、多くの本やプログラムが読めるように、両方をおぼえます。`#=` のもっと強い使い方は、[制約の章](19-seiyaku.md)で学びます。

## 練習
1. `kaijo(N, F)`（1 から N まで全部かけた数）を書いて、20 で試してください。0 のときは 1 とします
2. `saidai(L, M)`（リストの中のいちばん大きい数）を、ためる引数を使って書いてください
3. `sosuu(N)`（N は素数）を書いて、30 までの素数を出してください

:::
```prolog
kaijo(0, 1).
kaijo(N, F) :- N > 0, M is N - 1, kaijo(M, G), F is N * G.

saidai([H|T], M) :- saidai(T, H, M).
saidai([], M, M).
saidai([H|T], M0, M) :- M1 is max(H, M0), saidai(T, M1, M).

sosuu(N) :- N > 1, \+ warikireru(N).
warikireru(N) :- M is N - 1, between(2, M, D), N mod D =:= 0.
```

```
?- kaijo(20, F).
F = 2432902008176640000 .
?- saidai([3, 9, 4], M).
M = 9.
?- findall(N, (between(1, 30, N), sosuu(N)), L), print(L), nl.
[2,3,5,7,11,13,17,19,23,29]
L = [2, 3, 5, 7, 11, 13, 17, 19, 23|...].
```

`findall` は、答えを全部集めてリストにします。[12 章](12-atsumeru.md)で学びます。`print` は、`...` で省かずに全部書きます。
:::
