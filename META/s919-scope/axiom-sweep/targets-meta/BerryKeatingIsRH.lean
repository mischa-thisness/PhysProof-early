import PhysProof.Targets.RiemannHypothesis

set_option autoImplicit false

/-!
s919 targets-meta: `berry_keating_operator_existence_axiom` is EXACTLY the
Riemann Hypothesis.

* The operator half of `BerryKeatingOperatorExistenceProperty` is a theorem
  (in-tree `berryKeatingOperator_exists_diagonal`, pure kernel), and the
  critical-line clause does not mention the operator.
* Hence the property is equivalent to "every zero in the open critical strip
  has real part 1/2" (`bk_iff_strip_RH`), and that is equivalent to Mathlib's
  `RiemannHypothesis` (`strip_RH_iff_mathlib_RH`), using only Mathlib's
  zero-free half-plane `re ≥ 1` and the functional equation.
-/

namespace S919.TargetsMeta

open PhysProof.RiemannHypothesis Complex Real

/-- Copy check: the axiom's type is the named property. -/
example : type_of% @berry_keating_operator_existence_axiom =
    BerryKeatingOperatorExistenceProperty := rfl

/-- The axiom's statement is equivalent to strip-RH, proved WITHOUT the axiom. -/
theorem bk_iff_strip_RH :
    BerryKeatingOperatorExistenceProperty ↔
      ∀ z : NontrivialZetaZero, z.val.re = 1 / 2 := by
  constructor
  · intro h z
    obtain ⟨_, _, _, _, _, hrec⟩ := h
    rw [hrec z]; simp
  · intro hRH
    obtain ⟨H, i1, i2, i3, ⟨bk⟩⟩ := berryKeatingOperator_exists_diagonal
    refine ⟨H, i1, i2, i3, bk, fun z => ?_⟩
    apply Complex.ext <;> simp [hRH z]

/-- Nontrivial zeros of ζ (in Mathlib's sense) lie in the open critical strip. -/
theorem nontrivial_zero_in_strip (s : ℂ) (hz : riemannZeta s = 0)
    (hnt : ¬∃ n : ℕ, s = -2 * (n + 1)) (_h1 : s ≠ 1) :
    0 < s.re ∧ s.re < 1 := by
  refine ⟨?_, ?_⟩
  · by_contra hle
    push_neg at hle
    have hs0 : s ≠ 0 := by
      rintro rfl
      rw [riemannZeta_zero] at hz
      norm_num at hz
    set t : ℂ := 1 - s with ht
    have hre : 1 ≤ t.re := by simp [ht]; linarith
    have htn : ∀ n : ℕ, t ≠ -n := by
      intro n hn
      have := congrArg Complex.re hn
      simp at this
      have : (0 : ℝ) ≤ n := Nat.cast_nonneg n
      linarith
    have ht1 : t ≠ 1 := by
      intro h; apply hs0
      have : s = 1 - t := by simp [ht]
      rw [this, h]; simp
    have hfe := riemannZeta_one_sub htn ht1
    have hst : 1 - t = s := by simp [ht]
    rw [hst, hz] at hfe
    have hzt : riemannZeta t ≠ 0 := riemannZeta_ne_zero_of_one_le_re hre
    have hG : Complex.Gamma t ≠ 0 := Complex.Gamma_ne_zero htn
    have hpow : (2 * (π : ℂ)) ^ (-t) ≠ 0 := by
      apply (Complex.cpow_ne_zero_iff_of_exponent_ne_zero _).mpr
      · exact mul_ne_zero two_ne_zero (by exact_mod_cast Real.pi_ne_zero)
      · intro h; apply hs0
        have : t = 0 := neg_eq_zero.mp h
        have h2 := congrArg Complex.re this
        simp at h2; linarith
    have hcos : Complex.cos (π * t / 2) = 0 := by
      by_contra hc
      have : (2 : ℂ) * (2 * π) ^ (-t) * Complex.Gamma t * Complex.cos (π * t / 2) *
          riemannZeta t ≠ 0 :=
        mul_ne_zero (mul_ne_zero (mul_ne_zero (mul_ne_zero two_ne_zero hpow) hG) hc) hzt
      exact this hfe.symm
    obtain ⟨k, hk⟩ := Complex.cos_eq_zero_iff.mp hcos
    have hpi : (π : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
    have htk : t = 2 * k + 1 := by
      have h2 : (π : ℂ) * t = π * (2 * k + 1) := by linear_combination 2 * hk
      exact mul_left_cancel₀ hpi h2
    have hsk : s = -2 * (k : ℂ) := by
      have : s = 1 - t := by simp [ht]
      rw [this, htk]; ring
    have hkre : s.re = -2 * (k : ℝ) := by rw [hsk]; simp
    have hk0 : 0 ≤ k := by
      by_contra hneg; push_neg at hneg
      have : (k : ℝ) < 0 := by exact_mod_cast hneg
      linarith
    rcases hk0.eq_or_lt with hk00 | hkpos
    · apply hs0; rw [hsk, ← hk00]; simp
    · apply hnt
      obtain ⟨m, hm⟩ := Int.eq_ofNat_of_zero_le hk0
      refine ⟨m - 1, ?_⟩
      have hm1 : 1 ≤ m := by omega
      rw [hsk, hm]
      push_cast [hm1]
      ring
  · by_contra hge
    push_neg at hge
    exact riemannZeta_ne_zero_of_one_le_re hge hz

/-- Strip-RH (the axiom's genuine content) is equivalent to Mathlib's `RiemannHypothesis`. -/
theorem strip_RH_iff_mathlib_RH :
    (∀ z : NontrivialZetaZero, z.val.re = 1 / 2) ↔ RiemannHypothesis := by
  constructor
  · intro h s hz hnt h1
    obtain ⟨h0, hlt⟩ := nontrivial_zero_in_strip s hz hnt h1
    exact h ⟨s, h0, hlt, hz⟩
  · intro h z
    refine h z.val z.isZero ?_ ?_
    · rintro ⟨n, hn⟩
      have := congrArg Complex.re hn
      simp at this
      have h0 := z.re_pos
      have : (0 : ℝ) ≤ n := Nat.cast_nonneg n
      linarith
    · intro h1
      have := z.re_lt_one
      rw [h1] at this
      simp at this

/-- **The axiom's statement is exactly Mathlib's Riemann Hypothesis** (proved
    without the axiom). -/
theorem bk_axiom_statement_iff_RH :
    type_of% @berry_keating_operator_existence_axiom ↔ RiemannHypothesis :=
  bk_iff_strip_RH.trans strip_RH_iff_mathlib_RH

end S919.TargetsMeta

#print axioms S919.TargetsMeta.bk_iff_strip_RH
#print axioms S919.TargetsMeta.nontrivial_zero_in_strip
#print axioms S919.TargetsMeta.strip_RH_iff_mathlib_RH
#print axioms S919.TargetsMeta.bk_axiom_statement_iff_RH
