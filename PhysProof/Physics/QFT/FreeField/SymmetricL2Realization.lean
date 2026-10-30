/-
Copyright (c) 2026 PhysProof Contributors.
Released under CC0 1.0 Universal as described in LICENSE.
-/
import PhysProof.Physics.QFT.FreeField.FockSecondQuantization
import PhysProof.Analysis.UnboundedOperator.PhaseMultiplicationOnL2
import Mathlib.MeasureTheory.Integral.Pi
import Mathlib.MeasureTheory.Function.L2Space
import PhysProof.Util.AssertPureKernel

/-!
# Symmetric tensors as square-integrable wavefunctions

The bosonic-sector norm in this repository is the full Gram permanent. Its
wavefunction realization therefore uses the permutation sum divided by the
square root of n!, rather than the permutation average. Every equality of L²
representatives is stated almost everywhere. This module uses the actual
product measure, not a formal tensor or an assumed representation.
-/

noncomputable section
open MeasureTheory
open scoped BigOperators ComplexConjugate

namespace PhysProof.SymmetricL2Realization

variable {α : Type*} [MeasurableSpace α] (μ : Measure α) [SigmaFinite μ]

/-- The genuine n-particle product-measure Hilbert space. -/
abbrev ProductL2 (n : ℕ) := Lp ℂ 2 (Measure.pi (fun _ : Fin n => μ))

/-- Products of one-particle L² representatives are square-integrable on the
    product measure, including the empty product for the vacuum sector. -/
theorem memLp_product (n : ℕ) (v : Fin n → Lp ℂ 2 μ) :
    MemLp (fun x : Fin n → α => ∏ i, v i (x i)) 2
      (Measure.pi (fun _ : Fin n => μ)) := by
  have hm : AEStronglyMeasurable (fun x : Fin n → α => ∏ i, v i (x i))
      (Measure.pi (fun _ : Fin n => μ)) := by
    apply Finset.aestronglyMeasurable_fun_prod
    intro i _
    exact (Lp.aestronglyMeasurable (v i)).comp_quasiMeasurePreserving
      (Measure.quasiMeasurePreserving_eval (fun _ : Fin n => μ) i)
  apply (memLp_two_iff_integrable_sq_norm hm).2
  have hi := Integrable.fintype_prod (fun i : Fin n =>
    ((Lp.memLp (v i)).norm.integrable_sq))
  simpa only [norm_prod, Finset.prod_pow] using hi

/-- Unsymmetrized product wavefunction, as an actual L² equivalence class. -/
def product (n : ℕ) (v : Fin n → Lp ℂ 2 μ) : ProductL2 μ n :=
  (memLp_product μ n v).toLp _

theorem product_ae (n : ℕ) (v : Fin n → Lp ℂ 2 μ) :
    product μ n v =ᵐ[Measure.pi (fun _ : Fin n => μ)]
      fun x => ∏ i, v i (x i) := (memLp_product μ n v).coeFn_toLp

/-- Fubini gives the exact product Gram identity on actual L² products. -/
theorem inner_product (n : ℕ) (v w : Fin n → Lp ℂ 2 μ) :
    inner ℂ (product μ n v) (product μ n w) = ∏ i, inner ℂ (v i) (w i) := by
  rw [L2.inner_def]
  calc
    _ = ∫ x : Fin n → α, ∏ i, inner ℂ (v i (x i)) (w i (x i))
        ∂(Measure.pi (fun _ : Fin n => μ)) := by
      apply integral_congr_ae
      filter_upwards [product_ae μ n v, product_ae μ n w] with x hx hy
      rw [hx, hy]
      simp only [RCLike.inner_apply, map_prod, Finset.prod_mul_distrib]
    _ = ∏ i, inner ℂ (v i) (w i) := by
      simpa only [L2.inner_def] using
        (integral_fintype_prod_eq_prod (μ := fun _ : Fin n => μ)
          (fun i x => inner ℂ (v i x) (w i x)))

#check product
#check inner_product
assert_pure_kernel memLp_product
assert_pure_kernel inner_product

/-- The unnormalized permutation sum of product wavefunctions. -/
def symmetricSum (n : ℕ) (v : Fin n → Lp ℂ 2 μ) : ProductL2 μ n :=
  ∑ σ : Equiv.Perm (Fin n), product μ n (v ∘ σ)

/-- Permutation sums reproduce the full Gram permanent with one factorial
    factor. No orthogonality or independence assumption on the labels is used. -/
