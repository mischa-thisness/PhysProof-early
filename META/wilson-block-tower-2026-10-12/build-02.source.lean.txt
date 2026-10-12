import PhysProof.Physics.QFT.Constructive.WilsonBlockKernel

/-!
# Nested actual Wilson block averages

For nested link blocks `B ⊆ C`, resampling more links retains less outside
information. The actual normalized heat-bath averages obey both tower laws:
averaging `K_C F` over the smaller block does nothing pointwise, while
averaging `K_B F` over the larger block gives `K_C F` almost everywhere under
the actual Wilson law. The latter assertion is for bounded measurable real
observables and holds at every real coupling.

The exact between-scale variance loss is the integral of `(K_B F - K_C F)^2`.
Genuine strict block inclusions can either retain positive variance or lose
it: the full-action origin plaquette survives a disjoint proper block but
becomes constant under whole-block averaging. A nonconstant open-path
control shows why the nesting hypothesis cannot be dropped.

These are identities for averaged observables. Stationary random sample
updates retain the equilibrium law. No arbitrary-block commutation, mixing,
spectral gap, or kernel-valued almost-everywhere identity is asserted.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonBlockTower

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs
open LatticeRectangle WilsonPlaquetteGraph WilsonTorusNondegenerate WilsonOpenPathSelection
open WilsonBlockResampling WilsonBlockConditionalExpectation WilsonBlockL2
open scoped MeasureTheory

variable {N : ℕ} {E : Type*}

/-- Replacing a smaller block leaves the larger block's outside unchanged. -/
theorem outsideProjection_replace_of_subset {B C : Finset E} (hBC : B ⊆ C)
    (U V : ConfigSpace N E) :
    outsideProjection C (replaceBlock B U V) = outsideProjection C U := by
  classical
  funext e
  by_cases he : e ∈ C
  · simp [outsideProjection, replaceBlock, swapBlock, he]
  · have heB : e ∉ B := fun h => he (hBC h)
    simp [outsideProjection, replaceBlock, swapBlock, he, heB]

/-- Retained-coordinate projections compose in the reverse information order. -/
theorem outsideProjection_nested {B C : Finset E} (hBC : B ⊆ C)
    (U : ConfigSpace N E) : outsideProjection C (outsideProjection B U) =
      outsideProjection C U := outsideProjection_replace_of_subset hBC U 1

/-- A larger resampled block has a smaller outside sigma algebra. -/
theorem outsideSigma_antitone {B C : Finset E} (hBC : B ⊆ C) :
    outsideSigma (N := N) C ≤ outsideSigma B := by
  have hm : Measurable[outsideSigma B] (outsideProjection (N := N) C) := by
    have h := (measurable_outsideProjection (N := N) C).comp
      (comap_measurable (outsideProjection (N := N) B))
    simpa only [Function.comp_def, outsideProjection_nested hBC] using h
  exact hm.comap_le

variable [Fintype E]

/-- A larger-block average is pointwise constant along every smaller-block fiber. -/
theorem heatBath_larger_replace (P : Finset (Fin 4 → E × Bool))
    {B C : Finset E} (hBC : B ⊆ C) (β : ℝ) (F : ConfigSpace N E → ℝ)
    (U V : ConfigSpace N E) :
    heatBath P C β F (replaceBlock B U V) = heatBath P C β F U := by
  calc
    _ = heatBath P C β F (outsideProjection C (replaceBlock B U V)) :=
      (heatBath_replace P C β F (replaceBlock B U V) 1).symm
    _ = heatBath P C β F (outsideProjection C U) := by
      rw [outsideProjection_replace_of_subset hBC]
    _ = _ := heatBath_replace P C β F U 1

/-- The smaller block fixes a larger-block average at every input configuration. -/
theorem heatBath_small_large (P : Finset (Fin 4 → E × Bool))
    {B C : Finset E} (hBC : B ⊆ C) (β : ℝ) (F : ConfigSpace N E → ℝ)
    (U : ConfigSpace N E) :
    heatBath P B β (heatBath P C β F) U = heatBath P C β F U := by
  letI := fiberLaw_isProbability P B β U
  change (∫ V, heatBath P C β F (replaceBlock B U V) ∂fiberLaw P B β U) = _
  simp_rw [heatBath_larger_replace P hBC β F]
  simp

/-- The actual conditional-expectation tower in the opposite order, a.e. -/
theorem heatBath_large_small_ae (P : Finset (Fin 4 → E × Bool))
    {B C : Finset E} (hBC : B ⊆ C) (β : ℝ) {F : ConfigSpace N E → ℝ}
    (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M) (hbound : ∀ U, |F U| ≤ M) :
    heatBath P C β (heatBath P B β F) =ᵐ[wilsonGibbs P β] heatBath P C β F := by
  letI := wilsonGibbs_isProbability (N := N) P β
  calc
    _ =ᵐ[wilsonGibbs P β]
        (wilsonGibbs P β)[heatBath P B β F | outsideSigma C] :=
      heatBath_ae_eq_condExp P C β (measurable_heatBath P B β hF) hM
        (abs_heatBath_le P B β hbound)
    _ =ᵐ[wilsonGibbs P β]
        (wilsonGibbs P β)[(wilsonGibbs P β)[F | outsideSigma B] | outsideSigma C] :=
      condExp_congr_ae (heatBath_ae_eq_condExp P B β hF hM hbound)
    _ =ᵐ[wilsonGibbs P β] (wilsonGibbs P β)[F | outsideSigma C] :=
      condExp_condExp_of_le (outsideSigma_antitone hBC) (outsideSigma_le B)
    _ =ᵐ[wilsonGibbs P β] _ := (heatBath_ae_eq_condExp P C β hF hM hbound).symm

