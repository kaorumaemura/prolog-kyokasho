% やさしい Prolog 8 章 リストの道具
% 使い方: swipl 08-list-dougu.pl

tsunagu([], L, L).
tsunagu([H|T], L, [H|R]) :- tsunagu(T, L, R).

gyaku1([], []).
gyaku1([H|T], R) :- gyaku1(T, S), append(S, [H], R).

gyaku(L, R) :- gyaku(L, [], R).

gyaku([], R, R).
gyaku([H|T], Tame, R) :- gyaku(T, [H|Tame], R).

kaisuu(G, N) :-
    statistics(inferences, A),
    call(G),
    statistics(inferences, B),
    N is B - A.

mannaka(L, X) :- append([_|_], [X, _|_], L).

kaibun(L) :- reverse(L, L).

goukei(L, S) :- goukei(L, 0, S).
goukei([], S, S).
goukei([H|T], S0, S) :- S1 is S0 + H, goukei(T, S1, S).
