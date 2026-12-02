:- initialization(main, main).
main :- L = "bobbvyororrybbyyyyvvbrobrborrbrybvbbryryrobbryvboyvyrbrbvbyryvvrrbrrybbryryyobrrvrvrbrbyoybbrryoroyvvyyyvyyyyyybyrrrbyvroryyybyyybbybyovyvyyryrrobryvryryyyrryrooyoborvyvrvryrrrryrbrrrybryvrrryryborvrvyvryobryrroroyrryoobvyborybryyoybryoybyrororbyorrbroybbrvybryyyoryryoyrroyorvryoyvyroorrrrobrvvrobvbryyobrobbryyybrrvybrrryryybovorrbryorbrorobbrbbyoybvooyvrvrbyobrrybyyoybrrvryvobborvbrbbybvryrbbrryyyorvoyorbrbyybbyrrbyobybvvobbbrorrbvvrrybbyobvvyvoybyyryorboyybrroorrbrrrbbyvbyrrbobybryvorryoyrrvrryrrrrbbvvryyrrvybbbyybbrbyyvoyyobryybvoyyyrbyvorryyrybvbbyyovyyyoovrobrbyooryybybbrbyryrbbrybyyvyyrrbrbbbbbybyrbroyyyobyrrrbvrbrrvvbboyrbyyrvbovrrrvryyrryybryyorrvyborbbyoyoyyyrvrryyybbyrvvorybryyvbobrbyyrrybybvobbyyryoyyybbyooryrovrrvbvvrovoybyvybyryyyvyrbyyyrobrbbyrybybboyyyrryovoyybrrrroyoyoybryybryrryrrborrrvvrbobrybrvrvvyyrrvobyryyyryborryyvybobryybvrbvvyyorrryvyybrobyyyryrbbrybrbbyrryybryrrvbroryyorrryyyoyvbovoybyvbryvbyvybbrbyrborrbbvryvorrbybbrvorbbyrrovrroybyrob",
    forall(member(S, ["obbvb", "roygbv", "vbgyor", "vvvvvv", L]), (dist(S, D), writeln(D))),
    forall(member(S, ["rybryb", "vrvbvg", "groovyyoyo", "roygbvroygbvroygbv", L]), (rearranged(S, D), writeln(D))).
pos(C, P) :- nth0(P, `roygbv`, C).
flip(P, Q) :- Q is (6 - P) mod 6.
step(Q, P-D0, Q-D) :- D is D0 + (Q - P - 1) mod 6 + 1.
cost(Ps, D) :- foldl(step, Ps, 0-0, _-D).
dist(S, D) :- string_codes(S, Cs), maplist(pos, Cs, Ps), cost(Ps, D).
rearranged(S, D) :- string_codes(S, Cs), maplist(pos, Cs, Ps), maplist(flip, Ps, Ks),
    msort(Ks, Ss), maplist(flip, Ss, Qs), cost(Qs, D).
