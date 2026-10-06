#!/usr/bin/env python3
"""
detect-modesty-drift.py -- Detect modesty drift (stale UNDER-claims) in PhysProof.

The four honest-count detectors (conditional-form, axiom-discharge, exfalso,
unused-hypothesis) catch OVER-claims: prose or proof shapes that pretend more
is proved than is. The fleet audit of 2026-06-10 (commits a5de38960..32667b475)
found the inverse failure accumulating silently: the Lean got stronger (axioms
retired in s314/s340, sorrys closed) while published surfaces kept narrating
retired axioms as live and closed sorrys as open. This detector is the standing
guard for that direction.

Three checks, all pure static analysis (stdlib only, no network, no build):

  1. DEAD-AXIOM NARRATION -- collect the live axiom declarations from the Lean
     tree, then scan prose surfaces for `*_axiom`-shaped tokens that are NOT
     declared (retired or never-declared) and carry no retirement qualifier
     ("was retired", "former", "(retired s340)", ...) within a +-250-char
     window. Mentions of live axioms never flag; qualified historical mentions
     never flag.
  2. CLOSED-SORRY ADVERTISING -- phrases like "whose body is sorry",
     "sorry-bodied", "open sorry companion" where the work is demonstrably
     closed: in a Lean file, the file's code contains no `sorry` token at all;
     on a doc surface, a named declaration in the window is status=done in
     .sorry-db or carries an `assert_no_sorry` guard. Conservative by design
     (precision over recall).
  3. STALE DISCHARGE NARRATION -- (a) "discharged against four/4 ... axioms"
     phrasing without past-tense qualification (the retired-AWARENESS-capstone
     signature), and (b) `@dashboard` metadata blocks narrating their module as
     axiom-discharged / "the axiom retires via ..." when the file declares
     zero axioms.

Surfaces scanned: root *.md, docs/**/*.md, Papers/**/*.{html,tex,md},
dashboard/src/html/*.js, and the COMMENT regions of PhysProof/**/*.lean
(docstrings, module docs, @dashboard/NARRATIVE blocks). Historical/append-only
records are skipped (JOURNAL/, heartbeats.md, META/, milestones, archives,
V2-SCOPE.md, generated pages) -- a journal quoting a retired axiom is the
honest record of the retirement, not drift.

Findings are reported, never suppressed silently: a `self_annotated` flag marks
findings whose file acknowledges the retirement elsewhere (outside the window).
An optional `.modesty-allowlist.json` at the scan root may exempt justified
residuals; every entry requires a `reason` string.

Usage:
  python3 scripts/detect-modesty-drift.py              # scan and report
  python3 scripts/detect-modesty-drift.py --json       # JSON only (no stderr)
  python3 scripts/detect-modesty-drift.py --summary    # counts only
  python3 scripts/detect-modesty-drift.py --root DIR   # override scan root
                                                       # (skips report write)
  python3 scripts/detect-modesty-drift.py --strict     # exit 1 on any finding

Exit code: always 0 (report-only, like the four honest-count detectors)
unless --strict is given and findings remain after the allowlist.

Output: .modesty-audit-report.json
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPORT_PATH = os.path.join(PROJECT_DIR, ".modesty-audit-report.json")
SORRY_DB_NAME = ".sorry-db"
ALLOWLIST_NAME = ".modesty-allowlist.json"

WINDOW = 250          # qualifier / decl-name window (chars each side)
CONTEXT_CHARS = 80    # context snippet width in findings

# ------------------------------------------------------------------
# Skip lists -- historical / append-only / generated surfaces.
# A journal or heartbeat quoting a retired axiom IS the honest record
# of the retirement; scanning them guarantees false positives.
# ------------------------------------------------------------------

SKIP_DIRS = {
    ".git", ".lake", ".github", ".githooks", ".claude", "node_modules",
    "build", "lake-packages",
}
SKIP_REL_PREFIXES = (
    "JOURNAL/",
    "META/",
    "reports/",
    "tests/",
    ".file-confidence-shards/",
    "docs/milestones/",
    "docs/archive/",
    "docs/audit-archive/",
    "docs/papers/",            # generated paper pages
    "Papers/modules/",         # generated from .papers-db
    "dashboard/src/assets/",   # generated/bundled blobs
)
# Pre-publication working notes inside Papers/ (narrate past states by trade).
SKIP_DIR_BASENAMES = {"predrafting"}
SKIP_REL_FILES = {
    "heartbeats.md",
    "Claude.Nature.md",
    "docs/ARC-289-299-RETROSPECTIVE.md",   # historical, not maintained
    "docs/MATHLIB-BLOCKERS-REPORT.md",     # frozen snapshot (banner-marked)
    "Papers/awareness/V2-SCOPE.md",        # frozen scope doc w/ planned axiom code
    ".sorry-db",
    ".sorry-db.prev-briefing",
}


def skip_basename(name):
    # CHAPTER-PLAN.md: pillar-paper planning docs (INSIGHT tags, proposed
    # axiom names by trade — planning records, not live claims).
    return (name.startswith("REVIEW-") or name.startswith("heartbeats")
            or name == "CHAPTER-PLAN.md")


# ------------------------------------------------------------------
# Pattern inventory
# ------------------------------------------------------------------

# `*_axiom`-shaped tokens in prose (project axiom naming convention).
AXIOM_TOKEN_RE = re.compile(r"\b[A-Za-z_][A-Za-z0-9_']*_axiom\b")

# Live axiom declarations in Lean code regions (comment-masked text).
AXIOM_DECL_RE = re.compile(
    r"^[ \t]*(?:@\[[^\]\n]*\][ \t]*)*"
    r"(?:(?:private|protected|noncomputable|unsafe|scoped|local)[ \t]+)*"
    r"axiom[ \t]+([^\s({\[:]+)"
    # A declaration name is followed by a binder, a colon or the end of the
    # line. A string-literal continuation line that happens to begin with
    # "axiom" ("axiom has taken ...", AxiomCarriers.lean:616; "axiom was
    # renamed ...", :495) is not, and before s918 it was harvested as a live
    # axiom named "has" / "was" (s917-stone-verify-findings item 1).
    r"(?=[ \t]*(?:$|[:({\[⦃]))",
    re.M,
)

# (line, expected first-captured name or None). Run by --self-test. The first
# two rows are the s917 phantoms; a regex without the lookahead above captures
# "has" and "was" there, which is the mutation this table exists to catch.
_AXIOM_DECL_CASES = [
    ('       axiom has taken the retired name. Neither may pass silently."', None),
    ('       axiom was renamed or retired."', None),
    # Linter.lean:206 — the base name of "contagion." is the empty string.
    ('        axiom contagion. Downstream code inheriting this value gets an \\', None),
    ("axiom foo : P", "foo"),
    ("axiom nelson_analytic_vector_ess_self_adjoint_axiom", "nelson_analytic_vector_ess_self_adjoint_axiom"),
    ("private axiom bar (x : Nat) : x = x", "bar"),
    ("axiom Baz.placeholder : Baz", "Baz.placeholder"),
    ("axiom quux {α : Type} : α → α", "quux"),
    ("@[simp] axiom corge:True", "corge"),
]


def _self_test(rx=None):
    """Check AXIOM_DECL_RE against _AXIOM_DECL_CASES; return the failures."""
    rx = rx or AXIOM_DECL_RE
    bad = []
    for line, want in _AXIOM_DECL_CASES:
        m = rx.search(line)
        got = m.group(1) if m else None
        if got != want:
            bad.append((line, want, got))
    return bad

# Retired-in-place names: an axiom retired to a theorem KEEPING its legacy
# `*_axiom` name (the s344/s346 CPT convention — `theorem
# bargmann_hall_wightman_extension_axiom ...`). The name is live; prose
# mentioning it is never dead-name drift.
LEGACY_NAME_DECL_RE = re.compile(
    r"^[ \t]*(?:@\[[^\]\n]*\][ \t]*)*"
    r"(?:(?:private|protected|noncomputable|unsafe|scoped|local)[ \t]+)*"
    r"(?:theorem|lemma|def|abbrev|instance|structure)[ \t]+"
    r"([^\s({\[:]*_axiom)\b",
    re.M,
)

ASSERT_NO_SORRY_RE = re.compile(r"\bassert_no_sorry[ \t]+([A-Za-z_][\w.']*)")
SORRY_TOKEN_RE = re.compile(r"\bsorry\b")

# Past-retirement qualifiers: a dead-axiom mention within WINDOW of one of
# these is the honest historical record, not drift. Tuned on the 2026-06-10
# sweep's correction vocabulary; deliberately past-tense-specific so that
# "cannot be retired" / "retires via X" / "retirement path" (live narration
# of a dead axiom) still fires.
RETIRE_QUALIFIERS = [
    r"\b(?:was|were|been)\s+(?:in\s+fact\s+|all\s+|both\s+|subsequently\s+)?retired\b",
    # "retired s340", "RETIRED s340", "retired in session 314",
    # "retired session~340", "retired at session 340"
    # -- but NOT "(1 retired session 314)" (a count of partial progress).
    r"(?<![0-9] )\bretired\b[^.\n]{0,16}?(?:\bsessions?[~\s-]+\d|\bs\d{2,3}\b)",
    r"\bretired\s+(?:it\s+)?(?:early\s+)?to\s+(?:a\s+|the\s+)?(?:stub-witness\s+)?theorems?\b",
    r"\bretired\s+all\s+four\b",
    r"\bretired\s+earlier\b",
    r"\(retired\b",
    r"\bformer(?:ly)?\b",
    r"\bex-axiom\b",
    r"\bsuperseded\b",
    r"\bno\s+longer\b",
    r"\bhistorical\b",
    r"\boriginally\b",
    r"\bthe\s+previous\b",
    r"\bnow\s+a\s+(?:stub-witness\s+)?theorem\b",
    r"\b(?:its|their)\s+(?:session[-~\s]?\d+\s+)?retirement\b",
    r"\bsession[-~\s]?\d+\s+retirement\b",
    r"\bs\d{2,3}\s+retirement\b",
    r"\bretirements?\s+landed\b",
    r"\bretirement\s+sessions\b",
    r"\bsessions?\s+\d+\s+retired\b",
    # Retirement-campaign engineering history in Lean docstrings:
    # "iter-5 retired `X`", "(`X`, retired from ...)", "Retires `X` (L2)",
    # "target for retiring `X`", "replaced -- `X` -- with", postmortems.
    r"\bretired\s+[`'\"]",
    r"\bretired\s+from\b",
    r"\bretires\s+[`'\"]",
    r"\b(?:toward|for|of|before|by|after)\s+retiring\b",
    r"\bretirement\s+(?:does|campaign|lands?|landed)\b",
    r"\breplaced\b",
    r"\bPOSTMORTEM\b",
    r"\balready\s+(?:a\s+)?theorems?\b",
    # Past-tense narration of what a retired axiom used to carry.
    r"\bcarried\b",
    # Replacement narration: "Replaces the s329 Mathlib-debt axiom X".
    r"\breplaces\b",
    # Abandoned-plan postmortems propose axioms that were never created
    # ("Introduce a new smaller axiom X ... Why this was abandoned").
    r"\babandoned\b",
    r"\bintroduce\s+a\s+new\b",
    r"\bwhy\s+this\s+was\b",
    # Copula-anchored removal verbs (audit 2026-06-16, #9): "was removed",
    # "has been excised", "is in fact expunged" — honest historical narration of
    # a retired/false axiom, NOT a live claim. Anchored to a copula so a bare
    # "remove the axiom" TODO is not mistaken for completed retirement.
    r"\b(?:was|were|been|is|are)\s+(?:in\s+fact\s+)?(?:removed|excised|expunged)\b",
]
# Anchored "discharged-to-a-theorem" retirement narration (audit 2026-06-16 #9):
# "the s239 car_axiom WAS DISCHARGED to a genuine theorem". Checks 1/2 must read
# this as honest history (so they don't false-flag the still-named axiom as a
# live claim), but it is DELIBERATELY KEPT OUT of DISCHARGE_SUPPRESS below:
# folding an anchored 'discharged' into the discharge-overclaim suppressor
# (check 3) would let the stale "axiom-discharged against the four awareness
# axioms" capstone fraud escape the OVERCLAIM detector. Hence a separate list.
RETIRE_QUALIFIERS_DISCHARGE_SAFE = [
    r"\b(?:was|were|been|is|are)\s+(?:in\s+fact\s+)?(?:axiom-)?discharged\s+(?:to|into)\b",
]
RETIRE_QUALIFIER_RES = [re.compile(p, re.I)
                        for p in RETIRE_QUALIFIERS + RETIRE_QUALIFIERS_DISCHARGE_SAFE]

# Meta-tokens that merely LOOK like axiom names: the `assert_not_axiom`
# command, didactic placeholders ("exact some_axiom"). Never findings.
GENERIC_AXIOM_TOKENS = {
    "assert_not_axiom", "some_axiom", "the_axiom", "an_axiom", "any_axiom",
    "this_axiom", "foo_axiom", "bar_axiom", "x_axiom", "X_axiom",
    "named_axiom", "new_axiom",
    # Didactic placeholder in the Chiang reply's §4 description of the
    # axiom-discharge pattern ("theorem foo := bridging_axiom args").
    "bridging_axiom",
}

# Closed-sorry advertising phrases. [\W_]{0,9} tolerates backticks,
# quotes, <code></code> fragments and \Lean{} debris between words.
SORRY_PHRASES = [
    r"\bbody\s+is\s+(?:a\s+)?\W{0,9}sorry\b",
    r"\bsorry-bodied\b",
    r"\bopen\s+\W{0,9}sorry\b",
    r"\bsorry\b\W{0,9}\s*body\b",
    r"\bsorry\b\W{0,9}\s*companion\b",
    r"\bremains\s+a\s+\W{0,9}sorry\b",
    r"\bThe\s+sorry\s+is\b",
    r"\bunconditional\s+sorry\b",
    r"\bopen\s+companion\b",
    r"\bcarr(?:ies|ying)\s+a\s+\W{0,9}sorry\b",
]
SORRY_PHRASE_RES = [re.compile(p, re.I) for p in SORRY_PHRASES]

SORRY_SUPPRESS = [
    r"sorry-free",
    r"\bclosed\b[^.\n]{0,40}\bs(?:ession)?[~\s-]*\d",
    r"\bsessions?\s+[\d/+ ]*\d\s+closed\b",
    r"\bclosed\s+it\b",
    r"\bwas\s+an\s+open\b",
    r"\bplanted\s+as\s+(?:a\s+|an\s+)?(?:open\s+)?sorry\b",
    r"\bclosed\s+as\b",
    r"\bhistorical\b",
    r"\boriginally\b",
    r"\bpermanent[- ]by[- ]design\b",
    r"\bpermanent\s+sorr",
    r"\bproved\s+s(?:ession)?[~\s-]*\d",
    # Past-tense narration of a sorry that no longer exists.
    r"\bpreviously\b",
    r"\breplaced\b",
    r"\bdeleted\b",
    # Negations and conditionals: "contains no open sorry tokens",
    # "zero open sorrys", "any open sorry here blocks X".
    r"\b(?:no|zero)\s+open\s+\W{0,9}sorr",
    r"\bany\s+open\s+\W{0,9}sorry\b",
    # The session-247 convention is literally NAMED the "honest sorry
    # companion" pattern; describing the convention is not a claim.
    r"\bsession[- ~]?247\b",
    r"\bestablished\s+this\s+pattern\b",
    # Self-resolving narration ("the hostage closed itself", awareness V2
    # revision history) — the closure is stated in the same passage.
    r"\bclosed\s+itself\b",
    r"\bhostage\s+closed\b",
    # "The former open sorry (X) closed" — past-tense closure narration.
    r"\bformer\b",
]
SORRY_SUPPRESS_RES = [re.compile(p, re.I) for p in SORRY_SUPPRESS]

# Stale discharge narration (the retired-AWARENESS-capstone signature).
DISCHARGE_PHRASE_RE = re.compile(
    r"(?:axiom-)?discharged\s+against\s+(?:the\s+)?(?:four|4)\b[^\n.]{0,60}?axioms?\b",
    re.I,
)
DISCHARGE_SUPPRESS = RETIRE_QUALIFIERS + [
    r"\b(?:was|were)\s+(?:axiom-)?discharged\b",
    r"\bdischarged\s+at\s+publication\b",
    r"\bthrough\s+session\s+\d+\b",
    r"\buntil\b",
]
DISCHARGE_SUPPRESS_RES = [re.compile(p, re.I) for p in DISCHARGE_SUPPRESS]

# @dashboard-block live-axiom narration phrases (check 3b).
DASHBOARD_AXIOM_RES = [
    re.compile(r"\baxiom-discharged\b", re.I),
    re.compile(r"\baxioms?\s+retires?\s+via\b", re.I),
]
DASHBOARD_BLOCK_RE = re.compile(r"/-\s*@dashboard\b")

# Candidate declaration names near a sorry-advertising phrase (doc surfaces).
DECL_CANDIDATE_RE = re.compile(r"\b[A-Za-z][A-Za-z0-9]*(?:_[A-Za-z0-9']+)+\b")

LEAN_COMMENT_TOKEN_RE = re.compile(r"/-|-/|--|\n")
TEX_ESCAPED_UNDERSCORE_RE = re.compile(r"\\_")


# ------------------------------------------------------------------
# Lean comment/code splitting
# ------------------------------------------------------------------

CODE_NEXT_RE = re.compile(r"/-|--")
BLOCK_NEXT_RE = re.compile(r"/-|-/")
NON_NL_RE = re.compile(r"[^\n]")


def split_lean(text):
    """Split Lean source into (code_text, prose_text), both the same length
    as `text` (masked regions become spaces; newlines preserved on both sides
    so char offsets and line numbers stay valid)."""
    code_parts = []
    prose_parts = []
    i = 0
    n = len(text)
    depth = 0

    def blank(seg):
        return NON_NL_RE.sub(" ", seg)

    while i < n:
        if depth == 0:
            m = CODE_NEXT_RE.search(text, i)
            if not m:
                code_parts.append(text[i:])
                prose_parts.append(blank(text[i:]))
                break
            j = m.start()
            if j > i:
                code_parts.append(text[i:j])
                prose_parts.append(blank(text[i:j]))
            if m.group() == "--":
                nl = text.find("\n", j)
                if nl < 0:
                    nl = n
                seg = text[j:nl]
                prose_parts.append(seg)
                code_parts.append(blank(seg))
                i = nl
            else:
                depth = 1
                prose_parts.append("/-")
                code_parts.append("  ")
                i = j + 2
        else:
            m = BLOCK_NEXT_RE.search(text, i)
            if not m:
                seg = text[i:]
                prose_parts.append(seg)
                code_parts.append(blank(seg))
                break
            j = m.start()
            if j > i:
                seg = text[i:j]
                prose_parts.append(seg)
                code_parts.append(blank(seg))
            depth += 1 if m.group() == "/-" else -1
            prose_parts.append(m.group())
            code_parts.append("  ")
            i = j + 2
    return "".join(code_parts), "".join(prose_parts)


# ------------------------------------------------------------------
# Surface collection
# ------------------------------------------------------------------

def collect_files(root):
    """Walk root; return (lean_files, doc_files) as lists of relpaths."""
    lean_files = []
    doc_files = []
    for dirpath, dirs, files in os.walk(root):
        rel_dir = os.path.relpath(dirpath, root)
        if rel_dir == ".":
            rel_dir = ""
        else:
            rel_dir = rel_dir.replace(os.sep, "/") + "/"
        dirs[:] = sorted(
            d for d in dirs
            if d not in SKIP_DIRS
            and d not in SKIP_DIR_BASENAMES
            and not (rel_dir + d + "/").startswith(SKIP_REL_PREFIXES)
        )
        for f in sorted(files):
            rel = rel_dir + f
            if rel in SKIP_REL_FILES or skip_basename(f):
                continue
            if f.endswith(".lean") and (rel.startswith("PhysProof/")
                                        or rel == "PhysProof.lean"):
                lean_files.append(rel)
            elif f.endswith(".md") and (
                    "/" not in rel
                    or rel.startswith("docs/")
                    or rel.startswith("Papers/")):
                doc_files.append(rel)
            elif f.endswith((".tex", ".html")) and rel.startswith("Papers/"):
                doc_files.append(rel)
            elif f.endswith(".js") and rel.startswith("dashboard/src/html/"):
                doc_files.append(rel)
    return lean_files, doc_files


def read_text(path):
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError:
        return None


# ------------------------------------------------------------------
# Cross-reference data
# ------------------------------------------------------------------

def load_sorry_db(root):
    """Return (done_names, open_names) from <root>/.sorry-db.
    open_names = every entry whose status is NOT done — a prose claim
    that names one of these is talking about a genuinely open sorry
    (possibly in another file), so it must never flag."""
    path = os.path.join(root, SORRY_DB_NAME)
    if not os.path.exists(path):
        return set(), set()
    try:
        with open(path, "r") as fh:
            db = json.load(fh)
    except (json.JSONDecodeError, OSError):
        return set(), set()
    done, open_names = set(), set()
    sorrys = db.get("sorrys", [])
    entries = sorrys if isinstance(sorrys, list) else list(sorrys.values())
    for entry in entries:
        if not isinstance(entry, dict):
            continue
        name = entry.get("decl_name") or entry.get("name", "")
        if not name:
            continue
        bare = name.split()[-1].split(".")[-1]
        if entry.get("status") == "done":
            done.add(name)
            done.add(bare)
        else:
            open_names.add(name)
            open_names.add(bare)
    return done, open_names


def load_allowlist(root):
    """Load <root>/.modesty-allowlist.json. Entries need file+match+reason."""
    path = os.path.join(root, ALLOWLIST_NAME)
    if not os.path.exists(path):
        return []
    try:
        with open(path, "r") as fh:
            data = json.load(fh)
    except (json.JSONDecodeError, OSError):
        return []
    entries = data.get("entries", []) if isinstance(data, dict) else data
    valid = []
    for e in entries:
        if isinstance(e, dict) and e.get("file") and e.get("match") \
                and e.get("reason"):
            valid.append(e)
    return valid


def is_allowlisted(finding, allowlist):
    for e in allowlist:
        if finding["file"] == e["file"] and e["match"] in finding["name"]:
            return e
    return None


# ------------------------------------------------------------------
# Helpers
# ------------------------------------------------------------------

def line_of(text, pos):
    return text.count("\n", 0, pos) + 1


def context_of(text, start, end):
    lo = max(0, start - (CONTEXT_CHARS - (end - start)) // 2)
    hi = min(len(text), lo + CONTEXT_CHARS)
    snippet = text[lo:hi].replace("\n", " ")
    return " ".join(snippet.split())


def window_of(text, start, end):
    return text[max(0, start - WINDOW):min(len(text), end + WINDOW)]


def any_match(res, text):
    return any(r.search(text) for r in res)


def normalize(text, rel):
    """Per-surface normalization: LaTeX `\\_` -> `_` (length-preserving is
    not required -- newline count is unchanged, so line numbers stay valid)."""
    if rel.endswith(".tex"):
        return TEX_ESCAPED_UNDERSCORE_RE.sub("_", text)
    return text


# ------------------------------------------------------------------
# Checks
# ------------------------------------------------------------------

def check_dead_axioms(rel, prose, live_base_names):
    """Check 1: `*_axiom` tokens that name no live declaration and carry no
    retirement qualifier in the window."""
    findings = []
    suppressed = 0
    seen = set()
    if "_axiom" not in prose:
        return findings, suppressed
    token_states = {}  # token -> True if any occurrence is qualified
    raw = []
    for m in AXIOM_TOKEN_RE.finditer(prose):
        token = m.group()
        base = token.split(".")[-1]
        if base in live_base_names or base in GENERIC_AXIOM_TOKENS:
            continue
        win = window_of(prose, m.start(), m.end())
        qualified = any_match(RETIRE_QUALIFIER_RES, win)
        token_states.setdefault(token, False)
        if qualified:
            token_states[token] = True
            suppressed += 1
            continue
        raw.append((token, m))
    for token, m in raw:
        line = line_of(prose, m.start())
        key = (rel, line, token)
        if key in seen:
            continue
        seen.add(key)
        findings.append({
            "name": token,
            "file": rel,
            "line": line,
            "check": "dead-axiom",
            "reason": "names no live axiom declaration; no retirement "
                      "qualifier within the window",
            "context": context_of(prose, m.start(), m.end()),
            "self_annotated": token_states.get(token, False),
        })
    return findings, suppressed


def check_sorry_advertising(rel, prose, is_lean, file_has_sorry,
                            done_names, guarded_names, open_names):
    """Check 2: prose advertising an open sorry that is demonstrably closed."""
    findings = []
    suppressed = 0
    seen = set()
    if "sorry" not in prose and "Sorry" not in prose:
        return findings, suppressed
    file_acknowledges = any_match(SORRY_SUPPRESS_RES, prose)
    for rx in SORRY_PHRASE_RES:
        for m in rx.finditer(prose):
            win = window_of(prose, m.start(), m.end())
            if any_match(SORRY_SUPPRESS_RES, win):
                suppressed += 1
                continue
            # Cross-file truth: the claim may name a sorry that is genuinely
            # open in ANOTHER file ("1 open sorry depending on X" where X is
            # open in .sorry-db). Naming an open declaration passes.
            named_open = any(dm.group() in open_names
                             for dm in DECL_CANDIDATE_RE.finditer(win))
            if named_open:
                suppressed += 1
                continue
            decl = None
            if is_lean:
                # The module advertises an open sorry; does its code carry one?
                if file_has_sorry:
                    continue
                reason = ("file advertises an open sorry but its code "
                          "contains no `sorry` token and the window names "
                          "no open .sorry-db entry")
            else:
                for dm in DECL_CANDIDATE_RE.finditer(win):
                    cand = dm.group()
                    if cand in done_names or cand in guarded_names:
                        decl = cand
                        break
                if decl is None:
                    continue
                reason = (f"advertises an open sorry but `{decl}` is closed "
                          f"(status=done / assert_no_sorry-guarded)")
            line = line_of(prose, m.start())
            key = (rel, line)
            if key in seen:
                continue
            seen.add(key)
            findings.append({
                "name": m.group().strip(),
                "file": rel,
                "line": line,
                "check": "closed-sorry",
                "reason": reason,
                "decl": decl,
                "counted_as_done": decl is not None,
                "context": context_of(prose, m.start(), m.end()),
                "self_annotated": file_acknowledges,
            })
    return findings, suppressed


def check_stale_discharge(rel, prose, is_lean, dashboard_span, axiom_count,
                          live_base_names=frozenset()):
    """Check 3: stale "discharged against four axioms" narration (3a) and
    @dashboard blocks narrating live axioms in zero-axiom files (3b).
    3b is skipped when the block names an axiom that is live ELSEWHERE in
    the tree (a module may honestly discharge against another file's
    axiom, e.g. one parked in MathLibDebt.lean)."""
    findings = []
    suppressed = 0
    seen = set()
    file_acknowledges = any_match(DISCHARGE_SUPPRESS_RES, prose)

    def add(m, reason):
        nonlocal suppressed
        win = window_of(prose, m.start(), m.end())
        if any_match(DISCHARGE_SUPPRESS_RES, win):
            suppressed += 1
            return
        line = line_of(prose, m.start())
        key = (rel, line)
        if key in seen:
            return
        seen.add(key)
        findings.append({
            "name": " ".join(m.group().split()),
            "file": rel,
            "line": line,
            "check": "stale-discharge",
            "reason": reason,
            "context": context_of(prose, m.start(), m.end()),
            "self_annotated": file_acknowledges,
        })

    for m in DISCHARGE_PHRASE_RE.finditer(prose):
        add(m, "narrates a four-axiom discharge with no past-tense "
               "qualifier in the window")

    if is_lean and dashboard_span and axiom_count == 0:
        lo, hi = dashboard_span
        block = prose[lo:hi]
        block_names_live_axiom = any(
            m.group().split(".")[-1] in live_base_names
            for m in AXIOM_TOKEN_RE.finditer(block))
        if block_names_live_axiom:
            return findings, suppressed

        class _Shifted:  # adapter so add() sees file-level offsets
            def __init__(self, s, e, g):
                self._s, self._e, self._g = s, e, g

            def start(self):
                return self._s

            def end(self):
                return self._e

            def group(self):
                return self._g

        for rx in DASHBOARD_AXIOM_RES:
            for m in rx.finditer(block):
                add(_Shifted(lo + m.start(), lo + m.end(), m.group()),
                    "@dashboard block narrates a live axiom but the file "
                    "declares zero axioms")
    return findings, suppressed


# ------------------------------------------------------------------
# Main
# ------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(
        description="Detect modesty drift (stale under-claims) in PhysProof"
    )
    parser.add_argument("--json", action="store_true",
                        help="JSON output only (no stderr)")
    parser.add_argument("--summary", action="store_true",
                        help="Summary counts only")
    parser.add_argument("--root", type=str, default=None,
                        help="Override scan root (skips writing the "
                             "production report file; used by the "
                             "honesty-detector self-test harness)")
    parser.add_argument("--strict", action="store_true",
                        help="Exit 1 if any non-allowlisted finding remains")
    parser.add_argument("--self-test", action="store_true",
                        help="Check the live-axiom declaration regex against "
                             "its fixture rows (incl. the s917 string-literal "
                             "phantoms) and exit")
    args = parser.parse_args()

    if args.self_test:
        bad = _self_test()
        for line, want, got in bad:
            print(f"FAIL: {line!r}: expected {want!r}, got {got!r}")
        print(f"modesty-drift self-test: {len(_AXIOM_DECL_CASES) - len(bad)}/"
              f"{len(_AXIOM_DECL_CASES)} pass")
        sys.exit(1 if bad else 0)

    scan_root = os.path.abspath(args.root) if args.root else PROJECT_DIR
    skip_report_write = args.root is not None

    lean_files, doc_files = collect_files(scan_root)
    done_names, open_names = load_sorry_db(scan_root)
    allowlist = load_allowlist(scan_root)

    # Pass 1: parse Lean files -- live axioms, guards, per-file facts.
    live_base_names = set()
    guarded_names = set()
    lean_facts = {}  # rel -> (prose, file_has_sorry, dashboard_span, n_axioms)
    for rel in lean_files:
        text = read_text(os.path.join(scan_root, rel))
        if text is None:
            continue
        code, prose = split_lean(text)
        n_axioms = 0
        for dm in AXIOM_DECL_RE.finditer(code):
            name = dm.group(1).rstrip(":(")
            live_base_names.add(name.split(".")[-1])
            n_axioms += 1
        for dm in LEGACY_NAME_DECL_RE.finditer(code):
            live_base_names.add(dm.group(1).rstrip(":(").split(".")[-1])
        for gm in ASSERT_NO_SORRY_RE.finditer(code):
            guarded_names.add(gm.group(1))
            guarded_names.add(gm.group(1).split(".")[-1])
        dashboard_span = None
        dmatch = DASHBOARD_BLOCK_RE.search(text)
        if dmatch:
            close = text.find("-/", dmatch.end())
            if close > 0:
                dashboard_span = (dmatch.start(), close)
        lean_facts[rel] = (prose,
                           SORRY_TOKEN_RE.search(code) is not None,
                           dashboard_span, n_axioms)

    # Pass 2: run the checks.
    dead_axiom = []
    closed_sorry = []
    stale_discharge = []
    n_suppressed = 0

    for rel in lean_files:
        if rel not in lean_facts:
            continue
        prose, has_sorry, dash_span, n_ax = lean_facts[rel]
        f1, s1 = check_dead_axioms(rel, prose, live_base_names)
        f2, s2 = check_sorry_advertising(rel, prose, True, has_sorry,
                                         done_names, guarded_names, open_names)
        f3, s3 = check_stale_discharge(rel, prose, True, dash_span, n_ax,
                                       live_base_names)
        dead_axiom += f1
        closed_sorry += f2
        stale_discharge += f3
        n_suppressed += s1 + s2 + s3

    for rel in doc_files:
        text = read_text(os.path.join(scan_root, rel))
        if text is None:
            continue
        prose = normalize(text, rel)
        f1, s1 = check_dead_axioms(rel, prose, live_base_names)
        f2, s2 = check_sorry_advertising(rel, prose, False, False,
                                         done_names, guarded_names, open_names)
        f3, s3 = check_stale_discharge(rel, prose, False, None, None,
                                       live_base_names)
        dead_axiom += f1
        closed_sorry += f2
        stale_discharge += f3
        n_suppressed += s1 + s2 + s3

    # Allowlist pass (reason-required; matched findings are reported in
    # their own bucket, not silently dropped).
    allowlisted = []
    def apply_allowlist(findings):
        kept = []
        for f in findings:
            entry = is_allowlisted(f, allowlist)
            if entry:
                f["allowlist_reason"] = entry["reason"]
                allowlisted.append(f)
            else:
                kept.append(f)
        return kept

    dead_axiom = apply_allowlist(dead_axiom)
    closed_sorry = apply_allowlist(closed_sorry)
    stale_discharge = apply_allowlist(stale_discharge)

    total = len(dead_axiom) + len(closed_sorry) + len(stale_discharge)

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "dead_axiom_narration": dead_axiom,
        "closed_sorry_advertising": closed_sorry,
        "stale_discharge_narration": stale_discharge,
        "allowlisted": allowlisted,
        "stats": {
            "files_scanned": len(lean_facts) + len(doc_files),
            "lean_files": len(lean_facts),
            "doc_files": len(doc_files),
            "live_axioms": len(live_base_names),
            "dead_axiom_findings": len(dead_axiom),
            "closed_sorry_findings": len(closed_sorry),
            "stale_discharge_findings": len(stale_discharge),
            "total_findings": total,
            "suppressed_by_qualifier": n_suppressed,
            "allowlisted": len(allowlisted),
        },
    }

    if not skip_report_write:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)
            fh.write("\n")

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        eprint = lambda *a, **kw: print(*a, file=sys.stderr, **kw)
        eprint("=" * 64)
        eprint("MODESTY-DRIFT DETECTOR (stale under-claims)")
        eprint("=" * 64)
        eprint(f"Scanned {report['stats']['files_scanned']} files "
               f"({report['stats']['lean_files']} Lean prose, "
               f"{report['stats']['doc_files']} doc surfaces); "
               f"{report['stats']['live_axioms']} live axioms")
        eprint()
        if not args.summary:
            sections = [
                ("DEAD-AXIOM NARRATION", dead_axiom),
                ("CLOSED-SORRY ADVERTISING", closed_sorry),
                ("STALE DISCHARGE NARRATION", stale_discharge),
            ]
            for title, findings in sections:
                if not findings:
                    continue
                eprint(f"{title} ({len(findings)}):")
                eprint("-" * 64)
                for f in findings:
                    annot = " [self-annotated]" if f.get("self_annotated") \
                        else ""
                    eprint(f"  {f['name']}{annot}")
                    eprint(f"    {f['file']}:{f['line']}")
                    eprint(f"    ...{f['context']}...")
                    eprint()
            if allowlisted:
                eprint(f"ALLOWLISTED ({len(allowlisted)}):")
                eprint("-" * 64)
                for f in allowlisted:
                    eprint(f"  {f['name']}  {f['file']}:{f['line']}")
                    eprint(f"    reason: {f['allowlist_reason']}")
                eprint()
        if total == 0:
            eprint("No modesty drift detected.")
            eprint()
        eprint("=" * 64)
        eprint(f"SUMMARY: {len(dead_axiom)} dead-axiom, "
               f"{len(closed_sorry)} closed-sorry, "
               f"{len(stale_discharge)} stale-discharge "
               f"({n_suppressed} qualified mentions passed, "
               f"{len(allowlisted)} allowlisted)")
        if not skip_report_write:
            eprint(f"Report: {os.path.relpath(REPORT_PATH, PROJECT_DIR)}")
        eprint("=" * 64)

    if args.strict and total > 0:
        sys.exit(1)


if __name__ == "__main__":
    main()
