#!/usr/bin/env python3
"""lift-module-header.py — lift `@dashboard` prose into a Lean-native `/-!` module doc.

LEI package item A5 (`META/lei-package-2026-08-29.md`).

WHAT IT DOES
------------
Most modules in this library carry their exposition inside the
`/- @dashboard ... -/` metadata comment, after a `---` separator line:

    /- @dashboard
    id: gaussian
    label: Gaussian Measures
    ...
    ---
    # Gaussian Measures on Hilbert Spaces

    This file defines ...
    -/

    import Mathlib...

That prose is invisible to `hover` and to `doc-gen`, both of which show only
`/-!` module docs and `/--` declaration docstrings.  This script MOVES the
prose body out of the `@dashboard` block into a Lean-native `/-!` block placed
immediately after the `import` list.  The `@dashboard` YAML — every key, byte
for byte, including the `---` separator — is left exactly where it was.

    /- @dashboard
    id: gaussian
    ...
    ---
    -/

    import Mathlib...

    /-! # Gaussian Measures on Hilbert Spaces

    This file defines ...
    -/

WHERE THE `/-!` GOES, AND WHY NOT WHERE THE PACKAGE SAYS
--------------------------------------------------------
Package item A4/A5 says the header belongs "first comment after the imports,
before `@dashboard`".  In this corpus that placement does not exist: measured
over 405 `.lean` files, the `@dashboard` block precedes the first `import` in
403 of them (the two exceptions are `Foundations/QuantumDarwinism/
NonlocalRealism.lean` and `Foundations/TrianglePattern.lean`).  Lean 4 also
forbids a module doc before the import list — `/-!` is a command, and commands
may not precede `import`.  So there is exactly one legal placement, and this
script uses it: **immediately after the last `import` line**.  That satisfies
"first comment after the imports"; the "before `@dashboard`" half of the
sentence is simply not satisfiable and is reported as a package erratum.

SAFETY MODEL
------------
This is a COMMENT REORDER.  It never moves, edits, or reformats a declaration,
a statement, a proof, or an import.  Every planned edit is checked against
three invariants before a single byte is written, and a violation makes the
file SKIP rather than write:

  I1  round-trip  — deleting the inserted `/-!` block and putting the prose
                    back where it came from reproduces the input file byte for
                    byte.  Nothing else in the file can have changed.
  I2  declarations — the ordered list of declaration lines
                    (theorem/lemma/def/instance/structure/class/axiom/abbrev/
                    example, with modifiers and attributes) is byte-identical.
  I3  imports + YAML — the ordered list of `import` lines is byte-identical,
                    and the `@dashboard` YAML block as `dashboard-yaml-lint.sh`
                    extracts it (sed range `/^\\/- @dashboard/,/^---/`, minus
                    both fence lines) is byte-identical and still carries every
                    required field.

Idempotence is enforced structurally: a file that already has a `/-!` in its
header zone is skipped, so a second run is a no-op.  The self-test asserts this
by transforming the output again and comparing bytes.

Lean block comments NEST (docs/GOTCHAS.md item 13): a literal `/-` inside prose
opens a sub-comment.  This is not hypothetical — 40 files in the corpus carry
asymmetric uncertainties like `+0.7/-0.6` in their dashboard body.  Every scan
here is depth-aware, and a body whose `/-` / `-/` tokens do not balance is
SKIPPED with a named reason rather than moved.

DEFAULT IS DRY-RUN.  Writing requires an explicit `--apply`.

USAGE
-----
    python3 scripts/lift-module-header.py                    # dry-run, whole tree
    python3 scripts/lift-module-header.py --dir PhysProof/Analysis
    python3 scripts/lift-module-header.py --show-diff 8      # read the diffs
    python3 scripts/lift-module-header.py --batches          # per-directory plan
    python3 scripts/lift-module-header.py --self-test
    python3 scripts/lift-module-header.py --dir X --apply    # writes (never wired)

Report-only: exit 0 always, unless `--gate` is passed (never wired) in which
case a recorded invariant violation or a hard read error exits 1.
JSON report: `.module-header-lift.json` at repo root.
"""

from __future__ import annotations

import argparse
import difflib
import json
import os
import re
import shutil
import sys
import tempfile
from collections import Counter, OrderedDict

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_REPORT = os.path.join(REPO_ROOT, ".module-header-lift.json")
LEAN_ROOT = os.path.join(REPO_ROOT, "PhysProof")
FIXTURE_DIR = os.path.join(REPO_ROOT, "tests", "fixtures", "module-header-lift")

DASHBOARD_OPEN = "/- @dashboard"

# Declaration lines, per the A5 brief: theorem/lemma/def/instance/structure/
# class/axiom/abbrev/example at line start.  Widened to admit the modifier and
# attribute prefixes the corpus actually uses, which makes the invariant
# STRONGER (more lines are pinned), never weaker.
DECL_RE = re.compile(
    r"^(?:@\[[^\]]*\]\s*)?"
    r"(?:(?:private|protected|unsafe|partial|noncomputable|scoped|local)\s+)*"
    r"(?:theorem|lemma|def|instance|structure|class|axiom|abbrev|example)\b"
)

# The same keywords, but demanding Lean syntax after them.  Used ONLY by the
# code-in-body guard, where a false positive costs a wrongly-skipped file.
# First run, bug 2: DECL_RE alone reported 17 files with "code in the body";
# every one was PROSE whose wrap happened to put "theorem" or "axiom" at the
# start of a line — "theorem is axiom-free end to end; the measurable-integral
# variants inherit the" (DiagonalFunctionalCalculus.lean:95).  DECL_RE stays
# loose for the I2 invariant, where over-matching only pins MORE lines and a
# false positive is harmless because the comparison is before-vs-after.
# First run, bug 3: an earlier strict form made the NAME optional for every
# keyword, so `theorem (not an assumed field), and the product probability`
# (WilsonConfiguration.lean:28) matched on the bare `(`.  In Lean a theorem,
# lemma, def, abbrev, axiom, structure or class must be named; only `instance`
# and `example` may be anonymous.  Encoding that kills the last false positive.
DECL_STRICT_RE = re.compile(
    r"^(?:@\[[^\]]*\]\s*)?"
    r"(?:(?:private|protected|unsafe|partial|noncomputable|scoped|local)\s+)*"
    r"(?:"
    r"(?:theorem|lemma|def|abbrev|axiom|structure|class)\s+[A-Za-z_][^\s]*"
    r"\s*(?:[\{\(\[]|:=|:|where\b|$)"
    r"|(?:instance|example)\b\s*(?:[\{\(\[]|:=|:|where\b)"
    r")"
)
IMPORT_RE = re.compile(r"^import\s+[A-Za-z_]")

# `dashboard-yaml-lint.sh` REQUIRED_FIELDS, mirrored so I3 can assert the block
# still lints.  Kept as a literal on purpose: the linter is a bash script and
# shelling out per file would make the dry-run unusably slow.
YAML_REQUIRED_FIELDS = ("id", "label", "phase", "difficulty", "desc")

