/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonPositiveKernel
import PhysProof.Physics.QFT.Constructive.WilsonEvenTorusReflection
import PhysProof.Physics.QFT.Constructive.WilsonBlockTower
import PhysProof.Physics.QFT.Constructive.TransferMatrix
import PhysProof.Util.AssertNotAxiom

/-!
# Explicit Square-Root Factorizations for Wilson Kernels, Block Heat Baths, and Transfer Matrices

This module advances the Constructive Yang–Mills transfer-matrix and reflection-positivity
program (`road-2026-10-13-001`) by constructing explicit, pure-kernel square-root (`T = A^* A`)
and Gram factorizations across three layers of the lattice gauge theory stack:

1. **Exponential Kernel Gram / Square-Root Feature Expansion (`expFeature`, `expFeatureCoeff`):**
   Building on `WilsonPositiveKernel`, we define the normalized degree-`n` tensor feature
   basis $\psi_{t, n, s}(x) = \sqrt{t^n / n!}\,\operatorname{monomial}\,\varphi\,s\,x$ and the
   linear feature projection $c_{t, \varphi, \mu}(f, s) = \int_X f(x)\,\psi_{t, n, s}(x)\,d\mu(x)$.
   We prove linearity in the observable $f$, the exact degree-$n$ bilinear Gram identity
   (`integral_exp_term_eq_sum_mul_expFeatureCoeff`), the degree-$n$ quadratic square-root
   identity (`integral_exp_term_eq_sum_sq_expFeatureCoeff`), and the dominated-convergence
   series factorization (`hasSum_expFeatureCoeff_sq`, `integral_exp_dotKernel_eq_tsum_sq`):
   $$\int_{X \times X} f(p_1)\,f(p_2)\,\exp(t\,\operatorname{dotKernel}\,\varphi\,p_1\,p_2)
       \,d(\mu \otimes \mu)(p)
     = \sum'_{n : \mathbb{N}} \sum_{s : \mathrm{Fin}\,n \to I} \left(c_{t, \varphi, \mu}(f, s)\right)^2$$
   for every $t \ge 0$.

2. **Linear, Positive, Self-Adjoint Square Root of Wilson Block Heat-Bath Operators:**
   Building on `WilsonBlockResampling`, `WilsonBlockL2`, and `WilsonEvenTorusReflection`, we prove
   that for any finite plaquette set $P$, link block $B$, and real coupling $\beta$, the actual
   Wilson block heat-bath operator `heatBath P B β` is linear (`heatBath_smul`, `heatBath_add`),
   self-adjoint (`detailed_balance`), idempotent (`heatBath_idempotent`), positive
   (`integral_mul_heatBath_nonneg`), and satisfies the bilinear $L^2(\operatorname{wilsonGibbs} P \beta)$
   Gram identity (`integral_mul_heatBath_eq_inner_heatBath`). Specializing $B$ to the open-halves
   block `openHalvesBlock d m ν` on the general even-length torus $(\mathbb{Z}/2m\mathbb{Z})^d$,
   we prove that its complement is the reflection boundary `{e | BoundaryEven m ν e}`
   (`coe_openHalvesBlock_compl`) and that every boundary observable is fixed pointwise
   (`heatBath_openHalvesBlock_fixes_boundary`).

3. **Axiom-Free $\mathbb{C}$-Linear Square Root for Separated Transfer Matrices:**
   For separated Osterwalder–Seiler transfer actions $S_{\mathrm{temp}}(U, V) = s(U) + s(V)$ on
   `SpatialLatticeHilbert d L G`, we construct the explicit $\mathbb{C}$-homogeneous/linear
   square-root operator `separatedTransferSqrt` and prove $A(A\psi) = T\psi$
   (`separatedTransferSqrt_comp_self`) and `TransferMatrixSquareRootProperty`
   (`separatedTransferMatrix_squareRootProperty`) without invoking the custom axiom
   `transferMatrix_spectral_square_root_exists` (`assert_not_axiom` + `assert_pure_kernel`).
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonTransferSquareRoot

open MeasureTheory ProbabilityTheory
open WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonReflectionPairing WilsonPositiveKernel
open WilsonEvenTorusReflection
open WilsonBlockResampling WilsonBlockConditionalExpectation WilsonBlockL2 WilsonBlockTower
open scoped BigOperators MeasureTheory

/-! ## Part 1: Exponential Kernel Gram / Square-Root Feature Factorization -/

section ExponentialKernelSquareRoot

variable {X I : Type*} [MeasurableSpace X] [Fintype I]

/-- Normalized degree-`n` feature basis function
$\psi_{t, n, s}(x) = \sqrt{t^n / n!}\,\operatorname{monomial}\,\varphi\,s\,x$. -/
def expFeature (φ : I → X → ℝ) (t : ℝ) {n : ℕ} (s : Fin n → I) (x : X) : ℝ :=
  Real.sqrt (t ^ n / n.factorial) * monomial φ s x

