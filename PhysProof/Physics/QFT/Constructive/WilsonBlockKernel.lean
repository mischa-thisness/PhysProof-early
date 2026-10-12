import PhysProof.Physics.QFT.Constructive.WilsonBlockL2
import Mathlib.Probability.Kernel.WithDensity
import Mathlib.Probability.Kernel.Composition.Prod
import Mathlib.Probability.Kernel.Composition.MeasureCompProd
import Mathlib.Probability.Kernel.Invariance

/-!
# The actual finite-volume Wilson block Markov kernel

A jointly measurable normalized density constructs the auxiliary law on fresh
Haar configurations. Its product with the input identity kernel is then mapped
through actual block replacement. Explicit measurable application formulas
identify both constructions before asserting the Markov property; neither
withDensity nor map can use its nonmeasurable zero fallback.

The output law retains the outside information exactly, as a Dirac pushforward
under outsideProjection. Its integral is the previously constructed heat bath,
with genuine integrability for bounded measurable observables. Indicator tests
of detailed balance prove reversibility and invariance of the actual Wilson
law, for every real coupling. The stationary two-point law is symmetric.

Empty, full and zero-coupling kernels are identified exactly. A proper
full-action block retains a nonconstant observable, whereas the separate
singleton-action weighted-positive/Haar-zero test detects incorrect weighting.
Averaged observables and randomly updated configurations remain distinct. No
mixing, convergence, spectral gap, continuum or arbitrary-block commutation
claim is made.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonBlockKernel

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs
open LatticeRectangle WilsonPlaquetteGraph WilsonTorusGauge WilsonTorusNondegenerate
open WilsonOpenPathSelection WilsonBlockResampling WilsonBlockConditionalExpectation WilsonBlockL2
open scoped MeasureTheory ProbabilityTheory ENNReal

variable {N : ℕ} {E : Type*} [Fintype E]

