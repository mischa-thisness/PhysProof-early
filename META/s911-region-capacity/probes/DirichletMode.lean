import Mathlib

/-! Route C probe 3 (s911 region-capacity): attempt to PROVE the hard lemma — a nontrivial
Dirichlet mode of [0, L] has wavenumber |k| ≥ π/L. Wronskian-style invariants, no ODE
uniqueness theorem needed:
  A(x) = f'(x)·cos(kx) + k·f(x)·sin(kx)   (A' = (f''+k²f)·cos = 0)
  B(x) = k·f(x)·cos(kx) − f'(x)·sin(kx)   (B' = −(f''+k²f)·sin = 0)
give k·f(x) = f'(0)·sin(kx). -/

set_option autoImplicit false

namespace PhysProof.RegionCapacityProbe3

/-- Constancy of a function with vanishing derivative, in the form used below. -/
theorem const_of_hasDerivAt_zero (g : ℝ → ℝ) (hg : ∀ x, HasDerivAt g 0 x) (x : ℝ) :
    g x = g 0 := by
  have hd : Differentiable ℝ g := fun x => (hg x).differentiableAt
  exact is_const_of_deriv_eq_zero hd (fun x => (hg x).deriv) x 0

theorem dirichlet_mode_wavenumber_ge (L k : ℝ) (hL : 0 < L) (f : ℝ → ℝ)
    (hf : ContDiff ℝ 2 f) (hode : ∀ x, deriv (deriv f) x = -(k ^ 2) * f x)
    (h0 : f 0 = 0) (hLz : f L = 0) (hne : ∃ x ∈ Set.Icc 0 L, f x ≠ 0) :
    Real.pi / L ≤ |k| := by
  -- regularity
  have hf1 : Differentiable ℝ f := hf.differentiable (by norm_num)
  have hf2 : Differentiable ℝ (deriv f) := by
    have h := (contDiff_succ_iff_deriv (n := 1)).mp (by simpa using hf)
    exact h.2.2.differentiable (by norm_num)
  have hdf : ∀ x, HasDerivAt f (deriv f x) x := fun x => (hf1 x).hasDerivAt
  have hddf : ∀ x, HasDerivAt (deriv f) (-(k ^ 2) * f x) x := by
    intro x; rw [← hode x]; exact (hf2 x).hasDerivAt
  have hsin : ∀ x, HasDerivAt (fun x => Real.sin (k * x)) (Real.cos (k * x) * k) x := by
    intro x
    have := (Real.hasDerivAt_sin (k * x)).comp x ((hasDerivAt_id x).const_mul k)
    simpa using this
  have hcos : ∀ x, HasDerivAt (fun x => Real.cos (k * x)) (-Real.sin (k * x) * k) x := by
    intro x
    have := (Real.hasDerivAt_cos (k * x)).comp x ((hasDerivAt_id x).const_mul k)
    simpa using this
  -- invariant A
  set A : ℝ → ℝ := fun x => deriv f x * Real.cos (k * x) + k * f x * Real.sin (k * x) with hA
  have hAd : ∀ x, HasDerivAt A 0 x := by
    intro x
    have h := (((hddf x).mul (hcos x)).add (((hdf x).const_mul k).mul (hsin x)))
    convert h using 1
    ring
  -- invariant B
  set B : ℝ → ℝ := fun x => k * f x * Real.cos (k * x) - deriv f x * Real.sin (k * x) with hB
  have hBd : ∀ x, HasDerivAt B 0 x := by
    intro x
    have h := ((((hdf x).const_mul k).mul (hcos x)).sub ((hddf x).mul (hsin x)))
    convert h using 1
    ring
  have hA0 : ∀ x, A x = deriv f 0 := by
    intro x; rw [const_of_hasDerivAt_zero A hAd x]; simp [hA]
  have hB0 : ∀ x, B x = 0 := by
    intro x; rw [const_of_hasDerivAt_zero B hBd x]; simp [hB, h0]
  -- closed form: k·f(x) = f'(0)·sin(kx)
  have hclosed : ∀ x, k * f x = deriv f 0 * Real.sin (k * x) := by
    intro x
    have ha := hA0 x
    have hb := hB0 x
    simp only [hA, hB] at ha hb
    have hsc := Real.sin_sq_add_cos_sq (k * x)
    have e1 : k * f x = k * f x * (Real.sin (k * x) ^ 2 + Real.cos (k * x) ^ 2) := by
      rw [hsc]; ring
    rw [e1]
    have : k * f x * (Real.sin (k * x) ^ 2 + Real.cos (k * x) ^ 2) =
        (deriv f x * Real.cos (k * x) + k * f x * Real.sin (k * x)) * Real.sin (k * x) +
        (k * f x * Real.cos (k * x) - deriv f x * Real.sin (k * x)) * Real.cos (k * x) := by
      ring
    rw [this, ha, hb]; ring
  obtain ⟨x₀, hx₀, hfx₀⟩ := hne
  by_cases hk : k = 0
  · -- k = 0: f' constant = f'(0), f(x) = f'(0)·x, f(L) = 0 ⇒ f'(0) = 0 ⇒ f ≡ 0.
    exfalso
    subst hk
    have hconst : ∀ x, deriv f x = deriv f 0 := by
      intro x
      have := hA0 x
      simpa [hA] using this
    set C : ℝ → ℝ := fun x => f x - deriv f 0 * x with hC
    have hCd : ∀ x, HasDerivAt C 0 x := by
      intro x
      have h := (hdf x).sub ((hasDerivAt_id x).const_mul (deriv f 0))
      convert h using 1
      rw [hconst x]; simp
    have hlin : ∀ x, f x = deriv f 0 * x := by
      intro x
      have := const_of_hasDerivAt_zero C hCd x
      simp [hC, h0] at this
      linarith
    have hd0 : deriv f 0 = 0 := by
      have := hlin L
      rw [hLz] at this
      rcases mul_eq_zero.mp this.symm with h | h
      · exact h
      · exact absurd h hL.ne'
    exact hfx₀ (by rw [hlin x₀, hd0, zero_mul])
  · -- k ≠ 0: f'(0) ≠ 0 (else f ≡ 0), so sin(kL) = 0, so kL = nπ with n ≠ 0.
    have hd0 : deriv f 0 ≠ 0 := by
      intro hd
      apply hfx₀
      have := hclosed x₀
      rw [hd, zero_mul] at this
      rcases mul_eq_zero.mp this with h | h
      · exact absurd h hk
      · exact h
    have hsinL : Real.sin (k * L) = 0 := by
      have := hclosed L
      rw [hLz, mul_zero] at this
      rcases mul_eq_zero.mp this.symm with h | h
      · exact absurd h hd0
      · exact h
    obtain ⟨n, hn⟩ := Real.sin_eq_zero_iff.mp hsinL
    have hn0 : n ≠ 0 := by
      rintro rfl
      simp at hn
      rcases hn.symm with h | h
      · exact hL.ne' h
      · exact hk h
    have hn1 : (1 : ℝ) ≤ |(n : ℝ)| := by
      have : (1 : ℤ) ≤ |n| := Int.one_le_abs hn0
      exact_mod_cast this
    rw [div_le_iff₀ hL]
    have hkL : |k| * L = |(n : ℝ)| * Real.pi := by
      rw [← abs_of_pos hL, ← abs_mul, ← hn, abs_mul, abs_of_pos Real.pi_pos]
    rw [hkL]
    nlinarith [Real.pi_pos]

#print axioms dirichlet_mode_wavenumber_ge

end PhysProof.RegionCapacityProbe3
