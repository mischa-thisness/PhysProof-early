import PhysProof.Targets.GridIsoperimetry.Core

/-!
# Grid Isoperimetry — Symmetric-Difference Region & Conditioner Perturbation Stability

Second parallel arm shard of `PhysProof.Targets.GridIsoperimetry` (imports `Core` only,
elaborating concurrently with `CircuitAndFamilies` and `SeparateBoxUnions`):
- Symmetric-difference region-perturbation and conditioner-slot stability hierarchies.
- Indexed-family (`biUnion`) and finite-intersection (`Finset.inf`) perturbation
  stability, co-box Loomis-Whitney transport, and mixed perturbation combinators.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

variable {L : ℕ}

/-! ### Symmetric-Difference Region-Perturbation Stability Hierarchy

Lifting `GridEntropyRegionStability` (`abs_vonNeumannEntropy_conditional_region_sub_le` and
`abs_vonNeumannEntropy_mutual_region_sub_le`) to `conditionalEntropy`, `mutualInformation`,
`conditionalMutualInformation`, and `tripartiteInformation`, and combining with the 2D proper-box
isoperimetric inequality and `D`-bounded-use `edge_circuit` dynamical bounds. Because
`(A ∆ A') \ B ⊆ A ∆ A'` and `(A ∆ A') \ (B ∪ C) ⊆ (A ∆ A') \ C ⊆ A ∆ A'`, proper-box confinement
of the unconditioned symmetric difference `symmDiff A A'` (or `symmDiff A A' \ C` for CMI)
automatically confines every relative-complement perturbation term with zero geometric hypotheses
on the unperturbed regions `B, C`. -/

