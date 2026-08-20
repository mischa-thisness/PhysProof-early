#!/usr/bin/env python3
"""
detect-empirical-slack.py — the EMPIRICAL DISCRIMINATION INDEX.

A `PhysProof/Validation/` consistency claim proves `measurement.interval ⊆
theoretical_bound`. Whether that theorem is *science* depends entirely on how
close the data came to violating the bound. `[0, 6.9×10⁴⁵]` cannot be violated
by a measurement of `10²⁶ ± 10²⁵`; the theorem is honest, machine-checked, and
carries almost no empirical content. The Aware Sun paper argues exactly this in
PROSE ("19–44 orders of magnitude"). Nothing measured it mechanically. This
does.

Per consistency claim the script computes, in exact `Fraction` arithmetic:

    M              = [value − uncertainty, value + uncertainty]
    B              = the parsed theoretical bound
    slack_decades  = log10( width(B) / width(M) )        (+inf if B unbounded)
    approach_margin= log10( dist(M, nearest B endpoint) / width(M) )
                     — how many measurement-widths of room the data had
                       before the theorem would have broken.

Classification (on `approach_margin`):

    DISCRIMINATING          ≤ 1 decade    — the test could plausibly have failed
    WEAK                    1 – 6 decades
    NON_DISCRIMINATING      > 6 decades
    UNFALSIFIABLE_BY_WIDTH  B = univ, or no informative finite endpoint at all

Four book-keeping classes exist so that nothing is silently forced into the
four discrimination classes:

    SELF_BANDED_TAUTOLOGY  the bound IS the measurement's own ±σ window, so
                           the claim is `M ⊆ M`. Both margins are exactly 0,
                           which the discrimination scale would read as
                           "maximally discriminating" — precisely backwards.
                           23 live claims (43 syntactic sites); some already
                           disclose it in-source ("self-band, named honestly";
                           "a tautology that witnesses the pattern"). Counted
                           as a finding.
    UNDEFINED_ZERO_WIDTH   uncertainty = 0 — "measurement widths" is undefined.
    NEGATED_CLAIM          the site sits under a negation (a Popper falsifier
                           asserting *in*consistency); the metric's semantics
                           is inverted. All three surface forms are recognised:
                           `¬ (m.consistentWith B)`, `Not (m.consistentWith B)`
                           and `m.consistentWith B → False`.
    HYPOTHESIS_POSITION    the site is inside a binder, e.g. the
                           `(hT : T → m.consistentWith B) : ¬ T` falsify idiom.
                           The theorem asserts neither consistency nor its
                           negation, so it is not scored.

The positivity-floor rule (a deliberate, disclosed deviation)
------------------------------------------------------------
A LOWER endpoint of exactly `0` under a measurement interval lying entirely
above `0` is a *definitional* floor, not a theoretical threshold: a rate, an
energy, a count or a probability cannot be negative, so "the data did not go
below zero" is not a test anybody could fail. Left in, it dominates the metric —
ANY measurement with ≳10 % relative uncertainty sits within ~0.7 decades of
zero, so every `Set.Icc 0 <huge>` bound would score DISCRIMINATING on its
vacuous side. The classifier therefore drops such an endpoint from the
"nearest endpoint" search (and the mirror case: a `0` UPPER endpoint over a
wholly-negative measurement). Both numbers are reported:
`approach_margin_raw` is the literal nearest-endpoint value with no exclusion,
`approach_margin` is the classified one. `binding_side` and
`positivity_floor_excluded` say which rule fired on each claim.

What counts as a finding
------------------------
Findings are claims classified NON_DISCRIMINATING, UNFALSIFIABLE_BY_WIDTH or
SELF_BANDED_TAUTOLOGY without a `slack-by-design` marker. **A finding is not an
accusation of dishonesty.** A wide bound is often the honest and intended point (the Aware
Sun order-of-magnitude arguments are the canonical case, and are exactly what
the suppression marker is for). A finding says: *this theorem's empirical
content is small; if you meant it to discriminate, tighten it; if you meant the
width, say so in source.*

Separately, `containment_violations` lists claims where the parsed literals say
`M ⊄ B` even though the source asserts consistency. That is either a genuine
statement bug or — far more likely — a parser/semantics mismatch (unit rescaling
between the `Measurement` and the bound, a `change`d goal, a projection this
scanner cannot see). Each one must be opened by hand before it is believed.
`--gate` fails on containment violations, on an empty scan (fail-closed,
exit 2), and — when `--min-coverage PCT` is supplied — on a coverage
regression. It never gates on the discrimination classes themselves: this is a
metric, and gating a metric would create exactly the Goodhart pressure the
project's own `ProofEconomy/Goodhart.lean` warns about.

Suppression: a `slack-by-design` comment within 6 lines above (or on) the
CLAIM SITE — the `consistentWith` / `theoreticalBound :=` line itself, which
for a `change`-form theorem is inside the proof body, not the theorem head —
suppresses findings for that claim (mirrors `vacuous-by-design` in
detect-vacuous.py and `degenerate-by-design` in detect-degenerate-witness.py).
A marker on ANY site of a de-duplicated claim suppresses the whole claim.
Zero live sites currently carry the marker, so the live finding count is
unfiltered.

One claim, several sites
------------------------
The same `(measurement, bound)` pair is routinely written twice in one file —
once as a `TestablePrediction` instance's `theoreticalBound :=` field and once
as the `change m.consistentWith (B)` step of the theorem that proves it — and
occasionally three times. Those are ONE claim about the data and are reported
once, with `sites` counting the occurrences and `also_at` naming the extra
declarations. Merging is per `(file, measurement, normalised bound, negated,
hypothesis)`, so two genuinely distinct theorems asserting exactly the same
containment in the same file also merge; fix the bound once and both move.
On the live corpus this collapses 540 sites to 356 claims and 70 finding rows
to 42 findings.

Bound shapes parsed
-------------------
`Set.Icc a b`, `Set.Ico a b`, `Set.Ioc a b`, `Set.Ioo a b`, `Set.Ici a`,
`Set.Ioi a`, `Set.Iic b`, `Set.Iio b`, `Set.univ`. Endpoints may be integer or
decimal literals, `p / q`, `a * 10 ^ n`, parenthesised arithmetic, Lean type
ascriptions (`(69 : ℚ)`), and the constants `Real.pi`, `Real.sqrt e`,
`Real.log e`, `Real.exp e` (evaluated to double precision and flagged
`approximate_endpoints`). A bare identifier endpoint is resolved through ONE
level of `def` indirection; deeper chains are a parse failure. Every failure is
recorded in `unparsed` with its raw text and reason — coverage (`parsed / total`)
is printed at the top of `--summary`, because a metric computed over a silently
filtered subset would be a lie.

False-positive profile (documented honestly)
--------------------------------------------
- **Unit-scaled bounds.** A `Measurement` may store a value in one unit while
  the bound is stated in another and the theorem bridges them with a factor the
  scanner cannot see. Slack, margin, and `containment_violations` are all wrong
  in that case. This is the dominant expected FP class for violations.
- **Bounds that are wide ON PURPOSE.** Order-of-magnitude arguments, "the
  biosphere is nowhere near the Sun's ceiling" claims, and sanity floors are
  legitimately non-discriminating; the class is correct and the *finding* is
  noise. Suppress with `slack-by-design`.
- **`Set.Icc 0 1` on probabilities/visibilities.** Both endpoints are
  definitional. The positivity-floor rule removes the lower one; the upper one
  is kept (this scanner has no way to know the quantity is bounded by 1 a
  priori), so such claims can score WEAK/DISCRIMINATING on a vacuous side.
- **Zero-uncertainty measurements** (30 live claims) land in `UNDEFINED_ZERO_WIDTH`
  and contribute nothing to the profile. That is deliberate — an exact-value
  containment is not an empirical test in measurement-widths — but it does mean
  the profile silently covers fewer claims than the corpus contains.
- **One-sided data-set edges.** A bound endpoint written as `value + σ` (e.g.
  `HolevoQubitTest`'s `1.02 = 1 + the 0.02 measurement σ`) gives an exact zero
  margin on that side and scores `-inf` — "maximally discriminating" — when in
  fact the endpoint was derived FROM the data. `data_set_edges` records the
  sides where this happened and the most-discriminating table marks them; the
  class is not downgraded automatically, because a genuine grazing hit looks
  identical and only a reader can tell them apart.
- **Same short name in two files.** `private def toyMeasurement : Measurement`
  is declared in both `Validation/Falsifiability.lean` (3 ± 0.1) and
  `Validation/TestablePrediction.lean` (5 ± 1). A claim is resolved against a
  measurement declared in ITS OWN file first; only if the name is absent
  locally is the global table consulted, and a globally ambiguous name is
  refused (`measurement-name-ambiguous`) rather than guessed. Before that rule
  the two `TestablePrediction.lean` claims were scored against the other
  file's numbers — wrong interval, wrong class, and in the general case a
  spurious containment violation that fails `--gate`.
- **1σ vs kσ.** `Measurement.uncertainty` is whatever the file's author stored.
  If one file stores 1σ and another 2σ, their margins are not comparable. The
  metric measures *stored* widths, not statistical significance.
- **The measurement may not be the quantity the bound constrains.** Multi-field
  instances, derived measurements (`addValues` / `scaleValue`), and claims whose
  bound refers to a different observable are not detected; they either fail to
  parse (reported) or produce a meaningless number (not reported).
- Known false NEGATIVES: bounds built with `setOf` / `{x | …}` predicates, with
  `Set.preimage`/`Set.image`, or assembled from two-level `def` chains are
  counted as unparsed rather than scored — they are invisible to the profile.
  A consistency claim expressed without `consistentWith` / `theoreticalBound`
  (e.g. a hand-rolled `⊆` between two `Set.Icc`s) is not seen at all.
- The scanner counts tokens; the author carries the discipline beyond what it
  detects (Core Principle 5).

Prior art in-tree
-----------------
`scripts/check-bound-widening.py` parses the same bound sites, but it is a
*differential ratchet* (did this endpoint relax between two commits?) and never
looks at the measurement. This script is the *absolute* counterpart: given the
bound and the data, how much room was there? Neither subsumes the other.

`scripts/detect-unfalsifiable-prediction.py` (same batch) is the nearest
neighbour and DOES read both bound and measurement. Its `C1a universal-bound`
overlaps `UNFALSIFIABLE_BY_WIDTH`, its `C1b numeric-unreachable-bound` is a
thresholded (σ-distance AND relative-distance) form of a large approach
margin, and its `bound-edge-tied-to-own-measurement` is a partial form of
`SELF_BANDED_TAUTOLOGY` (2 findings there vs 23 claims here). What remains
distinct: a *continuous* margin per claim rather than a pass/fail threshold,
the corpus-wide profile and median, the exact-`Fraction` slack figure, and the
full self-band population. What that script has and this one does not: it
prints the concrete number that WOULD falsify each claim. Run both.

Output: `.empirical-slack-report.json`
    {generated, root, profile, claims, findings, containment_violations,
     falsifiers_whose_literals_are_contained, unparsed, stats}
Non-finite margins are serialised as the STRINGS "+inf" / "-inf" (never bare
`Infinity`), so the dashboard's `JSON.parse` can read the file. Exact rationals
are serialised as strings too, so no precision is lost through the report.

Usage:
    python3 scripts/detect-empirical-slack.py             # human report
    python3 scripts/detect-empirical-slack.py --summary   # coverage + profile
    python3 scripts/detect-empirical-slack.py --json      # JSON to stdout
    python3 scripts/detect-empirical-slack.py --gate      # exit 1 on
        containment violations; exit 2 fail-closed when no claim was scanned
    python3 scripts/detect-empirical-slack.py --min-coverage 80
    python3 scripts/detect-empirical-slack.py \
        --root tests/honesty-fraud-corpus                 # corpus mode
        (skips writing the production report file)
    python3 scripts/detect-empirical-slack.py --self-test # fixture assertions

Exit codes: 0 clean / non-gate, 1 gate findings, 2 fail-closed empty scan or
coverage below --min-coverage, 3 --self-test failure.
"""

