:- encoding(utf8).
% =========================================================================
% Kiem tra doc lap voi van pham (KHONG nop): moi cay chuan trong derived.pl
% phai thu duoc tu cay chuan cua cau goc bang dung phep bien doi da khai bao.
% Chay tu thu muc submission/:  swipl -q -g main -t halt ../tools/check_derived.pl
% =========================================================================

main :-
    use_module(lexicon),
    use_module(corpus_seed),
    consult(derived),
    findall(Id-R, (derived(Id, P, Tr, _, Gs), parents(P, Ps), (verify(Tr, Ps, Gs) -> R = ok ; R = 'SAI')), Rs),
    forall(member(Id-R, Rs), format("~w  ~w~n", [R, Id])),
    ( memberchk(_-'SAI', Rs) -> format("CO LOI~n") ; format("TAT CA DUNG PHEP BIEN DOI~n") ).

parents(P, [G|As]) :- corpus_seed:seed(P, _, _, G), findall(A, corpus_seed:seed_alternative(P, A), As).

% Xoa moi nut con thoa Pred, roi chuan hoa np(np(un,n)) -> np(un,n)
strip(_, X, X) :- atomic(X), !.
strip(Pred, T, T2) :-
    T =.. [F|As], exclude(Pred, As, As1), maplist(strip(Pred), As1, As2), T1 =.. [F|As2],
    ( T1 = np(Inner), Inner = np(un(_), n(_)) -> T2 = Inner ; T2 = T1 ).

count_nodes(Pat, T, N) :- aggregate_all(count, sub_term(Pat, T), N).

is_neg(X) :- compound(X), X = neg(_).
is_time(X) :- X == ',' ; (compound(X), X = advp_time(_)).
is_pp(X) :- compound(X), X = pp(_, _).
is_dem(X) :- compound(X), X = dem(_).
is_adjp(X) :- compound(X), functor(X, adjp, _).

same_set(As, Bs) :- msort(As, S), msort(Bs, S).

% neg/time/dem/adjp: so cay giu nguyen; bo phan them vao thi trung voi cay goc
verify(neg, Ps, Gs) :-
    forall(member(P, Ps), count_nodes(neg(_), P, 0)),
    forall(member(G, Gs), count_nodes(neg(_), G, 1)),
    maplist(strip(is_neg), Gs, S), same_set(S, Ps),
    forall(member(G, Gs), (sub_term(VP, G), compound(VP), VP =.. [vp|Ks], nextto(neg(_), v(_), Ks))).
verify(time, Ps, Gs) :-
    forall(member(P, Ps), (P =.. [s, F|_], F \= advp_time(_))),
    forall(member(G, Gs), (G =.. [s, advp_time(_), ','|_])),
    maplist(strip(is_time), Gs, S), same_set(S, Ps).
verify(dem, Ps, Gs) :- verify_add(dem(_), is_dem, Ps, Gs).
verify(adjp, Ps, Gs) :- verify_add_adjp(Ps, Gs).
% loc: cau goc khong co PP; moi cay goc sinh dung 2 cay (PP cuoi vp, PP cuoi s)
verify(loc, Ps, Gs) :-
    forall(member(P, Ps), count_nodes(pp(_,_), P, 0)),
    length(Ps, NP), length(Gs, NG), NG =:= 2 * NP,
    forall(member(G, Gs), count_nodes(pp(_,_), G, 1)),
    maplist(strip(is_pp), Gs, S), sort(S, SS), sort(Ps, SS),
    forall(member(G, Gs), (G =.. [s|Ks], last(Ks, L), (L = pp(_,_) ; (L =.. [vp|VK], last(VK, pp(_,_)))))),
    sort(Gs, SG), length(SG, NG).
% subst: cung khung cay, dung 1 la khac, hai tu cung lop trong entry/2
verify(subst, Ps, Gs) :-
    length(Ps, N), length(Gs, N),
    forall(member(G, Gs), (member(P, Ps), subst_ok(P, G))).

subst_ok(P, G) :-
    skeleton(P, K), skeleton(G, K),
    leaves(P, LP), leaves(G, LG), diffs(LP, LG, D), D = [A-B],
    lexicon:entry(A, C), lexicon:entry(B, C), !.

skeleton(X, '_') :- atomic(X), !.
skeleton(T, K) :- T =.. [F|As], maplist(skeleton, As, Ks), K =.. [F|Ks].
leaves(X, [X]) :- atomic(X), !.
leaves(T, L) :- T =.. [_|As], maplist(leaves, As, Ls), append(Ls, L).
diffs([], [], []).
diffs([X|Xs], [X|Ys], D) :- !, diffs(Xs, Ys, D).
diffs([X|Xs], [Y|Ys], [X-Y|D]) :- diffs(Xs, Ys, D).

% dem: them dung 1 dem, nam trong NP tan ngu (ben trong vp)
verify_add(Pat, Pred, Ps, Gs) :-
    length(Ps, N), length(Gs, N),
    forall(member(G, Gs), (
        member(P, Ps), count_nodes(Pat, P, CP), count_nodes(Pat, G, CG), CG =:= CP + 1,
        strip(Pred, G, SG), strip(Pred, P, SP), SG == SP,
        vp_of(G, VG), vp_of(P, VP0), count_nodes(Pat, VG, A1), count_nodes(Pat, VP0, A0), A1 =:= A0 + 1 )).
% adjp: tuong tu nhung adjp co the co 1 hoac 2 con
verify_add_adjp(Ps, Gs) :-
    length(Ps, N), length(Gs, N),
    forall(member(G, Gs), (
        member(P, Ps), aggregate_all(count, (sub_term(X, P), compound(X), functor(X, adjp, _)), CP),
        aggregate_all(count, (sub_term(X, G), compound(X), functor(X, adjp, _)), CG), CG =:= CP + 1,
        strip(is_adjp, G, SG), strip(is_adjp, P, SP), SG == SP )).

vp_of(T, VP) :- T =.. [s|Ks], member(VP, Ks), compound(VP), functor(VP, vp, _), !.
