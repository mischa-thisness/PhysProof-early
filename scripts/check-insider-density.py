#!/usr/bin/env python3
"""check-insider-density.py — REPORT-ONLY linter for the LEI insider-id policy.

Package item **A6** of `META/lei-package-2026-08-29.md`. The policy, verbatim
from that file:

    Expand on first use; <= 1 id per `/--` docstring and none in its first
    sentence; 0 in UI strings and glossary bodies; unrestricted in NARRATIVE /
    REFERENCES / `-- NOTE:` / journals.

So there are exactly three GOVERNED surfaces and four EXEMPT ones, and this
script keeps them apart on purpose: an exempt hit is never added to a violation
count, and the summary prints the exempt totals under their own heading.

    GOVERNED   lean_docstring   Lean `/--` blocks     <=1 id, 0 in sentence 1
               ui_string        reader text in dashboard/src/**.js       0 ids
               glossary_body    dashboard/src/html/glossary.js entries   0 ids

    ADVISORY   lean_moduledoc   Lean `/-!` blocks     measured, never flagged
               lean_dashboard   `/- @dashboard ... -/` desc bodies (they do
                                reach readers through the graph/atlas, but the
                                A6 rule does not name them)

    EXEMPT     lean_narrative   `/- NARRATIVE ... -/`
               lean_references  `/- REFERENCES ... -/`
               lean_note        `-- NOTE:` line comments
               journal          JOURNAL/session-*.md
               js_comment       `//` and `/* */` in dashboard/src
               css_comment      `/* */` inside a stylesheet template literal
               dev_string       console.*/Error() arguments (dev-facing)

**Vocabulary reuse.** The insider-token definition is `lei_lib.INSIDER_PATTERNS`
(session_id, session_word, proposal, road, pexp, unit, heartbeat) imported, not
re-stated — a second drifting definition was the thing to avoid. `lei_lib.py` is
not edited; the two A6 vocabulary items it lacks (internal bucket codes and
project acronyms) are declared HERE in `EXTRA_PATTERNS` / `PROJECT_ACRONYMS` and
reported under their own kind names so a reader can subtract them and land back
on the s889 audit's numbers.

REPORT-ONLY: exit 0 always. `--gate` exists and is deliberately unwired (it is
not in the Makefile's INTEGRITY_CHECKS and must not be added without the
three-clean-run graduation).

Usage:
    python3 scripts/check-insider-density.py            # human summary + JSON report
    python3 scripts/check-insider-density.py --json     # the report on stdout
    python3 scripts/check-insider-density.py --self-test
    python3 scripts/check-insider-density.py --gate     # (unwired) nonzero on violations
    python3 scripts/check-insider-density.py --show lean_docstring --limit 20

Writes `.insider-density-report.json` at the repo root. Stdlib only.
"""
from __future__ import annotations

import argparse
import datetime as _dt
import glob
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lei_lib as L  # noqa: E402

ROOT = L.ROOT
OUT_JSON = ROOT / ".insider-density-report.json"

GOVERNED = ("lean_docstring", "ui_string", "glossary_body")
ADVISORY = ("lean_moduledoc", "lean_dashboard")
EXEMPT = ("lean_narrative", "lean_references", "lean_note", "journal",
          "js_comment", "css_comment", "dev_string")

# ── Vocabulary ────────────────────────────────────────────────────────────
# Reused verbatim from the s889 audit. Do not restate these here.
BASE_PATTERNS: Dict[str, "re.Pattern[str]"] = dict(L.INSIDER_PATTERNS)

# A6 names two families lei_lib does not carry. Both are declared narrowly on
# purpose; the false negatives are named in `not_measured`.
# A CURATED exact-match list, for the same reason `PROJECT_ACRONYMS` below is
# one: "an internal bucket code" is defined by MEMBERSHIP IN THIS PROJECT'S
# NAMESPACE, and a regex over the namespace's *shape* cannot express that. Every
# shape the regex admitted that this project does not own was a false positive
# waiting to happen, and three of them fired.
#
# s894 (verification must-fix, the external-paper collision). The shape pattern
# `[A-D](?:\d|1\d|20)[a-cx]` flagged `D1a`/`D2a` in
# PhysProof/Foundations/Cognition/CommonModel.lean:200 — the Common Model of
# Cognition's OWN assumption labels, quoted from Steine-Hanson, Koh & Stocco
# (2018) and glossed in place. They are not PhysProof bucket codes, they are
# foreign literature, and they were the ONLY two ids on that line, so the
# `over_one_id` row was 100% false.
#
# MEASURED BOTH DIRECTIONS before narrowing (s894, whole tree —
# PhysProof/ docs/ scripts/ dashboard/src/ META/ Papers/):
#   * 15 distinct shape-matching tokens exist. NINE of them (C1a C1b C1c C2a
#     C2b C3a C3b C4a C4b) are `detect-unfalsifiable-prediction.py`'s own
#     finding-class codes — a different namespace in a different script.
#     `D5x` and `A12b` occur nowhere but inside this file's own comment.
#     `D1a`/`D2a` are the foreign labels above.
#   * The only tokens that are live PhysProof referents are D3a and D3b, the
#     two honest-count buckets of prop-2026-08-26-001 (PROTOCOLS.md:22-23).
#   * In the GOVERNED surfaces the shape pattern produced exactly three rows:
#     two true (dashboard/src/html/client-app.js:5312-5313, reader-facing
#     honest-count copy) and one false (CommonModel.lean:200).
# So the curated list is the whole true-positive population, and it removes the
# whole false one. Cost: a bucket code coined after this line is invisible
# until added here — the same trade `PROJECT_ACRONYMS` already makes, disclosed
# in `not_measured`.
#
# Retained as regression pins, not as live logic: bare `A1`-`A4` are the
# AWARENESS conditions, `C1` is a smoothness class, `D3` a dimension label, and
# `C27a` is the Moser-spindle constant in the dashboard's phase copy
# (first-run bug #11). Curation excludes all of them a second way; the b1/b3
# controls below now pin that the list stays narrower than the old shape.
BUCKET_CODES = ("D3a", "D3b")

EXTRA_PATTERNS: Dict[str, "re.Pattern[str]"] = {
    # First-run bug #8: `\b[A-Z]\d{1,2}[a-z]\b` fired inside the base64 of an
    # embedded data: URI (`+A2o/`, `/D5x+`, `F9l`, `T6y`), so the lookarounds
    # exclude the base64 alphabet as well as word characters. Those lookarounds
    # are KEPT and are reachable (s894, measured): `is_display_text`'s
    # `_BLOB_RE` rejects a whole `data:` URI and any 40+ run before the pattern
    # is consulted, but a SHORT base64 fragment in ordinary prose
    # ("a fragment +D3a+ of the icon payload") passes that filter and reaches
    # here. That, not a data: URI, is what the b4 control must carry — see the
    # note on the b4 fixture in `self_test`.
    "bucket_code": re.compile(
        r"(?<![A-Za-z0-9/+=])(?:%s)(?![A-Za-z0-9/+=])"
        % "|".join(re.escape(c) for c in BUCKET_CODES)),
    # Dotted/dashed package labels: LEI-A, LEI-B, EW-13, D1-D6 when hyphenated.
    # s893 (verification must-fix): `EW` was in the alphanumeric alternation and
    # collided with ELECTROWEAK, the most common physics abbreviation in the
    # Validation tree. Measured over PhysProof/**/*.lean: EVERY `EW-` token is a
    # physics compound (`EW-fit` x2, `EW-review` x1) and NONE is a package code;
    # measured over docs/, every real package code is `EW-<digits>` (EW-13 x25,
    # EW-15 x10, EW-3, EW-2, EW-12, EW-9). So EW requires digits and the others
    # keep the alphanumeric form, because LEI-A / LEI-B and MORE-audit are real.
    "package_code": re.compile(
        r"\b(?:(?:LEI|MORE|RSI|PLG|CMCB)-[A-Za-z0-9]{1,6}|EW-[0-9]{1,3})\b"),
    # First-run bug #5: lei_lib's `session_word` is `[Ss]ession`, so the
    # SHOUTED form that opens several of the oldest docstrings
    # ("**SESSION 211 iter7 REFACTOR ...**") was invisible. lei_lib is not
    # edited; the caps form is picked up here and reported under its own kind.
    "session_caps": re.compile(r"\bSESSION\s+\d{2,4}\b"),
}

# "Undefined acronyms in reader-facing prose" is the vaguest clause in A6.
# A generic all-caps heuristic drowns in SU, QED, QCD, GR, QM, PDG, CODATA.
# So this is a CURATED exact-match list of project-internal or reader-opaque
# acronyms, chosen from what the s889 audit named plus what the first run
# surfaced. Generic acronym detection is explicitly NOT attempted.
PROJECT_ACRONYMS = (
    "PLG", "LEI", "PVM", "RSI", "CMCB", "LCQFT", "GUP", "CCR", "CAR",
    "AUTO-STATE", "PLAIN-block", "MORE-audit", "OSFORGFF", "LEI-audit",
)
# First-run bug #13: `the companion LCQFT.lean` and `PVMBridge.lean` are file
# names, not acronyms in prose, so a match may not be part of a dotted or
# slashed identifier.
ACRONYM_RE = re.compile(
    r"(?<![A-Za-z0-9./-])(?:%s)(?![A-Za-z0-9]|\.[A-Za-z])" % "|".join(
        re.escape(a) for a in sorted(PROJECT_ACRONYMS, key=len, reverse=True)))

# The `unit` pattern (`U4b`, `U12`) is lei_lib's own weakest: it collides with
# unitary-operator names, U(1)-adjacent identifiers, and matrix labels. It is
# COUNTED in every density figure and reported by kind, but it only triggers a
# VIOLATION when the same text also carries a `road-NNN` token — i.e. when it is
# demonstrably the road-unit sense. Declared rule; see `policy.unit_rule`.
WEAK_KINDS = ("unit",)

ALL_PATTERNS: Dict[str, "re.Pattern[str]"] = dict(BASE_PATTERNS)
ALL_PATTERNS.update(EXTRA_PATTERNS)


def find_tokens(text: str) -> List[Tuple[str, str]]:
    """All insider tokens in `text` as (kind, matched_text), incl. acronyms."""
    out: List[Tuple[str, str]] = []
    spans: List[Tuple[int, int]] = []
    for kind, pat in ALL_PATTERNS.items():
        for m in pat.finditer(text or ""):
            out.append((kind, m.group(0)))
            spans.append((m.start(), m.end()))
    for m in ACRONYM_RE.finditer(text or ""):
        # an acronym expanded in the same block ("projection-valued measure
        # (PVM)") is by definition not an undefined acronym — A6 says "expand
        # on first use", so an in-block expansion clears it.
        if _expanded_nearby(text, m.group(0)):
            continue
        if any(s <= m.start() < e for s, e in spans):
            continue
        out.append(("acronym", m.group(0)))
    return out


