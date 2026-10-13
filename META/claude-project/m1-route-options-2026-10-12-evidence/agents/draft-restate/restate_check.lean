import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry
import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory

open PhysProof PhysProof.LatticeRectangle PhysProof.WilsonPlaquetteGraph PhysProof.WilsonGibbs
open PhysProof.WilsonConfiguration

namespace DraftRestate

def M1MissingTheorem : Prop :=
  ∀ (β : ℝ), 0 < β → ∀ (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν →
    ∀ I J : ℕ, 0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J

/-! ## (A) Claim (2): with μ = ν the rectangle backtracks, W ≡ 1, and the
current U4b-iii verify clause is met by a vacuous instance. -/

theorem forwardLeg_add {d L : ℕ} (x : Site d L) (μ : Fin d) (m n : ℕ) :
    forwardLeg x μ (m + n) = forwardLeg x μ m ++ forwardLeg (shiftBy x μ m) μ n := by
  simp only [forwardLeg, List.range_add, List.map_append, List.map_map]
  congr 1
  apply List.map_congr_left
  intro k _
  simp [Function.comp, shiftBy_add]

theorem loopHolonomy_reverseWalk {N d L : ℕ} (U : ConfigSpace N (Edge d L))
    (l : List (Edge d L × Bool)) :
    loopHolonomy U (reverseWalk l) = (loopHolonomy U l)⁻¹ := by
  induction l with
  | nil => simp [reverseWalk]
  | cons eb l ih =>
    have hr : reverseWalk (eb :: l) = reverseWalk l ++ [(eb.1, !eb.2)] := by
      simp [reverseWalk]
    rw [hr, loopHolonomy_append, ih,
      show loopHolonomy U (eb :: l) = edgeFactor U eb * loopHolonomy U l from rfl,
      mul_inv_rev]
    congr 1
    rcases eb with ⟨e, b⟩
    cases b <;> simp [loopHolonomy, edgeFactor]

theorem loopHolonomy_rectangle_diag {N d L : ℕ} (U : ConfigSpace N (Edge d L))
    (x : Site d L) (μ : Fin d) (I J : ℕ) :
    loopHolonomy U (rectangleLoop x μ μ I J) = 1 := by
  have h1 : loopHolonomy U (forwardLeg x μ I) *
        loopHolonomy U (forwardLeg (shiftBy x μ I) μ J) =
      loopHolonomy U (forwardLeg x μ J) *
        loopHolonomy U (forwardLeg (shiftBy x μ J) μ I) := by
    rw [← loopHolonomy_append, ← loopHolonomy_append, ← forwardLeg_add,
      ← forwardLeg_add, Nat.add_comm]
  simp only [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk]
  rw [h1]
  group

theorem wilsonW_diag {d L : ℕ} [NeZero L] (P : Finset (Fin 4 → Edge d L × Bool))
    (β : ℝ) (x : Site d L) (μ : Fin d) (I J : ℕ) :
    wilsonW (N := 2) P β x μ μ I J = 1 := by
  haveI := wilsonGibbs_isProbability (N := 2) (E := Edge d L) P β
  have h : ∀ U : ConfigSpace 2 (Edge d L),
      loopObservable (N := 2) (rectangleLoop x μ μ I J) U = 1 := fun U => by
    have h0 := loopObservable_nil (N := 2) (E := Edge d L) (by decide) U
    unfold loopObservable at h0 ⊢
    rw [loopHolonomy_rectangle_diag]
    simpa using h0
  simp [wilsonW, loopExpectation, h]

/-- The current verify clause, met literally by a degenerate (μ = ν) loop:
expectation defeq to `wilsonW` at a concrete lattice, `expectation_pos`
proved, `0 < β` in the type — and `hβ` is never used. -/
noncomputable def vacuousInstance (β : ℝ) (_hβ : 0 < β) :
    Constructive.WilsonLoopExpectation where
  expectation := wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 0
  expectation_pos := fun I J => by rw [wilsonW_diag]; norm_num
  expectation_le_one := fun I J => by rw [wilsonW_diag]

/-! ## (B) The restated finite-volume target (option i, as a theorem
about `wilsonW`, not a free-`expectation` structure). -/

/-- Non-wrapped rectangles only: `I, J < L` (here `L = 4`). -/
def M1RestatedTarget : Prop :=
  ∀ (β : ℝ), 0 < β → ∀ (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν →
    ∀ I J : ℕ, I < 4 → J < 4 →
      0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J

/-- As a proposition the restated target asks for LESS than M1MissingTheorem. -/
theorem restated_of_missing (h : M1MissingTheorem) : M1RestatedTarget :=
  fun β hβ x μ ν hμν I J _ _ => h β hβ x μ ν hμν I J

/-- The finite-volume consumer shape the target would feed: β and the
range are in the TYPE, `expectation` is pinned to the constructed `wilsonW`. -/
structure TorusWilsonLoopExpectation (L : ℕ) [NeZero L] where
  β : ℝ
  β_pos : 0 < β
  x : Site 4 L
  μ : Fin 4
  ν : Fin 4
  hμν : μ ≠ ν
  expectation_pos : ∀ I J : ℕ, I < L → J < L →
    0 < wilsonW (N := 2) (torusPlaquettes 4 L) β x μ ν I J

noncomputable example (h : M1RestatedTarget) (β : ℝ) (hβ : 0 < β) :
    TorusWilsonLoopExpectation 4 :=
  ⟨β, hβ, 0, 0, 1, by decide, fun I J hI hJ => h β hβ 0 0 1 (by decide) I J hI hJ⟩

/-! ## (C) What is reachable TODAY inside the restated range: only (1,1)
(and the backtracking I = 0 / J = 0 rows). -/

example {β : ℝ} (hβ : 0 < β) :
    0 < wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 1 1 1 := by
  rw [wilsonW_one_one]
  have := WilsonTorusSymmetry.four_plaqExpectation_pos hβ (0, ⟨(0, 1), by decide⟩)
  simpa [plaqTuple] using this

end DraftRestate

#print axioms DraftRestate.vacuousInstance
#print axioms DraftRestate.restated_of_missing
