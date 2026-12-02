:- initialization(main, main).
main([F]) :-
    read_file_to_string(F, S, []), split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    foldl([L, A0, A]>>(bar(L, B), A is A0 + B), Ls, 0, T), atomic_list_concat(Ls, One),
    bar(One, O), format("~w~n~w~n", [T, O]).
bar(S, N) :- string_codes(S, Cs), T =.. [c|Cs], length(Cs, L),
    once((between(1, L, N), (N =:= L ; \+ (between(1, N, I), \+ col(T, L, N, I, _))))).
col(T, L, N, I, C) :- I > L -> true ; arg(I, T, X), (X =:= 0'? -> true ; X = C), J is I + N, col(T, L, N, J, C).
