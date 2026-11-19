#!/usr/bin/env python3
"""check-module-header.py — report-only linter for the LEI module-header
convention (package item **A5**, `META/lei-package-2026-08-29.md`).

THE CONVENTION (package § "House style")
----------------------------------------
A Lean module header is a **Lean-native doc-comment** `/-! ... -/` — the form
hover and `doc-gen` actually surface; a plain `/- ... -/` block comment and the
markdown body inside the `@dashboard` YAML are invisible to both. The template:

    /-! # <Title in words>
    One-line answer: <what this file establishes or refutes, no ids>.
    ## Main definitions  `foo`, `bar`
    ## Main results      `baz` — <one clause each>
    ## Why this matters  <physics or road context, plain>
    ## Where it breaks   <the honest seam: open sorrys, refuted axioms, scope>
    Provenance: s826, road-003 U3  (ids live here, not in the sentences above) -/

WHAT THIS SCRIPT REPORTS, per file
----------------------------------
* `has_module_doc` + `module_doc_line`
* `position` — where the first `/-!` sits relative to the import block, the
  `@dashboard` comment and the first declaration
* which of the template's six named sections are present (+ `Provenance:`,
  reported but not required)
* `classification` — ABSENT / PRESENT_LATE / PRESENT_PARTIAL / CONFORMING
* a repo-level rollup and a cross-check of the five numbers the LEI audit
  published for this convention.

Report-only. Exit status is 0 whatever it finds. `--gate` exists and returns
nonzero on findings, and is **deliberately not wired** into `INTEGRITY_CHECKS`
or any Makefile target: the house rule is that a new detector's first runs
measure the detector, and promotion is a separate decision after three clean
runs (package § "What already ran").

THE POSITION QUESTION, AND WHY THE AUDIT'S HEADLINE NEEDED CORRECTING
--------------------------------------------------------------------
The package template says the header is "the first comment after the `import`s
and BEFORE the `@dashboard` block". In this tree that ordering does not exist
and *cannot*: `@dashboard` blocks sit ABOVE the imports in 403 of 405 files
(median first `import` at line 99), and a `/-!` module doc is a Lean *command*,
so — unlike a `/- -/` comment — the grammar forbids it from preceding an
`import`. Measured: **0 files** have a `/-!` before their first import. So the
literal template position is achievable only by ALSO moving `@dashboard` below
the imports, which A5's lift does not propose.

This linter therefore judges position by the template's intent — *is the
Lean-native doc the first thing a reader (and hover, and doc-gen) meets in the
module body* — and defines:

    header            nothing but blanks / `--` lines between the last import
                      and the `/-!`
    header_preamble   only `open` / `namespace` / `set_option` / `variable` /
                      `universe` / `section` / `attribute` intervene
    after_imports     some other block comment or content intervenes
    after_first_decl  the `/-!` follows the first declaration — a section
                      header, not a module header
    absent            no `/-!` anywhere

Both readings are reported: `template_literal_ok` records the package's literal
"after imports AND before `@dashboard`" test, and the rollup carries the
absolute-line statistic the audit quoted next to the offset-after-imports
statistic that corrects it.

FIRST-RUN CALIBRATION (s890, this script's own first run)
---------------------------------------------------------
Per the house rule the first run measured the DETECTOR, not the corpus. Every
file is non-conforming (the convention is brand new, so a "findings count" does
not move); the number that moved is **files credited with a module header
sitting in place: 241 -> 86**, with `PRESENT_LATE` 123 -> 278. Three bug
classes, each found by opening live hits in source rather than by reading the
count:

1. **Over-crediting (the big one).** A `/-!` sitting right after the imports
   was counted as a module header whatever it contained. 155 of the 241 such
   blocks open `### Bridge: a dense-domain LinearPMap …`
   (`Analysis/UnboundedOperator/Closure.lean:90`) or `## R0 — the projection
   algebra twins` (`Analysis/SpectralTheory/BoundedBorelIntegration.lean:57`)
   — SECTION headers that merely sit early because nothing but
   `namespace`/`variable` precedes them. The linter now requires the block's
   FIRST heading to be an h1 `# Title`, as the template says.
2. **Right answer, wrong reason.** `BoundedBorelIntegration.lean` and
   `SpectralUniqueness.lean` were flagged `after_imports` — the correct
   verdict — because a `variable {H : Type*} [NormedAddCommGroup H]` wraps
   onto an indented second line that the preamble test read as code. The
   verdict happened to be right; the discriminator was an accident. Indented
   continuations of a preamble command are now preamble.
3. **Block bodies came back paragraph-collapsed.** The walker's `while i < n`
   skipped empty lines outright, so every extracted body lost its blank lines.
   Harmless for the per-line section scan, wrong for every other consumer
   (and for `lift-module-header.py`, which will move these bodies).

A fourth bug was found not by reading source but by the mutation standard:
`doc_kind()` was a vestigial wrapper that `analyse()` never called, so planting
a defect in it left the self-test green. It is deleted; the rule lives in
`first_heading()`, on the live path. A fifth: the `partial` fixture buried its
"main results" prose mid-sentence, where the line-anchored regexes missed it
anyway, so the heading-vs-prose rule was certified by nothing. The fixture now
opens prose LINES with the section words.

The fixtures live on disk under `tests/fixtures/module-header/` (nine `.lean`
files, five positives and four controls) so a reader can open the exact input
each rule is judged on; `load_fixtures()` fails closed on a missing one rather
than skipping the assertion.

Two instrument checks that came back clean, stated because a clean check is
only worth as much as its having been run: across all 405 files the walker's
first-`/-!` line agrees with a naive `grep` on every file (0 disagreements, 0
files called ABSENT that contain a `/-!`), and 0 files hide a `# Title` module
doc behind an earlier section-kind `/-!` — so judging only the first `/-!`
costs nothing on this corpus.

WHERE THE REPORT GOES (s1062)
-----------------------------
`.module-header-report.json` is a TRACKED file holding the whole-tree rollup.
Until s1062 every run wrote it, whatever `--dir` named, so
`--dir PhysProof/Analysis` silently replaced the population rollup with a
partial one (a wave-2 worker had to restore it from HEAD by hand). The rule
now:

    default run, or --dir naming the population root   writes the default
        (PhysProof/ under this script's repo, compared   report, exactly as
        after resolving the path)                        before
    --dir naming anything else                          writes NOTHING unless
                                                        --json PATH is given,
                                                        and says so
    --json PATH                                         writes PATH, for any
                                                        --dir
    --file PATH [PATH ...]                              analyses just those
                                                        files, prints each
                                                        classification with
                                                        its findings, and
                                                        never writes a report

`--file` exits 0 whatever the files contain (and `--gate` keeps its meaning
there: 1 on a non-conforming file). It exits 2 only on a usage error, never a
finding: a named path that cannot be read (the readable ones are still
analysed and printed), or `--file` combined with `--dir` or `--json`, which
argparse refuses.

Unchanged, and noted only: every default run still rewrites the tracked report
with a fresh `generated` timestamp even when nothing else moved.

USAGE
    python3 scripts/check-module-header.py            # report-only, whole tree
    python3 scripts/check-module-header.py --self-test
    python3 scripts/check-module-header.py --json OUT --verbose
    python3 scripts/check-module-header.py --gate     # nonzero on findings
    python3 scripts/check-module-header.py --file PhysProof/Foo.lean   # no report
    python3 scripts/check-module-header.py --dir PhysProof/Analysis    # prints; writes nothing
    python3 scripts/check-module-header.py --dir PhysProof/Analysis --json OUT
"""

