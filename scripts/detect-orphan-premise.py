#!/usr/bin/env python3
"""
detect-orphan-premise.py — ORPHAN PREMISE detector: theorems whose
hypotheses nothing in the corpus can currently supply.

Automates the cheap half of CLAUDE.md's "Statement Verification Protocol"
check #1 — *"Vacuity check: can the hypotheses be instantiated at all?"* —
which the protocol names as the #1 time sink (sessions 148-153 measured a
12 % false/circular statement rate; `bit_implies_it` was vacuously true
over an empty list).

The question this asks is deliberately narrow and mechanical:

    For a theorem `(h : P x) → Q x`, does ANY declaration anywhere under
    PhysProof/ ever CONCLUDE `P …`?

If nothing concludes `P …` — no theorem, no lemma, no `def`, no
`instance`, no `axiom`, no `example`, no structure constructor, no
structure-field projection — then no caller can ever discharge `h`, and
the theorem is *currently un-applicable*: it can be proved, counted,
cited, and depended on, while being reachable by nothing.

WHAT THIS IS **NOT** CALLING FRAUD
----------------------------------
This project deliberately states forward-looking scaffolding BEFORE its
producers exist — that is the declared method (typed `sorry` is a
feature, Core Principle 4). So the finding class is
**"premise currently unsuppliable"**, never "vacuous theorem". An OPEN
sorry with an unsuppliable premise is usually a correct, honest bet on a
producer that has not been built yet. The signal that is worth a human
minute is the opposite corner: a theorem that is **already closed**
(no `sorry` in its body, or `status: done` in `.sorry-db`) and whose
every PhysProof-defined premise is unsuppliable — a *proved* statement
that nothing can invoke. This detector therefore ranks, and never gates
in the Makefile.

HOW IT WORKS
------------
1. PRODUCER INDEX — every declaration under the scan root
   (theorem / lemma / def / abbrev / axiom / instance / example /
   structure / class / inductive / opaque) contributes the head symbols
   of its CONCLUSION, after stripping leading `∀`/`∃`/`Π` binders,
   splitting at depth-0 `↔`, taking the last depth-0 `→` component, and
   splitting depth-0 `∧`. Structures/classes/inductives additionally
   produce themselves (their constructor), everything in an `extends`
   clause (the `toFoo` projection), and the head symbol of every FIELD
   type (the field projection is a producer of that field's Prop).
   Two further producer sources keep the index honest:
     - single-line `have`/`suffices`/`obtain`/`replace` type ascriptions
       inside any proof body — an in-proof construction really does
       exhibit the premise once;
     - UNFOLDING of Prop-valued `def`s, closed to a fixpoint: if
       `def GluingProperty … : Prop := ∀ fam, … → ∃ c, GluesTo …` is
       itself producible, then a proof of it hands you a `GluesTo`.
2. CONSUMER INDEX — every theorem/lemma/example contributes the head
   symbols of its binder types: explicit `(h : Foo a b)`, implicit
   `{h : …}`, strict-implicit `⦃h : …⦄`, instance-implicit `[Foo a]`,
   plus the depth-0 `→` antecedents of its conclusion.
3. ORPHANS — a consumed head symbol is examined only when it has a
   DEFINITION SITE under the scan root (`def` / `abbrev` / `structure` /
   `class` / `inductive` / `opaque`) **that lands in `Prop`** (or is a
   structure/class/inductive, where constructibility is the question).
   Symbols with no in-repo definition site are Mathlib/core and are
   counted and sampled in `skipped_external`; in-repo DATA aliases
   (`abbrev SchwartzSpace : Type`, `def maxDomain : Submodule …`) are
   counted in `data_alias_premises`. Neither is silently dropped.

TIERS (most → least severe)
---------------------------
* `unreachable_theorem`            — EVERY PhysProof-defined premise of
  the theorem has zero producers. The vacuity candidate worth reading.
  severity high when the body is closed, medium when it still has
  `sorry`.
* `premise_currently_unsuppliable` — at least one (but not all)
  PhysProof-defined premise has zero producers. severity medium closed /
  low open.
* `instance_premise_no_instance`   — an instance-implicit `[Foo α]` whose
  class `Foo` is defined in-repo but has NO `instance` declaration
  anywhere. Typeclass resolution cannot synthesize it; the class
  constructor does not help. severity low.
* `producer_is_placeholder_axiom`  — the ONLY producers are
  `<P>.placeholder`-shaped axioms over an `opaque P : Prop` (or a
  structure field whose sole default is such an axiom). A producer in
  name only; the project has 100+ of these and they deserve their own
  tier rather than counting as "supplied". severity informational.

`.sorry-db` is cross-referenced when readable: `sorry_db_status` is
attached per finding and `done` + `unreachable_theorem` is the top of the
ranking.

SUPPRESSION
-----------
An `orphan-premise-by-design` comment within 4 lines above (or on) the
declaration suppresses all findings for that declaration — the
`vacuous-by-design` / `degenerate-by-design` idiom. Use it where the
scaffolding-before-producer ordering is deliberate and documented.

Live calibration (2026-07-26, PhysProof/ at session 738)
--------------------------------------------------------
341 files · 8555 declarations · 2663 theorems carrying premises ·
2377 in-repo definition sites → **58 findings** (2.2 % of premise-bearing
theorems): 10 `unreachable_theorem` (all closed-body, 5 of them
`.sorry-db` `done`), 37 `premise_currently_unsuppliable`, 11
`instance_premise_no_instance`, 0 `producer_is_placeholder_axiom`.
Two calibration facts worth recording, both of them negative results:

* The placeholder tier is EMPTY on the live tree. 51 symbols have only
  `<P>.placeholder`-backed producers, and NONE of them is ever a theorem
  premise — the idiom is used for structure fields and standalone
  `…Holds` theorems, never as a hypothesis. Reported in
  `placeholder_only_symbols` so the absence is visible, not implied.
* 959 premise occurrences were skipped as data aliases and 186 distinct
  head symbols as Mathlib/core. Both are counted in the report.

False-positive profile (documented honestly)
--------------------------------------------
This is a TEXT scanner over 341 files; it does not elaborate Lean. Every
class below WILL produce findings that are not defects:

- **Deliberately-unproved antecedents.** The single largest *correct but
  not-a-defect* class. `TaoICM.WorkingHypothesis` has zero producers
  because the paper's whole point is that the Working Hypothesis is
  ASSUMED; `ProofEconomy.FaithfulProxy` has zero producers because the
  module proves no faithful proxy exists; `HardwareSpec` has zero
  producers because it is meant to be discharged by an external hardware
  vendor. The detector is right that they are unsuppliable and wrong to
  imply anything is broken. These are exactly what
  `orphan-premise-by-design` is for.

- **Deliberate scaffolding.** The dominant class, by design. A statement
  written ahead of the producer that will discharge it is the project's
  declared method. Open-sorry findings are demoted, not silenced,
  precisely because most of them are this.
- **Base-name resolution.** Head symbols are matched on their LAST dotted
  segment (`WightmanTheory.hasMassGap` → `hasMassGap`) so that Lean's
  dot-notation (`qft.hasMassGap Δ`) resolves at all. Two different
  namespaces sharing a base name are merged, which can only *hide*
  orphans (a producer of `A.foo` vouches for a consumer of `B.foo`) —
  a false-NEGATIVE bias, chosen deliberately so that a reported
  "zero producers" is as close to true as a text scanner can make it.
- **`variable` blocks.** Binders introduced by a section `variable (…)`
  line are invisible here, so some premises are simply not seen
  (false negative), and a theorem may look "unreachable" on fewer
  premises than it really has.
- **Notation and structure instances.** A premise supplied by notation
  (`x ∈ S`, `A ≤ B`), by an anonymous `⟨…⟩` constructor inside a proof,
  by `simp`/`decide` unfolding a reducible `def … : Prop`, or by a
  `have` inside another proof is NOT in the producer index. A reducible
  Prop-valued `def` that callers discharge by `rfl`/`decide` will look
  producer-less and is the single most common non-defect finding.
- **Local/private helper predicates** used only inside one file's proofs
  (where the discharge happens in tactic blocks, not in a declaration
  conclusion) look unsuppliable. Single-line `have`/`suffices`/`obtain`
  type ascriptions ARE indexed as producers; multi-line ones are not, so
  a premise constructed by a `have` whose statement wraps onto a second
  line still reads as unsuppliable.
- **Type-valued binders.** `(cfg : SomeStructure)` counts as a premise —
  correctly, since an un-constructible structure makes the theorem
  un-instantiable — but structures always self-produce via their
  constructor, so in practice these never fire.
- **Multi-line and exotic signatures.** Signatures longer than 120 lines,
  `«quoted identifiers»`, and `match`-in-signature are parsed
  approximately or skipped.
- The scanner counts tokens; the author carries the discipline beyond
  what it detects (Core Principle 5).

Relationship to the existing detectors (checked, not duplicated)
----------------------------------------------------------------
`detect-vacuous.py` reads a single conclusion (`True`, `∃ x, True`);
`detect-conditional-form.py` compares a proof's tuple components against
its own binder names; `detect-unused-hypothesis.py` asks whether a
binder is mentioned in its own proof; `detect-degenerate-witness.py`
asks whether a conclusion is degenerately inhabitable. All four are
strictly INTRA-declaration. `triage-statements.py`'s `check_vacuity` is
the closest prior art and is three hardcoded regexes (`∀ … ∈ []`,
`Prop := True`, one named instance) applied only to OPEN `.sorry-db`
entries. Nothing existing builds a corpus-wide producer/consumer graph
over premise head symbols, which is the only way to answer "can this
hypothesis be supplied at all?".

Output: `.orphan-premise-report.json`
    {generated, root, findings, orphan_symbols, skipped_external, stats}

Usage:
    python3 scripts/detect-orphan-premise.py             # ranked report
    python3 scripts/detect-orphan-premise.py --summary   # counts only
    python3 scripts/detect-orphan-premise.py --json      # JSON to stdout
    python3 scripts/detect-orphan-premise.py --self-test # fixture assertions
    python3 scripts/detect-orphan-premise.py --root DIR  # corpus mode
        (DIR may also be a single .lean file; corpus mode skips writing
         the production report)
    --sorry-db PATH   override the .sorry-db cross-reference
    --limit N         cap printed findings (default 40)

Exit codes: 0 clean / advisory, 1 findings under --gate, 2 fail-closed
empty scan under --gate. `--gate` exists for interface parity and fires
ONLY on `unreachable_theorem` findings with a closed body; the Makefile
target deliberately does NOT pass it (see "WHAT THIS IS NOT" above).
"""

