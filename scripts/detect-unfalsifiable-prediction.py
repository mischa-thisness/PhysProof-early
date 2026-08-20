#!/usr/bin/env python3
"""
detect-unfalsifiable-prediction.py — the Popper gate for `Validation/`.

`PhysProof/Validation/TestablePrediction.lean` hands every prediction a
generic falsifier for free:

    theorem TestablePrediction.falsify
      (hTheory : T → isConsistent) (hViolation : ¬ isConsistent) : ¬ T := mt …

and `Validation/Falsifiability.lean` does the same for a bare
`Measurement` (`Measurement.falsifies` / `falsifies'`).  Those two files
already establish, in Lean, the *logical* half of Popper: modus tollens
is sound, `isConsistent` is a derived def (never a field, so no instance
can redefine it), and `MutationTest.lean` establishes the *specification-
strength* half — five deliberately-wrong values, four proved rejected and
two disclosed as PASSING (`alpha_s_5sigma_still_passes`,
`alpha_transposed_passes_canonical_band`), i.e. the project already knows
that "a mutant is only as caught as the band it is tested against is
tight".

None of those three files can check the remaining half, and this script
does exactly that half and nothing else:

    `falsify` is meaningful only if SOME reachable experimental outcome
    would discharge its `hViolation` argument.

A `TestablePrediction` whose bound no measurement could ever violate
inherits a `falsify` theorem that can never fire.  It typechecks, it is
not vacuous, not conditional-form, not axiom-discharged, not exfalso —
and it is not a prediction.  For every finding this detector prints the
concrete number that WOULD falsify the claim, or says plainly that no
such number exists.  That sentence is the point of the tool.

Five checks
-----------
[C1] NO-VIOLATOR BOUND
  C1a `universal-bound` (critical) — the bound is `Set.univ` / `{_ | True}`
      / `⊤`.  Literally no violator; the `falsify` hypothesis is
      unsatisfiable.
  C1b `numeric-unreachable-bound` (high) — the measurement has a real
      error bar (σ > 0) and EVERY live edge of the bound sits at least
      `SIGMA_THRESHOLD` σ away from the central value AND at least
      `REL_THRESHOLD` × |value| away.  Both conditions must hold: σ alone
      over-fires on ultra-precise data, relative distance alone over-fires
      on order-of-magnitude windows.
  C1c `exact-datum-unreachable-bound` (medium) — the measurement carries
      σ = 0 (an exact count, an SI-defined constant, a computed theory
      number), so no re-measurement of *this* datum can move it at all;
      flagged only when every edge is also ≥ `REL_THRESHOLD` × |value|
      away, i.e. the recorded value would have to change by more than its
      own magnitude.
  C1d `construction-floor-edge` (informational) — an edge at or below 0
      paired with a quantity this script classifies as nonnegative BY
      CONSTRUCTION (a mass, a lifetime, a count, a probability, …).  That
      edge is dead; the bound is falsifiable only from its other side.

[C2] FALSIFIER WITHOUT DATA — a `TestablePrediction` instance whose
  `measurement :=` field
  C2a `measurement-unresolved` (high) — does not resolve to any
      `def … : Measurement` literal (axiom-supplied, a parameter, or an
      opaque constant: there is no citation to check the falsifier
      against); or
  C2b `uncited-measurement` (medium / high) — resolves, but the
      `Measurement` literal carries `doi := ""`.  Severity rises to high
      when the `source :=` string is itself placeholder-flavoured
      (toy / test / mutation / TODO / hypothetical / N-A / …).

[C3] TEST FILE WITHOUT A TEST
  C3a `untested-test-file` (high) — a file that defines a `Measurement`
      and a `Set.Icc`-style theoretical bound but contains NO
      `TestablePrediction` instance and NO falsify-shaped declaration.
  C3b `consistency-only-file` (informational) — the file has instances
      and consistency theorems but not one falsify-shaped declaration:
      it records agreement and never records what disagreement would
      look like.

[C4] SELF-SEALING BOUND — circular empirical anchoring, the empirical
  analogue of conditional-form.
  C4a `self-sealing-bound` (critical) — the theoretical bound, after up
      to two levels of named-`def` resolution, projects a field
      (`.value` / `.uncertainty` / `.interval` / `.lower` / `.upper`) of
      the very `Measurement` it is tested against.  This is the
      session-647 `Set.Ici proton_lifetime_limit.value` failure, which
      made the consistency proof true by `le_refl`.
  C4b `bound-edge-tied-to-own-measurement` (medium) — an in-file theorem
      proves `TestablePrediction.theoreticalBound (alpha := A) = <expr>`
      where `<expr>` projects a field of A's own measurement.  The
      instance's stored literal is frozen (so the bound-widening ratchet
      still applies), but the documented *rule* for the falsification
      threshold is a function of the datum's own error bar.

[C5] FALSIFIER CONSEQUENT VACUITY
  `falsifier-consequent-vacuity` (high) — a falsify-shaped theorem whose
  conclusion is `¬ P` for a `P` that is an `opaque … : Prop` discharged
  by an `axiom P.placeholder`.  Refuting a stub refutes nothing: `P` has
  no unfolding, so `¬ P` carries no physical content.

Suppression
-----------
`unfalsifiable-by-design` in a COMMENT within 12 lines above (or on) the
declaration / instance line suppresses every decl-level finding for that
site.  The marker must sit in a Lean comment: an occurrence inside a
string literal (`source := "… unfalsifiable-by-design"`) does NOT
suppress, because a gate that can be silenced from inside shipped data is
not a gate.  RESIDUAL HOLE, disclosed: the comment test reuses
`strip_comments`, whose line-comment rule is `--` to end of line and does
not know about string boundaries, so a marker inside a string that ALSO
contains `--` (`source := "x -- unfalsifiable-by-design"`) still
suppresses.  Closing it needs a string-aware Lean lexer, which this
scanner does not have.  For the FILE-level C3 checks the marker must appear in the
first 40 lines — a file-wide verdict needs a file-header claim, and a
marker parked on one instance 200 lines down must not silently disable
the whole-file check.  It is
legitimate for definitional and mathematical-consistency checks that are
not empirical claims at all — an SI-defined constant (post-2019 Josephson
K_J, von Klitzing R_K), an exactly-computed discrete action, a design
parameter recorded as a `Measurement` for bookkeeping.  Use it with a
one-line reason; the suppression is itself an honesty claim.

False-positive profile (documented honestly)
--------------------------------------------
- C1b/C1c thresholds are a JUDGEMENT, not a theorem.  `SIGMA_THRESHOLD`
  = 1000 and `REL_THRESHOLD` = 1.0 were calibrated on the live corpus
  (2026-07-26: 195 instances → 1 C1b + 5 C1c).  A genuine
  order-of-magnitude prediction whose datum happens to be very precise
  (a Planck-scale floor tested by a 10-digit constant) will trip C1b even
  though the physics is a real, if lopsided, bet.  Loosening either
  threshold floods the report; tightening it hides real cases.
  A WELL-CONFIRMED prediction and an UNFALSIFIABLE one are the same shape
  under any "distance to the nearest edge" metric, and this script cannot
  tell them apart.  `0 < α < 1` (QED perturbativity — refutable a priori,
  confirmed by nine orders of magnitude) trips C1b at `high` exactly like
  a bound drawn to be unreachable.  Read every C1b/C1c line as "this
  instance cannot discriminate", never as "the author cheated".
- The `REL_THRESHOLD` conjunct does NO WORK on a lower edge of 0: for any
  datum with `value ≠ 0`, `|value − 0| / |value|` is identically 1.0, so
  the ≥ 1× test passes automatically.  All six live C1b/C1c findings have
  lower edge exactly 0, so on today's corpus the pair of criteria
  collapses to "σ-distance is huge AND the upper edge is at least
  2 × value (or absent)".  The relative guard protects the UPPER edge
  only; it is not the independent second opinion the two-condition
  framing suggests.
- C1d's "nonnegative by construction" verdict is NAME-BASED — it matches
  a curated vocabulary (mass / lifetime / entropy / probability / count /
  …) against the phantom type name, the measurement identifier, and the
  `experimentName` string.  A quantity whose name says "energy" but which
  is a *binding* energy (legitimately negative), or a residual/difference
  named after a positive quantity, will be misclassified.  C1d is
  informational for exactly this reason and never gates.
- C2b flags EVERY empty `doi`.  Self-measured project metrics
  (`AwarenessTest`, `ProofEconomyTest`), engineering benchmarks with no
  DOI to cite (`UltimateLaptopTest`), and legitimately DOI-less standards
  documents (a CGPM resolution) all land here.  The finding is "there is
  no DOI on the datum this falsifier is anchored to", which is true; it
  is not an accusation that the number is wrong.
- C2 is deliberately scoped to `TestablePrediction` instances.  Mutation
  fixtures (`MutationTest.lean`) carry `doi := ""` BY DESIGN — they are
  the falsifiers, not the data — and are not instance measurements, so
  they are out of scope.  This is a chosen false-NEGATIVE, not an
  oversight.
- C3a's "declares a bound" test is the syntactic presence of a
  `Set.Icc`-family interval anywhere in the file; an infrastructure file
  that merely mentions one (`Consistency.lean` proving generic interval
  lemmas) is a structural true positive but a semantic false alarm.
  C3a's "has a test" test is likewise syntactic: it recognises a
  keyword-named theorem, `Measurement.falsifies`,
  `TestablePrediction.falsify`, `¬ … consistentWith`, an anonymous
  `example` over `consistentWith`, and a NAMED theorem that performs the
  comparison (`.consistentWith`, or `.value ∈ Set.…`).  The last two
  cases downgrade the verdict to `low` so it never gates, because for
  them the sentence "the comparison is never written down" would be
  FALSE.  A file that tests its datum by some sixth idiom is still a
  false positive; report it and the recogniser gets a seventh case.
- C3b will name every file whose predictions are all one-sided
  agreements.  Many are honest: a benchmark that pins an exact
  quantised ratio has nothing to falsify beyond the ratio itself.
- C4a resolves named endpoints through at most two `def`/`abbrev` levels
  and is purely textual: a bound routed through a structure projection, a
  typeclass field, or three levels of indirection is a MISS.  It also
  cannot see through `show` / `change` retyping.
- C5 only recognises the project's `opaque P : Prop` + `axiom
  P.placeholder` idiom.  A stub Prop built any other way is a miss.
- Disclosed false NEGATIVES from the live run (2026-07-26), recorded so
  nobody reads a clean line as a clean bill of health:
  * `BMVSeparationTest` (GravEntanglementTest.lean) is the same
    design-parameter-with-σ=0 class as the two BMV nodes C1c does flag,
    but its nearest edge sits 0.96 × |value| away — just under
    `REL_THRESHOLD` — so it is silently skipped.  The threshold is a
    cliff, not a ramp.
  * `josephson_si_2019` records "a nominal 0.001 GHz/V … the true
    uncertainty is 0" for an SI-*defined* constant.  That placeholder σ
    gives every edge a finite σ-distance and hides the node from C1c
    entirely; only C2b (empty DOI) catches it.  A fabricated error bar
    defeats the σ criterion by construction.
  * `GlueballMassGapTest` carries the same `Set.Ioi 0` bound as the
    flagged `MassGapScaleTest`, but at 33σ rather than 1.6 × 10⁸σ, so
    C1b abstains — correctly, since a lattice glueball mass consistent
    with zero is exactly the outcome that WOULD refute the mass gap.
    It surfaces only as a C1d informational.
- The rational evaluator understands integers, decimals, `+ - * / ^`,
  parentheses, type ascriptions, `Real.sqrt`, and `Real.pi`.  Anything
  else (a bound edge that is a symbolic expression, a `Measurement` whose
  `value :=` is a definition rather than a literal) is counted in
  `stats.unparsed_*` and is NEVER flagged — a parse failure must not
  masquerade as a finding.
- The scanner counts tokens; the author carries the discipline beyond
  what it detects (Core Principle 5).

Relation to the existing detectors (checked, not assumed)
---------------------------------------------------------
- `lint-name-claim.py` [NUMERIC-INTERVAL] verifies that a claimed
  consistency ACTUALLY HOLDS arithmetically.  This script asks the
  opposite question: could it ever FAIL?  A bound can be simultaneously
  arithmetically sound (name-claim clean) and unfalsifiable (flagged
  here).
- `check-bound-widening.py` compares two git revisions and blocks a bound
  from being RELAXED over time.  This script judges the bound as it
  stands today, with no history.
- `detect-conditional-form.py` finds a theorem that takes its conclusion
  as a hypothesis.  C4 is the empirical analogue — a bound that takes its
  own measurement as an endpoint — and shares no code or heuristic.
- `detect-vacuous.py` / `detect-exfalso-vacuous.py` key on `True`,
  `trivial` and `exfalso`.  Every finding below typechecks with real
  mathematical content; the defect is that the content is unrefutable.

OVERLAP DISCLOSURE — two sibling detectors landed in the same session and
this script does NOT claim their ground:
- `detect-empirical-slack.py` scores every consistency claim by
  `approach_margin` in *measurement widths* and owns three classes that
  subsume parts of C1/C4: `UNFALSIFIABLE_BY_WIDTH` (⊇ this script's C1a
  universal-bound), `SELF_BANDED_TAUTOLOGY` (⊇ C4a, and it finds 43 live
  sites numerically where C4a's textual field-projection test finds 0),
  and `NON_DISCRIMINATING` (overlaps C1b).  Its positivity-floor rule is
  the same observation this script reports as C1d, used there as an
  internal EXCLUSION rather than surfaced as output.  Where this script
  is genuinely additive:
    * C1c scores exactly the population empirical-slack declares out of
      scope — its own FP profile says "Zero-uncertainty measurements
      (48 live) land in UNDEFINED_ZERO_WIDTH and contribute nothing".
      Measurement-widths is undefined at σ = 0; fractions of |value| is
      not.  All five live C1c findings are invisible to that metric.
    * C4b reports the in-file THEOREM that proves the tie
      (`theoreticalBound (alpha := A) = f(m.σ)`), not the numeric
      coincidence: empirical-slack notes Holevo's grazing edge under
      `data_set_edges`, this script names both Holevo and Landauer and
      quotes the rule being proved.
    * C3 (file-level Popper coverage) and C5 (refuting an opaque
      placeholder Prop) have no counterpart anywhere.
    * Every finding carries the concrete falsifying NUMBER.
- `detect-measurement-hygiene.py` audits the `Measurement` numbers
  themselves, DOI syntax included, so C2b's empty-DOI test overlaps it.
  C2a (an instance whose `measurement :=` resolves to nothing at all) is
  a property of the INSTANCE, not of any Measurement literal, and has no
  counterpart there.
  Anyone consolidating this family should keep C1c, C2a, C3, C4b and C5
  and fold C1a/C1d/C4a into `detect-empirical-slack.py`.

Output: `.unfalsifiable-prediction-report.json`
    {generated, root, findings, informational, stats}

Usage:
    python3 scripts/detect-unfalsifiable-prediction.py              # report
    python3 scripts/detect-unfalsifiable-prediction.py --summary    # counts
    python3 scripts/detect-unfalsifiable-prediction.py --json       # JSON
    python3 scripts/detect-unfalsifiable-prediction.py --gate       # exit 1
    python3 scripts/detect-unfalsifiable-prediction.py --self-test  # fixture
    python3 scripts/detect-unfalsifiable-prediction.py \
        --root tests/honesty-fraud-corpus     # corpus mode (no report write)

Exit codes: 0 clean (or non-gate mode), 1 findings with --gate (or a
failing --self-test), 2 fail-closed empty scan with --gate.
"""

