# PROMPT HOÀN CHỈNH — Đồ án "Bộ phân tích cú pháp DCG cho tiếng Việt"

Cách dùng: điền khối [THÔNG TIN NHÓM], mở Claude Code tại `D:\TongHop-TaiLieu\NNHOC_MayTinh\Project`, rồi dán toàn bộ phần nằm giữa hai dòng đánh dấu bên dưới.

=== BẮT ĐẦU PROMPT ===

Bạn sẽ thực hiện trọn vẹn đồ án học phần **Ngôn ngữ học máy tính**: "Bộ phân tích cú pháp DCG cho tiếng Việt" bằng SWI-Prolog, gồm văn phạm CFG → DCG, dữ liệu phái sinh, bộ kiểm thử, đối chiếu kết quả, báo cáo PDF và gói ZIP để nộp. Trao đổi với tôi bằng tiếng Việt. Hạn nộp: **20/12/2026**.

## [THÔNG TIN NHÓM] — tôi điền

- Thành viên 1: [Họ và tên] — [MSSV]
- Thành viên 2: [Họ và tên] — [MSSV]   ← xoá dòng này nếu làm một mình
- Lớp: [DCT123C?] · Học phần: Ngôn ngữ học máy tính · HK1 / 2026–2027
- Phân công thực tế: [ai làm phần nào]

Nếu khối này còn để trống, dùng placeholder `[Họ và tên]`, `[MSSV]` trong báo cáo và nhắc tôi điền trước khi xuất PDF.

---

## 1. Nguồn tài liệu và môi trường

Thư mục gốc: `D:\TongHop-TaiLieu\NNHOC_MayTinh\Project`

| Đường dẫn | Nội dung |
|---|---|
| `req/*.png` (10 ảnh) | Đề bài đầy đủ. **Đọc hết trước khi làm** |
| `Conventions/*.png` (5 ảnh) | conventions.pdf: quy ước token, tệp dữ liệu, nhãn và dạng cây |
| `Template/*.png` (4 ảnh) | Mẫu báo cáo (report_template) |
| `Data/corpus_seed.pl` | 20 câu hạt giống: `seed(Id, HienTuong, Tokens, CayChinh)` + `seed_alternative(Id, Cay)` |
| `Data/lexicon.pl` | Từ vựng: `entry(Tu, Lop)`, `unit_for(DonVi, DanhTu)` (module `lexicon`) |

- SWI-Prolog 11.1.1: `D:\swipl\bin\swipl.exe`, **không có trong PATH**. Trong Git Bash gọi `/d/swipl/bin/swipl.exe`.
- Có sẵn Microsoft Word và Python 3.13 với `python-docx` để làm báo cáo. Không có pandoc hay LaTeX.
- Console Windows có thể hiển thị sai tiếng Việt, nên mọi kết quả cần đọc hãy ghi ra tệp UTF-8 (`open(F, write, S, [encoding(utf8)])`).
- Ảnh đề có độ phân giải thấp. Mục 4 dưới đây đã chép lại các quy ước quan trọng. Nếu thấy prompt mâu thuẫn với ảnh đề, **theo ảnh đề** và báo lại cho tôi.

## 2. Sản phẩm nộp và thang điểm

ZIP tên `MSSV_DCG.zip` (làm cặp: `MSSV1_MSSV2_DCG.zip`), 6 tệp nằm cùng một thư mục:

| Tệp | Nội dung |
|---|---|
| `report.pdf` | Báo cáo theo mẫu: CFG, bảng đối chiếu CFG–DCG, dữ liệu, kết quả, đóng góp |
| `grammar.pl` | Văn phạm DCG |
| `lexicon.pl` | Bản sao **giống hệt từng byte** tệp được cấp |
| `corpus_seed.pl` | Bản sao **giống hệt từng byte** tệp được cấp |
| `derived.pl` | ≥18 bản ghi `derived/5` |
| `tests.pl` | Các ca `test_case/3` |

Thang 10 điểm: CFG (phủ H1–H5, đúng dạng cây, chỉ ra luật mơ hồ và luật đệ quy trái) **2.0** · DCG (tương ứng CFG, tạo đúng cây chuẩn trên tập hạt giống **và trên tập kiểm tra ẩn của giảng viên**) **2.5** · Tham số phụ mang thông tin cú pháp **1.0** · Dữ liệu phái sinh (cây chuẩn đúng, đúng quy ước, đủ số) **1.5** · Bộ kiểm thử của nhóm **1.0** · Đối chiếu kết quả và phân tích lỗi **1.0** · Tính đầy đủ và hình thức bài nộp **1.0**.

**Tập kiểm tra ẩn của giảng viên:** 10 câu thăm dò ở H1–H5, dùng cùng từ vựng, có cây chuẩn theo conventions (một câu đạt khi văn phạm tạo đúng các cây chuẩn, không thừa, không thiếu), cộng 9 chuỗi phải bị bác bỏ (văn phạm trả về `[]`): sai trật tự, thiếu thành phần, hoặc chứa từ ngoài từ vựng. Văn phạm chỉ khớp 20 câu mẫu sẽ mất điểm. **Phải viết luật tổng quát.**