def normalizedDensity (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (U V : ConfigSpace N E) : ℝ≥0∞ :=
  (ENNReal.ofReal (fiberZ P B β U))⁻¹ *
    ENNReal.ofReal (weight P β (replaceBlock B U V))

/-- Joint measurability rules out the density-kernel fallback. -/
theorem measurable_normalizedDensity (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) : Measurable (Function.uncurry (normalizedDensity (N := N) P B β)) :=
  ((ENNReal.measurable_ofReal.comp ((measurable_fiberZ P B β).comp measurable_fst)).inv).mul
    (ENNReal.measurable_ofReal.comp
      ((continuous_weight P β).measurable.comp (measurable_replaceBlock B)))

/-- This auxiliary kernel samples fresh configurations before replacement. -/
def fiberKernel (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ) :
    Kernel (ConfigSpace N E) (ConfigSpace N E) :=
  (Kernel.const (ConfigSpace N E) (configMeasure N E)).withDensity (normalizedDensity P B β)

/-- The measurable density gives exactly the already normalized Gibbs fiber. -/
theorem fiberKernel_apply (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (U : ConfigSpace N E) : fiberKernel P B β U = fiberLaw P B β U := by
  rw [fiberKernel, Kernel.withDensity_apply _ (measurable_normalizedDensity P B β),
    Kernel.const_apply]
  change (configMeasure N E).withDensity
    ((ENNReal.ofReal (fiberZ P B β U))⁻¹ •
      fun V => ENNReal.ofReal (weight P β (replaceBlock B U V))) = _
  have hd : Measurable (fun V : ConfigSpace N E =>
      ENNReal.ofReal (weight P β (replaceBlock B U V))) :=
    ENNReal.measurable_ofReal.comp ((continuous_weight P β).measurable.comp
      ((measurable_replaceBlock B).comp
        ((measurable_const : Measurable fun _ : ConfigSpace N E => U).prodMk measurable_id)))
  rw [withDensity_smul _ hd]
  rfl

instance fiberKernel_isMarkov (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ) :
    IsMarkovKernel (fiberKernel (N := N) P B β) :=
  ⟨fun U => by rw [fiberKernel_apply]; exact fiberLaw_isProbability P B β U⟩

/-- The explicit density integrates to one, at every boundary configuration. -/
theorem lintegral_normalizedDensity (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) (U : ConfigSpace N E) :
    (∫⁻ V, normalizedDensity P B β U V ∂configMeasure N E) = 1 := by
  have h : fiberKernel P B β U Set.univ = 1 := measure_univ
  rw [fiberKernel, Kernel.withDensity_apply' _ (measurable_normalizedDensity P B β),
    Kernel.const_apply, Measure.restrict_univ] at h
  exact h

/-- The output is the replaced configuration, not the fresh auxiliary configuration. -/
def blockKernel (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ) :
    Kernel (ConfigSpace N E) (ConfigSpace N E) :=
  (Kernel.id ×ₖ fiberKernel P B β).map
    (fun W : ConfigSpace N E × ConfigSpace N E => replaceBlock B W.1 W.2)

omit [Fintype E] in
theorem measurable_replaceBlock_fixed (B : Finset E) (U : ConfigSpace N E) :
    Measurable (replaceBlock B U) :=
  (measurable_replaceBlock B).comp
    ((measurable_const : Measurable fun _ : ConfigSpace N E => U).prodMk measurable_id)

/-- Exact application formula also rules out the map kernel's zero fallback. -/
theorem blockKernel_apply (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (U : ConfigSpace N E) :
    blockKernel P B β U = (fiberLaw P B β U).map (replaceBlock B U) := by
  apply Measure.ext
  intro s hs
  rw [blockKernel, Kernel.map_apply' _ (measurable_replaceBlock B) U hs,
    Kernel.id_prod_apply' _ U (hs.preimage (measurable_replaceBlock B)), fiberKernel_apply,
    Measure.map_apply (measurable_replaceBlock_fixed B U) hs]
  rfl

instance blockKernel_isMarkov (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ) :
    IsMarkovKernel (blockKernel (N := N) P B β) :=
  Kernel.IsMarkovKernel.map _ (measurable_replaceBlock B)

/-- All retained outside information is fixed, for each input configuration. -/
theorem blockKernel_map_outside (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (U : ConfigSpace N E) :
    (blockKernel P B β U).map (outsideProjection B) = Measure.dirac (outsideProjection B U) := by
  letI := fiberLaw_isProbability P B β U
  rw [blockKernel_apply,
    Measure.map_map (measurable_outsideProjection B) (measurable_replaceBlock_fixed B U)]
  simp only [Function.comp_def, outsideProjection_replace]
  simp

/-- Measurable output integrals agree with the existing heat-bath operator. -/
theorem integral_blockKernel (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F : ConfigSpace N E → ℝ} (hF : Measurable F) (U : ConfigSpace N E) :
    (∫ W, F W ∂blockKernel P B β U) = heatBath P B β F U := by
  rw [blockKernel_apply, integral_map (measurable_replaceBlock_fixed B U).aemeasurable
    hF.aestronglyMeasurable]
  rfl

/-- Bounded observables have genuine finite output integrals. -/
theorem integrable_blockKernel (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hbound : ∀ W, |F W| ≤ M)
    (U : ConfigSpace N E) : Integrable F (blockKernel P B β U) :=
  (MemLp.of_bound hF.aestronglyMeasurable M
    (Filter.Eventually.of_forall fun W => by simpa only [Real.norm_eq_abs] using hbound W) :
      MemLp F 1 (blockKernel P B β U)).integrable le_rfl

/-- Observable-level agreement is accompanied by genuine bounded integrability. -/
theorem bounded_integral_blockKernel (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hbound : ∀ W, |F W| ≤ M)
    (U : ConfigSpace N E) : Integrable F (blockKernel P B β U) ∧
      (∫ W, F W ∂blockKernel P B β U) = heatBath P B β F U :=
  ⟨integrable_blockKernel P B β hF hbound U, integral_blockKernel P B β hF U⟩

/-- An indicator's conditional mean is precisely the output event probability. -/
theorem ofReal_heatBath_indicator (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {s : Set (ConfigSpace N E)} (hs : MeasurableSet s) (U : ConfigSpace N E) :
    ENNReal.ofReal (heatBath P B β (s.indicator (fun _ => 1)) U) = blockKernel P B β U s := by
  rw [← integral_blockKernel P B β (measurable_const.indicator hs) U]
  change ENNReal.ofReal (∫ W, s.indicator 1 W ∂blockKernel P B β U) = _
  rw [integral_indicator_one hs, measureReal_def, ENNReal.ofReal_toReal (measure_ne_top _ _)]

/-- Real detailed-balance tests transport to genuine event-flow lower integrals. -/
theorem ofReal_indicator_flow (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {A D : Set (ConfigSpace N E)} (hA : MeasurableSet A) (hD : MeasurableSet D) :
    ENNReal.ofReal (∫ U, A.indicator (fun _ => (1 : ℝ)) U *
      heatBath P B β (D.indicator (fun _ => 1)) U ∂wilsonGibbs P β) =
      ∫⁻ U in A, blockKernel P B β U D ∂wilsonGibbs P β := by
  classical
  have hIA : Measurable (A.indicator (fun _ => (1 : ℝ))) := measurable_const.indicator hA
  have hID : Measurable (D.indicator (fun _ => (1 : ℝ))) := measurable_const.indicator hD
  have hAb (U : ConfigSpace N E) : |A.indicator (fun _ => (1 : ℝ)) U| ≤ 1 := by
    by_cases h : U ∈ A <;> simp [h]
  have hDb (U : ConfigSpace N E) : |D.indicator (fun _ => (1 : ℝ)) U| ≤ 1 := by
    by_cases h : U ∈ D <;> simp [h]
  have hi : Integrable (fun U => A.indicator (fun _ => (1 : ℝ)) U *
      heatBath P B β (D.indicator (fun _ => 1)) U) (wilsonGibbs P β) :=
    (memLp_two_of_bound P β hIA hAb).integrable_mul
      (memLp_two_of_bound P β (measurable_heatBath P B β hID)
        (abs_heatBath_le P B β hDb))
  have hn : ∀ U : ConfigSpace N E, 0 ≤ A.indicator (fun _ => (1 : ℝ)) U *
      heatBath P B β (D.indicator (fun _ => 1)) U := by
    intro U
    apply mul_nonneg
    · by_cases h : U ∈ A <;> simp [h]
    · apply heatBath_nonneg
      intro W
      by_cases h : W ∈ D <;> simp [h]
  rw [ofReal_integral_eq_lintegral_ofReal hi (Filter.Eventually.of_forall hn),
    ← lintegral_indicator hA]
  apply lintegral_congr_ae
  filter_upwards [] with U
  by_cases h : U ∈ A
  · simp only [Set.indicator_of_mem h, one_mul]
    exact ofReal_heatBath_indicator P B β hD U
  · simp [h]

/-- The actual output kernel satisfies event-flow detailed balance for every real coupling. -/
theorem blockKernel_reversible (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ) :
    Kernel.IsReversible (blockKernel (N := N) P B β) (wilsonGibbs P β) := by
  intro A D hA hD
  have hAb (U : ConfigSpace N E) : |A.indicator (fun _ => (1 : ℝ)) U| ≤ 1 := by
    classical
    by_cases h : U ∈ A <;> simp [h]
  have hDb (U : ConfigSpace N E) : |D.indicator (fun _ => (1 : ℝ)) U| ≤ 1 := by
    classical
    by_cases h : U ∈ D <;> simp [h]
  rw [← ofReal_indicator_flow P B β hA hD, ← ofReal_indicator_flow P B β hD hA]
  exact congrArg ENNReal.ofReal (detailed_balance P B β
    (measurable_const.indicator hA) (measurable_const.indicator hD)
    zero_le_one zero_le_one hAb hDb)

/-- Random block replacement preserves the actual Wilson probability law. -/
theorem blockKernel_invariant (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ) :
    Kernel.Invariant (blockKernel (N := N) P B β) (wilsonGibbs P β) :=
  (blockKernel_reversible P B β).invariant

/-- The stationary input/output pair law is symmetric under exchanging its coordinates. -/
theorem blockKernel_pair_swap (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ) :
    ((wilsonGibbs P β) ⊗ₘ blockKernel (N := N) P B β).map Prod.swap =
      (wilsonGibbs P β) ⊗ₘ blockKernel P B β := by
  letI := wilsonGibbs_isProbability (N := N) P β
  apply Measure.ext_prod
  intro A D hA hD
  rw [Measure.map_apply measurable_swap (hA.prod hD)]
  have hs : Prod.swap ⁻¹' (A ×ˢ D) = D ×ˢ A := by ext W; simp [and_comm]
  rw [hs, Measure.compProd_apply_prod hD hA, Measure.compProd_apply_prod hA hD]
  exact blockKernel_reversible P B β hD hA

/-! ## Exact endpoint kernels and actual observables -/

theorem blockKernel_empty (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    blockKernel (N := N) P ∅ β = Kernel.id := by
  apply Kernel.ext
  intro U
  letI := fiberLaw_isProbability P ∅ β U
  rw [blockKernel_apply, Kernel.id_apply]
  have h : replaceBlock (∅ : Finset E) U = fun _ => U := funext (replaceBlock_empty U)
  rw [h]
  simp

theorem blockKernel_univ (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    blockKernel (N := N) P Finset.univ β = Kernel.const (ConfigSpace N E) (wilsonGibbs P β) := by
  apply Kernel.ext
  intro U
  have ha : fiberAction P Finset.univ U = wilsonGibbsAction P := by
    funext V
    simp only [fiberAction, replaceBlock_univ]
  have hr : replaceBlock (Finset.univ : Finset E) U = id := funext (replaceBlock_univ U)
  rw [blockKernel_apply, hr, Measure.map_id, Kernel.const_apply]
  simp only [fiberLaw, ha]
  rfl

/-- At zero coupling the output is exactly Haar replacement on the chosen block. -/
theorem blockKernel_zero (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (U : ConfigSpace N E) :
    blockKernel P B 0 U = (configMeasure N E).map (replaceBlock B U) := by
  rw [blockKernel_apply, fiberLaw, gibbsMeasure_zero]

/-- The full kernel samples Wilson configurations even when the open-path mean is zero. -/
theorem whole_kernel_openPath :
    blockKernel (N := 2) (torusPlaquettes 4 4) Finset.univ (1 / 320) =
      Kernel.const (ConfigSpace 2 (Edge 4 4)) (wilsonGibbs (torusPlaquettes 4 4) (1 / 320)) ∧
    (∀ U : ConfigSpace 2 (Edge 4 4), ∫ W, loopObservable controlPath W
      ∂blockKernel (torusPlaquettes 4 4) Finset.univ (1 / 320) U = 0) ∧
    0 < variance (loopObservable (N := 2) controlPath)
      (wilsonGibbs (torusPlaquettes 4 4) (1 / 320)) := by
  refine ⟨blockKernel_univ _ _, ?_, control_openPath.2.1⟩
  intro U
  rw [integral_blockKernel _ _ _ (continuous_loopObservable _).measurable]
  exact (whole_block_openPath U).1

/-- A proper full-action block retains the origin observable and its genuine variance. -/
theorem proper_fullAction_retains (β : ℝ) :
    (∀ U : ConfigSpace 2 (Edge 4 4),
      (∫ W, fourOriginObservable W ∂blockKernel (torusPlaquettes 4 4) retainedBlock β U) =
        fourOriginObservable U) ∧
    0 < variance fourOriginObservable (wilsonGibbs (torusPlaquettes 4 4) β) := by
  refine ⟨?_, fourOriginObservable_variance_pos β⟩
  intro U
  rw [integral_blockKernel _ _ _ continuous_fourOriginObservable.measurable,
    heatBath_retains_origin]

/-- A separate sparse-action kernel has positive weighted mean, unlike plain Haar replacement. -/
theorem sparse_weighted_not_Haar {β : ℝ} (hβ : 0 < β) (U : ConfigSpace 2 (Edge 2 4)) :
    0 < (∫ W, originObservable W ∂blockKernel properAction properBlock β U) ∧
    (∫ V, originObservable (replaceBlock properBlock U V) ∂configMeasure 2 (Edge 2 4)) = 0 := by
  rw [integral_blockKernel _ _ _ continuous_originObservable.measurable]
  exact ⟨proper_heatBath_pos hβ U, proper_plainHaar_zero U⟩

example (U : ConfigSpace 2 (Edge 2 4)) :
    0 < (∫ W, originObservable W ∂blockKernel properAction properBlock (1 / 320) U) :=
  (sparse_weighted_not_Haar (by norm_num) U).1

example : Kernel.Invariant (blockKernel (N := 2) (torusPlaquettes 4 4) retainedBlock (-1))
    (wilsonGibbs (torusPlaquettes 4 4) (-1)) := blockKernel_invariant _ _ _

#check @measurable_normalizedDensity
#check @blockKernel_apply
#check @blockKernel_map_outside
#check @bounded_integral_blockKernel
#check @blockKernel_reversible
#check @blockKernel_invariant
#check @blockKernel_pair_swap

assert_no_sorry fiberKernel_apply
assert_no_sorry blockKernel_apply
assert_no_sorry bounded_integral_blockKernel
assert_no_sorry blockKernel_reversible
assert_no_sorry blockKernel_invariant
assert_no_sorry blockKernel_pair_swap
assert_no_sorry proper_fullAction_retains
assert_no_sorry sparse_weighted_not_Haar
assert_pure_kernel measurable_normalizedDensity
assert_pure_kernel fiberKernel_apply
assert_pure_kernel fiberKernel_isMarkov
assert_pure_kernel lintegral_normalizedDensity
assert_pure_kernel blockKernel_apply
assert_pure_kernel blockKernel_isMarkov
assert_pure_kernel blockKernel_map_outside
assert_pure_kernel integral_blockKernel
assert_pure_kernel integrable_blockKernel
assert_pure_kernel bounded_integral_blockKernel
assert_pure_kernel ofReal_heatBath_indicator
assert_pure_kernel ofReal_indicator_flow
assert_pure_kernel blockKernel_reversible
assert_pure_kernel blockKernel_invariant
assert_pure_kernel blockKernel_pair_swap
assert_pure_kernel blockKernel_empty
assert_pure_kernel blockKernel_univ
assert_pure_kernel blockKernel_zero
assert_pure_kernel whole_kernel_openPath
assert_pure_kernel proper_fullAction_retains
assert_pure_kernel sparse_weighted_not_Haar
#print axioms blockKernel_apply
#print axioms blockKernel_map_outside
#print axioms blockKernel_reversible
#print axioms blockKernel_invariant
#print axioms blockKernel_pair_swap

end PhysProof.WilsonBlockKernel