import argparse
import json
import os
import re
import sys
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_comments import strip_comments_and_strings  # noqa: E402
from _lean_decl_re import DECL_PREFIX  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".orphan-premise-report.json")
DEFAULT_SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
FIXTURE_ROOT = os.path.join(PROJECT_DIR, "tests", "honesty-fraud-corpus")

SUPPRESS_MARKER = "orphan-premise-by-design"

# Identifier: unicode-tolerant, dot-inclusive (so `Foo.bar` is one token),
# with primes and subscripts, matching the idiom in detect-degenerate-witness.
IDENT = r"[A-Za-z_Ͱ-Ͽἀ-῿][\w.Ͱ-Ͽἀ-῿'₀-₉ₐ-ₜ]*"
HEAD_RE = re.compile(r"^@?(" + IDENT + r")")

DECL_KINDS = ("theorem", "lemma", "def", "abbrev", "axiom", "instance",
              "structure", "class", "inductive", "opaque", "example")
DECL_HEADER_RE = re.compile(
    r"^(?P<indent>[ \t]*)" + DECL_PREFIX
    + r"(?P<kind>" + "|".join(DECL_KINDS) + r")(?![\w'])(?P<rest>.*)$")
NAME_RE = re.compile(r"^[ \t]+(?P<name>[^\s:({\[⟨⦃]+)")

NAMESPACE_RE = re.compile(r"^[ \t]*namespace[ \t]+(?P<name>\S+)")
SECTION_RE = re.compile(r"^[ \t]*section\b[ \t]*(?P<name>\S*)")
END_RE = re.compile(r"^[ \t]*end\b[ \t]*(?P<name>\S*)")

OPEN_BR = "([{⟨⦃"
CLOSE_BR = ")]}⟩⦄"
BR_PAIR = dict(zip(OPEN_BR, CLOSE_BR))

