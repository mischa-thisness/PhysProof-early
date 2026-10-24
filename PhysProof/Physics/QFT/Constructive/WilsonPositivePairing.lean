import PhysProof.Physics.QFT.Constructive.WilsonPositiveKernel

/-!
# Matrix pairings for positive weighted product kernels

For a finite measure and a bounded measurable symmetric real kernel, genuine
integral bilinearity and scalar positivity give matrix-entry positivity and
Cauchy–Schwarz. Scalar positivity is an explicit premise of these abstract
reduction theorems. The finite-feature exponential specialization discharges
that premise using `WilsonPositiveKernel`; no lattice reflection law is
assumed to have been constructed here.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonPositivePairing

open MeasureTheory WilsonConfiguration WilsonTorusSymmetry WilsonReflectionPairing
open scoped BigOperators

variable {X : Type*} [MeasurableSpace X]

/-- A measurable real function with a uniform finite bound. -/
def BoundedMeasurable (f : X → ℝ) : Prop :=
  Measurable f ∧ ∃ M : ℝ, ∀ x, |f x| ≤ M

/-- Real linear combinations preserve bounded measurability. -/
theorem BoundedMeasurable.lincomb {f g : X → ℝ}
    (hf : BoundedMeasurable f) (hg : BoundedMeasurable g) (t : ℝ) :
    BoundedMeasurable (fun x => t * f x + g x) := by
  refine ⟨(measurable_const.mul hf.1).add hg.1, ?_⟩
  obtain ⟨M, hM⟩ := hf.2
  obtain ⟨B, hB⟩ := hg.2
  refine ⟨|t| * M + B, fun x => ?_⟩
  calc |t * f x + g x| ≤ |t * f x| + |g x| := abs_add_le _ _
    _ = |t| * |f x| + |g x| := by rw [abs_mul]
    _ ≤ |t| * M + B :=
      add_le_add (mul_le_mul_of_nonneg_left (hM x) (abs_nonneg _)) (hB x)

/-- Every matrix-entry coordinate of a measurable SU(N) observable is bounded. -/
theorem boundedMeasurable_realEntry {N : ℕ} (F : X → GaugeGroup N)
    (hF : Measurable F) (k : Fin N × Fin N × Bool) :
    BoundedMeasurable (fun x => realEntry k (F x)) :=
  ⟨(continuous_realEntry k).measurable.comp hF, ⟨1, fun x => abs_realEntry_le_one k (F x)⟩⟩

/-- The real weighted pairing, using the full product measure. -/
def scalarPairing (μ : Measure X) (K : X × X → ℝ) (f g : X → ℝ) : ℝ :=
  ∫ p : X × X, K p * f p.1 * g p.2 ∂μ.prod μ

/-- Bounded measurable factors give actual product integrability. -/
theorem integrable_scalarPairing (μ : Measure X) [IsFiniteMeasure μ]
    {K : X × X → ℝ} (hK : BoundedMeasurable K)
    {f g : X → ℝ} (hf : BoundedMeasurable f) (hg : BoundedMeasurable g) :
    Integrable (fun p : X × X => K p * f p.1 * g p.2) (μ.prod μ) := by
  obtain ⟨B, hB⟩ := hK.2
  obtain ⟨M, hM⟩ := hf.2
  obtain ⟨R, hR⟩ := hg.2
  apply WilsonPositiveKernel.integrable_of_abs_le (μ.prod μ)
    ((hK.1.mul (hf.1.comp measurable_fst)).mul (hg.1.comp measurable_snd))
    (M := |B| * |M| * |R|)
  intro p
  change |K p * f p.1 * g p.2| ≤ |B| * |M| * |R|
  simp only [abs_mul]
  exact mul_le_mul
    (mul_le_mul ((hB p).trans (le_abs_self B)) ((hM p.1).trans (le_abs_self M))
      (abs_nonneg _) (abs_nonneg _))
    ((hR p.2).trans (le_abs_self R)) (abs_nonneg _) (mul_nonneg (abs_nonneg _) (abs_nonneg _))

