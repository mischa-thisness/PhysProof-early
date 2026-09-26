/- JUDGE probe: Route C's DirichletModeEnv with DISTINCT modes (injective k) is inhabited
for every N and R > 0 by the first N Dirichlet modes of [0, 2R]. -/
import Mathlib

set_option autoImplicit false

namespace PhysProof.JudgeDistinct

structure DirichletModeEnv (N : ℕ) where
  R : ℝ
  hR : 0 < R
  k : Fin N → ℝ
  f : Fin N → ℝ → ℝ
  hinj : Function.Injective k
  hf : ∀ j, ContDiff ℝ 2 (f j)
  hode : ∀ j x, deriv (deriv (f j)) x = -(k j ^ 2) * f j x
  h0 : ∀ j, f j 0 = 0
  hL : ∀ j, f j (2 * R) = 0
  hne : ∀ j, ∃ x ∈ Set.Icc 0 (2 * R), f j x ≠ 0

theorem sin_deriv2 (k x : ℝ) :
    deriv (deriv (fun x => Real.sin (k * x))) x = -(k ^ 2) * Real.sin (k * x) := by
  have h1 : deriv (fun x => Real.sin (k * x)) = fun x => k * Real.cos (k * x) := by
    funext y
    have := (Real.hasDerivAt_sin (k * y)).comp y ((hasDerivAt_id y).const_mul k)
    simpa [mul_comm] using this.deriv
  rw [h1]
  have h2 : HasDerivAt (fun x => Real.cos (k * x)) (-Real.sin (k * x) * k) x := by
    have := (Real.hasDerivAt_cos (k * x)).comp x ((hasDerivAt_id x).const_mul k)
    simpa using this
  rw [(h2.const_mul k).deriv]; ring

/-- First N Dirichlet modes of [0, 2R]: k_j = (j+1)π/(2R). -/
noncomputable def firstModesEnv (N : ℕ) (R : ℝ) (hR : 0 < R) : DirichletModeEnv N where
  R := R
  hR := hR
  k := fun j => ((j : ℝ) + 1) * Real.pi / (2 * R)
  f := fun j x => Real.sin (((j : ℝ) + 1) * Real.pi / (2 * R) * x)
  hinj := by
    intro a b h
    have hpi := Real.pi_pos
    have h2R : (0 : ℝ) < 2 * R := by linarith
    simp only at h
    rw [div_left_inj' h2R.ne'] at h
    have := mul_right_cancel₀ hpi.ne' h
    exact Fin.ext (by exact_mod_cast (add_right_cancel this))
  hf := fun _ => Real.contDiff_sin.comp (contDiff_const.mul contDiff_id)
  hode := fun _ x => sin_deriv2 _ x
  h0 := fun _ => by simp
  hL := fun j => by
    show Real.sin (((j : ℝ) + 1) * Real.pi / (2 * R) * (2 * R)) = 0
    rw [div_mul_cancel₀ _ (by positivity)]
    have := Real.sin_nat_mul_pi ((j : ℕ) + 1)
    push_cast at this
    exact this
  hne := fun j => by
    refine ⟨R / ((j : ℝ) + 1), ⟨by positivity, ?_⟩, ?_⟩
    · rw [div_le_iff₀ (by positivity)]
      have : (0 : ℝ) ≤ j := Nat.cast_nonneg _
      nlinarith
    · have : ((j : ℝ) + 1) * Real.pi / (2 * R) * (R / ((j : ℝ) + 1)) = Real.pi / 2 := by
        field_simp
      rw [this, Real.sin_pi_div_two]; norm_num

#print axioms firstModesEnv

end PhysProof.JudgeDistinct
