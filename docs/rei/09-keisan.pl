% やさしい Prolog 9 章 計算
% 使い方: swipl 09-keisan.pl

% shina(名前, 値段)
shina(ramen, 900).
shina(soba, 700).
shina(curry, 850).

kaeru(Okane, X, Otsuri) :-
    shina(X, N),
    N =< Okane,
    Otsuri is Okane - N.

goukei(0, 0).
goukei(N, S) :-
    N > 0,
    M is N - 1,
    goukei(M, T),
    S is T + N.

sankaku(Max, A, B, C) :-
    between(1, Max, C),
    between(1, C, B),
    between(1, B, A),
    A * A + B * B =:= C * C.

:- use_module(library(clpfd)).

bai(X, Y) :- Y #= X * 2.

kaijo(0, 1).
kaijo(N, F) :- N > 0, M is N - 1, kaijo(M, G), F is N * G.

saidai([H|T], M) :- saidai(T, H, M).
saidai([], M, M).
saidai([H|T], M0, M) :- M1 is max(H, M0), saidai(T, M1, M).

sosuu(N) :- N > 1, \+ warikireru(N).
warikireru(N) :- M is N - 1, between(2, M, D), N mod D =:= 0.