/-- A symmetric kernel gives a symmetric real pairing by exchange of product coordinates. -/
theorem scalarPairing_symm (μ : Measure X) [IsFiniteMeasure μ]
    {K : X × X → ℝ} (hKs : ∀ x y, K (x, y) = K (y, x)) (f g : X → ℝ) :
    scalarPairing μ K f g = scalarPairing μ K g f := by
  unfold scalarPairing
  rw [← integral_prod_swap (fun p : X × X => K p * f p.1 * g p.2)]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun p => by
    change K (p.2, p.1) * f p.2 * g p.1 = _
    rw [hKs p.2 p.1]
    ring

/-- Genuine integral bilinearity expands the quadratic form. -/
theorem scalarPairing_lincomb (μ : Measure X) [IsFiniteMeasure μ]
    {K : X × X → ℝ} (hK : BoundedMeasurable K)
    (hKs : ∀ x y, K (x, y) = K (y, x))
    {f g : X → ℝ} (hf : BoundedMeasurable f) (hg : BoundedMeasurable g) (t : ℝ) :
    scalarPairing μ K (fun x => t * f x + g x) (fun x => t * f x + g x) =
      scalarPairing μ K f f * (t * t) + 2 * scalarPairing μ K f g * t +
        scalarPairing μ K g g := by
  have hff := integrable_scalarPairing μ hK hf hf
  have hfg := integrable_scalarPairing μ hK hf hg
  have hgf := integrable_scalarPairing μ hK hg hf
  have hgg := integrable_scalarPairing μ hK hg hg
  have he (p : X × X) : K p * (t * f p.1 + g p.1) * (t * f p.2 + g p.2) =
      ((t * t) * (K p * f p.1 * f p.2) + t * (K p * f p.1 * g p.2)) +
        (t * (K p * g p.1 * f p.2) + K p * g p.1 * g p.2) := by ring
  unfold scalarPairing
  simp_rw [he]
  have hadd := integral_add ((hff.const_mul (t * t)).add (hfg.const_mul t))
    ((hgf.const_mul t).add hgg)
  simp only [Pi.add_apply] at hadd
  rw [hadd, integral_add (hff.const_mul (t * t)) (hfg.const_mul t),
    integral_add (hgf.const_mul t) hgg]
  simp only [integral_const_mul]
  change (t * t * scalarPairing μ K f f + t * scalarPairing μ K f g) +
    (t * scalarPairing μ K g f + scalarPairing μ K g g) = _
  rw [scalarPairing_symm μ hKs g f]
  simp only [scalarPairing]
  ring

/-- Scalar positivity is an explicit premise of the abstract matrix reductions.
Applications must prove it for their actual kernel. -/
def ScalarPositive (μ : Measure X) (K : X × X → ℝ) : Prop :=
  ∀ f : X → ℝ, BoundedMeasurable f → 0 ≤ scalarPairing μ K f f

/-- A finite family of coordinates satisfies Cauchy–Schwarz whenever all scalar
linear combinations have nonnegative self-pairing. -/
theorem sum_scalarPairing_sq_le {I : Type*} [Fintype I]
    (μ : Measure X) [IsFiniteMeasure μ] {K : X × X → ℝ}
    (hK : BoundedMeasurable K) (hKs : ∀ x y, K (x, y) = K (y, x))
    (hP : ScalarPositive μ K) (f g : I → X → ℝ)
    (hf : ∀ i, BoundedMeasurable (f i)) (hg : ∀ i, BoundedMeasurable (g i)) :
    (∑ i, scalarPairing μ K (f i) (g i)) ^ 2 ≤
      (∑ i, scalarPairing μ K (f i) (f i)) *
        (∑ i, scalarPairing μ K (g i) (g i)) := by
  have hq (t : ℝ) : 0 ≤
      (∑ i, scalarPairing μ K (f i) (f i)) * (t * t) +
      (2 * ∑ i, scalarPairing μ K (f i) (g i)) * t +
      ∑ i, scalarPairing μ K (g i) (g i) := by
    have hp : 0 ≤ ∑ i, scalarPairing μ K (fun x => t * f i x + g i x)
        (fun x => t * f i x + g i x) :=
      Finset.sum_nonneg fun i _ => hP _ ((hf i).lincomb (hg i) t)
    simp_rw [scalarPairing_lincomb μ hK hKs (hf _) (hg _)] at hp
    simpa only [Finset.sum_add_distrib, ← Finset.sum_mul, ← Finset.mul_sum] using hp
  have hd := discrim_le_zero hq
  unfold discrim at hd
  nlinarith