## 3. Ràng buộc bắt buộc

1. `grammar.pl` **chỉ gồm luật DCG**, cộng các chỉ thị `:- encoding(utf8).` và `:- ensure_loaded(lexicon).` (đúng dòng này). **Không định nghĩa vị từ Prolog thường** (helper). Mọi điều kiện đặt trong `{ }` của luật, chỉ dùng built-in (`entry/2`, `unit_for/2`, `append/2`, `=..`, `\==`, `\+`, `;` ...).
2. Ký hiệu khởi đầu là `s//1`. Truy vấn chuẩn: `phrase(s(T), Tokens)`. `grammar.pl` **không phải module** để `?- [grammar].` dùng được ngay.
3. Không thêm từ mới. Mọi từ đi qua `entry/2` (và `unit_for/2`). Không viết từ tiếng Việt cụ thể trong luật; token duy nhất được viết thẳng là `','`.
4. Không đọc `corpus_seed.pl`, không gắn sẵn cây theo mã câu hay theo danh sách token.
5. `?- [grammar].` không lỗi, **không cảnh báo** (singleton, discontiguous, clauses not together...). Gom các mệnh đề cùng vị từ vào một chỗ.
6. Mọi truy vấn `findall(T, phrase(s(T), Toks), Ts)` phải dừng. Từ ngoài từ vựng chỉ cho `[]`. **Không có đệ quy trái.**
7. Mỗi ký hiệu không kết thúc có **tham số đầu tiên là cây** (hoặc danh sách cây con, với ký hiệu phụ) của nó. Tham số phụ mang đặc trưng đặt **sau**.
8. Không mơ hồ giả: cùng một cây không được sinh ra bằng hai đường luật.
9. Không sửa `Data/lexicon.pl`, `Data/corpus_seed.pl`. Chỉ chép sang thư mục làm việc và kiểm SHA-256.
10. Cây chuẩn trong `derived.pl` và `tests.pl` phải **viết tay theo quy ước, trước khi chạy văn phạm**. Tuyệt đối không chép kết quả của văn phạm vào làm cây chuẩn. Khi văn phạm và cây chuẩn lệch nhau, dựa vào quy ước (Mục 4.3) để xác định bên nào sai.
11. Mọi tệp `.pl` dùng UTF-8 (không BOM), chuẩn Unicode NFC, có `:- encoding(utf8).` ở dòng đầu.

## 4. Quy ước (chép từ conventions.pdf)

### 4.1 Token

- Chữ thường, chuẩn NFC. Mục từ nhiều tiếng là **một** atom có dấu cách: `'mỉm cười'`, `'sinh viên'`, `'hôm nay'`. Viết đúng như trong `lexicon.pl`.
- Atom có dấu cách luôn đặt trong nháy đơn. `'lan'` và `lan` là cùng một atom.
- Cụm từ không có trong từ vựng như một mục từ thì gồm nhiều token: *học bài* = `'học', 'bài'`.
- Dấu phẩy sau trạng ngữ thời gian đầu câu là token riêng `','`. Không dùng dấu phẩy ở vị trí khác. Bỏ dấu câu cuối câu.
- Ví dụ: *Sáng nay, Nam học bài ở thư viện.* ⇒ `['sáng nay', ',', 'nam', 'học', 'bài', 'ở', 'thư viện']`

### 4.2 Lớp từ (`entry/2`) → nhãn lá trong cây

| Lớp | Nhãn | Từ |
|---|---|---|
| proper_name | pn | lan, minh, hoa, nam, an |
| pronoun | pn | anh ấy |
| person_noun | n | sinh viên, giảng viên, thủ thư |
| object_noun | n | sách, báo, tạp chí, máy tính, bài |
| place_noun | n | thư viện, nhà, lớp |
| title_noun | n | anh |
| unit_noun | un | cuốn, quyển, tờ, cái, con |
| intransitive | v | mỉm cười, học, làm việc, nghỉ |
| transitive | v | đọc, mượn, trả, tìm, xem, nộp, thích, làm, học |
| vp_complement_verb | v | thích |
| aspect_adverb | adv | đang, đã |
| degree_adverb | adv | rất (trong advp trước động từ, hoặc trong adjp) |
| negation | neg | không, chưa |
| adjective | adj | mới, cũ, hay, khó |
| determiner | det | các, những, mỗi |
| cardinal | cd | một, hai, ba |
| demonstrative | dem | này, đó |
| preposition | p | ở, trong, tại |
| time_adverb | advp_time | hôm qua, hôm nay, sáng nay, tuần trước, tối qua |

`unit_for/2` chỉ có: cuốn–sách, cuốn–tạp chí, quyển–sách, tờ–báo. Nhãn phạm trù: `s, np, vp, pp, advp, advp_time, adjp, det, dem, pn, n, un, v, adv, neg, adj, cd, p`. Cây chỉ chứa các thành phần thực sự xuất hiện, không có phần tử giữ chỗ `none`.

