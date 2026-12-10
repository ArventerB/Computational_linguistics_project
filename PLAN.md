# KẾ HOẠCH THỰC HIỆN ĐỒ ÁN — Bộ phân tích cú pháp DCG cho tiếng Việt

Học phần Ngôn ngữ học máy tính · HK1 2026–2027 · **Hạn nộp 20/12/2026** (còn 10 ngày tính từ 10/12)
Môi trường: SWI-Prolog 11.1.1 tại `D:\swipl\bin\swipl.exe` (chưa có trong PATH) · Word + python-docx để làm báo cáo.

---

## 1. Đề bài tóm gọn

Viết **văn phạm CFG → DCG** (`grammar.pl`, ký hiệu khởi đầu `s//1`) phân tích 5 hiện tượng tiếng Việt:

| Mã | Hiện tượng | Ví dụ |
|---|---|---|
| H1 | Nội động từ | Lan đang mỉm cười |
| H2 | Động từ có bổ ngữ (NP, hoặc VP sau *thích*) | Anh sinh viên đó rất thích đọc sách |
| H3 | NP mở rộng: định từ, số từ, đơn vị, tính từ, chỉ định từ, xưng hô | Minh mượn hai cuốn sách mới |
| H4 | Trạng ngữ thời gian đầu câu + `,`; PP nơi chốn cuối câu | Sáng nay, Nam học bài ở thư viện |
| H5 | Phủ định *không/chưa* trước động từ | Minh chưa trả sách |

Kèm theo: **dữ liệu phái sinh** (`derived.pl`, ≥18 câu, 6 phép biến đổi × ≥3 câu gốc khác nhau), **bộ kiểm thử** (`tests.pl`, ≥3 câu mơ hồ + ≥3 cặp chuỗi-sai/câu-đối-chứng), **bảng đối chiếu** và **báo cáo PDF** theo mẫu.

Giảng viên còn chấm bằng **tập ẩn**: 10 câu thăm dò mới (cùng từ vựng, H1–H5) + 9 chuỗi phải bị bác bỏ (sai trật tự, thiếu thành phần, từ ngoài từ vựng). Văn phạm chỉ khớp 20 câu mẫu là **không đủ**: phải viết luật tổng quát.

## 2. Thang điểm và mức ưu tiên

| Tiêu chí | Điểm | Cần làm gì để lấy trọn điểm |
|---|---|---|
| Văn phạm DCG: tương ứng CFG, đúng cây chuẩn trên tập hạt giống **và tập ẩn** | **2.5** | 20/20 hạt giống, không thừa/thiếu cây, tự kiểm độ tổng quát bằng hoán vị/xoá token |
| Văn phạm CFG: phủ H1–H5, đúng dạng cây, chỉ ra mơ hồ và đệ quy trái | **2.0** | Bảng luật có ví dụ từng luật; nêu luật gây mơ hồ PP và luật NP đệ quy trái |
| Dữ liệu phái sinh: cây chuẩn đúng quy ước, đủ số | **1.5** | Làm 24 câu (dư 6 câu dự phòng), cây viết tay rồi mới đối chiếu |
| Tham số phụ mang thông tin cú pháp | 1.0 | ≥4 đặc trưng, mỗi cái có chuỗi bị chặn |
| Bộ kiểm thử của nhóm | 1.0 | 4 câu mơ hồ + 4 cặp tối thiểu, mỗi cặp minh hoạ một đặc trưng khác nhau |
| Đối chiếu kết quả & phân tích lỗi | 1.0 | Bảng từng câu; tổng hợp theo tập/H/phép biến đổi; nhật ký lỗi khi phát triển |
| Tính đầy đủ & hình thức nộp | 1.0 | Đủ 6 tệp, `lexicon.pl`/`corpus_seed.pl` giống từng byte, nạp không cảnh báo |

## 3. Thiết kế đã chốt (đã chạy thử nguyên mẫu: 20/20 câu hạt giống, không có cây trùng)

**Cây phẳng nhờ ký hiệu phụ rỗng.** `s` và `vp` có con tùy chọn (`vp([ADVP],[neg],v,[bổ ngữ],[PP])`). Thay vì liệt kê ~24 luật VP, dùng các ký hiệu phụ trả về *danh sách con* (`time_opt`, `advp_opt`, `neg_opt`, `vcomp`, `pp_opt`) rồi ghép phẳng bằng `append/2` và `=..`.

**Mơ hồ PP có chủ đích.** `pp_opt` xuất hiện ở cuối VP và ở cuối S nên câu có PP cho đúng 2 cây, khớp với s09–s12.

**Đệ quy trái.** Dạng `np(np(un,n), adjp, dem)` tương ứng luật CFG `NP → NP ADJP DEM`, là đệ quy trái. Trong DCG, luật này được viết lại qua ký hiệu `np_unit` (không đệ quy).

**Tham số phụ** (≥1 là bắt buộc; dùng 5 cái để chắc điểm):

| Đặc trưng | Hợp nhất ở đâu | Chuỗi bị chặn |
|---|---|---|
| Khung động từ `intr/tr/vpc` | `v` ↔ `vcomp` | *hoa nghỉ sách*, *minh mượn* |
| Lớp nghĩa NP `hum/obj/place` | chủ ngữ = hum; tân ngữ ≠ place; NP trong PP = place | *sách đọc lan*, *hoa học nhà* |
| `unit_for(U,N)` | `np_unit` | *an tìm quyển báo* |
| Số từ cần đơn vị (với danh từ có cặp trong `unit_for`) | NP có `det(cd)` | *minh mượn hai sách* (còn *nam làm hai bài* vẫn nhận) |
| Loại phó từ `asp/deg` | *rất* trước động từ chỉ đi với động từ lớp `vp_complement_verb` | *lan rất đọc sách* |

