% やさしい Prolog 15 章 まちがいを見つける
% 使い方: swipl 15-machigai.pl

nedan(ramen, 900).
nedan(soba, 700).

goukei(A, B, G) :- nedan(A, X), nedan(B, Y), G is X + Y.

suki(taro, ramen).
suki(hanako, soba).

isshoni(X, Y, H) :- suki(X, H), suki(Y, H), nedan(H, N), N < 800.

yasui(H) :-
    nedan(H, N),
    format("調べる: ~w ~w 円~n", [H, N]),
    N < 800.

harau(H, G) :- nedan(H, N), N < 800, G is N * 9 // 10.

tesuto(goukei(ramen, soba, 1600)).
tesuto(nedan(soba, 700)).
tesuto(\+ nedan(sushi, _)).
tesuto(goukei(soba, soba, 1500)).

shiken :-
    forall(tesuto(G),
           (   catch(G, _, fail)
           ->  format("OK  ~w~n", [G])
           ;   format("NG  ~w~n", [G])
           )).

nagasa([], 0).
nagasa([_|T], N) :- nagasa(T, M), N is M + 1.

saigo([X], X).
saigo([_|T], X) :- saigo(T, X).