/-- The between-scale squared residual has a genuine finite integral. -/
theorem integrable_nested_residual_sq (P : Finset (Fin 4 → E × Bool))
    (B C : Finset E) (β : ℝ) {F : ConfigSpace N E → ℝ}
    (hF : Measurable F) {M : ℝ} (hbound : ∀ U, |F U| ≤ M) :
    Integrable (fun U => (heatBath P B β F U - heatBath P C β F U) ^ 2)
      (wilsonGibbs P β) :=
  ((memLp_two_of_bound P β (measurable_heatBath P B β hF)
    (abs_heatBath_le P B β hbound)).sub
    (memLp_two_of_bound P β (measurable_heatBath P C β hF)
      (abs_heatBath_le P C β hbound))).integrable_sq

/-- Exact variance budget between two nested actual block averages. -/
theorem variance_nested_decomposition (P : Finset (Fin 4 → E × Bool))
    {B C : Finset E} (hBC : B ⊆ C) (β : ℝ) {F : ConfigSpace N E → ℝ}
    (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M) (hbound : ∀ U, |F U| ≤ M) :
    variance (heatBath P B β F) (wilsonGibbs P β) =
      variance (heatBath P C β F) (wilsonGibbs P β) +
        ∫ U, (heatBath P B β F U - heatBath P C β F U) ^ 2 ∂wilsonGibbs P β := by
  have ha := heatBath_large_small_ae P hBC β hF hM hbound
  have hv := variance_decomposition P C β (measurable_heatBath P B β hF) hM
    (abs_heatBath_le P B β hbound)
  have hi : (∫ U, (heatBath P B β F U - heatBath P C β (heatBath P B β F) U) ^ 2
      ∂wilsonGibbs P β) =
      ∫ U, (heatBath P B β F U - heatBath P C β F U) ^ 2 ∂wilsonGibbs P β := by
    apply integral_congr_ae
    filter_upwards [ha] with U hU
    rw [hU]
  rw [variance_congr ha, hi] at hv
  exact hv

/-- Resampling a larger nested block cannot increase variance of the average. -/
theorem variance_nested_le (P : Finset (Fin 4 → E × Bool))
    {B C : Finset E} (hBC : B ⊆ C) (β : ℝ) {F : ConfigSpace N E → ℝ}
    (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M) (hbound : ∀ U, |F U| ≤ M) :
    variance (heatBath P C β F) (wilsonGibbs P β) ≤
      variance (heatBath P B β F) (wilsonGibbs P β) := by
  rw [variance_nested_decomposition P hBC β hF hM hbound]
  exact le_add_of_nonneg_right (integral_nonneg fun _ => sq_nonneg _)

/-- Equality holds precisely when the two actual averages agree almost everywhere. -/
theorem variance_nested_eq_iff (P : Finset (Fin 4 → E × Bool))
    {B C : Finset E} (hBC : B ⊆ C) (β : ℝ) {F : ConfigSpace N E → ℝ}
    (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M) (hbound : ∀ U, |F U| ≤ M) :
    variance (heatBath P C β F) (wilsonGibbs P β) =
      variance (heatBath P B β F) (wilsonGibbs P β) ↔
      heatBath P B β F =ᵐ[wilsonGibbs P β] heatBath P C β F := by
  constructor
  · intro hv
    have hz : (∫ U, (heatBath P B β F U - heatBath P C β F U) ^ 2
        ∂wilsonGibbs P β) = 0 := by
      linarith [variance_nested_decomposition P hBC β hF hM hbound]
    have ha := (integral_eq_zero_iff_of_nonneg (fun U => sq_nonneg
      (heatBath P B β F U - heatBath P C β F U))
      (integrable_nested_residual_sq P B C β hF hbound)).mp hz
    filter_upwards [ha] with U hU
    simpa only [Pi.zero_apply, sq_eq_zero_iff, sub_eq_zero] using hU
  · intro h
    exact variance_congr h.symm

/-! ## Genuine endpoint, saturation and strict-loss controls -/

/-- Whole-block averaging after any smaller-block average gives the Gibbs mean a.e. -/
theorem heatBath_univ_after (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ}
    (hM : 0 ≤ M) (hbound : ∀ U, |F U| ≤ M) :
    heatBath P Finset.univ β (heatBath P B β F) =ᵐ[wilsonGibbs P β]
      (fun _ => ∫ U, F U ∂wilsonGibbs P β) := by
  exact (heatBath_large_small_ae P (Finset.subset_univ B) β hF hM hbound).trans
    (Filter.Eventually.of_forall fun U => heatBath_univ P β F U)