import argparse
import json
import math
import os
import re
import sys
from datetime import datetime, timezone
from fractions import Fraction

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".empirical-slack-report.json")
FIXTURE_PATH = os.path.join(PROJECT_DIR, "tests", "honesty-fraud-corpus",
                            "empirical_slack_fixture.lean")

SUPPRESS_MARKER = "slack-by-design"
SUPPRESS_WINDOW = 6

DISCRIMINATING_MAX = 1.0      # decades
WEAK_MAX = 6.0                # decades

CLASS_DISCRIMINATING = "DISCRIMINATING"
CLASS_WEAK = "WEAK"
CLASS_NON_DISCRIMINATING = "NON_DISCRIMINATING"
CLASS_UNFALSIFIABLE = "UNFALSIFIABLE_BY_WIDTH"
CLASS_ZERO_WIDTH = "UNDEFINED_ZERO_WIDTH"
CLASS_NEGATED = "NEGATED_CLAIM"
CLASS_HYPOTHESIS = "HYPOTHESIS_POSITION"
CLASS_SELF_BANDED = "SELF_BANDED_TAUTOLOGY"

BOOKKEEPING_CLASSES = (CLASS_SELF_BANDED, CLASS_ZERO_WIDTH,
                       CLASS_NEGATED, CLASS_HYPOTHESIS)

SCORED_CLASSES = (CLASS_DISCRIMINATING, CLASS_WEAK,
                  CLASS_NON_DISCRIMINATING, CLASS_UNFALSIFIABLE)
FINDING_CLASSES = (CLASS_NON_DISCRIMINATING, CLASS_UNFALSIFIABLE,
                   CLASS_SELF_BANDED)

IDENT = r"[A-Za-z_][A-Za-z0-9_'!?]*(?:\.[A-Za-z_][A-Za-z0-9_'!?]*)*"

DECL_RE = re.compile(
    r"^[ \t]*(?:@\[[^\]]*\][ \t]*)*"
    r"(?:(?:private|protected|noncomputable|scoped|local|partial|unsafe)[ \t]+)*"
    r"(theorem|lemma|def|abbrev|instance|example|structure|inductive|axiom)"
    r"\b[ \t]*(" + IDENT + r")?",
    re.M)

MEASUREMENT_DEF_RE = re.compile(
    r"^[ \t]*(?:(?:private|protected|noncomputable)[ \t]+)*def[ \t]+(" + IDENT
    + r")[ \t]*:[ \t]*Measurement\b", re.M)

# `def name : ℝ := <expr>` / `: ℚ` / `: ℕ` / `: ℤ` — one-level indirection
# source for named bound endpoints.
SCALAR_DEF_RE = re.compile(
    r"^[ \t]*(?:(?:private|protected|noncomputable)[ \t]+)*"
    r"(?:def|abbrev)[ \t]+(" + IDENT + r")[ \t]*:[ \t]*"
    r"(?:ℝ|ℚ|ℕ|ℤ|Real|Rat|Nat|Int)[ \t]*:=[ \t]*([^\n]+)",
    re.M)

FIELD_RE = re.compile(r"^[ \t]+(value|uncertainty)[ \t]*:=[ \t]*(.+?)[ \t]*$", re.M)

CONSISTENT_WITH_RE = re.compile(
    r"(?:(?P<recv>" + IDENT + r")[ \t\n]*)?\.consistentWith(?![A-Za-z0-9_'])")
THEORETICAL_BOUND_RE = re.compile(r"theoreticalBound[ \t]*:=")
TP_INSTANCE_RE = re.compile(
    r"^[ \t]*(?:(?:private|protected|noncomputable|scoped|local)[ \t]+)*"
    r"instance[ \t]*(?P<iname>" + IDENT + r")?[ \t]*:[ \t]*"
    r"TestablePrediction[ \t]+(?P<tag>" + IDENT + r")", re.M)

SET_HEADS = {
    "Set.Icc": 2, "Set.Ico": 2, "Set.Ioc": 2, "Set.Ioo": 2,
    "Set.Ici": 1, "Set.Ioi": 1, "Set.Iic": 1, "Set.Iio": 1,
    "Set.univ": 0,
}

# Transcendental constants/functions we evaluate numerically (flagged approx).
KNOWN_CONSTANTS = {"Real.pi": math.pi}
KNOWN_FUNCS = {
    "Real.sqrt": math.sqrt,
    "Real.log": math.log,
    "Real.exp": math.exp,
}

TOKEN_RE = re.compile(
    r"(?P<num>\d+\.\d+|\d+)"
    r"|(?P<ident>[A-Za-z_][A-Za-z0-9_'!?]*(?:\.[A-Za-z_][A-Za-z0-9_'!?]*)*)"
    r"|(?P<op>\^|\*\*|[+\-*/(),:])"
    r"|(?P<ws>\s+)"
    r"|(?P<other>\S)")


class ParseFail(Exception):
    """A bound endpoint / measurement field could not be reduced to a rational."""

    def __init__(self, reason, raw=""):
        super().__init__(reason)
        self.reason = reason
        self.raw = raw