theorem inner_symmetricSum (n : ℕ) (v w : Fin n → Lp ℂ 2 μ) :
    inner ℂ (symmetricSum μ n v) (symmetricSum μ n w) =
      (n.factorial : ℂ) *
        ∑ σ : Equiv.Perm (Fin n), ∏ i, inner ℂ (v i) (w (σ i)) := by
  classical
  unfold symmetricSum
  rw [sum_inner]
  simp_rw [inner_sum, inner_product, Function.comp_apply]
  have hσ (σ : Equiv.Perm (Fin n)) :
      (∑ τ : Equiv.Perm (Fin n), ∏ i, inner ℂ (v (σ i)) (w (τ i))) =
        ∑ τ : Equiv.Perm (Fin n), ∏ i, inner ℂ (v i) (w (τ i)) := by
    have hp (τ : Equiv.Perm (Fin n)) :
        (∏ i, inner ℂ (v (σ i)) (w (τ i))) =
          ∏ j, inner ℂ (v j) (w ((τ * σ⁻¹) j)) := by
      apply Fintype.prod_equiv σ
      intro i
      simp
    simp_rw [hp]
    exact Equiv.sum_comp (Equiv.mulRight σ⁻¹)
      (fun τ => ∏ i, inner ℂ (v i) (w (τ i)))
  simp_rw [hσ]
  simp [Fintype.card_perm, nsmul_eq_mul]

/-- Normalization for the repository's full-permanent bosonic inner product. -/
def normalization (n : ℕ) : ℂ := ((Real.sqrt (n.factorial : ℝ))⁻¹ : ℝ)

theorem normalization_sq_mul_factorial (n : ℕ) :
    star (normalization n) * normalization n * (n.factorial : ℂ) = 1 := by
  have hn : (n.factorial : ℝ) ≠ 0 := by exact_mod_cast Nat.factorial_ne_zero n
  have hp : 0 ≤ (n.factorial : ℝ) := by positivity
  have hs : Real.sqrt (n.factorial : ℝ) ≠ 0 := (Real.sqrt_ne_zero hp).2 hn
  have hr : (Real.sqrt (n.factorial : ℝ))⁻¹ *
      (Real.sqrt (n.factorial : ℝ))⁻¹ * (n.factorial : ℝ) = 1 := by
    field_simp
    exact (Real.sq_sqrt hp).symm
  dsimp only [normalization]
  rw [Complex.star_def, Complex.conj_ofReal]
  exact_mod_cast hr

/-- The normalized symmetric product wavefunction in actual product-measure L². -/
def symmetricProduct (n : ℕ) (v : Fin n → Lp ℂ 2 μ) : ProductL2 μ n :=
  normalization n • symmetricSum μ n v

theorem inner_symmetricProduct (n : ℕ) (v w : Fin n → Lp ℂ 2 μ) :
    inner ℂ (symmetricProduct μ n v) (symmetricProduct μ n w) =
      inner ℂ (BoseFockSpace.pureTensor (Lp ℂ 2 μ) n v)
        (BoseFockSpace.pureTensor (Lp ℂ 2 μ) n w) := by
  rw [BoseFockSpace.inner_pureTensor]
  simp only [symmetricProduct, inner_smul_left, inner_smul_right, inner_symmetricSum]
  have hc : normalization n * (starRingEnd ℂ) (normalization n) *
      (n.factorial : ℂ) = 1 := by
    change normalization n * star (normalization n) * (n.factorial : ℂ) = 1
    rw [mul_comm (normalization n) (star (normalization n))]
    exact normalization_sq_mul_factorial n
  rw [← mul_assoc, ← mul_assoc, hc, one_mul]

/-- Finite formal combinations of completed pure tensors. -/
def tensorSource (n : ℕ) :
    ((Fin n → Lp ℂ 2 μ) →₀ ℂ) →ₗ[ℂ] BosonNParticleSpace (Lp ℂ 2 μ) n :=
  Finsupp.linearCombination ℂ (BoseFockSpace.pureTensor (Lp ℂ 2 μ) n)

/-- The same finite combinations of normalized symmetric wavefunctions. -/
def tensorTarget (n : ℕ) :
    ((Fin n → Lp ℂ 2 μ) →₀ ℂ) →ₗ[ℂ] ProductL2 μ n :=
  Finsupp.linearCombination ℂ (symmetricProduct μ n)

