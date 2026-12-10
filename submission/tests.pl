:- encoding(utf8).

% =========================================================================
% Bo kiem thu cua nhom: 5 cau mo ho + 8 cap (chuoi bi bac bo - cau doi chung)
% Dinh dang: test_case(Id, Tokens, ExpectedTrees).  [] = chuoi phai bi bac bo.
% =========================================================================

% --- A. Cac cau mo ho (ky vong 2 cay: PP gan vao VP hoac gan vao S) ---

% tc01: Giảng viên đang làm việc tại thư viện. (noi dong tu + PP)
test_case(tc01,
    ['giảng viên', 'đang', 'làm việc', 'tại', 'thư viện'],
    [s(np(n('giảng viên')), vp(advp(adv('đang')), v('làm việc'), pp(p('tại'), np(n('thư viện'))))),
     s(np(n('giảng viên')), vp(advp(adv('đang')), v('làm việc')), pp(p('tại'), np(n('thư viện'))))]).

% tc02: Anh thủ thư đó rất thích đọc sách ở thư viện. (PP gan VP ngoai hoac S; VP bo ngu khong nhan PP)
test_case(tc02,
    ['anh', 'thủ thư', 'đó', 'rất', 'thích', 'đọc', 'sách', 'ở', 'thư viện'],
    [s(np(n('anh'), np(n('thủ thư'), dem('đó'))), vp(advp(adv('rất')), v('thích'), vp(v('đọc'), np(n('sách'))), pp(p('ở'), np(n('thư viện'))))),
     s(np(n('anh'), np(n('thủ thư'), dem('đó'))), vp(advp(adv('rất')), v('thích'), vp(v('đọc'), np(n('sách')))), pp(p('ở'), np(n('thư viện'))))]).

% tc03: Tối qua, An không học bài ở nhà. (trang ngu thoi gian + phu dinh + PP)
test_case(tc03,
    ['tối qua', ',', 'an', 'không', 'học', 'bài', 'ở', 'nhà'],
    [s(advp_time('tối qua'), ',', np(pn('an')), vp(neg('không'), v('học'), np(n('bài')), pp(p('ở'), np(n('nhà'))))),
     s(advp_time('tối qua'), ',', np(pn('an')), vp(neg('không'), v('học'), np(n('bài'))), pp(p('ở'), np(n('nhà'))))]).

% tc04: Minh đã không mượn sách ở thư viện. (pho tu the + phu dinh + PP)
test_case(tc04,
    ['minh', 'đã', 'không', 'mượn', 'sách', 'ở', 'thư viện'],
    [s(np(pn('minh')), vp(advp(adv('đã')), neg('không'), v('mượn'), np(n('sách')), pp(p('ở'), np(n('thư viện'))))),
     s(np(pn('minh')), vp(advp(adv('đã')), neg('không'), v('mượn'), np(n('sách'))), pp(p('ở'), np(n('thư viện'))))]).

% tc05: Thủ thư đó đang tìm hai cuốn sách cũ trong thư viện. (NP so tu + don vi + tinh tu, roi PP)
test_case(tc05,
    ['thủ thư', 'đó', 'đang', 'tìm', 'hai', 'cuốn', 'sách', 'cũ', 'trong', 'thư viện'],
    [s(np(n('thủ thư'), dem('đó')), vp(advp(adv('đang')), v('tìm'), np(det(cd('hai')), np(np(un('cuốn'), n('sách')), adjp(adj('cũ')))), pp(p('trong'), np(n('thư viện'))))),
     s(np(n('thủ thư'), dem('đó')), vp(advp(adv('đang')), v('tìm'), np(det(cd('hai')), np(np(un('cuốn'), n('sách')), adjp(adj('cũ'))))), pp(p('trong'), np(n('thư viện'))))]).

% --- B. Cac cap toi thieu: chuoi sai (ky vong []) va cau doi chung dung ngay sau ---

% Cap 1 - Subcat: noi dong tu 'mỉm cười' khong nhan tan ngu
test_case(tc06, ['an', 'mỉm cười', 'báo'], []).
test_case(tc07, ['an', 'xem', 'báo'],
    [s(np(pn('an')), vp(v('xem'), np(n('báo'))))]).

% Cap 2 - unit_for/2: 'quyển' khong di voi 'báo'
test_case(tc08, ['an', 'tìm', 'quyển', 'báo'], []).
test_case(tc09, ['an', 'tìm', 'quyển', 'sách'],
    [s(np(pn('an')), vp(v('tìm'), np(un('quyển'), n('sách'))))]).

% Cap 3 - AdvType: 'rất' (degree_adverb) khong dung truoc dong tu 'đọc'
test_case(tc10, ['lan', 'rất', 'đọc', 'sách'], []).
test_case(tc11, ['lan', 'đang', 'đọc', 'sách'],
    [s(np(pn('lan')), vp(advp(adv('đang')), v('đọc'), np(n('sách'))))]).

% Cap 4 - Kind: danh tu xung ho 'anh' chi di voi NP chi nguoi
test_case(tc12, ['anh', 'sách', 'đang', 'nghỉ'], []).
test_case(tc13, ['anh', 'sinh viên', 'đang', 'nghỉ'],
    [s(np(n('anh'), np(n('sinh viên'))), vp(advp(adv('đang')), v('nghỉ')))]).

% Cap 5 - Kind: chu ngu phai chi nguoi (sai trat tu chu ngu - tan ngu)
test_case(tc14, ['sách', 'mượn', 'minh'], []).
test_case(tc15, ['minh', 'mượn', 'sách'],
    [s(np(pn('minh')), vp(v('mượn'), np(n('sách'))))]).

% Cap 6 - Kind: tan ngu khong duoc la danh tu chi noi chon (thieu gioi tu)
test_case(tc16, ['an', 'học', 'nhà'], []).
test_case(tc17, ['an', 'học', 'ở', 'nhà'],
    [s(np(pn('an')), vp(v('học'), pp(p('ở'), np(n('nhà'))))),
     s(np(pn('an')), vp(v('học')), pp(p('ở'), np(n('nhà'))))]).

% Cap 7 - CdOk: so tu + danh tu co don vi phai co danh tu chi don vi
test_case(tc18, ['minh', 'mượn', 'hai', 'sách'], []).
test_case(tc19, ['minh', 'mượn', 'hai', 'cuốn', 'sách'],
    [s(np(pn('minh')), vp(v('mượn'), np(det(cd('hai')), np(un('cuốn'), n('sách')))))]).

% Cap 8 - Trat tu trong VP: pho tu the dung truoc phu dinh
test_case(tc20, ['lan', 'không', 'đã', 'đọc', 'sách'], []).
test_case(tc21, ['lan', 'đã', 'không', 'đọc', 'sách'],
    [s(np(pn('lan')), vp(advp(adv('đã')), neg('không'), v('đọc'), np(n('sách'))))]).