from __future__ import annotations

import argparse
import json
import math
import os
import re
import sys
from datetime import datetime, timezone
from fractions import Fraction
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import DECL_PREFIX, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".unfalsifiable-prediction-report.json")
FIXTURE_PATH = os.path.join(PROJECT_DIR, "tests", "honesty-fraud-corpus",
                            "unfalsifiable_fixture.lean")

SUPPRESS_MARKER = "unfalsifiable-by-design"
SUPPRESS_WINDOW = 12          # lines above the decl that a marker covers

# --- C1b / C1c calibration (live corpus 2026-07-26; see FP profile) --------
SIGMA_THRESHOLD = 1000.0      # σ of headroom before an edge is "unreachable"
REL_THRESHOLD = 1.0           # fraction of |value| the datum must move

IDENT = r"[A-Za-z_Ͱ-Ͽἀ-῿][\w.Ͱ-Ͽἀ-῿']*"

THEOREM_DECL_RE = decl_re("theorem", "lemma")

MEAS_DEF_RE = re.compile(
    r"^[ \t]*" + DECL_PREFIX + r"def\s+(" + IDENT + r")\s*:\s*Measurement\b")

# `instance : TestablePrediction Foo where` / `instance foo : TestablePrediction (Fin 1) where`
INSTANCE_RE = re.compile(
    r"instance\s*(?:" + IDENT + r"\s*)?:\s*TestablePrediction\s+"
    r"(?:\(\s*(?P<paren>[^)]*?)\s*\)|(?P<bare>" + IDENT + r"))")

