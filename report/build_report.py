# -*- coding: utf-8 -*-
"""Sinh report.docx (và report.pdf qua Microsoft Word) cho đồ án DCG.

Chạy (sau khi đã chạy tools/eval.pl, tools/probes.pl, tools/robust.pl):
    python report/build_report.py            # tạo report.docx + report.pdf
    python report/build_report.py --no-pdf   # chỉ tạo report.docx

Mọi bảng số liệu được đọc từ results/, thông tin thành viên từ report/team.json.
"""
import csv
import json
import re
import subprocess
import sys
from collections import Counter, OrderedDict
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
from docx import Document  # noqa: E402
from docx.enum.section import WD_ORIENT  # noqa: E402,F401
from docx.enum.table import WD_TABLE_ALIGNMENT  # noqa: E402
from docx.enum.text import WD_ALIGN_PARAGRAPH  # noqa: E402
from docx.oxml import OxmlElement  # noqa: E402
from docx.oxml.ns import qn  # noqa: E402
from docx.shared import Cm, Pt, RGBColor  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SUB = ROOT / "submission"
RES = ROOT / "results"
OUT = ROOT / "report"
FIG = OUT / "figures"

# ---------------------------------------------------------------- dữ liệu
team = json.loads((OUT / "team.json").read_text(encoding="utf-8"))
rows = list(csv.DictReader((RES / "per_sentence.csv").open(encoding="utf-8"), delimiter=";"))
for r in rows:
    r["tokens"] = r["tokens"].split("|") if r["tokens"] else []
    for k in ("expected", "returned", "matched", "missing", "extra", "duplicates"):
        r[k] = int(r[k])

lex_text = (SUB / "lexicon.pl").read_text(encoding="utf-8")
entries = re.findall(r"^entry\('([^']+)',\s*(\w+)\)\.", lex_text, re.M)
proper = {w for w, c in entries if c == "proper_name"}
unit_pairs = re.findall(r"^unit_for\('([^']+)',\s*'([^']+)'\)\.", lex_text, re.M)
grammar_text = (SUB / "grammar.pl").read_text(encoding="utf-8")
n_dcg_rules = len(re.findall(r"-->", grammar_text))
probes_txt = (RES / "probes.txt").read_text(encoding="utf-8")
robust_txt = (RES / "robust.txt").read_text(encoding="utf-8")
checks_txt = (RES / "checks.txt").read_text(encoding="utf-8")

m = re.search(r"cau tham do dat (\d+)/(\d+); chuoi sai bi bac bo (\d+)/(\d+)", probes_txt)
probe_ok, probe_all, rej_ok, rej_all = map(int, m.groups())
perm_n = int(re.search(r"\(a\).*?Tong: (\d+)", robust_txt, re.S).group(1))
perm_seed_n = int(re.search(r"Rieng tu cau hat giong: (\d+)", robust_txt).group(1))
del_n = int(re.search(r"\(b\).*?Tong: (\d+)", robust_txt, re.S).group(1))
oov_all, oov_acc = map(int, re.search(r"(\d+) chuoi, (\d+) chuoi duoc nhan", robust_txt).groups())
checks_pass = checks_txt.count("PASS")
checks_all = checks_pass + checks_txt.count("FAIL")


def sent(tokens):
    if not tokens:
        return "(chuỗi rỗng)"
    words = [t.capitalize() if t in proper else t for t in tokens]
    s = " ".join(words).replace(" ,", ",")
    return s[0].upper() + s[1:] + "."


def raw(tokens):
    return " ".join(tokens)


def by_set(name):
    return [r for r in rows if r["set"] == name]


seed_rows, der_rows, test_rows = by_set("seed"), by_set("derived"), by_set("tests")


def n_ok(rs):
    return sum(1 for r in rs if r["ok"] == "yes")


# ---------------------------------------------------------------- vẽ cây
TOK = re.compile(r"\s*(?:'((?:[^']|'')*)'|([A-Za-z_][A-Za-z0-9_]*)|(\()|(\))|(,))")


def parse_term(text):
    toks, pos = [], 0
    while pos < len(text):
        mm = TOK.match(text, pos)
        if not mm:
            if text[pos:].strip() == "":
                break
            raise ValueError(text[pos:pos + 20])
        q, ident, lp, rp, comma = mm.groups()
        if q is not None:
            toks.append(("atom", q.replace("''", "'")))
        elif ident is not None:
            toks.append(("atom", ident))
        elif lp:
            toks.append(("(", None))
        elif rp:
            toks.append((")", None))
        else:
            toks.append((",", None))
        pos = mm.end()

    def term(i):
        kind, val = toks[i]
        assert kind == "atom", toks[i]
        if i + 1 < len(toks) and toks[i + 1][0] == "(":
            args, j = [], i + 2
            while True:
                a, j = term(j)
                args.append(a)
                if toks[j][0] == ",":
                    j += 1
                    continue
                assert toks[j][0] == ")"
                return (val, args), j + 1
        return val, i + 1

    t, _ = term(0)
    return t


def draw_trees(trees, path, titles=None):
    fig_w = 0
    layouts = []
    for t in trees:
        nodes, edges, leafx = [], [], [0.0]

        def lay(node, depth):
            if isinstance(node, str):
                w = max(0.9, 0.13 * len(node))
                x = leafx[0] + w / 2
                leafx[0] += w + 0.25
                nodes.append((x, depth, node, True))
                return x
            label, kids = node
            xs = [lay(k, depth + 1) for k in kids]
            x = sum(xs) / len(xs)
            for k, kx in zip(kids, xs):
                edges.append((x, depth, kx, depth + 1))
            nodes.append((x, depth, label, False))
            return x

        lay(t, 0)
        width = leafx[0]
        depth = max(n[1] for n in nodes)
        layouts.append((nodes, edges, width, depth))
        fig_w += width
    max_depth = max(lyt[3] for lyt in layouts)
    fig, axes = plt.subplots(1, len(trees), figsize=(min(16, 0.62 * fig_w + 1.5 * len(trees)), 0.55 * (max_depth + 1) + 0.6),
                             gridspec_kw={"width_ratios": [lyt[2] for lyt in layouts]})
    if len(trees) == 1:
        axes = [axes]
    for k, (ax, (nodes, edges, width, depth)) in enumerate(zip(axes, layouts)):
        for x1, y1, x2, y2 in edges:
            ax.plot([x1, x2], [-y1 + 0.18, -y2 - 0.18 + 0.36], color="#555555", lw=0.8)
        for x, y, label, leaf in nodes:
            ax.text(x, -y, label, ha="center", va="center", fontsize=9.5,
                    style="italic" if leaf else "normal",
                    color="#1f3a93" if leaf else "black",
                    bbox=dict(boxstyle="round,pad=0.12", fc="white", ec="none"))
        ax.set_xlim(-0.2, width)
        ax.set_ylim(-max_depth - 0.6, 0.6)
        ax.axis("off")
        if titles:
            ax.set_title(titles[k], fontsize=10)
    fig.tight_layout()
    fig.savefig(path, dpi=200)
    plt.close(fig)


FIG.mkdir(exist_ok=True)
T_S07 = ("s(np(pn('nam')), vp(advp(adv('đang')), v('đọc'), np(det(cd('một')), "
         "np(np(un('cuốn'), n('sách')), adjp(adv('rất'), adj('hay'))))))")
T_S11A = "s(np(pn('hoa')), vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('nhà')))))"
T_S11B = "s(np(pn('hoa')), vp(advp(adv('đang')), v('học')), pp(p('ở'), np(n('nhà'))))"
T_S09NA = ("s(advp_time('sáng nay'), ',', np(pn('nam')), vp(neg('không'), v('học'), np(n('bài')), "
           "pp(p('ở'), np(n('thư viện')))))")
T_S09NB = ("s(advp_time('sáng nay'), ',', np(pn('nam')), vp(neg('không'), v('học'), np(n('bài'))), "
           "pp(p('ở'), np(n('thư viện'))))")
