:- initialization(main, main).

main([F]) :-
    read_file_to_string(F, S, []), split_string(S, "\n", "", [L1, L2, L3|_]),
    maplist([L, V]>>split_string(L, ":", " ", [_, V]), [L1, L2, L3], [Seed, P0, N0]),
    number_string(P, P0), number_string(N, N0), P2 is P + 100000000000000,
    pass(Seed, P, N, A), pass(Seed, P2, N, B), format("~s~n~s~n", [A, B]).

pass(S, P, N, Cs) :- Q is P - 1, E is Q + N - 1, findall(C, (between(Q, E, I), chr(S, I, C)), Cs).

chr(S, I, C) :- string_length(S, L), I >= L, !, D is I - L,
    G is ceiling((sqrt(8*D + 9) - 1) / 2), J is 2*G - 2 - (D - G*(G-1)//2), chr(S, J, C).

chr(S, I, C) :- I1 is I + 1, string_code(I1, S, C).