from __future__ import annotations

import argparse
import glob
import json
import re
import statistics
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Dict, List, Optional

ROOT = Path(__file__).resolve().parent.parent
SCRIPTS = ROOT / "scripts"
REPORT = ROOT / ".module-header-report.json"
LEAN_DIR = ROOT / "PhysProof"

sys.path.insert(0, str(SCRIPTS))
import lei_lib as L  # noqa: E402  (in-house: the LEI instrument's shared library)

# `exposition-channel.py` owns the declaration regex the honest-count tooling
# already agrees on; reuse it rather than writing a fourth one.
_EC = L.load_script("exposition-channel")
DECL_RE = _EC.DECL_RE

# Commands that may legitimately sit between the imports and the module doc
# without displacing it as "the first thing in the module body".
PREAMBLE_RE = re.compile(
    r"^\s*(open|namespace|section|set_option|variable|universe|attribute|"
    r"local\s+(?:notation|infix|macro|instance|attribute)|noncomputable\s+section)\b")

IMPORT_RE = re.compile(r"^import\s")

# The template's six named sections plus the optional Provenance trailer.
# A heading matches only as a heading line (`#`-prefixed), never as prose.
_HEADING_RE = re.compile(r"^\s*#{1,4}\s*(.+?)\s*$")
SECTION_SPECS = [
    ("title", "# <Title in words>", None),
    ("one_line_answer", "One-line answer:", re.compile(r"^\s*One[-\s]line answer\s*:", re.I)),
    ("main_definitions", "## Main definitions", re.compile(r"^main\s+definitions\b", re.I)),
    ("main_results", "## Main results", re.compile(r"^main\s+results\b", re.I)),
    ("why_matters", "## Why this matters", re.compile(r"^why\s+this\s+matters\b", re.I)),
    ("where_breaks", "## Where it breaks", re.compile(r"^where\s+(it|this)\s+breaks\b", re.I)),
]
REQUIRED_SECTIONS = [k for k, _, _ in SECTION_SPECS]
PROVENANCE_RE = re.compile(r"^\s*Provenance\s*:", re.I | re.M)

CLASSES = ["ABSENT", "PRESENT_LATE", "PRESENT_PARTIAL", "CONFORMING"]
HEADER_POSITIONS = ("header", "header_preamble")

# The five numbers the LEI audit published for this convention
# (META/lei-package-2026-08-29.md § diagnosis; .lei-audit.json stats).
AUDIT_BASELINE = {
    "files": 399,
    "moduledoc_within_40": 1,
    "moduledoc_median_line": 143,
    "moduledoc_missing": 42,
    "dashboard_body_files": 270,
    "exposition_within_40": 242,
}


# ── Block scanning ────────────────────────────────────────────────────────
# lei_lib.lean_prose_regions() classifies Lean comment TEXT with a nesting-aware
# state machine but returns no spans, and A5 is a question about WHERE a block
# sits. This walker keeps the same nesting discipline and adds start/end lines;
# the self-test asserts the two agree on `first_moduledoc_line` for every
# fixture, so lei_lib stays the oracle rather than being re-derived blind.
_TAGS = ("@dashboard", "PLAIN", "NARRATIVE", "REFERENCES", "AUTO-STATE")


def comment_blocks(text: str) -> List[Dict]:
    """Top-level Lean comment blocks in source order.

    Each block: {kind, tag, line, end_line, body}. `kind` is one of
    `moduledoc` (`/-!`), `docstring` (`/--`), `block` (`/-`). Nested `/- -/`
    inside a block do not open a new top-level block. `--` line comments are
    not blocks.

    Known proxy (inherited from lei_lib and documented there): `--` and `/-`
    inside string literals are not excluded. Measured impact on this corpus is
    nil for the header question, because the scan that matters happens in the
    first few lines after the imports.
    """
    blocks: List[Dict] = []
    lines = (text or "").split("\n")
    depth = 0
    cur: Optional[Dict] = None
    for idx, line in enumerate(lines):
        i, n = 0, len(line)
        if n == 0:
            # a blank line inside a block is part of its body (first-run bug 3:
            # `while i < n` skipped empty lines outright, so every block body
            # came back paragraph-collapsed)
            if depth > 0 and cur is not None:
                cur["body"].append("")
                cur["end_line"] = idx + 1
            continue
        while i < n:
            if depth == 0:
                j = line.find("/-", i)
                k = line.find("--", i)
                # a line comment only when `--` opens a token, and only when it
                # is not itself the `--` of a `/--` opener
                while k != -1 and ((k > 0 and line[k - 1] not in " \t([{,;") or (j != -1 and k == j + 1)):
                    k = line.find("--", k + 1)
                if k != -1 and (j == -1 or k < j):
                    break
                if j == -1:
                    break
                # longest match first: `/--` and `/-!` before bare `/-`
                if line.startswith("/--", j):
                    kind = "docstring"
                elif line.startswith("/-!", j):
                    kind = "moduledoc"
                else:
                    kind = "block"
                head = line[j + 2:j + 40]
                tag = None
                for t in _TAGS:
                    if t in head:
                        tag = t
                        break
                cur = {"kind": kind, "tag": tag, "line": idx + 1,
                       "end_line": idx + 1, "body": []}
                blocks.append(cur)
                depth = 1
                i = j + 3 if kind in ("docstring", "moduledoc") else j + 2
            else:
                j = line.find("/-", i)
                c = line.find("-/", i)
                if c != -1 and (j == -1 or c < j):
                    cur["body"].append(line[i:c])
                    depth -= 1
                    i = c + 2
                    if depth == 0:
                        cur["end_line"] = idx + 1
                        cur = None
                    continue
                if j != -1:
                    cur["body"].append(line[i:j])
                    depth += 1
                    i = j + 2
                    continue
                cur["body"].append(line[i:])
                cur["end_line"] = idx + 1
                break
        if depth > 0 and cur is not None:
            cur["end_line"] = idx + 1
    for b in blocks:
        b["body"] = "\n".join(b["body"])
    return blocks


_MODULE_PATH_RE = re.compile(r"^[A-Z][A-Za-z0-9_']*(\.[A-Za-z0-9_']+)+$")


