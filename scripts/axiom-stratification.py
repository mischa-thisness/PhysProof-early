#!/usr/bin/env python3
"""
axiom-stratification.py -- Classify PhysProof axioms by epistemic level and
compute per-theorem trust scores.

Epistemic levels:
  0  Lean Kernel      CIC axioms (propext, Classical.choice, Quot.*)
  1  Mathlib          Proved Mathlib theorems (not axioms -- trusted)
  2  Mathlib Debt     Known math, principled gap-fill (MathLibDebt.lean)
  3  Physics Standard Well-established physics axioms (Wightman, Killing-Cartan)
  4  Physics Extended Less established or construction axioms
  5  Placeholder      True-conclusion or zero-content axioms
  6  Open Sorry       Genuine proof gaps (sorryAx)
  7  Kernel-Refuted   False is derivable from the axiom (.refuted-axioms.json)

Outputs .axiom-stratification.json with per-axiom classification and per-node
trust scores from .sorry-db dependency graph.

Usage:
  python3 scripts/axiom-stratification.py
  python3 scripts/axiom-stratification.py --json   # suppress stderr summary
"""

import json
import os
import re
import sys
import argparse
import glob
from collections import defaultdict, deque
from datetime import datetime, timezone

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _lean_decl_re import AXIOM_RE, AXIOM_LINE_RE  # noqa: E402
from _ledger_lists import list_block, entry_lines  # noqa: E402

# String-literal + comment stripper (prop-2026-08-04-001): the axiom census
# must scan a CODE view of each file, or a multi-line string literal whose
# continuation line begins "axiom contagion. ..." (Linter.lean:206) is
# harvested as a phantom axiom named 'contagion.' and reported at Level 4 as
# an unsettled physics conjecture. split_code_and_prose preserves line/col
# shape, so line numbers computed against the code view stay correct.
# detect-kernel-trust-extension.py owns the canonical implementation (the
# s439 detector-hygiene rule); its module name has dashes, hence importlib.
import importlib.util as _ilu  # noqa: E402
_dkte_spec = _ilu.spec_from_file_location(
    "_dkte", os.path.join(os.path.dirname(os.path.abspath(__file__)),
                          "detect-kernel-trust-extension.py"))
_dkte = _ilu.module_from_spec(_dkte_spec)
_dkte_spec.loader.exec_module(_dkte)
split_code_and_prose = _dkte.split_code_and_prose

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
CONTAGION_DB = os.path.join(PROJECT_DIR, ".contagion-db")
OUTPUT = os.path.join(PROJECT_DIR, ".axiom-stratification.json")
MATHLIB_DEBT_LEAN = os.path.join(LEAN_DIR, "Axioms", "MathLibDebt.lean")
REFUTED_REGISTRY = os.path.join(PROJECT_DIR, ".refuted-axioms.json")


# Lean identifier shape — dotted namespaces, primes, and Unicode letterlikes
# (subscripts ₀₁₂, Greek, etc.) allowed via \w, but no whitespace, no
# newline, no '-'/'*'/parens, and no trailing dot. This is the filter that
# keeps quoted PROSE out of the ledger loaders (prop-2026-08-04-005: the old
# bare-quoted-string regex harvested 10 phantom "axioms" from comments in
# MathLibDebt.lean; its own comment claimed comments cannot contain double
# quotes, which is false for Lean line comments). ASCII-only was wrong on
# first run: it discarded the real debt axiom hermitian_eigenvalues₀_continuous
# (a debt axiom then; proved as a theorem, same name and statement, in s919).
_IDENT_SHAPE_RE = re.compile(r"^[\w.']+$")


def _extract_identifier_strings(block, source_name):
    """Every double-quoted string in `block` that is identifier-shaped.

    Discards (LOUDLY, on stderr) any match containing whitespace, newlines,
    or a trailing dot — those are prose fragments from Lean `--` comments
    inside the list block, not axiom names. A silent discard would recreate
    the original defect one layer up: a malformed real entry would just
    vanish. The warning names the source list so the next author sees the
    trap fire instead of having to go looking (prop-2026-08-04-005)."""
    # Strip `--` line comments first so quoted phrases in comments never
    # even reach the shape filter (belt and braces — the filter alone
    # already rejects multi-word prose, but a comment could in principle
    # quote a single identifier, e.g. -- see "foo_axiom").
    code_lines = []
    for line in block.split('\n'):
        idx = line.find('--')
        code_lines.append(line[:idx] if idx >= 0 else line)
    code_block = '\n'.join(code_lines)
    names = set()
    for raw in re.findall(r'"([^"\\]+)"', code_block):
        if _IDENT_SHAPE_RE.match(raw) and not raw.endswith('.'):
            names.add(raw)
        else:
            print(f"  ⚠ {source_name}: discarding non-identifier entry "
                  f"{raw[:60]!r} (prose fragment, not an axiom name)",
                  file=sys.stderr)
    return names


