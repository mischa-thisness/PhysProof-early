/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: capstone_vacuity_audit
label: Capstone vacuity certificate
phase: 11
difficulty: easy
blocks:
blockedBy: assert_not_vacuous
desc: A build-gated certificate that the headline _unconditional capstones have non-vacuous conclusions — they do not reduce to True or ∃ _, True. Locks the project's flagship honest results against a silent weakening of their statements.
relevance: The honest-count framework's whole point is that a proof's strength lives in its statement. A capstone "simplified" down to a trivially-true conclusion would pass every sorry census while proving nothing. assert_not_vacuous makes that regression a compile error for the four headline _unconditional theorems.
ref: PhysProof/Util/AssertNotVacuous.lean, detect-vacuous.py
links:
  - de Moura & Ullrich, The Lean 4 Theorem Prover and Programming Language, CADE 28 (2021) | https://doi.org/10.1007/978-3-030-79876-5_37 | paper
integrity: 100
findings: 0
contagion: 0
---
# Capstone vacuity certificate

A build-gated certificate that the headline `_unconditional` capstones
have non-vacuous conclusions.
-/

/- NARRATIVE
Core Principle 5 (honesty): "Preserve the strength of every type signature.
Weakening a conclusion to `True` or `∃ x, True` forfeits the proof's content."
This file makes that principle mechanical for the four headline
`_unconditional` capstones. Each `assert_not_vacuous` below fails the build if
the named theorem's conclusion ever reduces to `True` or a nested `∃ _, True`.

These four are the project's flagship "honest" results — the sorry-free /
axiom-discharged companions whose value is precisely that they say something
strong. A future refactor that quietly trades a hard conclusion for a
trivially-true one would sail past every sorry census; here it becomes a
compile error. The companion `assert_no_sorry` / `assert_not_axiom` guards live
with their own subsystems; this one guards statement strength.
-/

import PhysProof.Util.AssertNotVacuous
import PhysProof.Foundations.Awareness.PhysProof
import PhysProof.Targets.DigitalPhysicsBootstrap
import PhysProof.Targets.MassGapFromLattice
import PhysProof.Targets.NeuralVerification

-- AWARENESS capstone (honest companion, sorry-free since s258): IsAware ε with
-- real conditions, not ∃ _, True.
assert_not_vacuous PhysProof.Awareness.physproof_isAware_unconditional

-- It-from-Bit / Bell: ruling out the local-hidden-variable misreading — a
-- genuine non-existence claim, not a vacuous one.
assert_not_vacuous PhysProof.it_from_bit_not_LHV_unconditional

-- Lattice → Wightman (mass-gap road): the strong unconditional form carries a
-- real reconstruction conclusion.
assert_not_vacuous PhysProof.lattice_to_wightman_unconditional_strong

-- Universal approximation (neural verification): a real approximation bound.
assert_not_vacuous PhysProof.universal_approximation_scalar_unconditional
