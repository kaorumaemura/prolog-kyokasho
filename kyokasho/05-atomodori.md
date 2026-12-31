# 後もどり（バックトラック）

Prolog は、どうやって答えをさがしているのでしょうか。決まりは、おどろくほど少しです。

## さがし方の決まり
1. 規則や事実は、**上から下へ**ためす
2. 1 つの規則の体は、**左から右へ**進む
3. 失敗したら、**いちばん近い分かれ道**までもどって、つぎをためす。もどるとき、そのあとで決めた変数は、空にもどる

3 番を**後もどり**（バックトラック）といいます。

## 動きを見る
シャツとズボンの組み合わせをさがします。同じ色はさけます。

```prolog
shatsu(shiro).
shatsu(kuro).

zubon(kuro).
zubon(shiro).
zubon(cha).

fuku(S, Z) :- shatsu(S), zubon(Z), S \= Z.
```

ボタンを押すと、Prolog の動きを 1 歩ずつ見られます。

!step

```
?- fuku(S, Z).
S = shiro,
Z = kuro ;
S = shiro,
Z = cha ;
S = kuro,
Z = shiro ;
S = kuro,
Z = cha.
```

右にある `zubon` から先に変わりました。「いちばん近い分かれ道」にもどるからです。`zubon` がなくなると、やっと `shatsu` にもどります。

`;` を押すことは、「今の答えは気に入らない。失敗したことにして、つぎをさがして」とたのむことと同じです。

## 順番で変わるもの
体の順番を変えてみます。

```prolog
fuku2(S, Z) :- zubon(Z), shatsu(S), S \= Z.
```

```
?- fuku2(S, Z).
S = shiro,
Z = kuro ;
S = kuro,
Z = shiro ;
S = shiro,
Z = cha ;
S = kuro,
Z = cha.
```

答えの中身は同じですが、出る順番が変わりました。

順番は、手間の量も変えます。つぎの 2 つは同じ意味ですが、`kuro` のズボンが決まっているなら、2 つ目の方が少ない手間ですみます。先にしぼれるものを、先に書くからです。

```text
?- shatsu(S), zubon(Z), Z = kuro.     % 6 通りの組を作ってから、くらべる
?- Z = kuro, shatsu(S), zubon(Z).     % はじめから、黒だけをさがす
```

**しぼれる条件ほど、前に書く。** Prolog を速くする、いちばん簡単なこつです。

## 1 歩ずつ見る `trace`
`trace` と打つと、本物の動きを見られます。`?` で止まるたびに Enter を押して進みます。

```
?- trace, fuku(kuro, Z).
   Call: (13) fuku(kuro, _3426) ? creep
   Call: (14) shatsu(kuro) ? creep
   Exit: (14) shatsu(kuro) ? creep
   Call: (14) zubon(_3426) ? creep
   Exit: (14) zubon(kuro) ? creep
   Call: (14) kuro\=kuro ? creep
   Fail: (14) kuro\=kuro ? creep
   Redo: (14) zubon(_3426) ? creep
   Exit: (14) zubon(shiro) ? creep
   Call: (14) kuro\=shiro ? creep
   Exit: (14) kuro\=shiro ? creep
   Exit: (13) fuku(kuro, shiro) ? creep
Z = shiro .
```

| 言葉 | 意味 |
|---|---|
| `Call` | これから調べる |
| `Exit` | 成功した |
| `Redo` | もどってきて、つぎをさがす |
| `Fail` | 失敗した |

`Call` のあと、`kuro` と `kuro` で失敗し、`Redo` で `zubon` にもどって、`shiro` を見つけています。やめるときは `a`、`trace` を終わるときは `nodebug.` と打ちます。

## 地図を色でぬる
後もどりだけで、もうパズルが解けます。となりどうしがちがう色になるように、4 つの町を 3 色でぬります。

| 町 | となり |
|---|---|
| 那覇 | 浦添・南風原・豊見城 |
| 浦添 | 那覇 |
| 南風原 | 那覇・豊見城 |
| 豊見城 | 那覇・南風原 |

（ほかの市町村は省きました。）

```prolog
iro(aka).
iro(ao).
iro(kiiro).

chizu(Naha, Urasoe, Haebaru, Tomigusuku) :-
    iro(Naha), iro(Urasoe), Naha \= Urasoe,
    iro(Haebaru), Naha \= Haebaru,
    iro(Tomigusuku), Naha \= Tomigusuku, Haebaru \= Tomigusuku.
```

```
?- chizu(N, U, H, T).
N = aka,
U = H, H = ao,
T = kiiro ;
N = aka,
U = T, T = ao,
H = kiiro .
?- chizu(aka, ao, H, ao).
H = kiiro.
```

1 つ目の `U = H, H = ao` は、「U と H は同じで、どちらも `ao`」という書き方です。

書いたのは「となりはちがう色」という決まりだけです。ぬり方は Prolog がさがしました。

`\=` を、両方の色が決まったらすぐのところに置いたのに気づいたでしょうか。だめな組を、早いうちに捨てられます。

## 練習
1. `fuku` で「シャツは白」と決めて聞くと、答えはどの順に出るでしょうか
2. `iro(kiiro).` を消すと、`chizu` はどうなるでしょうか

:::
```
?- fuku(shiro, Z).
Z = kuro ;
Z = cha.
```

2 は `false` になります。那覇・南風原・豊見城は、どの 2 つもとなりどうしなので、2 色ではぬれません。
:::
