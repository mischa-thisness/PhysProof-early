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
Think of a machine you can run in reverse (invert) at one setting of a dial. The headline result proves that this reversibility doesn't sit on a knife's edge: nudge the dial a little and the machine is still reversible, so the region of good settings is an open cushion with no sharp boundary. The proof builds the reversed machine for a nudged setting by taking the one you already have and stacking a series of ever-smaller correction pieces that add up to the exact undo (a Neumann series). Two side tasks running in parallel separately certify that three rotation-generators are perfectly anti-symmetric and balanced (sum-to-zero along the diagonal), and that a quantum measurement always reads out an ordinary real number.
Analogy confidence: 74/100

## What should happen next
1. Fill resolventSet_isOpen remaining sorrys
2. Fill adjoint_dense WithLp 2 plumbing
3. Start Phase 1.5 (PVM bridge)
