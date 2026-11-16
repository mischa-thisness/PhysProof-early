#!/usr/bin/env python3
"""Independent lexical cross-check of foundations.json (advisory instrument).

Runs the glossary's own match_terms/code_terms (case-insensitive, word-bounded,
via check-glossary-coverage.term_pattern) over each module's full source at the
base revision. Reports, per module, (a) mapped concepts with no lexical hit
(candidates for a stretched mapping, to be justified from statements) and
(b) lexically hit entries not mapped (candidates for omission). A lexical hit is
not semantic coverage, and a missing hit is not a wrong mapping.
"""
import importlib.util, json, re, subprocess, sys
from collections import defaultdict
from pathlib import Path

BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
root = Path.cwd()
spec = importlib.util.spec_from_file_location("gc", root / "scripts/check-glossary-coverage.py")
gc = importlib.util.module_from_spec(spec); spec.loader.exec_module(gc)
show = lambda p: subprocess.run(["git", "show", f"{BASE}:{p}"], capture_output=True, check=True).stdout.decode()
entries = json.loads(show("dashboard/src/data/glossary-entries.json"))
terms = defaultdict(set)
for e in entries:
    for t in e.get("match_terms", []) + e.get("code_terms", []):
        terms[gc.normalize_term(t)].add(e["id"])
pat = gc.term_pattern(list(terms))
review = json.loads(Path("META/glossary-module-review-2026-11-15/foundations.json").read_text())
out = {"unhit_mapped": {}, "hit_unmapped": {}}
for r in review["new_modules"]:
    src = gc.normalize_prose(re.sub(r"<svg.*?</svg>", " ", show(r["path"]), flags=re.S))
    hits = set()
    for m in pat.finditer(src):
        hits |= terms[gc.normalize_term(m[0])]
    mapped = set(r["required_concepts"])
    if mapped - hits:
        out["unhit_mapped"][r["path"]] = sorted(mapped - hits)
    if hits - mapped:
        out["hit_unmapped"][r["path"]] = sorted(hits - mapped)
allmapped = sum(len(r["required_concepts"]) for r in review["new_modules"])
unhit = sum(len(v) for v in out["unhit_mapped"].values())
out["totals"] = {"mapped_links": allmapped, "mapped_links_without_lexical_hit": unhit,
                 "modules_with_unmapped_hits": len(out["hit_unmapped"])}
print(json.dumps(out, indent=1))