BINDER_LEAD_RE = re.compile(r"^\s*(∀|∃|Π|∃!)")
LET_LEAD_RE = re.compile(r"^\s*let\b")
# `theorem foo : let H := e\n  ∃ …, P H := by …` — the `:=` of the `let`
# is at bracket depth 0 and was being mistaken for the proof separator,
# truncating the conclusion to `let H` (live bug, caught against
# BandGap.lean:863 `ssh_has_band_gap`).
LET_ASSIGN_LOOKBACK_RE = re.compile(r"\b(?:let|have)\s+[^\n:=]{0,60}$")

# Depth-0 relation/notation tokens. A term containing one of these at the
# top level is NOTATION (`x ∈ S`, `f a = g b`, `‖T‖ ≤ C`), not an
# application of a named predicate — its textual "head" is the left
# operand, a local variable. Treating those as heads both polluted the
# external report and, worse, registered FALSE PRODUCERS (a theorem
# concluding `myPred x = True` looked like a producer of `myPred`),
# which hides real orphans.
RELATION_TOKENS = ("=", "≠", "≤", "≥", "<", ">", "∈", "∉", "⊆", "⊂", "⊇",
                   "∣", "≡", "≈", "≃", "≅", "∼", "↦", "∧", "∨", "≫", "≪",
                   "⟶", "⊢", "≥ᵢ", "∥")

# Heads that are logical connectives / core sorts, never interesting.
NON_SYMBOL_HEADS = {
    "Type", "Prop", "Sort", "True", "False", "Not", "Eq", "Iff", "And",
    "Or", "Exists", "fun", "let", "if", "then", "else", "match", "with",
    "do", "by", "this",
}

PLACEHOLDER_SUFFIX = ".placeholder"
# A proof whose whole body is `<P>.placeholder args` is an axiom
# discharge (detect-axiom-discharge.py's territory). Downstream, what
# matters here is that it is a producer in name only.
PLACEHOLDER_BODY_RE = re.compile(
    r"^(?:by\s+(?:exact|apply)\s+)?@?" + IDENT + r"\.placeholder(?![\w'])")


# ============================================================
# Depth-aware string utilities
# ============================================================

def _depth_map(s):
    """Yield (index, depth) for every character of `s`, where depth counts
    unclosed brackets. Depth is reported BEFORE consuming an opener and
    AFTER consuming a closer, so a depth-0 separator is genuinely
    top-level."""
    depth = 0
    for i, c in enumerate(s):
        if c in OPEN_BR:
            yield i, depth
            depth += 1
        elif c in CLOSE_BR:
            depth = max(0, depth - 1)
            yield i, depth
        else:
            yield i, depth


def depth0_positions(s, tokens):
    """Indices at which any string in `tokens` starts at bracket depth 0."""
    hits = []
    dm = list(_depth_map(s))
    for i, d in dm:
        if d != 0:
            continue
        for t in tokens:
            if s.startswith(t, i):
                hits.append((i, t))
                break
    return hits


BINDER_CHARS = "∀∃Π⨅⨆Σ"


def _first_depth0_binder(s):
    """Index of the first depth-0 `∀`/`∃`/`Π`, or len(s).

    Everything from a top-level binder onwards lives inside that binder's
    scope, so a separator after it must not split the outer expression.
    Without this, `IsCompatible … → ∃ c : V → A, GluesTo …` split at the
    `→` INSIDE the `∃`-binder's type ascription and lost the real head
    (live bug, caught against CechSetCohomology.lean:208).
    """
    for i, d in _depth_map(s):
        if d == 0 and s[i] in BINDER_CHARS:
            return i
    return len(s)


def depth0_split(s, tokens):
    """Split `s` at depth-0 occurrences of any token in `tokens`, ignoring
    any occurrence at or after the first depth-0 binder."""
    limit = _first_depth0_binder(s)
    pieces = []
    last = 0
    skip_to = 0
    for i, t in depth0_positions(s, tokens):
        if i < skip_to or i >= limit:
            continue
        pieces.append(s[last:i])
        last = i + len(t)
        skip_to = last
    pieces.append(s[last:])
    return pieces


def strip_outer_parens(t):
    t = t.strip()
    guard = 0
    while t.startswith("(") and t.endswith(")") and guard < 10:
        depth = 0
        closed_early = False
        for i, c in enumerate(t):
            if c in OPEN_BR:
                depth += 1
            elif c in CLOSE_BR:
                depth -= 1
                if depth == 0 and i != len(t) - 1:
                    closed_early = True
                    break
        if closed_early:
            break
        t = t[1:-1].strip()
        guard += 1
    return t


def base_name(sym):
    """Last dotted segment — the key both sides of the graph agree on."""
    return sym.rsplit(".", 1)[-1] if "." in sym else sym


def head_symbol(term):
    """Head identifier of a type expression, or None when the head is
    notation / a connective / a binder."""
    t = strip_outer_parens(term)
    if not t:
        return None
    m = HEAD_RE.match(t)
    if not m:
        return None
    sym = m.group(1).rstrip(".")
    if not sym:
        return None
    if sym in NON_SYMBOL_HEADS:
        return None
    if depth0_positions(t[m.end():], RELATION_TOKENS):
        return None  # infix notation, not an application of `sym`
    return sym


def peel_binders(t, limit=16):
    """Strip leading `∀ … ,` / `∃ … ,` / `Π … ,` / `let x := e` prefixes."""
    t = strip_outer_parens(t)
    for _ in range(limit):
        m = BINDER_LEAD_RE.match(t)
        if m:
            rest = t[m.end():]
            commas = depth0_positions(rest, [","])
            if not commas:
                return ""
            t = strip_outer_parens(rest[commas[0][0] + 1:])
            continue
        if LET_LEAD_RE.match(t):
            assign = depth0_positions(t, [":="])
            if not assign:
                return ""
            cut = None
            for i, d in _depth_map(t[assign[0][0] + 2:]):
                if d == 0 and t[assign[0][0] + 2 + i] in ";\n":
                    cut = assign[0][0] + 2 + i + 1
                    break
            if cut is None:
                return ""
            t = strip_outer_parens(t[cut:])
            continue
        break
    return t


