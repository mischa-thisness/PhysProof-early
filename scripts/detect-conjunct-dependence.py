#!/usr/bin/env python3
"""
detect-conjunct-dependence.py — CONJUNCT INDEPENDENCE: does an advertised
arity carry its advertised content?

PhysProof advertises its headline results BY ARITY. "The four-condition
AWARENESS predicate (A1 alphabetization + A2 thermodynamic grounding + A3
honest self-accounting + A4 empirical coupling)". "Three Triangle families
with three vertices each." "Five verdicts." An arity is a quantitative
claim about content: a "four-condition" predicate that is really two
conditions plus two corollaries has overstated itself by a factor of two,
and nothing in the honesty machinery checks it.

This detector audits advertised arity from two directions.

THE POSITIVE HALF (lead with this)
----------------------------------
An n-fold predicate has EARNED its arity when, for each conjunct i, the
corpus exhibits a model satisfying the other n-1 conjuncts and failing
conjunct i — the `Independence.lean` / `sun_fails_core_A3` shape. The
detector searches the whole corpus for those witnesses and reports, per
conjunct, the strongest one it found:

  all_but_one         a single sorry-free declaration whose conclusion
                      negates conjunct i AND positively asserts every
                      other conjunct (the `A3_independent` shape)
  all_but_one_cross   conjunct i negated in one declaration, every other
                      conjunct positively established elsewhere for the
                      SAME concrete instance term (the Sun shape)
  negation_only       some sorry-free declaration negates conjunct i, but
                      the siblings are not established alongside it
  none                no negation witness found anywhere in the corpus

A four-condition predicate with four `all_but_one` witnesses has earned
its arity. One with zero has not — which is a statement about the
EVIDENCE, not about the mathematics (see the false-positive profile).

THE FLAGGING HALF
-----------------
For each ordered pair of conjuncts the detector gathers DEPENDENCE
EVIDENCE — reasons to suspect two advertised conjuncts are not carrying
independent content:

  identical-conjunct      the two conjuncts are byte-identical modulo
                          whitespace (`P ∧ Q ∧ P`)                [moderate]
  alpha-variant           identical after canonicalising every
                          single-character identifier              [weak]
  head-occurs-in-sibling  conjunct i's head predicate occurs as a token
                          inside conjunct j's statement            [weak]
  definitional-overlap    conjunct i's head resolves to a `def` in the
                          same file whose body mentions conjunct j's
                          head predicate                           [weak]
  shared-proof-component  in the proof's anonymous constructor, the
                          components discharging conjuncts i and j are
                          byte-identical                           [moderate]
  same-lemma-discharge    those two components have the same head lemma
                          (with possibly different arguments)          [weak]
  same-hypothesis-discharge  the shared head is a HYPOTHESIS BINDER of
                          the theorem — one assumption discharging two
                          advertised conjuncts                    [moderate]
  shared-witness          both conjuncts are existentials and their
                          proof components supply the same leading
                          witness term                             [moderate]

Plus one EXACT (non-heuristic) check on advertised arity that needs no
logic at all:

  duplicate-instance-component
      a structure instance with >= 3 assigned fields where two fields are
      given the identical value expression. This is the Triangle-family
      arity check: a "three-vertex" Triangle whose canonical instance
      points two sides at the same `Measurement` has two vertices, not
      three. The IDENTITY is syntactic and exact; the READING of it as an
      arity overstatement is not — the check is not slot-aware and will
      pair a vertex field against a non-peer field (see the false-positive
      profile).

WHAT THIS DETECTOR MUST NEVER BE READ AS SAYING
-----------------------------------------------
It never claims two conjuncts ARE logically dependent. `evidence_strength`
tops out at "moderate" and there is deliberately no stronger value in the
enum. Findings are phrased "independence NOT established" and "suspicious
overlap". The detector does NOT gate: `--gate` fails closed on an empty
scan (exit 2) and returns 0 otherwise, no matter how many findings exist.

False-positive profile (documented honestly)
--------------------------------------------
- ABSENCE OF AN INDEPENDENCE WITNESS IS NOT EVIDENCE OF DEPENDENCE. Most
  predicates in this corpus have zero witnesses simply because nobody has
  written countermodels for them; that is a gap in the *evidence*, and
  saying otherwise would be exactly the overstatement this script exists
  to catch. `independence_witnesses_found: 0/4` means "unaudited", not
  "redundant".
- SYNTACTIC OVERLAP IS WEAK EVIDENCE ABOUT LOGICAL DEPENDENCE. Conjuncts
  legitimately share vocabulary. `0 < Δ ∧ hasMassGap Δ` mentions `Δ`
  twice and is perfectly independent; `Continuous f ∧ Differentiable f`
  shares `f` and one direction genuinely implies the other, but the
  overlap is not what proves it. `head-occurs-in-sibling` fires on both.
- THE DOMINANT LIVE FALSE POSITIVE IS `alpha-variant` ON BOILERPLATE SIDE
  CONDITIONS. `∃ Δ C, 0 < Δ ∧ 0 < C ∧ P` advertises three conditions of
  which two are the same positivity requirement on two different
  variables; `LocalHiddenVariableModel`'s Alice/Bob symmetry does the
  same. Every one of the 6 live `alpha-variant` hits at calibration
  (2026-07-26) was of this kind. It is a fair observation about
  advertised arity and a poor one about dependence — the human report
  prints both conjunct texts so the reader can dismiss it in one glance.
- SHARED PROOF COMPONENTS ARE ROUTINELY HONEST. `⟨h.1, h.1⟩` closing
  `P ∧ P'` where `P'` is a definitional unfolding of `P` is fine; so is
  `⟨norm_num, norm_num⟩` closing two numeric bounds, `⟨rfl, rfl⟩`, and
  `⟨le_refl _, le_refl _⟩`. Generic closers (`rfl`, `trivial`,
  `norm_num`, `decide`, `simp`, `by norm_num`, `le_refl`, `by decide`,
  `inferInstance`, `fun`, `Or.inl`) are on a suppression list for exactly
  this reason, but the list is not exhaustive and any project-specific
  workhorse lemma used twice will false-positive. `refine ⟨?_, ?_, ?_⟩`
  skeletons are skipped entirely — a placeholder says nothing about which
  lemma discharged which conjunct (this alone was 349 of the first live
  run's 349 `shared-proof-component` hits).
- `same-hypothesis-discharge` FIRES AT `moderate` ON A ∀-HYPOTHESIS
  INSTANTIATED AT DISTINCT POINTS. `theorem t (hpos : ∀ n, 0 < f n) :
  0 < f 1 ∧ 0 < f 2 ∧ 0 < f 3 := ⟨hpos 1, hpos 2, hpos 3⟩` is textbook
  honest mathematics and is reported as one hypothesis discharging three
  advertised conjuncts (adversarial audit, 2026-07-26 — manufactured, not
  observed live; the live corpus has zero hits of this kind). The check
  cannot see that the ARGUMENTS differ, only that the head binder is
  shared. Read every `same-hypothesis-discharge` hit by opening the proof.
- `duplicate-instance-component` COMPARES ALL FIELD PAIRS, NOT PEER SLOTS.
  `V₁ := Nat` alongside `Role := Nat` in a vertex/role structure is
  reported as "advertised as 7 components but only 5 distinct values",
  which is arithmetically true and says nothing — reusing one type for a
  vertex and for the role type is normal (adversarial audit, 2026-07-26 —
  manufactured; the 3 live hits are all genuine V₁/V₂/V₃ peer collapses).
  Check that the duplicated field NAMES are peers before reading a hit as
  an arity claim.
- STRUCTURE-FIELD PROP DETECTION IS A TOKEN HEURISTIC. A field is called
  a Prop when its type mentions ∀/∃/=/≤/</∧/∨/¬/↔/∈/⊆/≠ or is literally
  `Prop`. So `IsSelfAdjoint T`, `Continuous f`, `Pairwise r` — Props whose
  types carry no such token — are MISSED (false negatives), while a field
  whose type is a Type-valued dependent function containing `→` and `∀`
  can be wrongly counted (false positive). Structure arities in this
  report are approximations.
- CONJUNCT SPLITTING IS SYNTACTIC. The scanner flattens through
  parentheses, so `(A ∧ B) ∧ C` is reported as arity 3, which is the right
  answer for "advertised content" but erases a grouping the author may
  have meant to be read as 2. Both numbers are emitted
  (`advertised_arity` flat, `top_level_arity` grouped).
- BINDER-BODY CONJUNCTS INHERIT THEIR BINDERS. `∃ S, A S ∧ B S` is split
  after the binder prefix, so conjunct texts mention variables bound
  outside them. Alpha-variance is therefore approximated, not decided.
- KNOWN FALSE NEGATIVES, chosen for precision:
  * `head-occurs-in-sibling` only fires on heads that resolve, in THIS
    corpus, to a Prop-valued `def`/`abbrev`/`inductive`. Mathlib
    predicates (`Continuous`, `MeasurableSet`) and structure carrier
    fields (`proj`, `toFun`) are skipped. Without the restriction the
    check produced 125 hits, essentially all of them "all five PVM
    axioms mention `proj`", which says nothing.
  * `duplicate-instance-component` ignores values that start with `by`,
    `fun`, or `λ`, plus `inferInstance` / `default` / `()` / bare string
    literals. That drops proof-irrelevant tactic duplicates — and also
    drops genuine collapses like `ρ₁ := ρ₂ := ρ₃ := fun _ => Real.log 2`
    in `TrianglePattern.lean`, which is only caught there because the
    sibling `V₁/V₂/V₃ := Unit` fields are named values.
  * Subsumption is NOT detected. `bottleneck_migrates` conjunct 2
    (`d ≤ g → cap = d`) is the `g' := g` instance of conjunct 3
    (`∀ g', d ≤ g' → cap = d`); the scanner only notices the neighbouring
    alpha-variance of conjuncts 1 and 2 and lands on the right
    declaration by luck. Nothing here decides implication.
- The independence-witness search matches conjunct heads by DOTTED-NAME
  SUFFIX (`HonestlyClassifies` matches `Awareness.HonestlyClassifies`).
  Two unrelated predicates sharing a final component would be conflated.
  Cross-declaration instance matching requires an instance token of
  length >= 4, so witnesses parameterised only by a short bound variable
  (`S`, `T`) are not matched across declarations — a false-negative class
  chosen deliberately, because the alternative fabricates witnesses.
- Negations of a whole parenthesised conjunction (`¬ (A ∧ B ∧ C)`) are
  deliberately NOT counted as a witness for any single conjunct. This
  keeps `sun_not_isAware` from being miscredited as an A1/A2/A3/A4
  witness — it negates the conjunction, not a conjunct.
- The scanner counts tokens; the author carries the discipline beyond
  what it detects (CLAUDE.md Core Principle 5).

Suppression: a `conjunct-dependence-by-design` comment within 5 lines
above (or on) the declaration suppresses every finding for that
declaration — including the "no independence witness" note. Use it where
an arity is deliberately presentational (a taxonomy enumerated for
exposition, a tautology-of-construction classifier) and say so in the
same comment.

Output: `.conjunct-independence-report.json`
    {generated, root, predicates, theorem_conjunctions,
     instance_duplicates, stats}

Usage:
    python3 scripts/detect-conjunct-dependence.py             # report
    python3 scripts/detect-conjunct-dependence.py --summary   # counts
    python3 scripts/detect-conjunct-dependence.py --json      # JSON stdout
    python3 scripts/detect-conjunct-dependence.py --self-test # fixture
    python3 scripts/detect-conjunct-dependence.py --gate      # fail-closed
        ONLY (exit 2 when nothing was scanned). Findings never exit 1 —
        see "WHAT THIS DETECTOR MUST NEVER BE READ AS SAYING".
    python3 scripts/detect-conjunct-dependence.py \
        --root tests/honesty-fraud-corpus                     # corpus mode
        (skips writing the production report file)

Exit codes: 0 normal, 2 fail-closed empty scan with --gate.
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import DECL_PREFIX, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".conjunct-independence-report.json")
FIXTURE_PATH = os.path.join(PROJECT_DIR, "tests", "honesty-fraud-corpus",
                            "conjunct_independence_fixture.lean")

SUPPRESS_MARKER = "conjunct-dependence-by-design"

MIN_ARITY = 3
# Pairwise analysis is O(n^2); a 40-field structure is 1560 pairs, which is
# still trivial, but beyond that the "advertised arity" framing stops being
# meaningful (nobody advertises a 60-condition predicate as 60 conditions).
MAX_ARITY_FOR_PAIRS = 40

IDENT = r"[A-Za-z_ℝℕℤℚℂ𝕜Ͱ-Ͽἀ-῿][\w.Ͱ-Ͽἀ-῿'₀-₉]*"
IDENT_RE = re.compile(IDENT)
IDENT_HEAD_RE = re.compile(r"^(" + IDENT + ")")

OPEN_BR = "([{⟨⦃"
CLOSE_BR = ")]}⟩⦄"

# Tokens that make a structure field's type look like a Prop. Heuristic —
# see the false-positive profile.
PROP_TOKEN_RE = re.compile(
    r"∀|∃|=|≤|<|≥|>|≠|∧|∨|¬|↔|∈|⊆|⊂|≃|≅|\bProp\b|\bTrue\b|\bFalse\b"
)

# Generic proof closers: seeing the same one discharge two conjuncts is not
# evidence of anything (see the false-positive profile).
GENERIC_CLOSERS = {
    "rfl", "trivial", "norm_num", "decide", "simp", "simpa", "le_refl",
    "id", "inferInstance", "by", "this", "rfl'", "Eq.refl", "le_rfl",
    "one_pos", "zero_lt_one", "zero_le_one", "abs_nonneg", "positivity",
    "?_", "_", "omega", "linarith", "nlinarith", "measurability",
    # Term-level keywords: a `fun`-headed component says nothing about
    # which lemma did the work (live catch: `bottleneck_migrates` reported
    # "the same lemma `fun`").
    "fun", "λ", "match", "if", "let", "show", "have", "calc", "intro",
    "Or", "And", "Iff", "And.intro", "Or.inl", "Or.inr", "absurd",
}

# Instance-field values that are resolution requests or placeholders, not
# named components (live catch: `inferInstance` supplied for three
# typeclass fields of `causalSetFin2` is not "one vertex used three times").
NON_COMPONENT_VALUES = {
    "inferInstance", "default", "rfl", "trivial", "sorry", "by infer_instance",
    "inferInstanceAs", "()", "⟨⟩", "Unit.unit",
}

BINDER_START_RE = re.compile(r"^\s*(∀|∃!|∃)")

DECL_KINDS = ("theorem", "lemma", "def", "abbrev", "axiom", "instance",
              "structure", "class", "inductive", "opaque")
ALL_DECL_RE = decl_re(*DECL_KINDS, multiline=True)

# Lines that end a declaration body when they start at column 0.
BODY_STOP_RE = re.compile(
    r"^(?:" + DECL_PREFIX + r"(?:" + "|".join(DECL_KINDS) + r")\b"
    r"|end\b|namespace\b|section\b|open\b|example\b|#\w+"
    r"|assert_no_sorry\b|assert_not_vacuous\b|assert_pure_kernel\b"
    r"|attribute\b|/-!)"
)


# ============================================================
# Lean text utilities
# ============================================================

_COMMENT_TOK_RE = re.compile(r"/-|-/")
_NON_NL_RE = re.compile(r"[^\n]")


def strip_comments(s):
    """Blank out block (`/- -/`, nesting) and line (`--`) comments while
    preserving every character position and line break, so line numbers
    computed on the cleaned text match the original file."""
    out = []
    depth = 0
    i = 0
    n = len(s)
    while i < n:
        m = _COMMENT_TOK_RE.search(s, i)
        if not m:
            seg = s[i:]
            out.append(seg if depth == 0 else _NON_NL_RE.sub(" ", seg))
            break
        seg = s[i:m.start()]
        out.append(seg if depth == 0 else _NON_NL_RE.sub(" ", seg))
        if m.group(0) == "/-":
            depth += 1
        else:
            depth = max(0, depth - 1)
        out.append("  ")
        i = m.end()
    cleaned = "".join(out)
    return re.sub(r"--.*$", "", cleaned, flags=re.MULTILINE)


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


def find_sig_split(text):
    """(colon_idx, assign_idx, where_idx) at bracket depth 0.

    `colon_idx` is the first depth-0 `:` that is not part of `:=`;
    `assign_idx` the first depth-0 `:=`; `where_idx` the first depth-0
    `where` keyword. Any may be None."""
    colon = None
    assign = None
    where = None
    depth = 0
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c in OPEN_BR:
            depth += 1
        elif c in CLOSE_BR:
            depth = max(0, depth - 1)
        elif depth == 0:
            if c == ":":
                if text[i:i + 2] == ":=":
                    if assign is None:
                        assign = i
                    i += 2
                    continue
                if colon is None:
                    colon = i
            elif c == "w" and text[i:i + 5] == "where" and where is None:
                before_ok = i == 0 or not (text[i - 1].isalnum()
                                           or text[i - 1] in "_'.")
                after = text[i + 5:i + 6]
                after_ok = after == "" or not (after.isalnum()
                                               or after in "_'.")
                if before_ok and after_ok:
                    where = i
        i += 1
    return colon, assign, where


def fully_parenthesised(t):
    """True when `t` is `( ... )` with the opening paren matched by the
    final character (so stripping them is safe)."""
    t = t.strip()
    if len(t) < 2 or t[0] != "(" or t[-1] != ")":
        return False
    depth = 0
    for i, c in enumerate(t):
        if c in OPEN_BR:
            depth += 1
        elif c in CLOSE_BR:
            depth -= 1
            if depth == 0:
                return i == len(t) - 1
    return False


def split_top_level(text, sep, stop_at_binder=False):
    """Split `text` on `sep` (a single char) at bracket depth 0.

    With `stop_at_binder`, splitting STOPS at the first depth-0 `∀`/`∃`.
    In Lean a binder's body runs to the end of the term unless
    parenthesised, so every `∧` after a depth-0 `∃` lives INSIDE the
    binder body and splitting there would invent conjuncts that are not
    there (`∃ S, A S ∧ B S` is one proposition, not two). The live catch
    was `awareness_conditions_independent`, reported at arity 8 instead
    of its actual 4."""
    parts = []
    start = 0
    depth = 0
    for i, c in enumerate(text):
        if c in OPEN_BR:
            depth += 1
        elif c in CLOSE_BR:
            depth = max(0, depth - 1)
        elif depth == 0:
            if stop_at_binder and c in "∀∃":
                break
            if c == sep:
                parts.append(text[start:i])
                start = i + 1
    parts.append(text[start:])
    return [p.strip() for p in parts]


def strip_binder_prefix(text):
    """Drop leading ∀/∃/∃! binder groups (up to their depth-0 comma).

    Returns (remainder, n_binders_stripped). `∃ S : T, A ∧ B` becomes
    `A ∧ B` so the conjunction inside the binder body is visible."""
    t = text.strip()
    stripped = 0
    while BINDER_START_RE.match(t) and stripped < 8:
        depth = 0
        comma = None
        for i, c in enumerate(t):
            if c in OPEN_BR:
                depth += 1
            elif c in CLOSE_BR:
                depth = max(0, depth - 1)
            elif c == "," and depth == 0:
                comma = i
                break
        if comma is None:
            break
        t = t[comma + 1:].strip()
        stripped += 1
    return t, stripped


def flatten_conjuncts(text, _depth=0):
    """Flat list of conjuncts, descending through redundant parentheses.

    `(A ∧ B) ∧ C` -> [A, B, C]. Leading binders on the WHOLE text are
    stripped by the caller; binders inside a conjunct are left alone."""
    parts = split_top_level(text, "∧", stop_at_binder=True)
    out = []
    for p in parts:
        p = p.strip()
        if not p:
            continue
        if _depth < 6 and fully_parenthesised(p):
            inner = p.strip()[1:-1].strip()
            # A parenthesised group that OPENS with a binder is one
            # proposition; descending into it would split its body.
            if not BINDER_START_RE.match(inner):
                sub = flatten_conjuncts(inner, _depth + 1)
                if len(sub) > 1:
                    out.extend(sub)
                    continue
        out.append(p)
    return out


def normalise_ws(t):
    return re.sub(r"\s+", " ", t).strip()


def canonical_short_idents(t):
    """Whitespace-normalised text with every single-character identifier
    replaced by `·` — a cheap approximation of alpha-equivalence."""
    t = normalise_ws(t)
    return re.sub(r"(?<![\w.'₀-₉])[A-Za-zα-ωΑ-Ω](?![\w.'₀-₉])", "·", t)


def conjunct_head(text):
    """(negated, head, first_arg) for one conjunct.

    `head` is the leading identifier of the application (None for purely
    relational conjuncts like `0 < x`). `first_arg` is the token right
    after the head — the instance a predicate is applied to."""
    t = text.strip()
    negated = False
    while t.startswith("¬"):
        negated = True
        t = t[1:].strip()
    guard = 0
    while fully_parenthesised(t) and guard < 6:
        t = t.strip()[1:-1].strip()
        guard += 1
    t2, _ = strip_binder_prefix(t)
    if t2:
        t = t2
    m = IDENT_HEAD_RE.match(t)
    if not m:
        return negated, None, None
    head = m.group(1)
    rest = t[m.end():].strip()
    arg = None
    am = IDENT_HEAD_RE.match(rest)
    if am:
        arg = am.group(1)
    return negated, head, arg


def negates_a_conjunction(text):
    """`¬ ( ... ∧ ... )` — a negation of a whole conjunction, which is NOT
    a witness for any individual conjunct."""
    t = text.strip()
    if not t.startswith("¬"):
        return False
    rest = t[1:].strip()
    if not fully_parenthesised(rest):
        return False
    inner = rest[1:-1]
    return len(split_top_level(inner, "∧")) > 1


# ============================================================
# Declaration extraction
# ============================================================

class Decl:
    __slots__ = ("name", "kind", "file", "line", "sig", "type_text",
                 "body", "where_body", "binders", "has_sorry", "suppressed")

    def __init__(self, **kw):
        for k in self.__slots__:
            setattr(self, k, kw.get(k))


BINDER_GROUP_RE = re.compile(r"[(\{\[⦃]\s*([^:()\{\}\[\]⦃⦄]*?)\s*:")


def extract_binder_names(sig_head):
    """Explicit/implicit binder names from the part of the signature that
    precedes the conclusion colon."""
    names = set()
    for m in BINDER_GROUP_RE.finditer(sig_head):
        for tok in m.group(1).split():
            if IDENT_HEAD_RE.match(tok):
                names.add(tok)
    return names


def extract_decls(clean, raw_lines, relpath):
    """All declarations in one cleaned file, with signature/body split."""
    decls = []
    matches = list(ALL_DECL_RE.finditer(clean))
    for idx, m in enumerate(matches):
        start = m.start()
        end = matches[idx + 1].start() if idx + 1 < len(matches) else len(clean)
        chunk = clean[start:end]
        # Trim at a column-0 stopper (end/namespace/#check/assert_*).
        for lm in re.finditer(r"^", chunk[1:], flags=re.MULTILINE):
            pos = lm.start() + 1
            line_txt = chunk[pos:chunk.find("\n", pos) if chunk.find("\n", pos) >= 0
                             else len(chunk)]
            if line_txt and not line_txt[0].isspace() and BODY_STOP_RE.match(line_txt):
                chunk = chunk[:pos]
                break
        line_no = clean.count("\n", 0, start) + 1
        colon, assign, where = find_sig_split(chunk)
        sig_head = chunk[:colon] if colon is not None else chunk
        if colon is not None:
            stop = min(x for x in (assign, where, len(chunk))
                       if x is not None)
            type_text = chunk[colon + 1:stop].strip()
        else:
            type_text = ""
        body = chunk[assign + 2:].strip() if assign is not None else ""
        where_body = ""
        if where is not None and (assign is None or where < assign):
            # rstrip only — leading-whitespace stripping would eat the
            # indentation of the FIRST field and lose it (self-test catch).
            where_body = chunk[where + 5:].rstrip()
            body = ""
        decls.append(Decl(
            name=m.group("name"),
            kind=m.group("kind"),
            file=relpath,
            line=line_no,
            sig=chunk[:200],
            type_text=type_text,
            body=body,
            where_body=where_body,
            binders=extract_binder_names(sig_head),
            has_sorry=bool(re.search(r"\bsorry\b", body or where_body or "")),
            suppressed=is_suppressed(raw_lines, line_no),
        ))
    return decls


def is_suppressed(raw_lines, decl_line):
    lo = max(0, decl_line - 6)
    hi = min(decl_line, len(raw_lines))
    return any(SUPPRESS_MARKER in raw_lines[j] for j in range(lo, hi))


# ============================================================
# Structure fields
# ============================================================

FIELD_RE = re.compile(r"^(\s+)([A-Za-z_][\w'₀-₉]*)\s*:(?!=)(.*)$")


def structure_fields(where_body):
    """[(field_name, type_text)] for a `structure ... where` body.

    Continuation lines (more-indented than the field keyword) are folded
    into the preceding field's type."""
    fields = []
    base_indent = None
    for line in where_body.split("\n"):
        if not line.strip():
            continue
        m = FIELD_RE.match(line)
        indent = len(line) - len(line.lstrip())
        if m and (base_indent is None or indent == base_indent):
            base_indent = indent if base_indent is None else base_indent
            fields.append([m.group(2), m.group(3).strip()])
        elif fields and (base_indent is None or indent > base_indent):
            fields[-1][1] += " " + line.strip()
        elif m:
            fields.append([m.group(2), m.group(3).strip()])
    out = []
    for name, ty in fields:
        # Drop a default value so `:=`-supplied proofs do not pollute the type.
        cut = ty.find(":=")
        if cut >= 0:
            ty = ty[:cut]
        out.append((name, ty.strip()))
    return out