DEF_BODY_RE = re.compile(
    r"^[ \t]*" + DECL_PREFIX + r"(?:def|abbrev)\s+(" + IDENT + r")\b")

OPAQUE_PROP_RE = re.compile(
    r"^[ \t]*" + DECL_PREFIX + r"opaque\s+(" + IDENT + r")\s*"
    r"(?:\([^)]*\)\s*)*:[^\n]*\bProp\b")
PLACEHOLDER_AXIOM_RE = re.compile(
    r"^[ \t]*" + DECL_PREFIX + r"axiom\s+(" + IDENT + r")\.placeholder\b")

FALSIFY_NAME_RE = re.compile(
    r"falsif|refut|reject|violat|exclud|ruled_out|_kills|not_consistent"
    r"|inconsistent|_fails|disproof|disprove", re.IGNORECASE)

MEAS_FIELD_RE_TMPL = r"\b{}\s*\.\s*(?:value|uncertainty|interval|lower|upper)\b"

SET_INTERVAL_RE = re.compile(
    r"^Set\.(Icc|Ico|Ioc|Ioo|Ici|Ioi|Iic|Iio|univ)\b(.*)$", re.S)
ANY_INTERVAL_RE = re.compile(r"\bSet\.(?:Icc|Ico|Ioc|Ioo|Ici|Ioi|Iic|Iio)\b")
UNIV_BOUND_RE = re.compile(
    r"^(?:Set\.univ|\(\s*Set\.univ[^)]*\)|⊤|\{\s*_\s*\|\s*True\s*\}"
    r"|\{\s*_\s*:\s*[^|]*\|\s*True\s*\}|Set\.univ\s*:.*)$")

# Quantity kinds that cannot be negative as this project records them.
# NAME-BASED and therefore informational-only (see FP profile).
NONNEG_BY_CONSTRUCTION = re.compile(
    r"\b(?:mass|masses|energy|temperature|temp|lifetime|half[_ -]?life|length"
    r"|distance|radius|diameter|area|volume|wavelength|frequency|period"
    r"|duration|count|counts|number|probability|fidelity|visibility|contrast"
    r"|entropy|capacity|rate|ops|bits|bit|resistance|conductance|intensity"
    r"|luminosity|power|width|speed|tension|density|pressure|magnitude"
    r"|amplitude|coherence|purity|efficiency|throughput|separation|gap"
    r"|charge_ratio|norm|variance)\b", re.IGNORECASE)

PLACEHOLDER_SOURCE_RE = re.compile(
    r"\b(?:toy|test|mutation|mutant|placeholder|todo|tbd|n/?a|dummy|example"
    r"|hypothetical|derived|synthetic|fake)\b", re.IGNORECASE)

OPEN_BR = "([{⟨⦃"
CLOSE_BR = ")]}⟩⦄"


# ============================================================
# Lean text utilities
# ============================================================

def strip_comments(s: str) -> str:
    """Strip block (/- -/) and line (--) comments, preserving line layout."""
    out = []
    depth = 0
    i = 0
    n = len(s)
    while i < n:
        if s[i:i + 2] == "/-":
            depth += 1
            i += 2
            continue
        if depth > 0 and s[i:i + 2] == "-/":
            depth -= 1
            i += 2
            continue
        out.append(s[i] if depth == 0 else ("\n" if s[i] == "\n" else " "))
        i += 1
    return re.sub(r"--.*$", "", "".join(out), flags=re.MULTILINE)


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


def relpath(fp, root):
    if fp.startswith(PROJECT_DIR):
        return os.path.relpath(fp, PROJECT_DIR)
    return os.path.relpath(fp, root)


# ============================================================
# Rational evaluation of Lean numeric expressions
# ============================================================

ASCRIPTION_RE = re.compile(
    r"\(\s*([^():]*?)\s*:\s*(?:ℝ|ℚ|ℤ|ℕ|Real|Rat|Int|Nat)\s*\)")
TOKEN_RE = re.compile(r"\s*(\d+\.\d+|\d+|[()+\-*/^]|Real\.sqrt|Real\.pi)")


def _strip_ascriptions(e: str) -> str:
    e = e.strip()
    for _ in range(6):
        nxt = ASCRIPTION_RE.sub(r"(\1)", e)
        if nxt == e:
            break
        e = nxt
    return e


class _Parser:
    """Tiny recursive-descent evaluator over exact `Fraction`s."""

    def __init__(self, toks):
        self.t = toks
        self.i = 0

    def peek(self):
        return self.t[self.i] if self.i < len(self.t) else None

    def eat(self):
        v = self.t[self.i]
        self.i += 1
        return v

    def expr(self):
        v = self.term()
        while self.peek() in ("+", "-"):
            op = self.eat()
            r = self.term()
            v = v + r if op == "+" else v - r
        return v

    def term(self):
        v = self.unary()
        while self.peek() in ("*", "/"):
            op = self.eat()
            r = self.unary()
            if op == "/":
                if r == 0:
                    raise ValueError("division by zero")
                v = v / r
            else:
                v = v * r
        return v

    def unary(self):
        if self.peek() == "-":
            self.eat()
            return -self.unary()
        return self.power()

    def power(self):
        v = self.atom()
        if self.peek() == "^":
            self.eat()
            e = self.unary()
            if e.denominator != 1 or abs(e) > 400:
                raise ValueError("unsupported exponent")
            v = v ** int(e)
        return v

    def atom(self):
        p = self.peek()
        if p is None:
            raise ValueError("unexpected end")
        if p == "(":
            self.eat()
            v = self.expr()
            if self.peek() != ")":
                raise ValueError("unbalanced paren")
            self.eat()
            return v
        if p == "Real.sqrt":
            self.eat()
            v = self.atom()
            if v < 0:
                raise ValueError("sqrt of negative")
            return Fraction(math.sqrt(float(v))).limit_denominator(10 ** 12)
        if p == "Real.pi":
            self.eat()
            return Fraction(math.pi).limit_denominator(10 ** 12)
        if p[0].isdigit():
            self.eat()
            return Fraction(p)
        raise ValueError(f"unsupported token {p!r}")


def to_rational(expr):
    """Exact `Fraction` for a Lean numeric literal expression, else None.

    A parse failure returns None and the caller records it in
    `stats.unparsed_*`: an unparsed expression must never be flagged."""
    if expr is None:
        return None
    e = _strip_ascriptions(expr)
    toks = []
    i = 0
    while i < len(e):
        m = TOKEN_RE.match(e, i)
        if not m:
            return None
        toks.append(m.group(1))
        i = m.end()
    if not toks:
        return None
    try:
        p = _Parser(toks)
        v = p.expr()
        return v if p.i == len(toks) else None
    except (ValueError, ZeroDivisionError, OverflowError):
        return None