SKIP_REASONS = OrderedDict([
    ("no-dashboard-block", "no `/- @dashboard` opener line"),
    ("dashboard-opener-has-trailing-text", "`/- @dashboard` line carries extra text"),
    ("no-dashboard-terminator", "`@dashboard` comment never closes at depth 0"),
    ("no-imports", "file has no `import` line — nowhere legal to put a `/-!`"),
    ("no-separator-body", "no `---` separator inside the `@dashboard` block"),
    ("empty-body", "`---` present but the body is blank"),
    ("closer-not-own-line", "the `@dashboard` `-/` shares its line with content"),
    # s892 (verification must-fix): this read "body has UNBALANCED `/-` / `-/`",
    # but the rule at the `if n_open or n_close:` site fires on ANY nested
    # token, balanced or not — which the author's own comment three lines above
    # it states is deliberate (a `/- NARRATIVE -/` inside the body is not prose
    # and must not move). The glossary described a stricter rule than the code,
    # so a reader reconciling the 40 skips against the source would find the
    # code "wrong" when the prose was.
    ("nested-comment-hazard", "body contains a nested `/-` or `-/` at all, "
                              "balanced or not (GOTCHAS item 13)"),
    ("code-in-body", "body region contains an import or a declaration line"),
    ("already-has-module-doc", "a `/-!` already sits in the header zone"),
    ("moduledoc-inside-dashboard", "the `@dashboard` body itself opens a `/-!`"),
    ("insert-point-inside-dashboard", "insert point would land inside the `@dashboard` block"),
    ("insert-point-inside-comment", "insert point would land inside a block comment"),
    ("read-error", "file could not be read as UTF-8"),
    ("invariant-violation", "a planned edit failed I1/I2/I3 and was refused"),
    # s894 (verification must-fix): `run()` sets this code when `--limit` cuts
    # the plan short, and it was the one emitted code with no gloss — so the
    # human summary printed an empty explanation beside it and the JSON
    # `skip_reason_glossary` could not describe it at all. The self-test now
    # cross-checks EVERY emitted code against this table, so the class cannot
    # recur rather than just this instance being patched.
    ("over-limit", "beyond the `--limit` cut; not examined, not a refusal"),
])


# ── comment-nesting primitives (GOTCHAS item 13) ──────────────────────────

def _scan_tokens(s, start=0):
    """Yield (index, token) for `/-` and `-/` in s, left-to-right, non-overlapping."""
    i = start
    n = len(s)
    while i < n - 1:
        pair = s[i:i + 2]
        if pair == "/-" or pair == "-/":
            yield i, pair
            i += 2
        else:
            i += 1


def find_block_end(lines, open_line, open_col):
    """Depth-aware search for the `-/` that closes the comment opened at
    (open_line, open_col).  Returns (line_idx, col_after) or (None, None).

    `open_col` is the index of the `/` of the opening `/-`.
    """
    depth = 1
    for li in range(open_line, len(lines)):
        s = lines[li]
        start = open_col + 2 if li == open_line else 0
        for idx, tok in _scan_tokens(s, start):
            if tok == "/-":
                depth += 1
            else:
                depth -= 1
                if depth == 0:
                    return li, idx + 2
    return None, None


def line_start_depths(lines):
    """Comment depth at the START of each line, scanning the whole file.

    Needed because both anchors this script uses — the `/- @dashboard` opener
    and the last `import` — are matched at line start, and a line inside a
    later comment block can begin with either.  A NARRATIVE block that quotes
    `import PhysProof.Foo` at line start would otherwise put the insertion
    point INSIDE that comment.  Only depth-0 matches are anchors.

    `--` line comments are honoured at depth 0 (a `/-` after `--` on the same
    line is not an opener).  Inside a block comment `--` is inert, per Lean.
    A `/-` inside a string literal would leave the depth stuck open and make
    every later anchor invisible — the file then SKIPS, which is the safe way
    to be wrong.
    """
    depths = []
    depth = 0
    for line in lines:
        depths.append(depth)
        i = 0
        n = len(line)
        while i < n - 1:
            pair = line[i:i + 2]
            if depth == 0 and pair == "--" and line[i:i + 3] != "-/-":
                break  # line comment: rest of the line is inert
            if pair == "/-":
                depth += 1
                i += 2
                continue
            if pair == "-/":
                if depth > 0:
                    depth -= 1
                i += 2
                continue
            i += 1
    return depths


def body_balance(body_lines):
    """(n_open, n_close, min_depth, final_depth) over a candidate prose body."""
    depth = 0
    lo = 0
    n_open = n_close = 0
    for s in body_lines:
        for _idx, tok in _scan_tokens(s):
            if tok == "/-":
                depth += 1
                n_open += 1
            else:
                depth -= 1
                n_close += 1
            lo = min(lo, depth)
    return n_open, n_close, lo, depth


# ── the `dashboard-yaml-lint.sh` extraction, emulated ─────────────────────

def yaml_block_as_linter_sees_it(text):
    """Reproduce `sed -n '/^\\/- @dashboard/,/^---/p' | tail -n +2 | head -n -1`.

    Byte-for-byte fidelity to the linter matters: I3 compares this string
    before and after the lift, so if the lift perturbed the YAML in any way the
    linter would notice, this comparison notices first.
    """
    lines = text.split("\n")
    try:
        a = next(i for i, l in enumerate(lines) if l.startswith(DASHBOARD_OPEN))
    except StopIteration:
        return None
    b = next((i for i in range(a + 1, len(lines)) if lines[i].startswith("---")), None)
    if b is None:
        # sed's range runs to EOF when the closer never matches — exactly the
        # failure mode that would follow from deleting the `---` line, which is
        # why this script keeps it.
        return "\n".join(lines[a + 1:len(lines) - 1])
    return "\n".join(lines[a + 1:b])


def yaml_missing_fields(yaml_text):
    if yaml_text is None:
        return list(YAML_REQUIRED_FIELDS)
    return [f for f in YAML_REQUIRED_FIELDS
            if not re.search(r"^%s\s*:" % re.escape(f), yaml_text, re.M)]


# ── plan one file ─────────────────────────────────────────────────────────

def decl_lines(lines, strict=True):
    """Ordered declaration lines.

    `strict=True` (what I2 compares) requires Lean syntax after the keyword.
    `strict=False` is the brief's literal keyword-at-line-start rule, kept as a
    non-blocking advisory: it also matches wrapped PROSE such as
    `structure and the quantum nature of the theory.` (HaagKastler.lean:41),
    which the lift legitimately relocates.  I1's round-trip already pins every
    byte in the file, so nothing is lost by not blocking on the loose form.
    """
    rx = DECL_STRICT_RE if strict else DECL_RE
    return [l for l in lines if rx.match(l)]


def import_lines(lines):
    return [l for l in lines if IMPORT_RE.match(l)]