def looks_prop(type_text):
    """Heuristic: does this field type look like a PROPOSITION (a law the
    structure imposes) rather than data?

    A field typed literally `Prop` / `Sort _` / `Type _` is Prop-valued
    DATA, not a law — `SheafOfSorriesAgenda` has three `: Prop` fields and
    the first live run reported all three as "byte-identical conjuncts",
    which is true of their types and says nothing about their content."""
    t = normalise_ws(type_text)
    if t in ("Prop", "Sort", "Type") or re.fullmatch(r"(Sort|Type)\s*[\w*]*", t):
        return False
    return bool(PROP_TOKEN_RE.search(type_text))


# ============================================================
# Proof-component parsing
# ============================================================

def anonymous_components(proof):
    """Top-level components of the proof's outermost `⟨...⟩`, flattened
    through right-nesting (`⟨a, ⟨b, c⟩⟩` -> [a, b, c]).

    Returns [] when the proof is not an anonymous constructor."""
    p = proof.strip()
    m = re.match(r"(?:by\s+(?:exact|refine)\s+)?(⟨.*)", p, flags=re.DOTALL)
    if not m:
        return []
    t = m.group(1).strip()
    if not t.startswith("⟨"):
        return []
    # Find the matching ⟩ of the leading ⟨.
    depth = 0
    close = None
    for i, c in enumerate(t):
        if c in OPEN_BR:
            depth += 1
        elif c in CLOSE_BR:
            depth -= 1
            if depth == 0:
                close = i
                break
    if close is None:
        return []
    inner = t[1:close]
    parts = split_top_level(inner, ",")
    # Flatten right-nesting so component index lines up with conjunct index.
    out = []
    for i, p2 in enumerate(parts):
        p2 = p2.strip()
        if i == len(parts) - 1 and p2.startswith("⟨") and p2.endswith("⟩"):
            sub = anonymous_components(p2)
            if sub:
                out.extend(sub)
                continue
        out.append(p2)
    return out


