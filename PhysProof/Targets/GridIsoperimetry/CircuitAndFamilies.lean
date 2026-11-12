import PhysProof.Targets.GridIsoperimetry.Core

/-!
# Grid Isoperimetry — Bounded-Use Edge Circuits & Multi-Family Indexed Unions

First parallel arm shard of `PhysProof.Targets.GridIsoperimetry` (imports `Core` only):
- Bounded-use edge-circuit linear area-law hierarchy (`2 * D * log q`).
- Multi-region joint dynamical-and-geometric minimum hierarchy.
- Finite-family (`s.biUnion f`) and multi-family (`s.biUnion f`, `t.biUnion g`,
  `u.biUnion h`) union entropy, mutual information, tripartite information, and
  narrow-box mixed `properBox`-left / `everyLine`-right 4-partition CMI bounds.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

variable {L : ℕ}

/-! ### Bounded-Use Edge-Circuit Linear Area-Law Hierarchy (`2 * D * log q`) -/

/-- **Two-region union entropy bound for a bounded-use edge circuit:**
For any state prepared from `productGround c` by an edge circuit `gs` using each edge at most
`D` times, and any regions `A, B` (with no geometric strip or box hypothesis),
`vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) (A ∪ B) ≤
  (2 * D * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) (A ∪ B) ≤
      (2 * D * Real.log q) * (boundary A + boundary B) := by
  have h1 := entropy_edge_circuit_le_boundary gs (A ∪ B) c D hD
  have hbu : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Indexed finite-union (`biUnion`) entropy bound for a bounded-use edge circuit:**
For any finite family `s` of regions `f i`, a `D`-bounded-use edge circuit state satisfies
`vonNeumannEntropy Ω (s.biUnion f) ≤ (2 * D * log q) * ∑ i ∈ s, boundary (f i)`. -/
theorem vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary {q : ℕ} {ι : Type*}
    (gs : List (EdgeGate L q)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) ≤
      (2 * D * Real.log q) * ∑ i ∈ s, boundary (f i) := by
  classical
  have h1 := entropy_edge_circuit_le_boundary gs (s.biUnion f) c D hD
  have hbu : boundary (s.biUnion f) ≤ ∑ i ∈ s, boundary (f i) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Three-region union entropy bound for a bounded-use edge circuit:**
For any regions `A, B, C` and a `D`-bounded-use edge circuit state,
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤ (2 * D * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ B ∪ C) ≤
      (2 * D * Real.log q) * (boundary A + boundary B + boundary C) := by
  have h1 := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs (A ∪ B) C c D hD
  have hbu : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  have h2 : (2 * (D : ℝ) * Real.log q) * (boundary (A ∪ B) + boundary C) ≤
      (2 * (D : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) :=
    mul_le_mul_of_nonneg_left (by linarith) hnonneg
  exact h1.trans h2

/-- **Complementary-cut mutual-information bound for a bounded-use edge circuit:**
For any region `A` and a `D`-bounded-use edge circuit state `Ω`,
`mutualInformation Ω A Aᶜ ≤ (4 * D * log q) * boundary A`. -/
theorem mutualInfo_compl_right_edge_circuit_le_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A Aᶜ ≤
      (4 * D * Real.log q) * boundary A := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [mutualInformation_compl_right _ hΩ A]
  linarith [entropy_edge_circuit_le_boundary gs A c D hD]

/-- **Complementary-cut two-sided conditional-entropy bound for a bounded-use edge circuit:**
For any region `A` and a `D`-bounded-use edge circuit state `Ω`,
`|conditionalEntropy Ω A Aᶜ| ≤ (2 * D * log q) * boundary A`. -/
theorem abs_condEntropy_compl_right_edge_circuit_le_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A Aᶜ| ≤
      (2 * D * Real.log q) * boundary A := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalEntropy_compl_right _ hΩ A, abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg _ hΩ A)]
  exact entropy_edge_circuit_le_boundary gs A c D hD

/-- **Negated conditional-entropy bound for a bounded-use edge circuit:**
For any regions `A, B` and a `D`-bounded-use edge circuit state `Ω`,
`-conditionalEntropy Ω A B ≤ (2 * D * log q) * boundary B`. -/
theorem neg_conditionalEntropy_edge_circuit_le_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    -conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B ≤
      (2 * D * Real.log q) * boundary B := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  exact (neg_conditionalEntropy_le_vonNeumannEntropy _ hΩ A B).trans
    (entropy_edge_circuit_le_boundary gs B c D hD)

/-- **Two-sided conditional-entropy bound for a bounded-use edge circuit:**
For any regions `A, B` and a `D`-bounded-use edge circuit state `Ω`,
`|conditionalEntropy Ω A B| ≤ (2 * D * log q) * (boundary A + boundary B)`. -/
theorem abs_conditionalEntropy_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (2 * D * Real.log q) * (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  refine abs_le.mpr ⟨?_, (conditionalEntropy_le_vonNeumannEntropy_union _ hΩ A B).trans
    (vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A B c D hD)⟩
  have h1 := neg_conditionalEntropy_edge_circuit_le_boundary gs A B c D hD
  have hbA : 0 ≤ boundary A := boundary_nonneg A
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  nlinarith

/-- **One-sided mutual-information bound for a bounded-use edge circuit:**
For any regions `A, B` and a `D`-bounded-use edge circuit state `Ω`,
`mutualInformation Ω A B ≤ (2 * D * log q) * (boundary A + boundary B)`. -/
theorem mutualInformation_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B ≤
      (2 * D * Real.log q) * (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hA := entropy_edge_circuit_le_boundary gs A c D hD
  have hB := entropy_edge_circuit_le_boundary gs B c D hD
  linarith [mutualInformation_le_add_vonNeumannEntropy _ hΩ A B]

/-- **Two-sided mutual-information bound for a bounded-use edge circuit:**
For any regions `A, B` and a `D`-bounded-use edge circuit state `Ω`,
`|mutualInformation Ω A B| ≤ (2 * D * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (2 * D * Real.log q) * (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  refine abs_le.mpr ⟨?_, mutualInformation_edge_circuit_le_add_boundary gs A B c D hD⟩
  have h1 := (neg_mutualInformation_le_vonNeumannEntropy_union _ hΩ A B).trans
    (vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A B c D hD)
  linarith

/-- **Complementary-union conditional-mutual-information bound for a bounded-use edge circuit:**
For any disjoint regions `A, B` and a `D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω A B (A ∪ B)ᶜ| ≤ (2 * D * log q) * (boundary A + boundary B)`. -/
theorem abs_condMutualInfo_compl_union_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) {A B : Finset (Vertex L)} (hAB : Disjoint A B)
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (A ∪ B)ᶜ| ≤
      (2 * D * Real.log q) * (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hAB]
  exact abs_mutualInformation_edge_circuit_le_add_boundary gs A B c D hD

/-- **Symmetric `(1, 1, 2)` two-sided conditional-mutual-information bound for a bounded-use
edge circuit:**
For any regions `A, B, C` and a `D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω A B C| ≤
  (2 * D * log q) * (boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_edge_circuit_le_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      (2 * D * Real.log q) * (boundary A + boundary B + 2 * boundary C) := by
  let Ω := runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)
  have hΩ : ‖Ω‖ = 1 := (runLocalGates_norm _ _).trans (productGround_norm c)
  have hP := conditionalMutualInformation_le_add_vonNeumannEntropy_union Ω hΩ A B C
  have hN := neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃ Ω hΩ A B C
  have hAC := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A C c D hD
  have hBC := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs B C c D hD
  have hABC := vonNeumannEntropy_union₃_edge_circuit_le_add_boundary gs A B C c D hD
  have hC := entropy_edge_circuit_le_boundary gs C c D hD
  rw [abs_le]
  constructor <;> linarith

/-- **Symmetric factor-of-2 two-sided tripartite-information bound for a bounded-use edge
circuit:**
For any regions `A, B, C` and a `D`-bounded-use edge circuit state `Ω`,
`|tripartiteInformation Ω A B C| ≤
  (4 * D * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      (4 * D * Real.log q) * (boundary A + boundary B + boundary C) := by
  let Ω := runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)
  have hΩ : ‖Ω‖ = 1 := (runLocalGates_norm _ _).trans (productGround_norm c)
  have hP := tripartiteInformation_le_add_vonNeumannEntropy_union Ω hΩ A B C
  have hN := neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union Ω hΩ A B C
  have hA := entropy_edge_circuit_le_boundary gs A c D hD
  have hB := entropy_edge_circuit_le_boundary gs B c D hD
  have hC := entropy_edge_circuit_le_boundary gs C c D hD
  have hABC := vonNeumannEntropy_union₃_edge_circuit_le_add_boundary gs A B C c D hD
  have hAB := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A B c D hD
  have hAC := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A C c D hD
  have hBC := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs B C c D hD
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric minimum bound for a bounded-use edge circuit:**
When `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
any `D`-bounded-use edge circuit state satisfies the minimum of the dynamical (`2 * D`) and
geometric (`min(|S|, |R|)`) area-law bounds:
`vonNeumannEntropy Ω A ≤ (min (2 * D) (min |S| |R|) * log q) * boundary A`. -/
theorem vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) * boundary A := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact entropy_edge_circuit_le_boundary gs A c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
      _ hΩ A S R hAS hAR

/-- **Percolating complement-box three-region union mutual-information bound:**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
`C` meets every row and every column with `Cᶜ` supported in `R × S`, then for *any* region `B`
(with zero geometric hypotheses on `B`),
`|mutualInformation Ω A (B ∪ C)| ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |mutualInformation Ω A (B ∪ C)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hP := mutualInformation_le_add_vonNeumannEntropy Ω hΩ A (B ∪ C)
  have hN := neg_mutualInformation_le_vonNeumannEntropy_union Ω hΩ A (B ∪ C)
  rw [← Finset.union_assoc] at hN
  have hA := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
    Ω hΩ A S R hAS hAR
  have hBC := vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ B C S R hrowC hcolC hSC hRC
  have hABC := vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A B C S R hrowC hcolC hSC hRC
  rw [abs_le]
  constructor <;> linarith

/-- **Three-region union mutual-information bound for a bounded-use edge circuit:**
For any regions `A, B, C` and a `D`-bounded-use edge circuit state `Ω`,
`|mutualInformation Ω A (B ∪ C)| ≤
  (2 * D * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (B ∪ C)| ≤
      (2 * D * Real.log q) * (boundary A + boundary B + boundary C) := by
  let Ω := runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)
  have hΩ : ‖Ω‖ = 1 := (runLocalGates_norm _ _).trans (productGround_norm c)
  have hP := mutualInformation_le_add_vonNeumannEntropy Ω hΩ A (B ∪ C)
  have hN := neg_mutualInformation_le_vonNeumannEntropy_union Ω hΩ A (B ∪ C)
  rw [← Finset.union_assoc] at hN
  have hA := entropy_edge_circuit_le_boundary gs A c D hD
  have hBC := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs B C c D hD
  have hABC := vonNeumannEntropy_union₃_edge_circuit_le_add_boundary gs A B C c D hD
  rw [abs_le]
  constructor <;> linarith

/-! ### Multi-Region Joint Dynamical-and-Geometric Minimum Hierarchy -/

/-- **Joint dynamical-and-geometric complementary-cut mutual-information bound:**
When `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω A Aᶜ ≤ (2 * min (2 * D) (min |S| |R|) * log q) * boundary A`. -/
theorem mutualInfo_compl_right_edge_circuit_le_two_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A Aᶜ ≤
      (2 * min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) * boundary A := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_compl_right_edge_circuit_le_boundary gs A c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_compl_right_le_two_min_colSupport_rowSupport_log_bdry_of_dichotomy
      _ hΩ A S R hAS hAR

/-- **Joint dynamical-and-geometric complementary-cut conditional-entropy bound:**
When `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω A Aᶜ| ≤ (min (2 * D) (min |S| |R|) * log q) * boundary A`. -/
theorem abs_condEntropy_compl_right_edge_circuit_le_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    |conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A Aᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) * boundary A := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_compl_right_edge_circuit_le_boundary gs A c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_compl_right_le_min_colSupport_rowSupport_log_bdry_of_dichotomy
      _ hΩ A S R hAS hAR

/-- **Joint dynamical-and-geometric negated conditional-entropy bound:**
For any region `A` (with zero geometric hypotheses on `A`) and any conditioning region `B`
satisfying both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
`-conditionalEntropy Ω A B ≤ (min (2 * D) (min |S| |R|) * log q) * boundary B`. -/
theorem neg_conditionalEntropy_edge_circuit_le_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R))) :
    -conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) * boundary B := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact neg_conditionalEntropy_edge_circuit_le_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact neg_conditionalEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
      _ hΩ A B S R hBS hBR

/-- **Joint dynamical-and-geometric shared-box mutual-information upper bound:**
Whenever `A` and `B` satisfy both the column-strip dichotomy on `S` and the row-strip dichotomy
on `R`, any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω A B ≤ (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem mutualInformation_edge_circuit_le_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R))) :
    mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact mutualInformation_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_dichotomy
      _ hΩ A B S R hAS hAR hBS hBR

/-- **Asymmetric two-region joint dynamical-and-geometric mutual-information bound:**
Whenever `A` satisfies the 2D dichotomy for `(SA, RA)` and `B` satisfies it for `(SB, RB)`
independently, any `D`-bounded-use edge circuit state `Ω` selects the tighter of `2 * D` and
`min(|S|, |R|)` for each region separately:
`mutualInformation Ω A B ≤
  (min (2 * D) (min |SA| |RA|) * log q) * boundary A +
    (min (2 * D) (min |SB| |RB|) * log q) * boundary B`. -/
theorem mutualInformation_edge_circuit_le_add_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (SA RA SB RB : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ SA)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ SA)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ RA)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ RA)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ SB)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ SB)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ RB)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ RB))) :
    mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B ≤
      (min (2 * (D : ℝ)) (min (SA.card : ℝ) (RA.card : ℝ)) * Real.log q) * boundary A +
        (min (2 * (D : ℝ)) (min (SB.card : ℝ) (RB.card : ℝ)) * Real.log q) * boundary B := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  linarith [mutualInformation_le_add_vonNeumannEntropy _ hΩ A B,
    vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy gs A SA RA c D hD hAS hAR,
    vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy gs B SB RB c D hD hBS hBR]

/-- **Asymmetric 4-partition joint dynamical-and-geometric conditional-mutual-information bound:**
For disjoint `A, B` satisfying the 2D dichotomy for `(SA, RA)` and `(SB, RB)` respectively,
any `D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω A B (A ∪ B)ᶜ ≤
  (min (2 * D) (min |SA| |RA|) * log q) * boundary A +
    (min (2 * D) (min |SB| |RB|) * log q) * boundary B`. -/
theorem condMutualInfo_compl_union_edge_circuit_le_add_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) {A B : Finset (Vertex L)} (hAB : Disjoint A B)
    (SA RA SB RB : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ SA)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ SA)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ RA)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ RA)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ SB)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ SB)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ RB)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ RB))) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (A ∪ B)ᶜ ≤
      (min (2 * (D : ℝ)) (min (SA.card : ℝ) (RA.card : ℝ)) * Real.log q) * boundary A +
        (min (2 * (D : ℝ)) (min (SB.card : ℝ) (RB.card : ℝ)) * Real.log q) * boundary B := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hAB]
  exact mutualInformation_edge_circuit_le_add_min_depth_dichotomy
    gs A B SA RA SB RB c D hD hAS hAR hBS hBR

/-- **Joint dynamical-and-geometric two-region union-entropy bound (`properBox`):**
When `A, B` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state `Ω`
satisfies
`vonNeumannEntropy Ω (A ∪ B) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_edge_circuit_le_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) (A ∪ B) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
      _ hΩ A B S R hproperS hproperR hSA hSB hRA hRB

