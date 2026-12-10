:- encoding(utf8).
% =========================================================================
% Cong cu doi chieu cua nhom (KHONG nop). Chay tu thu muc submission/:
%   swipl -q -g main -t halt ../tools/eval.pl
% Xuat ../results/per_sentence.csv va ../results/checks.txt
% Moi so lieu deu tai lap duoc bang truy van Muc 4.2 cua de:
%   findall(T, phrase(s(T), Tokens), Ts), length(Ts, N)   va   phrase(s(Gold), Tokens)
% =========================================================================

main :-
    consult(grammar),
    use_module(corpus_seed),
    consult(derived),
    consult(tests),
    findall(R, row(R), Rows),
    write_csv('../results/per_sentence.csv', Rows),
    setup_call_cleanup(open('../results/checks.txt', write, S, [encoding(utf8)]),
                       run_checks(S, Rows), close(S)),
    print_summary(Rows).

% --- Muc doi chieu ------------------------------------------------------
item(seed, Id, Toks, Gs, Meta) :-
    corpus_seed:seed(Id, Hs, Toks, G),
    findall(A, corpus_seed:seed_alternative(Id, A), As), Gs = [G|As],
    atomic_list_concat(Hs, ',', Meta).
item(derived, Id, Toks, Gs, Meta) :-
    derived(Id, P, Tr, Toks, Gs),
    format(atom(Meta), '~w,~w', [Tr, P]).
item(tests, Id, Toks, Gs, Meta) :-
    test_case(Id, Toks, Gs),
    ( Gs == [] -> Meta = reject ; Gs = [_,_|_] -> Meta = ambiguous ; Meta = control ).

row(row(Set, Id, Toks, K, N, M, Miss, Extra, Dups, Ok, Meta)) :-
    item(Set, Id, Toks, Gs, Meta),
    findall(T, phrase(s(T), Toks), Ts),
    length(Ts, N), length(Gs, K),
    include([G]>>once(phrase(s(G), Toks)), Gs, Ms), length(Ms, M),
    sort(Ts, U), length(U, NU), Dups is N - NU,
    Miss is K - M, Extra is N - M,
    ( Miss =:= 0, Extra =:= 0 -> Ok = yes ; Ok = no ).

% --- Xuat CSV (token noi bang '|') ----------------------------------------
write_csv(File, Rows) :-
    setup_call_cleanup(open(File, write, S, [encoding(utf8)]),
        ( format(S, "set;id;tokens;expected;returned;matched;missing;extra;duplicates;ok;meta~n", []),
          forall(member(row(Set,Id,Toks,K,N,M,Mi,Ex,D,Ok,Meta), Rows),
                 ( atomic_list_concat(Toks, '|', TA),
                   format(S, "~w;~w;~w;~w;~w;~w;~w;~w;~w;~w;~w~n", [Set,Id,TA,K,N,M,Mi,Ex,D,Ok,Meta]) )) ),
        close(S)).

% --- Kiem tra du lieu -----------------------------------------------------
leaves(X, [X]) :- atomic(X), !.
leaves(T, L) :- T =.. [_|As], maplist(leaves, As, Ls), append(Ls, L).
labels(X, []) :- atomic(X), !.
labels(T, [F|L]) :- T =.. [F|As], maplist(labels, As, Ls), append(Ls, L).
ok_label(F) :- memberchk(F, [s,np,vp,pp,advp,advp_time,adjp,det,dem,pn,n,un,v,adv,neg,adj,cd,p]).

check(S, Name, Goal) :-
    ( catch(Goal, E, (print_message(error, E), fail)) -> R = 'PASS' ; R = 'FAIL' ),
    format(S, "~w  ~w~n", [R, Name]), format("~w  ~w~n", [R, Name]).

all_items(L) :- findall(Set-Id-Toks-Gs, item(Set, Id, Toks, Gs, _), L).