PLACEHOLDER_RE = re.compile(r"^\??_[\w']*$|^\?[\w']*$|^$")


def component_head(comp):
    c = comp.strip()
    c = re.sub(r"^(?:by\s+)?(?:exact|apply|refine)\s+", "", c).strip()
    while c.startswith("(") and fully_parenthesised(c):
        c = c[1:-1].strip()
    m = IDENT_HEAD_RE.match(c)
    return m.group(1) if m else None


def is_placeholder_component(comp):
    """`?_`, `_`, `?h` — a `refine ⟨?_, ?_, ?_⟩` skeleton carries no
    information about which lemma discharged which conjunct, so pairs of
    placeholders must never be reported (live calibration: 349 of the
    first run's 349 `shared-proof-component` hits were `?_` vs `?_`)."""
    return bool(PLACEHOLDER_RE.match(comp.strip()))


# ============================================================
# Independence-witness index
# ============================================================

def head_matches(conjunct_head_name, other):
    """Dotted-suffix match between a conjunct head and a witness head."""
    if conjunct_head_name == other:
        return True
    return (other.endswith("." + conjunct_head_name)
            or conjunct_head_name.endswith("." + other))


class WitnessIndex:
    """Corpus-wide index of `¬ H inst` and `H inst` conclusions."""

    def __init__(self):
        self.neg = {}   # last-component of head -> [entry]
        self.pos = {}   # last-component of head -> [entry]

    @staticmethod
    def _key(head):
        return head.split(".")[-1]

    def add_decl(self, d):
        if d.kind in ("structure", "class", "inductive", "instance"):
            return
        concl = d.type_text
        if not concl:
            return
        body, _ = strip_binder_prefix(concl)
        for cj in flatten_conjuncts(body):
            if negates_a_conjunction(cj):
                continue
            neg, head, arg = conjunct_head(cj)
            if not head:
                continue
            entry = {
                "name": d.name, "file": d.file, "line": d.line,
                "arg": arg, "proved": (not d.has_sorry) and d.kind != "axiom",
                "kind": d.kind,
            }
            bucket = self.neg if neg else self.pos
            bucket.setdefault(self._key(head), []).append((head, entry))

    def negations_of(self, head):
        return [(h, e) for (h, e) in self.neg.get(self._key(head), [])
                if head_matches(head, h)]

    def positive_at(self, head, arg):
        if not arg or len(arg) < 4:
            return None
        for (h, e) in self.pos.get(self._key(head), []):
            if head_matches(head, h) and e["arg"] == arg and e["proved"]:
                return e
        return None

    def positive_same_decl(self, head, decl_name, arg=None):
        """Positive occurrence of `head` inside declaration `decl_name`.

        When `arg` is supplied (the instance term the SIBLING conjunct was
        negated at) the positive occurrence must be about the SAME instance.
        Without this the `all_but_one` grade — the strongest positive claim
        this detector makes — is manufacturable from a declaration that
        negates condition i at one instance and asserts the siblings at a
        different one, which is not a countermodel for anything. Note the
        weaker `all_but_one_cross` grade always checked instance agreement
        (`positive_at`); before this guard the STRONGER grade had the WEAKER
        check."""
        for (h, e) in self.pos.get(self._key(head), []):
            if head_matches(head, h) and e["name"] == decl_name:
                if arg is not None and e["arg"] is not None and e["arg"] != arg:
                    continue
                return e
        return None


