#!/usr/bin/env python3
"""
detect-measurement-hygiene.py — Metrological-coherence audit of the
experimental-`Measurement` database that PhysProof stores as Lean literals.

The project's own framing is "the Lean file IS the database"
(`PhysProof/Validation/Measurement.lean`). Every honesty detector that
existed before this one audits PROOF SHAPE — conditional form, axiom
discharge, exfalso, vacuity, degenerate witnesses, name-vs-statement.
None of them ever looks at the NUMBERS. A `Measurement` literal with a
fabricated uncertainty, a copy-pasted digit string, a DOI that is not a
DOI, or a value that silently disagrees with the same quantity encoded
three directories away typechecks perfectly and passes every existing
gate. This detector reads the numbers.

Values are parsed into exact `fractions.Fraction`s from the WRITTEN Lean
expression (`137035999177 / 1000000000`, `24 * 10 ^ 33`, `- 136057 /
10000`), so no float ever touches the arithmetic. The *written* form is
retained separately from the reduced value, because a quote's implied
resolution lives in how it was written (`20 / 100` is "0.20", two decimal
places) and is destroyed by reduction (`1 / 5`).

Six checks
----------
1. SIGFIG — significant-figure coherence. `over-quoted` when the value's
   implied resolution is finer than `uncertainty / 200` (the value claims
   more than two digits the uncertainty cannot resolve — the classic
   copy-paste-the-full-CODATA-string artifact, and also what an
   uncertainty that is off by a power of ten looks like). The nominal
   rule is `/100`; the factor-2 cushion is a LIVE CALIBRATION so that
   published quotes sitting exactly on the two-digit boundary (SH0ES
   H0 = 73.04 ± 1.04) do not fire. `under-quoted` when the resolution is
   coarser than `uncertainty * 10` (the value's last written digit is
   coarser than the whole error bar, so the uncertainty is unresolvable
   against it — usually an invented error bar). Severity high.
   Resolution is read off the WRITTEN form with trailing zeros treated as
   insignificant, so `240000 ± 24000` is a 2.4e5 quote, not a claim about
   the units digit. Exact rationals whose denominator is not a power of
   ten (`1/3`, `3/4`, `23/5`) have NO decimal resolution; they are
   classified `exact-rational` and skipped WITH a recorded reason in
   `stats.sigfig_status`, never crashed on and never silently dropped.
   A bare single-significant-digit integer value (`value := 1`,
   `value := 100`) makes no decimal-place claim at all — normalized
   ratios pinned at an exact reference — and is skipped, also with a
   recorded reason.

2. ZERO-UNCERTAINTY POLICY. Since the 2019 SI redefinition exactly seven
   defining constants are exact (Δν_Cs, c, h, e, k_B, N_A, K_cd), plus
   the constants exact *because* of them (K_J = 2e/h, R_K = h/e²), plus
   exact-by-definition conversion factors, exact integers/counts, and
   pure mathematical or theoretical values. Every `uncertainty := 0`
   record is CLASSIFIED into one of those buckets; anything left over
   that carries a real publication DOI is flagged: claiming an exact
   experimental value is a falsifiability failure, not a rounding
   nicety. Severity critical.

3. ABSURDITY. `uncertainty ≥ |value|` (the record is consistent with
   zero yet is used as a positive anchor); uncertainty written to more
   than 2 significant figures — 3 are allowed when the leading digit is
   1, the convention SH0ES and the PDG 100-354 rounding band both follow;
   `value = 0` with nonzero uncertainty (a bound wearing a measurement's
   clothes). Severity high / high / informational.

4. CITATION COHERENCE. `year` disagreeing by >1 from the single 4-digit
   year embedded in `source`; `year` in the future; a `doi` that is not
   `10.\\d{4,9}/…`; an arXiv id parked in the `doi` field; an empty
   `doi`/`source` on a record that is referenced from a theorem or lemma
   somewhere in the tree. Severity low / high / medium / medium / low —
   the year-mismatch arm is LOW by live calibration: its dominant live
   instance is a data-release-vs-publication gap ("Planck 2018",
   published 2020), which is correct practice.

5. DUPLICATE-QUANTITY DRIFT. The same physical quantity encoded twice.
   Clusters are keyed on (normalized experimentName, normalized source,
   dimension). Two records in one cluster whose uncertainty intervals do
   NOT overlap are a *critical* encoding drift — one of the two copies is
   wrong, and both typecheck. Same cluster, overlapping but unequal
   values is a high-severity duplication. A weaker cluster keyed on the
   normalized experimentName ALONE (different sources) reports
   non-overlap as INFORMATIONAL, because that shape is usually a real
   physics tension or a deliberate historical pair — the CODATA-2018 vs
   CODATA-2022 α⁻¹ records are non-overlapping BY DESIGN and are the
   subject of a published 3.1σ theorem.

6. VINTAGE. A record citing a CODATA edition older than 2022 (the
   current adjustment) or a PDG edition more than two years stale, for a
   quantity a newer edition covers. Informational only — staleness is
   not fraud, and the project deliberately retains superseded editions
   for shift detection.

Suppression: an `exact-by-definition` or `hygiene-ok` comment within 4
lines above the declaration suppresses all findings for that record
(mirrors `detect-vacuous.py`'s `vacuous-by-design` and
`detect-degenerate-witness.py`'s `degenerate-by-design` idioms). Use it
only where the docstring already explains WHY the number is exact, why
the duplication is intended, or why the encoding is deliberate. The
canonical live case is the ONE-SIDED-LIMIT idiom — `graviton_mass_upper
_limit` encodes a 90 % CL bound as `0.65 ± 0.65` so that its interval is
the allowed region `[0, 1.3]`, which necessarily trips
`uncertainty-exceeds-value`. That encoding is correct (session 647
replaced a `1.3 ± 0` singleton that EXCLUDED m_g = 0); it wants a
`hygiene-ok` comment, not a change.

False-positive profile (documented honestly)
--------------------------------------------
This detector reasons about how a number was WRITTEN, which is a proxy
for how it was MEASURED. The proxy fails in named ways:

- SIGFIG `under-quoted` fires on multi-digit values deliberately written
  at low precision because only an order of magnitude matters, and on
  exact theoretical values given a nominal "rational truncation"
  uncertainty (`heisenberg_to_sql_ratio_n4` is `1/2` exactly, written
  `5/10`, with a ±0.0001 truncation allowance — flagged, and arguably
  correctly, since nothing was truncated). The single-digit-integer guard
  removes the largest FP class but not this one.
- SIGFIG `over-quoted` fires on records that carry a high-precision
  central value on purpose — e.g. an R_K-derived resistance plateau
  written to its exact post-2019-SI digits while the quoted error bar is
  a conservative instrumental band (`graphene_rxy_nu2`). That is a
  defensible editorial choice this scanner cannot distinguish from a
  copy-paste artifact or a power-of-ten slip.
- ABSURDITY `uncertainty-exceeds-value` fires on the one-sided-limit
  encoding idiom by construction (see the Suppression note). Every
  correctly encoded 90 % CL bound in this tree will trip it.
- ZERO-UNCERTAINTY classification is KEYWORD-BASED over `experimentName`
  / `source` / `decl`. A genuinely exact record phrased without any of
  the allowlist words will be flagged, and a sloppy experimental record
  that happens to contain the word "bound" or "ideal" will be MISSED.
  This is the check's dominant false-negative channel and it is large.
- The seven-defining-constant allowlist is matched on NAME TEXT, not on
  dimensional analysis. A record named "Planck constant" that actually
  encodes a derived, non-exact quantity is wrongly excused.
- CITATION year mismatch fires on records deliberately dated to a
  redefinition or re-analysis rather than to the cited original paper
  (the 2019-SI-dated von Klitzing / Josephson records are exactly this).
  It only fires when the source contains exactly one distinct year, so
  multi-citation sources are systematically under-checked.
- DUPLICATE clustering is string normalization over a free-text field.
  Two encodings of the same quantity phrased differently will not
  cluster (false negative); two genuinely different quantities sharing a
  normalized phrase will (false positive). The first live calibration
  DID produce two fabricated criticals this way — dropping ALL
  parenthesised text merged "(tin)" with "(aluminum)" and "(D/H)" with
  "(⁷Li/H)" — so only edition/year parentheticals are dropped now and
  non-ASCII discriminators (Ω, Δ, ⁵, ⁷) are preserved. Residual risk in
  the same direction remains and is live: `immirzi_dreyer_2003` and
  `immirzi_meissner_2004` normalize to the same key because their
  discriminating word sits INSIDE a year-bearing parenthetical
  ("(Dreyer 2003 QNM, superseded)" / "(Meissner 2004 counting)"), which
  the edition-stripper removes. They land in the weak, informational arm
  only — different sources — so no critical was fabricated, but a pair
  that also shared a source would be mis-merged.
- CROSS-SOURCE-TENSION is informational because on this corpus it is
  right about the physics and wrong about the implication: it recovers
  the Hubble tension, the CDF-vs-CMS W mass, the CODATA 2018/2022 α⁻¹
  shift and the Dreyer-vs-Meissner Immirzi dispute. None of those is a
  defect. Treat a new entry as a prompt to check that the disagreement
  is intended, not as an accusation.
- VINTAGE cannot tell "stale" from "deliberately retained for shift
  detection". It is informational for exactly that reason.
- Records defined by `example` (documentation instances in
  `Measurement.lean`) and records whose `source` is `"derived"` (the
  uncertainty-propagation combinators) are parsed but SKIPPED: they are
  not database entries. Separately, placeholder records — an exact
  source allowlist ("test", "test source", "toy example", "mutation
  test", the `Explore.lean` template) plus `mutant`/`fixture` names —
  are parsed, EXCLUDED from findings, and listed verbatim under
  `toy_records` so the exclusion is visible rather than silent. That
  exclusion is a gaming vector: a real record could hide behind
  `source := "test"`. The `toy_records` list is how you audit it.
- The scanner counts digits; the author carries the metrology discipline
  beyond what it detects (Core Principle 5).

Parse honesty: the report's `stats` block carries TWO independent counts
of how many literals exist — `literals_seen` (declaration heads matched)
and `literal_field_sites` (`experimentName :=` lines) — and divides by
their MAX, so neither a literal shape the head regex cannot see nor a
record without an `experimentName` can inflate the rate above the truth.
`head_vs_field_site_gap` names the discrepancy. Alongside sit
`records_skipped`, a `skip_reasons` histogram, `sigfig_status` (every
per-record skip and its reason), and `unparsed_value_forms` /
`unparsed_uncertainty_forms`. A number this scanner could not read is
reported as unread, never as clean.

Live baseline (2026-07-26, `PhysProof/`): 262 literal sites, 261 head
matches, 257 fully parsed (98.1 %), 245 physics + 12 toy-excluded, 4
skipped (3 propagation combinators + 1 documentation `example`), 0
unparseable numeric expressions. 51 findings: 2 critical, 5 high, 0
medium, 21 low, 23 informational. The one literal the head regex cannot
see is the anonymous `{ … }` measurement inlined into an `example`
statement in `Measurement.lean`; it is a doc example, not a record.

Output: `.measurement-hygiene-report.json`
    {generated, root, findings, records, clusters, stats}

Usage:
    python3 scripts/detect-measurement-hygiene.py             # report
    python3 scripts/detect-measurement-hygiene.py --summary   # counts
    python3 scripts/detect-measurement-hygiene.py --json      # JSON to stdout
    python3 scripts/detect-measurement-hygiene.py --gate      # exit 1 on
        critical/high findings; exit 2 fail-closed when the scan parsed
        no Measurement literals at all
    python3 scripts/detect-measurement-hygiene.py --self-test # fixture test
    python3 scripts/detect-measurement-hygiene.py \
        --root tests/honesty-fraud-corpus                     # corpus mode
        (skips writing the production report file)

Exit codes: 0 clean (or non-gate mode), 1 findings with --gate,
2 fail-closed empty scan with --gate, 1 self-test failure.
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from fractions import Fraction

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".measurement-hygiene-report.json")
FIXTURE_PATH = os.path.join(PROJECT_DIR, "tests", "honesty-fraud-corpus",
                            "measurement_hygiene_fixture.lean")

CURRENT_YEAR = datetime.now(timezone.utc).year

SUPPRESS_MARKERS = ("exact-by-definition", "hygiene-ok")

# Newest editions as of 2026-07 (used by the VINTAGE check only).
LATEST_CODATA = 2022
PDG_STALE_AFTER_YEARS = 2

SEVERITY_ORDER = {"critical": 0, "high": 1, "medium": 2, "low": 3,
                  "informational": 4}


# ============================================================
# Lean literal parsing
# ============================================================

MEASUREMENT_HEAD_RE = re.compile(
    r"^(?P<indent>[ \t]*)"
    r"(?:@\[[^\]]*\]\s*)?"
    r"(?:private\s+|protected\s+|noncomputable\s+|partial\s+|unsafe\s+)*"
    r"(?P<kind>def|abbrev|example|instance)\b\s*(?P<name>[^\s:(){}]*)"
    r"[^\n]*?:\s*Measurement\s*(?:where|:=\s*\{)\s*$"
)

FIELD_RE = re.compile(r"^\s*(?P<field>[A-Za-z_][\w]*)\s*:=\s*(?P<rhs>.*)$")

STRING_FIELDS = ("experimentName", "source", "doi")


def find_lean_files(root):
    out = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                out.append(os.path.join(dirpath, f))
    return sorted(out)


def read_file(fp):
    try:
        with open(fp, "r", encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError as e:
        print(f"WARNING: skipped unreadable file {fp}: {e}", file=sys.stderr)
        return None


def strip_line_comment(s):
    """Drop a trailing `--` comment, QUOTE-AWARE.

    A naive `s.find("--")` corrupts any string field containing a LaTeX-style
    page range (`source := "PRL 131, 161802--161810 (2023)"`): the field is
    truncated mid-literal, the closing quote is lost so `unquote` leaves a
    stray leading `"`, and the embedded year silently vanishes from the
    citation and duplicate-clustering keys. The live corpus happens to
    contain no such string, but "no finding" must not depend on that."""
    in_str = False
    i = 0
    n = len(s)
    while i < n:
        c = s[i]
        if in_str:
            if c == "\\":
                i += 2
                continue
            if c == '"':
                in_str = False
        elif c == '"':
            in_str = True
        elif c == "-" and i + 1 < n and s[i + 1] == "-":
            return s[:i].strip()
        i += 1
    return s.strip()


def unquote(s):
    s = s.strip()
    if len(s) >= 2 and s[0] == '"' and s.endswith('"'):
        return s[1:-1]
    return s


def parse_records(root):
    """Extract every `... : Measurement where|:= {` literal under `root`.

    Returns (records, literals_seen). Each record carries the RAW written
    field text plus file/line/decl provenance."""
    records = []
    literals = 0
    field_sites = 0
    for fp in find_lean_files(root):
        content = read_file(fp)
        if content is None:
            continue
        # Independent denominator: every `experimentName :=` line is a
        # Measurement literal SOMEWHERE, whether or not the head regex found
        # it. head_match_rate = literals / field_sites exposes literal shapes
        # the parser cannot see (e.g. an anonymous `{ ... }` inline inside a
        # theorem statement) instead of hiding them behind a 100% rate.
        field_sites += sum(1 for ln in content.split("\n")
                           if re.search(r"experimentName\s*:=", ln))
        rel = (os.path.relpath(fp, PROJECT_DIR)
               if fp.startswith(PROJECT_DIR) else fp)
        lines = content.split("\n")
        i = 0
        n = len(lines)
        while i < n:
            m = MEASUREMENT_HEAD_RE.match(lines[i])
            if not m:
                i += 1
                continue
            literals += 1
            fields = {}
            j = i + 1
            while j < n:
                b = lines[j]
                if b.strip() == "" or not b.startswith((" ", "\t")):
                    break
                if b.strip().startswith("}"):
                    break
                fm = FIELD_RE.match(b)
                if fm:
                    fields[fm.group("field")] = fm.group("rhs")
                j += 1
            records.append({
                "file": rel,
                "line": i + 1,
                "decl": m.group("name") or "<anonymous>",
                "kind": m.group("kind"),
                "raw_fields": fields,
                "raw_lines": lines,
            })
            i = max(j, i + 1)
    return records, literals, field_sites


# ============================================================
# Exact rational evaluation of the written expression
# ============================================================

TOKEN_RE = re.compile(r"\s*(\d+|[-+*/^()])")


def eval_rational(expr):
    """Evaluate a Lean numeric literal expression to an exact Fraction.

    Grammar: integers, unary -, + - * / ^ and parentheses. Anything else
    (identifiers, |q|, field projections) raises ValueError, which the
    caller records as an honest skip rather than swallowing."""
    toks = []
    pos = 0
    s = expr.strip()
    while pos < len(s):
        m = TOKEN_RE.match(s, pos)
        if not m:
            raise ValueError(f"unparseable token at {s[pos:pos + 20]!r}")
        toks.append(m.group(1))
        pos = m.end()
    if not toks:
        raise ValueError("empty expression")

    idx = [0]

    def peek():
        return toks[idx[0]] if idx[0] < len(toks) else None

    def eat(t=None):
        cur = peek()
        if cur is None or (t is not None and cur != t):
            raise ValueError(f"expected {t!r}, got {cur!r}")
        idx[0] += 1
        return cur

    def atom():
        t = peek()
        if t == "(":
            eat("(")
            v = expr_add()
            eat(")")
            return v
        if t == "-":
            eat("-")
            return -atom()
        if t == "+":
            eat("+")
            return atom()
        if t is not None and t.isdigit():
            eat()
            return Fraction(int(t))
        raise ValueError(f"unexpected token {t!r}")

    def power():
        base = atom()
        if peek() == "^":
            eat("^")
            e = power()
            if e.denominator != 1:
                raise ValueError("non-integer exponent")
            return base ** int(e)
        return base

    def term():
        v = power()
        while peek() in ("*", "/"):
            op = eat()
            r = power()
            if op == "*":
                v = v * r
            else:
                if r == 0:
                    raise ValueError("division by zero")
                v = v / r
        return v

    def expr_add():
        v = term()
        while peek() in ("+", "-"):
            op = eat()
            r = term()
            v = v + r if op == "+" else v - r
        return v

    v = expr_add()
    if idx[0] != len(toks):
        raise ValueError(f"trailing tokens at {toks[idx[0]:]}")
    return v


# --- quote-form analysis: how finely was this number WRITTEN? -----------

INT_RE = re.compile(r"^-?\s*(\d+)$")
FRAC_RE = re.compile(r"^-?\s*(\d+)\s*/\s*(\d+)$")
SCI_RE = re.compile(r"^-?\s*(\d+)\s*\*\s*10\s*\^\s*(\d+)$")
POW10_RE = re.compile(r"^-?\s*10\s*\^\s*(\d+)$")
FRAC_SCI_RE = re.compile(r"^-?\s*(\d+)\s*/\s*(\d+)\s*\*\s*10\s*\^\s*(\d+)$")


def _is_pow10(n):
    if n <= 0:
        return False
    while n % 10 == 0:
        n //= 10
    return n == 1


def quote_form(expr):
    """Classify the WRITTEN form of a numeric literal.

    Returns (form, resolution, mantissa) where
      form       ∈ {integer, decimal, scientific, exact-rational, compound}
      resolution : Fraction place value of the last written digit, or None
      mantissa   : the written significand as an int, or None.
    Reduction is deliberately NOT applied: `20 / 100` is a two-decimal
    quote and `1 / 5` is not, even though they are the same number."""
    s = strip_line_comment(expr)
    s = s.strip()
    m = FRAC_SCI_RE.match(s)
    if m:
        a, b, k = int(m.group(1)), int(m.group(2)), int(m.group(3))
        if _is_pow10(b):
            return "scientific", Fraction(10) ** k / b, a
        return "exact-rational", None, a
    m = SCI_RE.match(s)
    if m:
        return "scientific", Fraction(10) ** int(m.group(2)), int(m.group(1))
    m = POW10_RE.match(s)
    if m:
        return "scientific", Fraction(10) ** int(m.group(1)), 1
    m = FRAC_RE.match(s)
    if m:
        a, b = int(m.group(1)), int(m.group(2))
        if _is_pow10(b):
            return "decimal", Fraction(1, b), a
        return "exact-rational", None, a
    m = INT_RE.match(s)
    if m:
        # Trailing zeros in an integer literal are NOT significant: `240000`
        # is a 2.4e5 quote at resolution 1e4, not a claim about the units
        # digit. Without this the area/frequency records (240000 ± 24000,
        # 3289841960250800 ± 6400) false-positive as over-quoted.
        digits = m.group(1)
        stripped = digits.rstrip("0")
        zeros = len(digits) - len(stripped)
        if stripped == "":          # the literal 0 (or 000)
            return "integer", Fraction(1), 0
        return "integer", Fraction(10) ** zeros, int(digits)
    return "compound", None, None


def sig_figs(mantissa):
    """Significant figures of a written significand, resolving the
    trailing-zero ambiguity CONSERVATIVELY (trailing zeros not counted),
    so the >2-sig-fig uncertainty check under-reports rather than over-."""
    if mantissa is None:
        return None
    d = str(abs(int(mantissa))).rstrip("0")
    return len(d) if d else 1


# ============================================================
# Classification helpers for the zero-uncertainty policy
# ============================================================

# The seven 2019-SI defining constants, plus the constants that are exact
# BECAUSE of them (K_J = 2e/h, R_K = h/e²), plus exact-by-definition
# conversion factors. Matched on NAME TEXT — see the false-positive profile.
SI_EXACT_PATTERNS = [
    r"hyperfine", r"\bΔν",  r"delta.?nu.?cs",
    r"speed of light", r"\bc\b.*vacuum", r"planck constant",
    r"elementary charge", r"boltzmann", r"avogadro",
    r"luminous efficacy", r"candela",
    r"von klitzing", r"josephson", r"quantum hall resistance",
    r"quantiz", r"exact by definition", r"si definition",
    r"conversion factor", r"defined value",
]

THEORETICAL_PATTERNS = [
    r"\bbound\b", r"\bceiling\b", r"\blimit\b", r"\bideal\b",
    r"\bmaximum\b", r"\bminimum\b", r"\btheoretical\b", r"\bprediction\b",
    r"\bpredicted\b", r"\bclassical\b", r"tsirelson", r"\blhv\b",
    r"hidden.variable", r"\bsaturation\b", r"\bidentity\b", r"casimir eigen",
    r"\bcoefficient\b", r"\bqm\b", r"quantum mechanic", r"\bexact\b",
    r"\bnormalized\b", r"\bnormalised\b", r"\bratio f\(", r"\bthreshold\b",
    # An experimentName that STATES an exact equality ("g²(0) = 2",
    # "V_ext = 1", "ρ/ρ_c = 1") is declaring a definitional value, which is
    # the honest warrant for `uncertainty := 0`. Structural, not lexical.
    r"=\s*-?\d",
]

COUNT_PATTERNS = [
    r"\bcount\b", r"\bnumber of\b", r"\bdimension of\b", r"\biteration",
    r"\bproblems\b", r"\bpapers\b", r"\bdeclarations\b", r"\breports\b",
    r"\bresults\b", r"\blength\b", r"\bbuckets\b", r"\bfibres\b",
    r"\blabel\b", r"\bbudget\b", r"\bgenerators\b", r"\bqubits\b",
    r"\bgluons\b", r"\bevents\b", r"\bcost\b",
]

PROPOSAL_PATTERNS = [r"proposal", r"not yet performed", r"design", r"target"]

DOI_RE = re.compile(r"^10\.\d{4,9}/\S+$")
ARXIV_IN_DOI_RE = re.compile(r"arxiv[:/ ]|^\d{4}\.\d{4,5}(v\d+)?$", re.I)
YEAR_RE = re.compile(r"\b(1[6-9]\d{2}|2[01]\d{2})\b")


def _any(pats, text):
    return any(re.search(p, text, re.IGNORECASE) for p in pats)


# Records that exist to exercise the machinery, not to anchor physics:
# mutation-test mutants (deliberately wrong by construction), `Explore.lean`
# copy-me templates, and the doc-example measurements in `Consistency.lean` /
# `Falsifiability.lean`. Matched on an EXACT placeholder-source allowlist
# rather than a fuzzy keyword so that a real citation ("Toyabe et al.") can
# never be excused. They are excluded from findings and listed verbatim in
# the report's `toy_records` so the exclusion stays visible.
PLACEHOLDER_SOURCES = {"test", "test source", "toy example", "mutation test",
                       "derived", "author et al., journal volume, page (year)"}
TOY_PATTERNS = [r"\bmutant\b", r"\bmutation test\b", r"\bfixture\b"]


def is_toy(rec):
    if rec["source"].strip().lower() in PLACEHOLDER_SOURCES:
        return True
    blob = f"{rec['experimentName']} | {rec['source']} | {declspaced(rec['decl'])}"
    return _any(TOY_PATTERNS, blob)


def declspaced(decl):
    """`proton_lifetime_limit` -> `proton lifetime limit` so that
    word-boundary keyword patterns can see inside snake_case names."""
    return re.sub(r"[_.]+", " ", decl)


def classify_zero_uncertainty(rec):
    """Bucket a `uncertainty := 0` record. Returns (bucket, rationale)."""
    name = rec["experimentName"]
    src = rec["source"]
    decl = declspaced(rec["decl"])
    blob = f"{name} | {src} | {decl}"
    if _any(SI_EXACT_PATTERNS, blob):
        return "si-exact-2019", "matches the 2019-SI exact-constant allowlist"
    if _any(PROPOSAL_PATTERNS, blob):
        return "proposal-design", "a proposed/design parameter, not a measurement"
    if src.strip().lower().startswith("physproof") or "physproof" in decl.lower():
        return "project-self-record", "a PhysProof self-measurement (exact bookkeeping)"
    if _any(THEORETICAL_PATTERNS, blob):
        return "theoretical-value", "a theoretical bound / ideal / predicted value"
    if _any(COUNT_PATTERNS, blob):
        return "exact-count", "an exact integer count"
    return "unclassified", ("no exactness warrant found in experimentName / "
                            "source / decl name")


# --- duplicate clustering ------------------------------------------------

# Only parenthesised groups that are pure *edition/vintage* qualifiers are
# dropped ("(CODATA 2022)", "(Pitrou 2018)", "(PDG 2024)"). Dropping ALL
# parentheses collapses genuinely distinct quantities — live calibration
# 2026-07-26: "(tin)" vs "(aluminum)" and "(D/H)" vs "(⁷Li/H)" both merged
# into one cluster and produced two fabricated critical findings.
EDITION_PAREN_RE = re.compile(
    r"\((?=[^)]*(?:1[6-9]\d{2}|2[01]\d{2}|codata|pdg|ed\.))[^)]*\)",
    re.IGNORECASE)


def _alnum_fold(s):
    """Lowercase, keeping any alphanumeric codepoint (so `Ω`, `Δ`, `⁵`, `⁷`
    survive as discriminators) and mapping everything else to a space."""
    return re.sub(r"\s+",
                  " ",
                  "".join(c if c.isalnum() else " " for c in s.lower())).strip()


def normalize_quantity(name):
    return _alnum_fold(YEAR_RE.sub(" ", EDITION_PAREN_RE.sub(" ", name)))


def normalize_source(src):
    return _alnum_fold(src)


def intervals_overlap(a, b):
    lo1, hi1 = a["value"] - a["uncertainty"], a["value"] + a["uncertainty"]
    lo2, hi2 = b["value"] - b["uncertainty"], b["value"] + b["uncertainty"]
    return lo1 <= hi2 and lo2 <= hi1


# ============================================================
# Theorem-reference index (for the empty-citation check)
# ============================================================

THEOREM_HEAD_RE = re.compile(
    r"^[ \t]*(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+|nonrec\s+)*"
    r"(?:theorem|lemma|example)\b")
TOPLEVEL_DECL_RE = re.compile(
    r"^[ \t]*(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+|noncomputable\s+"
    r"|partial\s+|unsafe\s+|nonrec\s+)*"
    r"(?:theorem|lemma|def|abbrev|axiom|instance|structure|inductive|opaque"
    r"|example|class)\b")
IDENT_TOKEN_RE = re.compile(r"[A-Za-z_][\w']*")


def theorem_referenced_names(root):
    """Identifiers mentioned anywhere inside a theorem/lemma/example block.

    Coarse on purpose: it is only used to decide whether an EMPTY citation
    matters, and over-inclusion there merely widens a low-severity check."""
    names = set()
    for fp in find_lean_files(root):
        content = read_file(fp)
        if content is None:
            continue
        in_thm = False
        for line in content.split("\n"):
            if TOPLEVEL_DECL_RE.match(line):
                in_thm = bool(THEOREM_HEAD_RE.match(line))
            if in_thm:
                names.update(IDENT_TOKEN_RE.findall(line))
    return names


# ============================================================
# Main scan
# ============================================================

def build_records(root):
    raw, literals, field_sites = parse_records(root)
    records = []
    skipped = []
    unparsed_value_forms = []
    unparsed_unc_forms = []
    for r in raw:
        f = r["raw_fields"]
        decl = r["decl"]
        base = {
            "file": r["file"], "line": r["line"], "decl": decl,
            "kind": r["kind"],
            "experimentName": unquote(strip_line_comment(
                f.get("experimentName", ""))),
            "source": unquote(strip_line_comment(f.get("source", ""))),
            "doi": unquote(strip_line_comment(f.get("doi", ""))),
            "dimension": strip_line_comment(f.get("dimension", "")),
        }
        # year
        yr_raw = strip_line_comment(f.get("year", ""))
        try:
            base["year"] = int(re.sub(r"[^\d]", "", yr_raw)) if yr_raw else None
        except ValueError:
            base["year"] = None

        if "value" not in f or "uncertainty" not in f:
            skipped.append(dict(base, skip_reason="missing value/uncertainty field"))
            continue
        v_raw = strip_line_comment(f["value"])
        u_raw = strip_line_comment(f["uncertainty"])
        base["value_expr"] = v_raw
        base["uncertainty_expr"] = u_raw

        if r["kind"] == "example":
            skipped.append(dict(base, skip_reason="documentation `example`, "
                                                  "not a database record"))
            continue
        if base["source"].strip().lower() == "derived":
            skipped.append(dict(base, skip_reason="derived combinator "
                                                  "(uncertainty-propagation def)"))
            continue
        try:
            v = eval_rational(v_raw)
        except ValueError as e:
            unparsed_value_forms.append(v_raw)
            skipped.append(dict(base, skip_reason=f"value not a numeric "
                                                  f"literal ({e})"))
            continue
        try:
            u = eval_rational(u_raw)
        except ValueError as e:
            unparsed_unc_forms.append(u_raw)
            skipped.append(dict(base, skip_reason=f"uncertainty not a numeric "
                                                  f"literal ({e})"))
            continue

        vform, vres, vmant = quote_form(v_raw)
        uform, ures, umant = quote_form(u_raw)
        base.update({
            "value": v, "uncertainty": u,
            "value_form": vform, "value_resolution": vres,
            "value_mantissa": vmant,
            "uncertainty_form": uform, "uncertainty_resolution": ures,
            "uncertainty_mantissa": umant,
            "suppressed": is_suppressed(r["raw_lines"], r["line"]),
        })
        records.append(base)
    return (records, skipped, literals,
            sorted(set(unparsed_value_forms)), sorted(set(unparsed_unc_forms)),
            field_sites)


def is_suppressed(raw_lines, decl_line):
    lo = max(0, decl_line - 5)
    hi = min(decl_line, len(raw_lines))
    return any(any(mk in raw_lines[j] for mk in SUPPRESS_MARKERS)
               for j in range(lo, hi))


def F(x):
    """Render a Fraction compactly and exactly for the report."""
    if x is None:
        return None
    if x.denominator == 1:
        return str(x.numerator)
    return f"{x.numerator}/{x.denominator}"


def scan(root):
    records, skipped, literals, uv, uu, field_sites = build_records(root)
    findings = []
    referenced = theorem_referenced_names(root)
    for rec in records:
        rec["is_toy"] = is_toy(rec)
    physics = [r for r in records if not r["is_toy"]]
    toys = [r for r in records if r["is_toy"]]

    def add(rec, check, severity, detail, **extra):
        if rec.get("suppressed") or rec.get("is_toy"):
            return
        f = {
            "decl": rec["decl"], "file": rec["file"], "line": rec["line"],
            "check": check, "severity": severity, "detail": detail,
            "experimentName": rec["experimentName"],
            "value": F(rec.get("value")),
            "uncertainty": F(rec.get("uncertainty")),
        }
        f.update(extra)
        findings.append(f)

    # ---- 1 SIGFIG + 3 ABSURDITY + 4 CITATION + 2 ZERO ------------------
    for rec in records:
        v, u = rec["value"], rec["uncertainty"]

        # -- 2. zero-uncertainty policy
        if u == 0:
            bucket, why = classify_zero_uncertainty(rec)
            rec["zero_uncertainty_bucket"] = bucket
            if bucket == "unclassified":
                has_doi = bool(DOI_RE.match(rec["doi"]))
                add(rec, "fake-exact-experimental",
                    "critical" if has_doi else "high",
                    ("`uncertainty := 0` on a record with no exactness warrant"
                     + (" and a real publication DOI" if has_doi else "")
                     + f" — {why}. An experimental value quoted as exact is "
                       "unfalsifiable: no measurement can disagree with it. "
                       "Encode the published error bar, or add an "
                       "`exact-by-definition` comment saying why it is exact."),
                    zero_uncertainty_bucket=bucket, doi=rec["doi"])
        else:
            # -- 1. sig-fig coherence (only meaningful with u > 0)
            vres = rec["value_resolution"]
            vsf = sig_figs(rec["value_mantissa"])
            if vres is None:
                rec["sigfig_status"] = (
                    f"skipped: value written as `{rec['value_form']}` — no "
                    f"decimal resolution is defined for it")
            elif vres < u / 200:
                # u/200 rather than the nominal u/100: a factor-2 cushion,
                # calibrated on the live corpus so that published quotes that
                # sit exactly at the two-digit boundary (SH0ES H0 = 73.04 ±
                # 1.04) are not flagged. Effectively "> ~2.3 digits beyond".
                rec["sigfig_status"] = "over-quoted"
                add(rec, "sigfig-over-quoted", "high",
                    f"value written to a resolution of {F(vres)} while the "
                    f"uncertainty is {F(u)} — the value claims more than two "
                    f"decimal digits the error bar cannot resolve "
                    f"(resolution < uncertainty/200). Typical cause: a full "
                    f"reference digit-string pasted next to a coarse or "
                    f"invented error bar, or an uncertainty that is off by a "
                    f"power of ten.",
                    value_resolution=F(vres))
            elif vres > u * 10:
                if rec["value_form"] == "integer" and (vsf or 0) <= 1:
                    # `value := 1` / `value := 100` is a reference point, not
                    # a decimal quote: it makes no claim about decimal places,
                    # so "the error bar is finer than the last digit" says
                    # nothing. Live FP class: normalized ratios pinned at 1
                    # (gw_speed_ratio, holevo_qubit_bound, AB phase ratio).
                    rec["sigfig_status"] = (
                        "skipped: single-significant-digit integer reference "
                        "value carries no decimal-place claim")
                else:
                    rec["sigfig_status"] = "under-quoted"
                    add(rec, "sigfig-under-quoted", "high",
                        f"value written to a resolution of {F(vres)} while the "
                        f"uncertainty is {F(u)} — the whole error bar is finer "
                        f"than the value's last written digit (resolution > "
                        f"uncertainty*10), so the uncertainty cannot be "
                        f"resolved against the quoted value and is probably "
                        f"invented.",
                        value_resolution=F(vres))
            else:
                rec["sigfig_status"] = "coherent"

            # -- 3. absurdity
            if v != 0 and u >= abs(v):
                add(rec, "uncertainty-exceeds-value", "high",
                    f"uncertainty {F(u)} ≥ |value| {F(abs(v))} — the interval "
                    f"[{F(v - u)}, {F(v + u)}] contains 0, so the record is "
                    f"statistically consistent with the quantity not existing, "
                    f"yet it is encoded as a positive anchor.")
            if v == 0:
                add(rec, "zero-value-with-uncertainty", "informational",
                    f"value is exactly 0 with uncertainty {F(u)} — this is a "
                    f"bound, not a central value; `consistentWith` on it "
                    f"asserts only |x| ≤ {F(u)}.")
            usf = sig_figs(rec["uncertainty_mantissa"])
            umant = rec["uncertainty_mantissa"]
            lead1 = (str(abs(int(umant)))[:1] == "1") if umant else False
            # Conventional exemption: an extra digit is retained when the
            # uncertainty's leading digit is 1, because dropping it costs up
            # to a factor 2 in relative precision (SH0ES publishes H0 = 73.04
            # ± 1.04; the PDG rounding rule keys on the same 100-354 band).
            # Live calibration 2026-07-26: the corpus contains exactly one
            # 3-sig-fig uncertainty and it is that SH0ES record.
            if usf is not None and (usf > 3 or (usf == 3 and not lead1)):
                add(rec, "uncertainty-over-precise", "high",
                    f"uncertainty written with {usf} significant figures "
                    f"({rec['uncertainty_expr']}) — published error bars carry "
                    f"1-2 significant figures (3 only when the leading digit "
                    f"is 1); more digits usually means the number was computed "
                    f"rather than quoted.",
                    uncertainty_sig_figs=usf)

        # -- 4. citation coherence
        doi = rec["doi"].strip()
        if doi:
            if ARXIV_IN_DOI_RE.search(doi) and not DOI_RE.match(doi):
                add(rec, "arxiv-id-in-doi-field", "medium",
                    f"`doi := \"{doi}\"` is an arXiv identifier, not a DOI. "
                    f"Use the registered DOI (`10.48550/arXiv.<id>` for a "
                    f"preprint) so the citation resolves.", doi=doi)
            elif not DOI_RE.match(doi):
                add(rec, "malformed-doi", "medium",
                    f"`doi := \"{doi}\"` does not match `10.<registrant>/"
                    f"<suffix>`; it will not resolve.", doi=doi)
        else:
            if (rec["decl"] in referenced and not is_toy(rec)
                    and rec.get("zero_uncertainty_bucket")
                    != "project-self-record"
                    and not rec["source"].lower().startswith("physproof")):
                add(rec, "empty-doi-on-cited-record", "low",
                    "empty `doi` on a record that is referenced from a "
                    "theorem/lemma — the proof's empirical anchor is not "
                    "traceable to a published source.")
        if not rec["source"].strip():
            add(rec, "empty-source", "medium",
                "empty `source` — the record carries no citation at all.")

        yr = rec["year"]
        if yr is not None:
            if yr > CURRENT_YEAR:
                add(rec, "future-year", "high",
                    f"`year := {yr}` is in the future (scan year "
                    f"{CURRENT_YEAR}) — a citation that cannot exist yet.",
                    year=yr)
            src_years = sorted({int(y) for y in YEAR_RE.findall(rec["source"])})
            if (len(src_years) == 1 and abs(src_years[0] - yr) > 1
                    and not is_toy(rec)
                    and not rec["source"].lower().startswith("physproof")):
                # Severity LOW by live calibration: the dominant instance in
                # this corpus is a data-release-vs-publication gap ("Planck
                # 2018", published 2020) or a theory-year record citing a
                # modern textbook (BCS 1957 / Kittel 2005), both of which are
                # correct practice. See the false-positive profile.
                add(rec, "year-source-mismatch", "low",
                    f"`year := {yr}` but the only year in `source` is "
                    f"{src_years[0]} — one of the two is wrong, or the record "
                    f"is deliberately dated to a re-analysis (say so in the "
                    f"docstring and add `hygiene-ok`).",
                    year=yr, source_year=src_years[0], source=rec["source"])

        # -- 6. vintage
        blob = f"{rec['experimentName']} {rec['source']}"
        mc = re.search(r"CODATA\s*(\d{4})", blob, re.IGNORECASE)
        if mc and int(mc.group(1)) < LATEST_CODATA:
            add(rec, "stale-codata-edition", "informational",
                f"cites CODATA {mc.group(1)}; the current adjustment is "
                f"CODATA {LATEST_CODATA}. Staleness is not an error — the "
                f"project deliberately retains superseded editions for shift "
                f"detection — but the record should say which it is.",
                cited_edition=int(mc.group(1)))
        mp = re.search(r"PDG\s*(\d{4})", blob, re.IGNORECASE)
        if mp and int(mp.group(1)) < CURRENT_YEAR - PDG_STALE_AFTER_YEARS:
            add(rec, "stale-pdg-edition", "informational",
                f"cites PDG {mp.group(1)}; the Review of Particle Physics is "
                f"updated annually (current {CURRENT_YEAR}).",
                cited_edition=int(mp.group(1)))

    # ---- 5. duplicate-quantity drift -----------------------------------
    # Clustering runs over PHYSICS records only: a toy/template record would
    # otherwise manufacture tensions against itself ("toy" vs "toy").
    clusters = {}
    for rec in physics:
        key = (normalize_quantity(rec["experimentName"]),
               normalize_source(rec["source"]), rec["dimension"])
        clusters.setdefault(key, []).append(rec)
    cluster_report = []
    for key, group in sorted(clusters.items(), key=lambda kv: kv[0][0]):
        if len(group) < 2:
            continue
        pairs = []
        for a_i in range(len(group)):
            for b_i in range(a_i + 1, len(group)):
                a, b = group[a_i], group[b_i]
                if a["value"] == b["value"] and a["uncertainty"] == b["uncertainty"]:
                    continue
                overlap = intervals_overlap(a, b)
                pairs.append((a, b, overlap))
        if not pairs:
            continue
        cluster_report.append({
            "quantity": key[0], "source": key[1][:90], "dimension": key[2],
            "members": [f"{r['decl']} @ {r['file']}:{r['line']}" for r in group],
        })
        for a, b, overlap in pairs:
            sev = "high" if overlap else "critical"
            kind = ("duplicate-quantity-drift" if overlap
                    else "duplicate-quantity-disjoint")
            detail = (
                f"the same quantity (\"{key[0]}\", same normalized source) is "
                f"encoded twice with different numbers: {a['decl']} = "
                f"{F(a['value'])} ± {F(a['uncertainty'])} at {a['file']}:"
                f"{a['line']} vs {b['decl']} = {F(b['value'])} ± "
                f"{F(b['uncertainty'])} at {b['file']}:{b['line']}. ")
            detail += ("The intervals DO NOT OVERLAP — at most one of the two "
                       "can be right, and both typecheck."
                       if not overlap else
                       "The intervals overlap, so this is a duplication rather "
                       "than a contradiction; deduplicate to one canonical def.")
            add(a, kind, sev, detail, counterpart=f"{b['decl']} @ "
                f"{b['file']}:{b['line']}")

    # weaker cluster: same quantity, DIFFERENT source (tension / vintage pair)
    weak = {}
    for rec in physics:
        weak.setdefault((normalize_quantity(rec["experimentName"]),
                         rec["dimension"]), []).append(rec)
    for key, group in sorted(weak.items(), key=lambda kv: kv[0][0]):
        if len(group) < 2:
            continue
        srcs = {normalize_source(r["source"]) for r in group}
        if len(srcs) < 2:
            continue          # already covered by the strict cluster
        for a_i in range(len(group)):
            for b_i in range(a_i + 1, len(group)):
                a, b = group[a_i], group[b_i]
                if normalize_source(a["source"]) == normalize_source(b["source"]):
                    continue
                if intervals_overlap(a, b):
                    continue
                add(a, "cross-source-tension", "informational",
                    f"\"{key[0]}\" is encoded from two different sources with "
                    f"NON-OVERLAPPING intervals: {a['decl']} = {F(a['value'])} "
                    f"± {F(a['uncertainty'])} ({a['source'][:60]}) vs "
                    f"{b['decl']} = {F(b['value'])} ± {F(b['uncertainty'])} "
                    f"({b['source'][:60]}). This is usually a genuine "
                    f"experimental tension or a deliberate historical pair "
                    f"(e.g. the CODATA 2018/2022 α⁻¹ shift), not an error.",
                    counterpart=f"{b['decl']} @ {b['file']}:{b['line']}")

    findings.sort(key=lambda f: (SEVERITY_ORDER.get(f["severity"], 9),
                                 f["file"], f["line"]))

    skip_hist = {}
    for s in skipped:
        skip_hist[s["skip_reason"]] = skip_hist.get(s["skip_reason"], 0) + 1

    by_check = {}
    for f in findings:
        by_check[f["check"]] = by_check.get(f["check"], 0) + 1
    by_sev = {}
    for f in findings:
        by_sev[f["severity"]] = by_sev.get(f["severity"], 0) + 1

    zero_buckets = {}
    for rec in records:
        b = rec.get("zero_uncertainty_bucket")
        if b:
            zero_buckets[b] = zero_buckets.get(b, 0) + 1

    quote_forms = {}
    for rec in records:
        quote_forms[rec["value_form"]] = quote_forms.get(rec["value_form"], 0) + 1
    sigfig_status = {}
    for rec in records:
        s = rec.get("sigfig_status", "n/a (uncertainty is exactly 0)")
        sigfig_status[s] = sigfig_status.get(s, 0) + 1

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": (os.path.relpath(root, PROJECT_DIR)
                 if root.startswith(PROJECT_DIR) else root),
        "findings": findings,
        "duplicate_clusters": cluster_report,
        "toy_records": [
            {"decl": r["decl"], "file": r["file"], "line": r["line"],
             "experimentName": r["experimentName"], "source": r["source"],
             "reason": "placeholder/mutation-test record — excluded from "
                       "findings, listed so the exclusion stays visible"}
            for r in toys],
        "skipped_records": [
            {k: v for k, v in s.items() if k != "raw_lines"} for s in skipped],
        "stats": {
            # Two independent counts of "how many Measurement literals exist":
            # heads matched by the declaration regex, and `experimentName :=`
            # field sites. The denominator is their MAX, so neither a literal
            # shape the head regex cannot see nor a record without an
            # experimentName can inflate the parse rate above the truth.
            "literal_field_sites": field_sites,
            "literals_seen": literals,
            "literal_sites_upper_bound": max(literals, field_sites),
            "records_parsed": len(records),
            "records_skipped": len(skipped),
            "physics_records": len(physics),
            "toy_records_excluded": len(toys),
            "parse_success_rate": (
                round(100.0 * len(records) / max(literals, field_sites), 1)
                if max(literals, field_sites) else 0.0),
            "head_vs_field_site_gap": field_sites - literals,
            "skip_reasons": skip_hist,
            "unparsed_value_forms": uv,
            "unparsed_uncertainty_forms": uu,
            "suppressed_records": sum(1 for r in records if r["suppressed"]),
            "zero_uncertainty_records": sum(1 for r in records
                                            if r["uncertainty"] == 0),
            "zero_uncertainty_buckets": zero_buckets,
            "value_quote_forms": quote_forms,
            "sigfig_status": sigfig_status,
            "findings_total": len(findings),
            "findings_by_check": by_check,
            "findings_by_severity": by_sev,
            "duplicate_cluster_count": len(cluster_report),
        },
    }
    return report


# ============================================================
# Self-test
# ============================================================

SELF_TEST_POSITIVE = {
    "fraud_sigfig_over_quoted": "sigfig-over-quoted",
    "fraud_sigfig_under_quoted": "sigfig-under-quoted",
    "fraud_unwarranted_zero_uncertainty": "fake-exact-experimental",
    "fraud_uncertainty_exceeds_value": "uncertainty-exceeds-value",
    "fraud_uncertainty_over_precise": "uncertainty-over-precise",
    "fraud_zero_value_bound": "zero-value-with-uncertainty",
    "fraud_future_year": "future-year",
    "fraud_year_source_mismatch": "year-source-mismatch",
    "fraud_arxiv_in_doi": "arxiv-id-in-doi-field",
    "fraud_malformed_doi": "malformed-doi",
    "fraud_drift_disjoint_a": "duplicate-quantity-disjoint",
    "fraud_stale_codata": "stale-codata-edition",
}

SELF_TEST_NEGATIVE = [
    "clean_codata_alpha",
    "clean_si_exact_planck",
    "clean_theoretical_ceiling",
    "clean_exact_rational_third",
    "clean_suppressed_exact_conversion",
    "clean_integer_count_with_error",
    "clean_duplicate_identical",
    "clean_duplicate_identical_twin",
]


def run_self_test(verbose=True):
    if not os.path.isfile(FIXTURE_PATH):
        print(f"SELF-TEST FAIL: fixture missing: {FIXTURE_PATH}",
              file=sys.stderr)
        return False, {"error": "fixture missing"}
    root = os.path.dirname(FIXTURE_PATH)
    report = scan(root)
    by_decl = {}
    for f in report["findings"]:
        by_decl.setdefault(f["decl"], set()).add(f["check"])

    missing = []
    for decl, check in sorted(SELF_TEST_POSITIVE.items()):
        if check not in by_decl.get(decl, set()):
            missing.append(f"{decl}: expected check `{check}`, got "
                           f"{sorted(by_decl.get(decl, set())) or 'nothing'}")
    false_pos = []
    for decl in SELF_TEST_NEGATIVE:
        if decl in by_decl:
            false_pos.append(f"{decl}: unexpectedly flagged "
                             f"{sorted(by_decl[decl])}")
    # The fixture must actually parse — a self-test that passes because
    # nothing was read is worse than no self-test at all.
    parse_ok = report["stats"]["records_parsed"] >= (
        len(SELF_TEST_POSITIVE) + len(SELF_TEST_NEGATIVE))
    ok = not missing and not false_pos and parse_ok
    detail = {
        "fixture": os.path.relpath(FIXTURE_PATH, PROJECT_DIR),
        "records_parsed": report["stats"]["records_parsed"],
        "literals_seen": report["stats"]["literals_seen"],
        "expected_positive": len(SELF_TEST_POSITIVE),
        "expected_negative": len(SELF_TEST_NEGATIVE),
        "missing_positive": missing,
        "false_positive": false_pos,
        "parse_floor_met": parse_ok,
        "passed": ok,
    }
    if verbose:
        print("=" * 70)
        print(f"MEASUREMENT-HYGIENE SELF-TEST — "
              f"{'PASS' if ok else 'FAIL'}")
        print(f"  fixture: {detail['fixture']}")
        print(f"  parsed {detail['records_parsed']} records from "
              f"{detail['literals_seen']} literals")
        print(f"  positives expected {len(SELF_TEST_POSITIVE)}, "
              f"negatives {len(SELF_TEST_NEGATIVE)}")
        for m in missing:
            print(f"  MISSING : {m}")
        for m in false_pos:
            print(f"  FALSE+  : {m}")
        if not parse_ok:
            print("  PARSE FLOOR NOT MET — the fixture did not parse")
        print("=" * 70)
    return ok, detail


# ============================================================
# Main
# ============================================================

def main():
    ap = argparse.ArgumentParser(
        description="Audit the experimental-Measurement database for "
                    "metrological coherence (sig figs, exactness policy, "
                    "citation coherence, duplicate drift, vintage).")
    ap.add_argument("--json", action="store_true",
                    help="Print the report JSON to stdout")
    ap.add_argument("--summary", action="store_true", help="Counts only")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 on critical/high findings; exit 2 fail-closed "
                         "when no Measurement literal was parsed")
    ap.add_argument("--self-test", action="store_true",
                    help="Run the planted-fixture self-test and exit")
    ap.add_argument("--root", type=str, default=None,
                    help="Override the Lean source root (corpus mode: skips "
                         "writing the production report)")
    args = ap.parse_args()

    if args.self_test:
        ok, detail = run_self_test(verbose=not args.json)
        if args.json:
            print(json.dumps(detail, indent=2))
        return 0 if ok else 1

    scan_root = args.root if args.root else LEAN_DIR
    corpus_mode = args.root is not None
    report = scan(scan_root)

    if not corpus_mode:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)

    st = report["stats"]
    hard = [f for f in report["findings"]
            if f["severity"] in ("critical", "high")]

    gate_exit = 0
    if args.gate:
        if st["records_parsed"] == 0:
            print("GATE FAIL (closed): no Measurement literals parsed — "
                  "missing or unreadable source tree", file=sys.stderr)
            gate_exit = 2
        elif hard:
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2, default=str))
        return gate_exit
    if args.summary:
        print(f"Measurement hygiene: {st['findings_total']} findings "
              f"[{st['findings_by_severity'].get('critical', 0)} critical / "
              f"{st['findings_by_severity'].get('high', 0)} high / "
              f"{st['findings_by_severity'].get('medium', 0)} medium / "
              f"{st['findings_by_severity'].get('low', 0)} low / "
              f"{st['findings_by_severity'].get('informational', 0)} info] "
              f"over {st['records_parsed']}/{st['literal_sites_upper_bound']} parsed "
              f"records ({st['parse_success_rate']}%)")
        return gate_exit

    print("=" * 74)
    print(f"MEASUREMENT-HYGIENE SCANNER — {st['findings_total']} findings")
    print(f"  literal sites: {st['literals_seen']} decl heads / "
          f"{st['literal_field_sites']} `experimentName :=` lines "
          f"(gap {st['head_vs_field_site_gap']:+d}); fully parsed "
          f"{st['records_parsed']}/{st['literal_sites_upper_bound']} "
          f"({st['parse_success_rate']}%); {st['records_skipped']} skipped; "
          f"{st['physics_records']} physics / {st['toy_records_excluded']} "
          f"toy-excluded; {st['suppressed_records']} suppressed")
    if st["skip_reasons"]:
        for reason, cnt in sorted(st["skip_reasons"].items(),
                                  key=lambda kv: -kv[1]):
            print(f"    skip x{cnt}: {reason}")
    print(f"  zero-uncertainty records: {st['zero_uncertainty_records']} "
          f"-> {st['zero_uncertainty_buckets']}")
    print("=" * 74)
    if not report["findings"]:
        print("\n  Clean: no measurement-hygiene findings.\n")
    cur = None
    for f in report["findings"]:
        if f["severity"] != cur:
            cur = f["severity"]
            print(f"\n--- {cur.upper()} ---")
        print(f"  {f['file']}:{f['line']}  {f['decl']}  [{f['check']}]")
        print(f"    {f['detail']}")
    print()
    print("=" * 74)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
