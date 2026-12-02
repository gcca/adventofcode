:- initialization(main, main).
main([F]) :-
    read_file_to_string(F, S, []), split_string(S, "\n", "\n", Ls), maplist(number_string, Ns, Ls),
    msort(Ns, Ss), clumped(Ss, KC), transpose_pairs(KC, CK), pairs_values(CK, Ks), reverse(Ks, Rs),
    prod3(Rs, Hi), prod3(Ks, Lo), format("~w~n~w~n", [Hi, Lo]).
prod3([A,B,C|_], P) :- P is A*B*C.
