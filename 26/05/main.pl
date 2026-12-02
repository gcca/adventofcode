:- initialization(main, main).
main :- forall(member(T, ["[9] [*9] [/2] [1->9] [oct] [bksp]",
                          "[1->9] [5] [/3] [0->1] [oct] [9] [*7] [bksp] [*9]"]),
               (run(T, 3, inf, A), run(T, 1000000, 10000, B), format("~w ~w~n", [A, B]))).
run(T, N, Lim, Sum) :- split_string(T, " ", "[]", Ops), grow(Ops, Lim, N, [0], [0], S), sum_list(S, Sum).
grow(_, _, 0, S, _, S) :- !.
grow(_, _, _, S, [], S) :- !.
grow(Ops, Lim, N, Seen, Front, S) :-
    findall(W, (member(V, Front), member(O, Ops), ap(O, V, W), (Lim == inf -> true ; W < Lim)), Ws), sort(Ws, Ws1),
    ord_subtract(Ws1, Seen, New), ord_union(Seen, New, Seen1), N1 is N - 1,
    grow(Ops, Lim, N1, Seen1, New, S).
ap("bksp", V, W) :- !, W is V // 10.
ap("oct", V, W) :- !, format(atom(A), "~8r", [V]), atom_number(A, W).
ap(T, V, W) :- string_concat("*", N, T), !, number_string(K, N), W is V * K.
ap(T, V, W) :- string_concat("/", N, T), !, number_string(K, N), W is V // K.
ap(T, V, W) :- split_string(T, "-", ">", [A, B]), !, string_code(1, A, AC), string_codes(B, BC),
    number_codes(V, Cs), maplist([C, R]>>(C == AC -> R = BC ; R = [C]), Cs, Rs),
    append(Rs, Ws), number_codes(W, Ws).
ap(T, V, W) :- atomic_list_concat([V, T], A), atom_number(A, W).