def split_top_args(s):
    """Split a Lean application's arguments at bracket depth 0."""
    args = []
    depth = 0
    cur = ""
    for ch in s:
        if ch in OPEN_BR:
            depth += 1
        elif ch in CLOSE_BR:
            depth -= 1
        if ch == " " and depth == 0:
            if cur.strip():
                args.append(cur.strip())
            cur = ""
        else:
            cur += ch
    if cur.strip():
        args.append(cur.strip())
    return args


def parse_bound(expr):
    """(kind, lo, hi, lo_ok, hi_ok) for a `Set.*` interval expression.

    `lo`/`hi` are `Fraction | None` (None = unbounded on that side);
    `lo_ok`/`hi_ok` say whether a present edge parsed numerically."""
    e = _strip_ascriptions(re.sub(r"\s+", " ", expr).strip())
    e = e.strip()
    while e.startswith("(") and e.endswith(")") and _balanced(e[1:-1]):
        e = e[1:-1].strip()
    if UNIV_BOUND_RE.match(e):
        return ("univ", None, None, True, True)
    m = SET_INTERVAL_RE.match(e)
    if not m:
        return (None, None, None, False, False)
    kind = m.group(1)
    args = split_top_args(m.group(2).strip())
    if kind == "univ":
        return ("univ", None, None, True, True)
    if kind in ("Icc", "Ico", "Ioc", "Ioo"):
        if len(args) < 2:
            return (kind, None, None, False, False)
        lo, hi = to_rational(args[0]), to_rational(args[1])
        return (kind, lo, hi, lo is not None, hi is not None)
    if kind in ("Ici", "Ioi"):
        if len(args) < 1:
            return (kind, None, None, False, True)
        lo = to_rational(args[0])
        return (kind, lo, None, lo is not None, True)
    if kind in ("Iic", "Iio"):
        if len(args) < 1:
            return (kind, None, None, True, False)
        hi = to_rational(args[0])
        return (kind, None, hi, True, hi is not None)
    return (None, None, None, False, False)


def _balanced(s):
    depth = 0
    for ch in s:
        if ch in OPEN_BR:
            depth += 1
        elif ch in CLOSE_BR:
            depth -= 1
            if depth < 0:
                return False
    return depth == 0


def fmt_num(x):
    """Human-readable decimal for a Fraction (falsifying numbers must be
    readable, not 1234567/1000000)."""
    if x is None:
        return "?"
    f = float(x)
    if f == int(f) and abs(f) < 1e15:
        return str(int(f))
    return f"{f:.6g}"


# ============================================================
# Model extraction
# ============================================================

class Model:
    def __init__(self):
        self.files = {}          # path -> (raw_lines, clean_lines)
        self.measurements = {}   # (path, name) -> dict
        self.by_name = {}        # name -> [dict]
        self.instances = []      # list of dict
        self.defs = {}           # (path, name) -> body text
        self.opaque_props = set()
        self.placeholder_axioms = set()
        self.theorems = []       # list of dict
        self.unparsed_bounds = []
        self.unparsed_measurements = []


def field_block(clean_lines, start):
    """Collect the `field := value` lines of a `… where` structure literal."""
    fields = {}
    j = start + 1
    n = len(clean_lines)
    while j < n and j < start + 30:
        line = clean_lines[j]
        if line.strip() == "":
            j += 1
            continue
        if not line.startswith((" ", "\t")):
            break
        m = re.match(r"[ \t]+(\w+)\s*:=\s*(.*)$", line)
        if m:
            val = m.group(2).strip()
            k = j + 1
            # Continuation lines (deeper indent, no `:=` of their own).
            while (k < n and clean_lines[k].strip()
                   and not re.match(r"[ \t]+\w+\s*:=", clean_lines[k])
                   and clean_lines[k].startswith((" ", "\t"))
                   and len(clean_lines[k]) - len(clean_lines[k].lstrip())
                   > len(line) - len(line.lstrip())):
                val += " " + clean_lines[k].strip()
                k += 1
            fields.setdefault(m.group(1), val)
            j = k
            continue
        j += 1
    return fields


def decl_body(clean_lines, start):
    """Text of a declaration from its header to the next top-level decl."""
    stop = re.compile(
        r"^[ \t]*" + DECL_PREFIX
        + r"(?:theorem|lemma|def|abbrev|axiom|instance|class|structure"
        r"|inductive|opaque|namespace|end\b|open\\s(?![^\\n]*\\bin\\b)|section\b|example\b"
        r"|attribute\b|#check|#eval|#print|@\[)")
    out = [clean_lines[start]]
    j = start + 1
    n = len(clean_lines)
    while j < n and j < start + 200:
        if stop.match(clean_lines[j]):
            break
        out.append(clean_lines[j])
        j += 1
    return "\n".join(out)


def build_model(root):
    mdl = Model()
    for fp in find_lean_files(root):
        content = read_file(fp)
        if content is None:
            continue
        raw_lines = content.split("\n")
        clean_lines = strip_comments(content).split("\n")
        # The stored "raw" lines are the SUPPRESSION view: a marker counts
        # only when it lives in a COMMENT, i.e. it is present in the raw
        # line and gone from the comment-stripped line.  An occurrence that
        # survives stripping is inside a string literal (`source := "…
        # unfalsifiable-by-design"`) and is neutralised here — a gate that
        # can be silenced from inside shipped data is not a gate.
        supp_lines = [
            (r if (SUPPRESS_MARKER in r
                   and SUPPRESS_MARKER not in (clean_lines[i]
                                               if i < len(clean_lines) else ""))
             else r.replace(SUPPRESS_MARKER, "<marker-in-string-ignored>"))
            for i, r in enumerate(raw_lines)]
        mdl.files[fp] = (supp_lines, clean_lines)

    for fp, (_raw, clean) in mdl.files.items():
        n = len(clean)
        for i in range(n):
            line = clean[i]

            m = MEAS_DEF_RE.match(line)
            if m:
                flds = field_block(clean, i)
                rec = {
                    "name": m.group(1), "file": fp, "line": i + 1,
                    "value_expr": flds.get("value"),
                    "unc_expr": flds.get("uncertainty"),
                    "doi": _unquote(flds.get("doi")),
                    "source": _unquote(flds.get("source")),
                    "experiment": _unquote(flds.get("experimentName")),
                    "dimension": flds.get("dimension"),
                }
                rec["value"] = to_rational(rec["value_expr"])
                rec["unc"] = to_rational(rec["unc_expr"])
                if rec["value"] is None or rec["unc"] is None:
                    mdl.unparsed_measurements.append(
                        {"name": rec["name"], "file": relpath(fp, root),
                         "line": rec["line"],
                         "value_expr": rec["value_expr"],
                         "uncertainty_expr": rec["unc_expr"]})
                mdl.measurements[(fp, rec["name"])] = rec
                mdl.by_name.setdefault(rec["name"], []).append(rec)
                continue

            mi = INSTANCE_RE.search(line)
            if mi:
                alpha = (mi.group("paren") or mi.group("bare") or "?").strip()
                flds = field_block(clean, i)
                mdl.instances.append({
                    "alpha": alpha, "file": fp, "line": i + 1,
                    "bound_expr": flds.get("theoreticalBound"),
                    "meas_name": (flds.get("measurement") or "").strip(),
                })
                continue

            md = DEF_BODY_RE.match(line)
            if md:
                mdl.defs[(fp, md.group(1))] = decl_body(clean, i)

            mo = OPAQUE_PROP_RE.match(line)
            if mo:
                mdl.opaque_props.add(mo.group(1))
            ma = PLACEHOLDER_AXIOM_RE.match(line)
            if ma:
                mdl.placeholder_axioms.add(ma.group(1))

            mt = THEOREM_DECL_RE.match(line)
            if mt:
                mdl.theorems.append({
                    "name": mt.group("name"), "file": fp, "line": i + 1,
                    "text": decl_body(clean, i),
                })
    return mdl


def _unquote(s):
    if s is None:
        return None
    m = re.match(r'^\s*"(.*)"\s*$', s, re.S)
    return m.group(1) if m else s.strip()