theorem inner_tensorTarget (n : ℕ) (a b : (Fin n → Lp ℂ 2 μ) →₀ ℂ) :
    inner ℂ (tensorTarget μ n a) (tensorTarget μ n b) =
      inner ℂ (tensorSource μ n a) (tensorSource μ n b) := by
  classical
  simp only [tensorTarget, tensorSource, Finsupp.linearCombination_apply,
    Finsupp.sum, inner_sum, sum_inner, inner_smul_left, inner_smul_right,
    inner_symmetricProduct]

theorem norm_tensorTarget (n : ℕ) (a : (Fin n → Lp ℂ 2 μ) →₀ ℂ) :
    ‖tensorTarget μ n a‖ = ‖tensorSource μ n a‖ := by
  rw [@norm_eq_sqrt_re_inner ℂ, @norm_eq_sqrt_re_inner ℂ, inner_tensorTarget]

omit [SigmaFinite μ] in
theorem denseRange_tensorSource (n : ℕ) : DenseRange (tensorSource μ n) := by
  let W := (LinearMap.range (tensorSource μ n)).topologicalClosure
  have hp (v : Fin n → Lp ℂ 2 μ) : BoseFockSpace.pureTensor (Lp ℂ 2 μ) n v ∈ W := by
    apply Submodule.le_topologicalClosure
    exact ⟨Finsupp.single v 1, by
      simp only [tensorSource, Finsupp.linearCombination_single]
      exact one_smul ℂ (BoseFockSpace.pureTensor (Lp ℂ 2 μ) n v)⟩
  have ha (a : BosonNParticleSpaceAlg (Lp ℂ 2 μ) n) :
      ((UniformSpace.Completion.toComplL : BosonNParticleSpaceAlg (Lp ℂ 2 μ) n →L[ℂ]
        BosonNParticleSpace (Lp ℂ 2 μ) n) a : BosonNParticleSpace (Lp ℂ 2 μ) n) ∈ W := by
    let J : BosonNParticleSpaceAlg (Lp ℂ 2 μ) n →L[ℂ]
        BosonNParticleSpace (Lp ℂ 2 μ) n := UniformSpace.Completion.toComplL
    have hsp : Submodule.span ℂ (Set.range (fun v : Fin n → Lp ℂ 2 μ =>
        (SymmetricPower.tprod ℂ v : BosonNParticleSpaceAlg (Lp ℂ 2 μ) n))) = ⊤ :=
      SymmetricPower.span_tprod_eq_top ℂ (Fin n) (Lp ℂ 2 μ)
    have hh : Submodule.span ℂ (Set.range (fun v : Fin n → Lp ℂ 2 μ =>
        (SymmetricPower.tprod ℂ v : BosonNParticleSpaceAlg (Lp ℂ 2 μ) n))) ≤
        W.comap J.toLinearMap := by
      apply Submodule.span_le.mpr
      rintro x ⟨v, rfl⟩
      exact hp v
    rw [hsp] at hh
    exact hh (Submodule.mem_top)
  intro x
  change x ∈ W
  exact UniformSpace.Completion.induction_on x
    (LinearMap.range (tensorSource μ n)).isClosed_topologicalClosure ha

/-- The actual continuous extension from completed bosonic sectors to symmetric
    product-measure wavefunctions. Its norm bound follows from Gram equality. -/
def realization (n : ℕ) : BosonNParticleSpace (Lp ℂ 2 μ) n →L[ℂ] ProductL2 μ n :=
  (tensorTarget μ n).extendOfNorm (tensorSource μ n)

theorem realization_tensorSource (n : ℕ) (a : (Fin n → Lp ℂ 2 μ) →₀ ℂ) :
    realization μ n (tensorSource μ n a) = tensorTarget μ n a := by
  apply LinearMap.extendOfNorm_eq (denseRange_tensorSource μ n)
  exact ⟨1, fun a => by simp only [one_mul, norm_tensorTarget, le_refl]⟩

theorem realization_pureTensor (n : ℕ) (v : Fin n → Lp ℂ 2 μ) :
    realization μ n (BoseFockSpace.pureTensor (Lp ℂ 2 μ) n v) =
      symmetricProduct μ n v := by
  simpa only [tensorSource, tensorTarget, Finsupp.linearCombination_single, one_smul] using
    realization_tensorSource μ n (Finsupp.single v 1)

theorem realization_inner (n : ℕ) (x y : BosonNParticleSpace (Lp ℂ 2 μ) n) :
    inner ℂ (realization μ n x) (realization μ n y) = inner ℂ x y := by
  refine (denseRange_tensorSource μ n).induction_on₂
    (isClosed_eq (by fun_prop) (by fun_prop)) ?_ x y
  intro a b
  rw [realization_tensorSource, realization_tensorSource, inner_tensorTarget]

