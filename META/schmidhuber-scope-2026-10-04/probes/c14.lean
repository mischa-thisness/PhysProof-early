import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest
import PhysProof.Validation.CosmologyGravity.PrecisionGRTest
import PhysProof.Foundations.Interpretability.ParetoMDL

/-! Scoping file (2026-10-04), PROBER pass for candidate c14
(`mercury_discovery_bits_by_resolution` / `progress_is_not_consistency`).
Base: `design_physics_bridge_01_mercury.lean` (all statements kept verbatim),
plus a prober section "ADVERSARIAL CONTROLS AND STRENGTHENINGS" at the end.
Convention: in-tree AI-Feynman residual bits `dlReal ε r = ½ log₂ (1 + (r/ε)²)`
(`Interpretability/ParetoMDL.lean:293`; a convention, not a Kraft code length).
Not a tracked module. -/

set_option autoImplicit false
namespace PhysProof.SchmidhuberScope.C14

open PhysProof PhysProof.Interpretability

/-- Bits saved on ONE datum `v` at observer resolution `ε` when the prediction
    changes from `old` to `new` (residual part of the two-part code only). -/
noncomputable def residualBitsSaved (ε old new v : ℝ) : ℝ :=
  dlReal ε (old - v) - dlReal ε (new - v)

/-- Closed form used by every proof below. -/
theorem residualBitsSaved_eq (ε old new v : ℝ) (hε : 0 < ε) :
    residualBitsSaved ε old new v =
      (1 / 2) * Real.logb 2 ((ε ^ 2 + (old - v) ^ 2) / (ε ^ 2 + (new - v) ^ 2)) := by
  unfold residualBitsSaved dlReal logPlus
  have hε2 : (0 : ℝ) < ε ^ 2 := by positivity
  have h1 : (1 : ℝ) + ((old - v) / ε) ^ 2 = (ε ^ 2 + (old - v) ^ 2) / ε ^ 2 := by
    field_simp
  have h2 : (1 : ℝ) + ((new - v) / ε) ^ 2 = (ε ^ 2 + (new - v) ^ 2) / ε ^ 2 := by
    field_simp
  have hn1 : (0 : ℝ) < (ε ^ 2 + (old - v) ^ 2) / ε ^ 2 := by positivity
  have hn2 : (0 : ℝ) < (ε ^ 2 + (new - v) ^ 2) / ε ^ 2 := by positivity
  rw [h1, h2, ← mul_sub, ← Real.logb_div hn1.ne' hn2.ne']
  congr 2
  field_simp

/-- Lower bound engine: if `2^(2k) · (ε² + new-residual²) < ε² + old-residual²`
    then more than `k` bits are saved. -/
theorem residualBitsSaved_gt (ε old new v : ℝ) (k : ℕ) (hε : 0 < ε)
    (h : (2 : ℝ) ^ (2 * k) * (ε ^ 2 + (new - v) ^ 2) < ε ^ 2 + (old - v) ^ 2) :
    (k : ℝ) < residualBitsSaved ε old new v := by
  rw [residualBitsSaved_eq ε old new v hε]
  have hden : (0 : ℝ) < ε ^ 2 + (new - v) ^ 2 := by positivity
  have hlt : (2 : ℝ) ^ (2 * k) < (ε ^ 2 + (old - v) ^ 2) / (ε ^ 2 + (new - v) ^ 2) := by
    rw [lt_div_iff₀ hden]; exact h
  have hpos : (0 : ℝ) < (2 : ℝ) ^ (2 * k) := by positivity
  have hlog : Real.logb 2 ((2 : ℝ) ^ (2 * k)) <
      Real.logb 2 ((ε ^ 2 + (old - v) ^ 2) / (ε ^ 2 + (new - v) ^ 2)) :=
    Real.logb_lt_logb one_lt_two hpos hlt
  have hk : Real.logb 2 ((2 : ℝ) ^ (2 * k)) = 2 * k := by
    rw [← Real.rpow_natCast, Real.logb_rpow (by norm_num) (by norm_num)]
    push_cast; ring
  rw [hk] at hlog
  linarith

/-- Upper bound engine (coarse observer): if the OLD residual is no larger than
    the resolution, at most half a bit can be saved by ANY new prediction. -/
theorem residualBitsSaved_le_half (ε old new v : ℝ) (hε : 0 < ε)
    (h : |old - v| ≤ ε) : residualBitsSaved ε old new v ≤ 1 / 2 := by
  unfold residualBitsSaved
  have hnn : 0 ≤ dlReal ε (new - v) := dlReal_nonneg _ _
  have hle : dlReal ε (old - v) ≤ 1 / 2 := by
    have habs : dlReal ε (old - v) = logPlus (|old - v| / ε) := by
      unfold dlReal logPlus
      rw [div_pow, div_pow, sq_abs]
    rw [habs, ← logPlus_one]
    apply logPlus_monotoneOn
    · exact div_nonneg (abs_nonneg _) hε.le
    · norm_num
    · rw [div_le_one hε]; exact h
  linarith