### 4.3 Dạng cây (chữ in hoa là biến đại diện; phần trong `[...]` có thể vắng)

| Cấu trúc | Dạng cây |
|---|---|
| Câu | `s(NP, VP)` |
| Trạng ngữ thời gian đầu câu | `s(advp_time(T), ',', NP, VP)`: bốn con cùng cấp của `s` |
| Cụm giới từ nơi chốn | `pp(p(P), NP)`, là **con cuối của vp hoặc con cuối của s**. Vì vậy câu có PP nơi chốn ở cuối luôn có **hai** cây chuẩn (s09–s12) |
| Cụm động từ | `vp([ADVP], [neg(W)], v(V), [bổ ngữ], [PP])`: các con nằm **phẳng** trong vp |
| Phó từ trước động từ | `advp(adv(A))` cho *đang, đã*; cũng dùng cho *rất* đứng trước *thích* (s06) |
| Phủ định | `neg(W)` đứng ngay trước `v(V)`: `vp(neg('không'), v('đọc'), …)` |
| Bổ ngữ của động từ | Ngoại động từ: một NP. Động từ *thích* (lớp vp_complement_verb): một VP không có phó từ, `vp(v(V))` hoặc `vp(v(V), NP)` |
| Danh từ riêng, đại từ | `np(pn(W))` |
| Danh từ không có đơn vị | `np(n(N), [ADJP], [DEM])`: `np(n('sách'))`, `np(n('sách'), adjp(adj('cũ')))`, `np(n('sinh viên'), dem('này'))` |
| Đơn vị + danh từ | Không có bổ ngữ: `np(un(U), n(N))`. Có ADJP hoặc DEM thì lồng vào NP ngoài: `np(np(un(U), n(N)), [ADJP], [DEM])`. Cặp U–N phải có trong `unit_for/2` |
| Cụm tính từ | `adjp(adj(A))` hoặc `adjp(adv('rất'), adj(A))`; luôn đứng trước chỉ định từ nếu có cả hai |
| Định từ | `np(det(D), NP)`: `np(det('các'), np(n('sinh viên')))` |
| Số từ | `np(det(cd(C)), NP)`: `np(det(cd('một')), np(un('cuốn'), n('sách')))` |
| Danh từ xưng hô | `np(n(T), NP)`: `np(n('anh'), np(n('sinh viên'), dem('đó')))` |

Ví dụ: s07 *Nam đang đọc một cuốn sách rất hay* ⇒
`s(np(pn('nam')), vp(advp(adv('đang')), v('đọc'), np(det(cd('một')), np(np(un('cuốn'), n('sách')), adjp(adv('rất'), adj('hay'))))))`

### 4.4 Thuật ngữ đối chiếu (đề Mục 4.3)

Với mỗi câu: **Kỳ vọng** K = số cây chuẩn (0 với chuỗi phải bác bỏ). **Trả về** N = `length` của `findall` (tính cả cây trùng). **Khớp** M = số cây chuẩn G mà `phrase(s(G), Tokens)` thành công. **Thiếu** = K − M. **Thừa** = N − M. **Đạt** khi thiếu = 0 và thừa = 0. Nếu `Ts` chứa hai cây giống hệt nhau thì văn phạm có mơ hồ giả; cây trùng tính vào số thừa và phải được giải thích trong báo cáo.

## 5. Thiết kế văn phạm (đã thử bằng nguyên mẫu: 20/20 câu hạt giống, không cây trùng)

### 5.1 CFG (bước 1, chưa có đặc trưng; một phạm trù V chung)

```
S        → TIMEOPT NP VP PPOPT          Hôm nay , Nam nghỉ
TIMEOPT  → ε | ADVP_TIME ','            Hôm nay ,
PPOPT    → ε | PP                       ở thư viện
PP       → P NP                         ở thư viện
VP       → ADVPOPT NEGOPT V COMP PPOPT  đang đọc sách ở nhà
ADVPOPT  → ε | ADVP
ADVP     → ADV                          đang / rất
NEGOPT   → ε | NEG                      không
COMP     → ε | NP | VPB                 sách / đọc sách
VPB      → V | V NP                     nghỉ / đọc sách   (VP bổ ngữ của thích, không phó từ)
NP       → PN                           Lan / anh ấy
NP       → DET NP                       các sinh viên
DET      → CD                           hai (→ det(cd(...)))
NP       → N NP                         anh sinh viên đó  (danh từ xưng hô)
NP       → N ADJPOPT DEMOPT             sách cũ này
NP       → UN N                         cuốn sách
NP       → NP ADJP DEMOPT | NP DEM      cuốn sách mới này   ← ĐỆ QUY TRÁI
ADJP     → ADJ | ADV ADJ                mới / rất hay
ADJPOPT  → ε | ADJP ;  DEMOPT → ε | DEM
+ luật từ vựng: PN, N, UN, V, ADV, NEG, ADJ, DET, CD, DEM, P, ADVP_TIME → lấy từ lớp tương ứng trong lexicon.pl
```

