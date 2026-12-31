% やさしい Prolog 6 章 再帰
% 使い方: swipl 06-saiki.pl

tonari(tsubogawa, asahibashi).
tonari(asahibashi, kenchomae).
tonari(kenchomae, miebashi).
tonari(miebashi, makishi).

ikeru(X, Y) :- tonari(X, Y).
ikeru(X, Y) :- tonari(X, Z), ikeru(Z, Y).

tasu(zero, Y, Y).
tasu(s(X), Y, s(Z)) :- tasu(X, Y, Z).

oya(ume, ichiro).
oya(ichiro, taro).
oya(taro, hana).

senzo(X, Y) :- oya(X, Y).
senzo(X, Y) :- oya(X, Z), senzo(Z, Y).

ikutsu(X, Y, s(zero)) :- tonari(X, Y).
ikutsu(X, Y, s(N)) :- tonari(X, Z), ikutsu(Z, Y, N).
