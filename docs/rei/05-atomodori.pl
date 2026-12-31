% やさしい Prolog 5 章 後もどり（バックトラック）
% 使い方: swipl 05-atomodori.pl

shatsu(shiro).
shatsu(kuro).

zubon(kuro).
zubon(shiro).
zubon(cha).

fuku(S, Z) :- shatsu(S), zubon(Z), S \= Z.

fuku2(S, Z) :- zubon(Z), shatsu(S), S \= Z.

iro(aka).
iro(ao).
iro(kiiro).

chizu(Naha, Urasoe, Haebaru, Tomigusuku) :-
    iro(Naha), iro(Urasoe), Naha \= Urasoe,
    iro(Haebaru), Naha \= Haebaru,
    iro(Tomigusuku), Naha \= Tomigusuku, Haebaru \= Tomigusuku.