def _load_ledger_list(content, name):
    """Identifier entries of `def <name> : List String := [ ... ]` in the ledger.

    s913: the block is located by `_ledger_lists.list_block`, which skips
    brackets inside `--`/`/- -/` comments and strings. The former non-greedy
    regex `\\[(.*?)\\]` ended at the first `]` anywhere — the s913 comment
    "[Nontrivial H]" at MathLibDebt.lean:279 cut mathlibDebtItems to 5 of its
    55 entries, silently demoting 42 live debt axioms to level 4/5 and turning
    the Yang-Mills release audit from BLOCKED (3) into BLOCKED (33); an older
    `!![...]` comment had been hiding 3 tail entries. The parse is
    cross-checked against an independent line-oriented count
    (`_ledger_lists.entry_lines`), and any disagreement is reported loudly."""
    block = list_block(content, name)
    if block is None:
        print(f"  ⚠ {name}: list block not found or never closed in "
              f"{MATHLIB_DEBT_LEAN} — every entry falls to its default level",
              file=sys.stderr)
        return set()
    names = _extract_identifier_strings(block, name)
    lines = entry_lines(content, name)
    if lines is None or set(lines) != names:
        only_scan = sorted(names - set(lines or []))[:5]
        only_lines = sorted(set(lines or []) - names)[:5]
        print(f"  ⚠ {name}: bracket scan read {len(names)} entries but the line "
              f"count reads {len(lines) if lines is not None else 'none'} "
              f"(scan only: {only_scan}; lines only: {only_lines}) — check the "
              f"ledger layout before trusting the levels", file=sys.stderr)
    return names


def load_mathlib_debt_items():
    """Extract the canonical Mathlib-debt axiom names from
    `PhysProof/Axioms/MathLibDebt.lean`'s `mathlibDebtItems` list.

    These names are the project's authoritative declaration that an axiom is
    Mathlib-debt (level 2), regardless of where the axiom is *declared*. The
    convention (session 250+) declares each Mathlib-debt axiom adjacent to its
    consumer (e.g. the private `son_simple_axiom` lives in
    `Algebra/LieGroup/SOConnectivity.lean`, just above the lemma `son_simple`
    that discharges against it, not in `MathLibDebt.lean`), but the central
    list in `mathlibDebtItems` is the single source of truth for
    classification. (The example here until s919 was
    `hermitian_eigenvalues₀_continuous` in `NeuralGapDetection.lean`, which
    s919 proved as a theorem.)

    Session 333: this loader was added to fix 12 systematically misclassified
    Mathlib-debt axioms that the prior file-path-based rule missed.
    """
    if not os.path.exists(MATHLIB_DEBT_LEAN):
        return set()
    try:
        with open(MATHLIB_DEBT_LEAN, encoding='utf-8', errors='replace') as f:
            content = f.read()
    except Exception:
        return set()
    return _load_ledger_list(content, "mathlibDebtItems")


def load_frontier_research_items():
    """Extract the canonical frontier-research axiom names from
    `PhysProof/Axioms/MathLibDebt.lean`'s `frontierResearchItems` list.

    These axioms encode deliberately deferred research-frontier physics
    statements — claims whose retirement plan is not "wait for Mathlib"
    but rather "the underlying physics does not yet have a unique
    formal-mathematical encoding." They are classified at Level 4
    (Physics Extended). Distinct from charter-build-queue items
    (Level 2), whose retirement plan is named in-house mathematics per
    docs/YANG-MILLS-CONSTRUCTION.md.

    Session 341: introduced to distinguish frontier-research placeholders
    from removable L5 placeholders during the all-pillars-shaped campaign's
    L5 audit slice. Without this, every bare-Prop placeholder axiom in
    Pregeometry / LCQFT showed as an L5 blocker even though each is a
    research direction with a literature handle.
    """
    if not os.path.exists(MATHLIB_DEBT_LEAN):
        return set()
    try:
        with open(MATHLIB_DEBT_LEAN, encoding='utf-8', errors='replace') as f:
            content = f.read()
    except Exception:
        return set()
    return _load_ledger_list(content, "frontierResearchItems")