def find_independence_witnesses(heads, owner_name, index):
    """Per-conjunct strongest independence witness. `heads[i]` may be None
    for relational conjuncts (`0 < x`), which are not searchable."""
    results = []
    n = len(heads)
    for i, head in enumerate(heads):
        if not head:
            results.append({
                "conjunct": i,
                "head": None,
                "grade": "not_applicable",
                "reason": "conjunct is not an application of a named "
                          "predicate (relational/anonymous) — no negation "
                          "witness is searchable",
                "witness": None,
            })
            continue
        best = None
        for (_h, e) in index.negations_of(head):
            if e["name"] == owner_name or not e["proved"]:
                continue
            others = [h2 for j, h2 in enumerate(heads) if j != i and h2]
            same_decl = sum(
                1 for h2 in others
                if index.positive_same_decl(h2, e["name"], e["arg"]) is not None)
            cross = 0
            if same_decl < len(others):
                cross = sum(
                    1 for h2 in others
                    if index.positive_same_decl(h2, e["name"], e["arg"]) is None
                    and index.positive_at(h2, e["arg"]) is not None)
            established = same_decl + cross
            if others and same_decl == len(others):
                grade, rank = "all_but_one", 4
            elif others and established == len(others):
                grade, rank = "all_but_one_cross", 3
            elif established > 0:
                grade, rank = "negation_only", 2
            else:
                grade, rank = "negation_only", 1
            cand = {
                "conjunct": i,
                "head": head,
                "grade": grade,
                "siblings_established": established,
                "siblings_total": len(others),
                "witness": {"name": e["name"], "file": e["file"],
                            "line": e["line"], "instance": e["arg"]},
                "_rank": rank,
            }
            if best is None or cand["_rank"] > best["_rank"]:
                best = cand
        if best is None:
            results.append({
                "conjunct": i,
                "head": head,
                "grade": "none",
                "reason": "no sorry-free declaration in the corpus negates "
                          "this conjunct — independence NOT established "
                          "(this is an evidence gap, not evidence of "
                          "dependence)",
                "witness": None,
            })
        else:
            best.pop("_rank", None)
            results.append(best)
    return results