def conclusion_heads(concl, _depth=0):
    """Head symbols a declaration with this conclusion can PRODUCE.

    Recursive, because parenthesisation re-exposes connectives one level
    down: `hyp → ((E-L) ↔ isHamiltonFlow H q p)` has no depth-0 `↔` until
    the arrow tail's parentheses are peeled. Precedence order (Lean 4):
    `↔` (20) looser than `→` (25) looser than `∧` (35).
    """
    t = peel_binders(concl)
    if not t or _depth > 6:
        h = head_symbol(t) if t else None
        return [h] if h else []
    parts = depth0_split(t, ["↔", "<->"])
    if len(parts) > 1:
        return [h for p in parts for h in conclusion_heads(p, _depth + 1)]
    parts = depth0_split(t, ["→", "->"])
    if len(parts) > 1:
        return conclusion_heads(parts[-1], _depth + 1)
    parts = depth0_split(t, ["∧"])
    if len(parts) > 1:
        return [h for p in parts for h in conclusion_heads(p, _depth + 1)]
    h = head_symbol(t)
    return [h] if h else []


def is_predicate_conclusion(concl):
    """True when a declared TYPE ultimately lands in `Prop`.

    This is the gate that keeps the finding list readable. A binder whose
    type is a data alias (`abbrev SchwartzSpace : Type`,
    `def ElectromagneticPotential := …`, `def maxDomain : Submodule …`)
    has no in-repo declaration "concluding" it — it unfolds to a Mathlib
    type whose inhabitation this scanner cannot judge. Live calibration
    2026-07-26: 62 of 62 first-pass `unreachable_theorem` hits were this
    class. Data aliases are counted in `stats.data_alias_premises`, not
    dropped silently.
    """
    t = peel_binders(concl)
    if not t:
        return False
    parts = depth0_split(t, ["→", "->"])
    return strip_outer_parens(peel_binders(parts[-1])) == "Prop"


def antecedent_heads(concl, _depth=0):
    """Head symbols of the `→` antecedents of a conclusion — the anonymous
    hypotheses, structurally identical to named binders."""
    t = peel_binders(concl)
    if not t or _depth > 6:
        return []
    heads = []
    parts = depth0_split(t, ["↔", "<->"])
    if len(parts) > 1:
        for p in parts:
            heads.extend(antecedent_heads(p, _depth + 1))
        return heads
    parts = depth0_split(t, ["→", "->"])
    if len(parts) > 1:
        for p in parts[:-1]:
            h = head_symbol(peel_binders(p))
            if h:
                heads.append(h)
        heads.extend(antecedent_heads(parts[-1], _depth + 1))
    return heads


# ============================================================
# Declaration parsing
# ============================================================

def split_binders_and_conclusion(rest):
    """Given the text after a declaration's name, return
    (binder_groups, conclusion, has_assign) where binder_groups is a list
    of (bracket_char, inner_text)."""
    groups = []
    i = 0
    n = len(rest)
    while i < n:
        c = rest[i]
        if c.isspace():
            i += 1
            continue
        if c in OPEN_BR:
            depth = 0
            j = i
            while j < n:
                if rest[j] in OPEN_BR:
                    depth += 1
                elif rest[j] in CLOSE_BR:
                    depth -= 1
                    if depth == 0:
                        break
                j += 1
            if j >= n:
                return groups, "", False
            groups.append((c, rest[i + 1:j]))
            i = j + 1
            continue
        break
    tail = rest[i:]
    # Locate the conclusion: first depth-0 ':' that is not ':='.
    colon = None
    assign = None
    for k, d in _depth_map(tail):
        if d != 0:
            continue
        if tail.startswith(":=", k):
            if LET_ASSIGN_LOOKBACK_RE.search(tail[:k]):
                continue  # `let x := e` inside the conclusion, not the body
            assign = k
            break
        if tail[k] == ":" and colon is None:
            colon = k
    if colon is None:
        return groups, "", assign is not None
    end = assign if assign is not None else len(tail)
    return groups, tail[colon + 1:end].strip(), assign is not None


def binder_premises(groups):
    """(head_symbol, bracket, binder_text) for every binder group whose
    type expression has an identifier head."""
    out = []
    for bracket, inner in groups:
        body = inner
        # Drop a default value `(x : T := v)` before reading the type.
        assign = [i for i, t in depth0_positions(body, [":="])]
        if assign:
            body = body[:assign[0]]
        colon = None
        for k, d in _depth_map(body):
            if d == 0 and body[k] == ":" and not body.startswith(":=", k):
                colon = k
                break
        if colon is None:
            # `[Foo α]` — instance-implicit with no binder name.
            ty = body if bracket == "[" else None
        else:
            ty = body[colon + 1:]
        if ty is None:
            continue
        for h in conclusion_heads(ty):
            out.append((h, bracket, re.sub(r"\s+", " ", inner.strip())[:90]))
    return out


# `have h : T := …` / `suffices h : T` / `obtain ⟨…⟩ : T := …` inside a
# proof body genuinely CONSTRUCTS a `T`, so the premise it would discharge
# is suppliable at least once. Single-line only (multi-line `have`
# statements are a documented false negative of the producer index, i.e.
# they can leave a spurious "unsuppliable" finding).
HAVE_RE = re.compile(
    r"\b(?:have|suffices|obtain|replace)\b(?P<lhs>[^:\n]{0,80}?):(?!=)"
    r"(?P<ty>[^\n]*)")

FIELD_RE = re.compile(r"^[ \t]+(?P<name>" + IDENT + r")(?P<rest>[^\n]*)$")
CTOR_RE = re.compile(r"^[ \t]*\|[ \t]*(?P<name>" + IDENT + r")(?P<rest>[^\n]*)$")
EXTENDS_RE = re.compile(r"\bextends\b(?P<list>[^:]*?)(?:where\b|:=|$)")


class Decl:
    __slots__ = ("kind", "name", "full", "file", "line", "indent",
                 "rest", "block", "signature", "body", "namespace")

    def __init__(self, **kw):
        for k, v in kw.items():
            setattr(self, k, v)


