/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTorusReflection
import Mathlib.Algebra.QuadraticDiscriminant

/-!
# Matrix-entry reflection pairings

The real trace of `A * B⁻¹` is the sum of paired real and imaginary matrix
entries. It is not the product of the separate traces. Against the actual
finite-torus Wilson law, scalar reflection positivity therefore gives
nonnegativity and Cauchy–Schwarz for this matrix pairing. The scalar positivity
premise remains explicit in these intermediate reduction theorems; this module
does not claim to construct the half-torus reflection-positive measure.

All integrals in the bilinear manipulations are genuinely integrable: the
functions are measurable and bounded, and the Wilson law is a probability
measure. Locality of the entrywise linear combinations is proved from locality
of the original group-valued functions on the specified link set.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonReflectionPairing

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTorusReflection

variable {N d L : ℕ}

/-- Real and imaginary coordinates of the fundamental matrix representation. -/
def realEntry (k : Fin N × Fin N × Bool) (g : GaugeGroup N) : ℝ :=
  if k.2.2 then (g : Matrix (Fin N) (Fin N) ℂ) k.1 k.2.1 |>.re
  else (g : Matrix (Fin N) (Fin N) ℂ) k.1 k.2.1 |>.im

/-- The SU matrix-entry coordinates are continuous. -/
theorem continuous_realEntry (k : Fin N × Fin N × Bool) : Continuous (realEntry k) := by
  have h : Continuous (fun g : GaugeGroup N =>
      (g : Matrix (Fin N) (Fin N) ℂ) k.1 k.2.1) :=
    (continuous_apply k.2.1).comp ((continuous_apply k.1).comp continuous_subtype_val)
  unfold realEntry
  split
  · exact Complex.continuous_re.comp h
  · exact Complex.continuous_im.comp h

/-- Every real representation coordinate is bounded by one in absolute value. -/
theorem abs_realEntry_le_one (k : Fin N × Fin N × Bool) (g : GaugeGroup N) :
    |realEntry k g| ≤ 1 := by
  have he := UnitaryGroupCompact.norm_entry_le_one N
    (Matrix.mem_specialUnitaryGroup_iff.mp g.property).1 k.1 k.2.1
  unfold realEntry
  split
  · exact (Complex.abs_re_le_norm _).trans he
  · exact (Complex.abs_im_le_norm _).trans he

/-- Exact normalized-trace expansion, retaining both matrix coordinates. -/
theorem normalizedTrace_mul_inv_entries (A B : GaugeGroup N) :
    normalizedTrace (A * B⁻¹) = (1 / (N : ℝ)) *
      ∑ i : Fin N, ∑ j : Fin N,
        (((A : Matrix (Fin N) (Fin N) ℂ) i j).re *
            ((B : Matrix (Fin N) (Fin N) ℂ) i j).re +
          ((A : Matrix (Fin N) (Fin N) ℂ) i j).im *
            ((B : Matrix (Fin N) (Fin N) ℂ) i j).im) := by
  change (1 / (N : ℝ)) *
    ((A : Matrix (Fin N) (Fin N) ℂ) * star (B : Matrix (Fin N) (Fin N) ℂ)).trace.re = _
  simp [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.star_eq_conjTranspose,
    Matrix.conjTranspose_apply, Complex.mul_re]

/-- The same trace expansion as one finite sum over all real coordinates. -/
theorem normalizedTrace_mul_inv_realEntry (A B : GaugeGroup N) :
    normalizedTrace (A * B⁻¹) = (1 / (N : ℝ)) *
      ∑ k : Fin N × Fin N × Bool, realEntry k A * realEntry k B := by
  rw [normalizedTrace_mul_inv_entries]
  simp [Fintype.sum_prod_type, realEntry]

/-- A real observable with the measurability and uniform bound used below. -/
def BoundedMeasurable (f : ConfigSpace N (Edge d L) → ℝ) : Prop :=
  Measurable f ∧ ∃ M : ℝ, ∀ U, |f U| ≤ M

