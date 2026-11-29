---
name: gap_vs_plumbing_bias
description: s864/s865 — I systematically over-estimate Mathlib MATHEMATICAL gaps and under-estimate PACKAGING/elaboration friction; price the plumbing, not the theorem
metadata:
  type: feedback
---

Measured bias across two consecutive sessions: the step priced as the session's
risk was the easiest, and every real cost was plumbing.

- **s864** — `hasDerivAt_exp_smul_const'`, `Complex.norm_mul_exp_arg_mul_I` and
  `ContDiff.continuous_deriv` all landed first try. The costs were Lean
  *elaboration order* (`refine … (by norm_num) …` elaborating a goal before `g`
  was determined) and an `omit`ted section variable that made `(𝔸 := 𝔸)` an
  error rather than a no-op.
- **s865** — `Quaternion.exp_of_re_eq_zero` was priced as the risk and was the
  easiest step. The one genuine Mathlib gap, `StarModule ℝ ℍ`, is *packaging*:
  `Quaternion.star_smul` proves the fact, nobody declared the instance. The
  other costs were `@[scoped simp]` lemmas silently withheld outside their
  namespace, and accessors living in `QuaternionAlgebra` rather than
  `Quaternion`.

**Why it matters:** the bias has a cost in both directions — it makes me plan
around the wrong obstacle, and it means the real one is only found when the
build says so.

**How to apply:** when scoping a target, budget the *elaboration and instance*
risk explicitly, not only the mathematical one. Concretely: check what the
statement's binders force before writing the proof, check whether needed simp
lemmas are `@[scoped simp]`, and grep for the *instance* as well as the
*theorem*. Pairs with [[inhouse_grep_before_mathlib]] (grep PhysProof first)
and [[disclaimer_is_not_a_fix]] (the defect is often in the packaging, not the
subject).
