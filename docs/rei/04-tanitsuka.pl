% やさしい Prolog 4 章 項と単一化
% 使い方: swipl 04-tanitsuka.pl

hidari_shita(shikaku(X, Y, _, _), ten(X, Y)).
tate_no_sen(sen(ten(X, _), ten(X, _))).
seihoukei(shikaku(X, Y, X2, Y2)) :- X2 - X =:= Y2 - Y.

yoko_no_sen(sen(ten(_, Y), ten(_, Y))).
