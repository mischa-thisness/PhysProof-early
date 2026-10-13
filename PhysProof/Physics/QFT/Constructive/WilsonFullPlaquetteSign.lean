import PhysProof.Physics.QFT.Constructive.WilsonGibbsResponse
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# The aggregate plaquette sign for the full Wilson action

On the actual SU(2) torus of dimension four and side four, the sum of all
plaquette expectations is strictly increasing in the real coupling. Its value
at zero is zero: each genuine torus plaquette has a link traversed just once,
so its Haar expectation vanishes by the center trick. The strict response of
the full action then gives positive aggregate sign at positive coupling and
negative aggregate sign at negative coupling.

The action identity and finite-sum integration are explicit. Strict response
uses the already proved positive variance of the nonconstant full action;
neither a zero-coupling value nor a sign is assumed. The positive aggregate
implies that at least one actual plaquette expectation is positive. It does
not, by itself, identify that plaquette or prove every summand positive.
Translation and plane symmetry, arbitrary rectangle positivity, the existing
M1 interface, continuum limits and mass gaps are separate questions.
-/

set_option autoImplicit false

namespace PhysProof.WilsonFullPlaquetteSign

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs
open WilsonGibbsResponse LatticeRectangle WilsonPlaquetteGraph

section FiniteFamily

variable {N : ℕ} {E : Type*} [Fintype E]

/-- Sum of genuine normalized trace expectations against the same Wilson law. -/
noncomputable def aggregatePlaquetteExpectation
    (P : Finset (Fin 4 → E × Bool)) (β : ℝ) : ℝ :=
  ∑ p ∈ P, plaqExpectation (N := N) P β p