# Lines that may stand between the imports and a module doc without the `/-!`
# ceasing to be the module header.  `namespace` / `section` are deliberately
# ABSENT: once a namespace is open, a `/-!` is a SECTION marker by this
# corpus's convention (`/-! ### Basic definitions -/`), not a module doc.
# First run, bug 1: scanning all the way to the first declaration counted those
# section markers and reported 291 files "already documented" against 90 real
# ones — the detector was measuring the wrong thing. (s892: this comment said
# 46; the real figure is 90, which the report's own counts state. Corrected
# after the adversarial verification flagged the drift between the prose and
# the number beside it.)
_HEADER_ZONE_OK = re.compile(
    r"^(set_option|open|universe|variable|attribute|deriving|local\s+(?:notation|macro|instance))\b")


def header_zone_has_moduledoc(lines, last_import):
    """True when a `/-!` already occupies the module-header slot.

    The slot is what follows the last `import`, allowing only blank lines,
    `--` line comments, complete non-`/-!` block comments (`/- PLAIN -/`,
    `/- REFERENCES -/`, …) and the pragma-ish lines above.  Anything else —
    notably `namespace`, `section`, or a declaration — ends the slot.
    """
    i = last_import + 1
    while i < len(lines):
        s = lines[i].strip()
        if s == "":
            i += 1
            continue
        if s.startswith("/-!"):
            return True, i + 1
        if s.startswith("/-"):
            end, _ = find_block_end(lines, i, lines[i].index("/-"))
            if end is None:
                return False, None
            i = end + 1
            continue
        if s.startswith("--"):
            i += 1
            continue
        if _HEADER_ZONE_OK.match(s):
            i += 1
            continue
        return False, None
    return False, None


def _skip(path, code, extra=None):
    d = {"file": path, "action": "skip", "reason": code,
         "reason_text": SKIP_REASONS.get(code, code)}
    if extra:
        d.update(extra)
    return d


def plan_file(path, text, mode="move"):
    """Return a plan dict.  action ∈ {lift, skip}.  Never touches the disk."""
    lines = text.split("\n")
    depths = line_start_depths(lines)

    # 1. locate the @dashboard opener — only a depth-0 match is the real one
    d_open = next((i for i, l in enumerate(lines)
                   if l.startswith(DASHBOARD_OPEN) and depths[i] == 0), None)
    if d_open is None:
        return _skip(path, "no-dashboard-block")
    if lines[d_open].rstrip() != DASHBOARD_OPEN:
        return _skip(path, "dashboard-opener-has-trailing-text",
                     {"detail": lines[d_open].rstrip()[:80]})

    # 2. depth-aware terminator
    d_end, d_end_col = find_block_end(lines, d_open, lines[d_open].index(DASHBOARD_OPEN))
    if d_end is None:
        return _skip(path, "no-dashboard-terminator")
    if lines[d_end].strip() != "-/":
        return _skip(path, "closer-not-own-line", {"detail": lines[d_end].strip()[:80]})

    # 3. imports — again, only depth-0 matches count.  An `import ...` quoted
    #    at line start inside a later NARRATIVE/REFERENCES block would
    #    otherwise drag the insertion point inside that comment.
    imps = [i for i, l in enumerate(lines) if IMPORT_RE.match(l) and depths[i] == 0]
    if not imps:
        return _skip(path, "no-imports")
    last_import = imps[-1]
    depth_at_insert = depths[last_import + 1] if last_import + 1 < len(depths) else 0
    if depth_at_insert != 0:
        return _skip(path, "insert-point-inside-comment",
                     {"depth": depth_at_insert})

    # 4. already conforming?
    has_md, md_line = header_zone_has_moduledoc(lines, last_import)
    if has_md:
        return _skip(path, "already-has-module-doc", {"moduledoc_line": md_line})

    # 5. the `---` separator and the prose body
    sep = next((i for i in range(d_open + 1, d_end) if lines[i].strip() == "---"), None)
    if sep is None:
        return _skip(path, "no-separator-body")
    prose_raw = lines[sep + 1:d_end]
    if not any(x.strip() for x in prose_raw):
        return _skip(path, "empty-body")

    # 6. nesting hazard (GOTCHAS item 13).  STRICT: any `/-` or `-/` token in
    #    the body disqualifies the file.  Balance is NOT enough — measured over
    #    this corpus the common shape is a *balanced* nested block:
    #
    #        ---
    #        /- @experiment ... -/          <- structured data other tools find
    #        /- PLAIN ... <svg/> ... -/     <- the PLG card + its SVG
    #        # Title ...                    <- the actual exposition
    #        -/
    #
    #    Those two sub-blocks balance perfectly, so a balance-only check waves
    #    them through and the lift would drag `@experiment` and `PLAIN` into
    #    the module doc along with the prose.  They are not prose and must not
    #    move.  The unbalanced case (`3.4 +0.7/-0.6`) is caught upstream by the
    #    depth-aware terminator scan.  Both are refusals; the reason names which.
    # s894 (verification must-fix): a dead `also = []` lived here, assigned and
    # never read — left over from an earlier revision.
    n_open, n_close, min_depth, final_depth = body_balance(prose_raw)
    if n_open or n_close:
        nested_kinds = sorted({m.group(1) for m in
                               re.finditer(r"/-\s*([A-Za-z@][\w@-]*)",
                                           "\n".join(prose_raw))})
        return _skip(path, "nested-comment-hazard",
                     {"open_tokens": n_open, "close_tokens": n_close,
                      "min_depth": min_depth, "final_depth": final_depth,
                      "balanced": final_depth == 0 and min_depth >= 0,
                      "nested_kinds": nested_kinds[:8]})

    # 7. a body that already opens a `/-!` would nest a module doc inside a
    #    module doc after the lift; refuse.  (Unreachable while step 6 is
    #    strict; kept so the guard survives a future relaxation.)
    if any(x.lstrip().startswith("/-!") for x in prose_raw):
        return _skip(path, "moduledoc-inside-dashboard")

    # 8. code smuggled into the body region means the parse is off; refuse.
    bad = [x for x in prose_raw if DECL_STRICT_RE.match(x) or IMPORT_RE.match(x)]
    if bad:
        return _skip(path, "code-in-body", {"detail": bad[0][:80], "n_code_lines": len(bad)})

    # 9. the insert point must not land inside the @dashboard block
    insert_at = last_import + 1
    if d_open <= insert_at <= d_end:
        return _skip(path, "insert-point-inside-dashboard")

    # ── build the `/-!` block ────────────────────────────────────────────
    body = list(prose_raw)
    while body and not body[0].strip():
        body.pop(0)
    while body and not body[-1].strip():
        body.pop()

    first = body[0]
    if first.lstrip().startswith("#"):
        block = ["/-! " + first.lstrip()] + body[1:] + ["-/"]
        heading_inlined = True
    else:
        block = ["/-!"] + body + ["-/"]
        heading_inlined = False

    # ── splice ───────────────────────────────────────────────────────────
    # Uniform inverse (used by I1): delete `[''] + block` at ins_pos, then
    # re-insert prose_raw at sep+1, and you must be back at `lines`.
    if mode == "mirror":
        ins_pos = insert_at
        new_lines = lines[:insert_at] + [""] + block + lines[insert_at:]
    elif d_end < last_import:
        # normal corpus layout: @dashboard, then imports
        ins_pos = (sep + 1) + (insert_at - d_end)
        new_lines = (lines[:sep + 1] + lines[d_end:insert_at]
                     + [""] + block + lines[insert_at:])
    else:
        # rare layout: imports, then @dashboard
        ins_pos = insert_at
        new_lines = (lines[:insert_at] + [""] + block
                     + lines[insert_at:sep + 1] + lines[d_end:])

    new_text = "\n".join(new_lines)

    # ── invariants ───────────────────────────────────────────────────────
    violations = []

    # I1 round-trip — proves nothing outside the moved prose changed.
    tmp = new_lines[:ins_pos] + new_lines[ins_pos + 1 + len(block):]
    if mode == "mirror":
        restored = tmp
    else:
        restored = tmp[:sep + 1] + prose_raw + tmp[sep + 1:]
    if restored != lines:
        violations.append({
            "invariant": "I1-round-trip",
            "detail": _first_line_diff(lines, restored),
        })

    # I2 declaration invariance
    d_before, d_after = decl_lines(lines), decl_lines(new_lines)
    if d_before != d_after:
        violations.append({
            "invariant": "I2-declaration-invariance",
            "detail": "%d decls before, %d after; first divergence: %s"
                      % (len(d_before), len(d_after), _first_line_diff(d_before, d_after)),
        })
    # Advisory only — see decl_lines.__doc__.
    loose_moved = (decl_lines(lines, strict=False)
                   != decl_lines(new_lines, strict=False))

    # I3 imports + @dashboard YAML
    if import_lines(lines) != import_lines(new_lines):
        violations.append({"invariant": "I3-import-invariance", "detail": "import list changed"})
    y_before = yaml_block_as_linter_sees_it(text)
    y_after = yaml_block_as_linter_sees_it(new_text)
    if y_before != y_after:
        violations.append({"invariant": "I3-yaml-invariance",
                           "detail": "linter-visible YAML block changed"})
    missing = yaml_missing_fields(y_after)
    if missing:
        violations.append({"invariant": "I3-yaml-required-fields",
                           "detail": "missing after lift: %s" % ",".join(missing)})

    if violations:
        return _skip(path, "invariant-violation", {"violations": violations})

    return {
        "file": path,
        "action": "lift",
        "mode": mode,
        "new_text": new_text,
        "dashboard_line": d_open + 1,
        "separator_line": sep + 1,
        "dashboard_end_line": d_end + 1,
        "last_import_line": last_import + 1,
        "body_lines": len(body),
        "body_chars": sum(len(x) for x in body),
        "heading_inlined": heading_inlined,
        "heading": body[0].lstrip()[:100] if heading_inlined else None,
        "insert_after_line": last_import + 1,
        "prose_looks_like_decl": loose_moved,
    }


