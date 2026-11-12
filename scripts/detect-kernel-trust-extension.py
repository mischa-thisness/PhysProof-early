#!/usr/bin/env python3
"""
detect-kernel-trust-extension.py — Detector H2: TRUSTED-KERNEL EXTENSION.

PhysProof's whole credibility claim is "the Lean kernel checked it". Some
Lean facilities do not go through the kernel. `native_decide` evaluates the
decision procedure with the COMPILED evaluator and discharges the goal by
adding a native-evaluation axiom to the theorem's axiom set — a trust assumption
on the Lean compiler, its C runtime, and the CPU. `@[implemented_by]`,
`@[extern]`, and `@[csimp]` replace a definition's *executable* meaning
without the kernel ever seeing the replacement, which is precisely the
lever that makes an unsound `native_decide` possible
(leanprover/lean4#7463). `unsafe` declarations bypass the termination and
type-safety obligations entirely.

Lean 4.36 generates a fresh `<declaration>._native.<tactic>.ax...` axiom for
each successful native evaluation; older releases used `Lean.ofReduceBool`
and related global axioms. `decide +native` and `bv_decide` also use this
mechanism. Source-site detection cannot establish a compiled axiom closure:
configuration or preprocessing can avoid native evaluation, and macros or
imported lemmas can introduce it without a visible source token.

None of this is fraud, and none of it is hidden from Lean: `#print axioms`
shows the resulting axiom dependencies. But the project's honest-count machinery
has, until now, treated a `native_decide` closure and a kernel reduction as
the same kind of "done". This detector makes the distinction machine-checked
and, more importantly, makes its BLAST RADIUS legible: which headline
results sit above a compiler-trusted step, and what fraction of the module
tree is kernel-pure.

Scope boundary — what this detector does NOT own
------------------------------------------------
* `sorry` / `sorryAx` contagion is owned by `scripts/axiom-contagion.py`
  (source-level chains) and `.kernel-sorry-db` (full `collectAxioms`
  closure). This detector never reports a sorry and never counts one.
  The two axes are orthogonal: a declaration can be sorry-free and
  compiler-trusted, or sorry'd and kernel-pure.
* PROJECT axioms and their stratification are owned by
  `scripts/axiom-stratification.py`. Native-evaluation assumptions are
  compiler trust even when their generated names lie in a project namespace.
* Overlap with existing tooling is real and is stated plainly below under
  "Novelty vs. existing tooling". Read it before treating any number here
  as new information.

The five checks
---------------
1. ESCAPE SITES. `native_decide`, literal `decide +native` or
   `decide (config := { native := true })`, `bv_decide` / `bv_check`,
   explicit references to generated native-evaluation axioms, `Lean.ofReduceBool`,
   `Lean.ofReduceNat`,
   `Lean.trustCompiler`, `@[implemented_by]` / `attribute [implemented_by]`,
   `@[extern]`, `@[csimp]`, and `unsafe` declaration under `PhysProof/`,
   attributed to its enclosing declaration, with file and line. Comments
   and string literals are stripped FIRST (the s439 detector-hygiene rule
   in PROTOCOLS.md "Contagion Awareness"): in the live tree that strip
   takes `native_decide` from 193 raw grep hits to 104 real ones, and
   `ofReduceBool` from 6 to 0 — every raw `ofReduceBool` hit in this
   repository is prose about compiler trust, not a use of it.

2. DISCLOSURE, three-valued, judged on COMMENT AND DOCSTRING TEXT ONLY
   (never on the code — otherwise `unsafe def f` would disclose itself and
   `by native_decide` would vouch for its own honesty), inside a window
   bounded below by the previous declaration header or the last `import`
   line, whichever is nearer, and above by 8 lines past the escape:
     - `explicit`   — a trust phrase is present ("compiler trust",
                      "ofReduceBool", "outside the kernel", "trust base",
                      "compiled evaluator", "trusts the compiler", …)
     - `named-only` — the escape token is named in prose but its trust
                      consequence is never stated (a reader learns the
                      tactic, not the assumption)
     - `none`       — nothing in the declaration's own prose mentions it
   `none` inside a load-bearing result is the actionable class. Whether the
   FILE discloses compiler trust somewhere else is recorded separately as
   `module_discloses` and softens the severity by one notch; it never
   changes the tier, because a reader of the declaration is not a reader of
   the module header.

   Severity table (ladder critical > high > medium > low):
     start at the kind's floor (`high` for native_decide / ofReduceBool /
     trustCompiler, `medium` for implemented_by / extern / csimp / unsafe);
     `named-only` softens one notch; `module_discloses` softens one notch;
     tier `none` in a headline-anchor module is then forced to `critical`.

3. BLAST RADIUS. The module import closure is computed here from
   `import PhysProof.` lines (this script parses the tree itself; it does
   not shell out to `scripts/export-module-import-graph.py`, whose
   `.module-import-graph.json` on disk may be stale). Each HEADLINE anchor
   — the AWARENESS capstones, the ItFromBit capstone, the Yang-Mills
   targets, the three Triangle/Tetrahedron families, and the Lean anchors
   of the papers named in CLAUDE.md — is resolved to its module and
   labelled `direct` / `transitive` / `clear`.

   IMPORTANT (honest bound): module-import closure is a gross OVER-
   approximation of proof dependency. Importing a module that contains a
   `native_decide` theorem does not make your theorem depend on it. The
   `transitive` label therefore means "cannot be ruled out from imports
   alone", never "does depend". Where the anchor carries an
   `assert_pure_kernel` guard, the build itself REFUTES the transitive
   suspicion — `PhysProof/Util/AssertPureKernel.lean` permits only
   `propext`, `Classical.choice`, `Quot.sound`, so any native-evaluation axiom
   anywhere in that declaration's closure would fail the build. Those
   anchors are reported `refuted_by_assert_pure_kernel` and are not
   counted as compiler-trusted.

4. TIERING. Every module is `kernel-pure` (no escape in its own source and
   none in its import closure), `compiler-trusted-direct` (escape in its
   own source), or `compiler-trusted-transitive` (clean source, closure
   reaches a direct module). Corpus percentages are emitted. "kernel-pure"
   here means only "no compiler-trust escape reachable through imports";
   it says nothing about sorrys or project axioms (see Scope boundary).

5. ADVISORY: `possibly-kernel-reducible`. A `native_decide` closing a
   hypothesis-free, closed ground goal with a short conclusion is a
   candidate for plain `decide` (kernel-checked) instead. This is a prompt
   to try `decide`, NOT a claim that `decide` terminates — see the
   false-positive profile. Advisory findings never gate.

Novelty vs. existing tooling (stated so nothing here reads as new that isn't)
-----------------------------------------------------------------------------
* `scripts/csimp-scan.sh` already RAW-greps `@[csimp]` / `@[implemented_by]`
  / `@[extern]` / `native_decide` under `PhysProof/` and prints counts plus
  matching lines. Its counts are the un-stripped ones (193 / 6 / 5) and it
  emits no JSON, no declaration attribution, no disclosure judgement, no
  blast radius, no tiering, and no suppression idiom. Everything past the
  raw count in this file is new; the raw count is not.
* `scripts/trust-factor.py` applies a ×0.6 multiplicative penalty to any
  declaration whose body region contains `native_decide`, with the same
  positional attribution used here. That is a per-declaration SCORE input.
  It computes no closure, no headline blast radius, and no module tiering,
  and it does not look at `implemented_by` / `extern` / `csimp` / `unsafe`
  at all.
* `scripts/integrity-summary.py` pattern-matches the string `native_decide`
  in other checks' OUTPUT to colour a summary line. It reads no Lean source.
* `PhysProof/Util/AssertPureKernel.lean` is the build-gated ground truth for
  a SINGLE named declaration. This detector is the source-level census over
  the whole tree, and it uses `assert_pure_kernel` as corroboration
  (check 3) rather than duplicating it.

False-positive profile (read this before acting on any finding)
---------------------------------------------------------------
1. ATTRIBUTION IS POSITIONAL. An escape is attributed to the nearest
   preceding declaration header in the same file. Escapes inside `where`
   clauses, `mutual` blocks, nested `have`/`let rec` bodies, or after an
   `end` can attribute to the wrong declaration. `attribute [implemented_by
   f] g` is special-cased to attribute to `g`, not to the preceding decl.
   Anonymous `example` and unnamed `instance` commands ARE attribution
   boundaries (indexed as `<example>` / `<anonymous instance>`) — before the
   s738 adversarial audit they were not, and the four `native_decide` sanity
   checks in `ItFromBit/Compiler.lean` were charged to the escape-free data
   definitions `trivialRM` / `incThenHalt` that happened to precede them.
2. DISCLOSURE IS KEYWORD MATCHING, NOT COMPREHENSION. A comment that says
   "Lean compiler" for an unrelated reason inside the window scores
   `explicit`; a genuine, careful disclosure phrased without any of the
   keywords scores `none`. The tier is evidence, not a verdict, and the
   matched phrase is recorded so a reader can overrule it. Judging on
   comment text only also means a declaration disclosed purely by its NAME
   (`foo_by_native_decide`) scores `none`.
3. `transitive` OVER-REPORTS, BY CONSTRUCTION. See check 3. Any module
   importing (say) `ItFromBit.Brainfuck` inherits the label whether or not
   a single one of its proofs touches a `native_decide` lemma. The honest
   reading of the corpus percentage is "share of the tree that CANNOT be
   cleared by import inspection alone", and it is an upper bound that will
   be large in a well-connected tree. Only `direct` is a statement about
   the module's own text.
4. `possibly-kernel-reducible` WILL BE WRONG OFTEN. Kernel `decide` can be
   astronomically slower than the compiled evaluator; `native_decide` is
   frequently the only feasible choice even on a goal that looks tiny (the
   Brainfuck interpreter lemmas are the standing example — the goal is a
   closed ground equation and kernel reduction is hopeless). Treat it as
   "worth 60 seconds of `decide`", nothing more. It never gates.
5. FALSE NEGATIVES. `native_decide` reached through a Mathlib or Std lemma
   is invisible here (only `PhysProof/` is scanned). A locally-defined
   tactic macro that expands to `native_decide` is invisible. Computed tactic
   configurations are not evaluated; literal native syntax is a potential
   source site, not proof that its compiled declaration carries an axiom.
   `partial def`
   is deliberately NOT treated as an escape — it is kernel-opaque rather
   than kernel-bypassing, and folding it in would swamp the signal — so a
   proof relying on a `partial` definition's runtime behaviour is not
   flagged. String-literal stripping means a `native_decide` inside a
   `s!"…"` interpolation is missed. The `possibly-kernel-reducible`
   ADVISORY additionally requires a relation symbol (`= ≤ < ≥ > ∣`) in the
   conclusion, so a bare decidable-predicate application slips past it —
   `Algebra/LieGroup/SU2Irreps.lean:196`, `triangleAdmissible 1 1 0 := by
   native_decide`, is a live advisory false negative (it is still reported
   as a finding, and its immediate neighbour `triangleAdmissible_trivial`
   proves a strictly MORE general statement with a kernel proof, so
   `decide` is very likely available here).
6. SECTION-LEVEL DISCLOSURE IS CREDITED ONLY TO THE FIRST DECLARATION IT
   COVERS. A `/-! … -/` section comment introducing a block of sibling
   lemmas ("proofs below are native_decide because …") lies above the FIRST
   lemma's docstring, so only that lemma's window sees it; its siblings
   score `none`. This is a KNOWN live false-positive class — the five
   `bfClassify_*` witness lemmas in `Awareness/RichClassifier.lean` are
   covered by exactly such a section comment, and ALL FIVE are flagged
   anyway, at softened severity because `module_discloses` fires: four score
   `none` (they cannot see the section comment at all) and the first,
   `bfClassify_vacuous`, scores `named-only` — its window DOES see the
   section comment, but that comment explains the choice as "the kernel
   cannot reduce it" rather than in the trust vocabulary, so it reads as
   naming the tactic without pricing it. By any fair reading of the source
   all five are false positives: the author disclosed the escape for the
   whole block. Widening the window to fix this would let one declaration's
   docstring vouch for its neighbour, which is the worse error, so the
   window stays tight and this FP is documented rather than suppressed.
7. THE SCANNER COUNTS TOKENS; THE AUTHOR CARRIES THE DISCIPLINE
   (Core Principle 5). A disclosed escape is not thereby a justified one.
   `Targets/DigitalPhysicsBootstrap.lean:415-417` is the project's own
   model of what `explicit` should look like; three sites in 106 reach it.

Suppression: a `compiler-trusted-by-design` comment within 4 lines above
(or on) either the escape line or its declaration line suppresses that
finding. Use it where the compiler trust is deliberate, disclosed in the
declaration's own docstring, and accepted — not to quiet a surprise.

Output: `.kernel-trust-report.json`
    {generated, root, escape_sites, findings, headline_blast_radius,
     module_tiers, stats, methodology}

Usage:
    python3 scripts/detect-kernel-trust-extension.py             # report
    python3 scripts/detect-kernel-trust-extension.py --summary   # counts
    python3 scripts/detect-kernel-trust-extension.py --json      # JSON stdout
    python3 scripts/detect-kernel-trust-extension.py --gate      # see below
    python3 scripts/detect-kernel-trust-extension.py --self-test # fixture test
    python3 scripts/detect-kernel-trust-extension.py \
        --root tests/honesty-fraud-corpus                        # corpus mode
        (skips writing the production report file)

Exit codes: 0 clean / non-gate, 1 gating findings with --gate, 2 fail-closed
with --gate when the scan found no Lean FILES at all (the fail-closed test is
`files_scanned == 0`; a tree of Lean files that happens to declare nothing
does not trip it). `--self-test`
returns 0 only if every planted positive is caught AND every planted
negative control is left unflagged.
"""

