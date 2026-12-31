# 文を読む

文の形を規則で書くと、それがそのまま、文を読むプログラムになります。`-->` という書き方を使います。**DCG**（文法の規則）といいます。

## 命令の文を読む
LED を動かす命令を、単語のリストで表します。`[aka, wo, tsukete]` は「赤をつけて」です。

```prolog
meirei --> iro, [wo], dousa.

iro --> [aka].
iro --> [ao].
iro --> [midori].

dousa --> [tsukete].
dousa --> [keshite].
```

「命令は、色と『を』と動作でできている」と読みます。`[wo]` は、その単語そのものです。

```
?- phrase(meirei, [aka, wo, tsukete]).
true.
?- phrase(meirei, [aka, tsukete]).
false.
?- phrase(meirei, L).
L = [aka, wo, tsukete] ;
L = [aka, wo, keshite] .
```

`phrase(形, リスト)` で、リストがその形かどうかを調べます。3 つ目では、逆に、**文を作らせました**。

## 意味を取り出す
引数を付けると、読んだ文の意味を持ち帰れます。

```prolog
meirei(M) --> mono(X), [wo], suru(X, M).
meirei(ato(A, B)) --> mono(X), [wo], suru(X, A), [sorekara], meirei(B).

mono(X) --> [X], { led(X) }.
mono(zenbu) --> [zenbu].

suru(X, on(X))  --> [tsukete].
suru(X, off(X)) --> [keshite].
suru(X, tenmetsu(X, N)) --> [N], { integer(N) }, [kai, tenmetsu].

led(aka).
led(ao).
led(midori).
```

`{ … }` の中は、ふつうの Prolog です。単語を読まずに、条件だけを調べます。

```
?- phrase(meirei(M), [aka, wo, 3, kai, tenmetsu]).
M = tenmetsu(aka, 3) .
?- phrase(meirei(M), [zenbu, wo, keshite, sorekara, ao, wo, tsukete]).
M = ato(off(zenbu), on(ao)) .
?- phrase(meirei(M), [kiiro, wo, tsukete]).
false.
```

`on(aka)` のような項になれば、あとは、それを見て動くプログラムを書くだけです。

## 式を読んで計算する
今度は、文字の並び `"12+3*4"` を読みます。かけ算とわり算を、先に計算します。

```prolog
:- use_module(library(dcg/basics)).

shiki(V) --> kou(A), shiki_tsuzuki(A, V).

shiki_tsuzuki(A, V) --> "+", !, kou(B), { C is A + B }, shiki_tsuzuki(C, V).
shiki_tsuzuki(A, V) --> "-", !, kou(B), { C is A - B }, shiki_tsuzuki(C, V).
shiki_tsuzuki(V, V) --> [].

kou(V) --> atai(A), kou_tsuzuki(A, V).

kou_tsuzuki(A, V) --> "*", !, atai(B), { C is A * B }, kou_tsuzuki(C, V).
kou_tsuzuki(A, V) --> "/", !, atai(B), { C is A / B }, kou_tsuzuki(C, V).
kou_tsuzuki(V, V) --> [].

atai(V) --> "(", !, shiki(V), ")".
atai(V) --> integer(V).

keisan(Moji, V) :- string_codes(Moji, L), phrase(shiki(V), L).
```

```
?- keisan("12+3*4", V).
V = 24.
?- keisan("(12+3)*4", V).
V = 60.
?- keisan("10-3-2", V).
V = 5.
?- keisan("10-", V).
false.
```

- `integer(V)` は、`dcg/basics` にある、整数を読む部品です
- 「ここまでの答え」を A に持って進むので、`10-3-2` は左から計算されて 5 になります
- かっこの中は `shiki` にもどるので、何重でも読めます

## しくみ
`-->` は、読みこむときに、ふつうの規則に書きかえられます。引数が 2 つふえます。「**読む前の残り**」と「**読んだあとの残り**」です。

```text
meirei --> iro, [wo], dousa.

meirei(S0, S) :- iro(S0, S1), S1 = [wo|S2], dousa(S2, S).
```

`iro` が読んだ残りを `[wo]` に、その残りを `dousa` にわたします。つなぎなおす `append` がいらないので、速く動きます。

## 練習
1. 「1 時間 30 分」を分にします。`[1, jikan, 30, pun]` を読んで 90 を返す `jikan(M)` を書いてください。`[2, jikan]` や `[45, pun]` も読めるようにします
2. `keisan` に、余り `%` を足してください

:::
2 は、`kou_tsuzuki` に 1 行足します。`"*"` の行のすぐ下に書きます。

```text
kou_tsuzuki(A, V) --> "%", !, atai(B), { C is A mod B }, kou_tsuzuki(C, V).
```

1 は、つぎのとおりです。

```prolog
jikan(M) --> kazu(H), [jikan], kazu(P), [pun], { M is H * 60 + P }.
jikan(M) --> kazu(H), [jikan], { M is H * 60 }.
jikan(M) --> kazu(M), [pun].

kazu(N) --> [N], { integer(N) }.
```

```
?- phrase(jikan(M), [1, jikan, 30, pun]).
M = 90 .
?- phrase(jikan(M), [2, jikan]).
M = 120 .
```
:::