draw_trees([parse_term(T_S07)], FIG / "s07.png")
draw_trees([parse_term(T_S11A), parse_term(T_S11B)], FIG / "s11.png", ["Cây A: PP gắn vào VP", "Cây B: PP gắn vào S"])
draw_trees([parse_term(T_S09NA)], FIG / "s09_neg_a.png", ["Cây A: PP gắn vào VP"])
draw_trees([parse_term(T_S09NB)], FIG / "s09_neg_b.png", ["Cây B: PP gắn vào S"])

# ---------------------------------------------------------------- tiện ích docx
doc = Document()
sec = doc.sections[0]
sec.page_height, sec.page_width = Cm(29.7), Cm(21.0)
sec.left_margin = sec.right_margin = Cm(2.2)
sec.top_margin, sec.bottom_margin = Cm(2.0), Cm(2.0)

BODY_FONT, CODE_FONT = "Times New Roman", "Consolas"


def set_font(run, name=BODY_FONT, size=None, bold=None, italic=None, color=None):
    run.font.name = name
    rpr = run._element.get_or_add_rPr()
    rfonts = rpr.find(qn("w:rFonts"))
    if rfonts is None:
        rfonts = OxmlElement("w:rFonts")
        rpr.append(rfonts)
    for a in ("w:ascii", "w:hAnsi", "w:cs", "w:eastAsia"):
        rfonts.set(qn(a), name)
    if size:
        run.font.size = Pt(size)
    if bold is not None:
        run.bold = bold
    if italic is not None:
        run.italic = italic
    if color:
        run.font.color.rgb = RGBColor.from_string(color)


st = doc.styles["Normal"]
st.font.name, st.font.size = BODY_FONT, Pt(12)
st.element.rPr.rFonts.set(qn("w:eastAsia"), BODY_FONT)
st.paragraph_format.space_after = Pt(4)
st.paragraph_format.line_spacing = 1.2
for lvl, size in ((1, 15), (2, 13), (3, 12)):
    hs = doc.styles[f"Heading {lvl}"]
    hs.font.name, hs.font.size, hs.font.bold = BODY_FONT, Pt(size), True
    hs.font.color.rgb = RGBColor(0, 0, 0)
    hs.element.rPr.rFonts.set(qn("w:eastAsia"), BODY_FONT)
    hs.element.rPr.rFonts.set(qn("w:ascii"), BODY_FONT)
    hs.element.rPr.rFonts.set(qn("w:hAnsi"), BODY_FONT)
    for _a in ("w:asciiTheme", "w:hAnsiTheme", "w:eastAsiaTheme", "w:cstheme"):
        hs.element.rPr.rFonts.attrib.pop(qn(_a), None)
    hs.paragraph_format.space_before = Pt(12 if lvl == 1 else 8)
    hs.paragraph_format.space_after = Pt(4)

# số trang ở chân trang
fp = sec.footer.paragraphs[0]
fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
for tag, text in (("begin", None), (None, "PAGE"), ("end", None)):
    r = fp.add_run()
    if tag:
        fc = OxmlElement("w:fldChar")
        fc.set(qn("w:fldCharType"), tag)
        r._element.append(fc)
    else:
        it = OxmlElement("w:instrText")
        it.set(qn("xml:space"), "preserve")
        it.text = text
        r._element.append(it)


def para(text="", bold=False, italic=False, size=None, align=None, after=None):
    p = doc.add_paragraph()
    add_rich(p, text, bold=bold, italic=italic, size=size)
    if align == "center":
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    elif align == "justify":
        p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    if after is not None:
        p.paragraph_format.space_after = Pt(after)
    return p


def add_rich(p, text, bold=False, italic=False, size=None):
    """Hỗ trợ **đậm**, *nghiêng* và `mã` trong một dòng."""
    for part in re.split(r"(\*\*[^*]+\*\*|\*[^*]+\*|`[^`]+`)", text):
        if not part:
            continue
        if part.startswith("**"):
            r = p.add_run(part[2:-2])
            set_font(r, size=size, bold=True, italic=italic)
        elif part.startswith("*"):
            r = p.add_run(part[1:-1])
            set_font(r, size=size, bold=bold, italic=True)
        elif part.startswith("`"):
            r = p.add_run(part[1:-1])
            set_font(r, CODE_FONT, size=(size or 12) - 1.5, bold=bold)
        else:
            r = p.add_run(part)
            set_font(r, size=size, bold=bold, italic=italic)


def bullet(text):
    p = doc.add_paragraph(style="List Bullet")
    add_rich(p, text)
    p.paragraph_format.space_after = Pt(2)
    return p


def code(text, size=9):
    p = doc.add_paragraph()
    p.paragraph_format.left_indent = Cm(0.6)
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.0
    lines = text.strip("\n").split("\n")
    for i, line in enumerate(lines):
        r = p.add_run(line)
        set_font(r, CODE_FONT, size=size)
        if i < len(lines) - 1:
            r.add_break()
    shade(p)
    return p


def shade(p, fill="F2F2F2"):
    ppr = p._p.get_or_add_pPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), fill)
    ppr.append(shd)


def cell_shade(cell, fill="D9E2F3"):
    tcpr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), fill)
    tcpr.append(shd)


def table(header, data, widths=None, size=10, code_cols=(), center_cols=(), bold_last=False):
    t = doc.add_table(rows=1, cols=len(header))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, h in enumerate(header):
        c = t.rows[0].cells[i]
        c.text = ""
        r = c.paragraphs[0].add_run(h)
        set_font(r, size=size, bold=True)
        cell_shade(c)
    for ri, row in enumerate(data):
        cells = t.add_row().cells
        for i, val in enumerate(row):
            c = cells[i]
            c.text = ""
            p = c.paragraphs[0]
            p.paragraph_format.space_after = Pt(0)
            p.paragraph_format.line_spacing = 1.0
            is_bold = bold_last and ri == len(data) - 1
            if i in code_cols:
                lines = str(val).split("\n")
                for li, line in enumerate(lines):
                    r = p.add_run(line)
                    set_font(r, CODE_FONT, size=size - 1.5, bold=is_bold)
                    if li < len(lines) - 1:
                        r.add_break()
            else:
                add_rich(p, str(val), bold=is_bold, size=size)
            if i in center_cols:
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    for ri, tr in enumerate(t.rows):
        trPr = tr._tr.get_or_add_trPr()
        trPr.append(OxmlElement("w:cantSplit"))
        if ri == 0:
            trPr.append(OxmlElement("w:tblHeader"))
    if widths:
        for row in t.rows:
            for i, w in enumerate(widths):
                row.cells[i].width = Cm(w)
    doc.add_paragraph().paragraph_format.space_after = Pt(2)
    return t


def figure(path, caption, width=16):
    doc.add_picture(str(path), width=Cm(width))
    doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
    para(caption, italic=True, size=10, align="center")


def h(text, level=1):
    doc.add_heading(text, level=level)


# ---------------------------------------------------------------- trang đầu
para("Bộ phân tích cú pháp DCG cho tiếng Việt", bold=True, size=18, align="center", after=2)
para("Báo cáo đồ án", size=13, align="center", after=10)
table(["Học phần", "Lớp", "Học kỳ / Năm học"], [[team["hoc_phan"], team["lop"], team["hoc_ky"]]],
      widths=[6, 4, 5], size=11)
p = para("Thành viên", bold=True, after=0)
for i, mem in enumerate(team["members"], 1):
    para(f"{i}. {mem['name']} — {mem['mssv']}", after=0)
para("")
add_rich(para("", after=6), "**Môi trường:** SWI-Prolog 11.1.1 (Windows, x64)")