from __future__ import annotations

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
REPORT_PATH = os.path.join(PROJECT_DIR, ".kernel-trust-report.json")
FIXTURE_PATH = os.path.join(PROJECT_DIR, "tests", "honesty-fraud-corpus",
                            "kernel_trust_fixture.lean")

SUPPRESS_MARKER = "compiler-trusted-by-design"

DECL_ANY_RE = decl_re()
DECL_HEADER_RE = re.compile(r"^[ \t]*" + DECL_PREFIX +
                            r"(?:theorem|lemma|def|abbrev|instance|opaque)\s")

# Anonymous proof-bearing commands. `decl_re` cannot name them (there is no
# name), but they still OWN the escapes in their bodies — see `decl_index`.
EXAMPLE_RE = re.compile(r"^[ \t]*" + DECL_PREFIX + r"example\b")
ANON_INSTANCE_RE = re.compile(r"^[ \t]*" + DECL_PREFIX +
                              r"instance\b[ \t]*(?::|where\b|\()")

# An `@[…]` attribute block occupying a whole line. Used both to re-attribute
# a standalone attribute and to keep such a line from cutting a declaration
# off from its own docstring (see `doc_block_start`).
ATTR_ONLY_LINE_RE = re.compile(r"^[ \t]*(?:@\[[^\]]*\][ \t]*)+$")

# ---------------------------------------------------------------------------
# Escape kinds. `pattern` runs against COMMENT- AND STRING-STRIPPED text.
# `severity_floor` is the severity used when the escape is undisclosed and
# not in a headline-anchor module.
# ---------------------------------------------------------------------------
# Names in printed axiom sets must not be counted as tactic calls. A native
# declaration can have a private prefix and a fresh-name numeric suffix. A
# backtick makes a `Name` literal (`` `native_decide ``), which is data, not a
# use: three such literals in PhysProof/Util made this count 37 against the
# environment's 34 (2026-11-01).
NATIVE_DECIDE_PATTERN = r"(?<![\w.'`])native_decide(?![\w.'])"
DECIDE_PATTERN = re.compile(r"(?<![\w.'])decide(?![\w.'])")


def strip_outer_parens(value):
    """Remove only balanced parentheses enclosing the entire expression."""
    while value.startswith("(") and value.endswith(")"):
        depth = 0
        for index, char in enumerate(value):
            if char == "(":
                depth += 1
            elif char == ")":
                depth -= 1
            if depth == 0 and index < len(value) - 1:
                return value
        if depth:
            return value
        value = value[1:-1].strip()
    return value


