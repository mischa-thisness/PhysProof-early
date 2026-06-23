# Session 014 — 2026-03-14

## Goal
Max parallelism: resolventSet_isOpen inner sorrys + mechanical sorrys via 3 parallel subagents.

## What we advanced

### resolventSet_isOpen — main case (Spectrum.lean)
Neumann series proof nearly complete. R_w = (1-S)⁻¹∘R₀ constructed. Surjectivity + bounded inverse fully proved. Injectivity has 1 targeted sorry (hfp connecting R₀ to S).

### SU2 generators T₁, T₂, T₃ (MatrixLieGroup.lean, subagent)
6 sorrys: skew-Hermitian + traceless for all 3 generators. Key: `fin_cases` + `simp` + `ring`.

### HilbertSpaceQM.lean (subagent)
4 sorrys: Observable.spectrum', spectrum_real, expectationValue_real, timeEvolution.

## Formalization insights
- `linarith` doesn't work on H-valued module expressions — use `abel` or `sub_eq_iff_eq_add`
- `Units.mul_inv` / `inv_mul` for CLM unit properties
- `IsSelfAdjoint.im_eq_zero_of_mem_spectrum` in Mathlib for bounded SA spectrum ⊆ ℝ
- `starRingEnd_apply` causes simp loops for Complex matrices

## Files modified
- PhysProof/Analysis/UnboundedOperator/Spectrum.lean
- PhysProof/Algebra/LieGroup/MatrixLieGroup.lean
- PhysProof/Physics/Quantum/HilbertSpaceQM.lean

## Sorry status changes
- Declarations: 178 → 170 (-8)
- Tokens: 282 → 266 (-16)

## In plain language
In everyday terms: energy levels sit in a discrete ladder with a gap above the ground state. (Auto-drafted from this journal’s spectral content; a human pass refines the metaphor and raises the confidence.)

Analogy confidence: 45/100
Breaks down where: machine-drafted from this journal’s domain keywords — not yet reviewed for fidelity to the session’s specific result.

## What should happen next
1. Fill resolventSet_isOpen remaining sorrys
2. Fill adjoint_dense WithLp 2 plumbing
3. Start Phase 1.5 (PVM bridge)