# ---------------------------------------------------------------- tóm tắt
h("Tóm tắt")
H_COUNT = Counter(h_ for r in seed_rows for h_ in r["meta"].split(","))
para(
    "Đồ án xây dựng một bộ phân tích cú pháp cho tập con câu tiếng Việt gồm năm hiện tượng H1–H5: "
    "nội động từ, động từ có bổ ngữ, cụm danh từ mở rộng, trạng ngữ thời gian đầu câu và cụm giới từ "
    "chỉ nơi chốn, phủ định trước động từ. Nhóm viết văn phạm phi ngữ cảnh (CFG) gồm 56 luật "
    "(44 luật cú pháp, 12 luật từ vựng), rồi chuyển thành văn phạm DCG trong `grammar.pl` "
    f"({n_dcg_rules} luật DCG) với sáu tham số phụ mang thông tin cú pháp: khung động từ, loại danh từ, "
    "khả năng đứng sau số từ, khả năng nhận phó từ mức độ và vị trí gắn cụm giới từ; mọi chuỗi sai đều bị chặn bằng phép hợp nhất. "
    f"Dữ liệu tự xây dựng gồm {len(der_rows)} câu phái sinh (sáu phép biến đổi, mỗi phép bốn câu gốc khác nhau) "
    f"và bộ kiểm thử {len(test_rows)} ca (5 câu mơ hồ, 8 cặp chuỗi sai – câu đối chứng). "
    f"Kết quả: {n_ok(seed_rows)}/{len(seed_rows)} câu hạt giống, {n_ok(der_rows)}/{len(der_rows)} câu phái sinh và "
    f"{n_ok(test_rows)}/{len(test_rows)} ca kiểm thử đạt (không thiếu, không thừa cây), không có mơ hồ giả. "
    f"Trên bộ thăm dò riêng mô phỏng tập kiểm tra của giảng viên, văn phạm đạt {probe_ok}/{probe_all} câu mới "
    f"và bác bỏ đúng {rej_ok}/{rej_all} chuỗi sai.", align="justify")

# ---------------------------------------------------------------- 1 giới thiệu
h("1  Giới thiệu")
para("Mục tiêu của đồ án là thiết kế văn phạm và xây dựng dữ liệu cho một tập con câu tiếng Việt: viết CFG "
     "cho các hiện tượng H1–H5, chuyển CFG thành DCG có tham số phụ để dựng cây cú pháp và chặn chuỗi sai, "
     "tự xây dựng dữ liệu kiểm thử có cây chuẩn, rồi chạy văn phạm và đối chiếu với cây chuẩn. Phạm vi gồm:",
     align="justify")
table(["Mã", "Hiện tượng", "Ví dụ"], [
    ["H1", "Nội động từ", "*Lan đang mỉm cười.* *Hoa đang học ở nhà.*"],
    ["H2", "Động từ có bổ ngữ: tân ngữ là cụm danh từ, hoặc bổ ngữ là cụm động từ (*thích*)", "*Anh sinh viên đó rất thích đọc sách.*"],
    ["H3", "Cụm danh từ mở rộng: định từ, số từ, danh từ chỉ đơn vị, cụm tính từ, chỉ định từ, danh từ xưng hô", "*Minh mượn hai cuốn sách mới.*"],
    ["H4", "Trạng ngữ thời gian đầu câu + dấu phẩy; cụm giới từ chỉ nơi chốn cuối câu", "*Sáng nay, Nam học bài ở thư viện.*"],
    ["H5", "Phủ định bằng *không*, *chưa* trước động từ", "*Minh chưa trả sách.*"],
], widths=[1.3, 9, 6.3], size=10)
para("Nằm ngoài phạm vi: câu hỏi, câu mệnh lệnh, câu ghép; trạng ngữ thời gian giữa hoặc cuối câu; câu có "
     "từ hai cụm giới từ trở lên; chuỗi động từ khác ngoài *thích* + VP; dùng ngoại động từ mà không có tân ngữ "
     "(*Lan thích đọc*); ràng buộc ngữ nghĩa riêng của từng động từ với tân ngữ (lexicon không cung cấp thông tin này, "
     "văn phạm chỉ dùng một ràng buộc chung: tân ngữ không phải danh từ chỉ nơi chốn, xem Mục 2.4 và 6); "
     "mọi từ ngoài `lexicon.pl`.", align="justify")

# ---------------------------------------------------------------- 2 văn phạm
h("2  Văn phạm")
h("2.1  Dữ liệu và biểu diễn", 2)
cls = Counter(c for _, c in entries)
para(f"Từ vựng cố định trong `lexicon.pl` gồm {len({w for w, _ in entries})} từ ({len(entries)} sự kiện `entry/2`, thuộc {len(cls)} lớp từ) và "
     f"{len(unit_pairs)} cặp `unit_for/2` (" + ", ".join(f"*{u} {n}*" for u, n in unit_pairs) + "). "
     "Một số từ thuộc hai lớp: *học* (nội động và ngoại động), *thích* (ngoại động và động từ nhận bổ ngữ VP). "
     "Văn phạm chỉ tra từ qua `entry/2` và `unit_for/2`, không định nghĩa thêm từ.", align="justify")
para("Tập hạt giống gồm 20 câu trong `corpus_seed.pl`; một câu có thể mang nhiều mã hiện tượng. Phân bố: "
     + "; ".join(f"{k}: {H_COUNT[k]} câu" for k in ("h1", "h2", "h3", "h4", "h5")).replace("h", "H")
     + ". Bốn câu s09–s12 có cụm giới từ ở cuối câu nên có hai cây chuẩn (cây thứ hai trong `seed_alternative/2`).",
     align="justify")
para("Câu được đưa vào văn phạm dưới dạng danh sách token: chữ thường, Unicode NFC, mỗi mục từ nhiều tiếng là "
     "một atom, dấu phẩy sau trạng ngữ thời gian là token `','`. Cây cú pháp là term Prolog với functor là nhãn "
     "phạm trù và lá là atom token. Ví dụ câu s07:", align="justify")
code("Câu:    Nam đang đọc một cuốn sách rất hay.\n"
     "Token:  ['nam', 'đang', 'đọc', 'một', 'cuốn', 'sách', 'rất', 'hay']\n"
     "Cây:    s(np(pn('nam')),\n"
     "          vp(advp(adv('đang')), v('đọc'),\n"
     "             np(det(cd('một')),\n"
     "                np(np(un('cuốn'), n('sách')), adjp(adv('rất'), adj('hay'))))))")
figure(FIG / "s07.png", "Hình 1. Cây cú pháp của câu s07 (lá in nghiêng).", width=13)

h("2.2  Văn phạm CFG", 2)
para("Ký hiệu khởi đầu là S. Ở bước này chỉ dùng một phạm trù V cho mọi động từ và một phạm trù N cho mọi "
     "danh từ; các ràng buộc như khung động từ hay loại danh từ được thêm ở Mục 2.4. Mỗi luật khớp với các con "
     "của một nút trong cây theo `conventions.pdf`. Luật từ vựng không liệt kê từng từ mà lấy từ lớp tương ứng "
     "trong `lexicon.pl`.", align="justify")