def parse_file(path, relpath):
    """Return (decls, raw_lines). Blocks run from one declaration header to
    the next, so structure fields and inductive constructors stay inside
    their owner's block."""
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as fh:
            raw = fh.read()
    except OSError as e:
        print(f"WARNING: skipped unreadable file {path}: {e}", file=sys.stderr)
        return [], []
    clean = strip_comments_and_strings(raw)
    lines = clean.split("\n")
    raw_lines = raw.split("\n")

    headers = []
    ns_stack = []
    ns_at = []
    for idx, line in enumerate(lines):
        m = NAMESPACE_RE.match(line)
        if m:
            ns_stack.append(("ns", m.group("name")))
            continue
        m = SECTION_RE.match(line)
        if m:
            ns_stack.append(("sec", m.group("name")))
            continue
        m = END_RE.match(line)
        if m:
            want = m.group("name")
            if want:
                while ns_stack:
                    kind, nm = ns_stack.pop()
                    if nm == want:
                        break
            elif ns_stack:
                ns_stack.pop()
            continue
        m = DECL_HEADER_RE.match(line)
        if m:
            headers.append((idx, m))
            ns_at.append(".".join(n for k, n in ns_stack if k == "ns" and n))

    decls = []
    for pos, (idx, m) in enumerate(headers):
        end = headers[pos + 1][0] if pos + 1 < len(headers) else len(lines)
        block = "\n".join(lines[idx:end])
        kind = m.group("kind")
        rest = m.group("rest")
        # Multi-line signatures: append following lines (capped) so the
        # depth-0 scan can find the conclusion.
        rest_full = rest + "\n" + "\n".join(lines[idx + 1:min(end, idx + 120)])
        name = None
        if kind != "example":
            nm = NAME_RE.match(rest)
            if nm:
                name = nm.group("name")
                rest_full = rest[nm.end():] + "\n" + \
                    "\n".join(lines[idx + 1:min(end, idx + 120)])
        decls.append(Decl(
            kind=kind, name=name,
            full=((ns_at[pos] + "." + name) if (ns_at[pos] and name) else name),
            file=relpath, line=idx + 1, indent=len(m.group("indent")),
            rest=rest_full, block=block, signature=None, body=None,
            namespace=ns_at[pos]))
    return decls, raw_lines


def find_lean_files(root):
    if os.path.isfile(root):
        return [root] if root.endswith(".lean") else []
    out = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                out.append(os.path.join(dirpath, f))
    return sorted(out)


# ============================================================
# Index construction
# ============================================================

DEF_SITE_KINDS = {"def", "abbrev", "structure", "class", "inductive", "opaque"}
PROOF_KINDS = {"theorem", "lemma", "example"}


def build_indexes(files, root):
    """Return (definitions, producers, consumers, opaque_props, stats)."""
    definitions = {}          # base name -> def-site record
    producers = defaultdict(list)   # base name -> [producer records]
    consumers = []            # per-theorem consumer records
    opaque_props = set()
    instance_classes = set()  # base names with a real `instance` producer
    prop_body_heads = {}      # Prop-valued def -> heads its body exposes
    raw_cache = {}
    decl_count = 0

    for fp in files:
        relpath = (os.path.relpath(fp, PROJECT_DIR)
                   if fp.startswith(PROJECT_DIR) else os.path.relpath(fp, root))
        decls, raw_lines = parse_file(fp, relpath)
        raw_cache[relpath] = raw_lines
        for d in decls:
            decl_count += 1
            groups, concl, _has_assign = split_binders_and_conclusion(d.rest)
            d.signature = re.sub(r"\s+", " ", (d.rest or "")[:400]).strip()

            # ---- definition sites -------------------------------------
            if d.kind in DEF_SITE_KINDS and d.name:
                key = base_name(d.name)
                if key not in definitions:
                    definitions[key] = {
                        "symbol": d.full or d.name, "base": key,
                        "kind": d.kind, "file": relpath, "line": d.line,
                        "concl": re.sub(r"\s+", " ", concl)[:120],
                        "predicate_like": (
                            d.kind in ("structure", "class", "inductive")
                            or is_predicate_conclusion(concl)),
                    }
                if d.kind == "opaque" and is_predicate_conclusion(concl):
                    opaque_props.add(key)
                # A Prop-valued `def` UNFOLDS: proving `X` hands you every
                # head its body exposes. Recorded here, closed to a
                # fixpoint after the whole tree is indexed.
                if d.kind in ("def", "abbrev") and \
                        is_predicate_conclusion(concl):
                    dm = depth0_positions(d.rest, [":="])
                    if dm:
                        body = d.rest[dm[0][0] + 2:]
                        hs = [base_name(h) for h in conclusion_heads(body)]
                        if hs:
                            prop_body_heads.setdefault(key, set()).update(hs)

            # ---- producers --------------------------------------------
            is_placeholder = bool(
                d.kind == "axiom" and d.name
                and d.name.endswith(PLACEHOLDER_SUFFIX))
            if not is_placeholder and d.kind in ("theorem", "lemma", "def"):
                bm = depth0_positions(d.rest, [":="])
                if bm:
                    body_txt = d.rest[bm[0][0] + 2:].strip()
                    if PLACEHOLDER_BODY_RE.match(body_txt):
                        is_placeholder = True
            if d.kind in ("structure", "class", "inductive"):
                # The constructor produces the type itself.
                if d.name:
                    producers[base_name(d.name)].append({
                        "producer": d.full or d.name, "kind": d.kind + "-ctor",
                        "file": relpath, "line": d.line, "placeholder": False,
                    })
                    if d.kind == "class":
                        pass  # instance-implicits need a real `instance`
                # `extends Foo` gives a `toFoo` projection.
                em = EXTENDS_RE.search(d.rest[:600])
                if em:
                    for part in em.group("list").split(","):
                        h = head_symbol(part)
                        if h:
                            # `class Sub extends Base` generates a REAL
                            # instance `Sub.toBase : [Sub α] → Base α`, so it
                            # discharges an instance-implicit `[Base α]`.
                            # `structure Sub extends Base` only gives a
                            # projection, which does not participate in
                            # typeclass resolution.
                            producers[base_name(h)].append({
                                "producer": (d.full or d.name or "?") + ".to…",
                                "kind": ("extends-instance" if d.kind == "class"
                                         else "extends-projection"),
                                "file": relpath, "line": d.line,
                                "placeholder": False,
                            })
                # Field projections produce the field's Prop.
                for fl_off, fl in enumerate(d.block.split("\n")):
                    fm = FIELD_RE.match(fl) or CTOR_RE.match(fl)
                    if not fm:
                        continue
                    ftail = fm.group("rest")
                    _fgroups, fconcl, _ = split_binders_and_conclusion(ftail)
                    if not fconcl:
                        continue
                    # `split_binders_and_conclusion` already truncates at the
                    # depth-0 `:=`, so read the default off the raw field text.
                    dm = depth0_positions(ftail, [":="])
                    fdefault = ftail[dm[0][0] + 2:] if dm else ""
                    fplace = PLACEHOLDER_SUFFIX in fdefault
                    for h in conclusion_heads(fconcl):
                        producers[base_name(h)].append({
                            "producer": f"{d.name or '?'}.{fm.group('name')}",
                            "kind": "field-projection",
                            "file": relpath, "line": d.line + fl_off,
                            "placeholder": fplace,
                        })
            elif concl:
                for h in conclusion_heads(concl):
                    producers[base_name(h)].append({
                        "producer": d.full or d.name or f"<{d.kind}>",
                        "kind": d.kind, "file": relpath, "line": d.line,
                        "placeholder": is_placeholder,
                    })
                    if d.kind == "instance":
                        instance_classes.add(base_name(h))

            # ---- in-proof constructions --------------------------------
            if d.kind in PROOF_KINDS or d.kind in ("def", "instance"):
                for hm in HAVE_RE.finditer(d.block):
                    ty = hm.group("ty")
                    stop = depth0_positions(ty, [":="])
                    if stop:
                        ty = ty[:stop[0][0]]
                    for h in conclusion_heads(ty):
                        producers[base_name(h)].append({
                            "producer": (d.full or d.name or "?") + " (have)",
                            "kind": "in-proof-have", "file": relpath,
                            "line": d.line, "placeholder": False,
                        })

            # ---- consumers --------------------------------------------
            if d.kind in PROOF_KINDS:
                prem = binder_premises(groups)
                for h in antecedent_heads(concl or ""):
                    prem.append((h, "→", "anonymous antecedent"))
                if prem:
                    body_has_sorry = bool(re.search(r"(?<![\w.])sorry(?![\w])",
                                                    d.block))
                    consumers.append({
                        "name": d.full or d.name or f"<example@{d.line}>",
                        "short": base_name(d.name or ""),
                        "file": relpath, "line": d.line, "kind": d.kind,
                        "premises": prem,
                        "body_has_sorry": body_has_sorry,
                        "signature": d.signature[:220],
                    })
    # Fixpoint: a producible Prop-valued def hands over everything its body
    # exposes (`def GluingProperty := ∀ fam, … → ∃ c, GluesTo …` means a
    # proof of `GluingProperty` is a producer of `GluesTo`).
    unfold_added = 0
    for _ in range(10):
        changed = False
        for x, heads in prop_body_heads.items():
            if not producers.get(x):
                continue
            for h in heads:
                if any(p["kind"] == "prop-def-unfolding" and
                       p["producer"].startswith(x) for p in producers[h]):
                    continue
                producers[h].append({
                    "producer": f"{x} (unfolds)", "kind": "prop-def-unfolding",
                    "file": definitions.get(x, {}).get("file", "?"),
                    "line": definitions.get(x, {}).get("line", 0),
                    "placeholder": False,
                })
                unfold_added += 1
                changed = True
        if not changed:
            break

    stats = {"declarations_parsed": decl_count,
             "prop_def_unfoldings": unfold_added,
             "prop_valued_defs": len(prop_body_heads)}
    return (definitions, producers, consumers, opaque_props,
            instance_classes, raw_cache, stats)