def _first_line_diff(a, b):
    for i in range(max(len(a), len(b))):
        x = a[i] if i < len(a) else "<missing>"
        y = b[i] if i < len(b) else "<missing>"
        if x != y:
            return "line %d: %r != %r" % (i + 1, x[:60], y[:60])
    return "identical"


# ── corpus walk ───────────────────────────────────────────────────────────

def lean_files(root):
    out = []
    for d, _dirs, fs in os.walk(root):
        for f in fs:
            if f.endswith(".lean"):
                out.append(os.path.join(d, f))
    out.sort()
    return out


def relpath(p):
    try:
        return os.path.relpath(p, REPO_ROOT)
    except ValueError:
        return p


def run(root, mode="move", apply_changes=False, limit=None):
    plans = []
    errors = []
    for p in lean_files(root):
        try:
            with open(p, encoding="utf-8") as fh:
                text = fh.read()
        except (OSError, UnicodeDecodeError) as e:
            errors.append({"file": relpath(p), "error": str(e)})
            plans.append(_skip(relpath(p), "read-error", {"detail": str(e)[:120]}))
            continue
        plan = plan_file(relpath(p), text, mode=mode)
        plan["_abs"] = p
        plans.append(plan)

    lifts = [p for p in plans if p["action"] == "lift"]
    if limit is not None:
        for p in lifts[limit:]:
            p["action"] = "skip"
            p["reason"] = "over-limit"
            p["reason_text"] = "beyond --limit"
        lifts = lifts[:limit]

    written = []
    if apply_changes:
        for p in lifts:
            with open(p["_abs"], "w", encoding="utf-8") as fh:
                fh.write(p["new_text"])
            written.append(p["file"])

    return plans, lifts, errors, written


def batch_plan(lifts):
    """Group planned lifts by their Lean directory — one build per batch."""
    by_dir = Counter()
    for p in lifts:
        by_dir[os.path.dirname(p["file"])] += 1
    return [{"dir": d, "files": n} for d, n in sorted(by_dir.items())]


def render_diff(plan, context=3):
    with open(plan["_abs"], encoding="utf-8") as fh:
        before = fh.read()
    return "".join(difflib.unified_diff(
        before.splitlines(keepends=True),
        plan["new_text"].splitlines(keepends=True),
        fromfile="a/" + plan["file"], tofile="b/" + plan["file"], n=context))


# ── self-test ─────────────────────────────────────────────────────────────