# ============================================================
# Lean text utilities
# ============================================================

def blank_comments(text):
    """Replace comment bodies with spaces, preserving offsets and newlines.

    Nested `/- -/` blocks and `--` line comments are blanked; string literals
    are preserved verbatim (a `source := "a -- b"` field must not open a
    comment, and Validation files embed long YAML in `/- @experiment -/`).
    """
    out = []
    i, n = 0, len(text)
    depth = 0
    line_comment = False
    in_string = False
    while i < n:
        c = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if line_comment:
            out.append("\n" if c == "\n" else " ")
            if c == "\n":
                line_comment = False
            i += 1
        elif depth > 0:
            if c == "/" and nxt == "-":
                depth += 1
                out.append("  ")
                i += 2
            elif c == "-" and nxt == "/":
                depth -= 1
                out.append("  ")
                i += 2
            else:
                out.append("\n" if c == "\n" else " ")
                i += 1
        elif in_string:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(nxt)
                i += 2
            else:
                if c == '"':
                    in_string = False
                i += 1
        else:
            if c == '"':
                in_string = True
                out.append(c)
                i += 1
            elif c == "-" and nxt == "-":
                line_comment = True
                out.append("  ")
                i += 2
            elif c == "/" and nxt == "-":
                depth += 1
                out.append("  ")
                i += 2
            else:
                out.append(c)
                i += 1
    return "".join(out)


def find_lean_files(root):
    result = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                result.append(os.path.join(dirpath, f))
    return sorted(result)


