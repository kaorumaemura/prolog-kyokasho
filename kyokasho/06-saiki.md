# 再帰

Prolog には、くり返しの命令がありません。かわりに、規則の中で**自分をもう一度呼びます**。これを**再帰**（さいき）といいます。

## 何駅でも進む
となりの駅だけを書いて、「A から B へ行けるか」を答えさせます。

```prolog
tonari(tsubogawa, asahibashi).
tonari(asahibashi, kenchomae).
tonari(kenchomae, miebashi).
tonari(miebashi, makishi).

ikeru(X, Y) :- tonari(X, Y).
ikeru(X, Y) :- tonari(X, Z), ikeru(Z, Y).
```

沖縄のモノレール（ゆいレール）の、壺川から牧志までの 5 つの駅です。

- 1 行目:「となりなら、行ける」。ここで**終わり**ます
- 2 行目:「となりの Z まで進んで、Z から Y へ行けるなら、行ける」。ここで**くり返し**ます

```
?- ikeru(asahibashi, makishi).
true .
?- ikeru(kenchomae, X).
X = miebashi ;
X = makishi ;
false.
?- ikeru(X, kenchomae).
X = asahibashi ;
X = tsubogawa ;
false.
```

最後の `false` は、「もうほかにはない」という意味です。`true .` のように `.` の前にすき間があるのは、「ほかの答えもあるかもしれないが、Enter で終わった」という印です。

## 作り方
再帰は、いつも 2 つに分けて考えます。

| | 考えること | 上の例 |
|---|---|---|
| 終わり | いちばん小さい問題の答えは？ | となりなら、行ける |
| くり返し | 1 歩小さい問題が**解けたとしたら**、どう使う？ | 1 駅進んで、残りをまかせる |

中の動きを全部追いかけなくてかまいません。「1 歩小さい問題は、正しく解ける」と信じて、それを使って書きます。

## 呼ばれ方を見る
`ikeru(asahibashi, makishi)` は、こう小さくなっていきます。

```text
ikeru(asahibashi, makishi)
  tonari(asahibashi, kenchomae)   1 歩進む
  ikeru(kenchomae, makishi)
    tonari(kenchomae, miebashi)   1 歩進む
    ikeru(miebashi, makishi)
      tonari(miebashi, makishi)   となり。終わり
```

## 止まらない書き方
つぎの 2 つは、意味は正しそうに見えます。

```text
ikeru(X, Y) :- ikeru(X, Z), tonari(Z, Y).    % 1 歩も進まないうちに、自分を呼ぶ
ikeru(X, Y) :- tonari(X, Z), ikeru(Z, Y).    % 「終わり」の規則がない
```

1 つ目は、何も小さくなっていない同じ問題を、いつまでも呼びつづけます。Prolog は左から順に進むからです。

**1 歩進んでから、自分を呼ぶ。** これを守れば、たいてい止まります。止まらなくなったら `Ctrl-C` を押し、`a` を押します。

輪になった道（那覇 → 浦添 → 那覇）では、これでも止まらないことがあります。直し方は[道さがしの章](16-michi.md)で学びます。

## 形で数える
数も、再帰の形で書けます。0 を `zero`、「つぎの数」を `s(…)` と書くことにします。2 は `s(s(zero))` です。

```prolog
tasu(zero, Y, Y).
tasu(s(X), Y, s(Z)) :- tasu(X, Y, Z).
```

- 0 に Y をたすと、Y
- X に Y をたして Z なら、X のつぎの数に Y をたすと、Z のつぎの数

```
?- tasu(s(s(zero)), s(zero), Z).
Z = s(s(s(zero))).
?- tasu(X, s(zero), s(s(s(zero)))).
X = s(s(zero)) .
```

2 つ目は「何に 1 をたすと 3 か」です。足し算しか書いていないのに、**引き算**もできました。向きを決めないで書くと、こういうことが起きます。本当の数の計算は、[計算の章](09-keisan.md)で学びます。

## 練習
1. `ikeru` をまねして、3 章の家族で `senzo(X, Y)`（X は Y の先祖）を書いてください
2. `ikutsu(X, Y, N)`（X から Y まで何駅かを、`s(…)` で答える）を書いてください

:::
```prolog
oya(ume, ichiro).
oya(ichiro, taro).
oya(taro, hana).

senzo(X, Y) :- oya(X, Y).
senzo(X, Y) :- oya(X, Z), senzo(Z, Y).

ikutsu(X, Y, s(zero)) :- tonari(X, Y).
ikutsu(X, Y, s(N)) :- tonari(X, Z), ikutsu(Z, Y, N).
```

```
?- senzo(ume, X).
X = ichiro ;
X = taro ;
X = hana ;
false.
?- ikutsu(tsubogawa, makishi, N).
N = s(s(s(s(zero)))) .
```
:::