DEGENERATE_STATEMENTS_LEAN = os.path.join(LEAN_DIR, "Axioms", "DegenerateStatements.lean")


def load_degenerate_statement_items():
    """`degenerateStatementItems` in `PhysProof/Axioms/DegenerateStatements.lean` (s919):
    axioms whose statement is provable as typed (kernel-checked witness under
    META/s919-scope/axiom-sweep/), kept as axioms by owner decision pending a
    restatement. A LABEL, never a level: `classify_axiom` does not read this set,
    so membership moves no level count and no trust weight. (The register sits in
    its own module, not in MathLibDebt.lean: adding it there reordered that module's
    constants and tripped a Lean axiom-cache defect; see the module's NARRATIVE.)"""
    if not os.path.exists(DEGENERATE_STATEMENTS_LEAN):
        return set()
    try:
        with open(DEGENERATE_STATEMENTS_LEAN, encoding='utf-8', errors='replace') as f:
            content = f.read()
    except Exception:
        return set()
    return _load_ledger_list(content, "degenerateStatementItems")


def load_refuted_axioms():
    """`.refuted-axioms.json` `axioms[]` as {short name -> entry}.

    These are CURRENTLY-DECLARED axioms carrying a kernel-checked refutation
    (False is derivable from the axiom as stated). `retired[]` is deliberately
    NOT read: those axioms are deleted, so `find_all_axioms` never reaches
    them, and a retired name kept here could only shadow a future re-use of
    the same identifier.

    Registry-driven on purpose: registering or deleting a refuted axiom must
    not require an edit to this file. Replaces the hardcoded
    `'weighted_stepFun' in name` match (s906), which stamped a kernel-refuted
    axiom "Mathlib Debt" -- L2, trust weight 0.85 in compute-trust-weighted.py.
    """
    try:
        with open(REFUTED_REGISTRY, encoding='utf-8') as f:
            reg = json.load(f)
    except (OSError, json.JSONDecodeError):
        return {}
    if not isinstance(reg, dict):
        return {}
    return {str(a.get('name') or '').strip(): a
            for a in (reg.get('axioms') or [])
            if isinstance(a, dict) and str(a.get('name') or '').strip()}


LEVEL_NAMES = {
    0: "Lean Kernel",
    1: "Mathlib",
    2: "Mathlib Debt",
    3: "Physics Standard",
    4: "Physics Extended",
    5: "Placeholder",
    6: "Open Sorry",
    7: "Kernel-Refuted",
}

# Lean kernel axioms (level 0)
KERNEL_AXIOMS = {
    "propext", "Classical.choice", "Quot.sound", "Quot.mk",
    "Quot.lift", "Quot.ind",
}

# Keywords in nearby comments that indicate well-established physics (level 3)
PHYSICS_STANDARD_KEYWORDS = [
    "wightman", "killing", "cartan", "classification",
    "dynkin", "picard", "lindelof", "picard-lindelof",
    "hille-yosida", "glimm", "jaffe", "reed", "simon",
    "streater", "kobayashi", "nomizu", "lieb", "ruskai",
    "landauer", "bekenstein", "malament",
    "carneiro", "lean4lean",
]

# Keywords that signal physics reference annotations
REFERENCE_PATTERNS = [
    r"TEXTBOOK:", r"PAPER:", r"doi:", r"arXiv:",
    r"Reference:", r"REFERENCE:",
]

# Authoritative Mathlib-debt axiom names. Loaded once at module import time
# from `PhysProof/Axioms/MathLibDebt.lean`. See `load_mathlib_debt_items` for
# rationale (session 333).
MATHLIB_DEBT_NAMES = load_mathlib_debt_items()

# Authoritative frontier-research axiom names. Loaded once at module import
# time. See `load_frontier_research_items` for rationale (session 341).
FRONTIER_RESEARCH_NAMES = load_frontier_research_items()

# Authoritative kernel-refuted axiom set, loaded once at module import time
# from `.refuted-axioms.json` (the s887 reform-R2 registry).
REFUTED_AXIOMS = load_refuted_axioms()

# s919 degenerate-statement LABEL set (not a level; see loader docstring).
DEGENERATE_STATEMENT_NAMES = load_degenerate_statement_items()


