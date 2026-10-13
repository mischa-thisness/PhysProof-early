import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry
import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory

open MeasureTheory PhysProof PhysProof.LatticeRectangle PhysProof.WilsonPlaquetteGraph
  PhysProof.WilsonGibbs PhysProof.WilsonConfiguration

namespace DegenScratch

/-- Holonomy of a reversed walk is the inverse holonomy. -/
theorem loopHolonomy_reverseWalk {N d L : ℕ} (U : ConfigSpace N (Edge d L))
    (l : List (Edge d L × Bool)) :
    loopHolonomy U (reverseWalk l) = (loopHolonomy U l)⁻¹ := by
  induction l with
  | nil => simp [reverseWalk]
  | cons e t ih =>
    have h : reverseWalk (e :: t) = reverseWalk t ++ [(e.1, !e.2)] := by
      simp [reverseWalk]
    rw [h, loopHolonomy_append, ih, loopHolonomy_cons, loopHolonomy_cons,
      loopHolonomy_nil, mul_one, mul_inv_rev]
    congr 1
    obtain ⟨e, b⟩ := e
    cases b <;> simp [edgeFactor]

theorem forwardLeg_zero {d L : ℕ} (x : Site d L) (μ : Fin d) :
    forwardLeg x μ 0 = [] := by simp [forwardLeg]

theorem forwardLeg_add {d L : ℕ} (x : Site d L) (μ : Fin d) (a b : ℕ) :
    forwardLeg x μ (a + b) = forwardLeg x μ a ++ forwardLeg (shiftBy x μ a) μ b := by
  simp only [forwardLeg, List.range_add, List.map_append, List.map_map]
  congr 1
  apply List.map_congr_left
  intro k _
  simp [shiftBy_add]

/-- A loop with trivial holonomy everywhere has expectation exactly one (N > 0),
for every action `P` and every real coupling `β`. -/
theorem loopExpectation_eq_one_of_trivial {N d L : ℕ} [NeZero L] (hN : 0 < N)
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ) (l : List (Edge d L × Bool))
    (h : ∀ U : ConfigSpace N (Edge d L), loopHolonomy U l = 1) :
    loopExpectation (N := N) P β l = 1 := by
  haveI := wilsonGibbs_isProbability (N := N) (E := Edge d L) P β
  have hobs : ∀ U, loopObservable (N := N) l U = 1 := fun U => by
    have : loopObservable (N := N) l U =
        loopObservable (N := N) ([] : List (Edge d L × Bool)) U := by
      simp only [loopObservable, h U, loopHolonomy_nil]
    rw [this, loopObservable_nil hN]
  unfold loopExpectation
  simp [hobs]

/-- (a) **μ = ν: complete backtracking.** For every action, coupling, base site and
extents, the "rectangle" in the degenerate plane (μ, μ) has expectation exactly 1. -/
theorem wilsonW_self {N d L : ℕ} [NeZero L] (hN : 0 < N)
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ) (x : Site d L) (μ : Fin d)
    (I J : ℕ) : wilsonW (N := N) P β x μ μ I J = 1 := by
  unfold wilsonW
  apply loopExpectation_eq_one_of_trivial hN
  intro U
  have key : forwardLeg x μ I ++ forwardLeg (shiftBy x μ I) μ J =
      forwardLeg x μ J ++ forwardLeg (shiftBy x μ J) μ I := by
    rw [← forwardLeg_add, ← forwardLeg_add, Nat.add_comm]
  have hk := congrArg (loopHolonomy U) key
  simp only [loopHolonomy_append] at hk
  simp only [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk]
  rw [hk]
  simp

/-- (c) **Zero width:** `W(I,0) = 1` (any μ, ν; in particular μ ≠ ν). -/
theorem wilsonW_I_zero {N d L : ℕ} [NeZero L] (hN : 0 < N)
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ) (x : Site d L) (μ ν : Fin d)
    (I : ℕ) : wilsonW (N := N) P β x μ ν I 0 = 1 := by
  unfold wilsonW
  apply loopExpectation_eq_one_of_trivial hN
  intro U
  simp [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk, forwardLeg_zero]

