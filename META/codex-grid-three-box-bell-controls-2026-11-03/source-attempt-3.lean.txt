import PhysProof.Targets.GridIsoperimetry
import PhysProof.Targets.GridBellLayerEntropy

/-!
# Positive information with three distinct proper boxes

On the three-by-three qubit grid, the complement of the upper-left two-by-two
box meets every row and column. Two disjoint Bell edges connect that region to
separate singleton boxes at (1,1) and (0,1). The remaining sites (0,0) and (1,0)
form a nonempty pure conditioner. All four regions are nonempty and disjoint.

The actual executed Bell layer has mutual information four times log two
between the outside region and the two singletons together. Its complementary-
union conditional mutual information has the same positive value; each singleton
separately has mutual information two times log two with the outside region.

The three boxes are proper and distinct, with the singleton boxes contained in
the larger box. They are not pairwise-disjoint boxes. These are concrete positive
controls, not a general three-box bound, a bound-sharpness claim, or a new claim
about arbitrary gapped ground states.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- The box whose complement meets every grid row and column. -/
def threeBoxBellBox1 : Finset (Vertex 3) :=
  ({0, 1} : Finset (Fin 3)).product {0, 1}

/-- The first singleton support box. -/
def threeBoxBellBox2 : Finset (Vertex 3) :=
  ({1} : Finset (Fin 3)).product {1}

/-- The second singleton support box, distinct from the first. -/
def threeBoxBellBox3 : Finset (Vertex 3) :=
  ({0} : Finset (Fin 3)).product {1}

def threeBoxBellF : Finset (Vertex 3) := threeBoxBellBox1ᶜ

def threeBoxBellG : Finset (Vertex 3) := threeBoxBellBox2

def threeBoxBellH : Finset (Vertex 3) := threeBoxBellBox3

/-- The actual complementary conditioner, namely the sites (0,0) and (1,0). -/
def threeBoxBellK : Finset (Vertex 3) :=
  (threeBoxBellF ∪ (threeBoxBellG ∪ threeBoxBellH))ᶜ

private def firstBellEdge : Edge 3 :=
  ⟨((1, 1), (1, 2)), Or.inr ⟨rfl, rfl⟩⟩

private def secondBellEdge : Edge 3 :=
  ⟨((0, 1), (0, 2)), Or.inr ⟨rfl, rfl⟩⟩

private theorem bellEdges_disjoint :
    [firstBellEdge, secondBellEdge].Pairwise
      (fun e f => Disjoint (EdgeSites e) (EdgeSites f)) := by
  simp [EdgeSites, firstBellEdge, secondBellEdge]

/-- Execute both disjoint Bell gates on the all-zero product state. -/
def threeBoxBellState : State 3 2 :=
  bellLayerState [firstBellEdge, secondBellEdge] bellEdges_disjoint

/-- Every box excludes row two and column two, all are distinct, and the exact
support/complement relations hold. The two small boxes are nested in the large one. -/
theorem threeBoxBell_boxes :
    (∀ B ∈ [threeBoxBellBox1, threeBoxBellBox2, threeBoxBellBox3],
      (∀ i : Fin 3, (i, 2) ∉ B) ∧ (∀ j : Fin 3, (2, j) ∉ B)) ∧
    [threeBoxBellBox1, threeBoxBellBox2, threeBoxBellBox3].Pairwise (fun B C => B ≠ C) ∧
    threeBoxBellBox2 ⊆ threeBoxBellBox1 ∧ threeBoxBellBox3 ⊆ threeBoxBellBox1 ∧
    threeBoxBellFᶜ = threeBoxBellBox1 ∧
    threeBoxBellG = threeBoxBellBox2 ∧ threeBoxBellH = threeBoxBellBox3 := by
  refine ⟨?_, by decide, by decide, by decide, by decide, rfl, rfl⟩
  intro B hB
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hB
  rcases hB with rfl | rfl | rfl <;> constructor <;> decide

