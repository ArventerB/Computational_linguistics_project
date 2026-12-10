:- encoding(utf8).
% =========================================================================
% Gia lap tap kiem tra an cua giang vien (KHONG nop):
%   probe/4  : cau tham do moi (khong co trong corpus/derived/tests), cay chuan viet tay
%   reject/3 : chuoi phai bi bac bo (sai trat tu, thieu thanh phan, tu la)
% Chay tu submission/:  swipl -q -g main -t halt ../tools/probes.pl
% Xuat ../results/probes.txt
% =========================================================================

main :-
    consult(grammar),
    setup_call_cleanup(open('../results/probes.txt', write, S, [encoding(utf8)]), run(S), close(S)).

show(L, A) :- atomic_list_concat(L, ' ', A).

run(S) :-
    findall(Id-R, (probe(Id, Note, Toks, Gs), probe_row(S, Id, Note, Toks, Gs, R)), PR),
    findall(Id-R, (reject(Id, Note, Toks), reject_row(S, Id, Note, Toks, R)), RR),
    aggregate_all(count, member(_-ok, PR), P1), length(PR, P2),
    aggregate_all(count, member(_-ok, RR), R1), length(RR, R2),
    format(S, "~nTONG: cau tham do dat ~w/~w; chuoi sai bi bac bo ~w/~w~n", [P1, P2, R1, R2]),
    format("probes: cau tham do dat ~w/~w; chuoi sai bi bac bo ~w/~w~n", [P1, P2, R1, R2]).

probe_row(S, Id, Note, Toks, Gs, R) :-
    findall(T, phrase(s(T), Toks), Ts), length(Ts, N), length(Gs, K),
    include([G]>>once(phrase(s(G), Toks)), Gs, Ms), length(Ms, M),
    ( M =:= K, N =:= K -> R = ok ; R = 'KHONG DAT' ), show(Toks, A),
    format(S, "~w ~w [~w] ~w  K=~w N=~w M=~w~n", [R, Id, Note, A, K, N, M]),
    ( R == ok -> true ; forall(member(T, Ts), format(S, "      tra ve: ~q~n", [T])) ).

reject_row(S, Id, Note, Toks, R) :-
    findall(T, phrase(s(T), Toks), Ts), length(Ts, N), show(Toks, A),
    ( N =:= 0 -> R = ok ; R = 'BI NHAN' ),
    format(S, "~w ~w [~w] ~w  N=~w~n", [R, Id, Note, A, N]),
    ( N =:= 0 -> true ; forall(member(T, Ts), format(S, "      tra ve: ~q~n", [T])) ).

% --- Cau tham do (cay chuan viet tay theo conventions) -----------------------
probe(p01, 'ADVP + NEG', ['lan','đã','không','đọc','sách'],
  [s(np(pn('lan')), vp(advp(adv('đã')), neg('không'), v('đọc'), np(n('sách'))))]).
probe(p02, 'det những + un + adj', ['các','giảng viên','đã','xem','những','cuốn','tạp chí','mới'],
  [s(np(det('các'), np(n('giảng viên'))), vp(advp(adv('đã')), v('xem'), np(det('những'), np(np(un('cuốn'), n('tạp chí')), adjp(adj('mới'))))))]).
probe(p03, 'mỗi + cd + un', ['mỗi','sinh viên','mượn','một','quyển','sách'],
  [s(np(det('mỗi'), np(n('sinh viên'))), vp(v('mượn'), np(det(cd('một')), np(un('quyển'), n('sách')))))]).
probe(p04, 'time + intr + PP', ['tối qua',',','an','làm việc','ở','nhà'],
  [s(advp_time('tối qua'), ',', np(pn('an')), vp(v('làm việc'), pp(p('ở'), np(n('nhà'))))),
   s(advp_time('tối qua'), ',', np(pn('an')), vp(v('làm việc')), pp(p('ở'), np(n('nhà'))))]).
probe(p05, 'neg + cd un adj', ['thủ thư','đó','chưa','tìm','ba','tờ','báo','cũ'],
  [s(np(n('thủ thư'), dem('đó')), vp(neg('chưa'), v('tìm'), np(det(cd('ba')), np(np(un('tờ'), n('báo')), adjp(adj('cũ'))))))]).
probe(p06, 'rất thích VP + PP', ['minh','rất','thích','đọc','báo','ở','nhà'],
  [s(np(pn('minh')), vp(advp(adv('rất')), v('thích'), vp(v('đọc'), np(n('báo'))), pp(p('ở'), np(n('nhà'))))),
   s(np(pn('minh')), vp(advp(adv('rất')), v('thích'), vp(v('đọc'), np(n('báo')))), pp(p('ở'), np(n('nhà'))))]).
