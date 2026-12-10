:- module(corpus_seed, [seed/4, seed_alternative/2]).
:- encoding(utf8).

% s01: Lan đang mỉm cười.
seed('s01', ['h1'], ['lan', 'đang', 'mỉm cười'], s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười')))).

% s02: Các sinh viên đang làm bài.
seed('s02', ['h2', 'h3'], ['các', 'sinh viên', 'đang', 'làm', 'bài'], s(np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('làm'), np(n('bài'))))).

% s03: Lan đang đọc sách.
seed('s03', ['h2'], ['lan', 'đang', 'đọc', 'sách'], s(np(pn('lan')), vp(advp(adv('đang')), v('đọc'), np(n('sách'))))).

% s04: Minh mượn hai cuốn sách mới.
seed('s04', ['h2', 'h3'], ['minh', 'mượn', 'hai', 'cuốn', 'sách', 'mới'], s(np(pn('minh')), vp(v('mượn'), np(det(cd('hai')), np(np(un('cuốn'), n('sách')), adjp(adj('mới'))))))).

% s05: Hoa đã trả sách.
seed('s05', ['h2'], ['hoa', 'đã', 'trả', 'sách'], s(np(pn('hoa')), vp(advp(adv('đã')), v('trả'), np(n('sách'))))).

% s06: Anh sinh viên đó rất thích đọc sách.
seed('s06', ['h2', 'h3'], ['anh', 'sinh viên', 'đó', 'rất', 'thích', 'đọc', 'sách'], s(np(n('anh'), np(n('sinh viên'), dem('đó'))), vp(advp(adv('rất')), v('thích'), vp(v('đọc'), np(n('sách')))))).

% s07: Nam đang đọc một cuốn sách rất hay.
seed('s07', ['h2', 'h3'], ['nam', 'đang', 'đọc', 'một', 'cuốn', 'sách', 'rất', 'hay'], s(np(pn('nam')), vp(advp(adv('đang')), v('đọc'), np(det(cd('một')), np(np(un('cuốn'), n('sách')), adjp(adv('rất'), adj('hay'))))))).

% s08: Anh ấy đang tìm một cuốn tạp chí cũ.
seed('s08', ['h2', 'h3'], ['anh ấy', 'đang', 'tìm', 'một', 'cuốn', 'tạp chí', 'cũ'], s(np(pn('anh ấy')), vp(advp(adv('đang')), v('tìm'), np(det(cd('một')), np(np(un('cuốn'), n('tạp chí')), adjp(adj('cũ'))))))).

% s09: Sáng nay, Nam học bài ở thư viện.
seed('s09', ['h2', 'h4'], ['sáng nay', ',', 'nam', 'học', 'bài', 'ở', 'thư viện'], s(advp_time('sáng nay'), ',', np(pn('nam')), vp(v('học'), np(n('bài')), pp(p('ở'), np(n('thư viện')))))).

% s10: Hôm qua, Minh mượn sách ở thư viện.
seed('s10', ['h2', 'h4'], ['hôm qua', ',', 'minh', 'mượn', 'sách', 'ở', 'thư viện'], s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách')), pp(p('ở'), np(n('thư viện')))))).

% s11: Hoa đang học ở nhà.
seed('s11', ['h1', 'h4'], ['hoa', 'đang', 'học', 'ở', 'nhà'], s(np(pn('hoa')), vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('nhà')))))).

% s12: Các sinh viên đang đọc sách trong thư viện.
seed('s12', ['h2', 'h3', 'h4'], ['các', 'sinh viên', 'đang', 'đọc', 'sách', 'trong', 'thư viện'], s(np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('đọc'), np(n('sách')), pp(p('trong'), np(n('thư viện')))))).

% s13: Lan không đọc sách.
seed('s13', ['h2', 'h5'], ['lan', 'không', 'đọc', 'sách'], s(np(pn('lan')), vp(neg('không'), v('đọc'), np(n('sách'))))).

% s14: Minh chưa trả sách.
seed('s14', ['h2', 'h5'], ['minh', 'chưa', 'trả', 'sách'], s(np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('sách'))))).

% s15: Sinh viên này không nộp bài.
seed('s15', ['h2', 'h3', 'h5'], ['sinh viên', 'này', 'không', 'nộp', 'bài'], s(np(n('sinh viên'), dem('này')), vp(neg('không'), v('nộp'), np(n('bài'))))).

% s16: Hôm nay, Nam nghỉ.
seed('s16', ['h1', 'h4'], ['hôm nay', ',', 'nam', 'nghỉ'], s(advp_time('hôm nay'), ',', np(pn('nam')), vp(v('nghỉ')))).

% s17: Sinh viên này mượn một cuốn sách.
seed('s17', ['h2', 'h3'], ['sinh viên', 'này', 'mượn', 'một', 'cuốn', 'sách'], s(np(n('sinh viên'), dem('này')), vp(v('mượn'), np(det(cd('một')), np(un('cuốn'), n('sách')))))).

% s18: An tìm ba quyển sách cũ.
seed('s18', ['h2', 'h3'], ['an', 'tìm', 'ba', 'quyển', 'sách', 'cũ'], s(np(pn('an')), vp(v('tìm'), np(det(cd('ba')), np(np(un('quyển'), n('sách')), adjp(adj('cũ'))))))).

% s19: Tuần trước, Minh trả tạp chí.
seed('s19', ['h2', 'h4'], ['tuần trước', ',', 'minh', 'trả', 'tạp chí'], s(advp_time('tuần trước'), ',', np(pn('minh')), vp(v('trả'), np(n('tạp chí'))))).

% s20: Nam không mượn tờ báo.
seed('s20', ['h2', 'h3', 'h5'], ['nam', 'không', 'mượn', 'tờ', 'báo'], s(np(pn('nam')), vp(neg('không'), v('mượn'), np(un('tờ'), n('báo'))))).

seed_alternative('s09', s(advp_time('sáng nay'), ',', np(pn('nam')), vp(v('học'), np(n('bài'))), pp(p('ở'), np(n('thư viện'))))).
seed_alternative('s10', s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách'))), pp(p('ở'), np(n('thư viện'))))).
seed_alternative('s11', s(np(pn('hoa')), vp(advp(adv('đang')), v('học')), pp(p('ở'), np(n('nhà'))))).
seed_alternative('s12', s(np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('đọc'), np(n('sách'))), pp(p('trong'), np(n('thư viện'))))).
