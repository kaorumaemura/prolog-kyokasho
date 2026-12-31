% やさしい Prolog 14 章 意味と動き
% 使い方: swipl 14-imi.pl

oya(ume, ichiro).
oya(ichiro, taro).
oya(taro, hana).

s1(X, Y) :- oya(X, Y).
s1(X, Y) :- oya(X, Z), s1(Z, Y).

s2(X, Y) :- oya(X, Z), s2(Z, Y).
s2(X, Y) :- oya(X, Y).

s3(X, Y) :- oya(X, Y).
s3(X, Y) :- s3(X, Z), oya(Z, Y).

s4(X, Y) :- s4(X, Z), oya(Z, Y).
s4(X, Y) :- oya(X, Y).

:- table s5/2.

s5(X, Y) :- s5(X, Z), oya(Z, Y).
s5(X, Y) :- oya(X, Y).

fib(0, 0).
fib(1, 1).
fib(N, F) :- N > 1, A is N - 1, B is N - 2, fib(A, X), fib(B, Y), F is X + Y.

:- table fibt/2.
fibt(0, 0).
fibt(1, 1).
fibt(N, F) :- N > 1, A is N - 1, B is N - 2, fibt(A, X), fibt(B, Y), F is X + Y.

kaisuu(G, N) :-
    statistics(inferences, A), once(G), statistics(inferences, B),
    N is B - A.

gusuu(0).
gusuu(N) :- N > 0, M is N - 2, gusuu(M).