/-- **Joint dynamical-and-geometric two-sided conditional-entropy bound (`properBox`):**
When `A, B` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state `Ω`
satisfies
`|conditionalEntropy Ω A B| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_conditionalEntropy_edge_circuit_le_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    |conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_conditionalEntropy_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_conditionalEntropy_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
      _ hΩ A B S R hproperS hproperR hSA hSB hRA hRB

/-- **Joint dynamical-and-geometric two-sided mutual-information bound (`properBox`):**
When `A, B` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state `Ω`
satisfies
`|mutualInformation Ω A B| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_edge_circuit_le_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    |mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInformation_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
      _ hΩ A B S R hproperS hproperR hSA hSB hRA hRB

/-- **Joint dynamical-and-geometric three-region union-entropy bound (`properBox`):**
When `A, B, C` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_edge_circuit_le_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ B ∪ C) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union₃_edge_circuit_le_add_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
      _ hΩ A B C S R hproperS hproperR hSA hSB hSC hRA hRB hRC

/-- **Joint dynamical-and-geometric three-region union mutual-information bound (`properBox`):**
When `A, B, C` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`|mutualInformation Ω A (B ∪ C)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_edge_circuit_le_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (B ∪ C)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_union_right_edge_circuit_le_add_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_union_right_le_min_colSupport_rowSupport_log_bdry_of_properBox
      _ hΩ A B C S R hproperS hproperR hSA hRA hSB hRB hSC hRC

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric conditional-mutual-information bound
(`properBox`):**
When `A, B, C` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`|conditionalMutualInformation Ω A B C| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_edge_circuit_le_symm_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + 2 * boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_edge_circuit_le_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_le_symm_min_colSupport_rowSupport_log_bdry_of_properBox
      _ hΩ A B C S R hproperS hproperR hSA hRA hSB hRB hSC hRC

/-- **Symmetric factor-of-2 joint dynamical-and-geometric tripartite-information bound
(`properBox`):**
When `A, B, C` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`|tripartiteInformation Ω A B C| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_edge_circuit_le_two_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_edge_circuit_le_add_boundary gs A B C c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_properBox
      _ hΩ A B C S R hproperS hproperR hSA hSB hSC hRA hRB hRC

/-- **Joint dynamical-and-geometric two-region union-entropy bound (`everyLine`):**
If `B` meets every row and every column with `Bᶜ` supported in `R × S`, then for *any* region
`A` (with zero geometric hypotheses on `A`), any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (A ∪ B) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_edge_circuit_le_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) (A ∪ B) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B S R hrowB hcolB hSB hRB

/-- **Joint dynamical-and-geometric two-sided conditional-entropy bound (`everyLine`):**
If `B` meets every row and every column with `Bᶜ` supported in `R × S`, then for *any* region
`A` (with zero geometric hypotheses on `A`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω A B| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_conditionalEntropy_edge_circuit_le_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    |conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_conditionalEntropy_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_conditionalEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B S R hrowB hcolB hSB hRB

/-- **Joint dynamical-and-geometric two-sided mutual-information bound (`everyLine`):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
`B` meets every row and every column with `Bᶜ` supported in `R × S`, any `D`-bounded-use edge
circuit state `Ω` satisfies
`|mutualInformation Ω A B| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_edge_circuit_le_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    |mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInformation_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInformation_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B S R hAS hAR hrowB hcolB hSB hRB

/-- **Joint dynamical-and-geometric three-region union-entropy bound (`everyLine`):**
If `C` meets every row and every column with `Cᶜ` supported in `R × S`, then for *any* regions
`A, B` (with zero geometric hypotheses on `A` or `B`), any `D`-bounded-use edge circuit state
`Ω` satisfies
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_edge_circuit_le_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ B ∪ C) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union₃_edge_circuit_le_add_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B C S R hrowC hcolC hSC hRC