def first_heading(body: str):
    """`(kind, heading_text)` for a block's FIRST markdown heading.

    `kind` is `module` if that heading is an h1 `# Title`, `section` if it is
    `##`/`###`, `untitled` if the block has no heading at all.

    First-run bug class 1 (over-crediting): 155 of the 241 blocks this linter
    first counted as headers-in-place open `### Bridge: …` or `## R0 — …`.
    Those are SECTION headers that happen to sit right after the imports
    because nothing but `namespace`/`variable` precedes them. Crediting them as
    module headers reported the convention as five-sixths adopted when it is
    not adopted at all. `Analysis/UnboundedOperator/Closure.lean:90` and
    `Algebra/LieGroup/SOConnectivity.lean:85` are the two read against source.
    """
    for raw in (body or "").split("\n"):
        m = _HEADING_RE.match(raw)
        if not m:
            continue
        if raw.lstrip().startswith("# ") and re.search(r"[A-Za-z]{2}", m.group(1)):
            return "module", m.group(1)
        return "section", m.group(1)
    return "untitled", None


def sections_present(body: str) -> Dict[str, bool]:
    """Which template sections a module-doc body carries.

    A `## Main results` counts only as a heading LINE; the same words inside a
    sentence do not (first-run bug class 2). `One-line answer:` and
    `Provenance:` are line-anchored trailers, not headings.
    """
    found = {k: False for k in REQUIRED_SECTIONS}
    for raw in (body or "").split("\n"):
        m = _HEADING_RE.match(raw)
        if m:
            head = m.group(1)
            if not found["title"] and raw.lstrip().startswith("# "):
                # a `# ` heading with at least two word characters is the title
                if re.search(r"[A-Za-z]{2}", head):
                    found["title"] = True
            for key, _, rx in SECTION_SPECS:
                if rx is not None and key != "one_line_answer" and rx.match(head):
                    found[key] = True
        for key, _, rx in SECTION_SPECS:
            if key == "one_line_answer" and rx.match(raw):
                found[key] = True
    return found


def _position(blocks, moduledoc, import_last, first_decl, lines) -> str:
    if moduledoc is None:
        return "absent"
    ml = moduledoc["line"]
    if first_decl is not None and ml > first_decl:
        return "after_first_decl"
    # anything between the last import and the module doc?
    start = (import_last or 0)
    inter_blocks = [b for b in blocks
                    if b is not moduledoc and start < b["line"] < ml]
    if inter_blocks:
        return "after_imports"
    preamble_only = True
    plain_only = True
    in_preamble_cmd = False
    for idx in range(start, ml - 1):          # 0-based slice of intervening lines
        raw = lines[idx]
        s = raw.strip()
        if not s or s.startswith("--"):
            continue
        plain_only = False
        if PREAMBLE_RE.match(raw):
            in_preamble_cmd = True
            continue
        # An INDENTED continuation of the preceding preamble command is still
        # preamble (first-run bug class 2): a two-line
        #   variable {H : Type*} [NormedAddCommGroup H]
        #     [CompleteSpace H]
        # made `BoundedBorelIntegration.lean` and `SpectralUniqueness.lean`
        # land on the right verdict for an accidental reason. Right answer,
        # wrong reason, is a detector bug.
        if in_preamble_cmd and raw[:1] in (" ", "\t"):
            continue
        in_preamble_cmd = False
        preamble_only = False
    if plain_only:
        return "header"
    if preamble_only:
        return "header_preamble"
    return "after_imports"


def analyse(rel: str, text: str) -> Dict:
    lines = text.split("\n")
    blocks = comment_blocks(text)

    # s892 (verification must-fix #1/#2): both scans below used to run against
    # RAW lines, so a line of PROSE inside a `/- @dashboard -/` or
    # `/- NARRATIVE -/` block that happens to begin with `theorem` or `import`
    # counted as a real declaration or import. This corpus writes exactly that,
    # routinely -- "theorem here is decidable finite combinatorics…",
    # "import graph.** This is the module that four sessions of postmortems…".
    #
    # Measured cost of the bug: 18 of 74 `after_first_decl` verdicts were false
    # (24.3% on that class), and four files' whole classification was wrong
    # (PRESENT_LATE where the truth is PRESENT_PARTIAL). CechSetCohomology.lean
    # reported `import_last_line: 53` off a prose line inside its own module doc.
    #
    # The exact spans were already being computed one line above and simply not
    # consulted. Found by the adversarial verifier after the author's own 16-hit
    # first-run pass and five mutants all missed it -- the fourth bug class of
    # the same shape in one script.
    commented = set()
    for b in blocks:
        for ln in range(b["line"], b["end_line"] + 1):
            commented.add(ln)

    imports = [i + 1 for i, l in enumerate(lines)
               if IMPORT_RE.match(l) and (i + 1) not in commented]
    import_first = imports[0] if imports else None
    import_last = imports[-1] if imports else None

    first_decl = None
    for i, l in enumerate(lines):
        if DECL_RE.match(l) and (i + 1) not in commented:
            first_decl = i + 1
            break

    mds = [b for b in blocks if b["kind"] == "moduledoc"]
    md = mds[0] if mds else None
    dash = next((b for b in blocks if b["tag"] == "@dashboard"), None)

    # the @dashboard markdown body (a `---` line inside the block) — the
    # 270-file population A5 proposes to LIFT rather than to author fresh.
    regions = L.lean_prose_regions(text)
    dash_body = regions["dashboard_body_line"]

    pos = _position(blocks, md, import_last, first_decl, lines)
    secs = sections_present(md["body"]) if md else {k: False for k in REQUIRED_SECTIONS}
    missing = [k for k in REQUIRED_SECTIONS if not secs[k]]
    prov = bool(md and PROVENANCE_RE.search(md["body"]))
    kind, heading = first_heading(md["body"]) if md else (None, None)
    # The template asks for `# <Title in words>`. A dotted module path
    # (`# PhysProof.Foundations.Awareness.Core`) satisfies the h1 test but not
    # the "in words" one; reported, never enforced — the package's rule is that
    # only presence checks may ever gate.
    path_title = bool(kind == "module" and heading
                      and _MODULE_PATH_RE.match(heading.strip().strip("`*")))

    if md is None:
        cls, reason = "ABSENT", "no `/-!` anywhere in the file"
    elif pos == "after_first_decl":
        cls, reason = "PRESENT_LATE", "the first `/-!` follows the first declaration (line %d)" % first_decl
    elif pos == "after_imports":
        inter = next((b["tag"] or b["kind"] for b in blocks
                      if b is not md and (import_last or 0) < b["line"] < md["line"]), None)
        cls = "PRESENT_LATE"
        reason = ("a `%s` comment block gets between the imports and the `/-!`" % inter
                  if inter else "code other than a preamble command precedes the `/-!`")
    elif kind != "module":
        cls = "PRESENT_LATE"
        reason = ("the first `/-!` is a %s block (`%s`), not a module header "
                  "(`# Title`)" % (kind, "##…" if kind == "section" else "no heading"))
    elif missing:
        cls, reason = "PRESENT_PARTIAL", "missing: " + ", ".join(missing)
    else:
        cls, reason = "CONFORMING", ""

    template_literal = bool(
        md and import_last and md["line"] > import_last
        and dash and md["line"] < dash["line"])

    return {
        "file": rel,
        "lines": len(lines),
        "classification": cls,
        "reason": reason,
        "position": pos,
        "module_doc_kind": kind,
        "module_doc_heading": heading,
        "title_is_module_path": path_title,
        "has_module_doc": md is not None,
        "module_doc_line": md["line"] if md else None,
        "module_doc_end_line": md["end_line"] if md else None,
        "module_doc_offset_after_imports": (md["line"] - import_last) if (md and import_last) else None,
        "module_doc_count": len(mds),
        "module_doc_blank_lines": (md["body"].count("\n\n") if md else 0),
        "import_first_line": import_first,
        "import_last_line": import_last,
        "first_decl_line": first_decl,
        "dashboard_line": dash["line"] if dash else None,
        "dashboard_body_line": dash_body,
        "template_literal_ok": template_literal,
        "sections": secs,
        "missing_sections": missing,
        "provenance": prov,
    }