def resolve_measurement(mdl, fp, name):
    """Same-file definition wins (fixtures and `private def`s reuse names)."""
    if not name:
        return None
    if (fp, name) in mdl.measurements:
        return mdl.measurements[(fp, name)]
    cands = mdl.by_name.get(name) or []
    short = name.split(".")[-1]
    if not cands and short != name:
        cands = mdl.by_name.get(short) or []
    if len(cands) == 1:
        return cands[0]
    if cands:
        same_dir = [c for c in cands
                    if os.path.dirname(c["file"]) == os.path.dirname(fp)]
        if len(same_dir) == 1:
            return same_dir[0]
        return None          # genuinely ambiguous: do not guess
    return None


def is_suppressed(raw_lines, line_no, window=SUPPRESS_WINDOW):
    lo = max(0, line_no - 1 - window)
    return any(SUPPRESS_MARKER in raw_lines[j]
               for j in range(lo, min(line_no, len(raw_lines))))


# ============================================================
# C1 — no-violator bound
# ============================================================

def edge_reachability(value, unc, edge):
    """(sigma_move, rel_move) — how far the CENTRAL value must travel to
    reach `edge`, in units of σ and of |value|.

    Two abstentions, both deliberately fail-OPEN (report 0 = "reachable",
    never flag) because the metric is undefined rather than large:
      * `gap == 0` — the datum sits exactly on the edge; any drift at all
        violates the bound, so the edge is maximally reachable.
      * `value == 0` — "move by a fraction of the value" has no meaning at
        zero (AwarenessA1's 0-character witness against a [0, 1000] cap:
        the real falsifier is a 1001-character witness, which the relative
        metric cannot see)."""
    gap = abs(value - edge)
    if gap == 0:
        return 0.0, 0.0
    sigma = math.inf if unc == 0 else float(gap / unc)
    rel = 0.0 if value == 0 else float(gap / abs(value))
    return sigma, rel


def nonneg_by_construction(*names):
    blob = " ".join(str(n) for n in names if n)
    blob = re.sub(r"(?<=[a-z0-9])(?=[A-Z])", " ", blob)   # camelCase → words
    return bool(NONNEG_BY_CONSTRUCTION.search(blob))


def check_c1(mdl, root, findings, informational, stats):
    for inst in mdl.instances:
        fp = inst["file"]
        raw = mdl.files[fp][0]
        rel = relpath(fp, root)
        label = f"TestablePrediction {inst['alpha']}"
        if inst["bound_expr"] is None:
            continue
        kind, lo, hi, lo_ok, hi_ok = parse_bound(inst["bound_expr"])
        suppressed = is_suppressed(raw, inst["line"])

        if kind is None or not (lo_ok and hi_ok):
            mdl.unparsed_bounds.append(
                {"alpha": inst["alpha"], "file": rel, "line": inst["line"],
                 "bound": inst["bound_expr"]})
            continue

        if kind == "univ":
            if not suppressed:
                findings.append({
                    "check": "universal-bound", "severity": "critical",
                    "name": inst["alpha"], "decl": label,
                    "file": rel, "line": inst["line"],
                    "bound": inst["bound_expr"],
                    "detail": "theoretical bound is the universal set — every "
                              "conceivable outcome is 'consistent'",
                    "falsifying_outcome":
                        "NONE EXISTS. No real number lies outside Set.univ, so "
                        "`TestablePrediction.falsify`'s `hViolation` argument "
                        "is unsatisfiable and the falsifier can never fire.",
                })
            continue

        m = resolve_measurement(mdl, fp, inst["meas_name"])
        if m is None or m["value"] is None or m["unc"] is None:
            continue          # C2 / unparsed territory
        v, u = m["value"], m["unc"]
        stats["instances_numeric"] += 1

        edges = []
        if lo is not None:
            edges.append(("lower", lo))
        if hi is not None:
            edges.append(("upper", hi))
        if not edges:
            continue

        analysed = []
        for side, e in edges:
            sigma, rel_move = edge_reachability(v, u, e)
            analysed.append({"side": side, "edge": e,
                             "sigma_move": sigma, "rel_move": rel_move})

        all_unreachable = all(
            a["sigma_move"] >= SIGMA_THRESHOLD and a["rel_move"] >= REL_THRESHOLD
            for a in analysed)

        if all_unreachable and not suppressed:
            edge_txt = "; ".join(
                f"{a['side']} edge {fmt_num(a['edge'])} is "
                + ("∞" if a["sigma_move"] == math.inf
                   else f"{a['sigma_move']:.3g}")
                + f"σ away ({a['rel_move']:.3g}× the recorded value)"
                for a in analysed)
            need = "; ".join(
                f"the {a['side']} bound requires the measured value to move "
                f"from {fmt_num(v)} to {fmt_num(a['edge'])}"
                for a in analysed)
            if u == 0:
                findings.append({
                    "check": "exact-datum-unreachable-bound",
                    "severity": "medium",
                    "name": inst["alpha"], "decl": label,
                    "file": rel, "line": inst["line"],
                    "bound": inst["bound_expr"], "measurement": m["name"],
                    "value": fmt_num(v), "uncertainty": "0",
                    "detail": f"datum has σ = 0 (exact), and {edge_txt}",
                    "falsifying_outcome":
                        f"Only a revision of the recorded datum falsifies this: "
                        f"{need}. With σ = 0 no re-measurement of the same "
                        f"quantity can move it at all.",
                })
            else:
                findings.append({
                    "check": "numeric-unreachable-bound", "severity": "high",
                    "name": inst["alpha"], "decl": label,
                    "file": rel, "line": inst["line"],
                    "bound": inst["bound_expr"], "measurement": m["name"],
                    "value": fmt_num(v), "uncertainty": fmt_num(u),
                    "detail": f"{edge_txt} (thresholds: ≥{SIGMA_THRESHOLD:g}σ "
                              f"AND ≥{REL_THRESHOLD:g}× value)",
                    "falsifying_outcome":
                        f"{need} — i.e. an experimental uncertainty of at least "
                        f"{fmt_num(min(abs(v - a['edge']) for a in analysed))} "
                        f"against a recorded σ of {fmt_num(u)}. No plausible "
                        f"re-measurement of this quantity reaches that.",
                })
            continue

        # C1d — an edge that is dead by construction (informational).
        if suppressed:
            continue
        nonneg = nonneg_by_construction(
            inst["alpha"], m["name"], m["experiment"])
        if not nonneg:
            continue
        for a in analysed:
            if a["side"] == "lower" and a["edge"] <= 0:
                informational.append({
                    "check": "construction-floor-edge",
                    "severity": "informational",
                    "name": inst["alpha"], "decl": label,
                    "file": rel, "line": inst["line"],
                    "bound": inst["bound_expr"], "measurement": m["name"],
                    "detail": f"lower edge {fmt_num(a['edge'])} sits at or below "
                              f"zero for a quantity classified nonnegative by "
                              f"construction (name-based) — that edge is dead",
                    "falsifying_outcome":
                        f"No outcome violates the lower edge: a "
                        f"'{m['experiment'] or m['name']}' below "
                        f"{fmt_num(a['edge'])} is not a physically producible "
                        f"reading. Only the upper edge is live.",
                })


# ============================================================
# C2 — falsifier without data
# ============================================================