CFG = [
    ("C1", "S → NP VP", "Lan | đang mỉm cười"),
    ("C2", "S → NP VP PP", "Hoa | đang học | ở nhà"),
    ("C3", "S → ADVP_TIME ',' NP VP", "Hôm nay | , | Nam | nghỉ"),
    ("C4", "S → ADVP_TIME ',' NP VP PP", "Sáng nay | , | Nam | học bài | ở thư viện"),
    ("C5", "NP → PN", "Lan; anh ấy"),
    ("C6", "NP → N", "sách"),
    ("C7", "NP → N ADJP", "sách cũ"),
    ("C8", "NP → N DEM", "sinh viên này"),
    ("C9", "NP → N ADJP DEM", "sách mới này"),
    ("C10", "NP → UN N", "cuốn sách"),
    ("C11", "NP → NP ADJP   (đệ quy trái)", "[cuốn sách] mới"),
    ("C12", "NP → NP DEM   (đệ quy trái)", "[tờ báo] này"),
    ("C13", "NP → NP ADJP DEM   (đệ quy trái)", "[cuốn sách] rất hay đó"),
    ("C14", "NP → DET NP", "các sinh viên; hai cuốn sách; các anh sinh viên"),
    ("C15", "NP → N NP", "anh sinh viên đó; anh Nam"),
    ("C16", "DET → CD", "hai (trong det(cd('hai')))"),
    ("C17", "ADJP → ADJ", "mới"),
    ("C18", "ADJP → ADV ADJ", "rất hay"),
    ("C19", "ADVP → ADV", "đang; rất"),
    ("C20", "PP → P NP", "ở thư viện"),
    ("C21", "VP → V", "nghỉ"),
    ("C22", "VP → V NP", "trả sách"),
    ("C23", "VP → V VP", "thích | đọc sách"),
    ("C24", "VP → ADVP V", "đang mỉm cười"),
    ("C25", "VP → ADVP V NP", "đã trả sách"),
    ("C26", "VP → ADVP V VP", "rất thích | đọc sách"),
    ("C27", "VP → NEG V", "chưa nghỉ"),
    ("C28", "VP → NEG V NP", "không đọc sách"),
    ("C29", "VP → NEG V VP", "không thích | nghỉ"),
    ("C30", "VP → ADVP NEG V", "đã không nghỉ"),
    ("C31", "VP → ADVP NEG V NP", "đã không đọc sách"),
    ("C32", "VP → ADVP NEG V VP", "đã không thích | đọc sách"),
    ("C33", "VP → V PP", "học | ở nhà"),
    ("C34", "VP → V NP PP", "mượn sách | ở thư viện"),
    ("C35", "VP → V VP PP", "thích | đọc sách | ở nhà"),
    ("C36", "VP → ADVP V PP", "đang học | ở nhà"),
    ("C37", "VP → ADVP V NP PP", "đang đọc sách | trong thư viện"),
    ("C38", "VP → ADVP V VP PP", "rất thích | đọc sách | ở thư viện"),
    ("C39", "VP → NEG V PP", "không làm việc | ở nhà"),
    ("C40", "VP → NEG V NP PP", "không học bài | ở nhà"),
    ("C41", "VP → NEG V VP PP", "không thích | làm việc | tại lớp"),
    ("C42", "VP → ADVP NEG V PP", "đã không nghỉ | ở nhà"),
    ("C43", "VP → ADVP NEG V NP PP", "đã không mượn sách | ở thư viện"),
    ("C44", "VP → ADVP NEG V VP PP", "đã không thích | đọc sách | ở nhà"),
    ("C45", "PN → proper_name | pronoun", "lan, minh, anh ấy"),
    ("C46", "N → person_noun | object_noun | place_noun | title_noun", "sinh viên, sách, thư viện, anh"),
    ("C47", "UN → unit_noun", "cuốn, quyển, tờ"),
    ("C48", "V → intransitive | transitive | vp_complement_verb", "nghỉ, đọc, thích"),
    ("C49", "ADV → aspect_adverb | degree_adverb", "đang, đã, rất"),
    ("C50", "NEG → negation", "không, chưa"),
    ("C51", "ADJ → adjective", "mới, cũ, hay, khó"),
    ("C52", "DET → determiner", "các, những, mỗi"),
    ("C53", "CD → cardinal", "một, hai, ba"),
    ("C54", "DEM → demonstrative", "này, đó"),
    ("C55", "P → preposition", "ở, trong, tại"),
    ("C56", "ADVP_TIME → time_adverb", "hôm qua, sáng nay"),
]
table(["STT", "Luật CFG", "Ví dụ cụm từ"], CFG, widths=[1.8, 8.6, 6.2], size=9.5, code_cols=(1,))
para("Cụm động từ có bốn con tuỳ chọn nằm phẳng trong nút vp theo khuôn `vp([ADVP], [NEG], V, [bổ ngữ], [PP])`, "
     "nên được viết thành 24 luật C21–C44 (4 cách mở đầu × 3 loại bổ ngữ × có/không PP). Trong C23, C26, ... bổ ngữ "
     "VP là cụm động từ không có phó từ, phủ định hay PP (*đọc sách*, *nghỉ*).", align="justify")
para("**Luật gây mơ hồ.**", after=2)
bullet("**C2, C4 với C33–C44 (mơ hồ có chủ đích).** Cụm giới từ cuối câu có thể là con cuối của VP (C33–C44) hoặc "
       "con cuối của S (C2, C4). Vì vậy mỗi câu có một PP nơi chốn ở cuối có đúng hai cây (s09–s12, Hình 2). "
       "Đây là mơ hồ thật, được quy ước yêu cầu giữ lại.")
bullet("**C11–C13 với C6–C9, C14, C15 (mơ hồ cấu trúc của CFG, sinh thêm cây sai quy ước).** Vì NP bên trái của "
       "C11–C13 là NP bất kỳ, CFG cho mỗi cụm sau hai cây *khác nhau*: *sinh viên này* (s15) cho "
       "`np(n(sv), dem(này))` (C8) và `np(np(n(sv)), dem(này))` (C6 rồi C12); *sách mới* cho `np(n(sách), adjp)` (C7) và "
       "`np(np(n(sách)), adjp)` (C6 rồi C11); *hai cuốn sách mới* cho `np(det(cd(hai)), np(np(un,n), adjp))` (C14 rồi C11) "
       "và `np(np(det(cd(hai)), np(un,n)), adjp)` (C11 rồi C14); *anh sinh viên đó* tương tự với C15 và C12. "
       "Trong mỗi cặp chỉ cây đầu đúng quy ước. Đây không phải mơ hồ giả theo nghĩa của đề (cùng một cây sinh hai lần), "
       "mà là mơ hồ thật của CFG mà quy ước không chấp nhận. Trong DCG, NP bên trái của C11–C13 bị giới hạn là UN N "
       "(Mục 2.3), nên mỗi cụm chỉ còn đúng một cây.")
bullet("**C14, C15 và C23 (quá sinh).** Hai luật C14, C15 tự gọi lại NP nên CFG nhận *các các sinh viên*, "
       "*anh sách*; C23 nhận VP bổ ngữ tuỳ ý (*thích đang đọc sách*). DCG chặn các chuỗi này bằng phân tầng NP, "
       "tham số phụ và ký hiệu riêng cho VP bổ ngữ.")
figure(FIG / "s11.png", "Hình 2. Hai cây chuẩn của s11 *Hoa đang học ở nhà*: mơ hồ gắn cụm giới từ (C36 so với C2).", width=16)
para("**Luật đệ quy trái.** C11, C12, C13 có dạng NP → NP …, khớp với dạng cây `np(np(un(U), n(N)), [ADJP], [DEM])`. "
     "Nếu chép nguyên văn sang DCG (`np(...) --> np(...), adjp(...)`), Prolog phân tích từ trên xuống sẽ gọi lại `np` "
     "mà chưa đọc token nào và lặp vô hạn. Cách viết lại được trình bày ở Mục 2.3. Các luật đệ quy khác (C14, C15, C23) "
     "là đệ quy phải: chúng đọc ít nhất một token trước khi gọi lại nên không gây lặp.", align="justify")

h("2.3  Chuyển CFG thành DCG", 2)
para("Mỗi ký hiệu không kết thúc có tham số đầu tiên là cây của nó; các tham số sau mang đặc trưng (Mục 2.4). "
     "Luật từ vựng dùng điều kiện `{ entry(W, Lop) }`, không liệt kê từ. Trong `grammar.pl`, trước mỗi luật DCG có chú "
     "thích `[Cx]` ghi số hiệu luật CFG tương ứng. Bảng dưới được trích trực tiếp từ tệp đó và đối chiếu **toàn bộ** "
     f"{n_dcg_rules} luật DCG. Một luật CFG có thể ứng với nhiều luật DCG, khi DCG tách theo giá trị đặc trưng "
     "(ví dụ C45, C46) hoặc theo trường hợp con (C15: xưng hô + NP chỉ người, xưng hô + tên riêng).", align="justify")


def dcg_rules_from_grammar(text):
    lines, out, i = text.split("\n"), [], 0
    def read_clause(k):
        cl = []
        while k < len(lines):
            cl.append(lines[k].rstrip())
            if lines[k].rstrip().endswith("."):
                break
            k += 1
        return cl, k + 1
    while i < len(lines):
        mm = re.match(r"%\s*\[(C[0-9C+\-]+)\]\s*(.*)", lines[i])
        if not mm:
            i += 1
            continue
        cid, desc = mm.groups()
        i += 1
        while i < len(lines) and lines[i].strip().startswith("%"):
            i += 1
        body = []
        while i < len(lines) and lines[i].strip() and not lines[i].strip().startswith("%"):
            cl, i = read_clause(i)
            body.extend(cl)
        desc = desc.split("  (")[0].replace("->", "→").replace(", voi ", ", với ")
        if body and body[0].startswith("vp_bare"):
            desc += "  [VP bổ ngữ trong C23]"
        out.append((cid, desc, "\n".join(l.replace("    ", "  ") for l in body)))
    return out