/-- Four genuinely nonempty disjoint regions cover the grid. The outside region
meets every row and column; the conditioner contains two spectator sites. -/
theorem threeBoxBell_partition :
    [threeBoxBellF, threeBoxBellG, threeBoxBellH, threeBoxBellK].Pairwise Disjoint ∧
    (∀ A ∈ [threeBoxBellF, threeBoxBellG, threeBoxBellH, threeBoxBellK], A.Nonempty) ∧
    threeBoxBellF ∪ (threeBoxBellG ∪ threeBoxBellH) ∪ threeBoxBellK = Finset.univ ∧
    threeBoxBellK = {(0, 0), (1, 0)} ∧
    (∀ i : Fin 3, ∃ j, (i, j) ∈ threeBoxBellF) ∧
    (∀ j : Fin 3, ∃ i, (i, j) ∈ threeBoxBellF) ∧
    threeBoxBellF.card = 5 ∧ threeBoxBellG.card = 1 ∧
    threeBoxBellH.card = 1 ∧ threeBoxBellK.card = 2 := by
  refine ⟨by decide, ?_, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide, by decide⟩
  intro A hA
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hA
  rcases hA with rfl | rfl | rfl | rfl <;> decide

theorem threeBoxBellState_norm : ‖threeBoxBellState‖ = 1 :=
  bellLayerState_norm _ _

/-- Exact entropies follow from the two actual crossing bits, with neither
right-hand family left as an information-free spectator. -/
theorem threeBoxBell_entropies :
    vonNeumannEntropy threeBoxBellState threeBoxBellF = 2 * Real.log 2 ∧
    vonNeumannEntropy threeBoxBellState threeBoxBellG = Real.log 2 ∧
    vonNeumannEntropy threeBoxBellState threeBoxBellH = Real.log 2 ∧
    vonNeumannEntropy threeBoxBellState threeBoxBellK = 0 ∧
    vonNeumannEntropy threeBoxBellState (threeBoxBellG ∪ threeBoxBellH) = 2 * Real.log 2 ∧
    vonNeumannEntropy threeBoxBellState (threeBoxBellF ∪ (threeBoxBellG ∪ threeBoxBellH)) = 0 ∧
    vonNeumannEntropy threeBoxBellState (threeBoxBellF ∪ threeBoxBellG) = Real.log 2 ∧
    vonNeumannEntropy threeBoxBellState (threeBoxBellF ∪ threeBoxBellH) = Real.log 2 := by
  simp only [threeBoxBellState, bellLayerState_entropy_eq_crossingCount]
  norm_num [bellEdgeLayer, edgeCrossingCount, EdgeGate.Crosses, firstBellEdge, secondBellEdge,
    threeBoxBellF, threeBoxBellG, threeBoxBellH, threeBoxBellK,
    threeBoxBellBox1, threeBoxBellBox2, threeBoxBellBox3, mul_comm]

/-- Both actual Bell pairs contribute to the union mutual information. -/
theorem threeBoxBell_mutualInformation :
    mutualInformation threeBoxBellState threeBoxBellF (threeBoxBellG ∪ threeBoxBellH) =
      4 * Real.log 2 := by
  obtain ⟨hF, _, _, _, hGH, hFGH, _, _⟩ := threeBoxBell_entropies
  rw [mutualInformation, hF, hGH, hFGH]
  ring

/-- The nonempty complementary conditioner preserves the same positive information. -/
theorem threeBoxBell_conditionalMutualInformation :
    conditionalMutualInformation threeBoxBellState threeBoxBellF
      (threeBoxBellG ∪ threeBoxBellH) threeBoxBellK = 4 * Real.log 2 := by
  have hd : Disjoint threeBoxBellF (threeBoxBellG ∪ threeBoxBellH) := by decide
  rw [threeBoxBellK, conditionalMutualInformation_compl_union_eq_mutualInformation
    _ threeBoxBellState_norm hd]
  exact threeBoxBell_mutualInformation

