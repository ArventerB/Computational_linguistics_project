:- encoding(utf8).

% =========================================================================
% Du lieu phai sinh: 24 cau (6 phep bien doi x 4 cau, moi phep dung 4 cau goc khac nhau)
% Dinh dang: derived(Id, ParentId, Transform, Tokens, GoldTrees).
% GoldTrees luon la danh sach; cau goc co 2 cay (s09-s12) hoac phep loc -> 2 cay chuan.
% =========================================================================

% --- 1. Phep bien doi subst (thay 1 muc tu cung lop) ---

% Tu s01: Lan đang mỉm cười -> Lan đang làm việc (intransitive -> intransitive)
derived('s01_subst', 's01', subst,
    ['lan', 'đang', 'làm việc'],
    [s(np(pn('lan')), vp(advp(adv('đang')), v('làm việc')))]).

% Tu s05: Hoa đã trả sách -> Hoa đã trả máy tính (object_noun -> object_noun)
derived('s05_subst', 's05', subst,
    ['hoa', 'đã', 'trả', 'máy tính'],
    [s(np(pn('hoa')), vp(advp(adv('đã')), v('trả'), np(n('máy tính'))))]).

% Tu s10: Hôm qua, Minh mượn sách ở thư viện -> Hôm qua, Minh mượn sách ở lớp (2 cay chuan)
derived('s10_subst', 's10', subst,
    ['hôm qua', ',', 'minh', 'mượn', 'sách', 'ở', 'lớp'],
    [s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách')), pp(p('ở'), np(n('lớp'))))),
     s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách'))), pp(p('ở'), np(n('lớp'))))]).

% Tu s18: An tìm ba quyển sách cũ -> An tìm ba cuốn sách cũ (unit_noun -> unit_noun, unit_for('cuốn','sách'))
derived('s18_subst', 's18', subst,
    ['an', 'tìm', 'ba', 'cuốn', 'sách', 'cũ'],
    [s(np(pn('an')), vp(v('tìm'), np(det(cd('ba')), np(np(un('cuốn'), n('sách')), adjp(adj('cũ'))))))]).

% --- 2. Phep bien doi neg (them phu dinh truoc v(V)) ---

% Tu s04: Minh mượn hai cuốn sách mới -> Minh không mượn hai cuốn sách mới
derived('s04_neg', 's04', neg,
    ['minh', 'không', 'mượn', 'hai', 'cuốn', 'sách', 'mới'],
    [s(np(pn('minh')), vp(neg('không'), v('mượn'), np(det(cd('hai')), np(np(un('cuốn'), n('sách')), adjp(adj('mới'))))))]).

% Tu s17: Sinh viên này mượn một cuốn sách -> Sinh viên này chưa mượn một cuốn sách
derived('s17_neg', 's17', neg,
    ['sinh viên', 'này', 'chưa', 'mượn', 'một', 'cuốn', 'sách'],
    [s(np(n('sinh viên'), dem('này')), vp(neg('chưa'), v('mượn'), np(det(cd('một')), np(un('cuốn'), n('sách')))))]).

% Tu s19: Tuần trước, Minh trả tạp chí -> Tuần trước, Minh chưa trả tạp chí
derived('s19_neg', 's19', neg,
    ['tuần trước', ',', 'minh', 'chưa', 'trả', 'tạp chí'],
    [s(advp_time('tuần trước'), ',', np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('tạp chí'))))]).

% Tu s09: Sáng nay, Nam học bài ở thư viện -> Sáng nay, Nam không học bài ở thư viện (2 cay chuan)
derived('s09_neg', 's09', neg,
    ['sáng nay', ',', 'nam', 'không', 'học', 'bài', 'ở', 'thư viện'],
    [s(advp_time('sáng nay'), ',', np(pn('nam')), vp(neg('không'), v('học'), np(n('bài')), pp(p('ở'), np(n('thư viện'))))),
     s(advp_time('sáng nay'), ',', np(pn('nam')), vp(neg('không'), v('học'), np(n('bài'))), pp(p('ở'), np(n('thư viện'))))]).