/-- Observer-monotonicity: a finer instrument never sees FEWER bits of progress,
    provided the new theory's residual is no larger than the old one's. -/
theorem residualBitsSaved_antitone_in_resolution (ε₁ ε₂ old new v : ℝ)
    (h1 : 0 < ε₁) (h12 : ε₁ ≤ ε₂) (hres : |new - v| ≤ |old - v|) :
    residualBitsSaved ε₂ old new v ≤ residualBitsSaved ε₁ old new v := by
  have h2 : 0 < ε₂ := lt_of_lt_of_le h1 h12
  rw [residualBitsSaved_eq ε₂ old new v h2, residualBitsSaved_eq ε₁ old new v h1]
  have hsq : (new - v) ^ 2 ≤ (old - v) ^ 2 := by
    have := pow_le_pow_left₀ (abs_nonneg (new - v)) hres 2
    rwa [sq_abs, sq_abs] at this
  have he : ε₁ ^ 2 ≤ ε₂ ^ 2 := pow_le_pow_left₀ h1.le h12 2
  have hd1 : (0 : ℝ) < ε₁ ^ 2 + (new - v) ^ 2 := by positivity
  have hd2 : (0 : ℝ) < ε₂ ^ 2 + (new - v) ^ 2 := by positivity
  have hn2 : (0 : ℝ) < (ε₂ ^ 2 + (old - v) ^ 2) / (ε₂ ^ 2 + (new - v) ^ 2) := by positivity
  refine mul_le_mul_of_nonneg_left ?_ (by norm_num)
  apply Real.logb_le_logb_of_le one_lt_two hn2
  rw [div_le_div_iff₀ hd2 hd1]
  nlinarith [mul_nonneg (sub_nonneg.mpr hsq) (sub_nonneg.mpr he)]

/-! ### C1: Mercury (Park et al. 2017) -/

/-- ASSUMPTION carried in a name, not a theorem: the datum is the ANOMALOUS residual
    (observed minus Newtonian planetary perturbations), so Newtonian gravity's
    prediction for it is 0 by construction of the datum. -/
def newtonMercuryAnomalyPrediction : ℚ := 0

/-- **Fine observer.** At any resolution at or below the MESSENGER-ranging 1σ
    (0.0009 arcsec/century), replacing Newton's 0 by the derived GR value saves
    MORE THAN 15 BITS on this one datum. Uses only `|GR − measured| < σ`. -/
theorem mercury_discovery_gt_15_bits (ε : ℝ) (hε : 0 < ε)
    (hfine : ε ≤ (mercury_perihelion_residual.uncertainty : ℝ)) :
    (15 : ℝ) < residualBitsSaved ε (newtonMercuryAnomalyPrediction : ℝ)
      (mercuryGRPrecession_arcsec_per_century : ℝ)
      (mercury_perihelion_residual.value : ℝ) := by
  have hval : (mercury_perihelion_residual.value : ℝ) = 429799 / 10000 :=
    mercury_perihelion_residual_value
  have hunc : (mercury_perihelion_residual.uncertainty : ℝ) = 9 / 10000 := by
    simp [mercury_perihelion_residual]
  have hgr := mercuryGRPrecession_matches_measured
  rw [hunc] at hgr hfine
  have hsq : ((mercuryGRPrecession_arcsec_per_century : ℝ) -
      (mercury_perihelion_residual.value : ℝ)) ^ 2 < (9 / 10000 : ℝ) ^ 2 := by
    rw [← sq_abs]; exact pow_lt_pow_left₀ hgr (abs_nonneg _) (by norm_num)
  have hε2 : ε ^ 2 ≤ (9 / 10000 : ℝ) ^ 2 := pow_le_pow_left₀ hε.le hfine 2
  have key := residualBitsSaved_gt ε (newtonMercuryAnomalyPrediction : ℝ)
    (mercuryGRPrecession_arcsec_per_century : ℝ)
    (mercury_perihelion_residual.value : ℝ) 15 hε ?_
  · exact_mod_cast key
  · have hold : ((newtonMercuryAnomalyPrediction : ℝ) -
        (mercury_perihelion_residual.value : ℝ)) ^ 2 = (429799 / 10000 : ℝ) ^ 2 := by
      rw [hval]; norm_num [newtonMercuryAnomalyPrediction]
    rw [hold]
    have hε2' : (0 : ℝ) ≤ ε ^ 2 := by positivity
    nlinarith