/-- **Conditional-entropy region-perturbation stability (`|S_Ω(A | B) - S_Ω(A' | B)| ≤ S_Ω((A ∆ A') \ B)`):**
Perturbing `A` to `A'` with conditioner `B` fixed changes `conditionalEntropy` by at most the
entropy of the changed sites outside `B`. -/
theorem abs_conditionalEntropy_region_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      vonNeumannEntropy Ω (symmDiff A A' \ B) :=
  abs_vonNeumannEntropy_conditional_region_sub_le Ω hΩ A A' B

/-- **Conditional-entropy region-perturbation relative-cardinality bound:**
`|S_Ω(A | B) - S_Ω(A' | B)| ≤ |(A ∆ A') \ B| * log q`. -/
theorem abs_conditionalEntropy_region_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      (symmDiff A A' \ B).card * Real.log q :=
  abs_vonNeumannEntropy_conditional_region_sub_le_card Ω hΩ A A' B

/-- **Conditional-entropy region-perturbation symmetric-difference cardinality bound:**
`|S_Ω(A | B) - S_Ω(A' | B)| ≤ |A ∆ A'| * log q`. -/
theorem abs_conditionalEntropy_region_sub_le_card_symmDiff
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      (symmDiff A A').card * Real.log q := by
  refine (abs_conditionalEntropy_region_sub_le_card Ω hΩ A A' B).trans ?_
  have hc : ((symmDiff A A' \ B).card : ℝ) ≤ (symmDiff A A').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : symmDiff A A' \ B ⊆ symmDiff A A')
  exact mul_le_mul_of_nonneg_right hc (Real.log_natCast_nonneg q)

/-- **Disjoint-perturbation conditional-entropy stability:**
When `Disjoint (symmDiff A A') B`, `|S_Ω(A | B) - S_Ω(A' | B)| ≤ S_Ω(A ∆ A')`. -/
theorem abs_conditionalEntropy_region_sub_le_vonNeumannEntropy_of_disjoint
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {A A' B : Finset (Vertex L)} (hD : Disjoint (symmDiff A A') B) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      vonNeumannEntropy Ω (symmDiff A A') := by
  have h := abs_conditionalEntropy_region_sub_le Ω hΩ A A' B
  rwa [Finset.sdiff_eq_self_of_disjoint hD] at h

/-- **Proper-box boundary-area bound on conditional-entropy region perturbation:**
When `symmDiff A A' \ B` is supported in a proper 2D box `R × S`,
`|S_Ω(A | B) - S_Ω(A' | B)| ≤ (min(|S|, |R|) * log q) * boundary ((A ∆ A') \ B)`. -/
theorem abs_conditionalEntropy_region_sub_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ B → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ B → i ∈ R) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff A A' \ B) :=
  (abs_conditionalEntropy_region_sub_le Ω hΩ A A' B).trans
    (vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
      Ω hΩ (symmDiff A A' \ B) S R hproperS hproperR hS hR)

/-- **Bounded-use edge-circuit boundary-area bound on conditional-entropy region perturbation:**
For any `D`-bounded-use edge-circuit state `Ω`,
`|S_Ω(A | B) - S_Ω(A' | B)| ≤ (2 * D * log q) * boundary ((A ∆ A') \ B)`. -/
theorem abs_conditionalEntropy_region_sub_edge_circuit_le_boundary
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B| ≤
      (2 * D * Real.log q) * boundary (symmDiff A A' \ B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  exact (abs_conditionalEntropy_region_sub_le _ hΩ A A' B).trans
    (entropy_edge_circuit_le_boundary gs (symmDiff A A' \ B) c D hD)

/-- **Joint dynamical-and-geometric proper-box bound on conditional-entropy region perturbation:**
When `symmDiff A A' \ B` lies in a proper 2D box `R × S`, any `D`-bounded-use edge-circuit state
`Ω` satisfies
`|S_Ω(A | B) - S_Ω(A' | B)| ≤ (min (2 * D) (min |S| |R|) * log q) * boundary ((A ∆ A') \ B)`. -/
theorem abs_conditionalEntropy_region_sub_edge_circuit_le_min_depth_properBox
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ B → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ B → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        boundary (symmDiff A A' \ B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_conditionalEntropy_region_sub_edge_circuit_le_boundary gs A A' B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_conditionalEntropy_region_sub_le_min_colRow_log_bdry_of_properBox
      _ hΩ A A' B S R hproperS hproperR hS hR

/-- **Mutual-information left-region perturbation stability
(`|I_Ω(A : B) - I_Ω(A' : B)| ≤ S_Ω(A ∆ A') + S_Ω((A ∆ A') \ B)`):**
Perturbing `A` to `A'` with `B` fixed changes `mutualInformation` by at most the sum of the
entropies of `A ∆ A'` and `(A ∆ A') \ B`. -/
theorem abs_mutualInformation_region_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A' B| ≤
      vonNeumannEntropy Ω (symmDiff A A') + vonNeumannEntropy Ω (symmDiff A A' \ B) :=
  abs_vonNeumannEntropy_mutual_region_sub_le Ω hΩ A A' B

/-- **Mutual-information left-region perturbation cardinality bound:**
`|I_Ω(A : B) - I_Ω(A' : B)| ≤ 2 * |A ∆ A'| * log q`. -/
theorem abs_mutualInformation_region_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A' B| ≤
      2 * (symmDiff A A').card * Real.log q :=
  abs_vonNeumannEntropy_mutual_region_sub_le_card Ω hΩ A A' B

/-- **Mutual-information right-region perturbation stability
(`|I_Ω(A : B) - I_Ω(A : B')| ≤ S_Ω(B ∆ B') + S_Ω((B ∆ B') \ A)`):** -/
theorem abs_mutualInformation_region_sub_right_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A B'| ≤
      vonNeumannEntropy Ω (symmDiff B B') + vonNeumannEntropy Ω (symmDiff B B' \ A) := by
  rw [mutualInformation_comm Ω A B, mutualInformation_comm Ω A B']
  exact abs_mutualInformation_region_sub_le Ω hΩ B B' A

/-- **Mutual-information right-region perturbation cardinality bound:**
`|I_Ω(A : B) - I_Ω(A : B')| ≤ 2 * |B ∆ B'| * log q`. -/
theorem abs_mutualInformation_region_sub_right_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A B'| ≤
      2 * (symmDiff B B').card * Real.log q := by
  rw [mutualInformation_comm Ω A B, mutualInformation_comm Ω A B']
  exact abs_mutualInformation_region_sub_le_card Ω hΩ B B' A

/-- **Disjoint-perturbation mutual-information stability:**
When `Disjoint (symmDiff A A') B`, `|I_Ω(A : B) - I_Ω(A' : B)| ≤ 2 * S_Ω(A ∆ A')`. -/
theorem abs_mutualInformation_region_sub_le_two_vonNeumannEntropy_of_disjoint
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {A A' B : Finset (Vertex L)} (hD : Disjoint (symmDiff A A') B) :
    |mutualInformation Ω A B - mutualInformation Ω A' B| ≤
      2 * vonNeumannEntropy Ω (symmDiff A A') := by
  have h := abs_mutualInformation_region_sub_le Ω hΩ A A' B
  rw [Finset.sdiff_eq_self_of_disjoint hD] at h
  linarith

/-- **Proper-box boundary-area bound on mutual-information region perturbation:**
When `symmDiff A A'` is supported in a proper 2D box `R × S`, `(symmDiff A A') \ B` is
automatically supported in `R × S` as well (with zero geometric hypotheses on `B`), giving
`|I_Ω(A : B) - I_Ω(A' : B)| ≤
  (min(|S|, |R|) * log q) * (boundary (A ∆ A') + boundary ((A ∆ A') \ B))`. -/
theorem abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |mutualInformation Ω A B - mutualInformation Ω A' B| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B)) := by
  have hD := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff A A') S R hproperS hproperR hS hR
  have hDB := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff A A' \ B) S R hproperS hproperR
    (fun i j hij => hS i j (Finset.sdiff_subset hij))
    (fun i j hij => hR i j (Finset.sdiff_subset hij))
  linarith [abs_mutualInformation_region_sub_le Ω hΩ A A' B]

/-- **Bounded-use edge-circuit boundary-area bound on mutual-information region perturbation:**
For any `D`-bounded-use edge-circuit state `Ω`,
`|I_Ω(A : B) - I_Ω(A' : B)| ≤
  (2 * D * log q) * (boundary (A ∆ A') + boundary ((A ∆ A') \ B))`. -/
theorem abs_mutualInformation_region_sub_edge_circuit_le_add_boundary
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B| ≤
      (2 * D * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have h1 := entropy_edge_circuit_le_boundary gs (symmDiff A A') c D hD
  have h2 := entropy_edge_circuit_le_boundary gs (symmDiff A A' \ B) c D hD
  linarith [abs_mutualInformation_region_sub_le _ hΩ A A' B]

/-- **Joint dynamical-and-geometric proper-box bound on mutual-information region perturbation:**
When `symmDiff A A'` lies in a proper 2D box `R × S`, any `D`-bounded-use edge-circuit state `Ω`
satisfies (with zero hypotheses on `B`)
`|I_Ω(A : B) - I_Ω(A' : B)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary (A ∆ A') + boundary ((A ∆ A') \ B))`. -/
theorem abs_mutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInformation_region_sub_edge_circuit_le_add_boundary gs A A' B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
      _ hΩ A A' B S R hproperS hproperR hS hR

/-- **Conditional-mutual-information left-region perturbation stability
(`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤ S_Ω((A ∆ A') \ C) + S_Ω((A ∆ A') \ (B ∪ C))`):**
Perturbing `A` to `A'` with `B, C` fixed changes `conditionalMutualInformation` by at most the
sum of the entropies of `(A ∆ A') \ C` and `(A ∆ A') \ (B ∪ C)`. -/
theorem abs_conditionalMutualInformation_region_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B C| ≤
      vonNeumannEntropy Ω (symmDiff A A' \ C) +
        vonNeumannEntropy Ω (symmDiff A A' \ (B ∪ C)) := by
  have h1 := abs_conditionalEntropy_region_sub_le Ω hΩ A A' C
  have h2 := abs_conditionalEntropy_region_sub_le Ω hΩ A A' (B ∪ C)
  obtain ⟨h1l, h1r⟩ := abs_le.mp h1
  obtain ⟨h2l, h2r⟩ := abs_le.mp h2
  unfold conditionalMutualInformation
  rw [abs_le]
  constructor <;> linarith

/-- **Conditional-mutual-information right-region perturbation stability:**
`|I_Ω(A : B | C) - I_Ω(A : B' | C)| ≤ S_Ω((B ∆ B') \ C) + S_Ω((B ∆ B') \ (A ∪ C))`. -/
theorem abs_conditionalMutualInformation_region_sub_right_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A B' C| ≤
      vonNeumannEntropy Ω (symmDiff B B' \ C) +
        vonNeumannEntropy Ω (symmDiff B B' \ (A ∪ C)) := by
  rw [conditionalMutualInformation_comm Ω A B C, conditionalMutualInformation_comm Ω A B' C]
  exact abs_conditionalMutualInformation_region_sub_le Ω hΩ B B' A C

/-- **Conditioner-screened cardinality bound on conditional-mutual-information perturbation:**
Because `(A ∆ A') \ (B ∪ C) ⊆ (A ∆ A') \ C`, sites of `A ∆ A'` inside the conditioner `C`
contribute zero to both terms, giving
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤ 2 * |(A ∆ A') \ C| * log q`. -/
theorem abs_conditionalMutualInformation_region_sub_le_card_sdiff
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B C| ≤
      2 * (symmDiff A A' \ C).card * Real.log q := by
  refine (abs_conditionalMutualInformation_region_sub_le Ω hΩ A A' B C).trans ?_
  have hC := vonNeumannEntropy_le_volume Ω hΩ (symmDiff A A' \ C)
  have hBC := vonNeumannEntropy_le_volume Ω hΩ (symmDiff A A' \ (B ∪ C))
  have hsub : symmDiff A A' \ (B ∪ C) ⊆ symmDiff A A' \ C := by
    intro v hv
    rw [Finset.mem_sdiff, Finset.mem_union] at hv
    exact Finset.mem_sdiff.mpr ⟨hv.1, fun hvC => hv.2 (Or.inr hvC)⟩
  have hc : ((symmDiff A A' \ (B ∪ C)).card : ℝ) ≤ (symmDiff A A' \ C).card := by
    exact_mod_cast Finset.card_le_card hsub
  have hm := mul_le_mul_of_nonneg_right hc (Real.log_natCast_nonneg q)
  nlinarith

/-- **Unconditional symmetric-difference cardinality bound on CMI region perturbation:**
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤ 2 * |A ∆ A'| * log q`. -/
theorem abs_conditionalMutualInformation_region_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B C| ≤
      2 * (symmDiff A A').card * Real.log q := by
  refine (abs_conditionalMutualInformation_region_sub_le_card_sdiff Ω hΩ A A' B C).trans ?_
  have hc : ((symmDiff A A' \ C).card : ℝ) ≤ (symmDiff A A').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : symmDiff A A' \ C ⊆ symmDiff A A')
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  nlinarith

/-- **Proper-box boundary-area bound on CMI region perturbation:**
When `symmDiff A A' \ C` is supported in a proper 2D box `R × S`, `symmDiff A A' \ (B ∪ C)` is
automatically supported in `R × S` as well (with zero geometric hypotheses on `B`), giving
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤
  (min(|S|, |R|) * log q) * (boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → i ∈ R) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B C| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  have hsub : symmDiff A A' \ (B ∪ C) ⊆ symmDiff A A' \ C := by
    intro v hv
    rw [Finset.mem_sdiff, Finset.mem_union] at hv
    exact Finset.mem_sdiff.mpr ⟨hv.1, fun hvC => hv.2 (Or.inr hvC)⟩
  have hDC := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff A A' \ C) S R hproperS hproperR hS hR
  have hDBC := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff A A' \ (B ∪ C)) S R hproperS hproperR
    (fun i j hij => hS i j (hsub hij))
    (fun i j hij => hR i j (hsub hij))
  linarith [abs_conditionalMutualInformation_region_sub_le Ω hΩ A A' B C]

/-- **Bounded-use edge-circuit boundary-area bound on CMI region perturbation:**
For any `D`-bounded-use edge-circuit state `Ω`,
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤
  (2 * D * log q) * (boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_boundary
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C -
      conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B C| ≤
      (2 * D * Real.log q) *
        (boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have h1 := entropy_edge_circuit_le_boundary gs (symmDiff A A' \ C) c D hD
  have h2 := entropy_edge_circuit_le_boundary gs (symmDiff A A' \ (B ∪ C)) c D hD
  linarith [abs_conditionalMutualInformation_region_sub_le _ hΩ A A' B C]

/-- **Joint dynamical-and-geometric proper-box bound on CMI region perturbation:**
When `symmDiff A A' \ C` lies in a proper 2D box `R × S`, any `D`-bounded-use edge-circuit state
`Ω` satisfies (with zero hypotheses on `B`)
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C -
      conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B C| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_boundary
      gs A A' B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
      _ hΩ A A' B C S R hproperS hproperR hS hR

/-- **Four-term relative-complement perturbation bound on tripartite interaction information:**
Because `S(B)`, `S(C)`, and `S(B ∪ C)` cancel in `I₃(A : B : C) - I₃(A' : B : C)`, perturbing `A`
to `A'` changes `tripartiteInformation` by at most the sum of the entropies of `A ∆ A'`,
`(A ∆ A') \ B`, `(A ∆ A') \ C`, and `(A ∆ A') \ (B ∪ C)`. -/
theorem abs_tripartiteInformation_region_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      vonNeumannEntropy Ω (symmDiff A A') +
        vonNeumannEntropy Ω (symmDiff A A' \ B) +
        vonNeumannEntropy Ω (symmDiff A A' \ C) +
        vonNeumannEntropy Ω (symmDiff A A' \ (B ∪ C)) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C,
    tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A' B C]
  have hMI := abs_mutualInformation_region_sub_le Ω hΩ A A' B
  have hCMI := abs_conditionalMutualInformation_region_sub_le Ω hΩ A A' B C
  obtain ⟨hMIl, hMIr⟩ := abs_le.mp hMI
  obtain ⟨hCMIl, hCMIr⟩ := abs_le.mp hCMI
  rw [abs_le]
  constructor <;> linarith

/-- **Four-times-symmetric-difference cardinality bound on tripartite-information perturbation:**
`|I₃(A : B : C) - I₃(A' : B : C)| ≤ 4 * |A ∆ A'| * log q`. -/
theorem abs_tripartiteInformation_region_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      4 * (symmDiff A A').card * Real.log q := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C,
    tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A' B C]
  have hMI := abs_mutualInformation_region_sub_le_card Ω hΩ A A' B
  have hCMI := abs_conditionalMutualInformation_region_sub_le_card Ω hΩ A A' B C
  obtain ⟨hMIl, hMIr⟩ := abs_le.mp hMI
  obtain ⟨hCMIl, hCMIr⟩ := abs_le.mp hCMI
  rw [abs_le]
  constructor <;> linarith

/-- **Proper-box boundary-area bound on tripartite-information region perturbation:**
When `symmDiff A A'` lies in a proper 2D box `R × S`, all four relative-complement terms lie in
`R × S` automatically (with zero geometric hypotheses on `B` or `C`), giving
`|I₃(A : B : C) - I₃(A' : B : C)| ≤
  (min(|S|, |R|) * log q) *
    (boundary (A ∆ A') + boundary ((A ∆ A') \ B) +
      boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_tripartiteInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B) +
          boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C,
    tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A' B C]
  have hMI := abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    Ω hΩ A A' B S R hproperS hproperR hS hR
  have hCMI := abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    Ω hΩ A A' B C S R hproperS hproperR
    (fun i j hij => hS i j (Finset.sdiff_subset hij))
    (fun i j hij => hR i j (Finset.sdiff_subset hij))
  obtain ⟨hMIl, hMIr⟩ := abs_le.mp hMI
  obtain ⟨hCMIl, hCMIr⟩ := abs_le.mp hCMI
  rw [abs_le]
  constructor <;> linarith

/-- **Bounded-use edge-circuit boundary-area bound on tripartite-information region perturbation:**
For any `D`-bounded-use edge-circuit state `Ω`,
`|I₃(A : B : C) - I₃(A' : B : C)| ≤
  (2 * D * log q) *
    (boundary (A ∆ A') + boundary ((A ∆ A') \ B) +
      boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_tripartiteInformation_region_sub_edge_circuit_le_add_boundary
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C -
      tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B C| ≤
      (2 * D * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B) +
          boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  let Ω := runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C,
    tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A' B C]
  have hMI := abs_mutualInformation_region_sub_edge_circuit_le_add_boundary gs A A' B c D hD
  have hCMI := abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_boundary
    gs A A' B C c D hD
  obtain ⟨hMIl, hMIr⟩ := abs_le.mp hMI
  obtain ⟨hCMIl, hCMIr⟩ := abs_le.mp hCMI
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric proper-box bound on tripartite-information perturbation:**
When `symmDiff A A'` lies in a proper 2D box `R × S`, any `D`-bounded-use edge-circuit state `Ω`
satisfies (with zero hypotheses on `B` or `C`)
`|I₃(A : B : C) - I₃(A' : B : C)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (boundary (A ∆ A') + boundary ((A ∆ A') \ B) +
      boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_tripartiteInformation_region_sub_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C -
      tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B C| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B) +
          boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_tripartiteInformation_region_sub_edge_circuit_le_add_boundary gs A A' B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
      _ hΩ A A' B C S R hproperS hproperR hS hR

/-- **Single-boundary cardinal-routed proper-box bound on mutual-information perturbation:**
Although `S_Ω((A ∆ A') \ B)` is not bounded by `S_Ω(A ∆ A')`, its cardinality satisfies
`|(A ∆ A') \ B| ≤ |A ∆ A'|`, and when `symmDiff A A'` lies in a proper 2D box `R × S`,
`card_le_min_colSupport_rowSupport_mul_boundary_of_properBox` bounds `|A ∆ A'|` by
`min(|S|, |R|) * boundary (A ∆ A')`. Combining with `abs_mutualInformation_region_sub_le_card`
eliminates `boundary ((A ∆ A') \ B)` altogether:
`|I_Ω(A : B) - I_Ω(A' : B)| ≤ (2 * min(|S|, |R|) * log q) * boundary (A ∆ A')`. -/
theorem abs_mutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |mutualInformation Ω A B - mutualInformation Ω A' B| ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff A A') := by
  have hcard := abs_mutualInformation_region_sub_le_card Ω hΩ A A' B
  have hiso := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff A A') S R hproperS hproperR hS hR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- **Single-boundary cardinal-routed proper-box bound on CMI region perturbation:**
Combining the conditioner-screened cardinality bound
`abs_conditionalMutualInformation_region_sub_le_card_sdiff` (`≤ 2 * |(A ∆ A') \ C| * log q`) with
`card_le_min_colSupport_rowSupport_mul_boundary_of_properBox` on `symmDiff A A' \ C` eliminates
`boundary ((A ∆ A') \ (B ∪ C))` altogether:
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤
  (2 * min(|S|, |R|) * log q) * boundary ((A ∆ A') \ C)`. -/
theorem abs_conditionalMutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → i ∈ R) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B C| ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff A A' \ C) := by
  have hcard := abs_conditionalMutualInformation_region_sub_le_card_sdiff Ω hΩ A A' B C
  have hiso := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff A A' \ C) S R hproperS hproperR hS hR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- **Single-boundary cardinal-routed proper-box bound on tripartite-information perturbation:**
Combining `abs_tripartiteInformation_region_sub_le_card` (`≤ 4 * |A ∆ A'| * log q`) with
`card_le_min_colSupport_rowSupport_mul_boundary_of_properBox` on `symmDiff A A'` bounds the
tripartite-information shift solely in terms of `boundary (A ∆ A')`:
`|I₃(A : B : C) - I₃(A' : B : C)| ≤ (4 * min(|S|, |R|) * log q) * boundary (A ∆ A')`. -/
theorem abs_tripartiteInformation_region_sub_le_four_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      (4 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff A A') := by
  have hcard := abs_tripartiteInformation_region_sub_le_card Ω hΩ A A' B C
  have hiso := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff A A') S R hproperS hproperR hS hR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-! ## (45) Conditioner-slot perturbation, permutation-conditioner duality for
`tripartiteInformation`, and simultaneous multi-slot region-perturbation stability

Combining `GridEntropyConditionerStability`
(`abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton`
and `abs_vonNeumannEntropy_cmi_conditioner_sub_le_card`) with the left/right region-perturbation
bounds of Section (44) yields:
* **Block A (`7` theorems):** Conditioner-slot perturbation `B → B'` for `conditionalEntropy Ω A B`,
  paying `S_Ω((B ∆ B') \ A) + S_Ω(B ∆ B') ≤ 2 |B ∆ B'| log q`, plus `properBox`, `edge_circuit`,
  and single-boundary `properBox` corollaries.
* **Block B (`10` theorems):** Sharp factor-`2` conditioner-slot perturbation `C → C'` for
  `conditionalMutualInformation Ω A B C` (`≤ 2 ∑_{x ∈ C ∆ C'} S_Ω({x}) ≤ 2 |C ∆ C'| log q`) and
  **permutation-conditioner duality** for `tripartiteInformation Ω A B C`: rotating
  `I₃(A : B : C) = I₃(B : C : A) = I_Ω(B : C) - I_Ω(B : C | A)` makes `I_Ω(B : C)` independent of
  `A` and places `A` in the conditioning slot of `I_Ω(B : C | A)`, halving the Session 1051
  cardinality constant on `tripartiteInformation` from `4` down to the Bell-sharp constant `2` and
  giving an improved factor-`2` single-boundary `properBox` geometric bound across every slot
  (`A → A'`, `C → C'`).
* **Block C (`6` theorems):** Simultaneous two-slot `(A, B) → (A', B')` perturbation stability for
  `conditionalEntropy` and `mutualInformation`, including separate-box `properBox₂` single-boundary
  sums.
* **Block D (`9` theorems):** Simultaneous two-slot `(A, B) → (A', B')` at fixed `C` and three-slot
  `(A, B, C) → (A', B', C')` perturbation stability for `conditionalMutualInformation` and
  `tripartiteInformation`, achieving the uniform sharp factor `2` on all three slots
  (`≤ 2 (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) log q`) and separate-box `properBox₃` single-boundary
  sums. -/

/-- **Conditional-entropy conditioner-perturbation stability
(`|S_Ω(A | B) - S_Ω(A | B')| ≤ S_Ω((B ∆ B') \ A) + S_Ω(B ∆ B')`):**
Because `(S(A ∪ B) - S(B)) - (S(A ∪ B') - S(B')) =
  (S(B ∪ A) - S(A)) - (S(B' ∪ A) - S(A)) - (S(B) - S(B'))`,
perturbing the conditioner `B` to `B'` changes `conditionalEntropy` by at most the sum of the
entropies of `(B ∆ B') \ A` and `B ∆ B'`. -/
theorem abs_conditionalEntropy_conditioner_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A B'| ≤
      vonNeumannEntropy Ω (symmDiff B B' \ A) + vonNeumannEntropy Ω (symmDiff B B') := by
  have h1 := abs_conditionalEntropy_region_sub_le Ω hΩ B B' A
  have h2 := abs_vonNeumannEntropy_sub_le_symmDiff Ω hΩ B B'
  obtain ⟨h1l, h1r⟩ := abs_le.mp h1
  obtain ⟨h2l, h2r⟩ := abs_le.mp h2
  unfold conditionalEntropy at h1l h1r ⊢
  rw [Finset.union_comm A B, Finset.union_comm A B', abs_le]
  constructor <;> linarith

/-- **Relative-complement cardinality bound on conditional-entropy conditioner perturbation:**
`|S_Ω(A | B) - S_Ω(A | B')| ≤ (|(B ∆ B') \ A| + |B ∆ B'|) * log q`. -/
theorem abs_conditionalEntropy_conditioner_sub_le_card_sdiff
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A B'| ≤
      ((symmDiff B B' \ A).card + (symmDiff B B').card) * Real.log q := by
  refine (abs_conditionalEntropy_conditioner_sub_le Ω hΩ A B B').trans ?_
  have h1 := vonNeumannEntropy_le_volume Ω hΩ (symmDiff B B' \ A)
  have h2 := vonNeumannEntropy_le_volume Ω hΩ (symmDiff B B')
  linarith

/-- **Unconditional cardinality bound on conditional-entropy conditioner perturbation:**
`|S_Ω(A | B) - S_Ω(A | B')| ≤ 2 * |B ∆ B'| * log q`. -/
theorem abs_conditionalEntropy_conditioner_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A B'| ≤
      2 * (symmDiff B B').card * Real.log q := by
  refine (abs_conditionalEntropy_conditioner_sub_le_card_sdiff Ω hΩ A B B').trans ?_
  have hc : ((symmDiff B B' \ A).card : ℝ) ≤ (symmDiff B B').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : symmDiff B B' \ A ⊆ symmDiff B B')
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  nlinarith

/-- **Proper-box boundary-area bound on conditional-entropy conditioner perturbation:**
When `symmDiff B B'` is supported in a proper 2D box `R × S`, `(symmDiff B B') \ A` is
automatically supported in `R × S` as well, giving
`|S_Ω(A | B) - S_Ω(A | B')| ≤
  (min(|S|, |R|) * log q) * (boundary ((B ∆ B') \ A) + boundary (B ∆ B'))`. -/
theorem abs_conditionalEntropy_conditioner_sub_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A B'| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary (symmDiff B B' \ A) + boundary (symmDiff B B')) := by
  have hDA := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff B B' \ A) S R hproperS hproperR
    (fun i j hij => hS i j (Finset.sdiff_subset hij))
    (fun i j hij => hR i j (Finset.sdiff_subset hij))
  have hD := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff B B') S R hproperS hproperR hS hR
  linarith [abs_conditionalEntropy_conditioner_sub_le Ω hΩ A B B']

/-- **Bounded-use edge-circuit boundary-area bound on conditional-entropy conditioner
perturbation:**
For any `D`-bounded-use edge-circuit state `Ω`,
`|S_Ω(A | B) - S_Ω(A | B')| ≤
  (2 * D * log q) * (boundary ((B ∆ B') \ A) + boundary (B ∆ B'))`. -/
theorem abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_boundary
    {q : ℕ} (gs : List (EdgeGate L q))
    (A B B' : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B'| ≤
      (2 * D * Real.log q) *
        (boundary (symmDiff B B' \ A) + boundary (symmDiff B B')) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have h1 := entropy_edge_circuit_le_boundary gs (symmDiff B B' \ A) c D hD
  have h2 := entropy_edge_circuit_le_boundary gs (symmDiff B B') c D hD
  linarith [abs_conditionalEntropy_conditioner_sub_le _ hΩ A B B']

/-- **Joint dynamical-and-geometric proper-box bound on conditional-entropy conditioner
perturbation:**
When `symmDiff B B'` lies in a proper 2D box `R × S`, any `D`-bounded-use edge-circuit state `Ω`
satisfies
`|S_Ω(A | B) - S_Ω(A | B')| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary ((B ∆ B') \ A) + boundary (B ∆ B'))`. -/
theorem abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} (gs : List (EdgeGate L q))
    (A B B' : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B'| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary (symmDiff B B' \ A) + boundary (symmDiff B B')) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_boundary gs A B B' c D hD
  · rw [min_eq_right hSR_le]
    exact abs_conditionalEntropy_conditioner_sub_le_add_min_colRow_log_bdry_of_properBox
      _ hΩ A B B' S R hproperS hproperR hS hR

/-- **Single-boundary cardinal-routed proper-box bound on conditional-entropy conditioner
perturbation:**
`|S_Ω(A | B) - S_Ω(A | B')| ≤ (2 * min(|S|, |R|) * log q) * boundary (B ∆ B')`. -/
theorem abs_conditionalEntropy_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A B'| ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have hcard := abs_conditionalEntropy_conditioner_sub_le_card Ω hΩ A B B'
  have hiso := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff B B') S R hproperS hproperR hS hR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- **Conditioner-slot singleton-entropy perturbation bound on `conditionalMutualInformation`:**
Lifting `abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton`
(`GridEntropyConditionerStability.lean`) via `conditionalMutualInformation_eq_vonNeumannEntropy`,
`|I_Ω(A : B | C) - I_Ω(A : B | C')| ≤ 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A B C'| ≤
      2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} := by
  rw [conditionalMutualInformation_eq_vonNeumannEntropy Ω A B C,
    conditionalMutualInformation_eq_vonNeumannEntropy Ω A B C']
  exact abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton Ω hΩ A B C C'

/-- **Sharp factor-`2` cardinality bound on CMI conditioner perturbation:**
`|I_Ω(A : B | C) - I_Ω(A : B | C')| ≤ 2 * |C ∆ C'| * log q`. -/
theorem abs_conditionalMutualInformation_conditioner_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A B C'| ≤
      2 * (symmDiff C C').card * Real.log q := by
  rw [conditionalMutualInformation_eq_vonNeumannEntropy Ω A B C,
    conditionalMutualInformation_eq_vonNeumannEntropy Ω A B C']
  exact abs_vonNeumannEntropy_cmi_conditioner_sub_le_card Ω hΩ A B C C'

/-- **Single-boundary cardinal-routed proper-box bound on CMI conditioner perturbation:**
When `symmDiff C C'` lies in a proper 2D box `R × S`,
`|I_Ω(A : B | C) - I_Ω(A : B | C')| ≤ (2 * min(|S|, |R|) * log q) * boundary (C ∆ C')`. -/
theorem abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C C' : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A B C'| ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have hcard := abs_conditionalMutualInformation_conditioner_sub_le_card Ω hΩ A B C C'
  have hiso := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff C C') S R hproperS hproperR hS hR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- **Exact third-slot conditioner reduction for `tripartiteInformation`:**
Because `I₃(A : B : C) = I_Ω(A : B) - I_Ω(A : B | C)` and `I_Ω(A : B)` is independent of `C`,
`|I₃(A : B : C) - I₃(A : B : C')| = |I_Ω(A : B | C) - I_Ω(A : B | C')|`. -/
theorem abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub
    {q : ℕ} (Ω : State L q) (A B C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A B C'| =
      |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A B C'| := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C,
    tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C',
    sub_sub_sub_cancel_left, abs_sub_comm]

/-- **Sharp factor-`2` singleton-entropy perturbation bound on the third slot of
`tripartiteInformation`:**
`|I₃(A : B : C) - I₃(A : B : C')| ≤ 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_tripartiteInformation_third_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A B C'| ≤
      2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} := by
  rw [abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
  exact abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton Ω hΩ A B C C'

/-- **Sharp factor-`2` cardinality bound on the third slot of `tripartiteInformation`:**
`|I₃(A : B : C) - I₃(A : B : C')| ≤ 2 * |C ∆ C'| * log q`. -/
theorem abs_tripartiteInformation_third_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A B C'| ≤
      2 * (symmDiff C C').card * Real.log q := by
  rw [abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
  exact abs_conditionalMutualInformation_conditioner_sub_le_card Ω hΩ A B C C'

/-- **Permutation-conditioner duality for the first slot of `tripartiteInformation`:**
Rotating `I₃(A : B : C) = I₃(B : C : A) = I_Ω(B : C) - I_Ω(B : C | A)` makes `I_Ω(B : C)`
independent of `A` and identifies `|I₃(A : B : C) - I₃(A' : B : C)|` with the conditioner
perturbation `|I_Ω(B : C | A) - I_Ω(B : C | A')|`. -/
theorem abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub
    {q : ℕ} (Ω : State L q) (A A' B C : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| =
      |conditionalMutualInformation Ω B C A - conditionalMutualInformation Ω B C A'| := by
  rw [tripartiteInformation_rotate Ω A B C, tripartiteInformation_rotate Ω A' B C,
    abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub]

/-- **Sharp factor-`2` singleton-entropy perturbation bound on the first slot of
`tripartiteInformation`:**
By permutation-conditioner duality,
`|I₃(A : B : C) - I₃(A' : B : C)| ≤ 2 * ∑ x ∈ A ∆ A', S_Ω({x})`. -/
theorem abs_tripartiteInformation_region_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      2 * ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} := by
  rw [abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
  exact abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton Ω hΩ B C A A'

/-- **Sharp factor-`2` cardinality bound on `tripartiteInformation` region perturbation:**
Halves Session 1051's `abs_tripartiteInformation_region_sub_le_card` (`≤ 4 * |A ∆ A'| * log q`) to
the Bell-sharp constant `2`:
`|I₃(A : B : C) - I₃(A' : B : C)| ≤ 2 * |A ∆ A'| * log q`. -/
theorem abs_tripartiteInformation_region_sub_le_two_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      2 * (symmDiff A A').card * Real.log q := by
  rw [abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
  exact abs_conditionalMutualInformation_conditioner_sub_le_card Ω hΩ B C A A'

/-- **Improved factor-`2` single-boundary proper-box bound on `tripartiteInformation`
perturbation:**
Halves Session 1051's
`abs_tripartiteInformation_region_sub_le_four_min_colRow_log_bdry_of_properBox`
from factor `4` down to `2`: when `symmDiff A A'` lies in a proper 2D box `R × S`,
`|I₃(A : B : C) - I₃(A' : B : C)| ≤ (2 * min(|S|, |R|) * log q) * boundary (A ∆ A')`. -/
theorem abs_tripartiteInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff A A') := by
  rw [abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
  exact abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ B C A A' S R hproperS hproperR hS hR

/-- **Simultaneous two-slot `(A, B) → (A', B')` perturbation stability for `conditionalEntropy`:**
`|S_Ω(A | B) - S_Ω(A' | B')| ≤ S_Ω((A ∆ A') \ B) + S_Ω((B ∆ B') \ A') + S_Ω(B ∆ B')`. -/
theorem abs_conditionalEntropy_both_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B'| ≤
      vonNeumannEntropy Ω (symmDiff A A' \ B) +
        vonNeumannEntropy Ω (symmDiff B B' \ A') +
        vonNeumannEntropy Ω (symmDiff B B') := by
  have htri := abs_sub_le (conditionalEntropy Ω A B)
    (conditionalEntropy Ω A' B) (conditionalEntropy Ω A' B')
  have hA := abs_conditionalEntropy_region_sub_le Ω hΩ A A' B
  have hB := abs_conditionalEntropy_conditioner_sub_le Ω hΩ A' B B'
  linarith

/-- **Simultaneous two-slot `(A, B) → (A', B')` cardinality bound for `conditionalEntropy`:**
`|S_Ω(A | B) - S_Ω(A' | B')| ≤ (|A ∆ A'| + 2 * |B ∆ B'|) * log q`. -/
theorem abs_conditionalEntropy_both_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B'| ≤
      ((symmDiff A A').card + 2 * (symmDiff B B').card) * Real.log q := by
  have htri := abs_sub_le (conditionalEntropy Ω A B)
    (conditionalEntropy Ω A' B) (conditionalEntropy Ω A' B')
  have hA := abs_conditionalEntropy_region_sub_le_card_symmDiff Ω hΩ A A' B
  have hB := abs_conditionalEntropy_conditioner_sub_le_card Ω hΩ A' B B'
  linarith

/-- **Separate-box `properBox₂` single-boundary bound on simultaneous `conditionalEntropy`
perturbation:**
When `symmDiff A A'` lies in proper box `R₁ × S₁` and `symmDiff B B'` lies in proper box `R₂ × S₂`,
`|S_Ω(A | B) - S_Ω(A' | B')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_conditionalEntropy_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B'| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have htri := abs_sub_le (conditionalEntropy Ω A B)
    (conditionalEntropy Ω A' B) (conditionalEntropy Ω A' B')
  have hAcard := abs_conditionalEntropy_region_sub_le_card_symmDiff Ω hΩ A A' B
  have hiso₁ := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff A A') S₁ R₁ hproperS₁ hproperR₁ hS₁ hR₁
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm₁ := mul_le_mul_of_nonneg_right hiso₁ hlog
  have hA : |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') := by
    nlinarith
  have hB := abs_conditionalEntropy_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ A' B B' S₂ R₂ hproperS₂ hproperR₂ hS₂ hR₂
  linarith

/-- **Simultaneous two-slot `(A, B) → (A', B')` perturbation stability for `mutualInformation`:**
`|I_Ω(A : B) - I_Ω(A' : B')| ≤
  S_Ω(A ∆ A') + S_Ω((A ∆ A') \ B) + S_Ω(B ∆ B') + S_Ω((B ∆ B') \ A')`. -/
theorem abs_mutualInformation_both_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A' B'| ≤
      vonNeumannEntropy Ω (symmDiff A A') +
        vonNeumannEntropy Ω (symmDiff A A' \ B) +
        vonNeumannEntropy Ω (symmDiff B B') +
        vonNeumannEntropy Ω (symmDiff B B' \ A') := by
  have htri := abs_sub_le (mutualInformation Ω A B)
    (mutualInformation Ω A' B) (mutualInformation Ω A' B')
  have hA := abs_mutualInformation_region_sub_le Ω hΩ A A' B
  have hB := abs_mutualInformation_region_sub_right_le Ω hΩ A' B B'
  linarith

/-- **Simultaneous two-slot `(A, B) → (A', B')` cardinality bound for `mutualInformation`:**
`|I_Ω(A : B) - I_Ω(A' : B')| ≤ 2 * (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_mutualInformation_both_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A' B'| ≤
      2 * ((symmDiff A A').card + (symmDiff B B').card) * Real.log q := by
  have htri := abs_sub_le (mutualInformation Ω A B)
    (mutualInformation Ω A' B) (mutualInformation Ω A' B')
  have hA := abs_mutualInformation_region_sub_le_card Ω hΩ A A' B
  have hB := abs_mutualInformation_region_sub_right_le_card Ω hΩ A' B B'
  linarith

/-- **Separate-box `properBox₂` single-boundary bound on simultaneous `mutualInformation`
perturbation:**
When `symmDiff A A'` lies in proper box `R₁ × S₁` and `symmDiff B B'` lies in proper box `R₂ × S₂`,
`|I_Ω(A : B) - I_Ω(A' : B')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_mutualInformation_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |mutualInformation Ω A B - mutualInformation Ω A' B'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have htri := abs_sub_le (mutualInformation Ω A B)
    (mutualInformation Ω A' B) (mutualInformation Ω A' B')
  have hA := abs_mutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ A A' B S₁ R₁ hproperS₁ hproperR₁ hS₁ hR₁
  have hB : |mutualInformation Ω A' B - mutualInformation Ω A' B'| ≤
      (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
    rw [mutualInformation_comm Ω A' B, mutualInformation_comm Ω A' B']
    exact abs_mutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
      Ω hΩ B B' A' S₂ R₂ hproperS₂ hproperR₂ hS₂ hR₂
  linarith

/-- **Simultaneous two-slot `(A, B) → (A', B')` perturbation stability for
`conditionalMutualInformation` at fixed `C`:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C)| ≤
  S_Ω((A ∆ A') \ C) + S_Ω((A ∆ A') \ (B ∪ C)) +
    S_Ω((B ∆ B') \ C) + S_Ω((B ∆ B') \ (A' ∪ C))`. -/
theorem abs_conditionalMutualInformation_both_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C| ≤
      vonNeumannEntropy Ω (symmDiff A A' \ C) +
        vonNeumannEntropy Ω (symmDiff A A' \ (B ∪ C)) +
        vonNeumannEntropy Ω (symmDiff B B' \ C) +
        vonNeumannEntropy Ω (symmDiff B B' \ (A' ∪ C)) := by
  have htri := abs_sub_le (conditionalMutualInformation Ω A B C)
    (conditionalMutualInformation Ω A' B C) (conditionalMutualInformation Ω A' B' C)
  have hA := abs_conditionalMutualInformation_region_sub_le Ω hΩ A A' B C
  have hB := abs_conditionalMutualInformation_region_sub_right_le Ω hΩ A' B B' C
  linarith

/-- **Conditioner-screened cardinality bound on simultaneous `(A, B) → (A', B')` CMI perturbation:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C)| ≤ 2 * (|(A ∆ A') \ C| + |(B ∆ B') \ C|) * log q`. -/
theorem abs_conditionalMutualInformation_both_sub_le_card_sdiff
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C| ≤
      2 * ((symmDiff A A' \ C).card + (symmDiff B B' \ C).card) * Real.log q := by
  have htri := abs_sub_le (conditionalMutualInformation Ω A B C)
    (conditionalMutualInformation Ω A' B C) (conditionalMutualInformation Ω A' B' C)
  have hA := abs_conditionalMutualInformation_region_sub_le_card_sdiff Ω hΩ A A' B C
  have hB : |conditionalMutualInformation Ω A' B C - conditionalMutualInformation Ω A' B' C| ≤
      2 * (symmDiff B B' \ C).card * Real.log q := by
    rw [conditionalMutualInformation_comm Ω A' B C, conditionalMutualInformation_comm Ω A' B' C]
    exact abs_conditionalMutualInformation_region_sub_le_card_sdiff Ω hΩ B B' A' C
  linarith

/-- **Simultaneous three-slot `(A, B, C) → (A', B', C')` perturbation stability for
`conditionalMutualInformation`:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤
  S_Ω((A ∆ A') \ C) + S_Ω((A ∆ A') \ (B ∪ C)) +
    S_Ω((B ∆ B') \ C) + S_Ω((B ∆ B') \ (A' ∪ C)) +
    2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_conditionalMutualInformation_three_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      vonNeumannEntropy Ω (symmDiff A A' \ C) +
        vonNeumannEntropy Ω (symmDiff A A' \ (B ∪ C)) +
        vonNeumannEntropy Ω (symmDiff B B' \ C) +
        vonNeumannEntropy Ω (symmDiff B B' \ (A' ∪ C)) +
        2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} := by
  have htri := abs_sub_le (conditionalMutualInformation Ω A B C)
    (conditionalMutualInformation Ω A' B' C) (conditionalMutualInformation Ω A' B' C')
  have hAB := abs_conditionalMutualInformation_both_sub_le Ω hΩ A A' B B' C
  have hC := abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton Ω hΩ A' B' C C'
  linarith

/-- **Conditioner-screened cardinality bound on simultaneous three-slot CMI perturbation:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤
  2 * (|(A ∆ A') \ C| + |(B ∆ B') \ C| + |C ∆ C'|) * log q`. -/
theorem abs_conditionalMutualInformation_three_sub_le_card_sdiff
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      2 * ((symmDiff A A' \ C).card + (symmDiff B B' \ C).card +
        (symmDiff C C').card) * Real.log q := by
  have htri := abs_sub_le (conditionalMutualInformation Ω A B C)
    (conditionalMutualInformation Ω A' B' C) (conditionalMutualInformation Ω A' B' C')
  have hAB := abs_conditionalMutualInformation_both_sub_le_card_sdiff Ω hΩ A A' B B' C
  have hC := abs_conditionalMutualInformation_conditioner_sub_le_card Ω hΩ A' B' C C'
  linarith

/-- **Uniform factor-`2` cardinality bound on simultaneous three-slot CMI perturbation:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤ 2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) * log q`. -/
theorem abs_conditionalMutualInformation_three_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      2 * ((symmDiff A A').card + (symmDiff B B').card +
        (symmDiff C C').card) * Real.log q := by
  refine (abs_conditionalMutualInformation_three_sub_le_card_sdiff Ω hΩ A A' B B' C C').trans ?_
  have hcA : ((symmDiff A A' \ C).card : ℝ) ≤ (symmDiff A A').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : symmDiff A A' \ C ⊆ symmDiff A A')
  have hcB : ((symmDiff B B' \ C).card : ℝ) ≤ (symmDiff B B').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : symmDiff B B' \ C ⊆ symmDiff B B')
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm : ((symmDiff A A' \ C).card + (symmDiff B B' \ C).card + (symmDiff C C').card : ℝ) *
      Real.log q ≤
    ((symmDiff A A').card + (symmDiff B B').card + (symmDiff C C').card : ℝ) * Real.log q :=
    mul_le_mul_of_nonneg_right (by linarith) hlog
  linarith

/-- **Three-box `properBox₃` single-boundary bound on simultaneous three-slot CMI perturbation:**
When `(A ∆ A') \ C ⊆ R₁ × S₁`, `(B ∆ B') \ C ⊆ R₂ × S₂`, and `C ∆ C' ⊆ R₃ × S₃`,
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary ((A ∆ A') \ C) +
    (2 * min(|S₂|, |R₂|) * log q) * boundary ((B ∆ B') \ C) +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_conditionalMutualInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → j ∈ S₁)
    (hR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' \ C → j ∈ S₂)
    (hR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' \ C → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A' \ C) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B' \ C) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have htri₁ := abs_sub_le (conditionalMutualInformation Ω A B C)
    (conditionalMutualInformation Ω A' B C) (conditionalMutualInformation Ω A' B' C')
  have htri₂ := abs_sub_le (conditionalMutualInformation Ω A' B C)
    (conditionalMutualInformation Ω A' B' C) (conditionalMutualInformation Ω A' B' C')
  have hA := abs_conditionalMutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ A A' B C S₁ R₁ hproperS₁ hproperR₁ hS₁ hR₁
  have hB : |conditionalMutualInformation Ω A' B C - conditionalMutualInformation Ω A' B' C| ≤
      (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B' \ C) := by
    rw [conditionalMutualInformation_comm Ω A' B C, conditionalMutualInformation_comm Ω A' B' C]
    exact abs_conditionalMutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
      Ω hΩ B B' A' C S₂ R₂ hproperS₂ hproperR₂ hS₂ hR₂
  have hC :=
    abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
      Ω hΩ A' B' C C' S₃ R₃ hproperS₃ hproperR₃ hS₃ hR₃
  linarith

/-- **Uniform factor-`2` singleton-entropy bound on simultaneous three-slot `tripartiteInformation`
perturbation:**
By permutation-conditioner duality on all three slots,
`|I₃(A : B : C) - I₃(A' : B' : C')| ≤
  2 * (∑ x ∈ A ∆ A', S_Ω({x}) + ∑ x ∈ B ∆ B', S_Ω({x}) + ∑ x ∈ C ∆ C', S_Ω({x}))`. -/
theorem abs_tripartiteInformation_three_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B' C'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x})) := by
  have htri₁ := abs_sub_le (tripartiteInformation Ω A B C)
    (tripartiteInformation Ω A' B C) (tripartiteInformation Ω A' B' C')
  have htri₂ := abs_sub_le (tripartiteInformation Ω A' B C)
    (tripartiteInformation Ω A' B' C) (tripartiteInformation Ω A' B' C')
  have hA := abs_tripartiteInformation_region_sub_le_sum_singleton Ω hΩ A A' B C
  have hB : |tripartiteInformation Ω A' B C - tripartiteInformation Ω A' B' C| ≤
      2 * ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} := by
    rw [tripartiteInformation_comm_left Ω A' B C, tripartiteInformation_comm_left Ω A' B' C]
    exact abs_tripartiteInformation_region_sub_le_sum_singleton Ω hΩ B B' A' C
  have hC := abs_tripartiteInformation_third_sub_le_sum_singleton Ω hΩ A' B' C C'
  linarith

/-- **Uniform factor-`2` cardinality bound on simultaneous three-slot `tripartiteInformation`
perturbation:**
`|I₃(A : B : C) - I₃(A' : B' : C')| ≤ 2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) * log q`. -/
theorem abs_tripartiteInformation_three_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B' C'| ≤
      2 * ((symmDiff A A').card + (symmDiff B B').card +
        (symmDiff C C').card) * Real.log q := by
  have htri₁ := abs_sub_le (tripartiteInformation Ω A B C)
    (tripartiteInformation Ω A' B C) (tripartiteInformation Ω A' B' C')
  have htri₂ := abs_sub_le (tripartiteInformation Ω A' B C)
    (tripartiteInformation Ω A' B' C) (tripartiteInformation Ω A' B' C')
  have hA := abs_tripartiteInformation_region_sub_le_two_card Ω hΩ A A' B C
  have hB : |tripartiteInformation Ω A' B C - tripartiteInformation Ω A' B' C| ≤
      2 * (symmDiff B B').card * Real.log q := by
    rw [tripartiteInformation_comm_left Ω A' B C, tripartiteInformation_comm_left Ω A' B' C]
    exact abs_tripartiteInformation_region_sub_le_two_card Ω hΩ B B' A' C
  have hC := abs_tripartiteInformation_third_sub_le_card Ω hΩ A' B' C C'
  linarith

/-- **Three-box `properBox₃` single-boundary bound on simultaneous three-slot
`tripartiteInformation` perturbation:**
When `A ∆ A' ⊆ R₁ × S₁`, `B ∆ B' ⊆ R₂ × S₂`, and `C ∆ C' ⊆ R₃ × S₃`, every slot carries the
improved geometric factor `2`:
`|I₃(A : B : C) - I₃(A' : B' : C')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_tripartiteInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B' C'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have htri₁ := abs_sub_le (tripartiteInformation Ω A B C)
    (tripartiteInformation Ω A' B C) (tripartiteInformation Ω A' B' C')
  have htri₂ := abs_sub_le (tripartiteInformation Ω A' B C)
    (tripartiteInformation Ω A' B' C) (tripartiteInformation Ω A' B' C')
  have hA := abs_tripartiteInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ A A' B C S₁ R₁ hproperS₁ hproperR₁ hS₁ hR₁
  have hB : |tripartiteInformation Ω A' B C - tripartiteInformation Ω A' B' C| ≤
      (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
    rw [tripartiteInformation_comm_left Ω A' B C, tripartiteInformation_comm_left Ω A' B' C]
    exact abs_tripartiteInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
      Ω hΩ B B' A' C S₂ R₂ hproperS₂ hproperR₂ hS₂ hR₂
  have hC : |tripartiteInformation Ω A' B' C - tripartiteInformation Ω A' B' C'| ≤
      (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
    rw [abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
    exact abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
      Ω hΩ A' B' C C' S₃ R₃ hproperS₃ hproperR₃ hS₃ hR₃
  linarith

/-! ## Section 46: Indexed-family (`biUnion`) perturbation stability via singleton-entropy and cardinality transport -/

/-- **Additive singleton-entropy upper bound on `vonNeumannEntropy`:**
By finite induction and general union subadditivity (`vonNeumannEntropy_union_le_add_general`),
the entropy of any region `A` is bounded by the sum of its singleton entropies:
`S_Ω(A) ≤ ∑ x ∈ A, S_Ω({x})`. -/
theorem vonNeumannEntropy_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) :
    vonNeumannEntropy Ω A ≤ ∑ x ∈ A, vonNeumannEntropy Ω {x} := by
  classical
  induction A using Finset.induction_on with
  | empty => simp [vonNeumannEntropy_empty Ω hΩ]
  | @insert x A hx ih =>
    have hu : insert x A = ({x} : Finset (Vertex L)) ∪ A := by simp
    have hsub := vonNeumannEntropy_union_le_add_general Ω hΩ ({x} : Finset (Vertex L)) A
    rw [← hu] at hsub
    rw [Finset.sum_insert hx]
    linarith

/-- **Set-inclusion monotonicity of the nonnegative singleton-entropy weight `W_Ω(A) = ∑_{x ∈ A} S_Ω({x})`:**
Unlike whole-region von Neumann entropy `S_Ω(A)` (which can decrease when a Bell partner is
adjoined), the singleton-entropy sum has nonnegative summands (`vonNeumannEntropy_nonneg`) and is
therefore monotone under subset inclusion `A ⊆ B`. -/
theorem sum_singleton_vonNeumannEntropy_le_of_subset
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {A B : Finset (Vertex L)} (hAB : A ⊆ B) :
    ∑ x ∈ A, vonNeumannEntropy Ω {x} ≤ ∑ x ∈ B, vonNeumannEntropy Ω {x} :=
  Finset.sum_le_sum_of_subset_of_nonneg hAB
    (fun x _ _ => vonNeumannEntropy_nonneg Ω hΩ ({x} : Finset (Vertex L)))

/-- **Indexed-union (`biUnion`) subadditivity of singleton-entropy sums without disjointness:**
For any index set `s` and family `f`,
`∑ x ∈ s.biUnion f, S_Ω({x}) ≤ ∑ k ∈ s, ∑ x ∈ f k, S_Ω({x})`. -/
theorem sum_singleton_vonNeumannEntropy_biUnion_le
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) :
    ∑ x ∈ s.biUnion f, vonNeumannEntropy Ω {x} ≤
      ∑ k ∈ s, ∑ x ∈ f k, vonNeumannEntropy Ω {x} := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert k s hk ih =>
    rw [Finset.biUnion_insert, Finset.sum_insert hk]
    have hsplit := Finset.sum_union_inter (s₁ := f k) (s₂ := s.biUnion f)
      (f := fun x => vonNeumannEntropy Ω {x})
    have hnonneg : 0 ≤ ∑ x ∈ f k ∩ s.biUnion f, vonNeumannEntropy Ω {x} :=
      Finset.sum_nonneg (fun x _ => vonNeumannEntropy_nonneg Ω hΩ ({x} : Finset (Vertex L)))
    linarith

/-- **Symmetric difference of indexed finite unions is contained in the union of indexwise
symmetric differences:**
`(s.biUnion f) ∆ (s.biUnion f') ⊆ s.biUnion (fun k => f k ∆ f' k)`. -/
theorem symmDiff_biUnion_subset
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    symmDiff (s.biUnion f) (s.biUnion f') ⊆
      s.biUnion (fun k => symmDiff (f k) (f' k)) := by
  intro x hx
  rw [Finset.mem_symmDiff] at hx
  rw [Finset.mem_biUnion]
  rcases hx with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · rcases Finset.mem_biUnion.mp h1 with ⟨k, hk, hxk⟩
    refine ⟨k, hk, Finset.mem_symmDiff.mpr (Or.inl ⟨hxk, ?_⟩)⟩
    intro hxk'
    exact h2 (Finset.mem_biUnion.mpr ⟨k, hk, hxk'⟩)
  · rcases Finset.mem_biUnion.mp h1 with ⟨k, hk, hxk'⟩
    refine ⟨k, hk, Finset.mem_symmDiff.mpr (Or.inr ⟨hxk', ?_⟩)⟩
    intro hxk
    exact h2 (Finset.mem_biUnion.mpr ⟨k, hk, hxk⟩)

/-- **Cardinality subadditivity for symmetric differences of indexed unions (`biUnion`):**
`|(s.biUnion f) ∆ (s.biUnion f')| ≤ ∑ k ∈ s, |f k ∆ f' k|`. -/
theorem card_symmDiff_biUnion_le
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    (symmDiff (s.biUnion f) (s.biUnion f')).card ≤
      ∑ k ∈ s, (symmDiff (f k) (f' k)).card :=
  (Finset.card_le_card (symmDiff_biUnion_subset s f f')).trans Finset.card_biUnion_le

/-- **Singleton-entropy subadditivity for symmetric differences of indexed unions (`biUnion`):**
`∑ x ∈ (s.biUnion f) ∆ (s.biUnion f'), S_Ω({x}) ≤ ∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x})`. -/
theorem sum_singleton_symmDiff_biUnion_le
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    ∑ x ∈ symmDiff (s.biUnion f) (s.biUnion f'), vonNeumannEntropy Ω {x} ≤
      ∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x} :=
  (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ (symmDiff_biUnion_subset s f f')).trans
    (sum_singleton_vonNeumannEntropy_biUnion_le Ω hΩ s (fun k => symmDiff (f k) (f' k)))

/-- **Per-index proper-box Loomis-Whitney bound on the sum of symmetric-difference
cardinalities:**
Although `boundary` is not monotone under set inclusion, cardinality is (`card_symmDiff_biUnion_le`),
and applying 2D Loomis-Whitney (`card_le_min_colSupport_rowSupport_mul_boundary_of_properBox`)
to each individual perturbation `f k ∆ f' k ⊆ R × S` yields
`∑ k ∈ s, |f k ∆ f' k| ≤ min(|S|, |R|) * ∑ k ∈ s, boundary (f k ∆ f' k)`. -/
theorem sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R) :
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) ≤
      min (S.card : ℝ) (R.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) := by
  rw [Finset.mul_sum]
  exact Finset.sum_le_sum (fun k hk =>
    card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff (f k) (f' k)) S R hproperS hproperR (hfS k hk) (hfR k hk))

/-- **Singleton-entropy region-perturbation bound for `vonNeumannEntropy`:**
`|S_Ω(A) - S_Ω(B)| ≤ ∑ x ∈ A ∆ B, S_Ω({x})`. -/
theorem abs_vonNeumannEntropy_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    |vonNeumannEntropy Ω A - vonNeumannEntropy Ω B| ≤
      ∑ x ∈ symmDiff A B, vonNeumannEntropy Ω {x} :=
  (abs_vonNeumannEntropy_sub_le_symmDiff Ω hΩ A B).trans
    (vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff A B))

/-- **Indexed-family (`biUnion`) singleton-entropy perturbation bound for `vonNeumannEntropy`:**
`|S_Ω(s.biUnion f) - S_Ω(s.biUnion f')| ≤ ∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x})`. -/
theorem abs_vonNeumannEntropy_biUnion_sub_le_sum_singleton
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    |vonNeumannEntropy Ω (s.biUnion f) - vonNeumannEntropy Ω (s.biUnion f')| ≤
      ∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x} :=
  (abs_vonNeumannEntropy_sub_le_sum_singleton Ω hΩ (s.biUnion f) (s.biUnion f')).trans
    (sum_singleton_symmDiff_biUnion_le Ω hΩ s f f')

/-- **Indexed-family (`biUnion`) cardinality perturbation bound for `vonNeumannEntropy`:**
`|S_Ω(s.biUnion f) - S_Ω(s.biUnion f')| ≤ (∑ k ∈ s, |f k ∆ f' k|) * log q`. -/
theorem abs_vonNeumannEntropy_biUnion_sub_le_card
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    |vonNeumannEntropy Ω (s.biUnion f) - vonNeumannEntropy Ω (s.biUnion f')| ≤
      (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) * Real.log q := by
  refine (abs_vonNeumannEntropy_sub_le_card_symmDiff Ω hΩ (s.biUnion f) (s.biUnion f')).trans ?_
  have hc : ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le s f f'
  exact mul_le_mul_of_nonneg_right hc (Real.log_natCast_nonneg q)

/-- **Indexed-family (`biUnion`) proper-box single-boundary perturbation bound for
`vonNeumannEntropy`:**
When each indexwise perturbation `f k ∆ f' k` (`k ∈ s`) lies in a proper box `R × S`,
`|S_Ω(s.biUnion f) - S_Ω(s.biUnion f')| ≤
  (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k)`. -/
theorem abs_vonNeumannEntropy_biUnion_sub_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R) :
    |vonNeumannEntropy Ω (s.biUnion f) - vonNeumannEntropy Ω (s.biUnion f')| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) := by
  have hcard := abs_vonNeumannEntropy_biUnion_sub_le_card Ω hΩ s f f'
  have hiso := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    s f f' S R hproperS hproperR hfS hfR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- **Simultaneous two-slot singleton-entropy perturbation bound for `conditionalEntropy`:**
`|S_Ω(A | B) - S_Ω(A' | B')| ≤ ∑ x ∈ A ∆ A', S_Ω({x}) + 2 * ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem abs_conditionalEntropy_both_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B'| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        2 * ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} := by
  have h0 := abs_conditionalEntropy_both_sub_le Ω hΩ A A' B B'
  have h1 : vonNeumannEntropy Ω (symmDiff A A' \ B) ≤
      ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} :=
    (vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff A A' \ B)).trans
      (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ Finset.sdiff_subset)
  have h2 : vonNeumannEntropy Ω (symmDiff B B' \ A') ≤
      ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
    (vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff B B' \ A')).trans
      (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ Finset.sdiff_subset)
  have h3 := vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff B B')
  linarith

/-- **Two-family (`biUnion`) singleton-entropy perturbation bound for `conditionalEntropy`:**
`|S_Ω(s.biUnion f | t.biUnion g) - S_Ω(s.biUnion f' | t.biUnion g')| ≤
  ∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) + 2 * ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x})`. -/
theorem abs_conditionalEntropy_biUnion_both_sub_le_sum_singleton
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |conditionalEntropy Ω (s.biUnion f) (t.biUnion g) -
        conditionalEntropy Ω (s.biUnion f') (t.biUnion g')| ≤
      (∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        2 * ∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x} := by
  have h0 := abs_conditionalEntropy_both_sub_le_sum_singleton Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g')
  have hs := sum_singleton_symmDiff_biUnion_le Ω hΩ s f f'
  have ht := sum_singleton_symmDiff_biUnion_le Ω hΩ t g g'
  linarith

/-- **Two-family (`biUnion`) cardinality perturbation bound for `conditionalEntropy`:**
`|S_Ω(s.biUnion f | t.biUnion g) - S_Ω(s.biUnion f' | t.biUnion g')| ≤
  ((∑ k ∈ s, |f k ∆ f' k|) + 2 * ∑ l ∈ t, |g l ∆ g' l|) * log q`. -/
theorem abs_conditionalEntropy_biUnion_both_sub_le_card
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |conditionalEntropy Ω (s.biUnion f) (t.biUnion g) -
        conditionalEntropy Ω (s.biUnion f') (t.biUnion g')| ≤
      ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        2 * ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) * Real.log q := by
  refine (abs_conditionalEntropy_both_sub_le_card Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g')).trans ?_
  have hs : ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le s f f'
  have ht : ((symmDiff (t.biUnion g) (t.biUnion g')).card : ℝ) ≤
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le t g g'
  exact mul_le_mul_of_nonneg_right (by linarith) (Real.log_natCast_nonneg q)

/-- **Separate-box `properBox₂` single-boundary perturbation bound for two-family
`conditionalEntropy`:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`) and `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`),
`|S_Ω(s.biUnion f | t.biUnion g) - S_Ω(s.biUnion f' | t.biUnion g')| ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_conditionalEntropy_biUnion_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂) :
    |conditionalEntropy Ω (s.biUnion f) (t.biUnion g) -
        conditionalEntropy Ω (s.biUnion f') (t.biUnion g')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) := by
  have hcard := abs_conditionalEntropy_biUnion_both_sub_le_card Ω hΩ s f f' t g g'
  have hiso₁ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    s f f' S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hiso₂ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    t g g' S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      2 * ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) ≤
    min (S₁.card : ℝ) (R₁.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
      2 * (min (S₂.card : ℝ) (R₂.card : ℝ) * ∑ l ∈ t, boundary (symmDiff (g l) (g' l)))) hlog
  nlinarith

/-- **Simultaneous two-slot singleton-entropy perturbation bound for `mutualInformation`:**
`|I_Ω(A : B) - I_Ω(A' : B')| ≤ 2 * (∑ x ∈ A ∆ A', S_Ω({x}) + ∑ x ∈ B ∆ B', S_Ω({x}))`. -/
theorem abs_mutualInformation_both_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A' B'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) := by
  have h0 := abs_mutualInformation_both_sub_le Ω hΩ A A' B B'
  have h1 := vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff A A')
  have h2 : vonNeumannEntropy Ω (symmDiff A A' \ B) ≤
      ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} :=
    (vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff A A' \ B)).trans
      (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ Finset.sdiff_subset)
  have h3 := vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff B B')
  have h4 : vonNeumannEntropy Ω (symmDiff B B' \ A') ≤
      ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
    (vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff B B' \ A')).trans
      (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ Finset.sdiff_subset)
  linarith

/-- **Two-family (`biUnion`) singleton-entropy perturbation bound for `mutualInformation`:**
`|I_Ω(s.biUnion f : t.biUnion g) - I_Ω(s.biUnion f' : t.biUnion g')| ≤
  2 * (∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) + ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x}))`. -/
theorem abs_mutualInformation_biUnion_both_sub_le_sum_singleton
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g) -
        mutualInformation Ω (s.biUnion f') (t.biUnion g')| ≤
      2 * ((∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        ∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x}) := by
  have h0 := abs_mutualInformation_both_sub_le_sum_singleton Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g')
  have hs := sum_singleton_symmDiff_biUnion_le Ω hΩ s f f'
  have ht := sum_singleton_symmDiff_biUnion_le Ω hΩ t g g'
  linarith

/-- **Two-family (`biUnion`) cardinality perturbation bound for `mutualInformation`:**
`|I_Ω(s.biUnion f : t.biUnion g) - I_Ω(s.biUnion f' : t.biUnion g')| ≤
  2 * ((∑ k ∈ s, |f k ∆ f' k|) + ∑ l ∈ t, |g l ∆ g' l|) * log q`. -/
theorem abs_mutualInformation_biUnion_both_sub_le_card
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g) -
        mutualInformation Ω (s.biUnion f') (t.biUnion g')| ≤
      2 * ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) * Real.log q := by
  refine (abs_mutualInformation_both_sub_le_card Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g')).trans ?_
  have hs : ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le s f f'
  have ht : ((symmDiff (t.biUnion g) (t.biUnion g')).card : ℝ) ≤
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le t g g'
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) +
      (symmDiff (t.biUnion g) (t.biUnion g')).card ≤
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) hlog
  linarith

/-- **Separate-box `properBox₂` single-boundary perturbation bound for two-family
`mutualInformation`:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`) and `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`),
`|I_Ω(s.biUnion f : t.biUnion g) - I_Ω(s.biUnion f' : t.biUnion g')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_mutualInformation_biUnion_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g) -
        mutualInformation Ω (s.biUnion f') (t.biUnion g')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) := by
  have hcard := abs_mutualInformation_biUnion_both_sub_le_card Ω hΩ s f f' t g g'
  have hiso₁ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    s f f' S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hiso₂ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    t g g' S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) ≤
    min (S₁.card : ℝ) (R₁.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
      min (S₂.card : ℝ) (R₂.card : ℝ) * ∑ l ∈ t, boundary (symmDiff (g l) (g' l))) hlog
  nlinarith

/-- **Uniform factor-`2` singleton-entropy bound on simultaneous three-slot
`conditionalMutualInformation` perturbation:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤
  2 * (∑ x ∈ A ∆ A', S_Ω({x}) + ∑ x ∈ B ∆ B', S_Ω({x}) + ∑ x ∈ C ∆ C', S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_three_sub_le_two_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x})) := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_sum_singleton Ω hΩ A A' B B' C C'
  have h1 : vonNeumannEntropy Ω (symmDiff A A' \ C) ≤
      ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} :=
    (vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff A A' \ C)).trans
      (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ Finset.sdiff_subset)
  have h2 : vonNeumannEntropy Ω (symmDiff A A' \ (B ∪ C)) ≤
      ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} :=
    (vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff A A' \ (B ∪ C))).trans
      (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ Finset.sdiff_subset)
  have h3 : vonNeumannEntropy Ω (symmDiff B B' \ C) ≤
      ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
    (vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff B B' \ C)).trans
      (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ Finset.sdiff_subset)
  have h4 : vonNeumannEntropy Ω (symmDiff B B' \ (A' ∪ C)) ≤
      ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
    (vonNeumannEntropy_le_sum_singleton Ω hΩ (symmDiff B B' \ (A' ∪ C))).trans
      (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ Finset.sdiff_subset)
  linarith

/-- **Three-family (`biUnion₃`) singleton-entropy perturbation bound for
`conditionalMutualInformation`:**
`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h) -
    I_Ω(s.biUnion f' : t.biUnion g' | u.biUnion h')| ≤
  2 * (∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) +
    ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x}) +
    ∑ m ∈ u, ∑ x ∈ h m ∆ h' m, S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_biUnion₃_sub_le_sum_singleton
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) -
        conditionalMutualInformation Ω (s.biUnion f') (t.biUnion g') (u.biUnion h')| ≤
      2 * ((∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        (∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x}) +
        (∑ m ∈ u, ∑ x ∈ symmDiff (h m) (h' m), vonNeumannEntropy Ω {x})) := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_two_sum_singleton Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.biUnion h) (u.biUnion h')
  have hs := sum_singleton_symmDiff_biUnion_le Ω hΩ s f f'
  have ht := sum_singleton_symmDiff_biUnion_le Ω hΩ t g g'
  have hu := sum_singleton_symmDiff_biUnion_le Ω hΩ u h h'
  linarith

/-- **Three-family (`biUnion₃`) cardinality perturbation bound for
`conditionalMutualInformation`:**
`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h) -
    I_Ω(s.biUnion f' : t.biUnion g' | u.biUnion h')| ≤
  2 * ((∑ k ∈ s, |f k ∆ f' k|) + (∑ l ∈ t, |g l ∆ g' l|) + ∑ m ∈ u, |h m ∆ h' m|) * log q`. -/
theorem abs_conditionalMutualInformation_biUnion₃_sub_le_card
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) -
        conditionalMutualInformation Ω (s.biUnion f') (t.biUnion g') (u.biUnion h')| ≤
      2 * ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
        (∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ))) * Real.log q := by
  refine (abs_conditionalMutualInformation_three_sub_le_card Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.biUnion h) (u.biUnion h')).trans ?_
  have hs : ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le s f f'
  have ht : ((symmDiff (t.biUnion g) (t.biUnion g')).card : ℝ) ≤
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le t g g'
  have hu : ((symmDiff (u.biUnion h) (u.biUnion h')).card : ℝ) ≤
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le u h h'
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) +
      (symmDiff (t.biUnion g) (t.biUnion g')).card +
      (symmDiff (u.biUnion h) (u.biUnion h')).card ≤
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ)) hlog
  linarith

/-- **Three-box `properBox₃` single-boundary perturbation bound for three-family
`conditionalMutualInformation`:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`), `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`), and
`h m ∆ h' m ⊆ R₃ × S₃` (`m ∈ u`),
`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h) -
    I_Ω(s.biUnion f' : t.biUnion g' | u.biUnion h')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l) +
    (2 * min(|S₃|, |R₃|) * log q) * ∑ m ∈ u, boundary (h m ∆ h' m)`. -/
theorem abs_conditionalMutualInformation_biUnion₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) -
        conditionalMutualInformation Ω (s.biUnion f') (t.biUnion g') (u.biUnion h')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) *
          ∑ m ∈ u, boundary (symmDiff (h m) (h' m)) := by
  have hcard := abs_conditionalMutualInformation_biUnion₃_sub_le_card Ω hΩ s f f' t g g' u h h'
  have hiso₁ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    s f f' S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hiso₂ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    t g g' S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  have hiso₃ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    u h h' S₃ R₃ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ) ≤
    min (S₁.card : ℝ) (R₁.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
      min (S₂.card : ℝ) (R₂.card : ℝ) * ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
      min (S₃.card : ℝ) (R₃.card : ℝ) * ∑ m ∈ u, boundary (symmDiff (h m) (h' m))) hlog
  nlinarith

/-- **Three-family (`biUnion₃`) singleton-entropy perturbation bound for
`tripartiteInformation`:**
`|I₃(s.biUnion f : t.biUnion g : u.biUnion h) -
    I₃(s.biUnion f' : t.biUnion g' : u.biUnion h')| ≤
  2 * (∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) +
    ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x}) +
    ∑ m ∈ u, ∑ x ∈ h m ∆ h' m, S_Ω({x}))`. -/
theorem abs_tripartiteInformation_biUnion₃_sub_le_sum_singleton
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) -
        tripartiteInformation Ω (s.biUnion f') (t.biUnion g') (u.biUnion h')| ≤
      2 * ((∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        (∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x}) +
        (∑ m ∈ u, ∑ x ∈ symmDiff (h m) (h' m), vonNeumannEntropy Ω {x})) := by
  have h0 := abs_tripartiteInformation_three_sub_le_sum_singleton Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.biUnion h) (u.biUnion h')
  have hs := sum_singleton_symmDiff_biUnion_le Ω hΩ s f f'
  have ht := sum_singleton_symmDiff_biUnion_le Ω hΩ t g g'
  have hu := sum_singleton_symmDiff_biUnion_le Ω hΩ u h h'
  linarith

/-- **Three-family (`biUnion₃`) cardinality perturbation bound for
`tripartiteInformation`:**
`|I₃(s.biUnion f : t.biUnion g : u.biUnion h) -
    I₃(s.biUnion f' : t.biUnion g' : u.biUnion h')| ≤
  2 * ((∑ k ∈ s, |f k ∆ f' k|) + (∑ l ∈ t, |g l ∆ g' l|) + ∑ m ∈ u, |h m ∆ h' m|) * log q`. -/
theorem abs_tripartiteInformation_biUnion₃_sub_le_card
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) -
        tripartiteInformation Ω (s.biUnion f') (t.biUnion g') (u.biUnion h')| ≤
      2 * ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
        (∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ))) * Real.log q := by
  refine (abs_tripartiteInformation_three_sub_le_card Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.biUnion h) (u.biUnion h')).trans ?_
  have hs : ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le s f f'
  have ht : ((symmDiff (t.biUnion g) (t.biUnion g')).card : ℝ) ≤
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le t g g'
  have hu : ((symmDiff (u.biUnion h) (u.biUnion h')).card : ℝ) ≤
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ) := by
    exact_mod_cast card_symmDiff_biUnion_le u h h'
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) +
      (symmDiff (t.biUnion g) (t.biUnion g')).card +
      (symmDiff (u.biUnion h) (u.biUnion h')).card ≤
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ)) hlog
  linarith

/-- **Three-box `properBox₃` single-boundary perturbation bound for three-family
`tripartiteInformation`:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`), `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`), and
`h m ∆ h' m ⊆ R₃ × S₃` (`m ∈ u`),
`|I₃(s.biUnion f : t.biUnion g : u.biUnion h) -
    I₃(s.biUnion f' : t.biUnion g' : u.biUnion h')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l) +
    (2 * min(|S₃|, |R₃|) * log q) * ∑ m ∈ u, boundary (h m ∆ h' m)`. -/
theorem abs_tripartiteInformation_biUnion₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → i ∈ R₃) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) -
        tripartiteInformation Ω (s.biUnion f') (t.biUnion g') (u.biUnion h')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) *
          ∑ m ∈ u, boundary (symmDiff (h m) (h' m)) := by
  have hcard := abs_tripartiteInformation_biUnion₃_sub_le_card Ω hΩ s f f' t g g' u h h'
  have hiso₁ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    s f f' S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hiso₂ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    t g g' S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  have hiso₃ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    u h h' S₃ R₃ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ) ≤
    min (S₁.card : ℝ) (R₁.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
      min (S₂.card : ℝ) (R₂.card : ℝ) * ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
      min (S₃.card : ℝ) (R₃.card : ℝ) * ∑ m ∈ u, boundary (symmDiff (h m) (h' m))) hlog
  nlinarith

/-- **Quantum purification counterexample refuting whole-region symmetric-difference entropy
subadditivity across `biUnion`:**
On `bellGridState` (`L = 2`), taking `s = Finset.univ : Finset (Fin 2)`,
`f k = if k = 0 then ∅ else {(0, 1)}`, and `f' k = if k = 0 then Finset.univ else {(0, 1)}ᶜ`
yields `f 0 ∆ f' 0 = Finset.univ` (`S_Ω = 0`) and `f 1 ∆ f' 1 = Finset.univ` (`S_Ω = 0`), so
`∑ k ∈ s, S_Ω(f k ∆ f' k) = 0`, whereas `s.biUnion f = {(0, 1)}` (`S_Ω = log 2`) and
`s.biUnion f' = Finset.univ` (`S_Ω = 0`) give
`|S_Ω(s.biUnion f) - S_Ω(s.biUnion f')| = log 2 > 0 = ∑ k ∈ s, S_Ω(f k ∆ f' k)`, while the
singleton-entropy bound `abs_vonNeumannEntropy_biUnion_sub_le_sum_singleton` holds. -/
theorem exists_biUnion_vonNeumannEntropy_sub_gt_sum_vonNeumannEntropy_symmDiff :
    ∃ (f f' : Fin 2 → Finset (Vertex 2)),
      (∑ k ∈ (Finset.univ : Finset (Fin 2)),
          vonNeumannEntropy bellGridState (symmDiff (f k) (f' k)) = 0) ∧
        |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f) -
            vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f')| =
          Real.log 2 ∧
        (∑ k ∈ (Finset.univ : Finset (Fin 2)),
          vonNeumannEntropy bellGridState (symmDiff (f k) (f' k))) <
          |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f) -
            vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f')| ∧
        |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f) -
            vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f')| ≤
          ∑ k ∈ (Finset.univ : Finset (Fin 2)),
            ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy bellGridState {x} := by
  let f : Fin 2 → Finset (Vertex 2) := fun k => if k = 0 then ∅ else {(0, 1)}
  let f' : Fin 2 → Finset (Vertex 2) :=
    fun k => if k = 0 then Finset.univ else ({(0, 1)} : Finset (Vertex 2))ᶜ
  refine ⟨f, f', ?_, ?_, ?_,
    abs_vonNeumannEntropy_biUnion_sub_le_sum_singleton bellGridState bellGridState_norm
      Finset.univ f f'⟩
  · have h0 : symmDiff (f 0) (f' 0) = Finset.univ := by decide
    have h1 : symmDiff (f 1) (f' 1) = Finset.univ := by decide
    rw [Fin.sum_univ_two, h0, h1, vonNeumannEntropy_univ bellGridState bellGridState_norm]
    ring
  · have hu : (Finset.univ : Finset (Fin 2)).biUnion f = {(0, 1)} := by decide
    have hu' : (Finset.univ : Finset (Fin 2)).biUnion f' = Finset.univ := by decide
    have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
    rw [hu, hu', bellGridState_entropy, vonNeumannEntropy_univ bellGridState bellGridState_norm,
      sub_zero, abs_of_pos hlog]
  · have h0 : symmDiff (f 0) (f' 0) = Finset.univ := by decide
    have h1 : symmDiff (f 1) (f' 1) = Finset.univ := by decide
    have hu : (Finset.univ : Finset (Fin 2)).biUnion f = {(0, 1)} := by decide
    have hu' : (Finset.univ : Finset (Fin 2)).biUnion f' = Finset.univ := by decide
    have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
    rw [Fin.sum_univ_two, h0, h1, hu, hu', bellGridState_entropy,
      vonNeumannEntropy_univ bellGridState bellGridState_norm, add_zero, sub_zero, abs_of_pos hlog]
    exact hlog

/-! ## Section 47: Finite-intersection (`Finset.inf`) perturbation and co-box Loomis-Whitney transport -/

/-- **De Morgan identity for finite intersections (`Finset.inf`) and indexed unions (`biUnion`):**
For any index set `s` and region family `f : ι → Finset (Vertex L)`, the complement of the
finite intersection `s.inf f` is the indexed union of the individual complements `(f k)ᶜ`. -/
theorem compl_inf_eq_biUnion_compl
    {ι : Type*} (s : Finset ι) (f : ι → Finset (Vertex L)) :
    (s.inf f)ᶜ = s.biUnion (fun k => (f k)ᶜ) := by
  ext x
  simp [Finset.mem_inf]

/-- **Complement-union duality for symmetric differences of finite intersections (`Finset.inf`):**
By De Morgan's law (`compl_inf_eq_biUnion_compl`) and complement invariance of symmetric
difference (`symmDiff_compl_compl`), the symmetric difference of two finite intersections equals
the symmetric difference of the corresponding indexed unions of complements:
`(s.inf f) ∆ (s.inf f') = (s.biUnion (fun k => (f k)ᶜ)) ∆ (s.biUnion (fun k => (f' k)ᶜ))`. -/
theorem symmDiff_inf_eq_symmDiff_biUnion_compl
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    symmDiff (s.inf f) (s.inf f') =
      symmDiff (s.biUnion (fun k => (f k)ᶜ)) (s.biUnion (fun k => (f' k)ᶜ)) := by
  rw [← compl_inf_eq_biUnion_compl s f, ← compl_inf_eq_biUnion_compl s f',
    symmDiff_compl_compl]

/-- **Symmetric difference of finite intersections (`Finset.inf`) is contained in the indexed
union of indexwise symmetric differences:**
`(s.inf f) ∆ (s.inf f') ⊆ s.biUnion (fun k => f k ∆ f' k)`. -/
theorem symmDiff_inf_subset_biUnion_symmDiff
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    symmDiff (s.inf f) (s.inf f') ⊆
      s.biUnion (fun k => symmDiff (f k) (f' k)) := by
  rw [symmDiff_inf_eq_symmDiff_biUnion_compl]
  simpa only [symmDiff_compl_compl] using
    symmDiff_biUnion_subset s (fun k => (f k)ᶜ) (fun k => (f' k)ᶜ)

/-- **Cardinality subadditivity for symmetric differences of finite intersections (`Finset.inf`):**
`|(s.inf f) ∆ (s.inf f')| ≤ ∑ k ∈ s, |f k ∆ f' k|`. -/
theorem card_symmDiff_inf_le
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    (symmDiff (s.inf f) (s.inf f')).card ≤
      ∑ k ∈ s, (symmDiff (f k) (f' k)).card :=
  (Finset.card_le_card (symmDiff_inf_subset_biUnion_symmDiff s f f')).trans
    Finset.card_biUnion_le

/-- **Singleton-entropy subadditivity for symmetric differences of finite intersections
(`Finset.inf`):**
`∑ x ∈ (s.inf f) ∆ (s.inf f'), S_Ω({x}) ≤ ∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x})`. -/
theorem sum_singleton_symmDiff_inf_le
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    ∑ x ∈ symmDiff (s.inf f) (s.inf f'), vonNeumannEntropy Ω {x} ≤
      ∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x} :=
  (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ
    (symmDiff_inf_subset_biUnion_symmDiff s f f')).trans
    (sum_singleton_vonNeumannEntropy_biUnion_le Ω hΩ s (fun k => symmDiff (f k) (f' k)))

/-- **Co-support inclusion of symmetric difference:**
Because `A ∆ A' = Aᶜ ∆ A'ᶜ ⊆ Aᶜ ∪ A'ᶜ`, every element of `A ∆ A'` belongs to `Aᶜ ∪ A'ᶜ`. -/
theorem symmDiff_subset_union_compl (A A' : Finset (Vertex L)) :
    symmDiff A A' ⊆ Aᶜ ∪ A'ᶜ := by
  intro x hx
  rw [← symmDiff_compl_compl, Finset.mem_symmDiff] at hx
  rw [Finset.mem_union]
  rcases hx with ⟨h1, _⟩ | ⟨h1, _⟩
  · exact Or.inl h1
  · exact Or.inr h1

/-- **Predicate transfer from endpoint complements `Aᶜ` and `A'ᶜ` to `A ∆ A'`:**
If every vertex of `Aᶜ` and every vertex of `A'ᶜ` satisfies `P`, then every vertex of
`A ∆ A'` satisfies `P`. -/
theorem mem_of_mem_symmDiff_of_compl
    {A A' : Finset (Vertex L)} {P : Vertex L → Prop}
    (hA : ∀ x ∈ Aᶜ, P x) (hA' : ∀ x ∈ A'ᶜ, P x)
    {x : Vertex L} (hx : x ∈ symmDiff A A') : P x := by
  have h := symmDiff_subset_union_compl A A' hx
  rw [Finset.mem_union] at h
  rcases h with h | h
  · exact hA x h
  · exact hA' x h

/-- **Co-box endpoint Loomis-Whitney bound on the sum of symmetric-difference cardinalities:**
When both endpoint complements `(f k)ᶜ` and `(f' k)ᶜ` lie inside a proper box `R × S` for every
`k ∈ s`, their symmetric difference `f k ∆ f' k = (f k)ᶜ ∆ (f' k)ᶜ ⊆ (f k)ᶜ ∪ (f' k)ᶜ` also
lies inside `R × S`, giving
`∑ k ∈ s, |f k ∆ f' k| ≤ min(|S|, |R|) * ∑ k ∈ s, boundary (f k ∆ f' k)`. -/
theorem sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_compl_properBox
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → j ∈ S)
    (hf'S : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → i ∈ R)
    (hf'R : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → i ∈ R) :
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) ≤
      min (S.card : ℝ) (R.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) :=
  sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox s f f' S R hproperS hproperR
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfS k hk x.1 x.2 hx) (fun x hx => hf'S k hk x.1 x.2 hx) hij)
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfR k hk x.1 x.2 hx) (fun x hx => hf'R k hk x.1 x.2 hx) hij)

/-- **Co-box endpoint (`(f k)ᶜ, (f' k)ᶜ ⊆ R × S`) Loomis-Whitney perturbation bound for
indexed unions (`biUnion`):**
Whereas assuming only `(f k ∆ f' k)ᶜ ⊆ R × S` fails to control
`|S_Ω(s.biUnion f) - S_Ω(s.biUnion f')|`
(see `exists_biUnion_vonNeumannEntropy_sub_gt_sum_boundary_of_symmDiff_compl_properBox`),
constraining both endpoint complements `(f k)ᶜ, (f' k)ᶜ ⊆ R × S` forces `f k ∆ f' k ⊆ R × S` and
yields the single-boundary Loomis-Whitney bound:
`|S_Ω(s.biUnion f) - S_Ω(s.biUnion f')| ≤
  (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k)`. -/
theorem abs_vonNeumannEntropy_biUnion_sub_le_min_colRow_log_bdry_of_compl_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → j ∈ S)
    (hf'S : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → i ∈ R)
    (hf'R : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → i ∈ R) :
    |vonNeumannEntropy Ω (s.biUnion f) - vonNeumannEntropy Ω (s.biUnion f')| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) :=
  abs_vonNeumannEntropy_biUnion_sub_le_min_colRow_log_bdry_of_properBox Ω hΩ s f f' S R
    hproperS hproperR
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfS k hk x.1 x.2 hx) (fun x hx => hf'S k hk x.1 x.2 hx) hij)
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfR k hk x.1 x.2 hx) (fun x hx => hf'R k hk x.1 x.2 hx) hij)

/-- **Pure-state De Morgan entropy duality (`S_Ω(s.inf f) = S_Ω(s.biUnion (fun k => (f k)ᶜ))`):**
For any normalized state `‖Ω‖ = 1`, the von Neumann entropy of a finite intersection `s.inf f`
equals the von Neumann entropy of the indexed union of the complements `(f k)ᶜ`. -/
theorem vonNeumannEntropy_inf_eq_biUnion_compl
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) :
    vonNeumannEntropy Ω (s.inf f) =
      vonNeumannEntropy Ω (s.biUnion (fun k => (f k)ᶜ)) := by
  rw [← compl_inf_eq_biUnion_compl, ← vonNeumannEntropy_compl Ω hΩ]

/-- **Exact equality between finite-intersection and complement-union entropy perturbations:**
`|S_Ω(s.inf f) - S_Ω(s.inf f')| =
  |S_Ω(s.biUnion (fun k => (f k)ᶜ)) - S_Ω(s.biUnion (fun k => (f' k)ᶜ))|`. -/
theorem abs_vonNeumannEntropy_inf_sub_eq_biUnion_compl
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    |vonNeumannEntropy Ω (s.inf f) - vonNeumannEntropy Ω (s.inf f')| =
      |vonNeumannEntropy Ω (s.biUnion (fun k => (f k)ᶜ)) -
        vonNeumannEntropy Ω (s.biUnion (fun k => (f' k)ᶜ))| := by
  rw [vonNeumannEntropy_inf_eq_biUnion_compl Ω hΩ s f,
    vonNeumannEntropy_inf_eq_biUnion_compl Ω hΩ s f']

/-- **Finite-intersection (`Finset.inf`) singleton-entropy perturbation bound for
`vonNeumannEntropy`:**
`|S_Ω(s.inf f) - S_Ω(s.inf f')| ≤ ∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x})`. -/
theorem abs_vonNeumannEntropy_inf_sub_le_sum_singleton
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    |vonNeumannEntropy Ω (s.inf f) - vonNeumannEntropy Ω (s.inf f')| ≤
      ∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x} :=
  (abs_vonNeumannEntropy_sub_le_sum_singleton Ω hΩ (s.inf f) (s.inf f')).trans
    (sum_singleton_symmDiff_inf_le Ω hΩ s f f')

/-- **Finite-intersection (`Finset.inf`) cardinality perturbation bound for
`vonNeumannEntropy`:**
`|S_Ω(s.inf f) - S_Ω(s.inf f')| ≤ (∑ k ∈ s, |f k ∆ f' k|) * log q`. -/
theorem abs_vonNeumannEntropy_inf_sub_le_card
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    |vonNeumannEntropy Ω (s.inf f) - vonNeumannEntropy Ω (s.inf f')| ≤
      (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) * Real.log q := by
  refine (abs_vonNeumannEntropy_sub_le_card_symmDiff Ω hΩ (s.inf f) (s.inf f')).trans ?_
  have hc : ((symmDiff (s.inf f) (s.inf f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le s f f'
  exact mul_le_mul_of_nonneg_right hc (Real.log_natCast_nonneg q)

/-- **Finite-intersection (`Finset.inf`) proper-box single-boundary perturbation bound for
`vonNeumannEntropy`:**
When each indexwise perturbation `f k ∆ f' k` (`k ∈ s`) lies in a proper box `R × S`,
`|S_Ω(s.inf f) - S_Ω(s.inf f')| ≤
  (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k)`. -/
theorem abs_vonNeumannEntropy_inf_sub_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R) :
    |vonNeumannEntropy Ω (s.inf f) - vonNeumannEntropy Ω (s.inf f')| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) := by
  have hcard := abs_vonNeumannEntropy_inf_sub_le_card Ω hΩ s f f'
  have hiso := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    s f f' S R hproperS hproperR hfS hfR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- **Finite-intersection (`Finset.inf`) co-box endpoint (`(f k)ᶜ, (f' k)ᶜ ⊆ R × S`)
single-boundary perturbation bound for `vonNeumannEntropy`:**
When each region `f k` and `f' k` (`k ∈ s`) is co-supported in a proper box `R × S`
(`(f k)ᶜ ⊆ R × S` and `(f' k)ᶜ ⊆ R × S`),
`|S_Ω(s.inf f) - S_Ω(s.inf f')| ≤
  (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k)`. -/
theorem abs_vonNeumannEntropy_inf_sub_le_min_colRow_log_bdry_of_compl_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → j ∈ S)
    (hf'S : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → i ∈ R)
    (hf'R : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → i ∈ R) :
    |vonNeumannEntropy Ω (s.inf f) - vonNeumannEntropy Ω (s.inf f')| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) :=
  abs_vonNeumannEntropy_inf_sub_le_min_colRow_log_bdry_of_properBox Ω hΩ s f f' S R
    hproperS hproperR
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfS k hk x.1 x.2 hx) (fun x hx => hf'S k hk x.1 x.2 hx) hij)
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfR k hk x.1 x.2 hx) (fun x hx => hf'R k hk x.1 x.2 hx) hij)

/-- **Two-family finite-intersection (`Finset.inf`) singleton-entropy perturbation bound for
`conditionalEntropy`:**
`|S_Ω(s.inf f | t.inf g) - S_Ω(s.inf f' | t.inf g')| ≤
  ∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) + 2 * ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x})`. -/
theorem abs_conditionalEntropy_inf_both_sub_le_sum_singleton
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |conditionalEntropy Ω (s.inf f) (t.inf g) -
        conditionalEntropy Ω (s.inf f') (t.inf g')| ≤
      (∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        2 * ∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x} := by
  have h0 := abs_conditionalEntropy_both_sub_le_sum_singleton Ω hΩ
    (s.inf f) (s.inf f') (t.inf g) (t.inf g')
  have hs := sum_singleton_symmDiff_inf_le Ω hΩ s f f'
  have ht := sum_singleton_symmDiff_inf_le Ω hΩ t g g'
  linarith

/-- **Two-family finite-intersection (`Finset.inf`) cardinality perturbation bound for
`conditionalEntropy`:**
`|S_Ω(s.inf f | t.inf g) - S_Ω(s.inf f' | t.inf g')| ≤
  ((∑ k ∈ s, |f k ∆ f' k|) + 2 * ∑ l ∈ t, |g l ∆ g' l|) * log q`. -/
theorem abs_conditionalEntropy_inf_both_sub_le_card
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |conditionalEntropy Ω (s.inf f) (t.inf g) -
        conditionalEntropy Ω (s.inf f') (t.inf g')| ≤
      ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        2 * ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) * Real.log q := by
  refine (abs_conditionalEntropy_both_sub_le_card Ω hΩ
    (s.inf f) (s.inf f') (t.inf g) (t.inf g')).trans ?_
  have hs : ((symmDiff (s.inf f) (s.inf f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le s f f'
  have ht : ((symmDiff (t.inf g) (t.inf g')).card : ℝ) ≤
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le t g g'
  exact mul_le_mul_of_nonneg_right (by linarith) (Real.log_natCast_nonneg q)

/-- **Separate-box `properBox₂` single-boundary perturbation bound for two-family
finite-intersection (`Finset.inf`) `conditionalEntropy`:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`) and `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`),
`|S_Ω(s.inf f | t.inf g) - S_Ω(s.inf f' | t.inf g')| ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_conditionalEntropy_inf_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂) :
    |conditionalEntropy Ω (s.inf f) (t.inf g) -
        conditionalEntropy Ω (s.inf f') (t.inf g')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) := by
  have hcard := abs_conditionalEntropy_inf_both_sub_le_card Ω hΩ s f f' t g g'
  have hiso₁ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    s f f' S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hiso₂ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    t g g' S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      2 * ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) ≤
    min (S₁.card : ℝ) (R₁.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
      2 * (min (S₂.card : ℝ) (R₂.card : ℝ) * ∑ l ∈ t, boundary (symmDiff (g l) (g' l)))) hlog
  nlinarith

/-- **Co-box endpoint `compl_properBox₂` single-boundary perturbation bound for two-family
finite-intersection (`Finset.inf`) `conditionalEntropy`:**
When `(f k)ᶜ, (f' k)ᶜ ⊆ R₁ × S₁` (`k ∈ s`) and `(g l)ᶜ, (g' l)ᶜ ⊆ R₂ × S₂` (`l ∈ t`),
`|S_Ω(s.inf f | t.inf g) - S_Ω(s.inf f' | t.inf g')| ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_conditionalEntropy_inf_both_sub_le_add_min_colRow_log_bdry_of_compl_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → j ∈ S₁)
    (hf'S₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → i ∈ R₁)
    (hf'R₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → j ∈ S₂)
    (hg'S₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → i ∈ R₂)
    (hg'R₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → i ∈ R₂) :
    |conditionalEntropy Ω (s.inf f) (t.inf g) -
        conditionalEntropy Ω (s.inf f') (t.inf g')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) :=
  abs_conditionalEntropy_inf_both_sub_le_add_min_colRow_log_bdry_of_properBox₂ Ω hΩ
    s f f' t g g' S₁ R₁ S₂ R₂ hproperS₁ hproperR₁
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfS₁ k hk x.1 x.2 hx) (fun x hx => hf'S₁ k hk x.1 x.2 hx) hij)
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfR₁ k hk x.1 x.2 hx) (fun x hx => hf'R₁ k hk x.1 x.2 hx) hij)
    hproperS₂ hproperR₂
    (fun l hl _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hgS₂ l hl x.1 x.2 hx) (fun x hx => hg'S₂ l hl x.1 x.2 hx) hij)
    (fun l hl _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hgR₂ l hl x.1 x.2 hx) (fun x hx => hg'R₂ l hl x.1 x.2 hx) hij)

/-- **Two-family finite-intersection (`Finset.inf`) singleton-entropy perturbation bound for
`mutualInformation`:**
`|I_Ω(s.inf f : t.inf g) - I_Ω(s.inf f' : t.inf g')| ≤
  2 * (∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) + ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x}))`. -/
theorem abs_mutualInformation_inf_both_sub_le_sum_singleton
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |mutualInformation Ω (s.inf f) (t.inf g) -
        mutualInformation Ω (s.inf f') (t.inf g')| ≤
      2 * ((∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        ∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x}) := by
  have h0 := abs_mutualInformation_both_sub_le_sum_singleton Ω hΩ
    (s.inf f) (s.inf f') (t.inf g) (t.inf g')
  have hs := sum_singleton_symmDiff_inf_le Ω hΩ s f f'
  have ht := sum_singleton_symmDiff_inf_le Ω hΩ t g g'
  linarith

/-- **Two-family finite-intersection (`Finset.inf`) cardinality perturbation bound for
`mutualInformation`:**
`|I_Ω(s.inf f : t.inf g) - I_Ω(s.inf f' : t.inf g')| ≤
  2 * ((∑ k ∈ s, |f k ∆ f' k|) + ∑ l ∈ t, |g l ∆ g' l|) * log q`. -/
theorem abs_mutualInformation_inf_both_sub_le_card
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |mutualInformation Ω (s.inf f) (t.inf g) -
        mutualInformation Ω (s.inf f') (t.inf g')| ≤
      2 * ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) * Real.log q := by
  refine (abs_mutualInformation_both_sub_le_card Ω hΩ
    (s.inf f) (s.inf f') (t.inf g) (t.inf g')).trans ?_
  have hs : ((symmDiff (s.inf f) (s.inf f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le s f f'
  have ht : ((symmDiff (t.inf g) (t.inf g')).card : ℝ) ≤
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le t g g'
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    ((symmDiff (s.inf f) (s.inf f')).card : ℝ) +
      (symmDiff (t.inf g) (t.inf g')).card ≤
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) hlog
  linarith

/-- **Separate-box `properBox₂` single-boundary perturbation bound for two-family
finite-intersection (`Finset.inf`) `mutualInformation`:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`) and `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`),
`|I_Ω(s.inf f : t.inf g) - I_Ω(s.inf f' : t.inf g')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_mutualInformation_inf_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂) :
    |mutualInformation Ω (s.inf f) (t.inf g) -
        mutualInformation Ω (s.inf f') (t.inf g')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) := by
  have hcard := abs_mutualInformation_inf_both_sub_le_card Ω hΩ s f f' t g g'
  have hiso₁ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    s f f' S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hiso₂ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    t g g' S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) ≤
    min (S₁.card : ℝ) (R₁.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
      min (S₂.card : ℝ) (R₂.card : ℝ) * ∑ l ∈ t, boundary (symmDiff (g l) (g' l))) hlog
  nlinarith

/-- **Co-box endpoint `compl_properBox₂` single-boundary perturbation bound for two-family
finite-intersection (`Finset.inf`) `mutualInformation`:**
When `(f k)ᶜ, (f' k)ᶜ ⊆ R₁ × S₁` (`k ∈ s`) and `(g l)ᶜ, (g' l)ᶜ ⊆ R₂ × S₂` (`l ∈ t`),
`|I_Ω(s.inf f : t.inf g) - I_Ω(s.inf f' : t.inf g')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_mutualInformation_inf_both_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → j ∈ S₁)
    (hf'S₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → i ∈ R₁)
    (hf'R₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → j ∈ S₂)
    (hg'S₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → i ∈ R₂)
    (hg'R₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → i ∈ R₂) :
    |mutualInformation Ω (s.inf f) (t.inf g) -
        mutualInformation Ω (s.inf f') (t.inf g')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) :=
  abs_mutualInformation_inf_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂ Ω hΩ
    s f f' t g g' S₁ R₁ S₂ R₂ hproperS₁ hproperR₁
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfS₁ k hk x.1 x.2 hx) (fun x hx => hf'S₁ k hk x.1 x.2 hx) hij)
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfR₁ k hk x.1 x.2 hx) (fun x hx => hf'R₁ k hk x.1 x.2 hx) hij)
    hproperS₂ hproperR₂
    (fun l hl _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hgS₂ l hl x.1 x.2 hx) (fun x hx => hg'S₂ l hl x.1 x.2 hx) hij)
    (fun l hl _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hgR₂ l hl x.1 x.2 hx) (fun x hx => hg'R₂ l hl x.1 x.2 hx) hij)

/-- **Three-family finite-intersection (`Finset.inf`) singleton-entropy perturbation bound for
`conditionalMutualInformation`:**
`|I_Ω(s.inf f : t.inf g | u.inf h) - I_Ω(s.inf f' : t.inf g' | u.inf h')| ≤
  2 * (∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) +
    ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x}) +
    ∑ m ∈ u, ∑ x ∈ h m ∆ h' m, S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_inf₃_sub_le_sum_singleton
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |conditionalMutualInformation Ω (s.inf f) (t.inf g) (u.inf h) -
        conditionalMutualInformation Ω (s.inf f') (t.inf g') (u.inf h')| ≤
      2 * ((∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        (∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x}) +
        (∑ m ∈ u, ∑ x ∈ symmDiff (h m) (h' m), vonNeumannEntropy Ω {x})) := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_two_sum_singleton Ω hΩ
    (s.inf f) (s.inf f') (t.inf g) (t.inf g') (u.inf h) (u.inf h')
  have hs := sum_singleton_symmDiff_inf_le Ω hΩ s f f'
  have ht := sum_singleton_symmDiff_inf_le Ω hΩ t g g'
  have hu := sum_singleton_symmDiff_inf_le Ω hΩ u h h'
  linarith

/-- **Three-family finite-intersection (`Finset.inf`) cardinality perturbation bound for
`conditionalMutualInformation`:**
`|I_Ω(s.inf f : t.inf g | u.inf h) - I_Ω(s.inf f' : t.inf g' | u.inf h')| ≤
  2 * ((∑ k ∈ s, |f k ∆ f' k|) + (∑ l ∈ t, |g l ∆ g' l|) + ∑ m ∈ u, |h m ∆ h' m|) * log q`. -/
theorem abs_conditionalMutualInformation_inf₃_sub_le_card
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |conditionalMutualInformation Ω (s.inf f) (t.inf g) (u.inf h) -
        conditionalMutualInformation Ω (s.inf f') (t.inf g') (u.inf h')| ≤
      2 * ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
        (∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ))) * Real.log q := by
  refine (abs_conditionalMutualInformation_three_sub_le_card Ω hΩ
    (s.inf f) (s.inf f') (t.inf g) (t.inf g') (u.inf h) (u.inf h')).trans ?_
  have hs : ((symmDiff (s.inf f) (s.inf f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le s f f'
  have ht : ((symmDiff (t.inf g) (t.inf g')).card : ℝ) ≤
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le t g g'
  have hu : ((symmDiff (u.inf h) (u.inf h')).card : ℝ) ≤
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le u h h'
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    ((symmDiff (s.inf f) (s.inf f')).card : ℝ) +
      (symmDiff (t.inf g) (t.inf g')).card +
      (symmDiff (u.inf h) (u.inf h')).card ≤
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ)) hlog
  linarith

/-- **Three-box `properBox₃` single-boundary perturbation bound for three-family
finite-intersection (`Finset.inf`) `conditionalMutualInformation`:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`), `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`), and
`h m ∆ h' m ⊆ R₃ × S₃` (`m ∈ u`),
`|I_Ω(s.inf f : t.inf g | u.inf h) - I_Ω(s.inf f' : t.inf g' | u.inf h')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l) +
    (2 * min(|S₃|, |R₃|) * log q) * ∑ m ∈ u, boundary (h m ∆ h' m)`. -/
theorem abs_conditionalMutualInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.inf f) (t.inf g) (u.inf h) -
        conditionalMutualInformation Ω (s.inf f') (t.inf g') (u.inf h')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) *
          ∑ m ∈ u, boundary (symmDiff (h m) (h' m)) := by
  have hcard := abs_conditionalMutualInformation_inf₃_sub_le_card Ω hΩ s f f' t g g' u h h'
  have hiso₁ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    s f f' S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hiso₂ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    t g g' S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  have hiso₃ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    u h h' S₃ R₃ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ) ≤
    min (S₁.card : ℝ) (R₁.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
      min (S₂.card : ℝ) (R₂.card : ℝ) * ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
      min (S₃.card : ℝ) (R₃.card : ℝ) * ∑ m ∈ u, boundary (symmDiff (h m) (h' m))) hlog
  nlinarith

/-- **Co-box endpoint `compl_properBox₃` single-boundary perturbation bound for three-family
finite-intersection (`Finset.inf`) `conditionalMutualInformation`:**
When `(f k)ᶜ, (f' k)ᶜ ⊆ R₁ × S₁` (`k ∈ s`), `(g l)ᶜ, (g' l)ᶜ ⊆ R₂ × S₂` (`l ∈ t`), and
`(h m)ᶜ, (h' m)ᶜ ⊆ R₃ × S₃` (`m ∈ u`),
`|I_Ω(s.inf f : t.inf g | u.inf h) - I_Ω(s.inf f' : t.inf g' | u.inf h')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l) +
    (2 * min(|S₃|, |R₃|) * log q) * ∑ m ∈ u, boundary (h m ∆ h' m)`. -/
theorem abs_conditionalMutualInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → j ∈ S₁)
    (hf'S₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → i ∈ R₁)
    (hf'R₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → j ∈ S₂)
    (hg'S₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → i ∈ R₂)
    (hg'R₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h m)ᶜ → j ∈ S₃)
    (hh'S₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h' m)ᶜ → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h m)ᶜ → i ∈ R₃)
    (hh'R₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h' m)ᶜ → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.inf f) (t.inf g) (u.inf h) -
        conditionalMutualInformation Ω (s.inf f') (t.inf g') (u.inf h')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) *
          ∑ m ∈ u, boundary (symmDiff (h m) (h' m)) :=
  abs_conditionalMutualInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃ Ω hΩ
    s f f' t g g' u h h' S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfS₁ k hk x.1 x.2 hx) (fun x hx => hf'S₁ k hk x.1 x.2 hx) hij)
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfR₁ k hk x.1 x.2 hx) (fun x hx => hf'R₁ k hk x.1 x.2 hx) hij)
    hproperS₂ hproperR₂
    (fun l hl _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hgS₂ l hl x.1 x.2 hx) (fun x hx => hg'S₂ l hl x.1 x.2 hx) hij)
    (fun l hl _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hgR₂ l hl x.1 x.2 hx) (fun x hx => hg'R₂ l hl x.1 x.2 hx) hij)
    hproperS₃ hproperR₃
    (fun m hm _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hhS₃ m hm x.1 x.2 hx) (fun x hx => hh'S₃ m hm x.1 x.2 hx) hij)
    (fun m hm _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hhR₃ m hm x.1 x.2 hx) (fun x hx => hh'R₃ m hm x.1 x.2 hx) hij)

/-- **Three-family finite-intersection (`Finset.inf`) singleton-entropy perturbation bound for
`tripartiteInformation`:**
`|I₃(s.inf f : t.inf g : u.inf h) - I₃(s.inf f' : t.inf g' : u.inf h')| ≤
  2 * (∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) +
    ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x}) +
    ∑ m ∈ u, ∑ x ∈ h m ∆ h' m, S_Ω({x}))`. -/
theorem abs_tripartiteInformation_inf₃_sub_le_sum_singleton
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |tripartiteInformation Ω (s.inf f) (t.inf g) (u.inf h) -
        tripartiteInformation Ω (s.inf f') (t.inf g') (u.inf h')| ≤
      2 * ((∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        (∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x}) +
        (∑ m ∈ u, ∑ x ∈ symmDiff (h m) (h' m), vonNeumannEntropy Ω {x})) := by
  have h0 := abs_tripartiteInformation_three_sub_le_sum_singleton Ω hΩ
    (s.inf f) (s.inf f') (t.inf g) (t.inf g') (u.inf h) (u.inf h')
  have hs := sum_singleton_symmDiff_inf_le Ω hΩ s f f'
  have ht := sum_singleton_symmDiff_inf_le Ω hΩ t g g'
  have hu := sum_singleton_symmDiff_inf_le Ω hΩ u h h'
  linarith

/-- **Three-family finite-intersection (`Finset.inf`) cardinality perturbation bound for
`tripartiteInformation`:**
`|I₃(s.inf f : t.inf g : u.inf h) - I₃(s.inf f' : t.inf g' : u.inf h')| ≤
  2 * ((∑ k ∈ s, |f k ∆ f' k|) + (∑ l ∈ t, |g l ∆ g' l|) + ∑ m ∈ u, |h m ∆ h' m|) * log q`. -/
theorem abs_tripartiteInformation_inf₃_sub_le_card
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |tripartiteInformation Ω (s.inf f) (t.inf g) (u.inf h) -
        tripartiteInformation Ω (s.inf f') (t.inf g') (u.inf h')| ≤
      2 * ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
        (∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ))) * Real.log q := by
  refine (abs_tripartiteInformation_three_sub_le_card Ω hΩ
    (s.inf f) (s.inf f') (t.inf g) (t.inf g') (u.inf h) (u.inf h')).trans ?_
  have hs : ((symmDiff (s.inf f) (s.inf f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le s f f'
  have ht : ((symmDiff (t.inf g) (t.inf g')).card : ℝ) ≤
      ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le t g g'
  have hu : ((symmDiff (u.inf h) (u.inf h')).card : ℝ) ≤
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ) := by
    exact_mod_cast card_symmDiff_inf_le u h h'
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    ((symmDiff (s.inf f) (s.inf f')).card : ℝ) +
      (symmDiff (t.inf g) (t.inf g')).card +
      (symmDiff (u.inf h) (u.inf h')).card ≤
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ)) hlog
  linarith

/-- **Three-box `properBox₃` single-boundary perturbation bound for three-family
finite-intersection (`Finset.inf`) `tripartiteInformation`:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`), `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`), and
`h m ∆ h' m ⊆ R₃ × S₃` (`m ∈ u`),
`|I₃(s.inf f : t.inf g : u.inf h) - I₃(s.inf f' : t.inf g' : u.inf h')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l) +
    (2 * min(|S₃|, |R₃|) * log q) * ∑ m ∈ u, boundary (h m ∆ h' m)`. -/
theorem abs_tripartiteInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → i ∈ R₃) :
    |tripartiteInformation Ω (s.inf f) (t.inf g) (u.inf h) -
        tripartiteInformation Ω (s.inf f') (t.inf g') (u.inf h')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) *
          ∑ m ∈ u, boundary (symmDiff (h m) (h' m)) := by
  have hcard := abs_tripartiteInformation_inf₃_sub_le_card Ω hΩ s f f' t g g' u h h'
  have hiso₁ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    s f f' S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hiso₂ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    t g g' S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  have hiso₃ := sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
    u h h' S₃ R₃ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    (∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
      (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
      ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ) ≤
    min (S₁.card : ℝ) (R₁.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
      min (S₂.card : ℝ) (R₂.card : ℝ) * ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
      min (S₃.card : ℝ) (R₃.card : ℝ) * ∑ m ∈ u, boundary (symmDiff (h m) (h' m))) hlog
  nlinarith

/-- **Co-box endpoint `compl_properBox₃` single-boundary perturbation bound for three-family
finite-intersection (`Finset.inf`) `tripartiteInformation`:**
When `(f k)ᶜ, (f' k)ᶜ ⊆ R₁ × S₁` (`k ∈ s`), `(g l)ᶜ, (g' l)ᶜ ⊆ R₂ × S₂` (`l ∈ t`), and
`(h m)ᶜ, (h' m)ᶜ ⊆ R₃ × S₃` (`m ∈ u`),
`|I₃(s.inf f : t.inf g : u.inf h) - I₃(s.inf f' : t.inf g' : u.inf h')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l) +
    (2 * min(|S₃|, |R₃|) * log q) * ∑ m ∈ u, boundary (h m ∆ h' m)`. -/
theorem abs_tripartiteInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → j ∈ S₁)
    (hf'S₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → i ∈ R₁)
    (hf'R₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → j ∈ S₂)
    (hg'S₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → i ∈ R₂)
    (hg'R₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h m)ᶜ → j ∈ S₃)
    (hh'S₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h' m)ᶜ → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h m)ᶜ → i ∈ R₃)
    (hh'R₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h' m)ᶜ → i ∈ R₃) :
    |tripartiteInformation Ω (s.inf f) (t.inf g) (u.inf h) -
        tripartiteInformation Ω (s.inf f') (t.inf g') (u.inf h')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) *
          ∑ m ∈ u, boundary (symmDiff (h m) (h' m)) :=
  abs_tripartiteInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃ Ω hΩ
    s f f' t g g' u h h' S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfS₁ k hk x.1 x.2 hx) (fun x hx => hf'S₁ k hk x.1 x.2 hx) hij)
    (fun k hk _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hfR₁ k hk x.1 x.2 hx) (fun x hx => hf'R₁ k hk x.1 x.2 hx) hij)
    hproperS₂ hproperR₂
    (fun l hl _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hgS₂ l hl x.1 x.2 hx) (fun x hx => hg'S₂ l hl x.1 x.2 hx) hij)
    (fun l hl _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hgR₂ l hl x.1 x.2 hx) (fun x hx => hg'R₂ l hl x.1 x.2 hx) hij)
    hproperS₃ hproperR₃
    (fun m hm _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hhS₃ m hm x.1 x.2 hx) (fun x hx => hh'S₃ m hm x.1 x.2 hx) hij)
    (fun m hm _ _ hij => mem_of_mem_symmDiff_of_compl
      (fun x hx => hhR₃ m hm x.1 x.2 hx) (fun x hx => hh'R₃ m hm x.1 x.2 hx) hij)

/-- **Counterexample refuting the naive `(f k ∆ f' k)ᶜ ⊆ R × S` co-box perimeter bound:**
At `L = 2` on `bellGridState`, taking `f 0 = ∅, f 1 = {(0, 1)}` and `f' 0 = univ, f' 1 = {(0, 1)}ᶜ`
gives `f k ∆ f' k = univ` for each `k ∈ Fin 2`. Consequently `(f k ∆ f' k)ᶜ = ∅ ⊆ {0} × {0}`
satisfies the naive symmetric-difference co-box condition for the proper box `R = S = {0}`, and
`∑ k, boundary (f k ∆ f' k) = 0`, yet `|S_Ω(⋃ k, f k) - S_Ω(⋃ k, f' k)| = log 2 > 0`. This proves
that `(f k ∆ f' k)ᶜ ⊆ R × S` is insufficient for co-box Loomis-Whitney transport, whereas the
endpoint co-box condition `(f k)ᶜ, (f' k)ᶜ ⊆ R × S`
(`abs_vonNeumannEntropy_biUnion_sub_le_min_colRow_log_bdry_of_compl_properBox`) is a sufficient
repair. -/
theorem exists_biUnion_vonNeumannEntropy_sub_gt_sum_boundary_of_symmDiff_compl_properBox :
    ∃ (f f' : Fin 2 → Finset (Vertex 2)) (S R : Finset (Fin 2)),
      (∃ j₀ : Fin 2, j₀ ∉ S) ∧ (∃ i₀ : Fin 2, i₀ ∉ R) ∧
      (∀ k ∈ (Finset.univ : Finset (Fin 2)),
        ∀ i j : Fin 2, (i, j) ∈ (symmDiff (f k) (f' k))ᶜ → j ∈ S ∧ i ∈ R) ∧
      (∑ k ∈ (Finset.univ : Finset (Fin 2)), boundary (symmDiff (f k) (f' k)) = 0) ∧
      |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f) -
        vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f')| =
          Real.log 2 ∧
      (min (S.card : ℝ) (R.card : ℝ) * Real.log (2 : ℕ)) *
          ∑ k ∈ (Finset.univ : Finset (Fin 2)), boundary (symmDiff (f k) (f' k)) <
        |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f) -
          vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f')| := by
  let f : Fin 2 → Finset (Vertex 2) := fun k => if k = 0 then ∅ else {(0, 1)}
  let f' : Fin 2 → Finset (Vertex 2) :=
    fun k => if k = 0 then Finset.univ else ({(0, 1)} : Finset (Vertex 2))ᶜ
  have h0 : symmDiff (f 0) (f' 0) = Finset.univ := by decide
  have h1 : symmDiff (f 1) (f' 1) = Finset.univ := by decide
  have hbdry : ∑ k ∈ (Finset.univ : Finset (Fin 2)), boundary (symmDiff (f k) (f' k)) = 0 := by
    rw [Fin.sum_univ_two, h0, h1, boundary_univ]
    ring
  have hent : |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f) -
      vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).biUnion f')| =
      Real.log 2 := by
    have hu : (Finset.univ : Finset (Fin 2)).biUnion f = {(0, 1)} := by decide
    have hu' : (Finset.univ : Finset (Fin 2)).biUnion f' = Finset.univ := by decide
    have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
    rw [hu, hu', bellGridState_entropy, vonNeumannEntropy_univ bellGridState bellGridState_norm,
      sub_zero, abs_of_pos hlog]
  refine ⟨f, f', {0}, {0}, ⟨1, by decide⟩, ⟨1, by decide⟩, by decide, hbdry, hent, ?_⟩
  rw [hbdry, hent, mul_zero]
  exact Real.log_pos (by norm_num)

/-- **Dual finite-intersection (`Finset.inf`) counterexample to whole-region symmetric-difference
subadditivity:**
Taking complements of `exists_biUnion_vonNeumannEntropy_sub_gt_sum_vonNeumannEntropy_symmDiff`
at `L = 2` on `bellGridState` (`f 0 = univ, f 1 = {(0, 1)}ᶜ` with `univ.inf f = {(0, 1)}ᶜ`, and
`f' 0 = ∅, f' 1 = {(0, 1)}` with `univ.inf f' = ∅`) gives `f k ∆ f' k = univ`
(`S_Ω(f k ∆ f' k) = 0`) for each `k ∈ Fin 2`, whereas
`|S_Ω(univ.inf f) - S_Ω(univ.inf f')| = log 2 > 0`, while the singleton-entropy intersection
bound `abs_vonNeumannEntropy_inf_sub_le_sum_singleton` holds (`log 2 ≤ 4 log 2`). -/
theorem exists_inf_vonNeumannEntropy_sub_gt_sum_vonNeumannEntropy_symmDiff :
    ∃ f f' : Fin 2 → Finset (Vertex 2),
      (∑ k ∈ (Finset.univ : Finset (Fin 2)),
        vonNeumannEntropy bellGridState (symmDiff (f k) (f' k)) = 0) ∧
      |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f) -
        vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f')| =
          Real.log 2 ∧
      (∑ k ∈ (Finset.univ : Finset (Fin 2)),
        vonNeumannEntropy bellGridState (symmDiff (f k) (f' k)) <
          |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f) -
            vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f')|) ∧
      |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f) -
        vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f')| ≤
          ∑ k ∈ (Finset.univ : Finset (Fin 2)),
            ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy bellGridState {x} := by
  let f : Fin 2 → Finset (Vertex 2) :=
    fun k => if k = 0 then Finset.univ else ({(0, 1)} : Finset (Vertex 2))ᶜ
  let f' : Fin 2 → Finset (Vertex 2) := fun k => if k = 0 then ∅ else {(0, 1)}
  have h0 : symmDiff (f 0) (f' 0) = Finset.univ := by decide
  have h1 : symmDiff (f 1) (f' 1) = Finset.univ := by decide
  have hsum : ∑ k ∈ (Finset.univ : Finset (Fin 2)),
      vonNeumannEntropy bellGridState (symmDiff (f k) (f' k)) = 0 := by
    rw [Fin.sum_univ_two, h0, h1, vonNeumannEntropy_univ bellGridState bellGridState_norm]
    ring
  have hent : |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f) -
      vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f')| = Real.log 2 := by
    have hi : (Finset.univ : Finset (Fin 2)).inf f = ({(0, 1)} : Finset (Vertex 2))ᶜ := by decide
    have hi' : (Finset.univ : Finset (Fin 2)).inf f' = ∅ := by decide
    have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
    rw [hi, hi', vonNeumannEntropy_compl bellGridState bellGridState_norm,
      bellGridState_entropy, vonNeumannEntropy_empty bellGridState bellGridState_norm,
      sub_zero, abs_of_pos hlog]
  refine ⟨f, f', hsum, hent, ?_,
    abs_vonNeumannEntropy_inf_sub_le_sum_singleton bellGridState bellGridState_norm
      Finset.univ f f'⟩
  rw [hsum, hent]
  exact Real.log_pos (by norm_num)

/-! ## Section 48: Regional-perturbation combinators & mixed (`biUnion` / `Finset.inf`) stability -/

/-- **Real-cast cardinality subadditivity for indexed-union (`biUnion`) perturbations:**
`((s.biUnion f ∆ s.biUnion f').card : ℝ) ≤ ∑ k ∈ s, ((f k ∆ f' k).card : ℝ)`. -/
theorem card_symmDiff_biUnion_le_real
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
  exact_mod_cast card_symmDiff_biUnion_le s f f'

/-- **Real-cast cardinality subadditivity for finite-intersection (`Finset.inf`) perturbations:**
`((s.inf f ∆ s.inf f').card : ℝ) ≤ ∑ k ∈ s, ((f k ∆ f' k).card : ℝ)`. -/
theorem card_symmDiff_inf_le_real
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L)) :
    ((symmDiff (s.inf f) (s.inf f')).card : ℝ) ≤
      ∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ) := by
  exact_mod_cast card_symmDiff_inf_le s f f'

/-- **Direct symmetric-difference cardinality-to-boundary bridge for `biUnion` under `properBox`:**
When `f k ∆ f' k ⊆ R × S` for all `k ∈ s` on a proper box `R × S`,
`|(s.biUnion f) ∆ (s.biUnion f')| ≤ min(|S|, |R|) * ∑ k ∈ s, boundary (f k ∆ f' k)`. -/
theorem card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R) :
    ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) ≤
      min (S.card : ℝ) (R.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) :=
  (card_symmDiff_biUnion_le_real s f f').trans
    (sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox s f f' S R
      hproperS hproperR hfS hfR)

/-- **Direct symmetric-difference cardinality-to-boundary bridge for `biUnion` under
`compl_properBox`:**
When `(f k)ᶜ, (f' k)ᶜ ⊆ R × S` for all `k ∈ s` on a proper box `R × S`,
`|(s.biUnion f) ∆ (s.biUnion f')| ≤ min(|S|, |R|) * ∑ k ∈ s, boundary (f k ∆ f' k)`. -/
theorem card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_compl_properBox
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → j ∈ S)
    (hf'S : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → i ∈ R)
    (hf'R : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → i ∈ R) :
    ((symmDiff (s.biUnion f) (s.biUnion f')).card : ℝ) ≤
      min (S.card : ℝ) (R.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) :=
  (card_symmDiff_biUnion_le_real s f f').trans
    (sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_compl_properBox s f f' S R
      hproperS hproperR hfS hf'S hfR hf'R)

/-- **Direct symmetric-difference cardinality-to-boundary bridge for `Finset.inf` under
`properBox`:**
When `f k ∆ f' k ⊆ R × S` for all `k ∈ s` on a proper box `R × S`,
`|(s.inf f) ∆ (s.inf f')| ≤ min(|S|, |R|) * ∑ k ∈ s, boundary (f k ∆ f' k)`. -/
theorem card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_properBox
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R) :
    ((symmDiff (s.inf f) (s.inf f')).card : ℝ) ≤
      min (S.card : ℝ) (R.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) :=
  (card_symmDiff_inf_le_real s f f').trans
    (sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox s f f' S R
      hproperS hproperR hfS hfR)

/-- **Direct symmetric-difference cardinality-to-boundary bridge for `Finset.inf` under
`compl_properBox`:**
When `(f k)ᶜ, (f' k)ᶜ ⊆ R × S` for all `k ∈ s` on a proper box `R × S`,
`|(s.inf f) ∆ (s.inf f')| ≤ min(|S|, |R|) * ∑ k ∈ s, boundary (f k ∆ f' k)`. -/
theorem card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_compl_properBox
    {ι : Type*} (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → j ∈ S)
    (hf'S : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → i ∈ R)
    (hf'R : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → i ∈ R) :
    ((symmDiff (s.inf f) (s.inf f')).card : ℝ) ≤
      min (S.card : ℝ) (R.card : ℝ) * ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) :=
  (card_symmDiff_inf_le_real s f f').trans
    (sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_compl_properBox s f f' S R
      hproperS hproperR hfS hf'S hfR hf'R)

/-- **Generic singleton-entropy combinator for simultaneous two-slot `conditionalEntropy`
perturbation:**
Given arbitrary upper bounds `∑ x ∈ A ∆ A', S_Ω({x}) ≤ EA` and `∑ x ∈ B ∆ B', S_Ω({x}) ≤ EB`,
`|S_Ω(A | B) - S_Ω(A' | B')| ≤ EA + 2 * EB`. -/
theorem abs_conditionalEntropy_both_sub_le_of_sum_singleton_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) (EA EB : ℝ)
    (hA : ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} ≤ EA)
    (hB : ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} ≤ EB) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B'| ≤ EA + 2 * EB := by
  have h0 := abs_conditionalEntropy_both_sub_le_sum_singleton Ω hΩ A A' B B'
  linarith

/-- **Generic cardinality combinator for simultaneous two-slot `conditionalEntropy`
perturbation:**
Given `((A ∆ A').card : ℝ) ≤ CA` and `((B ∆ B').card : ℝ) ≤ CB`,
`|S_Ω(A | B) - S_Ω(A' | B')| ≤ (CA + 2 * CB) * log q`. -/
theorem abs_conditionalEntropy_both_sub_le_of_card_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) (CA CB : ℝ)
    (hA : ((symmDiff A A').card : ℝ) ≤ CA)
    (hB : ((symmDiff B B').card : ℝ) ≤ CB) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B'| ≤
      (CA + 2 * CB) * Real.log q := by
  refine (abs_conditionalEntropy_both_sub_le_card Ω hΩ A A' B B').trans ?_
  exact mul_le_mul_of_nonneg_right (by linarith) (Real.log_natCast_nonneg q)

/-- **Generic singleton-entropy combinator for simultaneous two-slot `mutualInformation`
perturbation:**
Given `∑ x ∈ A ∆ A', S_Ω({x}) ≤ EA` and `∑ x ∈ B ∆ B', S_Ω({x}) ≤ EB`,
`|I_Ω(A : B) - I_Ω(A' : B')| ≤ 2 * (EA + EB)`. -/
theorem abs_mutualInformation_both_sub_le_of_sum_singleton_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) (EA EB : ℝ)
    (hA : ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} ≤ EA)
    (hB : ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} ≤ EB) :
    |mutualInformation Ω A B - mutualInformation Ω A' B'| ≤ 2 * (EA + EB) := by
  have h0 := abs_mutualInformation_both_sub_le_sum_singleton Ω hΩ A A' B B'
  linarith

/-- **Generic cardinality combinator for simultaneous two-slot `mutualInformation`
perturbation:**
Given `((A ∆ A').card : ℝ) ≤ CA` and `((B ∆ B').card : ℝ) ≤ CB`,
`|I_Ω(A : B) - I_Ω(A' : B')| ≤ 2 * (CA + CB) * log q`. -/
theorem abs_mutualInformation_both_sub_le_of_card_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) (CA CB : ℝ)
    (hA : ((symmDiff A A').card : ℝ) ≤ CA)
    (hB : ((symmDiff B B').card : ℝ) ≤ CB) :
    |mutualInformation Ω A B - mutualInformation Ω A' B'| ≤
      2 * (CA + CB) * Real.log q := by
  refine (abs_mutualInformation_both_sub_le_card Ω hΩ A A' B B').trans ?_
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    ((symmDiff A A').card : ℝ) + (symmDiff B B').card ≤ CA + CB)
    (Real.log_natCast_nonneg q)
  linarith

/-- **Generic singleton-entropy combinator for simultaneous three-slot
`conditionalMutualInformation` perturbation:**
Given `∑ x ∈ A ∆ A', S_Ω({x}) ≤ EA`, `∑ x ∈ B ∆ B', S_Ω({x}) ≤ EB`, and
`∑ x ∈ C ∆ C', S_Ω({x}) ≤ EC`,
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤ 2 * (EA + EB + EC)`. -/
theorem abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) (EA EB EC : ℝ)
    (hA : ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} ≤ EA)
    (hB : ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} ≤ EB)
    (hC : ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} ≤ EC) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      2 * (EA + EB + EC) := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_two_sum_singleton Ω hΩ A A' B B' C C'
  linarith

/-- **Generic cardinality combinator for simultaneous three-slot
`conditionalMutualInformation` perturbation:**
Given `((A ∆ A').card : ℝ) ≤ CA`, `((B ∆ B').card : ℝ) ≤ CB`, and `((C ∆ C').card : ℝ) ≤ CC`,
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤ 2 * (CA + CB + CC) * log q`. -/
theorem abs_conditionalMutualInformation_three_sub_le_of_card_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) (CA CB CC : ℝ)
    (hA : ((symmDiff A A').card : ℝ) ≤ CA)
    (hB : ((symmDiff B B').card : ℝ) ≤ CB)
    (hC : ((symmDiff C C').card : ℝ) ≤ CC) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      2 * (CA + CB + CC) * Real.log q := by
  refine (abs_conditionalMutualInformation_three_sub_le_card Ω hΩ A A' B B' C C').trans ?_
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    ((symmDiff A A').card : ℝ) + (symmDiff B B').card + (symmDiff C C').card ≤ CA + CB + CC)
    (Real.log_natCast_nonneg q)
  linarith

/-- **Generic singleton-entropy combinator for simultaneous three-slot
`tripartiteInformation` perturbation:**
Given `∑ x ∈ A ∆ A', S_Ω({x}) ≤ EA`, `∑ x ∈ B ∆ B', S_Ω({x}) ≤ EB`, and
`∑ x ∈ C ∆ C', S_Ω({x}) ≤ EC`,
`|I₃(A : B : C) - I₃(A' : B' : C')| ≤ 2 * (EA + EB + EC)`. -/
theorem abs_tripartiteInformation_three_sub_le_of_sum_singleton_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) (EA EB EC : ℝ)
    (hA : ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} ≤ EA)
    (hB : ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} ≤ EB)
    (hC : ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} ≤ EC) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B' C'| ≤
      2 * (EA + EB + EC) := by
  have h0 := abs_tripartiteInformation_three_sub_le_sum_singleton Ω hΩ A A' B B' C C'
  linarith

/-- **Generic cardinality combinator for simultaneous three-slot
`tripartiteInformation` perturbation:**
Given `((A ∆ A').card : ℝ) ≤ CA`, `((B ∆ B').card : ℝ) ≤ CB`, and `((C ∆ C').card : ℝ) ≤ CC`,
`|I₃(A : B : C) - I₃(A' : B' : C')| ≤ 2 * (CA + CB + CC) * log q`. -/
theorem abs_tripartiteInformation_three_sub_le_of_card_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) (CA CB CC : ℝ)
    (hA : ((symmDiff A A').card : ℝ) ≤ CA)
    (hB : ((symmDiff B B').card : ℝ) ≤ CB)
    (hC : ((symmDiff C C').card : ℝ) ≤ CC) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B' C'| ≤
      2 * (CA + CB + CC) * Real.log q := by
  refine (abs_tripartiteInformation_three_sub_le_card Ω hΩ A A' B B' C C').trans ?_
  have hm := mul_le_mul_of_nonneg_right (by linarith :
    ((symmDiff A A').card : ℝ) + (symmDiff B B').card + (symmDiff C C').card ≤ CA + CB + CC)
    (Real.log_natCast_nonneg q)
  linarith

/-- **Mixed (`biUnion` subject, `Finset.inf` conditioner) singleton-entropy perturbation bound
for `conditionalEntropy`:**
`|S_Ω(s.biUnion f | t.inf g) - S_Ω(s.biUnion f' | t.inf g')| ≤
  ∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) + 2 * ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x})`. -/
theorem abs_conditionalEntropy_biUnion_inf_sub_le_sum_singleton
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |conditionalEntropy Ω (s.biUnion f) (t.inf g) -
        conditionalEntropy Ω (s.biUnion f') (t.inf g')| ≤
      (∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        2 * ∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x} :=
  abs_conditionalEntropy_both_sub_le_of_sum_singleton_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.inf g) (t.inf g') _ _
    (sum_singleton_symmDiff_biUnion_le Ω hΩ s f f')
    (sum_singleton_symmDiff_inf_le Ω hΩ t g g')

/-- **Mixed (`biUnion` subject, `Finset.inf` conditioner) cardinality perturbation bound
for `conditionalEntropy`:**
`|S_Ω(s.biUnion f | t.inf g) - S_Ω(s.biUnion f' | t.inf g')| ≤
  ((∑ k ∈ s, |f k ∆ f' k|) + 2 * ∑ l ∈ t, |g l ∆ g' l|) * log q`. -/
theorem abs_conditionalEntropy_biUnion_inf_sub_le_card
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |conditionalEntropy Ω (s.biUnion f) (t.inf g) -
        conditionalEntropy Ω (s.biUnion f') (t.inf g')| ≤
      ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        2 * ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) * Real.log q :=
  abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.inf g) (t.inf g') _ _
    (card_symmDiff_biUnion_le_real s f f')
    (card_symmDiff_inf_le_real t g g')

/-- **Separate-box `properBox₂` bound on mixed (`biUnion` subject, `Finset.inf` conditioner)
`conditionalEntropy` perturbation:**
`|S_Ω(s.biUnion f | t.inf g) - S_Ω(s.biUnion f' | t.inf g')| ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_conditionalEntropy_biUnion_inf_sub_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂) :
    |conditionalEntropy Ω (s.biUnion f) (t.inf g) -
        conditionalEntropy Ω (s.biUnion f') (t.inf g')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) := by
  have h := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.inf g) (t.inf g') _ _
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox s f f' S₁ R₁
      hproperS₁ hproperR₁ hfS₁ hfR₁)
    (card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_properBox t g g' S₂ R₂
      hproperS₂ hproperR₂ hgS₂ hgR₂)
  linarith

set_option linter.style.longLine false in
/-- **Mixed box/co-box (`properBox_compl_properBox`) bound on (`biUnion` subject, `Finset.inf`
conditioner) `conditionalEntropy` perturbation:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`) and `(g l)ᶜ, (g' l)ᶜ ⊆ R₂ × S₂` (`l ∈ t`),
`|S_Ω(s.biUnion f | t.inf g) - S_Ω(s.biUnion f' | t.inf g')| ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_conditionalEntropy_biUnion_inf_sub_le_add_min_colRow_log_bdry_of_properBox_compl_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → j ∈ S₂)
    (hg'S₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → i ∈ R₂)
    (hg'R₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → i ∈ R₂) :
    |conditionalEntropy Ω (s.biUnion f) (t.inf g) -
        conditionalEntropy Ω (s.biUnion f') (t.inf g')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) := by
  have h := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.inf g) (t.inf g') _ _
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox s f f' S₁ R₁
      hproperS₁ hproperR₁ hfS₁ hfR₁)
    (card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_compl_properBox t g g' S₂ R₂
      hproperS₂ hproperR₂ hgS₂ hg'S₂ hgR₂ hg'R₂)
  linarith

/-- **Mixed (`Finset.inf` subject, `biUnion` conditioner) singleton-entropy perturbation bound
for `conditionalEntropy`:**
`|S_Ω(s.inf f | t.biUnion g) - S_Ω(s.inf f' | t.biUnion g')| ≤
  ∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) + 2 * ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x})`. -/
theorem abs_conditionalEntropy_inf_biUnion_sub_le_sum_singleton
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |conditionalEntropy Ω (s.inf f) (t.biUnion g) -
        conditionalEntropy Ω (s.inf f') (t.biUnion g')| ≤
      (∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        2 * ∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x} :=
  abs_conditionalEntropy_both_sub_le_of_sum_singleton_le Ω hΩ
    (s.inf f) (s.inf f') (t.biUnion g) (t.biUnion g') _ _
    (sum_singleton_symmDiff_inf_le Ω hΩ s f f')
    (sum_singleton_symmDiff_biUnion_le Ω hΩ t g g')

/-- **Mixed (`Finset.inf` subject, `biUnion` conditioner) cardinality perturbation bound
for `conditionalEntropy`:**
`|S_Ω(s.inf f | t.biUnion g) - S_Ω(s.inf f' | t.biUnion g')| ≤
  ((∑ k ∈ s, |f k ∆ f' k|) + 2 * ∑ l ∈ t, |g l ∆ g' l|) * log q`. -/
theorem abs_conditionalEntropy_inf_biUnion_sub_le_card
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |conditionalEntropy Ω (s.inf f) (t.biUnion g) -
        conditionalEntropy Ω (s.inf f') (t.biUnion g')| ≤
      ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        2 * ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) * Real.log q :=
  abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (s.inf f) (s.inf f') (t.biUnion g) (t.biUnion g') _ _
    (card_symmDiff_inf_le_real s f f')
    (card_symmDiff_biUnion_le_real t g g')

/-- **Separate-box `properBox₂` bound on mixed (`Finset.inf` subject, `biUnion` conditioner)
`conditionalEntropy` perturbation:**
`|S_Ω(s.inf f | t.biUnion g) - S_Ω(s.inf f' | t.biUnion g')| ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_conditionalEntropy_inf_biUnion_sub_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂) :
    |conditionalEntropy Ω (s.inf f) (t.biUnion g) -
        conditionalEntropy Ω (s.inf f') (t.biUnion g')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) := by
  have h := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (s.inf f) (s.inf f') (t.biUnion g) (t.biUnion g') _ _
    (card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_properBox s f f' S₁ R₁
      hproperS₁ hproperR₁ hfS₁ hfR₁)
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox t g g' S₂ R₂
      hproperS₂ hproperR₂ hgS₂ hgR₂)
  linarith

set_option linter.style.longLine false in
/-- **Mixed co-box/box (`compl_properBox_properBox`) bound on (`Finset.inf` subject, `biUnion`
conditioner) `conditionalEntropy` perturbation:**
When `(f k)ᶜ, (f' k)ᶜ ⊆ R₁ × S₁` (`k ∈ s`) and `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`),
`|S_Ω(s.inf f | t.biUnion g) - S_Ω(s.inf f' | t.biUnion g')| ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_conditionalEntropy_inf_biUnion_sub_le_add_min_colRow_log_bdry_of_compl_properBox_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → j ∈ S₁)
    (hf'S₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f k)ᶜ → i ∈ R₁)
    (hf'R₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ (f' k)ᶜ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂) :
    |conditionalEntropy Ω (s.inf f) (t.biUnion g) -
        conditionalEntropy Ω (s.inf f') (t.biUnion g')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) := by
  have h := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (s.inf f) (s.inf f') (t.biUnion g) (t.biUnion g') _ _
    (card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_compl_properBox s f f' S₁ R₁
      hproperS₁ hproperR₁ hfS₁ hf'S₁ hfR₁ hf'R₁)
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox t g g' S₂ R₂
      hproperS₂ hproperR₂ hgS₂ hgR₂)
  linarith

/-- **Mixed (`biUnion` left, `Finset.inf` right) singleton-entropy perturbation bound for
`mutualInformation`:**
`|I_Ω(s.biUnion f : t.inf g) - I_Ω(s.biUnion f' : t.inf g')| ≤
  2 * (∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) + ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x}))`. -/
theorem abs_mutualInformation_biUnion_inf_sub_le_sum_singleton
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |mutualInformation Ω (s.biUnion f) (t.inf g) -
        mutualInformation Ω (s.biUnion f') (t.inf g')| ≤
      2 * ((∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        ∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x}) :=
  abs_mutualInformation_both_sub_le_of_sum_singleton_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.inf g) (t.inf g') _ _
    (sum_singleton_symmDiff_biUnion_le Ω hΩ s f f')
    (sum_singleton_symmDiff_inf_le Ω hΩ t g g')

/-- **Mixed (`biUnion` left, `Finset.inf` right) cardinality perturbation bound for
`mutualInformation`:**
`|I_Ω(s.biUnion f : t.inf g) - I_Ω(s.biUnion f' : t.inf g')| ≤
  2 * ((∑ k ∈ s, |f k ∆ f' k|) + ∑ l ∈ t, |g l ∆ g' l|) * log q`. -/
theorem abs_mutualInformation_biUnion_inf_sub_le_card
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L)) :
    |mutualInformation Ω (s.biUnion f) (t.inf g) -
        mutualInformation Ω (s.biUnion f') (t.inf g')| ≤
      2 * ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        ∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) * Real.log q :=
  abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.inf g) (t.inf g') _ _
    (card_symmDiff_biUnion_le_real s f f')
    (card_symmDiff_inf_le_real t g g')

/-- **Separate-box `properBox₂` bound on mixed (`biUnion` left, `Finset.inf` right)
`mutualInformation` perturbation:**
`|I_Ω(s.biUnion f : t.inf g) - I_Ω(s.biUnion f' : t.inf g')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_mutualInformation_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.inf g) -
        mutualInformation Ω (s.biUnion f') (t.inf g')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) := by
  have h := abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.inf g) (t.inf g') _ _
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox s f f' S₁ R₁
      hproperS₁ hproperR₁ hfS₁ hfR₁)
    (card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_properBox t g g' S₂ R₂
      hproperS₂ hproperR₂ hgS₂ hgR₂)
  linarith

set_option linter.style.longLine false in
/-- **Mixed box/co-box (`properBox_compl_properBox`) bound on (`biUnion` left, `Finset.inf`
right) `mutualInformation` perturbation:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`) and `(g l)ᶜ, (g' l)ᶜ ⊆ R₂ × S₂` (`l ∈ t`),
`|I_Ω(s.biUnion f : t.inf g) - I_Ω(s.biUnion f' : t.inf g')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l)`. -/
theorem abs_mutualInformation_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox_compl_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → j ∈ S₂)
    (hg'S₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g l)ᶜ → i ∈ R₂)
    (hg'R₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ (g' l)ᶜ → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.inf g) -
        mutualInformation Ω (s.biUnion f') (t.inf g')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) := by
  have h := abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.inf g) (t.inf g') _ _
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox s f f' S₁ R₁
      hproperS₁ hproperR₁ hfS₁ hfR₁)
    (card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_compl_properBox t g g' S₂ R₂
      hproperS₂ hproperR₂ hgS₂ hg'S₂ hgR₂ hg'R₂)
  linarith

/-- **Mixed (`biUnion`, `biUnion`, `Finset.inf`) singleton-entropy perturbation bound for
`conditionalMutualInformation`:**
`|I_Ω(s.biUnion f : t.biUnion g | u.inf h) -
    I_Ω(s.biUnion f' : t.biUnion g' | u.inf h')| ≤
  2 * (∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) +
    ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x}) +
    ∑ m ∈ u, ∑ x ∈ h m ∆ h' m, S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_sum_singleton
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.inf h) -
        conditionalMutualInformation Ω (s.biUnion f') (t.biUnion g') (u.inf h')| ≤
      2 * ((∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        (∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x}) +
        ∑ m ∈ u, ∑ x ∈ symmDiff (h m) (h' m), vonNeumannEntropy Ω {x}) :=
  abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.inf h) (u.inf h') _ _ _
    (sum_singleton_symmDiff_biUnion_le Ω hΩ s f f')
    (sum_singleton_symmDiff_biUnion_le Ω hΩ t g g')
    (sum_singleton_symmDiff_inf_le Ω hΩ u h h')

/-- **Mixed (`biUnion`, `biUnion`, `Finset.inf`) cardinality perturbation bound for
`conditionalMutualInformation`:**
`|I_Ω(s.biUnion f : t.biUnion g | u.inf h) -
    I_Ω(s.biUnion f' : t.biUnion g' | u.inf h')| ≤
  2 * ((∑ k ∈ s, |f k ∆ f' k|) + (∑ l ∈ t, |g l ∆ g' l|) + ∑ m ∈ u, |h m ∆ h' m|) * log q`. -/
theorem abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_card
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.inf h) -
        conditionalMutualInformation Ω (s.biUnion f') (t.biUnion g') (u.inf h')| ≤
      2 * ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
        ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ)) * Real.log q :=
  abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.inf h) (u.inf h') _ _ _
    (card_symmDiff_biUnion_le_real s f f')
    (card_symmDiff_biUnion_le_real t g g')
    (card_symmDiff_inf_le_real u h h')

set_option linter.style.longLine false in
/-- **Separate-box `properBox₃` bound on mixed (`biUnion`, `biUnion`, `Finset.inf`)
`conditionalMutualInformation` perturbation:**
`|I_Ω(s.biUnion f : t.biUnion g | u.inf h) -
    I_Ω(s.biUnion f' : t.biUnion g' | u.inf h')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l) +
    (2 * min(|S₃|, |R₃|) * log q) * ∑ m ∈ u, boundary (h m ∆ h' m)`. -/
theorem abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.inf h) -
        conditionalMutualInformation Ω (s.biUnion f') (t.biUnion g') (u.inf h')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) *
          ∑ m ∈ u, boundary (symmDiff (h m) (h' m)) := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.inf h) (u.inf h') _ _ _
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox s f f' S₁ R₁
      hproperS₁ hproperR₁ hfS₁ hfR₁)
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox t g g' S₂ R₂
      hproperS₂ hproperR₂ hgS₂ hgR₂)
    (card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_properBox u h h' S₃ R₃
      hproperS₃ hproperR₃ hhS₃ hhR₃)
  linarith

set_option linter.style.longLine false in
/-- **Mixed box/co-box (`properBox₂_compl_properBox`) bound on (`biUnion`, `biUnion`,
`Finset.inf`) `conditionalMutualInformation` perturbation:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`), `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`), and
`(h m)ᶜ, (h' m)ᶜ ⊆ R₃ × S₃` (`m ∈ u`),
`|I_Ω(s.biUnion f : t.biUnion g | u.inf h) -
    I_Ω(s.biUnion f' : t.biUnion g' | u.inf h')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l) +
    (2 * min(|S₃|, |R₃|) * log q) * ∑ m ∈ u, boundary (h m ∆ h' m)`. -/
theorem abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₂_compl_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h m)ᶜ → j ∈ S₃)
    (hh'S₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h' m)ᶜ → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h m)ᶜ → i ∈ R₃)
    (hh'R₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h' m)ᶜ → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.inf h) -
        conditionalMutualInformation Ω (s.biUnion f') (t.biUnion g') (u.inf h')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) *
          ∑ m ∈ u, boundary (symmDiff (h m) (h' m)) := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.inf h) (u.inf h') _ _ _
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox s f f' S₁ R₁
      hproperS₁ hproperR₁ hfS₁ hfR₁)
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox t g g' S₂ R₂
      hproperS₂ hproperR₂ hgS₂ hgR₂)
    (card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_compl_properBox u h h' S₃ R₃
      hproperS₃ hproperR₃ hhS₃ hh'S₃ hhR₃ hh'R₃)
  linarith

/-- **Mixed (`biUnion`, `biUnion`, `Finset.inf`) singleton-entropy perturbation bound for
`tripartiteInformation`:**
`|I₃(s.biUnion f : t.biUnion g : u.inf h) -
    I₃(s.biUnion f' : t.biUnion g' : u.inf h')| ≤
  2 * (∑ k ∈ s, ∑ x ∈ f k ∆ f' k, S_Ω({x}) +
    ∑ l ∈ t, ∑ x ∈ g l ∆ g' l, S_Ω({x}) +
    ∑ m ∈ u, ∑ x ∈ h m ∆ h' m, S_Ω({x}))`. -/
theorem abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_sum_singleton
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.inf h) -
        tripartiteInformation Ω (s.biUnion f') (t.biUnion g') (u.inf h')| ≤
      2 * ((∑ k ∈ s, ∑ x ∈ symmDiff (f k) (f' k), vonNeumannEntropy Ω {x}) +
        (∑ l ∈ t, ∑ x ∈ symmDiff (g l) (g' l), vonNeumannEntropy Ω {x}) +
        ∑ m ∈ u, ∑ x ∈ symmDiff (h m) (h' m), vonNeumannEntropy Ω {x}) :=
  abs_tripartiteInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.inf h) (u.inf h') _ _ _
    (sum_singleton_symmDiff_biUnion_le Ω hΩ s f f')
    (sum_singleton_symmDiff_biUnion_le Ω hΩ t g g')
    (sum_singleton_symmDiff_inf_le Ω hΩ u h h')

/-- **Mixed (`biUnion`, `biUnion`, `Finset.inf`) cardinality perturbation bound for
`tripartiteInformation`:**
`|I₃(s.biUnion f : t.biUnion g : u.inf h) -
    I₃(s.biUnion f' : t.biUnion g' : u.inf h')| ≤
  2 * ((∑ k ∈ s, |f k ∆ f' k|) + (∑ l ∈ t, |g l ∆ g' l|) + ∑ m ∈ u, |h m ∆ h' m|) * log q`. -/
theorem abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_card
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L)) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.inf h) -
        tripartiteInformation Ω (s.biUnion f') (t.biUnion g') (u.inf h')| ≤
      2 * ((∑ k ∈ s, ((symmDiff (f k) (f' k)).card : ℝ)) +
        (∑ l ∈ t, ((symmDiff (g l) (g' l)).card : ℝ)) +
        ∑ m ∈ u, ((symmDiff (h m) (h' m)).card : ℝ)) * Real.log q :=
  abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.inf h) (u.inf h') _ _ _
    (card_symmDiff_biUnion_le_real s f f')
    (card_symmDiff_biUnion_le_real t g g')
    (card_symmDiff_inf_le_real u h h')

set_option linter.style.longLine false in
/-- **Separate-box `properBox₃` bound on mixed (`biUnion`, `biUnion`, `Finset.inf`)
`tripartiteInformation` perturbation:**
`|I₃(s.biUnion f : t.biUnion g : u.inf h) -
    I₃(s.biUnion f' : t.biUnion g' : u.inf h')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l) +
    (2 * min(|S₃|, |R₃|) * log q) * ∑ m ∈ u, boundary (h m ∆ h' m)`. -/
theorem abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ symmDiff (h m) (h' m) → i ∈ R₃) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.inf h) -
        tripartiteInformation Ω (s.biUnion f') (t.biUnion g') (u.inf h')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) *
          ∑ m ∈ u, boundary (symmDiff (h m) (h' m)) := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.inf h) (u.inf h') _ _ _
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox s f f' S₁ R₁
      hproperS₁ hproperR₁ hfS₁ hfR₁)
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox t g g' S₂ R₂
      hproperS₂ hproperR₂ hgS₂ hgR₂)
    (card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_properBox u h h' S₃ R₃
      hproperS₃ hproperR₃ hhS₃ hhR₃)
  linarith

set_option linter.style.longLine false in
/-- **Mixed box/co-box (`properBox₂_compl_properBox`) bound on (`biUnion`, `biUnion`,
`Finset.inf`) `tripartiteInformation` perturbation:**
When `f k ∆ f' k ⊆ R₁ × S₁` (`k ∈ s`), `g l ∆ g' l ⊆ R₂ × S₂` (`l ∈ t`), and
`(h m)ᶜ, (h' m)ᶜ ⊆ R₃ × S₃` (`m ∈ u`),
`|I₃(s.biUnion f : t.biUnion g : u.inf h) -
    I₃(s.biUnion f' : t.biUnion g' : u.inf h')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k ∆ f' k) +
    (2 * min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l ∆ g' l) +
    (2 * min(|S₃|, |R₃|) * log q) * ∑ m ∈ u, boundary (h m ∆ h' m)`. -/
theorem abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₂_compl_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f f' : ι → Finset (Vertex L))
    (t : Finset κ) (g g' : κ → Finset (Vertex L))
    (u : Finset μ) (h h' : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ symmDiff (f k) (f' k) → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ symmDiff (g l) (g' l) → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h m)ᶜ → j ∈ S₃)
    (hh'S₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h' m)ᶜ → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h m)ᶜ → i ∈ R₃)
    (hh'R₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ (h' m)ᶜ → i ∈ R₃) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.inf h) -
        tripartiteInformation Ω (s.biUnion f') (t.biUnion g') (u.inf h')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          ∑ k ∈ s, boundary (symmDiff (f k) (f' k)) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          ∑ l ∈ t, boundary (symmDiff (g l) (g' l)) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) *
          ∑ m ∈ u, boundary (symmDiff (h m) (h' m)) := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (s.biUnion f) (s.biUnion f') (t.biUnion g) (t.biUnion g') (u.inf h) (u.inf h') _ _ _
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox s f f' S₁ R₁
      hproperS₁ hproperR₁ hfS₁ hfR₁)
    (card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox t g g' S₂ R₂
      hproperS₂ hproperR₂ hgS₂ hgR₂)
    (card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_compl_properBox u h h' S₃ R₃
      hproperS₃ hproperR₃ hhS₃ hh'S₃ hhR₃ hh'R₃)
  linarith


/-! ## Tests and controls (Perturbation Stability Hierarchy) -/

-- Proper-box (`R × S = {0} × {1}`) mutual-information region-perturbation witness at `L = 2`
-- on `bellGridState` with overlapping conditioner `B = {(0, 0), (0, 1)}` (`A = ∅`, `A' = {(0, 1)}`,
-- `symmDiff A A' = {(0, 1)} ⊆ {0} × {1}`, `symmDiff A A' \ B = ∅`).
example :
    |mutualInformation bellGridState
        (∅ : Finset (Vertex 2)) ({(0, 0), (0, 1)} : Finset (Vertex 2)) -
      mutualInformation bellGridState
        ({(0, 1)} : Finset (Vertex 2)) ({(0, 0), (0, 1)} : Finset (Vertex 2))| ≤
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        (boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2)) \
            ({(0, 0), (0, 1)} : Finset (Vertex 2)))) :=
  abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    bellGridState bellGridState_norm
    (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2)) ({(0, 0), (0, 1)} : Finset (Vertex 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)

-- Conditioner-screened proper-box (`R × S = {0} × {0}`) CMI region-perturbation witness at `L = 2`
-- on `bellGridState`: `A = ∅`, `A' = {(0, 0), (1, 1)}`, `B = {(0, 1)}`, `C = {(1, 1)}` where
-- `symmDiff A A' = {(0, 0), (1, 1)}` spans both rows and columns, yet `symmDiff A A' \ C = {(0, 0)} ⊆ {0} × {0}`.
example :
    |conditionalMutualInformation bellGridState
        (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2)) ({(1, 1)} : Finset (Vertex 2)) -
      conditionalMutualInformation bellGridState
        ({(0, 0), (1, 1)} : Finset (Vertex 2))
        ({(0, 1)} : Finset (Vertex 2))
        ({(1, 1)} : Finset (Vertex 2))| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        (boundary
            (symmDiff (∅ : Finset (Vertex 2)) ({(0, 0), (1, 1)} : Finset (Vertex 2)) \
              ({(1, 1)} : Finset (Vertex 2))) +
          boundary
            (symmDiff (∅ : Finset (Vertex 2)) ({(0, 0), (1, 1)} : Finset (Vertex 2)) \
              (({(0, 1)} : Finset (Vertex 2)) ∪ ({(1, 1)} : Finset (Vertex 2))))) :=
  abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    bellGridState bellGridState_norm
    (∅ : Finset (Vertex 2)) ({(0, 0), (1, 1)} : Finset (Vertex 2))
    ({(0, 1)} : Finset (Vertex 2)) ({(1, 1)} : Finset (Vertex 2))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)

-- Conditioner-slot CMI and permutation-conditioner tripartite-information proper-box
-- (`R × S = {0} × {1}`) witness at `L = 2` on `bellGridState` (`A = {(0, 1)}`, `B = Aᶜ`, `C = ∅`,
-- `C' = A`, `symmDiff C C' = {(0, 1)} ⊆ {0} × {1}`): the cardinality bound
-- `2 * |C ∆ C'| * log 2 = 2 log 2` is attained, while the `properBox` boundary bound has LHS
-- `2 log 2` and RHS `4 log 2`.
example :
    let A : Finset (Vertex 2) := {(0, 1)}
    |tripartiteInformation bellGridState A Aᶜ ∅ - tripartiteInformation bellGridState A Aᶜ A| =
        |conditionalMutualInformation bellGridState A Aᶜ ∅ -
          conditionalMutualInformation bellGridState A Aᶜ A| ∧
      |conditionalMutualInformation bellGridState A Aᶜ ∅ -
          conditionalMutualInformation bellGridState A Aᶜ A| ≤
        (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
            Real.log (2 : ℕ)) *
          boundary (symmDiff (∅ : Finset (Vertex 2)) A) :=
  ⟨abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub
      bellGridState ({(0, 1)} : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ ∅ {(0, 1)},
    abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
      bellGridState bellGridState_norm
      ({(0, 1)} : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩

-- Simultaneous two-slot `properBox₂` mutual-information perturbation witness at `L = 2` on
-- `bellGridState`: `A = ∅`, `A' = {(0, 1)}` (`symmDiff A A' = {(0, 1)} ⊆ {0} × {1}`) and
-- `B = ∅`, `B' = {(1, 0)}` (`symmDiff B B' = {(1, 0)} ⊆ {1} × {0}`).
example :
    |mutualInformation bellGridState (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)) -
      mutualInformation bellGridState
        ({(0, 1)} : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))) :=
  abs_mutualInformation_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
    bellGridState bellGridState_norm
    (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
    (∅ : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)

-- Indexed-family (`biUnion`) proper-box entropy-perturbation witness at `L = 2` on `bellGridState`
-- (`s = {0}`, `f 0 = ∅`, `f' 0 = {(0, 1)}`, `symmDiff (f 0) (f' 0) = {(0, 1)} ⊆ {0} × {1}`).
example :
    |vonNeumannEntropy bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2)))) -
      vonNeumannEntropy bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))))| ≤
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) :=
  abs_vonNeumannEntropy_biUnion_sub_le_min_colRow_log_bdry_of_properBox
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1))
    (fun _ => (∅ : Finset (Vertex 2)))
    (fun _ => ({(0, 1)} : Finset (Vertex 2)))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)

-- Two-family (`biUnion`) `properBox₂` mutual-information perturbation witness at `L = 2` on
-- `bellGridState`: `f 0 = ∅ → f' 0 = {(0, 1)}` (`⊆ {0} × {1}`) and
-- `g 0 = ∅ → g' 0 = {(1, 0)}` (`⊆ {1} × {0}`).
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2)))) -
      mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 0)} : Finset (Vertex 2))))| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))) :=
  abs_mutualInformation_biUnion_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1))
    (fun _ => (∅ : Finset (Vertex 2)))
    (fun _ => ({(0, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1))
    (fun _ => (∅ : Finset (Vertex 2)))
    (fun _ => ({(1, 0)} : Finset (Vertex 2)))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)

-- Three-family (`biUnion₃`) `properBox₃` tripartite-information perturbation witness at `L = 2`
-- on `bellGridState`: `f 0 : ∅ → {(0, 0)}` (`⊆ {0} × {0}`), `g 0 : ∅ → {(0, 1)}` (`⊆ {0} × {1}`),
-- and `h 0 : ∅ → {(1, 0)}` (`⊆ {1} × {0}`).
example :
    |tripartiteInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2)))) -
      tripartiteInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 0)} : Finset (Vertex 2))))| ≤
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 0)} : Finset (Vertex 2))) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))) :=
  abs_tripartiteInformation_biUnion₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1))
    (fun _ => (∅ : Finset (Vertex 2)))
    (fun _ => ({(0, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1))
    (fun _ => (∅ : Finset (Vertex 2)))
    (fun _ => ({(0, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1))
    (fun _ => (∅ : Finset (Vertex 2)))
    (fun _ => ({(1, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)

-- Nonzero two-index (`Fin 2`) finite-intersection (`Finset.inf`) co-box endpoint perturbation
-- witness at `L = 2` on `bellGridState`: `f 0 = {(0, 1)}ᶜ, f 1 = univ` (`univ.inf f = {(0, 1)}ᶜ`),
-- `f' 0 = univ, f' 1 = univ` (`univ.inf f' = univ`), with `(f k)ᶜ, (f' k)ᶜ ⊆ {0} × {1}` for all
-- `k ∈ Fin 2`, `|S_Ω(univ.inf f) - S_Ω(univ.inf f')| = log 2`, and RHS `2 log 2`.
example :
    let f : Fin 2 → Finset (Vertex 2) :=
      fun k => if k = 0 then ({(0, 1)} : Finset (Vertex 2))ᶜ else Finset.univ
    let f' : Fin 2 → Finset (Vertex 2) := fun _ => Finset.univ
    |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f) -
        vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f')| =
        Real.log 2 ∧
      |vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f) -
          vonNeumannEntropy bellGridState ((Finset.univ : Finset (Fin 2)).inf f')| ≤
        (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
            Real.log (2 : ℕ)) *
          ∑ k ∈ (Finset.univ : Finset (Fin 2)), boundary (symmDiff (f k) (f' k)) := by
  dsimp only
  refine ⟨?_,
    abs_vonNeumannEntropy_inf_sub_le_min_colRow_log_bdry_of_compl_properBox
      bellGridState bellGridState_norm
      (Finset.univ : Finset (Fin 2))
      (fun k => if k = 0 then ({(0, 1)} : Finset (Vertex 2))ᶜ else Finset.univ)
      (fun _ => Finset.univ)
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide) (by decide) (by decide)⟩
  have hi : (Finset.univ : Finset (Fin 2)).inf
      (fun k : Fin 2 => if k = 0 then ({(0, 1)} : Finset (Vertex 2))ᶜ else Finset.univ) =
      ({(0, 1)} : Finset (Vertex 2))ᶜ := by decide
  have hi' : (Finset.univ : Finset (Fin 2)).inf
      (fun _ : Fin 2 => (Finset.univ : Finset (Vertex 2))) = Finset.univ := by decide
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [hi, hi', vonNeumannEntropy_compl bellGridState bellGridState_norm,
    bellGridState_entropy, vonNeumannEntropy_univ bellGridState bellGridState_norm,
    sub_zero, abs_of_pos hlog]

-- Two-family finite-intersection (`Finset.inf`) co-box `compl_properBox₂` mutual-information
-- perturbation witness at `L = 2` on `bellGridState`: `f 0 : univ → {(0, 1)}ᶜ`
-- (`(f' 0)ᶜ = {(0, 1)} ⊆ {0} × {1}`) and `g 0 : univ → {(1, 0)}ᶜ`
-- (`(g' 0)ᶜ = {(1, 0)} ⊆ {1} × {0}`).
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2)))) -
      mutualInformation bellGridState
        (({0} : Finset (Fin 1)).inf (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ))
        (({0} : Finset (Fin 1)).inf (fun _ => ({(1, 0)} : Finset (Vertex 2))ᶜ))| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))ᶜ) :=
  abs_mutualInformation_inf_both_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₂
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1))
    (fun _ => (Finset.univ : Finset (Vertex 2)))
    (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ)
    ({0} : Finset (Fin 1))
    (fun _ => (Finset.univ : Finset (Vertex 2)))
    (fun _ => ({(1, 0)} : Finset (Vertex 2))ᶜ)
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide) (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide) (by decide) (by decide)

-- Three-family finite-intersection (`Finset.inf`) co-box `compl_properBox₃` tripartite-information
-- perturbation witness at `L = 2` on `bellGridState`: `f 0 : univ → {(0, 0)}ᶜ`
-- (`(f' 0)ᶜ = {(0, 0)} ⊆ {0} × {0}`), `g 0 : univ → {(0, 1)}ᶜ`
-- (`(g' 0)ᶜ = {(0, 1)} ⊆ {0} × {1}`), and `h 0 : univ → {(1, 0)}ᶜ`
-- (`(h' 0)ᶜ = {(1, 0)} ⊆ {1} × {0}`).
example :
    |tripartiteInformation bellGridState
        (({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2)))) -
      tripartiteInformation bellGridState
        (({0} : Finset (Fin 1)).inf (fun _ => ({(0, 0)} : Finset (Vertex 2))ᶜ))
        (({0} : Finset (Fin 1)).inf (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ))
        (({0} : Finset (Fin 1)).inf (fun _ => ({(1, 0)} : Finset (Vertex 2))ᶜ))| ≤
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 0)} : Finset (Vertex 2))ᶜ) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))ᶜ) :=
  abs_tripartiteInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₃
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1))
    (fun _ => (Finset.univ : Finset (Vertex 2)))
    (fun _ => ({(0, 0)} : Finset (Vertex 2))ᶜ)
    ({0} : Finset (Fin 1))
    (fun _ => (Finset.univ : Finset (Vertex 2)))
    (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ)
    ({0} : Finset (Fin 1))
    (fun _ => (Finset.univ : Finset (Vertex 2)))
    (fun _ => ({(1, 0)} : Finset (Vertex 2))ᶜ)
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide) (by decide) (by decide)
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide) (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide) (by decide) (by decide)

-- Nonzero mixed (`biUnion` subject, `Finset.inf` conditioner) box/co-box
-- `properBox_compl_properBox` conditional-entropy perturbation witness at `L = 2` on
-- `bellGridState`: `f 0 : ∅ → {(0, 1)}` (`f 0 ∆ f' 0 = {(0, 1)} ⊆ {0} × {1}`) and
-- `g 0 : univ → {(0, 1)}ᶜ` (`(g' 0)ᶜ = {(0, 1)} ⊆ {0} × {1}`), where `{(0, 1)}` and `{(0, 1)}ᶜ`
-- are complementary (`S_Ω(∅ | univ) = 0`, `S_Ω({(0, 1)} | {(0, 1)}ᶜ) = -log 2`), proving both the
-- exact nonzero shift `log 2` and the `properBox_compl_properBox` boundary bound.
set_option linter.style.longLine false in
example :
    |conditionalEntropy bellGridState
          (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))
          (({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2)))) -
        conditionalEntropy bellGridState
          (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))))
          (({0} : Finset (Fin 1)).inf (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ))| =
        Real.log 2 ∧
      |conditionalEntropy bellGridState
          (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))
          (({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2)))) -
        conditionalEntropy bellGridState
          (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))))
          (({0} : Finset (Fin 1)).inf (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ))| ≤
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ) := by
  refine ⟨?_,
    abs_conditionalEntropy_biUnion_inf_sub_le_add_min_colRow_log_bdry_of_properBox_compl_properBox
      bellGridState bellGridState_norm
      ({0} : Finset (Fin 1))
      (fun _ => (∅ : Finset (Vertex 2)))
      (fun _ => ({(0, 1)} : Finset (Vertex 2)))
      ({0} : Finset (Fin 1))
      (fun _ => (Finset.univ : Finset (Vertex 2)))
      (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ)
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide) (by decide) (by decide)⟩
  have hu : ({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))) = ∅ := by decide
  have hu' : ({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))) =
      {(0, 1)} := by decide
  have hi : ({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2))) =
      Finset.univ := by decide
  have hi' : ({0} : Finset (Fin 1)).inf (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ) =
      ({(0, 1)} : Finset (Vertex 2))ᶜ := by decide
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [hu, hu', hi, hi', conditionalEntropy_empty_left,
    conditionalEntropy_compl_right bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, neg_neg, abs_of_pos hlog]

-- Nonzero mixed (`biUnion` left, `Finset.inf` right) box/co-box `properBox_compl_properBox`
-- mutual-information perturbation witness at `L = 2` on `bellGridState`: `f 0 : ∅ → {(0, 1)}`
-- (`f 0 ∆ f' 0 = {(0, 1)} ⊆ {0} × {1}`) and `g 0 : univ → {(0, 1)}ᶜ`
-- (`(g' 0)ᶜ = {(0, 1)} ⊆ {0} × {1}`), where `{(0, 1)}` and `{(0, 1)}ᶜ` are complementary
-- (`I_Ω(∅ : univ) = 0`, `I_Ω({(0, 1)} : {(0, 1)}ᶜ) = 2 log 2`), proving both the exact nonzero
-- shift `2 log 2` and the `properBox_compl_properBox` boundary bound.
set_option linter.style.longLine false in
example :
    |mutualInformation bellGridState
          (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))
          (({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2)))) -
        mutualInformation bellGridState
          (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))))
          (({0} : Finset (Fin 1)).inf (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ))| =
        2 * Real.log 2 ∧
      |mutualInformation bellGridState
          (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))
          (({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2)))) -
        mutualInformation bellGridState
          (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))))
          (({0} : Finset (Fin 1)).inf (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ))| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ) := by
  refine ⟨?_,
    abs_mutualInformation_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox_compl_properBox
      bellGridState bellGridState_norm
      ({0} : Finset (Fin 1))
      (fun _ => (∅ : Finset (Vertex 2)))
      (fun _ => ({(0, 1)} : Finset (Vertex 2)))
      ({0} : Finset (Fin 1))
      (fun _ => (Finset.univ : Finset (Vertex 2)))
      (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ)
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide) (by decide) (by decide)⟩
  have hu : ({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))) = ∅ := by decide
  have hu' : ({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))) =
      {(0, 1)} := by decide
  have hi : ({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2))) =
      Finset.univ := by decide
  have hi' : ({0} : Finset (Fin 1)).inf (fun _ => ({(0, 1)} : Finset (Vertex 2))ᶜ) =
      ({(0, 1)} : Finset (Vertex 2))ᶜ := by decide
  have hlog : 0 < 2 * Real.log 2 := mul_pos zero_lt_two (Real.log_pos (by norm_num))
  rw [hu, hu', hi, hi', mutualInformation_empty_left bellGridState bellGridState_norm,
    mutualInformation_compl_right bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Three-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {0} × {1}`, `R₃ × S₃ = {1} × {0}`) mixed
-- (`biUnion`, `biUnion`, `Finset.inf`) box/co-box `properBox₂_compl_properBox`
-- conditional-mutual-information perturbation control at `L = 2` on `bellGridState`:
-- `f 0 : ∅ → {(0, 0)}`, `g 0 : ∅ → {(0, 1)}`, and `h 0 : univ → {(1, 0)}ᶜ`
-- (since `{(0, 0)}, {(0, 1)} ⊆ {(1, 0)}ᶜ`, this is a zero-shift `0 ≤ RHS` control).
set_option linter.style.longLine false in
example :
    |conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).inf (fun _ => (Finset.univ : Finset (Vertex 2)))) -
      conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).inf (fun _ => ({(1, 0)} : Finset (Vertex 2))ᶜ))| ≤
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 0)} : Finset (Vertex 2))) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))ᶜ) :=
  abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₂_compl_properBox
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1))
    (fun _ => (∅ : Finset (Vertex 2)))
    (fun _ => ({(0, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1))
    (fun _ => (∅ : Finset (Vertex 2)))
    (fun _ => ({(0, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1))
    (fun _ => (Finset.univ : Finset (Vertex 2)))
    (fun _ => ({(1, 0)} : Finset (Vertex 2))ᶜ)
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide) (by decide) (by decide)


#check abs_conditionalEntropy_region_sub_le
#check abs_conditionalEntropy_region_sub_le_card
#check abs_conditionalEntropy_region_sub_le_card_symmDiff
#check abs_conditionalEntropy_region_sub_le_vonNeumannEntropy_of_disjoint
#check abs_conditionalEntropy_region_sub_le_min_colRow_log_bdry_of_properBox
#check abs_conditionalEntropy_region_sub_edge_circuit_le_boundary
#check abs_conditionalEntropy_region_sub_edge_circuit_le_min_depth_properBox
#check abs_mutualInformation_region_sub_le
#check abs_mutualInformation_region_sub_le_card
#check abs_mutualInformation_region_sub_right_le
#check abs_mutualInformation_region_sub_right_le_card
#check abs_mutualInformation_region_sub_le_two_vonNeumannEntropy_of_disjoint
#check abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
#check abs_mutualInformation_region_sub_edge_circuit_le_add_boundary
#check abs_mutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
#check abs_conditionalMutualInformation_region_sub_le
#check abs_conditionalMutualInformation_region_sub_right_le
#check abs_conditionalMutualInformation_region_sub_le_card_sdiff
#check abs_conditionalMutualInformation_region_sub_le_card
#check abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
#check abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_boundary
#check abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
#check abs_tripartiteInformation_region_sub_le
#check abs_tripartiteInformation_region_sub_le_card
#check abs_tripartiteInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
#check abs_tripartiteInformation_region_sub_edge_circuit_le_add_boundary
#check abs_tripartiteInformation_region_sub_edge_circuit_le_add_min_depth_properBox
#check abs_mutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
#check abs_conditionalMutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
#check abs_tripartiteInformation_region_sub_le_four_min_colRow_log_bdry_of_properBox
#check abs_conditionalEntropy_conditioner_sub_le
#check abs_conditionalEntropy_conditioner_sub_le_card_sdiff
#check abs_conditionalEntropy_conditioner_sub_le_card
#check abs_conditionalEntropy_conditioner_sub_le_add_min_colRow_log_bdry_of_properBox
#check abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_boundary
#check abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_min_depth_properBox
#check abs_conditionalEntropy_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
#check abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton
#check abs_conditionalMutualInformation_conditioner_sub_le_card
#check abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
#check abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub
#check abs_tripartiteInformation_third_sub_le_sum_singleton
#check abs_tripartiteInformation_third_sub_le_card
#check abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub
#check abs_tripartiteInformation_region_sub_le_sum_singleton
#check abs_tripartiteInformation_region_sub_le_two_card
#check abs_tripartiteInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
#check abs_conditionalEntropy_both_sub_le
#check abs_conditionalEntropy_both_sub_le_card
#check abs_conditionalEntropy_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
#check abs_mutualInformation_both_sub_le
#check abs_mutualInformation_both_sub_le_card
#check abs_mutualInformation_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
#check abs_conditionalMutualInformation_both_sub_le
#check abs_conditionalMutualInformation_both_sub_le_card_sdiff
#check abs_conditionalMutualInformation_three_sub_le_sum_singleton
#check abs_conditionalMutualInformation_three_sub_le_card_sdiff
#check abs_conditionalMutualInformation_three_sub_le_card
#check abs_conditionalMutualInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check abs_tripartiteInformation_three_sub_le_sum_singleton
#check abs_tripartiteInformation_three_sub_le_card
#check abs_tripartiteInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check vonNeumannEntropy_le_sum_singleton
#check sum_singleton_vonNeumannEntropy_le_of_subset
#check sum_singleton_vonNeumannEntropy_biUnion_le
#check symmDiff_biUnion_subset
#check card_symmDiff_biUnion_le
#check sum_singleton_symmDiff_biUnion_le
#check sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
#check abs_vonNeumannEntropy_sub_le_sum_singleton
#check abs_vonNeumannEntropy_biUnion_sub_le_sum_singleton
#check abs_vonNeumannEntropy_biUnion_sub_le_card
#check abs_vonNeumannEntropy_biUnion_sub_le_min_colRow_log_bdry_of_properBox
#check abs_conditionalEntropy_both_sub_le_sum_singleton
#check abs_conditionalEntropy_biUnion_both_sub_le_sum_singleton
#check abs_conditionalEntropy_biUnion_both_sub_le_card
#check abs_conditionalEntropy_biUnion_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
#check abs_mutualInformation_both_sub_le_sum_singleton
#check abs_mutualInformation_biUnion_both_sub_le_sum_singleton
#check abs_mutualInformation_biUnion_both_sub_le_card
#check abs_mutualInformation_biUnion_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
#check abs_conditionalMutualInformation_three_sub_le_two_sum_singleton
#check abs_conditionalMutualInformation_biUnion₃_sub_le_sum_singleton
#check abs_conditionalMutualInformation_biUnion₃_sub_le_card
#check abs_conditionalMutualInformation_biUnion₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check abs_tripartiteInformation_biUnion₃_sub_le_sum_singleton
#check abs_tripartiteInformation_biUnion₃_sub_le_card
#check abs_tripartiteInformation_biUnion₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check exists_biUnion_vonNeumannEntropy_sub_gt_sum_vonNeumannEntropy_symmDiff
#check compl_inf_eq_biUnion_compl
#check symmDiff_inf_eq_symmDiff_biUnion_compl
#check symmDiff_inf_subset_biUnion_symmDiff
#check card_symmDiff_inf_le
#check sum_singleton_symmDiff_inf_le
#check symmDiff_subset_union_compl
#check mem_of_mem_symmDiff_of_compl
#check sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_compl_properBox
#check abs_vonNeumannEntropy_biUnion_sub_le_min_colRow_log_bdry_of_compl_properBox
#check vonNeumannEntropy_inf_eq_biUnion_compl
#check abs_vonNeumannEntropy_inf_sub_eq_biUnion_compl
#check abs_vonNeumannEntropy_inf_sub_le_sum_singleton
#check abs_vonNeumannEntropy_inf_sub_le_card
#check abs_vonNeumannEntropy_inf_sub_le_min_colRow_log_bdry_of_properBox
#check abs_vonNeumannEntropy_inf_sub_le_min_colRow_log_bdry_of_compl_properBox
#check abs_conditionalEntropy_inf_both_sub_le_sum_singleton
#check abs_conditionalEntropy_inf_both_sub_le_card
#check abs_conditionalEntropy_inf_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
#check abs_conditionalEntropy_inf_both_sub_le_add_min_colRow_log_bdry_of_compl_properBox₂
#check abs_mutualInformation_inf_both_sub_le_sum_singleton
#check abs_mutualInformation_inf_both_sub_le_card
#check abs_mutualInformation_inf_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
#check abs_mutualInformation_inf_both_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₂
#check abs_conditionalMutualInformation_inf₃_sub_le_sum_singleton
#check abs_conditionalMutualInformation_inf₃_sub_le_card
#check abs_conditionalMutualInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check abs_conditionalMutualInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₃
#check abs_tripartiteInformation_inf₃_sub_le_sum_singleton
#check abs_tripartiteInformation_inf₃_sub_le_card
#check abs_tripartiteInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check abs_tripartiteInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₃
#check exists_biUnion_vonNeumannEntropy_sub_gt_sum_boundary_of_symmDiff_compl_properBox
#check exists_inf_vonNeumannEntropy_sub_gt_sum_vonNeumannEntropy_symmDiff
#check card_symmDiff_biUnion_le_real
#check card_symmDiff_inf_le_real
#check card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox
#check card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_compl_properBox
#check card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_properBox
#check card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_compl_properBox
#check abs_conditionalEntropy_both_sub_le_of_sum_singleton_le
#check abs_conditionalEntropy_both_sub_le_of_card_le
#check abs_mutualInformation_both_sub_le_of_sum_singleton_le
#check abs_mutualInformation_both_sub_le_of_card_le
#check abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le
#check abs_conditionalMutualInformation_three_sub_le_of_card_le
#check abs_tripartiteInformation_three_sub_le_of_sum_singleton_le
#check abs_tripartiteInformation_three_sub_le_of_card_le
#check abs_conditionalEntropy_biUnion_inf_sub_le_sum_singleton
#check abs_conditionalEntropy_biUnion_inf_sub_le_card
#check abs_conditionalEntropy_biUnion_inf_sub_le_add_min_colRow_log_bdry_of_properBox₂
set_option linter.style.longLine false in
#check abs_conditionalEntropy_biUnion_inf_sub_le_add_min_colRow_log_bdry_of_properBox_compl_properBox
#check abs_conditionalEntropy_inf_biUnion_sub_le_sum_singleton
#check abs_conditionalEntropy_inf_biUnion_sub_le_card
#check abs_conditionalEntropy_inf_biUnion_sub_le_add_min_colRow_log_bdry_of_properBox₂
set_option linter.style.longLine false in
#check abs_conditionalEntropy_inf_biUnion_sub_le_add_min_colRow_log_bdry_of_compl_properBox_properBox
#check abs_mutualInformation_biUnion_inf_sub_le_sum_singleton
#check abs_mutualInformation_biUnion_inf_sub_le_card
#check abs_mutualInformation_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
set_option linter.style.longLine false in
#check abs_mutualInformation_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox_compl_properBox
#check abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_sum_singleton
#check abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₂_compl_properBox
#check abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_sum_singleton
#check abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_card
set_option linter.style.longLine false in
#check abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
set_option linter.style.longLine false in
#check abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₂_compl_properBox

assert_pure_kernel abs_conditionalEntropy_region_sub_le
assert_pure_kernel abs_conditionalEntropy_region_sub_le_card
assert_pure_kernel abs_conditionalEntropy_region_sub_le_card_symmDiff
assert_pure_kernel abs_conditionalEntropy_region_sub_le_vonNeumannEntropy_of_disjoint
assert_pure_kernel abs_conditionalEntropy_region_sub_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalEntropy_region_sub_edge_circuit_le_boundary
assert_pure_kernel abs_conditionalEntropy_region_sub_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInformation_region_sub_le
assert_pure_kernel abs_mutualInformation_region_sub_le_card
assert_pure_kernel abs_mutualInformation_region_sub_right_le
assert_pure_kernel abs_mutualInformation_region_sub_right_le_card
assert_pure_kernel abs_mutualInformation_region_sub_le_two_vonNeumannEntropy_of_disjoint
assert_pure_kernel abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_mutualInformation_region_sub_edge_circuit_le_add_boundary
assert_pure_kernel abs_mutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel abs_conditionalMutualInformation_region_sub_le
assert_pure_kernel abs_conditionalMutualInformation_region_sub_right_le
assert_pure_kernel abs_conditionalMutualInformation_region_sub_le_card_sdiff
assert_pure_kernel abs_conditionalMutualInformation_region_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_boundary
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel abs_tripartiteInformation_region_sub_le
assert_pure_kernel abs_tripartiteInformation_region_sub_le_card
assert_pure_kernel abs_tripartiteInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_tripartiteInformation_region_sub_edge_circuit_le_add_boundary
assert_pure_kernel abs_tripartiteInformation_region_sub_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel abs_mutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_tripartiteInformation_region_sub_le_four_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_le
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_le_card_sdiff
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_le_card
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_boundary
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_conditioner_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub
assert_pure_kernel abs_tripartiteInformation_third_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_third_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub
assert_pure_kernel abs_tripartiteInformation_region_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_region_sub_le_two_card
assert_pure_kernel abs_tripartiteInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalEntropy_both_sub_le
assert_pure_kernel abs_conditionalEntropy_both_sub_le_card
assert_pure_kernel abs_conditionalEntropy_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_mutualInformation_both_sub_le
assert_pure_kernel abs_mutualInformation_both_sub_le_card
assert_pure_kernel abs_mutualInformation_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_conditionalMutualInformation_both_sub_le
assert_pure_kernel abs_conditionalMutualInformation_both_sub_le_card_sdiff
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_card_sdiff
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_tripartiteInformation_three_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_three_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel vonNeumannEntropy_le_sum_singleton
assert_pure_kernel sum_singleton_vonNeumannEntropy_le_of_subset
assert_pure_kernel sum_singleton_vonNeumannEntropy_biUnion_le
assert_pure_kernel symmDiff_biUnion_subset
assert_pure_kernel card_symmDiff_biUnion_le
assert_pure_kernel sum_singleton_symmDiff_biUnion_le
assert_pure_kernel sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_properBox
assert_pure_kernel abs_vonNeumannEntropy_sub_le_sum_singleton
assert_pure_kernel abs_vonNeumannEntropy_biUnion_sub_le_sum_singleton
assert_pure_kernel abs_vonNeumannEntropy_biUnion_sub_le_card
assert_pure_kernel abs_vonNeumannEntropy_biUnion_sub_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalEntropy_both_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_biUnion_both_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_biUnion_both_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_biUnion_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_mutualInformation_both_sub_le_sum_singleton
assert_pure_kernel abs_mutualInformation_biUnion_both_sub_le_sum_singleton
assert_pure_kernel abs_mutualInformation_biUnion_both_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_biUnion_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_two_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_biUnion₃_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_biUnion₃_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_biUnion₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_tripartiteInformation_biUnion₃_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_biUnion₃_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_biUnion₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel exists_biUnion_vonNeumannEntropy_sub_gt_sum_vonNeumannEntropy_symmDiff
assert_pure_kernel compl_inf_eq_biUnion_compl
assert_pure_kernel symmDiff_inf_eq_symmDiff_biUnion_compl
assert_pure_kernel symmDiff_inf_subset_biUnion_symmDiff
assert_pure_kernel card_symmDiff_inf_le
assert_pure_kernel sum_singleton_symmDiff_inf_le
assert_pure_kernel symmDiff_subset_union_compl
assert_pure_kernel mem_of_mem_symmDiff_of_compl
assert_pure_kernel sum_card_symmDiff_le_min_colRow_mul_sum_bdry_of_compl_properBox
set_option linter.style.longLine false in
assert_pure_kernel abs_vonNeumannEntropy_biUnion_sub_le_min_colRow_log_bdry_of_compl_properBox
assert_pure_kernel vonNeumannEntropy_inf_eq_biUnion_compl
assert_pure_kernel abs_vonNeumannEntropy_inf_sub_eq_biUnion_compl
assert_pure_kernel abs_vonNeumannEntropy_inf_sub_le_sum_singleton
assert_pure_kernel abs_vonNeumannEntropy_inf_sub_le_card
assert_pure_kernel abs_vonNeumannEntropy_inf_sub_le_min_colRow_log_bdry_of_properBox
set_option linter.style.longLine false in
assert_pure_kernel abs_vonNeumannEntropy_inf_sub_le_min_colRow_log_bdry_of_compl_properBox
assert_pure_kernel abs_conditionalEntropy_inf_both_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_inf_both_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_inf_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_inf_both_sub_le_add_min_colRow_log_bdry_of_compl_properBox₂
assert_pure_kernel abs_mutualInformation_inf_both_sub_le_sum_singleton
assert_pure_kernel abs_mutualInformation_inf_both_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_inf_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_inf_both_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₂
assert_pure_kernel abs_conditionalMutualInformation_inf₃_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_inf₃_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₃
assert_pure_kernel abs_tripartiteInformation_inf₃_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_inf₃_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_inf₃_sub_le_add_two_min_colRow_log_bdry_of_compl_properBox₃
set_option linter.style.longLine false in
assert_pure_kernel exists_biUnion_vonNeumannEntropy_sub_gt_sum_boundary_of_symmDiff_compl_properBox
assert_pure_kernel exists_inf_vonNeumannEntropy_sub_gt_sum_vonNeumannEntropy_symmDiff
assert_pure_kernel card_symmDiff_biUnion_le_real
assert_pure_kernel card_symmDiff_inf_le_real
assert_pure_kernel card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_properBox
assert_pure_kernel card_symmDiff_biUnion_le_min_colRow_mul_sum_bdry_of_compl_properBox
assert_pure_kernel card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_properBox
assert_pure_kernel card_symmDiff_inf_le_min_colRow_mul_sum_bdry_of_compl_properBox
assert_pure_kernel abs_conditionalEntropy_both_sub_le_of_sum_singleton_le
assert_pure_kernel abs_conditionalEntropy_both_sub_le_of_card_le
assert_pure_kernel abs_mutualInformation_both_sub_le_of_sum_singleton_le
assert_pure_kernel abs_mutualInformation_both_sub_le_of_card_le
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_of_card_le
assert_pure_kernel abs_tripartiteInformation_three_sub_le_of_sum_singleton_le
assert_pure_kernel abs_tripartiteInformation_three_sub_le_of_card_le
assert_pure_kernel abs_conditionalEntropy_biUnion_inf_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_biUnion_inf_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_biUnion_inf_sub_le_add_min_colRow_log_bdry_of_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_biUnion_inf_sub_le_add_min_colRow_log_bdry_of_properBox_compl_properBox
assert_pure_kernel abs_conditionalEntropy_inf_biUnion_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_inf_biUnion_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_inf_biUnion_sub_le_add_min_colRow_log_bdry_of_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_inf_biUnion_sub_le_add_min_colRow_log_bdry_of_compl_properBox_properBox
assert_pure_kernel abs_mutualInformation_biUnion_inf_sub_le_sum_singleton
assert_pure_kernel abs_mutualInformation_biUnion_inf_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox_compl_properBox
assert_pure_kernel abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₂_compl_properBox
assert_pure_kernel abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_biUnion_biUnion_inf_sub_le_add_two_min_colRow_log_bdry_of_properBox₂_compl_properBox
end PhysProof.GridAreaLaw