def find_all_axioms():
    """Find all `axiom` declarations in PhysProof/**/*.lean files."""
    axioms = []
    # Canonical census regex from _lean_decl_re — includes `private axiom`
    # and same-line attributes, which the old `^axiom` copy missed.
    axiom_re = AXIOM_RE

    for filepath in sorted(glob.glob(os.path.join(LEAN_DIR, '**/*.lean'),
                                     recursive=True)):
        rel = os.path.relpath(filepath, PROJECT_DIR)
        with open(filepath, encoding='utf-8', errors='replace') as f:
            content = f.read()
        lines = content.split('\n')
        # Scan the CODE view: comments and string literals blanked, shape
        # preserved (prop-2026-08-04-001 — the phantom 'contagion.' axiom
        # was a string-literal continuation line).
        code_view, _prose = split_code_and_prose(content)
        code_lines = code_view.split('\n')

        for m in axiom_re.finditer(code_view):
            name = m.group("name")
            line_num = code_view[:m.start()].count('\n') + 1

            # Line-anchored check against the code view, so prose that
            # happens to start a raw line can never qualify.
            raw_line = code_lines[line_num - 1] if line_num <= len(code_lines) else ""
            if not AXIOM_LINE_RE.match(raw_line):
                continue

            # Identifier-shape safety net: a real Lean axiom name never ends
            # with '.' and never contains whitespace.
            if not _IDENT_SHAPE_RE.match(name) or name.endswith('.'):
                continue

            # Grab context: 15 lines before and 5 lines after for classification
            ctx_start = max(0, line_num - 16)
            ctx_end = min(len(lines), line_num + 5)
            context = '\n'.join(lines[ctx_start:ctx_end]).lower()

            # Check if this axiom line is inside a block comment /- ... -/
            # Count open/close block comments before this line
            prefix = content[:m.start()]
            open_blocks = prefix.count('/-')
            close_blocks = prefix.count('-/')
            if open_blocks > close_blocks:
                continue  # inside a block comment

            # Extract the conclusion type (rough heuristic: text after the last ':')
            # Look at lines from this axiom decl until next blank line or next decl
            decl_lines = []
            for i in range(line_num - 1, min(line_num + 20, len(lines))):
                decl_lines.append(lines[i])
                # Stop at blank line, next top-level decl, or end of file
                if i > line_num - 1 and lines[i].strip() == '':
                    break
                if (i > line_num - 1 and len(lines[i]) > 0 and
                        not lines[i][0].isspace() and
                        not lines[i].startswith('--') and
                        not lines[i].startswith('/-')):
                    break
            decl_text = '\n'.join(decl_lines)

            axioms.append({
                'name': name,
                'file': rel,
                'line': line_num,
                'context': context,
                'decl_text': decl_text,
            })

    return axioms


