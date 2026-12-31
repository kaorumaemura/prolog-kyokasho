% やさしい Prolog 17 章 手順のパズル
% 使い方: swipl 17-tejun.pl

% toku(+はじめ, +おわり, -手順)
toku(S, Owari, Te) :- haba([S-[]], [S], Owari, R), reverse(R, Te).

haba([S-T|_], _, Owari, R) :- S = Owari, !, R = T.
haba([S-T|Retsu], Mita, Owari, R) :-
    findall(N-[U|T],
            ( ugoki(S, U, N), \+ memberchk(N, Mita) ),
            Tsugi0),
    onaji_wo_kesu(Tsugi0, [], Tsugi),
    findall(N, member(N-_, Tsugi), Ns),
    append(Ns, Mita, Mita2),
    append(Retsu, Tsugi, Retsu2),
    haba(Retsu2, Mita2, Owari, R).

onaji_wo_kesu([], _, []).
onaji_wo_kesu([N-T|L], Aru, R) :-
    (   memberchk(N, Aru) -> R = R2
    ;   R = [N-T|R2]
    ),
    onaji_wo_kesu(L, [N|Aru], R2).

kawaru(I, J, X, Y) :-
    (   abs(I - J) =< 1 -> Y is 1 - X
    ;   Y = X
    ).

ugoki(led(L), osu(I), led(M)) :-
    length(L, K),
    between(1, K, I),
    findall(Y, ( nth1(J, L, X), kawaru(I, J, X, Y) ), M).

ugoki(mizu(_, B), mitasu(3), mizu(3, B)).
ugoki(mizu(A, _), mitasu(5), mizu(A, 5)).
ugoki(mizu(_, B), suteru(3), mizu(0, B)).
ugoki(mizu(A, _), suteru(5), mizu(A, 0)).
ugoki(mizu(A, B), utsusu(3, 5), mizu(C, D)) :-
    K is min(A, 5 - B), C is A - K, D is B + K.
ugoki(mizu(A, B), utsusu(5, 3), mizu(C, D)) :-
    K is min(B, 3 - A), C is A + K, D is B - K.

ugoki(kawa(A, W, G, C), U, S) :-
    mukou(A, B),
    (   U = hitori,  S = kawa(B, W, G, C)
    ;   U = ookami,  W = A, S = kawa(B, B, G, C)
    ;   U = yagi,    G = A, S = kawa(B, W, B, C)
    ;   U = kyabetsu, C = A, S = kawa(B, W, G, B)
    ),
    \+ abunai(S).

mukou(k, m).
mukou(m, k).

abunai(kawa(F, X, X, _)) :- F \= X.
abunai(kawa(F, _, X, X)) :- F \= X.
