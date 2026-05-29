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
