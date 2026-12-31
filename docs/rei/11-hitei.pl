% やさしい Prolog 11 章 否定
% 使い方: swipl 11-hitei.pl

hito(taro).
hito(hanako).
hito(ken).

odoreru(taro, waltz).
odoreru(taro, rumba).
odoreru(hanako, waltz).

minna(A, B) :- \+ ( odoreru(X, A), \+ odoreru(X, B) ).

yasumi(getsu, kaikan).        % 会館は、月曜が休み
rinji(getsu, kaikan).         % でも今週の月曜は、特別に開く

aiteiru(D, Basho) :- member(D, [getsu, ka, sui]), rinji(D, Basho).
aiteiru(D, Basho) :- member(D, [getsu, ka, sui]), \+ rinji(D, Basho), \+ yasumi(D, Basho).

hitotsu_dake(X) :- odoreru(X, S), \+ ( odoreru(X, T), T \= S ).

nozoku([], _, []).
nozoku([H|T], B, C) :- memberchk(H, B), nozoku(T, B, C).
nozoku([H|T], B, [H|C]) :- \+ memberchk(H, B), nozoku(T, B, C).