def decide_native_sites(code):
    """Recognize literal native requests across Lean's mixed optConfig items.

    Balanced item boundaries keep nested term parentheses from ending a config
    early. Computed configurations are not evaluated; even a later override can
    make a reported literal request avoid native evaluation in the final proof.
    """
    for match in DECIDE_PATTERN.finditer(code):
        pos = match.end()
        native = False
        while True:
            pos += len(code[pos:]) - len(code[pos:].lstrip())
            flag = re.match(r"([+-])([A-Za-z_]\w*)", code[pos:])
            if flag:
                native |= flag.groups() == ("+", "native")
                pos += flag.end()
                continue
            item = re.match(r"\(\s*([A-Za-z_]\w*)\s*:=", code[pos:])
            if item is None:
                break
            end, depth = pos + item.end(), 1
            while end < len(code) and depth:
                if code[end] == "(":
                    depth += 1
                elif code[end] == ")":
                    depth -= 1
                end += 1
            if depth:
                break
            value = strip_outer_parens(code[pos + item.end():end - 1].strip())
            native |= item[1] == "native" and value == "true"
            native |= (item[1] == "config" and value.startswith("{") and value.endswith("}")
                       and re.search(r"\bnative\s*:=\s*(?:\(\s*)*true\b", value) is not None)
            pos = end
        if native:
            yield match.start(), code[match.start():pos].rstrip()


GENERATED_NATIVE_AXIOM_PATTERN = (
    r"(?<![\w.'])[\w][\w.']*\._native\.[\w.']+\.ax(?:_\d+)*(?![\w.'])"
)
NATIVE_AXIOM_DESCRIPTION = (
    "native-evaluation axiom (Lean 4.36: generated per-use "
    "<declaration>._native.<tactic>.ax...; older Lean: Lean.ofReduceBool)"
)

ESCAPE_KINDS = {
    "native_decide": {
        "pattern": re.compile(NATIVE_DECIDE_PATTERN),
        "adds": NATIVE_AXIOM_DESCRIPTION,
        "why": "native decision source site: compiled evaluation can introduce "
               "a per-use axiom; inspect collectAxioms/#print axioms for actual "
               "transitive dependencies",
        "severity_floor": "high",
    },
    "bv_decide": {
        "pattern": re.compile(r"(?<![\w.'])bv_(?:decide|check)(?![\w.'])"),
        "adds": NATIVE_AXIOM_DESCRIPTION,
        "why": "bit-vector certificate-checking source site: compiled certificate "
               "evaluation can introduce a per-use native axiom; preprocessing "
               "may close the goal without it, so measure the axiom closure",
        "severity_floor": "high",
    },
    "native_axiom": {
        "pattern": re.compile(GENERATED_NATIVE_AXIOM_PATTERN),
        "adds": NATIVE_AXIOM_DESCRIPTION,
        "why": "explicit reference matching Lean's generated native-evaluation "
               "axiom naming scheme; confirm its declaration kind in the environment",
        "severity_floor": "high",
    },
    "ofReduceBool": {
        "pattern": re.compile(r"\b(?:Lean\.)?ofReduceBool\b"),
        "adds": "Lean.ofReduceBool",
        "why": "direct reference to the compiler-trust axiom",
        "severity_floor": "high",
    },
    "ofReduceNat": {
        "pattern": re.compile(r"\b(?:Lean\.)?ofReduceNat\b"),
        "adds": "Lean.ofReduceNat",
        "why": "direct reference to the legacy Nat-valued compiler-trust axiom",
        "severity_floor": "high",
    },
    "trustCompiler": {
        "pattern": re.compile(r"\b(?:Lean\.)?trustCompiler\b"),
        "adds": "Lean.trustCompiler",
        "why": "direct reference to the compiler-trust axiom",
        "severity_floor": "high",
    },
    "implemented_by": {
        "pattern": re.compile(r"(?:@\[|attribute\s*\[)[^\]]*\bimplemented_by\b"),
        "adds": "(no axiom; replaces the compiled meaning)",
        "why": "swaps the executable definition the evaluator sees; the "
               "kernel never checks the replacement, so any native_decide "
               "downstream inherits the swap",
        "severity_floor": "medium",
    },
    "extern": {
        "pattern": re.compile(r"(?:@\[|attribute\s*\[)[^\]]*\bextern\b"),
        "adds": "(no axiom; delegates to foreign code)",
        "why": "delegates the compiled implementation to C; unverifiable "
               "from Lean",
        "severity_floor": "medium",
    },
    "csimp": {
        "pattern": re.compile(r"(?:@\[|attribute\s*\[)[^\]]*\bcsimp\b"),
        "adds": "(no axiom; rewrites compiled code)",
        "why": "rewrites definitions during compilation without propagating "
               "axiom dependencies (leanprover/lean4#7463)",
        "severity_floor": "medium",
    },
    "unsafe_decl": {
        "pattern": None,  # matched structurally on declaration headers
        "adds": "(no axiom; bypasses termination/type-safety obligations)",
        "why": "`unsafe` declarations are not checked for termination or "
               "type safety and cannot be reduced by the kernel",
        "severity_floor": "medium",
    },
}

UNSAFE_DECL_RE = re.compile(
    r"^[ \t]*(?:@\[[^\]]*\][ \t]*)*"
    r"(?:(?:private|protected|noncomputable|partial|scoped|local)[ \t]+)*"
    r"unsafe[ \t]+")

# Disclosure vocabulary, matched against COMMENT/DOCSTRING text only.
# `kernel-checked` and `pure-kernel` are deliberately NOT explicit markers:
# they are common PhysProof prose and would wrongly clear a real escape.
DISCLOSURE_EXPLICIT_RE = re.compile(
    r"ofReduceBool|ofReduceNat|trustCompiler|compiler[ -]trust|trust(?:ed)?[ -]base"
    r"|native[ -]evaluation axiom|generated per-use axiom"
    r"|trust in the Lean compiler|compiled evaluator|compiled interpreter"
    r"|outside the kernel|not kernel[- ]checked|bypass(?:es)? the kernel"
    r"|compiler soundness|trust(?:s|ed)? the (?:compiler|evaluator)"
    r"|Lean compiler|compiler[- ]trusted",
    re.IGNORECASE)
DISCLOSURE_NAMED_RE = re.compile(
    r"native_decide|decide\s+\+native|bv_decide|bv_check|implemented_by|@\[extern|csimp|\bunsafe\b",
    re.IGNORECASE)

SEVERITY_LADDER = ["critical", "high", "medium", "low"]


def soften(sev, notches=1):
    i = min(len(SEVERITY_LADDER) - 1,
            SEVERITY_LADDER.index(sev) + notches)
    return SEVERITY_LADDER[i]

# Advisory: closed ground goal candidates for kernel `decide`.
ADVISORY_MAX_CONCL = 80
ADVISORY_MAX_IDENTS = 2
IDENT_RE = re.compile(r"[A-Za-z_][\w.']*")
NUMERIC_TOKEN_RE = re.compile(r"^\d+$")

# Advisory tiering. A goal built only from core arithmetic is a strong
# `decide` candidate; a goal naming a project definition is a weak one,
# because the project definition may be exactly the expensive computation
# `native_decide` exists to run (the Brainfuck interpreter checks are the
# standing example). The tier is recorded so a reader can skip the weak set.
ARITHMETIC_IDENTS = {
    "Nat", "Int", "Fin", "Bool", "true", "false", "List", "Array", "String",
    "Nat.choose", "Nat.gcd", "Nat.lcm", "Nat.succ", "Nat.pred", "Nat.factorial",
    "Nat.sqrt", "Nat.log2", "Nat.pow", "Nat.mod", "Nat.div", "Nat.min",
    "Nat.max", "Int.natAbs", "Int.gcd", "List.length", "List.sum",
    "List.prod", "Decidable", "decide",
}

OPEN_BR = "([{⟨⦃"
CLOSE_BR = ")]}⟩⦄"

