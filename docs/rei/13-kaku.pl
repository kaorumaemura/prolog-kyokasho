% やさしい Prolog 13 章 おぼえる・書き出す
% 使い方: swipl 13-kaku.pl

:- dynamic zaiko/2.

zaiko(teikou, 20).
zaiko(led, 5).

ireru(B, N) :-
    (   retract(zaiko(B, K)) -> true ; K = 0 ),
    K1 is K + N,
    assertz(zaiko(B, K1)).

dasu(B, N) :-
    zaiko(B, K),
    (   K >= N
    ->  M is -N, ireru(B, M)
    ;   throw(tarinai(B, K))
    ).

hyou :-
    format("~w~t~12|~t~w~18|~n", [buhin, kosuu]),
    forall(zaiko(B, N), format("~w~t~12|~t~d~18|~n", [B, N])).

hozon(F) :-
    setup_call_cleanup(
        open(F, write, S),
        forall(zaiko(B, N), format(S, "~q.~n", [zaiko(B, N)])),
        close(S)).

yomu(F) :-
    retractall(zaiko(_, _)),
    read_file_to_terms(F, L, []),
    maplist(assertz, L).

sukunai(N) :-
    forall(( zaiko(B, K), K < N ), format("~w はあと ~w 個~n", [B, K])).

kesu(B) :-
    (   retract(zaiko(B, _)) -> true
    ;   format("~w はありません~n", [B])
    ).