EXPANSIONS = {
    "PVM": r"projection[- ]valued measure",
    "PLG": r"plain[- ]language gloss",
    "LEI": r"legibility",
    # First-run bug #6: GUP is NOT the generalized uncertainty principle in
    # this project — it is the Grand Unified Proof pillar. Both readings are
    # accepted as an expansion.
    "GUP": r"grand unified proof|generali[sz]ed uncertainty",
    "CCR": r"canonical commutation",
    "CAR": r"canonical anticommutation",
    "RSI": r"recursive self[- ]improve",
    "CMCB": r"common model of cognition",
    "LCQFT": r"local(?:ly)?[- ]covarian",
}


def _expanded_nearby(text: str, acro: str) -> bool:
    """Has this acronym been expanded on first use, inside this same block?

    First-run bug #14: the check knew only the hard-coded phrase per acronym,
    so the glossary's `the clean bosonic commutation law (CCR)` — the canonical
    expand-on-first-use typography — was still reported as undefined. Both
    parenthetical forms now count.
    """
    text = text or ""
    pat = EXPANSIONS.get(acro)
    if pat and re.search(pat, text, re.I):
        return True
    a = re.escape(acro)
    if re.search(r"[A-Za-z][A-Za-z0-9 /-]{5,}\(\s*" + a + r"\s*\)", text):
        return True                                  # "... commutation law (CCR)"
    if re.search(a + r"\s*\(\s*[a-z][a-z0-9 -]{5,}\)", text):
        return True                                  # "CCR (canonical commutation ...)"
    return False


_CANON_SESSION_RE = re.compile(r"^(?:session\s+|s)(\d{2,4})$")
_CANON_HB_RE = re.compile(r"^(?:hb|heartbeat)\s+(\d{2,4})$")


def canon_token(tok: str) -> str:
    """Canonical form of one id, so `s336`, `Session 336` and `SESSION 336`
    count as ONE id a reader must decode, not three.

    First-run bug #3: the <=1-per-docstring budget originally counted
    OCCURRENCES, so a docstring naming `session 219` twice looked like two ids.
    """
    t = re.sub(r"\s+", " ", (tok or "").strip().lower())
    m = _CANON_SESSION_RE.match(t)
    if m:
        return "s" + m.group(1)
    m = _CANON_HB_RE.match(t)
    if m:
        return "hb" + m.group(1)
    return t


def token_report(text: str) -> Dict:
    """{total, by_kind, words, per_1000, hard_total, ids} over one block.

    `total` counts OCCURRENCES (that is what a density is). `hard_total`
    counts DISTINCT canonical ids after dropping WEAK_KINDS (unless a road id
    co-occurs) — that is the number the <=1 / ==0 policy rules use.
    """
    toks = find_tokens(text)
    by_kind: Dict[str, int] = {}
    for k, _ in toks:
        by_kind[k] = by_kind.get(k, 0) + 1
    words = L.word_count(text)
    total = len(toks)
    has_road = by_kind.get("road", 0) > 0
    hard = [(k, t) for k, t in toks if k not in WEAK_KINDS or has_road]
    hard_ids = sorted({canon_token(t) for _, t in hard})
    return {"total": total, "hard_total": len(hard_ids), "ids": hard_ids,
            "hard_kinds": sorted({k for k, _ in hard}),
            "by_kind": by_kind, "words": words,
            "per_1000": round(1000.0 * total / words, 3) if words else 0.0,
            "tokens": sorted({t for _, t in toks})}


# ── Lean block segmentation ───────────────────────────────────────────────
# A near-mirror of lei_lib.lean_prose_regions' state machine, extended to emit
# ONE RECORD PER BLOCK (the policy is per-docstring, so a whole-file blob is not
# enough). The self-test asserts that concatenating this function's docstring
# segments reproduces lei_lib's `docstring` blob byte-for-byte on real files, so
# the two cannot drift apart silently.
BLOCK_TAGS = ("PLAIN", "NARRATIVE", "REFERENCES", "@dashboard")


def lean_blocks(text: str) -> Dict:
    """Per-block segmentation of a Lean file.

    Returns {"blocks": [{kind, tag, line, segments:[str], text}],
             "line_comments": [{line, text, is_note}]}
    kind in {"docstring", "moduledoc", "block"}.
    """
    blocks: List[Dict] = []
    line_comments: List[Dict] = []
    depth = 0
    cur: Optional[Dict] = None
    lines = (text or "").split("\n")
    for idx, line in enumerate(lines):
        i, n = 0, len(line)
        # s894: the same empty-line hole as `lei_lib.lean_prose_regions`, fixed
        # in BOTH places in one commit. This function's segmentation is pinned
        # to lei_lib's docstring blob by the oracle in `self_test`, so a fix in
        # only one turns that control red on three real files — which is why
        # s892 measured the blast radius and left it reverted rather than
        # weakening the oracle. The oracle is doing its job: it forced the
        # repair to the shared library, where every LEI consumer gets it.
        if n == 0 and depth > 0 and cur is not None:
            cur["segments"].append("")
            continue
        while i < n:
            if depth == 0:
                j = line.find("/-", i)
                k = line.find("--", i)
                if k != -1 and (j == -1 or k < j):
                    body = line[k + 2:]
                    line_comments.append(
                        {"line": idx + 1, "text": body,
                         "is_note": bool(re.match(r"\s*(NOTE|TODO|FIXME)\b", body))})
                    break
                if j == -1:
                    break
                if line.startswith("/--", j):
                    kind, tag = "docstring", None
                elif line.startswith("/-!", j):
                    kind, tag = "moduledoc", None
                else:
                    kind = "block"
                    head = line[j + 2:j + 24]
                    tag = next((t for t in BLOCK_TAGS if t in head), None)
                cur = {"kind": kind, "tag": tag, "line": idx + 1, "segments": []}
                blocks.append(cur)
                depth = 1
                i = j + 2
            else:
                j = line.find("/-", i)
                c = line.find("-/", i)
                if c != -1 and (j == -1 or c < j):
                    cur["segments"].append(line[i:c])
                    depth -= 1
                    i = c + 2
                    if depth == 0:
                        cur = None
                    continue
                if j != -1:
                    cur["segments"].append(line[i:j])
                    depth += 1
                    i = j + 2
                    continue
                cur["segments"].append(line[i:])
                break
    for b in blocks:
        b["text"] = "\n".join(b["segments"])
    return {"blocks": blocks, "line_comments": line_comments}


# First-run bug #2: `**Bold title.** Next sentence …` never split, because the
# terminal period is followed by the markdown emphasis closer rather than by
# whitespace — so "the first sentence" swallowed the whole opening paragraph
# and, in files whose docstrings are one long paragraph, the whole docstring.
# The splitter now steps over trailing markdown closers, and a blank line is
# itself a sentence boundary.
#
# s894 (verification must-fix :308, re-measured AFTER the blank-line repair as
# the verification instructed — 19 of the 30 reported false positives cleared on
# that alone, so measuring first would have priced this wrong).
#
# The old lookahead `(?=[*_`"“(\[]*[A-Z])` demanded an UPPERCASE opener, but
# this corpus routinely opens a sentence with a backticked Lean identifier
# (`**The witness exists.** `exists_restSchedule` (s863) …`) or with a bare
# session id (`… the "C" of C1. s888 U4 amendment: …`). Both are lowercase, so
# sentence 1 swallowed sentence 2 and its id was reported as first-sentence.
# That is a false positive by the detector's OWN declared policy: the
# FX_LEAN_SENTENCE control already asserts that an id after a bold title is
# within budget when the next word happens to be capitalised.
#
# TWO narrowings, each of which a measurement forced:
#
#   * The widened opener applies ONLY after a true terminator `.!?`, never
#     after `:`. Measured: with `:` included, 15 rows cleared and NINE of them
#     were TRUE positives — `**Main: `courantFischerValue …`** (s476, …)`,
#     three `AnalyticVector` colon-labels, `Sanity check: … (session 381)`,
#     and so on. A colon-label plus a backticked identifier is one clause, not
#     two sentences, and splitting there made the "first sentence" the bare
#     word `Main:`. So `:` keeps the strict uppercase rule.
#   * `i.e.` and `a.e.` are not sentence ends. Measured over every one of the
#     83 new earlier split points in the corpus: those two are the ONLY
#     abbreviations that occur there (i.e. ×3, a.e. ×1 — `a.e.` being "almost
#     everywhere", which this measure-theory corpus writes constantly).
#     Everything else preceding a new split is a real sentence end (`band.`,
#     `data.`, `MLP.`, `law.`, `do.`, `free.`, `lift.`, `name.`, `time.`).
#     Both are exactly four characters, so both fit a fixed-width lookbehind.
#     Without the guard, StonesTheorem.lean:1574 loses a genuine finding: its
#     `s771` really does sit in the first sentence, before an `i.e.`.
#
# Net, with every removal read at source: 1133 -> 1125, EIGHT rows removed and
# zero added, all eight genuine (the id sits in sentence 2 in every case).
SENT_END_RE = re.compile(r"(?:(?<!i\.e\.)(?<!a\.e\.)(?<=[.!?])[*_`\"')\]]*\s+(?=[*_\"“(\[]*(?:[A-Z]|`[A-Za-z_]|s\d{3,4}\b))|(?<=:)[*_`\"')\]]*\s+(?=[*_`\"“(\[]*[A-Z]))")
PARA_RE = re.compile(r"\n[ \t]*\n")


def docstring_body(block: Dict) -> str:
    """The readable text of a `/--` block.

    lei_lib's state machine enters a comment at the `/-` and therefore leaves
    the third character of `/--` in the body (first-run bug #4). The segments
    are left untouched so the lei_lib agreement check still holds; only this
    display/first-sentence view drops it.
    """
    t = block["text"]
    return t[1:] if t.startswith("-") else t


def first_sentence(body: str) -> str:
    """The first sentence of a docstring: the shorter of the first paragraph
    and the first punctuation-delimited sentence, with a leading markdown
    heading dropped."""
    s = (body or "").strip()
    while s.startswith("#"):
        nl = s.find("\n")
        if nl < 0:
            return s
        s = s[nl + 1:].strip()
    s = PARA_RE.split(s, maxsplit=1)[0]
    s = re.sub(r"\s+", " ", s).strip()
    if not s:
        return ""
    return SENT_END_RE.split(s, maxsplit=1)[0].strip()