/-- The mean action and aggregate reading differ by the number of plaquettes.
Every term is integrable before the finite sum is passed through the integral. -/
theorem meanAction_eq_card_sub_aggregate (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    (∫ U, wilsonGibbsAction (N := N) P U ∂wilsonGibbs P β) =
      (P.card : ℝ) - aggregatePlaquetteExpectation (N := N) P β := by
  letI := wilsonGibbs_isProbability (N := N) P β
  simp_rw [wilsonGibbsAction_eq_sum_plaqAction, plaqAction]
  rw [integral_finset_sum P (f := fun p U => 1 - plaqObservable (N := N) p U)
    (fun p _ => (integrable_const (1 : ℝ)).sub
      (integrable_plaqObservable (N := N) P β p))]
  simp_rw [integral_sub (integrable_const (1 : ℝ)) (integrable_plaqObservable (N := N) P β _)]
  simp [aggregatePlaquetteExpectation, plaqExpectation, Finset.sum_sub_distrib]

/-- The derivative of the aggregate is the variance of the actual action. -/
theorem hasDerivAt_aggregate (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    HasDerivAt (aggregatePlaquetteExpectation (N := N) P)
      (variance (wilsonGibbsAction P) (wilsonGibbs (N := N) P β)) β := by
  have h := (hasDerivAt_const β (P.card : ℝ)).sub
    (hasDerivAt_meanAction (N := N) P β)
  have heq : (fun b => (P.card : ℝ) -
      ∫ U, wilsonGibbsAction (N := N) P U ∂wilsonGibbs P b) =
      aggregatePlaquetteExpectation (N := N) P := by
    funext b
    rw [meanAction_eq_card_sub_aggregate]
    ring
  change HasDerivAt (fun b => (P.card : ℝ) -
    ∫ U, wilsonGibbsAction (N := N) P U ∂wilsonGibbs P b) _ β at h
  rw [heq] at h
  simpa only [sub_neg_eq_add, zero_add] using h

/-- Empty actions have an identically zero aggregate; strictness needs a real
nonconstant action and is not a property of every finite family. By definition, this aggregate
is the empty finite sum, so it is zero. -/
@[simp] theorem aggregate_empty (β : ℝ) :
    aggregatePlaquetteExpectation (N := N) (E := E) ∅ β = 0 := by
  simp [aggregatePlaquetteExpectation]

end FiniteFamily

/-! ## Actual torus geometry at the Haar point -/

/-- At side four, the link in tuple slot zero is absent from the other slots.
The two coordinate directions differ and a one-step site shift is nontrivial. -/
theorem four_plaq_first_isolated (p : TorusPlaq 4 4) :
    (plaqTuple p 1).1 ≠ (plaqTuple p 0).1 ∧
      (plaqTuple p 2).1 ≠ (plaqTuple p 0).1 ∧
      (plaqTuple p 3).1 ≠ (plaqTuple p 0).1 := by
  rcases p with ⟨x, ⟨⟨μ, ν⟩, hμν⟩⟩
  change (shift x μ, ν) ≠ (x, μ) ∧ (shift x ν, μ) ≠ (x, μ) ∧
    (x, ν) ≠ (x, μ)
  refine ⟨fun h => (ne_of_gt hμν) (congrArg Prod.snd h), ?_,
    fun h => (ne_of_gt hμν) (congrArg Prod.snd h)⟩
  intro h
  have hx := congrFun (congrArg Prod.fst h) ν
  have hplus : x ν + (1 : ZMod 4) = x ν := by
    simpa only [shift, shiftBy, Function.update_self, Nat.cast_one] using hx
  have hone : (1 : ZMod 4) = 0 := by
    exact add_left_cancel (by simpa only [add_zero] using hplus)
  exact (by decide : (1 : ZMod 4) ≠ 0) hone

/-- Every actual full-torus plaquette has zero expectation at zero coupling.
The supplied action family may be arbitrary because the law then is Haar. -/
theorem four_plaqExpectation_zero (P : Finset (Fin 4 → Edge 4 4 × Bool))
    (p : TorusPlaq 4 4) :
    plaqExpectation (N := 2) P 0 (plaqTuple p) = 0 := by
  obtain ⟨h1, h2, h3⟩ := four_plaq_first_isolated p
  exact plaqExpectation_haar_zero P (plaqTuple p 0).1 (plaqTuple p) rfl h1 h2 h3

/-- The full-action aggregate for the actual SU(2), four-dimensional, side-four
periodic lattice. All plaquette expectations use that full action. -/
noncomputable def fullPlaquetteReading (β : ℝ) : ℝ :=
  aggregatePlaquetteExpectation (N := 2) (torusPlaquettes 4 4) β

private theorem forall_mem_torus {d L : ℕ} [NeZero L]
    (Q : (Fin 4 → Edge d L × Bool) → Prop)
    (hQ : ∀ p : TorusPlaq d L, Q (plaqTuple p)) :
    ∀ p ∈ torusPlaquettes d L, Q p := by
  intro p hp
  obtain ⟨q, rfl⟩ := (mem_torusPlaquettes p).mp hp
  exact hQ q

theorem fullPlaquetteReading_zero : fullPlaquetteReading 0 = 0 := by
  change (∑ p ∈ torusPlaquettes 4 4,
    plaqExpectation (N := 2) (torusPlaquettes 4 4) 0 p) = 0
  exact Finset.sum_eq_zero (forall_mem_torus _ (four_plaqExpectation_zero _))

/-- Strict decrease of the actual mean action gives strict increase of the
aggregate, for all real couplings. No individual plaquette sign is used. -/
theorem fullPlaquetteReading_strictMono : StrictMono fullPlaquetteReading := by
  have hanti := strictAnti_of_deriv_neg fourAction_response_neg
  intro a b hab
  have h := hanti hab
  dsimp only at h
  rw [meanAction_eq_card_sub_aggregate (N := 2),
    meanAction_eq_card_sub_aggregate (N := 2)] at h
  change aggregatePlaquetteExpectation (N := 2) (torusPlaquettes 4 4) a <
    aggregatePlaquetteExpectation (N := 2) (torusPlaquettes 4 4) b
  linarith

theorem fullPlaquetteReading_pos {β : ℝ} (hβ : 0 < β) :
    0 < fullPlaquetteReading β := by
  have h := fullPlaquetteReading_strictMono hβ
  rwa [fullPlaquetteReading_zero] at h

theorem fullPlaquetteReading_neg {β : ℝ} (hβ : β < 0) :
    fullPlaquetteReading β < 0 := by
  have h := fullPlaquetteReading_strictMono hβ
  rwa [fullPlaquetteReading_zero] at h

/-- Zero aggregate occurs exactly at zero coupling. -/
theorem fullPlaquetteReading_eq_zero_iff (β : ℝ) :
    fullPlaquetteReading β = 0 ↔ β = 0 := by
  constructor
  · intro h
    apply fullPlaquetteReading_strictMono.injective
    exact h.trans fullPlaquetteReading_zero.symm
  · rintro rfl
    exact fullPlaquetteReading_zero

/-- Positive coupling gives at least one positive genuine plaquette expectation
under the full action. This existential does not select a particular plaquette. -/
theorem exists_positive_full_plaquette {β : ℝ} (hβ : 0 < β) :
    ∃ p : TorusPlaq 4 4,
      0 < plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple p) := by
  by_contra hn
  push Not at hn
  have hsum : fullPlaquetteReading β ≤ 0 := by
    change (∑ p ∈ torusPlaquettes 4 4,
      plaqExpectation (N := 2) (torusPlaquettes 4 4) β p) ≤ 0
    exact Finset.sum_nonpos (forall_mem_torus _ hn)
  exact (not_le_of_gt (fullPlaquetteReading_pos hβ)) hsum

/-- Negative coupling analogously gives at least one negative expectation. -/
theorem exists_negative_full_plaquette {β : ℝ} (hβ : β < 0) :
    ∃ p : TorusPlaq 4 4,
      plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple p) < 0 := by
  by_contra hn
  push Not at hn
  have hsum : 0 ≤ fullPlaquetteReading β := by
    change 0 ≤ (∑ p ∈ torusPlaquettes 4 4,
      plaqExpectation (N := 2) (torusPlaquettes 4 4) β p)
    exact Finset.sum_nonneg (forall_mem_torus _ hn)
  exact (not_le_of_gt (fullPlaquetteReading_neg hβ)) hsum

