:- encoding(utf8).
:- ensure_loaded(lexicon).

% =========================================================================
% Bo phan tich cu phap DCG cho tieng Viet (H1-H5)
% Ky hieu khoi dau: s//1
% Truy van: ?- phrase(s(T), Tokens).
%
% Tham so dau tien cua moi ky hieu khong ket thuc la cay cua no.
% Tham so phu (dac trung cu phap):
%   Kind    (np//2, bare_np//3): loai danh tu cua NP
%           proper | person_noun | object_noun | place_noun
%   CdOk    (bare_np//3): yes neu NP dung duoc ngay sau so tu
%           (co danh tu chi don vi, hoac danh tu khong co cap nao trong unit_for/2)
%   DType   (det//2): plain (cac, nhung, moi) | cardinal (mot, hai, ba)
%   Subcat  (v//2): khung dong tu intransitive | transitive | vp_complement_verb
%   AdvType (advp//2): aspect_adverb (dang, da) | degree_adverb (rat)
%   HasPP   (vp//2): no_pp | with_pp - PP gan vao VP hay khong
% =========================================================================

% --- Cau (S) ---
% Chu ngu phai la NP chi nguoi (Kind = proper | person_noun).
% PP chi noi chon gan vao VP (vp(_, with_pp)) hoac gan vao S (VP phai la no_pp).
s(s(NP, VP)) -->
    np(NP, SK), { SK \== object_noun, SK \== place_noun },
    vp(VP, _).
s(s(NP, VP, PP)) -->
    np(NP, SK), { SK \== object_noun, SK \== place_noun },
    vp(VP, no_pp),
    pp(PP).
s(s(T, ',', NP, VP)) -->
    advp_time(T),
    [','],
    np(NP, SK), { SK \== object_noun, SK \== place_noun },
    vp(VP, _).
s(s(T, ',', NP, VP, PP)) -->
    advp_time(T),
    [','],
    np(NP, SK), { SK \== object_noun, SK \== place_noun },
    vp(VP, no_pp),
    pp(PP).

% --- Cum danh tu (NP) ---
% Da khu de quy trai cua NP -> NP ADJP | NP DEM | NP ADJP DEM
% bang cach viet NP ben trai thanh UN N ngay trong bare_np//3.
np(np(PN), proper) -->
    pn(PN).
np(NP, Kind) -->
    bare_np(NP, Kind, _).
% Dinh tu/so tu + NP. So tu chi di voi NP co CdOk = yes ('hai cuon sach', 'hai bai'),
% chan 'hai sach' (thieu danh tu chi don vi).
np(np(DET, InnerNP), Kind) -->
    det(DET, DType),
    bare_np(InnerNP, Kind, CdOk),
    { DType == plain -> true ; CdOk == yes }.
% Danh tu xung ho + NP chi nguoi: 'anh sinh vien do', 'anh Nam'.
np(np(n(Title), InnerNP), person_noun) -->
    [Title], { entry(Title, title_noun) },
    bare_np(InnerNP, person_noun, _).
np(np(n(Title), np(pn(W))), person_noun) -->
    [Title], { entry(Title, title_noun) },
    [W], { entry(W, proper_name) }.

% Cum danh tu khong co dinh tu/so tu/danh tu xung ho o dau
bare_np(np(n(N)), Kind, CdOk) -->
    n_head(n(N), Kind),
    { \+ unit_for(_, N) -> CdOk = yes ; CdOk = no }.
bare_np(np(n(N), ADJP), Kind, CdOk) -->
    n_head(n(N), Kind),
    { \+ unit_for(_, N) -> CdOk = yes ; CdOk = no },
    adjp(ADJP).
bare_np(np(n(N), DEM), Kind, CdOk) -->
    n_head(n(N), Kind),
    { \+ unit_for(_, N) -> CdOk = yes ; CdOk = no },
    dem(DEM).
bare_np(np(n(N), ADJP, DEM), Kind, CdOk) -->
    n_head(n(N), Kind),
    { \+ unit_for(_, N) -> CdOk = yes ; CdOk = no },
    adjp(ADJP),
    dem(DEM).
bare_np(np(un(U), n(N)), object_noun, yes) -->
    un(un(U)),
    n_head(n(N), object_noun),
    { unit_for(U, N) }.
bare_np(np(np(un(U), n(N)), ADJP), object_noun, yes) -->
    un(un(U)),
    n_head(n(N), object_noun),
    { unit_for(U, N) },
    adjp(ADJP).
bare_np(np(np(un(U), n(N)), DEM), object_noun, yes) -->
    un(un(U)),
    n_head(n(N), object_noun),
    { unit_for(U, N) },
    dem(DEM).
bare_np(np(np(un(U), n(N)), ADJP, DEM), object_noun, yes) -->
    un(un(U)),
    n_head(n(N), object_noun),
    { unit_for(U, N) },
    adjp(ADJP),
    dem(DEM).

% --- Dinh tu & So tu (DET) ---
det(det(D), plain) -->
    [D], { entry(D, determiner) }.
det(det(CD), cardinal) -->
    cd(CD).

% --- Cum tinh tu (ADJP) ---
% Chi pho tu muc do (degree_adverb: 'rat') moi dung truoc tinh tu.
adjp(adjp(ADJ)) -->
    adj(ADJ).
adjp(adjp(ADV, ADJ)) -->
    adv(ADV, degree_adverb),
    adj(ADJ).

% --- Cum pho tu (ADVP) ---
advp(advp(ADV), aspect_adverb) -->
    adv(ADV, aspect_adverb).
advp(advp(ADV), degree_adverb) -->
    adv(ADV, degree_adverb).

% --- Cum gioi tu chi noi chon (PP) ---
pp(pp(P, NP)) -->
    p(P),
    np(NP, place_noun).

% --- Cum dong tu (VP) ---
% vp([ADVP], [NEG], V, [bo ngu], [PP]): cac con nam phang trong vp.
% Subcat cua v//2 quyet dinh bo ngu: intransitive -> khong co;
% transitive -> NP khong chi noi chon; vp_complement_verb -> VP tran (vp_bare).
% Pho tu: aspect_adverb di voi moi dong tu; degree_adverb ('rat') chi di voi
% dong tu thuoc lop vp_complement_verb ('thich').

% 1. Khong PP (no_pp)
vp(vp(V), no_pp) -->
    v(V, intransitive).
vp(vp(V, NP), no_pp) -->
    v(V, transitive),
    np(NP, OK), { OK \== place_noun }.
vp(vp(V, VPComp), no_pp) -->
    v(V, vp_complement_verb),
    vp_bare(VPComp).

vp(vp(ADVP, V), no_pp) -->
    advp(ADVP, AdvType),
    v(V, intransitive),
    { V = v(VTok), ( AdvType == aspect_adverb -> true ; entry(VTok, vp_complement_verb) ) }.
vp(vp(ADVP, V, NP), no_pp) -->
    advp(ADVP, AdvType),
    v(V, transitive),
    { V = v(VTok), ( AdvType == aspect_adverb -> true ; entry(VTok, vp_complement_verb) ) },
    np(NP, OK), { OK \== place_noun }.
vp(vp(ADVP, V, VPComp), no_pp) -->
    advp(ADVP, _),
    v(V, vp_complement_verb),
    vp_bare(VPComp).

vp(vp(NEG, V), no_pp) -->
    neg(NEG),
    v(V, intransitive).
vp(vp(NEG, V, NP), no_pp) -->
    neg(NEG),
    v(V, transitive),
    np(NP, OK), { OK \== place_noun }.
vp(vp(NEG, V, VPComp), no_pp) -->
    neg(NEG),
    v(V, vp_complement_verb),
    vp_bare(VPComp).

% Pho tu the + phu dinh cung xuat hien: 'Lan da khong doc sach'
vp(vp(ADVP, NEG, V), no_pp) -->
    advp(ADVP, aspect_adverb),
    neg(NEG),
    v(V, intransitive).
vp(vp(ADVP, NEG, V, NP), no_pp) -->
    advp(ADVP, aspect_adverb),
    neg(NEG),
    v(V, transitive),
    np(NP, OK), { OK \== place_noun }.
vp(vp(ADVP, NEG, V, VPComp), no_pp) -->
    advp(ADVP, aspect_adverb),
    neg(NEG),
    v(V, vp_complement_verb),
    vp_bare(VPComp).

% 2. Co PP gan vao VP (with_pp)
vp(vp(V, PP), with_pp) -->
    v(V, intransitive),
    pp(PP).
vp(vp(V, NP, PP), with_pp) -->
    v(V, transitive),
    np(NP, OK), { OK \== place_noun },
    pp(PP).
vp(vp(V, VPComp, PP), with_pp) -->
    v(V, vp_complement_verb),
    vp_bare(VPComp),
    pp(PP).

vp(vp(ADVP, V, PP), with_pp) -->
    advp(ADVP, AdvType),
    v(V, intransitive),
    { V = v(VTok), ( AdvType == aspect_adverb -> true ; entry(VTok, vp_complement_verb) ) },
    pp(PP).
vp(vp(ADVP, V, NP, PP), with_pp) -->
    advp(ADVP, AdvType),
    v(V, transitive),
    { V = v(VTok), ( AdvType == aspect_adverb -> true ; entry(VTok, vp_complement_verb) ) },
    np(NP, OK), { OK \== place_noun },
    pp(PP).
vp(vp(ADVP, V, VPComp, PP), with_pp) -->
    advp(ADVP, _),
    v(V, vp_complement_verb),
    vp_bare(VPComp),
    pp(PP).

vp(vp(NEG, V, PP), with_pp) -->
    neg(NEG),
    v(V, intransitive),
    pp(PP).
vp(vp(NEG, V, NP, PP), with_pp) -->
    neg(NEG),
    v(V, transitive),
    np(NP, OK), { OK \== place_noun },
    pp(PP).
vp(vp(NEG, V, VPComp, PP), with_pp) -->
    neg(NEG),
    v(V, vp_complement_verb),
    vp_bare(VPComp),
    pp(PP).

vp(vp(ADVP, NEG, V, PP), with_pp) -->
    advp(ADVP, aspect_adverb),
    neg(NEG),
    v(V, intransitive),
    pp(PP).
vp(vp(ADVP, NEG, V, NP, PP), with_pp) -->
    advp(ADVP, aspect_adverb),
    neg(NEG),
    v(V, transitive),
    np(NP, OK), { OK \== place_noun },
    pp(PP).
vp(vp(ADVP, NEG, V, VPComp, PP), with_pp) -->
    advp(ADVP, aspect_adverb),
    neg(NEG),
    v(V, vp_complement_verb),
    vp_bare(VPComp),
    pp(PP).

% Cum dong tu bo ngu cho dong tu 'thich' (khong pho tu, khong phu dinh, khong PP).
% Dong tu ben trong khong duoc la chinh dong tu lop vp_complement_verb.
vp_bare(vp(V)) -->
    v(V, intransitive).
vp_bare(vp(V, NP)) -->
    v(V, transitive),
    { V = v(VTok), \+ entry(VTok, vp_complement_verb) },
    np(NP, OK), { OK \== place_noun }.

% --- Luat tu vung (tra entry/2 trong lexicon.pl) ---
pn(pn(W)) --> [W], { entry(W, proper_name) }.
pn(pn(W)) --> [W], { entry(W, pronoun) }.

n_head(n(W), person_noun) --> [W], { entry(W, person_noun) }.
n_head(n(W), object_noun) --> [W], { entry(W, object_noun) }.
n_head(n(W), place_noun)  --> [W], { entry(W, place_noun) }.

un(un(W)) --> [W], { entry(W, unit_noun) }.

v(v(W), Subcat) --> [W], { entry(W, Subcat) }.

adv(adv(W), AdvType) --> [W], { entry(W, AdvType) }.

neg(neg(W)) --> [W], { entry(W, negation) }.

adj(adj(W)) --> [W], { entry(W, adjective) }.

cd(cd(W)) --> [W], { entry(W, cardinal) }.

dem(dem(W)) --> [W], { entry(W, demonstrative) }.

p(p(W)) --> [W], { entry(W, preposition) }.

advp_time(advp_time(W)) --> [W], { entry(W, time_adverb) }.
