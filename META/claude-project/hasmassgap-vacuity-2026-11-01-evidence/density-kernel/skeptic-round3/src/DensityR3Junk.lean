import DensitySkeleton

/-! skeptic-round3. Junk-value check on the boundedness hypothesis of the chain's unique continuation.

`GaussianTransmutation κ u` is a statement about Bochner integrals, and a Bochner integral of a
non-integrable function is `0`. For a continuous `u` that grows faster than every Gaussian, both sides
are junk zeros, so the law holds for EVERY `κ`, and unique continuation fails. So the bound
`∀ t x, |u t x| ≤ C` in `unique_continuation_of_transmutation` is load-bearing against junk integrals,
in the same way the continuity hypothesis is (skeptic-math, `uc_false_without_continuity`). The chain
discharges it with a genuine bound (`regularizedCoefficient_bound`). Not part of the chain. -/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.DensityR3Junk

open PhysProof.DensityRoute

theorem volume_compl_closedBall_E3 (R : ℝ) :
    volume ((Metric.closedBall (0 : E3) R)ᶜ) = ⊤ := by
  have hu := measure_univ_of_isAddLeftInvariant (volume : Measure E3)
  have hle := measure_univ_le_add_compl (μ := (volume : Measure E3)) (Metric.closedBall (0 : E3) R)
  have hb : volume (Metric.closedBall (0 : E3) R) < ⊤ := measure_closedBall_lt_top
  rw [hu] at hle
  by_contra hne
  have : volume (Metric.closedBall (0 : E3) R) + volume ((Metric.closedBall (0 : E3) R)ᶜ) < ⊤ :=
    ENNReal.add_lt_top.mpr ⟨hb, lt_top_iff_ne_top.mpr hne⟩
  exact absurd hle (not_le.mpr this)

theorem volume_compl_closedBall_R (R : ℝ) :
    volume ((Metric.closedBall (0 : ℝ) R)ᶜ) = ⊤ := by
  have hu := measure_univ_of_isAddLeftInvariant (volume : Measure ℝ)
  have hle := measure_univ_le_add_compl (μ := (volume : Measure ℝ)) (Metric.closedBall (0 : ℝ) R)
  have hb : volume (Metric.closedBall (0 : ℝ) R) < ⊤ := measure_closedBall_lt_top
  rw [hu] at hle
  by_contra hne
  have : volume (Metric.closedBall (0 : ℝ) R) + volume ((Metric.closedBall (0 : ℝ) R)ᶜ) < ⊤ :=
    ENNReal.add_lt_top.mpr ⟨hb, lt_top_iff_ne_top.mpr hne⟩
  exact absurd hle (not_le.mpr this)

theorem not_integrable_E3 {f : E3 → ℝ} {R δ : ℝ} (hδ : 0 < δ) (hf : ∀ x : E3, R < ‖x‖ → δ ≤ f x) :
    ¬ Integrable f := by
  intro hi
  have h1 := hi.measure_norm_ge_lt_top hδ
  have hsub : (Metric.closedBall (0 : E3) R)ᶜ ⊆ {x | δ ≤ ‖f x‖} := by
    intro x hx
    simp only [Set.mem_compl_iff, Metric.mem_closedBall, dist_zero_right, not_le] at hx
    simp only [Set.mem_setOf_eq, Real.norm_eq_abs]
    exact (hf x hx).trans (le_abs_self _)
  have := lt_of_le_of_lt (measure_mono hsub) h1
  rw [volume_compl_closedBall_E3] at this
  exact lt_irrefl _ this

