import PhysProof.Physics.Quantum.GridEntropyConditional

/-!
# Region perturbations of actual grid information expressions

For one normalized global pure vector, change A to A' while holding B fixed.
Writing D = A ∆ A', the conditional-entropy difference changes by at most
S(D \ B), and the mutual-information expression changes by at most
S(D) + S(D \ B). The corresponding cardinality constants are one and two.

The regions may overlap. Removing B can increase entropy, so the second term
cannot generally be replaced by S(D). Actual Bell controls refute the resulting
entropy-only 2*S(D) bound for both expressions, and attain the cardinal constants.
These are explicit entropy expressions, with no new information definitions or
geometric target import. No state-continuity, mixed-global extension, Hamiltonian,
gap or area-law claim is made. No positivity of the natural local dimension is
required beyond the actual normalized-state premise.
-/
set_option autoImplicit false
noncomputable section
open scoped symmDiff
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

private theorem union_symmDiff_union (A A' B : Finset (Vertex L)) :
    (A ∪ B) ∆ (A' ∪ B) = (A ∆ A') \ B := by
  ext v
  simp only [Finset.mem_symmDiff, Finset.mem_union, Finset.mem_sdiff]
  tauto

/-- Changing A with the conditioner B fixed costs only the entropy of the
changed sites outside B, without a disjointness premise. -/
theorem abs_vonNeumannEntropy_conditional_region_sub_le
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A A' B : Finset (Vertex L)) :
    |(vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω B) -
      (vonNeumannEntropy Ω (A' ∪ B) - vonNeumannEntropy Ω B)| ≤
      vonNeumannEntropy Ω ((A ∆ A') \ B) := by
  have h := abs_vonNeumannEntropy_sub_le_symmDiff Ω hΩ (A ∪ B) (A' ∪ B)
  rw [union_symmDiff_union] at h
  convert h using 1
  congr 1
  ring

/-- The conditional bound counts only changed sites outside the fixed conditioner. -/
theorem abs_vonNeumannEntropy_conditional_region_sub_le_card
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A A' B : Finset (Vertex L)) :
    |(vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω B) -
      (vonNeumannEntropy Ω (A' ∪ B) - vonNeumannEntropy Ω B)| ≤
      ((A ∆ A') \ B).card * Real.log q :=
  (abs_vonNeumannEntropy_conditional_region_sub_le Ω hΩ A A' B).trans
    (vonNeumannEntropy_le_volume Ω hΩ ((A ∆ A') \ B))

/-- Mutual information's entropy expression has two distinct region-change costs;
the second is essential when regions overlap. -/
theorem abs_vonNeumannEntropy_mutual_region_sub_le
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A A' B : Finset (Vertex L)) :
    |(vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B)) -
      (vonNeumannEntropy Ω A' + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A' ∪ B))| ≤
      vonNeumannEntropy Ω (A ∆ A') + vonNeumannEntropy Ω ((A ∆ A') \ B) := by
  have hA := abs_vonNeumannEntropy_sub_le_symmDiff Ω hΩ A A'
  have hU := abs_vonNeumannEntropy_sub_le_symmDiff Ω hΩ (A ∪ B) (A' ∪ B)
  rw [union_symmDiff_union] at hU
  obtain ⟨hAl, hAr⟩ := abs_le.mp hA
  obtain ⟨hUl, hUr⟩ := abs_le.mp hU
  apply abs_le.mpr
  constructor <;> linarith

/-- Changing one region costs at most twice its changed-site cardinality times log q. -/
theorem abs_vonNeumannEntropy_mutual_region_sub_le_card
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A A' B : Finset (Vertex L)) :
    |(vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B)) -
      (vonNeumannEntropy Ω A' + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A' ∪ B))| ≤
      2 * (A ∆ A').card * Real.log q := by
  refine (abs_vonNeumannEntropy_mutual_region_sub_le Ω hΩ A A' B).trans ?_
  have hD := vonNeumannEntropy_le_volume Ω hΩ (A ∆ A')
  have hE := vonNeumannEntropy_le_volume Ω hΩ ((A ∆ A') \ B)
  have hc : (((A ∆ A') \ B).card : ℝ) ≤ (A ∆ A').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : (A ∆ A') \ B ⊆ A ∆ A')
  have hm := mul_le_mul_of_nonneg_right hc (Real.log_natCast_nonneg q)
  nlinarith

-- One changed Bell endpoint attains the mutual-information factor two.
example :
    let E : Finset (Vertex 2) := {(0, 1)}
    |(vonNeumannEntropy bellGridState ∅ + vonNeumannEntropy bellGridState Eᶜ -
        vonNeumannEntropy bellGridState (∅ ∪ Eᶜ)) -
      (vonNeumannEntropy bellGridState E + vonNeumannEntropy bellGridState Eᶜ -
        vonNeumannEntropy bellGridState (E ∪ Eᶜ))| =
      2 * (∅ ∆ E).card * Real.log 2 := by
  dsimp only
  have hp : 0 ≤ Real.log 2 := Real.log_natCast_nonneg 2
  simp [Finset.symmDiff_def, vonNeumannEntropy_empty _ bellGridState_norm,
    vonNeumannEntropy_univ _ bellGridState_norm,
    vonNeumannEntropy_compl _ bellGridState_norm, bellGridState_entropy]
  ring_nf
  simp [abs_of_nonneg hp]

-- With one changed site, actual conditional changes attain both signed log-two values.
example :
    let E : Finset (Vertex 2) := {(0, 1)}
    ((vonNeumannEntropy bellGridState (E ∪ ∅) - vonNeumannEntropy bellGridState ∅) -
      (vonNeumannEntropy bellGridState (∅ ∪ ∅) - vonNeumannEntropy bellGridState ∅)) =
        Real.log 2 ∧
    ((vonNeumannEntropy bellGridState (E ∪ Eᶜ) - vonNeumannEntropy bellGridState Eᶜ) -
      (vonNeumannEntropy bellGridState (∅ ∪ Eᶜ) - vonNeumannEntropy bellGridState Eᶜ)) =
        -Real.log 2 := by
  simp [vonNeumannEntropy_empty _ bellGridState_norm,
    vonNeumannEntropy_univ _ bellGridState_norm,
    vonNeumannEntropy_compl _ bellGridState_norm, bellGridState_entropy]

-- S(univ)=0 does not control mutual-information changes under arbitrary overlap.
example :
    let E : Finset (Vertex 2) := {(0, 1)}
    ¬ (|(vonNeumannEntropy bellGridState ∅ + vonNeumannEntropy bellGridState E -
          vonNeumannEntropy bellGridState (∅ ∪ E)) -
        (vonNeumannEntropy bellGridState Finset.univ + vonNeumannEntropy bellGridState E -
          vonNeumannEntropy bellGridState (Finset.univ ∪ E))| ≤
      2 * vonNeumannEntropy bellGridState (∅ ∆ Finset.univ)) := by
  have hp : 0 < Real.log 2 := Real.log_pos (by norm_num)
  simp [Finset.symmDiff_def,
    vonNeumannEntropy_empty _ bellGridState_norm,
    vonNeumannEntropy_univ _ bellGridState_norm, bellGridState_entropy,
    abs_of_pos hp, hp]

-- The same entropy-only 2*S(D) shortcut fails for the conditional expression too.
example :
    let E : Finset (Vertex 2) := {(0, 1)}
    ¬ (|(vonNeumannEntropy bellGridState (∅ ∪ E) - vonNeumannEntropy bellGridState E) -
        (vonNeumannEntropy bellGridState (Finset.univ ∪ E) - vonNeumannEntropy bellGridState E)| ≤
      2 * vonNeumannEntropy bellGridState (∅ ∆ Finset.univ)) := by
  have hp : 0 < Real.log 2 := Real.log_pos (by norm_num)
  simp [Finset.symmDiff_def,
    vonNeumannEntropy_univ _ bellGridState_norm, bellGridState_entropy,
    abs_of_pos hp, hp]

-- Actual product states give zero changes in both expressions.
example (c : Configuration L q) (A A' B : Finset (Vertex L)) :
    |(vonNeumannEntropy (productGround c) (A ∪ B) - vonNeumannEntropy (productGround c) B) -
      (vonNeumannEntropy (productGround c) (A' ∪ B) - vonNeumannEntropy (productGround c) B)| = 0 ∧
    |(vonNeumannEntropy (productGround c) A + vonNeumannEntropy (productGround c) B -
        vonNeumannEntropy (productGround c) (A ∪ B)) -
      (vonNeumannEntropy (productGround c) A' + vonNeumannEntropy (productGround c) B -
        vonNeumannEntropy (productGround c) (A' ∪ B))| = 0 := by simp

-- No region change gives zero, independently of normalization.
example (Ω : State L q) (A B : Finset (Vertex L)) :
    |(vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω B) -
      (vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω B)| = 0 ∧
    |(vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B)) -
      (vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B))| = 0 := by simp

-- Changes entirely inside B cannot change the conditional expression.
example (Ω : State L q) (A A' B : Finset (Vertex L)) (hA : A ⊆ B) (hA' : A' ⊆ B) :
    |(vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω B) -
      (vonNeumannEntropy Ω (A' ∪ B) - vonNeumannEntropy Ω B)| = 0 := by
  rw [Finset.union_eq_right.mpr hA, Finset.union_eq_right.mpr hA']
  simp

-- Directly instantiate the factor-two theorem on the same normalized Bell vector.
example :
    |(vonNeumannEntropy bellGridState ∅ + vonNeumannEntropy bellGridState {(0, 1)}ᶜ -
        vonNeumannEntropy bellGridState (∅ ∪ {(0, 1)}ᶜ)) -
      (vonNeumannEntropy bellGridState {(0, 1)} + vonNeumannEntropy bellGridState {(0, 1)}ᶜ -
        vonNeumannEntropy bellGridState ({(0, 1)} ∪ {(0, 1)}ᶜ))| ≤
      2 * (∅ ∆ ({(0, 1)} : Finset (Vertex 2))).card * Real.log 2 :=
  abs_vonNeumannEntropy_mutual_region_sub_le_card bellGridState bellGridState_norm _ _ _

#check abs_vonNeumannEntropy_conditional_region_sub_le
#check abs_vonNeumannEntropy_conditional_region_sub_le_card
#check abs_vonNeumannEntropy_mutual_region_sub_le
#check abs_vonNeumannEntropy_mutual_region_sub_le_card
assert_pure_kernel abs_vonNeumannEntropy_conditional_region_sub_le
assert_pure_kernel abs_vonNeumannEntropy_conditional_region_sub_le_card
assert_pure_kernel abs_vonNeumannEntropy_mutual_region_sub_le
assert_pure_kernel abs_vonNeumannEntropy_mutual_region_sub_le_card
#print axioms abs_vonNeumannEntropy_conditional_region_sub_le
#print axioms abs_vonNeumannEntropy_mutual_region_sub_le
#print axioms abs_vonNeumannEntropy_mutual_region_sub_le_card
end PhysProof.GridQuantumState