/-- Linear feature projection
$c_{t, \varphi, \mu}(f, s) = \int_X f(x)\,\psi_{t, n, s}(x)\,d\mu(x)$. -/
def expFeatureCoeff (μ : Measure X) (φ : I → X → ℝ) (t : ℝ)
    (f : X → ℝ) {n : ℕ} (s : Fin n → I) : ℝ :=
  ∫ x, f x * expFeature φ t s x ∂μ

omit [Fintype I] in
/-- Express `expFeatureCoeff` as $\sqrt{t^n / n!}$ times the raw monomial moment. -/
theorem expFeatureCoeff_eq_sqrt_mul_integral (μ : Measure X) (φ : I → X → ℝ) (t : ℝ)
    (f : X → ℝ) {n : ℕ} (s : Fin n → I) :
    expFeatureCoeff μ φ t f s =
      Real.sqrt (t ^ n / n.factorial) * ∫ x, f x * monomial φ s x ∂μ := by
  unfold expFeatureCoeff expFeature
  have heq : (fun x => f x * (Real.sqrt (t ^ n / n.factorial) * monomial φ s x)) =
      fun x => Real.sqrt (t ^ n / n.factorial) * (f x * monomial φ s x) := by
    funext x
    ring
  rw [heq, integral_const_mul]

omit [Fintype I] in
/-- Scalar homogeneity of the feature projection `expFeatureCoeff`. -/
theorem expFeatureCoeff_smul (μ : Measure X) (φ : I → X → ℝ) (t c : ℝ)
    (f : X → ℝ) {n : ℕ} (s : Fin n → I) :
    expFeatureCoeff μ φ t (fun x => c * f x) s = c * expFeatureCoeff μ φ t f s := by
  unfold expFeatureCoeff
  have heq : (fun x => c * f x * expFeature φ t s x) =
      fun x => c * (f x * expFeature φ t s x) := by
    funext x
    ring
  rw [heq, integral_const_mul]

omit [Fintype I] in
/-- Additivity of the feature projection `expFeatureCoeff` on bounded measurable observables. -/
theorem expFeatureCoeff_add (μ : Measure X) [IsFiniteMeasure μ]
    (φ : I → X → ℝ) (hφm : ∀ i, Measurable (φ i)) {R : ℝ} (hφ : ∀ i x, |φ i x| ≤ R)
    (t : ℝ) {f g : X → ℝ} (hf : Measurable f) (hg : Measurable g)
    {Mf Mg : ℝ} (hMf : ∀ x, |f x| ≤ Mf) (hMg : ∀ x, |g x| ≤ Mg)
    {n : ℕ} (s : Fin n → I) :
    expFeatureCoeff μ φ t (fun x => f x + g x) s =
      expFeatureCoeff μ φ t f s + expFeatureCoeff μ φ t g s := by
  rw [expFeatureCoeff_eq_sqrt_mul_integral, expFeatureCoeff_eq_sqrt_mul_integral,
    expFeatureCoeff_eq_sqrt_mul_integral]
  have hadd : (fun x => (f x + g x) * monomial φ s x) =
      fun x => f x * monomial φ s x + g x * monomial φ s x := by
    funext x
    ring
  rw [hadd, integral_add (integrable_weighted_monomial μ hf hMf hφm hφ s)
    (integrable_weighted_monomial μ hg hMg hφm hφ s), mul_add]

