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

/- PLAIN
Imagine a quality inspector who, before letting any flagship contract leave the building, doesn't read the signature but checks that the contract still **says something** — stamping the ones whose terms are intact and rejecting any one quietly blanked down to "I promise that something exists." This file runs exactly that check, at compile time, on the project's four headline results: it fails the whole build if any of their conclusions has been silently softened into a do-nothing statement. The honesty seal is the **assert_not_vacuous** command, and the file's only job is to keep passing it.
confidence: 80
breaks: A 'blank page' suggests an empty conclusion, but a vacuous statement can be symbol-rich yet content-free (True, a reflexive a R a, a forced-witness exists x, x = c); the seal also guards only these four named theorems, not the whole library.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="9" y="15" width="27" height="48" rx="2.5" stroke="var(--text2)" />
  <line x1="14" y1="27" x2="31" y2="27" stroke="var(--green)" />
  <line x1="14" y1="35" x2="29" y2="35" stroke="var(--green)" />
  <line x1="14" y1="43" x2="31" y2="43" stroke="var(--green)" />
  <circle cx="22" cy="54" r="6" stroke="var(--green)" />
  <polyline points="19,54 21.5,56.5 26,50.5" stroke="var(--green)" stroke-width="2" />
  <rect x="44" y="15" width="27" height="48" rx="2.5" stroke="var(--text2)" />
  <line x1="49" y1="33" x2="66" y2="33" stroke="var(--amber)" />
  <line x1="51" y1="46" x2="64" y2="59" stroke="var(--red)" />
  <line x1="64" y1="46" x2="51" y2="59" stroke="var(--red)" />
</svg>
-/

import PhysProof.Util.AssertNotVacuous
import PhysProof.Foundations.Awareness.PhysProof
import PhysProof.Foundations.Awareness.Rich
import PhysProof.Targets.DigitalPhysicsBootstrap
import PhysProof.Targets.MassGapFromLattice
import PhysProof.Targets.NeuralVerification

-- AWARENESS capstone (honest companion, sorry-free since s258): IsAware ε with
-- real conditions, not ∃ _, True.
assert_not_vacuous PhysProof.Awareness.physproof_isAware_unconditional

-- Rich-grade capstone (s706): four rich conditions over the BF-witnessed
-- system — the statement must never soften to a trivial conclusion.
assert_not_vacuous PhysProof.Awareness.physproof_isAwareRich

-- It-from-Bit / Bell: ruling out the local-hidden-variable misreading — a
-- genuine non-existence claim, not a vacuous one.
assert_not_vacuous PhysProof.it_from_bit_not_LHV_unconditional

-- Lattice → Wightman (mass-gap road): the strong unconditional form carries a
-- real reconstruction conclusion.
assert_not_vacuous PhysProof.lattice_to_wightman_unconditional_strong

-- Universal approximation (neural verification): a real approximation bound.
assert_not_vacuous PhysProof.universal_approximation_scalar_unconditional
