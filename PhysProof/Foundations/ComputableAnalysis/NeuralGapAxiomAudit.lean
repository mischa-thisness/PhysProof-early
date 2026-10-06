/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: neural_gap_axiom_audit
label: Spectral-gap n≤4 axiom certificate
phase: 6
difficulty: easy
blocks:
blockedBy: neural_gap_detection
desc: A build-gated certificate that the n≤4 spectral-gap continuity theorems rest on the kernel axioms only. Written (s573) to pin them off the hermitian_eigenvalues₀_continuous axiom; that axiom is a theorem since s919, so the pins are now pure-kernel pins.
relevance: NeuralGapDetection states that its _for_n_le_4 continuity theorems are "axiom-free — does not consume hermitian_eigenvalues₀_continuous." That is a verifiable claim about what the kernel sees. This file turned that docstring promise into a compile error (s573); since s919, when the axiom became a theorem, it pins the three as pure kernel.
ref: PhysProof/Util/AssertNotAxiom.lean, NeuralGapDetection.lean
links:
  - de Moura & Ullrich, The Lean 4 Theorem Prover and Programming Language, CADE 28 (2021) | https://doi.org/10.1007/978-3-030-79876-5_37 | paper
integrity: 100
findings: 0
contagion: 0
---
# Spectral-gap n≤4 axiom certificate

A build-gated certificate that the `_for_n_le_4` spectral-gap continuity
theorems rest on the kernel axioms only (until s919: free of the then-axiom
`hermitian_eigenvalues₀_continuous`).
-/

/- NARRATIVE
`spectralGapMatrix_continuous` consumed `hermitian_eigenvalues₀_continuous`
(until s919 a Mathlib-debt axiom: continuity of Hermitian eigenvalues for general `n`).
Session 346 added `_for_n_le_4` companions that dispatch through the proven
small-`n` unconditional theorems (`spectralGapMatrix_n2/n3/n4_continuous_unconditional`)
and so avoid the axiom for the practical 1×1–4×4 cases — the "active-surface
shrinkage" payload. The docstrings call them "axiom-free."

After s573 that claim was no longer a docstring promise. Each `assert_not_axiom`
failed the build if the named theorem ever transitively re-acquired
`hermitian_eigenvalues₀_continuous`. This is the same mechanical-honesty
discipline `PVMIntegrationAxiomAudit.lean` applies to the continuous-f
integration route.

Session 919 proved `hermitian_eigenvalues₀_continuous` for every `n` (Weyl's
perturbation inequality), which made the old pins vacuous: a theorem cannot
appear in an axiom closure. They are now `assert_pure_kernel` pins, a stronger
claim the three theorems meet.
-/

/- PLAIN
Think of three **tripwires** stretched across a doorway, wired to an alarm bell: someone already promised 'no muddy boots come through here,' and these wires snap and ring the bell the moment anyone ever tracks mud in again. The file doesn't clean the floor or do the original work — each wire just guards one promise, making sure a claim that was true today can never quietly turn false tomorrow.
confidence: 80
breaks: The mud-and-bell captures the guard's trigger but not what is guarded (eigenvalue continuity for n≤4), nor that the alarm is a compile-time build failure rather than a runtime sound.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="24" y1="16" x2="56" y2="16" stroke="var(--text2)"/>
  <line x1="24" y1="16" x2="24" y2="68" stroke="var(--text2)"/>
  <line x1="56" y1="16" x2="56" y2="68" stroke="var(--text2)"/>
  <line x1="16" y1="68" x2="64" y2="68" stroke="var(--text2)"/>
  <line x1="24" y1="32" x2="56" y2="32" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="24" y1="44" x2="56" y2="44" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="24" y1="56" x2="56" y2="56" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="40" y1="16" x2="40" y2="13" stroke="var(--text2)"/>
  <circle cx="40" cy="10" r="3.2" stroke="var(--amber)"/>
  <line x1="35" y1="8" x2="32" y2="6" stroke="var(--amber)"/>
  <line x1="45" y1="8" x2="48" y2="6" stroke="var(--amber)"/>
  <polygon points="8,46 13,46 13,55 23,55 23,60 8,60" stroke="var(--red)"/>
</svg>
-/

import PhysProof.Foundations.ComputableAnalysis.NeuralGapDetection
import PhysProof.Util.AssertPureKernel

open PhysProof

-- Until session 919 these were three `assert_not_axiom … uses
-- hermitian_eigenvalues₀_continuous` lines. s919 proved that axiom, and a theorem
-- never appears in `collectAxioms`, so the old lines could no longer fail (a gate
-- that cannot fail, s852). They are replaced by the stronger claim the n ≤ 4
-- theorems now meet: no axiom beyond the kernel three at all.
assert_pure_kernel spectralGapMatrix_continuous_for_n_le_4
assert_pure_kernel continuous_gapExtendedScalar_for_n_le_4
assert_pure_kernel continuous_gapExtended_for_n_le_4
