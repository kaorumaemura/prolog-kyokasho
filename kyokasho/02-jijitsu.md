# 事実と質問

Prolog のプログラムは、小さい文の集まりです。いちばん小さい文が**事実**です。

## 事実の形
ダンス教室のレッスンを書きます。

```prolog
% lesson(曜日, 種目, 先生, 何時から)
lesson(getsu, waltz, sato, 19).
lesson(getsu, rumba, kinjo, 20).
lesson(sui,   tango, sato, 19).
lesson(sui,   waltz, higa, 20).
lesson(kin,   rumba, kinjo, 19).
```

- `lesson` は**述語**（じゅつご）の名前です。「〜は〜だ」の「だ」にあたります
- かっこの中は**引数**（ひきすう）です。何番目が何かは、書く人が決めます。`%` のうしろのメモに書いておくと、あとで助かります
- 引数が 4 つなので、この述語を `lesson/4` と書きます

名前は**小文字**で始めます。大文字で始めると、つぎに出てくる変数になってしまいます。

## 変数で聞く
**大文字**で始まる名前は**変数**です。「だれか」「何か」のことです。

```
?- lesson(sui, S, T, J).
S = tango,
T = sato,
J = 19 ;
S = waltz,
T = higa,
J = 20.
```

1 つの答えで、`S` と `T` と `J` が同時に決まります。

同じ事実から、いろいろな向きに聞けます。

```
?- lesson(D, _, kinjo, _).
D = getsu ;
D = kin.
?- lesson(D, waltz, _, 20).
D = sui.
```

`_` は「何でもよい」です。答えにも出ません。

## 「かつ」で聞く
`,` は「かつ」です。「月曜と水曜の両方で教えている先生は？」と聞きます。

```
?- lesson(getsu, _, T, _), lesson(sui, _, T, _).
T = sato .
```

両方に同じ `T` を書いたのがこつです。1 つの質問の中では、**同じ名前の変数には、同じものが入ります**。

大きさをくらべる条件も、`,` でつなげます。

```
?- lesson(D, S, T, J), J >= 20.
D = getsu,
S = rumba,
T = kinjo,
J = 20 ;
D = sui,
S = waltz,
T = higa,
J = 20 .
```

## 「または」で聞く
`;` は「または」です。先に `(` と `)` でかこみます。

```
?- lesson(D, S, _, 19), ( S = waltz ; S = tango ).
D = getsu,
S = waltz ;
D = sui,
S = tango .
```

## `false` の本当の意味
```
?- lesson(do, waltz, sato, 19).
false.
```

`false` は「うそ」というより、「**書いてあることからは、そうだと言えない**」です。土曜のレッスンが本当はあっても、書いていなければ `false` になります。この考え方は、[否定の章](11-hitei.md)で大切になります。

## 練習
つぎのことを質問にしてください。

1. 金城先生（`kinjo`）が教える種目
2. ルンバのある曜日と時刻
3. 同じ曜日に、19 時と 20 時の両方のレッスンがある曜日

:::
1 では、同じ `rumba` が 2 回出ます。事実が 2 つあって、どちらからも答えられるからです。

```
?- lesson(_, S, kinjo, _).
S = rumba ;
S = rumba.
?- lesson(D, rumba, _, J).
D = getsu,
J = 20 ;
D = kin,
J = 19.
?- lesson(D, _, _, 19), lesson(D, _, _, 20).
D = getsu ;
D = sui ;
false.
```
:::