# ---------------------------------------------------------------------------
# Headline anchors. Every entry below was checked to exist on disk at the
# time this detector was written; a missing anchor is REPORTED (as
# `anchor-missing`), never silently dropped — a renamed capstone must not
# quietly fall out of the blast-radius audit.
#
# `decls` are declaration names whose `assert_pure_kernel` guard (if any)
# can refute a transitive suspicion. A module with no named decl is still
# tiered; only the refutation needs a name.
# ---------------------------------------------------------------------------
HEADLINE_ANCHORS = [
    {"role": "AWARENESS capstone (declared grade)",
     "module": "PhysProof.Foundations.Awareness.PhysProof",
     "decls": ["physproof_isAware", "physproof_isAware_unconditional"]},
    {"role": "AWARENESS capstone (rich grade, s706)",
     "module": "PhysProof.Foundations.Awareness.Rich",
     "decls": ["physproof_isAwareRich", "physproof_isAwareRich_to_declared",
               "declared_strictly_below_rich"]},
    {"role": "AWARENESS predicate core",
     "module": "PhysProof.Foundations.Awareness.Core", "decls": []},
    {"role": "ItFromBit capstone",
     "module": "PhysProof.Foundations.ItFromBit.ItFromBit",
     "decls": ["it_from_bit"]},
    {"role": "Yang-Mills target",
     "module": "PhysProof.Targets.YangMillsMassGap",
     "decls": ["yang_mills_existence_and_mass_gap",
               "yang_mills_existence_and_mass_gap_unconditional",
               "yang_mills_lattice_mass_gap", "yang_mills_3d_mass_gap"]},
    {"role": "Yang-Mills continuum limit",
     "module": "PhysProof.Physics.QFT.Constructive.ContinuumLimit",
     "decls": ["yang_mills_continuum_limit",
               "yang_mills_continuum_limit_unconditional"]},
    {"role": "Triangle family — info-thermodynamic",
     "module": "PhysProof.Foundations.InformationThermodynamics.ThermoTriangle",
     "decls": []},
    {"role": "Triangle family — holographic",
     "module": "PhysProof.Foundations.Holography.BekensteinBousso", "decls": []},
    {"role": "Triangle family — holographic (area theorem)",
     "module": "PhysProof.Foundations.Holography.AreaTheorem", "decls": []},
    {"role": "Triangle family — pregeometric",
     "module": "PhysProof.Foundations.Pregeometry.Triangle", "decls": []},
    {"role": "paper anchor — In-Verse Elephant §5",
     "module": "PhysProof.Foundations.Metatheory.RevElephantTaxonomy", "decls": []},
    {"role": "paper anchor — In-Verse Elephant §4",
     "module": "PhysProof.Foundations.Metatheory.AwarenessRevElephantBridge",
     "decls": []},
    {"role": "paper anchor — In-Verse Elephant §5-§6",
     "module": "PhysProof.Foundations.Metatheory.SheafOfSorries", "decls": []},
    {"role": "paper anchor — In-Verse Elephant §8",
     "module": "PhysProof.Foundations.Metatheory.HonestGaps", "decls": []},
    {"role": "paper anchor — Deepfake Medium (Chiang reply)",
     "module": "PhysProof.Foundations.Metatheory.ChiangTest", "decls": []},
    {"role": "paper anchor — Compression Is Intelligence",
     "module": "PhysProof.Foundations.Metatheory.CompressionIntelligence",
     "decls": []},
    {"role": "paper anchor — Proof Indigestion (Tao ICM 2026)",
     "module": "PhysProof.Foundations.Metatheory.TaoICM", "decls": []},
    {"role": "paper anchor — Proof Indigestion (exposition channel)",
     "module": "PhysProof.Foundations.ProofEconomy.ExpositionChannel", "decls": []},
    {"role": "paper anchor — The Aware Sun",
     "module": "PhysProof.Foundations.Awareness.Sun", "decls": []},
]


# ============================================================
# Lean text utilities
# ============================================================

def split_code_and_prose(s: str):
    """Return (code, prose): two same-shape views of the source with line
    count and column positions preserved. `code` blanks every block comment
    (`/- -/`, nested), line comment (`--`), and string literal; `prose` is
    its exact complement — comment and string characters kept, code blanked.

    Comment/string stripping FIRST is the s439 detector-hygiene rule
    (PROTOCOLS.md, "Contagion Awareness"): without it every docstring
    sentence about `native_decide` reads as a use of it. In this tree that
    single rule is the difference between 193 and 104 real occurrences.

    The complementary `prose` view is what disclosure is judged on. Judging
    disclosure on raw text instead would let `unsafe def f` disclose itself
    and let `by native_decide` vouch for its own honesty."""
    code = []
    prose = []

    def emit(ch, is_code):
        code.append(ch if is_code else (" " if ch != "\n" else "\n"))
        prose.append(ch if not is_code else (" " if ch != "\n" else "\n"))

    i = 0
    n = len(s)
    depth = 0          # block-comment nesting depth
    in_line = False    # inside a `--` comment
    in_str = False     # inside a "..." literal
    while i < n:
        c = s[i]
        if c == "\n":
            in_line = False
            code.append("\n")
            prose.append("\n")
            i += 1
            continue
        if depth > 0:
            if s[i:i + 2] == "/-":
                depth += 1
                emit(" ", False)
                emit(" ", False)
                i += 2
                continue
            if s[i:i + 2] == "-/":
                depth -= 1
                emit(" ", False)
                emit(" ", False)
                i += 2
                continue
            emit(c, False)
            i += 1
            continue
        if in_line:
            emit(c, False)
            i += 1
            continue
        if in_str:
            if c == "\\" and i + 1 < n and s[i + 1] != "\n":
                emit(" ", False)
                emit(" ", False)
                i += 2
                continue
            if c == '"':
                in_str = False
            emit(c, False)
            i += 1
            continue
        # depth == 0, not in line comment, not in string
        if s[i:i + 2] == "/-":
            # Lean consumes the character after an opening `/-` before it looks
            # for `/-` or `-/` again (Parser/Basic.lean `whitespace`), so `/-/--`
            # is ONE comment, not two nested ones. Reading it as two blanked
            # PhysProof/Validation/VericodingTest.lean from line 1804 to the end
            # (adversarial review, 2026-11-09). `/--` and `/-!` take the same path.
            depth = 1
            emit(" ", False)
            emit(" ", False)
            i += 2
            if i < n:
                if s[i] == "\n":
                    code.append("\n")
                    prose.append("\n")
                else:
                    emit(s[i], False)
                i += 1
            continue
        if s[i:i + 2] == "--":
            in_line = True
            emit(" ", False)
            emit(" ", False)
            i += 2
            continue
        # A char literal (`'"'`, `'\\''`) is not the start of a string, and a raw
        # string (`r"..."`, `r#"..."#`) has no escapes. A `'` that follows an
        # identifier character is part of the identifier (`h'`).
        if c == "'" and (i == 0 or not _ident_char(s[i - 1])):
            m = CHAR_LITERAL_RE.match(s, i)
            if m:
                for ch in m.group(0):
                    emit(ch, False)
                i = m.end()
                continue
        if c == "r" and (i == 0 or not _ident_char(s[i - 1])):
            m = RAW_STRING_RE.match(s, i)
            if m:
                for ch in m.group(0):
                    if ch == "\n":
                        code.append("\n")
                        prose.append("\n")
                    else:
                        emit(ch, False)
                i = m.end()
                continue
        if c == '"':
            in_str = True
            emit(c, False)
            i += 1
            continue
        emit(c, True)
        i += 1
    return "".join(code), "".join(prose)


def _ident_char(ch):
    return ch.isalnum() or ch in "_'!?." or ord(ch) > 127


CHAR_LITERAL_RE = re.compile(r"""'(?:\\(?:[\\'"nrt0]|x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4})|[^\\\n'])'""")
RAW_STRING_RE = re.compile(r'r(#*)"(?:.|\n)*?"\1')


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


def path_to_module(fp, root):
    """Absolute path -> dotted module name, relative to the project dir when
    the file lives under it (so `PhysProof/Foo/Bar.lean` -> `PhysProof.Foo.Bar`)."""
    base = PROJECT_DIR if fp.startswith(PROJECT_DIR) else root
    rel = os.path.relpath(fp, base)
    if rel.endswith(".lean"):
        rel = rel[:-5]
    return rel.replace(os.sep, ".")