theorem not_integrable_R {f : ℝ → ℝ} {R δ : ℝ} (hδ : 0 < δ) (hf : ∀ x : ℝ, R < |x| → δ ≤ f x) :
    ¬ Integrable f := by
  intro hi
  have h1 := hi.measure_norm_ge_lt_top hδ
  have hsub : (Metric.closedBall (0 : ℝ) R)ᶜ ⊆ {x | δ ≤ ‖f x‖} := by
    intro x hx
    simp only [Set.mem_compl_iff, Metric.mem_closedBall, dist_zero_right, not_le,
      Real.norm_eq_abs] at hx
    simp only [Set.mem_setOf_eq, Real.norm_eq_abs]
    exact (hf x hx).trans (le_abs_self _)
  have := lt_of_le_of_lt (measure_mono hsub) h1
  rw [volume_compl_closedBall_R] at this
  exact lt_irrefl _ this

/-- Continuous, zero for `‖x‖ ≤ 1`, faster than every Gaussian in `x` and in `t`. -/
def blowup (t : ℝ) (x : E3) : ℝ := max 0 (‖x‖ - 1) * Real.exp (t ^ 4 + ‖x‖ ^ 4)

theorem blowup_continuous : Continuous (fun z : ℝ × E3 => blowup z.1 z.2) := by
  unfold blowup
  exact (continuous_const.max (continuous_snd.norm.sub continuous_const)).mul
    (Real.continuous_exp.comp ((continuous_fst.pow 4).add (continuous_snd.norm.pow 4)))

/-- **The law holds for every `κ`, by junk zeros on both sides.** -/
theorem blowup_transmutation (κ : ℝ) : GaussianTransmutation κ blowup := by
  intro t c l hl
  have hL : ¬ Integrable (fun x : E3 => Real.exp (-l * ‖x - c‖ ^ 2) * blowup t x) := by
    refine not_integrable_E3 (R := 2 + ‖c‖ + 2 * l) one_pos fun x hx => ?_
    have hc := norm_nonneg c
    have hxc : ‖x - c‖ ≤ 2 * ‖x‖ := by
      have := norm_sub_le x c
      linarith
    have hx2 : 4 * l ≤ ‖x‖ ^ 2 := by nlinarith
    have hm : 1 ≤ max 0 (‖x‖ - 1) := le_max_of_le_right (by linarith)
    have hexp : 0 ≤ -l * ‖x - c‖ ^ 2 + (t ^ 4 + ‖x‖ ^ 4) := by
      have h1 : ‖x - c‖ ^ 2 ≤ 4 * ‖x‖ ^ 2 := by
        have := norm_nonneg (x - c)
        nlinarith
      have h2 : l * ‖x - c‖ ^ 2 ≤ l * (4 * ‖x‖ ^ 2) := mul_le_mul_of_nonneg_left h1 hl.le
      nlinarith [pow_nonneg (sq_nonneg t) 2, sq_nonneg (‖x‖ ^ 2)]
    have he : 1 ≤ Real.exp (-l * ‖x - c‖ ^ 2 + (t ^ 4 + ‖x‖ ^ 4)) := Real.one_le_exp hexp
    unfold blowup
    calc (1 : ℝ) ≤ max 0 (‖x‖ - 1) * Real.exp (-l * ‖x - c‖ ^ 2 + (t ^ 4 + ‖x‖ ^ 4)) := by
          nlinarith
      _ = _ := by rw [Real.exp_add]; ring
  rw [integral_undef hL]
  by_cases hc1 : ‖c‖ ≤ 1
  · have h0 : ∀ τ : ℝ, Real.exp (-l * τ ^ 2) * blowup (t + τ) c = 0 := by
      intro τ
      unfold blowup
      rw [max_eq_left (by linarith)]
      ring
    simp only [h0, integral_zero, mul_zero]
  · push_neg at hc1
    have hR : ¬ Integrable (fun τ : ℝ => Real.exp (-l * τ ^ 2) * blowup (t + τ) c) := by
      refine not_integrable_R (R := 2 * |t| + 4 * l + 4) (δ := ‖c‖ - 1) (by linarith)
        fun τ hτ => ?_
      have ht := abs_nonneg t
      have hτt : |τ| / 2 ≤ |t + τ| := by
        have := abs_sub_abs_le_abs_sub τ (-t)
        rw [sub_neg_eq_add, abs_neg, add_comm] at this
        linarith
      have hτ2 : 16 * l ≤ τ ^ 2 := by
        have : (4 * l + 4) ^ 2 ≤ τ ^ 2 := by
          rw [← sq_abs τ]
          exact pow_le_pow_left₀ (by positivity) (by linarith) 2
        nlinarith
      have hexp : 0 ≤ -l * τ ^ 2 + ((t + τ) ^ 4 + ‖c‖ ^ 4) := by
        have h4 : (|τ| / 2) ^ 4 ≤ (t + τ) ^ 4 := by
          have := pow_le_pow_left₀ (by positivity) hτt 4
          rwa [show |t + τ| ^ 4 = (t + τ) ^ 4 by
            rw [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, sq_abs, ← pow_mul]] at this
        have h5 : (|τ| / 2) ^ 4 = τ ^ 4 / 16 := by
          rw [div_pow, show (4 : ℕ) = 2 * 2 from rfl, pow_mul, sq_abs, ← pow_mul]
          norm_num
        have h6 : l * τ ^ 2 ≤ τ ^ 4 / 16 := by
          have := mul_le_mul_of_nonneg_right hτ2 (sq_nonneg τ)
          nlinarith
        nlinarith [pow_nonneg (sq_nonneg ‖c‖) 2]
      have he : 1 ≤ Real.exp (-l * τ ^ 2 + ((t + τ) ^ 4 + ‖c‖ ^ 4)) := Real.one_le_exp hexp
      have hm : max 0 (‖c‖ - 1) = ‖c‖ - 1 := max_eq_right (by linarith)
      unfold blowup
      rw [hm]
      calc ‖c‖ - 1 ≤ (‖c‖ - 1) * Real.exp (-l * τ ^ 2 + ((t + τ) ^ 4 + ‖c‖ ^ 4)) := by
            nlinarith
        _ = _ := by rw [Real.exp_add]; ring
    rw [integral_undef hR, mul_zero]