/-- **Joint dynamical-and-geometric three-region union mutual-information bound (`everyLine`):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
`C` meets every row and every column with `Cᶜ` supported in `R × S`, then for *any* region `B`
(with zero geometric hypotheses on `B`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω A (B ∪ C)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_edge_circuit_le_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (B ∪ C)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_union_right_edge_circuit_le_add_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A B C S R hAS hAR hrowC hcolC hSC hRC

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric conditional-mutual-information bound
(`everyLine`):**
If `C` meets every row and every column with `Cᶜ` supported in `R × S`, then for *any* regions
`A, B` (with zero geometric hypotheses on `A` or `B`), any `D`-bounded-use edge circuit state
`Ω` satisfies
`|conditionalMutualInformation Ω A B C| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_edge_circuit_le_symm_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + 2 * boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_edge_circuit_le_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_le_symm_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B C S R hrowC hcolC hSC hRC

/-- **Symmetric factor-of-2 joint dynamical-and-geometric tripartite-information bound
(`everyLine`):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
`B` and `C` both meet every row and every column with `Bᶜ, Cᶜ` supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|tripartiteInformation Ω A B C| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_edge_circuit_le_two_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R)
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_edge_circuit_le_add_boundary gs A B C c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_le_two_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B C S R hAS hAR hrowB hcolB hSB hRB hrowC hcolC hSC hRC

/-! ### Finite-Family Indexed-Union (`s.biUnion f`) Linear Area-Law Hierarchy

We lift the single-region, two-region, and three-region linear-boundary bounds to arbitrary
finite-family indexed unions `s.biUnion f` (`s : Finset ι`, `f : ι → Finset (Vertex L)`) by
combining subadditivity of the grid perimeter (`boundary_biUnion_le s f`:
`boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k)`) with two dual set-theoretic closure mechanisms:
1. **Universal downward box closure (`properColStrip`, `properRowStrip`, `properBox`):** If every
   member `f k` (`k ∈ s`) is supported in `S` (or `R × S`), then `s.biUnion f` is also supported in
   `S` (or `R × S`) for *every* `s : Finset ι` (including `s = ∅`, where `s.biUnion f = ∅`
   satisfies the support condition vacuously).
2. **Existential upward percolating-complement closure (`everyRow`, `everyCol`, `everyLine`):**
   Whereas `s = ∅` cannot percolate (confirming the Heartbeat #828 falsifier), the presence of a
   *single* percolating anchor `k₀ ∈ s` whose region `f k₀` meets every row/column with `(f k₀)ᶜ`
   supported in `S` (or `R × S`) forces `s.biUnion f` (and `A ∪ s.biUnion f`) to percolate with
   complement contained in `(f k₀)ᶜ ⊆ R × S`, while leaving all other regions `f k` (`k ≠ k₀`)
   completely unconstrained. -/

/-- **Proper-column-strip indexed-union (`biUnion`) entropy bound:**
If `S` is a proper column strip (`∃ j₀ : Fin L, j₀ ∉ S`) and every region `f k` (`k ∈ s`) has
column support in `S`, then `s.biUnion f` also has column support in `S`, so
`vonNeumannEntropy Ω (s.biUnion f) ≤ (|S| * log q) * ∑ k ∈ s, boundary (f k)` for every unit
vector `Ω`. -/
theorem vonNeumannEntropy_biUnion_le_colSupport_mul_log_sum_bdry_of_properColStrip
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      ((S.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have h1 := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
    Ω hΩ (s.biUnion f) S hproper hS
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Proper-row-strip indexed-union (`biUnion`) entropy bound:**
If `R` is a proper row strip (`∃ i₀ : Fin L, i₀ ∉ R`) and every region `f k` (`k ∈ s`) has row
support in `R`, then `s.biUnion f` also has row support in `R`, so
`vonNeumannEntropy Ω (s.biUnion f) ≤ (|R| * log q) * ∑ k ∈ s, boundary (f k)` for every unit
vector `Ω`. -/
theorem vonNeumannEntropy_biUnion_le_rowSupport_mul_log_sum_bdry_of_properRowStrip
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      ((R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  classical
  have hR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
    Ω hΩ (s.biUnion f) R hproper hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Proper 2D rectangular-box indexed-union (`biUnion`) entropy bound:**
If `S` is a proper column strip, `R` is a proper row strip, and every region `f k` (`k ∈ s`) is
supported in `R × S`, then
`vonNeumannEntropy Ω (s.biUnion f) ≤ (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)` for every
unit vector `Ω`. -/
theorem vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_biUnion_le_colSupport_mul_log_sum_bdry_of_properColStrip
      Ω hΩ s f S hproperS hfS
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_biUnion_le_rowSupport_mul_log_sum_bdry_of_properRowStrip
      Ω hΩ s f R hproperR hfR

/-- **Percolating complement-strip indexed-union (`biUnion`) entropy bound (columns):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and `(f k₀)ᶜ` column-supported
in `S` (with *zero* geometric hypotheses on `f k` for `k ≠ k₀`), then `s.biUnion f` also meets
every row with `(s.biUnion f)ᶜ ⊆ (f k₀)ᶜ` column-supported in `S`, so
`vonNeumannEntropy Ω (s.biUnion f) ≤ (|S| * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem vonNeumannEntropy_biUnion_le_colSupport_compl_log_sum_bdry_of_everyRow
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      ((S.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow
    Ω hΩ (s.biUnion f) S hrow hS
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Percolating complement-strip indexed-union (`biUnion`) entropy bound (rows):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every column and `(f k₀)ᶜ` row-supported
in `R` (with *zero* geometric hypotheses on `f k` for `k ≠ k₀`), then `s.biUnion f` also meets
every column with `(s.biUnion f)ᶜ ⊆ (f k₀)ᶜ` row-supported in `R`, so
`vonNeumannEntropy Ω (s.biUnion f) ≤ (|R| * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem vonNeumannEntropy_biUnion_le_rowSupport_compl_log_sum_bdry_of_everyCol
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      ((R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  classical
  have hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hR : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol
    Ω hΩ (s.biUnion f) R hcol hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Percolating complement-box indexed-union (`biUnion`) entropy bound (`everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with *zero* geometric hypotheses on `f k` for `k ≠ k₀`), then
`vonNeumannEntropy Ω (s.biUnion f) ≤ (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_biUnion_le_colSupport_compl_log_sum_bdry_of_everyRow
      Ω hΩ s f S hk₀ hrow₀ hS₀
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_biUnion_le_rowSupport_compl_log_sum_bdry_of_everyCol
      Ω hΩ s f R hk₀ hcol₀ hR₀

/-- **Proper 2D rectangular-box union-with-indexed-union (`A ∪ s.biUnion f`) entropy bound:**
If `S` is a proper column strip, `R` is a proper row strip, and `A` and every `f k` (`k ∈ s`) are
supported in `R × S`, then
`vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := vonNeumannEntropy_union_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
    Ω hΩ A (s.biUnion f) S R hproperS hproperR hSA hS hRA hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Percolating complement-box union-with-indexed-union (`A ∪ s.biUnion f`) entropy bound
(`everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S`, then for *any* region `A` and *any* satellite regions `f k`
(`k ≠ k₀`, with zero geometric hypotheses on `A` or `f k`),
`vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have hR : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A (s.biUnion f) S R hrow hcol hS hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Union-with-indexed-union (`A ∪ s.biUnion f`) entropy bound for a bounded-use edge circuit:**
For any region `A` and finite family `s` of regions `f k`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
  (2 * D * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ s.biUnion f) ≤
      (2 * D * Real.log q) * (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have h1 := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A (s.biUnion f) c D hD
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Proper 2D rectangular-box two-sided conditional-entropy bound conditioned on an indexed
union (`|S_Ω(A | s.biUnion f)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and `A` and every `f k` (`k ∈ s`) are
supported in `R × S`, then
`|conditionalEntropy Ω A (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalEntropy Ω A (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_conditionalEntropy_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
    Ω hΩ A (s.biUnion f) S R hproperS hproperR hSA hS hRA hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Percolating complement-box two-sided conditional-entropy bound conditioned on an indexed
union (`|S_Ω(A | s.biUnion f)|`, `everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S`, then for *any* region `A` and *any* satellite regions `f k`
(`k ≠ k₀`, with zero geometric hypotheses on `A` or `f k`),
`|conditionalEntropy Ω A (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalEntropy Ω A (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have hR : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := abs_conditionalEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A (s.biUnion f) S R hrow hcol hS hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Two-sided conditional-entropy bound conditioned on an indexed union for a bounded-use edge
circuit:**
For any region `A` and finite family `s` of regions `f k`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`|conditionalEntropy Ω A (s.biUnion f)| ≤
  (2 * D * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (2 * D * Real.log q) * (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have h1 := abs_conditionalEntropy_edge_circuit_le_add_boundary gs A (s.biUnion f) c D hD
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Proper 2D rectangular-box two-sided mutual-information bound against an indexed union
(`|I_Ω(A : s.biUnion f)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and `A` and every `f k` (`k ∈ s`) are
supported in `R × S`, then
`|mutualInformation Ω A (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |mutualInformation Ω A (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
    Ω hΩ A (s.biUnion f) S R hproperS hproperR hSA hS hRA hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Percolating complement-box two-sided mutual-information bound against an indexed union
(`|I_Ω(A : s.biUnion f)|`, `everyLine`):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ`
supported in `R × S` (with *zero* geometric hypotheses on `f k` for `k ≠ k₀`), then
`|mutualInformation Ω A (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |mutualInformation Ω A (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have hR : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := abs_mutualInformation_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A (s.biUnion f) S R hAS hAR hrow hcol hS hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Two-sided mutual-information bound against an indexed union for a bounded-use edge
circuit:**
For any region `A` and finite family `s` of regions `f k`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`|mutualInformation Ω A (s.biUnion f)| ≤
  (2 * D * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (2 * D * Real.log q) * (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have h1 := abs_mutualInformation_edge_circuit_le_add_boundary gs A (s.biUnion f) c D hD
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Symmetric `(1, 1, 2)` 2D rectangular-box conditional-mutual-information bound conditioned on
an indexed union (`|I_Ω(A : B | s.biUnion f)|`, `properBox`):**
If `S` is a proper column strip, `R` is a proper row strip, and `A, B` and every `f k` (`k ∈ s`)
are supported in `R × S`, then
`|conditionalMutualInformation Ω A B (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalMutualInformation Ω A B (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_condMutualInfo_le_symm_min_colSupport_rowSupport_log_bdry_of_properBox
    Ω hΩ A B (s.biUnion f) S R hproperS hproperR hSA hRA hSB hRB hS hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have h2bu : 2 * boundary (s.biUnion f) ≤ 2 * ∑ k ∈ s, boundary (f k) := by linarith
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left h2bu hnonneg]

/-- **Symmetric `(1, 1, 2)` percolating complement-box conditional-mutual-information bound
conditioned on an indexed union (`|I_Ω(A : B | s.biUnion f)|`, `everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S`, then for *any* regions `A, B` and *any* satellite regions `f k`
(`k ≠ k₀`, with zero geometric hypotheses on `A`, `B`, or `f k`),
`|conditionalMutualInformation Ω A B (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalMutualInformation Ω A B (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have hR : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := abs_condMutualInfo_le_symm_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A B (s.biUnion f) S R hrow hcol hS hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have h2bu : 2 * boundary (s.biUnion f) ≤ 2 * ∑ k ∈ s, boundary (f k) := by linarith
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left h2bu hnonneg]

/-- **Symmetric `(1, 1, 2)` conditional-mutual-information bound conditioned on an indexed union
for a bounded-use edge circuit:**
For any regions `A, B` and finite family `s` of regions `f k`, any `D`-bounded-use edge circuit
state `Ω` satisfies
`|conditionalMutualInformation Ω A B (s.biUnion f)| ≤
  (2 * D * log q) * (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      (2 * D * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  classical
  have h1 := abs_condMutualInfo_edge_circuit_le_boundary gs A B (s.biUnion f) c D hD
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have h2bu : 2 * boundary (s.biUnion f) ≤ 2 * ∑ k ∈ s, boundary (f k) := by linarith
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left h2bu hnonneg]

/-- **Joint dynamical-and-geometric indexed-union (`s.biUnion f`) entropy bound (`properBox`):**
When `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) is
supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f) ≤
  (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary gs s f c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
      _ hΩ s f S R hproperS hproperR hfS hfR

/-- **Joint dynamical-and-geometric indexed-union (`s.biUnion f`) entropy bound (`everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), any
`D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f) ≤
  (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary gs s f c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
      _ hΩ s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Joint dynamical-and-geometric union-with-indexed-union (`A ∪ s.biUnion f`) entropy bound
(`properBox`):**
When `S, R` are proper strips and `A` and every `f k` (`k ∈ s`) are supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ s.biUnion f) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
      _ hΩ A s f S R hproperS hproperR hSA hRA hfS hfR

/-- **Joint dynamical-and-geometric union-with-indexed-union (`A ∪ s.biUnion f`) entropy bound
(`everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `A` or `f k` for `k ≠ k₀`),
any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ s.biUnion f) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Joint dynamical-and-geometric two-sided conditional-entropy bound conditioned on an indexed
union (`|S_Ω(A | s.biUnion f)|`, `properBox`):**
When `S, R` are proper strips and `A` and every `f k` (`k ∈ s`) are supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω A (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox
      _ hΩ A s f S R hproperS hproperR hSA hRA hfS hfR

/-- **Joint dynamical-and-geometric two-sided conditional-entropy bound conditioned on an indexed
union (`|S_Ω(A | s.biUnion f)|`, `everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `A` or `f k` for `k ≠ k₀`),
any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω A (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Joint dynamical-and-geometric two-sided mutual-information bound against an indexed union
(`|I_Ω(A : s.biUnion f)|`, `properBox`):**
When `S, R` are proper strips and `A` and every `f k` (`k ∈ s`) are supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω A (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox
      _ hΩ A s f S R hproperS hproperR hSA hRA hfS hfR

/-- **Joint dynamical-and-geometric two-sided mutual-information bound against an indexed union
(`|I_Ω(A : s.biUnion f)|`, `everyLine`):**
When `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), any `D`-bounded-use
edge circuit state `Ω` satisfies
`|mutualInformation Ω A (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A s f S R hAS hAR hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric conditional-mutual-information bound
conditioned on an indexed union (`|I_Ω(A : B | s.biUnion f)|`, `properBox`):**
When `S, R` are proper strips and `A, B` and every `f k` (`k ∈ s`) are supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω A B (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary gs A B s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox
      _ hΩ A B s f S R hproperS hproperR hSA hRA hSB hRB hfS hfR

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric conditional-mutual-information bound
conditioned on an indexed union (`|I_Ω(A : B | s.biUnion f)|`, `everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `A`, `B`, or `f k` for
`k ≠ k₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω A B (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary gs A B s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A B s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-! ### Multi-Family Indexed-Union (`s.biUnion f`, `t.biUnion g`, `u.biUnion h`) and
Indexed-Union Tripartite-Information Linear Area-Law Hierarchy

We complete the indexed-union hierarchy by lifting:
1. **Indexed-union tripartite information** (`|I₃(A : B : s.biUnion f)|`) across `properBox`,
   `everyLine`, `D`-bounded-use edge circuits, and the joint `min(2D, min(|S|, |R|)) * log q`
   prefactor.
2. **Two-family indexed unions** (`s.biUnion f` and `t.biUnion g` over independent index types
   `ι, κ`) for union entropy `S_Ω(s.biUnion f ∪ t.biUnion g)`, conditional entropy
   `|S_Ω(s.biUnion f | t.biUnion g)|`, and mutual information
   `|I_Ω(s.biUnion f : t.biUnion g)|`, including the mixed `properBox`-left / `everyLine`-right
   regime confirming the Heartbeat #829 falsifier.
3. **Three-family indexed unions** (`s.biUnion f`, `t.biUnion g`, `u.biUnion h` over independent
   index types `ι, κ, μ`) for symmetric `(1, 1, 2)` conditional mutual information
   `|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|` and symmetric factor-of-2 tripartite
   information `|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`. -/

/-- **Proper 2D rectangular-box indexed-union tripartite-information bound
(`|I₃(A : B : s.biUnion f)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and `A, B` together with every `f k`
(`k ∈ s`) are supported in `R × S`, then
`|tripartiteInformation Ω A B (s.biUnion f)| ≤
  2 * (min(|S|, |R|) * log q) * (boundary A + boundary B + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_tripartiteInfo_biUnion_right_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |tripartiteInformation Ω A B (s.biUnion f)| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + ∑ k ∈ s, boundary (f k)) := by
  have hCS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hCR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_properBox
    Ω hΩ A B (s.biUnion f) S R hproperS hproperR hSA hSB hCS hRA hRB hCR
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) :=
    mul_nonneg (by norm_num)
      (mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (Real.log_natCast_nonneg q))
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Percolating complement-box indexed-union tripartite-information bound
(`|I₃(A : B : s.biUnion f)|`, `everyLine`):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, `B`
meets every row and every column with `Bᶜ` supported in `R × S`, and at least one anchor index
`k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ` supported in `R × S` (with
zero geometric hypotheses on `f k` for `k ≠ k₀`), then
`|tripartiteInformation Ω A B (s.biUnion f)| ≤
  2 * (min(|S|, |R|) * log q) * (boundary A + boundary B + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |tripartiteInformation Ω A B (s.biUnion f)| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + ∑ k ∈ s, boundary (f k)) := by
  have hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hSC : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))
  have hRC : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))
  have h1 := abs_tripartiteInfo_le_two_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A B (s.biUnion f) S R hAS hAR hrowB hcolB hSB hRB hrowC hcolC hSC hRC
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) :=
    mul_nonneg (by norm_num)
      (mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (Real.log_natCast_nonneg q))
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Indexed-union tripartite-information bound for a bounded-use edge circuit
(`|I₃(A : B : s.biUnion f)|`):**
For any regions `A, B`, any finite family `(f k)_{k ∈ s}`, and a `D`-bounded-use edge circuit state
`Ω`,
`|tripartiteInformation Ω A B (s.biUnion f)| ≤
  (4 * D * log q) * (boundary A + boundary B + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      (4 * D * Real.log q) * (boundary A + boundary B + ∑ k ∈ s, boundary (f k)) := by
  have h1 := abs_tripartiteInfo_edge_circuit_le_add_boundary gs A B (s.biUnion f) c D hD
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 4 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric indexed-union tripartite-information bound
(`|I₃(A : B : s.biUnion f)|`, `properBox`):**
When `S, R` are proper strips and `A, B` and every `f k` (`k ∈ s`) are supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|tripartiteInformation Ω A B (s.biUnion f)| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (boundary A + boundary B + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
      gs A B s f c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_biUnion_right_le_two_min_colRow_log_bdry_of_properBox
      _ hΩ A B s f S R hproperS hproperR hSA hRA hSB hRB hfS hfR

/-- **Joint dynamical-and-geometric indexed-union tripartite-information bound
(`|I₃(A : B : s.biUnion f)|`, `everyLine`):**
When `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, `B`
meets every row and every column with `Bᶜ` supported in `R × S`, and at least one anchor index
`k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ` supported in `R × S` (with
zero geometric hypotheses on `f k` for `k ≠ k₀`), any `D`-bounded-use edge circuit state `Ω`
satisfies
`|tripartiteInformation Ω A B (s.biUnion f)| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (boundary A + boundary B + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
      gs A B s f c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A B s f S R hAS hAR hrowB hcolB hSB hRB hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box two-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) and `g l`
(`l ∈ t`) are supported in `R × S`, then
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) t g S R hproperS hproperR hAS hAR hgS hgR
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Percolating complement-box two-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`, `everyLine`):**
If at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S`, then for *any* indexed family `s.biUnion f` and *any* satellite
regions `g l` (`l ≠ l₀`) (with zero geometric hypotheses on `f k` or `g l` for `l ≠ l₀`),
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have h1 := vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Two-family indexed-union entropy bound for a bounded-use edge circuit
(`S_Ω(s.biUnion f ∪ t.biUnion g)`):**
For any finite families `(f k)_{k ∈ s}` and `(g l)_{l ∈ t}` and a `D`-bounded-use edge circuit
state `Ω`,
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (2 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (2 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have h1 := vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f) t g c D hD
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric two-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in
`R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric two-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`, `everyLine`):**
When at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k` or `g l` for `l ≠ l₀`),
any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box two-family indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | t.biUnion g)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) and `g l`
(`l ∈ t`) are supported in `R × S`, then
`|conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) t g S R hproperS hproperR hAS hAR hgS hgR
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Percolating complement-box two-family indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | t.biUnion g)|`, `everyLine`):**
If at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S`, then for *any* indexed family `s.biUnion f` and *any* satellite
regions `g l` (`l ≠ l₀`) (with zero geometric hypotheses on `f k` or `g l` for `l ≠ l₀`),
`|conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have h1 := abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Two-family indexed-union conditional-entropy bound for a bounded-use edge circuit
(`|S_Ω(s.biUnion f | t.biUnion g)|`):**
For any finite families `(f k)_{k ∈ s}` and `(g l)_{l ∈ t}` and a `D`-bounded-use edge circuit
state `Ω`,
`|conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
  (2 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_biUnion_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (2 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have h1 := abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f) t g c D hD
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric two-family indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | t.biUnion g)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in
`R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric two-family indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | t.biUnion g)|`, `everyLine`):**
When at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k` or `g l` for `l ≠ l₀`),
any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box two-family indexed-union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) and `g l`
(`l ∈ t`) are supported in `R × S`, then
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) t g S R hproperS hproperR hAS hAR hgS hgR
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Two-anchor percolating complement-box two-family indexed-union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g)|`, `everyLine`):**
If `s.biUnion f` has a percolating anchor `k₀ ∈ s` (`f k₀` meets every row and column with
`(f k₀)ᶜ` supported in `R × S`) and `t.biUnion g` has a percolating anchor `l₀ ∈ t` (`g l₀`
meets every row and column with `(g l₀)ᶜ` supported in `R × S`), then with **zero** properness
hypotheses on `S, R` and **zero** geometric hypotheses on satellite members `f k` (`k ≠ k₀`) or
`g l` (`l ≠ l₀`),
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inr ⟨fun i => let ⟨j, hj⟩ := hrowf₀ i; ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩,
      fun i j hij => hSf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inr ⟨fun j => let ⟨i, hi⟩ := hcolf₀ j; ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩,
      fun i j hij => hRf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have h1 := abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) t g S R hAS hAR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Mixed `properBox`-left / `everyLine`-right two-family indexed-union mutual-information bound
(confirming the Heartbeat #829 falsifier):**
When only `t.biUnion g` has a percolating anchor `l₀ ∈ t` while `s.biUnion f` is a bounded
`properBox` family (`∀ k ∈ s, f k ⊆ R × S`), `s.biUnion f` satisfies the `Or.inl` branch of the
2D dichotomy on `S` and `R` via `hproperS : ∃ j₀ ∉ S` and `hproperR : ∃ i₀ ∉ R`, yielding
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rcases hproperS with ⟨j₀, hj₀⟩
  rcases hproperR with ⟨i₀, hi₀⟩
  have hAS₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inl ⟨fun i => ⟨j₀, fun h => hj₀ (hAS₀ i j₀ h)⟩, hAS₀⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inl ⟨fun j => ⟨i₀, fun h => hi₀ (hAR₀ i₀ j h)⟩, hAR₀⟩
  have h1 := abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) t g S R hAS hAR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Two-family indexed-union mutual-information bound for a bounded-use edge circuit
(`|I_Ω(s.biUnion f : t.biUnion g)|`):**
For any finite families `(f k)_{k ∈ s}` and `(g l)_{l ∈ t}` and a `D`-bounded-use edge circuit
state `Ω`,
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (2 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (2 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have h1 := abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f) t g c D hD
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric two-family indexed-union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in
`R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric two-family indexed-union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g)|`, `everyLine`):**
When `k₀ ∈ s` is a percolating anchor for `s.biUnion f` and `l₀ ∈ t` is a percolating anchor for
`t.biUnion g` (with zero properness hypotheses on `S, R` and zero geometric hypotheses on
satellite regions), any `D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Symmetric `(1, 1, 2)` proper 2D rectangular-box three-family indexed-union
conditional-mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`), `g l`
(`l ∈ t`), and `h m` (`m ∈ u`) are supported in `R × S`, then
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion₃_le_symm_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hBS : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgS l hl i j hijl
  have hBR : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgR l hl i j hijl
  have h1 := abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) (t.biUnion g) u h S R hproperS hproperR hAS hAR hBS hBR hhS hhR
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Symmetric `(1, 1, 2)` percolating complement-box three-family indexed-union
conditional-mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`,
`everyLine`):**
If at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S`, then for *any* indexed families `s.biUnion f` and `t.biUnion g`
and *any* satellite regions `h m` (`m ≠ m₀`) (with zero geometric hypotheses on `f k`, `g l`,
or `h m` for `m ≠ m₀`),
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion₃_le_symm_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m)) := by
  have h1 := abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) (t.biUnion g) u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Symmetric `(1, 1, 2)` three-family indexed-union conditional-mutual-information bound for
a bounded-use edge circuit (`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (2 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion₃_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (2 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m)) := by
  have h1 := abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f) (t.biUnion g) u h c D hD
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric three-family indexed-union
conditional-mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`,
`properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion₃_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion₃_le_symm_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric three-family indexed-union
conditional-mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`,
`everyLine`):**
When at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k`, `g l`, or `h m` for
`m ≠ m₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion₃_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion₃_le_symm_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Symmetric factor-of-2 proper 2D rectangular-box three-family indexed-union
tripartite-information bound (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`), `g l`
(`l ∈ t`), and `h m` (`m ∈ u`) are supported in `R × S`, then
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hBS : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgS l hl i j hijl
  have hBR : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgR l hl i j hijl
  have h1 := abs_tripartiteInfo_biUnion_right_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) (t.biUnion g) u h S R hproperS hproperR hAS hAR hBS hBR hhS hhR
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) :=
    mul_nonneg (by norm_num)
      (mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (Real.log_natCast_nonneg q))
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Symmetric factor-of-2 three-anchor percolating complement-box three-family indexed-union
tripartite-information bound (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`, `everyLine`):**
If `k₀ ∈ s`, `l₀ ∈ t`, and `m₀ ∈ u` are percolating anchors for the three families (`f k₀`,
`g l₀`, `h m₀` each meet every row and every column with complements supported in `R × S`), then
with **zero** properness hypotheses on `S, R` and **zero** geometric hypotheses on satellite
regions,
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_le_two_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inr ⟨fun i => let ⟨j, hj⟩ := hrowf₀ i; ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩,
      fun i j hij => hSf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inr ⟨fun j => let ⟨i, hi⟩ := hcolf₀ j; ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩,
      fun i j hij => hRf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ t.biUnion g := by
    intro i
    rcases hrowg₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨l₀, hl₀, hj⟩⟩
  have hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ t.biUnion g := by
    intro j
    rcases hcolg₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨l₀, hl₀, hi⟩⟩
  have hSB : ∀ i j : Fin L, (i, j) ∉ t.biUnion g → j ∈ S := by
    intro i j hij
    exact hSg₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨l₀, hl₀, h0⟩))
  have hRB : ∀ i j : Fin L, (i, j) ∉ t.biUnion g → i ∈ R := by
    intro i j hij
    exact hRg₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨l₀, hl₀, h0⟩))
  have h1 := abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) (t.biUnion g) u h S R hAS hAR hrowB hcolB hSB hRB
    hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) :=
    mul_nonneg (by norm_num)
      (mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (Real.log_natCast_nonneg q))
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Three-family indexed-union tripartite-information bound for a bounded-use edge circuit
(`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (4 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (4 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have h1 := abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f) (t.biUnion g) u h c D hD
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 4 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Symmetric factor-of-2 joint dynamical-and-geometric three-family indexed-union
tripartite-information bound (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Symmetric factor-of-2 joint dynamical-and-geometric three-family indexed-union
tripartite-information bound (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`, `everyLine`):**
When `k₀ ∈ s`, `l₀ ∈ t`, and `m₀ ∈ u` are percolating anchors for the three families (with zero
properness hypotheses on `S, R` and zero geometric hypotheses on satellite regions), any
`D`-bounded-use edge circuit state `Ω` satisfies
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_biUnion₃_le_two_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀
      hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-! ### Three-Family Union Entropy, Union Mutual Information, Mixed-Regime Tripartite Information,