def classify_axiom(ax):
    """Classify a single axiom by epistemic level."""
    name = ax['name']
    filepath = ax['file']
    context = ax['context']
    decl_text = ax['decl_text']

    # Level 0: Lean kernel axioms
    if name in KERNEL_AXIOMS or name.startswith("Quot."):
        return 0, f"Lean kernel axiom: {name}"

    # Level 7: KERNEL-REFUTED. Checked first after the kernel axioms, ahead of
    # every other rule, because a refuted axiom may also be listed in
    # mathlibDebtItems or carry textbook references in its docstring, and
    # either would otherwise dress it as debt or as standard physics. `False`
    # is derivable from it, so it carries no warrant at any level.
    if name in REFUTED_AXIOMS:
        rec = REFUTED_AXIOMS[name]
        decls = ", ".join(str(d) for d in (rec.get('refutation_decls') or []))
        return 7, (f"KERNEL-REFUTED in session {rec.get('refuted_session', '?')}: "
                   "False is derivable from this axiom as stated. Not Mathlib "
                   "debt, not a proof gap -- warrant-empty. Refutation: "
                   f"{decls or '(see .refuted-axioms.json)'}")

    # Level 4 (Physics Extended): frontier-research axioms.
    # This MUST be checked BEFORE the L5 placeholder rule, because most
    # frontier-research items use the bare-Prop placeholder pattern
    # (`opaque P : Prop; axiom P.placeholder : P`) and would otherwise
    # be classified as L5 by the name-contains-placeholder rule.
    # Session 341: introduced for the all-pillars-shaped campaign's L5
    # audit slice, distinguishing deliberately deferred research-frontier
    # claims from removable L5 placeholders.
    if name in FRONTIER_RESEARCH_NAMES:
        return 4, "Listed in PhysProof.Axioms.frontierResearchItems (frontier-research)"

    # Level 2 (Mathlib Debt): also checked before the L5 placeholder rule,
    # so that bare-Prop placeholder axioms ALSO get the mathlib-debt
    # classification when listed in `mathlibDebtItems`. Session 342: needed
    # for the L5 audit phase 2 where Mathlib-side items like
    # ClebschGordanDecompHolds + LieGroupRepIsSmooth use the
    # bare-Prop pattern but have a real Mathlib-side referent.
    if name in MATHLIB_DEBT_NAMES:
        return 2, "Listed in PhysProof.Axioms.mathlibDebtItems (debt-tracked)"

    # Level 5: Placeholder / vacuous axioms
    # Check for True conclusion or @[nolint vacuousDecl]
    if '@[nolint vacuousdecl]' in context:
        return 5, "Has @[nolint vacuousDecl] annotation"
    if 'placeholder' in name.lower() or 'stub' in name.lower():
        return 5, f"Name contains placeholder/stub"
    # Check if conclusion is literally `: True` or `→ True`
    decl_lower = decl_text.lower().strip()
    # Match patterns like ": True" or "→ True" at end of meaningful content
    true_re = re.compile(r'(?:→|:)\s*True\s*(?:--.*)?$', re.MULTILINE)
    if true_re.search(decl_text):
        return 5, "Conclusion is True (placeholder)"
    # Also check for `True` as the main conclusion with no meaningful conditions
    if re.search(r':\s*\n?\s*True\b', decl_text):
        return 5, "Conclusion is True (placeholder)"

    # Level 2: Mathlib debt axioms
    if 'MathLibDebt' in filepath or 'mathlibDebt' in name.lower():
        return 2, f"Axiom in MathLibDebt infrastructure"
    # Authoritative Mathlib-debt list — names declared in `mathlibDebtItems`
    # within `PhysProof/Axioms/MathLibDebt.lean`. It was written for the debt
    # axioms that follow the "declare adjacent to consumer" convention (12 of
    # them when session 333 added the rule), e.g. the private
    # `son_simple_axiom` and `psu_simple_axiom` in
    # `Algebra/LieGroup/SOConnectivity.lean`, each discharged by a lemma a few
    # lines below it.
    # Two older examples are still listed (so still L2) but carry findings:
    # `transferMatrix_spectral_square_root_exists` in `TransferMatrix.lean`
    # (s919: labelled degenerate, provable as typed; the label moves no
    # level), and the Cubitt-Perez-Wolf trio in
    # `Targets/SpectralGapUndecidability.lean`, whose `_halting` member
    # asserts the mirror image of CPW Theorem 1 (in-file note, s803;
    # prop-2026-08-09-001 expired unapplied; s919 sweep: UNDETERMINED).
    # Session 333 added this rule after a stratification audit showed the
    # narrow file-path rule was missing 12 of 18 declared debt items.
    # (Until s919 the first example here was `hermitian_eigenvalues₀_continuous`
    # in `NeuralGapDetection.lean`; s919 proved it as a theorem.)
    # Since s342 the identical check above the L5 placeholder rule fires
    # first, so this line is a backstop that no listed name reaches; the
    # classification described here now happens there.
    if name in MATHLIB_DEBT_NAMES:
        return 2, "Listed in PhysProof.Axioms.mathlibDebtItems (debt-tracked)"
    # Metatheory/Soundness axioms are about Lean's own kernel -- known math
    if 'Metatheory/Soundness' in filepath:
        return 2, "Lean kernel metatheory (proved in Lean4Lean, axiomatized here)"

    # Level 3: Physics standard -- well-established physics
    # Check for physics reference keywords in nearby context
    has_reference = False
    for pat in REFERENCE_PATTERNS:
        if re.search(pat, context, re.IGNORECASE):
            has_reference = True
            break

    physics_score = 0
    matched_keywords = []
    for kw in PHYSICS_STANDARD_KEYWORDS:
        if kw in context:
            physics_score += 1
            matched_keywords.append(kw)

    # -- Specific name-based level 2 overrides (before generic reference checks) --

    # IsDefEq and related metatheory (catch any missed by file check)
    if 'IsDefEq' in name or 'typeCheck' in name:
        return 2, "Lean kernel metatheory (proved in Lean4Lean)"

    # -- Specific name-based level overrides (before generic reference checks) --

    # Horizontal lift ODE axioms -- Picard-Lindelof assertions that are
    # *provably unprovable* in the current placeholder framework because
    # pathVelocity_coords is opaque and P lacks SmoothManifoldWithCorners
    # structure. Demoted to Level 5 (Placeholder) in session 252 after a
    # thorough effort-protocol investigation: no construction of σ can force
    # the axiomatic pathVelocity_coords σ to land in ker(ω), and no
    # counter-proof of uniqueness exists either. Discharge requires wiring
    # Mathlib's ODE.PicardLindelof against a real TangentSpace built on a
    # smooth manifold -- architectural upgrade, not a proof task.
    if name in ('horizontalLift_ode_existence', 'horizontalLift_ode_uniqueness'):
        return 5, ("Placeholder: ODE theorem unprovable without "
                   "SmoothManifoldWithCorners on P + Mathlib ODE.PicardLindelof "
                   "(session 252 analysis)")
    # Note: `pathVelocity_coords_property` was hard-coded L5 here in s346.
    # Session 348 iter 3 promoted it to L2 by listing it in
    # `mathlibDebtItems` (PhysProof/Axioms/MathLibDebt.lean) — the
    # Mathlib referent is named and concrete (MFDeriv +
    # SmoothManifoldWithCorners), so the rule above (line 240
    # `name in MATHLIB_DEBT_NAMES`) now classifies it L2 cleanly.
    # Any *other* future `pathVelocity*`-named placeholders that aren't
    # listed in mathlibDebtItems will fall through to the generic
    # placeholder rules below.

    # Hermite function integral bounds -- established math, axiomatized for convenience
    if 'hermiteFunction' in name:
        return 4, "Hermite function bound (established analysis, axiomatized for plumbing)"

    # -- Level 3: Specific well-known physics axiom patterns --

    well_known_patterns = [
        ('compact_simple_classification', "Killing-Cartan classification theorem"),
        # retired s919 (theorem): `strongSubadditivity_axiom` is now a theorem,
        # so this pattern matches no live axiom. Kept so a future axiom that
        # reuses the name is classified as before.
        ('strongSubadditivity', "Lieb-Ruskai strong subadditivity (1973)"),
        ('computation_is_physical', "Landauer's principle (empirically verified)"),
        ('physics_is_computable', "Church-Turing-Deutsch thesis"),
        ('adjointFieldMap_exists', "Wightman axiom: adjoint field existence"),
        ('OSHamiltonian', "OS reconstruction (Glimm-Jaffe, Hille-Yosida)"),
    ]
    for pattern, reason in well_known_patterns:
        if pattern in name:
            return 3, f"Physics standard: {reason}"

    # G2, E8, Spin10 type/instance axioms: these are mathematical objects
    # whose existence is established by the Killing-Cartan classification
    group_type_axioms = ['G₂', 'E₈', 'Spin10']
    for grp in group_type_axioms:
        if grp in name or grp.replace('₂', '2').replace('₈', '8') in name:
            if any(kw in name.lower() for kw in ['inst', 'group', 'topological',
                                                   't2space', 'compact']):
                return 3, f"Instance axiom for {grp} (Killing-Cartan classification)"
            # The type declaration itself
            if name in ('G₂', 'E₈', 'Spin10'):
                return 3, f"Type axiom for {grp} (Killing-Cartan classification)"

    # GUT embedding axioms with references
    gut_embeddings = ['inclSU5_Spin10', 'inclPS_Spin10',
                      'inclSU5_Spin10_injective']
    if name in gut_embeddings:
        return 3, "GUT embedding (Baez-Huerta, standard representation theory)"

    # If strong physics references exist in context
    if has_reference and physics_score >= 2:
        return 3, f"Physics standard (references: {', '.join(matched_keywords[:3])})"

    # If it has good references but lower physics score
    if has_reference and physics_score >= 1:
        return 4, f"Physics extended (some references: {', '.join(matched_keywords[:3])})"

    # Default: level 4 (physics extended / construction axiom)
    return 4, f"Unclassified axiom (default level 4)"