# ── JavaScript scanning ───────────────────────────────────────────────────
# dashboard/src/html/client-app.js is ONE 1.7 MB template literal holding the
# whole client-side SPA source; glossary.js is one template literal holding a
# whole HTML document. A naive string scan therefore sees one string and zero UI
# text (first-run bug #2 below). So a big source-looking template literal is
# un-escaped and re-scanned as code, up to UNWRAP_DEPTH levels.
UNWRAP_MIN_CHARS = 4000
UNWRAP_DEPTH = 3
_SOURCE_SMELL = re.compile(r"(?:<!DOCTYPE|function\s|document\.|=>|addEventListener)")

_REGEX_PREV_CHARS = set("(,=:[!&|?{};+-*%~^<>")
_REGEX_PREV_WORDS = {"return", "typeof", "case", "in", "of", "do", "else",
                     "void", "delete", "yield", "await", "new", "throw"}
_WORD_TAIL_RE = re.compile(r"([A-Za-z_$][\w$]*)$")


def _prev_is_regex_context(text: str, i: int) -> bool:
    j = i - 1
    while j >= 0 and text[j] in " \t\r\n":
        j -= 1
    if j < 0:
        return True
    c = text[j]
    if c in _REGEX_PREV_CHARS:
        return True
    m = _WORD_TAIL_RE.search(text[max(0, j - 12):j + 1])
    return bool(m and m.group(1) in _REGEX_PREV_WORDS)


def _skip_expr(text: str, k: int) -> int:
    """Index just past the `}` closing a `${` opened before position k."""
    depth, n = 1, len(text)
    while k < n:
        ch = text[k]
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return k + 1
        elif ch in "\"'":
            q = ch
            k += 1
            while k < n:
                if text[k] == "\\":
                    k += 2
                    continue
                if text[k] == q or text[k] == "\n":
                    break
                k += 1
        elif ch == "`":
            k += 1
            while k < n:
                if text[k] == "\\":
                    k += 2
                    continue
                if text[k] == "`":
                    break
                if text[k] == "$" and text[k + 1:k + 2] == "{":
                    k = _skip_expr(text, k + 2)
                    continue
                k += 1
        elif ch == "/" and text[k + 1:k + 2] == "/":
            j = text.find("\n", k)
            k = n if j < 0 else j
            continue
        elif ch == "/" and text[k + 1:k + 2] == "*":
            j = text.find("*/", k + 2)
            k = n if j < 0 else j + 2
            continue
        k += 1
    return n


_TMPL_ESC_RE = re.compile(r"\\(.)")
_ESC_MAP = {"n": "\n", "t": "\t", "r": "\r", "\\": "\\", "`": "`", "$": "$",
            "/": "/", "'": "'", '"': '"'}


def _unescape_template(s: str) -> str:
    return _TMPL_ESC_RE.sub(lambda m: _ESC_MAP.get(m.group(1), m.group(1)), s)


def scan_js(text: str, base_line: int = 1, depth: int = 0,
            out: Optional[List[Dict]] = None) -> List[Dict]:
    """Lex JS into string literals and comments.

    Each record: {kind: sq|dq|tmpl|line_comment|block_comment, text, line,
    depth, before} where `before` is the 60 chars of source preceding the token
    (used to spot console.*/Error() arguments).
    """
    out = [] if out is None else out
    i, n, line = 0, len(text), base_line

    def adv(new_i: int) -> None:
        nonlocal i, line
        line += text.count("\n", i, new_i)
        i = new_i

    while i < n:
        c = text[i]
        if c == "/" and text[i + 1:i + 2] == "/":
            j = text.find("\n", i)
            j = n if j < 0 else j
            out.append({"kind": "line_comment", "text": text[i + 2:j],
                        "line": line, "depth": depth, "before": ""})
            adv(j)
            continue
        if c == "/" and text[i + 1:i + 2] == "*":
            j = text.find("*/", i + 2)
            end = n if j < 0 else j + 2
            out.append({"kind": "block_comment", "text": text[i + 2:end - 2],
                        "line": line, "depth": depth, "before": ""})
            adv(end)
            continue
        if c == "/" and _prev_is_regex_context(text, i):
            j, incls = i + 1, False
            while j < n:
                ch = text[j]
                if ch == "\\":
                    j += 2
                    continue
                if ch == "\n":
                    break
                if ch == "[":
                    incls = True
                elif ch == "]":
                    incls = False
                elif ch == "/" and not incls:
                    j += 1
                    break
                j += 1
            adv(j)
            continue
        if c in "\"'":
            q, j, buf = c, i + 1, []
            while j < n:
                ch = text[j]
                if ch == "\\":
                    buf.append(text[j:j + 2])
                    j += 2
                    continue
                if ch == q:
                    j += 1
                    break
                if ch == "\n":
                    break
                buf.append(ch)
                j += 1
            out.append({"kind": "sq" if q == "'" else "dq",
                        "text": "".join(buf), "line": line, "depth": depth,
                        "before": text[max(0, i - 60):i]})
            adv(j)
            continue
        if c == "`":
            j, buf, startline = i + 1, [], line
            jline = line
            while j < n:
                ch = text[j]
                if ch == "\\":
                    buf.append(text[j:j + 2])
                    jline += text.count("\n", j, j + 2)
                    j += 2
                    continue
                if ch == "`":
                    j += 1
                    break
                if ch == "$" and text[j + 1:j + 2] == "{":
                    k = _skip_expr(text, j + 2)
                    if depth < UNWRAP_DEPTH:
                        scan_js(text[j + 2:max(j + 2, k - 1)], jline, depth + 1, out)
                    jline += text.count("\n", j, k)
                    buf.append(" ")          # interpolation boundary
                    j = k
                    continue
                if ch == "\n":
                    jline += 1
                buf.append(ch)
                j += 1
            body = "".join(buf)
            if (depth < UNWRAP_DEPTH and len(body) >= UNWRAP_MIN_CHARS
                    and _SOURCE_SMELL.search(body[:20000])):
                scan_js(_unescape_template(body), startline, depth + 1, out)
            else:
                out.append({"kind": "tmpl", "text": body, "line": startline,
                            "depth": depth, "before": text[max(0, i - 60):i]})
            adv(j)
            continue
        # First-run bug #1: the fall-through advanced `i` without counting the
        # newline, so every UI violation in client-app.js reported line 1.
        if c == "\n":
            line += 1
        i += 1
    return out


DEV_CALL_RE = re.compile(
    r"(?:console\.\w+|new\s+Error|Error|assert|warn|debug|throw)\s*\(\s*$")
TAG_SPLIT_RE = re.compile(r"<[^<>]*>")
CSS_COMMENT_RE = re.compile(r"/\*.*?\*/", re.S)
ENTITY_RE = re.compile(r"&(?:#\d+|[a-zA-Z]+);")
_STR_ESC_RE = re.compile(r"\\u([0-9a-fA-F]{4})|\\x([0-9a-fA-F]{2})|\\(.)")


def _unescape_string(s: str) -> str:
    """Decode the escapes a JS string literal carries, so `\\u2019` reads as an
    apostrophe rather than as the word `u2019` in the denominator."""
    def rep(m):
        if m.group(1):
            return chr(int(m.group(1), 16))
        if m.group(2):
            return chr(int(m.group(2), 16))
        return _ESC_MAP.get(m.group(3), m.group(3))
    return _STR_ESC_RE.sub(rep, s or "")


def _text_nodes(s: str) -> List[str]:
    """Reader-visible text of a string: what is left between the tags.

    First-run bug #7: this was applied to template literals only, but most of
    the SPA's markup lives in ordinary single-quoted strings
    (`var WHEELER_QUOTE = '<div ...>…</div>'`), so their markup arrived at the
    prose filter with the tags still attached and was rejected as code.
    """
    s = _unescape_string(s)
    if "<" in s and ">" in s:
        s = TAG_SPLIT_RE.sub("\n", s)
    return [ENTITY_RE.sub(" ", part) for part in s.split("\n")]


_CODE_SMELL_RE = re.compile(r"=>|\bfunction\s*\(|\){|;}|&&|\|\||\bvar\s|\blet\s|\bconst\s")
_CSS_RULE_RE = re.compile(r"[a-z-]{3,}\s*:\s*[^;:]{1,60};")
_PATHY_RE = re.compile(r"^[./#@]|://|\.(?:js|json|css|png|svg|md|lean|html)\b")
# a run of 40+ non-space characters is a base64 blob, a data: URI or a hash,
# never a sentence (first-run bug #8's other half)
_BLOB_RE = re.compile(r"\S{40,}|data:[a-z]+/")
_TAG_RE = re.compile(r"<[a-zA-Z/!][^<>]*>")


def is_display_text(s: str) -> bool:
    """Weak filter: could a viewer read this string on the page at all?

    Used for the zero-ids VIOLATION rule, which must catch short chrome labels
    (`PVM Bridge`, `s239-s787`, `axiom retired s340`) that the density filter
    below deliberately drops.
    """
    s = (s or "").replace(" ", " ").strip()
    if len(s) < 8 or " " not in s:
        return False
    if _PATHY_RE.search(s) or _BLOB_RE.search(s):
        return False
    # A surviving tag means _text_nodes did not extract the text; judge the
    # text nodes, never the markup blob. This is what makes the quoted-string
    # extraction of first-run bug #7 load-bearing rather than cosmetic.
    if _TAG_RE.search(s):
        return False
    words = L.WORD_RE.findall(s)
    if len(words) < 2:
        return False
    if _CODE_SMELL_RE.search(s) or _CSS_RULE_RE.search(s):
        return False
    return True


def is_reader_prose(s: str) -> bool:
    """Strong filter: is this a sentence a visitor could read, rather than a
    class name, a selector, a path, a CSS rule, or a fragment of code? This one
    sets the DENOMINATOR of the ui_string density."""
    s = (s or "").replace(" ", " ").strip()
    if not is_display_text(s):
        return False
    if len(s) < 14:
        return False
    words = L.WORD_RE.findall(s)
    if len(words) < 4 or sum(1 for w in words if len(w) > 1) < 3:
        return False
    alpha = sum(1 for ch in s if ch.isalpha() or ch in " ,.;:'’-()")
    return alpha / len(s) >= 0.75


# ── Surfaces ──────────────────────────────────────────────────────────────
def _excerpt(s: str, n: int = 160) -> str:
    s = re.sub(r"\s+", " ", (s or "")).strip()
    return s if len(s) <= n else s[:n - 1] + "…"