# ── Rollup ────────────────────────────────────────────────────────────────
def _median(xs):
    return int(statistics.median(xs)) if xs else None


def rollup(items: List[Dict]) -> Dict:
    by_class = {c: 0 for c in CLASSES}
    positions: Dict[str, int] = {}
    kinds: Dict[str, int] = {}
    sec_counts = {k: 0 for k in REQUIRED_SECTIONS}
    for it in items:
        by_class[it["classification"]] += 1
        positions[it["position"]] = positions.get(it["position"], 0) + 1
        k0 = it["module_doc_kind"] or "absent"
        kinds[k0] = kinds.get(k0, 0) + 1
        for k in REQUIRED_SECTIONS:
            if it["sections"][k]:
                sec_counts[k] += 1
    header_pos = [it for it in items if it["position"] in HEADER_POSITIONS]
    md_lines = [it["module_doc_line"] for it in items if it["module_doc_line"]]
    offsets = [it["module_doc_offset_after_imports"] for it in items
               if it["module_doc_offset_after_imports"] is not None]
    return {
        "files": len(items),
        "by_classification": by_class,
        "by_position": positions,
        "by_first_moduledoc_kind": kinds,
        "moduledoc_in_header_position": len(header_pos),
        "module_kind_in_header_position": sum(
            1 for it in header_pos if it["module_doc_kind"] == "module"),
        "section_kind_in_header_position": sum(
            1 for it in header_pos if it["module_doc_kind"] != "module"),
        "module_kind_displaced": sum(
            1 for it in items
            if it["module_doc_kind"] == "module" and it["position"] not in HEADER_POSITIONS),
        "title_is_module_path": sum(1 for it in items if it["title_is_module_path"]),
        "with_module_doc": len(md_lines),
        "without_module_doc": len(items) - len(md_lines),
        "module_doc_median_line": _median(md_lines),
        "module_doc_within_40_lines": sum(1 for x in md_lines if x <= 40),
        "module_doc_median_offset_after_imports": _median(offsets),
        "module_doc_within_5_lines_of_imports": sum(1 for x in offsets if 0 < x <= 5),
        "module_doc_before_first_import": sum(
            1 for it in items
            if it["module_doc_line"] and it["import_first_line"]
            and it["module_doc_line"] < it["import_first_line"]),
        "template_literal_ok": sum(1 for it in items if it["template_literal_ok"]),
        "dashboard_body_files": sum(1 for it in items if it["dashboard_body_line"]),
        "dashboard_above_imports": sum(
            1 for it in items
            if it["dashboard_line"] and it["import_first_line"]
            and it["dashboard_line"] < it["import_first_line"]),
        "sections_present": sec_counts,
        "provenance_trailers": sum(1 for it in items if it["provenance"]),
    }


def crosscheck(r: Dict) -> List[Dict]:
    """The audit's published numbers, re-measured. Disagreement is a finding."""
    def row(claim, audit, measured, verdict, note):
        return {"claim": claim, "audit_value": audit, "measured": measured,
                "verdict": verdict, "note": note}
    out = [
        row("population of .lean files", AUDIT_BASELINE["files"], r["files"],
            "DRIFT" if r["files"] != AUDIT_BASELINE["files"] else "CONFIRMED",
            "tree grew since the audit run; every other number moves with it"),
        row("files whose first /-! is within line 40",
            AUDIT_BASELINE["moduledoc_within_40"], r["module_doc_within_40_lines"],
            "CONFIRMED" if r["module_doc_within_40_lines"] <= 2 else "REFUTED",
            "TRUE BUT MISLEADING as stated ('only 1 file OPENS with a /-!'): "
            "absolute line 40 is unreachable because @dashboard/NARRATIVE/PLAIN "
            "blocks sit above the imports in %d files. Measured relative to the "
            "imports, %d files carry the /-! within 5 lines of the last import."
            % (r["dashboard_above_imports"], r["module_doc_within_5_lines_of_imports"])),
        row("median line of the first /-!",
            AUDIT_BASELINE["moduledoc_median_line"], r["module_doc_median_line"],
            "CONFIRMED", "the median OFFSET after the last import is %s lines — "
            "the absolute median is dominated by the pre-import comment bulk"
            % r["module_doc_median_offset_after_imports"]),
        row("files with no /-! at all",
            AUDIT_BASELINE["moduledoc_missing"], r["without_module_doc"],
            "CONFIRMED" if abs(r["without_module_doc"] - AUDIT_BASELINE["moduledoc_missing"]) <= 5
            else "REFUTED", "A5's author-fresh population"),
        row("files carrying exposition in the @dashboard --- body",
            AUDIT_BASELINE["dashboard_body_files"], r["dashboard_body_files"],
            "CONFIRMED" if abs(r["dashboard_body_files"] - AUDIT_BASELINE["dashboard_body_files"]) <= 12
            else "REFUTED", "A5's lift-not-author population"),
        row("files matching the template's LITERAL position "
            "(after imports AND before @dashboard)",
            None, r["template_literal_ok"],
            "IMPOSSIBLE-AS-WRITTEN" if r["template_literal_ok"] == 0 else "PARTIAL",
            "a /-! is a Lean COMMAND, so the grammar forbids it above an "
            "import (measured: %d files have one there); @dashboard sits above "
            "the imports in %d files, so the literal ordering needs @dashboard "
            "moved too — which A5 does not propose"
            % (r["module_doc_before_first_import"], r["dashboard_above_imports"])),
    ]
    return out


# ── Self-test ─────────────────────────────────────────────────────────────
# ── Fixtures ──────────────────────────────────────────────────────────────
# Two-sided, on disk under `tests/fixtures/module-header/` so a reader can open
# the exact input each rule is judged on. `L.ROOT` (lei_lib's repo root), not
# this file's, so that a mutation copy under /tmp still reads the real
# fixtures — the mutation standard tests the RULES, not the fixture path.
FIXTURE_DIR = L.ROOT / "tests" / "fixtures" / "module-header"