/-- Strictly adding a disjoint proper block can retain the same positive variance. -/
theorem proper_nested_saturation (β : ℝ) :
    retainedBlock.Nonempty ∧ retainedBlock ≠ Finset.univ ∧
    variance (heatBath (torusPlaquettes 4 4) ∅ β fourOriginObservable)
      (wilsonGibbs (torusPlaquettes 4 4) β) =
      variance (heatBath (torusPlaquettes 4 4) retainedBlock β fourOriginObservable)
        (wilsonGibbs (torusPlaquettes 4 4) β) ∧
    0 < variance (heatBath (torusPlaquettes 4 4) retainedBlock β fourOriginObservable)
      (wilsonGibbs (torusPlaquettes 4 4) β) := by
  refine ⟨retainedBlock_proper.1, retainedBlock_proper.2.1, ?_,
    (proper_block_retains_variance β).2⟩
  rw [variance_heatBath_empty, (proper_block_retains_variance β).1]

/-- Enlarging that proper block to the whole lattice strictly loses variance. -/
theorem proper_to_full_strict_loss (β : ℝ) :
    variance (heatBath (torusPlaquettes 4 4) Finset.univ β fourOriginObservable)
      (wilsonGibbs (torusPlaquettes 4 4) β) <
      variance (heatBath (torusPlaquettes 4 4) retainedBlock β fourOriginObservable)
        (wilsonGibbs (torusPlaquettes 4 4) β) := by
  rw [variance_heatBath_univ]
  exact (proper_block_retains_variance β).2

/-- Reversing the inclusion invalidates the tower, witnessed by actual open-path fluctuations. -/
theorem univ_empty_tower_fails :
    ¬ (heatBath (torusPlaquettes 4 4) ∅ (1 / 320)
        (heatBath (torusPlaquettes 4 4) Finset.univ (1 / 320)
          (loopObservable (N := 2) controlPath)) =ᵐ[
            wilsonGibbs (torusPlaquettes 4 4) (1 / 320)]
        heatBath (torusPlaquettes 4 4) ∅ (1 / 320)
          (loopObservable (N := 2) controlPath)) := by
  intro h
  have ha : heatBath (torusPlaquettes 4 4) Finset.univ (1 / 320)
      (loopObservable (N := 2) controlPath) =ᵐ[
        wilsonGibbs (torusPlaquettes 4 4) (1 / 320)] loopObservable controlPath := by
    filter_upwards [h] with U hU
    simpa only [heatBath_empty] using hU
  have hv := variance_congr ha
  rw [variance_heatBath_univ] at hv
  exact (ne_of_gt killed_openPath_variance.1) hv.symm

example (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (F : ConfigSpace N E → ℝ) (U : ConfigSpace N E) :
    heatBath P B β (heatBath P B β F) U = heatBath P B β F U :=
  heatBath_small_large P (Finset.Subset.refl B) β F U

example (P : Finset (Fin 4 → E × Bool)) (C : Finset E) (β : ℝ)
    (F : ConfigSpace N E → ℝ) (U : ConfigSpace N E) :
    heatBath P ∅ β (heatBath P C β F) U = heatBath P C β F U :=
  heatBath_small_large P (Finset.empty_subset C) β F U

example : variance (heatBath (torusPlaquettes 4 4) Finset.univ (-1) fourOriginObservable)
    (wilsonGibbs (torusPlaquettes 4 4) (-1)) <
    variance (heatBath (torusPlaquettes 4 4) retainedBlock (-1) fourOriginObservable)
      (wilsonGibbs (torusPlaquettes 4 4) (-1)) := proper_to_full_strict_loss (-1)

#check @outsideSigma_antitone
#check @heatBath_small_large
#check @heatBath_large_small_ae
#check @variance_nested_decomposition
#check @variance_nested_eq_iff
#check univ_empty_tower_fails

assert_no_sorry heatBath_small_large
assert_no_sorry heatBath_large_small_ae
assert_no_sorry variance_nested_decomposition
assert_no_sorry variance_nested_eq_iff
assert_no_sorry proper_to_full_strict_loss
assert_no_sorry univ_empty_tower_fails
assert_pure_kernel outsideProjection_replace_of_subset
assert_pure_kernel outsideProjection_nested
assert_pure_kernel outsideSigma_antitone
assert_pure_kernel heatBath_larger_replace
assert_pure_kernel heatBath_small_large
assert_pure_kernel heatBath_large_small_ae
assert_pure_kernel integrable_nested_residual_sq
assert_pure_kernel variance_nested_decomposition
assert_pure_kernel variance_nested_le
assert_pure_kernel variance_nested_eq_iff
assert_pure_kernel heatBath_univ_after
assert_pure_kernel proper_nested_saturation
assert_pure_kernel proper_to_full_strict_loss
assert_pure_kernel univ_empty_tower_fails
#print axioms heatBath_large_small_ae
#print axioms variance_nested_decomposition
#print axioms univ_empty_tower_fails

end PhysProof.WilsonBlockTower