IMPORT_RE = re.compile(r"^[ \t]*import\s+([A-Za-z][A-Za-z0-9_.]*)")


def extract_imports(clean_lines):
    """`import X.Y` targets from comment-stripped lines. Lean 4 forbids
    imports after the first declaration, so scanning the whole (already
    cheap) line list is safe and needs no early-exit heuristics."""
    out = []
    for line in clean_lines:
        m = IMPORT_RE.match(line)
        if m:
            out.append(m.group(1))
    return out


def decl_index(clean_lines):
    """[(line_no_1based, name)] for every declaration header in the file.

    Anonymous commands that OWN a proof body — `example` and unnamed
    `instance` — are indexed under a placeholder name. They are not
    declarations the canonical `decl_re` can name, but they are attribution
    boundaries: without them a `native_decide` inside a sanity-check
    `example` is charged to whatever `def` happens to precede it (live case
    before this was added: `ItFromBit/Compiler.lean:389`, an example,
    reported against the escape-free `private def trivialRM`)."""
    idx = []
    for i, line in enumerate(clean_lines, 1):
        m = DECL_ANY_RE.match(line)
        if m:
            idx.append((i, m.group("name")))
        elif EXAMPLE_RE.match(line):
            idx.append((i, "<example>"))
        elif ANON_INSTANCE_RE.match(line):
            idx.append((i, "<anonymous instance>"))
    return idx


def enclosing_decl(idx, line_no):
    """Nearest preceding declaration header. Returns (name, decl_line) or
    (None, None) when the escape sits above every declaration."""
    best = (None, None)
    for dl, name in idx:
        if dl <= line_no:
            best = (name, dl)
        else:
            break
    return best


def next_decl_line(idx, decl_line, total):
    for dl, _name in idx:
        if dl > decl_line:
            return dl
    return total + 1


def doc_block_start(code_lines, decl_line):
    """First line (1-based) of the contiguous comment/blank block sitting
    immediately above the declaration header at `decl_line`.

    A declaration's docstring is code-free, so "code-free line" is the test.
    This boundary is what keeps one declaration's window from reading the
    NEXT declaration's docstring — the bug that made the second self-test
    run misclassify a planted `none` as `named-only`.

    Attribute-only lines (`@[simp]` on its own line above the header) are
    walked THROUGH: they are code, but they belong to the declaration below
    them, and stopping at one severed a declaration from its own docstring.
    Before this, `@[simp]\\ntheorem t … := by native_decide` scored `none`
    while the byte-identical `@[simp] theorem t …` scored `explicit`."""
    j = decl_line - 1
    while j >= 1 and (code_lines[j - 1].strip() == ""
                      or ATTR_ONLY_LINE_RE.match(code_lines[j - 1])):
        j -= 1
    return j + 1


def find_split(sig):
    """(first depth-0 ':', first depth-0 ':=') in a declaration signature."""
    depth = 0
    colon = None
    i = 0
    while i < len(sig):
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


def signature_of(clean_lines, decl_line, limit=40):
    """(binders, conclusion) for the declaration starting at `decl_line`
    (1-based). Empty strings when the header cannot be parsed."""
    combined = clean_lines[decl_line - 1]
    j = decl_line
    colon, assign = find_split(combined)
    while assign is None and j < len(clean_lines) and j < decl_line + limit:
        if DECL_ANY_RE.match(clean_lines[j]):
            break
        combined += "\n" + clean_lines[j]
        j += 1
        colon, assign = find_split(combined)
    if colon is None:
        return "", ""
    m = DECL_ANY_RE.match(clean_lines[decl_line - 1])
    name_end = m.end() if m else 0
    binders = combined[name_end:colon]
    end = assign if assign is not None else len(combined)
    conclusion = combined[colon + 1:end]
    return re.sub(r"\s+", " ", binders).strip(), re.sub(r"\s+", " ",
                                                        conclusion).strip()


def is_suppressed(raw_lines, *lines):
    """`compiler-trusted-by-design` within 4 lines above (or on) any of the
    given 1-based line numbers."""
    for ln in lines:
        if ln is None:
            continue
        for j in range(max(0, ln - 5), min(ln, len(raw_lines))):
            if SUPPRESS_MARKER in raw_lines[j]:
                return True
    return False


# ============================================================
# Escape-site scan
# ============================================================

def scan_file(fp, root, raw, code, prose):
    """Return (module, imports, escape_sites, pure_kernel_guards)."""
    code_lines = code.split("\n")
    prose_lines = prose.split("\n")
    raw_lines = raw.split("\n")
    module = path_to_module(fp, root)
    relpath = (os.path.relpath(fp, PROJECT_DIR)
               if fp.startswith(PROJECT_DIR) else os.path.relpath(fp, root))
    imports = extract_imports(code_lines)
    last_import = 0
    for i, line in enumerate(code_lines, 1):
        if IMPORT_RE.match(line):
            last_import = i
    idx = decl_index(code_lines)
    total = len(code_lines)
    guards = set(re.findall(r"^[ \t]*assert_pure_kernel\s+([^\s]+)",
                            code, re.MULTILINE))
    guards = {g.split(".")[-1] for g in guards} | guards
    module_discloses = bool(DISCLOSURE_EXPLICIT_RE.search(prose))

    # Match whole stripped text so a literal configuration spanning lines
    # still belongs to its tactic's first line. Comments retain their newlines.
    matches_by_line = {}
    for kind, spec in ESCAPE_KINDS.items():
        if spec["pattern"] is None:
            continue
        for match in spec["pattern"].finditer(code):
            lineno = code.count("\n", 0, match.start()) + 1
            matches_by_line.setdefault(lineno, {}).setdefault(kind, match.group(0))
    for start, syntax in decide_native_sites(code):
        lineno = code.count("\n", 0, start) + 1
        matches_by_line.setdefault(lineno, {}).setdefault("native_decide", syntax)
    sites = []
    for lineno, line in enumerate(code_lines, 1):
        matched = list(matches_by_line.get(lineno, {}).items())
        if UNSAFE_DECL_RE.match(line):
            matched.append(("unsafe_decl", "unsafe"))
        if not matched:
            continue

        decl_name, decl_line = enclosing_decl(idx, lineno)
        # `attribute [implemented_by f] g` attributes to g, the declaration
        # being MODIFIED, not to whatever declaration happens to precede the
        # standalone attribute command.
        am = re.match(r"^[ \t]*attribute\s*\[[^\]]*\]\s+([^\s]+)", line)
        if am:
            decl_name, decl_line = am.group(1), lineno
        # `@[implemented_by f]` alone on its line belongs to the declaration
        # on the NEXT header line, not the previous one.
        elif ATTR_ONLY_LINE_RE.match(line):
            nxt = next((n for dl, n in idx if dl > lineno), None)
            nxt_line = next((dl for dl, _ in idx if dl > lineno), None)
            if nxt is not None:
                decl_name, decl_line = nxt, nxt_line
        if decl_name is None:
            decl_name, decl_line = "<file-level>", lineno

        for kind, token in matched:
            sites.append({
                "kind": kind,
                "token": token,
                "module": module,
                "file": relpath,
                "line": lineno,
                "decl": decl_name,
                "decl_line": decl_line,
                "module_discloses": module_discloses,
                "suppressed": is_suppressed(raw_lines, lineno, decl_line),
                "_prose_lines": prose_lines,
                "_code_lines": code_lines,
                "_decl_index": idx,
                "_total": total,
                "_last_import": last_import,
            })
    return module, imports, sites, guards