def load_sorry_db():
    """Load .sorry-db and return nodes and sorrys."""
    if not os.path.exists(SORRY_DB):
        print("WARNING: .sorry-db not found", file=sys.stderr)
        return [], []
    with open(SORRY_DB, encoding='utf-8') as f:
        db = json.load(f)
    return db.get('nodes', []), db.get('sorrys', [])


def load_contagion_db():
    """Load .contagion-db and return chains."""
    if not os.path.exists(CONTAGION_DB):
        print("WARNING: .contagion-db not found", file=sys.stderr)
        return []
    with open(CONTAGION_DB, encoding='utf-8') as f:
        db = json.load(f)
    return db.get('chains', [])


def build_axiom_file_map(classified_axioms):
    """Map file paths to their axiom classifications."""
    file_axioms = defaultdict(list)
    for ax in classified_axioms:
        file_axioms[ax['file']].append(ax)
    return file_axioms


def compute_trust_scores(nodes, classified_axioms, sorrys):
    """Compute trust score for each node via BFS through dependency graph."""
    # Build file -> axioms map
    file_axioms = build_axiom_file_map(classified_axioms)

    # Build node lookup and adjacency (blockedBy = upstream dependencies)
    node_by_id = {}
    for n in nodes:
        node_by_id[n['id']] = n

    # Build open sorry set (by file)
    open_sorry_files = set()
    for s in sorrys:
        if s.get('status') not in ('done',):
            open_sorry_files.add(s.get('file', ''))

    # For each node, BFS backward through blockedBy to find all upstream nodes
    trust_scores = []
    for node in nodes:
        visited = set()
        queue = deque([node['id']])
        visited.add(node['id'])
        max_level = 1  # default: Mathlib (level 1 = trusted)
        axioms_in_closure = []

        while queue:
            nid = queue.popleft()
            n = node_by_id.get(nid)
            if n is None:
                continue

            # Check if this node's file contains axioms
            nfile = n.get('file', '')
            if nfile in file_axioms:
                for ax in file_axioms[nfile]:
                    if ax['level'] > max_level:
                        max_level = ax['level']
                    axioms_in_closure.append(ax['name'])

            # Check if this node has open sorrys (level 6)
            if n.get('sorry_count', 0) > 0 and n.get('status') != 'done':
                if max_level < 6:
                    max_level = 6
                    axioms_in_closure.append(f"[open sorry in {nid}]")

            # Check if the node's file has open sorrys via sorry-db
            if nfile in open_sorry_files and n.get('status') != 'done':
                if max_level < 6:
                    max_level = 6

            # Traverse upstream
            for dep in n.get('blockedBy', []):
                if dep not in visited:
                    visited.add(dep)
                    queue.append(dep)

        # Deduplicate axioms_in_closure
        seen = set()
        unique_axioms = []
        for a in axioms_in_closure:
            if a not in seen:
                seen.add(a)
                unique_axioms.append(a)

        trust_scores.append({
            'node_id': node['id'],
            'trust_level': max_level,
            'trust_name': LEVEL_NAMES.get(max_level, f"Level {max_level}"),
            'axioms_in_closure': unique_axioms,
        })

    return trust_scores