# ============================================================
# Pairwise dependence evidence
# ============================================================

# `same-lemma-discharge` is deliberately WEAK: three interval-disjointness
# conjuncts closed by three DIFFERENT applications of one lemma
# (`aspect_disjoint_from_2015_tests`) is ordinary honest mathematics. It is
# the same HYPOTHESIS discharging two advertised conjuncts that carries the
# conditional-form smell, so that gets its own moderate kind.
WEAK_KINDS = {"alpha-variant", "head-occurs-in-sibling",
              "definitional-overlap", "same-lemma-discharge"}
MODERATE_KINDS = {"identical-conjunct", "shared-proof-component",
                  "same-hypothesis-discharge", "shared-witness"}


PROP_TYPE_TAIL_RE = re.compile(r"(?:^|[\s→])Prop$")


def is_prop_valued(type_text):
    """`: Prop` or `: α → Prop` — a definition whose VALUE is a
    proposition (so its name is a predicate that can head a conjunct)."""
    return bool(PROP_TYPE_TAIL_RE.search(normalise_ws(type_text)))


def pair_evidence(conjuncts, heads, components, binders, file_defs,
                  prop_names):
    """Ordered-pair dependence evidence over a conjunct list."""
    n = len(conjuncts)
    if n > MAX_ARITY_FOR_PAIRS:
        return []
    norm = [normalise_ws(c) for c in conjuncts]
    canon = [canonical_short_idents(c) for c in conjuncts]
    tokens = [set(IDENT_RE.findall(c)) for c in conjuncts]
    comp_heads = [component_head(c) if c else None for c in components]
    pairs = {}

    def add(i, j, kind, detail):
        pairs.setdefault((i, j), []).append({"kind": kind, "detail": detail})

    for i in range(n):
        for j in range(n):
            if i >= j:
                continue
            if norm[i] and norm[i] == norm[j]:
                add(i, j, "identical-conjunct",
                    f"conjuncts {i + 1} and {j + 1} are byte-identical "
                    f"modulo whitespace: `{norm[i][:90]}`")
            elif canon[i] and canon[i] == canon[j]:
                add(i, j, "alpha-variant",
                    f"conjuncts {i + 1} and {j + 1} coincide after "
                    f"canonicalising single-character identifiers")

    for i in range(n):
        hi = heads[i]
        if not hi or len(hi.split(".")[-1]) < 4:
            continue
        short = hi.split(".")[-1]
        # Only heads that resolve, IN THIS CORPUS, to a Prop-valued
        # definition count. Without this the check fires on every shared
        # carrier field (`proj`, `toFun`, `fieldMap`) — all five PVM axioms
        # legitimately mention `proj`, and that says nothing about their
        # independence (live calibration: 125 raw hits -> almost all
        # carrier-field noise). Cost: Mathlib predicates the scanner cannot
        # resolve (`Continuous`, `MeasurableSet`) are now missed.
        if short not in prop_names:
            continue
        for j in range(n):
            if i == j:
                continue
            if heads[j] and head_matches(hi, heads[j]):
                continue  # same head both sides: covered by identical/alpha
            if short in tokens[j]:
                add(min(i, j), max(i, j), "head-occurs-in-sibling",
                    f"head predicate `{short}` of conjunct {i + 1} occurs "
                    f"as a token inside conjunct {j + 1}")

    # Definitional overlap: conjunct i's head is a same-file def whose body
    # mentions conjunct j's head.
    for i in range(n):
        hi = heads[i]
        if not hi:
            continue
        dbody = file_defs.get(hi.split(".")[-1])
        if not dbody:
            continue
        dtoks = set(IDENT_RE.findall(dbody))
        for j in range(n):
            if i == j or not heads[j]:
                continue
            hj = heads[j].split(".")[-1]
            if len(hj) >= 4 and hj in dtoks:
                add(min(i, j), max(i, j), "definitional-overlap",
                    f"`{hi.split('.')[-1]}` (conjunct {i + 1}) is defined in "
                    f"this file and its body mentions `{hj}` "
                    f"(conjunct {j + 1})")

    if components and len(components) == n:
        cnorm = [normalise_ws(c) for c in components]
        ph = [is_placeholder_component(c) for c in components]
        for i in range(n):
            for j in range(i + 1, n):
                if ph[i] or ph[j]:
                    continue
                hi, hj = comp_heads[i], comp_heads[j]
                if hi is None or hi in GENERIC_CLOSERS:
                    continue
                if cnorm[i] and cnorm[i] == cnorm[j]:
                    add(i, j, "shared-proof-component",
                        f"proof components {i + 1} and {j + 1} are identical: "
                        f"`{cnorm[i][:80]}`")
                elif hi and hi == hj and hi not in GENERIC_CLOSERS:
                    if hi in binders:
                        add(i, j, "same-hypothesis-discharge",
                            f"the same HYPOTHESIS binder `{hi}` heads the "
                            f"proof components discharging conjuncts "
                            f"{i + 1} and {j + 1}")
                    else:
                        add(i, j, "same-lemma-discharge",
                            f"the same lemma `{hi}` heads the proof "
                            f"components discharging conjuncts {i + 1} and "
                            f"{j + 1} (weak: different arguments are "
                            f"ordinary mathematics)")
                if "∃" in conjuncts[i] and "∃" in conjuncts[j]:
                    wi = anonymous_components(components[i])
                    wj = anonymous_components(components[j])
                    if wi and wj and normalise_ws(wi[0]) == normalise_ws(wj[0]) \
                            and component_head(wi[0]) not in GENERIC_CLOSERS:
                        add(i, j, "shared-witness",
                            f"both existential conjuncts {i + 1} and {j + 1} "
                            f"are witnessed by the same term "
                            f"`{normalise_ws(wi[0])[:60]}`")

    out = []
    for (i, j), evs in sorted(pairs.items()):
        seen = set()
        uniq = []
        for e in evs:
            key = (e["kind"], e["detail"])
            if key not in seen:
                seen.add(key)
                uniq.append(e)
        kinds = {e["kind"] for e in uniq}
        strength = "moderate" if (kinds & MODERATE_KINDS) or len(
            kinds & WEAK_KINDS) >= 2 else "weak"
        out.append({
            "conjunct_i": i, "conjunct_j": j,
            "text_i": normalise_ws(conjuncts[i])[:120],
            "text_j": normalise_ws(conjuncts[j])[:120],
            "evidence": uniq,
            "pair_strength": strength,
            "reading": "independence of these two conjuncts is NOT "
                       "established; syntactic overlap only",
        })
    return out


