# 道さがし

迷路も、パズルも、仕事の手順も、「今のところから、つぎのところへ」の道さがしと考えられます。まず、本物の道で練習します。

## 地図を書く
沖縄本島の、南から北への道です。西の海ぞいと、東の海ぞいの道があり、とちゅうの 2 か所でつながっています。通る町は、いくつか省きました。

!fig michi

```prolog
michi(naha, urasoe).
michi(urasoe, ginowan).
michi(ginowan, chatan).
michi(chatan, yomitan).
michi(yomitan, onna).
michi(onna, nago).
michi(naha, yonabaru).
michi(yonabaru, nakagusuku).
michi(nakagusuku, okinawashi).
michi(okinawashi, uruma).
michi(uruma, kin).
michi(kin, nago).
michi(chatan, okinawashi).
michi(kin, onna).
```

## 通った道を答える
「行ける」だけでなく、通った町のリストを作ります。

```prolog
kita(Y, Y, [Y]).
kita(X, Y, [X|P]) :- michi(X, Z), kita(Z, Y, P).
```

```
?- kita(naha, onna, P), print(P), nl.
[naha,urasoe,ginowan,chatan,yomitan,onna]
P = [naha, urasoe, ginowan, chatan, yomitan, onna] ;
[naha,urasoe,ginowan,chatan,okinawashi,uruma,kin,onna]
P = [naha, urasoe, ginowan, chatan, okinawashi, uruma, kin, onna] ;
[naha,yonabaru,nakagusuku,okinawashi,uruma,kin,onna]
P = [naha, yonabaru, nakagusuku, okinawashi, uruma, kin, onna] ;
false.
```

これは、北向きにだけ進むから止まります。

## 行ったり来たりを防ぐ
本物の道は、南へも行けます。

```prolog
tsunagari(X, Y) :- michi(X, Y).
tsunagari(X, Y) :- michi(Y, X).
```

このまま再帰にすると、那覇 → 浦添 → 那覇 → 浦添 …… と、いつまでも回ります。そこで、**通ったところ**をリストで持ち、そこへは行かないようにします。

```prolog
iku(X, Y, P) :- iku(X, Y, [X], R), reverse(R, P).

iku(Y, Y, Toutta, Toutta).
iku(X, Y, Toutta, P) :-
    tsunagari(X, Z),
    \+ memberchk(Z, Toutta),
    iku(Z, Y, [Z|Toutta], P).
```

```
?- iku(yomitan, uruma, P), print(P), nl.
[yomitan,onna,nago,kin,uruma]
P = [yomitan, onna, nago, kin, uruma] ;
[yomitan,onna,kin,uruma]
P = [yomitan, onna, kin, uruma] .
?- aggregate_all(count, iku(naha, nago, _), N).
N = 8.
```

このさがし方を、**深さ優先**といいます。行けるところまで行って、だめならもどります。Prolog の後もどりそのものなので、短く書けます。

ただし、はじめに見つかる道が、近い道とはかぎりません。

## 近い道から見つける
いちばん少ない町の数で行くには、2 つのやり方があります。

**1. 長さを 1 つずつふやす。** `length(P, _)` は、短いリストから順に作ってくれます。それを先に置くだけです。

```prolog
chikai(X, Y, P) :- length(P, _), iku(X, Y, P).
```

```
?- once(chikai(yomitan, uruma, P)), print(P), nl.
[yomitan,onna,kin,uruma]
P = [yomitan, onna, kin, uruma].
```

短いですが、長さをふやすたびに、はじめからさがし直します。それに、道が 1 つもないときは止まりません。

**2. 近いところから、順に広げる。** 1 歩で行けるところを全部調べ、つぎに 2 歩で行けるところを全部……と進みます。これを**幅優先**といいます。[つぎの章](17-tejun.md)で作ります。

## きょりで選ぶ
町の数ではなく、きょりの短い道をさがします。数字は、説明のために決めたもので、本物のきょりではありません。

```prolog
nagasa(naha, urasoe, 6).
nagasa(urasoe, ginowan, 6).
nagasa(naha, yonabaru, 9).
nagasa(yonabaru, nakagusuku, 8).
nagasa(ginowan, nakagusuku, 4).
nagasa(nakagusuku, okinawashi, 8).
nagasa(ginowan, okinawashi, 11).

kyori(Y, Y, 0, [Y]).
kyori(X, Y, K, [X|P]) :- nagasa(X, Z, A), kyori(Z, Y, B, P), K is A + B.

mottomo_chikai(X, Y, K, P) :-
    aggregate_all(min(A, Q), kyori(X, Y, A, Q), min(K, P)).
```

```
?- findall(K-P, kyori(naha, okinawashi, K, P), L), print(L), nl.
[24-[naha,urasoe,ginowan,nakagusuku,okinawashi],23-[naha,urasoe,ginowan,okinawashi],25-[naha,yonabaru,nakagusuku,okinawashi]]
L = [24-[naha, urasoe, ginowan, nakagusuku, okinawashi], 23-[naha, urasoe, ginowan, okinawashi], 25-[naha, yonabaru, nakagusuku, okinawashi]].
?- mottomo_chikai(naha, okinawashi, K, P).
K = 23,
P = [naha, urasoe, ginowan, okinawashi].
```

全部の道を出してから、いちばん短いものを選びました。小さい地図なら、これで十分です。大きい地図では、「ここまでのきょり + 残りの見こみ」が小さいものから調べる **A\*（エースター）**という方法を使います。

## 練習
1. 「読谷（`yomitan`）は通らない」道だけを答える `sakeru(X, Y, Z, P)`（Z を通らない）を書いてください
2. 那覇から名護まで、いちばん多くの町を通る道をさがしてください

:::
```prolog
sakeru(X, Y, Z, P) :- iku(X, Y, P), \+ memberchk(Z, P).

ichiban_nagai(X, Y, N, P) :-
    aggregate_all(max(M, Q), ( iku(X, Y, Q), length(Q, M) ), max(N, P)).
```

```
?- aggregate_all(count, sakeru(naha, nago, yomitan, _), N).
N = 4.
?- ichiban_nagai(naha, nago, N, P), print(P), nl.
[naha,urasoe,ginowan,chatan,okinawashi,uruma,kin,onna,nago]
N = 9,
P = [naha, urasoe, ginowan, chatan, okinawashi, uruma, kin, onna, nago].
```
:::
