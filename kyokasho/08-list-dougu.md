# リストの道具

前の章の述語の多くは、はじめから用意されています。ここでは道具の使い方と、「ためながら進む」書き方を学びます。

## いちばん便利な `append`
`append(A, B, C)` は「A と B をつなぐと C」です。

```
?- append([1, 2], [3], L).
L = [1, 2, 3].
?- append(A, B, [1, 2]).
A = [],
B = [1, 2] ;
A = [1],
B = [2] ;
A = [1, 2],
B = [] ;
false.
```

2 つ目は、`[1, 2]` の**分け方を全部**出しています。この使い方を知ると、いろいろなことが 1 行で書けます。

```
?- append(Mae, [tango|Ato], [waltz, tango, rumba]).
Mae = [waltz],
Ato = [rumba] .
?- append(_, [X], [waltz, tango, rumba]).
X = rumba .
?- append(_, [X, Y|_], [waltz, tango, rumba]).
X = waltz,
Y = tango ;
X = tango,
Y = rumba .
```

順に「タンゴの前とあと」「最後の 1 つ」「となりどうし」です。リストの形を絵にかくように書けば、Prolog がさがします。

中身は、たった 2 行です。自分で作ると、こうなります。

```prolog
tsunagu([], L, L).
tsunagu([H|T], L, [H|R]) :- tsunagu(T, L, R).
```

6 章の `tasu` とくらべてください。形がまったく同じです。

## よく使う道具
| 述語 | 意味 |
|---|---|
| `member(X, L)` | X が L に入っている |
| `memberchk(X, L)` | 同じ。1 つ見つけたら終わり |
| `length(L, N)` | 個数が N |
| `append(A, B, C)` | つなぐ・分ける |
| `select(X, L, R)` | L から X を 1 つ取ると、残りが R |
| `permutation(L, P)` | P は L の並べかえ |
| `reverse(L, R)` | 逆に並べる |
| `nth1(N, L, X)` | N 番目が X（1 から数える） |
| `last(L, X)` | 最後が X |
| `msort(L, S)` | 小さい順に並べる |
| `sort(L, S)` | 小さい順に並べ、同じものは 1 つにする |
| `sum_list(L, S)`・`max_list(L, M)` | 合計・いちばん大きい数 |
| `numlist(A, B, L)` | A から B までの整数のリスト |

```
?- select(b, [a, b, c], R).
R = [a, c] .
?- select(X, [a, b], R).
X = a,
R = [b] ;
X = b,
R = [a].
?- msort([3, 1, 2, 3], M), sort([3, 1, 2, 3], S).
M = [1, 2, 3, 3],
S = [1, 2, 3].
?- length(L, 2).
L = [_, _].
```

最後の質問では、「中身は分からないが、2 個のリスト」ができました。`_` で始まる名前は、まだ決まっていない変数です。数字の部分は、動かすたびに変わります。

## ためながら進む
リストを逆に並べます。はじめに思いつくのは、こうです。

```prolog
gyaku1([], []).
gyaku1([H|T], R) :- gyaku1(T, S), append(S, [H], R).
```

正しく動きますが、`append` が毎回、はじめから最後までたどります。長いリストでは、とてもおそくなります。

そこで、「**ここまでにできた分**」を入れる引数を 1 つ足します。

```prolog
gyaku(L, R) :- gyaku(L, [], R).

gyaku([], R, R).
gyaku([H|T], Tame, R) :- gyaku(T, [H|Tame], R).
```

引数が 2 つの `gyaku/2` と、3 つの `gyaku/3` は、名前が同じでも別の述語です。

| 残り | ためた分 |
|---|---|
| `[a,b,c]` | `[]` |
| `[b,c]` | `[a]` |
| `[c]` | `[b,a]` |
| `[]` | `[c,b,a]` |

残りが空になったとき、ためた分が答えです。この引数を**アキュムレーター**（ためるもの）といいます。

どのくらいちがうか、`statistics` で「推論の回数」を数えてみます。

```prolog
kaisuu(G, N) :-
    statistics(inferences, A),
    call(G),
    statistics(inferences, B),
    N is B - A.
```

```
?- numlist(1, 1000, L), kaisuu(gyaku1(L, _), N1), kaisuu(gyaku(L, _), N2).
L = [1, 2, 3, 4, 5, 6, 7, 8, 9|...],
N1 = 501641,
N2 = 1003.
```

1000 個で、およそ 500 倍のちがいです。長いリストは、画面では `...` と短く書かれます。中身がなくなったわけではありません。

## 練習
1. `append` を使って、`mannaka(L, X)`（最初と最後ではないものが X）を 1 行で書いてください
2. `kaibun(L)`（前から読んでも、うしろから読んでも同じ）を書いてください
3. ためる引数を使って、`goukei(L, S)`（合計）を書いてください

:::
```prolog
mannaka(L, X) :- append([_|_], [X, _|_], L).

kaibun(L) :- reverse(L, L).

goukei(L, S) :- goukei(L, 0, S).
goukei([], S, S).
goukei([H|T], S0, S) :- S1 is S0 + H, goukei(T, S1, S).
```

`[_|_]` は「1 つ以上あるリスト」という形です。

```
?- mannaka([a, b, c, d], X).
X = b ;
X = c ;
false.
?- kaibun([to, ma, to]).
true.
?- kaibun([ra, me, n]).
false.
?- kaibun([ta, ke, ya, bu, ya, ke, ta]).
true.
?- goukei([900, 700, 850], S).
S = 2450.
```
:::