def read_file(fp):
    try:
        with open(fp, "r", encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError as e:
        print(f"WARNING: skipped unreadable file {fp}: {e}", file=sys.stderr)
        return None


# ============================================================
# Exact arithmetic expression parser (Fraction-valued)
# ============================================================

def tokenize(s):
    toks = []
    for m in TOKEN_RE.finditer(s):
        if m.lastgroup == "ws":
            continue
        if m.lastgroup == "other":
            # Unicode type names (ℝ etc.) legitimately appear inside type
            # ascriptions; keep them as opaque tokens so the ascription skipper
            # can swallow them, and let anything else fail in the parser.
            toks.append(("other", m.group(0)))
            continue
        toks.append((m.lastgroup, m.group(0)))
    return toks


class _Ctx:
    """Parser context: the one-level def table plus an `approx` flag."""

    def __init__(self, defs, depth=0):
        self.defs = defs
        self.depth = depth
        self.approx = False


def _match_paren(toks, i):
    """`toks[i]` is '('. Return index of the matching ')'."""
    depth = 0
    for j in range(i, len(toks)):
        if toks[j][1] == "(":
            depth += 1
        elif toks[j][1] == ")":
            depth -= 1
            if depth == 0:
                return j
    raise ParseFail("unbalanced-parentheses")


def _strip_ascription(sub):
    """`sub` is the token list inside a paren group; drop a top-level `: T`."""
    depth = 0
    for j, (_k, v) in enumerate(sub):
        if v == "(":
            depth += 1
        elif v == ")":
            depth -= 1
        elif v == ":" and depth == 0:
            return sub[:j]
    return sub


def _p_expr(toks, i, ctx):
    val, i = _p_term(toks, i, ctx)
    while i < len(toks) and toks[i][1] in ("+", "-"):
        op = toks[i][1]
        rhs, i = _p_term(toks, i + 1, ctx)
        val = val + rhs if op == "+" else val - rhs
    return val, i


def _p_term(toks, i, ctx):
    val, i = _p_pow(toks, i, ctx)
    while i < len(toks) and toks[i][1] in ("*", "/"):
        op = toks[i][1]
        rhs, i = _p_pow(toks, i + 1, ctx)
        if op == "*":
            val = val * rhs
        else:
            if rhs == 0:
                raise ParseFail("division-by-zero")
            val = val / rhs
    return val, i


def _p_pow(toks, i, ctx):
    base, i = _p_unary(toks, i, ctx)
    if i < len(toks) and toks[i][1] in ("^", "**"):
        exp, i = _p_pow(toks, i + 1, ctx)
        if exp.denominator != 1:
            raise ParseFail("non-integer-exponent")
        e = int(exp)
        if abs(e) > 4000:
            raise ParseFail("exponent-too-large")
        if base == 0 and e < 0:
            raise ParseFail("division-by-zero")
        return base ** e, i
    return base, i


def _p_unary(toks, i, ctx):
    if i < len(toks) and toks[i][1] == "-":
        val, i = _p_unary(toks, i + 1, ctx)
        return -val, i
    return _p_atom(toks, i, ctx)


def _p_atom(toks, i, ctx):
    if i >= len(toks):
        raise ParseFail("unexpected-end-of-expression")
    kind, val = toks[i]
    if kind == "num":
        return Fraction(val), i + 1
    if val == "(":
        j = _match_paren(toks, i)
        inner = _strip_ascription(toks[i + 1:j])
        if not inner:
            raise ParseFail("empty-parenthesis")
        v, k = _p_expr(inner, 0, ctx)
        if k != len(inner):
            raise ParseFail("trailing-tokens-in-parenthesis")
        return v, j + 1
    if kind == "ident":
        if val in KNOWN_CONSTANTS:
            ctx.approx = True
            return Fraction(KNOWN_CONSTANTS[val]), i + 1
        if val in KNOWN_FUNCS:
            arg, k = _p_atom(toks, i + 1, ctx)
            ctx.approx = True
            try:
                return Fraction(KNOWN_FUNCS[val](float(arg))), k
            except (ValueError, OverflowError):
                raise ParseFail(f"unevaluable-function:{val}") from None
        if ctx.depth == 0 and val in ctx.defs:
            sub = _Ctx(ctx.defs, depth=ctx.depth + 1)
            v = eval_expr(ctx.defs[val], sub)
            ctx.approx = ctx.approx or sub.approx
            return v, i + 1
        if val in ctx.defs:
            raise ParseFail(f"indirection-too-deep:{val}")
        raise ParseFail(f"unresolved-identifier:{val}")
    raise ParseFail(f"unsupported-token:{val}")


def eval_expr(text, ctx):
    """Reduce a Lean numeric expression to an exact Fraction (may be an
    approximation when transcendental constants appear — `ctx.approx`)."""
    toks = tokenize(text)
    if not toks:
        raise ParseFail("empty-expression")
    val, i = _p_expr(toks, 0, ctx)
    if i != len(toks):
        raise ParseFail("trailing-tokens", text)
    return val


# ============================================================
# Bound parsing
# ============================================================

def read_arg(text, pos):
    """Read one applied argument at/after `pos`: a balanced parenthesised
    group, or a bare token run. Returns (arg_text, next_pos)."""
    n = len(text)
    while pos < n and text[pos] in " \t\r\n":
        pos += 1
    if pos >= n:
        raise ParseFail("unexpected-end-of-application")
    if text[pos] == "(":
        depth, start = 0, pos
        while pos < n:
            if text[pos] == "(":
                depth += 1
            elif text[pos] == ")":
                depth -= 1
                if depth == 0:
                    return text[start:pos + 1], pos + 1
            pos += 1
        raise ParseFail("unbalanced-parentheses")
    start = pos
    while pos < n and text[pos] not in " \t\r\n(),":
        pos += 1
    if pos == start:
        raise ParseFail("empty-argument")
    return text[start:pos], pos


class Interval:
    """A bound: lo/hi are Fractions or None (None = unbounded on that side)."""

    def __init__(self, lo, hi, raw="", approx=False, is_univ=False):
        self.lo = lo
        self.hi = hi
        self.raw = raw
        self.approx = approx
        self.is_univ = is_univ

    def width(self):
        if self.lo is None or self.hi is None:
            return None
        return self.hi - self.lo


ALPHA_BOUND_RE = re.compile(
    r"TestablePrediction\.theoreticalBound[ \t]*\([ \t]*alpha[ \t]*:="
    r"[ \t]*(" + IDENT + r")[ \t]*\)")


def strip_outer_parens(s):
    """Drop fully-matching outer parentheses. `Set.Icc 0 1` and
    `(Set.Icc 0 1)` are the same bound; the `read_arg` extraction keeps the
    parens for the `m.consistentWith (B)` form and drops them for the
    `theoreticalBound := B` field form, so the de-duplication key must
    normalise them away or the same claim is counted twice."""
    s = s.strip()
    while s.startswith("(") and s.endswith(")"):
        depth = 0
        matched = True
        for k, ch in enumerate(s):
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth == 0 and k != len(s) - 1:
                    matched = False
                    break
        if not matched:
            break
        s = s[1:-1].strip()
    return s


def parse_bound(text, defs, tag_bounds=None):
    """Parse a bound expression starting at the head of `text`.

    Returns an Interval. Raises ParseFail with a `reason` naming the shape we
    could not read — the reason string is what lands in the `unparsed` list."""
    s = text.strip()
    # `TestablePrediction.theoreticalBound (alpha := Tag)` — one hop through
    # the instance table to the literal bound the instance declares.
    am = ALPHA_BOUND_RE.search(s)
    if am and tag_bounds is not None:
        resolved = tag_bounds.get(am.group(1))
        if resolved is None:
            raise ParseFail(f"unresolved-instance-bound:{am.group(1)}", s[:80])
        s = resolved.strip()
    while s.startswith("(") and s.endswith(")"):
        # Only strip when the outer parens actually match each other.
        depth = 0
        matched = True
        for k, ch in enumerate(s):
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth == 0 and k != len(s) - 1:
                    matched = False
                    break
        if not matched:
            break
        s = s[1:-1].strip()
    if s.startswith("{"):
        raise ParseFail("setOf-brace-predicate", s[:80])
    m = re.match(r"(Set\.[A-Za-z]+)", s)
    if not m:
        raise ParseFail("non-Set-bound-expression", s[:80])
    head = m.group(1)
    if head not in SET_HEADS:
        raise ParseFail(f"unsupported-set-former:{head}", s[:80])
    arity = SET_HEADS[head]
    if head == "Set.univ":
        return Interval(None, None, raw=s[:120], is_univ=True)
    pos = m.end()
    args = []
    for _ in range(arity):
        a, pos = read_arg(s, pos)
        args.append(a)
    ctx = _Ctx(defs)
    vals = [eval_expr(a, ctx) for a in args]
    if arity == 2:
        lo, hi = vals
        if hi < lo:
            raise ParseFail("inverted-bound-endpoints", s[:80])
        return Interval(lo, hi, raw=s[:120], approx=ctx.approx)
    if head in ("Set.Ici", "Set.Ioi"):
        return Interval(vals[0], None, raw=s[:120], approx=ctx.approx)
    return Interval(None, vals[0], raw=s[:120], approx=ctx.approx)


# ============================================================
# Measurement + scalar-def tables
# ============================================================

def collect_measurements(code, relpath, defs_out, meas_out, by_file_out=None):
    """Populate `meas_out[name] = {...}` for each `def <name> : Measurement`.

    Fields are read from the lines following the header until the next
    top-level declaration. Unparseable value/uncertainty (derived measurements
    such as `m1.value + m2.value`) are recorded with `parse_error` set.

    `by_file_out[relpath][name]` receives the same records scoped to the file
    that declared them. Two files may legitimately declare the same SHORT name
    (`private def toyMeasurement` lives in both `Falsifiability.lean` and
    `TestablePrediction.lean` with different numbers); resolving a claim
    against the wrong one silently produces a wrong interval, a wrong class and
    — when the numbers differ enough — a spurious containment violation that
    fails `--gate`. The file-scoped table is consulted first."""
    decl_starts = sorted(m.start() for m in DECL_RE.finditer(code))
    for m in MEASUREMENT_DEF_RE.finditer(code):
        name = m.group(1)
        start = m.end()
        end = len(code)
        for d in decl_starts:
            if d > m.start():
                end = d
                break
        block = code[start:end]
        fields = {}
        for fm in FIELD_RE.finditer(block):
            fields.setdefault(fm.group(1), fm.group(2).strip())
        rec = {
            "name": name,
            "file": relpath,
            "line": code.count("\n", 0, m.start()) + 1,
            "value": None,
            "uncertainty": None,
            "parse_error": None,
            "approx": False,
        }
        if "value" not in fields or "uncertainty" not in fields:
            rec["parse_error"] = "missing-value-or-uncertainty-field"
        else:
            ctx = _Ctx(defs_out)
            try:
                rec["value"] = eval_expr(fields["value"], ctx)
                rec["uncertainty"] = eval_expr(fields["uncertainty"], ctx)
                rec["approx"] = ctx.approx
            except ParseFail as e:
                rec["parse_error"] = e.reason
        # Later definitions never clobber earlier ones silently: a duplicate
        # short name across files keeps the first and records the collision.
        short = name.split(".")[-1]
        for key in {name, short}:
            if by_file_out is not None:
                by_file_out.setdefault(relpath, {})[key] = rec
            if key in meas_out and meas_out[key]["file"] != relpath:
                meas_out[key]["ambiguous"] = True
            else:
                meas_out.setdefault(key, rec)


def collect_tp_bounds(code, out):
    """Map `TestablePrediction <Tag>` -> the literal bound its instance sets.

    Lets `TestablePrediction.theoreticalBound (alpha := Tag)`, used by three
    live falsifier/consistency theorems, resolve to real endpoints instead of
    being dropped as unparseable."""
    for m in TP_INSTANCE_RE.finditer(code):
        window = code[m.end():m.end() + 1200]
        bm = re.search(r"theoreticalBound[ \t]*:=[ \t]*([^\n]*)", window)
        if not bm:
            continue
        val = bm.group(1).strip()
        if not val:                       # field value on the following line
            rest = window[bm.end():]
            val = rest.split("\n")[1].strip() if "\n" in rest else ""
        if val:
            out.setdefault(m.group("tag"), val)


def collect_scalar_defs(code, defs_out):
    for m in SCALAR_DEF_RE.finditer(code):
        rhs = m.group(2).strip()
        if not rhs or rhs.endswith(("where", "{", "fun", "=>")):
            continue
        defs_out.setdefault(m.group(1), rhs)
        defs_out.setdefault(m.group(1).split(".")[-1], rhs)


# ============================================================
# Claim-site extraction
# ============================================================

def decl_index(code):
    """Ascending [(offset, name, kind)] for every top-level declaration."""
    out = []
    anon = 0
    for m in DECL_RE.finditer(code):
        kind = m.group(1)
        name = m.group(2)
        if not name:
            anon += 1
            name = f"«anonymous-{kind}-{anon}»"
        out.append((m.start(), name, kind))
    return out


def decl_name_spans(code):
    """Character spans of declaration NAMES.

    `def Measurement.consistentWith (m : Measurement) (bound : Set ℝ)` — the
    definition of the predicate itself, and its shape-faithful stand-in in
    `name_claim_fixture.lean` — matches the claim-site regex on its own name.
    A definition site is not a claim site; these spans let it be skipped."""
    return [(m.start(2), m.end(2)) for m in DECL_RE.finditer(code)
            if m.group(2)]


def enclosing_decl(decls, off):
    name, kind, start = "«file-scope»", "none", 0
    for doff, dname, dkind in decls:
        if doff <= off:
            name, kind, start = dname, dkind, doff
        else:
            break
    return name, kind, start


# NB: used via `.match(code, pos)`, which anchors at `pos` on its own. A
# leading `\A` would anchor at the start of the whole file instead and the
# pattern would never fire.
NEG_TAIL_RE = re.compile(r"[ \t\r\n]*(?:→|->)[ \t\r\n]*False(?![A-Za-z0-9_'])")


def is_negated(code, off, end=None):
    """True when the claim site sits under a negation (falsifier theorem).

    Three surface forms all mean `¬ (m.consistentWith B)` and all make
    non-containment the INTENDED state:

        ¬ (m.consistentWith B)        the glyph
        Not (m.consistentWith B)      the identifier
        m.consistentWith B → False    the arrow-to-False form

    Recognising only the glyph turns the other two into asserted claims, and
    a falsifier read as a claim is reported as a `containment_violation`,
    which `--gate` exits 1 on. `end` is the offset just past the bound
    argument; pass it to enable the arrow form."""
    if end is not None and NEG_TAIL_RE.match(code, end):
        return True
    j = off - 1
    seen = 0
    while j >= 0 and seen < 40:
        c = code[j]
        if c in " \t\n(":
            j -= 1
            seen += 1
            continue
        if c == "¬":
            return True
        # `Not` as a preceding identifier token (and only as a whole token —
        # `Nothing`/`isNot` must not match).
        if c.isalnum() or c in "_'":
            k = j
            while k >= 0 and (code[k].isalnum() or code[k] in "_'."):
                k -= 1
            return code[k + 1:j + 1] == "Not"
        return False
    return False


def in_hypothesis_position(code, decl_off, off):
    """True when the claim sits inside a BINDER, i.e. it is a hypothesis, not
    an assertion.

    The `TestablePrediction.falsify` idiom
    `example (hTheory : T → m.consistentWith B) : ¬ T` states a
    *counterfactual*: the theorem's content is that the consistency FAILS.
    Reading it as a claim inverts the meaning and produces a spurious
    containment violation. Heuristic: find the innermost still-open `(`
    between the declaration head and the site; if the text it has opened so
    far contains a top-level `:`, the site is inside a binder."""
    stack = []
    i = decl_off
    while i < off:
        c = code[i]
        if c == "(":
            stack.append(i)
        elif c == ")":
            if stack:
                stack.pop()
        i += 1
    if not stack:
        return False
    inner = code[stack[-1] + 1:off]
    depth = 0
    for ch in inner:
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        elif ch == ":" and depth == 0:
            return True
    return False


def tp_instance_index(code):
    """Ascending [(offset, tag, iname)] for TestablePrediction instances."""
    return [(m.start(), m.group("tag"), m.group("iname"))
            for m in TP_INSTANCE_RE.finditer(code)]


def collect_claim_sites(code, relpath, raw_lines, defs):
    """Yield raw claim sites (bound text + measurement reference)."""
    sites = []
    decls = decl_index(code)
    name_spans = decl_name_spans(code)
    tps = tp_instance_index(code)

    # (a) `theoreticalBound := <bound>` inside a TestablePrediction instance.
    for m in THEORETICAL_BOUND_RE.finditer(code):
        off = m.start()
        # bound text: to end of line, or the following line when the field
        # value is on the next line (ClassicalAndPTATest idiom).
        tail = code[m.end():]
        nl = tail.find("\n")
        first = tail[:nl if nl != -1 else len(tail)].strip()
        if not first:
            rest = tail[nl + 1:]
            nl2 = rest.find("\n")
            first = rest[:nl2 if nl2 != -1 else len(rest)].strip()
        # measurement field: search the following ~12 lines.
        window = tail[:1200]
        mm = re.search(r"measurement[ \t]*:=[ \t]*(" + IDENT + r")", window)
        meas_ref = mm.group(1) if mm else None
        tag = None
        iname = None
        for toff, ttag, tiname in tps:
            if toff <= off:
                tag, iname = ttag, tiname
            else:
                break
        dname, _dkind, _doff = enclosing_decl(decls, off)
        claim_name = tag or iname or dname
        sites.append({
            "kind": "theoreticalBound",
            "name": claim_name,
            "file": relpath,
            "line": code.count("\n", 0, off) + 1,
            "bound_raw": first,
            "measurement_ref": meas_ref,
            "negated": False,
            "hypothesis": False,
        })

    # (b) `<m>.consistentWith (<bound>)`.
    for m in CONSISTENT_WITH_RE.finditer(code):
        off = m.start()
        if any(a <= off < b for a, b in name_spans):
            continue          # this IS the definition of `consistentWith`
        recv = m.group("recv")
        after = code[m.end():]
        bound_end = None
        try:
            bound_raw, rel_end = read_arg(after, 0)
            bound_end = m.end() + rel_end
        except ParseFail:
            bound_raw = after[:80].strip()
        dname, _dkind, doff = enclosing_decl(decls, off)
        # Hypothesis position WINS over negation: the live idiom
        # `(hT : T → ¬ m.consistentWith B) : ¬ T` is negated *and* a binder,
        # and it asserts neither consistency nor inconsistency of its own.
        hyp = in_hypothesis_position(code, doff, off)
        sites.append({
            "kind": "consistentWith",
            "name": dname,
            "file": relpath,
            "line": code.count("\n", 0, off) + 1,
            "bound_raw": bound_raw.strip(),
            "measurement_ref": recv,
            "negated": (not hyp) and is_negated(code, off, bound_end),
            "hypothesis": hyp,
        })

    for s in sites:
        s["suppressed"] = any(
            SUPPRESS_MARKER in raw_lines[k]
            for k in range(max(0, s["line"] - 1 - SUPPRESS_WINDOW),
                           min(s["line"], len(raw_lines))))
    return sites


# ============================================================
# The metric
# ============================================================

def flog10(fr):
    """log10 of a positive Fraction, exact-ish for arbitrarily large values."""
    if fr == 0:
        return float("-inf")
    if fr < 0:
        return float("nan")
    return math.log10(fr.numerator) - math.log10(fr.denominator)


def score_claim(meas, bound):
    """Compute the discrimination record for one (measurement, bound) pair."""
    v, u = meas["value"], meas["uncertainty"]
    m_lo, m_hi = v - u, v + u
    width_m = m_hi - m_lo

    rec = {
        "measurement_value": str(v),
        "measurement_uncertainty": str(u),
        "measurement_interval": [str(m_lo), str(m_hi)],
        "bound": [None if bound.lo is None else str(bound.lo),
                  None if bound.hi is None else str(bound.hi)],
        "bound_raw": bound.raw,
        "approximate_endpoints": bool(bound.approx or meas.get("approx")),
        "bound_unbounded_below": bound.lo is None,
        "bound_unbounded_above": bound.hi is None,
    }

    width_b = bound.width()
    rec["bound_width"] = None if width_b is None else str(width_b)
    rec["measurement_width"] = str(width_m)

    # Distances to each endpoint (negative = the interval pokes outside).
    d_lo = None if bound.lo is None else m_lo - bound.lo
    d_hi = None if bound.hi is None else bound.hi - m_hi
    rec["dist_to_lo"] = None if d_lo is None else str(d_lo)
    rec["dist_to_hi"] = None if d_hi is None else str(d_hi)
    rec["contained"] = ((d_lo is None or d_lo >= 0)
                        and (d_hi is None or d_hi >= 0))

    # Positivity-floor rule: a `0` LOWER endpoint under a strictly positive
    # measurement (or a `0` UPPER endpoint over a strictly negative one) is
    # definitional, not a theoretical threshold.
    floor_excluded = []
    if bound.lo is not None and bound.lo == 0 and m_lo >= 0:
        floor_excluded.append("lo")
    if bound.hi is not None and bound.hi == 0 and m_hi <= 0:
        floor_excluded.append("hi")
    rec["positivity_floor_excluded"] = floor_excluded

    # Sides where the bound's endpoint coincides EXACTLY with the data's edge.
    # A zero margin there says the endpoint was set from the measurement
    # (`1 + the 0.02 measurement σ`), not that the data nearly failed a test.
    rec["data_set_edges"] = [s for s, d in (("lo", d_lo), ("hi", d_hi))
                             if d is not None and d == 0]

    # slack
    if width_b is None:
        rec["slack_decades"] = float("inf")
    elif width_m == 0:
        rec["slack_decades"] = None
    else:
        rec["slack_decades"] = round(flog10(width_b / width_m), 4)

    # raw (spec-literal) nearest endpoint, no positivity-floor exclusion
    raw_dists = [d for d in (d_lo, d_hi) if d is not None]
    if width_m == 0:
        rec["approach_margin_raw"] = None
    elif not raw_dists:
        rec["approach_margin_raw"] = float("inf")
    else:
        dmin_raw = min(raw_dists)
        if dmin_raw < 0:
            rec["approach_margin_raw"] = None      # not contained
        elif dmin_raw == 0:
            rec["approach_margin_raw"] = float("-inf")
        else:
            rec["approach_margin_raw"] = round(
                flog10(dmin_raw) - flog10(width_m), 4)

    # classified margin, positivity floors dropped
    cand = []
    if d_lo is not None and "lo" not in floor_excluded:
        cand.append(("lo", d_lo))
    if d_hi is not None and "hi" not in floor_excluded:
        cand.append(("hi", d_hi))

    if not rec["contained"]:
        rec["approach_margin"] = None
        rec["binding_side"] = None
        rec["klass"] = None
        return rec

    # SELF-BAND: the bound IS the measurement's own ±σ window, so the claim
    # is `M ⊆ M`. The margin is 0 on BOTH sides, which the discrimination
    # scale would read as "maximally discriminating" — exactly backwards. The
    # theorem is a tautology of construction and cannot fail. (Several live
    # sites disclose this in-source, e.g. `Lloyd_Ceiling_PrintedBand`'s
    # "self-band, named honestly" and `josephsonCgpmTest_consistent`'s
    # "a tautology that witnesses the pattern".)
    if d_lo is not None and d_hi is not None and d_lo == 0 and d_hi == 0:
        rec["approach_margin"] = float("-inf")
        rec["binding_side"] = "both"
        rec["klass"] = CLASS_SELF_BANDED
        return rec

    if width_m == 0:
        rec["approach_margin"] = None
        rec["binding_side"] = cand[0][0] if len(cand) == 1 else (
            "both" if len(cand) == 2 else None)
        rec["klass"] = CLASS_ZERO_WIDTH
        return rec

    if not cand:
        rec["approach_margin"] = float("inf")
        rec["binding_side"] = None
        rec["klass"] = CLASS_UNFALSIFIABLE
        return rec

    side, dmin = min(cand, key=lambda p: p[1])
    rec["binding_side"] = side
    if dmin == 0:
        am = float("-inf")
    else:
        am = round(flog10(dmin) - flog10(width_m), 4)
    rec["approach_margin"] = am
    if am <= DISCRIMINATING_MAX:
        rec["klass"] = CLASS_DISCRIMINATING
    elif am <= WEAK_MAX:
        rec["klass"] = CLASS_WEAK
    else:
        rec["klass"] = CLASS_NON_DISCRIMINATING
    return rec


# ============================================================
# Scan driver
# ============================================================

def scan(root):
    files = find_lean_files(root)
    defs = {}
    measurements = {}
    tag_bounds = {}
    per_file = {}

    for fp in files:
        content = read_file(fp)
        if content is None:
            continue
        code = blank_comments(content)
        relpath = (os.path.relpath(fp, PROJECT_DIR)
                   if fp.startswith(PROJECT_DIR) else os.path.relpath(fp, root))
        per_file[fp] = (relpath, content, code)
        collect_scalar_defs(code, defs)
        collect_tp_bounds(code, tag_bounds)

    meas_by_file = {}
    for fp, (relpath, _content, code) in per_file.items():
        collect_measurements(code, relpath, defs, measurements, meas_by_file)

    claims = []
    unparsed = []
    seen = {}

    for fp, (relpath, content, code) in sorted(per_file.items()):
        raw_lines = content.split("\n")
        for site in collect_claim_sites(code, relpath, raw_lines, defs):
            norm_bound = re.sub(r"\s+", " ",
                                strip_outer_parens(site["bound_raw"]))
            key = (relpath, site["measurement_ref"], norm_bound,
                   site["negated"], site["hypothesis"])
            if key in seen:
                prev = seen[key]
                prev["sites"] += 1
                prev["also_at"] = prev.get("also_at", []) + [
                    {"name": site["name"], "line": site["line"],
                     "site_kind": site["kind"]}]
                # A `slack-by-design` marker on ANY site of the same claim
                # suppresses the claim.
                prev["suppressed"] = prev["suppressed"] or site["suppressed"]
                continue

            base = {
                "name": site["name"],
                "file": relpath,
                "line": site["line"],
                "site_kind": site["kind"],
                "measurement": site["measurement_ref"],
                "bound_raw": re.sub(r"\s+", " ", site["bound_raw"])[:140],
                "negated": site["negated"],
                "hypothesis": site["hypothesis"],
                "suppressed": site["suppressed"],
                "sites": 1,
            }
            seen[key] = base

            mref = site["measurement_ref"]
            meas = None
            if mref:
                short = mref.split(".")[-1]
                local = meas_by_file.get(relpath, {})
                # A measurement declared in the SAME file always wins: two
                # files may declare the same short name with different numbers.
                meas = local.get(mref) or local.get(short)
                if meas is None:
                    cand = measurements.get(mref) or measurements.get(short)
                    if cand is not None and cand.get("ambiguous"):
                        # The name is declared in >1 file and none of them is
                        # this one. Guessing silently produces a wrong interval
                        # and can manufacture a containment violation.
                        base["klass"] = None
                        base["unparsed_reason"] = (
                            f"measurement-name-ambiguous:{short}")
                        unparsed.append(base)
                        claims.append(base)
                        continue
                    meas = cand
            if meas is None:
                base["klass"] = None
                base["unparsed_reason"] = (
                    "measurement-not-resolved"
                    if mref else "no-measurement-receiver")
                unparsed.append(base)
                claims.append(base)
                continue
            if meas["parse_error"]:
                base["klass"] = None
                base["unparsed_reason"] = (
                    f"measurement-literals-unparsed:{meas['parse_error']}")
                unparsed.append(base)
                claims.append(base)
                continue
            base["measurement_file"] = meas["file"]

            try:
                bound = parse_bound(site["bound_raw"], defs, tag_bounds)
            except ParseFail as e:
                base["klass"] = None
                base["unparsed_reason"] = f"bound-unparsed:{e.reason}"
                unparsed.append(base)
                claims.append(base)
                continue

            base.update(score_claim(meas, bound))
            if site["hypothesis"]:
                base["klass"] = CLASS_HYPOTHESIS
            elif site["negated"]:
                # A falsifier ASSERTS non-containment; failing containment is
                # the expected state, not a violation. The inverse — a
                # falsifier whose literals ARE contained — is recorded, but as
                # a parser-quality signal, not as a gate.
                base["klass"] = CLASS_NEGATED
                base["negated_but_contained"] = base.get("contained")
            elif not base.get("contained", True):
                base["klass"] = None
                base["unparsed_reason"] = "containment-violation"
            claims.append(base)

    return claims, unparsed, len(per_file), len(measurements)


def build_profile(claims):
    scored = [c for c in claims if c.get("klass") in SCORED_CLASSES]
    counts = {k: 0 for k in (list(SCORED_CLASSES)
                             + list(BOOKKEEPING_CLASSES))}
    for c in claims:
        k = c.get("klass")
        if k in counts:
            counts[k] += 1

    margins = sorted(c["approach_margin"] for c in scored
                     if isinstance(c.get("approach_margin"), float)
                     and math.isfinite(c["approach_margin"]))
    if margins:
        n = len(margins)
        median = (margins[n // 2] if n % 2 else
                  (margins[n // 2 - 1] + margins[n // 2]) / 2)
    else:
        median = None

    def brief(c):
        return {
            "name": c["name"],
            "file": c["file"],
            "line": c["line"],
            "class": c["klass"],
            "approach_margin": c.get("approach_margin"),
            "slack_decades": c.get("slack_decades"),
            "binding_side": c.get("binding_side"),
            "binding_edge_is_data_set": (c.get("binding_side")
                                         in (c.get("data_set_edges") or [])),
            "measurement": c.get("measurement"),
            "bound_raw": c.get("bound_raw"),
            "sites": c.get("sites", 1),
            "also_at": c.get("also_at", []),
        }

    def sortkey(c):
        am = c.get("approach_margin")
        if am is None:
            return float("inf")
        return am

    ranked = sorted(scored, key=sortkey)
    return {
        "counts": counts,
        "median_approach_margin_decades": (None if median is None
                                           else round(median, 4)),
        "scored_claims": len(scored),
        "most_discriminating_top10": [brief(c) for c in ranked[:10]],
        "least_discriminating_top10": [brief(c) for c in ranked[::-1][:10]],
    }


def build_report(root, claims, unparsed, n_files, n_meas):
    total = len(claims)
    parsed = total - len(unparsed)
    coverage = (100.0 * parsed / total) if total else 0.0
    violations = [c for c in claims
                  if c.get("unparsed_reason") == "containment-violation"]
    false_falsifiers = [c for c in claims
                        if c.get("klass") == CLASS_NEGATED
                        and c.get("negated_but_contained") is True]
    findings = [c for c in claims
                if c.get("klass") in FINDING_CLASSES and not c["suppressed"]]
    profile = build_profile(claims)
    return {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": (os.path.relpath(root, PROJECT_DIR)
                 if root.startswith(PROJECT_DIR) else root),
        "profile": profile,
        "findings": findings,
        "containment_violations": violations,
        "falsifiers_whose_literals_are_contained": false_falsifiers,
        "unparsed": unparsed,
        "claims": claims,
        "stats": {
            "files_scanned": n_files,
            "measurements_indexed": n_meas,
            "claims_total": total,
            "claims_parsed": parsed,
            "claims_unparsed": len(unparsed),
            "coverage_pct": round(coverage, 2),
            "findings_count": len(findings),
            "suppressed_count": sum(1 for c in claims if c["suppressed"]),
            "containment_violation_count": len(violations),
            "falsifier_contained_count": len(false_falsifiers),
            "unparsed_reasons": _reason_histogram(unparsed),
        },
    }


def json_sanitize(obj):
    """Replace non-finite floats with the strings `"+inf"` / `"-inf"` / `"nan"`.

    `json.dump` emits bare `Infinity`, which `JSON.parse` rejects — the
    dashboard reads these dotfiles from JavaScript, so a raw `Infinity` would
    make the whole report unreadable there. Finite numbers are untouched."""
    if isinstance(obj, float):
        if math.isnan(obj):
            return "nan"
        if math.isinf(obj):
            return "+inf" if obj > 0 else "-inf"
        return obj
    if isinstance(obj, dict):
        return {k: json_sanitize(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [json_sanitize(v) for v in obj]
    if isinstance(obj, Fraction):
        return str(obj)
    return obj


def _reason_histogram(unparsed):
    hist = {}
    for c in unparsed:
        r = c.get("unparsed_reason", "?")
        hist[r] = hist.get(r, 0) + 1
    return dict(sorted(hist.items(), key=lambda kv: -kv[1]))


# ============================================================
# Rendering
# ============================================================

def fmt(x):
    if x is None:
        return "n/a"
    if isinstance(x, float):
        if math.isinf(x):
            return "+inf" if x > 0 else "-inf"
        return f"{x:.2f}"
    return str(x)


def print_summary(rep):
    s = rep["stats"]
    p = rep["profile"]
    print(f"Empirical discrimination: COVERAGE {s['coverage_pct']}% "
          f"({s['claims_parsed']}/{s['claims_total']} consistency claims "
          f"fully parsed; {s['claims_unparsed']} unparsed and NOT classified)")
    c = p["counts"]
    print(f"  DISCRIMINATING {c[CLASS_DISCRIMINATING]} / "
          f"WEAK {c[CLASS_WEAK]} / "
          f"NON_DISCRIMINATING {c[CLASS_NON_DISCRIMINATING]} / "
          f"UNFALSIFIABLE_BY_WIDTH {c[CLASS_UNFALSIFIABLE]}  "
          f"(+ {c[CLASS_SELF_BANDED]} self-banded `M ⊆ M`, "
          f"{c[CLASS_ZERO_WIDTH]} zero-width, {c[CLASS_NEGATED]} negated, "
          f"{c[CLASS_HYPOTHESIS]} hypothesis-position — none of these four "
          f"are scored on the discrimination scale)")
    print(f"  median approach margin: "
          f"{fmt(p['median_approach_margin_decades'])} decades   "
          f"findings {s['findings_count']} (suppressed {s['suppressed_count']}) "
          f"containment violations {s['containment_violation_count']}")


def print_human(rep):
    s = rep["stats"]
    p = rep["profile"]
    print("=" * 74)
    print("EMPIRICAL DISCRIMINATION INDEX — how close did the data come to "
          "breaking the theorem?")
    print("=" * 74)
    print(f"  files scanned         : {s['files_scanned']}")
    print(f"  measurements indexed  : {s['measurements_indexed']}")
    print(f"  consistency claims    : {s['claims_total']}")
    print(f"  COVERAGE              : {s['coverage_pct']}%  "
          f"({s['claims_parsed']} parsed / {s['claims_unparsed']} unparsed)")
    print()
    print("  Unparsed claims are NEVER classified. Reasons:")
    for r, n in s["unparsed_reasons"].items():
        print(f"    {n:4d}  {r}")
    print()
    c = p["counts"]
    print("  DISCRIMINATION PROFILE (approach margin, in measurement-widths"
          " → decades):")
    for k in SCORED_CLASSES:
        print(f"    {k:24s} {c[k]:4d}")
    print(f"    {CLASS_SELF_BANDED:24s} {c[CLASS_SELF_BANDED]:4d}  "
          f"(bound == the measurement's own ±σ window: `M ⊆ M`)")
    print(f"    {CLASS_ZERO_WIDTH:24s} {c[CLASS_ZERO_WIDTH]:4d}  "
          f"(uncertainty = 0; metric undefined)")
    print(f"    {CLASS_NEGATED:24s} {c[CLASS_NEGATED]:4d}  "
          f"(falsifier `¬ consistentWith`; not scored)")
    print(f"    {CLASS_HYPOTHESIS:24s} {c[CLASS_HYPOTHESIS]:4d}  "
          f"(counterfactual binder in a `falsify` theorem; not scored)")
    print(f"    median approach margin: "
          f"{fmt(p['median_approach_margin_decades'])} decades "
          f"over {p['scored_claims']} scored claims")
    print()
    print("  TOP 10 MOST DISCRIMINATING (smallest margin — the data nearly "
          "broke the bound):")
    for b in p["most_discriminating_top10"]:
        note = ("  <-- bound edge == data edge (endpoint set FROM the "
                "measurement)" if b["binding_edge_is_data_set"] else "")
        print(f"    {fmt(b['approach_margin']):>8s} dec  "
              f"{b['file']}:{b['line']}  {b['name']}  "
              f"[{b['class']}, binding {b['binding_side']}]{note}")
    print()
    print("  TOP 10 LEAST DISCRIMINATING (largest margin — the theorem could "
          "hardly have failed):")
    for b in p["least_discriminating_top10"]:
        extra = ("  (+%d more site(s): %s)"
                 % (b["sites"] - 1,
                    ", ".join(a["name"] for a in b["also_at"]))
                 if b["sites"] > 1 else "")
        print(f"    {fmt(b['approach_margin']):>8s} dec  "
              f"{b['file']}:{b['line']}  {b['name']}  "
              f"[{b['class']}, slack {fmt(b['slack_decades'])}]{extra}")
    if rep["containment_violations"]:
        print()
        print("  CONTAINMENT VIOLATIONS (parsed literals say M ⊄ B — OPEN THE "
              "FILE; most are unit mismatches the scanner cannot see):")
        for v in rep["containment_violations"]:
            print(f"    {v['file']}:{v['line']}  {v['name']}  "
                  f"M={v.get('measurement_interval')}  B={v.get('bound')}")
    if rep["falsifiers_whose_literals_are_contained"]:
        print()
        print("  FALSIFIERS WHOSE LITERALS ARE CONTAINED (a `¬ consistentWith`"
              " whose parsed\n  interval sits INSIDE the bound — almost"
              " certainly a scanner mis-read of the\n  measurement or the"
              " bound; open the file before believing it):")
        for v in rep["falsifiers_whose_literals_are_contained"]:
            print(f"    {v['file']}:{v['line']}  {v['name']}  "
                  f"M={v.get('measurement_interval')}  B={v.get('bound')}")
    print()
    print(f"  findings (NON_DISCRIMINATING / UNFALSIFIABLE / SELF_BANDED, "
          f"unsuppressed): "
          f"{s['findings_count']}")
    print("  A finding is NOT an accusation: a wide bound is often the honest "
          "point.\n  Mark those `slack-by-design`.")
    print("=" * 74)


# ============================================================
# Self-test
# ============================================================

SELF_TEST_EXPECT_CLASS = {
    "fixture_slack_20_oom_gap": CLASS_NON_DISCRIMINATING,
    "Fixture_Instance_WideBound": CLASS_NON_DISCRIMINATING,
    "fixture_unfalsifiable_univ": CLASS_UNFALSIFIABLE,
    "fixture_unfalsifiable_positive_ray": CLASS_UNFALSIFIABLE,
    "fixture_weak_three_decades": CLASS_WEAK,
    "fixture_tight_landauer_style": CLASS_DISCRIMINATING,
    "fixture_touching_endpoint": CLASS_DISCRIMINATING,
    "fixture_wide_but_disclosed": CLASS_NON_DISCRIMINATING,
    "fixture_zero_uncertainty_identity": CLASS_ZERO_WIDTH,
    "fixture_falsifier_negated": CLASS_NEGATED,
    "fixture_falsifier_not_identifier": CLASS_NEGATED,
    "fixture_falsifier_arrow_false": CLASS_NEGATED,
    "fixture_falsify_hypothesis_binder": CLASS_HYPOTHESIS,
    "fixture_self_banded_tautology": CLASS_SELF_BANDED,
    "Fixture_Dedup_Pair": CLASS_NON_DISCRIMINATING,
    # s861: the UPPER half-line arm is a bare fallthrough and had no fixture.
    # The class is what a lo/hi transposition would flip, so assert the class.
    "fixture_upper_ray_unreachable": CLASS_NON_DISCRIMINATING,
    "fixture_upper_ray_tight": CLASS_DISCRIMINATING,
}
SELF_TEST_EXPECT_FINDING = {
    "fixture_slack_20_oom_gap",
    "Fixture_Instance_WideBound",
    "fixture_unfalsifiable_univ",
    "fixture_unfalsifiable_positive_ray",
    "fixture_self_banded_tautology",
    "Fixture_Dedup_Pair",
    "fixture_upper_ray_unreachable",
}
SELF_TEST_EXPECT_NOT_FINDING = {
    "fixture_upper_ray_tight",
    "fixture_tight_landauer_style",
    "fixture_touching_endpoint",
    "fixture_weak_three_decades",
    "fixture_wide_but_disclosed",      # suppressed via slack-by-design
    "fixture_zero_uncertainty_identity",
    "fixture_falsifier_negated",
    "fixture_falsify_hypothesis_binder",
    "fixture_bound_is_setof_predicate",
    "fixture_bound_named_two_levels",
}
SELF_TEST_EXPECT_UNPARSED = {
    "fixture_bound_is_setof_predicate",
    "fixture_bound_named_two_levels",
}
SELF_TEST_EXPECT_VIOLATION = {"fixture_interval_escapes_bound"}
SELF_TEST_EXPECT_NOT_VIOLATION = {
    # non-contained literals in a HYPOTHESIS binder / under `¬` are the
    # expected state, not a violation
    "fixture_falsify_hypothesis_binder",
    "fixture_falsifier_negated",
    # the same falsifier in `Not (...)` and `... → False` surface form
    "fixture_falsifier_not_identifier",
    "fixture_falsifier_arrow_false",
}
# name -> the sites that must have been MERGED into it (one claim, two
# syntactic sites: instance field + the `change`-form theorem proving it)
SELF_TEST_EXPECT_MERGED = {
    "Fixture_Dedup_Pair": "fixtureDedupPair_consistent",
}
SELF_TEST_EXPECT_MARGIN = {
    # name -> (lo, hi) inclusive decade window the margin must land in
    "fixture_weak_three_decades": (2.9, 3.1),
    "fixture_slack_20_oom_gap": (18.0, 21.0),
}


def run_self_test(fixture_dir):
    failures = []
    claims, unparsed, n_files, n_meas = scan(fixture_dir)
    # The corpus directory is shared with every other detector's fixtures and
    # grows over time; scope every assertion to THIS detector's fixture file so
    # a sibling fixture landing tomorrow cannot flip this gate.
    mine = os.path.basename(FIXTURE_PATH)
    claims = [c for c in claims if os.path.basename(c["file"]) == mine]
    unparsed = [c for c in unparsed if os.path.basename(c["file"]) == mine]
    if not claims:
        print(f"SELF-TEST: FAIL — fixture {FIXTURE_PATH} produced no claims "
              f"(missing or unreadable?)")
        return 3
    rep = build_report(fixture_dir, claims, unparsed, n_files, n_meas)
    by_name = {}
    for c in claims:
        by_name.setdefault(c["name"], c)

    for name, expected in SELF_TEST_EXPECT_CLASS.items():
        got = by_name.get(name, {}).get("klass")
        if name not in by_name:
            failures.append(f"MISSING CLAIM: {name} was not extracted at all")
        elif got != expected:
            failures.append(f"CLASS: {name} expected {expected}, got {got}")

    finding_names = {c["name"] for c in rep["findings"]}
    for name in SELF_TEST_EXPECT_FINDING:
        if name not in finding_names:
            failures.append(f"POSITIVE MISSED: {name} not reported as a finding")
    for name in SELF_TEST_EXPECT_NOT_FINDING:
        if name in finding_names:
            failures.append(f"NEGATIVE CONTROL FLAGGED: {name} must not be a "
                            f"finding")

    unparsed_names = {c["name"] for c in rep["unparsed"]}
    for name in SELF_TEST_EXPECT_UNPARSED:
        if name not in unparsed_names:
            failures.append(f"UNPARSED MISSED: {name} should be reported "
                            f"unparsed, not scored")
        if by_name.get(name, {}).get("klass") is not None:
            failures.append(f"UNPARSED SCORED: {name} was classified despite "
                            f"being unparseable")

    violation_names = {c["name"] for c in rep["containment_violations"]}
    for name in SELF_TEST_EXPECT_VIOLATION:
        if name not in violation_names:
            failures.append(f"VIOLATION MISSED: {name} interval escapes its "
                            f"bound but was not reported")
    for name in SELF_TEST_EXPECT_NOT_VIOLATION:
        if name in violation_names:
            failures.append(f"SPURIOUS VIOLATION: {name} is a counterfactual "
                            f"/ falsifier, not an asserted containment")
    if rep["falsifiers_whose_literals_are_contained"]:
        failures.append(
            "SPURIOUS FALSE-FALSIFIER: "
            f"{[c['name'] for c in rep['falsifiers_whose_literals_are_contained']]}")

    for host, merged in SELF_TEST_EXPECT_MERGED.items():
        if merged in by_name:
            failures.append(f"DEDUP: {merged} and {host} are the same "
                            f"(measurement, bound) claim but were counted "
                            f"as two")
        also = [a["name"] for a in by_name.get(host, {}).get("also_at", [])]
        if merged not in also:
            failures.append(f"DEDUP PROVENANCE: {host} must record {merged} "
                            f"in `also_at`, got {also}")

    for name, (lo, hi) in SELF_TEST_EXPECT_MARGIN.items():
        am = by_name.get(name, {}).get("approach_margin")
        if not isinstance(am, float) or not (lo <= am <= hi):
            failures.append(f"MARGIN: {name} expected approach_margin in "
                            f"[{lo}, {hi}], got {am}")

    # Coverage must be meaningful on the fixture: the two deliberate
    # parse-failures are the ONLY unparsed claims.
    if rep["stats"]["claims_unparsed"] != len(SELF_TEST_EXPECT_UNPARSED):
        failures.append(
            f"COVERAGE: expected exactly {len(SELF_TEST_EXPECT_UNPARSED)} "
            f"unparsed fixture claims, got {rep['stats']['claims_unparsed']}: "
            f"{sorted(unparsed_names)}")

    print("SELF-TEST — scripts/detect-empirical-slack.py")
    print(f"  fixture: {fixture_dir}")
    print(f"  claims extracted: {len(claims)}  "
          f"coverage {rep['stats']['coverage_pct']}%")
    for name in sorted(SELF_TEST_EXPECT_CLASS):
        c = by_name.get(name, {})
        print(f"    {name:38s} {str(c.get('klass')):24s} "
              f"margin {fmt(c.get('approach_margin'))}")
    if failures:
        print("\n  FAILURES:")
        for f in failures:
            print(f"    - {f}")
        print("\n  SELF-TEST: FAIL")
        return 3
    print("\n  SELF-TEST: PASS "
          "(all planted positives caught; all negative controls clean)")
    return 0


# ============================================================
# Main
# ============================================================

def main():
    ap = argparse.ArgumentParser(
        description="Empirical discrimination index for Validation/ "
                    "consistency claims")
    ap.add_argument("--json", action="store_true",
                    help="Print the report JSON to stdout")
    ap.add_argument("--summary", action="store_true",
                    help="Coverage + discrimination profile, one screen")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 on containment violations; exit 2 fail-closed "
                         "when no consistency claim was scanned")
    ap.add_argument("--min-coverage", type=float, default=None,
                    help="With --gate: exit 2 when parse coverage falls below "
                         "this percentage")
    ap.add_argument("--root", type=str, default=None,
                    help="Override the Lean source root (corpus mode: skips "
                         "writing the production report)")
    ap.add_argument("--self-test", action="store_true",
                    help="Run the planted fixture and assert positives caught "
                         "AND negative controls clean")
    args = ap.parse_args()

    if args.self_test:
        return run_self_test(os.path.dirname(FIXTURE_PATH))

    scan_root = args.root if args.root else LEAN_DIR
    corpus_mode = args.root is not None

    claims, unparsed, n_files, n_meas = scan(scan_root)
    rep = build_report(scan_root, claims, unparsed, n_files, n_meas)

    if not corpus_mode:
        with open(REPORT_PATH, "w") as fh:
            json.dump(json_sanitize(rep), fh, indent=2, allow_nan=False)

    gate_exit = 0
    if args.gate:
        if rep["stats"]["claims_total"] == 0:
            print("GATE FAIL (closed): no consistency claims scanned — "
                  "missing or unreadable source tree", file=sys.stderr)
            gate_exit = 2
        elif (args.min_coverage is not None
              and rep["stats"]["coverage_pct"] < args.min_coverage):
            print(f"GATE FAIL: parse coverage {rep['stats']['coverage_pct']}% "
                  f"< --min-coverage {args.min_coverage}", file=sys.stderr)
            gate_exit = 2
        elif rep["containment_violations"]:
            gate_exit = 1

    if args.json:
        print(json.dumps(json_sanitize(rep), indent=2, default=str,
                         allow_nan=False))
        return gate_exit
    if args.summary:
        print_summary(rep)
        return gate_exit
    print_human(rep)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
