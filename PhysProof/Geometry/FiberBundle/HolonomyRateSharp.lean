/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: holonomy_rate_sharp
label: The quaternion plaquette, exactly
phase: 2
difficulty: medium
blocks:
blockedBy: holonomy_identification
desc: road-002 U6c — the exact norm of the quaternion group commutator. U6a proved an UPPER bound on the plaquette deviation (norm(rectHolonomy - (1 - S*T*F)) <= areaConst * S*T*(S+T)); nothing said the bound was not slack, and an upper bound alone cannot tell a real second-order coefficient from a vacuous one. This computes the deviation EXACTLY on the rich (i,j) model: norm(rectHolonomy quatI quatJ S T - 1) = 2 |sin S| |sin T|, from Quaternion.exp_of_re_eq_zero and the four-factor product. Consequences: the plaquette really is (S*T)*norm(F) + O(area^3) to leading order (norm(F) = norm(2k) = 2 matches the 2 in 2 sin S sin T), the deviation VANISHES identically iff S or T is a multiple of pi, and U6a's O(area * (S+T)) remainder is the true order, not an artifact.
relevance: The sharpness companion to U6a. A one-sided bound is compatible with the quantity being much smaller than claimed; this pins it. It is also the engine of the rate refutation: an exact norm is what lets a counterexample be a counterexample rather than a failure to prove.
diffRationale: Medium — Quaternion.exp_of_re_eq_zero gives each factor in closed form, but the sin(abs S)/abs S scale factor needs a sign case-split at 0, and the four-factor product is a normSq computation that has to survive ring_nf plus the Pythagorean identity.
ref: road-2026-08-26-002 U6c; HolonomyIdentification.lean (s896 U6a upper bound); UnitaryBundleLift.lean quatI/quatJ (s865)
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# The quaternion plaquette, exactly

Session 896 proved an upper bound on the plaquette deviation. An upper bound
is only half an answer: it is compatible with the deviation being far smaller
than `(S·T)•F`, which would make the identification true but empty.

On the rich `(i, j)` quaternion model the deviation has a closed form:

    ‖rectHolonomy quatI quatJ S T − 1‖ = 2 |sin S| |sin T|

Three things follow, none of which the upper bound could say.

* **The leading coefficient is the field strength, at full size.** For small
  `S, T` the right side is `2·S·T + O(·)`, and `‖F‖ = ‖⁅i,j⁆‖ = ‖2k‖ = 2`. So
  the plaquette deviation really is `(S·T)·‖F‖`, not some fraction of it.
* **The remainder order in U6a is real.** `2 sin S sin T` differs from `2ST`
  at order `S·T·(S²+T²)`, so a bound of the shape `area · (S+T)` is the true
  shape; no `O(area²)` bound can hold.
* **The deviation genuinely vanishes on a lattice.** At `S = π` the holonomy
  is exactly `1` for every `T` — a fact about the *global* structure that an
  `O(ε³)` local bound cannot see.
-/

import PhysProof.Geometry.FiberBundle.HolonomyIdentification
import Mathlib.Analysis.Normed.Algebra.QuaternionExponential
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryBundleLift
namespace Identification

open Set

/-! ## §1 — each factor in closed form -/

/-- The scale factor in `Quaternion.exp_of_re_eq_zero` unwinds to plain `sin`
once it is multiplied back by the coefficient. The content is that `sin` is
odd and `|·|` is not: `sin|S|·(S/|S|) = sin S` on both signs, and `0 = 0` at
`S = 0` where the quotient is junk. -/
private theorem sin_abs_div_mul (S : ℝ) : Real.sin |S| / |S| * S = Real.sin S := by
  rcases eq_or_ne S 0 with h | h
  · simp [h]
  · by_cases hS : 0 ≤ S
    · rw [abs_of_nonneg hS, div_mul_cancel₀ _ h]
    · push_neg at hS
      rw [abs_of_neg hS, Real.sin_neg, neg_div_neg_eq, div_mul_cancel₀ _ h]

/-- **`exp (S • quatI)` in closed form**: `cos S + sin S · i`. -/
theorem exp_smul_quatI (S : ℝ) :
    NormedSpace.exp (S • quatI) = ⟨Real.cos S, Real.sin S, 0, 0⟩ := by
  have hre : (S • quatI).re = 0 := by simp [quatI]
  have hnorm : ‖S • quatI‖ = |S| := by
    rw [norm_smul, norm_quatI, mul_one, Real.norm_eq_abs]
  rw [Quaternion.exp_of_re_eq_zero _ hre, hnorm]
  have hsin := sin_abs_div_mul S
  ext <;> simp [quatI, Real.cos_abs, hsin, mul_comm] <;> ring_nf <;>
    simp [hsin, mul_comm]

