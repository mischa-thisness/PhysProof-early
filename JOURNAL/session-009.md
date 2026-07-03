# Session 009 — 2026-03-13

## Goal
Close `spectrum_real` (the single highest-leverage proof target, stalled sessions 4-8) and stretch: `residualSpectrum_empty_of_isSelfAdjoint`.

## What we advanced

### spectrum_real (Spectrum.lean) — NEW
- **The spectrum of a self-adjoint operator is real.** ~100 lines, 0 sorry.
- **Strategy** (3 parts):
  1. **Closed range**: `IsSeqClosed` argument — preimages form Cauchy sequence (bounded-below estimate), converge in complete H, graph closedness of T gives limit in range.
  2. **Trivial orthogonal complement**: `range_shiftByScalar_orthogonal_eq_zero` → `Kᗮ = ⊥`.
  3. **K = ⊤**: `Submodule.orthogonal_eq_bot_iff` (requires `CompleteSpace K` from `IsClosed.completeSpace_coe`).
  4. **Bounded inverse**: `LinearMap.mkContinuous` with bound `1/|z.im|`.
- Key tactics: `IsSeqClosed.isClosed`, `Metric.cauchySeq_iff'`, `mem_closure_of_tendsto`, `filter_upwards`, `sub_eq_iff_eq_add`, `le_inv_mul_iff₀`, `nlinarith`.
- Broke a 5-session stall by writing proof from first principles instead of searching for "perfect" Mathlib API.

### residualSpectrum_empty_of_isSelfAdjoint (Spectrum.lean) — NEW
- **Self-adjoint operators have empty residual spectrum.** ~50 lines, 0 sorry.
- **Strategy**: Two cases for z ∈ residualSpectrum:
  - z.im ≠ 0: Reuses `range_shiftByScalar_orthogonal_eq_zero` for K⊥ = ⊥.
  - z.im = 0 (z real): Orthogonal y gives y ∈ D(T*) = D(T) with T*y = zy. So (T-z)y = 0. Since z ∉ pointSpectrum, y = 0.
- Then K⊥ = ⊥ → topologicalClosure = ⊤ → range is dense, contradicting residual spectrum.
- Key: `RCLike.conj_eq_iff_im` for conj(z) = z when z.im = 0.

## Formalization insights
- `_root_.IsClosed` needed in `UnboundedOperator` namespace (shadows our `IsClosed`)
- `Metric.cauchySeq_iff'` gives `dist (u n) (u N)` — subtraction order matters for `norm_sub_rev`
- `le_inv_mul_iff₀` (not `inv_mul_le_iff₀`) for `a ≤ c⁻¹ * b ↔ c * a ≤ b`
- `filter_upwards with n` cleanly replaces `Filter.eventually_of_forall` in current Mathlib
- `sub_eq_iff_eq_add` for vector space equations (linarith doesn't work on H-valued terms)
- Added import `Mathlib.Analysis.InnerProductSpace.Projection.Submodule` for `orthogonal_eq_bot_iff`

## In plain language
A self-adjoint operator is like a perfectly balanced two-pan scale, and this session proves such a scale can only ever settle on genuine real-number weights — never a fictional "sideways" or imaginary reading. The proof works by showing that if you nudge the target off the real number line by any amount, the mechanism can always be smoothly unwound (an inverse whose size is capped at 1 divided by how far off the line you pushed), so no off-line value can ever register. A companion result rules out blurry blind spots on the line itself: every real target is either hit exactly or approached arbitrarily closely, so the scale's reach leaves no dense gaps.
Analogy confidence: 80/100

## Sorry status changes
- `spectrum_real` → done (was open, 2 sorry tokens → 0)
- `residualSpectrum_empty_of_isSelfAdjoint` → done (was open, 1 sorry token → 0)

## Dependencies added
- `import Mathlib.Analysis.InnerProductSpace.Projection.Submodule`

## Duration
~38 minutes (20:15 → 20:53)