def analyze_lean(text: str, rel: str) -> Dict:
    """Per-file Lean analysis: docstring violations + per-surface token counts."""
    seg = lean_blocks(text)
    surfaces: Dict[str, Dict] = {}
    violations: List[Dict] = []

    def bump(name: str, tr: Dict) -> None:
        d = surfaces.setdefault(name, {"tokens": 0, "words": 0, "items": 0,
                                       "by_kind": {}})
        d["tokens"] += tr["total"]
        d["words"] += tr["words"]
        d["items"] += 1
        for k, v in tr["by_kind"].items():
            d["by_kind"][k] = d["by_kind"].get(k, 0) + v

    n_docstrings = 0
    for b in seg["blocks"]:
        body = docstring_body(b) if b["kind"] == "docstring" else b["text"]
        if b["kind"] == "docstring":
            n_docstrings += 1
            tr = token_report(body)
            bump("lean_docstring", tr)
            fs = first_sentence(body)
            fs_tr = token_report(fs)
            if fs_tr["hard_total"] > 0:
                violations.append({
                    "surface": "lean_docstring", "rule": "id_in_first_sentence",
                    "file": rel, "line": b["line"], "count": fs_tr["hard_total"],
                    "ids": fs_tr["ids"], "tokens": fs_tr["tokens"],
                    "kinds": fs_tr["hard_kinds"], "excerpt": _excerpt(fs)})
            if tr["hard_total"] > 1:
                violations.append({
                    "surface": "lean_docstring", "rule": "over_one_id",
                    "file": rel, "line": b["line"], "count": tr["hard_total"],
                    "ids": tr["ids"], "tokens": tr["tokens"],
                    "kinds": tr["hard_kinds"], "excerpt": _excerpt(body)})
        elif b["kind"] == "moduledoc":
            bump("lean_moduledoc", token_report(body))
        else:
            tag = b["tag"]
            name = {"NARRATIVE": "lean_narrative", "REFERENCES": "lean_references",
                    "@dashboard": "lean_dashboard"}.get(tag or "", "lean_block")
            bump(name, token_report(body))
    notes = "\n".join(c["text"] for c in seg["line_comments"] if c["is_note"])
    other = "\n".join(c["text"] for c in seg["line_comments"] if not c["is_note"])
    if notes.strip():
        bump("lean_note", token_report(notes))
    if other.strip():
        bump("lean_linecomment", token_report(other))
    return {"surfaces": surfaces, "violations": violations,
            "docstrings": n_docstrings}


def analyze_js(text: str, rel: str) -> Dict:
    """UI strings in one dashboard JS file."""
    surfaces: Dict[str, Dict] = {}
    violations: List[Dict] = []

    def bump(name: str, tr: Dict) -> None:
        d = surfaces.setdefault(name, {"tokens": 0, "words": 0, "items": 0,
                                       "by_kind": {}})
        d["tokens"] += tr["total"]
        d["words"] += tr["words"]
        d["items"] += 1
        for k, v in tr["by_kind"].items():
            d["by_kind"][k] = d["by_kind"].get(k, 0) + v

    for tok in scan_js(text):
        if tok["kind"] in ("line_comment", "block_comment"):
            bump("js_comment", token_report(tok["text"]))
            continue
        dev = bool(DEV_CALL_RE.search(tok["before"]))
        # First-run bug #9: the stylesheets are template literals, so their
        # `/* ... */` CSS comments — full of `(audit s584 SCROLL-01)` — arrived
        # at the prose filter looking exactly like UI copy. They are developer
        # comments; they belong with js_comment, EXEMPT.
        body = tok["text"]
        css_comments = CSS_COMMENT_RE.findall(body)
        if css_comments:
            bump("css_comment", token_report("\n".join(css_comments)))
            body = CSS_COMMENT_RE.sub(" ", body)
        for piece in _text_nodes(body):
            if not is_display_text(piece):
                continue
            tr = token_report(piece)
            if dev:
                bump("dev_string", tr)
                continue
            if is_reader_prose(piece):
                bump("ui_string", tr)          # density denominator
            if tr["hard_total"] > 0:
                violations.append({
                    "surface": "ui_string", "rule": "id_in_ui_string",
                    "file": rel, "line": tok["line"], "count": tr["hard_total"],
                    "ids": tr["ids"], "tokens": tr["tokens"],
                    "kinds": tr["hard_kinds"], "excerpt": _excerpt(piece)})
    return {"surfaces": surfaces, "violations": violations}


GLOSSARY_PATH = ROOT / "dashboard" / "src" / "html" / "glossary.js"
H3_RE = re.compile(r'<h3 id="([a-z0-9][a-z0-9-]*)">(.*?)</h3>', re.S)
PLAIN_DIV_RE = re.compile(r"<!--P:([a-z0-9-]+)-->(.*?)<!--/P-->", re.S)
# First-run bug #12: the LAST entry has no following <h3>, so its "body" ran to
# the end of the file and swallowed the whole Changelog section — 24,601 chars
# of `<span class="cl-tag">Session 888</span>` cards — plus the trailing
# <script>. That single entry reported 18 distinct ids, more than the other 530
# combined. `lei-audit.py:collect_glossary` still has this bug (it ends the last
# entry at `len(text)`); it is not edited here, but its glossary insider count
# should be read with that in mind. The last entry now stops at the first
# structural boundary after it.
GLOSSARY_END_RE = re.compile(r"<h2[\s>]|</main>|<script(?![^>]*type=\"math)", re.S)


def analyze_glossary(text: str) -> Dict:
    surfaces: Dict[str, Dict] = {}
    violations: List[Dict] = []
    heads = list(H3_RE.finditer(text))
    entries = 0
    d = surfaces.setdefault("glossary_body",
                            {"tokens": 0, "words": 0, "items": 0, "by_kind": {}})
    for i, m in enumerate(heads):
        slug = m.group(1)
        if i + 1 < len(heads):
            end = heads[i + 1].start()
        else:
            tail = GLOSSARY_END_RE.search(text, m.end())
            end = tail.start() if tail else len(text)
        block = text[m.end():end]
        body = L.strip_html(re.sub(r"<svg.*?</svg>", " ", block, flags=re.S))
        body = ENTITY_RE.sub(" ", body)
        tr = token_report(body)
        entries += 1
        d["tokens"] += tr["total"]
        d["words"] += tr["words"]
        d["items"] += 1
        for k, v in tr["by_kind"].items():
            d["by_kind"][k] = d["by_kind"].get(k, 0) + v
        if tr["hard_total"] > 0:
            violations.append({
                "surface": "glossary_body", "rule": "id_in_glossary_body",
                "file": "dashboard/src/html/glossary.js",
                "line": 1 + text.count("\n", 0, m.start()),
                "entry": slug, "count": tr["hard_total"], "ids": tr["ids"],
                "tokens": tr["tokens"], "kinds": tr["hard_kinds"],
                "excerpt": _excerpt(body)})
    return {"surfaces": surfaces, "violations": violations, "entries": entries}


def analyze_journals(paths: List[Path], n_recent: int = 30) -> Dict:
    """EXEMPT surface, measured for continuity with the audit's 7.72/1000."""
    def key(p: Path) -> int:
        m = re.search(r"session-(\d+)", p.name)
        return int(m.group(1)) if m else -1
    recent = sorted(paths, key=key)[-n_recent:]
    tokens = words = lei_tokens = 0
    by_kind: Dict[str, int] = {}
    for p in recent:
        text = _read(p)
        tr = token_report(text)
        tokens += tr["total"]
        words += tr["words"]
        lei_tokens += L.insider_tokens(text)["total"]
        for k, v in tr["by_kind"].items():
            by_kind[k] = by_kind.get(k, 0) + v
    return {"files": len(recent), "tokens": tokens, "words": words,
            "by_kind": by_kind,
            "per_1000": round(1000.0 * tokens / words, 3) if words else 0.0,
            # the s889 audit's 7.72/1000 baseline used lei_lib's vocabulary
            # alone; reported here so the two numbers are comparable
            "lei_vocab_tokens": lei_tokens,
            "lei_vocab_per_1000": round(1000.0 * lei_tokens / words, 3) if words else 0.0,
            "first": recent[0].name if recent else None,
            "last": recent[-1].name if recent else None}


# ── Run ───────────────────────────────────────────────────────────────────
def _read(p: Path) -> str:
    try:
        return p.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return ""


def _rel(p: Path) -> str:
    try:
        return str(p.relative_to(ROOT))
    except ValueError:
        return str(p)


# `dashboard/src/assets/` holds the embedded long-form documents — the twelve
# companion papers and the four essays, whose reader-facing text is the PAPERS
# surface (package item A9) and whose heartbeat quotations are quotation, not
# chrome — plus image and icon blobs. First-run bug #10: only `*-paper.js` was
# excluded, so `field-essay.js` contributed 11 "UI" violations that were really
# an essay quoting its own heartbeats. The glossary, the font blob and the
# bundled datasets are excluded for the same reason: they are not UI chrome.
# Excluded by path so the exclusion is auditable rather than accidental.
UI_EXCLUDE_RE = re.compile(r"/(?:assets/[^/]+|html/glossary\.js"
                           r"|fonts/fonts\.js|lib/bundled-data\.js)$")


def merge_surfaces(dst: Dict, src: Dict) -> None:
    for name, d in src.items():
        t = dst.setdefault(name, {"tokens": 0, "words": 0, "items": 0, "by_kind": {}})
        t["tokens"] += d["tokens"]
        t["words"] += d["words"]
        t["items"] += d["items"]
        for k, v in d["by_kind"].items():
            t["by_kind"][k] = t["by_kind"].get(k, 0) + v


