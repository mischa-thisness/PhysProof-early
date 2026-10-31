import PhysProof.Physics.QFT.Constructive.WilsonOpenPathSelection
import PhysProof.Physics.QFT.Constructive.WilsonActivatedSwap
import PhysProof.Physics.QFT.Constructive.PlaquettePositivity
import Mathlib.MeasureTheory.Integral.Prod

/-!
# Actual block heat-bath resampling

Replace a fixed finite block of links by fresh product-Haar links, then weight
and normalize using the actual Wilson action with the outside links held fixed.
The resulting operator preserves constants and positivity, maps bounded
measurable observables to bounded measurable observables, satisfies detailed
balance for the constructed Wilson law, and is idempotent for the same block.

All couplings are real; no closed-active-plaquette or strong-coupling hypothesis
is needed. The pair-Haar swap transports both weights and the fiber normalizer.
A uniform positive lower bound on that normalizer supplies genuine product
integrability before Fubini is used. This is an operator construction, not a
bundled Markov kernel, conditional-expectation identification or convergence
theorem. No continuum or existing Wilson-loop interface claim is made.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonBlockResampling

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs
open LatticeRectangle WilsonPlaquetteGraph WilsonTorusGauge WilsonOpenPathSelection

variable {N : ℕ} {E : Type*}

/-- Insert the second configuration's links on the block, retaining the outside. -/
def replaceBlock (B : Finset E) (U V : ConfigSpace N E) : ConfigSpace N E :=
  (swapBlock B (U, V)).1

theorem continuous_replaceBlock (B : Finset E) :
    Continuous (fun W : ConfigSpace N E × ConfigSpace N E => replaceBlock B W.1 W.2) := by
  classical
  apply continuous_pi
  intro e
  by_cases he : e ∈ B
  · simpa [replaceBlock, swapBlock, he] using
      (show Continuous (fun W : ConfigSpace N E × ConfigSpace N E => W.2 e) from
        (continuous_apply e).comp continuous_snd)
  · simpa [replaceBlock, swapBlock, he] using
      (show Continuous (fun W : ConfigSpace N E × ConfigSpace N E => W.1 e) from
        (continuous_apply e).comp continuous_fst)

theorem measurable_replaceBlock (B : Finset E) :
    Measurable (fun W : ConfigSpace N E × ConfigSpace N E => replaceBlock B W.1 W.2) :=
  (measurable_swapBlock B).fst

@[simp] theorem replaceBlock_replace (B : Finset E) (U V W : ConfigSpace N E) :
    replaceBlock B (replaceBlock B U V) W = replaceBlock B U W := by
  classical
  funext e
  by_cases he : e ∈ B <;> simp [replaceBlock, swapBlock, he]

theorem replaceBlock_swap (B : Finset E) (W : ConfigSpace N E × ConfigSpace N E) :
    replaceBlock B (swapBlock B W).1 (swapBlock B W).2 = W.1 :=
  congrArg Prod.fst (swapBlock_involutive B W)

@[simp] theorem replaceBlock_empty (U V : ConfigSpace N E) : replaceBlock ∅ U V = U := by
  simp [replaceBlock, swapBlock_empty]

@[simp] theorem replaceBlock_univ [Fintype E] (U V : ConfigSpace N E) :
    replaceBlock Finset.univ U V = V := by simp [replaceBlock, swapBlock_univ]

@[simp] theorem replaceBlock_self (B : Finset E) (U : ConfigSpace N E) :
    replaceBlock B U U = U := by
  classical
  funext e
  simp [replaceBlock, swapBlock]