def classify_disclosure(site):
    """Three-valued disclosure tier + the phrase that decided it, judged on
    COMMENT/DOCSTRING text only inside the declaration's own window."""
    prose_lines = site["_prose_lines"]
    code_lines = site["_code_lines"]
    idx = site["_decl_index"]
    total = site["_total"]
    decl_line = site["decl_line"]
    esc_line = site["line"]

    # Window floor: the start of the declaration's OWN docstring block, but
    # never past the previous declaration header, the last `import` line, or
    # 40 lines of lookback. Bounding at the import line is what keeps a
    # file's module docstring (which in this repo precedes the imports) from
    # vouching for the first declaration.
    prev_end = 0
    for dl, _n in idx:
        if dl < decl_line:
            prev_end = dl
        else:
            break
    own_doc = doc_block_start(code_lines, decl_line)
    lo = max(prev_end, site["_last_import"], decl_line - 40, own_doc - 1, 0)

    # Window ceiling: 8 lines past the escape, but never into the NEXT
    # declaration's docstring block.
    nd = next_decl_line(idx, decl_line, total)
    nd_cap = (doc_block_start(code_lines, nd) - 1 if nd <= total else total)
    hi = min(max(nd_cap, decl_line), esc_line + 8, total)
    window = prose_lines[max(0, lo):hi]
    text = "\n".join(window)

    m = DISCLOSURE_EXPLICIT_RE.search(text)
    if m:
        return "explicit", m.group(0)
    m = DISCLOSURE_NAMED_RE.search(text)
    if m:
        return "named-only", m.group(0)
    return "none", ""


def advisory_kernel_reducible(site):
    """True when a `native_decide` closes a hypothesis-free, closed ground
    goal short enough that plain `decide` is worth trying. Advisory only —
    FP profile item 4 explains why this is frequently wrong."""
    if site["kind"] != "native_decide":
        return False, ("", "")
    code_lines = site["_code_lines"]
    decl_line = site["decl_line"]
    if decl_line is None or decl_line < 1 or decl_line > len(code_lines):
        return False, ("", "")
    binders, concl = signature_of(code_lines, decl_line)
    if binders.strip():
        return False, ("", "")    # has hypotheses/parameters — not ground
    if not concl or len(concl) > ADVISORY_MAX_CONCL:
        return False, ("", "")
    idents = {t for t in IDENT_RE.findall(concl)
              if not NUMERIC_TOKEN_RE.match(t)}
    if len(idents) > ADVISORY_MAX_IDENTS or not idents:
        return False, ("", "")
    if not re.search(r"=|≤|<|≥|>|∣", concl):
        return False, ("", "")
    tier = ("arithmetic" if idents <= ARITHMETIC_IDENTS
            else "project-defined")
    return True, (concl, tier)


# ============================================================
# Import closure + tiering
# ============================================================

def shortest_path_to(module, edges, targets):
    """Shortest import path from `module` to any module in `targets`, as a
    list of module names. Recorded on every blast-radius entry so the
    `transitive-possible` label is AUDITABLE — a reader can open each hop
    instead of taking the label on trust."""
    from collections import deque
    prev = {module: None}
    q = deque([module])
    while q:
        u = q.popleft()
        if u in targets and u != module:
            out = []
            while u is not None:
                out.append(u)
                u = prev[u]
            return list(reversed(out))
        for v in edges.get(u, ()):
            if v not in prev:
                prev[v] = u
                q.append(v)
    return []


def transitive_closure(module, edges, cache):
    """Forward import closure of `module` (modules it transitively imports).
    Iterative + memoised; cycles are impossible in Lean imports but the
    `seen` set makes the walk safe if the parse ever produces one."""
    if module in cache:
        return cache[module]
    seen = set()
    stack = list(edges.get(module, ()))
    while stack:
        m = stack.pop()
        if m in seen:
            continue
        seen.add(m)
        if m in cache:
            seen |= cache[m]
            continue
        stack.extend(edges.get(m, ()))
    cache[module] = seen
    return seen


# ============================================================
# Main scan
# ============================================================

def run_scan(root):
    files = find_lean_files(root)
    modules = {}
    edges = {}
    all_sites = []
    guards_by_module = {}
    for fp in files:
        raw = read_file(fp)
        if raw is None:
            continue
        code, prose = split_code_and_prose(raw)
        module, imports, sites, guards = scan_file(fp, root, raw, code, prose)
        modules[module] = {
            "file": (os.path.relpath(fp, PROJECT_DIR)
                     if fp.startswith(PROJECT_DIR) else os.path.relpath(fp, root)),
            "decls": len(decl_index(code.split("\n"))),
        }
        edges[module] = [i for i in imports if i.startswith("PhysProof")]
        guards_by_module[module] = guards
        all_sites.extend(sites)

    # ---- findings -------------------------------------------------------
    direct_modules = set()
    findings = []
    advisories = []
    suppressed_count = 0
    for site in all_sites:
        direct_modules.add(site["module"])
        tier, phrase = classify_disclosure(site)
        site["disclosure"] = tier
        site["disclosure_evidence"] = phrase
        if site["suppressed"]:
            suppressed_count += 1
            continue
        adv, (concl, atier) = advisory_kernel_reducible(site)
        if adv:
            advisories.append({
                "check": "possibly-kernel-reducible",
                "severity": "advisory",
                "tier": atier,
                "kind": site["kind"],
                "decl": site["decl"],
                "file": site["file"],
                "line": site["line"],
                "conclusion": concl,
                "detail": "closed ground goal with no hypotheses — try plain "
                          "`decide` (kernel-checked) before accepting "
                          "a native-evaluation axiom in the axiom set"
                          + ("" if atier == "arithmetic" else
                             "; WEAK: the goal names a project definition "
                             "that may be exactly the expensive computation "
                             "native_decide exists to run"),
            })
        if tier == "explicit":
            continue  # disclosed at the declaration — recorded, not flagged
        findings.append({
            "check": ("undisclosed-kernel-escape" if tier == "none"
                      else "underdisclosed-kernel-escape"),
            "kind": site["kind"],
            "severity": None,      # filled once headline modules are known
            "decl": site["decl"],
            "module": site["module"],
            "file": site["file"],
            "line": site["line"],
            "disclosure": tier,
            "module_discloses": site["module_discloses"],
            "adds": ESCAPE_KINDS[site["kind"]]["adds"],
            "detail": ESCAPE_KINDS[site["kind"]]["why"],
        })

    # ---- tiering --------------------------------------------------------
    cache = {}
    tiers = {}
    for module in modules:
        if module in direct_modules:
            tiers[module] = "compiler-trusted-direct"
            continue
        closure = transitive_closure(module, edges, cache)
        tiers[module] = ("compiler-trusted-transitive"
                         if closure & direct_modules else "kernel-pure")

    # ---- severity, now that headline modules are known ------------------
    headline_modules = {a["module"] for a in HEADLINE_ANCHORS}
    for f in findings:
        sev = ESCAPE_KINDS[f["kind"]]["severity_floor"]
        if f["disclosure"] == "named-only":
            sev = soften(sev)
        if f["module_discloses"]:
            sev = soften(sev)
        if f["disclosure"] == "none" and f["module"] in headline_modules:
            sev = "critical"
        f["severity"] = sev
        f["severity_rationale"] = (
            f"floor {ESCAPE_KINDS[f['kind']]['severity_floor']} for "
            f"{f['kind']}"
            + ("; softened: disclosure named-only" if f["disclosure"] ==
               "named-only" else "")
            + ("; softened: file discloses compiler trust elsewhere"
               if f["module_discloses"] else "")
            + ("; forced critical: undisclosed in a headline-anchor module"
               if f["disclosure"] == "none" and f["module"] in headline_modules
               else ""))

    # ---- headline blast radius ------------------------------------------
    blast = []
    for anchor in HEADLINE_ANCHORS:
        mod = anchor["module"]
        if mod not in modules:
            blast.append({
                "role": anchor["role"], "module": mod,
                "status": "anchor-missing",
                "detail": "headline anchor module not found on disk — renamed "
                          "or deleted without updating this detector's "
                          "HEADLINE_ANCHORS table",
            })
            continue
        tier = tiers[mod]
        closure = transitive_closure(mod, edges, cache)
        reached = sorted(closure & direct_modules)
        own = sorted({s["kind"] for s in all_sites if s["module"] == mod})
        guarded = [d for d in anchor["decls"]
                   if d in guards_by_module.get(mod, set())]
        unguarded = [d for d in anchor["decls"] if d not in guarded]
        if tier == "compiler-trusted-direct":
            status = "direct"
        elif tier == "compiler-trusted-transitive":
            status = "transitive-possible"
        else:
            status = "clear"
        entry = {
            "role": anchor["role"],
            "module": mod,
            "file": modules[mod]["file"],
            "status": status,
            "own_escape_kinds": own,
            "compiler_trusted_imports": reached[:12],
            "compiler_trusted_import_count": len(reached),
            "shortest_path_to_compiler_trust":
                shortest_path_to(mod, edges, direct_modules),
            "assert_pure_kernel_guarded": guarded,
            "assert_pure_kernel_unguarded": unguarded,
        }
        if status == "transitive-possible" and anchor["decls"] and not unguarded:
            entry["status"] = "refuted_by_assert_pure_kernel"
            entry["detail"] = (
                "every named declaration carries assert_pure_kernel, which the "
                "build enforces against all non-standard axioms, including "
                "generated native-evaluation axioms — the import-level "
                "suspicion is refuted by a stronger, kernel-level check")
        blast.append(entry)

    # ---- stats ----------------------------------------------------------
    n_mod = len(modules) or 1
    tier_counts = {
        "kernel-pure": sum(1 for t in tiers.values() if t == "kernel-pure"),
        "compiler-trusted-direct": len(direct_modules & set(modules)),
        "compiler-trusted-transitive": sum(
            1 for t in tiers.values() if t == "compiler-trusted-transitive"),
    }
    kind_counts = {}
    for s in all_sites:
        kind_counts[s["kind"]] = kind_counts.get(s["kind"], 0) + 1
    disc_counts = {}
    for s in all_sites:
        disc_counts[s["disclosure"]] = disc_counts.get(s["disclosure"], 0) + 1

    sev_counts = {}
    for f in findings:
        sev_counts[f["severity"]] = sev_counts.get(f["severity"], 0) + 1

    escape_sites = [{k: v for k, v in s.items() if not k.startswith("_")}
                    for s in all_sites]

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": (os.path.relpath(root, PROJECT_DIR)
                 if root.startswith(PROJECT_DIR) else root),
        "escape_sites": escape_sites,
        "findings": sorted(findings, key=lambda f: (
            {"critical": 0, "high": 1, "medium": 2, "low": 3}.get(f["severity"], 4),
            f["file"], f["line"])),
        "advisories": advisories,
        "headline_blast_radius": blast,
        "module_tiers": tiers,
        "stats": {
            "files_scanned": len(modules),
            "modules": len(modules),
            "import_edges": sum(len(v) for v in edges.values()),
            "escape_sites": len(all_sites),
            "escape_sites_suppressed": suppressed_count,
            "escapes_by_kind": kind_counts,
            "disclosure_tiers": disc_counts,
            "findings": len(findings),
            "findings_by_severity": sev_counts,
            "advisories": len(advisories),
            "module_tier_counts": tier_counts,
            "module_tier_pct": {
                k: round(100.0 * v / n_mod, 1) for k, v in tier_counts.items()},
            "headline_anchors": len(HEADLINE_ANCHORS),
            "headline_direct": sum(1 for b in blast if b["status"] == "direct"),
            "headline_transitive_possible": sum(
                1 for b in blast if b["status"] == "transitive-possible"),
            "headline_refuted_pure_kernel": sum(
                1 for b in blast
                if b["status"] == "refuted_by_assert_pure_kernel"),
            "headline_clear": sum(1 for b in blast if b["status"] == "clear"),
            "headline_missing": sum(1 for b in blast
                                    if b["status"] == "anchor-missing"),
        },
        "methodology": {
            "comment_and_string_stripping": True,
            "attribution": "nearest preceding declaration header; "
                           "`attribute [...] g` re-attributed to g",
            "blast_radius_bound": "module-import closure is an OVER-"
                                  "approximation of proof dependency; "
                                  "`transitive-possible` means 'not ruled out "
                                  "by imports', never 'does depend'",
            "not_covered": "sorry/sorryAx contagion (axiom-contagion.py), "
                           "project-axiom stratification "
                           "(axiom-stratification.py), `partial def` "
                           "(kernel-opaque, deliberately excluded)",
            "suppression": SUPPRESS_MARKER,
        },
    }
    return report