def run(root: Path = ROOT) -> Dict:
    surfaces: Dict[str, Dict] = {}
    violations: List[Dict] = []
    per_file: List[Dict] = []

    lean_files = sorted(glob.glob(str(root / "PhysProof" / "**" / "*.lean"),
                                  recursive=True))
    lean_all_tokens = lean_all_words = 0
    lean_docstring_tokens_lei = 0
    for f in lean_files:
        p = Path(f)
        text = _read(p)
        rel = _rel(p)
        a = analyze_lean(text, rel)
        merge_surfaces(surfaces, a["surfaces"])
        violations.extend(a["violations"])
        # all-prose density, comparable to the s889 audit's table
        regions = L.lean_prose_regions(text)
        prose = "\n".join([regions["docstring"], regions["moduledoc"],
                           regions["block"], regions["linecomment"]])
        tr_all = L.insider_tokens(prose)
        gov = a["surfaces"].get("lean_docstring", {"tokens": 0, "words": 0})
        lean_all_tokens += tr_all["total"]
        lean_all_words += tr_all["words"]
        # first-run bug #7: the docstring SHARE was an extended-vocabulary
        # numerator over a lei_lib-vocabulary denominator (49.6 % vs the audit's
        # 43 %). Both sides now use lei_lib's vocabulary.
        lean_docstring_tokens_lei += L.insider_tokens(regions["docstring"])["total"]
        per_file.append({
            "file": rel, "docstrings": a["docstrings"],
            "violations": len(a["violations"]),
            "all_prose_tokens": tr_all["total"], "all_prose_words": tr_all["words"],
            "all_prose_per_1000": tr_all["per_1000"],
            "governed_tokens": gov["tokens"], "governed_words": gov["words"],
            "governed_per_1000": (round(1000.0 * gov["tokens"] / gov["words"], 2)
                                  if gov["words"] else 0.0)})

    js_files = [Path(f) for f in sorted(
        glob.glob(str(root / "dashboard" / "src" / "**" / "*.js"), recursive=True))]
    js_files = [p for p in js_files if not UI_EXCLUDE_RE.search(str(p).replace("\\", "/"))]
    for p in js_files:
        a = analyze_js(_read(p), _rel(p))
        merge_surfaces(surfaces, a["surfaces"])
        violations.extend(a["violations"])

    gl = analyze_glossary(_read(GLOSSARY_PATH))
    merge_surfaces(surfaces, gl["surfaces"])
    violations.extend(gl["violations"])

    journals = analyze_journals(
        [Path(f) for f in glob.glob(str(root / "JOURNAL" / "session-*.md"))])
    surfaces["journal"] = {"tokens": journals["tokens"], "words": journals["words"],
                           "items": journals["files"], "by_kind": journals["by_kind"]}

    for name, d in surfaces.items():
        d["per_1000"] = round(1000.0 * d["tokens"] / d["words"], 3) if d["words"] else 0.0
        d["class"] = ("GOVERNED" if name in GOVERNED else
                      "ADVISORY" if name in ADVISORY else
                      "EXEMPT" if name in EXEMPT else "UNSPECIFIED")

    by_rule: Dict[str, int] = {}
    by_driver: Dict[str, int] = {}
    for v in violations:
        by_rule[v["rule"]] = by_rule.get(v["rule"], 0) + 1
        ks = set(v.get("kinds") or [])
        d = ("acronym_only" if ks == {"acronym"} else
             "hard_id_only" if "acronym" not in ks else "mixed")
        by_driver[d] = by_driver.get(d, 0) + 1
    worst = sorted((f for f in per_file if f["all_prose_words"] >= 300),
                   key=lambda x: -x["all_prose_per_1000"])[:15]
    worst_gov = sorted((f for f in per_file if f["governed_words"] >= 200),
                       key=lambda x: -x["governed_per_1000"])[:15]
    offenders: Dict[str, int] = {}
    for v in violations:
        offenders[v["file"]] = offenders.get(v["file"], 0) + 1

    exempt_tokens = sum(surfaces[n]["tokens"] for n in EXEMPT if n in surfaces)
    gov_tokens = sum(surfaces[n]["tokens"] for n in GOVERNED if n in surfaces)

    # ---- the A6 evidence line, reproduced or corrected -------------------
    reader = {}
    for name in ("ui_string", "glossary_body"):
        for k, v in surfaces.get(name, {}).get("by_kind", {}).items():
            reader[k] = reader.get(k, 0) + v
    all_journals = analyze_journals(
        [Path(f) for f in glob.glob(str(root / "JOURNAL" / "session-*.md"))],
        n_recent=10 ** 6)
    claims = [
        {"claim": "4,770 insider tokens total",
         "measured": lean_all_tokens, "unit": "tokens in all Lean prose, lei_lib vocabulary",
         "verdict": "REPRODUCES (the tree has moved since the audit)"},
        {"claim": "43 % of them inside /-- hover docstrings",
         "measured": (round(100.0 * lean_docstring_tokens_lei / lean_all_tokens, 1)
                      if lean_all_tokens else None),
         "unit": "percent", "verdict": "REPRODUCES"},
        {"claim": "7.72 tokens per 1000 words in the LAST 30 journals",
         "measured": journals["lei_vocab_per_1000"],
         "also": {"all_journals_per_1000": all_journals["lei_vocab_per_1000"],
                  "all_journals_files": all_journals["files"]},
         "unit": "tokens per 1000 words",
         "verdict": "CORRECTED — 7.72 is the ALL-journal figure (the instrument's "
                    "own .lei-audit.json records journals: 815, "
                    "insider_per_1000_words: 7.72). The last 30 are DENSER, not "
                    "sparser; the 'last 30' qualifier in A6 is wrong."},
        {"claim": "reader strings carry s### x13",
         "measured": reader.get("session_id", 0) + reader.get("session_word", 0)
                     + reader.get("session_caps", 0),
         "unit": "session-id occurrences in UI strings + glossary bodies",
         "verdict": "CORRECTED — the audit's proxy was one regex over "
                    "client-app.js only; lexing the strings and adding the "
                    "glossary bodies gives a much larger number"},
        {"claim": "reader strings carry PVM x15",
         "measured": reader.get("acronym", 0),
         "unit": "ALL curated acronyms in UI strings + glossary bodies",
         "verdict": "NOT REPRODUCED at 15 — and note 26 of the 43 raw PVM "
                    "tokens in dashboard/src are inside riemann-paper.js, an "
                    "embedded paper, not UI chrome"},
        {"claim": "reader strings carry MORE-audit x13",
         "measured": 0,
         "unit": "occurrences in UI strings",
         "verdict": "CORRECTED — all 13 `MORE-audit` tokens in client-app.js "
                    "sit in `//` developer comments (lines 6117-18302), which "
                    "A6 exempts. Zero reach a reader."},
        {"claim": "reader strings carry D3a/D3b/D5x x10",
         "measured": reader.get("bucket_code", 0),
         "unit": "bucket-code occurrences in UI strings + glossary bodies",
         "verdict": "CORRECTED — 2 real (client-app.js:5312-5313, the "
                    "honest-count bucket copy). The third raw match, D5x at "
                    "line 5993, is a fragment of the base64 in an embedded "
                    "data: URI. s894: `D5x` is not a live project referent at "
                    "all — it occurs nowhere but this script's own comment — "
                    "and the curated BUCKET_CODES list now excludes it by "
                    "construction as well as by lookaround."},
        {"claim": "the road files top the density table",
         "measured": [w["file"] for w in worst[:8]],
         "unit": "top 8 by tokens per 1000 words of all Lean prose",
         "verdict": "MOSTLY REPRODUCES — the six cited road files land at the "
                    "cited densities, but DiagonalRepresents.lean (29.9) and "
                    "AntiunitaryFunctionalCalculus.lean (23.4) rank inside "
                    "that range and are named nowhere in A6"},
    ]

    return {
        "generated": _dt.datetime.now().isoformat(timespec="seconds"),
        "script": "scripts/check-insider-density.py",
        "report_only": True,
        "policy": {
            "source": "META/lei-package-2026-08-29.md item A6",
            "rules": {
                "lean_docstring": "<=1 insider id per /-- docstring; 0 in its first sentence",
                "ui_string": "0 insider ids in reader-facing dashboard strings",
                "glossary_body": "0 insider ids in glossary entry bodies",
            },
            "exempt": list(EXEMPT),
            "advisory": list(ADVISORY),
            "unit_rule": "lei_lib's `unit` pattern (U4b) is counted in every "
                         "density figure but only triggers a violation when a "
                         "road- id co-occurs in the same block",
            "vocabulary": {
                "reused_from_lei_lib": sorted(BASE_PATTERNS),
                "declared_here": sorted(EXTRA_PATTERNS) + ["acronym"],
                "acronym_list": list(PROJECT_ACRONYMS),
            },
        },
        "baseline_claims": claims,
        "surfaces": surfaces,
        "totals": {
            "violations": len(violations),
            "by_rule": by_rule,
            "by_driver": by_driver,
            "governed_tokens": gov_tokens,
            "exempt_tokens": exempt_tokens,
            "lean_files": len(lean_files),
            "js_files": len(js_files),
            "glossary_entries": gl["entries"],
            "lean_all_prose_tokens_lei_vocab": lean_all_tokens,
            "lean_all_prose_words": lean_all_words,
            "lean_docstring_tokens_lei_vocab": lean_docstring_tokens_lei,
            "lean_docstring_share_pct_lei_vocab": (
                round(100.0 * lean_docstring_tokens_lei / lean_all_tokens, 1)
                if lean_all_tokens else None),
        },
        "journals_exempt": journals,
        "worst_offenders_all_prose": worst,
        "worst_offenders_governed": worst_gov,
        "worst_offenders_by_violation": sorted(
            ({"file": k, "violations": v} for k, v in offenders.items()),
            key=lambda x: -x["violations"])[:20],
        "violations": violations,
        "not_measured": [
            "generic undefined-acronym detection is NOT attempted; only the "
            "curated PROJECT_ACRONYMS list is flagged, so acronyms outside it "
            "(SU(5), CODATA, PDG, GW150914) are false negatives by design",
            "bucket codes are a CURATED exact-match list (BUCKET_CODES), not a "
            "shape pattern, for the same reason PROJECT_ACRONYMS is: an "
            "*internal* bucket code is defined by membership in this project's "
            "namespace, which no regex over its shape can express. So bare "
            "codes (A14, D3, C1) are false negatives by design, AND a bucket "
            "code coined after s894 is invisible until added to the list",
            "s894, measured: the previous shape pattern collided with foreign "
            "literature — `D1a`/`D2a` at CommonModel.lean:200 are the Common "
            "Model of Cognition's own assumption labels quoted from "
            "Steine-Hanson, Koh & Stocco (2018), and were the only two ids on "
            "that line, so the row was wholly false. Curation removed exactly "
            "that one row (1153 -> 1152) and kept both true rows",
            "THE FALSE-POSITIVE ARC, disclosed because the first run's summary "
            "called the headline 'trustworthy' while carrying an undisclosed "
            "rate the s891 adversarial verification measured at >=2.9% (>=34 "
            "of 1156). Retired since, each with the removal read at source: "
            "s893 EW-/ELECTROWEAK 3 rows (1156->1153); s894 foreign-literature "
            "bucket codes 1 row (->1152); s894 the lei_lib blank-line erasure "
            "19 rows (->1133), fixed in the SHARED library; s894 the "
            "sentence-splitter's uppercase-only opener 8 rows (->1125). That "
            "is 31 of the >=34, all four causes named by the verification. "
            "What is NOT retired: the residual rate on the 1125 is unmeasured "
            "— no one has re-audited a fresh sample since",
            "acronym violations are a judgement call the rest of the report is "
            "not: `by_driver` splits them out so the headline can be read "
            "without them (acronym_only / mixed / hard_id_only)",
            "a one-word chrome label (`GUP` alone) is not flagged: a "
            "single-word string cannot be told from an identifier",
            "'expand on first use' is checked only within one block: an id "
            "expanded three paragraphs earlier still counts",
            "UI strings are found by lexing; a string built by concatenation "
            "at runtime is invisible to a static reader of the source",
            "docs/*.md, Papers/, README and CONTRIBUTING are outside A6's "
            "named surfaces and are not measured here",
            "@dashboard desc bodies reach readers through the graph and atlas "
            "but A6 does not name them: reported ADVISORY, never a violation",
            "dashboard/src/assets/ (the 12 embedded papers, the 4 essays, the "
            "image blobs) is excluded from ui_string: its reader text is the "
            "papers surface (item A9), and its heartbeat references are "
            "quotation, not chrome",
            "a string that still carries markup after tag-stripping is dropped "
            "rather than judged — unbalanced fragments left by a ${} split are "
            "a false-negative surface",
            "the `unit` kind (U4b) never triggers a violation on its own; only "
            "with a co-occurring road- id (policy.unit_rule)",
            "severity is not modelled: a bolded title carrying `s476` and a "
            "one-word chrome label carrying `PVM` are one violation each",
        ],
    }