FIXTURES = {
    # (a) POSITIVE — lifts cleanly.  Also the declaration-invariance fixture:
    #     it carries eight declaration forms so a lifter that drops any line is
    #     caught by I2 as well as by I1.
    "a_clean_lift.lean": '''/- @dashboard
id: clean_lift
label: Clean Lift Fixture
phase: 1
difficulty: easy
desc: A dashboard body that must move into a module doc
ref: none
---
# Clean Lift

This paragraph is the exposition that must end up inside a Lean-native
module doc after the imports.

## Main results

* `fixture_thm` -- the positive control
-/

import Mathlib.Logic.Basic

set_option linter.unusedVariables false

namespace Fixture

structure Widget where
  size : Nat

class Gadget (a : Type) where
  tag : a -> Nat

abbrev Small := Nat

axiom widget_axiom : True

def widgetSize (w : Widget) : Nat := w.size

instance : Inhabited Widget := ⟨⟨0⟩⟩

theorem fixture_thm : 1 + 1 = 2 := rfl

lemma fixture_lemma : 2 + 2 = 4 := rfl

example : True := trivial

end Fixture
''',

    # (b) NEGATIVE — already conforming, must be skipped not double-lifted.
    "b_already_moduledoc.lean": '''/- @dashboard
id: already_moduledoc
label: Already Has A Module Doc
phase: 1
difficulty: easy
desc: A conforming Lean-native module doc already follows the imports
---
# Already Documented

This body exists but the file already has a Lean-native module doc.
-/

import Mathlib.Logic.Basic

/-! # Already Documented

The conforming header is already here.
-/

namespace Fixture

theorem b_thm : True := trivial

end Fixture
''',

    # (c) NEGATIVE — GOTCHAS item 13, UNBALANCED form.  `+0.7/-0.6` opens a
    #     sub-comment the body never closes, so the depth-aware scan never
    #     reaches depth 0 and the block has no honest terminator.  Refusing on
    #     `no-dashboard-terminator` is the correct verdict: the script must not
    #     guess where the comment was meant to end.
    "c_nested_hazard.lean": '''/- @dashboard
id: nested_hazard
label: Nested Comment Hazard
phase: 1
difficulty: easy
desc: Asymmetric uncertainty in the body opens a sub-comment
---
# Nested Hazard

The measured value is 3.4 +0.7/-0.6 in natural units, and that slash-dash
opens a nested Lean comment which this body never closes.
-/

import Mathlib.Logic.Basic

namespace Fixture

theorem c_thm : True := trivial

end Fixture
''',

    # (h) NEGATIVE — GOTCHAS item 13, BALANCED form.  This is the shape 40 real
    #     files have: `/- @experiment -/` and `/- PLAIN -/` sub-blocks nested
    #     inside the dashboard body.  They balance, so a balance-only check
    #     would wave them through and the lift would drag structured data into
    #     the module doc.  Must be refused as nested-comment-hazard.
    "h_nested_block.lean": '''/- @dashboard
id: nested_block
label: Balanced Nested Block
phase: 1
difficulty: easy
desc: Body carries balanced @experiment and PLAIN sub-blocks
---
/- @experiment
- name: fixture_measurement
  value: 1.5
  unit: "eV"
-/

/- PLAIN
An analogy for the reader.
confidence: 70
breaks: The analogy drops the nesting.
-/

# Balanced Nest

The two sub-blocks above balance perfectly, but they are structured data and
must not be relocated with the prose.
-/

import Mathlib.Logic.Basic

namespace Fixture

theorem h_thm : True := trivial

end Fixture
''',

    # (d) NEGATIVE — metadata only, no `---`, so there is nothing to lift.
    "d_no_exposition.lean": '''/- @dashboard
id: no_exposition
label: No Exposition
phase: 1
difficulty: easy
desc: Metadata only, no --- separator and no body
-/

import Mathlib.Logic.Basic

namespace Fixture

def d_def : Nat := 0

end Fixture
''',

    # (e) NEGATIVE CONTROL — an ordinary Lean file with no `@dashboard` block
    #     at all.  The script must refuse it outright.
    "e_negative_control.lean": '''import Mathlib.Logic.Basic

namespace Fixture

theorem e_thm : True := trivial

def e_def : Nat := 1

end Fixture
''',

    # (f) NEGATIVE — the `@dashboard` `-/` shares its line with prose, so the
    #     body boundary is ambiguous.
    # s892 (verification must-fix): `empty-body` and `code-in-body` had NO
    # fixture, and the verifier proved it — replacing either guard with
    # `if False:` left the self-test at PASS 87/87 exit 0. `code-in-body`
    # additionally fires 0 times on today's corpus, so nothing else would have
    # caught a regression either. Both now have a positive control.
    "j_empty_body.lean": '''/- @dashboard
id: empty_body
label: Separator With No Body
phase: 1
difficulty: easy
desc: The --- is present and nothing follows it
---

-/

import Mathlib.Logic.Basic

theorem j_thm : True := trivial
''',

    "k_code_in_body.lean": '''/- @dashboard
id: code_in_body
label: Code Smuggled Into The Body
phase: 1
difficulty: easy
desc: A real declaration sits below the separator
---
# Body With Code

theorem smuggled : True := trivial
-/

import Mathlib.Logic.Basic

theorem k_thm : True := trivial
''',

    # s894 (verification must-fix): the `desc:` line used to read
    # "The -/ is not alone on its line", which itself carries a `-/`, so
    # `find_block_end` terminated the @dashboard block ON THAT YAML LINE and
    # the prose line below — the one this fixture exists to test — was never
    # reached. The rule still fired, so the check was load-bearing, but for a
    # different reason than its own comment claimed. The verifier found this
    # only by instrumenting `find_block_end` by hand; the block-end assertion
    # in `self_test` now pins it so it cannot drift back silently.
    "f_closer_inline.lean": '''/- @dashboard
id: closer_inline
label: Closer Shares Its Line
phase: 1
difficulty: easy
desc: the terminator below is not alone on its line
---
# Inline Closer

This body ends on the same line as the terminator. -/

import Mathlib.Logic.Basic

namespace Fixture

theorem f_thm : True := trivial

end Fixture
''',

    # (g) POSITIVE, second shape — no `#` heading (so the `/-!` opener stands
    #     alone rather than absorbing the heading), a `--` token that is inert
    #     inside a block comment, and a SAFE asymmetric uncertainty written
    #     `+0.7 -0.6` with no slash.  Proves the hazard check discriminates
    #     rather than rejecting every dash.
    # (i) POSITIVE WITH A TRAP — a later comment block quotes `import ...` at
    #     line start.  A naive "last line matching ^import" anchor would put
    #     the module doc INSIDE that comment.  Real corpus case:
    #     CategoryTheory/CechSetCohomology.lean:51, where prose wraps to
    #     "import graph.** This is the module that ...".
    "i_quoted_import.lean": '''/- @dashboard
id: quoted_import
label: Quoted Import Trap
phase: 1
difficulty: easy
desc: A later comment quotes an import at line start
---
# Quoted Import Trap

This body must land after the REAL last import, not after the quoted one.
-/

import Mathlib.Logic.Basic

/- NARRATIVE
To depend on this module a caller writes
import PhysProof.Fixture.QuotedImport
at the top of its own file.
-/

namespace Fixture

theorem i_thm : True := trivial

end Fixture
''',

    "g_no_heading.lean": '''/- @dashboard
id: no_heading
label: Body Without A Heading
phase: 1
difficulty: easy
desc: Body has no markdown heading and must still lift
---
This body opens with a paragraph, not a heading -- the module doc opener
therefore stands on its own line.

The measured value is 3.4 +0.7 -0.6 in natural units, which is safe.
-/

import Mathlib.Logic.Basic

namespace Fixture

def g_def : Nat := 2

theorem g_thm : True := trivial

end Fixture
''',
}


def write_fixtures(dest):
    os.makedirs(dest, exist_ok=True)
    for name, content in FIXTURES.items():
        with open(os.path.join(dest, name), "w", encoding="utf-8") as fh:
            fh.write(content)


EXPECT = {
    "a_clean_lift.lean": ("lift", None),
    "b_already_moduledoc.lean": ("skip", "already-has-module-doc"),
    "c_nested_hazard.lean": ("skip", "no-dashboard-terminator"),
    "d_no_exposition.lean": ("skip", "no-separator-body"),
    "e_negative_control.lean": ("skip", "no-dashboard-block"),
    "f_closer_inline.lean": ("skip", "closer-not-own-line"),
    "g_no_heading.lean": ("lift", None),
    "h_nested_block.lean": ("skip", "nested-comment-hazard"),
    "i_quoted_import.lean": ("lift", None),
    "j_empty_body.lean": ("skip", "empty-body"),
    "k_code_in_body.lean": ("skip", "code-in-body"),
}


class Checks:
    def __init__(self):
        self.rows = []

    def add(self, ok, fixture, name, detail=""):
        self.rows.append({"ok": bool(ok), "fixture": fixture, "check": name,
                          "detail": detail})
        return ok

    @property
    def failed(self):
        return [r for r in self.rows if not r["ok"]]


