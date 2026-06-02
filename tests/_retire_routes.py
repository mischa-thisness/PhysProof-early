#!/usr/bin/env python3
"""Retire residual dashboard routes from index.js by anchor-based block removal."""
import sys

PATH = "/home/mischa/projects/PhysProof/dashboard/src/index.js"
src = open(PATH, encoding="utf-8").read()
orig_len = len(src)

# 1) Remove the PRIVACY_HTML import line.
import_line = "import { PRIVACY_HTML } from './html/privacy.js';\n"
assert src.count(import_line) == 1, f"import anchor count != 1"
src = src.replace(import_line, "")

# 2) Block removals: (start_anchor, end_exclusive_anchor). Removes [start, end).
blocks = [
    # /privacy handler -> up to /glossary handler
    ("      // Privacy policy (standalone page)",
     "      // Dashboard glossary — explains every stat-pill term"),
    # /paper standalone handler -> up to /the-field-that-wants-me
    ("      // Standalone paper view (full-page rendering with KaTeX)",
     "      // \"The Field That Wants Me\" — a compilation"),
    # /cite/{sha} handler -> up to /bootstrap paper
    ("      // Citation snapshot — physproof.thisness.us/cite/{sha} (EW-12, s469).",
     "      // Bootstrap pillar paper — \"Digital Physics Bootstrap"),
    # /text + /paradigm + /learn -> up to the SPA_ROUTES section
    ("      // /text — plain-text accessible mode",
     "      // SPA — serve for all dashboard routes"),
]

for start, end in blocks:
    si = src.find(start)
    assert si != -1, f"START not found: {start!r}"
    assert src.count(start) == 1, f"START not unique: {start!r}"
    ei = src.find(end, si)
    assert ei != -1, f"END not found after start: {end!r}"
    assert src.count(end) == 1, f"END not unique: {end!r}"
    src = src[:si] + src[ei:]

# Sanity: none of the retired route literals should remain.
for tok in ['"/privacy"', '"/paper"', '"/text"', '"/text.txt"', '"/cite/"', '"/paradigm"', '"/learn"', "PRIVACY_HTML"]:
    assert tok not in src, f"residual token still present: {tok}"

open(PATH, "w", encoding="utf-8").write(src)
print(f"OK: index.js {orig_len} -> {len(src)} bytes ({orig_len - len(src)} removed)")