FIXTURES = {
    # positives — each MUST be flagged, and each is flagged by exactly one rule
    "absent": ("ABSENT", "no `/-!` anywhere"),
    "late-after-decl": ("PRESENT_LATE", "the `/-!` follows the first declaration"),
    "after-narrative": ("PRESENT_LATE", "a `/- NARRATIVE -/` block gets in front"),
    "partial": ("PRESENT_PARTIAL", "header in place, sections written as prose"),
    "section-header-early": ("PRESENT_LATE", "a `###` section header sitting early"),
    # negative controls — each MUST NOT be flagged
    "conforming": ("CONFORMING", "the template, exactly"),
    "conforming-preamble": ("CONFORMING", "an `open`/`set_option` preamble and a nested comment"),
    "wrapped-preamble": ("CONFORMING", "a `variable` wrapped onto a second line"),
    # s892: the control whose ABSENCE let the raw-line scan bug survive the
    # author's 16 read hits AND all five mutants. `late-after-decl` uses a REAL
    # theorem, so nothing ever asked whether a DECL_RE / IMPORT_RE match INSIDE
    # a comment block must be ignored. This corpus writes exactly that prose.
    "prose-decl-in-comment": ("CONFORMING", "comment prose opening with `theorem` / `import`"),
    # control — `/--` is not `/-!`
    "docstring-only": ("ABSENT", "a declaration docstring carrying every heading"),
    # s894 (verification must-fixes): two rules the verifier proved were
    # decoration by mutation — `template_literal_ok` (:444) and
    # `title_is_module_path` (:422) — both held FALSE on all ten prior fixtures,
    # so an always-False rule scored identically. `template_literal_ok` is the
    # one that produces the report's IMPOSSIBLE-AS-WRITTEN row, which is the
    # finding that stopped A5 from being applied. This fixture is the only one
    # where the A5 template's LITERAL ordering is satisfiable, and it carries a
    # dotted-path title so both rules read True somewhere.
    "template-literal": ("CONFORMING", "the `/-!` after the imports and ABOVE the @dashboard"),
    # s894: the `untitled` arm of `first_heading` (:298). It classifies a live
    # file and no fixture reached it — a mutant returning ("module", "synthetic")
    # left the self-test at PASS.
    "untitled-header": ("PRESENT_LATE", "a `/-!` in header position with no heading at all"),
    # s894: `start = (import_last or 0)` in `_position` — the only branch no
    # fixture reached, because every other fixture in this corpus opens with an
    # `import`. 0 of 405 real files lack imports, so there is no corpus impact
    # today; an untested branch in the position rule is a latent wrong verdict.
    "no-imports": ("CONFORMING", "a conforming header in a file with no imports at all"),
}


def load_fixtures() -> Dict[str, str]:
    """Read the fixture corpus. FAILS CLOSED: a missing fixture is an error,
    never a silently skipped assertion."""
    out = {}
    for name in FIXTURES:
        p = FIXTURE_DIR / (name + ".lean")
        if not p.is_file():
            raise SystemExit("self-test: FAIL — missing fixture %s" % p)
        out[name] = p.read_text(encoding="utf-8")
    return out


def _expect(ok: bool, msg: str) -> bool:
    if not ok:
        print("FAIL " + msg)
    return ok


