import PhysProof.Physics.QFT.Constructive.WilsonBlockResampling
import Mathlib.MeasureTheory.Function.ConditionalExpectation.Basic

/-!
# The actual heat bath is conditional expectation onto the outside links

The outside sigma algebra is the pullback of the ambient configuration sigma
algebra by the map that replaces the block links with identity. This retains
exactly the measurable information in the outside coordinates. The previously
constructed normalized heat-bath operator is measurable for this sigma algebra
and has the same integral as the input on every outside-measurable event.
Mathlib's uniqueness theorem therefore identifies it almost everywhere with
conditional expectation under the actual Wilson probability, for every real
coupling and every bounded measurable real observable.

A proper displaced plaquette block retains the nonconstant origin observable
and its positive variance. A different proper-block test preserves the actual
positive weighted mean while plain Haar averaging gives zero. These controls
exclude constant-output and unweighted replacements. No bundled transition
kernel, iteration convergence, or infinite-volume result is asserted.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonBlockConditionalExpectation

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs
open LatticeRectangle WilsonPlaquetteGraph WilsonTorusGauge WilsonTorusNondegenerate
open WilsonBlockResampling
open scoped MeasureTheory

variable {N : ℕ} {E : Type*}

/-- A canonical representative of the retained outside configuration. -/
def outsideProjection (B : Finset E) (U : ConfigSpace N E) : ConfigSpace N E :=
  replaceBlock B U 1

/-- Measurable information retained outside the resampled block. -/
@[implicit_reducible] def outsideSigma (B : Finset E) : MeasurableSpace (ConfigSpace N E) :=
  (inferInstance : MeasurableSpace (ConfigSpace N E)).comap (outsideProjection B)

theorem measurable_outsideProjection (B : Finset E) :
    Measurable (outsideProjection (N := N) B) :=
  (measurable_replaceBlock B).comp
    (measurable_id.prodMk
      (measurable_const : Measurable fun _ : ConfigSpace N E => (1 : ConfigSpace N E)))

theorem outsideSigma_le (B : Finset E) :
    outsideSigma (N := N) B ≤ (inferInstance : MeasurableSpace (ConfigSpace N E)) :=
  (measurable_outsideProjection B).comap_le

/-- Retaining every link gives the complete ambient information. -/
theorem outsideSigma_empty : outsideSigma (N := N) (∅ : Finset E) =
    (inferInstance : MeasurableSpace (ConfigSpace N E)) := by
  have hp : outsideProjection (N := N) (∅ : Finset E) = id := by
    funext U
    exact replaceBlock_empty U 1
  simp only [outsideSigma, hp, MeasurableSpace.comap_id]

/-- Resampling every link leaves the trivial sigma algebra. -/
theorem outsideSigma_univ [Fintype E] : outsideSigma (N := N) (Finset.univ : Finset E) = ⊥ := by
  have hp : outsideProjection (N := N) (Finset.univ : Finset E) = fun _ => 1 := by
    funext U
    exact replaceBlock_univ U 1
  simp only [outsideSigma, hp, MeasurableSpace.comap_const]

@[simp] theorem outsideProjection_replace (B : Finset E) (U V : ConfigSpace N E) :
    outsideProjection B (replaceBlock B U V) = outsideProjection B U :=
  replaceBlock_replace B U V 1

/-- Outside events are unchanged by any values inserted into the block. -/
theorem mem_outsideEvent_replace (B : Finset E) {s : Set (ConfigSpace N E)}
    (hs : MeasurableSet[outsideSigma B] s) (U V : ConfigSpace N E) :
    replaceBlock B U V ∈ s ↔ U ∈ s := by
  obtain ⟨t, _ht, rfl⟩ := MeasurableSpace.measurableSet_comap.mp hs
  change outsideProjection B (replaceBlock B U V) ∈ t ↔ outsideProjection B U ∈ t
  rw [outsideProjection_replace]

variable [Fintype E]

/-- The actual operator is measurable using only the outside information. -/
theorem measurable_heatBath_outside (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) :
    Measurable[outsideSigma B] (heatBath P B β F) := by
  have h : Measurable[outsideSigma B]
      (fun U => heatBath P B β F (outsideProjection B U)) :=
    (measurable_heatBath P B β hF).comp (comap_measurable (outsideProjection B))
  simpa only [outsideProjection, heatBath_replace] using h

theorem stronglyMeasurable_heatBath_outside (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) :
    StronglyMeasurable[outsideSigma B] (heatBath P B β F) :=
  (measurable_heatBath_outside P B β hF).stronglyMeasurable