def check_c2(mdl, root, findings, stats):
    for inst in mdl.instances:
        fp = inst["file"]
        raw = mdl.files[fp][0]
        rel = relpath(fp, root)
        label = f"TestablePrediction {inst['alpha']}"
        if is_suppressed(raw, inst["line"]):
            continue
        name = inst["meas_name"]
        m = resolve_measurement(mdl, fp, name)
        if m is None:
            findings.append({
                "check": "measurement-unresolved", "severity": "high",
                "name": inst["alpha"], "decl": label,
                "file": rel, "line": inst["line"],
                "measurement": name or "(absent)",
                "detail": f"`measurement := {name or '(absent)'}` does not "
                          f"resolve to any `def … : Measurement` literal in the "
                          f"scanned tree (axiom-supplied, a parameter, an "
                          f"opaque constant, or an ambiguous duplicate name)",
                "falsifying_outcome":
                    "UNDETERMINABLE. Without a resolvable Measurement literal "
                    "there is no value ± σ to compare against the bound, so no "
                    "number can be named that would fire the falsifier.",
            })
            continue
        stats["instances_resolved"] += 1
        if m["doi"]:
            continue
        src = m["source"] or ""
        placeholderish = bool(PLACEHOLDER_SOURCE_RE.search(src)) or not src
        findings.append({
            "check": "uncited-measurement",
            "severity": "high" if placeholderish else "medium",
            "name": inst["alpha"], "decl": label,
            "file": rel, "line": inst["line"],
            "measurement": m["name"],
            "measurement_site": f"{relpath(m['file'], root)}:{m['line']}",
            "detail": f"paired measurement `{m['name']}` has `doi := \"\"` "
                      f"(source = {src!r})"
                      + (" — source string reads as a placeholder"
                         if placeholderish else ""),
            "falsifying_outcome":
                f"A reading of {fmt_num(m['value'])} ± {fmt_num(m['unc'])} "
                f"outside the declared bound would fire the falsifier — but "
                f"with no DOI there is no external record to re-check the datum "
                f"against, so the refutation is unauditable.",
        })


# ============================================================
# C3 — test file without a test
# ============================================================

def check_c3(mdl, root, findings, informational, corpus_mode):
    for fp, (raw, clean) in sorted(mdl.files.items()):
        rel = relpath(fp, root)
        in_scope = corpus_mode or ("Validation" + os.sep) in fp or \
            fp.endswith(os.sep + "Validation")
        if not in_scope:
            continue
        # File-level suppression must be a FILE-HEADER claim: a marker on a
        # single instance further down must not silently disable the
        # whole-file C3 verdict.
        if any(SUPPRESS_MARKER in ln for ln in raw[:40]):
            continue
        text = "\n".join(clean)
        has_meas = any(k[0] == fp for k in mdl.measurements)
        if not has_meas:
            continue
        has_bound = bool(ANY_INTERVAL_RE.search(text))
        has_inst = any(i["file"] == fp for i in mdl.instances)
        falsifiers = sorted({
            t["name"] for t in mdl.theorems
            if t["file"] == fp and FALSIFY_NAME_RE.search(t["name"])})
        uses_generic = bool(re.search(
            r"Measurement\.falsifies'?\b|TestablePrediction\.falsify\b", text))
        neg_consistent = bool(re.search(r"¬\s*\(?\s*[\w.']*\.?consistentWith",
                                        text))
        has_falsifier = bool(falsifiers) or uses_generic or neg_consistent

        # Anonymous `example` blocks that exercise `consistentWith` ARE
        # checks; they are simply not named theorems. An infrastructure file
        # built that way (Consistency.lean) is a structural C3a hit but not
        # an honesty defect, so it is reported at `low` and never gates.
        checking_examples = [
            m.group(0).strip()[:60]
            for m in re.finditer(r"^[ \t]*example\b[^\n]*", text, re.M)
            if "consistentWith" in text]

        # A NAMED theorem that performs the comparison — `m.consistentWith
        # (…)` or `m.value ∈ Set.…` — has written the test down, even if its
        # name carries no falsify-flavoured keyword and the file predates the
        # `TestablePrediction` typeclass.  Claiming such a file "never writes
        # down the comparison" would be false, so the verdict drops to `low`
        # (never gates) and the text says what is actually missing: the
        # refuting direction, not the test.
        named_comparisons = sorted({
            t["name"] for t in mdl.theorems
            if t["file"] == fp
            and (re.search(r"\.consistentWith\b", t["text"])
                 or re.search(r"\.(?:value|interval)\b[^\n]{0,80}?∈[^\n]{0,40}?"
                              r"Set\.(?:Icc|Ico|Ioc|Ioo|Ici|Ioi|Iic|Iio)\b",
                              t["text"]))})

        if has_bound and not has_inst and not has_falsifier:
            mitigated = bool(checking_examples) or bool(named_comparisons)
            if named_comparisons:
                extra = (f"; {len(named_comparisons)} named theorem(s) DO make "
                         f"the comparison ({', '.join(named_comparisons[:3])}"
                         + (", …" if len(named_comparisons) > 3 else "")
                         + ") — what is missing is the refuting direction, not "
                           "the test")
                outcome = ("STATED ONE-SIDED. Named theorem(s) assert the datum "
                           "lies inside the band, but no declaration exhibits a "
                           "reading that would fall outside it, so the refuting "
                           "number is never written down.")
            elif checking_examples:
                extra = (f"; {len(checking_examples)} anonymous `example` "
                         f"block(s) do exercise `consistentWith`, so the checks "
                         f"exist but are unnamed and uncitable")
                outcome = ("Only inside anonymous `example`s: the comparisons "
                           "are made but carry no name, so nothing downstream "
                           "can cite or re-run them as a refutable claim.")
            else:
                extra = ""
                outcome = ("NONE STATED. The file records data and a bound but "
                           "never writes down the comparison, so no experimental "
                           "number is connected to any refutable claim.")
            findings.append({
                "check": "untested-test-file",
                "severity": "low" if mitigated else "high",
                "name": os.path.basename(fp), "decl": f"(file) {rel}",
                "file": rel, "line": 1,
                "detail": "file declares a Measurement and a Set.Icc-family "
                          "bound but has no TestablePrediction instance and no "
                          "falsify-shaped declaration — a 'test' file with no "
                          "test in it" + extra,
                "falsifying_outcome": outcome,
            })
        elif has_inst and not has_falsifier:
            informational.append({
                "check": "consistency-only-file", "severity": "informational",
                "name": os.path.basename(fp), "decl": f"(file) {rel}",
                "file": rel, "line": 1,
                "detail": f"{sum(1 for i in mdl.instances if i['file'] == fp)} "
                          f"TestablePrediction instance(s), zero falsify-shaped "
                          f"declarations — the file records agreement and never "
                          f"records what disagreement would look like",
                "falsifying_outcome":
                    "Implicit only: each instance's generic "
                    "`TestablePrediction.falsify` fires if the bound is "
                    "violated, but no in-file theorem exhibits a violating "
                    "value, so the refuting number is never written down.",
            })


# ============================================================
# C4 — self-sealing bound
# ============================================================

def expand_idents(mdl, fp, expr, levels=2):
    """Substitute named `def`/`abbrev` bodies into `expr`, up to `levels`."""
    seen = set()
    cur = expr
    for _ in range(levels):
        grew = False
        for ident in set(re.findall(IDENT, cur)):
            if ident in seen or ident.startswith(("Set.", "Real.")):
                continue
            body = mdl.defs.get((fp, ident))
            if body is None:
                cands = [b for (f, n), b in mdl.defs.items() if n == ident]
                body = cands[0] if len(cands) == 1 else None
            if body:
                seen.add(ident)
                cur += " " + body
                grew = True
        if not grew:
            break
    return cur


