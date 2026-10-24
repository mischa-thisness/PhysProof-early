import PhysProof.Physics.QFT.Constructive.WilsonTorusNondegenerate
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Response of the actual finite Wilson probability law

For a fixed bounded measurable real observable, differentiating its expectation
with respect to the coupling gives minus its covariance with the actual Wilson
action. The proof differentiates the density-weighted product-Haar integral and
the strictly positive partition function separately. A constant bound on a
neighborhood of each real coupling justifies differentiation under the integral.

The result holds for every real coupling and every finite plaquette family.
The full four-dimensional SU(2) action provides a strict response control: its
mean decreases because its variance is positive. The witness changes one link;
it is not a site gauge transformation. Constant observables and empty actions
have zero response, whereas zero coupling does not force the response to vanish.

These are finite-volume derivatives. No volume-uniform susceptibility,
thermodynamic limit, sign of arbitrary cross covariance, or change to an existing
Wilson-loop interface is asserted. The observable is independent of the coupling.
-/

set_option autoImplicit false

namespace PhysProof.WilsonGibbsResponse

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs
open LatticeRectangle WilsonPlaquetteGraph WilsonTorusNondegenerate
open scoped Topology

section Generic

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [Nonempty X]
  [MeasurableSpace X] [BorelSpace X]
variable (μ : Measure X) [IsProbabilityMeasure μ]

/-- The elementary derivative, with the density convention used by `gibbsMeasure`. -/
theorem hasDerivAt_weighted_pointwise (s f β : ℝ) :
    HasDerivAt (fun b : ℝ => Real.exp (-b * s) * f)
      (-(Real.exp (-β * s) * (f * s))) β := by
  have hlin : HasDerivAt (fun b : ℝ => -b * s) (-s) β := by
    simpa using (hasDerivAt_id β).neg.mul_const s
  convert (hlin.exp).mul_const f using 1
  ring