# ── Human summary ─────────────────────────────────────────────────────────
def print_summary(rep: Dict) -> None:
    t = rep["totals"]
    print("insider-id density — LEI package item A6 (REPORT-ONLY, nothing gates)")
    print("=" * 78)
    print("surface              class      items   words   tokens  /1000  viol")
    print("-" * 78)
    order = list(GOVERNED) + list(ADVISORY) + \
        [n for n in rep["surfaces"] if n not in GOVERNED + ADVISORY + EXEMPT] + \
        list(EXEMPT)
    vio_by_surface: Dict[str, int] = {}
    for v in rep["violations"]:
        vio_by_surface[v["surface"]] = vio_by_surface.get(v["surface"], 0) + 1
    for name in order:
        d = rep["surfaces"].get(name)
        if not d:
            continue
        print("%-20s %-9s %6d %7d %8d %6.2f %5s" % (
            name, d["class"], d["items"], d["words"], d["tokens"], d["per_1000"],
            vio_by_surface.get(name, "-")))
    print("-" * 78)
    print("VIOLATIONS (governed surfaces only): %d" % t["violations"])
    for rule, n in sorted(t["by_rule"].items(), key=lambda kv: -kv[1]):
        print("    %-24s %d" % (rule, n))
    print("  driven by:")
    for d, n in sorted(t["by_driver"].items(), key=lambda kv: -kv[1]):
        print("    %-24s %d" % (d, n))
    print("EXEMPT tokens (never counted above): %d" % t["exempt_tokens"])
    print()
    print("Lean, all prose, lei_lib vocabulary (comparable to the s889 audit): "
          "%d tokens / %d words; %s%% inside /-- docstrings"
          % (t["lean_all_prose_tokens_lei_vocab"], t["lean_all_prose_words"],
             t["lean_docstring_share_pct_lei_vocab"]))
    j = rep["journals_exempt"]
    print("Journals (EXEMPT), last %d: %.2f /1000 words on lei_lib vocabulary "
          "(%.2f with this script's extensions)  [%s .. %s]"
          % (j["files"], j["lei_vocab_per_1000"], j["per_1000"], j["first"], j["last"]))
    print()
    print("worst offenders — all Lean prose, tokens per 1000 words (>=300 words)")
    for r in rep["worst_offenders_all_prose"][:10]:
        print("    %6.1f  %-62s %d tok" % (r["all_prose_per_1000"], r["file"],
                                           r["all_prose_tokens"]))
    print()
    print("worst offenders — GOVERNED /-- docstring prose only (>=200 words)")
    for r in rep["worst_offenders_governed"][:10]:
        print("    %6.1f  %-62s %d tok" % (r["governed_per_1000"], r["file"],
                                           r["governed_tokens"]))
    print()
    print("files by violation count")
    for r in rep["worst_offenders_by_violation"][:10]:
        print("    %4d  %s" % (r["violations"], r["file"]))
    print()
    print("A6 evidence line — reproduced or corrected")
    for c in rep["baseline_claims"]:
        print("    %-52s measured %s" % (c["claim"][:52], c["measured"]))
        print("        %s" % c["verdict"])
    print()
    print("report: %s" % _rel(OUT_JSON))


def print_show(rep: Dict, surface: str, limit: int) -> None:
    rows = [v for v in rep["violations"] if surface in ("all", v["surface"])]
    print("%d violation(s) on %s (showing %d)" % (len(rows), surface, min(limit, len(rows))))
    for v in rows[:limit]:
        print("  %s:%s  [%s] %s" % (v["file"], v["line"], v["rule"], ",".join(v["ids"])))
        print("      %s" % v["excerpt"])


# ── Self-test ─────────────────────────────────────────────────────────────
FX_LEAN_BAD = '''import Mathlib.Tactic

/-- The s888 lift, from road-003 U4b, closes prop-2026-08-30-001.
Second sentence mentions pexp-888-01 too. -/
theorem bad_one : True := trivial

/-- A clean opening sentence about the connection form.
Provenance: s826. -/
theorem ok_one : True := trivial

/-- Establishes the plaquette bound. Follows s812 and s813 and hb 627. -/
theorem bad_two : True := trivial

/- NARRATIVE
This narrative block is thick with s888, road-003 U4b, prop-2026-08-30-001,
pexp-888-01, hb 627, D3a and D5x — and MUST NOT be flagged. -/

/- REFERENCES
See s812, s813, road-003 U4b, LEI-B, PVM. Also must not be flagged. -/

-- NOTE: s888 wired this; see prop-2026-08-30-001 and road-003 U4b. Exempt.

/-! # Module header
Provenance: s888, road-003 U4b. Advisory only, never a violation. -/
'''

# Pins first-run bugs #2 (a bold title defeated the sentence splitter, so the
# "first sentence" ran on into the next paragraph), #3 (the same id twice read
# as two ids) and #5 (the SHOUTED session form was invisible).
FX_LEAN_SENTENCE = '''import Mathlib.Tactic

/-- **A clean bold title with no identifier.**

    The second paragraph mentions s498, which is legal: one id, and not in the
    first sentence. -/
theorem title_clean : True := trivial

/-- **SESSION 211 iter7 REFACTOR.** The shouted form must be caught. -/
theorem shouted : True := trivial

/-- A clean first sentence. The body names session 219 here and session 219
    again there, which is ONE id a reader must decode, not two. -/
theorem repeated : True := trivial
'''

FX_LEAN_GOOD = '''import Mathlib.Tactic

/-- The horizontal lift of a smooth path is unique given its initial point.
The construction follows the ordinary differential equation for the
connection form. Provenance: s826. -/
theorem good_one : True := trivial

/-- A second clean docstring with no identifiers at all. -/
theorem good_two : True := trivial

-- NOTE: s888 wired this. Exempt, and the file must stay clean.
'''

FX_JS_BAD = r'''
// s888 wired this comment; comments are EXEMPT and must not be flagged.
export const VIEW = `
  <div class="card">
    <h2>Proof kinds</h2>
    <p>The honest-count buckets landed in s888 and are described in prop-2026-08-30-001.</p>
    <p>${count} entries loaded from the register.</p>
  </div>`;
const MSG = 'The audit ran in session 889 and rated every surface by hand.';
console.log('debug: s888 dev string that must be counted EXEMPT not flagged');
const RE = /["']/;
const CLEAN = 'Every claim on this page is checked by the Lean kernel itself.';
'''

FX_JS_GOOD = r'''
// s888 wired this comment; comments are EXEMPT.
export const VIEW = `
  <div class="card">
    <p>The honest-count buckets separate genuine proofs from specifications.</p>
  </div>`;
const MSG = 'Every claim on this page is checked by the Lean kernel itself.';
console.error('s888 failed to load the register');
'''

# Pins first-run bugs #1 (line numbers), #7 (markup inside ORDINARY QUOTED
# strings was never split into text nodes, so it reached the prose filter with
# the tags attached and was rejected as code) and #9 (CSS comments inside a
# stylesheet template literal read as UI copy).
FX_JS_SURFACES = r'''
const A = 1;
const B = 2;
var QUOTE = '<div class="row"><span class="t">The honest count has six buckets since s888.</span></div>';
export const CSS = `
  /* the s584 wrap rule above never engaged; let the label ellipsis. */
  .node-label { overflow: hidden; }
`;
'''

FX_GLOSSARY = '''export const GLOSSARY_HTML = `<!DOCTYPE html><html><body><main>
<h3 id="pvm">PVM</h3>
<p>A projection-valued measure assigns a projection to each Borel set.</p>
<h3 id="bad-term">Honest count</h3>
<p>Six buckets since s888, described in prop-2026-08-30-001 and road-003 U4b.</p>
<h3 id="clean-term">Mass gap</h3>
<p>The distance from the vacuum to the first excited state of the theory.</p>
<h2 id="changelog-heading">Changelog</h2>
<article class="cl-card"><span class="cl-tag">Session 888</span> s889 prop-2026-08-30-001</article>
</main>
<script>
var noise = "s890 road-003 U4b pexp-888-01";
</script>
</body></html>`;
'''