/-- Bilinear tensor-power identity for two bounded measurable observables $f, g : X \to \mathbb{R}$. -/
theorem integral_dotKernel_pow_bilinear (μ : Measure X) [IsFiniteMeasure μ]
    {f g : X → ℝ} (hf : Measurable f) (hg : Measurable g)
    {Mf Mg : ℝ} (hMf : ∀ x, |f x| ≤ Mf) (hMg : ∀ x, |g x| ≤ Mg)
    {φ : I → X → ℝ} (hφm : ∀ i, Measurable (φ i))
    {R : ℝ} (hφ : ∀ i x, |φ i x| ≤ R) (n : ℕ) :
    (∫ p : X × X, f p.1 * g p.2 * dotKernel φ p.1 p.2 ^ n ∂μ.prod μ) =
      ∑ s : Fin n → I,
        (∫ x, f x * monomial φ s x ∂μ) * (∫ y, g y * monomial φ s y ∂μ) := by
  have heq (p : X × X) : f p.1 * g p.2 * dotKernel φ p.1 p.2 ^ n =
      ∑ s : Fin n → I, (f p.1 * monomial φ s p.1) * (g p.2 * monomial φ s p.2) := by
    rw [dotKernel_pow, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro s _
    ring
  simp_rw [heq]
  rw [integral_finset_sum]
  · apply Finset.sum_congr rfl
    intro s _
    exact integral_prod_mul (fun x => f x * monomial φ s x)
      (fun y => g y * monomial φ s y)
  · intro s _
    exact (integrable_weighted_monomial μ hf hMf hφm hφ s).mul_prod
      (integrable_weighted_monomial μ hg hMg hφm hφ s)

/-- Degree-`n` bilinear Gram identity: the $n$-th Taylor term of the exponential kernel
equals the finite inner product of `expFeatureCoeff` projections. -/
theorem integral_exp_term_eq_sum_mul_expFeatureCoeff (μ : Measure X) [IsFiniteMeasure μ]
    {f g : X → ℝ} (hf : Measurable f) (hg : Measurable g)
    {Mf Mg : ℝ} (hMf : ∀ x, |f x| ≤ Mf) (hMg : ∀ x, |g x| ≤ Mg)
    {φ : I → X → ℝ} (hφm : ∀ i, Measurable (φ i))
    {R : ℝ} (hφ : ∀ i x, |φ i x| ≤ R) {t : ℝ} (ht : 0 ≤ t) (n : ℕ) :
    (∫ p : X × X,
      f p.1 * g p.2 * ((t * dotKernel φ p.1 p.2) ^ n / n.factorial) ∂μ.prod μ) =
      ∑ s : Fin n → I, expFeatureCoeff μ φ t f s * expFeatureCoeff μ φ t g s := by
  have heq (p : X × X) :
      f p.1 * g p.2 * ((t * dotKernel φ p.1 p.2) ^ n / n.factorial) =
        (t ^ n / n.factorial) * (f p.1 * g p.2 * dotKernel φ p.1 p.2 ^ n) := by
    rw [mul_pow]
    ring
  simp_rw [heq]
  rw [integral_const_mul, integral_dotKernel_pow_bilinear μ hf hg hMf hMg hφm hφ n,
    Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro s _
  rw [expFeatureCoeff_eq_sqrt_mul_integral, expFeatureCoeff_eq_sqrt_mul_integral]
  have hnonneg : 0 ≤ t ^ n / (n.factorial : ℝ) := by positivity
  calc
    (t ^ n / (n.factorial : ℝ)) *
        ((∫ x, f x * monomial φ s x ∂μ) * (∫ y, g y * monomial φ s y ∂μ))
      = (Real.sqrt (t ^ n / n.factorial) * Real.sqrt (t ^ n / n.factorial)) *
          ((∫ x, f x * monomial φ s x ∂μ) * (∫ y, g y * monomial φ s y ∂μ)) := by
        rw [Real.mul_self_sqrt hnonneg]
    _ = (Real.sqrt (t ^ n / n.factorial) * ∫ x, f x * monomial φ s x ∂μ) *
          (Real.sqrt (t ^ n / n.factorial) * ∫ y, g y * monomial φ s y ∂μ) := by
        ring

/-- Degree-`n` quadratic square-root identity: the $n$-th Taylor term of the exponential
pairing against $f \otimes f$ is the sum of squares of `expFeatureCoeff μ φ t f s`. -/
theorem integral_exp_term_eq_sum_sq_expFeatureCoeff (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) {M : ℝ} (hM : ∀ x, |f x| ≤ M)
    {φ : I → X → ℝ} (hφm : ∀ i, Measurable (φ i))
    {R : ℝ} (hφ : ∀ i x, |φ i x| ≤ R) {t : ℝ} (ht : 0 ≤ t) (n : ℕ) :
    (∫ p : X × X,
      f p.1 * f p.2 * ((t * dotKernel φ p.1 p.2) ^ n / n.factorial) ∂μ.prod μ) =
      ∑ s : Fin n → I, (expFeatureCoeff μ φ t f s) ^ 2 := by
  rw [integral_exp_term_eq_sum_mul_expFeatureCoeff μ hf hf hM hM hφm hφ ht n]
  apply Finset.sum_congr rfl
  intro s _
  ring

/-- Dominated-convergence `HasSum` factorization of the full exponential kernel into
degree-`n` sums of squared linear feature projections. -/
theorem hasSum_expFeatureCoeff_sq (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) (hfb : ∃ M, ∀ x, |f x| ≤ M)
    {φ : I → X → ℝ} (hφm : ∀ i, Measurable (φ i))
    (hφb : ∃ R, ∀ i x, |φ i x| ≤ R) {t : ℝ} (ht : 0 ≤ t) :
    HasSum (fun n : ℕ => ∑ s : Fin n → I, (expFeatureCoeff μ φ t f s) ^ 2)
      (∫ p : X × X, f p.1 * f p.2 * Real.exp (t * dotKernel φ p.1 p.2) ∂μ.prod μ) := by
  obtain ⟨M, hM⟩ := hfb
  obtain ⟨R, hR⟩ := hφb
  have hφ : ∀ i x, |φ i x| ≤ |R| := fun i x => (hR i x).trans (le_abs_self R)
  let D := (Fintype.card I : ℝ) * |R| ^ 2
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
  have hterm : (fun n : ℕ => ∫ p : X × X, a n p ∂μ.prod μ) =
      fun n : ℕ => ∑ s : Fin n → I, (expFeatureCoeff μ φ t f s) ^ 2 := by
    funext n
    exact integral_exp_term_eq_sum_sq_expFeatureCoeff μ hf hM hφm hφ ht n
  simpa only [hterm] using hi

/-- Exact `tsum` Gram / square-root factorization of the exponential kernel integral. -/
theorem integral_exp_dotKernel_eq_tsum_sq (μ : Measure X) [IsFiniteMeasure μ]
    {f : X → ℝ} (hf : Measurable f) (hfb : ∃ M, ∀ x, |f x| ≤ M)
    {φ : I → X → ℝ} (hφm : ∀ i, Measurable (φ i))
    (hφb : ∃ R, ∀ i x, |φ i x| ≤ R) {t : ℝ} (ht : 0 ≤ t) :
    (∫ p : X × X, f p.1 * f p.2 * Real.exp (t * dotKernel φ p.1 p.2) ∂μ.prod μ) =
      ∑' n : ℕ, ∑ s : Fin n → I, (expFeatureCoeff μ φ t f s) ^ 2 :=
  (hasSum_expFeatureCoeff_sq μ hf hfb hφm hφb ht).tsum_eq.symm

end ExponentialKernelSquareRoot

/-! ## Part 2: Linear, Positive, Self-Adjoint Square Root of Wilson Block Heat-Bath Operators -/

section HeatBathSquareRoot

variable {N : ℕ} {E : Type*} [Fintype E]

/-- Scalar homogeneity of the actual Wilson block heat-bath operator `heatBath P B β`. -/
theorem heatBath_smul (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β c : ℝ)
    (F : ConfigSpace N E → ℝ) (U : ConfigSpace N E) :
    heatBath P B β (fun W => c * F W) U = c * heatBath P B β F U := by
  unfold heatBath
  exact integral_const_mul c (fun V => F (replaceBlock B U V))

/-- Additivity of the actual Wilson block heat-bath operator `heatBath P B β` on bounded
measurable observables. -/
theorem heatBath_add (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F G : ConfigSpace N E → ℝ} (hF : Measurable F) (hG : Measurable G)
    {MF MG : ℝ} (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG)
    (U : ConfigSpace N E) :
    heatBath P B β (fun W => F W + G W) U =
      heatBath P B β F U + heatBath P B β G U := by
  unfold heatBath
  exact integral_add (integrable_fiber_observable P B β hF hFb U)
    (integrable_fiber_observable P B β hG hGb U)

/-- Bilinear $L^2(\operatorname{wilsonGibbs} P \beta)$ square-root / Gram identity for
`heatBath P B β`:
$$\langle F, K_B G \rangle_{L^2(\operatorname{wilsonGibbs} P \beta)}
  = \langle K_B F, K_B G \rangle_{L^2(\operatorname{wilsonGibbs} P \beta)}.$$ -/
theorem integral_mul_heatBath_eq_inner_heatBath (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F G : ConfigSpace N E → ℝ} (hF : Measurable F) (hG : Measurable G)
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    (∫ U, F U * heatBath P B β G U ∂wilsonGibbs P β) =
      ∫ U, heatBath P B β F U * heatBath P B β G U ∂wilsonGibbs P β := by
  have hd := detailed_balance P B β hF (measurable_heatBath P B β hG) hMF hMG
    hFb (abs_heatBath_le P B β hGb)
  simp_rw [heatBath_idempotent] at hd
  simpa only [mul_comm (heatBath P B β G _)] using hd

/-- Operator positivity of `heatBath P B β` in $L^2(\operatorname{wilsonGibbs} P \beta)$ at
every real coupling $\beta$. -/
theorem integral_mul_heatBath_nonneg (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ U, |F U| ≤ M) :
    0 ≤ ∫ U, F U * heatBath P B β F U ∂wilsonGibbs P β := by
  rw [integral_mul_heatBath_eq_sq P B β hF hM hbound]
  exact integral_nonneg fun _ => sq_nonneg _

/-- The finite block of links outside the reflection boundary `BoundaryEven m ν` on the
general even-length torus $(\mathbb{Z}/2m\mathbb{Z})^d$. -/
def openHalvesBlock (d m : ℕ) [NeZero m] (ν : Fin d) : Finset (Edge d (2 * m)) :=
  Finset.univ.filter (fun e => ¬ BoundaryEven m ν e)

@[simp]
theorem mem_openHalvesBlock_iff {d m : ℕ} [NeZero m] (ν : Fin d) (e : Edge d (2 * m)) :
    e ∈ openHalvesBlock d m ν ↔ ¬ BoundaryEven m ν e := by
  simp [openHalvesBlock]

/-- The set-complement of `openHalvesBlock d m ν` is the reflection boundary
`{e | BoundaryEven m ν e}`. -/
theorem coe_openHalvesBlock_compl {d m : ℕ} [NeZero m] (ν : Fin d) :
    ((openHalvesBlock d m ν : Set (Edge d (2 * m)))ᶜ) = {e | BoundaryEven m ν e} := by
  ext e
  simp [mem_openHalvesBlock_iff]

/-- Every observable supported on the reflection boundary `{e | BoundaryEven m ν e}` is fixed
pointwise by the open-halves heat-bath operator `heatBath P (openHalvesBlock d m ν) β`. -/
theorem heatBath_openHalvesBlock_fixes_boundary {d m : ℕ} [NeZero m]
    (P : Finset (Fin 4 → Edge d (2 * m) × Bool)) (ν : Fin d) (β : ℝ)
    {F : ConfigSpace N (Edge d (2 * m)) → ℝ}
    (hF : DependsOn F {e | BoundaryEven m ν e})
    (U : ConfigSpace N (Edge d (2 * m))) :
    heatBath P (openHalvesBlock d m ν) β F U = F U := by
  apply heatBath_of_dependsOn_compl P (openHalvesBlock d m ν) β
  simpa only [coe_openHalvesBlock_compl] using hF

/-- On the general even-length torus $(\mathbb{Z}/2m\mathbb{Z})^d$, the open-halves block
heat-bath operator `heatBath (torusPlaquettes d (2 * m)) (openHalvesBlock d m ν) β` is its
own linear, self-adjoint, idempotent, positive operator square root on
$L^2(\operatorname{wilsonGibbs} (\operatorname{torusPlaquettes} d (2 * m)) \beta)$. -/
theorem openHalvesBlock_heatBath_squareRoot {d m : ℕ} [NeZero m] (ν : Fin d) (β : ℝ)
    {F G : ConfigSpace N (Edge d (2 * m)) → ℝ} (hF : Measurable F) (hG : Measurable G)
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    let P := torusPlaquettes d (2 * m)
    let B := openHalvesBlock d m ν
    (∀ U, heatBath P B β (heatBath P B β F) U = heatBath P B β F U) ∧
    (∫ U, F U * heatBath P B β G U ∂wilsonGibbs P β) =
      (∫ U, heatBath P B β F U * heatBath P B β G U ∂wilsonGibbs P β) ∧
    0 ≤ ∫ U, F U * heatBath P B β F U ∂wilsonGibbs P β := by
  refine ⟨heatBath_idempotent _ _ β F,
    integral_mul_heatBath_eq_inner_heatBath _ _ β hF hG hMF hMG hFb hGb,
    integral_mul_heatBath_nonneg _ _ β hF hMF hFb⟩

end HeatBathSquareRoot

/-! ## Part 3: Axiom-Free $\mathbb{C}$-Linear Square Root for Separated Transfer Matrices -/

section SeparatedTransferSquareRoot

open Constructive

variable (d : ℕ) (G : Type*) [Group G] [TopologicalSpace G] [CompactSpace G]
  [IsTopologicalGroup G] [MeasurableSpace G]

/-- Spatial slice configuration type `Fin ((d - 1) * L ^ (d - 1)) → G`. -/
abbrev SliceConfig (d L : ℕ) (G : Type*) : Type _ :=
  Fin ((d - 1) * L ^ (d - 1)) → G

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G]
  [MeasurableSpace G] in
/-- Separated temporal action $S_{\mathrm{temp}}(U, V) = s(U) + s(V)$ between adjacent
spatial slices, corresponding to a symmetric potential-weighted transfer kernel
$K(U, V) = \exp(-\beta\,s(U))\,\exp(-\beta\,s(V))$. -/
def separatedTemporalAction (L : ℕ) (s : SliceConfig d L G → ℝ)
    (U V : SliceConfig d L G) : ℝ :=
  s U + s V

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G]
  [MeasurableSpace G] in
