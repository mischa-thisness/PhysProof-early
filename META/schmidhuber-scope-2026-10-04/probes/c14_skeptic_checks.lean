import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest
import PhysProof.Validation.CosmologyGravity.PrecisionGRTest
import PhysProof.Foundations.Interpretability.ParetoMDL

/-! Skeptic checks for candidate c14 (scoping, 2026-10-05). Self-contained: restates
`residualBitsSaved` (same body as probes/c14.lean:20). Not a tracked module. -/
set_option autoImplicit false
namespace PhysProof.SchmidhuberScope.C14Skeptic
open PhysProof PhysProof.Interpretability

noncomputable def residualBitsSaved (ε old new v : ℝ) : ℝ :=
  dlReal ε (old - v) - dlReal ε (new - v)

theorem rbs_eq (ε old new v : ℝ) (hε : ε ≠ 0) :
    residualBitsSaved ε old new v =
      (1 / 2) * Real.logb 2 ((ε ^ 2 + (old - v) ^ 2) / (ε ^ 2 + (new - v) ^ 2)) := by
  unfold residualBitsSaved dlReal logPlus
  have hε2 : (0 : ℝ) < ε ^ 2 := by positivity
  have h1 : (1 : ℝ) + ((old - v) / ε) ^ 2 = (ε ^ 2 + (old - v) ^ 2) / ε ^ 2 := by field_simp
  have h2 : (1 : ℝ) + ((new - v) / ε) ^ 2 = (ε ^ 2 + (new - v) ^ 2) / ε ^ 2 := by field_simp
  have hn1 : (0 : ℝ) < (ε ^ 2 + (old - v) ^ 2) / ε ^ 2 := by positivity
  have hn2 : (0 : ℝ) < (ε ^ 2 + (new - v) ^ 2) / ε ^ 2 := by positivity
  rw [h1, h2, ← mul_sub, ← Real.logb_div hn1.ne' hn2.ne']
  congr 2
  field_simp

/-- S1. GENERIC SNR LAW. The Mercury "15 bits" is an instance of: if the new residual
    and the resolution are both within σ, and the old residual R satisfies
    2^(2k)·2σ² < R², more than k bits are saved. Nothing about GR, Newton or Mercury. -/
theorem generic_snr_bits (ε σ old new v : ℝ) (k : ℕ) (hε : ε ≠ 0) (hfine : |ε| ≤ σ)
    (hnew : |new - v| ≤ σ) (hR : (2 : ℝ) ^ (2 * k) * (2 * σ ^ 2) < (old - v) ^ 2) :
    (k : ℝ) < residualBitsSaved ε old new v := by
  rw [rbs_eq ε old new v hε]
  have hε2 : (0 : ℝ) < ε ^ 2 := by positivity
  have he : ε ^ 2 ≤ σ ^ 2 := by
    have := pow_le_pow_left₀ (abs_nonneg ε) hfine 2; rwa [sq_abs] at this
  have hn : (new - v) ^ 2 ≤ σ ^ 2 := by
    have := pow_le_pow_left₀ (abs_nonneg (new - v)) hnew 2; rwa [sq_abs] at this
  have hden : (0 : ℝ) < ε ^ 2 + (new - v) ^ 2 := by positivity
  have hpos : (0 : ℝ) < (2 : ℝ) ^ (2 * k) := by positivity
  have hlt : (2 : ℝ) ^ (2 * k) < (ε ^ 2 + (old - v) ^ 2) / (ε ^ 2 + (new - v) ^ 2) := by
    rw [lt_div_iff₀ hden]
    have : (2 : ℝ) ^ (2 * k) * (ε ^ 2 + (new - v) ^ 2) ≤ (2 : ℝ) ^ (2 * k) * (2 * σ ^ 2) :=
      mul_le_mul_of_nonneg_left (by linarith) hpos.le
    linarith
  have hlog := Real.logb_lt_logb one_lt_two hpos hlt
  have hk : Real.logb 2 ((2 : ℝ) ^ (2 * k)) = 2 * k := by
    rw [← Real.rpow_natCast, Real.logb_rpow (by norm_num) (by norm_num)]
    push_cast; ring
  rw [hk] at hlog
  linarith

/-- S1'. The Mercury headline recovered from S1 with ONLY the two Measurement literals and
    the in-tree 1σ agreement; also shows negative ε is admissible (hypothesis `0 < ε` in the
    probe is stronger than needed: `ε ≠ 0 ∧ |ε| ≤ σ` suffices). -/
