import PhysProof.Physics.Quantum.HilbertSpaceQM

open scoped InnerProductSpace
open Real Filter Topology Set

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The energy spread is nonnegative (it is a norm). -/
theorem stdDev_nonneg (A : Observable H) (ψ : QuantumState H) : 0 ≤ stdDev A ψ :=
  Real.sqrt_nonneg _

/-- `P(t)` is continuous (it has a derivative everywhere). -/
theorem survivalProbability_continuous (H_op : Observable H) (ψ : QuantumState H) :
    Continuous (survivalProbability H_op ψ) :=
  continuous_iff_continuousAt.2 fun t => (survivalProbability_hasDerivAt H_op ψ t).continuousAt

/-- INTERIOR BRICK (from probe 1): on the open lobe `0 < P(t) < 1`, the Fubini–Study angle
`θ(t) = arccos √P(t)` is differentiable with `|θ'(t)| ≤ ΔE`. -/
theorem survivalAngle_hasDerivAt_lobe (H_op : Observable H) (ψ : QuantumState H) (t : ℝ)
    (hpos : 0 < survivalProbability H_op ψ t) (hlt : survivalProbability H_op ψ t < 1) :
    ∃ d : ℝ, HasDerivAt (fun s => Real.arccos (Real.sqrt (survivalProbability H_op ψ s))) d t
      ∧ |d| ≤ stdDev H_op ψ := by
  set P := survivalProbability H_op ψ with hPdef
  set D := 2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ t)
        (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1))) with hDdef
  have hP : HasDerivAt P D t := survivalProbability_hasDerivAt H_op ψ t
  have hPt_ne : P t ≠ 0 := ne_of_gt hpos
  have hsqrt : HasDerivAt (fun s => Real.sqrt (P s)) (D / (2 * Real.sqrt (P t))) t :=
    hP.sqrt hPt_ne
  have hsPt_pos : 0 < Real.sqrt (P t) := Real.sqrt_pos.mpr hpos
  have hsPt_ne1 : Real.sqrt (P t) ≠ 1 := by
    intro h
    have : P t = 1 := by
      have := Real.sq_sqrt hpos.le
      rw [h] at this; simpa using this.symm
    linarith
  have hsPt_ne_neg1 : Real.sqrt (P t) ≠ -1 := by
    have := hsPt_pos; intro h; rw [h] at this; linarith
  have harccos : HasDerivAt Real.arccos
      (-(1 / Real.sqrt (1 - (Real.sqrt (P t)) ^ 2))) (Real.sqrt (P t)) :=
    Real.hasDerivAt_arccos hsPt_ne_neg1 hsPt_ne1
  have hcomp := harccos.comp t hsqrt
  have hsq : (Real.sqrt (P t)) ^ 2 = P t := Real.sq_sqrt hpos.le
  have h1mP_pos : 0 < 1 - P t := by linarith
  have hs1mP_pos : 0 < Real.sqrt (1 - P t) := Real.sqrt_pos.mpr h1mP_pos
  refine ⟨-(1 / Real.sqrt (1 - (Real.sqrt (P t)) ^ 2)) * (D / (2 * Real.sqrt (P t))), ?_, ?_⟩
  · simpa [Function.comp] using hcomp
  · rw [hsq]
    have hbound : |D| ≤ 2 * stdDev H_op ψ * Real.sqrt (P t * (1 - P t)) := by
      have := survivalProbability_deriv_abs_le H_op ψ t
      simpa [hDdef, hPdef] using this
    have hsplit : Real.sqrt (P t * (1 - P t)) = Real.sqrt (P t) * Real.sqrt (1 - P t) :=
      Real.sqrt_mul hpos.le _
    have habs : |(-(1 / Real.sqrt (1 - P t)) * (D / (2 * Real.sqrt (P t))))|
        = |D| / (2 * Real.sqrt (P t) * Real.sqrt (1 - P t)) := by
      rw [abs_mul, abs_neg, abs_div, abs_div]
      rw [abs_of_pos hs1mP_pos, abs_of_pos (by positivity : (0:ℝ) < 2 * Real.sqrt (P t))]
      rw [abs_one]
      field_simp
    rw [habs]
    rw [div_le_iff₀ (by positivity)]
    calc |D| ≤ 2 * stdDev H_op ψ * Real.sqrt (P t * (1 - P t)) := hbound
      _ = stdDev H_op ψ * (2 * Real.sqrt (P t) * Real.sqrt (1 - P t)) := by
          rw [hsplit]; ring