/-- The transfer kernel of `separatedTemporalAction` factors into single-slice weights. -/
theorem separatedTemporalAction_kernel_factor (L : ℕ) (β : ℝ)
    (s : SliceConfig d L G → ℝ) (U V : SliceConfig d L G) :
    Complex.exp (-(β : ℂ) * (separatedTemporalAction d G L s U V : ℂ)) =
      Complex.exp (-(β : ℂ) * (s U : ℂ)) * Complex.exp (-(β : ℂ) * (s V : ℂ)) := by
  unfold separatedTemporalAction
  rw [← Complex.exp_add]
  congr 1
  push_cast
  ring

omit [IsTopologicalGroup G] in
/-- For a separated temporal action, `transferMatrix` factors out the left slice weight
$\exp(-\beta\,s(U))$ unconditionally via `MeasureTheory.integral_const_mul`. -/
theorem transferMatrix_separated_apply (L : ℕ) (β : ℝ) (μ : Measure G)
    (s : SliceConfig d L G → ℝ) (ψ : SpatialLatticeHilbert d L G) (U : SliceConfig d L G) :
    transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ U =
      Complex.exp (-(β : ℂ) * (s U : ℂ)) *
        ∫ V : SliceConfig d L G,
          Complex.exp (-(β : ℂ) * (s V : ℂ)) * ψ V ∂Measure.pi (fun _ => μ) := by
  unfold transferMatrix
  simp_rw [separatedTemporalAction_kernel_factor d G L β s, mul_assoc]
  exact integral_const_mul (Complex.exp (-(β : ℂ) * (s U : ℂ)))
    (fun V => Complex.exp (-(β : ℂ) * (s V : ℂ)) * ψ V)

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G] in
/-- Double-weight slice partition norm
$Z_2 = \int_W \exp(-2\beta\,s(W))\,d\mu^{\otimes N}(W) \ge 0$. -/
def separatedSliceNorm (L : ℕ) (β : ℝ) (μ : Measure G)
    (s : SliceConfig d L G → ℝ) : ℝ :=
  ∫ W : SliceConfig d L G,
    Real.exp (-2 * β * s W) ∂Measure.pi (fun _ => μ)

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G] in
theorem separatedSliceNorm_nonneg (L : ℕ) (β : ℝ) (μ : Measure G)
    (s : SliceConfig d L G → ℝ) :
    0 ≤ separatedSliceNorm d G L β μ s :=
  integral_nonneg fun _ => (Real.exp_pos _).le