# ============================================================
# Instance duplicate-component check (exact)
# ============================================================

ASSIGN_FIELD_RE = re.compile(r"^(\s+)([A-Za-z_][\w'₀-₉]*)\s*:=\s*(.*)$")


def instance_field_assignments(text):
    """[(field, value)] from a `... where` / `{ ... }` structure instance."""
    fields = []
    base_indent = None
    for line in text.split("\n"):
        if not line.strip():
            continue
        m = ASSIGN_FIELD_RE.match(line)
        indent = len(line) - len(line.lstrip())
        if m and (base_indent is None or indent == base_indent):
            if base_indent is None:
                base_indent = indent
            fields.append([m.group(2), m.group(3).strip()])
        elif fields and indent > (base_indent or 0):
            fields[-1][1] += " " + line.strip()
    return [(n, normalise_ws(v)) for n, v in fields if v.strip()]


# A duplicated field VALUE is only an arity claim when the value names a
# component. Two fields closed by the same tactic block (`by norm_num`) or
# the same trivial lambda (`fun _ => []`) are proof-irrelevant or
# scaffolding, not two vertices collapsing into one (live calibration:
# 25 raw hits -> 22 of them `by …` / `fun …` scaffolding).
NAMED_VALUE_RE = re.compile(r"^[^{⟨]*$")
LONG_IDENT_RE = re.compile(r"[A-Za-z_][\w'₀-₉]{2,}")


def is_named_component_value(v):
    v = v.strip()
    if v.startswith("by") or v.startswith("fun") or v.startswith("λ"):
        return False
    if v in NON_COMPONENT_VALUES or ":=" in v:
        return False
    if v.startswith('"') and v.endswith('"'):
        return False   # a shared label string is not a shared component
    if not NAMED_VALUE_RE.match(v):
        return False
    return bool(LONG_IDENT_RE.search(v))


# ============================================================
# Analysis driver
# ============================================================

def analyse(file_cache, root):
    all_decls = []
    per_file_defs = {}
    for fp, (raw, clean) in sorted(file_cache.items()):
        relpath = (os.path.relpath(fp, PROJECT_DIR)
                   if fp.startswith(PROJECT_DIR) else os.path.relpath(fp, root))
        raw_lines = raw.split("\n")
        decls = extract_decls(clean, raw_lines, relpath)
        all_decls.extend(decls)
        per_file_defs[relpath] = {
            d.name.split(".")[-1]: d.body
            for d in decls if d.kind in ("def", "abbrev") and d.body
        }

    index = WitnessIndex()
    prop_names = set()
    for d in all_decls:
        index.add_decl(d)
        if d.kind in ("def", "abbrev", "opaque", "inductive", "axiom") \
                and is_prop_valued(d.type_text):
            prop_names.add(d.name.split(".")[-1])

    predicates = []
    theorem_conjunctions = []
    instance_dups = []
    n_theorem_conj = 0

    for d in all_decls:
        file_defs = per_file_defs.get(d.file, {})

        # ---- named Prop predicates: `def/abbrev ... : Prop := A ∧ B ∧ C`
        if d.kind in ("def", "abbrev") and d.type_text.strip() == "Prop" \
                and d.body:
            body, nb = strip_binder_prefix(d.body)
            top = split_top_level(body, "∧")
            conjuncts = flatten_conjuncts(body)
            if len(conjuncts) >= MIN_ARITY:
                if d.suppressed:
                    continue
                heads = [conjunct_head(c)[1] for c in conjuncts]
                pairs = pair_evidence(conjuncts, heads, [], d.binders,
                                      file_defs, prop_names)
                wits = find_independence_witnesses(heads, d.name, index)
                predicates.append(build_predicate_record(
                    d, "prop-def", conjuncts, top, heads, pairs, wits, nb))
            continue

        # ---- structures with >= 3 Prop-looking fields
        if d.kind in ("structure", "class") and d.where_body:
            fields = structure_fields(d.where_body)
            props = [(n, t) for (n, t) in fields if looks_prop(t)]
            if len(props) >= MIN_ARITY:
                if d.suppressed:
                    continue
                conjuncts = [t for (_n, t) in props]
                heads = [conjunct_head(c)[1] for c in conjuncts]
                pairs = pair_evidence(conjuncts, heads, [], d.binders,
                                      file_defs, prop_names)
                wits = find_independence_witnesses(heads, d.name, index)
                rec = build_predicate_record(
                    d, "structure-fields", conjuncts, conjuncts, heads,
                    pairs, wits, 0)
                rec["field_names"] = [n for (n, _t) in props]
                rec["total_fields"] = len(fields)
                predicates.append(rec)
            continue

        # ---- theorems whose conclusion is an n-fold conjunction
        if d.kind in ("theorem", "lemma") and d.type_text:
            body, nb = strip_binder_prefix(d.type_text)
            top = split_top_level(body, "∧")
            conjuncts = flatten_conjuncts(body)
            if len(conjuncts) >= MIN_ARITY:
                n_theorem_conj += 1
                if d.suppressed:
                    continue
                heads = [conjunct_head(c)[1] for c in conjuncts]
                comps = anonymous_components(d.body) if d.body else []
                pairs = pair_evidence(conjuncts, heads, comps, d.binders,
                                      file_defs, prop_names)
                if pairs:
                    theorem_conjunctions.append({
                        "name": d.name, "file": d.file, "line": d.line,
                        "kind": "theorem-conclusion",
                        "advertised_arity": len(conjuncts),
                        "top_level_arity": len(top),
                        "conjunct_heads": heads,
                        "proof_components": len(comps),
                        "suspicious_pairs": pairs,
                        "evidence_strength": overall_strength(pairs),
                    })

        # ---- exact: structure instance assigning two fields the same value
        inst_text = d.where_body or d.body
        if d.kind in ("def", "abbrev", "instance") and inst_text \
                and not d.suppressed:
            assigns = instance_field_assignments(inst_text)
            # A repeated field NAME means the line scanner walked into a
            # nested record literal; drop the whole declaration rather than
            # report a parse artefact (live catch: `constructiveProofChain`,
            # `phase6_output_check`).
            seen_names = [n for n, _v in assigns]
            if len(set(seen_names)) != len(seen_names):
                assigns = []
            if len(assigns) >= MIN_ARITY:
                by_val = {}
                for fname, val in assigns:
                    by_val.setdefault(val, []).append(fname)
                dups = {v: f for v, f in by_val.items()
                        if len(f) > 1 and is_named_component_value(v)}
                if dups:
                    instance_dups.append({
                        "name": d.name, "file": d.file, "line": d.line,
                        "assigned_fields": len(assigns),
                        "distinct_values": len(by_val),
                        "duplicates": [{"value": v[:100], "fields": f}
                                       for v, f in sorted(dups.items())],
                        "reading": f"advertised as {len(assigns)} components "
                                   f"but only {len(by_val)} distinct values "
                                   f"are supplied",
                    })

    return (predicates, theorem_conjunctions, instance_dups,
            len(all_decls), n_theorem_conj)


