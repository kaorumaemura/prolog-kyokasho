% やさしい Prolog 20 章 文を読む
% 使い方: swipl 20-bun.pl

meirei --> iro, [wo], dousa.

iro --> [aka].
iro --> [ao].
iro --> [midori].

dousa --> [tsukete].
dousa --> [keshite].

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

jikan(M) --> kazu(H), [jikan], kazu(P), [pun], { M is H * 60 + P }.
jikan(M) --> kazu(H), [jikan], { M is H * 60 }.
jikan(M) --> kazu(M), [pun].

kazu(N) --> [N], { integer(N) }.
