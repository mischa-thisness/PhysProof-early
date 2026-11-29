---
name: jacobi-liouville-inhouse
description: s852 — Jacobi/Liouville built in-house (Mathlib has neither); det_updateRow_sum is the whole algebraic half; Matrix def-barrier instance trick
metadata:
  type: project
---

**s852.** `PhysProof/Analysis/Matrix/DeterminantDerivative.lean` (8 theorems,
pure kernel): Jacobi's formula in row form —
`d/dt det (g t) = ∑_j det (g t with row j replaced by row j of g')` — and the
Liouville corollary `hasDerivWithinAt_det_of_mulLeft`: velocity `X·g t` gives
`(det g)' = trace X · det g`.

**Neither is in Mathlib.** No Jacobi formula, no `Differentiable`/`ContDiff`
instance for `Matrix.det`, and `det (exp A) = exp (trace A)` is an open TODO at
the head of `Analysis/Normed/Algebra/MatrixExponential.lean`. PhysProof had
nothing either (only 3×3 Cramer expansions in `SpecialOrthogonalGroup.lean`).

**Two reusable facts:**
1. `Matrix.det_updateRow_sum` is the entire algebraic half — replacing a row by
   a combination of rows scales det by that row's own coefficient, killing every
   off-diagonal and leaving the trace. Reach for it for any "det constant along
   a flow" argument (Wronskians, volume-preserving flows, one-parameter subgroups).
2. **`Matrix m n α` is a `def` over `m → n → α` and instance search will not
   unfold it.** `FiniteDimensional ℝ (Matrix m m ℂ)` and hence `CompleteSpace`
   both fail at the linfty_op norm; `inferInstanceAs (Module.Finite ℝ (m → m → ℂ))`
   fixes both in one line. `ContinuousStar` / `StarModule ℝ` / `NormedAlgebra ℝ`
   all resolve unaided — the difficulty is NOT where you budget it.

Consumers: `MatrixHorizontalLift.lean` §SpecialUnitary + §SUBridge —
`matrixLift_mem_specialUnitaryGroup_of_hasDerivWithinAt` is SU(n)-stay along
the lift ODE from a single matrix-valued hypothesis. The matrix-grade road now
reaches the actual Yang-Mills structure group.