/-- Linear combinations retain the measurable uniform bound. -/
theorem BoundedMeasurable.lincomb {f g : ConfigSpace N (Edge d L) → ℝ}
    (hf : BoundedMeasurable f) (hg : BoundedMeasurable g) (t : ℝ) :
    BoundedMeasurable (fun U => t * f U + g U) := by
  refine ⟨(measurable_const.mul hf.1).add hg.1, ?_⟩
  obtain ⟨M, hM⟩ := hf.2
  obtain ⟨K, hK⟩ := hg.2
  refine ⟨|t| * M + K, fun U => ?_⟩
  calc |t * f U + g U| ≤ |t * f U| + |g U| := abs_add_le _ _
    _ = |t| * |f U| + |g U| := by rw [abs_mul]
    _ ≤ |t| * M + K := add_le_add (mul_le_mul_of_nonneg_left (hM U) (abs_nonneg _)) (hK U)

/-- Composing a group-valued measurable observable with a real entry gives a bounded one. -/
theorem boundedMeasurable_realEntry (F : ConfigSpace N (Edge d L) → GaugeGroup N)
    (hF : Measurable F) (k : Fin N × Fin N × Bool) :
    BoundedMeasurable (fun U => realEntry k (F U)) :=
  ⟨(continuous_realEntry k).measurable.comp hF, ⟨1, fun U => abs_realEntry_le_one k (F U)⟩⟩

/-- Scalar reflection pairing under the actual full finite-torus Wilson law. -/
def scalarPairing [NeZero L] (ν : Fin d) (β : ℝ)
    (f g : ConfigSpace N (Edge d L) → ℝ) : ℝ :=
  ∫ U, f U * g (reflectConfig ν U) ∂wilsonGibbs (torusPlaquettes d L) β

/-- Products in the scalar pairing are integrable, with a concrete uniform majorant. -/
theorem integrable_scalarPairing [NeZero L] (ν : Fin d) (β : ℝ)
    {f g : ConfigSpace N (Edge d L) → ℝ}
    (hf : BoundedMeasurable f) (hg : BoundedMeasurable g) :
    Integrable (fun U => f U * g (reflectConfig ν U))
      (wilsonGibbs (torusPlaquettes d L) β) := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes d L) β
  obtain ⟨M, hM⟩ := hf.2
  obtain ⟨K, hK⟩ := hg.2
  refine Integrable.mono' (integrable_const (M * K))
    (hf.1.mul (hg.1.comp (measurable_reflectConfig ν))).aestronglyMeasurable ?_
  apply Filter.Eventually.of_forall
  intro U
  rw [Real.norm_eq_abs, abs_mul]
  exact mul_le_mul (hM U) (hK (reflectConfig ν U)) (abs_nonneg _)
    ((abs_nonneg _).trans (hM U))

/-- Reflection invariance and involutivity make the real scalar pairing symmetric. -/
theorem scalarPairing_symm [NeZero L] (ν : Fin d) (β : ℝ)
    (f g : ConfigSpace N (Edge d L) → ℝ) :
    scalarPairing ν β f g = scalarPairing ν β g f := by
  have h := integral_reflectConfig ν β (fun U => f U * g (reflectConfig ν U))
  simpa only [reflectConfig_involutive, scalarPairing, mul_comm] using h.symm

/-- Genuine integral bilinearity gives the quadratic form for a real linear combination. -/
theorem scalarPairing_lincomb [NeZero L] (ν : Fin d) (β : ℝ)
    {f g : ConfigSpace N (Edge d L) → ℝ}
    (hf : BoundedMeasurable f) (hg : BoundedMeasurable g) (t : ℝ) :
    scalarPairing ν β (fun U => t * f U + g U) (fun U => t * f U + g U) =
      scalarPairing ν β f f * (t * t) + 2 * scalarPairing ν β f g * t +
        scalarPairing ν β g g := by
  have hff := integrable_scalarPairing ν β hf hf
  have hfg := integrable_scalarPairing ν β hf hg
  have hgf := integrable_scalarPairing ν β hg hf
  have hgg := integrable_scalarPairing ν β hg hg
  have he (U : ConfigSpace N (Edge d L)) :
      (t * f U + g U) * (t * f (reflectConfig ν U) + g (reflectConfig ν U)) =
      ((t * t) * (f U * f (reflectConfig ν U)) +
        t * (f U * g (reflectConfig ν U))) +
        (t * (g U * f (reflectConfig ν U)) + g U * g (reflectConfig ν U)) := by ring
  unfold scalarPairing
  simp_rw [he]
  have hadd := integral_add ((hff.const_mul (t * t)).add (hfg.const_mul t))
    ((hgf.const_mul t).add hgg)
  simp only [Pi.add_apply] at hadd
  rw [hadd, integral_add (hff.const_mul (t * t)) (hfg.const_mul t),
    integral_add (hgf.const_mul t) hgg]
  simp only [integral_const_mul]
  change (t * t * scalarPairing ν β f f + t * scalarPairing ν β f g) +
    (t * scalarPairing ν β g f + scalarPairing ν β g g) = _
  rw [scalarPairing_symm ν β g f]
  simp only [scalarPairing]
  ring

