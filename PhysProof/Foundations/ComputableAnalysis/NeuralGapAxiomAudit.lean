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
desc: A build-gated certificate that the n≤4 spectral-gap continuity theorems are free of the hermitian_eigenvalues₀_continuous axiom, as their docstrings claim. The active-surface-shrinkage payload, mechanically pinned.
relevance: NeuralGapDetection states that its _for_n_le_4 continuity theorems are "axiom-free — does not consume hermitian_eigenvalues₀_continuous." That is a verifiable claim about what the kernel sees. This file turns the docstring promise into a compile error if a future edit ever routes one of them back through the axiom.
ref: PhysProof/Util/AssertNotAxiom.lean, NeuralGapDetection.lean
links:
  - de Moura & Ullrich, The Lean 4 Theorem Prover and Programming Language, CADE 28 (2021) | https://doi.org/10.1007/978-3-030-79876-5_37 | paper
integrity: 100
findings: 0
contagion: 0
---
# Spectral-gap n≤4 axiom certificate

A build-gated certificate that the `_for_n_le_4` spectral-gap continuity
theorems are free of `hermitian_eigenvalues₀_continuous`.
-/

/- NARRATIVE
`spectralGapMatrix_continuous` consumes `hermitian_eigenvalues₀_continuous`
(the Mathlib-debt axiom: continuity of Hermitian eigenvalues for general `n`).
Session 346 added `_for_n_le_4` companions that dispatch through the proven
small-`n` unconditional theorems (`spectralGapMatrix_n2/n3/n4_continuous_unconditional`)
and so avoid the axiom for the practical 1×1–4×4 cases — the "active-surface
shrinkage" payload. The docstrings call them "axiom-free."

After s573 that claim is no longer a docstring promise. Each `assert_not_axiom`
below fails the build if the named theorem ever transitively re-acquires
`hermitian_eigenvalues₀_continuous`. Verified clean at creation. This is the
same mechanical-honesty discipline `PVMIntegrationAxiomAudit.lean` applies to
the continuous-f integration route.
-/

import PhysProof.Foundations.ComputableAnalysis.NeuralGapDetection
import PhysProof.Util.AssertNotAxiom

open PhysProof

assert_not_axiom spectralGapMatrix_continuous_for_n_le_4 uses hermitian_eigenvalues₀_continuous
assert_not_axiom continuous_gapExtendedScalar_for_n_le_4 uses hermitian_eigenvalues₀_continuous
assert_not_axiom continuous_gapExtended_for_n_le_4 uses hermitian_eigenvalues₀_continuous