/-- **Upper control at instrument resolution.** At `ε = σ` the saving is also
    BELOW 16 bits, wherever GR sits inside the noise (uses only `dlReal ≥ 0`).
    So "more than 15 bits" cannot be strengthened to 16: the bracket is (15, 16). -/
theorem mercury_discovery_lt_16_bits_at_sigma (new : ℝ) :
    residualBitsSaved (mercury_perihelion_residual.uncertainty : ℝ)
      (newtonMercuryAnomalyPrediction : ℝ) new
      (mercury_perihelion_residual.value : ℝ) < 16 := by
  have hval : (mercury_perihelion_residual.value : ℝ) = 429799 / 10000 :=
    mercury_perihelion_residual_value
  have hunc : (mercury_perihelion_residual.uncertainty : ℝ) = 9 / 10000 := by
    simp [mercury_perihelion_residual]
  unfold residualBitsSaved
  have hnn : 0 ≤ dlReal (mercury_perihelion_residual.uncertainty : ℝ)
      (new - (mercury_perihelion_residual.value : ℝ)) := dlReal_nonneg _ _
  have hold : dlReal (mercury_perihelion_residual.uncertainty : ℝ)
      ((newtonMercuryAnomalyPrediction : ℝ) - (mercury_perihelion_residual.value : ℝ)) < 16 := by
    rw [hval, hunc]
    unfold dlReal logPlus
    have hx : (1 : ℝ) + (((newtonMercuryAnomalyPrediction : ℝ) - 429799 / 10000) / (9 / 10000)) ^ 2
        < (2 : ℝ) ^ (32 : ℕ) := by
      norm_num [newtonMercuryAnomalyPrediction]
    have hpos : (0 : ℝ) < 1 + (((newtonMercuryAnomalyPrediction : ℝ) - 429799 / 10000) /
        (9 / 10000)) ^ 2 := by positivity
    have hlog := Real.logb_lt_logb one_lt_two hpos hx
    have hk : Real.logb 2 ((2 : ℝ) ^ (32 : ℕ)) = 32 := by
      rw [← Real.rpow_natCast, Real.logb_rpow (by norm_num) (by norm_num)]
      norm_num
    rw [hk] at hlog
    linarith
  linarith


/-- **Coarse observer.** At any resolution at or above the size of the anomaly
    itself (42.9799 arcsec/century), NO theory can save more than half a bit over
    Newton on this datum: the anomaly is below the observer's noise floor. -/
theorem mercury_discovery_le_half_bit_coarse (ε new : ℝ)
    (hcoarse : (mercury_perihelion_residual.value : ℝ) ≤ ε) :
    residualBitsSaved ε (newtonMercuryAnomalyPrediction : ℝ) new
      (mercury_perihelion_residual.value : ℝ) ≤ 1 / 2 := by
  have hval : (mercury_perihelion_residual.value : ℝ) = 429799 / 10000 :=
    mercury_perihelion_residual_value
  have hε : 0 < ε := lt_of_lt_of_le (by rw [hval]; norm_num) hcoarse
  apply residualBitsSaved_le_half ε _ new _ hε
  rw [hval] at hcoarse ⊢
  have : ((newtonMercuryAnomalyPrediction : ℝ) - 429799 / 10000) = -(429799 / 10000) := by
    norm_num [newtonMercuryAnomalyPrediction]
  rw [this, abs_neg, abs_of_pos (by norm_num)]
  exact hcoarse

/-- **Two-part form (S1 "additional compression progress").** With theory costs
    `cN`, `cG` (bits) charged, GR is a shorter total description of this datum
    than Newton iff its EXTRA model cost is below the residual bits saved. -/
theorem gr_two_part_progress_iff (cN cG ε : ℝ) :
    fitDescriptionLength cG ε
        [(mercuryGRPrecession_arcsec_per_century : ℝ) - mercury_perihelion_residual.value]
      < fitDescriptionLength cN ε
        [(newtonMercuryAnomalyPrediction : ℝ) - mercury_perihelion_residual.value]
    ↔ cG - cN < residualBitsSaved ε (newtonMercuryAnomalyPrediction : ℝ)
        (mercuryGRPrecession_arcsec_per_century : ℝ)
        (mercury_perihelion_residual.value : ℝ) := by
  unfold fitDescriptionLength residualBitsSaved
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
  constructor <;> intro h <;> linarith

/-- Same datum, same two theories, opposite verdicts for two observers:
    with a 15-bit dearer model, GR IS two-part progress for the fine observer and
    IS NOT for the coarse one. The observer is a parameter of "discovery". -/
