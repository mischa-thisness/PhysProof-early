import PhysProof.Physics.QFT.Constructive.WilsonReflectionPairing
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Algebra.BigOperators.Ring.Finset

/-!
# Integral positivity of finite-feature exponential kernels

A finite real feature pairing has tensor powers that are finite sums of
separated products. Their double integrals against the same real observable
are sums of squares. A dominated exponential series therefore gives genuine
integral positivity of `exp (t * dotKernel)` for nonnegative `t`.

The hypotheses require measurable bounded features and a measurable bounded
observable on a finite measure space. The proof supplies actual integrability;
it neither assumes positive kernel matrices nor exploits default-zero Bochner
integrals. The SU(N) specialization uses the exact real-entry trace identity.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonPositiveKernel

open MeasureTheory
open scoped BigOperators

variable {X I : Type*} [MeasurableSpace X] [Fintype I]

/-- The bilinear pairing of a finite real feature family. -/
def dotKernel (φ : I → X → ℝ) (x y : X) : ℝ := ∑ i, φ i x * φ i y

/-- A tensor monomial, indexed by a finite ordered list of feature indices. -/
def monomial (φ : I → X → ℝ) {n : ℕ} (s : Fin n → I) (x : X) : ℝ :=
  ∏ j, φ (s j) x

omit [MeasurableSpace X] in
/-- The full tensor-power expansion, retaining every cross term. -/
theorem dotKernel_pow (φ : I → X → ℝ) (x y : X) (n : ℕ) :
    dotKernel φ x y ^ n =
      ∑ s : Fin n → I, monomial φ s x * monomial φ s y := by
  simp only [dotKernel, Fintype.sum_pow, monomial, Finset.prod_mul_distrib]

omit [Fintype I] in
/-- Finite products of measurable features remain measurable. -/
theorem measurable_monomial {φ : I → X → ℝ} (hφ : ∀ i, Measurable (φ i))
    {n : ℕ} (s : Fin n → I) : Measurable (monomial φ s) :=
  Finset.measurable_prod _ fun j _ => hφ (s j)

omit [MeasurableSpace X] [Fintype I] in
/-- A uniform feature bound controls every tensor monomial. -/
theorem abs_monomial_le {φ : I → X → ℝ} {R : ℝ}
    (hφ : ∀ i x, |φ i x| ≤ R) {n : ℕ} (s : Fin n → I) (x : X) :
    |monomial φ s x| ≤ R ^ n := by
  unfold monomial
  rw [Finset.abs_prod]
  calc
    (∏ j : Fin n, |φ (s j) x|) ≤ ∏ _j : Fin n, R :=
      Finset.prod_le_prod₀ (fun _ _ => abs_nonneg _) (fun j _ => hφ (s j) x)
    _ = R ^ n := by simp

/-- The feature pairing is jointly measurable. -/
theorem measurable_dotKernel {φ : I → X → ℝ} (hφ : ∀ i, Measurable (φ i)) :
    Measurable (fun p : X × X => dotKernel φ p.1 p.2) :=
  Finset.measurable_sum _ fun i _ => (hφ i |>.comp measurable_fst).mul
    (hφ i |>.comp measurable_snd)

omit [MeasurableSpace X] in
/-- A coarse finite-dimensional bound is enough for the exponential series. -/
theorem abs_dotKernel_le {φ : I → X → ℝ} {R : ℝ} (hR : 0 ≤ R)
    (hφ : ∀ i x, |φ i x| ≤ R) (x y : X) :
    |dotKernel φ x y| ≤ (Fintype.card I : ℝ) * R ^ 2 := by
  unfold dotKernel
  calc
    |∑ i, φ i x * φ i y| ≤ ∑ i, |φ i x * φ i y| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ _i : I, R ^ 2 := by
      apply Finset.sum_le_sum
      intro i _
      rw [abs_mul, pow_two]
      exact mul_le_mul (hφ i x) (hφ i y) (abs_nonneg _) hR
    _ = (Fintype.card I : ℝ) * R ^ 2 := by simp