% --- 3. Phep bien doi time (them trang ngu thoi gian + dau phay o dau cau) ---

% Tu s02: Các sinh viên đang làm bài -> Sáng nay, các sinh viên đang làm bài
derived('s02_time', 's02', time,
    ['sáng nay', ',', 'các', 'sinh viên', 'đang', 'làm', 'bài'],
    [s(advp_time('sáng nay'), ',', np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('làm'), np(n('bài'))))]).

% Tu s13: Lan không đọc sách -> Tối qua, Lan không đọc sách
derived('s13_time', 's13', time,
    ['tối qua', ',', 'lan', 'không', 'đọc', 'sách'],
    [s(advp_time('tối qua'), ',', np(pn('lan')), vp(neg('không'), v('đọc'), np(n('sách'))))]).

% Tu s11: Hoa đang học ở nhà -> Hôm nay, Hoa đang học ở nhà (2 cay chuan)
derived('s11_time', 's11', time,
    ['hôm nay', ',', 'hoa', 'đang', 'học', 'ở', 'nhà'],
    [s(advp_time('hôm nay'), ',', np(pn('hoa')), vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('nhà'))))),
     s(advp_time('hôm nay'), ',', np(pn('hoa')), vp(advp(adv('đang')), v('học')), pp(p('ở'), np(n('nhà'))))]).

% Tu s15: Sinh viên này không nộp bài -> Tuần trước, sinh viên này không nộp bài
derived('s15_time', 's15', time,
    ['tuần trước', ',', 'sinh viên', 'này', 'không', 'nộp', 'bài'],
    [s(advp_time('tuần trước'), ',', np(n('sinh viên'), dem('này')), vp(neg('không'), v('nộp'), np(n('bài'))))]).

% --- 4. Phep bien doi loc (them cum gioi tu chi noi chon o cuoi cau -> 2 cay chuan) ---

% Tu s02: Các sinh viên đang làm bài -> Các sinh viên đang làm bài tại lớp
derived('s02_loc', 's02', loc,
    ['các', 'sinh viên', 'đang', 'làm', 'bài', 'tại', 'lớp'],
    [s(np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('làm'), np(n('bài')), pp(p('tại'), np(n('lớp'))))),
     s(np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('làm'), np(n('bài'))), pp(p('tại'), np(n('lớp'))))]).

% Tu s05: Hoa đã trả sách -> Hoa đã trả sách ở thư viện
derived('s05_loc', 's05', loc,
    ['hoa', 'đã', 'trả', 'sách', 'ở', 'thư viện'],
    [s(np(pn('hoa')), vp(advp(adv('đã')), v('trả'), np(n('sách')), pp(p('ở'), np(n('thư viện'))))),
     s(np(pn('hoa')), vp(advp(adv('đã')), v('trả'), np(n('sách'))), pp(p('ở'), np(n('thư viện'))))]).

% Tu s14: Minh chưa trả sách -> Minh chưa trả sách tại thư viện
derived('s14_loc', 's14', loc,
    ['minh', 'chưa', 'trả', 'sách', 'tại', 'thư viện'],
    [s(np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('sách')), pp(p('tại'), np(n('thư viện'))))),
     s(np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('sách'))), pp(p('tại'), np(n('thư viện'))))]).

% Tu s07: Nam đang đọc một cuốn sách rất hay -> Nam đang đọc một cuốn sách rất hay ở thư viện
derived('s07_loc', 's07', loc,
    ['nam', 'đang', 'đọc', 'một', 'cuốn', 'sách', 'rất', 'hay', 'ở', 'thư viện'],
    [s(np(pn('nam')), vp(advp(adv('đang')), v('đọc'), np(det(cd('một')), np(np(un('cuốn'), n('sách')), adjp(adv('rất'), adj('hay')))), pp(p('ở'), np(n('thư viện'))))),
     s(np(pn('nam')), vp(advp(adv('đang')), v('đọc'), np(det(cd('một')), np(np(un('cuốn'), n('sách')), adjp(adv('rất'), adj('hay'))))), pp(p('ở'), np(n('thư viện'))))]).