def check_c4(mdl, root, findings):
    # C4a — bound endpoints projecting the tested measurement's own fields.
    for inst in mdl.instances:
        fp = inst["file"]
        raw = mdl.files[fp][0]
        if is_suppressed(raw, inst["line"]) or not inst["bound_expr"]:
            continue
        m = resolve_measurement(mdl, fp, inst["meas_name"])
        if m is None:
            continue
        pat = re.compile(MEAS_FIELD_RE_TMPL.format(re.escape(m["name"])))
        expanded = expand_idents(mdl, fp, inst["bound_expr"])
        hit = pat.search(expanded)
        if not hit:
            continue
        findings.append({
            "check": "self-sealing-bound", "severity": "critical",
            "name": inst["alpha"], "decl": f"TestablePrediction {inst['alpha']}",
            "file": relpath(fp, root), "line": inst["line"],
            "bound": inst["bound_expr"], "measurement": m["name"],
            "detail": f"theoretical bound projects `{hit.group(0).strip()}` — a "
                      f"field of the very measurement it is tested against "
                      f"(circular empirical anchoring; the session-647 "
                      f"`Set.Ici <m>.value` failure class)",
            "falsifying_outcome":
                "NONE EXISTS in general: the bound moves with the datum, so a "
                "different measured value produces a correspondingly different "
                "bound and consistency survives by construction.",
        })

    # C4a' — `m.consistentWith (bound)` where the bound projects m's fields.
    cw_re = re.compile(r"(" + IDENT + r")\s*\.consistentWith\s*(\(.*?\))", re.S)
    for t in mdl.theorems:
        fp = t["file"]
        raw = mdl.files[fp][0]
        if is_suppressed(raw, t["line"]):
            continue
        for cm in cw_re.finditer(t["text"]):
            mname, bound = cm.group(1), cm.group(2)
            m = resolve_measurement(mdl, fp, mname)
            if m is None:
                continue
            pat = re.compile(MEAS_FIELD_RE_TMPL.format(re.escape(m["name"])))
            if not pat.search(expand_idents(mdl, fp, bound)):
                continue
            findings.append({
                "check": "self-sealing-bound", "severity": "critical",
                "name": t["name"], "decl": t["name"],
                "file": relpath(fp, root), "line": t["line"],
                "bound": re.sub(r"\s+", " ", bound)[:160],
                "measurement": m["name"],
                "detail": f"`{m['name']}.consistentWith` is checked against a "
                          f"bound built from `{m['name']}`'s own fields",
                "falsifying_outcome":
                    "NONE EXISTS: the interval is compared against a window "
                    "derived from that same interval.",
            })

    # C4b — an in-file theorem proving the stored bound IS a function of the
    # tested measurement's own fields.
    # Lookahead on the RHS so a conjunction of two bound-identities does not
    # let the first match swallow the second (`landauer_instance_bound_
    # matches_rule` pins LandauerTest and LandauerBerutTest in one theorem).
    tb_re = re.compile(
        r"TestablePrediction\.theoreticalBound\s*\(\s*alpha\s*:=\s*("
        + IDENT + r")\s*\)\s*=\s*(?=(.{0,220}))", re.S)
    alpha_meas = {}
    for inst in mdl.instances:
        m = resolve_measurement(mdl, inst["file"], inst["meas_name"])
        if m is not None:
            alpha_meas.setdefault((inst["file"], inst["alpha"]), m)
    for t in mdl.theorems:
        fp = t["file"]
        raw = mdl.files[fp][0]
        if is_suppressed(raw, t["line"]):
            continue
        for tm in tb_re.finditer(t["text"]):
            alpha, rhs = tm.group(1), tm.group(2)
            m = alpha_meas.get((fp, alpha))
            if m is None:
                continue
            pat = re.compile(MEAS_FIELD_RE_TMPL.format(re.escape(m["name"])))
            hit = pat.search(rhs)
            if not hit:
                continue
            findings.append({
                "check": "bound-edge-tied-to-own-measurement",
                "severity": "medium",
                "name": t["name"], "decl": t["name"],
                "file": relpath(fp, root), "line": t["line"],
                "alpha": alpha, "measurement": m["name"],
                "detail": f"this theorem proves the `{alpha}` bound equals an "
                          f"expression containing `{hit.group(0).strip()}` — the "
                          f"falsification threshold is a documented function of "
                          f"the tested datum's own error bar",
                "falsifying_outcome":
                    f"The stored literal is frozen, so a reading outside it "
                    f"still fires the falsifier; but the RULE that fixes the "
                    f"threshold rescales with σ({m['name']}) = "
                    f"{fmt_num(m['unc'])}, so a less precise re-measurement "
                    f"would justify a looser threshold.",
            })


# ============================================================
# C5 — falsifier consequent vacuity
# ============================================================

def check_c5(mdl, root, findings):
    stubs = mdl.opaque_props & mdl.placeholder_axioms
    if not stubs:
        return
    for t in mdl.theorems:
        fp = t["file"]
        raw = mdl.files[fp][0]
        if is_suppressed(raw, t["line"]):
            continue
        text = t["text"]
        cut = text.find(":=")
        sig = text[:cut] if cut > 0 else text
        falsifyish = bool(FALSIFY_NAME_RE.search(t["name"])) or "¬" in sig
        if not falsifyish:
            continue
        for nm in re.findall(r"¬\s*\(?\s*@?(" + IDENT + r")", sig):
            base = nm.split(".")[-1]
            if nm not in stubs and base not in stubs:
                continue
            findings.append({
                "check": "falsifier-consequent-vacuity", "severity": "high",
                "name": t["name"], "decl": t["name"],
                "file": relpath(fp, root), "line": t["line"],
                "refuted_prop": nm,
                "detail": f"conclusion refutes `{nm}`, an `opaque … : Prop` "
                          f"discharged by `axiom {nm}.placeholder` — the Prop "
                          f"has no unfolding, so its negation has no content",
                "falsifying_outcome":
                    f"NONE EXISTS. `{nm}` is opaque: no experimental number can "
                    f"be shown to satisfy or violate it, so `¬ {nm}` cannot be "
                    f"connected to any observation.",
            })
            break


# ============================================================
# Driver
# ============================================================

SEV_ORDER = {"critical": 0, "high": 1, "medium": 2, "low": 3,
             "informational": 4}


def run_scan(root, corpus_mode):
    mdl = build_model(root)
    findings, informational = [], []
    stats = {"instances_numeric": 0, "instances_resolved": 0}
    check_c1(mdl, root, findings, informational, stats)
    check_c2(mdl, root, findings, stats)
    check_c3(mdl, root, findings, informational, corpus_mode)
    check_c4(mdl, root, findings)
    check_c5(mdl, root, findings)

    findings.sort(key=lambda f: (SEV_ORDER.get(f["severity"], 9),
                                 f["file"], f["line"]))
    informational.sort(key=lambda f: (f["check"], f["file"], f["line"]))

    by_check = {}
    for f in findings + informational:
        by_check[f["check"]] = by_check.get(f["check"], 0) + 1

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": (os.path.relpath(root, PROJECT_DIR)
                 if root.startswith(PROJECT_DIR) else root),
        "thresholds": {"sigma": SIGMA_THRESHOLD, "relative": REL_THRESHOLD},
        "findings": findings,
        "informational": informational,
        "stats": {
            "files_scanned": len(mdl.files),
            "measurements_found": len(mdl.measurements),
            "instances_found": len(mdl.instances),
            "instances_resolved": stats["instances_resolved"],
            "instances_numeric": stats["instances_numeric"],
            "theorems_scanned": len(mdl.theorems),
            "stub_props": len(mdl.opaque_props & mdl.placeholder_axioms),
            "findings_count": len(findings),
            "informational_count": len(informational),
            "critical": sum(1 for f in findings if f["severity"] == "critical"),
            "high": sum(1 for f in findings if f["severity"] == "high"),
            "medium": sum(1 for f in findings if f["severity"] == "medium"),
            "low": sum(1 for f in findings if f["severity"] == "low"),
            "by_check": by_check,
            "unparsed_bounds": mdl.unparsed_bounds,
            "unparsed_measurements": mdl.unparsed_measurements,
        },
    }
    return report, mdl


# --- self-test ------------------------------------------------------------

SELF_TEST_POSITIVE = {
    "UnfalUnivBoundTest": "universal-bound",
    "UnfalUnreachableTest": "numeric-unreachable-bound",
    "UnfalExactDatumTest": "exact-datum-unreachable-bound",
    "UnfalNoDataTest": "measurement-unresolved",
    "UnfalUncitedTest": "uncited-measurement",
    "UnfalSelfSealingTest": "self-sealing-bound",
    "unfal_self_sealing_consistency": "self-sealing-bound",
    "unfal_bound_rule_ties_to_sigma": "bound-edge-tied-to-own-measurement",
    "unfal_stub_refuted": "falsifier-consequent-vacuity",
    # s860: the Iic/Iio arm of `parse_bound` had no fixture coverage while
    # `Set.Iic` ran 8 times in the live corpus. Asserted, not merely
    # exercised -- an entry nothing asserts on is a line of coverage, not
    # a test.
    "UnfalUnreachableUpperTest": "numeric-unreachable-bound",
    "untested_test_file_fixture.lean": "untested-test-file",
}

