:- initialization(main, main).
:- use_module(library(clpfd)).
:- dynamic e/2, da/2, db/2, pos/2.
main([F]) :-
    read_file_to_string(F, S, []), split_string(S, "\n", "", Ls),
    forall((member(L, Ls), split_string(L, "-,", "", [K|Ns]), member(N, Ns)),
           (number_string(A, K), number_string(B, N), assertz(e(A, B)), assertz(e(B, A)))),
    setof(K, N^e(K, N), Ks), peel(Ks, M), writeln(M),
    layout, locate([47-30, 29-59, 56-35], 2026, X-Y), format("~w,~w~n", [X, Y]).
peel([M], M) :- !.
peel(A, M) :- include([K]>>(aggregate_all(count, (e(K, N), ord_memberchk(N, A)), C), C >= 4), A, A1), peel(A1, M).
corner(K) :- e(K, _), aggregate_all(count, e(K, _), 2).
bfs(P, S) :- lvl(P, [S], [S], 0).
lvl(_, [], _, _) :- !.
lvl(P, F, Seen, D) :- forall(member(K, F), (G =.. [P, K, D], assertz(G))),
    setof(N, K^(member(K, F), e(K, N)), Ns), ord_subtract(Ns, Seen, New),
    ord_union(Seen, New, Seen1), D1 is D + 1, lvl(P, New, Seen1, D1).
layout :- once(corner(A)), bfs(da, A), aggregate_all(max(D), da(_, D), Max), Side is Max // 2,
    once((corner(B), da(B, Side))), bfs(db, B),
    forall(da(K, D), (db(K, E), R is (D + E - Side) // 2, C is D - R, assertz(pos(K, R-C)))).
sym([1,0,0,1]). sym([0,-1,1,0]). sym([-1,0,0,-1]). sym([0,1,-1,0]).
sym([1,0,0,-1]). sym([-1,0,0,1]). sym([0,1,1,0]). sym([0,-1,-1,0]).
tf([A,B,C,D], O1-O2, K, X1-Y1) :- pos(K, X-Y), X1 #= A*X + B*Y + O1, Y1 #= C*X + D*Y + O2.
locate([T1, T2, T3], Id, R) :- sym(M), tf(M, O, 1, T1), tf(M, O, 2, T2), tf(M, O, 3, T3), !, tf(M, O, Id, R).