DCG_MAP = dcg_rules_from_grammar(grammar_text)
assert sum(c.count("-->") for _, _, c in DCG_MAP) == n_dcg_rules, "co luat DCG chua duoc gan [Cx]"
table(["CFG", "Luật CFG", "Luật DCG (grammar.pl)"], DCG_MAP, widths=[1.7, 4.3, 10.6], size=8.5, code_cols=(2,))
para("**Viết lại luật đệ quy trái C11–C13.** Ký hiệu NP bên trái của C11–C13 luôn là cụm UN N (C10). DCG thay "
     "lời gọi `np` bên trái bằng chính các ký hiệu của C10: `un(un(U)), n_head(n(N), sem(nonhum, noplace)), "
     "{unit_for(U, N)}`, rồi dựng cây lồng `np(np(un(U), n(N)), ADJP, DEM)` trong tham số đầu. Như vậy mọi luật của "
     "`bare_np` đều đọc ít nhất một token trước khi gọi ký hiệu khác. Cây giữ đúng dạng quy ước, `findall` luôn dừng, "
     "và các cây sai quy ước do C11–C13 sinh ra (Mục 2.2) bị loại bỏ.", align="justify")
para("**Phân tầng NP.** `np//2` gồm: tên riêng/đại từ (C5); NP trần `bare_np//3` (C6–C13); định từ hoặc số từ + "
     "`bare_np` (C14); danh từ xưng hô + `bare_np` chỉ người hoặc tên riêng (C15); định từ + danh từ xưng hô + `bare_np` "
     "(C14 với C15, *các anh sinh viên*). C14, C15 chỉ bọc `bare_np` chứ không bọc `np`, nên DCG không chồng định từ "
     "(*các các*) và hoàn toàn không có đệ quy. VP bổ ngữ của *thích* dùng ký hiệu riêng `vp_bare//1`, chỉ có hai dạng "
     "`vp(v(V))` và `vp(v(V), NP)`, ứng với C21, C22.", align="justify")

h("2.4  Tham số phụ mang thông tin cú pháp", 2)
para("Ngoài tham số cây, văn phạm dùng sáu đặc trưng. Mỗi đặc trưng được gán giá trị ở luật từ vựng hoặc luật NP. "
     "Luật cha chặn chuỗi sai **bằng phép hợp nhất**: luật cha ghi sẵn giá trị (hoặc mẫu giá trị) mà nó đòi hỏi ở vị "
     "trí đặc trưng, và nếu giá trị con mang lên không hợp nhất được thì luật thất bại. Văn phạm không dùng phép so "
     "sánh `\\==`. Nhờ đó các chuỗi mà CFG ở Mục 2.2 vẫn chấp nhận bị chặn:", align="justify")
table(["Đặc trưng", "Giá trị", "Gán ở đâu → hợp nhất ở đâu", "Chuỗi bị chặn (CFG nhận)", "Câu đối chứng"], [
    ["Subcat\n(v//3)", "intransitive, transitive, vp_complement_verb",
     "v(v(W), Subcat, _) lấy lớp từ entry/2 → mỗi luật VP ghi sẵn Subcat ứng với loại bổ ngữ (C21–C44)",
     "*an mỉm cười báo*; *minh mượn*", "*an xem báo*; *minh mượn sách*"],
    ["Sem\n(np//2)", "sem(hum|nonhum, place|noplace)",
     "n_head, pn gán Sem → S: np(NP, sem(hum, _)); tân ngữ: np(NP, sem(_, noplace)); PP: np(NP, sem(_, place)); "
     "sau *anh*: bare_np(_, sem(hum, _), _)",
     "*sách mượn minh*; *an học nhà*; *lan đọc sách ở sách*; *anh sách đang nghỉ*",
     "*minh mượn sách*; *an học ở nhà*; *anh sinh viên đang nghỉ*"],
    ["unit_for", "cặp (U, N)", "bare_np C10–C13: {unit_for(U, N)}", "*an tìm quyển báo*", "*an tìm quyển sách*"],
    ["CdOk\n(bare_np//3, det//2)", "yes, no",
     "bare_np: yes nếu có danh từ đơn vị hoặc danh từ không có cặp nào trong unit_for → C14: det(DET, CdOk), "
     "bare_np(_, _, CdOk); số từ ghi CdOk = yes, định từ để tự do",
     "*minh mượn hai sách*", "*minh mượn hai cuốn sách*; *nam làm hai bài*; *các sách*"],
    ["Deg (v//3) và\nAdvF (advp//2)", "Deg: yes, no;\nAdvF: adv_f(aspect|degree, Deg)",
     "v: Deg = yes nếu động từ thuộc vp_complement_verb; advp: *rất* ghi adv_f(degree, yes), *đang/đã* để Deg tự do → "
     "VP hợp nhất Deg của ADVP với Deg của V; ADVP + NEG chỉ nhận adv_f(aspect, _); VP bổ ngữ đòi Deg = no",
     "*lan rất đọc sách*; *minh thích thích sách*", "*lan đang đọc sách*; *lan rất thích sách*"],
    ["HasPP\n(vp//2)", "no_pp, with_pp", "vp → C2, C4 chỉ nhận vp(_, no_pp)",
     "*lan đọc sách ở nhà trong thư viện* (hai PP)", "*lan đọc sách ở nhà*"],
], widths=[2.4, 2.7, 5.2, 3.4, 3.0], size=8.5)
para("**Giải thích chi tiết đặc trưng Sem ở chủ ngữ.** Trong CFG, chuỗi *sách mượn minh* được chấp nhận theo C1: "
     "NP → N (*sách*), VP → V NP (*mượn* + *minh*). Trong DCG, luật C1 gọi `np(NP, sem(hum, _))`, tức đòi đặc trưng "
     "Sem của chủ ngữ phải hợp nhất được với `sem(hum, _)`. Với *sách*, luật từ vựng `n_head` gán "
     "`Sem = sem(nonhum, noplace)` (vì `entry('sách', object_noun)`). Hợp nhất `sem(hum, _) = sem(nonhum, noplace)` "
     "thất bại ở đối số đầu (`hum` ≠ `nonhum`), nên mọi luật S đều không áp dụng được. Câu đối chứng *minh mượn sách* "
     "có chủ ngữ `np(pn('minh'))` với `Sem = sem(hum, noplace)`: hợp nhất thành công, và tân ngữ *sách* hợp nhất với "
     "mẫu `sem(_, noplace)` của luật C22. Đặc trưng này chặn lỗi sai trật tự chủ ngữ–tân ngữ. Trên 20 câu hạt giống, "
     f"số hoán vị token được nhận giảm từ 33 (bản đầu, chưa có ràng buộc) xuống {perm_seed_n}, và {perm_seed_n} hoán vị "
     "còn lại đều đúng cấu trúc (Mục 5).", align="justify")
code("% Sem duoc gan o luat tu vung (C46):\n"
     "n_head(n(W), sem(nonhum, noplace)) --> [W], { entry(W, object_noun) }.\n"
     "% ... va duoc doi hoi bang hop nhat o luat cau (C1):\n"
     "s(s(NP, VP)) -->\n"
     "    np(NP, sem(hum, _)),\n"
     "    vp(VP, _).\n\n"
     "?- phrase(s(T), ['sách', 'mượn', 'minh']).      % false\n"
     "?- phrase(s(T), ['minh', 'mượn', 'sách']).      % T = s(np(pn(minh)), vp(v(mượn), np(n(sách))))")