run_checks(S, Rows) :-
    all_items(Items),
    check(S, 'Chuoi la cua moi cay chuan = Tokens',
          forall(member(_-_-Toks-Gs, Items), forall(member(G, Gs), leaves(G, Toks)))),
    check(S, 'Moi token co trong entry/2 (tru dau phay)',
          forall(member(_-_-Toks-_, Items), forall(member(W, Toks), (W == ',' ; lexicon:entry(W, _))))),
    check(S, 'Moi nhan cay thuoc tap nhan cho phep',
          forall(member(_-_-_-Gs, Items), forall(member(G, Gs), (labels(G, Ls), forall(member(F, Ls), ok_label(F)))))),
    check(S, 'Moi cap un-n trong cay co trong unit_for/2',
          forall(member(_-_-_-Gs, Items), forall(member(G, Gs), forall(sub_term(np(un(U), n(N)), G), lexicon:unit_for(U, N))))),
    check(S, 'Khong co cay chuan trung lap trong cung mot muc',
          forall(member(_-_-_-Gs, Items), (msort(Gs, SG), sort(Gs, SG2), length(SG, L1), length(SG2, L2), L1 =:= L2))),
    check(S, 'Id derived duy nhat',
          (findall(Id, derived(Id,_,_,_,_), Ids), length(Ids, A), sort(Ids, SI), length(SI, B), A =:= B)),
    check(S, 'Id test_case duy nhat',
          (findall(Id, test_case(Id,_,_), Ids2), length(Ids2, A2), sort(Ids2, SI2), length(SI2, B2), A2 =:= B2)),
    check(S, 'ParentId cua derived ton tai trong corpus_seed',
          forall(derived(_, P, _, _, _), corpus_seed:seed(P, _, _, _))),
    check(S, 'Transform thuoc {subst,neg,time,loc,dem,adjp}',
          forall(derived(_, _, Tr, _, _), memberchk(Tr, [subst,neg,time,loc,dem,adjp]))),
    check(S, 'derived >= 18 ban ghi (khong tinh s16_neg, s03_loc)',
          (aggregate_all(count, (derived(Id3,_,_,_,_), \+ memberchk(Id3, ['s16_neg','s03_loc'])), C3), C3 >= 18)),
    check(S, 'Moi phep bien doi >= 3 cau goc khac nhau',
          forall(member(Tr, [subst,neg,time,loc,dem,adjp]),
                 (findall(P, (derived(Id4,P,Tr,_,_), \+ memberchk(Id4, ['s16_neg','s03_loc'])), Ps), sort(Ps, SPs), length(SPs, NP), NP >= 3))),
    check(S, 'tests: >= 3 cau mo ho (>= 2 cay ky vong)',
          (aggregate_all(count, test_case(_,_,[_,_|_]), CA), CA >= 3)),
    check(S, 'tests: >= 3 chuoi bi bac bo, moi chuoi co cau doi chung dung ngay sau',
          (findall(Id5, test_case(Id5,_,[]), Rej), length(Rej, NR), NR >= 3,
           findall(Id6, test_case(Id6,_,_), Order),
           forall(member(R, Rej), (nextto(R, Nx, Order), test_case(Nx, _, [_|_]))))),
    check(S, 'Moi cau dat (thieu = 0, thua = 0)',
          forall(member(row(_,_,_,_,_,_,_,_,_,Ok,_), Rows), Ok == yes)),
    check(S, 'Khong co mo ho gia (cay trung trong ket qua findall)',
          forall(member(row(_,_,_,_,_,_,_,_,D,_,_), Rows), D =:= 0)).

% --- Tom tat ra man hinh ---------------------------------------------------
print_summary(Rows) :-
    forall(member(Set, [seed, derived, tests]),
           ( aggregate_all(count, member(row(Set,_,_,_,_,_,_,_,_,_,_), Rows), C),
             aggregate_all(count, member(row(Set,_,_,_,_,_,_,_,_,yes,_), Rows), P),
             format("~w: ~w/~w dat~n", [Set, P, C]) )),
    forall(( member(row(Set,Id,_,K,N,M,Mi,Ex,D,no,_), Rows) ),
           format("  KHONG DAT ~w ~w: K=~w N=~w M=~w thieu=~w thua=~w trung=~w~n", [Set,Id,K,N,M,Mi,Ex,D])).