def print_summary(classified_axioms, trust_scores, file=sys.stderr):
    """Print a readable summary."""
    print("\n" + "=" * 65, file=file)
    print("  AXIOM STRATIFICATION REPORT", file=file)
    print("=" * 65, file=file)

    # Group axioms by level
    by_level = defaultdict(list)
    for ax in classified_axioms:
        by_level[ax['level']].append(ax)

    total = len(classified_axioms)
    print(f"\nTotal axiom declarations found: {total}", file=file)
    print(file=file)

    for level in sorted(by_level.keys()):
        axs = by_level[level]
        name = LEVEL_NAMES.get(level, f"Level {level}")
        print(f"  Level {level} - {name} ({len(axs)}):", file=file)
        for ax in sorted(axs, key=lambda a: a['name']):
            short_file = ax['file'].replace('PhysProof/', '')
            print(f"    {ax['name']:<45} {short_file}", file=file)
        print(file=file)

    # Trust score summary
    print("-" * 65, file=file)
    print("  TRUST SCORE DISTRIBUTION (per .sorry-db node)", file=file)
    print("-" * 65, file=file)

    level_counts = defaultdict(int)
    for ts in trust_scores:
        level_counts[ts['trust_level']] += 1

    for level in sorted(level_counts.keys()):
        name = LEVEL_NAMES.get(level, f"Level {level}")
        count = level_counts[level]
        bar = "#" * min(count, 50)
        print(f"  Level {level} ({name:<18}): {count:>4}  {bar}", file=file)

    # Average trust level
    if trust_scores:
        avg = sum(ts['trust_level'] for ts in trust_scores) / len(trust_scores)
        print(f"\n  Average trust level: {avg:.2f}", file=file)
        n01 = sum(1 for ts in trust_scores if ts['trust_level'] <= 1)
        n3p = sum(1 for ts in trust_scores if ts['trust_level'] >= 3)
        print(f"  Nodes at level 0-1 (fully trusted):  {n01}", file=file)
        print(f"  Nodes at level 3+  (physics axioms): {n3p}", file=file)

    # Highlight level 5/6 axioms
    l5 = by_level.get(5, [])
    l6 = by_level.get(6, [])
    if l5 or l6:
        print(file=file)
        print("  ATTENTION: Placeholder/sorry axioms found:", file=file)
        for ax in l5:
            print(f"    [PLACEHOLDER] {ax['name']} -- {ax['reason']}", file=file)
        for ax in l6:
            print(f"    [OPEN SORRY]  {ax['name']} -- {ax['reason']}", file=file)

    print("\n" + "=" * 65, file=file)
    print(f"  Output: .axiom-stratification.json", file=file)
    print("=" * 65 + "\n", file=file)