/-- The normalized matrix trace is paired inside the integral, rather than
multiplying separate normalized traces. -/
def matrixPairing {N : ℕ} (μ : Measure X) (K : X × X → ℝ)
    (F G : X → GaugeGroup N) : ℝ :=
  ∫ p : X × X, K p * normalizedTrace (F p.1 * (G p.2)⁻¹) ∂μ.prod μ

omit [MeasurableSpace X] in
/-- Pointwise finite-entry expansion of the weighted normalized trace. -/
theorem weighted_trace_eq_sum {N : ℕ} (K : X × X → ℝ)
    (F G : X → GaugeGroup N) (p : X × X) :
    K p * normalizedTrace (F p.1 * (G p.2)⁻¹) = (1 / (N : ℝ)) *
      ∑ k : Fin N × Fin N × Bool, K p * realEntry k (F p.1) * realEntry k (G p.2) := by
  simp only [normalizedTrace_mul_inv_realEntry, mul_assoc, ← Finset.mul_sum]
  ring

/-- All terms of the matrix pairing are genuinely integrable. -/
theorem integrable_matrixPairing {N : ℕ} (μ : Measure X) [IsFiniteMeasure μ]
    {K : X × X → ℝ} (hK : BoundedMeasurable K)
    (F G : X → GaugeGroup N) (hF : Measurable F) (hG : Measurable G) :
    Integrable (fun p : X × X => K p * normalizedTrace (F p.1 * (G p.2)⁻¹))
      (μ.prod μ) := by
  simp_rw [weighted_trace_eq_sum]
  apply Integrable.const_mul
  apply integrable_finsetSum
  intro k _
  exact integrable_scalarPairing μ hK
    (boundedMeasurable_realEntry F hF k) (boundedMeasurable_realEntry G hG k)

/-- The exact integral is the normalized finite sum of scalar coordinate pairings. -/
theorem matrixPairing_eq_sum {N : ℕ} (μ : Measure X) [IsFiniteMeasure μ]
    {K : X × X → ℝ} (hK : BoundedMeasurable K)
    (F G : X → GaugeGroup N) (hF : Measurable F) (hG : Measurable G) :
    matrixPairing μ K F G = (1 / (N : ℝ)) * ∑ k : Fin N × Fin N × Bool,
      scalarPairing μ K (fun x => realEntry k (F x)) (fun x => realEntry k (G x)) := by
  unfold matrixPairing
  simp_rw [weighted_trace_eq_sum]
  rw [integral_const_mul]
  congr 1
  exact integral_finsetSum _ fun k _ => integrable_scalarPairing μ hK
    (boundedMeasurable_realEntry F hF k) (boundedMeasurable_realEntry G hG k)

/-- Scalar positivity implies matrix self-pairing positivity. This is an
abstract reduction, conditional on the displayed scalar positivity premise. -/
theorem matrixPairing_self_nonneg {N : ℕ} (μ : Measure X) [IsFiniteMeasure μ]
    {K : X × X → ℝ} (hK : BoundedMeasurable K) (hP : ScalarPositive μ K)
    (F : X → GaugeGroup N) (hF : Measurable F) : 0 ≤ matrixPairing μ K F F := by
  rw [matrixPairing_eq_sum μ hK F F hF hF]
  apply mul_nonneg (by positivity)
  exact Finset.sum_nonneg fun k _ => hP _ (boundedMeasurable_realEntry F hF k)

