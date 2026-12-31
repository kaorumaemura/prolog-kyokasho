# 規則

全部を事実で書かなくても、「こうならば、こう」と書いておけば、Prolog が考えて答えます。それが**規則**です。

## 規則を書く
ある家族です。`oya(X, Y)` は「X は Y の親」と読みます。

!fig kazoku

```prolog
oya(ume, ichiro).
oya(ume, natsu).
oya(ichiro, taro).
oya(ichiro, yuki).
oya(natsu, ken).
oya(taro, hana).

sofubo(X, Z) :- oya(X, Y), oya(Y, Z).
```

最後の行が規則です。`:-` は「もし」と読みます。

「X は Z の祖父母。**もし**、X が Y の親で、**かつ** Y が Z の親ならば。」

`:-` の左を**頭**（あたま）、右を**体**（からだ）といいます。

```
?- sofubo(ichiro, hana).
true .
?- sofubo(ume, X).
X = taro ;
X = yuki ;
X = ken.
```

「一郎は花の祖父母」とは、どこにも書いていません。規則から出てきた答えです。

## 変数は、規則ごとに別のもの
規則の中の `X` は、その規則の中だけで通じる名前です。となりの規則の `X` とは関係ありません。頭に出てこない `Y` は、「そういう Y が**だれか 1 人いれば**」という意味になります。

## 「ちがう」を足す
同じ親を持つ 2 人は、きょうだいです。

```prolog
kyodai0(X, Y) :- oya(P, X), oya(P, Y).
kyodai(X, Y)  :- oya(P, X), oya(P, Y), X \= Y.
```

```
?- kyodai0(taro, X).
X = taro ;
X = yuki.
?- kyodai(taro, X).
X = yuki.
```

`kyodai0` では「太郎は太郎のきょうだい」になりました。`X \= Y`（X と Y はちがう）を足すと直ります。`\=` は、X と Y が決まったあとの**最後**に書きます。

## 「または」は、規則を分ける
同じ頭の規則を、いくつ書いてもかまいません。上から順にためします。

```prolog
otona(ume).
otona(ichiro).
otona(natsu).
otona(taro).

kodomo(yuki).
kodomo(ken).
kodomo(hana).

ryokin(X, 1000) :- otona(X).
ryokin(X, 500)  :- kodomo(X).
```

「大人は 1000 円。子どもは 500 円」という規則です。

```
?- ryokin(taro, N).
N = 1000 ;
false.
?- ryokin(hana, N).
N = 500.
```

## 規則を部品にする
作った規則は、つぎの規則の部品になります。

```prolog
oji_oba(X, Y) :- kyodai(X, P), oya(P, Y).
itoko(X, Y)   :- oya(P, X), oya(Q, Y), kyodai(P, Q).
```

```
?- oji_oba(natsu, X).
X = taro ;
X = yuki .
?- itoko(ken, X).
X = taro ;
X = yuki .
```

「いとこ」は、「親どうしが、きょうだい」です。言葉で説明できれば、ほとんどそのまま規則になります。

「〜でない」は `\+` と書きます。たとえば `\+ otona(X)` は「X は大人でない」です。くわしくは [11 章](11-hitei.md)で学びます。

## 練習
1. `mago(X, Y)`（X は Y の孫）を書いてください
2. `kodomo_iru(X)`（X には子どもがいる）を書いてください
3. `hitorikko(X)`（X は、きょうだいのいない子）を書いて、だれか聞いてください

:::
```prolog
mago(X, Y) :- sofubo(Y, X).
kodomo_iru(X) :- oya(X, _).
hitorikko(X) :- oya(_, X), \+ kyodai(X, _).
```

```
?- mago(X, ume).
X = taro ;
X = yuki ;
X = ken.
?- kodomo_iru(hana).
false.
?- hitorikko(X).
X = ken ;
X = hana.
```
:::