# ============================================================
# Analysis
# ============================================================

def is_suppressed(raw_lines, decl_line):
    return any(SUPPRESS_MARKER in raw_lines[j]
               for j in range(max(0, decl_line - 5),
                              min(decl_line, len(raw_lines))))


def load_sorry_db(path):
    if not path or not os.path.isfile(path):
        return {}
    try:
        with open(path, "r", encoding="utf-8") as fh:
            data = json.load(fh)
    except (OSError, json.JSONDecodeError) as e:
        print(f"WARNING: could not read {path}: {e}", file=sys.stderr)
        return {}
    out = {}
    for e in data.get("sorrys", []):
        nm = e.get("decl_name") or e.get("name") or ""
        if nm:
            out.setdefault(base_name(nm), e.get("status"))
    return out


TIER_ORDER = {
    "unreachable_theorem": 0,
    "premise_currently_unsuppliable": 1,
    "instance_premise_no_instance": 2,
    "producer_is_placeholder_axiom": 3,
}


def classify_symbol(sym_base, producers, opaque_props, instance_classes,
                    bracket):
    """Return (state, producer_records) for one consumed head symbol."""
    prods = producers.get(sym_base, [])
    if not prods:
        return "unsuppliable", prods
    if all(p["placeholder"] for p in prods):
        return "placeholder-only", prods
    real = [p for p in prods if not p["placeholder"]]
    # Instance-implicit `[Foo α]` is discharged by typeclass RESOLUTION, so
    # the class constructor (or a theorem concluding `Foo α`) does not help
    # — only an `instance`/`def`/`abbrev` producer does.
    if bracket == "[" and sym_base not in instance_classes and not any(
            p["kind"] in ("def", "abbrev", "instance", "extends-instance")
            for p in real):
        return "class-without-instance", prods
    return "supplied", prods


