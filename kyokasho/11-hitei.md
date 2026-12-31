# 否定

「〜でない」は、`\+` と書きます。便利ですが、ふつうの言葉の「〜でない」とは、少しちがいます。

## 「見つからない」という意味
```prolog
hito(taro).
hito(hanako).
hito(ken).

odoreru(taro, waltz).
odoreru(taro, rumba).
odoreru(hanako, waltz).
```

```
?- \+ odoreru(ken, waltz).
true.
?- \+ odoreru(taro, waltz).
false.
```

`\+ G` は、G をためしてみて、**答えが 1 つも見つからなければ成功**します。1 つでも見つかれば失敗です。

「健はワルツをおどれない」と書いてあるわけではありません。「おどれると言える材料がない」だけです。書いてないことは、ないとみなす。これを**閉世界仮説**（へいせかいかせつ）といいます。

電車の時刻表を思い出してください。10 時 7 分の電車が書いてなければ、「その電車はない」と読みます。時刻表は全部書いてあるはずだからです。`\+` を使ってよいのは、こういうときです。

## 順番で答えが変わる
「まだ何もおどれない人」をさがします。

```
?- hito(X), \+ odoreru(X, _).
X = ken.
?- \+ odoreru(X, _), hito(X).
false.
```

順番を変えただけで、答えが変わりました。

- 1 つ目: X を 1 人に決めてから、「**その人が**おどれるものはないか」を調べる
- 2 つ目: X がまだ空なので、「**だれかが**何かをおどれるか」を調べる。おどれる人がいるので、失敗する

`\+` は、変数に中身を入れません。だから「おどれない X」を**さがす**ことはできず、**調べる**ことだけができます。

**`\+` の中の変数は、先に決めておく。** これがいちばん大切な決まりです。（`_` のように、その場かぎりで「何でも」という意味のものは、そのままで大丈夫です。）

## 「ちがう」にも、順番がある
`\=` は「同じ形にできない」という意味で、これも `\+` の仲間です。

```
?- X \= taro, X = hanako.
false.
?- X = hanako, X \= taro.
X = hanako.
?- dif(X, taro), X = hanako.
X = hanako.
```

1 つ目では、X がまだ空です。空の変数は何とでも合うので、「ちがう」とは言えず、失敗しました。

`dif(X, Y)` なら、順番を気にしなくてすみます。「この先、同じになってはいけない」とおぼえておいて、決まったときに調べてくれます。

## 「全部」を言う
「全部のワルツの人が、ルンバもおどれるか」は、「ワルツをおどれるのに、ルンバをおどれない人は、**いない**」と言いかえます。

```prolog
minna(A, B) :- \+ ( odoreru(X, A), \+ odoreru(X, B) ).
```

```
?- minna(waltz, rumba).
false.
?- minna(rumba, waltz).
true.
```

2 重の否定は読みにくいので、`forall(A, B)`（A である全部で、B が成り立つ）が用意されています。

```
?- forall(odoreru(X, rumba), odoreru(X, waltz)).
true.
?- forall(odoreru(X, salsa), odoreru(X, waltz)).
true.
```

2 つ目は、サルサをおどれる人が 1 人もいないのに `true` です。「反対の例が見つからない」からです。

## ふだんは〜、でも例外は〜
否定を使うと、「ふつうはこう。ただし、例外はちがう」が書けます。

```prolog
yasumi(getsu, kaikan).        % 会館は、月曜が休み
rinji(getsu, kaikan).         % でも今週の月曜は、特別に開く

aiteiru(D, Basho) :- member(D, [getsu, ka, sui]), rinji(D, Basho).
aiteiru(D, Basho) :- member(D, [getsu, ka, sui]), \+ rinji(D, Basho), \+ yasumi(D, Basho).
```

```
?- findall(D, aiteiru(D, kaikan), L).
L = [getsu, ka, sui].
```

例外を事実で足すだけで、答えが変わります。規則は書きかえていません。

## 練習
1. `hitotsu_dake(X)`（1 つの種目だけをおどれる人）を書いてください
2. リスト A にあって、リスト B にないものを集める `nozoku(A, B, C)` を書いてください

:::
```prolog
hitotsu_dake(X) :- odoreru(X, S), \+ ( odoreru(X, T), T \= S ).

nozoku([], _, []).
nozoku([H|T], B, C) :- memberchk(H, B), nozoku(T, B, C).
nozoku([H|T], B, [H|C]) :- \+ memberchk(H, B), nozoku(T, B, C).
```

```
?- hitotsu_dake(X).
X = hanako.
?- nozoku([1, 2, 3, 4], [2, 4], C).
C = [1, 3] .
```

`T \= S` を呼ぶときには、T も S も、もう決まっています。
:::
