import PhysProof.Physics.QFT.Constructive.WilsonLinkInteraction
import PhysProof.Physics.QFT.Constructive.WilsonPositivePairing

/-!
# Positivity of the actual Wilson law in doubled link coordinates

The doubled coordinates push forward to the original Wilson measure. Their
full density factors into two identical half weights and the proved positive
crossing kernel. This discharges scalar positivity, then matrix positivity and
Cauchy–Schwarz, for nonnegative coupling. The normalization is the original
Wilson partition function throughout.
-/

set_option autoImplicit false
set_option maxRecDepth 10000
noncomputable section
namespace PhysProof.WilsonLinkReflectionPositivity

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTorusReflection WilsonLinkReflection WilsonLinkHaar
open WilsonLinkAction WilsonLinkInteraction
open scoped ENNReal

variable {N : ℕ}

/-- The actual normalized Wilson density pulled back to doubled Haar coordinates. -/
def doubledWeight (ν : Fin 4) (β : ℝ) (p : HalfConfig N ν × HalfConfig N ν) : ℝ :=
  (partitionZ (configMeasure N (Edge 4 4)) (wilsonGibbsAction (torusPlaquettes 4 4)) β)⁻¹ *
    Real.exp (-β * wilsonGibbsAction (torusPlaquettes 4 4) (glue ν p.1 p.2))

theorem continuous_doubledWeight (ν : Fin 4) (β : ℝ) :
    Continuous (doubledWeight (N := N) ν β) := by
  let C : ℝ := (partitionZ (configMeasure N (Edge 4 4))
    (wilsonGibbsAction (torusPlaquettes 4 4)) β)⁻¹
  have hR : Continuous (fun r : ℝ => C * Real.exp (-β * r)) := by fun_prop
  have hD := hR.comp (continuous_wilsonGibbsAction (N := N) (torusPlaquettes 4 4))
  exact hD.comp (continuous_glue (N := N) ν)

theorem boundedMeasurable_doubledWeight (ν : Fin 4) (β : ℝ) :
    WilsonPositivePairing.BoundedMeasurable (doubledWeight (N := N) ν β) := by
  obtain ⟨M, _, hM⟩ := exists_abs_le _ (continuous_doubledWeight (N := N) ν β)
  exact ⟨(continuous_doubledWeight ν β).measurable, ⟨M, hM⟩⟩

/-- Reflection exchanges the two half configurations and preserves the full action. -/
theorem doubledWeight_symm (ν : Fin 4) (β : ℝ) (X Y : HalfConfig N ν) :
    doubledWeight ν β (X, Y) = doubledWeight ν β (Y, X) := by
  have h : wilsonGibbsAction (torusPlaquettes 4 4) (glue ν Y X) =
      wilsonGibbsAction (torusPlaquettes 4 4) (glue ν X Y) := by
    rw [← linkReflectConfig_glue, linkReflectConfig_eq_comp, Function.comp_apply,
      wilsonGibbsAction_reflectConfig, wilsonGibbsAction_spatialConfig]
  simp only [doubledWeight, h]

/-- Density-weighted doubled Haar integration recovers each actual Wilson
expectation. The reconstruction need not be injective. -/
theorem integral_doubledWeight (ν : Fin 4) (β : ℝ)
    (F : ConfigSpace N (Edge 4 4) → ℝ) (hF : Measurable F) :
    (∫ p, doubledWeight ν β p * F (glue ν p.1 p.2)
      ∂(halfMeasure N ν).prod (halfMeasure N ν)) =
        ∫ U, F U ∂wilsonGibbs (torusPlaquettes 4 4) β := by
  simp only [doubledWeight, mul_assoc]
  rw [integral_const_mul]
  exact (integral_wilsonGibbs_glue_density ν β F hF).symm

/-- The normalized doubled weight integrates to one under its actual Haar law. -/
theorem integral_doubledWeight_one (ν : Fin 4) (β : ℝ) :
    (∫ p, doubledWeight (N := N) ν β p
      ∂(halfMeasure N ν).prod (halfMeasure N ν)) = 1 := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes 4 4) β
  simpa using integral_doubledWeight (N := N) ν β (fun _ => 1) measurable_const