/-! ## Controls on strength and genuine instances -/

example : (torusPlaquettes 4 4).card = 1536 := by
  rw [card_torusPlaquettes_eq]
  norm_num [Nat.choose_two_right]

example : 0 < fullPlaquetteReading (1 / 320) :=
  fullPlaquetteReading_pos (by norm_num)

example : fullPlaquetteReading (-1 / 320) < 0 :=
  fullPlaquetteReading_neg (by norm_num)

example : ∃ p : TorusPlaq 4 4,
    0 < plaqExpectation (N := 2) (torusPlaquettes 4 4) (1 / 320) (plaqTuple p) :=
  exists_positive_full_plaquette (by norm_num)

example : ¬ 0 < fullPlaquetteReading 0 := by
  rw [fullPlaquetteReading_zero]
  exact lt_irrefl 0

/-- The empty-family control refutes unconditional strictness for arbitrary P. -/
theorem empty_aggregate_not_strictMono :
    ¬ StrictMono (aggregatePlaquetteExpectation (N := 2) (E := Edge 4 4) ∅) := by
  intro h
  have h01 := h (show (0 : ℝ) < 1 by norm_num)
  simp at h01

#check @meanAction_eq_card_sub_aggregate
#check @hasDerivAt_aggregate
#check @four_plaqExpectation_zero
#check @fullPlaquetteReading_strictMono
#check @exists_positive_full_plaquette

assert_no_sorry meanAction_eq_card_sub_aggregate
assert_no_sorry hasDerivAt_aggregate
assert_no_sorry fullPlaquetteReading_zero
assert_no_sorry fullPlaquetteReading_strictMono
assert_no_sorry exists_positive_full_plaquette
assert_pure_kernel meanAction_eq_card_sub_aggregate
assert_pure_kernel hasDerivAt_aggregate
assert_pure_kernel aggregate_empty
assert_pure_kernel four_plaq_first_isolated
assert_pure_kernel four_plaqExpectation_zero
assert_pure_kernel fullPlaquetteReading_zero
assert_pure_kernel fullPlaquetteReading_strictMono
assert_pure_kernel fullPlaquetteReading_pos
assert_pure_kernel fullPlaquetteReading_neg
assert_pure_kernel fullPlaquetteReading_eq_zero_iff
assert_pure_kernel exists_positive_full_plaquette
assert_pure_kernel exists_negative_full_plaquette
assert_pure_kernel empty_aggregate_not_strictMono
#print axioms hasDerivAt_aggregate
#print axioms fullPlaquetteReading_strictMono
#print axioms exists_positive_full_plaquette

end PhysProof.WilsonFullPlaquetteSign