/-- A bounded measurable real function on a finite measure space is integrable. -/
theorem integrable_of_abs_le (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) {M : ℝ} (hb : ∀ x, |f x| ≤ M) : Integrable f μ := by
  apply Integrable.mono' (integrable_const M) hf.aestronglyMeasurable
  exact Filter.Eventually.of_forall fun x => by simpa only [Real.norm_eq_abs] using hb x

omit [Fintype I] in
/-- Observable-weighted monomials are genuinely integrable. -/
theorem integrable_weighted_monomial (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) {M : ℝ} (hM : ∀ x, |f x| ≤ M)
    {φ : I → X → ℝ} (hφm : ∀ i, Measurable (φ i))
    {R : ℝ} (hφ : ∀ i x, |φ i x| ≤ R)
    {n : ℕ} (s : Fin n → I) : Integrable (fun x => f x * monomial φ s x) μ := by
  apply integrable_of_abs_le μ (hf.mul (measurable_monomial hφm s))
    (M := |M| * R ^ n)
  intro x
  change |f x * monomial φ s x| ≤ |M| * R ^ n
  rw [abs_mul]
  exact mul_le_mul ((hM x).trans (le_abs_self M)) (abs_monomial_le hφ s x)
    (abs_nonneg _) (abs_nonneg _)

