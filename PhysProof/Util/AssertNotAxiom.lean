/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: assert_not_axiom
label: assert_not_axiom command
phase: 0
difficulty: easy
blocks:
blockedBy:
desc: A build-gated command that fails compilation if a declaration transitively depends on a named axiom. The mechanical certificate behind axiom-retirement claims.
relevance: Axiom retirement (e.g. the ST-A continuous-f route off weighted_stepFun_L2_convergence) needs a fail-closed witness. assert_no_sorry checks sorryAx; this checks any named axiom, so "this declaration no longer uses axiom X" becomes a compile error if it ever regresses.
ref: Lean.collectAxioms, Mathlib.Util.AssertNoSorry
links:
  - de Moura & Ullrich, The Lean 4 Theorem Prover and Programming Language, CADE 28 (2021) | https://doi.org/10.1007/978-3-030-79876-5_37 | paper
integrity: 100
findings: 0
contagion: 0
---
# assert_not_axiom

A build-gated command asserting a declaration is free of a named axiom.
-/

/- NARRATIVE
Mathlib ships `assert_no_sorry`, which fails the build if a declaration
transitively reaches `sorryAx`. PhysProof's honest-count framework needs the
same fail-closed discipline one level up: when we claim a declaration has been
moved *off* a specific named axiom (axiom retirement — e.g. the continuous-f
route that avoids `weighted_stepFun_L2_convergence`), that claim should be a
compile error if it ever regresses, not a docstring promise. `assert_not_axiom
foo uses bar` collects the axioms `foo` transitively depends on and throws if
`bar` is among them. It is the mechanical certificate behind every
"axiom-free route" sentence in the codebase.
-/

/- PLAIN
This is a label-checker for proofs: you state "this result no longer relies on assumption X," and the **assert_not_axiom** command refuses to compile the whole project the moment that result quietly starts leaning on X again. It works like a strict allergy check on a recipe — starting from the finished dish it fans out through every ingredient the item depends on, and if the forbidden one shows up anywhere down the chain it stops the line instead of letting the dish out the door, while a clean branch passes.
confidence: 85
breaks: the tree depicts a transitive dependency scan but the nodes are logical axioms traced by Lean's collectAxioms, not literal recipe ingredients, and the file holds no physics content (it is pure build infrastructure).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="10" r="4" fill="var(--green)" stroke="var(--green)"/>
  <line x1="38" y1="13" x2="26" y2="26" stroke="var(--text2)"/>
  <line x1="42" y1="13" x2="54" y2="26" stroke="var(--text2)"/>
  <circle cx="24" cy="29" r="3.4" stroke="var(--text2)"/>
  <circle cx="56" cy="29" r="3.4" stroke="var(--text2)"/>
  <line x1="24" y1="32.4" x2="24" y2="46" stroke="var(--red)" stroke-width="2.4"/>
  <line x1="56" y1="32.4" x2="56" y2="45" stroke="var(--green)"/>
  <circle cx="24" cy="50" r="3.4" fill="var(--red)" stroke="var(--red)"/>
  <line x1="24" y1="53.4" x2="24" y2="58" stroke="var(--red)"/>
  <circle cx="24" cy="64" r="6" stroke="var(--red)"/>
  <line x1="20" y1="60" x2="28" y2="68" stroke="var(--red)"/>
  <polyline points="51,48 55,52 61,43" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: de Moura & Ullrich, "The Lean 4 Theorem Prover and Programming Language", CADE 28 (2021)
  url: https://doi.org/10.1007/978-3-030-79876-5_37
  doi: 10.1007/978-3-030-79876-5_37
  "Meta-programming facilities (CommandElabM, environment access) used here"

REFERENCE: Mathlib.Util.AssertNoSorry (David Renshaw, 2023)
  "The `assert_no_sorry` command this one is modelled on; both use Lean.collectAxioms"
-/

import Lean.Elab.Command
import Lean.Util.CollectAxioms

open Lean Elab Command

/-- `assert_not_axiom foo uses bar` throws an elaboration error if the
declaration `foo` transitively depends on the axiom `bar`.

This is the axiom-level analogue of Mathlib's `assert_no_sorry` (which checks
only `sorryAx`). It is the fail-closed witness for axiom-retirement claims: if
a refactor that moved `foo` off axiom `bar` is ever undone, the build breaks
here instead of the regression passing silently.

Both identifiers are resolved as global constants, so the usual
disambiguation and `open`-namespace rules apply. -/
elab "assert_not_axiom " n:ident " uses " ax:ident : command => do
  let name ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo n
  let axName ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo ax
  let axs ← collectAxioms name
  if axs.contains axName then
    throwError
      "assert_not_axiom failed: '{name}' transitively depends on axiom '{axName}'"

/-- Does the axiom name `a` match the fully-qualified logical name `pat`?

Either exactly (public axioms), or as a strict dot-suffix (axioms declared
`private` in another module: Lean's private-name mangling prepends
`_private.<module>.<idx>` and keeps the full logical name as a suffix, e.g.
`_private.….0.PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom`). -/
private def axiomNameMatches (pat : String) (a : Name) : Bool :=
  a.toString == pat || a.toString.endsWith ("." ++ pat)

/-- `assert_not_axiom_matching foo uses "Full.Logical.Name"` — the
string-matching sibling of `assert_not_axiom`, for pinning against axioms
that `realizeGlobalConst` cannot resolve because they are declared
`private` in another module (s731 wrote it for the second PVM axiom
`integralBounded_indicatorBdd_tendsto_axiom`, then private in
PVMIntegration.lean -- kernel-refuted s803, deleted s905 -- so the clamp-calculus double-axiom certificates needed
this form). Matches collected axioms by exact fully-qualified name or by
private-mangled dot-suffix.

**Rot guard**: a rename of the target axiom makes these pins silently
vacuous (no resolution error fires, unlike the `ident` form). ALWAYS pair
a block of these with one `assert_uses_axiom_matching` positive-control
line on a declaration known to carry the axiom — the control line then
breaks the build on rename. -/
elab "assert_not_axiom_matching " n:ident " uses " ax:str : command => do
  let name ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo n
  let pat := ax.getString
  let axs ← collectAxioms name
  for a in axs do
    if axiomNameMatches pat a then
      throwError
        "assert_not_axiom_matching failed: '{name}' transitively depends on axiom '{a}' (matches '{pat}')"

/-- `assert_uses_axiom_matching foo uses "Full.Logical.Name"` — positive
control for `assert_not_axiom_matching`: fails the build if `foo` does
NOT transitively depend on an axiom matching the string. Placed on a
declaration known to carry the axiom, it guarantees the matching pattern
is still live, so the negative pins in the same file cannot rot into
vacuous truths after an axiom rename. -/
elab "assert_uses_axiom_matching " n:ident " uses " ax:str : command => do
  let name ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo n
  let pat := ax.getString
  let axs ← collectAxioms name
  unless axs.any (axiomNameMatches pat) do
    throwError
      "assert_uses_axiom_matching failed: '{name}' does NOT depend on any axiom matching '{pat}' — if that axiom was renamed or retired, update the paired assert_not_axiom_matching pins (they may now be vacuous)"
