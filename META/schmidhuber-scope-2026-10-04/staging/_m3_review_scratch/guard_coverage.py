#!/usr/bin/env python3
"""Review helper: compare declared theorem/lemma/def names with the guard block.

Usage: guard_coverage.py <lean file>
"""
import re
import sys

src = open(sys.argv[1], encoding="utf-8").read()

# strip block comments (non-nested is enough for this file) and line comments
body = re.sub(r"/-.*?-/", "", src, flags=re.S)
body = re.sub(r"--.*", "", body)

thm = re.findall(r"^(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+)?(?:theorem|lemma)\s+([A-Za-z_][\w'.₀-₉]*)", body, flags=re.M)
defs = re.findall(r"^(?:@\[[^\]]*\]\s*)?(?:noncomputable\s+)?(?:def|abbrev|instance|structure|inductive|class)\s+([A-Za-z_][\w'.₀-₉]*)", body, flags=re.M)
ns_guard = re.findall(r"^assert_no_sorry\s+(\S+)", src, flags=re.M)
pk_guard = re.findall(r"^assert_pure_kernel\s+(\S+)", src, flags=re.M)
examples = len(re.findall(r"^example\b", body, flags=re.M))
checks = len(re.findall(r"^#check\b", body, flags=re.M))

print(f"theorems/lemmas declared : {len(thm)} (distinct {len(set(thm))})")
print(f"defs declared            : {len(defs)} -> {defs}")
print(f"assert_no_sorry guards   : {len(ns_guard)} (distinct {len(set(ns_guard))})")
print(f"assert_pure_kernel guards: {len(pk_guard)} (distinct {len(set(pk_guard))})")
print(f"examples                 : {examples}")
print(f"#check lines             : {checks}")
print("theorems missing assert_no_sorry   :", sorted(set(thm) - set(ns_guard)))
print("theorems missing assert_pure_kernel:", sorted(set(thm) - set(pk_guard)))
print("no_sorry guards on unknown names   :", sorted(set(ns_guard) - set(thm) - set(defs)))
print("pure_kernel guards on unknown names:", sorted(set(pk_guard) - set(thm) - set(defs)))
print("defs without assert_pure_kernel    :", sorted(set(defs) - set(pk_guard)))
dups = sorted({n for n in thm if thm.count(n) > 1})
print("duplicate theorem names            :", dups)
# every theorem/def preceded by a docstring?
missing_doc = []
lines = src.splitlines()
for i, line in enumerate(lines):
    m = re.match(r"^(?:@\[[^\]]*\]\s*)?(?:noncomputable\s+)?(?:theorem|lemma|def|abbrev)\s+([A-Za-z_][\w'.₀-₉]*)", line)
    if m:
        j = i - 1
        while j >= 0 and lines[j].strip() == "":
            j -= 1
        if not lines[j].rstrip().endswith("-/"):
            missing_doc.append(m.group(1))
print("declarations without a preceding docstring:", missing_doc)
print("declared theorem names:")
for n in thm:
    print("  ", n)