Các chuỗi sai trong nguyên mẫu đều bị bác bỏ: *sách đọc lan, hoa học nhà, minh mượn hai sách, an tìm quyển báo, các lan đọc sách, nam thích đang đọc sách, lan rất đọc sách, hôm qua minh trả sách* (thiếu dấu phẩy), *minh trả sách hôm qua, lan đọc không sách, minh mượn*, câu có từ ngoài từ vựng.

## 4. Lịch 10 ngày

| Ngày | Việc | Đầu ra / tiêu chí xong |
|---|---|---|
| **10/12** | Chuẩn bị thư mục; chép `lexicon.pl`, `corpus_seed.pl` (kiểm SHA-256); viết CFG + bảng luật→cây | `docs/cfg.md` · **duyệt CFG** |
| **11/12** | `grammar.pl` bản cơ bản + `tools/eval.pl` | 20/20 hạt giống, nạp không cảnh báo |
| **12/12** | Thêm tham số phụ; kiểm hoán vị/xoá token (`tools/robust.pl`) | Mọi chuỗi bị bác bỏ đều đúng là sai; vẫn 20/20 |
| **13–14/12** | `derived.pl`: 24 câu, **viết cây tay trước**, rồi chạy đối chiếu | Kiểm tự động: chuỗi lá = tokens, mọi từ có trong lexicon, ≥3 câu gốc/phép |
| **15/12** | `tests.pl`: 4 câu mơ hồ + 4 cặp tối thiểu | Tất cả đạt; mỗi cặp ghi rõ đặc trưng chặn |
| **16/12** | Giả lập tập ẩn: tự viết ~15 câu thăm dò mới + ~15 chuỗi sai | Sửa văn phạm nếu lộ lỗi, ghi vào `docs/devlog.md` |
| **17–18/12** | Báo cáo `report.docx` theo mẫu (bảng sinh tự động từ `results/`) | Đủ mọi mục của template · **điền thông tin nhóm** |
| **19/12** | Xuất PDF, đóng gói `MSSV_DCG.zip`, giải nén thử và chạy lại | Checklist mục 6 tick hết |
| **20/12** | Dự phòng, nộp bài | |

**Nếu làm cặp:** SV A làm văn phạm, tham số phụ và `tests.pl`. SV B làm `derived.pl` (viết cây tay **độc lập** với văn phạm, để phép đối chiếu có ý nghĩa) và các mục 3–4 của báo cáo. Hai người cùng làm phân tích lỗi và kết luận. Ghi phân công thật vào mục "Đóng góp".

## 5. Rủi ro và cách tránh

| Rủi ro | Phòng tránh |
|---|---|
| Cây chuẩn viết sai quy ước (mất điểm 1.5) | Viết cây trước rồi chạy văn phạm. Khi lệch, đối chiếu bảng "Dạng cây" để xác định bên nào sai, không mặc định văn phạm đúng |
| Mơ hồ giả (cây trùng → thừa) | `eval` đếm cây trùng; mỗi cách phân tích chỉ do đúng một đường luật sinh ra |
| Lặp vô hạn | Không có đệ quy trái; mọi đường đệ quy đều tiêu thụ token |
| Cảnh báo khi nạp (singleton, discontiguous) | Gom các mệnh đề cùng vị từ lại một chỗ; `[grammar].` phải im lặng |
| Định nghĩa vị từ phụ trong `grammar.pl` | Đề yêu cầu "chỉ gồm luật DCG": mọi kiểm tra đặt trong `{ }` bằng built-in |
| Lỗi Unicode (NFC, mã hoá) | `:- encoding(utf8).` đầu mọi tệp; `eval` kiểm mọi token có trong `entry/2` |
| Câu phái sinh không tự nhiên (vd *Hôm qua, … đang …*) | Đọc to từng câu; chọn trạng ngữ thời gian hợp thể |
| Sửa nhầm `lexicon.pl` / `corpus_seed.pl` | Chỉ chép, không mở để sửa; so SHA-256 với `Data/` lúc đóng gói |

## 6. Checklist trước khi nộp

- [ ] `grammar.pl`: `s//1`, `:- ensure_loaded(lexicon).`, chỉ luật DCG, nạp không lỗi/cảnh báo
- [ ] 20/20 câu hạt giống đạt (thiếu = 0, thừa = 0)
- [ ] `derived.pl` ≥18 bản ghi `derived/5`, mỗi phép ≥3 câu gốc khác nhau; không tính `s16_neg`, `s03_loc`
- [ ] `tests.pl` ≥3 câu mơ hồ + ≥3 cặp chuỗi sai/câu đối chứng (không tính t01–t03)
- [ ] `lexicon.pl`, `corpus_seed.pl` giống hệt bản gốc (SHA-256)
- [ ] `report.pdf` đủ các mục theo template + Phụ lục A/B/C, có thông tin thành viên và đóng góp
- [ ] ZIP tên `MSSV_DCG.zip` (hoặc `MSSV1_MSSV2_DCG.zip`), 6 tệp nằm cùng một thư mục; giải nén ra rồi chạy lại truy vấn Mục 4.2

## 7. Cách dùng prompt

Prompt hoàn chỉnh nằm trong `PROMPT.md`. Điền khối **[THÔNG TIN NHÓM]**, mở Claude Code tại thư mục `Project`, rồi dán nội dung giữa hai dòng `=== BẮT ĐẦU PROMPT ===` và `=== KẾT THÚC PROMPT ===`. Agent sẽ dừng ở 2 điểm để bạn duyệt: sau khi chốt CFG, và trước khi xuất PDF.
