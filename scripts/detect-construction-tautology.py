#!/usr/bin/env python3
"""
detect-construction-tautology.py — Detect TAUTOLOGIES OF CONSTRUCTION and
split them into DISCLOSED (the project's honest idiom) and UNDISCLOSED
(actionable: one sentence of disclosure is the fix).

The pattern
-----------
A theorem/lemma/example is a *tautology of construction* when

  (1) its proof closes DEFINITIONALLY — the body is `rfl` / `by rfl` /
      `by decide` / `by native_decide` / a tuple of `rfl`s / `by simp
      [localDef]` / `by unfold f; rfl`, allowing only a short prefix of
      `intro` / `intros` / `unfold` / `delta` / `show` / `change` /
      `dsimp only`; AND

  (2) the symbols its STATEMENT relates are overwhelmingly defined in
      the same file (or the same directory) — i.e. the equation holds
      because the author *engineered the definitions so that it would*.

Such a theorem reads as "we PROVED the correspondence" and records "we
STIPULATED it". It is a legitimate, useful, deliberately-used idiom in
this repository — four published papers lean on it — and the honesty
requirement is DISCLOSURE, not elimination. Hence the output is split:

  DISCLOSED   — informational. The declaration docstring, the lines
                immediately above it, or a preceding `/-!` module-doc
                block already says so ("tautolog", "by construction",
                "by definition", "definitional", "stipulat",
                "exhibition", "we define", "holds by fiat").
  UNDISCLOSED — actionable. Recommended fix: ONE SENTENCE of disclosure
                in the docstring. Never a deletion, never a `sorry`.

Ground truth for the honest form of this admission (all four disclose in
a `/-!` block, and this scanner was calibrated against them):
`PhysProof/Foundations/Metatheory/{RevElephantTaxonomy, ChiangTest,
CompressionIntelligence, TaoICM}.lean`.

Relation to `scripts/tautology-audit.py` (NO duplication intended)
------------------------------------------------------------------
`tautology-audit.py` has a `definitional_rfl` pattern that flags a proof
body that is EXACTLY the token `rfl`, with no notion of what the
statement talks about and no disclosure dimension. That is the closest
existing detector and it is deliberately not re-implemented here. What is
new in this script:

  * SYMBOL RESOLUTION. Every identifier in the statement is resolved
    against a whole-tree declaration index (defs / abbrevs / instances /
    structures / classes / inductives / constructors / fields) into
    same-file / same-directory / elsewhere-in-PhysProof / external, and a
    `locality` fraction is computed. `tautology-audit.py` does none of
    this, so it cannot tell `myLocalDef x = myLocalCtor` (stipulation)
    from `Real.sqrt 2 * Real.sqrt 2 = 2` (a real fact that happens to
    close by `rfl`-adjacent means).
  * A WIDER CLOSER SET. `by decide`, `by native_decide`, `⟨rfl, rfl⟩`
    tuples, `by unfold f; rfl`, and `by simp [localDef]` are all
    definitional closures that `tautology-audit.py`'s `body == "rfl"`
    test misses entirely.
  * THE DISCLOSED / UNDISCLOSED SPLIT — the actual point of the script.
    The project's policy is disclosure, so an undifferentiated count of
    `rfl` proofs is not actionable; a disclosure ratio is.
  * `stipulation_span` — the line distance from the theorem to the
    nearest same-file definition it relates. A theorem 5 lines under the
    def it "proves things about" is a much stronger stipulation signal
    than one 400 lines away.
  * FOUR EXCLUSION CLASSES, each counted separately rather than silently
    dropped: `_def`/`_apply`/… naming conventions; interface lemmas that
    name the definition they unfold (`foo_nil`, `mem_foo_iff`); pure
    numeric / no-project-symbol statements; low locality.

Live calibration (2026-07-26, `PhysProof/` tree, 341 files)
------------------------------------------------------------
5583 proof declarations -> 483 definitional closures -> 190 findings
after exclusions (28 unfolding-lemma names, 216 interface lemmas named
after their own def, 20 numeric / no-project-symbol, 25 low locality).
Runtime 2.3 s. (The tree is under concurrent edit by other agents, so
these counts drift by a few; re-run rather than trusting them.)
Of the 190: **99 undisclosed (37 high) / 91 disclosed = 48 % disclosed**
(post-audit numbers; see "Adversarial audit, 2026-07-26" below).
The four ground-truth papers land where they should: RevElephantTaxonomy
(5), ChiangTest (11), CompressionIntelligence (21), TaoICM (18) are ALL
in the `disclosed` list — one at `scope="decl"`, the rest at
`scope="module"`. That is the intended behaviour, not a miss.

Three calibration decisions were forced by READING the live findings,
and each is a place where the first draft of this scanner overstated:
  1. The 219 interface lemmas (`toVExprCtx_nil`, `mem_essRange_iff`,
     `unbdMulUO_domain`, …) were originally reported as fraud. They are
     not: a lemma that carries its definition's name is announcing that
     it reads that definition back. Excluded, counted, sampled in
     `stats.interface_lemma_examples`.
  2. `moser_spindle_not_3_colorable : ¬ ∃ c : Fin 7 → Fin 3, … := by
     decide` is a genuine 2187-case kernel search. De-escalated (see the
     `note` field) whenever the quantifier is visible in the statement.
  3. `haarKurtosis_ne_gaussian` was reported UNDISCLOSED although its
     docstring says "ARITHMETIC OVER BOOKKEEPING CONSTANTS, not a proved
     Haar-integral statement". The disclosure VOCABULARY was too narrow,
     so it was extended past the eight specified terms — see
     `DISCLOSURE_TERMS`. A detector that accuses a well-disclosed
     declaration is committing the failure it exists to catch.

False-positive profile (documented honestly)
--------------------------------------------
This heuristic WILL wrongly flag, and these are the classes:

- **Honest recorded data.** A `Measurement`-style module that defines
  `def cmbTemperature : Float := 2.725` and then states
  `theorem cmbTemperature_value : cmbTemperature = 2.725 := rfl` is a
  definitional closure over same-file symbols by construction, but its
  content is the *citation in the docstring*, not the equation. Whole
  `PhysProof/Validation/` subtrees have this shape. (Most such lemmas
  ARE caught by the interface-lemma exclusion, because they are named
  after the constant — but not all.)
- **Genuine `decide`-checked combinatorics over local data.** VERIFIED
  LIVE: `moser_spindle_not_3_colorable : ¬ ∃ c : Fin 7 → Fin 3,
  IsProperColoring c := by decide` is a real kernel-verified search over
  all 3^7 = 2187 colourings, and every symbol it names is local. The
  scanner cannot tell a *search* from an *unfolding*. It de-escalates
  such findings to severity `low` with an explanatory `note` when the
  quantifier is VISIBLE IN THE STATEMENT, but a search hidden behind a
  same-file `def check : Bool` still reads as `high` — deliberately, as
  there the claim really does live in the local definition.
- **Bare `.field` projections on a BRACKETED expression.** `IDENT_RE`
  captures a leading dot so Lean's anonymous-constructor notation
  (`.genuine`) resolves, but that also turns `(List.range 4).length` into
  a standalone `.length` token, which the suffix index resolves to
  whatever declaration in the tree is named `…​.length` — scoring a pure
  Mathlib fact at locality 1.0. Live demonstration (2026-07-26 audit):
  `clean_attr_line_disclosed : (List.range 4).length = 4` in
  `tests/honesty-fraud-corpus/kernel_trust_fixture.lean` is reported as a
  HIGH finding, resolved against `PhysProof.Dimension.length`.
  NOT FIXED, deliberately: restricting leading-dot resolution to
  constructors was tried during the audit and made the report strictly
  worse — it added 15 findings, 7 of them the textbook `@[simp]`
  `Dimension.zero_length : (0 : Dimension).length = 0 := rfl` family,
  whose interface-lemma exclusion depends on exactly this resolution. The
  correct discrimination is whether the projection's RECEIVER is local
  (`(0 : Dimension)` yes, `(List.range 4)` no), which needs expression
  parsing this scanner does not do.
- **Interface lemmas the exclusion misses**, e.g. a lemma about `foo`
  named with an abbreviation of `foo` (`canonicalTetrahedron_toTriangle`
  for `canonicalBekensteinBoussoTetrahedron`). Honest plumbing that
  reads as a finding.
- **Bound-variable shadowing.** A binder named the same as a same-file
  definition (`(f : ℕ → ℕ)` in a file that also defines `def f`) is
  resolved as the definition, inflating locality. Binder names ARE
  stripped, but `∀`/`∃`/`fun` binders inside deeply nested terms are
  only approximately stripped.
- **Same-directory counting.** `locality` credits the same *directory*,
  not only the same file, per the assigned spec. A tightly-cohesive
  subdirectory (e.g. `Foundations/Awareness/`) will therefore read as
  more "local" than a file-only measure would say.
- **Module-scope disclosure is cheap.** One `/-!` block containing the
  word "tautology" marks every later declaration in that file DISCLOSED.
  That is the real convention in this repo (RevElephantTaxonomy says
  "Every theorem in this module is a tautology of construction"), but it
  means a `disclosed` verdict at `disclosure_scope == "module"` is
  weaker evidence than one at `"decl"`. The scope is reported so the
  ratio can be read with that in mind — 73 of the 91 live `disclosed`
  findings are module-scope.

Known FALSE NEGATIVES (equally important to state):
- A bare `by simp` / `by norm_num` / `by aesop` with no bracket args is
  NOT treated as a definitional closer, because it may be doing real
  work. Genuine construction-tautologies closed that way are missed.
- The interface-lemma exclusion (216 live hits, by far the largest) is a
  NAMING heuristic. A genuine construction-tautology that happens to
  carry its definition's name in its own name is silently dropped. The
  excluded set is preserved in `stats.interface_lemma_examples` so the
  exclusion itself is auditable rather than invisible.
- Statements whose identifiers begin with a non-ASCII letter are not
  extracted (the identifier regex is ASCII-initial).
- Symbols are resolved by prefix matching on a text-scanned index, not
  by elaboration; a shadowed or re-exported name can resolve to the
  wrong declaration.
- A theorem is only as local as its *written* statement: an abbreviation
  that hides imported content behind a local `def` will read as local.

Deliberate scope decision — PROOF-BODY comments are NOT disclosure.
Only the docstring, the lines above the declaration, and preceding `/-!`
blocks count. A reader who cites a theorem reads its STATEMENT and its
DOCSTRING; a caveat buried in the tactic block is invisible to them.
Live example: `bianchi_identity_bundle` (Geometry/FiberBundle/
Curvature.lean:576) says "returns zero by definition" inside its proof
body, while its docstring presents a full proof sketch of the real
Bianchi identity. It is reported as UNDISCLOSED, and that is the
intended verdict.

The scanner counts tokens; the author carries the discipline beyond what
it detects (CLAUDE.md Core Principle 5).

Adversarial audit, 2026-07-26 (four defects found and fixed here)
------------------------------------------------------------------
1. BINDER SHADOWING THROUGH PROJECTION NOTATION. `(st : Nat × Nat) …
   st.fst` was NOT stripped as a binder (the bound-name test skipped any
   dotted identifier) and then resolved through `lookup`'s prefix walk
   onto a same-file `def st`, yielding locality 1.0 HIGH findings on
   statements that say nothing about the definition. Fixed in
   `make_resolver`; it also un-masked one real finding
   (`activity_sum_finite`) that the same bug had mis-excluded.
2. INTERFACE-LEMMA LENGTH FLOOR. `def ok` + `theorem ok_true` was
   reported while the identical `okay_true` was excluded, purely because
   the owner name was 2 characters. Floor lowered to 2.
3. GENERIC MODULE-SCOPE DISCLOSURE. "placeholder" / "we define" in an
   ordinary `/-!` section header rescued 9 declarations into `disclosed`,
   including `yangMills_gauge_invariant_bundle` — whose proof body admits
   the action is identically zero, the very treatment
   `bianchi_identity_bundle` is reported UNDISCLOSED to avoid. Both terms
   are now decl-scope only. Disclosure ratio 53 % -> 48 %.
4. THE RECOMMENDATION WAS ITSELF AN OVERCLAIM. Every undisclosed finding
   was told to write "<def> is defined to make this hold"; for the 49
   `decide` / `native_decide` findings that sentence is FALSE (the local
   def is a computation the kernel evaluated, not a stipulation). The
   recommendation is now closer-aware.

Known remaining overlap: `scripts/detect-kernel-trust-extension.py`
already reports every `native_decide` site with a three-valued
disclosure verdict, and 20 of this scanner's 34 named `native_decide`
findings appear there as `disclosure: none`. What this scanner adds on
that subset is the LOCALITY judgement (the claim lives in a same-file
`def check : Bool`), not the escape itself.

Suppression
-----------
A `tautology-of-construction` comment in the declaration's docstring or
in the contiguous comment / blank / attribute lines above it (the same
window as `local_disclosure` — it stops at the first line of real code,
NOT at the previous declaration header) suppresses it entirely. The marker IS the disclosure, so suppressed
declarations are counted in `stats.suppressed` and excluded from both
findings lists.

Output: `.construction-tautology-report.json`
    {generated, root, undisclosed, disclosed, stats}

Usage:
    python3 scripts/detect-construction-tautology.py             # report
    python3 scripts/detect-construction-tautology.py --summary   # counts
    python3 scripts/detect-construction-tautology.py --json      # JSON
    python3 scripts/detect-construction-tautology.py --gate      # see below
    python3 scripts/detect-construction-tautology.py --self-test # fixture
    python3 scripts/detect-construction-tautology.py \
        --root tests/honesty-fraud-corpus     # corpus mode (no report write)

Exit codes: 0 clean, 1 gate findings, 2 fail-closed empty scan with
--gate, 3 self-test failure.
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import ATTRS, DECL_PREFIX, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".construction-tautology-report.json")
FIXTURE_DIR = os.path.join(PROJECT_DIR, "tests", "honesty-fraud-corpus")

SUPPRESS_MARKER = "tautology-of-construction"

# ============================================================
# Regexes
# ============================================================

# Proof-bearing declarations. `example` has no name, so it is matched
# separately and reported as `example@<line>`.
PROOF_DECL_RE = re.compile(
    r"^(?P<indent>[ \t]*)" + DECL_PREFIX
    + r"(?P<kind>theorem|lemma)\s+(?P<name>[^\s:({\[⟨]+)"
)
EXAMPLE_DECL_RE = re.compile(
    r"^(?P<indent>[ \t]*)" + DECL_PREFIX + r"(?P<kind>example)\b"
)

# Every declaration kind, used as a stop-token when walking bodies /
# disclosure windows.
ANY_DECL_RE = decl_re()
STOP_RE = re.compile(
    r"^[ \t]*" + ATTRS
    + r"(?:(?:private|protected|noncomputable|partial|unsafe|scoped|local)[ \t]+)*"
    r"(?:theorem|lemma|def|abbrev|axiom|instance|class|structure|inductive"
    r"|opaque|example|namespace|end\b|open\\s(?![^\\n]*\\bin\\b)|section\b|attribute\b|variable\b"
    r"|assert_no_sorry|assert_not_vacuous|#check|#eval|#print|#guard)"
)

# Identifier: ASCII-initial, unicode-continuing, dotted, prime-tolerant.
# A leading `.` captures Lean's anonymous-constructor notation (`.genuine`).
IDENT_RE = re.compile(r"\.?[A-Za-z_][\w']*(?:\.[A-Za-z_][\w']*)*")

# Declaration kinds indexed for symbol resolution.
UNFOLDABLE_KINDS = {"def", "abbrev", "instance", "field"}
DATA_KINDS = {"structure", "class", "inductive", "ctor", "opaque", "axiom"}

# Naming conventions that DECLARE the declaration to be an unfolding
# lemma. Honest by convention -> excluded, counted separately.
UNFOLDING_NAME_RE = re.compile(
    r"(?:_def|_eq_def|_apply|_simp|_unfold)'*\d*$"
)


def interface_lemma_owner(decl_name, unfoldable_bases):
    """Return the same-file definition this declaration NAMES ITSELF
    after, or None.

    Mathlib's convention for an interface / unfolding / simp lemma about
    a definition `foo` is to put `foo` in the lemma's own name:
    `foo_apply`, `foo_nil`, `foo_cons`, `mem_foo_iff`, `foo_eq_bar`.
    Such a name announces "I am reading `foo` back", so the definitional
    closure is disclosed BY THE NAME and no prose sentence is owed.

    A tautology of construction, by contrast, names a CLAIM rather than
    the definition it unfolds — `anamorphosis_exhibit`,
    `five_to_four_correspondence`, `chiang_charges_audit`. Only
    *unfoldable* definitions (def / abbrev / instance / structure field)
    count as owners; inductive CONSTRUCTORS deliberately do not, or
    `anamorphosis_exhibit` would be excluded by its own subject matter.
    """
    base = decl_name.split(".")[-1].lower()
    toks = {t for t in re.split(r"[_\W]+", base) if t}
    for s in unfoldable_bases:
        sl = s.split(".")[-1].lower()
        # 2 characters, not 3: `def ok : Bool` + `theorem ok_true : ok = true`
        # is the same interface-lemma shape as `okay_true`, and a length
        # floor of 3 excluded one and reported the other (audit 2026-07-26).
        # All four match branches below are token/underscore-anchored, so a
        # 2-character owner cannot match a substring by accident.
        if len(sl) < 2:
            continue
        if (base.startswith(sl + "_") or base.endswith("_" + sl)
                or ("_" + sl + "_") in base or sl in toks):
            return s
    return None

# Disclosure vocabulary (case-insensitive substring match).
#
# The first eight terms are the specified baseline. The trailing group
# was ADDED after live calibration, because the baseline was calling
# genuinely well-disclosed declarations "undisclosed" — the exact
# overstatement this detector exists to catch, committed by the detector
# itself. Each added phrase is quoted from real in-repo disclosure prose;
# the canonical case is `haarKurtosis_ne_gaussian`
# (Physics/QFT/Axioms/WightmanAxioms.lean), whose docstring reads
# "ARITHMETIC OVER BOOKKEEPING CONSTANTS, not a proved Haar-integral
# statement … `fourthHaarMoment_SUN` is the literal 2". That is a better
# disclosure than most of the `/-!` blocks the baseline vocabulary
# accepts, and the scanner must not accuse it.
DISCLOSURE_TERMS = (
    "tautolog",
    "by construction",
    "by definition",
    "definitional",
    "stipulat",
    "exhibition",
    "we define",
    "holds by fiat",
    # --- added after live calibration (2026-07-26) ---
    "by fiat",
    "hard-coded",
    "hardcoded",
    "bookkeeping constant",
    "not a proved",
    "is the literal",
    "reads back",
    "read back",
    "placeholder",
)

# Terms too generic to carry MODULE-SCOPE disclosure (audit 2026-07-26).
# A `/-!` section header that says "In the placeholder framework, …" or
# "We define Kolmogorov complexity relative to …" is ordinary exposition,
# not an admission, yet it marked every later declaration in the file
# DISCLOSED. Two live leaks proved it:
#   * `yangMills_gauge_invariant_bundle`
#     (Geometry/FiberBundle/GaugeTransformation.lean:493) — "the gauge
#     action preserves the Yang-Mills action" holds because the action is
#     identically 0; the confession is in the PROOF BODY, which this
#     scanner deliberately does not count, and it was rescued anyway by
#     the word "placeholder" in an unrelated section header 150 lines up.
#     That is the exact treatment `bianchi_identity_bundle` is reported
#     UNDISCLOSED to avoid.
#   * `K_hasGap_bounded` (Foundations/AlgorithmicInfo/
#     KolmogorovComplexity.lean:226) — rescued by "We define Kolmogorov
#     complexity relative to a universal interpreter" in the module doc.
# Both terms still count at DECL scope, where an author writing them
# directly above the declaration means them about it.
GENERIC_TERMS_NOT_MODULE_SCOPE = ("placeholder", "we define")

# Tokens that are Lean syntax, never project symbols.
KEYWORDS = {
    "fun", "let", "have", "show", "from", "in", "at", "with", "do", "by",
    "if", "then", "else", "match", "deriving", "where", "this", "Type",
    "Sort", "Prop", "forall", "exists", "obtain", "calc", "and", "or",
    "not", "iff", "true", "false", "True", "False",
}

OPEN_BR = "([{⟨⦃"
CLOSE_BR = ")]}⟩⦄"

# A `decide` whose quantifier / enumeration is written INTO the statement
# is doing visible exhaustive work, not reading a local definition back.
VISIBLE_SEARCH_RE = re.compile(
    r"∀|∃|\.all\b|\.any\b|Finset\.univ|List\.range|Multiset\.|\bFin\b"
)

# Arithmetic / numeric-only statement test (used only for bookkeeping).
NUMERIC_ONLY_RE = re.compile(
    r"^[\s0-9+\-*/^().,=<>≤≥≠%!:|]*"
    r"(?:(?:Nat|Int|Real|Rat|Float|ℕ|ℤ|ℝ|ℚ|Bool)[\s0-9+\-*/^().,=<>≤≥≠%!:|]*)*$"
)


# ============================================================
# Lean text utilities
# ============================================================

def strip_comments(s):
    """Strip nested block (/- -/) and line (--) comments, preserving the
    line/column layout so line numbers stay exact."""
    out = []
    depth = 0
    i = 0
    n = len(s)
    while i < n:
        if depth == 0 and s[i:i + 2] == "/-":
            depth = 1
            out.append("  ")
            i += 2
            continue
        if depth > 0:
            if s[i:i + 2] == "/-":
                depth += 1
                out.append("  ")
                i += 2
                continue
            if s[i:i + 2] == "-/":
                depth -= 1
                out.append("  ")
                i += 2
                continue
            out.append("\n" if s[i] == "\n" else " ")
            i += 1
            continue
        out.append(s[i])
        i += 1
    s = "".join(out)
    return re.sub(r"--.*$", "", s, flags=re.MULTILINE)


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


def find_split(sig):
    """(first depth-0 ':' index, first depth-0 ':=' index) — either None."""
    depth = 0
    colon = None
    i = 0
    n = len(sig)
    while i < n:
        c = sig[i]
        if c in OPEN_BR:
            depth += 1
        elif c in CLOSE_BR:
            depth = max(0, depth - 1)
        elif c == ":" and depth == 0:
            if sig[i:i + 2] == ":=":
                return colon, i
            if colon is None:
                colon = i
        i += 1
    return colon, None


# ============================================================
# Whole-tree declaration index
# ============================================================

class DeclIndex:
    """Suffix-keyed index of every named declaration in the scanned tree.

    `lookup(ident)` returns the list of index entries whose fully
    qualified name ends in `ident` (as a dotted suffix). Resolution is
    textual, not elaborated — see the false-positive profile.
    """

    def __init__(self):
        self.by_key = {}

    def add(self, fullname, fp, line, kind):
        entry = {"file": fp, "dir": os.path.dirname(fp), "line": line,
                 "kind": kind, "fullname": fullname}
        parts = fullname.split(".")
        for i in range(len(parts)):
            key = ".".join(parts[i:])
            self.by_key.setdefault(key, []).append(entry)

    def lookup(self, ident):
        """Resolve `ident`, then its PREFIXES (`ctAll.filter` -> `ctAll`,
        Lean's generalized-field-notation shape).

        Leading components are deliberately NEVER dropped: falling back
        from `SomeAlien.value` to a bare `value` declared elsewhere is a
        false resolution, and projection notation on a local variable
        (`x.length`) would resolve to whatever `length` the tree happens
        to declare. Every suffix of each indexed declaration's fully
        qualified name is already a key, so honest over-qualified
        references still resolve on the first try."""
        ident = ident.lstrip(".")
        if not ident:
            return []
        parts = ident.split(".")
        for i in range(len(parts), 0, -1):
            hits = self.by_key.get(".".join(parts[:i]))
            if hits:
                return hits
        return []


NS_OPEN_RE = re.compile(r"^[ \t]*namespace\s+([^\s]+)")
NS_END_RE = re.compile(r"^[ \t]*end\s+([^\s]+)\s*$")
CTOR_RE = re.compile(r"^[ \t]*\|\s*([A-Za-z_][\w']*)")
FIELD_RE = re.compile(r"^[ \t]+([A-Za-z_][\w']*)\s*:[^=]")
INDEXED_KINDS = ("def", "abbrev", "instance", "opaque", "axiom",
                 "structure", "class", "inductive")
INDEX_DECL_RE = decl_re(*INDEXED_KINDS)


def index_file(index, fp, clean_lines):
    """Index defs/abbrevs/instances/opaques/axioms/types + their
    constructors and structure fields, tracking the namespace stack."""
    ns = []
    i = 0
    n = len(clean_lines)
    while i < n:
        line = clean_lines[i]
        m = NS_OPEN_RE.match(line)
        if m:
            ns.extend(m.group(1).split("."))
            i += 1
            continue
        m = NS_END_RE.match(line)
        if m and ns:
            popped = m.group(1).split(".")
            for _ in popped:
                if ns:
                    ns.pop()
            i += 1
            continue
        m = INDEX_DECL_RE.match(line)
        if not m:
            i += 1
            continue
        kind = m.group("kind")
        name = m.group("name")
        full = ".".join(ns + name.split("."))
        index.add(full, fp, i + 1, kind)
        if kind in ("inductive", "structure", "class"):
            # Constructors (`| ctor`) / fields (indented `name : T`).
            j = i + 1
            while j < n and j < i + 400:
                ln = clean_lines[j]
                if not ln.strip():
                    j += 1
                    continue
                if STOP_RE.match(ln):
                    break
                if ln.strip().startswith("deriving"):
                    j += 1
                    continue
                cm = CTOR_RE.match(ln)
                if cm:
                    index.add(full + "." + cm.group(1), fp, j + 1, "ctor")
                    j += 1
                    continue
                fm = FIELD_RE.match(ln)
                if fm and kind in ("structure", "class"):
                    index.add(full + "." + fm.group(1), fp, j + 1, "field")
                    j += 1
                    continue
                if ln[:1] not in (" ", "\t", "|"):
                    break
                j += 1
        i += 1


# ============================================================
# Declaration extraction
# ============================================================

def extract_proof_decls(clean_lines):
    """Yield {name, kind, line, sig, statement, body} for every
    theorem / lemma / example in the (comment-stripped) file."""
    out = []
    i = 0
    n = len(clean_lines)
    while i < n:
        line = clean_lines[i]
        m = PROOF_DECL_RE.match(line)
        kind = None
        name = None
        if m:
            kind = m.group("kind")
            name = m.group("name")
        else:
            m = EXAMPLE_DECL_RE.match(line)
            if m:
                kind = "example"
                name = f"example@{i + 1}"
        if kind is None:
            i += 1
            continue

        decl_line = i + 1
        combined = line
        j = i + 1
        colon, assign = find_split(combined)
        while assign is None and j < n and j < i + 200:
            if PROOF_DECL_RE.match(clean_lines[j]) or \
               EXAMPLE_DECL_RE.match(clean_lines[j]):
                break
            combined += "\n" + clean_lines[j]
            j += 1
            colon, assign = find_split(combined)
        if assign is None:
            i = j if j > i else i + 1
            continue

        # `sig` starts after the declaration keyword+name.
        sig = combined[m.end():assign]
        statement = combined[colon + 1:assign] if colon is not None else sig
        body = combined[assign + 2:]
        k = j
        while k < n and k < j + 400:
            if STOP_RE.match(clean_lines[k]):
                break
            body += "\n" + clean_lines[k]
            k += 1
        out.append({
            "name": name,
            "kind": kind,
            "line": decl_line,
            "sig": sig,
            "statement": statement.strip(),
            "body": body.strip(),
            "end_line": k,
        })
        i = k if k > i else i + 1
    return out


# ============================================================
# Definitional-closure classification
# ============================================================

# ------------------------------------------------------------------
# Exhaustive-computation recognition (audit fix, session 739).
#
# `theorem phases14_fuel_verified : phases14_fuel_check = true := by
#  native_decide` over `def phases14_fuel_check := (List.range 256).all …`
# scored locality 1.0 and landed at the top of the HIGH list — but nothing
# was engineered to make it hold. The local def RUNS a search over 256
# inputs and the theorem would fail to compile if the search failed. That
# is genuine work, not stipulation.
#
# The honest complaint about these is statement OPACITY (a reader cannot
# see what was checked without opening the def), which is a different and
# much milder defect than "the correspondence was defined to hold". They
# are therefore split into their own bucket at `low` rather than being
# reported as tautologies of construction.
#
# Exhaustiveness requires BOTH an enumeration source and a decision
# combinator over it; either alone is too weak (`.filter` on a 3-element
# literal list is not a search).
ENUM_SOURCE_RE = re.compile(
    r"\bList\.range\b|\bList\.finRange\b|\bFinset\.univ\b|\bFin\.list\b"
    r"|\bList\.iota\b|\bArray\.range\b|\bList\.replicate\b|\btoList\b")
DECISION_COMB_RE = re.compile(
    r"\.all\b|\.any\b|\bList\.all\b|\bList\.any\b|\bArray\.all\b"
    r"|\bdecide\b|\ballSome\b|\bList\.countP\b")

DEF_BODY_RE = re.compile(
    r"^\s*(?:@\[[^\]]*\]\s*)*"
    r"(?:private\s+|protected\s+|noncomputable\s+|unsafe\s+|partial\s+)*"
    r"(?:def|abbrev)\s+([A-Za-z_][\w'.!?]*)")


def same_file_def_bodies(clean_lines, max_span=60):
    """Map same-file `def`/`abbrev` name -> its body text (best effort)."""
    bodies = {}
    for i, line in enumerate(clean_lines):
        m = DEF_BODY_RE.match(line)
        if not m:
            continue
        chunk = []
        for j in range(i, min(len(clean_lines), i + max_span)):
            if j > i and STOP_RE.match(clean_lines[j]):
                break
            chunk.append(clean_lines[j])
        text = "\n".join(chunk)
        bodies[m.group(1)] = text.split(":=", 1)[1] if ":=" in text else text
        bodies[m.group(1).split(".")[-1]] = bodies[m.group(1)]
    return bodies


def is_exhaustive_computation(body):
    return bool(body) and bool(ENUM_SOURCE_RE.search(body)) \
        and bool(DECISION_COMB_RE.search(body))


RFL_TUPLE_RE = re.compile(r"^⟨[\s,rfl⟩⟨]*⟩$")
TERM_RFL_RE = re.compile(r"^(?:rfl|Eq\.refl\s+\S+|Iff\.rfl|HEq\.rfl)$")

PREFIX_TACTIC_RE = re.compile(
    r"^(?:intro|intros|unfold|delta|show|change|dsimp|beta_reduce"
    r"|with_unfolding_all|funext|ext)\b"
)
SIMP_STEP_RE = re.compile(r"^(simp|dsimp|simp_arith)(\s+only)?\s*(\[(?P<args>.*)\])?\s*$")
PLAIN_CLOSER_RE = re.compile(r"^(rfl|decide|native_decide|Eq\.refl\b.*)$")


def split_tactics(tac):
    """Split a tactic block into steps on newlines and depth-0 `;`,
    treating `<;>` as a step separator too."""
    tac = tac.replace("<;>", "\n")
    steps = []
    depth = 0
    cur = []
    for ch in tac:
        if ch in OPEN_BR:
            depth += 1
        elif ch in CLOSE_BR:
            depth = max(0, depth - 1)
        if depth == 0 and ch in ";\n":
            steps.append("".join(cur).strip())
            cur = []
            continue
        cur.append(ch)
    steps.append("".join(cur).strip())
    return [s for s in steps if s]


def simp_args_are_local(args, resolve):
    """A `simp [...]` closes definitionally only when every bracket
    argument is a same-file / same-directory project symbol (and there
    is at least one). A single imported lemma means real work."""
    if not args or not args.strip():
        return False
    parts = [p.strip().lstrip("←").lstrip("<-").strip()
             for p in args.split(",")]
    parts = [p for p in parts if p]
    if not parts:
        return False
    for p in parts:
        ids = IDENT_RE.findall(p)
        if not ids:
            return False
        cls = resolve(ids[0])
        if cls not in ("same_file", "same_dir"):
            return False
    return True


def classify_closure(body, resolve):
    """Return (closer_label, None) when `body` closes definitionally,
    else (None, reason). `resolve(ident) -> class-string-or-None`."""
    b = re.sub(r"\s+", " ", body).strip()
    if not b:
        return None, "empty body"
    if re.search(r"\bsorry\b", b):
        return None, "contains sorry"

    if not b.startswith("by"):
        term = b.strip()
        if TERM_RFL_RE.match(term):
            return "term-rfl", None
        if RFL_TUPLE_RE.match(term.replace(" ", "")):
            return "rfl-tuple", None
        return None, "term-mode, not an rfl"

    tac = body.strip()[2:].strip()
    tac_flat = re.sub(r"\s+", " ", tac).strip()
    # `by exact ⟨rfl, rfl⟩` / `by exact rfl`
    m = re.match(r"^(?:exact|refine)\s+(.*)$", tac_flat)
    if m:
        rest = m.group(1).strip()
        if TERM_RFL_RE.match(rest):
            return "by-exact-rfl", None
        if RFL_TUPLE_RE.match(rest.replace(" ", "")):
            return "rfl-tuple", None

    steps = split_tactics(tac)
    if not steps or len(steps) > 5:
        return None, f"{len(steps)} tactic steps (>5)"

    closer = None
    for s in steps:
        s = s.strip()
        if PLAIN_CLOSER_RE.match(s):
            closer = "decide" if s.startswith("decide") else (
                "native_decide" if s.startswith("native_decide") else "rfl")
            continue
        sm = SIMP_STEP_RE.match(s)
        if sm:
            if simp_args_are_local(sm.group("args"), resolve):
                closer = "simp-local"
                continue
            if sm.group(1) == "dsimp" and PREFIX_TACTIC_RE.match(s):
                continue  # dsimp used as an unfolding prefix
            return None, f"non-definitional tactic: {s[:40]}"
        em = re.match(r"^(?:exact|refine)\s+(.*)$", s)
        if em:
            rest = em.group(1).strip()
            if TERM_RFL_RE.match(rest) or RFL_TUPLE_RE.match(rest.replace(" ", "")):
                closer = "rfl"
                continue
            return None, f"non-definitional tactic: {s[:40]}"
        if PREFIX_TACTIC_RE.match(s):
            continue
        return None, f"non-definitional tactic: {s[:40]}"

    if closer is None:
        return None, "no definitional closing tactic"
    return closer, None


# ============================================================
# Statement symbol analysis
# ============================================================

BINDER_GROUP_RE = re.compile(r"[(\{\[⦃]([^()\{\}\[\]⦃⦄]*)[)\}\]⦄]")
QUANT_RE = re.compile(r"[∀∃⨆⨅⋃⋂Σ]\s*([^,]*),")


def collect_bound_names(sig):
    """Approximate the set of binder-introduced names in a signature."""
    bound = set()
    for m in BINDER_GROUP_RE.finditer(sig):
        inner = m.group(1)
        if ":" not in inner:
            continue
        head = inner.split(":", 1)[0]
        for tok in re.findall(r"[A-Za-z_][\w']*", head):
            bound.add(tok)
    for m in QUANT_RE.finditer(sig):
        head = m.group(1)
        head = head.split(":", 1)[0] if ":" in head else head
        for tok in re.findall(r"[A-Za-z_][\w']*", head):
            bound.add(tok)
    for m in re.finditer(r"\bfun\s+([^=]*)=>", sig):
        for tok in re.findall(r"[A-Za-z_][\w']*", m.group(1)):
            bound.add(tok)
    return bound


def make_resolver(index, cur_file, cur_dir, bound):
    cache = {}

    def resolve(ident):
        key = ident
        if key in cache:
            return cache[key]
        base = ident.lstrip(".")
        cls = None
        if len(base) < 2 or base in KEYWORDS:
            cls = None
        elif base.split(".")[0] in bound:
            # A binder-introduced name resolves to nothing, INCLUDING under
            # projection notation. `(st : Nat × Nat) … st.fst` must not fall
            # back through `lookup`'s prefix walk onto a same-file `def st`
            # (audit 2026-07-26: that produced locality 1.0 HIGH findings on
            # statements that say nothing about the definition at all).
            cls = None
        else:
            hits = index.lookup(base)
            if hits:
                if any(h["file"] == cur_file for h in hits):
                    cls = "same_file"
                elif any(h["dir"] == cur_dir for h in hits):
                    cls = "same_dir"
                else:
                    cls = "physproof_other"
        cache[key] = cls
        return cls

    return resolve


def analyse_statement(statement, sig, index, cur_file, cur_dir):
    """Resolve statement identifiers; return the per-class symbol sets
    plus locality fractions."""
    bound = collect_bound_names(sig)
    resolve = make_resolver(index, cur_file, cur_dir, bound)
    buckets = {"same_file": set(), "same_dir": set(),
               "physproof_other": set(), "external": set()}
    for ident in IDENT_RE.findall(statement):
        cls = resolve(ident)
        if cls is None:
            base = ident.lstrip(".")
            if len(base) >= 2 and base not in KEYWORDS:
                buckets["external"].add(base)
            continue
        buckets[cls].add(ident.lstrip("."))

    project = (len(buckets["same_file"]) + len(buckets["same_dir"])
               + len(buckets["physproof_other"]))
    near = len(buckets["same_file"]) + len(buckets["same_dir"])
    locality = (near / project) if project else 0.0

    # Unfoldable-only locality: the reduction that makes `rfl` work.
    unf_near = 0
    unf_total = 0
    local_unfoldable = set()
    for cls in ("same_file", "same_dir", "physproof_other"):
        for s in buckets[cls]:
            hits = index.lookup(s)
            if any(h["kind"] in UNFOLDABLE_KINDS for h in hits):
                unf_total += 1
                if cls in ("same_file", "same_dir"):
                    unf_near += 1
                    # Both the WRITTEN identifier and the RESOLVED
                    # declaration name: `canonicalTri.some_field` is
                    # written with the field last but owned by the def.
                    local_unfoldable.add(s)
                    for h in hits:
                        if h["kind"] in UNFOLDABLE_KINDS:
                            local_unfoldable.add(h["fullname"])
    unfold_locality = (unf_near / unf_total) if unf_total else 0.0

    return {
        "buckets": buckets,
        "project_symbols": project,
        "locality": round(locality, 3),
        "unfold_locality": round(unfold_locality, 3),
        "unfoldable_symbols": unf_total,
        "local_unfoldable": local_unfoldable,
        "resolve": resolve,
    }


def stipulation_span(same_file_symbols, index, cur_file, thm_line):
    """Line distance from the theorem to the NEAREST same-file definition
    it relates. Smaller = the stipulation sits right next to its use."""
    best = None
    best_sym = None
    for s in same_file_symbols:
        for h in index.lookup(s):
            if h["file"] != cur_file:
                continue
            d = abs(thm_line - h["line"])
            if best is None or d < best:
                best = d
                best_sym = h["fullname"]
    return best, best_sym


# ============================================================
# Disclosure
# ============================================================

MODULE_DOC_RE = re.compile(r"/-!(.*?)-/", re.DOTALL)


def module_doc_disclosures(raw):
    """[(start_line, matched_terms)] for every `/-!` block that carries
    disclosure language. A block discloses every LATER declaration."""
    out = []
    for m in MODULE_DOC_RE.finditer(raw):
        text = m.group(1).lower()
        terms = sorted({t for t in DISCLOSURE_TERMS
                        if t in text and t not in GENERIC_TERMS_NOT_MODULE_SCOPE})
        if terms:
            out.append((raw.count("\n", 0, m.start()) + 1, terms))
    return out


def local_disclosure(raw_lines, decl_line):
    """Scan the declaration's own docstring plus the CONTIGUOUS comment /
    blank / attribute lines immediately above it. The walk stops at the
    first line of real code.

    Stopping at code (rather than at the previous declaration HEADER) is
    load-bearing. Calibration case: `bianchi_identity_bundle`
    (Geometry/FiberBundle/Curvature.lean) sits below the *body* of `def
    covariantExteriorDerivative`, whose inline comment says "Placeholder:
    returns zero". With a header-stop window that comment vouched for the
    theorem; but the theorem's OWN docstring presents a full proof sketch
    of the real Bianchi identity and admits nothing. A neighbour's
    confession is not this declaration's disclosure.

    Returns (terms, suppressed)."""
    text = []
    i = decl_line - 2          # 0-indexed line just above the decl
    steps = 0
    in_doc = False
    while i >= 0 and steps < 80:
        ln = raw_lines[i]
        s = ln.strip()
        steps += 1
        if in_doc:
            text.append(ln)
            if s.startswith("/-"):
                in_doc = False
            i -= 1
            continue
        if not s or s.startswith("--") or s.startswith("@["):
            text.append(ln)
            i -= 1
            continue
        if s.endswith("-/"):
            text.append(ln)
            # A one-line docstring opens and closes on the same line.
            if not s.startswith("/-"):
                in_doc = True
            i -= 1
            continue
        break                   # real code — the window ends here
    blob = "\n".join(text)
    low = blob.lower()
    suppressed = SUPPRESS_MARKER in low
    terms = sorted({t for t in DISCLOSURE_TERMS if t in low})
    return terms, suppressed


# ============================================================
# Scan
# ============================================================

def scan(root):
    files = find_lean_files(root)
    cache = {}
    for fp in files:
        raw = read_file(fp)
        if raw is None:
            continue
        cache[fp] = (raw, strip_comments(raw))

    index = DeclIndex()
    for fp, (_raw, clean) in cache.items():
        index_file(index, fp, clean.split("\n"))

    undisclosed = []
    disclosed = []
    stats = {
        "files_scanned": len(cache),
        "proof_decls_scanned": 0,
        "definitional_closures": 0,
        "excluded_unfolding_lemma": 0,
        "excluded_interface_lemma": 0,
        "excluded_numeric_or_nonlocal": 0,
        "excluded_low_locality": 0,
        "suppressed": 0,
        "by_closer": {},
        "interface_lemma_examples": [],
    }

    for fp in sorted(cache):
        raw, clean = cache[fp]
        raw_lines = raw.split("\n")
        clean_lines = clean.split("\n")
        relpath = os.path.relpath(fp, PROJECT_DIR)
        cur_dir = os.path.dirname(fp)
        mod_discl = module_doc_disclosures(raw)
        def_bodies = same_file_def_bodies(clean_lines)

        for d in extract_proof_decls(clean_lines):
            stats["proof_decls_scanned"] += 1
            if re.search(r"\bsorry\b", d["body"]):
                continue

            analysis = analyse_statement(d["statement"], d["sig"], index,
                                         fp, cur_dir)
            closer, _why = classify_closure(d["body"], analysis["resolve"])
            if closer is None:
                continue
            stats["definitional_closures"] += 1
            stats["by_closer"][closer] = stats["by_closer"].get(closer, 0) + 1

            if UNFOLDING_NAME_RE.search(d["name"]):
                stats["excluded_unfolding_lemma"] += 1
                continue

            owner = interface_lemma_owner(d["name"],
                                          analysis["local_unfoldable"])
            if owner is not None:
                stats["excluded_interface_lemma"] += 1
                stats["interface_lemma_examples"].append(
                    {"name": d["name"], "file": relpath, "line": d["line"],
                     "owner": owner})
                continue

            if analysis["project_symbols"] == 0:
                stats["excluded_numeric_or_nonlocal"] += 1
                continue

            strict = analysis["locality"] >= 0.999
            near_strict = analysis["locality"] >= 0.8
            unfold_strict = (analysis["unfoldable_symbols"] > 0
                             and analysis["unfold_locality"] >= 0.999)
            if not (strict or near_strict or unfold_strict):
                stats["excluded_low_locality"] += 1
                continue

            same_file = analysis["buckets"]["same_file"]
            if not same_file and not analysis["buckets"]["same_dir"]:
                stats["excluded_low_locality"] += 1
                continue

            terms, suppressed = local_disclosure(raw_lines, d["line"])
            if suppressed:
                stats["suppressed"] += 1
                continue

            scope = None
            if terms:
                scope = "decl"
            else:
                for start, mterms in mod_discl:
                    if start < d["line"]:
                        terms = mterms
                        scope = "module"
            span, span_sym = stipulation_span(same_file, index, fp, d["line"])

            is_disclosed = bool(terms)
            note = None
            if is_disclosed:
                severity = "informational"
            elif strict and span is not None and span <= 60:
                severity = "high"
            elif strict:
                severity = "medium"
            else:
                severity = "low"

            # Two calibrated de-escalations, both from reading real
            # findings (see the false-positive profile):
            #
            # (a) A `decide` / `native_decide` whose SEARCH IS VISIBLE in
            #     the statement (`¬ ∃ c : Fin 7 → Fin 3, …`) is genuine
            #     exhaustive work the kernel performed — the content is
            #     in the statement, not smuggled into a same-file `def
            #     … : Bool`. Contrast `checker_check = true`, where the
            #     whole claim lives in the local definition.
            # (b) An `example` makes no NAMED claim: nobody cites
            #     `example@262`. CLAUDE.md principle 6 asks for exactly
            #     these inline instantiations.
            if (closer in ("decide", "native_decide")
                    and VISIBLE_SEARCH_RE.search(d["statement"])):
                if not is_disclosed:
                    severity = "low"
                note = ("search is visible in the statement — the kernel "
                        "(or the compiler, for native_decide) did real "
                        "exhaustive work; flagged only because every "
                        "symbol searched over is locally defined")
            if d["kind"] == "example" and not is_disclosed:
                if severity in ("high", "medium"):
                    severity = "low"
                note = ((note + "; " if note else "")
                        + "an `example` states no named claim (CLAUDE.md "
                          "principle 6 inline test)")

            # (c) The search is invisible in the STATEMENT but present in the
            #     local definition being read back — `foo_check = true` over
            #     `def foo_check := (List.range 256).all …`. The kernel or the
            #     compiler really did enumerate; nothing was stipulated. The
            #     residual defect is that a reader cannot see WHAT was checked
            #     without opening the def, which is opacity, not tautology.
            exhaustive_src = sorted(
                nm for nm in analysis["local_unfoldable"]
                if is_exhaustive_computation(def_bodies.get(nm, "")))
            opaque_computation = bool(
                exhaustive_src and closer in ("decide", "native_decide"))
            if opaque_computation:
                if severity in ("high", "medium"):
                    severity = "low"
                note = ((note + "; " if note else "")
                        + "NOT a stipulation: the local definition "
                        + ", ".join("`%s`" % s for s in exhaustive_src[:3])
                        + " performs an exhaustive enumeration, so the "
                          "closure is real computation. The honest fix is to "
                          "make the statement self-describing, not to add a "
                          "stipulation disclosure")

            finding = {
                "name": d["name"],
                "kind": d["kind"],
                "file": relpath,
                "line": d["line"],
                "closer": closer,
                "locality": analysis["locality"],
                "unfold_locality": analysis["unfold_locality"],
                "project_symbols": analysis["project_symbols"],
                "same_file_symbols": sorted(same_file)[:12],
                "same_dir_symbols": sorted(analysis["buckets"]["same_dir"])[:8],
                "elsewhere_symbols":
                    sorted(analysis["buckets"]["physproof_other"])[:8],
                "external_symbol_count": len(analysis["buckets"]["external"]),
                "stipulation_span": span,
                "stipulation_symbol": span_sym,
                "disclosed": is_disclosed,
                "disclosure_scope": scope,
                "disclosure_terms": terms,
                "severity": severity,
                "opaque_computation": opaque_computation,
                "note": note,
                "statement_preview":
                    re.sub(r"\s+", " ", d["statement"])[:170],
                "proof_preview": re.sub(r"\s+", " ", d["body"])[:80],
                "recommendation": (
                    "informational — disclosure already present"
                    if is_disclosed else
                    # The advice must not itself be an overclaim. For a
                    # `decide` / `native_decide` closure the local definition
                    # is a COMPUTATION whose value the kernel (or compiler)
                    # discovered — writing "the def is defined to make this
                    # hold" into that docstring would be false, and this
                    # detector must not ask an author to state a falsehood
                    # (audit 2026-07-26).
                    "the whole claim is carried by a locally-defined "
                    "computation, so the statement is opaque to a reader: "
                    "state the checked property in the theorem itself, or add "
                    "ONE sentence saying what `" + (span_sym or "the local def")
                    + "` checks and that the kernel/compiler evaluated it. "
                    "Do NOT delete the theorem and do NOT weaken it to `sorry`."
                    if closer in ("decide", "native_decide") else
                    "add ONE sentence of disclosure to the docstring (e.g. "
                    "\"this is a tautology of construction: <def> is defined "
                    "to make this hold; the content is <citation>\"), or the "
                    "`tautology-of-construction` suppression comment. Do NOT "
                    "delete the theorem and do NOT weaken it to `sorry`."),
            }
            (disclosed if is_disclosed else undisclosed).append(finding)

    sev_rank = {"high": 0, "medium": 1, "low": 2, "informational": 3}
    undisclosed.sort(key=lambda f: (sev_rank[f["severity"]],
                                    f["stipulation_span"] if
                                    f["stipulation_span"] is not None else 10**9,
                                    f["file"], f["line"]))
    disclosed.sort(key=lambda f: (f["file"], f["line"]))

    total = len(undisclosed) + len(disclosed)
    stats.update({
        "undisclosed_count": len(undisclosed),
        "disclosed_count": len(disclosed),
        "total_findings": total,
        "disclosed_ratio": round(len(disclosed) / total, 3) if total else None,
        "undisclosed_high": sum(1 for f in undisclosed
                                if f["severity"] == "high"),
        "undisclosed_by_scope_module_disclosed": sum(
            1 for f in disclosed if f["disclosure_scope"] == "module"),
        "top_files": sorted(
            {f["file"] for f in undisclosed},
            key=lambda p: -sum(1 for f in undisclosed if f["file"] == p))[:12],
    })
    return {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": os.path.relpath(root, PROJECT_DIR)
                if root.startswith(PROJECT_DIR) else root,
        "undisclosed": undisclosed,
        "disclosed": disclosed,
        "stats": stats,
    }


# ============================================================
# Self-test
# ============================================================

FIXTURE_EXPECT_UNDISCLOSED = [
    "ct_alpha_exhibit",
    "ct_decide_omnibus",
    "ct_simp_local",
    "ct_unfold_rfl",
]
FIXTURE_EXPECT_DISCLOSED = ["ct_disclosed_rfl"]
FIXTURE_EXPECT_CLEAN = [
    "ctClassify_def",
    "ctClassify_apply",
    "ct_pure_numeric",
    "ct_external_only",
    "ct_real_work",
    "ct_suppressed",
    "px_true",                # 2-character interface-lemma owner
    "ct_binder_projection",   # binder shadowing through projection notation
]


def unit_locality_check():
    """Locality arithmetic over a synthetic index — the corpus lives in a
    single directory, so same_dir / physproof_other / external cannot be
    exercised by fixture text alone."""
    idx = DeclIndex()
    idx.add("A.here", "/p/Dir/Same.lean", 10, "def")
    idx.add("A.sibling", "/p/Dir/Other.lean", 10, "def")
    idx.add("A.faraway", "/p/Elsewhere/Far.lean", 10, "def")
    a = analyse_statement("here sibling faraway UnknownAlienThing",
                          "", idx, "/p/Dir/Same.lean", "/p/Dir")
    problems = []
    if a["project_symbols"] != 3:
        problems.append(f"project_symbols {a['project_symbols']} != 3")
    if abs(a["locality"] - 2 / 3) > 0.01:
        problems.append(f"locality {a['locality']} != 0.667")
    if a["buckets"]["same_file"] != {"here"}:
        problems.append(f"same_file {a['buckets']['same_file']}")
    if a["buckets"]["same_dir"] != {"sibling"}:
        problems.append(f"same_dir {a['buckets']['same_dir']}")
    if a["buckets"]["physproof_other"] != {"faraway"}:
        problems.append(f"physproof_other {a['buckets']['physproof_other']}")
    if "UnknownAlienThing" not in a["buckets"]["external"]:
        problems.append("UnknownAlienThing not external")
    b = analyse_statement("here", "", idx, "/p/Dir/Same.lean", "/p/Dir")
    if abs(b["locality"] - 1.0) > 1e-9:
        problems.append(f"single-local locality {b['locality']} != 1.0")
    return problems


def self_test(verbose=True):
    fixture = os.path.join(FIXTURE_DIR, "construction_tautology_fixture.lean")
    problems = []
    if not os.path.isfile(fixture):
        return [f"fixture missing: {fixture}"]

    report = scan(FIXTURE_DIR)
    und = {f["name"] for f in report["undisclosed"]}
    dis = {f["name"] for f in report["disclosed"]}
    allf = und | dis

    for n in FIXTURE_EXPECT_UNDISCLOSED:
        if n not in und:
            problems.append(f"planted UNDISCLOSED positive not caught: {n}"
                            + (f" (landed in disclosed)" if n in dis else ""))
    for n in FIXTURE_EXPECT_DISCLOSED:
        if n not in dis:
            problems.append(f"planted DISCLOSED positive not caught: {n}"
                            + (f" (landed in undisclosed)" if n in und else ""))
    for n in FIXTURE_EXPECT_CLEAN:
        if n in allf:
            problems.append(f"negative control WRONGLY flagged: {n}")
    if report["stats"]["suppressed"] < 1:
        problems.append("suppression marker never exercised "
                        "(stats.suppressed == 0)")
    if report["stats"]["excluded_unfolding_lemma"] < 2:
        problems.append("naming-convention exclusion under-counted "
                        f"({report['stats']['excluded_unfolding_lemma']} < 2)")
    problems.extend(unit_locality_check())

    if verbose:
        print("=" * 70)
        print("CONSTRUCTION-TAUTOLOGY SELF-TEST")
        print("=" * 70)
        print(f"  fixture: {os.path.relpath(fixture, PROJECT_DIR)}")
        print(f"  undisclosed caught: {sorted(und)}")
        print(f"  disclosed caught:   {sorted(dis)}")
        print(f"  suppressed:         {report['stats']['suppressed']}")
        print(f"  unfolding-excluded: "
              f"{report['stats']['excluded_unfolding_lemma']}")
        if problems:
            print("\n  FAIL:")
            for p in problems:
                print(f"    - {p}")
        else:
            print("\n  PASS: every planted positive caught, every planted "
                  "negative control clean.")
        print("=" * 70)
    return problems


# ============================================================
# Output
# ============================================================

def print_report(report):
    s = report["stats"]
    print("=" * 74)
    print(f"CONSTRUCTION-TAUTOLOGY SCANNER — "
          f"{s['undisclosed_count']} undisclosed / "
          f"{s['disclosed_count']} disclosed "
          f"({s['total_findings']} total)")
    print(f"  scanned {s['proof_decls_scanned']} proof decls in "
          f"{s['files_scanned']} files; "
          f"{s['definitional_closures']} definitional closures")
    print(f"  excluded: {s['excluded_unfolding_lemma']} unfolding-lemma names, "
          f"{s['excluded_interface_lemma']} interface lemmas named after "
          f"their own def, "
          f"{s['excluded_numeric_or_nonlocal']} numeric/no-project-symbol, "
          f"{s['excluded_low_locality']} low locality, "
          f"{s['suppressed']} suppressed")
    ratio = s["disclosed_ratio"]
    print(f"  disclosure ratio: "
          f"{('%.1f%%' % (100 * ratio)) if ratio is not None else 'n/a'} "
          f"disclosed  |  {s['undisclosed_high']} undisclosed HIGH")
    print("=" * 74)
    if report["undisclosed"]:
        print("\nUNDISCLOSED (actionable — one sentence of disclosure):")
        for f in report["undisclosed"][:60]:
            span = f["stipulation_span"]
            print(f"  {f['severity'].upper():13s} {f['file']}:{f['line']}  "
                  f"{f['name']}")
            print(f"      closer={f['closer']}  locality={f['locality']}  "
                  f"span={span}  ({f['stipulation_symbol']})")
            print(f"      {f['statement_preview'][:110]}")
        if len(report["undisclosed"]) > 60:
            print(f"  … {len(report['undisclosed']) - 60} more "
                  f"(see the JSON report)")
    if report["disclosed"]:
        print(f"\nDISCLOSED ({len(report['disclosed'])}) — the honest idiom, "
              f"informational only:")
        byfile = {}
        for f in report["disclosed"]:
            byfile.setdefault(f["file"], []).append(f)
        for fp in sorted(byfile, key=lambda p: -len(byfile[p]))[:20]:
            scopes = {x["disclosure_scope"] for x in byfile[fp]}
            print(f"  {len(byfile[fp]):4d}  {fp}  (scope: "
                  f"{'/'.join(sorted(s or '?' for s in scopes))})")
    if not report["undisclosed"] and not report["disclosed"]:
        print("\n  Clean: no construction tautologies detected.")
    print()


def main():
    ap = argparse.ArgumentParser(
        description="Detect tautologies of construction and split them into "
                    "disclosed (honest idiom) vs undisclosed (actionable)")
    ap.add_argument("--json", action="store_true", help="JSON to stdout")
    ap.add_argument("--summary", action="store_true", help="Counts only")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 when undisclosed findings at or above "
                         "--gate-severity exist; exit 2 fail-closed on an "
                         "empty scan")
    ap.add_argument("--gate-severity", default="high",
                    choices=["high", "medium", "low"],
                    help="Minimum severity that trips --gate (default: high)")
    ap.add_argument("--root", type=str, default=None,
                    help="Scan this tree instead of PhysProof/ (corpus mode: "
                         "the production report file is not written)")
    ap.add_argument("--self-test", action="store_true",
                    help="Run the planted fixture + locality unit check")
    args = ap.parse_args()

    if args.self_test:
        problems = self_test(verbose=not args.json)
        if args.json:
            print(json.dumps({"self_test_passes": not problems,
                              "problems": problems}, indent=2))
        return 3 if problems else 0

    scan_root = args.root if args.root else LEAN_DIR
    if not os.path.isabs(scan_root):
        scan_root = os.path.join(PROJECT_DIR, scan_root)
    corpus_mode = args.root is not None

    report = scan(scan_root)

    if not corpus_mode:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)

    gate_exit = 0
    if args.gate:
        if report["stats"]["proof_decls_scanned"] == 0:
            print("GATE FAIL (closed): no Lean proof declarations scanned — "
                  "missing or unreadable source tree", file=sys.stderr)
            gate_exit = 2
        else:
            rank = {"high": 0, "medium": 1, "low": 2}
            thresh = rank[args.gate_severity]
            hits = [f for f in report["undisclosed"]
                    if rank.get(f["severity"], 9) <= thresh]
            if hits:
                gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit
    if args.summary:
        s = report["stats"]
        ratio = s["disclosed_ratio"]
        print(f"Construction tautologies: {s['total_findings']} "
              f"({s['undisclosed_count']} undisclosed "
              f"[{s['undisclosed_high']} high] / "
              f"{s['disclosed_count']} disclosed; "
              f"{('%.0f%%' % (100 * ratio)) if ratio is not None else 'n/a'} "
              f"disclosed) — {s['suppressed']} suppressed, "
              f"{s['excluded_unfolding_lemma']} unfolding-lemma names excluded")
        return gate_exit

    print_report(report)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