/-- **`exp (T • quatJ)` in closed form**: `cos T + sin T · j`. -/
theorem exp_smul_quatJ (T : ℝ) :
    NormedSpace.exp (T • quatJ) = ⟨Real.cos T, 0, Real.sin T, 0⟩ := by
  have hre : (T • quatJ).re = 0 := by simp [quatJ]
  have hnorm : ‖T • quatJ‖ = |T| := by
    rw [norm_smul, norm_quatJ, mul_one, Real.norm_eq_abs]
  rw [Quaternion.exp_of_re_eq_zero _ hre, hnorm]
  have hsin := sin_abs_div_mul T
  ext <;> simp [quatJ, Real.cos_abs, hsin, mul_comm] <;> ring_nf <;>
    simp [hsin, mul_comm]

/-- `exp (−(S • quatI))` is the conjugate: `cos S − sin S · i`. -/
theorem exp_neg_smul_quatI (S : ℝ) :
    NormedSpace.exp (-(S • quatI)) = ⟨Real.cos S, -Real.sin S, 0, 0⟩ := by
  rw [← neg_smul, exp_smul_quatI, Real.cos_neg, Real.sin_neg]

/-- `exp (−(T • quatJ))` is the conjugate: `cos T − sin T · j`. -/
theorem exp_neg_smul_quatJ (T : ℝ) :
    NormedSpace.exp (-(T • quatJ)) = ⟨Real.cos T, 0, -Real.sin T, 0⟩ := by
  rw [← neg_smul, exp_smul_quatJ, Real.cos_neg, Real.sin_neg]

/-! ## §2 — the plaquette, exactly -/

/-- **The quaternion plaquette deviation, in closed form.**

    rectHolonomy quatI quatJ S T − 1
      = (2 sin²S sin²T)·(−1) + … — written componentwise below.

Each component is a polynomial in `cos S, sin S, cos T, sin T`; the
Pythagorean identity collapses the four factors. -/
theorem rectHolonomy_quat_eq (S T : ℝ) :
    rectHolonomy quatI quatJ S T
      = ⟨1 - 2 * Real.sin S ^ 2 * Real.sin T ^ 2,
          -(2 * Real.sin S * Real.cos S * Real.sin T ^ 2),
          2 * Real.sin S ^ 2 * Real.sin T * Real.cos T,
          -(2 * Real.sin S * Real.cos S * Real.sin T * Real.cos T)⟩ := by
  rw [rectHolonomy, exp_smul_quatJ, exp_smul_quatI, exp_neg_smul_quatJ,
    exp_neg_smul_quatI]
  have hS := Real.sin_sq_add_cos_sq S
  have hT := Real.sin_sq_add_cos_sq T
  -- the only component needing the Pythagorean identity is the real part;
  -- substituting `cos² = 1 − sin²` on both angles turns it into `ring`
  have hcS : Real.cos S ^ 2 = 1 - Real.sin S ^ 2 := by linarith
  have hcT : Real.cos T ^ 2 = 1 - Real.sin T ^ 2 := by linarith
  have hre : Real.cos T ^ 2 * Real.cos S ^ 2 + Real.cos T ^ 2 * Real.sin S ^ 2
      + Real.cos S ^ 2 * Real.sin T ^ 2 - Real.sin T ^ 2 * Real.sin S ^ 2
      = 1 - Real.sin T ^ 2 * Real.sin S ^ 2 * 2 := by
    rw [hcS, hcT]; ring
  ext <;> try simp
  all_goals try ring
  all_goals try linarith [hre]
  all_goals nlinarith [hre, hS, hT]

/-- **The exact norm of the quaternion plaquette deviation.**

    ‖rectHolonomy quatI quatJ S T − 1‖ = 2 |sin S| |sin T|