theorem mercury_from_generic (ε : ℝ) (hε : ε ≠ 0)
    (hfine : |ε| ≤ (mercury_perihelion_residual.uncertainty : ℝ)) :
    (15 : ℝ) < residualBitsSaved ε 0 (mercuryGRPrecession_arcsec_per_century : ℝ)
      (mercury_perihelion_residual.value : ℝ) := by
  have h := generic_snr_bits ε _ 0 (mercuryGRPrecession_arcsec_per_century : ℝ)
    (mercury_perihelion_residual.value : ℝ) 15 hε hfine
    mercuryGRPrecession_matches_measured.le ?_
  · exact_mod_cast h
  · rw [mercury_perihelion_residual_value]
    simp [mercury_perihelion_residual]; norm_num

/-- S2. CONVENTION DEPENDENCE OF THE INTEGER. Under the sibling L1 convention
    `log₂(1 + |r|/ε)` (the in-tree `dlInt` shape, ParetoMDL.lean:282), the same pair of
    theories at the same instrument resolution saves LESS than 15 bits. So "more than 15"
    is a fact about the ½log₂(1+x²) surrogate, not about Mercury. -/
theorem mercury_lt_15_bits_L1_convention :
    Real.logb 2 (1 + |(0 : ℝ) - (mercury_perihelion_residual.value : ℝ)| /
        (mercury_perihelion_residual.uncertainty : ℝ))
      - Real.logb 2 (1 + |(mercuryGRPrecession_arcsec_per_century : ℝ) -
        (mercury_perihelion_residual.value : ℝ)| /
        (mercury_perihelion_residual.uncertainty : ℝ)) < 15 := by
  have hunc : (mercury_perihelion_residual.uncertainty : ℝ) = 9 / 10000 := by
    simp [mercury_perihelion_residual]
  have hr : (7 / 10000 : ℝ) < (mercuryGRPrecession_arcsec_per_century : ℝ) -
      (mercury_perihelion_residual.value : ℝ) := by
    rw [mercury_perihelion_residual_value]
    unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
      mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
      speedOfLight_m_s julianCentury_days
    push_cast; norm_num
  have hrpos : (0 : ℝ) < (mercuryGRPrecession_arcsec_per_century : ℝ) -
      (mercury_perihelion_residual.value : ℝ) := lt_trans (by norm_num) hr
  rw [hunc, abs_of_pos hrpos]
  rw [mercury_perihelion_residual_value] at hr ⊢
  have habs : |(0 : ℝ) - 429799 / 10000| = 429799 / 10000 := by
    rw [zero_sub, abs_neg, abs_of_pos (by norm_num)]
  rw [habs]
  set d : ℝ := (mercuryGRPrecession_arcsec_per_century : ℝ) - 429799 / 10000 with hd
  have hdpos : (0 : ℝ) < 1 + d / (9 / 10000) := by
    have : 0 < d / (9 / 10000) := div_pos (lt_trans (by norm_num) hr) (by norm_num)
    linarith
  have hnum : (0 : ℝ) < 1 + 429799 / 10000 / (9 / 10000) := by norm_num
  rw [← Real.logb_div hnum.ne' hdpos.ne']
  have hlt : (1 + 429799 / 10000 / (9 / 10000)) / (1 + d / (9 / 10000)) < (2 : ℝ) ^ (15 : ℕ) := by
    rw [div_lt_iff₀ hdpos]
    have : (7 / 10000 : ℝ) / (9 / 10000) < d / (9 / 10000) :=
      div_lt_div_of_pos_right hr (by norm_num)
    norm_num at this ⊢
    linarith
  have hlog := Real.logb_lt_logb one_lt_two (div_pos hnum hdpos) hlt
  have hk : Real.logb 2 ((2 : ℝ) ^ (15 : ℕ)) = 15 := by
    rw [← Real.rpow_natCast, Real.logb_rpow (by norm_num) (by norm_num)]; norm_num
  rw [hk] at hlog
  exact hlog

/-- S3. "OBSERVER-RELATIVE" IS GENERIC. For ANY datum, ANY two predictions and ANY extra
    model cost of at least half a bit, there is a positive resolution at which the dearer
    theory is not two-part progress. Mercury plays no role. -/