/-- The exact scalar positivity premise needed by the matrix reductions. It must be
proved for the specified link set and actual Wilson measure by the half-torus construction. -/
def ScalarReflectionPositive [NeZero L] (ν : Fin d) (β : ℝ)
    (S : Set (Edge d L)) : Prop :=
  ∀ f : ConfigSpace N (Edge d L) → ℝ, Measurable f →
    (∃ M : ℝ, ∀ U, |f U| ≤ M) → DependsOn f S → 0 ≤ scalarPairing ν β f f

/-- Locality passes from a group-valued function to every representation coordinate. -/
theorem dependsOn_realEntry (S : Set (Edge d L))
    (F : ConfigSpace N (Edge d L) → GaugeGroup N) (hF : DependsOn F S)
    (k : Fin N × Fin N × Bool) : DependsOn (fun U => realEntry k (F U)) S :=
  fun _ _ h => congrArg (realEntry k) (hF h)

/-- Linear combinations of local observables still depend only on the same links. -/
theorem dependsOn_lincomb (S : Set (Edge d L))
    {f g : ConfigSpace N (Edge d L) → ℝ} (hf : DependsOn f S) (hg : DependsOn g S)
    (t : ℝ) : DependsOn (fun U => t * f U + g U) S := by
  intro U V h
  dsimp only
  rw [hf h, hg h]

/-- Reflection pairing of two group-valued observables through the fundamental trace. -/
def matrixPairing [NeZero L] (ν : Fin d) (β : ℝ)
    (F G : ConfigSpace N (Edge d L) → GaugeGroup N) : ℝ :=
  ∫ U, normalizedTrace (F U * (G (reflectConfig ν U))⁻¹)
    ∂wilsonGibbs (torusPlaquettes d L) β

/-- Exact finite-sum reduction of the trace pairing to scalar coordinate pairings. -/
theorem matrixPairing_eq_sum [NeZero L] (ν : Fin d) (β : ℝ)
    (F G : ConfigSpace N (Edge d L) → GaugeGroup N) (hF : Measurable F) (hG : Measurable G) :
    matrixPairing ν β F G = (1 / (N : ℝ)) * ∑ k : Fin N × Fin N × Bool,
      scalarPairing ν β (fun U => realEntry k (F U)) (fun U => realEntry k (G U)) := by
  unfold matrixPairing
  simp_rw [normalizedTrace_mul_inv_realEntry]
  rw [integral_const_mul]
  have hi (k : Fin N × Fin N × Bool) :
      Integrable (fun U => realEntry k (F U) * realEntry k (G (reflectConfig ν U)))
        (wilsonGibbs (N := N) (torusPlaquettes d L) β) :=
    integrable_scalarPairing (N := N) (d := d) (L := L) ν β
      (f := fun U => realEntry k (F U)) (g := fun U => realEntry k (G U))
      (boundedMeasurable_realEntry F hF k) (boundedMeasurable_realEntry G hG k)
  have hsum := integral_finset_sum (μ := wilsonGibbs (N := N) (torusPlaquettes d L) β)
    (s := (Finset.univ : Finset (Fin N × Fin N × Bool)))
    (f := fun k U => realEntry k (F U) * realEntry k (G (reflectConfig ν U)))
    (fun k _ => hi k)
  exact congrArg (fun z : ℝ => (1 / (N : ℝ)) * z) hsum