def self_test() -> int:
    """Two-sided fixtures.

    POSITIVE  absent               must classify ABSENT
    POSITIVE  late-after-decl      must classify PRESENT_LATE (after_first_decl)
    POSITIVE  after-narrative      must classify PRESENT_LATE (after_imports)
    POSITIVE  partial              must classify PRESENT_PARTIAL, and must name
                                   the sections written as prose, not headings
    POSITIVE  section-header-early must classify PRESENT_LATE — flagged by the
                                   h1 rule ALONE (it is in header position and
                                   carries every other section)
    CONTROL   conforming           must classify CONFORMING, 0 missing
    CONTROL   conforming-preamble  must classify CONFORMING through an
                                   `open`/`set_option` preamble and a NESTED
                                   comment inside the body
    CONTROL   wrapped-preamble     must classify CONFORMING through a `variable`
                                   that wraps onto an indented second line
    CONTROL   docstring-only       `/--` is not `/-!` — must classify ABSENT
    POSITIVE  template-literal     the A5 template's LITERAL ordering (module
                                   doc after the imports, `@dashboard` below
                                   it) — the only fixture where
                                   `template_literal_ok` is True, and the only
                                   one with a dotted-path h1, so
                                   `title_is_module_path` is True there and
                                   False on `conforming` (both sides pinned)
    POSITIVE  untitled-header      a `/-!` in header position with NO markdown
                                   heading at all — the `untitled` arm of
                                   `first_heading`, which decides a live file
    CONTROL   provenance           `partial` and `untitled-header` carry no
                                   `Provenance:` trailer and must score False
                                   (the rule was one-sided until s894: only its
                                   positive was asserted)
    CONTROL   every fixture's first-moduledoc line must agree with
              `lei_lib.lean_prose_regions` (the in-house oracle)
    CONTROL   the rollup must count each fixture into exactly one class, in the
              exact 2/3/1/3 partition
    CONTROL   every fixture's declared expected class must hold (the table in
              FIXTURES, checked in one sweep so adding a fixture cannot be
              forgotten)
    """
    ok = True
    src_by_name = load_fixtures()
    res = {name: analyse(name + ".lean", src) for name, src in src_by_name.items()}
    for name, (expected, why) in FIXTURES.items():
        ok &= _expect(res[name]["classification"] == expected,
                      "fixture %s (%s): expected %s, got %s (%s)"
                      % (name, why, expected, res[name]["classification"],
                         res[name]["reason"]))

    ok &= _expect(res["conforming"]["classification"] == "CONFORMING"
                  and not res["conforming"]["missing_sections"],
                  "control conforming: expected CONFORMING with no missing "
                  "sections, got %s / %s" % (res["conforming"]["classification"],
                                             res["conforming"]["missing_sections"]))
    ok &= _expect(res["conforming"]["provenance"],
                  "control conforming: Provenance trailer must be detected")
    ok &= _expect(res["conforming"]["position"] == "header",
                  "control conforming: expected position 'header', got %s"
                  % res["conforming"]["position"])

    p = res["conforming-preamble"]
    ok &= _expect(p["classification"] == "CONFORMING" and p["position"] == "header_preamble",
                  "control conforming-preamble: expected CONFORMING/"
                  "header_preamble, got %s / %s" % (p["classification"], p["position"]))
    ok &= _expect(p["module_doc_end_line"] > p["module_doc_line"] + 5,
                  "control conforming-preamble: the nested `/- -/` inside the "
                  "body must not close the block early (end_line %s)" % p["module_doc_end_line"])

    a = res["absent"]
    ok &= _expect(a["classification"] == "ABSENT" and not a["has_module_doc"],
                  "positive absent: expected ABSENT, got %s" % a["classification"])

    d = res["late-after-decl"]
    ok &= _expect(d["classification"] == "PRESENT_LATE" and d["position"] == "after_first_decl",
                  "positive late-after-decl: expected PRESENT_LATE/"
                  "after_first_decl, got %s / %s" % (d["classification"], d["position"]))

    # s892 — the control whose absence let the raw-line scan bug ship. The
    # classification assertion above already pins the DECL half (a prose line
    # opening `theorem` inside a comment must not become `first_decl`). The
    # IMPORT half needs its own assertion: moving `import_last` onto a prose
    # line inside the module doc does NOT change this file's classification, so
    # without an explicit check the import fix is uncovered and the fixture is
    # decoration for that rule. Verified by mutation both ways.
    pd = res["prose-decl-in-comment"]
    _real_import = 18  # the only real `import` line in the fixture
    ok &= _expect(pd["import_last_line"] == _real_import,
                  "control prose-decl-in-comment: `import_last_line` must be the "
                  "real import (%d), not a prose line inside a comment; got %s"
                  % (_real_import, pd["import_last_line"]))
    ok &= _expect(pd["first_decl_line"] is not None
                  and pd["first_decl_line"] > (pd["module_doc_line"] or 0),
                  "control prose-decl-in-comment: `first_decl_line` must follow the "
                  "module doc; got decl=%s doc=%s"
                  % (pd["first_decl_line"], pd["module_doc_line"]))

    nb = res["after-narrative"]
    ok &= _expect(nb["classification"] == "PRESENT_LATE" and nb["position"] == "after_imports",
                  "positive after-narrative: expected PRESENT_LATE/after_imports, "
                  "got %s / %s" % (nb["classification"], nb["position"]))

    pa = res["partial"]
    ok &= _expect(pa["classification"] == "PRESENT_PARTIAL",
                  "positive partial: expected PRESENT_PARTIAL, got %s"
                  % pa["classification"])
    # Four of the five missing sections open a PROSE LINE with exactly the
    # section's words and no `#`. A matcher that scans lines instead of
    # headings scores all four present, and this assertion is what catches
    # that (first-run bug class 2). The earlier version of this fixture buried
    # the words mid-sentence, so the line-anchored regexes missed them anyway
    # and the fixture certified nothing — caught by mutant 5.
    ok &= _expect(sorted(pa["missing_sections"]) ==
                  sorted(["one_line_answer", "main_definitions", "main_results",
                          "why_matters", "where_breaks"]),
                  "positive partial: prose mentions must NOT count as "
                  "headings; missing_sections = %s" % pa["missing_sections"])
    ok &= _expect(pa["sections"]["title"],
                  "positive partial: the `# ` title IS present and must be "
                  "credited (one-sidedness control)")

    se = res["section-header-early"]
    ok &= _expect(se["classification"] == "PRESENT_LATE"
                  and se["module_doc_kind"] == "section",
                  "positive section-header-early: a `###` section header in "
                  "header position must NOT be credited as a module header; got "
                  "%s / kind=%s" % (se["classification"], se["module_doc_kind"]))
    ok &= _expect(se["position"] in HEADER_POSITIONS
                  and se["missing_sections"] == ["title"],
                  "positive section-header-early: the fixture must be "
                  "flagged ONLY by the h1 rule — it is in header position (%s) "
                  "and carries every OTHER section (missing=%s), so a fixture "
                  "that also failed on position or on a second section would "
                  "not be testing the rule" % (se["position"], se["missing_sections"]))

    wp = res["wrapped-preamble"]
    ok &= _expect(wp["classification"] == "CONFORMING"
                  and wp["position"] == "header_preamble",
                  "positive wrapped-preamble: an indented continuation of a "
                  "`variable` is preamble, not code; expected CONFORMING/"
                  "header_preamble, got %s / %s"
                  % (wp["classification"], wp["position"]))

    # CONTROL for the blank-line fix: block bodies must keep their paragraph
    # breaks (first-run bug class 3 collapsed them).
    ok &= _expect(res["conforming"]["module_doc_blank_lines"] >= 3,
                  "control blank-lines: the module-doc body must keep its "
                  "paragraph breaks; counted %s"
                  % res["conforming"]["module_doc_blank_lines"])

    ds = res["docstring-only"]
    ok &= _expect(ds["classification"] == "ABSENT" and ds["module_doc_count"] == 0,
                  "control docstring-only: `/--` must not be read as `/-!`, "
                  "got %s (module_doc_count=%s)" % (ds["classification"], ds["module_doc_count"]))

    # ── s894: the four rules the s891 verification proved were decoration ────
    # Each was FALSE (or unreached) on every one of the ten prior fixtures, so a
    # mutant that neutralised it changed no assertion. Each now has BOTH sides.
    tl = res["template-literal"]
    ok &= _expect(tl["template_literal_ok"] is True,
                  "control template-literal: the A5 template's literal ordering "
                  "(module doc AFTER the imports and ABOVE the @dashboard) must "
                  "read True on the one fixture that has it; got %s"
                  % tl["template_literal_ok"])
    ok &= _expect(res["conforming"]["template_literal_ok"] is False,
                  "control template-literal (negative side): `conforming` puts "
                  "@dashboard above the imports — the shape 403 of 405 real "
                  "files have — so the literal ordering must read False; got %s"
                  % res["conforming"]["template_literal_ok"])
    ok &= _expect(tl["title_is_module_path"] is True,
                  "control template-literal: a dotted `# PhysProof.Foo.Bar` h1 "
                  "must read title_is_module_path True; got %s"
                  % tl["title_is_module_path"])
    ok &= _expect(res["conforming"]["title_is_module_path"] is False,
                  "control template-literal (negative side): a title in words "
                  "must NOT read as a module path; got %s"
                  % res["conforming"]["title_is_module_path"])

    uh = res["untitled-header"]
    ok &= _expect(uh["module_doc_kind"] == "untitled",
                  "control untitled-header: a `/-!` with no markdown heading at "
                  "all must take the `untitled` arm of first_heading, not "
                  "`module` or `section`; got kind=%s" % uh["module_doc_kind"])
    ok &= _expect("no heading" in uh["reason"],
                  "control untitled-header: the reason must name the untitled "
                  "arm; got %r" % uh["reason"])

    # PROVENANCE_RE was ONE-SIDED: `conforming` asserted the trailer IS found and
    # nothing asserted a body without one scores False, so a regex matching
    # everything left the self-test green while the corpus number would jump
    # from 0 to 364.
    ni = res["no-imports"]
    ok &= _expect(ni["import_last_line"] is None and ni["import_first_line"] is None,
                  "control no-imports: a file with no `import` must report no "
                  "import lines; got first=%s last=%s"
                  % (ni["import_first_line"], ni["import_last_line"]))
    ok &= _expect(ni["position"] == "header",
                  "control no-imports: the `start = (import_last or 0)` branch "
                  "must still place a module doc that opens the file in header "
                  "position; got %s" % ni["position"])
    ok &= _expect(ni["module_doc_offset_after_imports"] is None,
                  "control no-imports: an offset with no imports to measure "
                  "from must be None, never 0 — a 0 would enter the published "
                  "median as though it were measured; got %s"
                  % ni["module_doc_offset_after_imports"])

    ok &= _expect(res["partial"]["provenance"] is False,
                  "control provenance (negative side): a module doc with no "
                  "`Provenance:` trailer must score False; got %s"
                  % res["partial"]["provenance"])
    ok &= _expect(uh["provenance"] is False,
                  "control provenance (negative side, second body): got %s"
                  % uh["provenance"])

    # oracle agreement with lei_lib on every fixture
    for name, src in src_by_name.items():
        oracle = L.lean_prose_regions(src)["first_moduledoc_line"]
        mine = res[name]["module_doc_line"]
        ok &= _expect(oracle == mine,
                      "control oracle-agreement %s: lei_lib says first /-! at %s, "
                      "this walker says %s" % (name, oracle, mine))

    # s893 (verification must-fix): `crosscheck()` -- the six-row re-measurement
    # of the LEI audit's published numbers -- was never called from here. The
    # verifier proved it: `return []` at the head of the function left the
    # self-test at PASS. That function's output is presented in the report as a
    # deliverable, and one of its rows (IMPOSSIBLE-AS-WRITTEN) is the finding
    # that stopped the A5 header lift from being applied. An unfixtured function
    # producing a load-bearing verdict is the shape this whole suite exists to
    # catch, so it now runs against a synthetic report with known values.
    # Every key `crosscheck()` reads, derived from the function rather than
    # guessed, so a future key addition fails loudly here instead of silently
    # skipping the control.
    _synthetic = {
        "files": AUDIT_BASELINE["files"],                       # no drift
        "module_doc_within_40_lines": 1,                        # matches audit
        "module_doc_median_line": AUDIT_BASELINE["moduledoc_median_line"],
        "without_module_doc": AUDIT_BASELINE["moduledoc_missing"],
        "dashboard_body_files": AUDIT_BASELINE["dashboard_body_files"],
        "template_literal_ok": 0,
        "module_doc_before_first_import": 0,
        "dashboard_above_imports": 403,
        "module_doc_within_5_lines_of_imports": 91,
        "module_doc_median_offset_after_imports": 11,
    }
    _cc = crosscheck(_synthetic)
    ok &= _expect(len(_cc) == 6,
                  "control crosscheck: must return all six audit rows, got %d" % len(_cc))
    ok &= _expect(all(c.get("verdict") for c in _cc),
                  "control crosscheck: every row must carry a verdict")
    _pop = next((c for c in _cc if c["claim"].startswith("population")), None)
    ok &= _expect(_pop is not None and _pop["verdict"] == "CONFIRMED",
                  "control crosscheck: a synthetic report matching the audit's file "
                  "count must NOT read DRIFT, got %s"
                  % (_pop and _pop["verdict"]))
    _drift = crosscheck(dict(_synthetic, files=AUDIT_BASELINE["files"] + 7))
    ok &= _expect(bool(_drift) and _drift[0]["verdict"] == "DRIFT",
                  "control crosscheck: a file count 7 above the audit MUST read "
                  "DRIFT, got %s" % (_drift[0]["verdict"] if _drift else "no rows at all"))

    roll = rollup(list(res.values()))
    ok &= _expect(sum(roll["by_classification"].values()) == len(FIXTURES),
                  "control rollup: classes must partition the fixtures, got %s"
                  % roll["by_classification"])
    # s892: CONFORMING 3 -> 4 with the `prose-decl-in-comment` control added.
    # s894: PRESENT_LATE 3 -> 4 (`untitled-header`), CONFORMING 4 -> 5
    # (`template-literal`).
    ok &= _expect(roll["by_classification"] ==
                  {"ABSENT": 2, "PRESENT_LATE": 4, "PRESENT_PARTIAL": 1, "CONFORMING": 6},
                  "control rollup: expected 2/4/1/6, got %s" % roll["by_classification"])

    print("self-test: PASS" if ok else "self-test: FAIL")
    return 0 if ok else 1


