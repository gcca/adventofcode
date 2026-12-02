:- initialization(main, main).
:- use_module(library(clpq)).
main([F, T]) :-
    read_file_to_string(F, S, []), split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    empty_assoc(E), foldl(line, Ls, E, Vs), atom_string(T, K), get_assoc(K, Vs, X-Y), format("~w,~w~n", [X, Y]).
nv(N, X, A0, A) :- (get_assoc(N, A0, X) -> A = A0 ; put_assoc(N, A0, X, A)).
line(L, A0, A) :- split_string(L, " ,", "", Ws), eq(Ws, A0, A).
eq([N, "is", "at", X, Y], A0, A) :- nv(N, P-Q, A0, A), number_string(P, X), number_string(Q, Y).
eq([N, "is", DX, DY, "from", R], A0, A) :- nv(N, X-Y, A0, A1), nv(R, U-V, A1, A),
    number_string(P, DX), number_string(Q, DY), {X = U + P, Y = V + Q}.
eq([N, "is", "between", B, "and", C], A0, A) :- nv(N, X-Y, A0, A1), nv(B, U-V, A1, A2), nv(C, P-Q, A2, A),
    {2*X = U + P, 2*Y = V + Q}.