def overall_strength(pairs):
    if any(p["pair_strength"] == "moderate" for p in pairs):
        return "moderate"
    return "weak"


def build_predicate_record(d, kind, conjuncts, top, heads, pairs, wits, nb):
    earned = sum(1 for w in wits if w["grade"] in ("all_but_one",
                                                   "all_but_one_cross"))
    any_wit = sum(1 for w in wits if w["grade"] in (
        "all_but_one", "all_but_one_cross", "negation_only"))
    na = sum(1 for w in wits if w["grade"] == "not_applicable")
    searchable = len(wits) - na
    return {
        "name": d.name,
        "file": d.file,
        "line": d.line,
        "kind": kind,
        "advertised_arity": len(conjuncts),
        "top_level_arity": len(top),
        "binders_stripped": nb,
        "conjunct_heads": heads,
        "conjuncts": [normalise_ws(c)[:160] for c in conjuncts],
        "independence_witnesses_found": wits,
        "witness_score": {
            "all_but_one": earned,
            "any_negation": any_wit,
            "searchable_conjuncts": searchable,
            "not_applicable": na,
            "verdict": witness_verdict(earned, any_wit, searchable),
        },
        "suspicious_pairs": pairs,
        "evidence_strength": overall_strength(pairs) if pairs else "weak",
    }


def witness_verdict(earned, any_wit, searchable):
    if searchable == 0:
        return ("arity not auditable — no conjunct is a named predicate "
                "that could be negated elsewhere")
    if earned == searchable:
        return (f"ARITY EARNED — every one of the {searchable} searchable "
                f"conjuncts has an all-but-one countermodel")
    if earned > 0:
        return (f"arity PARTIALLY earned — {earned}/{searchable} conjuncts "
                f"have an all-but-one countermodel")
    if any_wit > 0:
        return (f"independence NOT established — {any_wit}/{searchable} "
                f"conjuncts have a bare negation witness, none with the "
                f"siblings established alongside")
    return (f"independence NOT established — 0/{searchable} conjuncts have "
            f"any countermodel in the corpus (evidence gap, not evidence "
            f"of dependence)")


# ============================================================
# Self-test
# ============================================================

SELF_TEST_EXPECT_PAIRS = {
    "FraudDuplicateConjunct",
    "FraudHeadOccurs",
    "fraud_shared_lemma_discharge",
    "FraudStructureDuplicate",
    "fraudDuplicateInstance",
}
SELF_TEST_EXPECT_NO_WITNESS = {
    "FraudUnearnedArity",
}
SELF_TEST_EXPECT_EARNED = {
    "CleanEarnedArity",
}
SELF_TEST_EXPECT_UNFLAGGED = {
    "CleanDistinctConjuncts",
    "clean_distinct_components",
    "CleanTwoConjuncts",
    "SuppressedByDesign",
    "cleanDistinctInstance",
}


def self_test():
    if not os.path.isfile(FIXTURE_PATH):
        print(f"SELF-TEST FAIL: fixture missing at {FIXTURE_PATH}")
        return 1
    root = os.path.dirname(FIXTURE_PATH)
    file_cache = {}
    content = read_file(FIXTURE_PATH)
    if content is None:
        print("SELF-TEST FAIL: fixture unreadable")
        return 1
    file_cache[FIXTURE_PATH] = (content, strip_comments(content))
    preds, thms, dups, _n, _t = analyse(file_cache, root)

    by_name = {p["name"]: p for p in preds}
    thm_by_name = {t["name"]: t for t in thms}
    dup_names = {d["name"] for d in dups}
    flagged_pairs = {p["name"] for p in preds if p["suspicious_pairs"]}
    flagged_pairs |= set(thm_by_name)
    flagged_pairs |= dup_names

    ok = True
    for want in sorted(SELF_TEST_EXPECT_PAIRS):
        if want not in flagged_pairs:
            print(f"SELF-TEST FAIL: planted positive `{want}` NOT flagged")
            ok = False
    for want in sorted(SELF_TEST_EXPECT_NO_WITNESS):
        p = by_name.get(want)
        if p is None:
            print(f"SELF-TEST FAIL: `{want}` not recognised as a predicate")
            ok = False
        elif p["witness_score"]["all_but_one"] != 0:
            print(f"SELF-TEST FAIL: `{want}` should have 0 all-but-one "
                  f"witnesses, got {p['witness_score']['all_but_one']}")
            ok = False
    for want in sorted(SELF_TEST_EXPECT_EARNED):
        p = by_name.get(want)
        if p is None:
            print(f"SELF-TEST FAIL: `{want}` not recognised as a predicate")
            ok = False
        elif p["witness_score"]["all_but_one"] != p["witness_score"][
                "searchable_conjuncts"]:
            print(f"SELF-TEST FAIL: `{want}` should have earned its arity, "
                  f"got {p['witness_score']}")
            ok = False
    for bad in sorted(SELF_TEST_EXPECT_UNFLAGGED):
        if bad in flagged_pairs:
            print(f"SELF-TEST FAIL: negative control `{bad}` was flagged")
            ok = False

    total = (len(SELF_TEST_EXPECT_PAIRS) + len(SELF_TEST_EXPECT_NO_WITNESS)
             + len(SELF_TEST_EXPECT_EARNED) + len(SELF_TEST_EXPECT_UNFLAGGED))
    print("SELF-TEST " + ("PASS" if ok else "FAILED")
          + f" ({total} fixture verdicts: "
            f"{len(SELF_TEST_EXPECT_PAIRS)} pair positives, "
            f"{len(SELF_TEST_EXPECT_NO_WITNESS)} unearned-arity, "
            f"{len(SELF_TEST_EXPECT_EARNED)} earned-arity, "
            f"{len(SELF_TEST_EXPECT_UNFLAGGED)} negative controls)")
    return 0 if ok else 1


# ============================================================
# Main
# ============================================================

