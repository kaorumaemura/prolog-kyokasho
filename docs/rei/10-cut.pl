% やさしい Prolog 10 章 カット
% 使い方: swipl 10-cut.pl

seiseki1(T, yuu)    :- T >= 80.
seiseki1(T, ryou)   :- T >= 60, T < 80.
seiseki1(T, fukaku) :- T < 60.

seiseki2(T, yuu)    :- T >= 80, !.
seiseki2(T, ryou)   :- T >= 60, T < 80, !.
seiseki2(T, fukaku) :- T < 60.

a(1). a(2).
b(1). b(2).

nashi(X, Y)  :- a(X), b(Y).
naka(X, Y)   :- a(X), !, b(Y).
saigo(X, Y)  :- a(X), b(Y), !.

seiseki3(T, yuu)  :- T >= 80, !.
seiseki3(T, ryou) :- T >= 60, !.
seiseki3(_, fukaku).

seiseki4(T, S) :- T >= 80, !, S = yuu.
seiseki4(T, S) :- T >= 60, !, S = ryou.
seiseki4(_, fukaku).

seiseki(T, S) :-
    (   T >= 80 -> S = yuu
    ;   T >= 60 -> S = ryou
    ;   S = fukaku
    ).

ookii(X, Y, M) :- ( X >= Y -> M = X ; M = Y ).

tasu1(X, L0, L) :- ( memberchk(X, L0) -> L = L0 ; L = [X|L0] ).
