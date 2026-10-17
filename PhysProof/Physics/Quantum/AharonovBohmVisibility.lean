/- @dashboard
id: aharonov_bohm_visibility
label: Path records and interference visibility
domain: quantum_info
phase: 10
difficulty: medium
blocks: aharonov_bohm_visibility_bridge
blockedBy: aharonov_bohm_interference
desc: Normalized record-valued path and splitter amplitudes derive partial fringe contrast, with orthogonal and complex-overlap controls.
relevance: Connects explicit path-record amplitudes to observable interference while separating mathematical prediction from calibration.
diffRationale: Inner-product interference, lossless normalization, attained contrast and populated readout controls.
ref: Schwindt, Kwiat and Englert, Quantitative wave-particle duality and non-erasing quantum erasure (1999)
url: https://arxiv.org/abs/quant-ph/9908072
-/
/- PLAIN
The overlap of the two path records controls the fringe. Partially distinguishable records reduce contrast; orthogonal records make the output flat. A complex overlap can move the bright and dark settings.
confidence: 100
breaks: Finite balanced pure-state model. No apparatus loss, density reconstruction or uncertainty calibration.
-/
import PhysProof.Physics.Quantum.AharonovBohmInterference
import Mathlib.Analysis.InnerProductSpace.PiL2

/-!

A normalized two-path state carries unit record vectors. A balanced recombiner
produces record-valued port amplitudes, whose squared norms give Born probabilities.
The fringe cross term is derived from the record inner product. For nonnegative
real overlap, the attained maximum/minimum contrast equals that overlap.

This finite, lossless, balanced pure-state model supplies no continuum dynamics,
which-way measurement optimization, detector calibration, or empirical uncertainty.
The optical correspondence is audited separately in the owned META record.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.AharonovBohmVisibility

open AharonovBohmInterference
open scoped ComplexConjugate

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

@[simp] theorem norm_phase (α : ℝ) : ‖phase α‖ = 1 := by
  have h := normSq_phase α
  rw [Complex.normSq_eq_norm_sq] at h
  nlinarith [norm_nonneg (phase α)]

/-- The two orthogonal path coordinates retain the entire record state. -/
noncomputable def pathState (a b : E) (α β : ℝ) : PiLp 2 (fun _ : Fin 2 => E) :=
  WithLp.toLp 2 ![(Real.sqrt 2)⁻¹ • (phase α • a),
    (Real.sqrt 2)⁻¹ • (phase β • b)]

/-- A balanced lossless splitter's two record-valued output amplitudes. -/
noncomputable def port (a b : E) (α β : ℝ) : E :=
  (1 / 2 : ℝ) • (phase α • a + phase β • b)

noncomputable def otherPort (a b : E) (α β : ℝ) : E :=
  (1 / 2 : ℝ) • (phase α • a - phase β • b)

noncomputable def born (a b : E) (α β : ℝ) : ℝ := ‖port a b α β‖ ^ 2

noncomputable def outputState (a b : E) (α β : ℝ) : PiLp 2 (fun _ : Fin 2 => E) :=
  WithLp.toLp 2 ![port a b α β, otherPort a b α β]

#check pathState
#check port
#check born

/-- The equal path populations normalize independently of record overlap. -/
theorem pathState_normalized (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (α β : ℝ) : ‖pathState a b α β‖ = 1 := by
  have hs : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hp : 0 < Real.sqrt 2 := Real.sqrt_pos.2 (by norm_num)
  have hn : ‖pathState a b α β‖ ^ 2 = 1 := by
    simp only [pathState, PiLp.norm_sq_eq_of_L2, Fin.sum_univ_two,
      Matrix.cons_val_zero, Matrix.cons_val_one,
      norm_smul, norm_phase, ha, hb, mul_one, Real.norm_eq_abs,
      abs_inv, abs_of_pos hp]
    field_simp
    nlinarith
  nlinarith [norm_nonneg (pathState a b α β)]

/-- The specified output is the balanced splitter applied to the input coordinates. -/
theorem splitter_link (a b : E) (α β : ℝ) :
    (Real.sqrt 2)⁻¹ • (pathState a b α β 0 + pathState a b α β 1) = port a b α β ∧
    (Real.sqrt 2)⁻¹ • (pathState a b α β 0 - pathState a b α β 1) = otherPort a b α β := by
  have hs : (Real.sqrt 2)⁻¹ * (Real.sqrt 2)⁻¹ = (1 / 2 : ℝ) := by
    have h := Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)
    have hp : Real.sqrt 2 ≠ 0 := ne_of_gt (Real.sqrt_pos.2 (by norm_num))
    field_simp
    nlinarith
  simp only [pathState, PiLp.toLp_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
    port, otherPort, smul_add, smul_sub, smul_smul, hs]
  exact ⟨trivial, trivial⟩

