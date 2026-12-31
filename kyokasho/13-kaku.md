# おぼえる・書き出す

ここまでのプログラムは、質問が終わると何も残りませんでした。事実を動かしながら変えたり、画面やファイルに書いたりします。

## 事実を足す・消す
変えてよい述語は、はじめに `:- dynamic` で知らせておきます。部品の在庫です。

```prolog
:- dynamic zaiko/2.

zaiko(teikou, 20).
zaiko(led, 5).

ireru(B, N) :-
    (   retract(zaiko(B, K)) -> true ; K = 0 ),
    K1 is K + N,
    assertz(zaiko(B, K1)).

dasu(B, N) :-
    zaiko(B, K),
    (   K >= N
    ->  M is -N, ireru(B, M)
    ;   throw(tarinai(B, K))
    ).
```

| 述語 | 意味 |
|---|---|
| `assertz(F)` | 事実を、いちばん下に足す |
| `asserta(F)` | 事実を、いちばん上に足す |
| `retract(F)` | 合う事実を 1 つ消す。なければ失敗 |
| `retractall(F)` | 合う事実を全部消す。なくても成功 |

```
?- ireru(led, 10), zaiko(led, N).
N = 15.
?- dasu(teikou, 4), ireru(ic, 2), listing(zaiko/2).
:- dynamic zaiko/2.
zaiko(led, 15).
zaiko(teikou, 16).
zaiko(ic, 2).
true.
```

## 後もどりしても、消えない
```
?- assertz(zaiko(buzzer, 1)), fail.
false.
?- zaiko(buzzer, N).
N = 1.
```

はじめの質問は失敗しました。それでも、足した事実は残っています。変数の中身は後もどりで空にもどりますが、`assertz` はもどりません。

計算のとちゅうの値を `assertz` で持つと、動きが追いにくくなります。とちゅうの値は**引数**でわたし、`assertz` は「本当に残したいこと」だけに使います。

## エラーを投げる・受ける
足りないときは `throw` で知らせました。受けるときは `catch` です。

```
?- dasu(led, 100).
ERROR: Unhandled exception: Unknown message: tarinai(led,5)
?- catch(dasu(led, 100), tarinai(B, K), format("~w は ~w 個しかない~n", [B, K])).
led は 5 個しかない
B = led,
K = 5.
```

`catch(G, E, R)` は、「G をして、E の形のエラーが出たら、R をする」です。

「答えがない」は**失敗**、「おかしなことが起きた」は**エラー**、と使い分けます。

## 画面に書く
```prolog
hyou :-
    format("~w~t~12|~t~w~18|~n", [buhin, kosuu]),
    forall(zaiko(B, N), format("~w~t~12|~t~d~18|~n", [B, N])).
```

```
?- hyou.
buhin        kosuu
teikou          20
led              5
true.
?- writeq('Naha City'), nl, write('Naha City'), nl.
'Naha City'
Naha City
true.
```

| 書き方 | 意味 |
|---|---|
| `~w` | そのまま書く |
| `~q` | あとで読める形で書く（`'` を付ける） |
| `~d` | 整数を書く |
| `~2f` | 小数を、点の下 2 けたで書く |
| `~t` | すき間をのばす |
| `~12\|` | 12 文字目までそろえる |
| `~n` | 改行 |

`forall(A, B)` は、「A の答えの全部で、B をする」という、くり返しの書き方にもなります。

## ファイルに残す・読む
```prolog
hozon(F) :-
    setup_call_cleanup(
        open(F, write, S),
        forall(zaiko(B, N), format(S, "~q.~n", [zaiko(B, N)])),
        close(S)).

yomu(F) :-
    retractall(zaiko(_, _)),
    read_file_to_terms(F, L, []),
    maplist(assertz, L).
```

```
?- hozon('zaiko.txt'), ireru(led, 100), yomu('zaiko.txt'), zaiko(led, N).
N = 5.
```

保存してから 100 個ふやしましたが、読みなおしたので、もとの 5 個にもどりました。

`setup_call_cleanup(始め, 仕事, 終わり)` は、仕事のとちゅうで失敗してもエラーになっても、「終わり」をかならず動かします。ファイルを閉じ忘れません。

## 練習
1. N 個より少ない部品を、「led はあと 5 個」のように全部書き出す `sukunai(N)` を書いてください
2. `kesu(B)`（部品 B を在庫から消す。もともとなければ「ありません」と書く）を書いてください

:::
```prolog
sukunai(N) :-
    forall(( zaiko(B, K), K < N ), format("~w はあと ~w 個~n", [B, K])).

kesu(B) :-
    (   retract(zaiko(B, _)) -> true
    ;   format("~w はありません~n", [B])
    ).
```

```
?- sukunai(10).
led はあと 5 個
true.
?- kesu(led), kesu(led).
led はありません
true.
```
:::
