% やさしい Prolog 3 章 規則
% 使い方: swipl 03-kisoku.pl

oya(ume, ichiro).
oya(ume, natsu).
oya(ichiro, taro).
oya(ichiro, yuki).
oya(natsu, ken).
oya(taro, hana).

sofubo(X, Z) :- oya(X, Y), oya(Y, Z).

kyodai0(X, Y) :- oya(P, X), oya(P, Y).
kyodai(X, Y)  :- oya(P, X), oya(P, Y), X \= Y.

otona(ume).
otona(ichiro).
otona(natsu).
otona(taro).

kodomo(yuki).
kodomo(ken).
kodomo(hana).

ryokin(X, 1000) :- otona(X).
ryokin(X, 500)  :- kodomo(X).

oji_oba(X, Y) :- kyodai(X, P), oya(P, Y).
itoko(X, Y)   :- oya(P, X), oya(Q, Y), kyodai(P, Q).

mago(X, Y) :- sofubo(Y, X).
kodomo_iru(X) :- oya(X, _).
hitorikko(X) :- oya(_, X), \+ kyodai(X, _).
