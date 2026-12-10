:- encoding(utf8).
% =========================================================================
% Kiem tra do ben (KHONG nop): gia lap cac chuoi "sai trat tu", "thieu thanh phan",
% "tu ngoai tu vung" tu cau hat giong va cau phai sinh. Moi chuoi con duoc nhan
% phai doc soat thu cong (no phai la cau tieng Viet dung).
% Chay tu submission/:  swipl -q -g main -t halt ../tools/robust.pl
% Xuat ../results/robust.txt
% =========================================================================

main :-
    consult(grammar), use_module(corpus_seed), consult(derived),
    setup_call_cleanup(open('../results/robust.txt', write, S, [encoding(utf8)]), run(S), close(S)).

sentence(Id, Toks) :- corpus_seed:seed(Id, _, Toks, _).
sentence(Id, Toks) :- derived(Id, _, _, Toks, _).

show(L, A) :- atomic_list_concat(L, ' ', A).
del1(L, R) :- append(A, [_|B], L), append(A, B, R).
oov1(L, R) :- append(A, [_|B], L), append(A, ['xyz'|B], R).

run(S) :-
    format(S, "=== (a) HOAN VI KHAC CAU GOC VAN DUOC NHAN (chi cau <= 8 token) ===~n", []),
    findall(P, ( sentence(_, T), length(T, L), L =< 8, permutation(T, P), P \== T,
                 \+ sentence(_, P), once(phrase(s(_), P)) ), Ps0), sort(Ps0, Ps),
    length(Ps, NP), forall(member(P, Ps), (show(P, A), format(S, "  ~w~n", [A]))),
    format(S, "Tong: ~w chuoi~n", [NP]),
    findall(P, ( corpus_seed:seed(_, _, T, _), length(T, L), L =< 8, permutation(T, P), P \== T,
                 \+ sentence(_, P), once(phrase(s(_), P)) ), Qs0), sort(Qs0, Qs),
    length(Qs, NQ), format(S, "Rieng tu cau hat giong: ~w chuoi~n", [NQ]),
    forall(member(Q, Qs), (show(Q, A4), format(S, "  [hat giong] ~w~n", [A4]))),
    nl(S),
    format(S, "=== (b) XOA 1 TOKEN VAN DUOC NHAN ===~n", []),
    findall(D, ( sentence(_, T), del1(T, D), once(phrase(s(_), D)) ), Ds0), sort(Ds0, Ds),
    length(Ds, ND), forall(member(D, Ds), (show(D, A2), format(S, "  ~w~n", [A2]))),
    format(S, "Tong: ~w chuoi~n~n", [ND]),
    format(S, "=== (c) THAY 1 TOKEN BANG TU NGOAI TU VUNG ===~n", []),
    aggregate_all(count, (sentence(_, T), oov1(T, _)), NO),
    aggregate_all(count, (sentence(_, T), oov1(T, O), once(phrase(s(_), O))), NOA),
    format(S, "~w chuoi, ~w chuoi duoc nhan (ky vong 0)~n~n", [NO, NOA]),
    format(S, "=== (d) SO CAU VAN PHAM SINH RA THEO DO DAI ===~n", []),
    forall(between(2, 6, Len),
           ( length(L, Len), aggregate_all(count, phrase(s(_), L), C),
             format(S, "  do dai ~w: ~w cau~n", [Len, C]) )),
    format(S, "~n=== (e) 40 CAU NGAU NHIEN DO DAI 4-6 DE DOC SOAT ===~n", []),
    set_random(seed(2026)),
    findall(L, (between(4, 6, Len), length(L, Len), phrase(s(_), L)), All),
    length(All, NA), format(S, "(rut tu ~w cau)~n", [NA]),
    forall(between(1, 40, _), (random_member(X, All), show(X, A3), format(S, "  ~w~n", [A3]))),
    format("robust: hoan vi duoc nhan = ~w, xoa 1 token duoc nhan = ~w, OOV duoc nhan = ~w~n", [NP, ND, NOA]).
