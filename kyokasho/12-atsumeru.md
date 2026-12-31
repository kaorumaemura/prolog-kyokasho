# 答えを集める

`;` で 1 つずつ見ていた答えを、プログラムの中でまとめて使います。

```prolog
% kaimono(日, 品物, 値段)
kaimono(1, kome, 2400).
kaimono(1, sakana, 600).
kaimono(3, kome, 2500).
kaimono(3, tamago, 300).
kaimono(5, sakana, 800).
```

## 3 つの集め方
```
?- findall(S, kaimono(_, S, _), L).
L = [kome, sakana, kome, tamago, sakana].
?- setof(S, D^N^kaimono(D, S, N), L).
L = [kome, sakana, tamago].
?- bagof(S-N, kaimono(D, S, N), L).
D = 1,
L = [kome-2400, sakana-600] ;
D = 3,
L = [kome-2500, tamago-300] ;
D = 5,
L = [sakana-800].
?- findall(S, kaimono(9, S, _), L).
L = [].
?- bagof(S, N^kaimono(9, S, N), L).
false.
```

| 述語 | 集め方 | 答えがないとき |
|---|---|---|
| `findall/3` | 出た順に全部 | `[]` |
| `bagof/3` | 出た順に全部。決めていない変数ごとに分ける | 失敗 |
| `setof/3` | `bagof` と同じだが、並べて、同じものを 1 つにする | 失敗 |

引数は、どれも「何を」「どの質問から」「どのリストに」です。

- `S-N` は、2 つを組にする書き方です。引き算ではなく、`-` という札の付いた箱です
- `D^N^` は「D と N は何でもよい」です。書かないと、`bagof` の例のように、D ごとに分かれます

まず `findall` をおぼえれば、たいてい間に合います。「〜ごとに」と言いたくなったら `bagof` です。

## 数える・合計する
```
?- aggregate_all(count, kaimono(_, kome, _), N).
N = 2.
?- aggregate_all(sum(N), kaimono(_, _, N), S).
S = 6600.
?- aggregate_all(max(N, S-D), kaimono(D, S, N), M).
M = max(2500, kome-3).
```

3 つ目の `max(N, S-D)` は、いちばん大きい N と、そのときの品物と日です。

## 〜ごとの合計
「品物を 1 つ決めて、その合計を出す」を、品物の数だけくり返します。

```prolog
goukei(S, G) :-
    setof(X, D^N^kaimono(D, X, N), Ss),
    member(S, Ss),
    aggregate_all(sum(N), kaimono(_, S, N), G).
```

```
?- goukei(S, G).
S = kome,
G = 4900 ;
S = sakana,
G = 1400 ;
S = tamago,
G = 300.
```

## リストの全部に、同じことをする
`maplist` は、リストの 1 つずつに、同じ述語を使います。

```prolog
zeikomi(X, Y) :- Y is X * 108 // 100.
yasui(N) :- N < 1000.
```

```
?- maplist(zeikomi, [2400, 600], L).
L = [2592, 648].
?- include(yasui, [2400, 600, 300], L).
L = [600, 300].
?- foldl([X, S0, S]>>(S is S0 + X), [2400, 600, 300], 0, G).
G = 3300.
```

| 述語 | 意味 |
|---|---|
| `maplist(P, L, M)` | L の 1 つずつに P を使って、M を作る |
| `maplist(P, L)` | L の全部で P が成り立つ |
| `include(P, L, M)` | P が成り立つものだけを残す |
| `exclude(P, L, M)` | P が成り立つものを捨てる |
| `foldl(P, L, S0, S)` | S0 から始めて、順にためていく |

`[X, S0, S]>>( … )` は、その場で作る、名前のない述語です。1 回しか使わない短いものに便利です。

## 並べかえる
`sort/4` は、「何番目で」「どの順に」並べるかを決められます。

```
?- findall(N-S, kaimono(_, S, N), L0), sort(1, @>=, L0, L).
L0 = [2400-kome, 600-sakana, 2500-kome, 300-tamago, 800-sakana],
L = [2500-kome, 2400-kome, 800-sakana, 600-sakana, 300-tamago].
```

| 記号 | 順番 | 同じものは |
|---|---|---|
| `@<` | 小さい順 | 1 つにする |
| `@=<` | 小さい順 | 残す |
| `@>` | 大きい順 | 1 つにする |
| `@>=` | 大きい順 | 残す |

`1` は、`N-S` の 1 番目（N）で並べるという意味です。組ではなく、そのもので並べるときは `0` です。

## 練習
1. 買い物をした日を、重ならないようにリストにしてください
2. 合計の多い順に、`合計-品物` のリストを作る `ranking(L)` を書いてください
3. `maplist` を使って、2 つのリストから組のリストを作ってください。`[a,b]` と `[1,2]` なら `[a-1,b-2]` です

:::
```prolog
ranking(L) :-
    findall(G-S, goukei(S, G), L0),
    sort(1, @>=, L0, L).
```

```
?- setof(D, S^N^kaimono(D, S, N), L).
L = [1, 3, 5].
?- ranking(L).
L = [4900-kome, 1400-sakana, 300-tamago].
?- maplist([X, Y, X-Y]>>true, [a, b], [1, 2], L).
L = [a-1, b-2].
```
:::
