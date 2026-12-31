# 手順のパズル

「町」を「今の様子」に、「道」を「1 回の動き」にかえると、道さがしが、そのままパズルを解く道具になります。

## 考え方
必要なものは 3 つです。

1. 様子を、どんな項で表すか
2. 1 回の動きで、様子がどう変わるか: `ugoki(前の様子, 動きの名前, つぎの様子)`
3. はじめの様子と、終わりの様子

## さがす部分を作る
幅優先で、手数の少ない答えから見つけます。まだ調べていない `様子-手順` を、順番待ちの列に並べます。

```prolog
% toku(+はじめ, +おわり, -手順)
toku(S, Owari, Te) :- haba([S-[]], [S], Owari, R), reverse(R, Te).

haba([S-T|_], _, Owari, R) :- S = Owari, !, R = T.
haba([S-T|Retsu], Mita, Owari, R) :-
    findall(N-[U|T],
            ( ugoki(S, U, N), \+ memberchk(N, Mita) ),
            Tsugi0),
    onaji_wo_kesu(Tsugi0, [], Tsugi),
    findall(N, member(N-_, Tsugi), Ns),
    append(Ns, Mita, Mita2),
    append(Retsu, Tsugi, Retsu2),
    haba(Retsu2, Mita2, Owari, R).

onaji_wo_kesu([], _, []).
onaji_wo_kesu([N-T|L], Aru, R) :-
    (   memberchk(N, Aru) -> R = R2
    ;   R = [N-T|R2]
    ),
    onaji_wo_kesu(L, [N|Aru], R2).
```

- 列の先頭を取り出して、終わりの様子なら、できあがり
- そうでなければ、1 回の動きで行ける新しい様子を、列の**いちばんうしろ**に足す
- 一度見た様子は `Mita` に入れて、2 度と調べない

列のうしろに足すから、1 手、2 手、3 手……の順に調べます。もし**前**に足せば、深さ優先になります。

## パズル 1: LED のボタン
5 つの LED が並んでいます。ボタンを押すと、その LED と、両どなりの LED が反対になります（ついていれば消え、消えていればつく）。

0 を「消えている」、1 を「ついている」として、`led([0,0,0,0,0])` と表します。

```prolog
kawaru(I, J, X, Y) :-
    (   abs(I - J) =< 1 -> Y is 1 - X
    ;   Y = X
    ).

ugoki(led(L), osu(I), led(M)) :-
    length(L, K),
    between(1, K, I),
    findall(Y, ( nth1(J, L, X), kawaru(I, J, X, Y) ), M).
```

```
?- toku(led([1,0,1,0,1]), led([0,0,0,0,0]), Te).
Te = [osu(1), osu(3), osu(5)].
?- toku(led([1,0,0,0,0]), led([0,0,0,0,0]), Te).
false.
```

2 つ目は `false` です。はしの 1 つだけがついた形からは、何回押しても、全部は消せません。様子は全部で 32 通りしかないので、行けるところを全部調べ終わって、「できない」と分かりました。

## パズル 2: 水をはかる
3 リットルと 5 リットルの入れ物で、4 リットルをはかります。めもりはありません。`mizu(A, B)` は、3 リットルの方に A、5 リットルの方に B 入っている様子です。

```prolog
ugoki(mizu(_, B), mitasu(3), mizu(3, B)).
ugoki(mizu(A, _), mitasu(5), mizu(A, 5)).
ugoki(mizu(_, B), suteru(3), mizu(0, B)).
ugoki(mizu(A, _), suteru(5), mizu(A, 0)).
ugoki(mizu(A, B), utsusu(3, 5), mizu(C, D)) :-
    K is min(A, 5 - B), C is A - K, D is B + K.
ugoki(mizu(A, B), utsusu(5, 3), mizu(C, D)) :-
    K is min(B, 3 - A), C is A + K, D is B - K.
```

`ugoki` は、パズル 1 の `ugoki` のすぐ下に、続けて書きます。はなれた場所に書くと、注意が出ます。さがす部分は、1 文字も直しません。

```
?- toku(mizu(0, 0), mizu(_, 4), Te), print(Te), nl.
[mitasu(5),utsusu(5,3),suteru(3),utsusu(5,3),mitasu(5),utsusu(5,3)]
Te = [mitasu(5), utsusu(5, 3), suteru(3), utsusu(5, 3), mitasu(5), utsusu(5, 3)].
```

「5 を満たす、5 から 3 へ移す、3 を捨てる、5 から 3 へ移す、5 を満たす、5 から 3 へ移す」の 6 手です。おわりを `mizu(_, 4)` と書いて、「3 リットルの方は、何でもよい」としました。

## 練習
昔からある川わたりです。農夫が、オオカミ・ヤギ・キャベツを、向こう岸へ運びます。舟には、農夫のほかに 1 つしか乗りません。農夫がいないと、オオカミはヤギを、ヤギはキャベツを食べます。

様子を `kawa(農夫, オオカミ, ヤギ, キャベツ)`、岸を `k`（こちら）と `m`（向こう）として、`ugoki` を書いてください。

:::
動いたあとで、危なくないかを調べます。

```prolog
ugoki(kawa(A, W, G, C), U, S) :-
    mukou(A, B),
    (   U = hitori,  S = kawa(B, W, G, C)
    ;   U = ookami,  W = A, S = kawa(B, B, G, C)
    ;   U = yagi,    G = A, S = kawa(B, W, B, C)
    ;   U = kyabetsu, C = A, S = kawa(B, W, G, B)
    ),
    \+ abunai(S).

mukou(k, m).
mukou(m, k).

abunai(kawa(F, X, X, _)) :- F \= X.
abunai(kawa(F, _, X, X)) :- F \= X.
```

```
?- toku(kawa(k,k,k,k), kawa(m,m,m,m), Te), print(Te), nl.
[yagi,hitori,ookami,yagi,kyabetsu,hitori,yagi]
Te = [yagi, hitori, ookami, yagi, kyabetsu, hitori, yagi].
```

とちゅうで、ヤギを**連れて帰る**のがこつです。プログラムには書いていないのに、見つけてくれました。
:::