para("**Đánh đổi của ràng buộc tân ngữ sem(_, noplace).** Ràng buộc này chặn chuỗi thiếu giới từ như *hoa đang học nhà* "
     "(lỗi thiếu thành phần thường gặp khi bỏ *ở*). Vì lexicon không cho biết động từ nào nhận tân ngữ chỉ nơi chốn, "
     "cái giá là các câu đúng như *Nam tìm thư viện*, *Lan thích nhà này* cũng bị bác bỏ. Nhóm chọn ưu tiên chặn chuỗi "
     "thiếu giới từ, vì trong 20 câu hạt giống danh từ chỉ nơi chốn chỉ xuất hiện trong PP.", align="justify")


# ---------------------------------------------------------------- 3 dữ liệu
h("3  Dữ liệu")
h("3.1  Câu phái sinh", 2)
para("Mỗi phép biến đổi được áp dụng cho bốn câu gốc khác nhau (vượt mức tối thiểu ba câu). Câu gốc được chọn "
     "theo điều kiện áp dụng của từng phép: neg chỉ dùng câu có VP bắt đầu bằng động từ; time chỉ dùng câu chưa có "
     "trạng ngữ thời gian; loc chỉ dùng câu chưa có PP; dem/adjp chỉ dùng câu có tân ngữ là danh từ chung chưa có "
     "chỉ định từ/tính từ. Nhóm không dùng s03 làm câu gốc vì đề đã minh hoạ cả sáu phép trên câu này, và không tính "
     "hai bản ghi ví dụ s16_neg, s03_loc.", align="justify")
para("Cây chuẩn được viết tay bằng cách áp phép biến đổi lên cây chuẩn của câu gốc theo `conventions.pdf`, "
     "trước khi chạy văn phạm. Khi câu gốc có hai cây (s09, s10, s11, s12), phép biến đổi áp lên cả hai cây. Phép loc "
     "luôn sinh hai cây (PP gắn VP hoặc S). Nhóm còn kiểm tra máy móc rằng mỗi cây chuẩn: (a) có chuỗi lá đúng bằng "
     "danh sách token; (b) chỉ dùng từ trong lexicon và nhãn hợp lệ; (c) khi bỏ phần được thêm (hoặc khôi phục từ bị "
     "thay) thì trùng với cây của câu gốc.", align="justify")
para("**Ví dụ đầy đủ (phép neg trên câu có hai cây).**", after=2)
code("Câu gốc s09:  Sáng nay, Nam học bài ở thư viện.   (2 cây chuẩn: PP gắn VP hoặc S)\n"
     "Phép neg:     VP bắt đầu bằng v('học') → chèn neg('không') ngay trước v('học') trong cả hai cây\n"
     "Câu phái sinh: Sáng nay, Nam không học bài ở thư viện.\n\n"
     "derived('s09_neg', 's09', neg,\n"
     "    ['sáng nay', ',', 'nam', 'không', 'học', 'bài', 'ở', 'thư viện'],\n"
     "    [s(advp_time('sáng nay'), ',', np(pn('nam')),\n"
     "       vp(neg('không'), v('học'), np(n('bài')), pp(p('ở'), np(n('thư viện'))))),\n"
     "     s(advp_time('sáng nay'), ',', np(pn('nam')),\n"
     "       vp(neg('không'), v('học'), np(n('bài'))), pp(p('ở'), np(n('thư viện'))))]).")
doc.add_picture(str(FIG / "s09_neg_a.png"), width=Cm(14.5))
doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
figure(FIG / "s09_neg_b.png", "Hình 3. Hai cây chuẩn của câu phái sinh s09_neg.", width=14.5)
TR = OrderedDict((t, []) for t in ("subst", "neg", "time", "loc", "dem", "adjp"))
for r in der_rows:
    t, p_ = r["meta"].split(",")
    TR[t].append((r, p_))
table(["STT", "Mã", "Số câu phái sinh", "Mã các câu gốc đã dùng"],
      [[i, t, len(v), ", ".join(p_ for _, p_ in v)] for i, (t, v) in enumerate(TR.items(), 1)]
      + [["", "Tổng", len(der_rows), f"{len({p_ for v in TR.values() for _, p_ in v})} câu gốc khác nhau"]],
      widths=[1.2, 2.5, 3.2, 9.6], size=10, center_cols=(0, 2), bold_last=True)
multi = [r["id"] for r in der_rows if r["expected"] > 1]
para(f"Có {len(multi)} câu phái sinh có hai cây chuẩn: " + ", ".join(multi) + ". Toàn bộ câu phái sinh và kết quả "
     "nằm ở Phụ lục A.", align="justify")

h("3.2  Bộ kiểm thử của nhóm", 2)
amb = [r for r in test_rows if r["id"] in ("tc01", "tc02", "tc03", "tc04", "tc05")]
assert all(r["expected"] >= 2 for r in amb)
amb_all = [r["id"] for r in test_rows if r["expected"] >= 2]
para(f"`tests.pl` gồm {len(test_rows)} ca `test_case/3`: {len(amb)} câu mơ hồ (tc01–tc05) và 8 cặp chuỗi sai – câu "
     f"đối chứng (tc06–tc21); câu đối chứng tc17 cũng có hai cây, nên có tất cả {len(amb_all)} ca kỳ vọng từ hai cây trở lên. Cả năm câu mơ hồ đều do C2/C4 và C33–C44 cùng cho phép gắn PP, nhưng nhóm chọn ngữ cảnh "
     "khác nhau để kiểm tra mơ hồ không bị luật khác làm mất hoặc nhân đôi: nội động từ (tc01); *thích* + VP bổ ngữ, "
     "trong đó PP không được vào VP bổ ngữ nên chỉ có hai cây chứ không phải ba (tc02); trạng ngữ thời gian + phủ định "
     "(tc03); phó từ thể + phủ định (tc04); NP có số từ, đơn vị và tính từ (tc05).", align="justify")
PAIRS = [
    ("tc06 / tc07", "an mỉm cười báo", "An xem báo.", "Subcat: nội động từ không nhận tân ngữ"),
    ("tc08 / tc09", "an tìm quyển báo", "An tìm quyển sách.", "unit_for: không có cặp (quyển, báo)"),
    ("tc10 / tc11", "lan rất đọc sách", "Lan đang đọc sách.", "Deg/AdvF: *rất* đòi Deg = yes, *đọc* có Deg = no"),
    ("tc12 / tc13", "anh sách đang nghỉ", "Anh sinh viên đang nghỉ.", "Sem: sau *anh* phải là NP sem(hum, _)"),
    ("tc14 / tc15", "sách mượn minh", "Minh mượn sách.", "Sem: chủ ngữ phải là sem(hum, _) (sai trật tự)"),
    ("tc16 / tc17", "an học nhà", "An học ở nhà. (2 cây)", "Sem: tân ngữ phải là sem(_, noplace) (thiếu giới từ)"),
    ("tc18 / tc19", "minh mượn hai sách", "Minh mượn hai cuốn sách.", "CdOk: số từ đòi CdOk = yes, *sách* trần có CdOk = no"),
    ("tc20 / tc21", "lan không đã đọc sách", "Lan đã không đọc sách.", "Trật tự trong VP (C30): ADVP đứng trước NEG"),
]
table(["Cặp", "Chuỗi sai (kỳ vọng [])", "Câu đối chứng", "Thông tin chặn chuỗi sai"],
      [[a, f"*{b}*", c, d] for a, b, c, d in PAIRS], widths=[2.4, 4.0, 4.6, 5.6], size=9.5)
para("Mỗi chuỗi sai khác câu đối chứng ngay sau nó ở đúng một vị trí (thay một từ, thêm/bớt một từ hoặc đổi chỗ "
     "hai từ kề nhau), nên kết quả `[]` chỉ có thể do thông tin ghi ở cột cuối.", align="justify")

# ---------------------------------------------------------------- 4 kết quả
h("4  Kết quả")
para("Mỗi câu được chạy bằng các truy vấn ở Mục 4.2 của đề: `findall(T, phrase(s(T), Tokens), Ts), length(Ts, N)` "
     "cho số cây trả về N; `phrase(s(Gold), Tokens)` cho biết từng cây chuẩn có được tạo ra không (khớp). "
     "Thiếu = Kỳ vọng − Khớp, Thừa = Trả về − Khớp; một câu đạt khi thiếu = 0 và thừa = 0. Để tránh sai sót khi chép tay, "
     "nhóm dùng một tệp Prolog riêng (không nộp) gọi đúng các truy vấn này cho mọi câu và xuất bảng. Mọi số liệu "
     "đều tái lập được bằng tay theo Phụ lục B. Bảng từng câu nằm ở Phụ lục A.", align="justify")