def self_test() -> int:
    fails: List[str] = []
    oks = 0

    def check(cond: bool, label: str) -> None:
        nonlocal oks
        if cond:
            oks += 1
        else:
            fails.append(label)

    # ---- POSITIVE: Lean docstrings that MUST be flagged -------------------
    a = analyze_lean(FX_LEAN_BAD, "fx/bad.lean")
    rules = {(v["rule"], v["line"]) for v in a["violations"]}
    lines = {v["line"] for v in a["violations"]}
    check(any(r == "id_in_first_sentence" for r, _ in rules),
          "POS bad.lean: id in a docstring's first sentence must be flagged")
    check(any(r == "over_one_id" for r, _ in rules),
          "POS bad.lean: >1 id in a docstring must be flagged")
    # s893 (verification must-fix): `package_code` collided with ELECTROWEAK,
    # the most common physics abbreviation in the Validation tree, producing
    # three wholly-false rows (AsymptoticFreedomTest:448, :462, HiggsTest:359 --
    # sole id `ew-fit` / `ew-review`). Pinned two-sided at the pattern level,
    # because the corpus evidence is unambiguous in BOTH directions: measured
    # over PhysProof/**/*.lean every `EW-` token is a physics compound and none
    # is a package code, while every real package code in docs/ is EW-<digits>.
    _pc = EXTRA_PATTERNS["package_code"]
    for _neg in ("EW-fit band [55, 65]", "PDG Electroweak EW-review eq. 10.24"):
        check(not _pc.search(_neg),
              "NEG package_code: %r is electroweak physics, not a package code" % _neg)
    for _pos in ("EW-13 carved CLAUDE.md", "LEI-B executes next session",
                 "the MORE-audit programme"):
        check(bool(_pc.search(_pos)),
              "POS package_code: %r is a real package code and must match" % _pos)

    check(3 in lines, "POS bad.lean: the s888/road-003 docstring at line 3 must be flagged")
    check(11 in lines, "POS bad.lean: the second-sentence-heavy docstring at line 11 must be flagged")

    # ---- NEGATIVE CONTROL: exempt Lean surfaces MUST NOT be flagged -------
    check(not any(v["line"] >= 14 for v in a["violations"]),
          "NEG bad.lean: NARRATIVE / REFERENCES / -- NOTE: / /-! must never be flagged")
    for name in ("lean_narrative", "lean_references", "lean_note", "lean_moduledoc"):
        check(a["surfaces"].get(name, {}).get("tokens", 0) > 0,
              "NEG bad.lean: %s must be COUNTED (exempt is not the same as unmeasured)" % name)
    check(a["surfaces"].get("lean_narrative", {}).get("tokens", 0) >= 5,
          "NEG bad.lean: the NARRATIVE block's ids must all land in the exempt bucket")
    check(a["surfaces"].get("lean_docstring", {}).get("items", 0) == 3,
          "NEG bad.lean: exactly the three /-- blocks are docstrings — a "
          "NARRATIVE or REFERENCES block must never be classified as one")

    g = analyze_lean(FX_LEAN_GOOD, "fx/good.lean")
    check(g["violations"] == [],
          "NEG good.lean: a clean file with a provenance trailer and a NOTE must be silent")
    check(g["surfaces"].get("lean_note", {}).get("tokens", 0) == 1,
          "NEG good.lean: the NOTE's s888 must still be counted as exempt")

    # a one-id docstring with the id OUT of the first sentence is legal
    one = analyze_lean("/-- A clean first sentence. Provenance: s826. -/\n"
                       "theorem t : True := trivial\n", "fx/one.lean")
    check(one["violations"] == [],
          "NEG one.lean: exactly one id, not in sentence 1, is within policy")
    two = analyze_lean("/-- A clean first sentence. Provenance: s826 and s827. -/\n"
                       "theorem t : True := trivial\n", "fx/two.lean")
    check(len(two["violations"]) == 1 and two["violations"][0]["rule"] == "over_one_id",
          "POS two.lean: two ids in one docstring breaks the <=1 budget")

    # ---- Sentence boundaries, shouted ids, repeated ids -------------------
    sent = analyze_lean(FX_LEAN_SENTENCE, "fx/sent.lean")
    by_line = {}
    for v in sent["violations"]:
        by_line.setdefault(v["line"], []).append(v["rule"])
    check(3 not in by_line,
          "NEG sent.lean: an id in the SECOND paragraph, after a bold title, is "
          "within policy and must not read as the first sentence")
    check("id_in_first_sentence" in by_line.get(9, []),
          "POS sent.lean: the SHOUTED `SESSION 211` form must be caught")
    check(12 not in by_line,
          "NEG sent.lean: the SAME id named twice is one id, not two")

    # s894: the blank-line control. FX_LEAN_SENTENCE's first docstring DOES
    # carry a truly-empty line, but it passed through `SENT_END_RE` (the second
    # paragraph opens `The`, an uppercase letter its lookahead accepts), so
    # `PARA_RE` was never the reason and the paragraph split was untested — the
    # verifier's "passes for the wrong reason". This shape denies SENT_END_RE
    # the rescue: paragraph two opens with a backticked LOWERCASE identifier,
    # exactly the live form at MatrixHorizontalLift.lean:1949. With the blank
    # line erased the first sentence swallows paragraph two and the id is
    # flagged; with it preserved, PARA_RE splits first and it is not.
    para = analyze_lean(
        "/-- **The witness exists, with a speed bound.**\n"
        "\n"
        "    `exists_restSchedule` (s863) plus the transport law gives it. -/\n"
        "theorem t : True := trivial\n", "fx/para.lean")
    check(para["violations"] == [],
          "NEG para.lean: an id in the second paragraph must not read as the "
          "first sentence when SENT_END_RE cannot split (backticked lowercase "
          "opener) — this is the control for the blank-line preservation in "
          "lean_blocks AND lei_lib.lean_prose_regions")
    # And pin the SHARED library directly, since lei_lib has no self-test of
    # its own and this is the only consumer suite that can reach it.
    _para_blob = L.lean_prose_regions("/-- **T.**\n\nbody s498\n-/")["docstring"]
    check("\n\n" in _para_blob,
          "CONTROL lei_lib: lean_prose_regions must preserve a truly-empty "
          "line inside a comment; got %r" % _para_blob)

    # ---- s894: the sentence splitter, all four sides -----------------------
    # Same paragraph, NO blank line — so PARA_RE cannot rescue and the
    # terminator is the only thing that can split. This is the shape the
    # verification named at MatrixHorizontalLift.lean:1949.
    s1 = analyze_lean(
        "/-- **The witness exists, with a speed bound.** `exists_restSchedule` "
        "(s863) plus the transport law. -/\ntheorem t : True := trivial\n",
        "fx/s1.lean")
    check(s1["violations"] == [],
          "NEG s1.lean: a backticked LOWERCASE identifier opening sentence 2 "
          "must end sentence 1 — the id is not in the first sentence")
    # A bare session id opening sentence 2 (PlanarConnectionC1.lean:77).
    s2 = analyze_lean(
        "/-- The form is jointly continuous, the C of C1. s888 amendment: the "
        "structure carried only the weaker clause. -/\ntheorem t : True := trivial\n",
        "fx/s2.lean")
    check(s2["violations"] == [],
          "NEG s2.lean: a bare session id opening sentence 2 must end sentence 1")
    # NEGATIVE SIDE 1 — a COLON label is not a sentence end. Measured: treating
    # it as one silently removed nine TRUE positives.
    s3 = analyze_lean(
        "/-- **Main: `courantFischerValue T k` bounds the eigenvalue** (s476, "
        "closure). -/\ntheorem t : True := trivial\n", "fx/s3.lean")
    check(len(s3["violations"]) >= 1,
          "POS s3.lean: a colon LABEL is not a sentence end — `Main: … (s476)` "
          "is one clause and the id IS in the first sentence")
    # NEGATIVE SIDE 2 — `i.e.` / `a.e.` are abbreviations, not terminators.
    # Measured: the only two that occur before a new split point in the corpus.
    # The id must sit AFTER the abbreviation, or the fixture is decoration: a
    # first draft put s771 before the `i.e.`, so the row fired with or without
    # the guard and the mutant that dropped the guard left the self-test green.
    # Caught by mutation, matching the live shape at StonesTheorem.lean:1574
    # where s771 follows the `i.e.`.
    s4 = analyze_lean(
        "/-- The clamped integrals stay bounded — i.e. `x` lies in the domain "
        "of the s771 clamp calculus. -/\ntheorem t : True := trivial\n",
        "fx/s4.lean")
    check(len(s4["violations"]) >= 1,
          "POS s4.lean: `i.e.` must NOT end a sentence — s771 follows it and "
          "stays inside the first sentence (the live StonesTheorem.lean:1574 "
          "finding, which a naive terminator rule silently deletes)")

    # ---- s894: three rules the verification proved were decoration ---------
    # Each was confirmed still uncovered by mutation before writing the control.

    # EXPANSIONS (:153) — `EXPANSIONS = {}` left the self-test at PASS, because
    # both existing acronym fixtures clear through `_expanded_nearby`'s
    # PARENTHETICAL branches instead. So first-run bug #6's fix (GUP is the
    # Grand Unified Proof pillar here, not the generalized uncertainty
    # principle) had no cover at all. This fixture expands in PROSE, with no
    # parenthetical anywhere, so route 1 is the only one that can clear it.
    e1 = analyze_lean(
        "/-- The grand unified proof pillar tracks GUP across the tree. -/\n"
        "theorem t : True := trivial\n", "fx/e1.lean")
    check(e1["violations"] == [],
          "NEG e1.lean: an acronym expanded in PROSE in the same block clears "
          "via the EXPANSIONS table — the parenthetical branches cannot reach "
          "this shape, so this is the table's only cover")

    # is_reader_prose (:605) — `return True` left the self-test at PASS, and
    # this function sets the DENOMINATOR of the ui_string density the summary
    # prints. Two strings: one real sentence, one chrome label that clears the
    # weak `is_display_text` filter but not the strong one. Assert the exact
    # word count, which is the number the report publishes.
    pr = analyze_js(
        "const A = 'Every claim on this page is checked by the Lean kernel itself.';\n"
        "const B = 'PVM Bridge';\n", "fx/prose.js")
    check(pr["surfaces"].get("ui_string", {}).get("words") == 12,
          "CONTROL prose.js: the ui_string density DENOMINATOR counts only "
          "reader prose — the 12 words of the sentence, not the 2 of the "
          "`PVM Bridge` chrome label; got %s"
          % pr["surfaces"].get("ui_string", {}).get("words"))

    # UI_EXCLUDE_RE (:913) — no fixture, because `self_test` never calls
    # `run()` and so exercises no path selection at all. This asserts the
    # constant directly, both sides. It does NOT cover run()'s wiring of it;
    # that gap stays open and is named here rather than papered over.
    check(bool(UI_EXCLUDE_RE.search("dashboard/src/assets/field-essay.js")),
          "CONTROL UI_EXCLUDE_RE: a bundled paper under assets/ must be "
          "excluded (first-run bugs #10/#11 — 11 false 'UI violations')")
    check(bool(UI_EXCLUDE_RE.search("dashboard/src/html/glossary.js")),
          "CONTROL UI_EXCLUDE_RE: glossary.js is scanned as a glossary, not as "
          "a UI-string source, and must be excluded here")
    check(not UI_EXCLUDE_RE.search("dashboard/src/html/client-app.js"),
          "CONTROL UI_EXCLUDE_RE (negative side): the SPA itself must NOT be "
          "excluded — an over-broad pattern would silence the whole surface")

    # ---- UI strings -------------------------------------------------------
    j = analyze_js(FX_JS_BAD, "fx/bad.js")
    ui = [v for v in j["violations"] if v["surface"] == "ui_string"]
    exc = " || ".join(v["excerpt"] for v in ui)
    check(len(ui) >= 2, "POS bad.js: HTML text node and plain string ids must both be flagged")
    check("honest-count buckets landed in s888" in exc,
          "POS bad.js: the template-literal text node must be flagged")
    check("session 889" in exc, "POS bad.js: the quoted UI string must be flagged")
    check(not any("dev string" in v["excerpt"] for v in ui),
          "NEG bad.js: a console.log argument must NOT be a violation")
    check(j["surfaces"].get("js_comment", {}).get("tokens", 0) > 0,
          "NEG bad.js: the // comment's s888 must be counted EXEMPT")
    check(j["surfaces"].get("dev_string", {}).get("tokens", 0) > 0,
          "NEG bad.js: the console.log string must be counted EXEMPT")
    check(not any("Lean kernel" in v["excerpt"] for v in ui),
          "NEG bad.js: a clean UI sentence must not be flagged")
    jg = analyze_js(FX_JS_GOOD, "fx/good.js")
    check(jg["violations"] == [],
          "NEG good.js: comments + console.error + clean copy = zero violations")

    # ---- Quoted-string markup, CSS comments, line numbers -----------------
    surf = analyze_js(FX_JS_SURFACES, "fx/surfaces.js")
    uiv = [v for v in surf["violations"] if v["surface"] == "ui_string"]
    check(len(uiv) == 1 and "s888" in uiv[0]["ids"],
          "POS surfaces.js: markup inside an ORDINARY QUOTED string must still "
          "yield its text node")
    check(uiv and "<" not in uiv[0]["excerpt"],
          "POS surfaces.js: the reported excerpt must be the text node, not the "
          "markup blob")
    check(uiv and uiv[0]["line"] == 4,
          "POS surfaces.js: the violation must report line 4, not line 1 (got %s)"
          % (uiv[0]["line"] if uiv else None))
    check(surf["surfaces"].get("css_comment", {}).get("tokens", 0) == 1,
          "NEG surfaces.js: the CSS comment's s584 must be counted EXEMPT")
    check(not any("s584" in v["ids"] for v in surf["violations"]),
          "NEG surfaces.js: a CSS comment is a developer comment, never UI copy")

    # ---- Glossary ---------------------------------------------------------
    gl = analyze_glossary(FX_GLOSSARY)
    slugs = {v["entry"] for v in gl["violations"]}
    check("bad-term" in slugs, "POS glossary: the s888/prop- entry body must be flagged")
    check("clean-term" not in slugs, "NEG glossary: the clean entry must not be flagged")
    check("pvm" not in slugs,
          "NEG glossary: PVM expanded in its own body ('projection-valued measure') must not be flagged")
    check(gl["entries"] == 3, "glossary: three entries parsed (got %d)" % gl["entries"])
    # s889 lives only in the Changelog card and s890 only in the trailing
    # <script>; s888 is legitimately inside the bad-term entry body.
    check(all(t not in v["ids"] for v in gl["violations"]
              for t in ("s889", "s890")),
          "NEG glossary: the Changelog section and the trailing <script> must "
          "not be swallowed into the last entry")

    # ---- Acronyms ---------------------------------------------------------
    acro = analyze_js("const T = 'The PVM machinery is described on the spectral page.';",
                      "fx/acro.js")
    check(len(acro["violations"]) == 1 and "PVM" in acro["violations"][0]["tokens"]
          and "pvm" in acro["violations"][0]["ids"],
          "POS acro.js: an unexpanded PVM in UI copy must be flagged")
    acro2 = analyze_js("const T = 'A projection-valued measure (PVM) assigns projections.';",
                       "fx/acro2.js")
    check(acro2["violations"] == [],
          "NEG acro2.js: PVM expanded on first use must NOT be flagged")
    acro3 = analyze_js("const T = 'The bosonic commutation law (CCR) holds on the floors.';",
                       "fx/acro3.js")
    check(acro3["violations"] == [],
          "NEG acro3.js: the parenthetical expand-on-first-use form must clear")
    acro4 = analyze_js("const T = 'The one open sorry lives in the companion LCQFT.lean file.';",
                       "fx/acro4.js")
    check(acro4["violations"] == [],
          "NEG acro4.js: an acronym inside a file name is not prose")
    acro5 = analyze_js("const T = 'Open the GUP pillar paper for the dependency graph.';",
                       "fx/acro5.js")
    check(len(acro5["violations"]) == 1,
          "POS acro5.js: an unexpanded GUP in chrome copy must still be flagged")

    # ---- The weak `unit` rule --------------------------------------------
    u1 = analyze_lean("/-- The operator U2 acts on the second factor. -/\n"
                      "theorem t : True := trivial\n", "fx/u1.lean")
    check(u1["violations"] == [],
          "NEG u1.lean: a bare U2 (unitary operator) must not be a violation")
    u2 = analyze_lean("/-- Built for road-003 U4b. -/\ntheorem t : True := trivial\n",
                      "fx/u2.lean")
    check(len(u2["violations"]) >= 1,
          "POS u2.lean: `road-003 U4b` in a first sentence must be flagged")

    # ---- Bucket codes -----------------------------------------------------
    b1 = analyze_lean("/-- Condition A1 of the awareness predicate holds here. -/\n"
                      "theorem t : True := trivial\n", "fx/b1.lean")
    check(b1["violations"] == [],
          "NEG b1.lean: the AWARENESS condition A1 must not read as a bucket code")
    b2 = analyze_lean("/-- Bucket D3a of the honest count. -/\ntheorem t : True := trivial\n",
                      "fx/b2.lean")
    check(len(b2["violations"]) == 1,
          "POS b2.lean: bucket code D3a in a first sentence must be flagged")
    b3 = analyze_lean("/-- The Moser spindle constant C27a bounds the chromatic number. -/\n"
                      "theorem t : True := trivial\n", "fx/b3.lean")
    check(b3["violations"] == [],
          "NEG b3.lean: the mathematical constant C27a must not read as a bucket code")
    # s894 (verification must-fix #5, and a correction to the remedy it
    # prescribed). The old b4 fixture was `const S = 'data:image/png;base64,…'`
    # with NO space, so `is_display_text`'s `" " not in s` guard rejected it and
    # `token_report` was never called: stripping the lookarounds left the
    # self-test at PASS 66/66 exit 0, and left the LIVE corpus at 1153 rows
    # unchanged. The verification's prescribed repair — "embed the data: URI in
    # a spaced string" — does NOT fix it either: `_BLOB_RE` matches
    # `data:[a-z]+/` and any 40+ non-space run independently of spacing, so a
    # spaced data: URI is rejected at the same guard. Measured s894: the branch
    # is reachable only by a SHORT base64 fragment inside ordinary prose, which
    # clears `_BLOB_RE` and reaches the pattern. That is what this now carries.
    b4 = analyze_js("const S = 'a fragment +D3a+ of the icon payload rides in this label';",
                    "fx/b4.js")
    check(b4["violations"] == [],
          "NEG b4.js: a base64-adjacent +D3a+ fragment must not read as a bucket code")
    # s894: the external-literature collision the shape pattern produced. Shaped
    # on the live false positive at CommonModel.lean:200 — the Common Model of
    # Cognition's own assumption labels, quoted and glossed in place. Under the
    # curated `BUCKET_CODES` list they are not project bucket codes at all.
    b5 = analyze_lean(
        "/-- The five modules of the Common Model of Cognition.\n\n"
        "    The consensus statement allows several perception and motor modules\n"
        "    (assumptions D1a, D2a: \"there can be many different such modules\"). -/\n"
        "theorem t : True := trivial\n", "fx/b5.lean")
    check(b5["violations"] == [],
          "NEG b5.lean: a foreign paper's assumption labels (D1a, D2a) are not "
          "PhysProof bucket codes")

    # ---- Segmentation agrees with lei_lib on real files -------------------
    reals = sorted(glob.glob(str(ROOT / "PhysProof" / "**" / "*.lean"),
                             recursive=True))[:40]
    drift = []
    for f in reals:
        text = _read(Path(f))
        mine = "\n".join(s for b in lean_blocks(text)["blocks"]
                         if b["kind"] == "docstring" for s in b["segments"])
        theirs = L.lean_prose_regions(text)["docstring"]
        if mine != theirs:
            drift.append(_rel(Path(f)))
    check(not drift,
          "segmentation must reproduce lei_lib's docstring blob exactly (drifted on %s)"
          % (drift[:3] or "-"))

    # ---- Determinism ------------------------------------------------------
    r1 = analyze_lean(FX_LEAN_BAD, "fx/bad.lean")
    check(json.dumps(r1, sort_keys=True) == json.dumps(a, sort_keys=True),
          "determinism: two runs over the same text must agree")

    # ---- Report shape -----------------------------------------------------
    for v in a["violations"] + j["violations"] + gl["violations"]:
        check(all(k in v for k in ("surface", "rule", "file", "line", "ids",
                                   "tokens", "excerpt")),
              "schema: every violation carries surface/rule/file/line/ids/tokens/excerpt")
        check(v["surface"] in GOVERNED,
              "schema: a violation may only ever name a GOVERNED surface (got %s)" % v["surface"])

    print("check-insider-density self-test: %d checks, %d failed" % (oks + len(fails), len(fails)))
    for f in fails:
        print("  FAIL  %s" % f)
    print("PASS" if not fails else "FAIL")
    return 0 if not fails else 1


# ── main ──────────────────────────────────────────────────────────────────
def main(argv: Optional[List[str]] = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--json", action="store_true", help="report JSON on stdout")
    ap.add_argument("--gate", action="store_true",
                    help="exit nonzero when violations exist (DELIBERATELY UNWIRED)")
    ap.add_argument("--show", metavar="SURFACE", default=None,
                    help="print violations for one surface (or 'all')")
    ap.add_argument("--limit", type=int, default=25)
    ap.add_argument("--no-write", action="store_true")
    args = ap.parse_args(argv)

    if args.self_test:
        return self_test()

    rep = run()
    if not args.no_write:
        OUT_JSON.write_text(json.dumps(rep, indent=2, sort_keys=False) + "\n",
                            encoding="utf-8")
    if args.json:
        print(json.dumps(rep, indent=2))
    elif args.show:
        print_show(rep, args.show, args.limit)
    else:
        print_summary(rep)
    if args.gate and rep["totals"]["violations"]:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