def self_test(keep_dir=None, verbose=True):
    ck = Checks()
    work = keep_dir or tempfile.mkdtemp(prefix="mhl-selftest-")
    try:
        write_fixtures(work)

        # ── two-sided: every fixture lands on its declared verdict ────────
        plans = {}
        for name in sorted(FIXTURES):
            p = os.path.join(work, name)
            text = open(p, encoding="utf-8").read()
            plan = plan_file(name, text)
            plans[name] = (plan, text)
            want_action, want_reason = EXPECT[name]
            ck.add(plan["action"] == want_action, name,
                   "verdict is %s" % want_action,
                   "got action=%s reason=%s" % (plan["action"], plan.get("reason")))
            if want_reason is not None:
                ck.add(plan.get("reason") == want_reason, name,
                       "skip reason is %s" % want_reason,
                       "got %s" % plan.get("reason"))
            # No fixture may ever trip an invariant.
            ck.add(not plan.get("violations"), name, "no invariant violation",
                   json.dumps(plan.get("violations", []))[:300])

        # ── the positives, in depth ──────────────────────────────────────
        for name in ("a_clean_lift.lean", "g_no_heading.lean", "i_quoted_import.lean"):
            plan, text = plans[name]
            if plan["action"] != "lift":
                continue
            before = text.split("\n")
            after = plan["new_text"].split("\n")

            ck.add(decl_lines(before) == decl_lines(after), name,
                   "I2 declaration-invariance",
                   _first_line_diff(decl_lines(before), decl_lines(after)))
            ck.add(import_lines(before) == import_lines(after), name,
                   "I3 import-invariance",
                   _first_line_diff(import_lines(before), import_lines(after)))
            ck.add(yaml_block_as_linter_sees_it(text)
                   == yaml_block_as_linter_sees_it(plan["new_text"]), name,
                   "I3 @dashboard YAML byte-identical")
            ck.add(not yaml_missing_fields(yaml_block_as_linter_sees_it(plan["new_text"])),
                   name, "I3 YAML required fields survive",
                   ",".join(yaml_missing_fields(
                       yaml_block_as_linter_sees_it(plan["new_text"]))))

            # The `/-!` really lands after the REAL last import — depth 0, so a
            # quoted `import ...` inside a later comment cannot be the anchor.
            adepths = line_start_depths(after)
            li = max(i for i, l in enumerate(after)
                     if IMPORT_RE.match(l) and adepths[i] == 0)
            j = li + 1
            while j < len(after) and not after[j].strip():
                j += 1
            ck.add(j < len(after) and after[j].startswith("/-!"), name,
                   "/-! is the first thing after the imports",
                   repr(after[j][:60]) if j < len(after) else "<eof>")
            ck.add(adepths[li] == 0 and li < j, name,
                   "anchor import is at comment depth 0")

            # the prose really left the dashboard block
            d_open = next(i for i, l in enumerate(after) if l.startswith(DASHBOARD_OPEN))
            d_end, _ = find_block_end(after, d_open, 0)
            sep = next(i for i in range(d_open + 1, d_end) if after[i].strip() == "---")
            ck.add(all(not x.strip() for x in after[sep + 1:d_end]), name,
                   "dashboard body is now empty",
                   repr(after[sep + 1:d_end])[:120])
            ck.add(after[sep].strip() == "---", name,
                   "`---` separator kept (yaml-lint sed range still closes)")

            # Every prose line survived somewhere.  A heading that was inlined
            # into the `/-!` opener counts as surviving in that form — that is
            # the one line the transform is allowed to reformat.
            before_sep = next(i for i in range(len(before))
                              if before[i].strip() == "---")
            before_end, _ = find_block_end(before, 0, 0)
            after_set = set(after)
            inlined = {"/-! " + x.lstrip() for x in before[before_sep + 1:before_end]}
            missing = [x for x in before[before_sep + 1:before_end]
                       if x.strip() and x not in after_set
                       and ("/-! " + x.lstrip()) not in after_set]
            ck.add(not missing, name, "no prose line lost",
                   repr(missing[:3])[:200])
            ck.add(bool(after_set & inlined) == plan["heading_inlined"], name,
                   "heading inlining agrees with the plan flag",
                   "heading_inlined=%s" % plan["heading_inlined"])

            # ── idempotence, byte-level ──────────────────────────────────
            plan2 = plan_file(name, plan["new_text"])
            ck.add(plan2["action"] == "skip", name,
                   "second pass skips (idempotent)",
                   "got %s / %s" % (plan2["action"], plan2.get("reason")))
            ck.add(plan2.get("reason") == "already-has-module-doc", name,
                   "second-pass skip reason is already-has-module-doc",
                   str(plan2.get("reason")))
            once = plan["new_text"]
            twice = plan2["new_text"] if plan2["action"] == "lift" else once
            ck.add(once == twice, name, "I1 byte-level idempotence")

        # ── --mode mirror: the escape hatch for the node.body coupling ───
        # `move` empties the `@dashboard` body, which is what `sorry-scan.sh`
        # stores as `node.body` and the SPA renders in node-inspect (measured:
        # 2013 chars -> 0 on Adjoint.lean).  `mirror` adds the `/-!` and leaves
        # the body in place, so both readers keep their text.
        for name in ("a_clean_lift.lean",):
            _plan, text = plans[name]
            mp = plan_file(name, text, mode="mirror")
            ck.add(mp["action"] == "lift", name, "mirror mode lifts",
                   str(mp.get("reason")))
            if mp["action"] == "lift":
                mafter = mp["new_text"].split("\n")
                ck.add(not mp.get("violations"), name, "mirror mode: no violation")
                ck.add(decl_lines(text.split("\n")) == decl_lines(mafter), name,
                       "mirror mode: I2 declaration-invariance")
                d0 = next(i for i, l in enumerate(mafter) if l.startswith(DASHBOARD_OPEN))
                d1, _ = find_block_end(mafter, d0, 0)
                s0 = next(i for i in range(d0 + 1, d1) if mafter[i].strip() == "---")
                ck.add(any(x.strip() for x in mafter[s0 + 1:d1]), name,
                       "mirror mode: @dashboard body PRESERVED")
                ck.add("/-!" in mp["new_text"], name,
                       "mirror mode: /-! added as well")
                ck.add(plan_file(name, mp["new_text"], mode="mirror")["action"] == "skip",
                       name, "mirror mode: idempotent")
                # s894 (verification must-fix): mirror asserted only that a
                # `/-!` EXISTS, never WHERE. The `move` positives pin placement
                # above and mirror did not, so a mirror inserting ABOVE the last
                # import — illegal Lean, since `/-!` is a command and the
                # grammar forbids one before an `import` — flipped only
                # incidentally through the idempotence check. Same assertion as
                # move, on the mode the verification recommends as the real fix
                # for the node.body coupling, so it is the mode most likely to
                # be the one actually applied.
                mdepths = line_start_depths(mafter)
                mli = max(i for i, l in enumerate(mafter)
                          if IMPORT_RE.match(l) and mdepths[i] == 0)
                mj = mli + 1
                while mj < len(mafter) and not mafter[mj].strip():
                    mj += 1
                ck.add(mj < len(mafter) and mafter[mj].startswith("/-!"), name,
                       "mirror mode: /-! is the first thing after the imports",
                       repr(mafter[mj][:60]) if mj < len(mafter) else "<eof>")

        # ── the negative control must not even be a candidate ────────────
        plan_e, _ = plans["e_negative_control.lean"]
        ck.add(plan_e["action"] == "skip" and "new_text" not in plan_e,
               "e_negative_control.lean", "negative control produces no edit")

        # ── --apply writes exactly the planned bytes, and only for lifts ──
        applydir = os.path.join(work, "apply")
        shutil.rmtree(applydir, ignore_errors=True)
        os.makedirs(applydir)
        for name in FIXTURES:
            shutil.copy(os.path.join(work, name), os.path.join(applydir, name))
        pre = {n: open(os.path.join(applydir, n), encoding="utf-8").read()
               for n in FIXTURES}
        _plans, lifts, _errs, written = run(applydir, apply_changes=True)
        ck.add(sorted(os.path.basename(w) for w in written)
               == sorted(n for n in EXPECT if EXPECT[n][0] == "lift"),
               "corpus", "--apply writes exactly the planned files",
               str(sorted(os.path.basename(w) for w in written)))
        for n in FIXTURES:
            post = open(os.path.join(applydir, n), encoding="utf-8").read()
            if EXPECT[n][0] == "skip":
                ck.add(post == pre[n], n, "--apply left the skipped file untouched")
        # re-run over the written tree: a no-op
        _p2, lifts2, _e2, _w2 = run(applydir, apply_changes=False)
        ck.add(not lifts2, "corpus", "re-run over applied tree plans nothing",
               str([l["file"] for l in lifts2]))

        # ── dry-run really is dry ────────────────────────────────────────
        drydir = os.path.join(work, "dry")
        shutil.rmtree(drydir, ignore_errors=True)
        os.makedirs(drydir)
        for name in FIXTURES:
            shutil.copy(os.path.join(work, name), os.path.join(drydir, name))
        run(drydir, apply_changes=False)
        for n in FIXTURES:
            ck.add(open(os.path.join(drydir, n), encoding="utf-8").read() == FIXTURES[n],
                   n, "dry-run wrote nothing")

    finally:
        if keep_dir is None:
            shutil.rmtree(work, ignore_errors=True)

    # s894 — GLOSSARY COMPLETENESS, checked against the source rather than
    # against a hand-kept list. Every skip code this file can emit reaches a
    # reader twice: as a line in the human summary and as a key of the JSON
    # `skip_reason_glossary`. A code with no SKIP_REASONS entry prints an empty
    # explanation in the first and is absent from the second, which is what
    # `over-limit` did. Patching that one code would leave the class open, so
    # this enumerates the emitted codes instead: both the `_skip(path, "…")`
    # constructor and the direct `p["reason"] = "…"` assignment in `run()`.
    try:
        with open(__file__, encoding="utf-8") as _fh:
            _src = _fh.read()
        _emitted = set(re.findall(r'_skip\(\s*\w+\s*,\s*"([a-z][a-z-]*)"', _src))
        _emitted |= set(re.findall(r'\["reason"\]\s*=\s*"([a-z][a-z-]*)"', _src))
        _ungloss = sorted(c for c in _emitted if c not in SKIP_REASONS)
        ck.add(not _ungloss, "-", "every emitted skip code has a SKIP_REASONS gloss",
               "ungloss=%s (emitted=%d)" % (_ungloss, len(_emitted)))
        ck.add(len(_emitted) >= 10, "-",
               "the emitted-code scan actually finds the codes",
               "found only %d — the regex has drifted from the call shape" % len(_emitted))
    except OSError as e:  # pragma: no cover
        ck.add(False, "-", "glossary completeness check could run", str(e))

    # s894 — FIXTURE REACHES ITS DOCUMENTED BRANCH. `f_closer_inline` fires
    # `closer-not-own-line`, so the EXPECT sweep passes; but until this session
    # it fired because the `desc:` YAML value contained a `-/` and terminated
    # the block six lines early, never reaching the prose line the fixture is
    # named for. Passing for the wrong reason is invisible to a
    # reason-code assertion, so pin the terminator's LINE.
    _f_src = FIXTURES["f_closer_inline.lean"].split("\n")
    _d_open = next((i for i, l in enumerate(_f_src)
                    if l.lstrip().startswith("/- @dashboard")), None)
    if _d_open is None:
        ck.add(False, "f_closer_inline.lean", "fixture still opens a @dashboard block", "no opener")
    else:
        _end, _ = find_block_end(_f_src, _d_open, _f_src[_d_open].index("/-"))
        _endline = _f_src[_end] if _end is not None else ""
        ck.add(_end is not None and "terminator" in _endline and _endline.rstrip().endswith("-/"),
               "f_closer_inline.lean",
               "the @dashboard block terminates on the PROSE line that shares "
               "the `-/`, not on an earlier YAML value containing one",
               "ends at line %s: %r" % (None if _end is None else _end + 1, _endline))

    if verbose:
        print("=== lift-module-header.py --self-test ===")
        for r in ck.rows:
            print("  %-4s [%s] %s%s" % ("ok" if r["ok"] else "FAIL",
                                        r["fixture"], r["check"],
                                        "" if r["ok"] else "  <- " + r["detail"]))
        print()
        if ck.failed:
            print("FAIL: %d of %d checks failed" % (len(ck.failed), len(ck.rows)))
            for r in ck.failed:
                print("  FAILED fixture=%s check=%s detail=%s"
                      % (r["fixture"], r["check"], r["detail"]))
        else:
            print("PASS: %d checks, %d fixtures (%d positive, %d negative)"
                  % (len(ck.rows), len(FIXTURES),
                     sum(1 for v in EXPECT.values() if v[0] == "lift"),
                     sum(1 for v in EXPECT.values() if v[0] == "skip")))
    return 1 if ck.failed else 0