/-- Derive the interference term from actual record-valued port amplitudes. -/
theorem born_overlap (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (α β : ℝ) :
    born a b α β = (1 + (phase (β - α) * inner ℂ a b).re) / 2 := by
  rw [born, port, norm_smul, mul_pow, @norm_add_sq ℂ]
  simp only [Real.norm_eq_abs, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2),
    norm_smul, norm_phase, ha, hb, mul_one, one_pow,
    inner_smul_left, inner_smul_right]
  have hc : phase β * (star (phase α) * inner ℂ a b) =
      phase (β - α) * inner ℂ a b := by
    rw [phase_sub]
    ring
  change (1 / 2 : ℝ) ^ 2 * (1 + 2 * (phase β * (star (phase α) * inner ℂ a b)).re + 1) = _
  rw [hc]
  ring

/-- Record entanglement does not make a common path phase observable. -/
theorem common_phase_invisible (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (α β γ : ℝ) : born a b (α + γ) (β + γ) = born a b α β := by
  simp only [born_overlap a b ha hb]
  rw [show β + γ - (α + γ) = β - α by ring]

/-- Complementary output ports conserve the entire normalized input probability. -/
theorem ports_normalized (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (α β : ℝ) :
    born a b α β + ‖otherPort a b α β‖ ^ 2 = 1 := by
  unfold born port otherPort
  rw [norm_smul, norm_smul, mul_pow, mul_pow, @norm_add_sq ℂ, @norm_sub_sq ℂ]
  simp only [Real.norm_eq_abs, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2),
    norm_smul, norm_phase, ha, hb, mul_one, one_pow]
  ring

theorem outputState_normalized (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (α β : ℝ) : ‖outputState a b α β‖ = 1 := by
  have hn : ‖outputState a b α β‖ ^ 2 = 1 := by
    simpa only [outputState, PiLp.norm_sq_eq_of_L2, Fin.sum_univ_two,
      Matrix.cons_val_zero, Matrix.cons_val_one, born]
      using ports_normalized a b ha hb α β
  nlinarith [norm_nonneg (outputState a b α β)]

theorem born_bounds (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (α β : ℝ) :
    0 ≤ born a b α β ∧ born a b α β ≤ 1 := by
  have h := ports_normalized a b ha hb α β
  exact ⟨sq_nonneg _, by nlinarith [sq_nonneg ‖otherPort a b α β‖]⟩

/-- Orthogonal records eliminate the cross term at every phase. -/
theorem orthogonal_flat (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (hab : inner ℂ a b = 0) (α β : ℝ) : born a b α β = 1 / 2 := by
  simp [born_overlap a b ha hb, hab]

/-- A real overlap is a stated phase convention, not a claim about all records. -/
theorem real_overlap_fringe (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ)) (α β : ℝ) :
    born a b α β = (1 + r * Real.cos (α - β)) / 2 := by
  rw [born_overlap a b ha hb, hab]
  simp only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, mul_zero,
    sub_zero, phase]
  rw [show β - α = -(α - β) by ring, Real.cos_neg]
  ring

/-- Unit records force the real overlap into its physical range. -/
theorem real_overlap_bound (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ)) : |r| ≤ 1 := by
  have h := norm_inner_le_norm (𝕜 := ℂ) a b
  simpa [hab, ha, hb] using h

/-- These extrema are both global bounds and attained by actual output states. -/
theorem attained_extrema (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hr : 0 ≤ r) (hab : inner ℂ a b = (r : ℂ)) :
    born a b 0 0 = (1 + r) / 2 ∧ born a b Real.pi 0 = (1 - r) / 2 ∧
    ∀ α β, born a b Real.pi 0 ≤ born a b α β ∧ born a b α β ≤ born a b 0 0 := by
  simp only [real_overlap_fringe a b ha hb r hab, sub_zero, sub_self,
    Real.cos_zero, Real.cos_pi, mul_one, mul_neg_one]
  refine ⟨trivial, by ring, ?_⟩
  intro α β
  constructor <;> nlinarith [mul_nonneg hr (sub_nonneg.mpr (Real.cos_le_one (α - β))),
    mul_nonneg hr (sub_nonneg.mpr (Real.neg_one_le_cos (α - β)))]

/-- Fixed-setting contrast. These settings attain the extrema under the
real nonnegative-overlap premises of `attained_extrema`. -/
noncomputable def contrast (a b : E) : ℝ :=
  (born a b 0 0 - born a b Real.pi 0) / (born a b 0 0 + born a b Real.pi 0)

theorem contrast_eq_overlap (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ)) : contrast a b = r := by
  simp only [contrast, real_overlap_fringe a b ha hb r hab, sub_zero, sub_self,
    Real.cos_zero, Real.cos_pi, mul_one, mul_neg_one]
  field_simp
  ring

/-- A concrete two-dimensional which-path record. -/
noncomputable def referenceRecord : EuclideanSpace ℂ (Fin 2) :=
  WithLp.toLp 2 ![1, 0]

