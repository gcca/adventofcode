:- initialization(main, main).
:- dynamic t/2.
main([F]) :-
    read_file_to_string(F, S, []), split_string(S, "\n", "", Ls),
    forall((nth0(Y, Ls, L), sub_string(L, X, 1, _, "#")), assertz(t(X, Y))),
    aggregate_all(count, (t(X, Y), t(X2, Y), X2 > X, Y2 is Y + X2 - X, t(X, Y2), t(X2, Y2)), C1),
    aggregate_all(count, (t(X, Y), t(X4, Y4), DX is X4 - X, DX > 0, DY is Y4 - Y, DY >= 0,
                          X2 is X4 - DY, Y2 is Y4 + DX, t(X2, Y2),
                          X3 is X - DY, Y3 is Y + DX, t(X3, Y3)), C2),
    format("~w~n~w~n", [C1, C2]).