/-- Matrix Cauchy–Schwarz follows from the scalar quadratic discriminant. -/
theorem matrixPairing_sq_le {N : ℕ} (μ : Measure X) [IsFiniteMeasure μ]
    {K : X × X → ℝ} (hK : BoundedMeasurable K)
    (hKs : ∀ x y, K (x, y) = K (y, x)) (hP : ScalarPositive μ K)
    (F G : X → GaugeGroup N) (hF : Measurable F) (hG : Measurable G) :
    matrixPairing μ K F G ^ 2 ≤ matrixPairing μ K F F * matrixPairing μ K G G := by
  have hcs := sum_scalarPairing_sq_le μ hK hKs hP
    (fun k x => realEntry k (F x)) (fun k x => realEntry k (G x))
    (boundedMeasurable_realEntry F hF) (boundedMeasurable_realEntry G hG)
  rw [matrixPairing_eq_sum μ hK F G hF hG, matrixPairing_eq_sum μ hK F F hF hF,
    matrixPairing_eq_sum μ hK G G hG hG]
  nlinarith [mul_le_mul_of_nonneg_left hcs (sq_nonneg (1 / (N : ℝ)))]

/-- Matrix symmetry follows from symmetry of the scalar coordinate pairings. -/
theorem matrixPairing_symm {N : ℕ} (μ : Measure X) [IsFiniteMeasure μ]
    {K : X × X → ℝ} (hK : BoundedMeasurable K)
    (hKs : ∀ x y, K (x, y) = K (y, x))
    (F G : X → GaugeGroup N) (hF : Measurable F) (hG : Measurable G) :
    matrixPairing μ K F G = matrixPairing μ K G F := by
  rw [matrixPairing_eq_sum μ hK F G hF hG, matrixPairing_eq_sum μ hK G F hG hF]
  congr 1
  apply Finset.sum_congr rfl
  intro k _
  exact scalarPairing_symm μ hKs _ _

/-- The exponential SU(N) crossing-feature kernel discharges the scalar
positivity premise using the proved integral theorem. -/
theorem scalarPositive_exp_sum_normalizedTrace {N : ℕ} {J : Type*} [Fintype J]
    (μ : Measure X) [IsFiniteMeasure μ]
    (A : J → X → GaugeGroup N) (hA : ∀ j, Measurable (A j)) {t : ℝ} (ht : 0 ≤ t) :
    ScalarPositive μ (fun p : X × X =>
      Real.exp (t * ∑ j, normalizedTrace (A j p.1 * (A j p.2)⁻¹))) := by
  intro f hf
  have h := WilsonPositiveKernel.integral_exp_sum_normalizedTrace_nonneg μ hf.1 hf.2 A hA ht
  convert h using 1
  unfold scalarPairing
  congr 1
  funext p
  ring

/-- The constant unit kernel is positive, proved as zero-coupling exponential positivity. -/
theorem scalarPositive_one (μ : Measure X) [IsFiniteMeasure μ] :
    ScalarPositive μ (fun _ : X × X => 1) := by
  intro f hf
  have h := WilsonPositiveKernel.integral_exp_dotKernel_nonneg μ hf.1 hf.2
    (φ := fun _ : Unit => fun _ : X => (0 : ℝ))
    (fun _ => measurable_const) ⟨0, by simp⟩ (t := 0) le_rfl
  simpa only [scalarPairing, zero_mul, Real.exp_zero, mul_one, one_mul] using h

/-- A concrete nonconstant SU(2) observable on two points. -/
def twoPointSU2 (b : Bool) : GaugeGroup 2 := if b then 1 else quarterTurnSU2