Bạn được phép tinh chỉnh, nhưng phải giữ được ba điểm cần trình bày trong báo cáo:
- **Mơ hồ:** `PPOPT` xuất hiện cả cuối VP lẫn cuối S, nên PP có thể gắn vào VP hoặc S (đúng ý đồ của s09–s12). Ngoài ra `NP → DET NP` và `NP → N NP` ở dạng CFG thuần cho phép chồng chất (*các các…*) và nhận *sách sinh viên…*.
- **Đệ quy trái:** `NP → NP ADJP DEMOPT` (khớp dạng cây `np(np(un,n), …)`). Trong DCG luật này làm `phrase` lặp vô hạn, nên phải viết lại: NP con bên trái thay bằng ký hiệu không đệ quy `np_unit` (vẫn sinh nhãn `np`).
- **Ký hiệu phụ** (`TIMEOPT`, `PPOPT`, `ADVPOPT`, `NEGOPT`, `COMP`, `ADJPOPT`, `DEMOPT`) **không tạo nút**. Trong DCG chúng trả về danh sách cây con, và luật `s`/`vp`/`np` ghép phẳng chúng bằng `append/2` + `=..`. Điều này giữ cây phẳng đúng quy ước mà không phải liệt kê hàng chục luật VP.

### 5.2 Kiến trúc DCG (tham số đầu = cây; đặc trưng theo sau)

```
s(T)                         -- T =.. [s | TimeKids ++ [NP, VP] ++ PPKids], NP có Sem = hum
time_opt(Kids)               -- [] hoặc [advp_time(W), ',']
pp_opt(Kids) ; pp(Tree)      -- pp(p(P), NP) với NP có Sem = place
vp(T)                        -- advp_opt(Kids, Kind), neg_opt(Kids), v(Tree, Sub, Word),
                                 { Kind \== deg ; entry(Word, vp_complement_verb) },
                                 vcomp(Kids, Sub), pp_opt(Kids)
vcomp(Kids, Sub)             -- intr → [] ; tr → [NP] với Sem \== place ; vpc → [VPB]
vp_bare(Tree)                -- vp(v(V)) [intransitive] | vp(v(V), NP) [transitive, V không thuộc vp_complement_verb]
v(Tree, Sub, Word)           -- 3 luật từ vựng: intransitive / transitive / vp_complement_verb
np(Tree, Sem)                -- pn (proper_name | pronoun, Sem = hum)
                             -- det + np_core
                             -- cd + np_core, với ràng buộc đơn vị (xem 5.3)
                             -- title_noun + (np_core có Sem = hum | proper_name)
                             -- np_core
np_core(Tree, Sem, Head, HasUnit)
                             -- n(N) adjp_opt dem_opt → np(n(N), …) phẳng, HasUnit = no
                             -- np_unit không bổ ngữ → np(un(U), n(N)), HasUnit = yes
                             -- np_unit + (adjp_opt, dem_opt; danh sách bổ ngữ ≠ []) → np(np(un,n), …)
np_unit(Tree, Sem, Head)     -- un(U) n(N) với unit_for(U, N) → np(un(U), n(N))
noun(N, Sem)                 -- person_noun → hum ; object_noun → obj ; place_noun → place
adjp_opt(Kids) ; dem_opt(Kids) ; prep(Tree) ; ...
```

Cẩn thận chỗ dễ sinh mơ hồ giả: với NP có đơn vị nhưng không có bổ ngữ, chỉ được sinh `np(un,n)`, không được sinh thêm `np(np(un,n))`. Lớp NP phải phân tầng (det/cd/title chỉ bọc `np_core`) để không chồng định từ và không có đệ quy.

### 5.3 Tham số phụ mang thông tin cú pháp (đề yêu cầu ≥1; làm cả 5)

| # | Đặc trưng | Giá trị | Hợp nhất ở đâu | Chuỗi bị chặn (CFG bước 1 vẫn nhận) |
|---|---|---|---|---|
| F1 | Khung động từ | intr / tr / vpc | `v//3` ↔ `vcomp//2` | *hoa nghỉ sách*, *minh mượn* |
| F2 | Lớp nghĩa NP | hum / obj / place | chủ ngữ = hum; tân ngữ ≠ place; NP trong PP = place | *sách đọc lan*, *hoa học nhà*, *lan đọc sách ở sách* |
| F3 | Đơn vị–danh từ | `unit_for(U,N)` | `np_unit` | *an tìm quyển báo* |
| F4 | Số từ cần đơn vị | Head, HasUnit | NP có `det(cd)`: nếu danh từ có cặp trong `unit_for/2` thì phải có đơn vị | *minh mượn hai sách* (còn *nam làm hai bài*, *hai sinh viên* vẫn nhận) |
| F5 | Loại phó từ | asp / deg | `advp_opt` ↔ `v`: *rất* trước động từ chỉ khi động từ thuộc vp_complement_verb | *lan rất đọc sách* |