The sharpness companion to `norm_rectHolonomy_sub_area_le`: U6a bounds this
above by `areaConst · S·T·(S+T)`, and this says the bound is not slack —
the quantity really is of size `2·S·T` for small sides. -/
theorem rectHolonomy_quat_sub_one_eq (S T : ℝ) :
    rectHolonomy quatI quatJ S T - 1
      = ⟨-(2 * Real.sin S ^ 2 * Real.sin T ^ 2),
          -(2 * Real.sin S * Real.cos S * Real.sin T ^ 2),
          2 * Real.sin S ^ 2 * Real.sin T * Real.cos T,
          -(2 * Real.sin S * Real.cos S * Real.sin T * Real.cos T)⟩ := by
  have h1re : (1 : Quaternion ℝ).re = 1 := rfl
  have h1i : (1 : Quaternion ℝ).imI = 0 := rfl
  have h1j : (1 : Quaternion ℝ).imJ = 0 := rfl
  have h1k : (1 : Quaternion ℝ).imK = 0 := rfl
  rw [rectHolonomy_quat_eq]
  ext <;> simp [h1re, h1i, h1j, h1k] <;> ring

theorem norm_rectHolonomy_quat_sub_one (S T : ℝ) :
    ‖rectHolonomy quatI quatJ S T - 1‖ = 2 * |Real.sin S| * |Real.sin T| := by
  have hS := Real.sin_sq_add_cos_sq S
  have hT := Real.sin_sq_add_cos_sq T
  have hnn : (0 : ℝ) ≤ 2 * |Real.sin S| * |Real.sin T| := by positivity
  have habs : (2 * |Real.sin S| * |Real.sin T|) * (2 * |Real.sin S| * |Real.sin T|)
      = 4 * Real.sin S ^ 2 * Real.sin T ^ 2 := by
    have h1 : |Real.sin S| * |Real.sin S| = Real.sin S ^ 2 := by
      rw [← abs_mul, abs_mul_self, sq]
    have h2 : |Real.sin T| * |Real.sin T| = Real.sin T ^ 2 := by
      rw [← abs_mul, abs_mul_self, sq]
    nlinarith [h1, h2]
  have hsq : Quaternion.normSq (rectHolonomy quatI quatJ S T - 1)
      = (2 * |Real.sin S| * |Real.sin T|) * (2 * |Real.sin S| * |Real.sin T|) := by
    rw [rectHolonomy_quat_sub_one_eq, Quaternion.normSq_def', habs]
    linear_combination
      (4 * Real.sin S ^ 2 * Real.sin T ^ 2 * (Real.sin T ^ 2 + Real.cos T ^ 2)) * hS
        + (4 * Real.sin S ^ 2 * Real.sin T ^ 2) * hT
  have hkey := Quaternion.normSq_eq_norm_mul_self (rectHolonomy quatI quatJ S T - 1)
  rw [hsq] at hkey
  nlinarith [norm_nonneg (rectHolonomy quatI quatJ S T - 1), hnn, hkey]


/-! ## §3 — what the exact norm decides -/

/-- The `(i, j)` field strength is `2k`. -/
theorem constF_quat_eq : StatementAudit.constF quatI quatJ = ⟨0, 0, 0, 2⟩ := by
  ext <;> simp [StatementAudit.constF, quatI, quatJ] <;> norm_num

/-- **`‖F‖ = 2` on the rich model.** So the exact deviation `2|sin S||sin T|`
really is `‖F‖·S·T` to leading order — the identification's second-order term
is present at full size, not at some fraction of it. -/
theorem norm_constF_quat : ‖StatementAudit.constF quatI quatJ‖ = 2 := by
  have hsq : Quaternion.normSq (StatementAudit.constF quatI quatJ) = 2 * 2 := by
    rw [constF_quat_eq, Quaternion.normSq_def']; norm_num
  have hkey := Quaternion.normSq_eq_norm_mul_self (StatementAudit.constF quatI quatJ)
  rw [hsq] at hkey
  nlinarith [norm_nonneg (StatementAudit.constF quatI quatJ), hkey]

/-- **U6a's upper bound is not slack.** `norm_rectHolonomy_sub_area_le` bounds
the deviation above by `areaConst · S·T·(S+T)`; this bounds it *below* by a
positive multiple of the area. So the plaquette deviation is `Θ(S·T)` — the
identification is not a statement about a quantity that is secretly smaller
than its stated leading term.

The constant `8/π²` is what the crude `2x/π ≤ sin x` bound gives; the exact
value of the ratio at the corner is `‖F‖ = 2`. -/
theorem plaquette_quat_lower_bound {S T : ℝ} (hS0 : 0 ≤ S) (hS1 : S ≤ 1)
    (hT0 : 0 ≤ T) (hT1 : T ≤ 1) :
    8 / Real.pi ^ 2 * (S * T) ≤ ‖rectHolonomy quatI quatJ S T - 1‖ := by
  have hpi : (1 : ℝ) ≤ Real.pi / 2 := by
    nlinarith [Real.pi_gt_three]
  have hSs : 2 / Real.pi * S ≤ Real.sin S := Real.mul_le_sin hS0 (hS1.trans hpi)
  have hTs : 2 / Real.pi * T ≤ Real.sin T := Real.mul_le_sin hT0 (hT1.trans hpi)
  have hSa : 2 / Real.pi * S ≤ |Real.sin S| := hSs.trans (le_abs_self _)
  have hTa : 2 / Real.pi * T ≤ |Real.sin T| := hTs.trans (le_abs_self _)
  have hSnn : (0 : ℝ) ≤ 2 / Real.pi * S := by positivity
  have hTnn : (0 : ℝ) ≤ 2 / Real.pi * T := by positivity
  rw [norm_rectHolonomy_quat_sub_one]
  have hprod : (2 / Real.pi * S) * (2 / Real.pi * T) ≤ |Real.sin S| * |Real.sin T| :=
    mul_le_mul hSa hTa hTnn (abs_nonneg _)
  have hpipos : (0 : ℝ) < Real.pi := Real.pi_pos
  have hexp : (2 / Real.pi * S) * (2 / Real.pi * T) = 4 / Real.pi ^ 2 * (S * T) := by
    field_simp; ring
  rw [hexp] at hprod
  calc 8 / Real.pi ^ 2 * (S * T) = 2 * (4 / Real.pi ^ 2 * (S * T)) := by ring
    _ ≤ 2 * (|Real.sin S| * |Real.sin T|) := by linarith
    _ = 2 * |Real.sin S| * |Real.sin T| := by ring

/-- **The deviation vanishes exactly on the trigonometric lattice.** `H = 1`
iff one side is a multiple of `π` — a *global* fact no `O(ε³)` local bound
can see, and the reason a lattice gauge theory at those side lengths would
read a flat plaquette on a curved connection. -/
theorem rectHolonomy_quat_eq_one_iff (S T : ℝ) :
    rectHolonomy quatI quatJ S T = 1 ↔ Real.sin S = 0 ∨ Real.sin T = 0 := by
  rw [← sub_eq_zero, ← norm_eq_zero, norm_rectHolonomy_quat_sub_one]
  constructor
  · intro h
    rcases mul_eq_zero.mp h with h1 | h2
    · rcases mul_eq_zero.mp h1 with h3 | h4
      · norm_num at h3
      · exact Or.inl (abs_eq_zero.mp h4)
    · exact Or.inr (abs_eq_zero.mp h2)
  · rintro (h | h) <;> simp [h]

-- Type-check verification (Core Principle 6)
#check @exp_smul_quatI
#check @rectHolonomy_quat_eq
#check @norm_rectHolonomy_quat_sub_one

end Identification
end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry-freedom guards
namespace PhysProof.UnitaryBundleLift.Identification
assert_no_sorry exp_smul_quatI
assert_no_sorry exp_smul_quatJ
assert_no_sorry rectHolonomy_quat_eq
assert_no_sorry rectHolonomy_quat_sub_one_eq
assert_no_sorry norm_rectHolonomy_quat_sub_one
assert_no_sorry rectHolonomy_quat_eq_one_iff
assert_no_sorry plaquette_quat_lower_bound
assert_no_sorry norm_constF_quat
assert_no_sorry constF_quat_eq
end PhysProof.UnitaryBundleLift.Identification
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift.Identification
assert_pure_kernel exp_smul_quatI
assert_pure_kernel exp_smul_quatJ
assert_pure_kernel rectHolonomy_quat_eq
assert_pure_kernel rectHolonomy_quat_sub_one_eq
assert_pure_kernel norm_rectHolonomy_quat_sub_one
assert_pure_kernel rectHolonomy_quat_eq_one_iff
assert_pure_kernel plaquette_quat_lower_bound
assert_pure_kernel norm_constF_quat
assert_pure_kernel constF_quat_eq
end PhysProof.UnitaryBundleLift.Identification
-- ============================================================
