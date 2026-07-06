import PhysProof.Physics.Quantum.HilbertSpaceQM

open scoped InnerProductSpace
open Real Filter Topology Set

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem stdDev_nonneg (A : Observable H) (ψ : QuantumState H) : 0 ≤ stdDev A ψ :=
  Real.sqrt_nonneg _

theorem survivalProbability_continuous (H_op : Observable H) (ψ : QuantumState H) :
    Continuous (survivalProbability H_op ψ) :=
  continuous_iff_continuousAt.2 fun t => (survivalProbability_hasDerivAt H_op ψ t).continuousAt

/-- **Local nonlinear Grönwall at a revival point** (THE analytic core). -/
theorem sqrt_one_sub_survivalProbability_le (H_op : Observable H) (ψ : QuantumState H) {x z : ℝ}
    (hP1 : survivalProbability H_op ψ x = 1) (hxz : x ≤ z) :
    Real.sqrt (1 - survivalProbability H_op ψ z) ≤ stdDev H_op ψ * (z - x) := by
  set P := survivalProbability H_op ψ with hPdef
  set ΔE := stdDev H_op ψ with hΔE
  have hΔE0 : 0 ≤ ΔE := stdDev_nonneg H_op ψ
  set g : ℝ → ℝ := fun s => Real.sqrt (1 - P s) with hg_def
  have hP_cont : Continuous P := survivalProbability_continuous H_op ψ
  have hg_cont : Continuous g := Real.continuous_sqrt.comp (continuous_const.sub hP_cont)
  -- interior derivative brick for g = √(1−P): where P < 1, |g'| ≤ ΔE
  have hg_brick : ∀ s, P s < 1 → ∃ d, HasDerivAt g d s ∧ |d| ≤ ΔE := by
    intro s hs
    have hPs_nn : 0 ≤ P s := survivalProbability_nonneg H_op ψ s
    have h1mP_pos : 0 < 1 - P s := by linarith
    have hP_d : HasDerivAt P
        (2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ s)
          (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op s ψ.1)))) s :=
      survivalProbability_hasDerivAt H_op ψ s
    set D := 2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ s)
          (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op s ψ.1))) with hD
    have hbound : |D| ≤ 2 * ΔE * Real.sqrt (P s * (1 - P s)) :=
      survivalProbability_deriv_abs_le H_op ψ s
    have h1mP_d : HasDerivAt (fun u => 1 - P u) (-D) s := by
      simpa using (hasDerivAt_const s (1:ℝ)).sub hP_d
    have hg_d : HasDerivAt g (-D / (2 * Real.sqrt (1 - P s))) s :=
      h1mP_d.sqrt (ne_of_gt h1mP_pos)
    refine ⟨-D / (2 * Real.sqrt (1 - P s)), hg_d, ?_⟩
    have hs1mP_pos : 0 < Real.sqrt (1 - P s) := Real.sqrt_pos.mpr h1mP_pos
    have hsplit : Real.sqrt (P s * (1 - P s)) = Real.sqrt (P s) * Real.sqrt (1 - P s) :=
      Real.sqrt_mul hPs_nn _
    have hsqrtPs_le : Real.sqrt (P s) ≤ 1 := by
      rw [show (1:ℝ) = Real.sqrt 1 from Real.sqrt_one.symm]
      exact Real.sqrt_le_sqrt (survivalProbability_le_one H_op ψ s)
    rw [abs_div, abs_neg, abs_of_pos (by positivity : (0:ℝ) < 2 * Real.sqrt (1 - P s))]
    rw [div_le_iff₀ (by positivity)]
    calc |D| ≤ 2 * ΔE * Real.sqrt (P s * (1 - P s)) := hbound
      _ = 2 * ΔE * (Real.sqrt (P s) * Real.sqrt (1 - P s)) := by rw [hsplit]
      _ ≤ 2 * ΔE * (1 * Real.sqrt (1 - P s)) := by gcongr
      _ = ΔE * (2 * Real.sqrt (1 - P s)) := by ring
  -- main argument
  rcases eq_or_lt_of_le hxz with rfl | hxz'
  · rw [hP1]; simp
  · -- S := revival times in [x,z];  m := last revival ≤ z
    set S := Icc x z ∩ {s | P s = 1} with hS_def
    have hSne : S.Nonempty := ⟨x, ⟨left_mem_Icc.mpr hxz, hP1⟩⟩
    have hSclosed : IsClosed S := isClosed_Icc.inter (isClosed_eq hP_cont continuous_const)
    have hSbdd : BddAbove S := bddAbove_Icc.mono inter_subset_left
    set m := sSup S with hm_def
    have hmS : m ∈ S := hSclosed.csSup_mem hSne hSbdd
    have hxm : x ≤ m := hmS.1.1
    have hmz : m ≤ z := hmS.1.2
    have hPm : P m = 1 := hmS.2
    have hgm : g m = 0 := by show Real.sqrt (1 - P m) = 0; rw [hPm, sub_self, Real.sqrt_zero]
    have hPlt_on : ∀ s, m < s → s ≤ z → P s < 1 := by
      intro s hms hsz
      rcases lt_or_eq_of_le (survivalProbability_le_one H_op ψ s) with h | h
      · exact h
      · exact absurd (le_csSup hSbdd ⟨⟨le_trans hxm hms.le, hsz⟩, h⟩) (by linarith)
    rcases eq_or_lt_of_le hmz with hmeqz | hmz'
    · -- m = z: full revival at z, LHS = 0
      show Real.sqrt (1 - P z) ≤ ΔE * (z - x)
      have hPz1 : P z = 1 := by rw [← hmeqz]; exact hPm
      rw [hPz1, sub_self, Real.sqrt_zero]
      exact mul_nonneg hΔE0 (by linarith)
    · -- m < z: segment-MVT on [m+ε,z], then ε → 0
      have hbound_eps : ∀ ε, 0 < ε → ε < z - m →
          g z ≤ g (m + ε) + ΔE * (z - (m + ε)) := by
        intro ε hε hεz
        have hmε_z : m + ε ≤ z := by linarith
        have hmε_lt_z : m + ε < z := by linarith
        have huniq : UniqueDiffOn ℝ (Icc (m + ε) z) := uniqueDiffOn_Icc hmε_lt_z
        have hPlt_seg : ∀ s ∈ Icc (m + ε) z, P s < 1 := fun s hs =>
          hPlt_on s (by linarith [hs.1]) hs.2
        have hDiff : DifferentiableOn ℝ g (Icc (m + ε) z) := by
          intro s hs
          obtain ⟨d, hd, _⟩ := hg_brick s (hPlt_seg s hs)
          exact hd.differentiableAt.differentiableWithinAt
        have hbd : ∀ s ∈ Ico (m + ε) z, ‖derivWithin g (Icc (m + ε) z) s‖ ≤ ΔE := by
          intro s hs
          obtain ⟨d, hd, hdle⟩ := hg_brick s (hPlt_seg s (Ico_subset_Icc_self hs))
          rw [(hd.hasDerivWithinAt).derivWithin (huniq s (Ico_subset_Icc_self hs)),
            Real.norm_eq_abs]
          exact hdle
        have hmvt := norm_image_sub_le_of_norm_deriv_le_segment hDiff hbd z
          (right_mem_Icc.mpr hmε_z)
        rw [Real.norm_eq_abs] at hmvt
        have : g z - g (m + ε) ≤ ΔE * (z - (m + ε)) := (le_abs_self _).trans hmvt
        linarith
      -- limit ε → 0⁺
      have hlim : Tendsto (fun ε => g (m + ε) + ΔE * (z - (m + ε))) (𝓝[>] 0)
          (𝓝 (ΔE * (z - m))) := by
        have h1 : Tendsto (fun ε => g (m + ε)) (𝓝[>] (0:ℝ)) (𝓝 (g m)) := by
          have hc : Continuous (fun ε => g (m + ε)) :=
            hg_cont.comp (continuous_const.add continuous_id)
          have := (hc.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Set.Ioi (0:ℝ)))
          simpa using this
        have h2 : Tendsto (fun ε => ΔE * (z - (m + ε))) (𝓝[>] (0:ℝ))
            (𝓝 (ΔE * (z - m))) := by
          have hc : Continuous (fun ε : ℝ => ΔE * (z - (m + ε))) := by fun_prop
          have := (hc.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Set.Ioi (0:ℝ)))
          simpa using this
        rw [hgm] at h1
        have := h1.add h2
        rwa [zero_add] at this
      have hev : ∀ᶠ ε in 𝓝[>] (0:ℝ), g z ≤ g (m + ε) + ΔE * (z - (m + ε)) := by
        have hzm : (0:ℝ) < z - m := by linarith
        have hp : ∀ᶠ ε in 𝓝[>] (0:ℝ), (0:ℝ) < ε := eventually_mem_nhdsWithin
        have hq : ∀ᶠ ε in 𝓝[>] (0:ℝ), ε < z - m :=
          (eventually_of_mem (Iio_mem_nhds hzm) fun ε h => h).filter_mono nhdsWithin_le_nhds
        filter_upwards [hp, hq] with ε hε hεz using hbound_eps ε hε hεz
      have hgz_le : g z ≤ ΔE * (z - m) := ge_of_tendsto hlim hev
      show Real.sqrt (1 - P z) ≤ ΔE * (z - x)
      calc Real.sqrt (1 - P z) = g z := rfl
        _ ≤ ΔE * (z - m) := hgz_le
        _ ≤ ΔE * (z - x) := by apply mul_le_mul_of_nonneg_left (by linarith) hΔE0