/-- Scalar positivity is proved for the full interacting Wilson density in
doubled coordinates. The only coupling premise is nonnegativity. -/
theorem actual_scalar_positive (ν : Fin 4) {β : ℝ} (hβ : 0 ≤ β) :
    WilsonPositivePairing.ScalarPositive (halfMeasure N ν) (doubledWeight ν β) := by
  intro F hF
  let f : HalfConfig N ν → ℝ := fun X => Real.exp (-β * halfAction ν X) * F X
  have hfm : Measurable f :=
    (((continuous_halfAction (N := N) ν).measurable.const_mul (-β)).exp).mul hF.1
  obtain ⟨D, _, hD⟩ := exists_abs_le (halfAction (N := N) ν) (continuous_halfAction ν)
  obtain ⟨M, hM⟩ := hF.2
  have hfb : ∃ B, ∀ X, |f X| ≤ B := by
    refine ⟨Real.exp (|β| * D) * |M|, fun X => ?_⟩
    dsimp only [f]
    rw [abs_mul, abs_of_pos (Real.exp_pos _)]
    apply mul_le_mul _ ((hM X).trans (le_abs_self M)) (abs_nonneg _) (le_of_lt (Real.exp_pos _))
    apply Real.exp_le_exp.mpr
    calc
      -β * halfAction ν X ≤ |-β * halfAction ν X| := le_abs_self _
      _ = |β| * |halfAction ν X| := by rw [abs_mul, abs_neg]
      _ ≤ |β| * D := mul_le_mul_of_nonneg_left (hD X) (abs_nonneg _)
  let C : ℝ :=
    (partitionZ (configMeasure N (Edge 4 4)) (wilsonGibbsAction (torusPlaquettes 4 4)) β)⁻¹ *
    Real.exp (-β * (Fintype.card (CrossingPlaquette ν) : ℝ))
  have hC : 0 ≤ C :=
    mul_nonneg (inv_nonneg.mpr (le_of_lt (wilsonPartitionZ_pos _ _))) (le_of_lt (Real.exp_pos _))
  have hid (p : HalfConfig N ν × HalfConfig N ν) :
      doubledWeight ν β p * F p.1 * F p.2 =
        C * (f p.1 * f p.2 * Real.exp (β * ∑ q : CrossingPlaquette ν,
          normalizedTrace (crossingFeature ν q p.1 * (crossingFeature ν q p.2)⁻¹))) := by
    dsimp only [doubledWeight, C, f]
    rw [wilsonAction_glue]
    rw [show -β * ((Fintype.card (CrossingPlaquette ν) : ℝ) +
          halfAction ν p.1 + halfAction ν p.2 -
          ∑ q : CrossingPlaquette ν,
            normalizedTrace (crossingFeature ν q p.1 * (crossingFeature ν q p.2)⁻¹)) =
        -β * (Fintype.card (CrossingPlaquette ν) : ℝ) +
          (-β * halfAction ν p.1) + (-β * halfAction ν p.2) +
          β * ∑ q : CrossingPlaquette ν,
            normalizedTrace (crossingFeature ν q p.1 * (crossingFeature ν q p.2)⁻¹) by ring]
    simp only [Real.exp_add]
    ring
  unfold WilsonPositivePairing.scalarPairing
  simp_rw [hid]
  rw [integral_const_mul]
  exact mul_nonneg hC
    (WilsonPositiveKernel.integral_exp_sum_normalizedTrace_nonneg
      (halfMeasure N ν) hfm hfb (crossingFeature ν)
      (fun q => (continuous_crossingFeature ν q).measurable) hβ)

/-- Matrix pairing under the original normalized Wilson density, expressed
in independent half coordinates. -/
def matrixPairing (ν : Fin 4) (β : ℝ)
    (F G : HalfConfig N ν → GaugeGroup N) : ℝ :=
  WilsonPositivePairing.matrixPairing (halfMeasure N ν) (doubledWeight ν β) F G

/-- Actual matrix self-pairings are nonnegative, with scalar positivity discharged. -/
theorem actual_matrix_self_nonneg (ν : Fin 4) {β : ℝ} (hβ : 0 ≤ β)
    (F : HalfConfig N ν → GaugeGroup N) (hF : Measurable F) :
    0 ≤ matrixPairing ν β F F :=
  WilsonPositivePairing.matrixPairing_self_nonneg (halfMeasure N ν)
    (boundedMeasurable_doubledWeight ν β) (actual_scalar_positive ν hβ) F hF