and Complementary-Cut / 4-Partition Indexed-Union Hierarchy -/

/-- **Proper 2D rectangular-box three-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`), `g l`
(`l ∈ t`), and `h m` (`m ∈ u`) are supported in `R × S`, then
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hABS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f ∪ t.biUnion g → j ∈ S := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hf | hg
    · rcases Finset.mem_biUnion.mp hf with ⟨k, hk, hijk⟩
      exact hfS k hk i j hijk
    · rcases Finset.mem_biUnion.mp hg with ⟨l, hl, hijl⟩
      exact hgS l hl i j hijl
  have hABR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f ∪ t.biUnion g → i ∈ R := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hf | hg
    · rcases Finset.mem_biUnion.mp hf with ⟨k, hk, hijk⟩
      exact hfR k hk i j hijk
    · rcases Finset.mem_biUnion.mp hg with ⟨l, hl, hijl⟩
      exact hgR l hl i j hijl
  have h1 := vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f ∪ t.biUnion g) u h S R hproperS hproperR hABS hABR hhS hhR
  have hbu : (boundary (s.biUnion f ∪ t.biUnion g) : ℝ) ≤
      boundary (s.biUnion f) + boundary (t.biUnion g) := by
    exact_mod_cast boundary_union_le (s.biUnion f) (t.biUnion g)
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Percolating complement-box three-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`, `everyLine`):**
If at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S`, then for *any* indexed families `s.biUnion f` and `t.biUnion g`
and *any* satellite regions `h m` (`m ≠ m₀`) (with zero geometric hypotheses on `f k`, `g l`,
or `h m` for `m ≠ m₀`),
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have h1 := vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f ∪ t.biUnion g) u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀
  have hbu : (boundary (s.biUnion f ∪ t.biUnion g) : ℝ) ≤
      boundary (s.biUnion f) + boundary (t.biUnion g) := by
    exact_mod_cast boundary_union_le (s.biUnion f) (t.biUnion g)
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Three-family indexed-union entropy bound for a bounded-use edge circuit
(`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (2 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (2 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have h1 := vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f ∪ t.biUnion g) u h c D hD
  have hbu : (boundary (s.biUnion f ∪ t.biUnion g) : ℝ) ≤
      boundary (s.biUnion f) + boundary (t.biUnion g) := by
    exact_mod_cast boundary_union_le (s.biUnion f) (t.biUnion g)
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric three-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Joint dynamical-and-geometric three-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`, `everyLine`):**
When at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k`, `g l`, or `h m` for
`m ≠ m₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`), `g l`
(`l ∈ t`), and `h m` (`m ∈ u`) are supported in `R × S`, then
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hBS : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgS l hl i j hijl
  have hBR : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgR l hl i j hijl
  have hCS : ∀ i j : Fin L, (i, j) ∈ u.biUnion h → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨m, hm, hijm⟩
    exact hhS m hm i j hijm
  have hCR : ∀ i j : Fin L, (i, j) ∈ u.biUnion h → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨m, hm, hijm⟩
    exact hhR m hm i j hijm
  have h1 := abs_mutualInfo_union_right_le_min_colSupport_rowSupport_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h) S R hproperS hproperR hAS hAR hBS hBR hCS hCR
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hbdryh : (boundary (u.biUnion h) : ℝ) ≤ ∑ m ∈ u, (boundary (h m) : ℝ) := by
    exact_mod_cast boundary_biUnion_le u h
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Two-anchor percolating complement-box three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`, `everyLine`, confirming Part 1 of the
Heartbeat #830 falsifier):**
If `s.biUnion f` has a percolating anchor `k₀ ∈ s` and `u.biUnion h` has a percolating anchor
`m₀ ∈ u` (`f k₀` and `h m₀` each meet every row and column with complements supported in `R × S`),
then with **zero** geometric hypotheses on the middle family `t.biUnion g` and **zero** properness
hypotheses on `S, R`,
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inr ⟨fun i => let ⟨j, hj⟩ := hrowf₀ i; ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩,
      fun i j hij => hSf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inr ⟨fun j => let ⟨i, hi⟩ := hcolf₀ j; ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩,
      fun i j hij => hRf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ u.biUnion h := by
    intro i
    rcases hrowh₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨m₀, hm₀, hj⟩⟩
  have hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ u.biUnion h := by
    intro j
    rcases hcolh₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨m₀, hm₀, hi⟩⟩
  have hSC : ∀ i j : Fin L, (i, j) ∉ u.biUnion h → j ∈ S := by
    intro i j hij
    exact hSh₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨m₀, hm₀, h0⟩))
  have hRC : ∀ i j : Fin L, (i, j) ∉ u.biUnion h → i ∈ R := by
    intro i j hij
    exact hRh₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨m₀, hm₀, h0⟩))
  have h1 := abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h) S R hAS hAR hrowC hcolC hSC hRC
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hbdryh : (boundary (u.biUnion h) : ℝ) ≤ ∑ m ∈ u, (boundary (h m) : ℝ) := by
    exact_mod_cast boundary_biUnion_le u h
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Mixed `properBox`-left / `everyLine`-right three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
When `s.biUnion f` is a bounded `properBox` family (`∀ k ∈ s, f k ⊆ R × S`) and `u.biUnion h` has a
percolating anchor `m₀ ∈ u`, then with **zero** geometric hypotheses on the middle family
`t.biUnion g`,
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rcases hproperS with ⟨j₀, hj₀⟩
  rcases hproperR with ⟨i₀, hi₀⟩
  have hAS₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inl ⟨fun i => ⟨j₀, fun h => hj₀ (hAS₀ i j₀ h)⟩, hAS₀⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inl ⟨fun j => ⟨i₀, fun h => hi₀ (hAR₀ i₀ j h)⟩, hAR₀⟩
  have hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ u.biUnion h := by
    intro i
    rcases hrowh₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨m₀, hm₀, hj⟩⟩
  have hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ u.biUnion h := by
    intro j
    rcases hcolh₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨m₀, hm₀, hi⟩⟩
  have hSC : ∀ i j : Fin L, (i, j) ∉ u.biUnion h → j ∈ S := by
    intro i j hij
    exact hSh₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨m₀, hm₀, h0⟩))
  have hRC : ∀ i j : Fin L, (i, j) ∉ u.biUnion h → i ∈ R := by
    intro i j hij
    exact hRh₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨m₀, hm₀, h0⟩))
  have h1 := abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h) S R hAS hAR hrowC hcolC hSC hRC
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hbdryh : (boundary (u.biUnion h) : ℝ) ≤ ∑ m ∈ u, (boundary (h m) : ℝ) := by
    exact_mod_cast boundary_biUnion_le u h
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Three-family union mutual-information bound for a bounded-use edge circuit
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (2 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (2 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have h1 := abs_mutualInfo_union_right_edge_circuit_le_add_boundary
    gs (s.biUnion f) (t.biUnion g) (u.biUnion h) c D hD
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hbdryh : (boundary (u.biUnion h) : ℝ) ≤ ∑ m ∈ u, (boundary (h m) : ℝ) := by
    exact_mod_cast boundary_biUnion_le u h
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Joint dynamical-and-geometric three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`, `everyLine`):**
When `k₀ ∈ s` is a percolating anchor for `s.biUnion f` and `m₀ ∈ u` is a percolating anchor for
`u.biUnion h` (with zero geometric hypotheses on the middle family `t.biUnion g`), any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Mixed `properBox`-left / `everyLine`-middle-and-right three-family tripartite-information bound
(`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`, confirming Part 2 of the Heartbeat #830 falsifier):**
Unlike three-family union mutual information `|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|` where
the middle family `t.biUnion g` is unconstrained under `m₀ ∈ u`, in tripartite information
`|I₃(F : G : H)|` the middle family `G = t.biUnion g` also appears inside `S_Ω(G)` and `S_Ω(F ∪ G)`
without `H = u.biUnion h`; when `s.biUnion f` is a bounded `properBox` family (`hproperS, hproperR,
hfS, hfR`) while both `t.biUnion g` (`l₀ ∈ t`) and `u.biUnion h` (`m₀ ∈ u`) have percolating anchors,
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rcases hproperS with ⟨j₀, hj₀⟩
  rcases hproperR with ⟨i₀, hi₀⟩
  have hAS₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inl ⟨fun i => ⟨j₀, fun h => hj₀ (hAS₀ i j₀ h)⟩, hAS₀⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inl ⟨fun j => ⟨i₀, fun h => hi₀ (hAR₀ i₀ j h)⟩, hAR₀⟩
  have hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ t.biUnion g := by
    intro i
    rcases hrowg₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨l₀, hl₀, hj⟩⟩
  have hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ t.biUnion g := by
    intro j
    rcases hcolg₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨l₀, hl₀, hi⟩⟩
  have hSB : ∀ i j : Fin L, (i, j) ∉ t.biUnion g → j ∈ S := by
    intro i j hij
    exact hSg₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨l₀, hl₀, h0⟩))
  have hRB : ∀ i j : Fin L, (i, j) ∉ t.biUnion g → i ∈ R := by
    intro i j hij
    exact hRg₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨l₀, hl₀, h0⟩))
  have h1 := abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) (t.biUnion g) u h S R hAS hAR hrowB hcolB hSB hRB
    hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) :=
    mul_nonneg (by norm_num)
      (mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (Real.log_natCast_nonneg q))
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric mixed `properBox`-left / `everyLine`-middle-and-right
three-family tripartite-information bound (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`):**
When `s.biUnion f` is supported in a proper box `R × S` while `t.biUnion g` (`l₀ ∈ t`) and
`u.biUnion h` (`m₀ ∈ u`) have percolating anchors, any `D`-bounded-use edge circuit state `Ω`
satisfies
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox_everyLine
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀
      hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Proper 2D rectangular-box complementary-cut indexed-union mutual-information bound
(`I_Ω(s.biUnion f : (s.biUnion f)ᶜ)`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) is supported
in `R × S`, then for every unit vector `Ω`,
`mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
  2 * (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem mutualInfo_biUnion_compl_right_le_two_min_colRow_log_sum_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f)]
  linarith [vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S R hproperS hproperR hfS hfR]