/-- Nonconstancy is witnessed by the distinct normalized traces. -/
theorem twoPointSU2_nonconstant : twoPointSU2 true ≠ twoPointSU2 false := by
  intro h
  have ht := congrArg normalizedTrace h
  norm_num [twoPointSU2, quarterTurnSU2, normalizedTrace, Matrix.trace, Matrix.diag,
    Fin.sum_univ_two] at ht

/-- The matrix pairing has a nonzero concrete value under nonzero counting measure. -/
theorem twoPointSU2_self :
    matrixPairing Measure.count (fun _ : Bool × Bool => 1) twoPointSU2 twoPointSU2 = 2 := by
  unfold matrixPairing
  rw [integral_prod _ (integrable_matrixPairing Measure.count
    ⟨measurable_const, ⟨1, fun _ => by norm_num⟩⟩ twoPointSU2 twoPointSU2
    (measurable_of_countable _) (measurable_of_countable _))]
  simp [integral_count, twoPointSU2, normalizedTrace_inv]
  norm_num [normalizedTrace, quarterTurnSU2, Matrix.trace, Matrix.diag, Fin.sum_univ_two]

example : 0 ≤ matrixPairing Measure.count (fun _ : Bool × Bool => 1)
    twoPointSU2 twoPointSU2 :=
  matrixPairing_self_nonneg Measure.count ⟨measurable_const, ⟨1, fun _ => by norm_num⟩⟩
    (scalarPositive_one Measure.count) twoPointSU2 (measurable_of_countable _)

example : matrixPairing Measure.count (fun _ : Bool × Bool => 1)
    twoPointSU2 (fun _ => (1 : GaugeGroup 2)) ^ 2 ≤
      matrixPairing Measure.count (fun _ : Bool × Bool => 1) twoPointSU2 twoPointSU2 *
        matrixPairing (N := 2) Measure.count (fun _ : Bool × Bool => 1) (fun _ => 1) (fun _ => 1) :=
  matrixPairing_sq_le Measure.count ⟨measurable_const, ⟨1, fun _ => by norm_num⟩⟩
    (fun _ _ => rfl) (scalarPositive_one Measure.count) twoPointSU2 (fun _ => 1)
    (measurable_of_countable _) measurable_const

#check @integrable_matrixPairing
#check @matrixPairing_self_nonneg
#check @matrixPairing_sq_le
#check @scalarPositive_exp_sum_normalizedTrace

-- Strict pure-kernel guards cover every named declaration.
assert_pure_kernel BoundedMeasurable
assert_pure_kernel BoundedMeasurable.lincomb
assert_pure_kernel boundedMeasurable_realEntry
assert_pure_kernel scalarPairing
assert_pure_kernel integrable_scalarPairing
assert_pure_kernel scalarPairing_symm
assert_pure_kernel scalarPairing_lincomb
assert_pure_kernel ScalarPositive
assert_pure_kernel sum_scalarPairing_sq_le
assert_pure_kernel matrixPairing
assert_pure_kernel weighted_trace_eq_sum
assert_pure_kernel integrable_matrixPairing
assert_pure_kernel matrixPairing_eq_sum
assert_pure_kernel matrixPairing_self_nonneg
assert_pure_kernel matrixPairing_sq_le
assert_pure_kernel matrixPairing_symm
assert_pure_kernel scalarPositive_exp_sum_normalizedTrace
assert_pure_kernel scalarPositive_one
assert_pure_kernel twoPointSU2
assert_pure_kernel twoPointSU2_nonconstant
assert_pure_kernel twoPointSU2_self

#print axioms integrable_matrixPairing
#print axioms matrixPairing_self_nonneg
#print axioms matrixPairing_sq_le
#print axioms scalarPositive_exp_sum_normalizedTrace
#print axioms twoPointSU2_self

end PhysProof.WilsonPositivePairing