def fiberAction (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (U V : ConfigSpace N E) : ℝ := wilsonGibbsAction P (replaceBlock B U V)

theorem continuous_fiberAction (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (U : ConfigSpace N E) : Continuous (fiberAction P B U) :=
  (continuous_wilsonGibbsAction P).comp
    ((continuous_replaceBlock B).comp
      ((continuous_const : Continuous fun _ : ConfigSpace N E => U).prodMk continuous_id))

variable [Fintype E]

def fiberZ (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (U : ConfigSpace N E) : ℝ := partitionZ (configMeasure N E) (fiberAction P B U) β

def fiberLaw (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (U : ConfigSpace N E) : Measure (ConfigSpace N E) :=
  gibbsMeasure (configMeasure N E) (fiberAction P B U) β

theorem fiberZ_pos (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (U : ConfigSpace N E) : 0 < fiberZ P B β U :=
  partitionZ_pos _ _ (continuous_fiberAction P B U) β

theorem fiberLaw_isProbability (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (U : ConfigSpace N E) : IsProbabilityMeasure (fiberLaw P B β U) :=
  gibbsMeasure_isProbability _ _ (continuous_fiberAction P B U) β

/-- The actual heat-bath average of an observable after inserting the new links. -/
def heatBath (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (F : ConfigSpace N E → ℝ) (U : ConfigSpace N E) : ℝ :=
  ∫ V, F (replaceBlock B U V) ∂fiberLaw P B β U

def weight (P : Finset (Fin 4 → E × Bool)) (β : ℝ) (U : ConfigSpace N E) : ℝ :=
  Real.exp (-β * wilsonGibbsAction P U)

omit [Fintype E] in
theorem continuous_weight (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    Continuous (weight (N := N) P β) :=
  Real.continuous_exp.comp (continuous_const.mul (continuous_wilsonGibbsAction P))

omit [Fintype E] in
theorem weight_pos (P : Finset (Fin 4 → E × Bool)) (β : ℝ) (U : ConfigSpace N E) :
    0 < weight P β U := Real.exp_pos _

theorem heatBath_eq_weighted (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (F : ConfigSpace N E → ℝ) (U : ConfigSpace N E) :
    heatBath P B β F U = (fiberZ P B β U)⁻¹ *
      ∫ V, weight P β (replaceBlock B U V) * F (replaceBlock B U V) ∂configMeasure N E :=
  integral_gibbsMeasure _ _ (continuous_fiberAction P B U) β _

theorem measurable_fiberZ (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ) :
    Measurable (fiberZ (N := N) P B β) := by
  have hm : Measurable (fun W : ConfigSpace N E × ConfigSpace N E =>
      weight P β (replaceBlock B W.1 W.2)) :=
    (continuous_weight P β).measurable.comp (measurable_replaceBlock B)
  exact (hm.stronglyMeasurable.integral_prod_right' (ν := configMeasure N E)).measurable

theorem measurable_heatBath (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F : ConfigSpace N E → ℝ} (hF : Measurable F) : Measurable (heatBath P B β F) := by
  have hm : Measurable (fun W : ConfigSpace N E × ConfigSpace N E =>
      weight P β (replaceBlock B W.1 W.2) * F (replaceBlock B W.1 W.2)) :=
    ((continuous_weight P β).measurable.comp (measurable_replaceBlock B)).mul
      (hF.comp (measurable_replaceBlock B))
  have he : heatBath P B β F = fun U => (fiberZ P B β U)⁻¹ *
      ∫ V, weight P β (replaceBlock B U V) * F (replaceBlock B U V) ∂configMeasure N E :=
    funext (heatBath_eq_weighted P B β F)
  rw [he]
  exact (measurable_fiberZ P B β).inv.mul
      (hm.stronglyMeasurable.integral_prod_right' (ν := configMeasure N E)).measurable

private theorem integrable_of_abs_bound {X : Type*} [MeasurableSpace X]
    (μ : Measure X) [IsFiniteMeasure μ] {F : X → ℝ} (hF : Measurable F)
    {M : ℝ} (hbound : ∀ x, |F x| ≤ M) : Integrable F μ :=
  Integrable.mono' (integrable_const M) hF.aestronglyMeasurable
    (Filter.Eventually.of_forall fun x => by simpa only [Real.norm_eq_abs] using hbound x)

theorem integrable_fiber_observable (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (β : ℝ) {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ}
    (hbound : ∀ U, |F U| ≤ M) (U : ConfigSpace N E) :
    Integrable (fun V => F (replaceBlock B U V)) (fiberLaw P B β U) := by
  letI := fiberLaw_isProbability P B β U
  exact integrable_of_abs_bound _
    (hF.comp ((measurable_replaceBlock B).comp
      ((measurable_const : Measurable fun _ : ConfigSpace N E => U).prodMk measurable_id)))
    (fun V => hbound (replaceBlock B U V))

theorem abs_heatBath_le (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F : ConfigSpace N E → ℝ} {M : ℝ} (hbound : ∀ U, |F U| ≤ M)
    (U : ConfigSpace N E) : |heatBath P B β F U| ≤ M := by
  letI := fiberLaw_isProbability P B β U
  simpa only [heatBath, Real.norm_eq_abs, probReal_univ, mul_one] using
    (norm_integral_le_of_norm_le_const (μ := fiberLaw P B β U)
      (Filter.Eventually.of_forall fun V =>
        show ‖F (replaceBlock B U V)‖ ≤ M by simpa only [Real.norm_eq_abs] using hbound _))

theorem heatBath_nonneg (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F : ConfigSpace N E → ℝ} (hF : ∀ U, 0 ≤ F U) (U : ConfigSpace N E) :
    0 ≤ heatBath P B β F U := integral_nonneg fun V => hF (replaceBlock B U V)

@[simp] theorem heatBath_const (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β c : ℝ)
    (U : ConfigSpace N E) : heatBath P B β (fun _ => c) U = c := by
  letI := fiberLaw_isProbability P B β U
  simp [heatBath]

@[simp] theorem fiberZ_replace (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (U V : ConfigSpace N E) : fiberZ P B β (replaceBlock B U V) = fiberZ P B β U := by
  have ha : fiberAction P B (replaceBlock B U V) = fiberAction P B U := by
    funext W
    simp only [fiberAction, replaceBlock_replace]
  simp only [fiberZ, ha]

/-- Both the fiber density and observable depend on the original outside links only. -/
@[simp] theorem heatBath_replace (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (F : ConfigSpace N E → ℝ) (U V : ConfigSpace N E) :
    heatBath P B β F (replaceBlock B U V) = heatBath P B β F U := by
  have ha : fiberAction P B (replaceBlock B U V) = fiberAction P B U := by
    funext W
    simp only [fiberAction, replaceBlock_replace]
  simp only [heatBath, fiberLaw, ha, replaceBlock_replace]

theorem heatBath_idempotent (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (F : ConfigSpace N E → ℝ) (U : ConfigSpace N E) :
    heatBath P B β (heatBath P B β F) U = heatBath P B β F U := by
  letI := fiberLaw_isProbability P B β U
  change (∫ V, heatBath P B β F (replaceBlock B U V) ∂fiberLaw P B β U) = _
  simp only [heatBath_replace]
  simp

/-- An observable depending only on the retained links is fixed by resampling. -/
theorem heatBath_of_dependsOn_compl (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F : ConfigSpace N E → ℝ} (hF : DependsOn F (B : Set E)ᶜ) (U : ConfigSpace N E) :
    heatBath P B β F U = F U := by
  classical
  letI := fiberLaw_isProbability P B β U
  have he (V : ConfigSpace N E) : F (replaceBlock B U V) = F U := by
    apply hF
    intro e he
    simp only [Set.mem_compl_iff, Finset.mem_coe] at he
    simp [replaceBlock, swapBlock, he]
  simp only [heatBath, he]
  simp

/-- Bounded measurability survives the operator, with genuine Wilson integrability. -/
theorem heatBath_admissible (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ}
    (hbound : ∀ U, |F U| ≤ M) :
    Measurable (heatBath P B β F) ∧ (∀ U, |heatBath P B β F U| ≤ M) ∧
      Integrable (heatBath P B β F) (wilsonGibbs P β) := by
  letI := wilsonGibbs_isProbability (N := N) P β
  have hm := measurable_heatBath P B β hF
  have hb := abs_heatBath_le P B β hbound
  exact ⟨hm, hb, integrable_of_abs_bound _ hm hb⟩

theorem heatBath_empty (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (F : ConfigSpace N E → ℝ) (U : ConfigSpace N E) : heatBath P ∅ β F U = F U := by
  letI := fiberLaw_isProbability P ∅ β U
  simp [heatBath]

theorem heatBath_univ (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (F : ConfigSpace N E → ℝ) (U : ConfigSpace N E) :
    heatBath P Finset.univ β F U = ∫ V, F V ∂wilsonGibbs P β := by
  have ha : fiberAction P Finset.univ U = wilsonGibbsAction P := by
    funext V
    simp only [fiberAction, replaceBlock_univ]
  simp only [heatBath, fiberLaw, ha, replaceBlock_univ]
  rfl

/-- Uniform reciprocal control, stronger than pointwise positivity, for Fubini. -/
theorem exists_weight_fiber_bound (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ) :
    ∃ C D : ℝ, 0 ≤ C ∧ 0 ≤ D ∧ ∀ U : ConfigSpace N E,
      |weight P β U| ≤ C ∧ |(fiberZ P B β U)⁻¹| ≤ D := by
  obtain ⟨M, hM, hb⟩ := exists_abs_le (wilsonGibbsAction (N := N) P)
    (continuous_wilsonGibbsAction P)
  have hweight (U : ConfigSpace N E) :
      Real.exp (-(|β| * M)) ≤ weight P β U ∧ weight P β U ≤ Real.exp (|β| * M) := by
    have ha : |(-β) * wilsonGibbsAction P U| ≤ |β| * M := by
      rw [abs_mul, abs_neg]
      exact mul_le_mul_of_nonneg_left (hb U) (abs_nonneg β)
    constructor <;> apply Real.exp_le_exp.mpr
    · linarith [neg_abs_le ((-β) * wilsonGibbsAction P U)]
    · exact (le_abs_self _).trans ha
  have hZ (U : ConfigSpace N E) : Real.exp (-(|β| * M)) ≤ fiberZ P B β U := by
    have hi := gibbsDensity_integrable (configMeasure N E) (fiberAction P B U)
      (continuous_fiberAction P B U) β
    have h := integral_mono (integrable_const (Real.exp (-(|β| * M)))) hi
      (fun V => (hweight (replaceBlock B U V)).1)
    simpa only [integral_const, probReal_univ, one_smul, fiberZ, partitionZ] using h
  refine ⟨Real.exp (|β| * M), (Real.exp (-(|β| * M)))⁻¹,
    (Real.exp_pos _).le, (inv_pos.mpr (Real.exp_pos _)).le, fun U => ?_⟩
  constructor
  · simpa only [abs_of_pos (weight_pos P β U)] using (hweight U).2
  · rw [abs_of_pos (inv_pos.mpr (fiberZ_pos P B β U))]
    simpa only [one_div] using one_div_le_one_div_of_le (Real.exp_pos _) (hZ U)

def balanceIntegrand (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (F G : ConfigSpace N E → ℝ) (W : ConfigSpace N E × ConfigSpace N E) : ℝ :=
  weight P β W.1 * (fiberZ P B β W.1)⁻¹ * F W.1 *
    (weight P β (replaceBlock B W.1 W.2) * G (replaceBlock B W.1 W.2))

theorem integrable_balanceIntegrand (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F G : ConfigSpace N E → ℝ} (hF : Measurable F) (hG : Measurable G)
    {MF MG : ℝ} (hMF : 0 ≤ MF) (_hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    Integrable (balanceIntegrand P B β F G) (configPairMeasure (N := N) (E := E)) := by
  letI : IsProbabilityMeasure (configPairMeasure (N := N) (E := E)) := by
    unfold configPairMeasure
    infer_instance
  obtain ⟨C, D, hC, hD, hb⟩ := exists_weight_fiber_bound (N := N) P B β
  have hm : Measurable (balanceIntegrand P B β F G) :=
    (((continuous_weight P β).measurable.comp measurable_fst).mul
      ((measurable_fiberZ P B β).comp measurable_fst).inv).mul
      (hF.comp measurable_fst) |>.mul
      (((continuous_weight P β).measurable.comp (measurable_replaceBlock B)).mul
        (hG.comp (measurable_replaceBlock B)))
  apply integrable_of_abs_bound _ hm (M := C * D * MF * (C * MG))
  intro W
  simp only [balanceIntegrand, abs_mul]
  gcongr
  · exact (hb W.1).1
  · exact (hb W.1).2
  · exact hFb W.1
  · exact (hb (replaceBlock B W.1 W.2)).1
  · exact hGb _

theorem integral_mul_heatBath (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F G : ConfigSpace N E → ℝ} (hF : Measurable F) (hG : Measurable G)
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    (∫ U, F U * heatBath P B β G U ∂wilsonGibbs P β) =
      (partitionZ (configMeasure N E) (wilsonGibbsAction P) β)⁻¹ *
        ∫ W, balanceIntegrand P B β F G W ∂configPairMeasure := by
  rw [integral_wilsonGibbs]
  congr 1
  calc
    _ = ∫ U, ∫ V, balanceIntegrand P B β F G (U, V)
        ∂configMeasure N E ∂configMeasure N E := by
      apply integral_congr_ae
      filter_upwards [] with U
      rw [heatBath_eq_weighted]
      simp only [balanceIntegrand]
      rw [integral_const_mul]
      change weight P β U * _ = _
      ring
    _ = _ := integral_integral (integrable_balanceIntegrand P B β hF hG hMF hMG hFb hGb)

theorem balanceIntegrand_swap (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (F G : ConfigSpace N E → ℝ) (W : ConfigSpace N E × ConfigSpace N E) :
    balanceIntegrand P B β F G (swapBlock B W) = balanceIntegrand P B β G F W := by
  unfold balanceIntegrand
  rw [replaceBlock_swap]
  change weight P β (replaceBlock B W.1 W.2) *
    (fiberZ P B β (replaceBlock B W.1 W.2))⁻¹ * F (replaceBlock B W.1 W.2) *
    (weight P β W.1 * G W.1) = _
  rw [fiberZ_replace]
  ring

/-- Detailed balance for actual bounded measurable observables and the actual Wilson law. -/
theorem detailed_balance (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F G : ConfigSpace N E → ℝ} (hF : Measurable F) (hG : Measurable G)
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    (∫ U, F U * heatBath P B β G U ∂wilsonGibbs P β) =
      ∫ U, G U * heatBath P B β F U ∂wilsonGibbs P β := by
  rw [integral_mul_heatBath P B β hF hG hMF hMG hFb hGb,
    integral_mul_heatBath P B β hG hF hMG hMF hGb hFb]
  congr 1
  let e := MeasurableEquiv.ofInvolutive (swapBlock (N := N) B)
    (swapBlock_involutive B) (measurable_swapBlock B)
  have h := (measurePreserving_swapBlock (N := N) B).integral_comp e.measurableEmbedding
    (balanceIntegrand P B β F G)
  simpa only [balanceIntegrand_swap] using h.symm

/-- Replacing the block by its normalized Gibbs fiber preserves the Wilson expectation. -/
theorem stationary (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    {F : ConfigSpace N E → ℝ} (hF : Measurable F) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ U, |F U| ≤ M) :
    (∫ U, heatBath P B β F U ∂wilsonGibbs P β) = ∫ U, F U ∂wilsonGibbs P β := by
  simpa only [one_mul, heatBath_const, mul_one] using
    detailed_balance P B β (F := fun _ => (1 : ℝ)) measurable_const hF zero_le_one hM
      (fun _ => by norm_num) hbound

/-! ## Actual finite controls -/

/-- Full-block averaging kills this open-path mean while the same observable fluctuates. -/
theorem whole_block_openPath (U : ConfigSpace 2 (Edge 4 4)) :
    heatBath (torusPlaquettes 4 4) Finset.univ (1 / 320)
      (loopObservable controlPath) U = 0 ∧
      0 < variance (loopObservable (N := 2) controlPath)
        (wilsonGibbs (torusPlaquettes 4 4) (1 / 320)) := by
  rw [heatBath_univ]
  exact ⟨control_openPath.1, control_openPath.2.1⟩

def properBlock : Finset (Edge 2 4) := plaqEdges originSquare
def properAction : Finset (Fin 4 → Edge 2 4 × Bool) := {plaqTuple originSquare}

/-- Four actual plaquette links form a proper block in the side-four torus. -/
theorem properBlock_ne_univ : properBlock ≠ Finset.univ := by
  intro h
  have hn : ((![(2 : ZMod 4), 1], (0 : Fin 2)) : Edge 2 4) ∉ properBlock := by decide
  apply hn
  rw [h]
  exact Finset.mem_univ _

theorem originObservable_replace (U V : ConfigSpace 2 (Edge 2 4)) :
    originObservable (replaceBlock properBlock U V) = originObservable V := by
  apply originObservable_dependsOn
  intro e he
  change e ∈ plaqEdges originSquare at he
  simp [replaceBlock, swapBlock, properBlock, he]

theorem properAction_replace (U V : ConfigSpace 2 (Edge 2 4)) :
    wilsonGibbsAction properAction (replaceBlock properBlock U V) =
      wilsonGibbsAction properAction V := by
  simp only [wilsonGibbsAction_eq_sum_plaqAction, properAction, Finset.sum_singleton]
  apply plaqAction_dependsOn originSquare
  intro e he
  change e ∈ plaqEdges originSquare at he
  simp [replaceBlock, swapBlock, properBlock, he]

/-- This proper-block test has its entire singleton action inside the block. -/
theorem proper_heatBath_eq_expectation (β : ℝ) (U : ConfigSpace 2 (Edge 2 4)) :
    heatBath properAction properBlock β originObservable U =
      plaqExpectation (N := 2) properAction β (plaqTuple originSquare) := by
  have ha : fiberAction properAction properBlock U = wilsonGibbsAction properAction := by
    funext V
    exact properAction_replace U V
  simp only [heatBath, fiberLaw, ha, originObservable_replace]
  rfl

theorem proper_heatBath_pos {β : ℝ} (hβ : 0 < β) (U : ConfigSpace 2 (Edge 2 4)) :
    0 < heatBath properAction properBlock β originObservable U := by
  rw [proper_heatBath_eq_expectation]
  exact plaqExpectation_pos (originSquare.1, (0 : Fin 2)) (plaqTuple originSquare)
    rfl (by decide) (by decide) (by decide) hβ

/-- Plain Haar replacement has zero mean here, unlike the positive-beta heat bath. -/
theorem proper_plainHaar_zero (U : ConfigSpace 2 (Edge 2 4)) :
    (∫ V, originObservable (replaceBlock properBlock U V) ∂configMeasure 2 (Edge 2 4)) = 0 := by
  simp only [originObservable_replace]
  have h := plaqExpectation_haar_zero properAction (originSquare.1, (0 : Fin 2))
    (plaqTuple originSquare) rfl (by decide) (by decide) (by decide)
  simpa only [plaqExpectation, wilsonGibbs_zero, originObservable] using h

/-- A block cutting the plaquette retains genuine outside-action dependence.
This is an action-value control, not a claim about unequal normalized fiber laws. -/
theorem cut_block_action_dependence :
    fiberAction properAction {(originSquare.1, (1 : Fin 2))}
      (1 : ConfigSpace 2 (Edge 2 4)) 1 = 0 ∧
    fiberAction properAction {(originSquare.1, (1 : Fin 2))}
      (centerFlip (originSquare.1, (0 : Fin 2))) 1 = 2 := by
  have hr : replaceBlock {(originSquare.1, (1 : Fin 2))}
      (centerFlip (originSquare.1, (0 : Fin 2))) 1 =
      centerFlip (originSquare.1, (0 : Fin 2)) := by
    funext e
    by_cases he : e = (originSquare.1, (1 : Fin 2))
    · subst e
      simp [replaceBlock, swapBlock, centerFlip, Function.update_apply]
    · simp [replaceBlock, swapBlock, he]
  constructor
  · simp only [fiberAction, replaceBlock_self, wilsonGibbsAction_eq_sum_plaqAction,
      properAction, Finset.sum_singleton]
    exact plaqAction_one (by decide) _
  · simp only [fiberAction, hr, wilsonGibbsAction_eq_sum_plaqAction,
      properAction, Finset.sum_singleton]
    change 1 - originObservable (centerFlip (originSquare.1, (0 : Fin 2))) = 2
    rw [originObservable_centerFlip]
    norm_num

example (U : ConfigSpace 2 (Edge 2 4)) :
    0 < heatBath properAction properBlock (1 / 320) originObservable U :=
  proper_heatBath_pos (by norm_num) U

example (U : ConfigSpace 2 (Edge 4 4)) :
    heatBath (torusPlaquettes 4 4) ∅ (-1) (loopObservable controlPath) U =
      loopObservable controlPath U := heatBath_empty _ _ _ _

#check @fiberZ_pos
#check @fiberLaw_isProbability
#check @heatBath_admissible
#check @detailed_balance
#check @stationary
#check @heatBath_idempotent
#check @proper_heatBath_pos

assert_no_sorry fiberZ_pos
assert_no_sorry heatBath_admissible
assert_no_sorry detailed_balance
assert_no_sorry stationary
assert_no_sorry heatBath_idempotent
assert_no_sorry whole_block_openPath
assert_no_sorry proper_heatBath_pos
assert_pure_kernel continuous_replaceBlock
assert_pure_kernel replaceBlock_replace
assert_pure_kernel replaceBlock_swap
assert_pure_kernel fiberZ_pos
assert_pure_kernel fiberLaw_isProbability
assert_pure_kernel heatBath_eq_weighted
assert_pure_kernel measurable_fiberZ
assert_pure_kernel measurable_heatBath
assert_pure_kernel integrable_fiber_observable
assert_pure_kernel abs_heatBath_le
assert_pure_kernel heatBath_nonneg
assert_pure_kernel heatBath_const
assert_pure_kernel fiberZ_replace
assert_pure_kernel heatBath_replace
assert_pure_kernel heatBath_idempotent
assert_pure_kernel heatBath_of_dependsOn_compl
assert_pure_kernel heatBath_admissible
assert_pure_kernel heatBath_empty
assert_pure_kernel heatBath_univ
assert_pure_kernel exists_weight_fiber_bound
assert_pure_kernel integrable_balanceIntegrand
assert_pure_kernel integral_mul_heatBath
assert_pure_kernel balanceIntegrand_swap
assert_pure_kernel detailed_balance
assert_pure_kernel stationary
assert_pure_kernel whole_block_openPath
assert_pure_kernel properBlock_ne_univ
assert_pure_kernel proper_heatBath_eq_expectation
assert_pure_kernel proper_heatBath_pos
assert_pure_kernel proper_plainHaar_zero
assert_pure_kernel cut_block_action_dependence
#print axioms detailed_balance
#print axioms stationary
#print axioms heatBath_idempotent
#print axioms proper_heatBath_pos

end PhysProof.WilsonBlockResampling
