import PhysProof.Foundations.InformationTheory.SourceCoding
import PhysProof.Foundations.Awareness.Thermo
import PhysProof.Validation.LandauerTest

/-! Scoping file (2026-10-04), lens physics_bridge, candidate C4.
"The number of saved bits" (S2 principle 3) read as BLANK MEMORY: an observer whose
compressor is the length assignment `ℓ` re-encodes a symbol held in a fixed-length
cell of `log₂ |α|` bits and frees `log₂ |α| − ℓ` of them. Blank memory is Bennett's
fuel (IJTP 21, 905, 1982): a bit count here, joules only in the last, labelled, step.
Everything is a short corollary of the in-tree source-coding theorems.
Not a tracked module. -/

set_option autoImplicit false
namespace PhysProof.SchmidhuberScope.PhysicsBridge

open PhysProof.InformationTheory PhysProof.Awareness

variable {α : Type*} [Fintype α]

/-- Raw fixed-length cost of one symbol of `α`, in bits. -/
noncomputable def rawBits (α : Type*) [Fintype α] : ℝ := Real.logb 2 (Fintype.card α)

/-- Expected number of memory bits FREED when a symbol drawn from `p` is re-encoded
    with code lengths `ℓ` (negative when the code is longer than the raw cell). -/
noncomputable def blankBits (p : FinDist α) (ℓ : α → ℕ) : ℝ := rawBits α - L p ℓ

/-- **Ceiling.** No Kraft-admissible code frees more than `log₂|α| − H_b(p)`. -/
theorem blankBits_le_ceiling (p : FinDist α) (ℓ : α → ℕ) (hadm : kraftAdmissible ℓ) :
    blankBits p ℓ ≤ rawBits α - Hb p := by
  unfold blankBits
  have := entropy_le_expected_length p ℓ hadm
  linarith