/-- The normalized fiber fixes the indicator of every actual outside event. -/
theorem heatBath_indicator_outside (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {s : Set (ConfigSpace N E)} (hs : MeasurableSet[outsideSigma B] s)
    (U : ConfigSpace N E) :
    heatBath P B β (s.indicator (fun _ => (1 : ℝ))) U = s.indicator (fun _ => 1) U := by
  classical
  letI := fiberLaw_isProbability P B β U
  have hi (V : ConfigSpace N E) :
      s.indicator (fun _ => (1 : ℝ)) (replaceBlock B U V) = s.indicator (fun _ => 1) U := by
    by_cases hU : U ∈ s
    · have hV := (mem_outsideEvent_replace B hs U V).mpr hU
      simp [hU, hV]
    · have hV : replaceBlock B U V ∉ s :=
        fun h => hU ((mem_outsideEvent_replace B hs U V).mp h)
      simp [hU, hV]
  simp only [heatBath, hi]
  simp

/-- Detailed balance with an outside indicator gives the defining conditional moment. -/
theorem setIntegral_heatBath_outside (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ U, |F U| ≤ M) {s : Set (ConfigSpace N E)}
    (hs : MeasurableSet[outsideSigma B] s) :
    (∫ U in s, heatBath P B β F U ∂wilsonGibbs P β) =
      ∫ U in s, F U ∂wilsonGibbs P β := by
  classical
  have hsa : MeasurableSet s := outsideSigma_le B s hs
  let I : ConfigSpace N E → ℝ := s.indicator (fun _ => 1)
  have hI : Measurable I := measurable_const.indicator hsa
  have hIb (U : ConfigSpace N E) : |I U| ≤ 1 := by
    by_cases h : U ∈ s <;> simp [I, h]
  have hc (Q : ConfigSpace N E → ℝ) :
      (∫ U, I U * Q U ∂wilsonGibbs P β) = ∫ U in s, Q U ∂wilsonGibbs P β := by
    rw [← integral_indicator hsa]
    apply integral_congr_ae
    filter_upwards [] with U
    by_cases h : U ∈ s <;> simp [I, h]
  have hd := detailed_balance P B β hI hF zero_le_one hM hIb hbound
  have hfixed (U : ConfigSpace N E) : heatBath P B β I U = I U :=
    heatBath_indicator_outside P B β hs U
  simp_rw [hfixed] at hd
  rw [← hc (heatBath P B β F), ← hc F]
  calc
    _ = ∫ U, F U * I U ∂wilsonGibbs P β := hd
    _ = _ := by simp only [mul_comm]

/-- Identification with Mathlib conditional expectation under the constructed Wilson law. -/
theorem heatBath_ae_eq_condExp (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ U, |F U| ≤ M) :
    heatBath P B β F =ᵐ[wilsonGibbs P β] (wilsonGibbs P β)[F | outsideSigma B] := by
  letI := wilsonGibbs_isProbability (N := N) P β
  have hi : Integrable F (wilsonGibbs P β) :=
    (MemLp.of_bound hF.aestronglyMeasurable M
      (Filter.Eventually.of_forall fun U =>
        by simpa only [Real.norm_eq_abs] using hbound U) :
      MemLp F 1 (wilsonGibbs P β)).integrable le_rfl
  have hK := heatBath_admissible P B β hF hbound
  exact ae_eq_condExp_of_forall_setIntegral_eq (outsideSigma_le B) hi
    (fun _ _ _ => hK.2.2.integrableOn)
    (fun _ hs _ => setIntegral_heatBath_outside P B β hF hM hbound hs)
    (stronglyMeasurable_heatBath_outside P B β hF).aestronglyMeasurable

/-! ## Nonconstant proper-block controls -/

def retainedBlock : Finset (Edge 4 4) := plaqEdges fourDisplacedSquare

/-- A nonempty proper block disjoint from the full origin plaquette support. -/
theorem retainedBlock_proper : retainedBlock.Nonempty ∧ retainedBlock ≠ Finset.univ ∧
    Disjoint (plaqEdges fourOriginSquare) retainedBlock := by
  constructor
  · exact ⟨(fourDisplacedSquare.1, (0 : Fin 4)), by decide⟩
  constructor
  · intro h
    have hn : (fourOriginSquare.1, (0 : Fin 4)) ∉ retainedBlock := by decide
    exact hn (Finset.eq_univ_iff_forall.mp h _)
  · exact four_square_supports_disjoint

theorem origin_dependsOn_retained_outside :
    DependsOn fourOriginObservable (retainedBlock : Set (Edge 4 4))ᶜ := by
  intro U V h
  apply fourOriginObservable_dependsOn
  intro e he
  apply h e
  change e ∉ retainedBlock
  exact Finset.disjoint_left.mp retainedBlock_proper.2.2 he

/-- The actual full-action operator retains an outside observable pointwise. -/
theorem heatBath_retains_origin (β : ℝ) (U : ConfigSpace 2 (Edge 4 4)) :
    heatBath (torusPlaquettes 4 4) retainedBlock β fourOriginObservable U =
      fourOriginObservable U :=
  heatBath_of_dependsOn_compl _ _ _ origin_dependsOn_retained_outside U

/-- Proper-block conditional expectation need not collapse to a constant or lose variance. -/
theorem retained_origin_condExp (β : ℝ) :
    (wilsonGibbs (torusPlaquettes 4 4) β)[fourOriginObservable | outsideSigma retainedBlock]
      =ᵐ[wilsonGibbs (torusPlaquettes 4 4) β] fourOriginObservable ∧
    0 < variance (heatBath (torusPlaquettes 4 4) retainedBlock β fourOriginObservable)
      (wilsonGibbs (torusPlaquettes 4 4) β) := by
  have he : heatBath (torusPlaquettes 4 4) retainedBlock β fourOriginObservable =
      fourOriginObservable := funext (heatBath_retains_origin β)
  constructor
  · have h := heatBath_ae_eq_condExp (torusPlaquettes 4 4) retainedBlock β
      continuous_fourOriginObservable.measurable zero_le_one abs_fourOriginObservable_le_one
    rw [he] at h
    exact h.symm
  · rw [he]
    exact fourOriginObservable_variance_pos β

/-- The conditional mean for the weighted singleton action is strictly positive a.e. -/
theorem proper_condExp_pos {β : ℝ} (hβ : 0 < β) :
    ∀ᵐ U ∂wilsonGibbs properAction β,
      0 < (wilsonGibbs properAction β)[originObservable | outsideSigma properBlock] U := by
  have h := heatBath_ae_eq_condExp properAction properBlock β
    continuous_originObservable.measurable zero_le_one abs_originObservable_le_one
  filter_upwards [h] with U hU
  rw [← hU]
  exact proper_heatBath_pos hβ U

/-- Positive weighted conditional mean and zero plain Haar average are distinct controls. -/
theorem weighted_not_plainHaar {β : ℝ} (hβ : 0 < β) :
    (∀ᵐ U ∂wilsonGibbs properAction β,
      0 < (wilsonGibbs properAction β)[originObservable | outsideSigma properBlock] U) ∧
    (∀ U : ConfigSpace 2 (Edge 2 4),
      (∫ V, originObservable (replaceBlock properBlock U V) ∂configMeasure 2 (Edge 2 4)) = 0) :=
  ⟨proper_condExp_pos hβ, proper_plainHaar_zero⟩

example : 0 < variance (heatBath (torusPlaquettes 4 4) retainedBlock 0 fourOriginObservable)
    (wilsonGibbs (torusPlaquettes 4 4) 0) := (retained_origin_condExp 0).2

example : 0 < variance (heatBath (torusPlaquettes 4 4) retainedBlock (-1) fourOriginObservable)
    (wilsonGibbs (torusPlaquettes 4 4) (-1)) := (retained_origin_condExp (-1)).2

example : ∀ᵐ U ∂wilsonGibbs properAction (1 / 320),
    0 < (wilsonGibbs properAction (1 / 320))[originObservable | outsideSigma properBlock] U :=
  proper_condExp_pos (by norm_num)

#check @outsideSigma_le
#check @measurable_heatBath_outside
#check @setIntegral_heatBath_outside
#check @heatBath_ae_eq_condExp
#check @retained_origin_condExp

assert_no_sorry measurable_heatBath_outside
assert_no_sorry setIntegral_heatBath_outside
assert_no_sorry heatBath_ae_eq_condExp
assert_no_sorry retained_origin_condExp
assert_no_sorry weighted_not_plainHaar
assert_pure_kernel outsideSigma_le
assert_pure_kernel outsideSigma_empty
assert_pure_kernel outsideSigma_univ
assert_pure_kernel outsideProjection_replace
assert_pure_kernel mem_outsideEvent_replace
assert_pure_kernel measurable_heatBath_outside
assert_pure_kernel stronglyMeasurable_heatBath_outside
assert_pure_kernel heatBath_indicator_outside
assert_pure_kernel setIntegral_heatBath_outside
assert_pure_kernel heatBath_ae_eq_condExp
assert_pure_kernel retainedBlock_proper
assert_pure_kernel origin_dependsOn_retained_outside
assert_pure_kernel heatBath_retains_origin
assert_pure_kernel retained_origin_condExp
assert_pure_kernel proper_condExp_pos
assert_pure_kernel weighted_not_plainHaar
#print axioms heatBath_ae_eq_condExp
#print axioms retained_origin_condExp
#print axioms weighted_not_plainHaar

end PhysProof.WilsonBlockConditionalExpectation