def main():
    parser = argparse.ArgumentParser(description="Classify PhysProof axioms by epistemic level")
    parser.add_argument('--json', action='store_true', help='Suppress stderr summary')
    args = parser.parse_args()

    os.chdir(PROJECT_DIR)

    # Step 1: Find and classify all axiom declarations
    raw_axioms = find_all_axioms()
    classified_axioms = []
    for ax in raw_axioms:
        level, reason = classify_axiom(ax)
        classified_axioms.append({
            'name': ax['name'],
            'file': ax['file'],
            'line': ax['line'],
            'level': level,
            'level_name': LEVEL_NAMES.get(level, f"Level {level}"),
            'reason': reason,
            'degenerate_statement': ax['name'] in DEGENERATE_STATEMENT_NAMES,
        })

    # Step 2: Compute trust scores from .sorry-db dependency graph
    nodes, sorrys = load_sorry_db()
    trust_scores = compute_trust_scores(nodes, classified_axioms, sorrys)

    # Step 3: Compute stats
    by_level = defaultdict(int)
    for ax in classified_axioms:
        by_level[ax['level']] += 1

    avg_trust = 0.0
    n01 = 0
    n3p = 0
    if trust_scores:
        avg_trust = sum(ts['trust_level'] for ts in trust_scores) / len(trust_scores)
        n01 = sum(1 for ts in trust_scores if ts['trust_level'] <= 1)
        n3p = sum(1 for ts in trust_scores if ts['trust_level'] >= 3)

    output = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "axioms": [
            {
                "name": ax['name'],
                "file": ax['file'],
                "line": ax['line'],
                "level": ax['level'],
                "level_name": ax['level_name'],
                "reason": ax['reason'],
                "degenerate_statement": ax['degenerate_statement'],
            }
            for ax in sorted(classified_axioms, key=lambda a: (a['level'], a['name']))
        ],
        "trust_scores": sorted(trust_scores, key=lambda t: (-t['trust_level'], t['node_id'])),
        "stats": {
            "total_axioms": len(classified_axioms),
            "by_level": {str(k): v for k, v in sorted(by_level.items())},
            # avg_trust_level averages NODE trust (max level in each node's
            # import closure), not axiom levels — kept under its historical
            # name for check-doc-freshness / release-audit, duplicated under
            # the unambiguous name, and joined by the axiom-population average
            # (s724: a reader mistook 2.3 for the axiom mean, which is 3.18).
            "avg_trust_level": round(avg_trust, 2),
            "avg_node_trust_level": round(avg_trust, 2),
            "avg_axiom_level": round(
                sum(a['level'] for a in classified_axioms) / len(classified_axioms), 2
            ) if classified_axioms else 0.0,
            "nodes_total": len(trust_scores),
            "nodes_at_level_0_1": n01,
            "nodes_at_level_3_plus": n3p,
            # s919: a label count, independent of by_level. `unmatched` is the
            # tripwire for a listed name with no live axiom declaration.
            "degenerate_statement_count": sum(
                1 for a in classified_axioms if a['degenerate_statement']),
            "degenerate_statement_unmatched": sorted(
                DEGENERATE_STATEMENT_NAMES - {a['name'] for a in classified_axioms}),
        },
    }

    # Write output
    with open(OUTPUT, 'w', encoding='utf-8') as f:
        json.dump(output, f, indent=2, ensure_ascii=False)

    # Print summary
    if not args.json:
        print_summary(classified_axioms, trust_scores)
    else:
        print(json.dumps(output, indent=2, ensure_ascii=False))


if __name__ == '__main__':
    main()