/-- The completed realization is an isometry, not only an algebraic embedding. -/
theorem realization_isometry (n : ℕ) : Isometry (realization μ n) :=
  ((realization μ n).toLinearMap.isometryOfInner (realization_inner μ n)).isometry

assert_pure_kernel inner_symmetricProduct
assert_pure_kernel realization_pureTensor
assert_pure_kernel realization_isometry

/-- The genuine completed sector is embedded by a complex linear isometry. -/
def realizationLinearIsometry (n : ℕ) :
    BosonNParticleSpace (Lp ℂ 2 μ) n →ₗᵢ[ℂ] ProductL2 μ n :=
  (realization μ n).toLinearMap.isometryOfInner (realization_inner μ n)

/-- The realized sector is a closed subspace of the ambient product L² space. -/
theorem isClosed_range_realization (n : ℕ) :
    IsClosed (Set.range (realization μ n)) :=
  (realization_isometry μ n).isClosedEmbedding.isClosed_range

assert_pure_kernel isClosed_range_realization

open PhysProof.UnboundedOperator

/-- The actual one-particle phase multiplier, bundled as a linear isometry. -/
def phaseIsometry (ω : α → ℝ) (hω : Measurable ω) (t : ℝ) :
    Lp ℂ 2 μ →ₗᵢ[ℂ] Lp ℂ 2 μ where
  toLinearMap := (phaseL2 ω hω t).toLinearMap
  norm_map' := phaseL2_norm ω hω t

/-- The sum of one-particle frequencies on an n-particle configuration. -/
def totalFrequency (n : ℕ) (ω : α → ℝ) (x : Fin n → α) : ℝ := ∑ i, ω (x i)

theorem measurable_totalFrequency (n : ℕ) (ω : α → ℝ) (hω : Measurable ω) :
    Measurable (totalFrequency n ω) := by
  unfold totalFrequency
  fun_prop

omit [MeasurableSpace α] in
theorem prod_phaseSymbol (n : ℕ) (ω : α → ℝ) (t : ℝ) (x : Fin n → α) :
    (∏ i, phaseSymbol ω t (x i)) = phaseSymbol (totalFrequency n ω) t x := by
  simp only [phaseSymbol, totalFrequency, Finset.mul_sum, Complex.ofReal_sum,
    ← Complex.exp_sum]

/-- Tensor products turn one-particle phase multiplication into multiplication
    by the sum-frequency phase, with the actual L² representatives. -/
theorem product_phase (n : ℕ) (ω : α → ℝ) (hω : Measurable ω) (t : ℝ)
    (v : Fin n → Lp ℂ 2 μ) :
    product μ n (fun i => phaseIsometry μ ω hω t (v i)) =
      phaseL2 (totalFrequency n ω) (measurable_totalFrequency n ω hω) t
        (product μ n v) := by
  apply Lp.ext
  have hc : ∀ᵐ x ∂Measure.pi (fun _ : Fin n => μ), ∀ i,
      phaseIsometry μ ω hω t (v i) (x i) = phaseSymbol ω t (x i) * v i (x i) := by
    rw [ae_all_iff]
    intro i
    exact (Measure.quasiMeasurePreserving_eval (fun _ : Fin n => μ) i).ae_eq_comp
      (phaseL2_coeFn ω hω t (v i))
  filter_upwards [product_ae μ n (fun i => phaseIsometry μ ω hω t (v i)),
    product_ae μ n v,
    phaseL2_coeFn (totalFrequency n ω) (measurable_totalFrequency n ω hω) t
      (product μ n v), hc] with x hx hy hz hc
  rw [hx, hz, hy]
  simp_rw [hc]
  rw [Finset.prod_mul_distrib, prod_phaseSymbol]

theorem symmetricProduct_phase (n : ℕ) (ω : α → ℝ) (hω : Measurable ω) (t : ℝ)
    (v : Fin n → Lp ℂ 2 μ) :
    symmetricProduct μ n (fun i => phaseIsometry μ ω hω t (v i)) =
      phaseL2 (totalFrequency n ω) (measurable_totalFrequency n ω hω) t
        (symmetricProduct μ n v) := by
  classical
  simp only [symmetricProduct, symmetricSum, map_smul, map_sum]
  congr 1
  apply Finset.sum_congr rfl
  intro σ _
  exact product_phase μ n ω hω t (v ∘ σ)