table(["Tập", "Số câu", "Số câu đạt"], [
    ["Hạt giống", len(seed_rows), n_ok(seed_rows)],
    ["Phái sinh", len(der_rows), n_ok(der_rows)],
    ["Kiểm thử của nhóm", len(test_rows), n_ok(test_rows)],
], widths=[7, 3, 3], size=10.5, center_cols=(1, 2))
para("Trong bảng theo hiện tượng, một câu được đếm vào mọi hiện tượng ghi trong `seed/4` của câu đó, nên tổng các "
     "dòng (" + str(sum(H_COUNT.values())) + ") lớn hơn 20.", align="justify")
table(["Hiện tượng (tập hạt giống)", "Số câu", "Số câu đạt"],
      [[k.upper(), H_COUNT[k], sum(1 for r in seed_rows if k in r["meta"].split(",") and r["ok"] == "yes")]
       for k in ("h1", "h2", "h3", "h4", "h5")], widths=[7, 3, 3], size=10.5, center_cols=(1, 2))
table(["Phép biến đổi (tập phái sinh)", "Số câu", "Số câu đạt"],
      [[t, len(v), sum(1 for r, _ in v if r["ok"] == "yes")] for t, v in TR.items()],
      widths=[7, 3, 3], size=10.5, center_cols=(1, 2))
tot_dup = sum(r["duplicates"] for r in rows)
para(f"Tổng số cây trùng trong mọi kết quả `findall` là {tot_dup}: văn phạm không có mơ hồ giả. Mọi câu có hai cây "
     "chuẩn đều cho đúng hai cây, gồm 4 câu hạt giống, "
     f"{len(multi)} câu phái sinh và {sum(1 for r in test_rows if r['expected'] > 1)} ca kiểm thử.", align="justify")

# ---------------------------------------------------------------- 5 phân tích lỗi
h("5  Phân tích lỗi")
para(f"**Bản nộp:** mọi câu của ba tập đều đạt ({n_ok(rows)}/{len(rows)}), nên không còn câu nào cần phân tích. "
     "Dưới đây là các lỗi nhóm đã gặp trong quá trình phát triển. Chúng được phát hiện bằng bảng đối chiếu, bằng bộ thăm dò "
     f"riêng ({probe_all} câu mới có cây chuẩn viết tay và {rej_all} chuỗi sai), và bằng một lượt rà soát độc lập theo đề. "
     "Bộ thăm dò được dựng để mô phỏng tập kiểm tra của giảng viên: câu mới cùng từ vựng; chuỗi sai trật tự, thiếu thành phần "
     "hoặc có từ lạ.", align="justify")
table(["Mã câu", "Thiếu/Thừa", "Nguyên nhân", "Giải thích và cách khắc phục"], [
    ["*sách đọc lan* (thăm dò); 33 hoán vị của câu hạt giống", "Thừa 1", "Văn phạm",
     "Bản đầu không ràng buộc chủ ngữ nên nhận câu đảo chủ ngữ – tân ngữ. Thêm đặc trưng Sem, chủ ngữ phải là sem(hum, _) (Mục 2.4)."],
    ["*hoa học nhà*, *hoa đang học nhà*", "Thừa 1", "Văn phạm",
     "*học* ngoại động nhận *nhà* làm tân ngữ, tức nhận chuỗi thiếu giới từ. Tân ngữ phải là sem(_, noplace)."],
    ["*Lan đã không đọc sách*; *Minh đã không mượn sách ở thư viện*", "Thiếu 1; Thiếu 2", "Văn phạm",
     "Thiếu luật cho ADVP và NEG cùng xuất hiện, dù quy ước cho phép `vp([ADVP],[neg],...)`. Thêm 6 luật C30–C32, C42–C44."],
    ["*minh mượn hai sách*, *an tìm ba sách cũ*", "Thừa 1", "Văn phạm",
     "Số từ đi thẳng với danh từ cần đơn vị. Thêm đặc trưng CdOk."],
    ["s02, s12, s02_time, s02_loc, s12_dem", "Thừa 1–2", "Văn phạm (mơ hồ giả)",
     "Một phiên bản trung gian kiểm tra bằng điều kiện `{DType == plain ; CdOk == yes}`. Với *các sinh viên* cả hai vế "
     "đều đúng, nên cùng một cây được tạo hai lần (cây trùng). Tương tự với *đang thích*. Bản nộp bỏ hẳn các điều kiện "
     "dạng này và chặn bằng hợp nhất (Mục 2.4), nên mỗi cây chỉ có một đường sinh."],
    ["*các anh sinh viên đang học* (thăm dò)", "Thiếu 1", "Văn phạm",
     "Thiếu luật định từ đứng trước danh từ xưng hô (kết hợp C14 và C15). Thêm một luật DCG."],
    ["(bản đầu của grammar.pl)", "—", "Vi phạm yêu cầu",
     "Bản đầu dùng vị từ phụ `valid_vp_adv/2` (không phải luật DCG) và viết cứng từ *thích*; `n_head`, `un` trả về từ "
     "chứ không trả về cây ở tham số đầu. Đã sửa: dùng đặc trưng Deg lấy từ lớp vp_complement_verb, và cho `n_head`, `un` "
     "trả về `n(W)`, `un(W)`."],
    ["s03_dem, s17_dem, s19_adjp (bản đầu derived.pl)", "—", "Câu phái sinh",
     "s03_dem trùng nguyên văn ví dụ của đề; s17_dem *một cuốn sách đó* không tự nhiên; s19_adjp thêm *rất hay* trong khi "
     "đề mô tả phép adjp là thêm `adjp(adj(A))`. Đã thay bằng s18_dem, s04_dem, và s19_adjp *tạp chí cũ*."],
], widths=[3.6, 2.0, 2.4, 8.6], size=9)
para("**Kiểm tra độ bền của bản nộp.** "
     f"(a) Thay một token bằng từ ngoài từ vựng: {oov_all} chuỗi, {oov_acc} chuỗi được nhận. "
     f"(b) Hoán vị token (câu ≤ 8 token): trên 20 câu hạt giống còn {perm_seed_n} hoán vị khác câu gốc được nhận; tính "
     f"cả câu phái sinh là {perm_n}. Tất cả đều đúng cấu trúc, ví dụ *sinh viên không nộp bài này* (hoán vị của s15), "
     "*sinh viên đang làm các bài* (hoán vị của s02). Một số chuỗi đúng cấu trúc nhưng lạ về nghĩa, như *một sinh viên "
     "này mượn cuốn sách* và *sinh viên khó này không nộp bài*, được ghi ở Mục 6. "
     f"(c) Xoá một token: {del_n} chuỗi được nhận, đều là câu đúng do bỏ thành phần tuỳ chọn (ví dụ *lan đọc sách*). "
     "Mọi chuỗi xoá mất thành phần bắt buộc (tân ngữ, giới từ, danh từ đơn vị sau số từ, dấu phẩy) đều bị bác bỏ. "
     f"(d) Bộ thăm dò: {probe_ok}/{probe_all} câu mới đạt, {rej_ok}/{rej_all} chuỗi sai bị bác bỏ.", align="justify")

# ---------------------------------------------------------------- 6 kết luận
h("6  Kết luận")
para("Văn phạm DCG phủ đủ năm hiện tượng H1–H5, tạo đúng cây chuẩn cho toàn bộ 20 câu hạt giống, 24 câu phái sinh "
     "và 21 ca kiểm thử, không có mơ hồ giả, và luôn dừng. Mơ hồ gắn cụm giới từ được giữ đúng như quy ước. Luật đệ quy "
     "trái của NP được viết lại mà không thay đổi dạng cây. Sáu tham số phụ chặn các lỗi điển hình bằng phép hợp nhất: "
     "sai khung động từ, sai trật tự chủ ngữ – tân ngữ, thiếu giới từ, thiếu danh từ đơn vị, sai cặp đơn vị – danh từ, "
     "sai phó từ.", align="justify")