theorem mercury_discovery_is_observer_relative :
    (fitDescriptionLength 15 (9 / 10000)
        [(mercuryGRPrecession_arcsec_per_century : ℝ) - mercury_perihelion_residual.value]
      < fitDescriptionLength 0 (9 / 10000)
        [(newtonMercuryAnomalyPrediction : ℝ) - mercury_perihelion_residual.value]) ∧
    ¬ (fitDescriptionLength 15 43
        [(mercuryGRPrecession_arcsec_per_century : ℝ) - mercury_perihelion_residual.value]
      < fitDescriptionLength 0 43
        [(newtonMercuryAnomalyPrediction : ℝ) - mercury_perihelion_residual.value]) := by
  constructor
  · rw [gr_two_part_progress_iff]
    have h := mercury_discovery_gt_15_bits (9 / 10000) (by norm_num)
      (by simp [mercury_perihelion_residual])
    linarith
  · rw [gr_two_part_progress_iff, not_lt]
    have h := mercury_discovery_le_half_bit_coarse 43
      (mercuryGRPrecession_arcsec_per_century : ℝ)
      (by rw [mercury_perihelion_residual_value]; norm_num)
    linarith

/-! ### C2: progress is not consistency (Hulse–Taylor; lookup-table theory) -/

/-- ASSUMPTION carried in a name: without gravitational radiation the orbital
    period does not decay, so the Newtonian value of `Ṗ_obs / Ṗ_GR` is 0. -/
def newtonHulseTaylorRatioPrediction : ℚ := 0

/-- GR misses the Hulse–Taylor 1σ interval (in-tree theorem) and STILL saves more
    than 8 bits over Newton at that instrument's own resolution. -/
theorem progress_without_consistency :
    (1 : ℝ) ∉ hulse_taylor_ratio.interval ∧
    (8 : ℝ) < residualBitsSaved (hulse_taylor_ratio.uncertainty : ℝ)
      (newtonHulseTaylorRatioPrediction : ℝ) 1 (hulse_taylor_ratio.value : ℝ) := by
  refine ⟨gr_prediction_not_mem_hulse_taylor_1sigma, ?_⟩
  have hv : (hulse_taylor_ratio.value : ℝ) = 9983 / 10000 := hulse_taylor_ratio_value
  have hu : (hulse_taylor_ratio.uncertainty : ℝ) = 16 / 10000 := by
    simp [hulse_taylor_ratio]
  rw [hv, hu]
  have key := residualBitsSaved_gt (16 / 10000) (newtonHulseTaylorRatioPrediction : ℝ) 1
    (9983 / 10000) 8 (by norm_num) (by norm_num [newtonHulseTaylorRatioPrediction])
  exact_mod_cast key

/-- The converse separation. A "lookup-table theory" predicts the datum exactly
    (residual 0, so it is consistent at every σ) by storing it; charged at the same
    convention (`dlReal ε v` bits for the stored value) its total description
    length EQUALS Newton's: zero compression progress. DEFINITIONAL half: the
    table's cost is stipulated to be the residual convention applied to the datum. -/
theorem consistency_without_progress (cN ε : ℝ) :
    (mercury_perihelion_residual.value : ℝ) ∈ mercury_perihelion_residual.interval ∧
    fitDescriptionLength (cN + dlReal ε (mercury_perihelion_residual.value : ℝ)) ε
        [(mercury_perihelion_residual.value : ℝ) - mercury_perihelion_residual.value]
      = fitDescriptionLength cN ε
        [(newtonMercuryAnomalyPrediction : ℝ) - mercury_perihelion_residual.value] := by
  refine ⟨Measurement.value_mem_interval _, ?_⟩
  unfold fitDescriptionLength
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero, sub_self]
  have h0 : dlReal ε 0 = 0 := by unfold dlReal; rw [zero_div]; exact logPlus_zero
  have hneg : dlReal ε ((newtonMercuryAnomalyPrediction : ℝ) -
      (mercury_perihelion_residual.value : ℝ)) =
      dlReal ε (mercury_perihelion_residual.value : ℝ) := by
    have : ((newtonMercuryAnomalyPrediction : ℝ) - (mercury_perihelion_residual.value : ℝ))
        = -(mercury_perihelion_residual.value : ℝ) := by
      norm_num [newtonMercuryAnomalyPrediction]
    rw [this, dlReal_neg]
  rw [h0, hneg]; ring

/-- Ledger: the two in-tree GR tests together fund more than 23 bits of extra
    model cost at instrument resolution. -/