# ── main ──────────────────────────────────────────────────────────────────

def main(argv=None):
    ap = argparse.ArgumentParser(
        description="Lift @dashboard prose into a Lean-native /-! module doc "
                    "(comment reorder only). DRY-RUN by default.")
    ap.add_argument("--dir", default=None,
                    help="restrict to a directory (per-batch application)")
    ap.add_argument("--file", default=None, help="a single .lean file")
    ap.add_argument("--apply", action="store_true",
                    help="WRITE the changes (default is dry-run)")
    ap.add_argument("--mode", choices=("move", "mirror"), default="move",
                    help="move: prose leaves the @dashboard block (default). "
                         "mirror: prose stays AND is copied into /-! — the "
                         "escape hatch for the `.sorry-db` node.body coupling.")
    ap.add_argument("--limit", type=int, default=None, help="cap planned lifts")
    ap.add_argument("--show-diff", type=int, default=0, metavar="N",
                    help="print unified diffs for the first N planned lifts")
    ap.add_argument("--batches", action="store_true",
                    help="print the per-directory batch plan (one build each)")
    ap.add_argument("--json", default=DEFAULT_REPORT, help="report path")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--keep-fixtures", action="store_true",
                    help="with --self-test, write fixtures to tests/fixtures/")
    ap.add_argument("--gate", action="store_true",
                    help="exit nonzero on any invariant violation or read "
                         "error (report-only otherwise; never wired)")
    args = ap.parse_args(argv)

    if args.self_test:
        if args.keep_fixtures:
            write_fixtures(FIXTURE_DIR)
            print("fixtures written to %s" % relpath(FIXTURE_DIR))
        return self_test()

    if args.file:
        root = os.path.abspath(args.file)
        files_root = os.path.dirname(root)
        plans = []
        try:
            text = open(root, encoding="utf-8").read()
            plan = plan_file(relpath(root), text, mode=args.mode)
            plan["_abs"] = root
            plans = [plan]
        except (OSError, UnicodeDecodeError) as e:
            plans = [_skip(relpath(root), "read-error", {"detail": str(e)})]
        lifts = [p for p in plans if p["action"] == "lift"]
        # s892 (verification must-fix): `errors` was hardcoded to [] here, so a
        # read failure in --file mode produced a `read-error` skip that --gate
        # could never see. Directory mode populates it correctly via run(); the
        # single-file path silently could not fail.
        errors = [p["file"] for p in plans
                  if p.get("action") == "skip" and p.get("reason") == "read-error"]
        written = []
        if args.apply:
            for p in lifts:
                open(p["_abs"], "w", encoding="utf-8").write(p["new_text"])
                written.append(p["file"])
        scope = relpath(root)
    else:
        files_root = os.path.abspath(args.dir) if args.dir else LEAN_ROOT
        plans, lifts, errors, written = run(files_root, mode=args.mode,
                                            apply_changes=args.apply,
                                            limit=args.limit)
        scope = relpath(files_root)

    skips = [p for p in plans if p["action"] == "skip"]
    reasons = Counter(p["reason"] for p in skips)
    violations = [p for p in skips if p["reason"] == "invariant-violation"]

    # ── human summary ────────────────────────────────────────────────────
    print("=== lift-module-header.py  (%s) ===" % ("APPLY" if args.apply else "DRY-RUN"))
    print("scope           : %s" % scope)
    print("mode            : %s" % args.mode)
    print("lean files seen : %d" % len(plans))
    print("would lift      : %d" % len(lifts))
    print("skipped         : %d" % len(skips))
    for r, n in reasons.most_common():
        print("    %-32s %4d   %s" % (r, n, SKIP_REASONS.get(r, "")))
    if violations:
        print()
        print("INVARIANT VIOLATIONS (edits refused): %d" % len(violations))
        for v in violations[:10]:
            for vv in v.get("violations", []):
                print("    %s  %s: %s" % (v["file"], vv["invariant"], vv["detail"]))
    if errors:
        print("read errors     : %d" % len(errors))
    if written:
        print("WROTE           : %d files" % len(written))

    batches = batch_plan(lifts)
    if args.batches:
        print()
        print("--- batch plan (one `lake build` per batch) ---")
        for b in batches:
            print("  %-56s %4d file(s)" % (b["dir"], b["files"]))
        print("  %d batches, %d files total" % (len(batches), len(lifts)))

    if args.show_diff:
        print()
        for p in lifts[:args.show_diff]:
            print("=" * 78)
            print(render_diff(p))

    # ── JSON report ──────────────────────────────────────────────────────
    report = {
        "tool": "lift-module-header.py",
        "package_item": "A5 (META/lei-package-2026-08-29.md)",
        "scope": scope,
        "mode": args.mode,
        "applied": bool(args.apply),
        "counts": {
            "files_seen": len(plans),
            "would_lift": len(lifts),
            "skipped": len(skips),
            "invariant_violations": len(violations),
            "read_errors": len(errors),
            "written": len(written),
        },
        "skip_reasons": dict(reasons),
        "skip_reason_glossary": dict(SKIP_REASONS),
        "batches": batches,
        "violations": [{"file": v["file"], "violations": v["violations"]}
                       for v in violations],
        "errors": errors,
        "plan": [{k: v for k, v in p.items() if k not in ("_abs", "new_text")}
                 for p in plans],
        "placement_erratum": (
            "Package A4/A5 says the header goes 'after the imports, before "
            "@dashboard'. In this corpus @dashboard precedes the first import "
            "in 403 of 405 files, and Lean forbids a command before `import`, "
            "so the only legal placement is immediately after the last import. "
            "That is what this script does."),
        "downstream_coupling": [
            {"consumer": "scripts/sorry-scan.sh:42 DASHBOARD_RE + :58 node['body']",
             "effect": "the @dashboard prose body is stored as node.body in "
                       ".sorry-db and rendered by dashboard/src/html/client-app.js "
                       "(:6978 getNodeExperiments, :12128, :13379 node-inspect). "
                       "A `move` empties it. BLOCKING for the apply; use --mode "
                       "mirror, or teach the pipeline to read the /-! block.",
             "blocking": True},
            {"consumer": "scripts/enrich-references.py:665 update_lean_file",
             "effect": "anchors on re.search(r'^import\\s', content, re.M) — the "
                       "FIRST import line — and inserts the REFERENCES block "
                       "before it. Pattern-match, not line 1. The lift inserts "
                       "AFTER the last import, so the anchor is untouched.",
             "blocking": False},
            {"consumer": "scripts/apply-paper-links.py:123 insert_paper_lines",
             "effect": "finds dash_start by `ln.strip() == '/- @dashboard'` and "
                       "dash_end at the first `---` or `-/`, then edits only "
                       "inside [dash_start, dash_end). Pattern-match, not line 1. "
                       "The lift keeps both fences, so the anchor is untouched.",
             "blocking": False},
            {"consumer": "scripts/dashboard-yaml-lint.sh (sed range to /^---/)",
             "effect": "the `---` line is deliberately preserved; deleting it "
                       "would run the sed range to EOF and hand the linter the "
                       "whole file as YAML.",
             "blocking": False},
            {"consumer": "scripts/lei_lib.py:234 exposition_line normalizer",
             "effect": "RETRACTED (s892). This entry previously asserted that "
                       "the lift DEGRADES first_exposition_line and would move "
                       "the LEI legibility number the wrong way. The s891 "
                       "adversarial verification could not reproduce it and "
                       "measured the OPPOSITE over all 207 planned lifts using "
                       "the real lei_lib.lean_prose_regions. The claim was "
                       "written from reasoning about the normalizer rather than "
                       "from running it. No coupling is asserted here now; "
                       "re-measure before claiming one.",
             "blocking": False},
        ],
    }
    try:
        with open(args.json, "w", encoding="utf-8") as fh:
            json.dump(report, fh, indent=2)
        print()
        print("report          : %s" % relpath(args.json))
    except OSError as e:
        print("report          : COULD NOT WRITE (%s)" % e)

    if args.gate and (violations or errors):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