/-- **P = 1 degenerate liminf-slope** (reduction to the local Grönwall via `θ ≤ tan θ`). -/
theorem survivalAngle_right_slope_le_at_one (H_op : Observable H) (ψ : QuantumState H) (x : ℝ)
    (hP1 : survivalProbability H_op ψ x = 1) (r : ℝ) (hr : stdDev H_op ψ < r) :
    ∃ᶠ z in 𝓝[>] x,
      slope (fun s => Real.arccos (Real.sqrt (survivalProbability H_op ψ s))) x z < r := by
  set P := survivalProbability H_op ψ with hPdef
  set ΔE := stdDev H_op ψ with hΔE
  have hr0 : 0 < r := lt_of_le_of_lt (stdDev_nonneg H_op ψ) hr
  have hsqrtP_cont : Continuous (fun s => Real.sqrt (P s)) :=
    Real.continuous_sqrt.comp (survivalProbability_continuous H_op ψ)
  have htend : Tendsto (fun s => Real.sqrt (P s)) (𝓝 x) (𝓝 1) := by
    have hval : Real.sqrt (P x) = 1 := by rw [hP1, Real.sqrt_one]
    have hc := hsqrtP_cont.continuousAt (x := x)
    rw [← hval]
    exact hc.tendsto
  have hΔEr : ΔE / r < 1 := by rw [div_lt_one hr0]; exact hr
  have hev1 : ∀ᶠ s in 𝓝 x, ΔE / r < Real.sqrt (P s) := htend.eventually_const_lt hΔEr
  have hev2 : ∀ᶠ s in 𝓝 x, (0 : ℝ) < Real.sqrt (P s) :=
    htend.eventually_const_lt (by positivity)
  apply Filter.Eventually.frequently
  have hev1' := hev1.filter_mono (nhdsWithin_le_nhds (s := Ioi x))
  have hev2' := hev2.filter_mono (nhdsWithin_le_nhds (s := Ioi x))
  have hevz : ∀ᶠ z in 𝓝[>] x, x < z := eventually_mem_nhdsWithin
  filter_upwards [hev1', hev2', hevz] with z hz1 hz2 hzx
  have hzx0 : 0 < z - x := by linarith
  have hsPz_pos : 0 < Real.sqrt (P z) := hz2
  have hfz_lt : Real.arccos (Real.sqrt (P z)) < Real.pi / 2 := by
    rw [Real.arccos_lt_pi_div_two]; exact hsPz_pos
  have hfz_nonneg : 0 ≤ Real.arccos (Real.sqrt (P z)) := Real.arccos_nonneg _
  have htan : Real.arccos (Real.sqrt (P z)) ≤ Real.sqrt (1 - P z) / Real.sqrt (P z) := by
    have h := Real.le_tan hfz_nonneg hfz_lt
    rw [Real.tan_arccos] at h
    rwa [Real.sq_sqrt (survivalProbability_nonneg H_op ψ z)] at h
  have hfx0 : Real.arccos (Real.sqrt (P x)) = 0 := by
    rw [hP1, Real.sqrt_one, Real.arccos_one]
  have hgron : Real.sqrt (1 - P z) ≤ ΔE * (z - x) :=
    sqrt_one_sub_survivalProbability_le H_op ψ hP1 hzx.le
  -- assemble:  slope = arccos(√Pz) / (z-x) < r
  rw [slope_def_field]
  simp only [hfx0, sub_zero]
  rw [div_lt_iff₀ hzx0]
  -- ⊢ arccos(√Pz) < r * (z - x)
  have hstep : Real.arccos (Real.sqrt (P z)) * Real.sqrt (P z) ≤ ΔE * (z - x) := by
    calc Real.arccos (Real.sqrt (P z)) * Real.sqrt (P z)
        ≤ (Real.sqrt (1 - P z) / Real.sqrt (P z)) * Real.sqrt (P z) :=
          mul_le_mul_of_nonneg_right htan hsPz_pos.le
      _ = Real.sqrt (1 - P z) := by field_simp
      _ ≤ ΔE * (z - x) := hgron
  have hΔE_lt : ΔE < r * Real.sqrt (P z) := by
    have h := (div_lt_iff₀ hr0).mp hz1
    linarith
  have hchain : Real.arccos (Real.sqrt (P z)) * Real.sqrt (P z)
      < (r * (z - x)) * Real.sqrt (P z) := by
    calc Real.arccos (Real.sqrt (P z)) * Real.sqrt (P z)
        ≤ ΔE * (z - x) := hstep
      _ < (r * Real.sqrt (P z)) * (z - x) := mul_lt_mul_of_pos_right hΔE_lt hzx0
      _ = (r * (z - x)) * Real.sqrt (P z) := by ring
  exact lt_of_mul_lt_mul_right hchain hsPz_pos.le

end PhysProof

#print axioms PhysProof.sqrt_one_sub_survivalProbability_le
#print axioms PhysProof.survivalAngle_right_slope_le_at_one