theorem gr_ledger_gt_23_bits :
    (23 : ℝ) <
      residualBitsSaved (mercury_perihelion_residual.uncertainty : ℝ)
        (newtonMercuryAnomalyPrediction : ℝ) (mercuryGRPrecession_arcsec_per_century : ℝ)
        (mercury_perihelion_residual.value : ℝ)
      + residualBitsSaved (hulse_taylor_ratio.uncertainty : ℝ)
        (newtonHulseTaylorRatioPrediction : ℝ) 1 (hulse_taylor_ratio.value : ℝ) := by
  have h1 := mercury_discovery_gt_15_bits (mercury_perihelion_residual.uncertainty : ℝ)
    (by simp [mercury_perihelion_residual]) le_rfl
  have h2 := progress_without_consistency.2
  linarith


/-! ## ADVERSARIAL CONTROLS AND STRENGTHENINGS (prober pass) -/

/-- Upper bound engine, mirror of `residualBitsSaved_gt`. -/
theorem residualBitsSaved_lt (ε old new v : ℝ) (k : ℕ) (hε : 0 < ε)
    (h : ε ^ 2 + (old - v) ^ 2 < (2 : ℝ) ^ (2 * k) * (ε ^ 2 + (new - v) ^ 2)) :
    residualBitsSaved ε old new v < (k : ℝ) := by
  rw [residualBitsSaved_eq ε old new v hε]
  have hden : (0 : ℝ) < ε ^ 2 + (new - v) ^ 2 := by positivity
  have hnum : (0 : ℝ) < (ε ^ 2 + (old - v) ^ 2) / (ε ^ 2 + (new - v) ^ 2) := by positivity
  have hlt : (ε ^ 2 + (old - v) ^ 2) / (ε ^ 2 + (new - v) ^ 2) < (2 : ℝ) ^ (2 * k) := by
    rw [div_lt_iff₀ hden]; exact h
  have hlog := Real.logb_lt_logb one_lt_two hnum hlt
  have hk : Real.logb 2 ((2 : ℝ) ^ (2 * k)) = 2 * k := by
    rw [← Real.rpow_natCast, Real.logb_rpow (by norm_num) (by norm_num)]
    push_cast; ring
  rw [hk] at hlog
  linarith

/-- CONTROL (degenerate resolution). At `ε = 0` every residual is free in the
    `dlReal` convention (`r / 0 = 0` in Lean), so every saving is exactly 0. -/
theorem residualBitsSaved_zero_resolution (old new v : ℝ) :
    residualBitsSaved 0 old new v = 0 := by
  unfold residualBitsSaved dlReal
  simp [logPlus_zero]

/-- CONTROL: the hypothesis `0 < ε` of `mercury_discovery_gt_15_bits` is
    load-bearing. Dropping it makes the statement FALSE (witness `ε = 0`). -/
theorem mercury_gt_15_false_without_positivity :
    ¬ ∀ ε : ℝ, ε ≤ (mercury_perihelion_residual.uncertainty : ℝ) →
      (15 : ℝ) < residualBitsSaved ε (newtonMercuryAnomalyPrediction : ℝ)
        (mercuryGRPrecession_arcsec_per_century : ℝ)
        (mercury_perihelion_residual.value : ℝ) := by
  intro h
  have h0 := h 0 (by simp [mercury_perihelion_residual]; norm_num)
  rw [residualBitsSaved_zero_resolution] at h0
  norm_num at h0

/-- CONTROL: the hypothesis `|new - v| ≤ |old - v|` of
    `residualBitsSaved_antitone_in_resolution` is load-bearing. Without it the
    statement is FALSE: for a WORSE new theory the (negative) saving shrinks in
    magnitude as the observer coarsens. Witness `ε₁ = 1, ε₂ = 2, old = v = 0, new = 1`. -/
theorem antitone_false_without_residual_order :
    ¬ ∀ ε₁ ε₂ old new v : ℝ, 0 < ε₁ → ε₁ ≤ ε₂ →
      residualBitsSaved ε₂ old new v ≤ residualBitsSaved ε₁ old new v := by
  intro h
  have h' := h 1 2 0 1 0 one_pos (by norm_num)
  rw [residualBitsSaved_eq 2 0 1 0 (by norm_num), residualBitsSaved_eq 1 0 1 0 one_pos] at h'
  have hlt : Real.logb 2 (((1 : ℝ) ^ 2 + (0 - 0) ^ 2) / (1 ^ 2 + (1 - 0) ^ 2)) <
      Real.logb 2 (((2 : ℝ) ^ 2 + (0 - 0) ^ 2) / (2 ^ 2 + (1 - 0) ^ 2)) :=
    Real.logb_lt_logb one_lt_two (by norm_num) (by norm_num)
  linarith

/-- The derived GR value sits more than 0.0007 arcsec/century ABOVE the Park
    central value (in-tree docstring quotes the margin as ≈ 0.00079). -/
theorem mercuryGR_residual_gt :
    (7 / 10000 : ℝ) < (mercuryGRPrecession_arcsec_per_century : ℝ) -
      (mercury_perihelion_residual.value : ℝ) := by
  rw [mercury_perihelion_residual_value]
  unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
    mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
    speedOfLight_m_s julianCentury_days
  push_cast
  norm_num