/-- (c) **Zero length:** `W(0,J) = 1` (any μ, ν; in particular μ ≠ ν). -/
theorem wilsonW_zero_J {N d L : ℕ} [NeZero L] (hN : 0 < N)
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ) (x : Site d L) (μ ν : Fin d)
    (J : ℕ) : wilsonW (N := N) P β x μ ν 0 J = 1 := by
  unfold wilsonW
  apply loopExpectation_eq_one_of_trivial hN
  intro U
  simp [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk, forwardLeg_zero]

/-- (b) **The vacuous instance.** `μ = ν = 0`: every field proved, NO coupling
hypothesis used. The expectation field is literally `wilsonW` on the side-4,
d = 4, SU(2) full-action torus. -/
noncomputable def degenerateInstance (β : ℝ) : Constructive.WilsonLoopExpectation where
  expectation := wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 0
  expectation_pos := fun I J => by rw [wilsonW_self (by norm_num)]; norm_num
  expectation_le_one := fun I J => (abs_le.mp (abs_wilsonW_le_one _ _ _ _ _ _ _)).2

/-- (b') The same vacuous instance, dressed with an UNUSED `0 < β` binder so that
"the β > 0 hypothesis is visible in the instance's type" also holds literally. -/
noncomputable def degenerateInstanceDressed (β : ℝ) (_hβ : 0 < β) :
    Constructive.WilsonLoopExpectation :=
  degenerateInstance β

-- the verify clause's "expectation field is defeq to wilsonW at a concrete lattice"
example (β : ℝ) (hβ : 0 < β) :
    (degenerateInstanceDressed β hβ).expectation =
      wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 0 := rfl

-- and the vacuous instance is genuinely constant 1 (it carries no information)
example (β : ℝ) (I J : ℕ) : (degenerateInstance β).expectation I J = 1 :=
  wilsonW_self (by norm_num) _ _ _ _ _ _

/-- (d) **Unit square, μ ≠ ν, full side-4 SU(2) action, β > 0: strictly positive.**
For μ > ν the square is the reverse orientation of the (ν, μ) plaquette. -/
theorem wilsonW_one_one_pos {β : ℝ} (hβ : 0 < β) (x : Site 4 4) (μ ν : Fin 4)
    (hμν : μ ≠ ν) : 0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν 1 1 := by
  rw [wilsonW_one_one]
  rcases lt_or_gt_of_ne hμν with h | h
  · exact WilsonTorusSymmetry.four_plaqExpectation_pos hβ (x, ⟨(μ, ν), h⟩)
  · have heq : plaqExpectation (N := 2) (torusPlaquettes 4 4) β
        ![((x, μ), true), ((shift x μ, ν), true), ((shift x ν, μ), false), ((x, ν), false)] =
        plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple (x, ⟨(ν, μ), h⟩)) := by
      unfold plaqExpectation
      congr 1
      funext U
      change WilsonTorusSymmetry.normalizedTrace (WilsonTorusSymmetry.squareHolonomy U x μ ν) =
        WilsonTorusSymmetry.normalizedTrace (WilsonTorusSymmetry.squareHolonomy U x ν μ)
      rw [WilsonTorusSymmetry.squareHolonomy_swap U x μ ν, WilsonTorusSymmetry.normalizedTrace_inv]
    rw [heq]
    exact WilsonTorusSymmetry.four_plaqExpectation_pos hβ (x, ⟨(ν, μ), h⟩)

end DegenScratch

#print axioms DegenScratch.wilsonW_self
#print axioms DegenScratch.wilsonW_I_zero
#print axioms DegenScratch.wilsonW_zero_J
#print axioms DegenScratch.degenerateInstance
#print axioms DegenScratch.degenerateInstanceDressed
#print axioms DegenScratch.wilsonW_one_one_pos
