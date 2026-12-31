# リスト

いくつかのものを並べたのが**リスト**です。`[waltz, tango, rumba]` と書きます。空のリストは `[]` です。

## 頭と残り
`[H|T]` と書くと、最初の 1 つ（頭）と、残りのリストに分かれます。

!fig list

```
?- [waltz, tango, rumba] = [H|T].
H = waltz,
T = [tango, rumba].
?- [waltz] = [H|T].
H = waltz,
T = [].
?- [] = [H|T].
false.
?- [A, B|T] = [1, 2, 3, 4].
A = 1,
B = 2,
T = [3, 4].
```

`|` の右は、**いつもリスト**です。1 つしかないリストの残りは `[]` です。ここでも `=` は、形を合わせているだけです。

## 1 つずつ見る
リストは「1 つと、残り」でできているので、再帰とぴったり合います。

```prolog
hairu(X, [X|_]).
hairu(X, [_|T]) :- hairu(X, T).

kosuu([], 0).
kosuu([_|T], N) :- kosuu(T, M), N is M + 1.
```

- `hairu`: 最初の 1 つなら、入っている。そうでなくても、残りに入っていれば、入っている
- `kosuu`: 空なら 0 個。そうでなければ、残りの個数に 1 をたす（`is` は計算です。[9 章](09-keisan.md)で学びます）

```
?- hairu(tango, [waltz, tango, rumba]).
true .
?- hairu(X, [waltz, tango]).
X = waltz ;
X = tango ;
false.
?- kosuu([waltz, tango, rumba], N).
N = 3.
```

`hairu` は「入っているか」を調べるだけでなく、**中身を 1 つずつ取り出す**のにも使えます。

## 新しいリストを作る
答えの方も `[H|T]` の形で書くと、1 つずつ組み立てられます。

```prolog
nedan(ramen, 900).
nedan(soba, 700).
nedan(curry, 850).

nedan_hyou([], []).
nedan_hyou([H|T], [N|Ns]) :- nedan(H, N), nedan_hyou(T, Ns).
```

```
?- nedan_hyou([soba, ramen], L).
L = [700, 900].
?- nedan_hyou(L, [850, 700]).
L = [curry, soba].
```

「品物のリスト」と「値段のリスト」の関係を書いたので、値段から品物へ、逆にも聞けました。

## 選んで残す
条件に合うものだけを残すときは、「残す」と「残さない」の規則を分けます。

```prolog
yasui([], []).
yasui([H|T], [H|R]) :- nedan(H, N), N < 800, yasui(T, R).
yasui([H|T], R)     :- nedan(H, N), N >= 800, yasui(T, R).
```

```
?- yasui([ramen, soba, curry, soba], L).
L = [soba, soba] ;
false.
```

2 つの規則の条件が、**同時に成り立たない**ようにしておくのが大切です。`N >= 800` を書き忘れると、`;` を押したときに、安いものを落としたまちがいの答えが出ます。

## リストを書くときの形
| すること | 終わり | くり返し |
|---|---|---|
| 調べる | 見つけた、または `[]` | `[_\|T]` の残りを調べる |
| 数える | `[]` なら 0 | 残りの答えに足す |
| 作りかえる | `[]` なら `[]` | `[H\|T]` から `[H2\|T2]` を作る |
| 選ぶ | `[]` なら `[]` | 残す規則と、残さない規則 |

迷ったら、この 4 つのどれに近いかを考えます。

## 練習
1. `saigo(L, X)`（L の最後が X）
2. `nibai(L, M)`（それぞれを 2 回ずつ並べる。`[a,b]` なら `[a,a,b,b]`）
3. `tonariau(X, Y, L)`（X のすぐ右が Y）

:::
```prolog
saigo([X], X).
saigo([_|T], X) :- saigo(T, X).

nibai([], []).
nibai([H|T], [H, H|R]) :- nibai(T, R).

tonariau(X, Y, [X, Y|_]).
tonariau(X, Y, [_|T]) :- tonariau(X, Y, T).
```

```
?- saigo([waltz, tango, rumba], X).
X = rumba .
?- nibai([a, b], M).
M = [a, a, b, b].
?- nibai(L, [c, c, d, d]).
L = [c, d].
?- tonariau(tango, Y, [waltz, tango, rumba]).
Y = rumba .
```
:::