/-- Scalar positivity of all local linear combinations gives Cauchy–Schwarz
for a finite family of coordinates. No strict positivity or nonzero norm is needed. -/
theorem sum_scalarPairing_sq_le_of_scalar_RP [NeZero L] {ι : Type*} [Fintype ι]
    (ν : Fin d) (β : ℝ) (S : Set (Edge d L))
    (hRP : ScalarReflectionPositive (N := N) ν β S)
    (f g : ι → ConfigSpace N (Edge d L) → ℝ)
    (hf : ∀ i, BoundedMeasurable (f i)) (hg : ∀ i, BoundedMeasurable (g i))
    (hfl : ∀ i, DependsOn (f i) S) (hgl : ∀ i, DependsOn (g i) S) :
    (∑ i, scalarPairing ν β (f i) (g i)) ^ 2 ≤
      (∑ i, scalarPairing ν β (f i) (f i)) *
        (∑ i, scalarPairing ν β (g i) (g i)) := by
  have hq (t : ℝ) : 0 ≤
      (∑ i, scalarPairing ν β (f i) (f i)) * (t * t) +
      (2 * ∑ i, scalarPairing ν β (f i) (g i)) * t +
      ∑ i, scalarPairing ν β (g i) (g i) := by
    have hp : 0 ≤ ∑ i, scalarPairing ν β (fun U => t * f i U + g i U)
        (fun U => t * f i U + g i U) := by
      apply Finset.sum_nonneg
      intro i _
      exact hRP _ ((hf i).lincomb (hg i) t).1 ((hf i).lincomb (hg i) t).2
        (dependsOn_lincomb S (hfl i) (hgl i) t)
    simp_rw [scalarPairing_lincomb ν β (hf _) (hg _)] at hp
    simpa only [Finset.sum_add_distrib, ← Finset.sum_mul, ← Finset.mul_sum] using hp
  have hd := discrim_le_zero hq
  unfold discrim at hd
  nlinarith

/-- The matrix pairing of a local observable with itself is nonnegative,
conditional on the explicitly supplied scalar reflection-positivity theorem. -/
theorem matrixPairing_self_nonneg_of_scalar_RP [NeZero L]
    (ν : Fin d) (β : ℝ) (S : Set (Edge d L))
    (hRP : ScalarReflectionPositive (N := N) ν β S)
    (F : ConfigSpace N (Edge d L) → GaugeGroup N)
    (hF : Measurable F) (hFl : DependsOn F S) : 0 ≤ matrixPairing ν β F F := by
  rw [matrixPairing_eq_sum ν β F F hF hF]
  apply mul_nonneg (by positivity)
  apply Finset.sum_nonneg
  intro k _
  exact hRP _ (boundedMeasurable_realEntry F hF k).1
    (boundedMeasurable_realEntry F hF k).2 (dependsOn_realEntry S F hFl k)

/-- Matrix Cauchy–Schwarz under the actual Wilson law, derived from scalar
reflection positivity on the specified common set of links. -/
theorem matrixPairing_sq_le_of_scalar_RP [NeZero L]
    (ν : Fin d) (β : ℝ) (S : Set (Edge d L))
    (hRP : ScalarReflectionPositive (N := N) ν β S)
    (F G : ConfigSpace N (Edge d L) → GaugeGroup N)
    (hF : Measurable F) (hG : Measurable G)
    (hFl : DependsOn F S) (hGl : DependsOn G S) :
    matrixPairing ν β F G ^ 2 ≤ matrixPairing ν β F F * matrixPairing ν β G G := by
  have hcs := sum_scalarPairing_sq_le_of_scalar_RP ν β S hRP
    (fun k U => realEntry k (F U)) (fun k U => realEntry k (G U))
    (boundedMeasurable_realEntry F hF) (boundedMeasurable_realEntry G hG)
    (dependsOn_realEntry S F hFl) (dependsOn_realEntry S G hGl)
  rw [matrixPairing_eq_sum ν β F G hF hG, matrixPairing_eq_sum ν β F F hF hF,
    matrixPairing_eq_sum ν β G G hG hG]
  nlinarith [mul_le_mul_of_nonneg_left hcs (sq_nonneg (1 / (N : ℝ)))]

/-- The measurable matrix pairing inherits symmetry from its scalar entries. -/
theorem matrixPairing_symm [NeZero L] (ν : Fin d) (β : ℝ)
    (F G : ConfigSpace N (Edge d L) → GaugeGroup N) (hF : Measurable F) (hG : Measurable G) :
    matrixPairing ν β F G = matrixPairing ν β G F := by
  rw [matrixPairing_eq_sum ν β F G hF hG, matrixPairing_eq_sum ν β G F hG hF]
  congr 1
  apply Finset.sum_congr rfl
  intro k _
  exact scalarPairing_symm ν β _ _

