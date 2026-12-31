% やさしい Prolog 19 章 制約で解く
% 使い方: swipl 19-seiyaku.pl

:- use_module(library(clpfd)).

tsurukame(Atama, Ashi, Tsuru, Kame) :-
    [Tsuru, Kame] ins 0..Atama,         % 1 範囲
    Tsuru + Kame #= Atama,              % 2 決まり
    2 * Tsuru + 4 * Kame #= Ashi,
    label([Tsuru, Kame]).               % 3 さがす

hana([H, A, N, D, C, E]) :-
    L = [H, A, N, D, C, E],
    L ins 0..9,
    all_distinct(L),
    H #\= 0, D #\= 0,
    2 * (1000*H + 100*A + 10*N + A) #=
        10000*D + 1000*A + 100*N + 10*C + E,
    label(L).

jikanwari([nyumon-N, waltz-W, tango-T, rumba-R, samba-S]) :-
    L = [N, W, T, R, S],
    L ins 1..3,
    N #= 1,
    W #< T,                       % 佐藤先生。前後が決まれば、重ならない
    S #= R + 1,                   % 金城先生
    all_distinct([N, W, R]),      % 入門の人
    heya(L),
    label(L).

% 同じ時間に、2 つまで
heya(L) :- global_cardinality(L, [1-A, 2-B, 3-C]), [A, B, C] ins 0..2.

jikanwari2([nyumon-N, waltz-W, tango-T, rumba-R, samba-S]) :-
    L = [N, W, T, R, S],
    L ins 1..3,
    N #= 1,
    W #< T,
    S #= R + 1,
    N #\= W,
    heya(L),
    label(L).

kau(L, V) :-
    L = [Maikon, Ekishou, Motor, Buzzer, Led],
    L ins 0..1,
    400*Maikon + 500*Ekishou + 350*Motor + 100*Buzzer + 50*Led #=< 1000,
    V #= 7*Maikon + 8*Ekishou + 5*Motor + 2*Buzzer + 1*Led,
    once(labeling([max(V)], L)).

queen(N, Q) :-
    length(Q, N),
    Q ins 1..N,
    all_distinct(Q),
    naname(Q),
    labeling([ff], Q).

naname([]).
naname([X|T]) :- chigau(X, T, 1), naname(T).

chigau(_, [], _).
chigau(X, [Y|T], D) :- abs(X - Y) #\= D, E is D + 1, chigau(X, T, E).

kozeni([H, G, J]) :-
    [H, G, J] ins 1..15,
    H + G + J #= 15,
    100*H + 50*G + 10*J #= 500,
    label([H, G, J]).
