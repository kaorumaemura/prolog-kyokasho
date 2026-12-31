% やさしい Prolog 21 章 小さな専門家
% 使い方: swipl 21-senmonka.pl

kisoku(1, denchi_gire,   [hikaranai, tester(denchi, hikui)]).
kisoku(2, led_gyaku,     [hikaranai, denki_wa_kiteiru, muki(ashi_nagai, minus)]).
kisoku(3, handa_furyou,  [hikaranai, denki_wa_kiteiru, ugokasu(tsuku)]).
kisoku(4, denki_wa_kiteiru, [tester(denchi, futsuu), switch(on)]).

naosu(denchi_gire,  "電池をかえる").
naosu(led_gyaku,    "LED の向きを逆にする").
naosu(handa_furyou, "ハンダを付けなおす").

mita(hikaranai).
mita(tester(denchi, futsuu)).
mita(switch(on)).
mita(ugokasu(tsuku)).

% wakaru(+こと, -理由)
wakaru(K, mita(K)) :- mita(K).
wakaru(K, kara(K, N, Rs)) :- kisoku(N, K, Js), wakaru_zenbu(Js, Rs).

wakaru_zenbu([], []).
wakaru_zenbu([J|Js], [R|Rs]) :- wakaru(J, R), wakaru_zenbu(Js, Rs).

setsumei(R) :- setsumei(R, 0).

setsumei(mita(K), D) :- format("~*c~w: 見た~n", [D, 0' , K]).
setsumei(kara(K, N, Rs), D) :-
    format("~*c~w: 規則 ~w から~n", [D, 0' , K, N]),
    E is D + 4,
    forall(member(R, Rs), setsumei(R, E)).

shindan :-
    (   naosu(G, Houhou), wakaru(G, R)
    ->  format("~w~n理由~n", [Houhou]), setsumei(R)
    ;   format("分かりません~n")
    ).

:- dynamic oya/2, sofubo/2.

oya(ume, ichiro).
oya(ichiro, taro).
sofubo(X, Z) :- oya(X, Y), oya(Y, Z).

ugokasu(true) :- !.
ugokasu((A, B)) :- !, ugokasu(A), ugokasu(B).
ugokasu(G) :- clause(G, Karada), ugokasu(Karada).

kazoeru(true, 0) :- !.
kazoeru((A, B), N) :- !, kazoeru(A, X), kazoeru(B, Y), N is X + Y.
kazoeru(G, N) :- clause(G, K), kazoeru(K, M), N is M + 1.