def main():
    ap = argparse.ArgumentParser(
        description="Audit advertised arity: independence witnesses for each "
                    "conjunct of an n-fold predicate, plus suspicious "
                    "conjunct overlap. Advisory — never gates on findings.")
    ap.add_argument("--json", action="store_true",
                    help="Print the report JSON to stdout")
    ap.add_argument("--summary", action="store_true", help="Counts only")
    ap.add_argument("--gate", action="store_true",
                    help="Fail CLOSED (exit 2) when nothing was scanned. "
                         "Findings never produce exit 1 — this detector "
                         "reports weak evidence and must not gate on it.")
    ap.add_argument("--self-test", action="store_true",
                    help="Run the planted fixture and assert positives are "
                         "caught and negative controls are not")
    ap.add_argument("--root", type=str, default=None,
                    help="Override Lean source root (corpus mode: skips "
                         "writing the production report)")
    ap.add_argument("--limit", type=int, default=25,
                    help="Human-readable output: max entries per section")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    scan_root = args.root if args.root else LEAN_DIR
    corpus_mode = args.root is not None

    file_cache = {}
    for fp in find_lean_files(scan_root):
        content = read_file(fp)
        if content is None:
            continue
        file_cache[fp] = (content, strip_comments(content))

    preds, thms, dups, n_decls, n_thm_conj = analyse(file_cache, scan_root)

    earned_all = [p for p in preds
                  if p["witness_score"]["searchable_conjuncts"] > 0
                  and p["witness_score"]["all_but_one"]
                  == p["witness_score"]["searchable_conjuncts"]]
    partial = [p for p in preds if 0 < p["witness_score"]["all_but_one"]
               < p["witness_score"]["searchable_conjuncts"]]
    unaudited = [p for p in preds
                 if p["witness_score"]["searchable_conjuncts"] > 0
                 and p["witness_score"]["all_but_one"] == 0]
    flagged = [p for p in preds if p["suspicious_pairs"]]

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": (os.path.relpath(scan_root, PROJECT_DIR)
                 if scan_root.startswith(PROJECT_DIR) else scan_root),
        "reading_guide": {
            "never_claims": "This report never claims two conjuncts are "
                            "logically dependent. `evidence_strength` tops "
                            "out at `moderate`.",
            "absence_note": "A conjunct with no independence witness is "
                            "UNAUDITED, not redundant. Absence of a "
                            "countermodel is not evidence of dependence.",
            "gate_policy": "Advisory only. --gate fails closed on an empty "
                           "scan and never on findings.",
        },
        "predicates": preds,
        "theorem_conjunctions": thms,
        "instance_duplicates": dups,
        "stats": {
            "files_scanned": len(file_cache),
            "declarations_scanned": n_decls,
            "predicates_with_arity_ge_3": len(preds),
            "arity_earned": len(earned_all),
            "arity_partially_earned": len(partial),
            "arity_unaudited": len(unaudited),
            "predicates_with_suspicious_pairs": len(flagged),
            "theorem_conjunctions_seen": n_thm_conj,
            "theorem_conjunctions_flagged": len(thms),
            "instance_duplicate_components": len(dups),
            "total_findings": len(flagged) + len(thms) + len(dups),
        },
    }

    if not corpus_mode:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)

    gate_exit = 0
    if args.gate and (not file_cache or n_decls == 0):
        print("GATE FAIL (closed): no Lean declarations scanned — missing or "
              "unreadable source tree", file=sys.stderr)
        gate_exit = 2

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit
    if args.summary:
        s = report["stats"]
        print(f"Conjunct independence: arity EARNED {s['arity_earned']} / "
              f"partial {s['arity_partially_earned']} / unaudited "
              f"{s['arity_unaudited']} (of {s['predicates_with_arity_ge_3']} "
              f"n>=3 predicates); suspicious pairs "
              f"{s['predicates_with_suspicious_pairs']} pred + "
              f"{s['theorem_conjunctions_flagged']} thm; "
              f"duplicate instance components "
              f"{s['instance_duplicate_components']}")
        return gate_exit

    lim = args.limit
    print("=" * 74)
    print("CONJUNCT-INDEPENDENCE SCANNER — does advertised arity carry "
          "advertised content?")
    print(f"  scanned: {len(file_cache)} files / {n_decls} declarations / "
          f"{len(preds)} predicates with arity >= {MIN_ARITY}")
    print("=" * 74)

    print("\n[1] THE POSITIVE HALF — arity EARNED "
          f"({len(earned_all)} predicates)")
    if not earned_all:
        print("    (none — no n>=3 predicate in this tree has an all-but-one "
              "countermodel for every conjunct)")
    for p in earned_all[:lim]:
        print(f"    {p['file']}:{p['line']}  {p['name']}  "
              f"[arity {p['advertised_arity']}]")
        print(f"      {p['witness_score']['verdict']}")
        for w in p["independence_witnesses_found"]:
            if w["witness"]:
                print(f"        A{w['conjunct'] + 1} {w['head']}: "
                      f"{w['grade']} via {w['witness']['name']} "
                      f"({w['witness']['file']}:{w['witness']['line']})")

    if partial:
        print(f"\n[2] PARTIALLY EARNED ({len(partial)} predicates)")
        for p in partial[:lim]:
            print(f"    {p['file']}:{p['line']}  {p['name']}  "
                  f"[arity {p['advertised_arity']}]")
            print(f"      {p['witness_score']['verdict']}")
            for w in p["independence_witnesses_found"]:
                mark = "OK " if w["grade"].startswith("all_but_one") else "-- "
                tgt = (f"{w['witness']['name']}" if w["witness"] else "none")
                print(f"        {mark}conjunct {w['conjunct'] + 1} "
                      f"({w['head']}): {w['grade']} [{tgt}]")

    print(f"\n[3] ARITY UNAUDITED — independence NOT established "
          f"({len(unaudited)} predicates; evidence gap, NOT dependence)")
    for p in unaudited[:lim]:
        print(f"    {p['file']}:{p['line']}  {p['name']}  "
              f"[arity {p['advertised_arity']}]  "
              f"{p['witness_score']['any_negation']}/"
              f"{p['witness_score']['searchable_conjuncts']} bare negations")
    if len(unaudited) > lim:
        print(f"    ... and {len(unaudited) - lim} more (see JSON)")

    print(f"\n[4] SUSPICIOUS CONJUNCT OVERLAP "
          f"({len(flagged)} predicates + {len(thms)} theorem conclusions)")
    for p in (flagged + thms)[:lim]:
        print(f"    [{p['evidence_strength']}] {p['file']}:{p['line']}  "
              f"{p['name']}  [arity {p['advertised_arity']}]")
        for pr in p["suspicious_pairs"][:4]:
            kinds = ", ".join(e["kind"] for e in pr["evidence"])
            print(f"      pair ({pr['conjunct_i'] + 1},"
                  f"{pr['conjunct_j'] + 1}) [{kinds}]")
            for e in pr["evidence"][:2]:
                print(f"        - {e['detail']}")
            if any(e["kind"] in ("alpha-variant", "identical-conjunct")
                   for e in pr["evidence"]):
                print(f"          i: {pr['text_i'][:88]}")
                print(f"          j: {pr['text_j'][:88]}")
    if len(flagged) + len(thms) > lim:
        print(f"    ... and {len(flagged) + len(thms) - lim} more (see JSON)")

    print(f"\n[5] DUPLICATE INSTANCE COMPONENTS — exact, no inference "
          f"({len(dups)})")
    for d in dups[:lim]:
        print(f"    {d['file']}:{d['line']}  {d['name']}  — {d['reading']}")
        for du in d["duplicates"][:3]:
            print(f"      fields {du['fields']} all := `{du['value'][:70]}`")
    if len(dups) > lim:
        print(f"    ... and {len(dups) - lim} more (see JSON)")

    print()
    print("Reading guide: absence of an independence witness is an EVIDENCE "
          "GAP,\nnot evidence of dependence. Syntactic overlap is weak "
          "evidence about\nlogical dependence. This detector never gates.")
    print("=" * 74)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