probe(p07, 'neg + thích + VP nội động', ['anh ấy','không','thích','nghỉ'],
  [s(np(pn('anh ấy')), vp(neg('không'), v('thích'), vp(v('nghỉ'))))]).
probe(p08, 'cd + danh từ không có đơn vị', ['nam','làm','hai','bài'],
  [s(np(pn('nam')), vp(v('làm'), np(det(cd('hai')), np(n('bài')))))]).
probe(p09, 'cd + danh từ chỉ người', ['hai','sinh viên','đang','đọc','sách'],
  [s(np(det(cd('hai')), np(n('sinh viên'))), vp(advp(adv('đang')), v('đọc'), np(n('sách'))))]).
probe(p10, 'chủ ngữ có adjp', ['giảng viên','mới','đang','xem','máy tính'],
  [s(np(n('giảng viên'), adjp(adj('mới'))), vp(advp(adv('đang')), v('xem'), np(n('máy tính'))))]).
probe(p11, 'tân ngữ là tên riêng', ['minh','tìm','lan'],
  [s(np(pn('minh')), vp(v('tìm'), np(pn('lan'))))]).
probe(p12, 'adj + dem không đơn vị', ['lan','đọc','sách','mới','này'],
  [s(np(pn('lan')), vp(v('đọc'), np(n('sách'), adjp(adj('mới')), dem('này'))))]).
probe(p13, 'un + rất adj + dem', ['an','tìm','cuốn','sách','rất','hay','đó'],
  [s(np(pn('an')), vp(v('tìm'), np(np(un('cuốn'), n('sách')), adjp(adv('rất'), adj('hay')), dem('đó'))))]).
probe(p14, 'time + det + intr + PP trong', ['hôm qua',',','các','thủ thư','đã','làm việc','trong','thư viện'],
  [s(advp_time('hôm qua'), ',', np(det('các'), np(n('thủ thư'))), vp(advp(adv('đã')), v('làm việc'), pp(p('trong'), np(n('thư viện'))))),
   s(advp_time('hôm qua'), ',', np(det('các'), np(n('thủ thư'))), vp(advp(adv('đã')), v('làm việc')), pp(p('trong'), np(n('thư viện'))))]).
probe(p15, 'thích ngoại động', ['lan','thích','sách'],
  [s(np(pn('lan')), vp(v('thích'), np(n('sách'))))]).
probe(p16, 'rất thích ngoại động', ['lan','rất','thích','sách'],
  [s(np(pn('lan')), vp(advp(adv('rất')), v('thích'), np(n('sách'))))]).
probe(p17, 'ADVP + NEG + PP', ['minh','đã','không','mượn','sách','ở','thư viện'],
  [s(np(pn('minh')), vp(advp(adv('đã')), neg('không'), v('mượn'), np(n('sách')), pp(p('ở'), np(n('thư viện'))))),
   s(np(pn('minh')), vp(advp(adv('đã')), neg('không'), v('mượn'), np(n('sách'))), pp(p('ở'), np(n('thư viện'))))]).
probe(p18, 'time + det + dem + intr', ['sáng nay',',','những','sinh viên','này','học'],
  [s(advp_time('sáng nay'), ',', np(det('những'), np(n('sinh viên'), dem('này'))), vp(v('học')))]).
probe(p19, 'anh + tên riêng', ['anh','nam','đang','đọc','sách'],
  [s(np(n('anh'), np(pn('nam'))), vp(advp(adv('đang')), v('đọc'), np(n('sách'))))]).
probe(p20, 'đang thích + VP ngoại động', ['các','giảng viên','đang','thích','xem','tạp chí'],
  [s(np(det('các'), np(n('giảng viên'))), vp(advp(adv('đang')), v('thích'), vp(v('xem'), np(n('tạp chí')))))]).
probe(p21, 'anh + adj + dem', ['anh','giảng viên','mới','đó','đang','nghỉ'],
  [s(np(n('anh'), np(n('giảng viên'), adjp(adj('mới')), dem('đó'))), vp(advp(adv('đang')), v('nghỉ')))]).
probe(p22, 'det + un + dem', ['lan','đã','trả','các','cuốn','tạp chí','này'],
  [s(np(pn('lan')), vp(advp(adv('đã')), v('trả'), np(det('các'), np(np(un('cuốn'), n('tạp chí')), dem('này')))))]).
probe(p23, 'time + neg + thích + PP tại', ['tuần trước',',','hoa','không','thích','làm việc','tại','lớp'],
  [s(advp_time('tuần trước'), ',', np(pn('hoa')), vp(neg('không'), v('thích'), vp(v('làm việc')), pp(p('tại'), np(n('lớp'))))),
   s(advp_time('tuần trước'), ',', np(pn('hoa')), vp(neg('không'), v('thích'), vp(v('làm việc'))), pp(p('tại'), np(n('lớp'))))]).
