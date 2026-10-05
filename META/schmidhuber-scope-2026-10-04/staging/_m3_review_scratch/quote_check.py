#!/usr/bin/env python3
"""Reviewer check: every quotation of the paper in the staged file must occur in the
paper text (pdftotext, two-column layout), modulo line-break hyphenation, the
numeric reference markers ("24)" etc.) and typographic quotes/ligatures.
Also lists every identifier-like token (DOI, arXiv id, year, volume/pages) in the file."""
import re
import sys

lean_path, paper_path = sys.argv[1], sys.argv[2]
lean = open(lean_path, encoding="utf-8").read()
paper_lines = open(paper_path, encoding="utf-8").read().split("\n")

def left_column(lines):
    out = []
    for ln in lines:
        s = ln.rstrip("\n")
        m = re.match(r"^(\s*\S.*?)(\s{4,}\S.*)?$", s)
        out.append((m.group(1) if m else s).strip())
    return out

def norm(t):
    t = t.replace("ﬁ", "fi").replace("ﬂ", "fl").replace("ﬀ", "ff")
    t = t.replace("’", "'").replace("‘", "'").replace("“", '"').replace("”", '"')
    t = t.replace("—", "-").replace("–", "-")
    t = re.sub(r"-\n", "", t)                 # hyphenated line breaks
    t = t.replace("\n", " ")
    t = re.sub(r"\s\d+\)(?:\s*,\s*\d+\))*", "", t)   # reference markers "24)" / "47), 60)"
    t = re.sub(r"\s+", " ", t)
    return t.strip()

def window(a, b):
    return norm("\n".join(left_column(paper_lines[a - 1:b])))

s35 = window(190, 212)
s43 = window(339, 350)

quotes = [
    ("S4.3 full sentence", s43,
     "The curiosity reward is again proportional to the predictor's surprise / information gain, "
     "this time measured as the Kullback-Leibler distance between the learning predictor's subjective "
     "probability distributions before and after new observations - the relative entropy between its "
     "prior and posterior."),
    ("S4.3 tail", s43, "the relative entropy between its prior and posterior"),
    ("S4.3 head", s43,
     "the learning predictor's subjective probability distributions before and after new observations"),
    ("S3.5 two extremes", s35, "two extreme examples of uninteresting, unsurprising, boring data"),
    ("S3.5 both cases", s35,
     "In both cases the data is boring as it does not allow for further compression progress."),
]
ok = True
lean_norm = norm(re.sub(r"\n\s*", "\n", lean))
lean_flat = re.sub(r"\s+", " ", lean.replace("’", "'"))
for label, hay, q in quotes:
    in_paper = norm(q) in hay
    # the quotation as it stands in the Lean file (whitespace-insensitive)
    in_lean = re.sub(r"\s+", " ", q) in lean_flat
    print(f"{label}: in paper text = {in_paper}; present in staged file = {in_lean}")
    ok = ok and in_paper
print("ALL PAPER QUOTATIONS VERIFIED" if ok else "QUOTATION MISMATCH")

print("\n--- every double-quoted span in the comment blocks that mentions the paper sections ---")
for m in re.finditer(r'"([^"\n]{12,}(?:\n[^"\n]*){0,6}?)"', lean[: lean.find("import Mathlib")]):
    span = re.sub(r"\s+", " ", m.group(1))
    print("  ·", span[:150])

print("\n--- identifier-like tokens in the staged file ---")
for pat, name in [(r"10\.\d{4,9}/[^\s\"')|]+", "DOI"), (r"arXiv:\S+|arxiv\.org/\S+", "arXiv"),
                  (r"\b(1[89]\d\d|20\d\d)\b", "year"), (r"\b\d+\(\d+\)[:,]?\s*\d+\s*[-–]\s*\d+", "vol(issue) pages"),
                  (r"pages?\s+\d+\s*[-–]\s*\d+|vol\.\s*\d+", "vol/pages"), (r"https?://[^\s|\"')]+", "url")]:
    found = sorted(set(re.findall(pat, lean)))
    print(f"{name}: {found}")