/-- The concrete SU(2) matrix `diag(i,-i)` distinguishes paired traces from
products of separate traces. -/
def quarterTurnSU2 : GaugeGroup 2 :=
  ⟨!![Complex.I, 0; 0, -Complex.I], by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    constructor
    · rw [Matrix.mem_unitaryGroup_iff']
      ext i j
      fin_cases i <;> fin_cases j <;>
        norm_num [Matrix.mul_apply, Matrix.star_eq_conjTranspose,
          Matrix.conjTranspose_apply, Fin.sum_univ_two]
    · norm_num [Matrix.det_fin_two]⟩

/-- A direct numerical control: the self trace is one although both individual
traces are zero. Thus replacing the matrix pairing by a product of traces is invalid. -/
theorem trace_pairing_not_product_of_traces :
    normalizedTrace (quarterTurnSU2 * quarterTurnSU2⁻¹) = 1 ∧
      normalizedTrace quarterTurnSU2 * normalizedTrace quarterTurnSU2 = 0 := by
  constructor
  · rw [mul_inv_cancel]
    norm_num [normalizedTrace, Matrix.trace, Matrix.diag, Fin.sum_univ_two]
  · norm_num [normalizedTrace, quarterTurnSU2, Matrix.trace, Matrix.diag, Fin.sum_univ_two]

/-- A nonzero normalization control for every real coupling under the actual law. -/
theorem matrixPairing_one (ν : Fin 4) (β : ℝ) :
    matrixPairing (N := 2) (L := 4) ν β (fun _ => 1) (fun _ => 1) = 1 := by
  letI := wilsonGibbs_isProbability (N := 2) (torusPlaquettes 4 4) β
  have h : normalizedTrace (1 : GaugeGroup 2) = 1 := by
    norm_num [normalizedTrace, Matrix.trace, Matrix.diag, Fin.sum_univ_two]
  simp [matrixPairing, h]

#check normalizedTrace_mul_inv_entries
#check matrixPairing_eq_sum
#check matrixPairing_self_nonneg_of_scalar_RP
#check matrixPairing_sq_le_of_scalar_RP

example (ν : Fin 4) (β : ℝ) :
    matrixPairing (N := 2) (L := 4) ν β (fun _ => 1) (fun _ => 1) = 1 :=
  matrixPairing_one ν β

example : normalizedTrace quarterTurnSU2 * normalizedTrace quarterTurnSU2 ≠
    normalizedTrace (quarterTurnSU2 * quarterTurnSU2⁻¹) := by
  rw [trace_pairing_not_product_of_traces.1, trace_pairing_not_product_of_traces.2]
  norm_num

-- Strict axiom-closure guards cover every declaration introduced in this module.
assert_pure_kernel realEntry
assert_pure_kernel continuous_realEntry
assert_pure_kernel abs_realEntry_le_one
assert_pure_kernel normalizedTrace_mul_inv_entries
assert_pure_kernel normalizedTrace_mul_inv_realEntry
assert_pure_kernel BoundedMeasurable
assert_pure_kernel BoundedMeasurable.lincomb
assert_pure_kernel boundedMeasurable_realEntry
assert_pure_kernel scalarPairing
assert_pure_kernel integrable_scalarPairing
assert_pure_kernel scalarPairing_symm
assert_pure_kernel scalarPairing_lincomb
assert_pure_kernel ScalarReflectionPositive
assert_pure_kernel dependsOn_realEntry
assert_pure_kernel dependsOn_lincomb
assert_pure_kernel matrixPairing
assert_pure_kernel matrixPairing_eq_sum
assert_pure_kernel sum_scalarPairing_sq_le_of_scalar_RP
assert_pure_kernel matrixPairing_self_nonneg_of_scalar_RP
assert_pure_kernel matrixPairing_sq_le_of_scalar_RP
assert_pure_kernel matrixPairing_symm
assert_pure_kernel quarterTurnSU2
assert_pure_kernel trace_pairing_not_product_of_traces
assert_pure_kernel matrixPairing_one

assert_no_sorry normalizedTrace_mul_inv_entries
assert_no_sorry matrixPairing_self_nonneg_of_scalar_RP
assert_no_sorry matrixPairing_sq_le_of_scalar_RP
assert_no_sorry trace_pairing_not_product_of_traces

#print axioms normalizedTrace_mul_inv_entries
#print axioms matrixPairing_self_nonneg_of_scalar_RP
#print axioms matrixPairing_sq_le_of_scalar_RP
#print axioms trace_pairing_not_product_of_traces

end PhysProof.WilsonReflectionPairing
