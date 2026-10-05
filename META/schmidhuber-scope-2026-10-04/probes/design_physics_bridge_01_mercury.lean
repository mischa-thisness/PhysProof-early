import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest
import PhysProof.Validation.CosmologyGravity.PrecisionGRTest
import PhysProof.Foundations.Interpretability.ParetoMDL

/-! Scoping file (2026-10-04), lens physics_bridge, candidates C1 + C2.
Discovery as a description-length drop on real Measurements, in the in-tree
AI-Feynman residual-bit convention `dlReal ε r = ½ log₂ (1 + (r/ε)²)`
(`Interpretability/ParetoMDL.lean:293`; a convention, not a Kraft code).
Not a tracked module. -/

set_option autoImplicit false
namespace PhysProof.SchmidhuberScope.PhysicsBridge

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

#print axioms mercury_discovery_gt_15_bits
#print axioms mercury_discovery_lt_16_bits_at_sigma
#print axioms mercury_discovery_le_half_bit_coarse
#print axioms residualBitsSaved_antitone_in_resolution
#print axioms gr_two_part_progress_iff
#print axioms mercury_discovery_is_observer_relative
#print axioms progress_without_consistency
#print axioms consistency_without_progress
#print axioms gr_ledger_gt_23_bits

end PhysProof.SchmidhuberScope.PhysicsBridge