/-- **Percolating complement-box complementary-cut indexed-union mutual-information bound
(`I_Ω(s.biUnion f : (s.biUnion f)ᶜ)`, `everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), then
`mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
  2 * (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem mutualInfo_biUnion_compl_right_le_two_min_colRow_compl_log_sum_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f)]
  linarith [vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀]

/-- **Complementary-cut indexed-union mutual-information bound for a bounded-use edge circuit
(`I_Ω(s.biUnion f : (s.biUnion f)ᶜ)`):**
For any finite family `(f k)_{k ∈ s}` and a `D`-bounded-use edge circuit state `Ω`,
`mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
  (4 * D * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ ≤
      (4 * D * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [mutualInformation_compl_right _ hΩ (s.biUnion f)]
  linarith [vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary gs s f c D hD]

/-- **Joint dynamical-and-geometric complementary-cut indexed-union mutual-information bound
(`I_Ω(s.biUnion f : (s.biUnion f)ᶜ)`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) is supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary gs s f c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion_compl_right_le_two_min_colRow_log_sum_bdry_of_properBox
      _ hΩ s f S R hproperS hproperR hfS hfR

/-- **Joint dynamical-and-geometric complementary-cut indexed-union mutual-information bound
(`I_Ω(s.biUnion f : (s.biUnion f)ᶜ)`, `everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary gs s f c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion_compl_right_le_two_min_colRow_compl_log_sum_bdry_of_everyLine
      _ hΩ s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box complementary-cut indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | (s.biUnion f)ᶜ)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) is supported