/-- STRENGTHENING of the upper control: for the ACTUAL derived GR value the
    saving is below 16 bits at EVERY positive resolution, not only at `ε = σ`.
    With `mercury_discovery_gt_15_bits` this gives the bracket (15, 16) on the
    whole fine range `0 < ε ≤ σ`. -/
theorem mercury_discovery_lt_16_bits_every_resolution (ε : ℝ) (hε : 0 < ε) :
    residualBitsSaved ε (newtonMercuryAnomalyPrediction : ℝ)
      (mercuryGRPrecession_arcsec_per_century : ℝ)
      (mercury_perihelion_residual.value : ℝ) < 16 := by
  have hr := mercuryGR_residual_gt
  have hr2 : (7 / 10000 : ℝ) ^ 2 < ((mercuryGRPrecession_arcsec_per_century : ℝ) -
      (mercury_perihelion_residual.value : ℝ)) ^ 2 :=
    pow_lt_pow_left₀ hr (by norm_num) (by norm_num)
  have hold : ((newtonMercuryAnomalyPrediction : ℝ) -
      (mercury_perihelion_residual.value : ℝ)) ^ 2 = (429799 / 10000 : ℝ) ^ 2 := by
    rw [mercury_perihelion_residual_value]; norm_num [newtonMercuryAnomalyPrediction]
  have key := residualBitsSaved_lt ε (newtonMercuryAnomalyPrediction : ℝ)
    (mercuryGRPrecession_arcsec_per_century : ℝ)
    (mercury_perihelion_residual.value : ℝ) 16 hε ?_
  · exact_mod_cast key
  · rw [hold]
    have hε2 : (0 : ℝ) < ε ^ 2 := by positivity
    nlinarith

/-- The bracket, in one statement, on the whole fine range. -/
theorem mercury_discovery_bits_bracket (ε : ℝ) (hε : 0 < ε)
    (hfine : ε ≤ (mercury_perihelion_residual.uncertainty : ℝ)) :
    (15 : ℝ) < residualBitsSaved ε (newtonMercuryAnomalyPrediction : ℝ)
        (mercuryGRPrecession_arcsec_per_century : ℝ)
        (mercury_perihelion_residual.value : ℝ) ∧
    residualBitsSaved ε (newtonMercuryAnomalyPrediction : ℝ)
        (mercuryGRPrecession_arcsec_per_century : ℝ)
        (mercury_perihelion_residual.value : ℝ) < 16 :=
  ⟨mercury_discovery_gt_15_bits ε hε hfine,
   mercury_discovery_lt_16_bits_every_resolution ε hε⟩

/-- CONTROL (mutant 15 → 16 is FALSE, kernel-checked as a negation). -/
theorem mercury_gt_16_mutant_false :
    ¬ ∀ ε : ℝ, 0 < ε → ε ≤ (mercury_perihelion_residual.uncertainty : ℝ) →
      (16 : ℝ) < residualBitsSaved ε (newtonMercuryAnomalyPrediction : ℝ)
        (mercuryGRPrecession_arcsec_per_century : ℝ)
        (mercury_perihelion_residual.value : ℝ) := by
  intro h
  have hu : (0 : ℝ) < (mercury_perihelion_residual.uncertainty : ℝ) := by
    simp [mercury_perihelion_residual]
  have h1 := h _ hu le_rfl
  have h2 := mercury_discovery_lt_16_bits_every_resolution _ hu
  linarith

/-- "Savings are antitone in resolution", instantiated on the Mercury pair
    (the generic hypothesis `|new - v| ≤ |old - v|` is discharged from in-tree
    facts, so the instance is unconditional). -/
theorem mercury_saving_antitone (ε₁ ε₂ : ℝ) (h1 : 0 < ε₁) (h12 : ε₁ ≤ ε₂) :
    residualBitsSaved ε₂ (newtonMercuryAnomalyPrediction : ℝ)
        (mercuryGRPrecession_arcsec_per_century : ℝ)
        (mercury_perihelion_residual.value : ℝ) ≤
    residualBitsSaved ε₁ (newtonMercuryAnomalyPrediction : ℝ)
        (mercuryGRPrecession_arcsec_per_century : ℝ)
        (mercury_perihelion_residual.value : ℝ) := by
  apply residualBitsSaved_antitone_in_resolution ε₁ ε₂ _ _ _ h1 h12
  have hgr := mercuryGRPrecession_matches_measured
  have hunc : (mercury_perihelion_residual.uncertainty : ℝ) = 9 / 10000 := by
    simp [mercury_perihelion_residual]
  have hold : |(newtonMercuryAnomalyPrediction : ℝ) -
      (mercury_perihelion_residual.value : ℝ)| = 429799 / 10000 := by
    rw [mercury_perihelion_residual_value]
    have : ((newtonMercuryAnomalyPrediction : ℝ) - 429799 / 10000) = -(429799 / 10000) := by
      norm_num [newtonMercuryAnomalyPrediction]
    rw [this, abs_neg, abs_of_pos (by norm_num)]
  rw [hold]; rw [hunc] at hgr
  linarith