/-- On every completed bosonic sector, second-quantized phase evolution is
    the actual multiplier by the sum of the one-particle frequencies. -/
theorem realization_secondQuantizationSector_phase (n : ℕ) (ω : α → ℝ)
    (hω : Measurable ω) (t : ℝ) (x : BosonNParticleSpace (Lp ℂ 2 μ) n) :
    realization μ n
      (BoseFockSpace.secondQuantizationSector (Lp ℂ 2 μ) (phaseIsometry μ ω hω t) n x) =
      phaseL2 (totalFrequency n ω) (measurable_totalFrequency n ω hω) t
        (realization μ n x) := by
  have he : (realization μ n).comp
      (BoseFockSpace.secondQuantizationSector (Lp ℂ 2 μ) (phaseIsometry μ ω hω t) n) =
      (phaseL2 (totalFrequency n ω) (measurable_totalFrequency n ω hω) t).comp
        (realization μ n) := by
    apply BoseFockSpace.continuousLinearMap_ext_pureTensor
    intro v
    simp only [ContinuousLinearMap.comp_apply,
      BoseFockSpace.secondQuantizationSector_pureTensor, realization_pureTensor]
    exact symmetricProduct_phase μ n ω hω t v
  exact DFunLike.congr_fun he x

assert_pure_kernel product_phase
assert_pure_kernel realization_secondQuantizationSector_phase

/-- Every positive or negative phase preserves the closed realized sector.
    This is the reducing-range input for restriction of ambient spectral data. -/
theorem phase_mem_range_realization (n : ℕ) (ω : α → ℝ) (hω : Measurable ω)
    (t : ℝ) {f : ProductL2 μ n} (hf : f ∈ Set.range (realization μ n)) :
    phaseL2 (totalFrequency n ω) (measurable_totalFrequency n ω hω) t f ∈
      Set.range (realization μ n) := by
  rcases hf with ⟨x, rfl⟩
  exact ⟨BoseFockSpace.secondQuantizationSector (Lp ℂ 2 μ)
    (phaseIsometry μ ω hω t) n x,
    realization_secondQuantizationSector_phase μ n ω hω t x⟩

assert_pure_kernel phase_mem_range_realization


/-- The empty product has unit norm, including when the one-particle measure
    is infinite or zero. This is the genuine vacuum sector. -/
theorem vacuum_realization_inner :
    inner ℂ
      (realization μ 0 (BoseFockSpace.pureTensor (Lp ℂ 2 μ) 0 Fin.elim0))
      (realization μ 0 (BoseFockSpace.pureTensor (Lp ℂ 2 μ) 0 Fin.elim0)) = 1 := by
  rw [realization_inner, BoseFockSpace.inner_pureTensor]
  simp

/-- A normalized label repeated twice has squared norm two in the repository's
    full-permanent convention; the permutation average would give the wrong norm. -/
theorem two_identical_particles_inner (f : Lp ℂ 2 μ) (hf : ‖f‖ = 1) :
    inner ℂ (symmetricProduct μ 2 (fun _ => f))
      (symmetricProduct μ 2 (fun _ => f)) = 2 := by
  rw [inner_symmetricProduct, BoseFockSpace.inner_pureTensor]
  simp [inner_self_eq_norm_sq_to_K, hf, Fintype.card_perm]

/-- The repeated-label control has a concrete nonzero realization. -/
theorem dirac_two_particle_control :
    let μ₀ := Measure.dirac (0 : ℝ)
    let f := Lp.const 2 μ₀ (1 : ℂ)
    inner ℂ (symmetricProduct μ₀ 2 (fun _ => f))
      (symmetricProduct μ₀ 2 (fun _ => f)) = 2 ∧
      symmetricProduct μ₀ 2 (fun _ => f) ≠ 0 := by
  dsimp only
  have hn : ‖Lp.const 2 (Measure.dirac (0 : ℝ)) (1 : ℂ)‖ = 1 := by
    simp [Lp.norm_const]
  have hi := two_identical_particles_inner (Measure.dirac (0 : ℝ)) _ hn
  refine ⟨hi, ?_⟩
  intro hz
  rw [hz, inner_zero_left] at hi
  norm_num at hi

assert_pure_kernel vacuum_realization_inner
assert_pure_kernel two_identical_particles_inner
assert_pure_kernel dirac_two_particle_control

#print axioms realizationLinearIsometry
#print axioms realization_secondQuantizationSector_phase

end PhysProof.SymmetricL2Realization