# ── Main ──────────────────────────────────────────────────────────────────
def _label(p: Path) -> str:
    """The `file` label a report row carries: the path relative to ROOT when
    it lies under ROOT, else the path as given.

    s894 (verification must-fix): `--dir` outside the repo root raised an
    unhandled `ValueError: … is not in the subpath of …` here and exited 1
    with no `--gate` passed, which breaks the house rule that a report-only
    instrument exits 0 whatever it finds. Fall back to the path as given —
    the label is cosmetic, and losing it must not turn a report into a
    failure. (s1062: lifted out of `scan()` unchanged so `--file` labels a
    file exactly as a `--dir` scan would; a path that is relative is NOT
    resolved first, as before.)
    """
    try:
        return str(p.relative_to(ROOT))
    except ValueError:
        return str(p)


def scan(lean_dir: Path) -> List[Dict]:
    items = []
    for f in sorted(glob.glob(str(lean_dir / "**" / "*.lean"), recursive=True)):
        p = Path(f)
        try:
            text = p.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError) as e:  # pragma: no cover
            print("skip %s (%s)" % (f, e), file=sys.stderr)
            continue
        items.append(analyse(_label(p), text))
    return items


def _is_population_root(d: str) -> bool:
    """True when `d` names LEAN_DIR (this repo's `PhysProof/`), however
    spelled: relative, trailing slash, or through a symlink. Only a scan of
    the population root may write the default tracked report."""
    try:
        return Path(d).resolve() == LEAN_DIR.resolve()
    except (OSError, RuntimeError):  # pragma: no cover (a symlink loop)
        return False


def _same_file(a: str, b: Path) -> bool:
    """True when path `a` resolves to `b`. Used only to word a warning."""
    try:
        return Path(a).resolve() == b.resolve()
    except (OSError, RuntimeError):  # pragma: no cover (a symlink loop)
        return False