omit [IsTopologicalGroup G] in
/-- Iterating `transferMatrix` on a separated temporal action scales `transferMatrix` by
`separatedSliceNorm`. -/
theorem transferMatrix_separated_comp_self (L : ℕ) (β : ℝ) (μ : Measure G)
    (s : SliceConfig d L G → ℝ) (ψ : SpatialLatticeHilbert d L G) (U : SliceConfig d L G) :
    transferMatrix G d L β μ (separatedTemporalAction d G L s)
      (transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ) U =
      (separatedSliceNorm d G L β μ s : ℂ) *
        transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ U := by
  let ν : Measure (SliceConfig d L G) := Measure.pi (fun _ => μ)
  let I : ℂ := ∫ V : SliceConfig d L G,
    Complex.exp (-(β : ℂ) * (s V : ℂ)) * ψ V ∂ν
  rw [transferMatrix_separated_apply d G L β μ s,
    transferMatrix_separated_apply d G L β μ s ψ U]
  have hinner : (∫ W : SliceConfig d L G,
      Complex.exp (-(β : ℂ) * (s W : ℂ)) *
        transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ W ∂ν) =
      (separatedSliceNorm d G L β μ s : ℂ) * I := by
    have hfun : (fun W : SliceConfig d L G =>
        Complex.exp (-(β : ℂ) * (s W : ℂ)) *
          transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ W) =
        fun W : SliceConfig d L G =>
          I * ((Real.exp (-2 * β * s W) : ℝ) : ℂ) := by
      funext W
      rw [transferMatrix_separated_apply d G L β μ s ψ W, ← mul_assoc, ← Complex.exp_add]
      have hexp : Complex.exp (-(β : ℂ) * (s W : ℂ) + -(β : ℂ) * (s W : ℂ)) =
          ((Real.exp (-2 * β * s W) : ℝ) : ℂ) := by
        rw [Complex.ofReal_exp]
        congr 1
        push_cast
        ring
      rw [hexp]
      ring
    have hpull : (∫ W : SliceConfig d L G,
        I * ((Real.exp (-2 * β * s W) : ℝ) : ℂ) ∂ν) =
        I * ∫ W : SliceConfig d L G, ((Real.exp (-2 * β * s W) : ℝ) : ℂ) ∂ν :=
      integral_const_mul I (fun W : SliceConfig d L G => ((Real.exp (-2 * β * s W) : ℝ) : ℂ))
    rw [hfun, hpull, integral_complex_ofReal]
    change I * (separatedSliceNorm d G L β μ s : ℂ) = _
    ring
  rw [hinner]
  ring

