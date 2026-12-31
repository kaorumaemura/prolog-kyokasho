% やさしい Prolog 12 章 答えを集める
% 使い方: swipl 12-atsumeru.pl

% kaimono(日, 品物, 値段)
kaimono(1, kome, 2400).
kaimono(1, sakana, 600).
kaimono(3, kome, 2500).
kaimono(3, tamago, 300).
kaimono(5, sakana, 800).

goukei(S, G) :-
    setof(X, D^N^kaimono(D, X, N), Ss),
    member(S, Ss),
    aggregate_all(sum(N), kaimono(_, S, N), G).

zeikomi(X, Y) :- Y is X * 108 // 100.
yasui(N) :- N < 1000.

ranking(L) :-
    findall(G-S, goukei(S, G), L0),
    sort(1, @>=, L0, L).