para("**Hạn chế của văn phạm.**", after=2)
bullet("Chỉ có một ràng buộc chung về tân ngữ: tân ngữ không phải danh từ chỉ nơi chốn. Ràng buộc này chặn *học nhà* "
       "nhưng cũng bác bỏ câu đúng như *Nam tìm thư viện*. Ngược lại, tân ngữ chỉ người được nhận với mọi ngoại động từ: "
       "đúng với *Minh tìm Lan*, *Lan thích Minh*, nhưng cũng nhận câu sai nghĩa như *Nam nộp Hoa*. Muốn xử lý đúng cần "
       "thông tin về loại tân ngữ của từng động từ, mà lexicon không có.")
bullet("Ngoại động từ luôn cần tân ngữ, kể cả trong VP bổ ngữ, nên *Lan thích đọc* không được nhận (*đọc* chỉ có lớp transitive).")
bullet("Phó từ thể và phủ định đi cùng nhau không phân biệt *đã không* (tự nhiên) với *đã chưa*, *đang chưa* (sai), "
       "vì lexicon không phân lớp nhỏ hơn cho *không/chưa*.")
bullet("Tính từ không bị ràng buộc nghĩa (*sinh viên khó*); số từ *một* + chỉ định từ (*một sinh viên này*) vẫn được nhận.")
bullet("Mỗi câu có tối đa một cụm giới từ; trạng ngữ thời gian chỉ ở đầu câu.")
para("**Hạn chế của dữ liệu.** Câu phái sinh chỉ áp dụng một phép biến đổi mỗi lần; tập kiểm thử tập trung vào các "
     "đặc trưng của văn phạm nên chưa đo được độ phủ ngữ nghĩa. Cây chuẩn do nhóm tự viết nên có thể còn khác với cách "
     "hiểu quy ước của giảng viên ở các cấu trúc mà quy ước không nêu rõ (ví dụ *anh Nam*, *các anh sinh viên*).",
     align="justify")


# ---------------------------------------------------------------- đóng góp, tham khảo
h("Đóng góp của thành viên")
table(["Thành viên", "Phần việc đã thực hiện", "Minh chứng (tệp, luật, mã câu, mục báo cáo)"],
      [[f"{mm['name']}, {mm['mssv']}", mm["work"], mm["evidence"]] for mm in team["members"]],
      widths=[4.2, 6.2, 6.2], size=10)
h("Tài liệu tham khảo")
for ref in [
    "[1] Giảng viên học phần Ngôn ngữ học máy tính (2026). *Bộ phân tích cú pháp DCG cho tiếng Việt – Yêu cầu đồ án*; "
    "*Quy ước token, dữ liệu và cây cú pháp* (conventions.pdf); `corpus_seed.pl`, `lexicon.pl`.",
    "[2] SWI-Prolog Reference Manual, mục *DCG Grammar rules*. https://www.swi-prolog.org/pldoc/man?section=DCG",
    "[3] P. Blackburn, J. Bos, K. Striegnitz (2006). *Learn Prolog Now!*, chương 7–8 (Definite Clause Grammars, "
    "More DCGs). College Publications.",
    "[4] F. C. N. Pereira, D. H. D. Warren (1980). Definite clause grammars for language analysis. "
    "*Artificial Intelligence* 13(3), 231–278.",
    "[5] D. Jurafsky, J. H. Martin. *Speech and Language Processing* (3rd ed. draft), chương Context-Free Grammars "
    "and Constituency Parsing.",
]:
    para(ref, size=11, align="justify")

# ---------------------------------------------------------------- phụ lục
h("A  Bảng đối chiếu từng câu")
para("Mỗi câu một dòng, cho cả ba tập. Chuỗi phải bác bỏ ghi dạng token, kỳ vọng 0 cây.", size=11)
SETNAME = {"seed": "Hạt giống", "derived": "Phái sinh", "tests": "Kiểm thử"}
data = []
for r in rows:
    s_ = f"*{raw(r['tokens'])}* (bác bỏ)" if r["expected"] == 0 else sent(r["tokens"])
    data.append([SETNAME[r["set"]], r["id"], s_, r["expected"], r["returned"], r["matched"],
                 "có" if r["ok"] == "yes" else "không"])
table(["Tập", "Mã câu", "Câu", "Kỳ vọng", "Trả về", "Khớp", "Đạt?"], data,
      widths=[2.0, 2.1, 7.6, 1.5, 1.4, 1.3, 1.2], size=8.5, center_cols=(3, 4, 5, 6))

h("B  Cách chạy")
para("Mở SWI-Prolog trong thư mục chứa `grammar.pl` và `lexicon.pl`, rồi nạp văn phạm (không có lỗi hay cảnh báo):",
     size=11)
code("?- [grammar].\n"
     "true.\n\n"
     "% Liệt kê mọi cây của một câu\n"
     "?- findall(T, phrase(s(T), ['lan', 'đang', 'mỉm cười']), Ts), length(Ts, N).\n"
     "Ts = [s(np(pn(lan)), vp(advp(adv(đang)), v('mỉm cười')))],\n"
     "N = 1.\n\n"
     "% Kiểm tra văn phạm có tạo đúng một cây chuẩn không\n"
     "?- phrase(s(s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười')))), ['lan', 'đang', 'mỉm cười']).\n"
     "true.\n\n"
     "% Câu có hai cây (PP gắn VP hoặc S)\n"
     "?- findall(T, phrase(s(T), ['hoa', 'đang', 'học', 'ở', 'nhà']), Ts), length(Ts, N).\n"
     "N = 2.\n\n"
     "% Chuỗi phải bị bác bỏ\n"
     "?- findall(T, phrase(s(T), ['sách', 'mượn', 'minh']), Ts).\n"
     "Ts = [].\n\n"
     "% Nạp dữ liệu phái sinh và bộ kiểm thử\n"
     "?- [derived], [tests].\n"
     "?- derived('s09_neg', _, _, Toks, Gs), findall(T, phrase(s(T), Toks), Ts), length(Ts, N), length(Gs, K).\n"
     "N = 2, K = 2.", size=8.5)

h("C  Danh mục sản phẩm nộp")
table(["Tệp", "Nội dung", "Đã có"], [
    ["report.pdf", "Báo cáo này", "☑"],
    ["grammar.pl", f"Văn phạm DCG, ký hiệu khởi đầu s//1; nạp lexicon.pl; {n_dcg_rules} luật DCG; nạp không lỗi, không cảnh báo", "☑"],
    ["lexicon.pl", "Bản sao chính xác tệp được cung cấp (SHA-256 trùng bản gốc)", "☑"],
    ["corpus_seed.pl", "Bản sao chính xác tệp được cung cấp (SHA-256 trùng bản gốc)", "☑"],
    ["derived.pl", f"{len(der_rows)} bản ghi derived/5 (4 cho mỗi phép biến đổi, 4 câu gốc khác nhau mỗi phép)", "☑"],
    ["tests.pl", f"{len(test_rows)} ca test_case/3: {len(amb)} câu mơ hồ (tc01–tc05; câu đối chứng tc17 cũng có 2 cây), 8 cặp chuỗi bị bác bỏ – câu đối chứng", "☑"],
], widths=[3, 12, 1.6], size=10, code_cols=(0,), center_cols=(2,))

out_docx = OUT / "report.docx"
doc.save(out_docx)
print("Da tao", out_docx)

# ---------------------------------------------------------------- PDF qua Word
if "--no-pdf" not in sys.argv:
    out_pdf = OUT / "report.pdf"
    ps = (
        "$ErrorActionPreference='Stop';"
        "$w=New-Object -ComObject Word.Application; $w.Visible=$false;"
        f"$d=$w.Documents.Open('{out_docx}');"
        "$d.Fields.Update() | Out-Null;"
        f"$d.ExportAsFixedFormat('{out_pdf}', 17);"
        "$d.Close($false); $w.Quit()"
    )
    subprocess.run(["powershell", "-NoProfile", "-Command", ps], check=True)
    print("Da tao", out_pdf)