omit [IsTopologicalGroup G] in
/-- Explicit $\mathbb{C}$-linear square-root operator `A = (√Z₂)⁻¹ • T` for separated
transfer matrices on `SpatialLatticeHilbert d L G`. -/
def separatedTransferSqrt (L : ℕ) (β : ℝ) (μ : Measure G)
    (s : SliceConfig d L G → ℝ) :
    SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G :=
  fun ψ U =>
    ((Real.sqrt (separatedSliceNorm d G L β μ s))⁻¹ : ℂ) *
      transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ U

omit [IsTopologicalGroup G] in
/-- `separatedTransferSqrt` is $\mathbb{C}$-homogeneous on all states in
`SpatialLatticeHilbert d L G`. -/
theorem separatedTransferSqrt_smul (L : ℕ) (β : ℝ) (μ : Measure G)
    (s : SliceConfig d L G → ℝ) (c : ℂ) (ψ : SpatialLatticeHilbert d L G) :
    separatedTransferSqrt d G L β μ s (fun V => c * ψ V) =
      fun U => c * separatedTransferSqrt d G L β μ s ψ U := by
  funext U
  simp only [separatedTransferSqrt, transferMatrix]
  simp_rw [mul_left_comm _ c]
  have hpull : (∫ V : SliceConfig d L G,
      c * (Complex.exp (-(β : ℂ) * (separatedTemporalAction d G L s U V : ℂ)) * ψ V)
        ∂Measure.pi (fun _ => μ)) =
      c * ∫ V : SliceConfig d L G,
        Complex.exp (-(β : ℂ) * (separatedTemporalAction d G L s U V : ℂ)) * ψ V
          ∂Measure.pi (fun _ => μ) :=
    integral_const_mul c _
  rw [hpull]
  ring

