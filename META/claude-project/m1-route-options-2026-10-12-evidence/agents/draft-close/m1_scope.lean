import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry
import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory

open PhysProof PhysProof.LatticeRectangle PhysProof.WilsonPlaquetteGraph PhysProof.WilsonGibbs
open MeasureTheory PhysProof.WilsonConfiguration

namespace DraftClose

/-! (A) Observation (2): with mu = nu the rectangle backtracks, W = 1 identically. -/

theorem forwardLeg_add {d L : ℕ} (x : Site d L) (μ : Fin d) (a b : ℕ) :
    forwardLeg x μ (a + b) = forwardLeg x μ a ++ forwardLeg (shiftBy x μ a) μ b := by
  simp [forwardLeg, List.range_add, shiftBy_add, Function.comp_def]

theorem edgeFactor_flip {N : ℕ} {E : Type*} (U : ConfigSpace N E) (e : E × Bool) :
    edgeFactor U (e.1, !e.2) = (edgeFactor U e)⁻¹ := by
  rcases e with ⟨e, b⟩
  cases b <;> simp [edgeFactor]

theorem loopHolonomy_reverseWalk {N d L : ℕ} (U : ConfigSpace N (Edge d L))
    (l : List (Edge d L × Bool)) :
    loopHolonomy U (reverseWalk l) = (loopHolonomy U l)⁻¹ := by
  induction l with
  | nil => simp [reverseWalk]
  | cons e t ih =>
    have hrw : reverseWalk (e :: t) = reverseWalk t ++ [(e.1, !e.2)] := by
      simp [reverseWalk]
    rw [hrw, loopHolonomy_append, ih,
      show loopHolonomy U (e :: t) = edgeFactor U e * loopHolonomy U t from rfl,
      mul_inv_rev, ← edgeFactor_flip, loopHolonomy_cons, loopHolonomy_nil, mul_one]

theorem loopHolonomy_rectangle_self {N d L : ℕ} (U : ConfigSpace N (Edge d L))
    (x : Site d L) (μ : Fin d) (I J : ℕ) :
    loopHolonomy U (rectangleLoop x μ μ I J) = 1 := by
  have hAB : loopHolonomy U (forwardLeg x μ I) *
        loopHolonomy U (forwardLeg (shiftBy x μ I) μ J) =
      loopHolonomy U (forwardLeg x μ J) *
        loopHolonomy U (forwardLeg (shiftBy x μ J) μ I) := by
    rw [← loopHolonomy_append, ← loopHolonomy_append, ← forwardLeg_add,
      ← forwardLeg_add, Nat.add_comm I J]
  simp only [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk]
  rw [hAB]
  group

theorem wilsonW_self {N d L : ℕ} [NeZero L] (hN : 0 < N)
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ) (x : Site d L) (μ : Fin d)
    (I J : ℕ) : wilsonW (N := N) P β x μ μ I J = 1 := by
  haveI := wilsonGibbs_isProbability (N := N) (E := Edge d L) P β
  have hN' : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hN.ne'
  have h : ∀ U : ConfigSpace N (Edge d L),
      loopObservable (N := N) (rectangleLoop x μ μ I J) U = 1 := by
    intro U
    unfold loopObservable
    rw [loopHolonomy_rectangle_self]
    simp [Matrix.trace_one]
    field_simp
  unfold wilsonW loopExpectation
  simp [h, probReal_univ]

/-- The degenerate instance: satisfies the literal U4b-iii verify clause
(expectation defeq to wilsonW at a concrete lattice, expectation_pos proved,
beta > 0 in the type) and certifies nothing. -/
noncomputable def vacuousInstance (β : ℝ) (_hβ : 0 < β) :
    Constructive.WilsonLoopExpectation where
  expectation := wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 0
  expectation_pos := fun I J => by rw [wilsonW_self (by norm_num)]; norm_num
  expectation_le_one := fun I J => (abs_le.mp (abs_wilsonW_le_one _ _ _ _ _ _ _)).2

/-! (B) What the landed tree gives in wilsonW terms: W(1,1) > 0, mu < nu. -/

example {β : ℝ} (hβ : 0 < β) (x : Site 4 4) (μ ν : Fin 4) (h : μ < ν) :
    0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν 1 1 := by
  rw [wilsonW_one_one]
  exact WilsonTorusSymmetry.four_plaqExpectation_pos hβ (x, ⟨(μ, ν), h⟩)

/-! (C) Proposed end statement of the generalization unit (typecheck only). -/

def UnitPlaquettePosGeneral : Prop :=
  ∀ (N d L : ℕ) [NeZero L], 2 ≤ N → 2 ≤ L → ∀ β : ℝ, 0 < β →
    ∀ p : TorusPlaq d L,
      0 < plaqExpectation (N := N) (torusPlaquettes d L) β (plaqTuple p)

/-- Its aggregate intermediate (the Z_N analogue of fullPlaquetteReading_pos). -/
def AggregatePosGeneral : Prop :=
  ∀ (N d L : ℕ) [NeZero L], 2 ≤ N → 2 ≤ d → 2 ≤ L → ∀ β : ℝ, 0 < β →
    0 < WilsonFullPlaquetteSign.aggregatePlaquetteExpectation (N := N)
      (torusPlaquettes d L) β

end DraftClose

#check @wilsonGibbs_isProbability
#check @partitionZ_pos
#check @WilsonTorusSymmetry.plaqExpectation_torus_eq
#check @WilsonGibbsResponse.deriv_meanAction_neg_of_nonconstant
#check @WilsonFullPlaquetteSign.meanAction_eq_card_sub_aggregate
#check @WilsonFullPlaquetteSign.fullPlaquetteReading_pos
#check @haar_point_refutes_positivity
#print axioms DraftClose.wilsonW_self
#print axioms DraftClose.vacuousInstance