/-- A bounded measurable observable can be differentiated under the fixed base
integral. Compactness bounds the continuous action; no derivative is assumed. -/
theorem hasDerivAt_weightedIntegral (S : X → ℝ) (hS : Continuous S)
    (F : X → ℝ) (hF : Measurable F) {MF : ℝ} (hMF : 0 ≤ MF)
    (hFb : ∀ x, |F x| ≤ MF) (β : ℝ) :
    HasDerivAt (fun b => ∫ x, Real.exp (-b * S x) * F x ∂μ)
      (-(∫ x, Real.exp (-β * S x) * (F x * S x) ∂μ)) β := by
  obtain ⟨MS, hMS, hSb⟩ := exists_abs_le S hS
  let φ : ℝ → X → ℝ := fun b x => Real.exp (-b * S x) * F x
  let φ' : ℝ → X → ℝ := fun b x => -(Real.exp (-b * S x) * (F x * S x))
  have hφ : ∀ b, Measurable (φ b) := fun b =>
    (Real.measurable_exp.comp (measurable_const.mul hS.measurable)).mul hF
  have hφ' : ∀ b, Measurable (φ' b) := fun b =>
    ((Real.measurable_exp.comp (measurable_const.mul hS.measurable)).mul
      (hF.mul hS.measurable)).neg
  have hexp : ∀ b x, Real.exp (-b * S x) ≤ Real.exp (|b| * MS) := by
    intro b x
    apply Real.exp_le_exp.mpr
    calc -b * S x ≤ |(-b) * S x| := le_abs_self _
      _ = |b| * |S x| := by rw [abs_mul, abs_neg]
      _ ≤ |b| * MS := mul_le_mul_of_nonneg_left (hSb x) (abs_nonneg b)
  have hint : ∀ b, Integrable (φ b) μ := by
    intro b
    refine Integrable.mono' (integrable_const (Real.exp (|b| * MS) * MF))
      (hφ b).aestronglyMeasurable (Filter.Eventually.of_forall fun x => ?_)
    change ‖Real.exp (-b * S x) * F x‖ ≤ _
    rw [Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _)]
    exact mul_le_mul (hexp b x) (hFb x) (abs_nonneg _) (Real.exp_pos _).le
  let C : ℝ := Real.exp ((|β| + 1) * MS) * (MF * MS)
  have hbound : ∀ᵐ x ∂μ, ∀ b ∈ Metric.ball β 1, ‖φ' b x‖ ≤ C := by
    refine Filter.Eventually.of_forall fun x b hb => ?_
    have hbb : |b| ≤ |β| + 1 := by
      have hd := Metric.mem_ball.mp hb
      rw [Real.dist_eq] at hd
      have := abs_sub_abs_le_abs_sub b β
      linarith
    have he : Real.exp (-b * S x) ≤ Real.exp ((|β| + 1) * MS) :=
      (hexp b x).trans (Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_right hbb hMS))
    change ‖-(Real.exp (-b * S x) * (F x * S x))‖ ≤ _
    rw [Real.norm_eq_abs, abs_neg, abs_mul, abs_mul, abs_of_pos (Real.exp_pos _)]
    exact mul_le_mul he (mul_le_mul (hFb x) (hSb x) (abs_nonneg _) hMF)
      (mul_nonneg (abs_nonneg _) (abs_nonneg _)) (Real.exp_pos _).le
  have hdiff : ∀ᵐ x ∂μ, ∀ b ∈ Metric.ball β 1, HasDerivAt (φ · x) (φ' b x) b :=
    Filter.Eventually.of_forall fun x b _ => hasDerivAt_weighted_pointwise (S x) (F x) b
  have h := (hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (bound := fun _ => C) (F' := φ') (Metric.ball_mem_nhds β one_pos)
    (Filter.Eventually.of_forall fun b => (hφ b).aestronglyMeasurable)
    (hint β) (hφ' β).aestronglyMeasurable hbound (integrable_const C) hdiff).2
  simpa only [φ, φ', integral_neg] using h

/-- The normalizer has a genuine derivative against the same fixed base measure. -/
theorem hasDerivAt_partitionZ (S : X → ℝ) (hS : Continuous S) (β : ℝ) :
    HasDerivAt (partitionZ μ S)
      (-(∫ x, Real.exp (-β * S x) * S x ∂μ)) β := by
  change HasDerivAt (fun b => ∫ x, Real.exp (-b * S x) ∂μ)
    (-(∫ x, Real.exp (-β * S x) * S x ∂μ)) β
  simpa only [mul_one, one_mul] using
    hasDerivAt_weightedIntegral μ S hS (fun _ => 1) measurable_const
      zero_le_one (fun _ => by norm_num) β

/-- The normalized Gibbs expectation has derivative minus covariance. All
integrability premises of the covariance identity follow from actual bounds. -/
theorem hasDerivAt_gibbsExpectation (S : X → ℝ) (hS : Continuous S)
    (F : X → ℝ) (hF : Measurable F) {MF : ℝ} (hMF : 0 ≤ MF)
    (hFb : ∀ x, |F x| ≤ MF) (β : ℝ) :
    HasDerivAt (fun b => ∫ x, F x ∂gibbsMeasure μ S b)
      (-covariance F S (gibbsMeasure μ S β)) β := by
  letI := gibbsMeasure_isProbability μ S hS β
  obtain ⟨MS, _, hSb⟩ := exists_abs_le S hS
  have hF2 : MemLp F 2 (gibbsMeasure μ S β) :=
    MemLp.of_bound hF.aestronglyMeasurable MF
      (Filter.Eventually.of_forall fun x => by simpa only [Real.norm_eq_abs] using hFb x)
  have hS2 : MemLp S 2 (gibbsMeasure μ S β) :=
    MemLp.of_bound hS.aestronglyMeasurable MS
      (Filter.Eventually.of_forall fun x => by simpa only [Real.norm_eq_abs] using hSb x)
  have hZ := (partitionZ_pos μ S hS β).ne'
  have h := (hasDerivAt_weightedIntegral μ S hS F hF hMF hFb β).fun_div
    (hasDerivAt_partitionZ μ S hS β) hZ
  convert h using 1
  · funext b
    rw [integral_gibbsMeasure μ S hS b F]
    exact (div_eq_inv_mul _ _).symm
  · rw [covariance_eq_sub hF2 hS2]
    simp only [Pi.mul_apply]
    rw [integral_gibbsMeasure μ S hS β (fun x => F x * S x),
      integral_gibbsMeasure μ S hS β F, integral_gibbsMeasure μ S hS β S]
    field_simp
    ring

end Generic

section Wilson

variable {N : ℕ} {E : Type*} [Fintype E]

/-- Exact finite Wilson response for a fixed bounded measurable observable. -/
theorem hasDerivAt_wilsonGibbs (P : Finset (Fin 4 → E × Bool))
    (F : ConfigSpace N E → ℝ) (hF : Measurable F) {MF : ℝ} (hMF : 0 ≤ MF)
    (hFb : ∀ U, |F U| ≤ MF) (β : ℝ) :
    HasDerivAt (fun b => ∫ U, F U ∂wilsonGibbs P b)
      (-covariance F (wilsonGibbsAction P) (wilsonGibbs P β)) β :=
  hasDerivAt_gibbsExpectation (configMeasure N E) (wilsonGibbsAction P)
    (continuous_wilsonGibbsAction P) F hF hMF hFb β

/-- Compactness supplies the bound for continuous observables. -/
theorem hasDerivAt_wilsonGibbs_of_continuous (P : Finset (Fin 4 → E × Bool))
    (F : ConfigSpace N E → ℝ) (hF : Continuous F) (β : ℝ) :
    HasDerivAt (fun b => ∫ U, F U ∂wilsonGibbs P b)
      (-covariance F (wilsonGibbsAction P) (wilsonGibbs P β)) β := by
  obtain ⟨MF, hMF, hFb⟩ := exists_abs_le F hF
  exact hasDerivAt_wilsonGibbs P F hF.measurable hMF hFb β

/-- In particular, the mean actual action has derivative minus its variance. -/
theorem hasDerivAt_meanAction (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    HasDerivAt (fun b => ∫ U, wilsonGibbsAction (N := N) P U ∂wilsonGibbs P b)
      (-variance (wilsonGibbsAction P) (wilsonGibbs (N := N) P β)) β := by
  simpa only [covariance_self (continuous_wilsonGibbsAction P).measurable.aemeasurable] using
    hasDerivAt_wilsonGibbs_of_continuous P (wilsonGibbsAction (N := N) P)
      (continuous_wilsonGibbsAction P) β

theorem deriv_meanAction_nonpos (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    deriv (fun b => ∫ U, wilsonGibbsAction (N := N) P U ∂wilsonGibbs P b) β ≤ 0 := by
  rw [(hasDerivAt_meanAction (N := N) P β).deriv]
  exact neg_nonpos.mpr (variance_nonneg _ _)

/-- Strict response is derived from a genuine nonconstant action witness. -/
theorem deriv_meanAction_neg_of_nonconstant (P : Finset (Fin 4 → E × Bool))
    (hnc : ∃ U V : ConfigSpace N E, wilsonGibbsAction P U ≠ wilsonGibbsAction P V)
    (β : ℝ) :
    deriv (fun b => ∫ U, wilsonGibbsAction (N := N) P U ∂wilsonGibbs P b) β < 0 := by
  rw [(hasDerivAt_meanAction (N := N) P β).deriv]
  exact neg_neg_of_pos (variance_wilsonGibbs_pos_of_nonconstant P β
    (wilsonGibbsAction P) (continuous_wilsonGibbsAction P) hnc)

/-- Constants have zero response under the actual normalized probability law. -/
theorem hasDerivAt_constant (P : Finset (Fin 4 → E × Bool)) (c β : ℝ) :
    HasDerivAt (fun b => ∫ _U : ConfigSpace N E, c ∂wilsonGibbs P b) 0 β := by
  letI := wilsonGibbs_isProbability (N := N) P β
  simpa only [covariance_const_left, neg_zero] using
    hasDerivAt_wilsonGibbs P (fun _ : ConfigSpace N E => c) measurable_const
      (abs_nonneg c) (fun _ => le_refl _) β

/-- An empty action gives the same product-Haar expectation at every coupling. -/
theorem empty_action_expectation (F : ConfigSpace N E → ℝ) (β : ℝ) :
    (∫ U, F U ∂wilsonGibbs ∅ β) = ∫ U, F U ∂configMeasure N E := by
  rw [integral_wilsonGibbs]
  simp [wilsonGibbsAction, partitionZ]

theorem hasDerivAt_empty_action (F : ConfigSpace N E → ℝ) (β : ℝ) :
    HasDerivAt (fun b => ∫ U, F U ∂wilsonGibbs ∅ b) 0 β := by
  simpa only [empty_action_expectation] using
    hasDerivAt_const β (∫ U, F U ∂configMeasure N E)

/-- At zero coupling the response is a Haar covariance, not identically zero. -/
theorem hasDerivAt_zero_coupling (P : Finset (Fin 4 → E × Bool))
    (F : ConfigSpace N E → ℝ) (hF : Measurable F) {MF : ℝ} (hMF : 0 ≤ MF)
    (hFb : ∀ U, |F U| ≤ MF) :
    HasDerivAt (fun b => ∫ U, F U ∂wilsonGibbs P b)
      (-covariance F (wilsonGibbsAction P) (configMeasure N E)) 0 := by
  simpa only [wilsonGibbs_zero] using hasDerivAt_wilsonGibbs P F hF hMF hFb 0

end Wilson

/-! ## Genuine full-action four-dimensional response -/

/-- At the identity configuration all actual SU(2) plaquette actions vanish. -/
theorem fourAction_one :
    wilsonGibbsAction (N := 2) (torusPlaquettes 4 4) 1 = 0 := by
  rw [wilsonGibbsAction_eq_sum_plaqAction]
  exact Finset.sum_eq_zero fun p _ => plaqAction_one (by decide) p

set_option maxRecDepth 10000 in
/-- A one-link center flip costs at least the origin plaquette's action two.
No incident-plaquette count or positive mass of a singleton is used. -/
theorem fourAction_centerFlip_ge_two :
    2 ≤ wilsonGibbsAction (N := 2) (torusPlaquettes 4 4)
      (centerFlip (fourOriginSquare.1, (0 : Fin 4))) := by
  let V : ConfigSpace 2 (Edge 4 4) := centerFlip (fourOriginSquare.1, (0 : Fin 4))
  have hp : plaqTuple fourOriginSquare ∈ torusPlaquettes 4 4 :=
    (mem_torusPlaquettes (plaqTuple fourOriginSquare)).mpr ⟨fourOriginSquare, rfl⟩
  have htwo : plaqAction (plaqTuple fourOriginSquare) V = 2 := by
    unfold plaqAction
    change 1 - fourOriginObservable V = 2
    rw [fourOriginObservable_centerFlip]
    norm_num
  have hle := Finset.single_le_sum
    (fun p (_hp : p ∈ torusPlaquettes 4 4) => plaqAction_nonneg p V) hp
  rw [htwo, ← wilsonGibbsAction_eq_sum_plaqAction] at hle
  exact hle

theorem fourAction_nonconstant :
    ∃ U V : ConfigSpace 2 (Edge 4 4),
      wilsonGibbsAction (torusPlaquettes 4 4) U ≠
        wilsonGibbsAction (torusPlaquettes 4 4) V := by
  refine ⟨1, centerFlip (fourOriginSquare.1, (0 : Fin 4)), ?_⟩
  rw [fourAction_one]
  have h := fourAction_centerFlip_ge_two
  linarith

/-- The full actual SU(2) action in four dimensions has strictly negative mean
response for every real coupling, including zero and negative couplings. -/
theorem fourAction_response_neg (β : ℝ) :
    deriv (fun b => ∫ U, wilsonGibbsAction (N := 2) (torusPlaquettes 4 4) U
      ∂wilsonGibbs (torusPlaquettes 4 4) b) β < 0 :=
  deriv_meanAction_neg_of_nonconstant _ fourAction_nonconstant β

example : deriv (fun b => ∫ U, wilsonGibbsAction (N := 2) (torusPlaquettes 4 4) U
    ∂wilsonGibbs (torusPlaquettes 4 4) b) 0 < 0 := fourAction_response_neg 0

example : deriv (fun b => ∫ U, wilsonGibbsAction (N := 2) (torusPlaquettes 4 4) U
    ∂wilsonGibbs (torusPlaquettes 4 4) b) (-1) < 0 := fourAction_response_neg (-1)

example : HasDerivAt (fun b => ∫ _U : ConfigSpace 2 (Edge 4 4), (1 : ℝ)
    ∂wilsonGibbs (torusPlaquettes 4 4) b) 0 (1 / 320) :=
  hasDerivAt_constant _ 1 (1 / 320)

#check @hasDerivAt_weightedIntegral
#check @hasDerivAt_partitionZ
#check @hasDerivAt_wilsonGibbs
#check @hasDerivAt_meanAction
#check @fourAction_response_neg

assert_no_sorry hasDerivAt_weightedIntegral
assert_no_sorry hasDerivAt_gibbsExpectation
assert_no_sorry hasDerivAt_wilsonGibbs
assert_no_sorry hasDerivAt_meanAction
assert_no_sorry fourAction_response_neg
assert_pure_kernel hasDerivAt_weighted_pointwise
assert_pure_kernel hasDerivAt_weightedIntegral
assert_pure_kernel hasDerivAt_partitionZ
assert_pure_kernel hasDerivAt_gibbsExpectation
assert_pure_kernel hasDerivAt_wilsonGibbs
assert_pure_kernel hasDerivAt_wilsonGibbs_of_continuous
assert_pure_kernel hasDerivAt_meanAction
assert_pure_kernel deriv_meanAction_nonpos
assert_pure_kernel deriv_meanAction_neg_of_nonconstant
assert_pure_kernel hasDerivAt_constant
assert_pure_kernel empty_action_expectation
assert_pure_kernel hasDerivAt_empty_action
assert_pure_kernel hasDerivAt_zero_coupling
assert_pure_kernel fourAction_one
assert_pure_kernel fourAction_centerFlip_ge_two
assert_pure_kernel fourAction_nonconstant
assert_pure_kernel fourAction_response_neg
#print axioms hasDerivAt_weightedIntegral
#print axioms hasDerivAt_wilsonGibbs
#print axioms hasDerivAt_meanAction
#print axioms fourAction_response_neg

end PhysProof.WilsonGibbsResponse