omit [IsTopologicalGroup G] in
/-- When the slice norm $Z_2 > 0$, composing `separatedTransferSqrt` with itself recovers
`transferMatrix` on every state $\psi \in \operatorname{SpatialLatticeHilbert} d L G$. -/
theorem separatedTransferSqrt_comp_self (L : ℕ) (β : ℝ) (μ : Measure G)
    (s : SliceConfig d L G → ℝ) (hZ : 0 < separatedSliceNorm d G L β μ s)
    (ψ : SpatialLatticeHilbert d L G) :
    separatedTransferSqrt d G L β μ s (separatedTransferSqrt d G L β μ s ψ) =
      transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ := by
  let c : ℂ := ((Real.sqrt (separatedSliceNorm d G L β μ s))⁻¹ : ℂ)
  change separatedTransferSqrt d G L β μ s (fun V => c *
    transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ V) = _
  rw [separatedTransferSqrt_smul]
  funext U
  dsimp [separatedTransferSqrt, c]
  rw [transferMatrix_separated_comp_self d G L β μ s ψ U]
  have hsqrt_ne : (Real.sqrt (separatedSliceNorm d G L β μ s) : ℂ) ≠ 0 := by
    exact_mod_cast (Real.sqrt_pos.mpr hZ).ne'
  have hsq : (Real.sqrt (separatedSliceNorm d G L β μ s) : ℂ) *
      (Real.sqrt (separatedSliceNorm d G L β μ s) : ℂ) =
      (separatedSliceNorm d G L β μ s : ℂ) := by
    exact_mod_cast Real.mul_self_sqrt hZ.le
  calc
    (Real.sqrt (separatedSliceNorm d G L β μ s) : ℂ)⁻¹ *
        ((Real.sqrt (separatedSliceNorm d G L β μ s) : ℂ)⁻¹ *
          ((separatedSliceNorm d G L β μ s : ℂ) *
            transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ U))
      = ((Real.sqrt (separatedSliceNorm d G L β μ s) : ℂ)⁻¹ *
          (Real.sqrt (separatedSliceNorm d G L β μ s) : ℂ)) *
        ((Real.sqrt (separatedSliceNorm d G L β μ s) : ℂ)⁻¹ *
          (Real.sqrt (separatedSliceNorm d G L β μ s) : ℂ)) *
        transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ U := by
        rw [← hsq]
        ring
    _ = transferMatrix G d L β μ (separatedTemporalAction d G L s) ψ U := by
        rw [inv_mul_cancel₀ hsqrt_ne, one_mul, one_mul]

omit [IsTopologicalGroup G] in
/-- Axiom-free proof of `TransferMatrixSquareRootProperty` for any separated temporal action
with positive slice norm, using the explicit $\mathbb{C}$-linear operator
`separatedTransferSqrt` and zero custom axioms. -/
theorem separatedTransferMatrix_squareRootProperty (L : ℕ) (β : ℝ) (μ : Measure G)
    (s : SliceConfig d L G → ℝ) (hZ : 0 < separatedSliceNorm d G L β μ s) :
    TransferMatrixSquareRootProperty d G L β μ (separatedTemporalAction d G L s) :=
  ⟨separatedTransferSqrt d G L β μ s,
    fun ψ => (separatedTransferSqrt_comp_self d G L β μ s hZ ψ).symm⟩