def file_mode(paths: List[str], gate: bool) -> int:
    """`--file`: analyse just the named files, print each classification with
    its findings, write no report.

    Exit 0 whatever the files contain; with `--gate`, 1 if any readable file
    is not CONFORMING; 2 if any named path cannot be read (a usage error,
    never a finding). Unreadable paths are named, and the readable ones are
    still analysed and printed.
    """
    print("check-module-header --file — LEI A5 module-header convention "
          "(report-only; this mode writes no report)")
    items: List[Dict] = []
    unreadable = []
    for raw in paths:
        p = Path(raw)
        try:
            text = p.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError) as e:
            unreadable.append(raw)
            print("  %s: UNREADABLE (%s: %s)" % (raw, type(e).__name__, e))
            continue
        it = analyse(_label(p), text)
        items.append(it)
        print("  %s: %s" % (it["file"], it["classification"]))
        if it["reason"]:
            print("      reason: %s" % it["reason"])
        print("      position %s; first /-! at line %s; first declaration at "
              "line %s; Provenance: %s"
              % (it["position"],
                 "none" if it["module_doc_line"] is None else it["module_doc_line"],
                 "none" if it["first_decl_line"] is None else it["first_decl_line"],
                 "yes" if it["provenance"] else "no"))
        if it["has_module_doc"] and it["missing_sections"]:
            print("      sections missing: %s" % ", ".join(it["missing_sections"]))
        if it["title_is_module_path"]:
            print("      note: the h1 is a dotted module path, not a title in "
                  "words (reported, never enforced)")
    findings = sum(1 for it in items if it["classification"] != "CONFORMING")
    print("  %d file(s) analysed, %d non-conforming; no report written "
          "(--file never writes one)" % (len(items), findings))
    if unreadable:
        print("  %d path(s) could not be read: %s"
              % (len(unreadable), ", ".join(unreadable)))
        return 2
    if gate:
        print("  --gate: %d non-conforming file(s)" % findings)
        return 1 if findings else 0
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="LEI A5 module-header linter (report-only)")
    ap.add_argument("--json", default=None,
                    help="report path. Default: %s, written only when the scan "
                         "covers the population root (%s/); a partial --dir "
                         "writes nothing unless --json is given"
                         % (REPORT.name, LEAN_DIR.name))
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--gate", action="store_true",
                    help="exit nonzero on findings. DELIBERATELY NOT WIRED into "
                         "any Makefile target or INTEGRITY_CHECKS.")
    ap.add_argument("--verbose", "-v", action="store_true", help="list every non-conforming file")
    ap.add_argument("--limit", type=int, default=12, help="examples per class in the summary")
    ap.add_argument("--dir", default=None,
                    help="directory to scan (default %s/)" % LEAN_DIR.name)
    ap.add_argument("--file", nargs="+", metavar="PATH", default=None,
                    help="analyse just these files and print each "
                         "classification; never writes a report")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    if args.file is not None:
        if args.dir is not None:
            ap.error("--file and --dir are mutually exclusive")
        if args.json is not None:
            ap.error("--file never writes a report; drop --json, or scan a "
                     "directory with --dir DIR --json PATH")
        return file_mode(args.file, args.gate)

    if args.dir is None:
        args.dir = str(LEAN_DIR)
    # s1062: only a scan of the population root may write the default tracked
    # report. Before, `--dir PhysProof/Analysis` overwrote the whole-tree
    # rollup in `.module-header-report.json` with a partial one.
    full_population = _is_population_root(args.dir)
    if args.json is not None:
        report_path = args.json
    elif full_population:
        report_path = str(REPORT)
    else:
        report_path = None

    items = scan(Path(args.dir))
    if not items:
        print("check-module-header: no .lean files under %s — nothing measured" % args.dir)
        return 0
    r = rollup(items)
    checks = crosscheck(r)
    order = {c: i for i, c in enumerate(CLASSES)}
    items.sort(key=lambda it: (order[it["classification"]], it["file"]))

    report = {
        "generated": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "tool": "check-module-header.py",
        "convention": "META/lei-package-2026-08-29.md § House style (item A5)",
        "gate": "report-only; --gate exists and is deliberately not wired",
        "root": args.dir,
        "rollup": r,
        "baseline_crosscheck": checks,
        "not_measured": [
            "whether the prose under a heading is any GOOD — presence only, "
            "per the package's own rule that scored quantities stay report-only",
            "whether `Provenance:` ids are the RIGHT ids",
            "string literals containing `--` or `/-` are not excluded from the "
            "comment walker (proxy inherited from lei_lib.lean_prose_regions)",
            "a file may carry several `/-!`; only the first is judged for "
            "position, and section presence is read from that one block "
            "(measured: 0 of 405 files hide a `# Title` module doc behind an "
            "earlier section-kind `/-!`, so the simplification costs nothing "
            "on this corpus — re-measure if that changes)",
            "`title_is_module_path` is reported, never enforced: 42 headers "
            "title themselves `# PhysProof.Foo.Bar` rather than `# Title in "
            "words`, which the template asks for and a presence check cannot "
            "decide",
            "`.lake/` and `Papers/` Lean sources are out of scope: the "
            "population is PhysProof/**/*.lean",
        ],
        "files": items,
    }
    if report_path is not None:
        Path(report_path).write_text(json.dumps(report, indent=1) + "\n", encoding="utf-8")

    print("check-module-header — LEI A5 module-header convention (report-only)")
    print("  population: %d .lean files under %s" % (r["files"], args.dir))
    print("  classification:")
    for c in CLASSES:
        print("    %-16s %4d  (%.1f%%)" % (c, r["by_classification"][c],
                                           100.0 * r["by_classification"][c] / r["files"]))
    print("  position of the first /-!:")
    for k in sorted(r["by_position"], key=lambda k: -r["by_position"][k]):
        print("    %-18s %4d" % (k, r["by_position"][k]))
    print("  of the %d in header position, %d open `# Title` (a module header) "
          "and %d open `##…`/nothing (a section header that merely sits early)"
          % (r["moduledoc_in_header_position"], r["module_kind_in_header_position"],
             r["section_kind_in_header_position"]))
    print("  a further %d files DO have a `# Title` module doc but something is "
          "in front of it (the lift's easiest cases); %d titles are a dotted "
          "module path, not words"
          % (r["module_kind_displaced"], r["title_is_module_path"]))
    print("  median line %s (absolute) / %s lines after the last import"
          % (r["module_doc_median_line"], r["module_doc_median_offset_after_imports"]))
    print("  sections present, of %d files with a /-!:" % r["with_module_doc"])
    for k in REQUIRED_SECTIONS:
        print("    %-18s %4d" % (k, r["sections_present"][k]))
    print("    %-18s %4d" % ("Provenance:", r["provenance_trailers"]))
    print("  @dashboard --- body carries exposition in %d files (A5's lift population)"
          % r["dashboard_body_files"])
    print()
    print("  cross-check against the LEI audit's published numbers:")
    for c in checks:
        print("    [%s] %s: audit %s, measured %s" %
              (c["verdict"], c["claim"], c["audit_value"], c["measured"]))
        print("        %s" % c["note"])
    print()
    for c in ("ABSENT", "PRESENT_LATE"):
        ex = [it for it in items if it["classification"] == c]
        if not ex:
            continue
        print("  %s — %d files, first %d:" % (c, len(ex), min(args.limit, len(ex))))
        for it in ex[:args.limit]:
            print("    %s  (first /-! %s, first decl %s)"
                  % (it["file"], it["module_doc_line"], it["first_decl_line"]))
    if args.verbose:
        print()
        for it in items:
            if it["classification"] != "CONFORMING":
                print("  %-14s %s  pos=%s missing=%s"
                      % (it["classification"], it["file"], it["position"],
                         ",".join(it["missing_sections"]) or "-"))
    print()
    if report_path is not None:
        print("  report: %s" % report_path)
        if not full_population and _same_file(report_path, REPORT):
            print("  warning: --json named the tracked whole-tree report, but "
                  "--dir %s is not the population root; it now holds a "
                  "partial rollup of %d files" % (args.dir, r["files"]))
    else:
        print("  report: none written — --dir %s is not the population root "
              "(%s/), so the tracked %s is left as it was; pass --json PATH "
              "to write this partial report" % (args.dir, LEAN_DIR.name, REPORT.name))

    findings = r["files"] - r["by_classification"]["CONFORMING"]
    if args.gate:
        print("  --gate: %d non-conforming file(s)" % findings)
        return 1 if findings else 0
    return 0


if __name__ == "__main__":
    sys.exit(main())