/-- The chain's unique continuation with the bound dropped. -/
def UCNoBound : Prop :=
  ∀ (κ : ℝ) (u : ℝ → E3 → ℝ), GaussianTransmutation κ u →
    Continuous (fun z : ℝ × E3 => u z.1 z.2) →
    ∀ (T' ε : ℝ), 0 < ε → ∀ c : E3, (∀ t x, |t| < T' → ‖x - c‖ < ε → u t x = 0) →
    ∀ t x, |t| + ‖x - c‖ < T' → u t x = 0

/-- **It is false, even at the chain's constant `κ = π² m²`.** -/
theorem not_UCNoBound : ¬ UCNoBound := by
  intro h
  let x₁ : E3 := EuclideanSpace.single 0 (3 / 2)
  have hx₁ : ‖x₁‖ = 3 / 2 := by simp [x₁]
  have hvan : ∀ t x, |t| < 2 → ‖x - 0‖ < 1 → blowup t x = 0 := by
    intro t x _ hx
    rw [sub_zero] at hx
    unfold blowup
    rw [max_eq_left (by linarith)]
    ring
  have hz := h (Real.pi ^ 2 * 1 ^ 2) blowup (blowup_transmutation _) blowup_continuous 2 1 one_pos 0
    hvan 0 x₁ (by rw [abs_zero, zero_add, sub_zero, hx₁]; norm_num)
  unfold blowup at hz
  rw [hx₁] at hz
  have : max (0 : ℝ) (3 / 2 - 1) * Real.exp (0 ^ 4 + (3 / 2) ^ 4) ≠ 0 := by
    apply mul_ne_zero
    · rw [max_eq_right (by norm_num)]; norm_num
    · exact (Real.exp_pos _).ne'
  exact this hz

#print axioms blowup_transmutation
#print axioms not_UCNoBound

end PhysProof.DensityR3Junk