/-- CONTROL: the coarse half-bit bound is ATTAINED. At resolution exactly equal
    to the anomaly, a theory predicting the datum exactly saves exactly half a
    bit over Newton. So `≤ 1/2` cannot be improved, and the threshold is sharp
    in the sense that the bound is tight at its boundary. -/
theorem mercury_coarse_half_bit_attained :
    residualBitsSaved (mercury_perihelion_residual.value : ℝ)
      (newtonMercuryAnomalyPrediction : ℝ) (mercury_perihelion_residual.value : ℝ)
      (mercury_perihelion_residual.value : ℝ) = 1 / 2 := by
  unfold residualBitsSaved dlReal
  rw [mercury_perihelion_residual_value]
  have h1 : ((newtonMercuryAnomalyPrediction : ℝ) - 429799 / 10000) / (429799 / 10000) = -1 := by
    norm_num [newtonMercuryAnomalyPrediction]
  rw [h1, logPlus_neg, logPlus_one, sub_self, zero_div, logPlus_zero, sub_zero]

/-- DISGUISE TEST for `gr_two_part_progress_iff`: nothing in it is about Mercury
    or GR. It is the one-line algebra of two-part codes on any single datum. -/
theorem two_part_progress_iff (cOld cNew ε old new v : ℝ) :
    fitDescriptionLength cNew ε [new - v] < fitDescriptionLength cOld ε [old - v]
    ↔ cNew - cOld < residualBitsSaved ε old new v := by
  unfold fitDescriptionLength residualBitsSaved
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
  constructor <;> intro h <;> linarith

/-- CONTROL ("8 cannot be 9"): the Hulse–Taylor saving at its own σ is below 9 bits. -/
theorem hulse_taylor_saving_lt_9_bits :
    residualBitsSaved (hulse_taylor_ratio.uncertainty : ℝ)
      (newtonHulseTaylorRatioPrediction : ℝ) 1 (hulse_taylor_ratio.value : ℝ) < 9 := by
  have hv : (hulse_taylor_ratio.value : ℝ) = 9983 / 10000 := hulse_taylor_ratio_value
  have hu : (hulse_taylor_ratio.uncertainty : ℝ) = 16 / 10000 := by
    simp [hulse_taylor_ratio]
  rw [hv, hu]
  have key := residualBitsSaved_lt (16 / 10000) (newtonHulseTaylorRatioPrediction : ℝ) 1
    (9983 / 10000) 9 (by norm_num) (by norm_num [newtonHulseTaylorRatioPrediction])
  exact_mod_cast key

/-- CONTROL (ledger mutant 23 → 24 is FALSE): the two savings at instrument
    resolution total LESS than 24 bits, so `gr_ledger_gt_23_bits` is sharp to the
    integer. Needs the actual GR value (`mercuryGR_residual_gt`), not only
    `|GR - v| < σ`. -/
