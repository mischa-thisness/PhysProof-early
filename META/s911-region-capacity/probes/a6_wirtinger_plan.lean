/-
Route A probe 6 — feasibility of the Dirichlet–Wirtinger build against
Mathlib's Fourier API (statement elaboration + the coefficient step).
-/
import Mathlib

set_option autoImplicit false

open Real Complex MeasureTheory intervalIntegral

namespace PhysProof
namespace WirtingerPlan

/-- Phase twist: h(x) = f(x)·e^{-iπx/ℓ}. -/
noncomputable def twist (ℓ : ℝ) (f : ℝ → ℝ) (x : ℝ) : ℂ :=
  (f x : ℂ) * Complex.exp (((-(Real.pi / ℓ * x) : ℝ) : ℂ) * Complex.I)

theorem twist_zero (ℓ : ℝ) (f : ℝ → ℝ) (h0 : f 0 = 0) : twist ℓ f 0 = 0 := by
  simp [twist, h0]

theorem twist_end (ℓ : ℝ) (f : ℝ → ℝ) (hℓ0 : f ℓ = 0) : twist ℓ f ℓ = 0 := by
  simp [twist, hℓ0]

/-- Norm of the twist is |f|. -/
theorem norm_twist (ℓ : ℝ) (f : ℝ → ℝ) (x : ℝ) : ‖twist ℓ f x‖ = |f x| := by
  unfold twist
  rw [norm_mul, Complex.norm_exp_ofReal_mul_I, mul_one, Complex.norm_real, Real.norm_eq_abs]

/-- Step 1 (coefficient identity, n ≠ 0): with h(0) = h(ℓ) the boundary term of
`fourierCoeffOn_of_hasDerivAt` vanishes, so c_n(h') = (2πi n/ℓ)·c_n(h). -/
theorem coeff_deriv (ℓ : ℝ) (hℓ : 0 < ℓ) (h h' : ℝ → ℂ) (n : ℤ) (hn : n ≠ 0)
    (hd : ∀ x ∈ Set.uIcc 0 ℓ, HasDerivAt h (h' x) x)
    (hi : IntervalIntegrable h' volume 0 ℓ) (hper : h ℓ = h 0) :
    fourierCoeffOn hℓ h' n = (2 * Real.pi * Complex.I * n / ℓ) * fourierCoeffOn hℓ h n := by
  have key := fourierCoeffOn_of_hasDerivAt hℓ hn hd hi
  rw [hper, sub_self, mul_zero, zero_sub] at key
  have hnC : (n : ℂ) ≠ 0 := by exact_mod_cast hn
  have hℓC : (ℓ : ℂ) ≠ 0 := by exact_mod_cast hℓ.ne'
  have hpi : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  rw [key]
  push_cast
  simp only [sub_zero]
  field_simp

/-- Step 2: Parseval on (0,ℓ] (Mathlib) — elaboration check. -/
example (ℓ : ℝ) (hℓ : 0 < ℓ) (g : ℝ → ℂ)
    (hg : MemLp g 2 (volume.restrict (Set.Ioc 0 ℓ))) :
    HasSum (fun i => ‖fourierCoeffOn hℓ g i‖ ^ 2) ((ℓ - 0)⁻¹ • ∫ x in (0:ℝ)..ℓ, ‖g x‖ ^ 2) :=
  hasSum_sq_fourierCoeffOn hℓ hg

end WirtingerPlan
end PhysProof

#print axioms PhysProof.WirtingerPlan.coeff_deriv
#print axioms PhysProof.WirtingerPlan.norm_twist