def analyse(definitions, producers, consumers, opaque_props, instance_classes,
            raw_cache, sorry_status):
    findings = []
    external = Counter()
    data_alias = Counter()
    symbol_hits = defaultdict(lambda: {"consumers": 0, "state": None})
    suppressed = 0
    theorems_with_premises = 0

    for c in consumers:
        raw_lines = raw_cache.get(c["file"], [])
        if raw_lines and is_suppressed(raw_lines, c["line"]):
            suppressed += 1
            continue
        theorems_with_premises += 1
        in_repo = []
        seen = set()
        for h, bracket, text in c["premises"]:
            b = base_name(h)
            if b in NON_SYMBOL_HEADS:
                continue
            if b not in definitions:
                external[b] += 1
                continue
            if not definitions[b]["predicate_like"]:
                data_alias[b] += 1
                continue
            if (b, bracket) in seen:
                continue
            seen.add((b, bracket))
            state, prods = classify_symbol(b, producers, opaque_props,
                                           instance_classes, bracket)
            in_repo.append({
                "symbol": definitions[b]["symbol"], "base": b,
                "bracket": bracket, "binder": text, "state": state,
                "producer_count": len(prods),
                "defined_at": f"{definitions[b]['file']}:"
                              f"{definitions[b]['line']}",
                "defined_kind": definitions[b]["kind"],
            })
            rec = symbol_hits[b]
            rec["consumers"] += 1
            rec["state"] = state
        if not in_repo:
            continue

        unsuppliable = [p for p in in_repo if p["state"] == "unsuppliable"]
        placeholder = [p for p in in_repo if p["state"] == "placeholder-only"]
        no_instance = [p for p in in_repo
                       if p["state"] == "class-without-instance"]
        if not (unsuppliable or placeholder or no_instance):
            continue

        closed = not c["body_has_sorry"]
        db_status = sorry_status.get(c["short"])
        if unsuppliable and len(unsuppliable) == len(in_repo):
            tier = "unreachable_theorem"
            severity = "high" if closed else "medium"
        elif unsuppliable:
            tier = "premise_currently_unsuppliable"
            severity = "medium" if closed else "low"
        elif no_instance:
            tier = "instance_premise_no_instance"
            severity = "low"
        else:
            tier = "producer_is_placeholder_axiom"
            severity = "informational"

        findings.append({
            "name": c["name"],
            "file": c["file"],
            "line": c["line"],
            "kind": c["kind"],
            "tier": tier,
            "severity": severity,
            "proof_state": "closed" if closed else "open-sorry",
            "sorry_db_status": db_status,
            "premises_in_repo": len(in_repo),
            "unsuppliable": [p["symbol"] for p in unsuppliable],
            "placeholder_only": [p["symbol"] for p in placeholder],
            "class_without_instance": [p["symbol"] for p in no_instance],
            "premise_detail": in_repo,
            "signature_preview": c["signature"],
        })

    orphan_symbols = []
    for b, rec in symbol_hits.items():
        if rec["state"] in ("unsuppliable", "placeholder-only",
                            "class-without-instance"):
            d = definitions[b]
            orphan_symbols.append({
                "symbol": d["symbol"], "base": b, "state": rec["state"],
                "defined_kind": d["kind"],
                "defined_at": f"{d['file']}:{d['line']}",
                "consumer_count": rec["consumers"],
                "producer_count": len(producers.get(b, [])),
                "is_opaque_prop": b in opaque_props,
            })
    orphan_symbols.sort(key=lambda s: (-s["consumer_count"], s["symbol"]))

    sev_rank = {"high": 0, "medium": 1, "low": 2, "informational": 3}
    findings.sort(key=lambda f: (
        TIER_ORDER[f["tier"]],
        0 if f["sorry_db_status"] == "done" else 1,
        0 if f["proof_state"] == "closed" else 1,
        sev_rank[f["severity"]],
        -len(f["unsuppliable"]),
        f["file"], f["line"],
    ))
    return (findings, orphan_symbols, external, data_alias, suppressed,
            theorems_with_premises)


# ============================================================
# Self-test
# ============================================================

SELF_TEST_POSITIVE = {
    "fraud_unreachable_theorem": "unreachable_theorem",
    "fraud_unreachable_multi": "unreachable_theorem",
    "fraud_orphan_premise": "premise_currently_unsuppliable",
    "fraud_placeholder_premise": "producer_is_placeholder_axiom",
    "fraud_class_no_instance": "instance_premise_no_instance",
}
SELF_TEST_NEGATIVE = [
    "clean_supplied_premise",
    "clean_core_premises",
    "clean_structure_premise",
    "clean_field_produced_premise",
    "clean_instance_premise",
    "clean_acknowledged_orphan",
    "clean_extends_premise",
]


def run_self_test(sorry_db_path):
    fixture = os.path.join(FIXTURE_ROOT, "orphan_premise_fixture.lean")
    if not os.path.isfile(fixture):
        print(f"SELF-TEST FAIL: fixture not found: {fixture}", file=sys.stderr)
        return 1
    ok = True
    for label, root in (("fixture-only", fixture),
                        ("whole-corpus", FIXTURE_ROOT)):
        report = run_scan(root, sorry_db_path, write=False)
        by_name = {}
        for f in report["findings"]:
            by_name.setdefault(base_name(f["name"]), f)
        print(f"--- self-test [{label}] root={os.path.relpath(root, PROJECT_DIR)}"
              f"  findings={len(report['findings'])}")
        for name, want_tier in sorted(SELF_TEST_POSITIVE.items()):
            got = by_name.get(name)
            if got is None:
                print(f"    MISSING POSITIVE: {name} (expected {want_tier})")
                ok = False
            elif got["tier"] != want_tier:
                print(f"    TIER MISMATCH: {name} expected {want_tier}, "
                      f"got {got['tier']}")
                ok = False
            else:
                print(f"    ok positive  {name:<32s} {want_tier}")
        for name in SELF_TEST_NEGATIVE:
            if name in by_name:
                print(f"    FALSE POSITIVE: {name} -> "
                      f"{by_name[name]['tier']} "
                      f"{by_name[name]['unsuppliable']}")
                ok = False
            else:
                print(f"    ok negative  {name}")
    print("SELF-TEST", "PASS" if ok else "FAIL")
    return 0 if ok else 1


# ============================================================
# Driver
# ============================================================