/-- Actual matrix Cauchy–Schwarz, without an assumed reflection-positivity premise. -/
theorem actual_matrix_sq_le (ν : Fin 4) {β : ℝ} (hβ : 0 ≤ β)
    (F G : HalfConfig N ν → GaugeGroup N) (hF : Measurable F) (hG : Measurable G) :
    matrixPairing ν β F G ^ 2 ≤ matrixPairing ν β F F * matrixPairing ν β G G :=
  WilsonPositivePairing.matrixPairing_sq_le (halfMeasure N ν)
    (boundedMeasurable_doubledWeight ν β) (doubledWeight_symm ν β)
    (actual_scalar_positive ν hβ) F G hF hG

theorem integrable_matrixPairing (ν : Fin 4) (β : ℝ)
    (F G : HalfConfig N ν → GaugeGroup N) (hF : Measurable F) (hG : Measurable G) :
    Integrable (fun p : HalfConfig N ν × HalfConfig N ν =>
      doubledWeight ν β p * normalizedTrace (F p.1 * (G p.2)⁻¹))
      ((halfMeasure N ν).prod (halfMeasure N ν)) :=
  WilsonPositivePairing.integrable_matrixPairing (halfMeasure N ν)
    (boundedMeasurable_doubledWeight ν β) F G hF hG

