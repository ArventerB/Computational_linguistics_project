:- encoding(utf8).
:- ensure_loaded(lexicon).

% =========================================================================
% Bo phan tich cu phap DCG cho tieng Viet (H1-H5)
% Ky hieu khoi dau: s//1
% Truy van: ?- phrase(s(T), Tokens).
%
% Tham so dau tien cua moi ky hieu khong ket thuc la cay cua no.
% Moi luat co chu thich [Cx] = so hieu luat CFG tuong ung trong bao cao (Muc 2.2).
%
% Tham so phu (dac trung cu phap), deu chan chuoi sai bang phep hop nhat:
%   Sem     (np//2, bare_np//3, n_head//2): sem(Nguoi, NoiChon)
%           Nguoi   = hum (ten rieng, dai tu, danh tu chi nguoi) | nonhum
%           NoiChon = place (danh tu chi noi chon) | noplace
%           Chu ngu: sem(hum, _); tan ngu: sem(_, noplace); NP trong PP: sem(_, place).
%   CdOk    (bare_np//3, det//2): yes neu NP dung duoc ngay sau so tu
%           (co danh tu chi don vi, hoac danh tu khong co cap nao trong unit_for/2);
%           so tu dat yeu cau CdOk = yes, dinh tu thuong de tu do.
%   Subcat  (v//3): khung dong tu intransitive | transitive | vp_complement_verb
%   Deg     (v//3): yes neu dong tu thuoc lop vp_complement_verb (nhan pho tu muc do 'rat')
%   AdvF    (advp//2): adv_f(Loai, Deg) - aspect (dang, da) de Deg tu do;
%           degree (rat) dat Deg = yes.
%   HasPP   (vp//2): no_pp | with_pp - PP gan vao VP hay khong
% =========================================================================

% --- Cau (S) ---
% Chu ngu phai la NP chi nguoi: np(NP, sem(hum, _)).
% PP chi noi chon gan vao VP (vp(_, with_pp)) hoac gan vao S (VP phai la no_pp).

% [C1] S -> NP VP
s(s(NP, VP)) -->
    np(NP, sem(hum, _)),
    vp(VP, _).
% [C2] S -> NP VP PP
s(s(NP, VP, PP)) -->
    np(NP, sem(hum, _)),
    vp(VP, no_pp),
    pp(PP).
% [C3] S -> ADVP_TIME ',' NP VP
s(s(T, ',', NP, VP)) -->
    advp_time(T),
    [','],
    np(NP, sem(hum, _)),
    vp(VP, _).
% [C4] S -> ADVP_TIME ',' NP VP PP
s(s(T, ',', NP, VP, PP)) -->
    advp_time(T),
    [','],
    np(NP, sem(hum, _)),
    vp(VP, no_pp),
    pp(PP).

% --- Cum danh tu (NP) ---
% NP phan tang: np//2 = ten rieng | NP tran (bare_np) | DET + NP tran | xung ho + NP tran.
% Da khu de quy trai cua NP -> NP ADJP | NP DEM | NP ADJP DEM
% bang cach viet NP ben trai thanh UN N ngay trong bare_np//3.

% [C5] NP -> PN
np(np(PN), sem(hum, noplace)) -->
    pn(PN).
% [C6-C13] NP -> bare_np  (NP tran: khong co dinh tu, so tu, xung ho o dau)
np(NP, Sem) -->
    bare_np(NP, Sem, _).
% [C14] NP -> DET NP  (so tu chi di voi NP co CdOk = yes: 'hai cuon sach', 'hai bai'; chan 'hai sach')
np(np(DET, InnerNP), Sem) -->
    det(DET, CdOk),
    bare_np(InnerNP, Sem, CdOk).
% [C14+C15] NP -> DET NP, voi NP -> N NP  ('cac anh sinh vien')
np(np(DET, np(n(Title), InnerNP)), sem(hum, noplace)) -->
    det(DET, _),
    [Title], { entry(Title, title_noun) },
    bare_np(InnerNP, sem(hum, _), _).
% [C15] NP -> N NP  (danh tu xung ho + NP chi nguoi: 'anh sinh vien do')
np(np(n(Title), InnerNP), sem(hum, noplace)) -->
    [Title], { entry(Title, title_noun) },
    bare_np(InnerNP, sem(hum, _), _).
% [C15+C5] NP -> N NP, voi NP -> PN  ('anh Nam')
np(np(n(Title), np(pn(W))), sem(hum, noplace)) -->
    [Title], { entry(Title, title_noun) },
    [W], { entry(W, proper_name) }.

% [C6] NP -> N
bare_np(np(N), Sem, CdOk) -->
    n_head(N, Sem),
    { N = n(W), ( \+ unit_for(_, W) -> CdOk = yes ; CdOk = no ) }.
% [C7] NP -> N ADJP
bare_np(np(N, ADJP), Sem, CdOk) -->
    n_head(N, Sem),
    { N = n(W), ( \+ unit_for(_, W) -> CdOk = yes ; CdOk = no ) },
    adjp(ADJP).
% [C8] NP -> N DEM
bare_np(np(N, DEM), Sem, CdOk) -->
    n_head(N, Sem),
    { N = n(W), ( \+ unit_for(_, W) -> CdOk = yes ; CdOk = no ) },
    dem(DEM).
% [C9] NP -> N ADJP DEM
bare_np(np(N, ADJP, DEM), Sem, CdOk) -->
    n_head(N, Sem),
    { N = n(W), ( \+ unit_for(_, W) -> CdOk = yes ; CdOk = no ) },
    adjp(ADJP),
    dem(DEM).
% [C10] NP -> UN N
bare_np(np(un(U), n(N)), sem(nonhum, noplace), yes) -->
    un(un(U)),
    n_head(n(N), sem(nonhum, noplace)),
    { unit_for(U, N) }.
% [C11] NP -> NP ADJP  (de quy trai, viet lai: NP ben trai = UN N)
bare_np(np(np(un(U), n(N)), ADJP), sem(nonhum, noplace), yes) -->
    un(un(U)),
    n_head(n(N), sem(nonhum, noplace)),
    { unit_for(U, N) },
    adjp(ADJP).
% [C12] NP -> NP DEM  (de quy trai, viet lai: NP ben trai = UN N)
bare_np(np(np(un(U), n(N)), DEM), sem(nonhum, noplace), yes) -->
    un(un(U)),
    n_head(n(N), sem(nonhum, noplace)),
    { unit_for(U, N) },
    dem(DEM).
% [C13] NP -> NP ADJP DEM  (de quy trai, viet lai: NP ben trai = UN N)
bare_np(np(np(un(U), n(N)), ADJP, DEM), sem(nonhum, noplace), yes) -->
    un(un(U)),
    n_head(n(N), sem(nonhum, noplace)),
    { unit_for(U, N) },
    adjp(ADJP),
    dem(DEM).

% --- Dinh tu & So tu (DET) ---
% [C52] DET -> determiner  (CdOk de tu do)
det(det(D), _) -->
    [D], { entry(D, determiner) }.
% [C16] DET -> CD  (so tu dat yeu cau CdOk = yes cho NP theo sau)
det(det(CD), yes) -->
    cd(CD).

% --- Cum tinh tu (ADJP) ---
% [C17] ADJP -> ADJ
adjp(adjp(ADJ)) -->
    adj(ADJ).
% [C18] ADJP -> ADV ADJ  (chi pho tu muc do 'rat' dung truoc tinh tu)
adjp(adjp(ADV, ADJ)) -->
    adv(ADV, degree_adverb),
    adj(ADJ).

% --- Cum pho tu (ADVP) ---
% [C19] ADVP -> ADV  (pho tu the: khong rang buoc dong tu)
advp(advp(ADV), adv_f(aspect, _)) -->
    adv(ADV, aspect_adverb).
% [C19] ADVP -> ADV  (pho tu muc do: dong tu phai co Deg = yes)
advp(advp(ADV), adv_f(degree, yes)) -->
    adv(ADV, degree_adverb).

% --- Cum gioi tu chi noi chon (PP) ---
% [C20] PP -> P NP
pp(pp(P, NP)) -->
    p(P),
    np(NP, sem(_, place)).

% --- Cum dong tu (VP) ---
% vp([ADVP], [NEG], V, [bo ngu], [PP]): cac con nam phang trong vp.
% Subcat cua v//3 quyet dinh bo ngu: intransitive -> khong co;
% transitive -> NP khong chi noi chon (sem(_, noplace)); vp_complement_verb -> VP tran (vp_bare).
% ADVP hop nhat Deg voi dong tu: 'rat' (Deg = yes) chi di voi dong tu lop vp_complement_verb.

% 1. Khong PP (no_pp)
% [C21] VP -> V
vp(vp(V), no_pp) -->
    v(V, intransitive, _).
% [C22] VP -> V NP
vp(vp(V, NP), no_pp) -->
    v(V, transitive, _),
    np(NP, sem(_, noplace)).
% [C23] VP -> V VP
vp(vp(V, VPComp), no_pp) -->
    v(V, vp_complement_verb, _),
    vp_bare(VPComp).

% [C24] VP -> ADVP V
vp(vp(ADVP, V), no_pp) -->
    advp(ADVP, adv_f(_, Deg)),
    v(V, intransitive, Deg).
% [C25] VP -> ADVP V NP
vp(vp(ADVP, V, NP), no_pp) -->
    advp(ADVP, adv_f(_, Deg)),
    v(V, transitive, Deg),
    np(NP, sem(_, noplace)).
% [C26] VP -> ADVP V VP
vp(vp(ADVP, V, VPComp), no_pp) -->
    advp(ADVP, adv_f(_, Deg)),
    v(V, vp_complement_verb, Deg),
    vp_bare(VPComp).

% [C27] VP -> NEG V
vp(vp(NEG, V), no_pp) -->
    neg(NEG),
    v(V, intransitive, _).
% [C28] VP -> NEG V NP
vp(vp(NEG, V, NP), no_pp) -->
    neg(NEG),
    v(V, transitive, _),
    np(NP, sem(_, noplace)).
% [C29] VP -> NEG V VP
vp(vp(NEG, V, VPComp), no_pp) -->
    neg(NEG),
    v(V, vp_complement_verb, _),
    vp_bare(VPComp).

% Pho tu the + phu dinh cung xuat hien: 'Lan da khong doc sach'
% [C30] VP -> ADVP NEG V
vp(vp(ADVP, NEG, V), no_pp) -->
    advp(ADVP, adv_f(aspect, _)),
    neg(NEG),
    v(V, intransitive, _).
% [C31] VP -> ADVP NEG V NP
vp(vp(ADVP, NEG, V, NP), no_pp) -->
    advp(ADVP, adv_f(aspect, _)),
    neg(NEG),
    v(V, transitive, _),
    np(NP, sem(_, noplace)).
% [C32] VP -> ADVP NEG V VP
vp(vp(ADVP, NEG, V, VPComp), no_pp) -->
    advp(ADVP, adv_f(aspect, _)),
    neg(NEG),
    v(V, vp_complement_verb, _),
    vp_bare(VPComp).

% 2. Co PP gan vao VP (with_pp)
% [C33] VP -> V PP
vp(vp(V, PP), with_pp) -->
    v(V, intransitive, _),
    pp(PP).
% [C34] VP -> V NP PP
vp(vp(V, NP, PP), with_pp) -->
    v(V, transitive, _),
    np(NP, sem(_, noplace)),
    pp(PP).
% [C35] VP -> V VP PP
vp(vp(V, VPComp, PP), with_pp) -->
    v(V, vp_complement_verb, _),
    vp_bare(VPComp),
    pp(PP).

% [C36] VP -> ADVP V PP
vp(vp(ADVP, V, PP), with_pp) -->
    advp(ADVP, adv_f(_, Deg)),
    v(V, intransitive, Deg),
    pp(PP).
% [C37] VP -> ADVP V NP PP
vp(vp(ADVP, V, NP, PP), with_pp) -->
    advp(ADVP, adv_f(_, Deg)),
    v(V, transitive, Deg),
    np(NP, sem(_, noplace)),
    pp(PP).
% [C38] VP -> ADVP V VP PP
vp(vp(ADVP, V, VPComp, PP), with_pp) -->
    advp(ADVP, adv_f(_, Deg)),
    v(V, vp_complement_verb, Deg),
    vp_bare(VPComp),
    pp(PP).

% [C39] VP -> NEG V PP
vp(vp(NEG, V, PP), with_pp) -->
    neg(NEG),
    v(V, intransitive, _),
    pp(PP).
% [C40] VP -> NEG V NP PP
vp(vp(NEG, V, NP, PP), with_pp) -->
    neg(NEG),
    v(V, transitive, _),
    np(NP, sem(_, noplace)),
    pp(PP).
% [C41] VP -> NEG V VP PP
vp(vp(NEG, V, VPComp, PP), with_pp) -->
    neg(NEG),
    v(V, vp_complement_verb, _),
    vp_bare(VPComp),
    pp(PP).

% [C42] VP -> ADVP NEG V PP
vp(vp(ADVP, NEG, V, PP), with_pp) -->
    advp(ADVP, adv_f(aspect, _)),
    neg(NEG),
    v(V, intransitive, _),
    pp(PP).
% [C43] VP -> ADVP NEG V NP PP
vp(vp(ADVP, NEG, V, NP, PP), with_pp) -->
    advp(ADVP, adv_f(aspect, _)),
    neg(NEG),
    v(V, transitive, _),
    np(NP, sem(_, noplace)),
    pp(PP).
% [C44] VP -> ADVP NEG V VP PP
vp(vp(ADVP, NEG, V, VPComp, PP), with_pp) -->
    advp(ADVP, adv_f(aspect, _)),
    neg(NEG),
    v(V, vp_complement_verb, _),
    vp_bare(VPComp),
    pp(PP).

% Cum dong tu bo ngu cho dong tu 'thich' (khong pho tu, khong phu dinh, khong PP).
% Dong tu ben trong phai co Deg = no, tuc khong phai chinh dong tu lop vp_complement_verb.
% [C21] VP -> V  (VP bo ngu)
vp_bare(vp(V)) -->
    v(V, intransitive, _).
% [C22] VP -> V NP  (VP bo ngu)
vp_bare(vp(V, NP)) -->
    v(V, transitive, no),
    np(NP, sem(_, noplace)).

% --- Luat tu vung (tra entry/2 trong lexicon.pl) ---
% [C45] PN -> proper_name | pronoun
pn(pn(W)) --> [W], { entry(W, proper_name) }.
pn(pn(W)) --> [W], { entry(W, pronoun) }.

% [C46] N -> person_noun | object_noun | place_noun  (title_noun doc truc tiep trong C15)
n_head(n(W), sem(hum, noplace))    --> [W], { entry(W, person_noun) }.
n_head(n(W), sem(nonhum, noplace)) --> [W], { entry(W, object_noun) }.
n_head(n(W), sem(nonhum, place))   --> [W], { entry(W, place_noun) }.

% [C47] UN -> unit_noun
un(un(W)) --> [W], { entry(W, unit_noun) }.

% [C48] V -> intransitive | transitive | vp_complement_verb
v(v(W), Subcat, Deg) -->
    [W], { entry(W, Subcat), ( entry(W, vp_complement_verb) -> Deg = yes ; Deg = no ) }.

% [C49] ADV -> aspect_adverb | degree_adverb
adv(adv(W), AdvType) --> [W], { entry(W, AdvType) }.

% [C50] NEG -> negation
neg(neg(W)) --> [W], { entry(W, negation) }.

% [C51] ADJ -> adjective
adj(adj(W)) --> [W], { entry(W, adjective) }.

% [C53] CD -> cardinal
cd(cd(W)) --> [W], { entry(W, cardinal) }.

% [C54] DEM -> demonstrative
dem(dem(W)) --> [W], { entry(W, demonstrative) }.

% [C55] P -> preposition
p(p(W)) --> [W], { entry(W, preposition) }.

% [C56] ADVP_TIME -> time_adverb
advp_time(advp_time(W)) --> [W], { entry(W, time_adverb) }.