/-- Each singleton independently shares positive information with the outside region. -/
theorem threeBoxBell_each_family_information :
    mutualInformation threeBoxBellState threeBoxBellF threeBoxBellG = 2 * Real.log 2 ∧
    mutualInformation threeBoxBellState threeBoxBellF threeBoxBellH = 2 * Real.log 2 := by
  obtain ⟨hF, hG, hH, _, _, _, hFG, hFH⟩ := threeBoxBell_entropies
  constructor
  · rw [mutualInformation, hF, hG, hFG]
    ring
  · rw [mutualInformation, hF, hH, hFH]
    ring

/-- The union MI, complementary-union CMI, and both individual-family MIs are positive. -/
theorem threeBoxBell_information_pos :
    0 < mutualInformation threeBoxBellState threeBoxBellF (threeBoxBellG ∪ threeBoxBellH) ∧
    0 < conditionalMutualInformation threeBoxBellState threeBoxBellF
      (threeBoxBellG ∪ threeBoxBellH) threeBoxBellK ∧
    0 < mutualInformation threeBoxBellState threeBoxBellF threeBoxBellG ∧
    0 < mutualInformation threeBoxBellState threeBoxBellF threeBoxBellH := by
  rw [threeBoxBell_mutualInformation, threeBoxBell_conditionalMutualInformation,
    threeBoxBell_each_family_information.1, threeBoxBell_each_family_information.2]
  have hl : 0 < Real.log (2 : ℝ) := Real.log_pos (by norm_num)
  have h2 : 0 < 2 * Real.log (2 : ℝ) := mul_pos (by norm_num) hl
  have h4 : 0 < 4 * Real.log (2 : ℝ) := mul_pos (by norm_num) hl
  exact ⟨h4, h4, h2, h2⟩

-- A nonempty conditioner can be pure while the actual complementary CMI is positive.
example : threeBoxBellK.Nonempty ∧ vonNeumannEntropy threeBoxBellState threeBoxBellK = 0 ∧
    0 < conditionalMutualInformation threeBoxBellState threeBoxBellF
      (threeBoxBellG ∪ threeBoxBellH) threeBoxBellK := by
  exact ⟨by decide, threeBoxBell_entropies.2.2.2.1, threeBoxBell_information_pos.2.1⟩

-- The actual normalized state has the usual empty/full-cut endpoints as well.
example : vonNeumannEntropy threeBoxBellState ∅ = 0 ∧
    vonNeumannEntropy threeBoxBellState Finset.univ = 0 :=
  ⟨vonNeumannEntropy_empty _ threeBoxBellState_norm,
    vonNeumannEntropy_univ _ threeBoxBellState_norm⟩

#check threeBoxBellBox1
#check threeBoxBellBox2
#check threeBoxBellBox3
#check threeBoxBellF
#check threeBoxBellG
#check threeBoxBellH
#check threeBoxBellK
#check threeBoxBellState
#check threeBoxBell_boxes
#check threeBoxBell_partition
#check threeBoxBellState_norm
#check threeBoxBell_entropies
#check threeBoxBell_mutualInformation
#check threeBoxBell_conditionalMutualInformation
#check threeBoxBell_each_family_information
#check threeBoxBell_information_pos
assert_pure_kernel threeBoxBellBox1
assert_pure_kernel threeBoxBellBox2
assert_pure_kernel threeBoxBellBox3
assert_pure_kernel threeBoxBellF
assert_pure_kernel threeBoxBellG
assert_pure_kernel threeBoxBellH
assert_pure_kernel threeBoxBellK
assert_pure_kernel threeBoxBellState
assert_pure_kernel threeBoxBell_boxes
assert_pure_kernel threeBoxBell_partition
assert_pure_kernel threeBoxBellState_norm
assert_pure_kernel threeBoxBell_entropies
assert_pure_kernel threeBoxBell_mutualInformation
assert_pure_kernel threeBoxBell_conditionalMutualInformation
assert_pure_kernel threeBoxBell_each_family_information
assert_pure_kernel threeBoxBell_information_pos
#print axioms threeBoxBell_partition
#print axioms threeBoxBell_entropies
#print axioms threeBoxBell_mutualInformation
#print axioms threeBoxBell_conditionalMutualInformation

end PhysProof.GridAreaLaw