Ràng buộc cấu trúc (không cần đặc trưng): pn không nhận det/dem/adjp (*các lan đọc sách*); VP bổ ngữ của *thích* không có phó từ, phủ định hay PP (*nam thích đang đọc sách*); trạng ngữ thời gian chỉ đứng đầu câu và phải có `','`.

### 5.4 Quyết định thiết kế mặc định (ghi vào `docs/decisions.md` và báo cáo)

- D1. Tân ngữ là NP có Sem ≠ place (nhận cả người: *Minh tìm Lan*).
- D2. Ràng buộc số từ–đơn vị như F4.
- D3. Danh từ xưng hô *anh* + (NP danh từ chỉ người | tên riêng): *anh sinh viên đó*, *anh Nam*.
- D4. *rất* trước động từ chỉ đi với động từ có mục vp_complement_verb (như F5).
- D5. ADVP và NEG có thể cùng xuất hiện theo thứ tự ADVP NEG, đúng khuôn `vp([ADVP],[neg],…)`. Ghi nhận là hạn chế (nhận cả *đã chưa*).
- D6. VP bổ ngữ của *thích* không nhận chính *thích* làm động từ.
- D7. `derived.pl`, `tests.pl` là tệp sự kiện thường (không module), có `:- encoding(utf8).`

## 6. Quy trình theo giai đoạn

Cấu trúc thư mục cần tạo:

```
Project/
  Data/      (gốc, KHÔNG đụng)
  dcg/       grammar.pl, lexicon.pl*, corpus_seed.pl*, derived.pl, tests.pl   (* = bản chép)
  tools/     eval.pl, robust.pl        ← công cụ của nhóm, KHÔNG nộp
  docs/      cfg.md, decisions.md, devlog.md
  results/   per_sentence.csv, summary.md, robust_*.txt
  report/    build_report.py, report.docx, report.pdf
  dist/      <MSSV>_DCG/ và <MSSV>_DCG.zip
```

**GĐ0 — Chuẩn bị.** Đọc toàn bộ ảnh trong `req/`, `Conventions/`, `Template/`. Tạo cây thư mục. Chép `lexicon.pl`, `corpus_seed.pl` sang `dcg/` và so SHA-256 với `Data/`.

**GĐ1 — CFG.** Viết `docs/cfg.md`: bảng luật CFG (STT, luật, ví dụ cụm từ), chỉ rõ luật gây mơ hồ và luật đệ quy trái, cùng bảng ánh xạ luật → dạng cây trong Mục 4.3. Viết `docs/decisions.md`. ➜ **DỪNG, trình bày tóm tắt CFG và D1–D7 để tôi duyệt.**

**GĐ2 — DCG cơ bản + công cụ đánh giá.** Viết `dcg/grammar.pl` theo Mục 5.2 (chưa cần đủ đặc trưng) và `tools/eval.pl` theo Mục 9. Tiêu chí: `[grammar].` im lặng, **20/20 câu hạt giống đạt**, không cây trùng.

**GĐ3 — Tham số phụ.** Thêm F1–F5. Viết `tools/robust.pl` theo Mục 9. Tiêu chí: vẫn 20/20, mọi chuỗi ở cột "bị chặn" của 5.3 trả về `[]`, và đọc soát danh sách các hoán vị/xoá token mà văn phạm vẫn nhận (mỗi chuỗi được nhận phải là câu tiếng Việt đúng). Ghi mọi lỗi phát hiện và cách sửa vào `docs/devlog.md`; tệp này là nguyên liệu cho mục Phân tích lỗi.

**GĐ4 — `derived.pl`** (Mục 7). Viết cây chuẩn bằng tay theo 4.3 **trước**, sau đó chạy `eval`. Lệch ở đâu thì phân xử theo quy ước và ghi vào devlog.

**GĐ5 — `tests.pl`** (Mục 8).

**GĐ6 — Giả lập tập ẩn.** Tự viết thêm khoảng 15 câu thăm dò mới (tổ hợp từ chưa xuất hiện trong hạt giống, phủ đủ H1–H5, ví dụ *Các giảng viên đã xem những cuốn tạp chí mới*, *Tối qua, An làm việc ở nhà*, *Thủ thư đó chưa tìm ba tờ báo cũ*, *Minh rất thích đọc báo ở nhà*) kèm cây chuẩn viết tay, và khoảng 15 chuỗi sai (trật tự, thiếu thành phần, từ lạ). Lưu ở `tools/probes.pl`; có thể đưa vài ca hay nhất vào `tests.pl`. Sửa văn phạm nếu lộ lỗi, sửa xong chạy lại toàn bộ.

**GĐ7 — Báo cáo** (Mục 10). ➜ **DỪNG trước khi xuất PDF** nếu thông tin nhóm còn trống.