/-- A function of the positive internal links reads just the first half. -/
theorem internal_observable_glue {Y : Type*} (ν : Fin 4)
    (F : ConfigSpace N (Edge 4 4) → Y)
    (hF : DependsOn F {e | Internal ν e}) (X Y' : HalfConfig N ν) :
    F (glue ν X Y') = F (completion ν X) := by
  apply hF
  intro e he
  rw [glue_internal ν X Y' ⟨e, he⟩, completion_internal ν X ⟨e, he⟩]

/-- Original-law link reflection positivity for bounded measurable observables
supported on the positive internal links. Raw crossing links are excluded. -/
theorem scalar_link_reflection_positive (ν : Fin 4) {β : ℝ} (hβ : 0 ≤ β)
    (F : ConfigSpace N (Edge 4 4) → ℝ) (hF : Measurable F)
    (hFb : ∃ M, ∀ U, |F U| ≤ M) (hFl : DependsOn F {e | Internal ν e}) :
    0 ≤ ∫ U, F U * F (linkReflectConfig ν U)
      ∂wilsonGibbs (torusPlaquettes 4 4) β := by
  let f : HalfConfig N ν → ℝ := fun X => F (completion ν X)
  have hfm : Measurable f := hF.comp (continuous_completion ν).measurable
  have hfb : ∃ M, ∀ X, |f X| ≤ M := by
    obtain ⟨M, hM⟩ := hFb
    exact ⟨M, fun X => hM (completion ν X)⟩
  have hp := actual_scalar_positive (N := N) ν hβ f ⟨hfm, hfb⟩
  rw [← integral_doubledWeight ν β (fun U => F U * F (linkReflectConfig ν U))
    (hF.mul (hF.comp (measurable_linkReflectConfig ν)))]
  have hid (p : HalfConfig N ν × HalfConfig N ν) :
      doubledWeight ν β p * (F (glue ν p.1 p.2) *
        F (linkReflectConfig ν (glue ν p.1 p.2))) =
      doubledWeight ν β p * f p.1 * f p.2 := by
    rw [linkReflectConfig_glue,
      internal_observable_glue ν F hFl p.1 p.2,
      internal_observable_glue ν F hFl p.2 p.1]
    dsimp [f]
    ring
  simpa only [hid, WilsonPositivePairing.scalarPairing] using hp

theorem integrable_original_pairing (ν : Fin 4) (β : ℝ)
    (F : ConfigSpace N (Edge 4 4) → ℝ) (hF : Measurable F)
    (hFb : ∃ M, ∀ U, |F U| ≤ M) :
    Integrable (fun U => F U * F (linkReflectConfig ν U))
      (wilsonGibbs (torusPlaquettes 4 4) β) := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes 4 4) β
  obtain ⟨M, hM⟩ := hFb
  apply WilsonPositiveKernel.integrable_of_abs_le _
    (hF.mul (hF.comp (measurable_linkReflectConfig ν))) (M := |M| ^ 2)
  intro U
  change |F U * F (linkReflectConfig ν U)| ≤ |M| ^ 2
  rw [abs_mul, pow_two]
  exact mul_le_mul ((hM U).trans (le_abs_self M))
    ((hM _).trans (le_abs_self M)) (abs_nonneg _) (abs_nonneg _)

/-- A concrete original-law observable on an internal normal link. -/
def internalLinkTrace (ν : Fin 4) (U : ConfigSpace 2 (Edge 4 4)) : ℝ :=
  normalizedTrace (U (shift (0 : Site 4 4) ν, ν))

theorem continuous_internalLinkTrace (ν : Fin 4) : Continuous (internalLinkTrace ν) := by
  unfold internalLinkTrace normalizedTrace
  exact continuous_const.mul (Complex.continuous_re.comp
    ((continuous_subtype_val.comp (continuous_apply (shift (0 : Site 4 4) ν, ν))).matrix_trace))

theorem internalLinkTrace_dependsOn (ν : Fin 4) :
    DependsOn (internalLinkTrace ν) {e | Internal ν e} := by
  intro U V h
  unfold internalLinkTrace
  rw [h (shift (0 : Site 4 4) ν, ν) (by simp [Internal, shift, shiftBy])]

theorem internalLinkTrace_nonconstant (ν : Fin 4) :
    internalLinkTrace ν 1 ≠
      internalLinkTrace ν (centerFlip (shift (0 : Site 4 4) ν, ν)) := by
  norm_num [internalLinkTrace, normalizedTrace, centerFlip, coe_negOneSU2,
    Matrix.trace, Fin.sum_univ_two]

/-- The original-law theorem applies to an explicitly nonconstant observable. -/
theorem internalLinkTrace_pair_nonneg (ν : Fin 4) {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ ∫ U, internalLinkTrace ν U * internalLinkTrace ν (linkReflectConfig ν U)
      ∂wilsonGibbs (torusPlaquettes 4 4) β := by
  obtain ⟨M, _, hM⟩ := exists_abs_le _ (continuous_internalLinkTrace ν)
  exact scalar_link_reflection_positive ν hβ _ (continuous_internalLinkTrace ν).measurable
    ⟨M, hM⟩ (internalLinkTrace_dependsOn ν)

/-- A nonzero normalized control for the full interacting doubled matrix pairing. -/
theorem matrixPairing_one (ν : Fin 4) (β : ℝ) :
    matrixPairing (N := 2) ν β (fun _ => 1) (fun _ => 1) = 1 := by
  have h : normalizedTrace (1 : GaugeGroup 2) = 1 := by
    norm_num [normalizedTrace, Matrix.trace, Fin.sum_univ_two]
  simpa only [matrixPairing, WilsonPositivePairing.matrixPairing, inv_one, mul_one, h] using
    integral_doubledWeight_one (N := 2) ν β

#check @actual_scalar_positive
#check @scalar_link_reflection_positive
#check @actual_matrix_sq_le
#print axioms actual_scalar_positive
#print axioms scalar_link_reflection_positive
#print axioms actual_matrix_sq_le
#print axioms matrixPairing_one

assert_pure_kernel doubledWeight
assert_pure_kernel continuous_doubledWeight
assert_pure_kernel boundedMeasurable_doubledWeight
assert_pure_kernel doubledWeight_symm
assert_pure_kernel integral_doubledWeight
assert_pure_kernel integral_doubledWeight_one
assert_pure_kernel actual_scalar_positive
assert_pure_kernel matrixPairing
assert_pure_kernel actual_matrix_self_nonneg
assert_pure_kernel actual_matrix_sq_le
assert_pure_kernel integrable_matrixPairing
assert_pure_kernel internal_observable_glue
assert_pure_kernel scalar_link_reflection_positive
assert_pure_kernel integrable_original_pairing
assert_pure_kernel internalLinkTrace
assert_pure_kernel continuous_internalLinkTrace
assert_pure_kernel internalLinkTrace_dependsOn
assert_pure_kernel internalLinkTrace_nonconstant
assert_pure_kernel internalLinkTrace_pair_nonneg
assert_pure_kernel matrixPairing_one

end PhysProof.WilsonLinkReflectionPositivity
