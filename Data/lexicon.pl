:- module(lexicon, [entry/2, unit_for/2]).
:- encoding(utf8).

% entry(Token, LexicalClass). Multi-syllable entries use one atom.

entry('lan', proper_name).
entry('minh', proper_name).
entry('hoa', proper_name).
entry('nam', proper_name).
entry('an', proper_name).

entry('sinh viên', person_noun).
entry('giảng viên', person_noun).
entry('thủ thư', person_noun).

entry('sách', object_noun).
entry('báo', object_noun).
entry('tạp chí', object_noun).
entry('máy tính', object_noun).

entry('thư viện', place_noun).
entry('nhà', place_noun).
entry('lớp', place_noun).

entry('mới', adjective).
entry('cũ', adjective).
entry('hay', adjective).
entry('khó', adjective).

entry('mỉm cười', intransitive).
entry('học', intransitive).
entry('làm việc', intransitive).
entry('nghỉ', intransitive).

entry('đọc', transitive).
entry('mượn', transitive).
entry('trả', transitive).
entry('tìm', transitive).
entry('xem', transitive).

entry('một', cardinal).
entry('hai', cardinal).
entry('ba', cardinal).

entry('các', determiner).
entry('những', determiner).
entry('mỗi', determiner).

entry('cuốn', unit_noun).
entry('quyển', unit_noun).
entry('tờ', unit_noun).
entry('cái', unit_noun).
entry('con', unit_noun).

entry('này', demonstrative).
entry('đó', demonstrative).

entry('ở', preposition).
entry('trong', preposition).
entry('tại', preposition).

entry('không', negation).
entry('chưa', negation).

entry('hôm qua', time_adverb).
entry('hôm nay', time_adverb).
entry('sáng nay', time_adverb).
entry('tuần trước', time_adverb).
entry('tối qua', time_adverb).

entry('bài', object_noun).
entry('nộp', transitive).
entry('thích', transitive).
entry('làm', transitive).
entry('học', transitive).
entry('thích', vp_complement_verb).
entry('anh', title_noun).
entry('anh ấy', pronoun).
entry('đang', aspect_adverb).
entry('đã', aspect_adverb).
entry('rất', degree_adverb).

% unit_for(UnitNoun, HeadNoun) specifies the project inventory.
unit_for('cuốn', 'sách').
unit_for('cuốn', 'tạp chí').
unit_for('quyển', 'sách').
unit_for('tờ', 'báo').