**GĐ8 — Đóng gói và kiểm cuối** (Mục 11).

Sau mỗi giai đoạn, báo cho tôi 3–5 dòng: đã làm gì, kết quả kiểm (số liệu), vấn đề còn mở. Chỉ dừng hỏi ở hai điểm đã đánh dấu ➜, hoặc khi thực sự bị chặn.

## 7. Đặc tả `derived.pl`

Định dạng: `derived(Id, ParentId, Transform, Tokens, GoldTrees).` GoldTrees **luôn là danh sách**, kể cả khi chỉ có một cây. Id là atom duy nhất, ví dụ `'s05_neg'`; nếu cùng câu gốc và cùng phép thì thêm hậu tố `'s05_subst_2'`. Ghi chú câu tiếng Việt có dấu ngay trên mỗi bản ghi.

Sáu phép biến đổi:

| Mã | Thao tác trên cây | Không áp dụng khi |
|---|---|---|
| subst | Thay một lá bằng từ **cùng lớp** trong `entry/2`, giữ ràng buộc (kể cả `unit_for`) | Không có từ thay thế phù hợp |
| neg | VP mà con đầu là `v(V)`: chèn `neg('không')` hoặc `neg('chưa')` ngay trước `v(V)` | VP bắt đầu bằng phó từ (*đang, đã, rất*) hoặc đã có phủ định |
| time | Thêm `advp_time(T)` và `','` vào đầu câu: `s(NP,VP)` → `s(advp_time(T), ',', NP, VP)` | Câu đã có trạng ngữ thời gian |
| loc | Thêm `pp(p(P), np(n(Noi)))` vào cuối câu, gắn VP **hoặc** S ⇒ **2 cây chuẩn** | Câu đã có PP |
| dem | Thêm `dem(X)` vào NP **tân ngữ**: `np(n(N))` → `np(n(N), dem(X))`; `np(un,n)` → `np(np(un,n), dem(X))` | Không có tân ngữ, tân ngữ là pn, hoặc đã có dem |
| adjp | Thêm `adjp(adj(A))` vào NP tân ngữ, sau danh từ và trước dem nếu có | Không có tân ngữ, tân ngữ là pn, hoặc đã có adjp |

Câu gốc **đủ điều kiện** (đã tính sẵn từ `corpus_seed.pl`):
- neg: s04, s09, s10, s17, s18, s19 (không dùng s16 vì đã là ví dụ của đề)
- time: mọi câu trừ s09, s10, s16, s19
- loc: mọi câu trừ s09–s12 (không dùng s03 vì đã là ví dụ của đề)
- dem / adjp: các câu có NP tân ngữ không phải pn, chưa có dem / adjp tương ứng (dem: s02, s04, s05, s07, s08, s09, s10, s12–s15, s17–s20; adjp: s02, s05, s09, s10, s12–s15, s17, s19, s20)

Không dùng s03 làm câu gốc cho bất kỳ phép nào: đề đã minh hoạ cả 6 phép trên s03 (*Lan đang đọc báo / sách này / sách mới / …*), dùng lại sẽ trông như chép ví dụ.

Yêu cầu:
- Mỗi phép ≥3 câu gốc **khác nhau**; tổng ≥18. **Làm 4 câu mỗi phép (24 câu)** để có dư.
- Hai bản ghi ví dụ của đề (`s16_neg`, `s03_loc`) không tính vào số lượng; có thể đưa vào nhưng không đếm.
- Câu phái sinh phải là tiếng Việt **tự nhiên, đúng ngữ pháp**, chỉ dùng từ trong `lexicon.pl`, và vẫn thuộc H1–H5. Lưu ý hợp thể: tránh *Hôm qua, … đang …*; với *đang* nên dùng *hôm nay, sáng nay*.
- Nếu câu gốc có hai cây (s09–s12), áp phép biến đổi lên **cả hai** cây. Với phép loc, liệt kê cả hai cây. Rải đều để có vài câu nhiều cây.
- Chuỗi lá của **mỗi** cây chuẩn phải bằng đúng `Tokens`.

Ví dụ chuẩn của đề:

```prolog
% Hôm nay, Nam không nghỉ.
derived('s16_neg', 's16', neg,
        ['hôm nay', ',', 'nam', 'không', 'nghỉ'],
        [s(advp_time('hôm nay'), ',', np(pn('nam')), vp(neg('không'), v('nghỉ')))]).
% Lan đang đọc sách ở thư viện.
derived('s03_loc', 's03', loc,
        ['lan', 'đang', 'đọc', 'sách', 'ở', 'thư viện'],
        [s(np(pn('lan')), vp(advp(adv('đang')), v('đọc'), np(n('sách')), pp(p('ở'), np(n('thư viện'))))),
         s(np(pn('lan')), vp(advp(adv('đang')), v('đọc'), np(n('sách'))), pp(p('ở'), np(n('thư viện'))))]).
```

## 8. Đặc tả `tests.pl`