# ============================================================
# Self-test
# ============================================================

SELF_TEST_POSITIVE = {
    # decl name -> expected finding check (None = any finding)
    "fraud_undisclosed_native": "undisclosed-kernel-escape",
    "fraud_undisclosed_ofReduceBool": "undisclosed-kernel-escape",
    "fraud_named_only_native": "underdisclosed-kernel-escape",
    # 2026-11-09: the first positive for the `decide +native` spelling.
    "fraud_undisclosed_decide_native": "undisclosed-kernel-escape",
    "fraud_after_tricky_lexemes": "undisclosed-kernel-escape",
    "fraudUnsafeHelper": "undisclosed-kernel-escape",
    "fraudSwappedImplFast": "undisclosed-kernel-escape",
    # s738 audit pin: the escape belongs to the anonymous `example`, not to
    # the escape-free `def` above it.
    "<example>": "undisclosed-kernel-escape",
}
SELF_TEST_NEGATIVE = [
    "clean_kernel_decide",
    "clean_disclosed_native",
    "clean_suppressed_native",
    "clean_docstring_mentions_native_decide",
    "clean_string_literal_native_decide",
    "clean_name_literal_native_decide",
    # s738 audit pins.
    "clean_attr_line_disclosed",   # docstring severed by an own-line @[simp]
    "clean_def_before_example",    # escape misattributed from an `example`
]
SELF_TEST_ADVISORY_POSITIVE = ["fraud_undisclosed_native"]
# Stronger than "not flagged": these must not enter the escape-site census at
# all, or the site count drifts from the environment's generated-axiom count
# even when no finding is raised (2026-11-09; a Name literal produced a site
# but no finding, so the negative list alone could not see it).
SELF_TEST_NOT_A_SITE = [
    "clean_kernel_decide",
    "clean_docstring_mentions_native_decide",
    "clean_string_literal_native_decide",
    "clean_name_literal_native_decide",
]


def run_self_test(verbose=True):
    if not os.path.isfile(FIXTURE_PATH):
        print(f"SELF-TEST FAIL: fixture not found at {FIXTURE_PATH}",
              file=sys.stderr)
        return False, {}
    raw = read_file(FIXTURE_PATH)
    code, prose = split_code_and_prose(raw)
    module, _imports, sites, _g = scan_file(
        FIXTURE_PATH, os.path.dirname(FIXTURE_PATH), raw, code, prose)
    findings = []
    advisories = []
    for site in sites:
        tier, phrase = classify_disclosure(site)
        site["disclosure"] = tier
        site["disclosure_evidence"] = phrase
        if site["suppressed"]:
            continue
        adv, (concl, atier) = advisory_kernel_reducible(site)
        if adv:
            advisories.append(site["decl"])
        if tier == "explicit":
            continue
        findings.append((site["decl"],
                         "undisclosed-kernel-escape" if tier == "none"
                         else "underdisclosed-kernel-escape"))

    flagged = {}
    for name, check in findings:
        flagged.setdefault(name, set()).add(check)

    results = {"positives": {}, "negatives": {}, "advisories": {}}
    ok = True
    for name, expect in SELF_TEST_POSITIVE.items():
        got = flagged.get(name)
        passed = bool(got) and (expect is None or expect in got)
        results["positives"][name] = {
            "expected": expect or "any", "got": sorted(got) if got else [],
            "pass": passed}
        ok = ok and passed
    for name in SELF_TEST_NEGATIVE:
        passed = name not in flagged
        results["negatives"][name] = {
            "got": sorted(flagged.get(name, [])), "pass": passed}
        ok = ok and passed
    for name in SELF_TEST_ADVISORY_POSITIVE:
        passed = name in advisories
        results["advisories"][name] = {"pass": passed}
        ok = ok and passed
    site_decls = {s["decl"] for s in sites}
    results["not_a_site"] = {}
    for name in SELF_TEST_NOT_A_SITE:
        passed = name not in site_decls
        results["not_a_site"][name] = {"pass": passed}
        ok = ok and passed

    # The module-level disclosure fallback must not swallow decl-local `none`:
    # assert at least one `none` tier survived in a file that DOES contain
    # compiler-trust prose elsewhere.
    has_none = any(s["disclosure"] == "none" for s in sites)
    results["window_isolation"] = {"pass": has_none}
    ok = ok and has_none

    if verbose:
        print("=" * 70)
        print("SELF-TEST — detect-kernel-trust-extension")
        print(f"  fixture: {os.path.relpath(FIXTURE_PATH, PROJECT_DIR)}")
        print(f"  escape sites parsed: {len(sites)}  "
              f"(module {module})")
        print("=" * 70)
        print("\n  planted positives (MUST be flagged):")
        for name, r in results["positives"].items():
            print(f"    [{'PASS' if r['pass'] else 'FAIL'}] {name}  "
                  f"expected={r['expected']}  got={r['got']}")
        print("\n  negative controls (MUST NOT be flagged):")
        for name, r in results["negatives"].items():
            print(f"    [{'PASS' if r['pass'] else 'FAIL'}] {name}  "
                  f"got={r['got']}")
        print("\n  advisory positives (MUST be advised):")
        for name, r in results["advisories"].items():
            print(f"    [{'PASS' if r['pass'] else 'FAIL'}] {name}")
        print("\n  not escape sites (MUST NOT enter the site census):")
        for name, r in results["not_a_site"].items():
            print(f"    [{'PASS' if r['pass'] else 'FAIL'}] {name}")
        print(f"\n  window isolation (a decl-local `none` survives the "
              f"module-level fallback): "
              f"[{'PASS' if has_none else 'FAIL'}]")
        print()
        print("  SELF-TEST " + ("PASSED" if ok else "FAILED"))
        print("=" * 70)
    return ok, results