% --- 5. Phep bien doi dem (them chi dinh tu vao cum danh tu tan ngu) ---

% Tu s20: Nam không mượn tờ báo -> Nam không mượn tờ báo này
derived('s20_dem', 's20', dem,
    ['nam', 'không', 'mượn', 'tờ', 'báo', 'này'],
    [s(np(pn('nam')), vp(neg('không'), v('mượn'), np(np(un('tờ'), n('báo')), dem('này'))))]).

% Tu s18: An tìm ba quyển sách cũ -> An tìm ba quyển sách cũ đó (dem dung sau adjp)
derived('s18_dem', 's18', dem,
    ['an', 'tìm', 'ba', 'quyển', 'sách', 'cũ', 'đó'],
    [s(np(pn('an')), vp(v('tìm'), np(det(cd('ba')), np(np(un('quyển'), n('sách')), adjp(adj('cũ')), dem('đó')))))]).

% Tu s04: Minh mượn hai cuốn sách mới -> Minh mượn hai cuốn sách mới này
derived('s04_dem', 's04', dem,
    ['minh', 'mượn', 'hai', 'cuốn', 'sách', 'mới', 'này'],
    [s(np(pn('minh')), vp(v('mượn'), np(det(cd('hai')), np(np(un('cuốn'), n('sách')), adjp(adj('mới')), dem('này')))))]).

% Tu s12: Các sinh viên đang đọc sách trong thư viện -> Các sinh viên đang đọc sách này trong thư viện (2 cay chuan)
derived('s12_dem', 's12', dem,
    ['các', 'sinh viên', 'đang', 'đọc', 'sách', 'này', 'trong', 'thư viện'],
    [s(np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('đọc'), np(n('sách'), dem('này')), pp(p('trong'), np(n('thư viện'))))),
     s(np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('đọc'), np(n('sách'), dem('này'))), pp(p('trong'), np(n('thư viện'))))]).

% --- 6. Phep bien doi adjp (them cum tinh tu vao cum danh tu tan ngu) ---

% Tu s15: Sinh viên này không nộp bài -> Sinh viên này không nộp bài khó
derived('s15_adjp', 's15', adjp,
    ['sinh viên', 'này', 'không', 'nộp', 'bài', 'khó'],
    [s(np(n('sinh viên'), dem('này')), vp(neg('không'), v('nộp'), np(n('bài'), adjp(adj('khó')))))]).

% Tu s19: Tuần trước, Minh trả tạp chí -> Tuần trước, Minh trả tạp chí cũ
derived('s19_adjp', 's19', adjp,
    ['tuần trước', ',', 'minh', 'trả', 'tạp chí', 'cũ'],
    [s(advp_time('tuần trước'), ',', np(pn('minh')), vp(v('trả'), np(n('tạp chí'), adjp(adj('cũ')))))]).

% Tu s20: Nam không mượn tờ báo -> Nam không mượn tờ báo cũ
derived('s20_adjp', 's20', adjp,
    ['nam', 'không', 'mượn', 'tờ', 'báo', 'cũ'],
    [s(np(pn('nam')), vp(neg('không'), v('mượn'), np(np(un('tờ'), n('báo')), adjp(adj('cũ')))))]).

% Tu s10: Hôm qua, Minh mượn sách ở thư viện -> Hôm qua, Minh mượn sách mới ở thư viện (2 cay chuan)
derived('s10_adjp', 's10', adjp,
    ['hôm qua', ',', 'minh', 'mượn', 'sách', 'mới', 'ở', 'thư viện'],
    [s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách'), adjp(adj('mới'))), pp(p('ở'), np(n('thư viện'))))),
     s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách'), adjp(adj('mới')))), pp(p('ở'), np(n('thư viện'))))]).