Định dạng `test_case(Id, Tokens, ExpectedTrees).`, với `[]` nghĩa là chuỗi phải bị bác bỏ. Các ca t01–t03 trong đề không tính; đánh số từ `t04`.

- **≥3 câu mơ hồ** (≥2 cây kỳ vọng); làm 4 câu với cấu trúc khác nhau: PP sau NP có đơn vị + tính từ, PP sau câu có trạng ngữ thời gian + phủ định, PP sau *rất thích + VP*, PP sau nội động từ. Ghi chú nguồn gốc mơ hồ.
- **≥3 cặp tối thiểu**; làm 4–5 cặp: chuỗi sai (`[]`) đặt **ngay trước** câu đối chứng đúng, hai chuỗi khác nhau tối thiểu. Mỗi cặp minh hoạ **một đặc trưng khác nhau** (F1–F5) và ghi chú đặc trưng nào chặn. Không lặp lại ví dụ của đề (*hoa nghỉ/trả sách*, *tờ sách*). Gợi ý: `['an','nghỉ','báo']`/`['an','đọc','báo']` (F1), `['sách','đọc','lan']`/`['lan','đọc','sách']` (F2), `['an','tìm','quyển','báo']`/`['an','tìm','quyển','sách']` (F3), `['minh','mượn','hai','sách']`/`['minh','mượn','hai','cuốn','sách']` (F4), `['lan','rất','đọc','sách']`/`['lan','rất','thích','sách']` (F5).

## 9. Công cụ kiểm của nhóm (trong `tools/`, KHÔNG nộp, `grammar.pl` không phụ thuộc vào chúng)

Đề nói "không phải viết chương trình phụ trợ", nghĩa là không bắt buộc. Các công cụ này chỉ để tự kiểm, và mọi số liệu trong báo cáo phải tái lập được bằng truy vấn Mục 4.2 của đề.

**`tools/eval.pl`** (chạy từ `dcg/`):
- Nạp `corpus_seed` (use_module), `grammar`, `derived`, `tests`. Gom mục: seed (cây chính + `seed_alternative`), derived, tests.
- Với mỗi mục tính K, N, M, Thiếu, Thừa, Đạt (Mục 4.4) và số cây trùng trong `Ts`.
- **Kiểm dữ liệu:** chuỗi lá của mọi cây chuẩn = Tokens (lá gồm các atom, kể cả `','` và lá của `advp_time`); mọi token có trong `entry/2` hoặc là `','`; nhãn chỉ thuộc tập cho phép; cặp un–n thuộc `unit_for/2`; Id duy nhất; ParentId tồn tại; mỗi phép có ≥3 câu gốc khác nhau; tổng derived ≥18 (không tính hai ví dụ); tests có ≥3 ca mơ hồ và ≥3 ca `[]`.
- Xuất `results/per_sentence.csv` (Tập, Mã, Câu, K, N, M, Thiếu, Thừa, Đạt) và `results/summary.md` gồm: tổng theo tập; theo H1–H5 trên hạt giống (một câu được đếm vào **mọi** hiện tượng trong `seed/4`, nên tổng có thể >20); theo phép biến đổi trên tập phái sinh.

**`tools/robust.pl`:** với từng câu hạt giống và câu phái sinh, (a) liệt kê mọi hoán vị token mà văn phạm vẫn nhận; (b) xoá lần lượt từng token và liệt kê chuỗi vẫn được nhận; (c) thay một token bằng atom ngoài từ vựng, kỳ vọng 0 cây; (d) đếm số câu văn phạm sinh được ở độ dài 3–6 (`length(L,N), phrase(s(_),L)`) và rút ngẫu nhiên 40 câu để đọc soát. Ghi kết quả ra `results/robust_*.txt` và đọc soát thủ công.

## 10. Báo cáo (`report/`)

Viết `report/build_report.py` (python-docx) sinh `report.docx`, bám đúng mẫu trong `Template/`. Các bảng số liệu lấy từ `results/`, không gõ tay. Sau đó xuất PDF bằng Word qua PowerShell COM (`Documents.Open` → `ExportAsFixedFormat(path, 17)`). Giữ `.docx` để tôi sửa tay. Font hỗ trợ tiếng Việt; mã Prolog dùng Consolas.