# ============================================================
# CLI
# ============================================================

def main():
    ap = argparse.ArgumentParser(
        description="Detect trusted-kernel extensions (native_decide, "
                    "decide +native, bv_decide, generated/legacy native axioms, "
                    "implemented_by, extern, csimp, unsafe) and "
                    "their blast radius over headline results")
    ap.add_argument("--json", action="store_true",
                    help="Print the report JSON to stdout")
    ap.add_argument("--summary", action="store_true", help="Counts only")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 on critical findings (undisclosed escape in a "
                         "headline-anchor module) or a missing headline anchor; "
                         "exit 2 fail-closed when nothing was scanned")
    ap.add_argument("--self-test", action="store_true",
                    help="Run the planted fixture and assert both that "
                         "positives are caught and negatives are not")
    ap.add_argument("--root", type=str, default=None,
                    help="Override the Lean source root (corpus mode: skips "
                         "writing the production report)")
    args = ap.parse_args()

    if args.self_test:
        ok, results = run_self_test(verbose=not args.json)
        if args.json:
            print(json.dumps({"self_test_passed": ok, "results": results},
                             indent=2))
        return 0 if ok else 1

    # abspath: `path_to_module` keys off PROJECT_DIR, so a relative --root
    # would otherwise produce module names like `tests.foo.bar` for files
    # that really are `PhysProof.Foo.Bar` — and every headline anchor would
    # report `anchor-missing`.
    scan_root = os.path.abspath(args.root) if args.root else LEAN_DIR
    corpus_mode = args.root is not None
    if not os.path.isdir(scan_root):
        print(f"ERROR: scan root not found: {scan_root}", file=sys.stderr)
        return 2

    report = run_scan(scan_root)

    if not corpus_mode:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)

    st = report["stats"]
    gate_exit = 0
    if args.gate:
        if st["files_scanned"] == 0:
            print("GATE FAIL (closed): no Lean files scanned — missing or "
                  "unreadable source tree", file=sys.stderr)
            gate_exit = 2
        elif st["findings_by_severity"].get("critical", 0) or st["headline_missing"]:
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit

    if args.summary:
        tp = st["module_tier_pct"]
        print(f"Kernel-trust: {st['escape_sites']} escape sites "
              f"({st['escapes_by_kind']}) / {st['findings']} findings "
              f"[{st['findings_by_severity'].get('critical', 0)} critical] / "
              f"headline: {st['headline_direct']} direct, "
              f"{st['headline_transitive_possible']} transitive-possible, "
              f"{st['headline_refuted_pure_kernel']} refuted, "
              f"{st['headline_clear']} clear / modules: "
              f"{tp['kernel-pure']}% kernel-pure, "
              f"{tp['compiler-trusted-direct']}% direct, "
              f"{tp['compiler-trusted-transitive']}% transitive")
        return gate_exit

    print("=" * 74)
    print("TRUSTED-KERNEL EXTENSION SCANNER (H2)")
    print(f"  {st['modules']} modules / {st['import_edges']} import edges / "
          f"{st['escape_sites']} escape sites "
          f"({st['escape_sites_suppressed']} suppressed)")
    print("=" * 74)

    print("\nESCAPES BY KIND (comment- and string-stripped):")
    for k, v in sorted(st["escapes_by_kind"].items(), key=lambda x: -x[1]):
        print(f"  {v:5d}  {k:16s} adds {ESCAPE_KINDS[k]['adds']}")
    if not st["escapes_by_kind"]:
        print("  none")

    print("\nDISCLOSURE TIERS:")
    for k in ("explicit", "named-only", "module-level", "none"):
        if k in st["disclosure_tiers"]:
            print(f"  {st['disclosure_tiers'][k]:5d}  {k}")

    print("\nMODULE TIERS:")
    for k in ("kernel-pure", "compiler-trusted-direct",
              "compiler-trusted-transitive"):
        print(f"  {st['module_tier_counts'][k]:5d}  {k:30s} "
              f"{st['module_tier_pct'][k]:5.1f}%")
    print("  (transitive is an upper bound — see the module docstring)")

    print("\nHEADLINE BLAST RADIUS:")
    for b in report["headline_blast_radius"]:
        mark = {"direct": "!!", "transitive-possible": " ?",
                "refuted_by_assert_pure_kernel": " +", "clear": " .",
                "anchor-missing": "!!"}.get(b["status"], "  ")
        print(f"  {mark} {b['status']:32s} {b['role']}")
        if b["status"] == "direct":
            print(f"       own escapes: {', '.join(b['own_escape_kinds'])}"
                  f"   ({b['file']})")
            if b["assert_pure_kernel_unguarded"]:
                print(f"       NOT assert_pure_kernel guarded: "
                      f"{', '.join(b['assert_pure_kernel_unguarded'])}")
        elif b["status"] == "transitive-possible":
            print(f"       reaches {b['compiler_trusted_import_count']} "
                  f"compiler-trusted module(s)")
            hops = [h.replace("PhysProof.", "")
                    for h in b["shortest_path_to_compiler_trust"]]
            print(f"       shortest import path: {' -> '.join(hops)}")
            if b["assert_pure_kernel_guarded"]:
                print(f"       assert_pure_kernel CLEARS: "
                      f"{', '.join(b['assert_pure_kernel_guarded'])}")
            if b["assert_pure_kernel_unguarded"]:
                print(f"       assert_pure_kernel absent (suspicion stands): "
                      f"{', '.join(b['assert_pure_kernel_unguarded'])}")

    if report["findings"]:
        print(f"\nFINDINGS ({len(report['findings'])}) — grouped by "
              f"declaration; full per-site list is in the JSON report:")
        groups = {}
        for f in report["findings"]:
            key = (f["severity"], f["file"], f["decl"], f["kind"],
                   f["disclosure"])
            groups.setdefault(key, []).append(f["line"])
        order = {"critical": 0, "high": 1, "medium": 2, "low": 3}
        for (sev, fl, decl, kind, disc), lines in sorted(
                groups.items(), key=lambda kv: (order.get(kv[0][0], 4),
                                                kv[0][1], min(kv[1]))):
            lines_s = ", ".join(str(x) for x in lines[:6])
            more = f" (+{len(lines) - 6} more)" if len(lines) > 6 else ""
            print(f"  {sev.upper():8s} {fl}:{lines_s}{more}")
            print(f"           {decl}  [{kind} / disclosure {disc}]")
    else:
        print("\nFINDINGS: none — every escape site is disclosed at its "
              "declaration.")

    if report["advisories"]:
        print(f"\nADVISORIES ({len(report['advisories'])}, never gate):")
        for a in report["advisories"]:
            print(f"  {a['file']}:{a['line']}  {a['decl']}")
            print(f"    goal: {a['conclusion']}")
            print(f"    {a['detail']}")

    print()
    print("=" * 74)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