in `R × S`, then for every unit vector `Ω`,
`|conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
  (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem abs_condEntropy_biUnion_compl_right_le_min_colRow_log_sum_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f))]
  exact vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S R hproperS hproperR hfS hfR

/-- **Percolating complement-box complementary-cut indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | (s.biUnion f)ᶜ)|`, `everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), then
`|conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
  (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem abs_condEntropy_biUnion_compl_right_le_min_colRow_compl_log_sum_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f))]
  exact vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Complementary-cut indexed-union conditional-entropy bound for a bounded-use edge circuit
(`|S_Ω(s.biUnion f | (s.biUnion f)ᶜ)|`):**
For any finite family `(f k)_{k ∈ s}` and a `D`-bounded-use edge circuit state `Ω`,
`|conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
  (2 * D * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ| ≤
      (2 * D * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalEntropy_compl_right _ hΩ (s.biUnion f), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg _ hΩ (s.biUnion f))]
  exact vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary gs s f c D hD

/-- **Joint dynamical-and-geometric complementary-cut indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | (s.biUnion f)ᶜ)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) is supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary gs s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_compl_right_le_min_colRow_log_sum_bdry_of_properBox
      _ hΩ s f S R hproperS hproperR hfS hfR

/-- **Joint dynamical-and-geometric complementary-cut indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | (s.biUnion f)ᶜ)|`, `everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary gs s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_compl_right_le_min_colRow_compl_log_sum_bdry_of_everyLine
      _ hΩ s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box 4-partition complementary-union two-family conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g)` supported in a proper box `R × S`,
