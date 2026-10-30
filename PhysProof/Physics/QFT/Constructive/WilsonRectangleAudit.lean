import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry
import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory

/-!
# Wilson rectangle audit: backtracking, boundary rows, and the unit square

The zero-area rows and coincident-direction case have expectation exactly one
because their holonomy cancels pointwise, independently of the action and
coupling. They supply boundary values for the finite-box reflection-positivity
programme, while also exposing a degenerate way to inhabit the existing
`WilsonLoopExpectation` interface. That inhabitant is only an anonymous control.

For distinct directions, the unit rectangle is genuinely positive at positive
coupling on the full SU(2), dimension-four, side-four torus. This ports the
scratch audit into production without asserting positivity for larger rectangles.
All existing geometry, measures and theorem statements are unchanged.
-/

set_option autoImplicit false
noncomputable section

open MeasureTheory PhysProof PhysProof.LatticeRectangle PhysProof.WilsonPlaquetteGraph
  PhysProof.WilsonGibbs PhysProof.WilsonConfiguration

namespace PhysProof.WilsonRectangleAudit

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

/-- A forward leg of zero extent has no links. -/
theorem forwardLeg_zero {d L : ℕ} (x : Site d L) (μ : Fin d) :
    forwardLeg x μ 0 = [] := by simp [forwardLeg]

/-- Concatenating collinear forward legs adds their extents. -/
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

/-- **μ = ν: complete backtracking.** For every action, coupling, base site and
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

/-- **Zero width:** `W(I,0) = 1` (any μ, ν; in particular μ ≠ ν). -/
theorem wilsonW_I_zero {N d L : ℕ} [NeZero L] (hN : 0 < N)
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ) (x : Site d L) (μ ν : Fin d)
    (I : ℕ) : wilsonW (N := N) P β x μ ν I 0 = 1 := by
  unfold wilsonW
  apply loopExpectation_eq_one_of_trivial hN
  intro U
  simp [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk, forwardLeg_zero]

/-- **Zero length:** `W(0,J) = 1` (any μ, ν; in particular μ ≠ ν). -/
theorem wilsonW_zero_J {N d L : ℕ} [NeZero L] (hN : 0 < N)
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ) (x : Site d L) (μ ν : Fin d)
    (J : ℕ) : wilsonW (N := N) P β x μ ν 0 J = 1 := by
  unfold wilsonW
  apply loopExpectation_eq_one_of_trivial hN
  intro U
  simp [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk, forwardLeg_zero]

/-- **Degenerate-by-design control, not an instance of the intended rectangle law.**
The `μ = ν` backtracking case meets the old interface at every coupling. Keep
this as an anonymous example so it cannot serve as a named M1 construction. -/
example (β : ℝ) : Constructive.WilsonLoopExpectation where
  expectation := wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 0
  expectation_pos := fun I J => by rw [wilsonW_self (by norm_num)]; norm_num
  expectation_le_one := fun I J => (abs_le.mp (abs_wilsonW_le_one _ _ _ _ _ _ _)).2

/-- **Unit square, μ ≠ ν, full side-4 SU(2) action, β > 0: strictly positive.**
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
      apply MeasureTheory.integral_congr_ae
      filter_upwards [] with U
      change WilsonTorusSymmetry.normalizedTrace (WilsonTorusSymmetry.squareHolonomy U x μ ν) =
        WilsonTorusSymmetry.normalizedTrace (WilsonTorusSymmetry.squareHolonomy U x ν μ)
      rw [WilsonTorusSymmetry.squareHolonomy_swap U x μ ν, WilsonTorusSymmetry.normalizedTrace_inv]
    rw [heq]
    exact WilsonTorusSymmetry.four_plaqExpectation_pos hβ (x, ⟨(ν, μ), h⟩)

/-! ## Concrete controls and kernel guards -/

-- Both directed orderings occur: the second exercises inverse-holonomy trace invariance.
example : 0 < wilsonW (N := 2) (torusPlaquettes 4 4) (1 / 320)
    (![2, 1, 0, 0] : Site 4 4) 0 1 1 1 :=
  wilsonW_one_one_pos (by norm_num) _ _ _ (by decide)

example : 0 < wilsonW (N := 2) (torusPlaquettes 4 4) (1 / 320)
    (![2, 1, 0, 0] : Site 4 4) 1 0 1 1 :=
  wilsonW_one_one_pos (by norm_num) _ _ _ (by decide)

example (β : ℝ) : wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 1 4 0 = 1 :=
  wilsonW_I_zero (by norm_num) _ _ _ _ _ _

example (β : ℝ) : wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 1 0 4 = 1 :=
  wilsonW_zero_J (by norm_num) _ _ _ _ _ _

example (β : ℝ) : wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 0 5 5 = 1 :=
  wilsonW_self (by norm_num) _ _ _ _ _ _

/-- The strict-positive coupling hypothesis has a concrete Haar-zero boundary. -/
theorem unit_square_haar_control :
    wilsonW (N := 2) (torusPlaquettes 4 4) 0 0 0 1 1 1 = 0 := by
  rw [wilsonW_one_one]
  exact WilsonFullPlaquetteSign.four_plaqExpectation_zero _
    (0, ⟨((0 : Fin 4), (1 : Fin 4)), by decide⟩)

example : ¬ 0 < wilsonW (N := 2) (torusPlaquettes 4 4) 0 0 0 1 1 1 := by
  rw [unit_square_haar_control]
  exact lt_irrefl _

#check @loopHolonomy_reverseWalk
#check @forwardLeg_add
#check @wilsonW_self
#check @wilsonW_I_zero
#check @wilsonW_zero_J
#check @wilsonW_one_one_pos

assert_no_sorry wilsonW_self
assert_no_sorry wilsonW_I_zero
assert_no_sorry wilsonW_zero_J
assert_no_sorry wilsonW_one_one_pos
assert_pure_kernel loopHolonomy_reverseWalk
assert_pure_kernel forwardLeg_zero
assert_pure_kernel forwardLeg_add
assert_pure_kernel loopExpectation_eq_one_of_trivial
assert_pure_kernel wilsonW_self
assert_pure_kernel wilsonW_I_zero
assert_pure_kernel wilsonW_zero_J
assert_pure_kernel wilsonW_one_one_pos
assert_pure_kernel unit_square_haar_control
#print axioms wilsonW_self
#print axioms wilsonW_I_zero
#print axioms wilsonW_zero_J
#print axioms wilsonW_one_one_pos
#print axioms unit_square_haar_control

end PhysProof.WilsonRectangleAudit
