% やさしい Prolog 16 章 道さがし
% 使い方: swipl 16-michi.pl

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

kita(Y, Y, [Y]).
kita(X, Y, [X|P]) :- michi(X, Z), kita(Z, Y, P).

tsunagari(X, Y) :- michi(X, Y).
tsunagari(X, Y) :- michi(Y, X).

iku(X, Y, P) :- iku(X, Y, [X], R), reverse(R, P).

iku(Y, Y, Toutta, Toutta).
iku(X, Y, Toutta, P) :-
    tsunagari(X, Z),
    \+ memberchk(Z, Toutta),
    iku(Z, Y, [Z|Toutta], P).

chikai(X, Y, P) :- length(P, _), iku(X, Y, P).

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

sakeru(X, Y, Z, P) :- iku(X, Y, P), \+ memberchk(Z, P).

ichiban_nagai(X, Y, N, P) :-
    aggregate_all(max(M, Q), ( iku(X, Y, Q), length(Q, M) ), max(N, P)).