theorem gr_ledger_lt_24_bits :
    residualBitsSaved (mercury_perihelion_residual.uncertainty : ℝ)
        (newtonMercuryAnomalyPrediction : ℝ) (mercuryGRPrecession_arcsec_per_century : ℝ)
        (mercury_perihelion_residual.value : ℝ)
      + residualBitsSaved (hulse_taylor_ratio.uncertainty : ℝ)
        (newtonHulseTaylorRatioPrediction : ℝ) 1 (hulse_taylor_ratio.value : ℝ) < 24 := by
  have hv : (hulse_taylor_ratio.value : ℝ) = 9983 / 10000 := hulse_taylor_ratio_value
  have hu : (hulse_taylor_ratio.uncertainty : ℝ) = 16 / 10000 := by
    simp [hulse_taylor_ratio]
  have hunc : (mercury_perihelion_residual.uncertainty : ℝ) = 9 / 10000 := by
    simp [mercury_perihelion_residual]
  have hr := mercuryGR_residual_gt
  have hr2 : (7 / 10000 : ℝ) ^ 2 < ((mercuryGRPrecession_arcsec_per_century : ℝ) -
      (mercury_perihelion_residual.value : ℝ)) ^ 2 :=
    pow_lt_pow_left₀ hr (by norm_num) (by norm_num)
  have hold : ((newtonMercuryAnomalyPrediction : ℝ) -
      (mercury_perihelion_residual.value : ℝ)) ^ 2 = (429799 / 10000 : ℝ) ^ 2 := by
    rw [mercury_perihelion_residual_value]; norm_num [newtonMercuryAnomalyPrediction]
  rw [hu, hv, hunc, residualBitsSaved_eq _ _ _ _ (by norm_num : (0 : ℝ) < 9 / 10000),
    residualBitsSaved_eq _ _ _ _ (by norm_num : (0 : ℝ) < 16 / 10000), hold, ← mul_add]
  set d : ℝ := (9 / 10000 : ℝ) ^ 2 + ((mercuryGRPrecession_arcsec_per_century : ℝ) -
      (mercury_perihelion_residual.value : ℝ)) ^ 2 with hd
  have hdlo : (130 / 10 ^ 8 : ℝ) < d := by rw [hd]; linarith
  have hdpos : (0 : ℝ) < d := lt_trans (by norm_num) hdlo
  have hA : (0 : ℝ) < ((9 / 10000 : ℝ) ^ 2 + (429799 / 10000) ^ 2) / d := by positivity
  have hB : (0 : ℝ) < ((16 / 10000 : ℝ) ^ 2 +
      ((newtonHulseTaylorRatioPrediction : ℝ) - 9983 / 10000) ^ 2) /
      ((16 / 10000) ^ 2 + (1 - 9983 / 10000) ^ 2) := by
    norm_num [newtonHulseTaylorRatioPrediction]
  rw [← Real.logb_mul hA.ne' hB.ne']
  have hprod : ((9 / 10000 : ℝ) ^ 2 + (429799 / 10000) ^ 2) / d *
      (((16 / 10000 : ℝ) ^ 2 + ((newtonHulseTaylorRatioPrediction : ℝ) - 9983 / 10000) ^ 2) /
      ((16 / 10000) ^ 2 + (1 - 9983 / 10000) ^ 2)) < (2 : ℝ) ^ (48 : ℕ) := by
    have hB' : ((16 / 10000 : ℝ) ^ 2 +
        ((newtonHulseTaylorRatioPrediction : ℝ) - 9983 / 10000) ^ 2) /
        ((16 / 10000) ^ 2 + (1 - 9983 / 10000) ^ 2) < 182865 := by
      norm_num [newtonHulseTaylorRatioPrediction]
    have hA' : ((9 / 10000 : ℝ) ^ 2 + (429799 / 10000) ^ 2) / d < 1421000000 := by
      rw [div_lt_iff₀ hdpos]
      nlinarith
    calc _ < (1421000000 : ℝ) * 182865 := mul_lt_mul'' hA' hB' hA.le hB.le
      _ < (2 : ℝ) ^ (48 : ℕ) := by norm_num
  have hlog := Real.logb_lt_logb one_lt_two (mul_pos hA hB) hprod
  have hk : Real.logb 2 ((2 : ℝ) ^ (48 : ℕ)) = 48 := by
    rw [← Real.rpow_natCast, Real.logb_rpow (by norm_num) (by norm_num)]
    norm_num
  rw [hk] at hlog
  linarith

/-- Vacuity witnesses: both observer regimes are inhabited. -/
example : (0 : ℝ) < 9 / 10000 ∧ (9 / 10000 : ℝ) ≤ (mercury_perihelion_residual.uncertainty : ℝ) :=
  ⟨by norm_num, by simp [mercury_perihelion_residual]⟩
example : (mercury_perihelion_residual.value : ℝ) ≤ 43 := by
  rw [mercury_perihelion_residual_value]; norm_num

#print axioms residualBitsSaved_eq
#print axioms residualBitsSaved_zero_resolution
#print axioms mercury_gt_15_false_without_positivity
#print axioms antitone_false_without_residual_order
#print axioms mercuryGR_residual_gt
#print axioms mercury_discovery_lt_16_bits_every_resolution
#print axioms mercury_discovery_bits_bracket
#print axioms mercury_gt_16_mutant_false
#print axioms mercury_saving_antitone
#print axioms mercury_coarse_half_bit_attained
#print axioms two_part_progress_iff
#print axioms hulse_taylor_saving_lt_9_bits
#print axioms gr_ledger_lt_24_bits
#print axioms mercury_discovery_gt_15_bits
#print axioms mercury_discovery_lt_16_bits_at_sigma
#print axioms mercury_discovery_le_half_bit_coarse
#print axioms residualBitsSaved_antitone_in_resolution
#print axioms gr_two_part_progress_iff
#print axioms mercury_discovery_is_observer_relative
#print axioms progress_without_consistency
#print axioms consistency_without_progress
#print axioms gr_ledger_gt_23_bits

end PhysProof.SchmidhuberScope.C14