/-- Each power of the pairing gives a finite sum of squares of genuine integrals. -/
theorem integral_dotKernel_pow (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) {M : ℝ} (hM : ∀ x, |f x| ≤ M)
    {φ : I → X → ℝ} (hφm : ∀ i, Measurable (φ i))
    {R : ℝ} (hφ : ∀ i x, |φ i x| ≤ R) (n : ℕ) :
    (∫ p : X × X, f p.1 * f p.2 * dotKernel φ p.1 p.2 ^ n ∂μ.prod μ) =
      ∑ s : Fin n → I, (∫ x, f x * monomial φ s x ∂μ) ^ 2 := by
  have heq (p : X × X) : f p.1 * f p.2 * dotKernel φ p.1 p.2 ^ n =
      ∑ s : Fin n → I, (f p.1 * monomial φ s p.1) * (f p.2 * monomial φ s p.2) := by
    rw [dotKernel_pow, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro s _
    ring
  simp_rw [heq]
  rw [integral_finsetSum]
  · apply Finset.sum_congr rfl
    intro s _
    rw [integral_prod_mul (fun x => f x * monomial φ s x)
      (fun x => f x * monomial φ s x), pow_two]
  · intro s _
    exact (integrable_weighted_monomial μ hf hM hφm hφ s).mul_prod
      (integrable_weighted_monomial μ hf hM hφm hφ s)

/-- The coefficients of the integrated exponential expansion are nonnegative. -/
theorem integral_exp_coefficient_nonneg (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) {M : ℝ} (hM : ∀ x, |f x| ≤ M)
    {φ : I → X → ℝ} (hφm : ∀ i, Measurable (φ i))
    {R : ℝ} (hφ : ∀ i x, |φ i x| ≤ R)
    {t : ℝ} (ht : 0 ≤ t) (n : ℕ) :
    0 ≤ ∫ p : X × X,
      f p.1 * f p.2 * ((t * dotKernel φ p.1 p.2) ^ n / n.factorial) ∂μ.prod μ := by
  have heq (p : X × X) :
      f p.1 * f p.2 * ((t * dotKernel φ p.1 p.2) ^ n / n.factorial) =
        (t ^ n / n.factorial) * (f p.1 * f p.2 * dotKernel φ p.1 p.2 ^ n) := by
    rw [mul_pow]
    ring
  simp_rw [heq]
  rw [integral_const_mul, integral_dotKernel_pow μ hf hM hφm hφ]
  apply mul_nonneg (by positivity)
  exact Finset.sum_nonneg fun s _ => sq_nonneg _

/-- The actual exponential-weighted product is integrable, even for signed `t`. -/
theorem integrable_exp_dotKernel (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) (hfb : ∃ M, ∀ x, |f x| ≤ M)
    {φ : I → X → ℝ} (hφm : ∀ i, Measurable (φ i))
    (hφb : ∃ R, ∀ i x, |φ i x| ≤ R) (t : ℝ) :
    Integrable (fun p : X × X =>
      f p.1 * f p.2 * Real.exp (t * dotKernel φ p.1 p.2)) (μ.prod μ) := by
  obtain ⟨M, hM⟩ := hfb
  obtain ⟨R, hR⟩ := hφb
  have hφ : ∀ i x, |φ i x| ≤ |R| := fun i x => (hR i x).trans (le_abs_self R)
  apply integrable_of_abs_le (μ.prod μ)
    (((hf.comp measurable_fst).mul (hf.comp measurable_snd)).mul
      (((measurable_dotKernel hφm).const_mul t).exp))
    (M := |M| ^ 2 * Real.exp (|t| * ((Fintype.card I : ℝ) * |R| ^ 2)))
  intro p
  change |f p.1 * f p.2 * Real.exp (t * dotKernel φ p.1 p.2)| ≤
    |M| ^ 2 * Real.exp (|t| * ((Fintype.card I : ℝ) * |R| ^ 2))
  rw [abs_mul, abs_mul, abs_of_pos (Real.exp_pos _)]
  apply mul_le_mul
  · rw [pow_two]
    exact mul_le_mul ((hM _).trans (le_abs_self M)) ((hM _).trans (le_abs_self M))
      (abs_nonneg _) (abs_nonneg _)
  · apply Real.exp_le_exp.mpr
    calc
      t * dotKernel φ p.1 p.2 ≤ |t * dotKernel φ p.1 p.2| := le_abs_self _
      _ = |t| * |dotKernel φ p.1 p.2| := abs_mul _ _
      _ ≤ _ := mul_le_mul_of_nonneg_left (abs_dotKernel_le (abs_nonneg R) hφ _ _) (abs_nonneg t)
  · exact le_of_lt (Real.exp_pos _)
  · positivity

/-- Integral positivity of the exponential kernel, with genuine dominated
series convergence for bounded measurable observables and finite features. -/
theorem integral_exp_dotKernel_nonneg (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) (hfb : ∃ M, ∀ x, |f x| ≤ M)
    {φ : I → X → ℝ} (hφm : ∀ i, Measurable (φ i))
    (hφb : ∃ R, ∀ i x, |φ i x| ≤ R) {t : ℝ} (ht : 0 ≤ t) :
    0 ≤ ∫ p : X × X,
      f p.1 * f p.2 * Real.exp (t * dotKernel φ p.1 p.2) ∂μ.prod μ := by
  obtain ⟨M, hM⟩ := hfb
  obtain ⟨R, hR⟩ := hφb
  have hφ : ∀ i x, |φ i x| ≤ |R| := fun i x => (hR i x).trans (le_abs_self R)
  let D := (Fintype.card I : ℝ) * |R| ^ 2
  have hD : 0 ≤ D := by dsimp [D]; positivity
  let a : ℕ → X × X → ℝ := fun n p =>
    f p.1 * f p.2 * ((t * dotKernel φ p.1 p.2) ^ n / n.factorial)
  let b : ℕ → X × X → ℝ := fun n _ => |M| ^ 2 * ((t * D) ^ n / n.factorial)
  have ham : ∀ n, AEStronglyMeasurable (a n) (μ.prod μ) := by
    intro n
    exact (((hf.comp measurable_fst).mul (hf.comp measurable_snd)).mul
      ((((measurable_dotKernel hφm).const_mul t).pow_const n).div_const _)).aestronglyMeasurable
  have hab : ∀ n, ∀ᵐ p ∂μ.prod μ, ‖a n p‖ ≤ b n p := by
    intro n
    apply Filter.Eventually.of_forall
    intro p
    dsimp [a, b]
    simp only [abs_mul, abs_div, abs_pow, abs_of_nonneg ht,
      abs_of_nonneg (show 0 ≤ (n.factorial : ℝ) by positivity)]
    apply mul_le_mul
    · rw [pow_two]
      exact mul_le_mul ((hM _).trans (le_abs_self M)) ((hM _).trans (le_abs_self M))
        (abs_nonneg _) (abs_nonneg _)
    · apply div_le_div_of_nonneg_right _ (by positivity)
      apply pow_le_pow_left₀ (mul_nonneg ht (abs_nonneg _))
      exact mul_le_mul_of_nonneg_left (abs_dotKernel_le (abs_nonneg R) hφ _ _) ht
    · positivity
    · positivity
  have hbs : ∀ᵐ p ∂μ.prod μ, Summable (fun n => b n p) :=
    Filter.Eventually.of_forall fun _ =>
      (NormedSpace.expSeries_div_summable (t * D)).mul_left (|M| ^ 2)
  have hbi : Integrable (fun p => ∑' n, b n p) (μ.prod μ) := by
    change Integrable (fun _p : X × X => ∑' n : ℕ, |M| ^ 2 * ((t * D) ^ n / n.factorial)) _
    exact integrable_const _
  have has : ∀ᵐ p ∂μ.prod μ,
      HasSum (fun n => a n p)
        (f p.1 * f p.2 * Real.exp (t * dotKernel φ p.1 p.2)) := by
    apply Filter.Eventually.of_forall
    intro p
    simpa only [a, Real.exp_eq_exp_ℝ] using
      (NormedSpace.expSeries_div_hasSum_exp (t * dotKernel φ p.1 p.2)).mul_left (f p.1 * f p.2)
  have hi := hasSum_integral_of_dominated_convergence b ham hab hbs hbi has
  exact hi.nonneg fun n => integral_exp_coefficient_nonneg μ hf hM hφm hφ ht n

open WilsonConfiguration WilsonTorusSymmetry WilsonReflectionPairing

/-- The normalized-trace exponential is a positive integral kernel for the
actual SU(N) representation, with arbitrary bounded measurable real weights. -/
theorem integral_exp_normalizedTrace_nonneg {N : ℕ}
    (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) (hfb : ∃ M, ∀ x, |f x| ≤ M)
    (A : X → GaugeGroup N) (hA : Measurable A) {t : ℝ} (ht : 0 ≤ t) :
    0 ≤ ∫ p : X × X, f p.1 * f p.2 *
      Real.exp (t * normalizedTrace (A p.1 * (A p.2)⁻¹)) ∂μ.prod μ := by
  let φ : (Fin N × Fin N × Bool) → X → ℝ := fun i x => realEntry i (A x)
  have hφm : ∀ i, Measurable (φ i) := fun i => (continuous_realEntry i).measurable.comp hA
  have hφb : ∃ R, ∀ i x, |φ i x| ≤ R := ⟨1, fun i x => abs_realEntry_le_one i (A x)⟩
  have heq (p : X × X) : t * normalizedTrace (A p.1 * (A p.2)⁻¹) =
      (t / (N : ℝ)) * dotKernel φ p.1 p.2 := by
    rw [normalizedTrace_mul_inv_realEntry]
    dsimp [dotKernel, φ]
    ring
  simpa only [heq] using integral_exp_dotKernel_nonneg μ hf hfb hφm hφb
    (div_nonneg ht (Nat.cast_nonneg N))

/-- Actual integrability accompanies the SU(N) kernel positivity statement. -/
theorem integrable_exp_normalizedTrace {N : ℕ}
    (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) (hfb : ∃ M, ∀ x, |f x| ≤ M)
    (A : X → GaugeGroup N) (hA : Measurable A) (t : ℝ) :
    Integrable (fun p : X × X => f p.1 * f p.2 *
      Real.exp (t * normalizedTrace (A p.1 * (A p.2)⁻¹))) (μ.prod μ) := by
  let φ : (Fin N × Fin N × Bool) → X → ℝ := fun i x => realEntry i (A x)
  have hφm : ∀ i, Measurable (φ i) := fun i => (continuous_realEntry i).measurable.comp hA
  have hφb : ∃ R, ∀ i x, |φ i x| ≤ R := ⟨1, fun i x => abs_realEntry_le_one i (A x)⟩
  have heq (p : X × X) : t * normalizedTrace (A p.1 * (A p.2)⁻¹) =
      (t / (N : ℝ)) * dotKernel φ p.1 p.2 := by
    rw [normalizedTrace_mul_inv_realEntry]
    dsimp [dotKernel, φ]
    ring
  simpa only [heq] using integrable_exp_dotKernel μ hf hfb hφm hφb (t / (N : ℝ))

/-- A finite family of crossing plaquettes is one larger real feature family. -/
theorem integral_exp_sum_normalizedTrace_nonneg {N : ℕ} {J : Type*} [Fintype J]
    (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) (hfb : ∃ M, ∀ x, |f x| ≤ M)
    (A : J → X → GaugeGroup N) (hA : ∀ j, Measurable (A j)) {t : ℝ} (ht : 0 ≤ t) :
    0 ≤ ∫ p : X × X, f p.1 * f p.2 *
      Real.exp (t * ∑ j, normalizedTrace (A j p.1 * (A j p.2)⁻¹)) ∂μ.prod μ := by
  let φ : (J × (Fin N × Fin N × Bool)) → X → ℝ :=
    fun i x => realEntry i.2 (A i.1 x)
  have hφm : ∀ i, Measurable (φ i) :=
    fun i => (continuous_realEntry i.2).measurable.comp (hA i.1)
  have hφb : ∃ R, ∀ i x, |φ i x| ≤ R :=
    ⟨1, fun i x => abs_realEntry_le_one i.2 (A i.1 x)⟩
  have heq (p : X × X) : (t * ∑ j, normalizedTrace (A j p.1 * (A j p.2)⁻¹)) =
      (t / (N : ℝ)) * dotKernel φ p.1 p.2 := by
    simp only [normalizedTrace_mul_inv_realEntry, dotKernel, Fintype.sum_prod_type, φ,
      ← Finset.mul_sum]
    ring
  simpa only [heq] using integral_exp_dotKernel_nonneg μ hf hfb hφm hφb
    (div_nonneg ht (Nat.cast_nonneg N))

/-- The finite-family SU(N) kernel also has genuine full-product integrability. -/
theorem integrable_exp_sum_normalizedTrace {N : ℕ} {J : Type*} [Fintype J]
    (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) (hfb : ∃ M, ∀ x, |f x| ≤ M)
    (A : J → X → GaugeGroup N) (hA : ∀ j, Measurable (A j)) (t : ℝ) :
    Integrable (fun p : X × X => f p.1 * f p.2 *
      Real.exp (t * ∑ j, normalizedTrace (A j p.1 * (A j p.2)⁻¹))) (μ.prod μ) := by
  let φ : (J × (Fin N × Fin N × Bool)) → X → ℝ :=
    fun i x => realEntry i.2 (A i.1 x)
  have hφm : ∀ i, Measurable (φ i) :=
    fun i => (continuous_realEntry i.2).measurable.comp (hA i.1)
  have hφb : ∃ R, ∀ i x, |φ i x| ≤ R :=
    ⟨1, fun i x => abs_realEntry_le_one i.2 (A i.1 x)⟩
  have heq (p : X × X) : (t * ∑ j, normalizedTrace (A j p.1 * (A j p.2)⁻¹)) =
      (t / (N : ℝ)) * dotKernel φ p.1 p.2 := by
    simp only [normalizedTrace_mul_inv_realEntry, dotKernel, Fintype.sum_prod_type, φ,
      ← Finset.mul_sum]
    ring
  simpa only [heq] using integrable_exp_dotKernel μ hf hfb hφm hφb (t / (N : ℝ))

/-- A nonconstant real feature and observable on an explicit finite space. -/
def signFeature (b : Bool) : ℝ := if b then 1 else -1

theorem signFeature_bound (b : Bool) : |signFeature b| ≤ 1 := by
  cases b <;> norm_num [signFeature]

/-- The nonconstant control is strictly positive for positive coupling;
at zero the two signs cancel exactly. -/
theorem signFeature_integral (t : ℝ) :
    (∫ p : Bool × Bool, signFeature p.1 * signFeature p.2 *
      Real.exp (t * dotKernel (fun _ : Unit => signFeature) p.1 p.2)
      ∂(Measure.count.prod Measure.count)) = 2 * (Real.exp t - Real.exp (-t)) := by
  rw [integral_prod _ (integrable_exp_dotKernel Measure.count
    (measurable_of_countable _) ⟨1, signFeature_bound⟩
    (fun _ : Unit => measurable_of_countable _) ⟨1, fun _ => signFeature_bound⟩ t)]
  simp [integral_count, dotKernel, signFeature]
  ring

example (t : ℝ) (ht : 0 ≤ t) :
    0 ≤ ∫ p : Bool × Bool, signFeature p.1 * signFeature p.2 *
      Real.exp (t * dotKernel (fun _ : Unit => signFeature) p.1 p.2)
      ∂(Measure.count.prod Measure.count) :=
  integral_exp_dotKernel_nonneg Measure.count (measurable_of_countable _) ⟨1, signFeature_bound⟩
    (fun _ => measurable_of_countable _) ⟨1, fun _ => signFeature_bound⟩ ht

example : signFeature true ≠ signFeature false := by norm_num [signFeature]

/-- A strict nonconstant positive control. -/
theorem signFeature_integral_pos {t : ℝ} (ht : 0 < t) :
    0 < ∫ p : Bool × Bool, signFeature p.1 * signFeature p.2 *
      Real.exp (t * dotKernel (fun _ : Unit => signFeature) p.1 p.2)
      ∂(Measure.count.prod Measure.count) := by
  rw [signFeature_integral]
  exact mul_pos (by norm_num) (sub_pos.mpr (Real.exp_lt_exp.mpr (by linarith)))

/-- Negative coupling fails on the same concrete nonconstant control. -/
theorem signFeature_integral_neg {t : ℝ} (ht : t < 0) :
    (∫ p : Bool × Bool, signFeature p.1 * signFeature p.2 *
      Real.exp (t * dotKernel (fun _ : Unit => signFeature) p.1 p.2)
      ∂(Measure.count.prod Measure.count)) < 0 := by
  rw [signFeature_integral]
  exact mul_neg_of_pos_of_neg (by norm_num)
    (sub_neg.mpr (Real.exp_lt_exp.mpr (by linarith)))

example :
    (∫ p : Bool × Bool, signFeature p.1 * signFeature p.2 *
      Real.exp (0 * dotKernel (fun _ : Unit => signFeature) p.1 p.2)
      ∂(Measure.count.prod Measure.count)) = 0 := by rw [signFeature_integral]; simp

#check @integral_exp_dotKernel_nonneg
#check @integrable_exp_dotKernel
#check @integral_exp_sum_normalizedTrace_nonneg
#check @integrable_exp_sum_normalizedTrace

-- Every named declaration is checked against the strict kernel-only axiom policy.
assert_pure_kernel dotKernel
assert_pure_kernel monomial
assert_pure_kernel dotKernel_pow
assert_pure_kernel measurable_monomial
assert_pure_kernel abs_monomial_le
assert_pure_kernel measurable_dotKernel
assert_pure_kernel abs_dotKernel_le
assert_pure_kernel integrable_of_abs_le
assert_pure_kernel integrable_weighted_monomial
assert_pure_kernel integral_dotKernel_pow
assert_pure_kernel integral_exp_coefficient_nonneg
assert_pure_kernel integrable_exp_dotKernel
assert_pure_kernel integral_exp_dotKernel_nonneg
assert_pure_kernel integral_exp_normalizedTrace_nonneg
assert_pure_kernel integrable_exp_normalizedTrace
assert_pure_kernel integral_exp_sum_normalizedTrace_nonneg
assert_pure_kernel integrable_exp_sum_normalizedTrace
assert_pure_kernel signFeature
assert_pure_kernel signFeature_bound
assert_pure_kernel signFeature_integral
assert_pure_kernel signFeature_integral_pos
assert_pure_kernel signFeature_integral_neg

#print axioms integrable_exp_dotKernel
#print axioms integral_exp_dotKernel_nonneg
#print axioms integral_exp_sum_normalizedTrace_nonneg
#print axioms integrable_exp_sum_normalizedTrace
#print axioms signFeature_integral
#print axioms signFeature_integral_neg

end PhysProof.WilsonPositiveKernel