Cấu trúc theo template:
- Trang đầu: tiêu đề "Bộ phân tích cú pháp DCG cho tiếng Việt", "Báo cáo đồ án", bảng Học phần | Lớp | Học kỳ/Năm học, Thành viên (Họ tên — MSSV), Môi trường: SWI-Prolog 11.1.1.
- **Tóm tắt** (viết sau cùng): mục tiêu, phạm vi H1–H5, văn phạm, dữ liệu, kết quả chính (số câu đạt từng tập).
- **1 Giới thiệu:** mục tiêu, phạm vi H1–H5; nêu rõ hiện tượng nằm ngoài phạm vi.
- **2 Văn phạm.** 2.1 Dữ liệu và biểu diễn: từ vựng, 20 câu theo H1–H5, một câu ví dụ gồm câu, token và cây. 2.2 Văn phạm CFG: bảng STT/Luật/Ví dụ cụm từ; luật gây mơ hồ; luật đệ quy trái. 2.3 Chuyển CFG thành DCG: bảng đối chiếu từng luật CFG ↔ luật DCG, trình bày cách viết lại luật đệ quy trái và vai trò ký hiệu phụ/`=..`. 2.4 Tham số phụ: giải thích từng đặc trưng (thông tin gì, hợp nhất ở đâu, chặn chuỗi nào), kèm ít nhất một chuỗi CFG nhận nhưng DCG bác bỏ cùng câu đúng đối chứng.
- **3 Dữ liệu.** 3.1 Câu phái sinh: cách chọn câu gốc và viết cây; một ví dụ đầy đủ (câu gốc, phép, câu phái sinh, các cây chuẩn); bảng STT/Mã phép/Số câu phái sinh/Mã câu gốc đã dùng, có dòng Tổng; lưu ý các câu nhiều cây. 3.2 Bộ kiểm thử: các ca trong `tests.pl`, nguồn mơ hồ, các cặp và thông tin chặn chuỗi sai.
- **4 Kết quả:** bảng Tập/Số câu/Số câu đạt (hạt giống 20, phái sinh, kiểm thử); bảng theo H1–H5; bảng theo phép biến đổi. Bảng từng câu đặt ở Phụ lục A.
- **5 Phân tích lỗi:** bảng Mã câu/Thiếu-Thừa/Nguyên nhân/Giải thích. Nếu bản cuối đạt hết thì nêu rõ điều đó, rồi trình bày các lỗi đã gặp và cách sửa trong quá trình phát triển (lấy từ `docs/devlog.md`), có bằng chứng (cây thiếu/thừa). Nêu rõ văn phạm không có mơ hồ giả và cách đã kiểm.
- **6 Kết luận:** tóm tắt kết quả; hạn chế của văn phạm (D1, D5, các trường hợp quá sinh còn lại từ robust) và của dữ liệu.
- **Đóng góp của thành viên:** bảng Thành viên/Phần việc/Minh chứng (tệp, luật, mã câu, mục báo cáo), lấy từ [THÔNG TIN NHÓM]. Không tự bịa phân công; nếu còn trống thì để placeholder.
- **Tài liệu tham khảo:** chỉ liệt kê nguồn thực sự dùng (tài liệu đề, conventions, SWI-Prolog Manual phần DCG, Learn Prolog Now! chương DCG, Pereira & Warren 1980, Jurafsky & Martin chương CFG...).
- **Phụ lục A:** bảng từng câu (Tập, Mã câu, Câu, Kỳ vọng, Trả về, Khớp, Đạt?) cho cả 3 tập. **Phụ lục B:** cách chạy (`?- [grammar].`, ví dụ `findall`, ví dụ kiểm cây chuẩn). **Phụ lục C:** danh mục sản phẩm nộp có ô đánh dấu.

Viết trung thực: số liệu phải khớp kết quả chạy thật; không phóng đại.

## 11. Đóng gói và kiểm cuối

1. Tạo `dist/<MSSV>_DCG/` chứa đúng 6 tệp: `report.pdf`, `grammar.pl`, `lexicon.pl`, `corpus_seed.pl`, `derived.pl`, `tests.pl`.
2. So SHA-256 của `lexicon.pl`, `corpus_seed.pl` với `Data/`; phải giống hệt.
3. Nén thành `dist/<MSSV>_DCG.zip` (`Compress-Archive`), các tệp nằm ở gốc ZIP, không lẫn tệp thừa.
4. Giải nén ra thư mục tạm, chạy `swipl` tại đó: `[grammar]` im lặng; `findall` trên `['lan','đang','mỉm cười']` cho N = 1; `phrase(s(Gold), Tokens)` đúng với một cây chuẩn; nạp `derived.pl`, `tests.pl` không cảnh báo.
5. Đánh dấu checklist Phụ lục C, rồi báo tôi đường dẫn ZIP và bảng tổng kết cuối (số câu đạt từng tập, số đặc trưng, số câu phái sinh/ca kiểm thử, những điểm tôi cần tự kiểm hoặc điền).

## 12. Nguyên tắc làm việc

- Kiểm bằng chạy thật, không suy đoán. Mọi khẳng định "đạt" phải có số liệu từ `eval`.
- Khi cây chuẩn và văn phạm lệch nhau, phải phân xử theo quy ước và ghi lý do. Không sửa cây chuẩn cho khớp văn phạm nếu cây đó đúng quy ước.
- Giữ `grammar.pl` gọn, có chú thích tiếng Việt theo nhóm luật (Câu / VP / NP / Từ vựng), mỗi luật CFG có chú thích số hiệu tương ứng trong bảng báo cáo.
- Không cài thêm phần mềm, không đẩy gì lên mạng.

=== KẾT THÚC PROMPT ===
