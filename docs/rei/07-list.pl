% やさしい Prolog 7 章 リスト
% 使い方: swipl 07-list.pl

hairu(X, [X|_]).
hairu(X, [_|T]) :- hairu(X, T).

kosuu([], 0).
kosuu([_|T], N) :- kosuu(T, M), N is M + 1.

nedan(ramen, 900).
nedan(soba, 700).
nedan(curry, 850).

nedan_hyou([], []).
nedan_hyou([H|T], [N|Ns]) :- nedan(H, N), nedan_hyou(T, Ns).

yasui([], []).
yasui([H|T], [H|R]) :- nedan(H, N), N < 800, yasui(T, R).
yasui([H|T], R)     :- nedan(H, N), N >= 800, yasui(T, R).

saigo([X], X).
saigo([_|T], X) :- saigo(T, X).

nibai([], []).
nibai([H|T], [H, H|R]) :- nibai(T, R).

tonariau(X, Y, [X, Y|_]).
tonariau(X, Y, [_|T]) :- tonariau(X, Y, T).