pure-state 4-partition duality `I_Ω(F : G | (F ∪ G)ᶜ) = I_Ω(F : G)` eliminates the factor-of-2
conditioner penalty, yielding
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Two-anchor percolating complement-box 4-partition complementary-union two-family conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`,
`everyLine`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g)` with percolating anchors
`k₀ ∈ s` and `l₀ ∈ t` (with zero properness hypotheses on `S, R` and zero geometric hypotheses on
satellite members),
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **4-Partition complementary-union two-family conditional mutual-information bound for a
bounded-use edge circuit (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g)` and a `D`-bounded-use edge
circuit state `Ω`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (2 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (2 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD

/-- **Joint dynamical-and-geometric 4-partition complementary-union two-family conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`,
`properBox`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g)` supported in a proper box
`R × S` and any `D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox
      _ hΩ hdisj S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric 4-partition complementary-union two-family conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`,
`everyLine`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g)` with percolating anchors
`k₀ ∈ s` and `l₀ ∈ t` and any `D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ hdisj S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-! ### Narrow-Box Mixed `properBox`-Left / `everyLine`-Right 4-Partition CMI, Multi-Family
Complementary-Cut Bounds, and Three-Family 4-Partition Complementary-Union CMI Hierarchy -/

/-- **Joint dynamical-and-geometric mixed `properBox`-left / `everyLine`-right two-family
indexed-union mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g)|`):**
When `s.biUnion f` is a bounded `properBox` family (`∀ k ∈ s, f k ⊆ R × S` with `∃ j₀ ∉ S` and
`∃ i₀ ∉ R`) and `t.biUnion g` has a percolating anchor `l₀ ∈ t` (`(g l₀)ᶜ ⊆ R × S`), any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox_everyLine
      _ hΩ s f t g S R hproperS hproperR hfS hfR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Joint dynamical-and-geometric mixed `properBox`-left / `everyLine`-right three-family union
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
When `s.biUnion f` is a bounded `properBox` family (`∀ k ∈ s, f k ⊆ R × S` with `∃ j₀ ∉ S` and
`∃ i₀ ∉ R`) and `u.biUnion h` has a percolating anchor `m₀ ∈ u` (`(h m₀)ᶜ ⊆ R × S`, with zero
geometric hypotheses on the middle family `t.biUnion g`), any `D`-bounded-use edge circuit state
`Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary
      gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Narrow-box mixed `properBox`-left / `everyLine`-right 4-partition complementary-union
two-family conditional mutual-information bound (resolving the Heartbeat #831 falsifier):**
Whereas two disjoint `everyLine` anchors `f k₀` and `g l₀` sharing a single complement box `R × S`
force `(f k₀)ᶜ ∪ (g l₀)ᶜ = univ ⊆ R × S` (`R = S = univ`), a bounded `properBox` family
`s.biUnion f ⊆ R × S` and a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R × S` (equivalently
`(R × S)ᶜ = (Rᶜ × univ) ∪ (univ × Sᶜ) ⊆ g l₀`) are completely compatible with
`Disjoint (s.biUnion f) (t.biUnion g)` for strictly narrow boxes `R × S ⊂neq univ`
(`min(|S|, |R|) < L`), yielding
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g S R hproperS hproperR hfS hfR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Joint dynamical-and-geometric narrow-box mixed `properBox`-left / `everyLine`-right
4-partition complementary-union two-family conditional mutual-information bound:**
When `Disjoint (s.biUnion f) (t.biUnion g)`, `s.biUnion f` is a bounded `properBox` family in
`R × S`, and `l₀ ∈ t` is a percolating anchor with `(g l₀)ᶜ ⊆ R × S`, any `D`-bounded-use edge
circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
      _ hΩ hdisj S R hproperS hproperR hfS hfR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Proper 2D rectangular-box two-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g : (s.biUnion f ∪ t.biUnion g)ᶜ)`):**
If `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in `R × S`,
then for every unit vector `Ω`,
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  2 * (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g)]
  linarith [vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR]

/-- **Percolating complement-box two-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g : (s.biUnion f ∪ t.biUnion g)ᶜ)`, `everyLine`):**
If at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with `(g l₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `s.biUnion f` or on `g l` for `l ≠ l₀`),
then
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  2 * (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g)]
  linarith [vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀]

/-- **Two-family union complementary-cut mutual-information bound for a bounded-use edge circuit
(`I_Ω(s.biUnion f ∪ t.biUnion g : (s.biUnion f ∪ t.biUnion g)ᶜ)`):**
For any finite families `(f k)_{k ∈ s}` and `(g l)_{l ∈ t}` and a `D`-bounded-use edge circuit
state `Ω`,
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (4 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (4 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [mutualInformation_compl_right _ hΩ (s.biUnion f ∪ t.biUnion g)]
  linarith [vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
    gs s f t g c D hD]

/-- **Joint dynamical-and-geometric two-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g : (s.biUnion f ∪ t.biUnion g)ᶜ)`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in
`R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric two-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g : (s.biUnion f ∪ t.biUnion g)ᶜ)`, `everyLine`):**
When at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `s.biUnion f` or on `g l` for
`l ≠ l₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box two-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
If `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in `R × S`,
then for every unit vector `Ω`,
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f ∪ t.biUnion g))]
  exact vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Percolating complement-box two-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`, `everyLine`):**
If at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with `(g l₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `s.biUnion f` or on `g l` for `l ≠ l₀`),
then
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f ∪ t.biUnion g))]
  exact vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Two-family union complementary-cut conditional-entropy bound for a bounded-use edge circuit
(`|S_Ω(s.biUnion f ∪ t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
For any finite families `(f k)_{k ∈ s}` and `(g l)_{l ∈ t}` and a `D`-bounded-use edge circuit
state `Ω`,
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (2 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (2 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalEntropy_compl_right _ hΩ (s.biUnion f ∪ t.biUnion g), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg _ hΩ (s.biUnion f ∪ t.biUnion g))]
  exact vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
    gs s f t g c D hD

/-- **Joint dynamical-and-geometric two-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in
`R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric two-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`, `everyLine`):**
When at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `s.biUnion f` or on `g l` for
`l ≠ l₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box three-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h : (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)`):**
If `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`) are
supported in `R × S`, then for every unit vector `Ω`,
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
  2 * (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)]
  linarith [vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR]

/-- **Percolating complement-box three-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h : (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)`,
`everyLine`):**
If at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with `(h m₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `s.biUnion f`, `t.biUnion g`, or `h m` for
`m ≠ m₀`), then
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
  2 * (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)]
  linarith [vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀]

/-- **Three-family union complementary-cut mutual-information bound for a bounded-use edge circuit
(`I_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h : (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
  (4 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
      (4 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [mutualInformation_compl_right _ hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)]
  linarith [vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary
    gs s f t g u h c D hD]

/-- **Joint dynamical-and-geometric three-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h : (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)`,
`properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g u h c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Joint dynamical-and-geometric three-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h : (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)`,
`everyLine`):**
When at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `s.biUnion f`, `t.biUnion g`, or
`h m` for `m ≠ m₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g u h c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box three-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)|`):**
If `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`) are
supported in `R × S`, then for every unit vector `Ω`,
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h))]
  exact vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Percolating complement-box three-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)|`,
`everyLine`):**
If at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with `(h m₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `s.biUnion f`, `t.biUnion g`, or `h m` for
`m ≠ m₀`), then
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h))]
  exact vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Three-family union complementary-cut conditional-entropy bound for a bounded-use edge circuit
(`|S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)|`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
  (2 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
      (2 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalEntropy_compl_right _ hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg _ hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h))]
  exact vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary
    gs s f t g u h c D hD