/-- **THE HARD NUB (P = 1 degenerate liminf-slope).**  At a point `x` where the survival
probability has fully revived (`P(x) = 1`, so the Fubini–Study angle `θ(x) = arccos √P(x) = 0`
sits at its floor), the right-hand lower Dini slope of `θ` is still bounded by the energy
spread `ΔE`.  This is the analytic crux the smooth interior brick cannot reach: `arccos √·`
is non-differentiable exactly at `P = 1`, and the bound rests on the *local* nonlinear
comparison `√(1 − P(z)) ≤ ΔE·(z − x)` (Mathlib has no nonlinear/Osgood Grönwall — this needs a
hand-built "back up to the last full-revival, then segment-MVT" argument). -/
theorem survivalAngle_right_slope_le_at_one (H_op : Observable H) (ψ : QuantumState H) (x : ℝ)
    (hP1 : survivalProbability H_op ψ x = 1) (r : ℝ) (hr : stdDev H_op ψ < r) :
    ∃ᶠ z in 𝓝[>] x,
      slope (fun s => Real.arccos (Real.sqrt (survivalProbability H_op ψ s))) x z < r := by
  sorry

/-- **Mandelstam–Tamm geodesic bound** (the projective-distance integral of the rate
inequality): the Fubini–Study angle `arccos ‖A(t)‖ = arccos √P(t)` between the initial state
and its evolute never exceeds the energy spread times elapsed time,
`arccos √P(t) ≤ ΔE·t` for `t ≥ 0`.  Proof: the fencing theorem
`image_le_of_liminf_slope_right_le_deriv_boundary` against the straight barrier `B(t) = ΔE·t`.
The boundary's right-slope hypothesis is the everywhere bound `liminf-slope θ ≤ ΔE`, split by
the value of `P`: the smooth interior `0 < P < 1` (interior brick `|θ'| ≤ ΔE`), the orthogonal
floor `P = 0` (θ at its ceiling `π/2`, so the slope is `≤ 0`), and the revival `P = 1`
(`survivalAngle_right_slope_le_at_one`). -/
theorem arccos_survivalProbability_le (H_op : Observable H) (ψ : QuantumState H) {t : ℝ}
    (ht : 0 ≤ t) :
    Real.arccos (Real.sqrt (survivalProbability H_op ψ t)) ≤ stdDev H_op ψ * t := by
  set f : ℝ → ℝ := fun s => Real.arccos (Real.sqrt (survivalProbability H_op ψ s)) with hf_def
  set ΔE := stdDev H_op ψ with hΔE
  -- the fencing theorem on [0, t]
  have key : ∀ ⦃x⦄, x ∈ Icc 0 t → f x ≤ ΔE * x := by
    apply image_le_of_liminf_slope_right_le_deriv_boundary
        (f := f) (B := fun s => ΔE * s) (B' := fun _ => ΔE)
    · -- continuity of f
      exact (Real.continuous_arccos.comp
        (Real.continuous_sqrt.comp (survivalProbability_continuous H_op ψ))).continuousOn
    · -- f 0 ≤ B 0
      simp only [hf_def, survivalProbability_zero, Real.sqrt_one, Real.arccos_one, mul_zero,
        le_refl]
    · -- continuity of B
      exact (continuous_const.mul continuous_id).continuousOn
    · -- B has derivative ΔE on the right at each point
      intro x _
      simpa using (((hasDerivAt_id x).const_mul ΔE).hasDerivWithinAt : HasDerivWithinAt _ _ (Ici x) x)
    · -- THE BOUND: everywhere liminf-slope of f is ≤ ΔE
      intro x _ r hr
      rcases eq_or_lt_of_le (survivalProbability_nonneg H_op ψ x) with hP0 | hPpos
      · -- P x = 0: θ at its ceiling π/2, slope ≤ 0 < r
        apply Filter.Eventually.frequently
        apply eventually_nhdsWithin_of_forall
        intro z hz
        have hzx : x < z := hz
        rw [slope_def_field]
        have hfx : f x = Real.pi / 2 := by
          simp only [hf_def, ← hP0, Real.sqrt_zero, Real.arccos_zero]
        have hfz_le : f z ≤ Real.pi / 2 := by
          simp only [hf_def]
          rw [show Real.pi / 2 = Real.arccos 0 from (Real.arccos_zero).symm]
          exact Real.arccos_le_arccos (Real.sqrt_nonneg _)
        have hnum : f z - f x ≤ 0 := by rw [hfx]; linarith
        have hden : 0 < z - x := by linarith
        have hquot : (f z - f x) / (z - x) ≤ 0 := div_nonpos_iff.mpr (Or.inr ⟨hnum, hden.le⟩)
        have hr0 : 0 ≤ ΔE := stdDev_nonneg H_op ψ
        linarith [hr, hquot]
      · rcases eq_or_lt_of_le (survivalProbability_le_one H_op ψ x) with hP1 | hPlt
        · -- P x = 1: the hard nub
          exact survivalAngle_right_slope_le_at_one H_op ψ x hP1 r hr
        · -- 0 < P x < 1: interior brick
          obtain ⟨d, hd, hdle⟩ := survivalAngle_hasDerivAt_lobe H_op ψ x hPpos hPlt
          have hdr : d < r := lt_of_le_of_lt ((le_abs_self d).trans hdle) hr
          exact (hd.hasDerivWithinAt).liminf_right_slope_le hdr
  have := key (Set.right_mem_Icc.mpr ht)
  simpa [hf_def] using this

/-- **Mandelstam–Tamm survival bound** `P(t) ≥ cos²(ΔE·t)` for `ΔE·t ≤ π/2`: the survival
probability stays above the squared cosine of the geodesic angle the energy spread permits.
Immediate from the geodesic bound `arccos √P(t) ≤ ΔE·t` and the closing transfer
`cosSq_le_of_arccos_le`. -/
theorem survivalProbability_ge_cosSq (H_op : Observable H) (ψ : QuantumState H) {t : ℝ}
    (ht : 0 ≤ t) (htπ : stdDev H_op ψ * t ≤ Real.pi / 2) :
    Real.cos (stdDev H_op ψ * t) ^ 2 ≤ survivalProbability H_op ψ t := by
  have hgeo := arccos_survivalProbability_le H_op ψ ht
  have hPnn := survivalProbability_nonneg H_op ψ t
  have hr2 : Real.sqrt (survivalProbability H_op ψ t) ≤ 1 := by
    rw [show (1 : ℝ) = Real.sqrt 1 from Real.sqrt_one.symm]
    exact Real.sqrt_le_sqrt (survivalProbability_le_one H_op ψ t)
  have h0θ : 0 ≤ stdDev H_op ψ * t := mul_nonneg (stdDev_nonneg H_op ψ) ht
  have hcs := cosSq_le_of_arccos_le (r := Real.sqrt (survivalProbability H_op ψ t))
    (θ := stdDev H_op ψ * t)
    (by have := Real.sqrt_nonneg (survivalProbability H_op ψ t); linarith) hr2 h0θ htπ hgeo
  -- (√P)² = P
  rwa [Real.sq_sqrt hPnn] at hcs

/-- **The Mandelstam–Tamm quantum speed limit** `τ·ΔE ≥ π/2`: any state needs at least
`π/(2·ΔE)` to reach an orthogonal (fully distinguishable) state.  If the survival probability
vanishes at time `τ` (`P(τ) = 0`, orthogonality), then `π/2 ≤ ΔE·τ`.  Proof: the geodesic
bound at `τ` reads `arccos √0 = arccos 0 = π/2 ≤ ΔE·τ`. -/
theorem orthogonalization_time_bound (H_op : Observable H) (ψ : QuantumState H) {τ : ℝ}
    (hτ : 0 ≤ τ) (horth : survivalProbability H_op ψ τ = 0) :
    Real.pi / 2 ≤ stdDev H_op ψ * τ := by
  have hgeo := arccos_survivalProbability_le H_op ψ hτ
  rwa [horth, Real.sqrt_zero, Real.arccos_zero] at hgeo

end PhysProof
