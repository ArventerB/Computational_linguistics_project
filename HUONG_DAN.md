# Hướng dẫn hoàn tất và nộp bài

## Việc bạn cần làm trước khi nộp
1. Mở `report/team.json`, điền **mã lớp**, **họ tên**, **MSSV**, **phần việc** và **minh chứng** của từng thành viên. Làm một mình thì xoá hẳn khối thành viên thứ hai.
2. Mở PowerShell hoặc Git Bash tại thư mục `Project`, chạy:
   ```
   python -X utf8 report/build_report.py
   python -X utf8 tools/package.py
   ```
   Lệnh đầu sinh lại `report/report.docx` và `report/report.pdf`. Lệnh sau tạo `dist/<MSSV>_DCG.zip`, kiểm SHA-256 của hai tệp được cấp, giải nén thử và chạy lại văn phạm. Phải thấy dòng `KET QUA: PASS`.
3. Mở `report/report.pdf` đọc lại một lượt, rồi nộp tệp ZIP trong `dist/`.

Muốn chỉnh câu chữ trong báo cáo thì sửa nội dung trong `report/build_report.py` rồi chạy lại. Nếu sửa tay trong `report.docx` thì phải tự Save as PDF, và lần chạy `build_report.py` sau sẽ ghi đè các sửa tay đó.

## Cấu trúc thư mục
| Thư mục | Nội dung | Nộp? |
|---|---|---|
| `submission/` | `grammar.pl`, `lexicon.pl`, `corpus_seed.pl`, `derived.pl`, `tests.pl` | Có (qua ZIP) |
| `report/` | `build_report.py`, `team.json`, `report.docx`, `report.pdf`, `figures/` | Chỉ `report.pdf` |
| `tools/` | Công cụ kiểm của nhóm: `eval.pl`, `check_derived.pl`, `probes.pl`, `robust.pl`, `package.py` | Không |
| `results/` | Kết quả do các công cụ xuất ra; báo cáo đọc số liệu từ đây | Không |
| `dist/` | Thư mục và tệp ZIP để nộp | ZIP |
| `Data/` | Bản gốc được cấp, không sửa | — |

## Sửa văn phạm hoặc dữ liệu thì chạy lại theo thứ tự (trong thư mục `submission/`)
```
/d/swipl/bin/swipl.exe -q -g main -t halt ../tools/eval.pl           # đối chiếu 3 tập + kiểm dữ liệu
/d/swipl/bin/swipl.exe -q -g main -t halt ../tools/check_derived.pl  # cây phái sinh có đúng phép biến đổi không
/d/swipl/bin/swipl.exe -q -g main -t halt ../tools/probes.pl         # giả lập tập kiểm tra ẩn
/d/swipl/bin/swipl.exe -q -g main -t halt ../tools/robust.pl         # hoán vị / xoá token / từ lạ (chạy vài phút)
```
Sau đó chạy lại hai lệnh Python ở trên.

## Kiểm nhanh bằng tay (như giảng viên sẽ làm)
```
cd submission
/d/swipl/bin/swipl.exe
?- [grammar].
?- findall(T, phrase(s(T), ['lan', 'đang', 'mỉm cười']), Ts), length(Ts, N).
```