probe(p24, 'học ngoại động + PP', ['lan','đang','học','bài','ở','nhà'],
  [s(np(pn('lan')), vp(advp(adv('đang')), v('học'), np(n('bài')), pp(p('ở'), np(n('nhà'))))),
   s(np(pn('lan')), vp(advp(adv('đang')), v('học'), np(n('bài'))), pp(p('ở'), np(n('nhà'))))]).
probe(p25, 'đại từ + chưa + nội động', ['anh ấy','chưa','nghỉ'],
  [s(np(pn('anh ấy')), vp(neg('chưa'), v('nghỉ')))]).

probe(p26, 'det + xưng hô + NP', ['các','anh','sinh viên','đang','học'],
  [s(np(det('các'), np(n('anh'), np(n('sinh viên')))), vp(advp(adv('đang')), v('học')))]).
probe(p27, 'cd + xưng hô + NP có dem', ['hai','anh','giảng viên','này','không','xem','báo'],
  [s(np(det(cd('hai')), np(n('anh'), np(n('giảng viên'), dem('này')))), vp(neg('không'), v('xem'), np(n('báo'))))]).

% --- Chuoi phai bi bac bo -------------------------------------------------
reject(r01, 'trật tự: tân ngữ lên đầu', ['sách','đọc','lan']).
reject(r02, 'trật tự: SOV', ['lan','sách','đọc']).
reject(r03, 'trật tự: phó từ đầu câu', ['đang','lan','đọc','sách']).
reject(r04, 'trật tự: phó từ cuối', ['lan','đọc','sách','đang']).
reject(r05, 'thiếu giới từ', ['hoa','học','nhà']).
reject(r06, 'thiếu giới từ (có tân ngữ)', ['lan','đọc','sách','thư viện']).
reject(r07, 'thiếu đơn vị sau số từ', ['minh','mượn','hai','sách']).
reject(r08, 'thiếu tân ngữ', ['minh','mượn']).
reject(r09, 'thiếu dấu phẩy', ['hôm qua','minh','trả','sách']).
reject(r10, 'trạng ngữ thời gian ở cuối', ['minh','trả','sách','hôm qua']).
reject(r11, 'phủ định sai chỗ', ['lan','đọc','không','sách']).
reject(r12, 'phủ định trước phó từ thể', ['lan','không','đang','đọc','sách']).
reject(r13, 'định từ + tên riêng', ['các','lan','đọc','sách']).
reject(r14, 'chỉ định từ + tên riêng', ['lan','này','đọc','sách']).
reject(r15, 'VP bổ ngữ có phó từ', ['nam','thích','đang','đọc','sách']).
reject(r16, 'thiếu danh từ sau đơn vị', ['minh','mượn','cuốn']).
reject(r17, 'dem trước adj', ['minh','mượn','sách','này','mới']).
reject(r18, 'từ ngoài từ vựng', ['lan','đang','đọc','truyện']).
reject(r19, 'PP thiếu NP', ['lan','đọc','sách','ở']).
reject(r20, 'từ ngoài từ vựng (có)', ['thư viện','có','sách']).
reject(r21, 'chủ ngữ là vật', ['sách','mỉm cười']).
reject(r22, 'NP trong PP không chỉ nơi chốn', ['lan','đọc','sách','ở','sách']).
reject(r23, 'chủ ngữ chỉ nơi chốn', ['nhà','đang','nghỉ']).
reject(r24, 'tân ngữ chỉ nơi chốn', ['lan','đọc','thư viện']).
reject(r25, 'rất trước động từ không phải thích', ['minh','rất','mượn','sách']).
reject(r26, 'thiếu chủ ngữ', ['đang','đọc','sách']).
reject(r27, 'thiếu động từ', ['lan','đang','sách']).
reject(r28, 'tính từ trước danh từ', ['lan','đọc','mới','sách']).
reject(r29, 'số từ sau danh từ', ['minh','mượn','cuốn','sách','hai']).
reject(r30, 'đơn vị không hợp danh từ', ['an','mượn','con','sách']).
reject(r31, 'thích thích', ['minh','thích','thích','sách']).
reject(r32, 'hai định từ', ['các','các','sinh viên','đọc','sách']).
reject(r33, 'chỉ có trạng ngữ', ['hôm nay',',']).
reject(r34, 'chuỗi rỗng', []).
reject(r35, 'đại từ sau anh', ['anh','anh ấy','đang','nghỉ']).
