% やさしい Prolog 18 章 作ってためす
% 使い方: swipl 18-tamesu.pl

erabu([], _).
erabu([X|Xs], L) :- select(X, L, R), erabu(Xs, R).

kotae1([H, A, N, D, C, E]) :-
    erabu([H, A, N, D, C, E], [0,1,2,3,4,5,6,7,8,9]),
    H > 0, D > 0,
    2 * (1000*H + 100*A + 10*N + A) =:=
        10000*D + 1000*A + 100*N + 10*C + E.

kotae2([H, A, N, D, C, E]) :-
    L0 = [0,1,2,3,4,5,6,7,8,9],
    select(A, L0, L1),
    E is (A + A) mod 10, K1 is (A + A) // 10,
    select(E, L1, L2),
    select(N, L2, L3),
    C is (N + N + K1) mod 10, K2 is (N + N + K1) // 10,
    select(C, L3, L4),
    N =:= (A + A + K2) mod 10, K3 is (A + A + K2) // 10,
    select(H, L4, L5), H > 0,
    A =:= (H + H + K3) mod 10,
    D is (H + H + K3) // 10, D > 0,
    select(D, L5, _).

kaisuu(G, N) :-
    statistics(inferences, A), once(G), statistics(inferences, B),
    N is B - A.

queen(N, Q) :- numlist(1, N, L), oku(L, [], Q).

oku([], Q, Q).
oku(L, Oita, Q) :-
    select(X, L, R),
    anzen(X, 1, Oita),
    oku(R, [X|Oita], Q).

anzen(_, _, []).
anzen(X, D, [Y|T]) :- abs(X - Y) =\= D, E is D + 1, anzen(X, E, T).

% h(名前, 種目) を、月火水木の順に並べる
nazo(L) :-
    L = [_, _, h(_, rumba), _],
    tonari(h(_, waltz), h(uehara, samba), L),
    mae(h(oshiro, _), h(_, tango), L),
    member(h(miyazato, S), L), S \= waltz,
    member(h(aoki, _), L),
    member(h(oshiro, O), L), O \= waltz.

tonari(X, Y, L) :- append(_, [X, Y|_], L).
mae(X, Y, L) :- append(_, [X|T], L), member(Y, T).

tako([T, A, K, O, W]) :-
    erabu([T, A, K, O, W], [0,1,2,3,4,5,6,7,8,9]),
    T > 0, K > 0,
    2 * (1000*T + 100*A + 10*K + O) =:= 1000*K + 100*A + 10*W + A.

kakezan(X, C, Y) :-
    erabu([A, B, C, D, E, F], [1,2,3,4,5,6]),
    X is 10*A + B, Y is 100*D + 10*E + F,
    X * C =:= Y.