noncomputable def tiltedRecord (η : ℝ) : EuclideanSpace ℂ (Fin 2) :=
  WithLp.toLp 2 ![(Real.cos η : ℂ), (Real.sin η : ℂ)]

@[simp] theorem referenceRecord_norm : ‖referenceRecord‖ = 1 := by
  have h : ‖referenceRecord‖ ^ 2 = 1 := by
    simp [EuclideanSpace.norm_sq_eq, referenceRecord, Fin.sum_univ_two]
  nlinarith [norm_nonneg referenceRecord]

@[simp] theorem tiltedRecord_norm (η : ℝ) : ‖tiltedRecord η‖ = 1 := by
  have h : ‖tiltedRecord η‖ ^ 2 = 1 := by
    simp only [EuclideanSpace.norm_sq_eq, tiltedRecord, Fin.sum_univ_two,
      Matrix.cons_val_zero, Matrix.cons_val_one,
      Complex.norm_real, Real.norm_eq_abs, sq_abs]
    nlinarith [Real.sin_sq_add_cos_sq η]
  nlinarith [norm_nonneg (tiltedRecord η)]

@[simp] theorem records_overlap (η : ℝ) :
    inner ℂ referenceRecord (tiltedRecord η) = (Real.cos η : ℂ) := by
  simp [referenceRecord, tiltedRecord, PiLp.inner_apply, Fin.sum_univ_two,
    RCLike.inner_apply]

/-- Inhabited intermediate contrast: neither identical nor orthogonal records. -/
theorem intermediate_control :
    born referenceRecord (tiltedRecord (Real.pi / 3)) 0 0 = 3 / 4 ∧
    born referenceRecord (tiltedRecord (Real.pi / 3)) Real.pi 0 = 1 / 4 ∧
    contrast referenceRecord (tiltedRecord (Real.pi / 3)) = 1 / 2 := by
  have h := real_overlap_fringe referenceRecord (tiltedRecord (Real.pi / 3))
    referenceRecord_norm (tiltedRecord_norm _) _ (records_overlap _)
  have hc := contrast_eq_overlap referenceRecord (tiltedRecord (Real.pi / 3))
    referenceRecord_norm (tiltedRecord_norm _) _ (records_overlap _)
  norm_num [h, hc, Real.cos_pi_div_three]

/-- A populated falsifier for interference without record indistinguishability. -/
theorem orthogonal_control (α β : ℝ) :
    born referenceRecord (tiltedRecord (Real.pi / 2)) α β = 1 / 2 := by
  apply orthogonal_flat _ _ referenceRecord_norm (tiltedRecord_norm _)
  simp

/-- Complex overlap can shift a full fringe away from the chosen 0/π settings.
Thus the fixed-setting contrast alone is not global visibility for arbitrary records. -/
theorem complex_overlap_control :
    ‖(Complex.I • referenceRecord)‖ = 1 ∧
    born referenceRecord (Complex.I • referenceRecord) 0 0 = 1 / 2 ∧
    born referenceRecord (Complex.I • referenceRecord) Real.pi 0 = 1 / 2 ∧
    born referenceRecord (Complex.I • referenceRecord) (Real.pi / 2) 0 = 1 ∧
    born referenceRecord (Complex.I • referenceRecord) (-Real.pi / 2) 0 = 0 := by
  have hn : ‖(Complex.I • referenceRecord)‖ = 1 := by simp [norm_smul]
  have hi : inner ℂ referenceRecord (Complex.I • referenceRecord) = Complex.I := by
    simp [inner_smul_right, inner_self_eq_norm_sq_to_K]
  refine ⟨hn, ?_, ?_, ?_, ?_⟩ <;>
    rw [born_overlap _ _ referenceRecord_norm hn, hi] <;>
    norm_num [phase, Complex.mul_re, Real.cos_neg, Real.sin_neg,
      show -(-Real.pi / 2) = Real.pi / 2 by ring]

assert_pure_kernel norm_phase
assert_pure_kernel pathState_normalized
assert_pure_kernel splitter_link
assert_pure_kernel born_overlap
assert_pure_kernel common_phase_invisible
assert_pure_kernel ports_normalized
assert_pure_kernel outputState_normalized
assert_pure_kernel born_bounds
assert_pure_kernel orthogonal_flat
assert_pure_kernel real_overlap_fringe
assert_pure_kernel real_overlap_bound
assert_pure_kernel attained_extrema
assert_pure_kernel contrast_eq_overlap
assert_pure_kernel referenceRecord_norm
assert_pure_kernel tiltedRecord_norm
assert_pure_kernel records_overlap
assert_pure_kernel intermediate_control
assert_pure_kernel orthogonal_control
assert_pure_kernel complex_overlap_control

end PhysProof.AharonovBohmVisibility
