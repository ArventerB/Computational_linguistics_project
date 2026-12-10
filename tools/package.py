# -*- coding: utf-8 -*-
"""Đóng gói bài nộp: dist/<MSSV>_DCG.zip (hoặc <MSSV1>_<MSSV2>_DCG.zip).

Chạy từ thư mục Project:  python tools/package.py
- Lấy MSSV từ report/team.json (nếu còn placeholder thì đặt tên MSSV_DCG.zip và cảnh báo).
- Kiểm SHA-256 của lexicon.pl, corpus_seed.pl so với Data/.
- Nén 6 tệp vào gốc ZIP, giải nén ra thư mục tạm và chạy lại văn phạm trên chính bản trong ZIP.
"""
import hashlib
import json
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SWIPL = r"D:\swipl\bin\swipl.exe"
FILES = {
    "report.pdf": ROOT / "report" / "report.pdf",
    "grammar.pl": ROOT / "submission" / "grammar.pl",
    "lexicon.pl": ROOT / "submission" / "lexicon.pl",
    "corpus_seed.pl": ROOT / "submission" / "corpus_seed.pl",
    "derived.pl": ROOT / "submission" / "derived.pl",
    "tests.pl": ROOT / "submission" / "tests.pl",
}


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def main():
    ok = True
    team = json.loads((ROOT / "report" / "team.json").read_text(encoding="utf-8"))
    ids = [m["mssv"] for m in team["members"] if m.get("mssv")]
    real = [i for i in ids if re.fullmatch(r"\w+", i)]
    if len(real) != len(ids) or not real:
        print("CANH BAO: report/team.json con placeholder MSSV -> tam dat ten MSSV_DCG.zip")
        name = "MSSV_DCG"
    else:
        name = "_".join(real) + "_DCG"

    for f in ("lexicon.pl", "corpus_seed.pl"):
        same = sha(FILES[f]) == sha(ROOT / "Data" / f)
        print(f"{'PASS' if same else 'FAIL'}  {f} giong het Data/{f} (SHA-256)")
        ok &= same
    for f, p in FILES.items():
        if not p.exists():
            print(f"FAIL  thieu {p}")
            ok = False
    if not ok:
        sys.exit(1)

    dist = ROOT / "dist"
    if dist.exists():
        shutil.rmtree(dist)
    folder = dist / name
    folder.mkdir(parents=True)
    for f, p in FILES.items():
        shutil.copy2(p, folder / f)
    zpath = dist / f"{name}.zip"
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
        for f in FILES:
            z.write(folder / f, arcname=f)
    print(f"Da tao {zpath}")

    # Giai nen va chay lai tren ban trong ZIP
    with tempfile.TemporaryDirectory() as tmp:
        with zipfile.ZipFile(zpath) as z:
            names = sorted(z.namelist())
            z.extractall(tmp)
        print("Noi dung ZIP:", names)
        ok &= names == sorted(FILES)
        goal = (
            "[grammar], use_module(corpus_seed), [derived], [tests],"
            "findall(ok, (corpus_seed:seed(Id,_,Tk,G), findall(A, corpus_seed:seed_alternative(Id,A), As),"
            "  Gs=[G|As], findall(T, phrase(s(T),Tk), Ts), msort(Ts,S1), msort(Gs,S1)), L1), length(L1,N1),"
            "findall(ok, (derived(_,_,_,Tk,Gs), findall(T, phrase(s(T),Tk), Ts), msort(Ts,S2), msort(Gs,S2)), L2), length(L2,N2),"
            "findall(ok, (test_case(_,Tk,Gs), findall(T, phrase(s(T),Tk), Ts), msort(Ts,S3), msort(Gs,S3)), L3), length(L3,N3),"
            "aggregate_all(count, derived(_,_,_,_,_), D), aggregate_all(count, test_case(_,_,_), C),"
            "format('seed ~w/20, derived ~w/~w, tests ~w/~w~n', [N1, N2, D, N3, C])"
        )
        r = subprocess.run([SWIPL, "-q", "-g", goal, "-t", "halt"], cwd=tmp,
                           capture_output=True, text=True, encoding="utf-8")
        print("Chay lai tren ban trong ZIP:", r.stdout.strip())
        if r.stderr.strip():
            print("CANH BAO/LOI khi nap:", r.stderr.strip())
            ok = False
        ok &= r.returncode == 0 and bool(re.fullmatch(r"seed 20/20, derived (\d+)/\1, tests (\d+)/\2", r.stdout.strip()))
    print("KET QUA:", "PASS" if ok else "FAIL")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
