# 資料

## この教科書の作り方
前に作った 2 つの教科書（true-prolog の「Prolog を学ぶ」と、13 章の短い手引き）を土台に、SWI-Prolog で動くように書きなおし、章を足しました。

下の資料は、どんな内容をどの順に学ぶとよいかを考えるために調べました。文章・例・図・練習問題は、写さずに新しく書いています。川わたり・水はかり・クイーン・つるかめ算・覆面算は、昔からあるパズルです。この教科書は、下の本の著者や出版社とは関係がありません。

作った人は kaorumaemura。文章とプログラムは、AI の Claude Code といっしょに作りました。

## Ivan Bratko さんの本
**Ivan Bratko『Prolog Programming for Artificial Intelligence』第 4 版**（Pearson、英語）は、Prolog と人工知能の、代表的な教科書の 1 つです。

著者は、スロベニアのリュブリャナ大学の教授です。はじめの版は 1986 年に出ました。前の半分で Prolog の言葉を、うしろの半分で、さがし方・知識の表し方・計画・機械学習・ゲームなど、人工知能への使い方をあつかいます。この教科書の 16 章から 21 章を、もっと深く学びたい人に向いています。

見たのは、出版社などが公開している紹介と目次だけです。本文は見ていません。

- [出版社（Pearson）のページ](https://www.pearson.com/en-au/subject-catalog/p/prolog-programming-for-artificial-intelligence/P200000003804/9780321417466)
- [著者の紹介（Wikipedia、英語）](https://en.wikipedia.org/wiki/Ivan_Bratko_(computer_scientist))

## SWI-Prolog の公式の説明書（英語）
| ページ | この教科書の章 |
|---|---|
| [はじめ方](https://www.swi-prolog.org/pldoc/man?section=quickstart) | 1 |
| [カット・もし〜なら・否定](https://www.swi-prolog.org/pldoc/man?section=control) | 10・11 |
| [答えをおぼえる table](https://www.swi-prolog.org/pldoc/man?section=tabling) | 14 |
| [まちがいさがしの道具](https://www.swi-prolog.org/pldoc/man?section=debugger) | 5・15 |
| [整数の制約 clpfd](https://www.swi-prolog.org/pldoc/man?section=clpfd) | 9・19 |

## 無料で読める教科書（英語）
- [Learn Prolog Now!](https://lpn.swi-prolog.org/lpnpage.php?pageid=online)（Blackburn, Bos, Striegnitz）。はじめての人向けの 12 章。練習問題がたくさんあります
- [The Power of Prolog](https://www.metalevel.at/prolog)（Markus Triska）。意味で読むこと、止まること、制約を大切にした、新しい書き方の本です。14 章の「`false` を入れて考える」は、この本の[止まることの章](https://www.metalevel.at/prolog/termination)でくわしく学べます

## つぎに読むなら
1. この教科書の練習を、答えを見ないで、もう一度解く
2. Learn Prolog Now! で、練習をふやす
3. The Power of Prolog で、制約と、きれいな書き方を学ぶ
4. Bratko さんの本で、人工知能へ進む
