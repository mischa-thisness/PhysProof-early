p="DensityTryL.lean"
s=open(p).read()
a=s.index("theorem lerchKer_le")
b=s.index("end PhysProof.DensityRoute")
new=r"""theorem lerchKer_le {R Λ l₀ : ℝ} (hl₀ : 0 ≤ l₀) (hl : l₀ ≤ Λ) (x : E3) :
    lerchKer R Λ x ≤ Real.exp (l₀ * (R ^ 2 - ‖x‖ ^ 2)) := by
  unfold lerchKer
  by_cases hx : ‖x‖ ^ 2 ≤ R ^ 2
  · have h1 : (1 : ℝ) ≤ Real.exp (l₀ * (R ^ 2 - ‖x‖ ^ 2)) :=
      Real.one_le_exp (mul_nonneg hl₀ (sub_nonneg.mpr hx))
    have h2 := Real.exp_pos (-Real.exp (Λ * (R ^ 2 - ‖x‖ ^ 2)))
    linarith
  · have hneg : R ^ 2 - ‖x‖ ^ 2 ≤ 0 := by linarith [not_le.mp hx]
    have h1 := Real.add_one_le_exp (-Real.exp (Λ * (R ^ 2 - ‖x‖ ^ 2)))
    have h2 : Real.exp (Λ * (R ^ 2 - ‖x‖ ^ 2)) ≤ Real.exp (l₀ * (R ^ 2 - ‖x‖ ^ 2)) :=
      Real.exp_le_exp.mpr (mul_le_mul_of_nonpos_right hl hneg)
    linarith

/-- The term-by-term bound on the kernel integral. -/
theorem lerchKer_integral_bound {g : E3 → ℝ} (hg : Continuous g)
    (hint : ∀ l : ℝ, 0 < l → Integrable (fun x => Real.exp (-l * ‖x‖ ^ 2) * g x))
    {D K l₀ : ℝ} (hl₀ : 0 < l₀)
    (hdecay : ∀ l, l₀ ≤ l →
      |∫ x, Real.exp (-l * ‖x‖ ^ 2) * g x| ≤ K * Real.exp (-l * D ^ 2))
    (R : ℝ) {Λ : ℝ} (hΛ : l₀ ≤ Λ) :
    |∫ x, lerchKer R Λ x * g x| ≤ K * (Real.exp (Real.exp (Λ * (R ^ 2 - D ^ 2))) - 1) := by
  have hΛ0 : 0 < Λ := lt_of_lt_of_le hl₀ hΛ
  let lk : ℕ → ℝ := fun k => ((k : ℝ) + 1) * Λ
  have hlk : ∀ k, 0 < lk k := fun k => by simp only [lk]; positivity
  have hlk' : ∀ k, l₀ ≤ lk k := fun k => by
    simp only [lk]
    have : (0 : ℝ) ≤ (k : ℝ) := Nat.cast_nonneg k
    nlinarith
  let ck : ℕ → ℝ := fun k => (-1) ^ k * Real.exp (lk k * R ^ 2) / ((k + 1)! : ℝ)
  let F : ℕ → E3 → ℝ := fun k x => ck k * (Real.exp (-lk k * ‖x‖ ^ 2) * g x)
  have hFint : ∀ k, Integrable (F k) := fun k => (hint (lk k) (hlk k)).const_mul _
  have hck : ∀ k, |ck k| = Real.exp (Λ * R ^ 2) ^ (k + 1) / ((k + 1)! : ℝ) := by
    intro k
    simp only [ck, lk]
    rw [abs_div, abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul, abs_of_pos (Real.exp_pos _),
      abs_of_pos (by positivity : (0 : ℝ) < ((k + 1)! : ℝ)), ← Real.exp_nat_mul]
    congr 2
    push_cast
    ring
  have hFnorm : ∀ k, ∫ x, ‖F k x‖ ≤ |ck k| * ∫ x, ‖Real.exp (-Λ * ‖x‖ ^ 2) * g x‖ := by
    intro k
    simp only [F, norm_mul]
    rw [integral_const_mul]
    simp only [Real.norm_eq_abs]
    apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
    refine integral_mono (hint (lk k) (hlk k)).norm.congr' (hint Λ hΛ0).norm ?_
    sorry
  sorry

"""
s=s[:a]+new+s[b:]
open(p,'w').write(s)