theorem every_discovery_is_observer_relative (cOld cNew old new v : ℝ)
    (hc : 1 / 2 ≤ cNew - cOld) :
    ∃ ε : ℝ, 0 < ε ∧ ¬ (fitDescriptionLength cNew ε [new - v]
        < fitDescriptionLength cOld ε [old - v]) := by
  refine ⟨|old - v| + 1, by positivity, ?_⟩
  unfold fitDescriptionLength
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero, not_lt]
  have hnn : 0 ≤ dlReal (|old - v| + 1) (new - v) := dlReal_nonneg _ _
  have hle : dlReal (|old - v| + 1) (old - v) ≤ 1 / 2 := by
    have habs : dlReal (|old - v| + 1) (old - v) = logPlus (|old - v| / (|old - v| + 1)) := by
      unfold dlReal logPlus
      rw [div_pow, div_pow, sq_abs]
    rw [habs, ← logPlus_one]
    apply logPlus_monotoneOn
    · exact div_nonneg (abs_nonneg (old - v)) (by positivity)
    · norm_num
    · rw [div_le_one (by positivity)]; linarith
  linarith

/-- S4. PROGRESS AND CONSISTENCY ARE NOT INDEPENDENT in this convention: if the OLD theory
    is 1σ-consistent, no new theory whatsoever saves more than half a bit at ε = σ.
    (So "consistency without progress" needs no lookup table; and large progress at the
    instrument resolution FORCES the old theory to be inconsistent.) -/
theorem consistent_old_blocks_progress (σ old new v : ℝ) (hσ : 0 < σ)
    (hold : |old - v| ≤ σ) : residualBitsSaved σ old new v ≤ 1 / 2 := by
  unfold residualBitsSaved
  have hnn : 0 ≤ dlReal σ (new - v) := dlReal_nonneg _ _
  have hle : dlReal σ (old - v) ≤ 1 / 2 := by
    have habs : dlReal σ (old - v) = logPlus (|old - v| / σ) := by
      unfold dlReal logPlus
      rw [div_pow, div_pow, sq_abs]
    rw [habs, ← logPlus_one]
    apply logPlus_monotoneOn
    · exact div_nonneg (abs_nonneg _) hσ.le
    · norm_num
    · rw [div_le_one hσ]; exact hold
  linarith

/-- S5. NON-RIGGED "consistency without progress" on the SAME in-tree objects: GR is
    1σ-consistent with the Park datum, yet for the ε = 43 observer it saves at most half
    a bit. Replaces the stipulated lookup-table conjunct. -/
theorem consistency_without_progress_unrigged :
    |(mercuryGRPrecession_arcsec_per_century : ℝ) - (mercury_perihelion_residual.value : ℝ)|
        < (mercury_perihelion_residual.uncertainty : ℝ) ∧
    residualBitsSaved 43 0 (mercuryGRPrecession_arcsec_per_century : ℝ)
      (mercury_perihelion_residual.value : ℝ) ≤ 1 / 2 := by
  refine ⟨mercuryGRPrecession_matches_measured, ?_⟩
  have hnn : 0 ≤ dlReal 43 ((mercuryGRPrecession_arcsec_per_century : ℝ) -
      (mercury_perihelion_residual.value : ℝ)) := dlReal_nonneg _ _
  have hle : dlReal 43 ((0 : ℝ) - (mercury_perihelion_residual.value : ℝ)) ≤ 1 / 2 := by
    rw [mercury_perihelion_residual_value]
    have habs : dlReal 43 ((0 : ℝ) - 429799 / 10000) = logPlus ((429799 / 10000) / 43) := by
      unfold dlReal logPlus; congr 2; ring
    rw [habs, ← logPlus_one]
    apply logPlus_monotoneOn <;> norm_num
  unfold residualBitsSaved
  linarith

/-- S6. Hulse–Taylor "inconsistency" is a 1.0625σ miss: GR's 1 IS inside the 2σ band. -/
theorem hulse_taylor_gr_within_2sigma :
    |(1 : ℝ) - (hulse_taylor_ratio.value : ℝ)| < 2 * (hulse_taylor_ratio.uncertainty : ℝ) := by
  have hu : (hulse_taylor_ratio.uncertainty : ℝ) = 16 / 10000 := by simp [hulse_taylor_ratio]
  rw [hulse_taylor_ratio_value, hu]; norm_num

#print axioms generic_snr_bits
#print axioms mercury_from_generic
#print axioms mercury_lt_15_bits_L1_convention
#print axioms every_discovery_is_observer_relative
#print axioms consistent_old_blocks_progress
#print axioms consistency_without_progress_unrigged
#print axioms hulse_taylor_gr_within_2sigma
end PhysProof.SchmidhuberScope.C14Skeptic