# The C3a positive control lives inside a Lean comment in the fixture (a
# file WITH instances is structurally ineligible for the file-level C3a
# verdict). `--self-test` extracts it into its own scratch file.
C3A_BLOCK_RE = re.compile(
    r"BEGIN-C3A-SUBFIXTURE\s*\n(.*?)\nEND-C3A-SUBFIXTURE", re.S)
C3A_FILENAME = "untested_test_file_fixture.lean"

SELF_TEST_NEGATIVE = [
    "UnfalCleanTightBandTest",     # a real, refutable prediction
    "UnfalCleanHalfLineTest",      # half-line bound with reachable edge
    "UnfalCleanUpperHalfLineTest",  # s860: the UPPER half-line, reachable edge
    "UnfalCleanSuppressedTest",    # suppressed with unfalsifiable-by-design
    "unfal_clean_real_falsifier",  # honest falsifier over a real Prop
    "unfal_clean_relative_agreement",   # relative-tolerance, not self-sealing
]


def run_self_test(fixture_path, verbose=True):
    """Scan the planted fixture ALONE and assert positives + negatives."""
    if not os.path.isfile(fixture_path):
        print(f"SELF-TEST FAIL: fixture not found: {fixture_path}",
              file=sys.stderr)
        return False, {}
    import tempfile
    import shutil
    tmp = tempfile.mkdtemp(prefix="unfalsifiable-selftest-")
    try:
        shutil.copy(fixture_path,
                    os.path.join(tmp, os.path.basename(fixture_path)))
        raw = read_file(fixture_path) or ""
        blk = C3A_BLOCK_RE.search(raw)
        if blk is None:
            print("SELF-TEST FAIL: BEGIN-C3A-SUBFIXTURE block missing from "
                  f"{fixture_path}", file=sys.stderr)
            return False, {"missing_positive": ["C3A subfixture block"],
                           "wrong_check": [], "false_positive": [],
                           "flagged": {}}
        with open(os.path.join(tmp, C3A_FILENAME), "w", encoding="utf-8") as fh:
            fh.write(blk.group(1))
        report, _ = run_scan(tmp, corpus_mode=True)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

    got = {}
    for f in report["findings"] + report["informational"]:
        got.setdefault(f["name"], set()).add(f["check"])

    missing, wrong_check, false_pos = [], [], []
    for name, check in SELF_TEST_POSITIVE.items():
        if name not in got:
            missing.append(f"{name} (expected {check})")
        elif check not in got[name]:
            wrong_check.append(f"{name}: expected {check}, got "
                               f"{sorted(got[name])}")
    for name in SELF_TEST_NEGATIVE:
        if name in got:
            false_pos.append(f"{name}: wrongly flagged {sorted(got[name])}")

    ok = not (missing or wrong_check or false_pos)
    detail = {"missing_positive": missing, "wrong_check": wrong_check,
              "false_positive": false_pos,
              "flagged": {k: sorted(v) for k, v in sorted(got.items())}}
    if verbose:
        print("=" * 70)
        print("SELF-TEST — scripts/detect-unfalsifiable-prediction.py")
        print(f"  fixture: {fixture_path}")
        print(f"  planted positives expected: {len(SELF_TEST_POSITIVE)}   "
              f"negative controls: {len(SELF_TEST_NEGATIVE)}")
        print("=" * 70)
        for name, checks in sorted(got.items()):
            print(f"  flagged  {name:38s} {', '.join(sorted(checks))}")
        for label, items in (("MISSING POSITIVE", missing),
                             ("WRONG CHECK", wrong_check),
                             ("FALSE POSITIVE (negative control)", false_pos)):
            for it in items:
                print(f"  {label}: {it}")
        print()
        print("  SELF-TEST PASS" if ok else "  SELF-TEST FAIL")
        print("=" * 70)
    return ok, detail


# --- text output ----------------------------------------------------------

def print_report(report):
    st = report["stats"]
    print("=" * 74)
    print(f"UNFALSIFIABLE-PREDICTION SCANNER (Popper gate) — "
          f"{st['findings_count']} findings "
          f"[{st['critical']} critical / {st['high']} high / "
          f"{st['medium']} medium / {st['low']} low], "
          f"{st['informational_count']} informational")
    print(f"  scanned: {st['files_scanned']} files / "
          f"{st['instances_found']} TestablePrediction instances "
          f"({st['instances_numeric']} numerically analysable) / "
          f"{st['measurements_found']} Measurement literals / "
          f"{st['theorems_scanned']} theorems")
    print(f"  thresholds: unreachable edge ≥ "
          f"{report['thresholds']['sigma']:g}σ AND ≥ "
          f"{report['thresholds']['relative']:g}× |value|")
    print("=" * 74)

    if report["findings"]:
        print("\nFINDINGS")
        for f in report["findings"]:
            print(f"\n  [{f['severity'].upper()}] {f['check']}")
            print(f"    {f['file']}:{f['line']}  {f['decl']}")
            if f.get("bound"):
                print(f"    bound: {f['bound']}")
            print(f"    {f['detail']}")
            print(f"    WOULD FALSIFY: {f['falsifying_outcome']}")
    else:
        print("\n  No findings.")

    if report["informational"]:
        print(f"\nINFORMATIONAL ({len(report['informational'])}) — never gates")
        for f in report["informational"]:
            print(f"  {f['check']:26s} {f['file']}:{f['line']}  {f['decl']}")

    up = report["stats"]["unparsed_bounds"]
    um = report["stats"]["unparsed_measurements"]
    if up or um:
        print(f"\nNOT ANALYSED (never flagged): {len(up)} bound expression(s), "
              f"{len(um)} measurement literal(s) whose numerals did not parse")
    print()
    print("=" * 74)


def main():
    ap = argparse.ArgumentParser(
        description="Detect unfalsifiable TestablePredictions (Popper gate)")
    ap.add_argument("--json", action="store_true",
                    help="Print the report JSON to stdout")
    ap.add_argument("--summary", action="store_true", help="Counts only")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 on critical/high findings; exit 2 fail-closed "
                         "when nothing was scanned")
    ap.add_argument("--self-test", action="store_true",
                    help="Run the planted fixture and assert positives are "
                         "caught and negative controls are not")
    ap.add_argument("--fixture", type=str, default=FIXTURE_PATH,
                    help="Fixture path for --self-test")
    ap.add_argument("--root", type=str, default=None,
                    help="Override the Lean source root (corpus mode: skips "
                         "writing the production report file)")
    args = ap.parse_args()

    if args.self_test:
        ok, detail = run_self_test(args.fixture, verbose=not args.json)
        if args.json:
            print(json.dumps({"self_test_passed": ok, **detail}, indent=2))
        return 0 if ok else 1

    scan_root = args.root if args.root else LEAN_DIR
    corpus_mode = args.root is not None
    if not os.path.isdir(scan_root):
        print(f"ERROR: scan root not found: {scan_root}", file=sys.stderr)
        return 2

    report, _mdl = run_scan(scan_root, corpus_mode)

    if not corpus_mode:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)

    gate_exit = 0
    if args.gate:
        st = report["stats"]
        if st["files_scanned"] == 0 or (st["instances_found"] == 0
                                        and st["measurements_found"] == 0):
            print("GATE FAIL (closed): no Measurement / TestablePrediction "
                  "declarations scanned — missing or unreadable source tree",
                  file=sys.stderr)
            gate_exit = 2
        elif st["critical"] or st["high"]:
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2, default=str))
        return gate_exit
    if args.summary:
        st = report["stats"]
        print(f"Unfalsifiable-prediction: {st['findings_count']} findings "
              f"[{st['critical']} critical / {st['high']} high / "
              f"{st['medium']} medium / {st['low']} low] + "
              f"{st['informational_count']} informational over "
              f"{st['instances_found']} TestablePrediction instances")
        return gate_exit

    print_report(report)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