end SeparatedTransferSquareRoot

#check @expFeature
#check @expFeatureCoeff
#check @integral_exp_term_eq_sum_mul_expFeatureCoeff
#check @integral_exp_term_eq_sum_sq_expFeatureCoeff
#check @hasSum_expFeatureCoeff_sq
#check @integral_exp_dotKernel_eq_tsum_sq
#check @heatBath_smul
#check @heatBath_add
#check @integral_mul_heatBath_eq_inner_heatBath
#check @integral_mul_heatBath_nonneg
#check @openHalvesBlock
#check @coe_openHalvesBlock_compl
#check @heatBath_openHalvesBlock_fixes_boundary
#check @openHalvesBlock_heatBath_squareRoot
#check @separatedTransferSqrt
#check @separatedTransferSqrt_smul
#check @separatedTransferSqrt_comp_self
#check @separatedTransferMatrix_squareRootProperty

assert_no_sorry expFeature
assert_no_sorry expFeatureCoeff
assert_no_sorry expFeatureCoeff_eq_sqrt_mul_integral
assert_no_sorry expFeatureCoeff_smul
assert_no_sorry expFeatureCoeff_add
assert_no_sorry integral_dotKernel_pow_bilinear
assert_no_sorry integral_exp_term_eq_sum_mul_expFeatureCoeff
assert_no_sorry integral_exp_term_eq_sum_sq_expFeatureCoeff
assert_no_sorry hasSum_expFeatureCoeff_sq
assert_no_sorry integral_exp_dotKernel_eq_tsum_sq
assert_no_sorry heatBath_smul
assert_no_sorry heatBath_add
assert_no_sorry integral_mul_heatBath_eq_inner_heatBath
assert_no_sorry integral_mul_heatBath_nonneg
assert_no_sorry openHalvesBlock
assert_no_sorry mem_openHalvesBlock_iff
assert_no_sorry coe_openHalvesBlock_compl
assert_no_sorry heatBath_openHalvesBlock_fixes_boundary
assert_no_sorry openHalvesBlock_heatBath_squareRoot
assert_no_sorry separatedTemporalAction
assert_no_sorry separatedTemporalAction_kernel_factor
assert_no_sorry transferMatrix_separated_apply
assert_no_sorry separatedSliceNorm_nonneg
assert_no_sorry transferMatrix_separated_comp_self
assert_no_sorry separatedTransferSqrt
assert_no_sorry separatedTransferSqrt_smul
assert_no_sorry separatedTransferSqrt_comp_self
assert_no_sorry separatedTransferMatrix_squareRootProperty

assert_not_axiom separatedTransferMatrix_squareRootProperty
  uses Constructive.transferMatrix_spectral_square_root_exists

assert_pure_kernel expFeature
assert_pure_kernel expFeatureCoeff
assert_pure_kernel expFeatureCoeff_eq_sqrt_mul_integral
assert_pure_kernel expFeatureCoeff_smul
assert_pure_kernel expFeatureCoeff_add
assert_pure_kernel integral_dotKernel_pow_bilinear
assert_pure_kernel integral_exp_term_eq_sum_mul_expFeatureCoeff
assert_pure_kernel integral_exp_term_eq_sum_sq_expFeatureCoeff
assert_pure_kernel hasSum_expFeatureCoeff_sq
assert_pure_kernel integral_exp_dotKernel_eq_tsum_sq
assert_pure_kernel heatBath_smul
assert_pure_kernel heatBath_add
assert_pure_kernel integral_mul_heatBath_eq_inner_heatBath
assert_pure_kernel integral_mul_heatBath_nonneg
assert_pure_kernel openHalvesBlock
assert_pure_kernel mem_openHalvesBlock_iff
assert_pure_kernel coe_openHalvesBlock_compl
assert_pure_kernel heatBath_openHalvesBlock_fixes_boundary
assert_pure_kernel openHalvesBlock_heatBath_squareRoot
assert_pure_kernel separatedTemporalAction
assert_pure_kernel separatedTemporalAction_kernel_factor
assert_pure_kernel transferMatrix_separated_apply
assert_pure_kernel separatedSliceNorm_nonneg
assert_pure_kernel transferMatrix_separated_comp_self
assert_pure_kernel separatedTransferSqrt
assert_pure_kernel separatedTransferSqrt_smul
assert_pure_kernel separatedTransferSqrt_comp_self
assert_pure_kernel separatedTransferMatrix_squareRootProperty

end PhysProof.WilsonTransferSquareRoot
