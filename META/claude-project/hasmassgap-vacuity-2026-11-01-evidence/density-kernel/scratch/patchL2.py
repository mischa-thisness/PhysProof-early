p="DensityTryL.lean"
s=open(p).read()
a=s.index("  have hFnorm : ∀ k, ∫ x, ‖F k x‖")
b=s.index("end PhysProof.DensityRoute")
new=r"""  have hFnorm : ∀ k, ∫ x, ‖F k x‖ ≤ |ck k| * ∫ x, ‖Real.exp (-Λ * ‖x‖ ^ 2) * g x‖ := by
    intro k
    have e1 : ∀ x, ‖F k x‖ = |ck k| * ‖Real.exp (-lk k * ‖x‖ ^ 2) * g x‖ := fun x => by
      simp only [F, norm_mul, Real.norm_eq_abs]
    simp_rw [e1]
    rw [integral_const_mul]
    apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
    refine integral_mono (hint _ (hlk k)).norm (hint Λ hΛ0).norm fun x => ?_
    simp only [norm_mul, Real.norm_eq_abs]
    apply mul_le_mul_of_nonneg_right _ (abs_nonneg _)
    rw [abs_of_pos (Real.exp_pos _), abs_of_pos (Real.exp_pos _)]
    apply Real.exp_le_exp.mpr
    have hk : (0 : ℝ) ≤ (k : ℝ) := Nat.cast_nonneg k
    have hsq : 0 ≤ ‖x‖ ^ 2 := by positivity
    simp only [lk]
    nlinarith [mul_nonneg (mul_nonneg hk hΛ0.le) hsq]
  have hsummable : Summable fun k => ∫ x, ‖F k x‖ := by
    have hS : Summable fun k : ℕ =>
        (Real.exp (Λ * R ^ 2) ^ (k + 1) / ((k + 1)! : ℝ)) *
          ∫ x, ‖Real.exp (-Λ * ‖x‖ ^ 2) * g x‖ :=
      ((summable_nat_add_iff 1).2 (Real.summable_pow_div_factorial (Real.exp (Λ * R ^ 2)))).mul_right _
    refine Summable.of_nonneg_of_le (fun k => integral_nonneg fun x => norm_nonneg _) (fun k => ?_) hS
    rw [← hck]
    exact hFnorm k
  have hpt : ∀ x, ∑' k, F k x = lerchKer R Λ x * g x := by
    intro x
    have h := (hasSum_one_sub_exp_neg (Real.exp (Λ * (R ^ 2 - ‖x‖ ^ 2)))).mul_right (g x)
    rw [lerchKer]
    rw [← h.tsum_eq]
    refine tsum_congr fun k => ?_
    simp only [F, ck]
    have hw : Real.exp (Λ * (R ^ 2 - ‖x‖ ^ 2)) ^ (k + 1) =
        Real.exp (lk k * R ^ 2) * Real.exp (-lk k * ‖x‖ ^ 2) := by
      rw [← Real.exp_nat_mul, ← Real.exp_add]
      congr 1
      simp only [lk]
      push_cast
      ring
    rw [hw]
    ring
  have hasS := hasSum_integral_of_summable_integral_norm hFint hsummable
  simp_rw [hpt] at hasS
  have hterm : ∀ k, ‖∫ x, F k x‖ ≤
      K * (Real.exp (Λ * (R ^ 2 - D ^ 2)) ^ (k + 1) / ((k + 1)! : ℝ)) := by
    intro k
    have e : ∫ x, F k x = ck k * ∫ x, Real.exp (-lk k * ‖x‖ ^ 2) * g x := integral_const_mul _ _
    rw [e, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs]
    have hd := hdecay (lk k) (hlk' k)
    have habs : |ck k| = Real.exp (lk k * R ^ 2) / ((k + 1)! : ℝ) := by
      simp only [ck]
      rw [abs_div, abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul,
        abs_of_pos (Real.exp_pos _), abs_of_pos (by positivity : (0 : ℝ) < ((k + 1)! : ℝ))]
    have hw : Real.exp (Λ * (R ^ 2 - D ^ 2)) ^ (k + 1) =
        Real.exp (lk k * R ^ 2) * Real.exp (-lk k * D ^ 2) := by
      rw [← Real.exp_nat_mul, ← Real.exp_add]
      congr 1
      simp only [lk]
      push_cast
      ring
    rw [hw, habs]
    calc Real.exp (lk k * R ^ 2) / ((k + 1)! : ℝ) * |∫ x, Real.exp (-lk k * ‖x‖ ^ 2) * g x|
        ≤ Real.exp (lk k * R ^ 2) / ((k + 1)! : ℝ) * (K * Real.exp (-lk k * D ^ 2)) :=
          mul_le_mul_of_nonneg_left hd (by positivity)
      _ = _ := by ring
  have hfinal := hasS.norm_le_of_bounded
    ((hasSum_exp_sub_one (Real.exp (Λ * (R ^ 2 - D ^ 2)))).mul_left K) hterm
  simpa [Real.norm_eq_abs] using hfinal

/-- **Leaf L.** -/
theorem closedBall_integral_eq_zero_of_gaussian_decay {g : E3 → ℝ} (hg : Continuous g)
    (hint : ∀ l : ℝ, 0 < l → Integrable (fun x => Real.exp (-l * ‖x‖ ^ 2) * g x))
    {D K l₀ : ℝ} (hl₀ : 0 < l₀)
    (hdecay : ∀ l, l₀ ≤ l →
      |∫ x, Real.exp (-l * ‖x‖ ^ 2) * g x| ≤ K * Real.exp (-l * D ^ 2))
    {R : ℝ} (hR0 : 0 ≤ R) (hR : R < D) :
    ∫ x in Metric.closedBall (0 : E3) R, g x = 0 := by
  have hgap : R ^ 2 - D ^ 2 < 0 := by nlinarith
  let Λ : ℕ → ℝ := fun n => l₀ + n
  have hΛ : ∀ n, l₀ ≤ Λ n := fun n => by
    have : (0 : ℝ) ≤ (n : ℝ) := Nat.cast_nonneg n
    simp only [Λ]
    linarith
  have hΛtop : Tendsto Λ atTop atTop :=
    tendsto_atTop_add_const_left _ _ tendsto_natCast_atTop_atTop
  -- the upper bound tends to zero
  have hub : Tendsto (fun n => K * (Real.exp (Real.exp (Λ n * (R ^ 2 - D ^ 2))) - 1)) atTop
      (𝓝 0) := by
    have h1 : Tendsto (fun n => Real.exp (Λ n * (R ^ 2 - D ^ 2))) atTop (𝓝 0) :=
      Real.tendsto_exp_atBot.comp (hΛtop.atTop_mul_const_of_neg hgap)
    have h2 : Tendsto (fun n => Real.exp (Real.exp (Λ n * (R ^ 2 - D ^ 2)))) atTop (𝓝 1) := by
      have := Real.continuous_exp.tendsto 0 |>.comp h1
      simpa using this
    have h3 := (h2.sub_const 1).const_mul K
    simpa using h3
  have hint0 : Tendsto (fun n => ∫ x, lerchKer R (Λ n) x * g x) atTop (𝓝 0) := by
    refine squeeze_zero_norm (fun n => ?_) hub
    simpa [Real.norm_eq_abs] using lerchKer_integral_bound hg hint hl₀ hdecay R (hΛ n)
  -- dominated convergence
  have hker_cont : ∀ Λ', Continuous (lerchKer R Λ') := fun Λ' => by
    unfold lerchKer
    fun_prop
  let bound : E3 → ℝ := fun x => Real.exp (l₀ * R ^ 2) * ‖Real.exp (-l₀ * ‖x‖ ^ 2) * g x‖
  have hbound_int : Integrable bound := (hint l₀ hl₀).norm.const_mul _
  have hnull : ∀ᵐ x : E3, x ∉ Metric.sphere (0 : E3) R :=
    measure_eq_zero_iff_ae_notMem.mp (Measure.addHaar_sphere volume 0 R)
  have hdct : Tendsto (fun n => ∫ x, lerchKer R (Λ n) x * g x) atTop
      (𝓝 (∫ x, (Metric.closedBall (0 : E3) R).indicator g x)) := by
    refine tendsto_integral_of_dominated_convergence bound
      (fun n => ((hker_cont _).mul hg).aestronglyMeasurable) hbound_int ?_ ?_
    · intro n
      refine Eventually.of_forall fun x => ?_
      rw [norm_mul, Real.norm_eq_abs, abs_of_nonneg (lerchKer_nonneg _ _ _)]
      have hk := lerchKer_le (R := R) hl₀.le (hΛ n) x
      simp only [bound, norm_mul, Real.norm_eq_abs, abs_of_pos (Real.exp_pos (-l₀ * ‖x‖ ^ 2))]
      rw [← mul_assoc, ← Real.exp_add]
      have he : l₀ * R ^ 2 + -l₀ * ‖x‖ ^ 2 = l₀ * (R ^ 2 - ‖x‖ ^ 2) := by ring
      rw [he]
      exact mul_le_mul_of_nonneg_right hk (abs_nonneg _)
    · filter_upwards [hnull] with x hx
      have hxne : ‖x‖ ≠ R := fun h => hx (by simpa [Metric.mem_sphere] using h)
      rcases lt_or_gt_of_ne hxne with hlt | hgt
      · have hpos : 0 < R ^ 2 - ‖x‖ ^ 2 := by nlinarith [norm_nonneg x]
        have h1 : Tendsto (fun n => Real.exp (Λ n * (R ^ 2 - ‖x‖ ^ 2))) atTop atTop :=
          Real.tendsto_exp_atTop.comp (hΛtop.atTop_mul_const hpos)
        have h2 : Tendsto (fun n => Real.exp (-Real.exp (Λ n * (R ^ 2 - ‖x‖ ^ 2)))) atTop (𝓝 0) :=
          Real.tendsto_exp_atBot.comp (tendsto_neg_atTop_atBot.comp h1)
        have h3 := ((tendsto_const_nhds (x := (1 : ℝ))).sub h2).mul_const (g x)
        have hmem : x ∈ Metric.closedBall (0 : E3) R := by
          simpa [Metric.mem_closedBall] using hlt.le
        rw [Set.indicator_of_mem hmem]
        simpa [lerchKer] using h3
      · have hneg : R ^ 2 - ‖x‖ ^ 2 < 0 := by nlinarith
        have h1 : Tendsto (fun n => Real.exp (Λ n * (R ^ 2 - ‖x‖ ^ 2))) atTop (𝓝 0) :=
          Real.tendsto_exp_atBot.comp (hΛtop.atTop_mul_const_of_neg hneg)
        have h2 : Tendsto (fun n => Real.exp (-Real.exp (Λ n * (R ^ 2 - ‖x‖ ^ 2)))) atTop (𝓝 1) := by
          have := (Real.continuous_exp.tendsto 0).comp h1.neg
          simpa using this
        have h3 := ((tendsto_const_nhds (x := (1 : ℝ))).sub h2).mul_const (g x)
        have hmem : x ∉ Metric.closedBall (0 : E3) R := by
          simpa [Metric.mem_closedBall] using hgt
        rw [Set.indicator_of_notMem hmem]
        simpa [lerchKer] using h3
  have hval := tendsto_nhds_unique hdct hint0
  rwa [integral_indicator Metric.isClosed_closedBall.measurableSet] at hval

#print axioms closedBall_integral_eq_zero_of_gaussian_decay

"""
s=s[:a]+new+s[b:]
open(p,'w').write(s)