def run_scan(root, sorry_db_path, write):
    files = find_lean_files(root)
    (definitions, producers, consumers, opaque_props, instance_classes,
     raw_cache, pstats) = build_indexes(files, root)
    sorry_status = load_sorry_db(sorry_db_path)
    (findings, orphan_symbols, external, data_alias, suppressed,
     scanned) = analyse(definitions, producers, consumers, opaque_props,
                        instance_classes, raw_cache, sorry_status)

    tier_counts = Counter(f["tier"] for f in findings)
    # Symbols whose every producer is `<P>.placeholder`-backed. Reported
    # even when none is consumed as a premise (live corpus 2026-07-26: 51
    # such symbols, 0 consumed) — the absence is itself the result.
    placeholder_only = sorted(
        definitions[k]["symbol"] for k, v in producers.items()
        if v and all(p["placeholder"] for p in v) and k in definitions)
    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": (os.path.relpath(root, PROJECT_DIR)
                 if root.startswith(PROJECT_DIR) else root),
        "findings": findings,
        "orphan_symbols": orphan_symbols,
        "skipped_external": {
            "distinct_symbols": len(external),
            "total_occurrences": sum(external.values()),
            "note": "head symbols with no definition site under the scan "
                    "root — Mathlib / Lean core / notation. Reported, not "
                    "silently ignored.",
            "top": external.most_common(30),
        },
        "data_alias_premises": {
            "distinct_symbols": len(data_alias),
            "total_occurrences": sum(data_alias.values()),
            "note": "in-repo binder heads whose definition site does NOT "
                    "land in Prop (type aliases, Submodule/term-valued "
                    "defs). Nothing 'concludes' them, but they unfold to "
                    "types whose inhabitation this scanner cannot judge, "
                    "so they are excluded from findings by design.",
            "top": data_alias.most_common(30),
        },
        "placeholder_only_symbols": {
            "count": len(placeholder_only),
            "note": "symbols whose ONLY producers are `<P>.placeholder` "
                    "axioms (or a proof body that is one). A finding of "
                    "tier producer_is_placeholder_axiom fires only when "
                    "such a symbol is also a theorem PREMISE.",
            "symbols": placeholder_only[:60],
        },
        "stats": {
            "files_scanned": len(files),
            "declarations_parsed": pstats["declarations_parsed"],
            "prop_valued_defs": pstats["prop_valued_defs"],
            "prop_def_unfoldings": pstats["prop_def_unfoldings"],
            "definition_sites": len(definitions),
            "producer_symbols": len(producers),
            "theorems_with_premises": scanned,
            "suppressed_declarations": suppressed,
            "data_alias_premises_skipped": sum(data_alias.values()),
            "placeholder_only_symbols": len(placeholder_only),
            "sorry_db_loaded": bool(sorry_status),
            "findings_total": len(findings),
            "by_tier": dict(tier_counts),
            "by_severity": dict(Counter(f["severity"] for f in findings)),
            "closed_unreachable": sum(
                1 for f in findings
                if f["tier"] == "unreachable_theorem"
                and f["proof_state"] == "closed"),
            "done_and_unreachable": sum(
                1 for f in findings
                if f["tier"] == "unreachable_theorem"
                and f["sorry_db_status"] == "done"),
        },
    }
    if write:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)
    return report


def main():
    ap = argparse.ArgumentParser(
        description="Detect orphan premises: theorem hypotheses that nothing "
                    "in the corpus can currently supply (advisory).")
    ap.add_argument("--json", action="store_true", help="JSON to stdout")
    ap.add_argument("--summary", action="store_true", help="counts only")
    ap.add_argument("--gate", action="store_true",
                    help="exit 1 on closed unreachable_theorem findings; "
                         "exit 2 fail-closed on an empty scan. The Makefile "
                         "target deliberately does not pass this.")
    ap.add_argument("--self-test", action="store_true",
                    help="run the planted fixture and assert positives are "
                         "caught and negative controls are not")
    ap.add_argument("--root", type=str, default=None,
                    help="scan root (directory or single .lean file); "
                         "corpus mode skips writing the production report")
    ap.add_argument("--sorry-db", type=str, default=None,
                    help="override the .sorry-db cross-reference path")
    ap.add_argument("--limit", type=int, default=40,
                    help="max findings to print in text mode (default 40)")
    args = ap.parse_args()

    sorry_db_path = args.sorry_db or DEFAULT_SORRY_DB

    if args.self_test:
        return run_self_test(sorry_db_path)

    root = args.root if args.root else LEAN_DIR
    corpus_mode = args.root is not None
    report = run_scan(root, sorry_db_path, write=not corpus_mode)

    st = report["stats"]
    gate_exit = 0
    if args.gate:
        if st["declarations_parsed"] == 0:
            print("GATE FAIL (closed): no Lean declarations scanned",
                  file=sys.stderr)
            gate_exit = 2
        elif st["closed_unreachable"]:
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit
    if args.summary:
        bt = st["by_tier"]
        print(f"Orphan-premise: {st['findings_total']} findings "
              f"[unreachable {bt.get('unreachable_theorem', 0)} "
              f"({st['closed_unreachable']} closed, "
              f"{st['done_and_unreachable']} sorry-db done) / "
              f"unsuppliable-premise "
              f"{bt.get('premise_currently_unsuppliable', 0)} / "
              f"no-instance {bt.get('instance_premise_no_instance', 0)} / "
              f"placeholder-only "
              f"{bt.get('producer_is_placeholder_axiom', 0)}] "
              f"over {st['theorems_with_premises']} theorems, "
              f"{st['definition_sites']} in-repo definition sites "
              f"({report['skipped_external']['distinct_symbols']} external "
              f"symbols skipped)")
        return gate_exit

    print("=" * 74)
    print(f"ORPHAN-PREMISE SCANNER — {st['findings_total']} findings "
          f"(ADVISORY: 'currently unsuppliable', not 'vacuous')")
    print(f"  {st['files_scanned']} files / {st['declarations_parsed']} decls "
          f"/ {st['theorems_with_premises']} theorems with premises / "
          f"{st['suppressed_declarations']} suppressed")
    print(f"  in-repo definition sites {st['definition_sites']} · "
          f"external heads skipped "
          f"{report['skipped_external']['distinct_symbols']} distinct / "
          f"{report['skipped_external']['total_occurrences']} uses")
    for tier in sorted(st["by_tier"], key=lambda t: TIER_ORDER[t]):
        print(f"  {tier:<34s} {st['by_tier'][tier]}")
    print("=" * 74)
    shown = report["findings"][:args.limit]
    for f in shown:
        db = f["sorry_db_status"] or "-"
        print(f"\n[{f['severity'].upper():<13s}] {f['tier']}")
        print(f"  {f['file']}:{f['line']}  {f['name']}")
        print(f"  proof: {f['proof_state']}  sorry-db: {db}  "
              f"in-repo premises: {f['premises_in_repo']}")
        for p in f["premise_detail"]:
            if p["state"] == "supplied":
                continue
            print(f"    - {p['state']:<24s} {p['symbol']}  "
                  f"({p['defined_kind']} @ {p['defined_at']}, "
                  f"{p['producer_count']} producers)")
    if len(report["findings"]) > len(shown):
        print(f"\n  … {len(report['findings']) - len(shown)} more "
              f"(use --json for all)")
    if report["orphan_symbols"]:
        print("\nMOST-CONSUMED ORPHAN SYMBOLS:")
        for s in report["orphan_symbols"][:15]:
            print(f"  {s['consumer_count']:>3d} consumers  {s['state']:<24s} "
                  f"{s['symbol']}  ({s['defined_kind']} @ {s['defined_at']})")
    if not report["findings"]:
        print("\n  Clean: every in-repo premise has at least one producer.")
    print()
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