/-- **White noise is not fuel** (S3.5, Bennett's random tape, in expectation):
    on a uniform source every Kraft-admissible code frees at most 0 bits. -/
theorem noise_frees_no_memory [Nonempty α] (ℓ : α → ℕ) (hadm : kraftAdmissible ℓ) :
    blankBits (uniformDist α) ℓ ≤ 0 := by
  have h := blankBits_le_ceiling (uniformDist α) ℓ hadm
  have hH : Hb (uniformDist α) = rawBits α := by
    unfold Hb rawBits Real.logb
    rw [H_uniform_eq_log_card]
  rw [hH, sub_self] at h
  exact h

/-- **The dark room is all fuel, none of it new** (S3.5): a point-mass source has
    ceiling `log₂|α|` (the whole cell). -/
theorem darkroom_ceiling_is_whole_cell [DecidableEq α] (a : α) :
    rawBits α - Hb (dirac a) = rawBits α := by
  unfold Hb
  rw [H_dirac, zero_div, sub_zero]

/-- **Achievability for observer `q`.** An observer whose model is `q` owns a
    Kraft-admissible code that frees more than `log₂|α| − H_b(p,q) − 1` bits. -/
theorem blankBits_achievable (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
    ∃ ℓ : α → ℕ, kraftAdmissible ℓ ∧
      rawBits α - crossEntropyB p q - 1 < blankBits p ℓ ∧
      blankBits p ℓ ≤ rawBits α - crossEntropyB p q := by
  obtain ⟨ℓ, hadm, hge, hlt⟩ := crossEntropy_coding_theorem p q hq
  exact ⟨ℓ, hadm, by unfold blankBits; linarith, by unfold blankBits; linarith⟩

/-- **Compression progress is fuel gain.** Improving the model from `q₀` to `q₁`
    changes the ideal blank-bit yield by exactly the drop in KL to the source, in
    bits. (Two uses of `klDivD_div_log_two`; a restatement, labelled as such.) -/
theorem fuel_gain_eq_kl_drop (p q₀ q₁ : FinDist α)
    (h₀ : ∀ i, 0 < q₀.prob i) (h₁ : ∀ i, 0 < q₁.prob i) :
    (rawBits α - crossEntropyB p q₁) - (rawBits α - crossEntropyB p q₀)
      = (klDivD p q₀ - klDivD p q₁) / Real.log 2 := by
  rw [sub_div, klDivD_div_log_two p q₀ h₀, klDivD_div_log_two p q₁ h₁]
  ring

/-- **A stale model is negative fuel** — exact in-tree witness. The robot whose
    encoder is still tuned to the old mission spends `21/8` bits on a symbol that
    fits in a 2-bit cell: `−5/8` bit per symbol. A compressor can be worse than
    no compressor (S2.1 "curiosity may ... be harmful" has a storage twin). -/
theorem stale_model_is_negative_fuel :
    rawBits (Fin 4) - crossEntropyB robotNew robotOld = -(5 / 8) := by
  unfold rawBits
  rw [robot_crossEntropyB]
  have : Real.logb 2 ((Fintype.card (Fin 4) : ℕ) : ℝ) = 2 := by
    rw [Fintype.card_fin]
    have h4 : ((4 : ℕ) : ℝ) = (2 : ℝ) ^ (2 : ℝ) := by norm_num
    rw [h4, Real.logb_rpow (by norm_num) (by norm_num)]
  rw [this]; norm_num

/-- ... and learning the new mission recovers exactly `7/8` bit per symbol of it. -/
theorem robot_relearning_gain :
    (rawBits (Fin 4) - Hb robotNew) - (rawBits (Fin 4) - crossEntropyB robotNew robotOld)
      = 7 / 8 := by
  rw [robot_crossEntropyB, robot_Hb]; norm_num

/-- **Principle 1 forfeits the fuel.** If the raw cell is KEPT (paper S2: "If you can
    store the data, do not throw it away!") and the code is stored beside it, the
    memory in use grows by the code length: the bits "saved" by compression are
    description bits, never freed storage. One line: `L p ℓ ≥ 0`. -/
theorem store_everything_forfeits_fuel (p : FinDist α) (ℓ : α → ℕ) :
    rawBits α - (rawBits α + L p ℓ) ≤ 0 := by
  have hL : 0 ≤ L p ℓ := by
    unfold L
    exact Finset.sum_nonneg fun i _ => mul_nonneg (p.nonneg i) (Nat.cast_nonneg _)
  linarith

/-! ### The one physical step: bits → joules, priced by a Measurement

The conversion below is DEFINITION-TIMES-CONSTANT and is labelled so. Its only
empirical content is the measured per-bit erasure heat (Jun et al., PRL 113,
190601 (2014), doi 10.1103/PhysRevLett.113.190601: `0.99 ± 0.04` in units of
`k_B T ln 2`; in-tree `landauer_erasure_jun`, `Validation/LandauerTest.lean:183`). -/

/-- Joule value of `b` blank bits at temperature `T` (K), per-bit price in units of
    `k_B T ln 2` given by `ratio`. -/
noncomputable def blankJoules (ratio T b : ℝ) : ℝ :=
  ratio * ((kB_J_per_K : ℝ) * T * Real.log 2) * b

/-- At 310 K, with the per-bit price anywhere inside the Jun 2014 interval, one
    bit of compression progress is worth between 2.8 and 3.1 zeptojoules. -/
theorem one_bit_of_progress_in_zeptojoules (ratio : ℝ)
    (hr : ratio ∈ landauer_erasure_jun.interval) :
    (28 / 10 : ℝ) / 10 ^ 21 < blankJoules ratio 310 1 ∧
      blankJoules ratio 310 1 < (31 / 10 : ℝ) / 10 ^ 21 := by
  simp only [Measurement.interval, Set.mem_Icc, landauer_erasure_jun] at hr
  obtain ⟨hlo, hhi⟩ := hr
  have hlog1 : (0.6931471803 : ℝ) < Real.log 2 := Real.log_two_gt_d9
  have hlog2 : Real.log 2 < (0.6931471808 : ℝ) := Real.log_two_lt_d9
  have hk : ((kB_J_per_K : ℚ) : ℝ) = 1380649 / 10 ^ 29 := by norm_num [kB_J_per_K]
  unfold blankJoules
  rw [hk]
  push_cast at hlo hhi
  have hr0 : (0 : ℝ) < ratio := by linarith
  constructor
  · have h1 : (95 / 100 : ℝ) * (1380649 / 10 ^ 29 * 310 * 0.6931471803)
        ≤ ratio * (1380649 / 10 ^ 29 * 310 * Real.log 2) := by
      apply mul_le_mul (by linarith) _ (by positivity) hr0.le
      apply mul_le_mul_of_nonneg_left hlog1.le (by positivity)
    have h2 : (28 / 10 : ℝ) / 10 ^ 21 < (95 / 100 : ℝ) * (1380649 / 10 ^ 29 * 310 * 0.6931471803) := by
      norm_num
    linarith
  · have h1 : ratio * (1380649 / 10 ^ 29 * 310 * Real.log 2)
        ≤ (103 / 100 : ℝ) * (1380649 / 10 ^ 29 * 310 * 0.6931471808) := by
      apply mul_le_mul (by linarith) _ (by positivity) (by norm_num)
      apply mul_le_mul_of_nonneg_left hlog2.le (by positivity)
    have h2 : (103 / 100 : ℝ) * (1380649 / 10 ^ 29 * 310 * 0.6931471808) < (31 / 10 : ℝ) / 10 ^ 21 := by
      norm_num
    linarith

#print axioms blankBits_le_ceiling
#print axioms noise_frees_no_memory
#print axioms darkroom_ceiling_is_whole_cell
#print axioms blankBits_achievable
#print axioms fuel_gain_eq_kl_drop
#print axioms stale_model_is_negative_fuel
#print axioms robot_relearning_gain
#print axioms store_everything_forfeits_fuel
#print axioms one_bit_of_progress_in_zeptojoules

end PhysProof.SchmidhuberScope.PhysicsBridge