/-- **Joint dynamical-and-geometric three-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)|`,
`properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Joint dynamical-and-geometric three-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)|`,
`everyLine`):**
When at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `s.biUnion f`, `t.biUnion g`, or
`h m` for `m ≠ m₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box three-family 4-partition complementary-union conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h |
(s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` supported in a
proper box `R × S`, pure-state 4-partition duality eliminates the factor-of-2 conditioner penalty,
yielding
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Two-anchor percolating complement-box three-family 4-partition complementary-union
conditional mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h |
(s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`, `everyLine`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` with percolating
anchors `k₀ ∈ s` and `m₀ ∈ u` (and zero geometric hypotheses on the middle family `t.biUnion g`),
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g u h S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Narrow-box mixed `properBox`-left / `everyLine`-right three-family 4-partition
complementary-union conditional mutual-information bound:**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)`, `s.biUnion f` is a bounded `properBox`
family in `R × S`, and `m₀ ∈ u` is a percolating anchor with `(h m₀)ᶜ ⊆ R × S` (with zero
geometric hypotheses on the middle family `t.biUnion g`, compatible with strictly narrow boxes
`R × S ⊂neq univ`),
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g u h S R hproperS hproperR hfS hfR hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Three-family 4-partition complementary-union conditional mutual-information bound for a
bounded-use edge circuit:**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and a
`D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (2 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (2 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD

/-- **Joint dynamical-and-geometric three-family 4-partition complementary-union conditional
mutual-information bound (`properBox`):**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and all three families are supported in
a proper box `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
      gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox
      _ hΩ hdisj S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Joint dynamical-and-geometric three-family 4-partition complementary-union conditional
mutual-information bound (`everyLine`):**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` with percolating anchors `k₀ ∈ s` and
`m₀ ∈ u` (and zero geometric hypotheses on `t.biUnion g`), any `D`-bounded-use edge circuit state
`Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
      gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ hdisj S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Joint dynamical-and-geometric narrow-box mixed `properBox`-left / `everyLine`-right
three-family 4-partition complementary-union conditional mutual-information bound:**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)`, `s.biUnion f` is a bounded `properBox`
family in `R × S`, and `m₀ ∈ u` is a percolating anchor with `(h m₀)ᶜ ⊆ R × S` (and zero geometric
hypotheses on `t.biUnion g`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
      gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
      _ hΩ hdisj S R hproperS hproperR hfS hfR hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀


/-! ## Tests and controls (Circuit & Multi-Family Hierarchy) -/

-- Strict narrow-box mixed `properBox`-left / `everyLine`-right 4-partition CMI witness at `L = 2`:
-- `S = R = {0}` has `min |S| |R| = 1 < 2`, `f 0 = {(0, 0)} ⊆ R × S`, and
-- `g 0 = {(0, 1), (1, 0), (1, 1)}` meets every row and column with `(g 0)ᶜ = {(0, 0)} ⊆ R × S`.
example :
    |conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion
            (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)))))ᶜ| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        (∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
          ∑ _ ∈ ({0} : Finset (Fin 1)),
            boundary ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))) :=
  abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
    bellGridState bellGridState_norm (by decide) ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide) (l₀ := 0) (by decide)
    (by decide) (by decide) (by decide) (by decide)


#check vonNeumannEntropy_union_edge_circuit_le_add_boundary
#check vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary
#check vonNeumannEntropy_union₃_edge_circuit_le_add_boundary
#check mutualInfo_compl_right_edge_circuit_le_boundary
#check abs_condEntropy_compl_right_edge_circuit_le_boundary
#check neg_conditionalEntropy_edge_circuit_le_boundary
#check abs_conditionalEntropy_edge_circuit_le_add_boundary
#check mutualInformation_edge_circuit_le_add_boundary
#check abs_mutualInformation_edge_circuit_le_add_boundary
#check abs_condMutualInfo_compl_union_edge_circuit_le_add_boundary
#check abs_condMutualInfo_edge_circuit_le_boundary
#check abs_tripartiteInfo_edge_circuit_le_add_boundary
#check vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy
#check abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_mutualInfo_union_right_edge_circuit_le_add_boundary
#check mutualInfo_compl_right_edge_circuit_le_two_min_depth_dichotomy
#check abs_condEntropy_compl_right_edge_circuit_le_min_depth_dichotomy
#check neg_conditionalEntropy_edge_circuit_le_min_depth_dichotomy
#check mutualInformation_edge_circuit_le_min_depth_dichotomy
#check mutualInformation_edge_circuit_le_add_min_depth_dichotomy
#check condMutualInfo_compl_union_edge_circuit_le_add_min_depth_dichotomy
#check vonNeumannEntropy_union_edge_circuit_le_min_depth_properBox
#check abs_conditionalEntropy_edge_circuit_le_min_depth_properBox
#check abs_mutualInformation_edge_circuit_le_min_depth_properBox
#check vonNeumannEntropy_union₃_edge_circuit_le_min_depth_properBox
#check abs_mutualInfo_union_right_edge_circuit_le_min_depth_properBox
#check abs_condMutualInfo_edge_circuit_le_symm_min_depth_properBox
#check abs_tripartiteInfo_edge_circuit_le_two_min_depth_properBox
#check vonNeumannEntropy_union_edge_circuit_le_min_depth_everyLine
#check abs_conditionalEntropy_edge_circuit_le_min_depth_everyLine
#check abs_mutualInformation_edge_circuit_le_min_depth_everyLine
#check vonNeumannEntropy_union₃_edge_circuit_le_min_depth_everyLine
#check abs_mutualInfo_union_right_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_edge_circuit_le_symm_min_depth_everyLine
#check abs_tripartiteInfo_edge_circuit_le_two_min_depth_everyLine
#check vonNeumannEntropy_biUnion_le_colSupport_mul_log_sum_bdry_of_properColStrip
#check vonNeumannEntropy_biUnion_le_rowSupport_mul_log_sum_bdry_of_properRowStrip
#check vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
#check vonNeumannEntropy_biUnion_le_colSupport_compl_log_sum_bdry_of_everyRow
#check vonNeumannEntropy_biUnion_le_rowSupport_compl_log_sum_bdry_of_everyCol
#check vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
#check vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
#check vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
#check vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary
#check abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox
#check abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary
#check abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox
#check abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary
#check abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox
#check abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
#check abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary
#check vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
#check vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
#check vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_properBox
#check vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_everyLine
#check abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_properBox
#check abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_everyLine
#check abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_properBox
#check abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_properBox
#check abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_everyLine
#check abs_tripartiteInfo_biUnion_right_le_two_min_colRow_log_bdry_of_properBox
#check abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
#check abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
#check abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_properBox
#check abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_everyLine
#check vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
#check vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_properBox
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
#check abs_condEntropy_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
#check abs_condEntropy_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condEntropy_biUnion_biUnion_edge_circuit_le_add_sum_boundary
#check abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_properBox
#check abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
#check abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
#check abs_mutualInfo_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox_everyLine
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_biUnion₃_le_symm_min_colRow_log_bdry_of_properBox
#check abs_condMutualInfo_biUnion₃_le_symm_min_colRow_compl_log_bdry_of_everyLine
#check abs_condMutualInfo_biUnion₃_edge_circuit_le_add_sum_boundary
#check abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_properBox
#check abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_everyLine
#check abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox
#check abs_tripartiteInfo_biUnion₃_le_two_min_colRow_compl_log_bdry_of_everyLine
#check abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary
#check abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox
#check abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_everyLine
#check vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
#check vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
#check vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary
#check vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_properBox
#check vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
#check abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox
#check abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine
#check abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary
#check abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox
#check abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_everyLine
#check abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox_everyLine
#check abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox_everyLine
#check mutualInfo_biUnion_compl_right_le_two_min_colRow_log_sum_bdry_of_properBox
#check mutualInfo_biUnion_compl_right_le_two_min_colRow_compl_log_sum_bdry_of_everyLine
#check mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary
#check mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
#check mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
#check abs_condEntropy_biUnion_compl_right_le_min_colRow_log_sum_bdry_of_properBox
#check abs_condEntropy_biUnion_compl_right_le_min_colRow_compl_log_sum_bdry_of_everyLine
#check abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary
#check abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_properBox
#check abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox
#check abs_condMutualInfo_biUnion_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary
#check abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox
#check abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_everyLine
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox_everyLine
#check abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox_everyLine
#check abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
#check abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox_everyLine
#check mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_log_bdry_of_properBox
#check mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
#check mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
#check mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
#check mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
#check abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_log_bdry_of_properBox
#check abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
#check abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_properBox
#check abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
#check mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_log_bdry_of_properBox
#check mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
#check mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
#check mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_properBox
#check mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_everyLine
#check abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_log_bdry_of_properBox
#check abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
#check abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_properBox
#check abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox
#check abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
#check abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
#check abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox
#check abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox_everyLine

assert_pure_kernel vonNeumannEntropy_union_edge_circuit_le_add_boundary
assert_pure_kernel vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary
assert_pure_kernel vonNeumannEntropy_union₃_edge_circuit_le_add_boundary
assert_pure_kernel mutualInfo_compl_right_edge_circuit_le_boundary
assert_pure_kernel abs_condEntropy_compl_right_edge_circuit_le_boundary
assert_pure_kernel neg_conditionalEntropy_edge_circuit_le_boundary
assert_pure_kernel abs_conditionalEntropy_edge_circuit_le_add_boundary
assert_pure_kernel mutualInformation_edge_circuit_le_add_boundary
assert_pure_kernel abs_mutualInformation_edge_circuit_le_add_boundary
assert_pure_kernel abs_condMutualInfo_compl_union_edge_circuit_le_add_boundary
assert_pure_kernel abs_condMutualInfo_edge_circuit_le_boundary
assert_pure_kernel abs_tripartiteInfo_edge_circuit_le_add_boundary
assert_pure_kernel vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy
assert_pure_kernel abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_mutualInfo_union_right_edge_circuit_le_add_boundary
assert_pure_kernel mutualInfo_compl_right_edge_circuit_le_two_min_depth_dichotomy
assert_pure_kernel abs_condEntropy_compl_right_edge_circuit_le_min_depth_dichotomy
assert_pure_kernel neg_conditionalEntropy_edge_circuit_le_min_depth_dichotomy
assert_pure_kernel mutualInformation_edge_circuit_le_min_depth_dichotomy
assert_pure_kernel mutualInformation_edge_circuit_le_add_min_depth_dichotomy
assert_pure_kernel condMutualInfo_compl_union_edge_circuit_le_add_min_depth_dichotomy
assert_pure_kernel vonNeumannEntropy_union_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_conditionalEntropy_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInformation_edge_circuit_le_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_union₃_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInfo_union_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condMutualInfo_edge_circuit_le_symm_min_depth_properBox
assert_pure_kernel abs_tripartiteInfo_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_union_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_conditionalEntropy_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInformation_edge_circuit_le_min_depth_everyLine
assert_pure_kernel vonNeumannEntropy_union₃_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInfo_union_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_edge_circuit_le_symm_min_depth_everyLine
assert_pure_kernel abs_tripartiteInfo_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel vonNeumannEntropy_biUnion_le_colSupport_mul_log_sum_bdry_of_properColStrip
assert_pure_kernel vonNeumannEntropy_biUnion_le_rowSupport_mul_log_sum_bdry_of_properRowStrip
assert_pure_kernel vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_biUnion_le_colSupport_compl_log_sum_bdry_of_everyRow
assert_pure_kernel vonNeumannEntropy_biUnion_le_rowSupport_compl_log_sum_bdry_of_everyCol
assert_pure_kernel vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary
assert_pure_kernel vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
assert_pure_kernel vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion_right_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condEntropy_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condEntropy_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condEntropy_biUnion_biUnion_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion₃_le_symm_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condMutualInfo_biUnion₃_le_symm_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion₃_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_properBox
assert_pure_kernel abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_tripartiteInfo_biUnion₃_le_two_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_compl_right_le_two_min_colRow_log_sum_bdry_of_properBox
assert_pure_kernel mutualInfo_biUnion_compl_right_le_two_min_colRow_compl_log_sum_bdry_of_everyLine
assert_pure_kernel mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary
assert_pure_kernel mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel abs_condEntropy_biUnion_compl_right_le_min_colRow_log_sum_bdry_of_properBox
assert_pure_kernel abs_condEntropy_biUnion_compl_right_le_min_colRow_compl_log_sum_bdry_of_everyLine
assert_pure_kernel abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary
assert_pure_kernel abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox_everyLine
end PhysProof.GridAreaLaw
