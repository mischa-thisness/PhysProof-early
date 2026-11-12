import PhysProof.Targets.GridIsoperimetry.PerturbationStability

/-!
# Grid Isoperimetry — Binary Lattice-Absorption Sharpening & Perturbation Controls

Continuation of the perturbation arm (`Core` -> `PerturbationStability` ->
`AbsorptionAndTests`), elaborating in parallel with `CircuitAndFamilies` and
`SeparateBoxUnions`:
- Binary symmetric-difference, relative-complement, intersection, and union
  perturbation stability (Sections 49–50).
- Sharp lattice-absorption cardinality, `properBox₂` / `properBox₃` / `properBox₄`,
  CMI, and tripartite-information bounds (Sections 51–52).
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

variable {L : ℕ}

/-! ## Section 49: Binary symmetric-difference & relative-complement perturbation stability -/

/-- **Generic singleton-entropy combinator for single-slot `vonNeumannEntropy` perturbation:**
Given an upper bound `∑ x ∈ A ∆ A', S_Ω({x}) ≤ EA`,
`|S_Ω(A) - S_Ω(A')| ≤ EA`. -/
theorem abs_vonNeumannEntropy_sub_le_of_sum_singleton_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' : Finset (Vertex L)) (EA : ℝ)
    (hA : ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} ≤ EA) :
    |vonNeumannEntropy Ω A - vonNeumannEntropy Ω A'| ≤ EA :=
  (abs_vonNeumannEntropy_sub_le_sum_singleton Ω hΩ A A').trans hA

/-- **Generic cardinality combinator for single-slot `vonNeumannEntropy` perturbation:**
Given `((A ∆ A').card : ℝ) ≤ CA`,
`|S_Ω(A) - S_Ω(A')| ≤ CA * log q`. -/
theorem abs_vonNeumannEntropy_sub_le_of_card_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' : Finset (Vertex L)) (CA : ℝ)
    (hA : ((symmDiff A A').card : ℝ) ≤ CA) :
    |vonNeumannEntropy Ω A - vonNeumannEntropy Ω A'| ≤ CA * Real.log q :=
  (abs_vonNeumannEntropy_sub_le_card_symmDiff Ω hΩ A A').trans
    (mul_le_mul_of_nonneg_right hA (Real.log_natCast_nonneg q))

/-- **Singleton-entropy union subadditivity:**
Because `S_Ω({x}) ≥ 0` on the overlap `A ∩ B`,
`∑ x ∈ A ∪ B, S_Ω({x}) ≤ (∑ x ∈ A, S_Ω({x})) + ∑ x ∈ B, S_Ω({x})`. -/
theorem sum_singleton_vonNeumannEntropy_union_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    ∑ x ∈ A ∪ B, vonNeumannEntropy Ω {x} ≤
      (∑ x ∈ A, vonNeumannEntropy Ω {x}) + ∑ x ∈ B, vonNeumannEntropy Ω {x} := by
  classical
  have hsplit := Finset.sum_union_inter (s₁ := A) (s₂ := B)
    (f := fun x => vonNeumannEntropy Ω {x})
  have hnonneg : 0 ≤ ∑ x ∈ A ∩ B, vonNeumannEntropy Ω {x} :=
    Finset.sum_nonneg (fun x _ => vonNeumannEntropy_nonneg Ω hΩ ({x} : Finset (Vertex L)))
  linarith

/-- **Fourfold symmetric-difference exchange identity for finite sets:**
`(A ∆ B) ∆ (A' ∆ B') = (A ∆ A') ∆ (B ∆ B')`. -/
theorem symmDiff_symmDiff_eq_symmDiff_symmDiff
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    symmDiff (symmDiff A B) (symmDiff A' B') =
      symmDiff (symmDiff A A') (symmDiff B B') := by
  ext x
  simp only [Finset.mem_symmDiff]
  tauto

/-- **Symmetric difference of binary symmetric differences is contained in the union of slotwise
symmetric differences:**
`(A ∆ B) ∆ (A' ∆ B') ⊆ (A ∆ A') ∪ (B ∆ B')`. -/
theorem symmDiff_symmDiff_subset_union
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    symmDiff (symmDiff A B) (symmDiff A' B') ⊆
      symmDiff A A' ∪ symmDiff B B' := by
  intro x hx
  simp only [Finset.mem_symmDiff, Finset.mem_union] at hx ⊢
  tauto

/-- **Cardinality subadditivity for binary symmetric-difference perturbations:**
`|(A ∆ B) ∆ (A' ∆ B')| ≤ |A ∆ A'| + |B ∆ B'|`. -/
theorem card_symmDiff_symmDiff_le
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    (symmDiff (symmDiff A B) (symmDiff A' B')).card ≤
      (symmDiff A A').card + (symmDiff B B').card :=
  (Finset.card_le_card (symmDiff_symmDiff_subset_union A A' B B')).trans
    (Finset.card_union_le _ _)

/-- **Real-cast cardinality subadditivity for binary symmetric-difference perturbations:**
`(((A ∆ B) ∆ (A' ∆ B')).card : ℝ) ≤ ((A ∆ A').card : ℝ) + ((B ∆ B').card : ℝ)`. -/
theorem card_symmDiff_symmDiff_le_real
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    ((symmDiff (symmDiff A B) (symmDiff A' B')).card : ℝ) ≤
      ((symmDiff A A').card : ℝ) + ((symmDiff B B').card : ℝ) := by
  exact_mod_cast card_symmDiff_symmDiff_le A A' B B'

/-- **Singleton-entropy subadditivity for binary symmetric-difference perturbations:**
`∑ x ∈ (A ∆ B) ∆ (A' ∆ B'), S_Ω({x}) ≤
  (∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem sum_singleton_symmDiff_symmDiff_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    ∑ x ∈ symmDiff (symmDiff A B) (symmDiff A' B'), vonNeumannEntropy Ω {x} ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
  (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ
    (symmDiff_symmDiff_subset_union A A' B B')).trans
    (sum_singleton_vonNeumannEntropy_union_le Ω hΩ (symmDiff A A') (symmDiff B B'))

/-- **Direct symmetric-difference cardinality-to-boundary bridge for `symmDiff` under
`properBox₂`:**
When `A ∆ A' ⊆ R₁ × S₁` and `B ∆ B' ⊆ R₂ × S₂` on proper boxes,
`|(A ∆ B) ∆ (A' ∆ B')| ≤
  min(|S₁|, |R₁|) * boundary (A ∆ A') + min(|S₂|, |R₂|) * boundary (B ∆ B')`. -/
theorem card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    ((symmDiff (symmDiff A B) (symmDiff A' B')).card : ℝ) ≤
      min (S₁.card : ℝ) (R₁.card : ℝ) * boundary (symmDiff A A') +
        min (S₂.card : ℝ) (R₂.card : ℝ) * boundary (symmDiff B B') :=
  (card_symmDiff_symmDiff_le_real A A' B B').trans (add_le_add
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff A A') S₁ R₁ hproperS₁ hproperR₁ hAS₁ hAR₁)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff B B') S₂ R₂ hproperS₂ hproperR₂ hBS₂ hBR₂))

/-- **Symmetric difference of relative complements (`sdiff`) is contained in the union of slotwise
symmetric differences:**
`(A \ B) ∆ (A' \ B') ⊆ (A ∆ A') ∪ (B ∆ B')`. -/
theorem symmDiff_sdiff_subset_union
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    symmDiff (A \ B) (A' \ B') ⊆
      symmDiff A A' ∪ symmDiff B B' := by
  intro x hx
  simp only [Finset.mem_symmDiff, Finset.mem_sdiff, Finset.mem_union] at hx ⊢
  tauto

/-- **Cardinality subadditivity for relative-complement (`sdiff`) perturbations:**
`|(A \ B) ∆ (A' \ B')| ≤ |A ∆ A'| + |B ∆ B'|`. -/
theorem card_symmDiff_sdiff_le
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    (symmDiff (A \ B) (A' \ B')).card ≤
      (symmDiff A A').card + (symmDiff B B').card :=
  (Finset.card_le_card (symmDiff_sdiff_subset_union A A' B B')).trans
    (Finset.card_union_le _ _)

/-- **Real-cast cardinality subadditivity for relative-complement (`sdiff`) perturbations:**
`(((A \ B) ∆ (A' \ B')).card : ℝ) ≤ ((A ∆ A').card : ℝ) + ((B ∆ B').card : ℝ)`. -/
theorem card_symmDiff_sdiff_le_real
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    ((symmDiff (A \ B) (A' \ B')).card : ℝ) ≤
      ((symmDiff A A').card : ℝ) + ((symmDiff B B').card : ℝ) := by
  exact_mod_cast card_symmDiff_sdiff_le A A' B B'

/-- **Singleton-entropy subadditivity for relative-complement (`sdiff`) perturbations:**
`∑ x ∈ (A \ B) ∆ (A' \ B'), S_Ω({x}) ≤
  (∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem sum_singleton_symmDiff_sdiff_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    ∑ x ∈ symmDiff (A \ B) (A' \ B'), vonNeumannEntropy Ω {x} ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
  (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ
    (symmDiff_sdiff_subset_union A A' B B')).trans
    (sum_singleton_vonNeumannEntropy_union_le Ω hΩ (symmDiff A A') (symmDiff B B'))

/-- **Direct symmetric-difference cardinality-to-boundary bridge for `sdiff` under
`properBox₂`:**
When `A ∆ A' ⊆ R₁ × S₁` and `B ∆ B' ⊆ R₂ × S₂` on proper boxes,
`|(A \ B) ∆ (A' \ B')| ≤
  min(|S₁|, |R₁|) * boundary (A ∆ A') + min(|S₂|, |R₂|) * boundary (B ∆ B')`. -/
theorem card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    ((symmDiff (A \ B) (A' \ B')).card : ℝ) ≤
      min (S₁.card : ℝ) (R₁.card : ℝ) * boundary (symmDiff A A') +
        min (S₂.card : ℝ) (R₂.card : ℝ) * boundary (symmDiff B B') :=
  (card_symmDiff_sdiff_le_real A A' B B').trans (add_le_add
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff A A') S₁ R₁ hproperS₁ hproperR₁ hAS₁ hAR₁)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff B B') S₂ R₂ hproperS₂ hproperR₂ hBS₂ hBR₂))

/-- **Singleton-entropy perturbation bound for `vonNeumannEntropy` on binary `symmDiff`:**
`|S_Ω(A ∆ B) - S_Ω(A' ∆ B')| ≤ (∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem abs_vonNeumannEntropy_symmDiff_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |vonNeumannEntropy Ω (symmDiff A B) - vonNeumannEntropy Ω (symmDiff A' B')| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
  abs_vonNeumannEntropy_sub_le_of_sum_singleton_le Ω hΩ (symmDiff A B) (symmDiff A' B') _
    (sum_singleton_symmDiff_symmDiff_le Ω hΩ A A' B B')

/-- **Cardinality perturbation bound for `vonNeumannEntropy` on binary `symmDiff`:**
`|S_Ω(A ∆ B) - S_Ω(A' ∆ B')| ≤ (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_vonNeumannEntropy_symmDiff_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |vonNeumannEntropy Ω (symmDiff A B) - vonNeumannEntropy Ω (symmDiff A' B')| ≤
      (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q :=
  abs_vonNeumannEntropy_sub_le_of_card_le Ω hΩ (symmDiff A B) (symmDiff A' B') _
    (card_symmDiff_symmDiff_le_real A A' B B')

set_option linter.style.longLine false in
/-- **Separate-box `properBox₂` bound on binary `symmDiff` `vonNeumannEntropy` perturbation:**
`|S_Ω(A ∆ B) - S_Ω(A' ∆ B')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_vonNeumannEntropy_symmDiff_sub_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |vonNeumannEntropy Ω (symmDiff A B) - vonNeumannEntropy Ω (symmDiff A' B')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have h0 := abs_vonNeumannEntropy_sub_le_of_card_le Ω hΩ (symmDiff A B) (symmDiff A' B') _
    (card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
  linarith

/-- **Singleton-entropy perturbation bound for `vonNeumannEntropy` on relative complement
(`sdiff`):**
`|S_Ω(A \ B) - S_Ω(A' \ B')| ≤ (∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem abs_vonNeumannEntropy_sdiff_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |vonNeumannEntropy Ω (A \ B) - vonNeumannEntropy Ω (A' \ B')| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
  abs_vonNeumannEntropy_sub_le_of_sum_singleton_le Ω hΩ (A \ B) (A' \ B') _
    (sum_singleton_symmDiff_sdiff_le Ω hΩ A A' B B')

/-- **Cardinality perturbation bound for `vonNeumannEntropy` on relative complement (`sdiff`):**
`|S_Ω(A \ B) - S_Ω(A' \ B')| ≤ (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_vonNeumannEntropy_sdiff_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |vonNeumannEntropy Ω (A \ B) - vonNeumannEntropy Ω (A' \ B')| ≤
      (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q :=
  abs_vonNeumannEntropy_sub_le_of_card_le Ω hΩ (A \ B) (A' \ B') _
    (card_symmDiff_sdiff_le_real A A' B B')

set_option linter.style.longLine false in
/-- **Separate-box `properBox₂` bound on relative-complement (`sdiff`) `vonNeumannEntropy`
perturbation:**
`|S_Ω(A \ B) - S_Ω(A' \ B')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_vonNeumannEntropy_sdiff_sub_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |vonNeumannEntropy Ω (A \ B) - vonNeumannEntropy Ω (A' \ B')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have h0 := abs_vonNeumannEntropy_sub_le_of_card_le Ω hΩ (A \ B) (A' \ B') _
    (card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
  linarith

/-- **Singleton-entropy perturbation bound for `conditionalEntropy` with `symmDiff` subject:**
`|S_Ω(A ∆ B | C) - S_Ω(A' ∆ B' | C')| ≤
  (∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) + 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_conditionalEntropy_symmDiff_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalEntropy Ω (symmDiff A B) C - conditionalEntropy Ω (symmDiff A' B') C'| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} :=
  abs_conditionalEntropy_both_sub_le_of_sum_singleton_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' _ _
    (sum_singleton_symmDiff_symmDiff_le Ω hΩ A A' B B') le_rfl

/-- **Cardinality perturbation bound for `conditionalEntropy` with `symmDiff` subject:**
`|S_Ω(A ∆ B | C) - S_Ω(A' ∆ B' | C')| ≤ (|A ∆ A'| + |B ∆ B'| + 2 * |C ∆ C'|) * log q`. -/
theorem abs_conditionalEntropy_symmDiff_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalEntropy Ω (symmDiff A B) C - conditionalEntropy Ω (symmDiff A' B') C'| ≤
      (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        2 * (symmDiff C C').card) * Real.log q :=
  abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' _ _
    (card_symmDiff_symmDiff_le_real A A' B B') le_rfl

set_option linter.style.longLine false in
/-- **Separate-box `properBox₃` bound on `conditionalEntropy` with `symmDiff` subject:**
`|S_Ω(A ∆ B | C) - S_Ω(A' ∆ B' | C')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_conditionalEntropy_symmDiff_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |conditionalEntropy Ω (symmDiff A B) C - conditionalEntropy Ω (symmDiff A' B') C'| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' _ _
    (card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
  linarith

/-- **Singleton-entropy perturbation bound for `conditionalEntropy` with `sdiff` subject:**
`|S_Ω(A \ B | C) - S_Ω(A' \ B' | C')| ≤
  (∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) + 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_conditionalEntropy_sdiff_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalEntropy Ω (A \ B) C - conditionalEntropy Ω (A' \ B') C'| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} :=
  abs_conditionalEntropy_both_sub_le_of_sum_singleton_le Ω hΩ
    (A \ B) (A' \ B') C C' _ _
    (sum_singleton_symmDiff_sdiff_le Ω hΩ A A' B B') le_rfl

/-- **Cardinality perturbation bound for `conditionalEntropy` with `sdiff` subject:**
`|S_Ω(A \ B | C) - S_Ω(A' \ B' | C')| ≤ (|A ∆ A'| + |B ∆ B'| + 2 * |C ∆ C'|) * log q`. -/
theorem abs_conditionalEntropy_sdiff_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalEntropy Ω (A \ B) C - conditionalEntropy Ω (A' \ B') C'| ≤
      (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        2 * (symmDiff C C').card) * Real.log q :=
  abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (A \ B) (A' \ B') C C' _ _
    (card_symmDiff_sdiff_le_real A A' B B') le_rfl

set_option linter.style.longLine false in
/-- **Separate-box `properBox₃` bound on `conditionalEntropy` with `sdiff` subject:**
`|S_Ω(A \ B | C) - S_Ω(A' \ B' | C')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_conditionalEntropy_sdiff_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |conditionalEntropy Ω (A \ B) C - conditionalEntropy Ω (A' \ B') C'| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (A \ B) (A' \ B') C C' _ _
    (card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
  linarith

/-- **Singleton-entropy perturbation bound for `mutualInformation` with `symmDiff` left slot:**
`|I_Ω(A ∆ B : C) - I_Ω(A' ∆ B' : C')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) + ∑ x ∈ C ∆ C', S_Ω({x}))`. -/
theorem abs_mutualInformation_symmDiff_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |mutualInformation Ω (symmDiff A B) C - mutualInformation Ω (symmDiff A' B') C'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) :=
  abs_mutualInformation_both_sub_le_of_sum_singleton_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' _ _
    (sum_singleton_symmDiff_symmDiff_le Ω hΩ A A' B B') le_rfl

/-- **Cardinality perturbation bound for `mutualInformation` with `symmDiff` left slot:**
`|I_Ω(A ∆ B : C) - I_Ω(A' ∆ B' : C')| ≤ 2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) * log q`. -/
theorem abs_mutualInformation_symmDiff_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |mutualInformation Ω (symmDiff A B) C - mutualInformation Ω (symmDiff A' B') C'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card) * Real.log q :=
  abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' _ _
    (card_symmDiff_symmDiff_le_real A A' B B') le_rfl

set_option linter.style.longLine false in
/-- **Separate-box `properBox₃` bound on `mutualInformation` with `symmDiff` left slot:**
`|I_Ω(A ∆ B : C) - I_Ω(A' ∆ B' : C')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_mutualInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |mutualInformation Ω (symmDiff A B) C - mutualInformation Ω (symmDiff A' B') C'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' _ _
    (card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
  linarith

/-- **Singleton-entropy perturbation bound for `mutualInformation` with `sdiff` left slot:**
`|I_Ω(A \ B : C) - I_Ω(A' \ B' : C')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) + ∑ x ∈ C ∆ C', S_Ω({x}))`. -/
theorem abs_mutualInformation_sdiff_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |mutualInformation Ω (A \ B) C - mutualInformation Ω (A' \ B') C'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) :=
  abs_mutualInformation_both_sub_le_of_sum_singleton_le Ω hΩ
    (A \ B) (A' \ B') C C' _ _
    (sum_singleton_symmDiff_sdiff_le Ω hΩ A A' B B') le_rfl

/-- **Cardinality perturbation bound for `mutualInformation` with `sdiff` left slot:**
`|I_Ω(A \ B : C) - I_Ω(A' \ B' : C')| ≤ 2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) * log q`. -/
theorem abs_mutualInformation_sdiff_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |mutualInformation Ω (A \ B) C - mutualInformation Ω (A' \ B') C'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card) * Real.log q :=
  abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (A \ B) (A' \ B') C C' _ _
    (card_symmDiff_sdiff_le_real A A' B B') le_rfl

set_option linter.style.longLine false in
/-- **Separate-box `properBox₃` bound on `mutualInformation` with `sdiff` left slot:**
`|I_Ω(A \ B : C) - I_Ω(A' \ B' : C')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_mutualInformation_sdiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |mutualInformation Ω (A \ B) C - mutualInformation Ω (A' \ B') C'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (A \ B) (A' \ B') C C' _ _
    (card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
  linarith

/-- **Joint (`symmDiff` subject, `sdiff` conditioner) singleton-entropy perturbation bound for
`conditionalEntropy`:**
Combining the asymmetric `(1, 2)` slot weights of `conditionalEntropy` across `A ∆ B` and `A \ B`
for a single perturbed pair `(A, B) → (A', B')` gives weight `1 + 2 = 3`:
`|S_Ω(A ∆ B | A \ B) - S_Ω(A' ∆ B' | A' \ B')| ≤
  3 * ((∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x}))`. -/
theorem abs_conditionalEntropy_symmDiff_sdiff_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω (symmDiff A B) (A \ B) -
        conditionalEntropy Ω (symmDiff A' B') (A' \ B')| ≤
      3 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) := by
  have h0 := abs_conditionalEntropy_both_sub_le_of_sum_singleton_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') (A \ B) (A' \ B') _ _
    (sum_singleton_symmDiff_symmDiff_le Ω hΩ A A' B B')
    (sum_singleton_symmDiff_sdiff_le Ω hΩ A A' B B')
  linarith

/-- **Joint (`symmDiff` subject, `sdiff` conditioner) cardinality perturbation bound for
`conditionalEntropy`:**
`|S_Ω(A ∆ B | A \ B) - S_Ω(A' ∆ B' | A' \ B')| ≤ 3 * (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_conditionalEntropy_symmDiff_sdiff_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω (symmDiff A B) (A \ B) -
        conditionalEntropy Ω (symmDiff A' B') (A' \ B')| ≤
      3 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q := by
  have h0 := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') (A \ B) (A' \ B') _ _
    (card_symmDiff_symmDiff_le_real A A' B B')
    (card_symmDiff_sdiff_le_real A A' B B')
  linarith

set_option linter.style.longLine false in
/-- **Separate-box `properBox₂` bound on joint (`symmDiff` subject, `sdiff` conditioner)
`conditionalEntropy` perturbation:**
`|S_Ω(A ∆ B | A \ B) - S_Ω(A' ∆ B' | A' \ B')| ≤
  (3 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (3 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_conditionalEntropy_symmDiff_sdiff_sub_le_add_three_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |conditionalEntropy Ω (symmDiff A B) (A \ B) -
        conditionalEntropy Ω (symmDiff A' B') (A' \ B')| ≤
      (3 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (3 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have h0 := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') (A \ B) (A' \ B') _ _
    (card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
  linarith

/-- **Joint (`symmDiff` left, `sdiff` right) singleton-entropy perturbation bound for
`mutualInformation`:**
Combining the symmetric `(2, 2)` slot weights of `mutualInformation` across `A ∆ B` and `A \ B`
for a single perturbed pair `(A, B) → (A', B')` gives weight `2 + 2 = 4`:
`|I_Ω(A ∆ B : A \ B) - I_Ω(A' ∆ B' : A' \ B')| ≤
  4 * ((∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x}))`. -/
theorem abs_mutualInformation_symmDiff_sdiff_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω (symmDiff A B) (A \ B) -
        mutualInformation Ω (symmDiff A' B') (A' \ B')| ≤
      4 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) := by
  have h0 := abs_mutualInformation_both_sub_le_of_sum_singleton_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') (A \ B) (A' \ B') _ _
    (sum_singleton_symmDiff_symmDiff_le Ω hΩ A A' B B')
    (sum_singleton_symmDiff_sdiff_le Ω hΩ A A' B B')
  linarith

/-- **Joint (`symmDiff` left, `sdiff` right) cardinality perturbation bound for
`mutualInformation`:**
`|I_Ω(A ∆ B : A \ B) - I_Ω(A' ∆ B' : A' \ B')| ≤ 4 * (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_mutualInformation_symmDiff_sdiff_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω (symmDiff A B) (A \ B) -
        mutualInformation Ω (symmDiff A' B') (A' \ B')| ≤
      4 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q := by
  have h0 := abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') (A \ B) (A' \ B') _ _
    (card_symmDiff_symmDiff_le_real A A' B B')
    (card_symmDiff_sdiff_le_real A A' B B')
  linarith

set_option linter.style.longLine false in
/-- **Separate-box `properBox₂` bound on joint (`symmDiff` left, `sdiff` right)
`mutualInformation` perturbation:**
`|I_Ω(A ∆ B : A \ B) - I_Ω(A' ∆ B' : A' \ B')| ≤
  (4 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (4 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_mutualInformation_symmDiff_sdiff_sub_le_add_four_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |mutualInformation Ω (symmDiff A B) (A \ B) -
        mutualInformation Ω (symmDiff A' B') (A' \ B')| ≤
      (4 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (4 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have h0 := abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') (A \ B) (A' \ B') _ _
    (card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
  linarith

/-! ## Section 50: Binary intersection & union perturbation stability and absorption sharpening -/

/-- **Symmetric difference of binary intersections (`A ∩ B`) is contained in the union of slotwise
symmetric differences:**
`(A ∩ B) ∆ (A' ∩ B') ⊆ (A ∆ A') ∪ (B ∆ B')`. -/
theorem symmDiff_inter_subset_union
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    symmDiff (A ∩ B) (A' ∩ B') ⊆
      symmDiff A A' ∪ symmDiff B B' := by
  intro x hx
  simp only [Finset.mem_symmDiff, Finset.mem_inter, Finset.mem_union] at hx ⊢
  tauto

/-- **Cardinality subadditivity for binary intersection (`A ∩ B`) perturbations:**
`|(A ∩ B) ∆ (A' ∩ B')| ≤ |A ∆ A'| + |B ∆ B'|`. -/
theorem card_symmDiff_inter_le
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    (symmDiff (A ∩ B) (A' ∩ B')).card ≤
      (symmDiff A A').card + (symmDiff B B').card :=
  (Finset.card_le_card (symmDiff_inter_subset_union A A' B B')).trans
    (Finset.card_union_le _ _)

/-- **Real-cast cardinality subadditivity for binary intersection (`A ∩ B`) perturbations:**
`(((A ∩ B) ∆ (A' ∩ B')).card : ℝ) ≤ ((A ∆ A').card : ℝ) + ((B ∆ B').card : ℝ)`. -/
theorem card_symmDiff_inter_le_real
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    ((symmDiff (A ∩ B) (A' ∩ B')).card : ℝ) ≤
      ((symmDiff A A').card : ℝ) + ((symmDiff B B').card : ℝ) := by
  exact_mod_cast card_symmDiff_inter_le A A' B B'

/-- **Singleton-entropy subadditivity for binary intersection (`A ∩ B`) perturbations:**
`∑ x ∈ (A ∩ B) ∆ (A' ∩ B'), S_Ω({x}) ≤
  (∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem sum_singleton_symmDiff_inter_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    ∑ x ∈ symmDiff (A ∩ B) (A' ∩ B'), vonNeumannEntropy Ω {x} ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
  (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ
    (symmDiff_inter_subset_union A A' B B')).trans
    (sum_singleton_vonNeumannEntropy_union_le Ω hΩ (symmDiff A A') (symmDiff B B'))

/-- **Direct symmetric-difference cardinality-to-boundary bridge for `A ∩ B` under
`properBox₂`:**
When `A ∆ A' ⊆ R₁ × S₁` and `B ∆ B' ⊆ R₂ × S₂` on proper boxes,
`|(A ∩ B) ∆ (A' ∩ B')| ≤
  min(|S₁|, |R₁|) * boundary (A ∆ A') + min(|S₂|, |R₂|) * boundary (B ∆ B')`. -/
theorem card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    ((symmDiff (A ∩ B) (A' ∩ B')).card : ℝ) ≤
      min (S₁.card : ℝ) (R₁.card : ℝ) * boundary (symmDiff A A') +
        min (S₂.card : ℝ) (R₂.card : ℝ) * boundary (symmDiff B B') :=
  (card_symmDiff_inter_le_real A A' B B').trans (add_le_add
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff A A') S₁ R₁ hproperS₁ hproperR₁ hAS₁ hAR₁)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff B B') S₂ R₂ hproperS₂ hproperR₂ hBS₂ hBR₂))

/-- **Symmetric difference of binary unions (`A ∪ B`) is contained in the union of slotwise
symmetric differences:**
`(A ∪ B) ∆ (A' ∪ B') ⊆ (A ∆ A') ∪ (B ∆ B')`. -/
theorem symmDiff_union_subset_union
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    symmDiff (A ∪ B) (A' ∪ B') ⊆
      symmDiff A A' ∪ symmDiff B B' := by
  intro x hx
  simp only [Finset.mem_symmDiff, Finset.mem_union] at hx ⊢
  tauto

/-- **Cardinality subadditivity for binary union (`A ∪ B`) perturbations:**
`|(A ∪ B) ∆ (A' ∪ B')| ≤ |A ∆ A'| + |B ∆ B'|`. -/
theorem card_symmDiff_union_le
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    (symmDiff (A ∪ B) (A' ∪ B')).card ≤
      (symmDiff A A').card + (symmDiff B B').card :=
  (Finset.card_le_card (symmDiff_union_subset_union A A' B B')).trans
    (Finset.card_union_le _ _)

/-- **Real-cast cardinality subadditivity for binary union (`A ∪ B`) perturbations:**
`(((A ∪ B) ∆ (A' ∪ B')).card : ℝ) ≤ ((A ∆ A').card : ℝ) + ((B ∆ B').card : ℝ)`. -/
theorem card_symmDiff_union_le_real
    {α : Type*} [DecidableEq α] (A A' B B' : Finset α) :
    ((symmDiff (A ∪ B) (A' ∪ B')).card : ℝ) ≤
      ((symmDiff A A').card : ℝ) + ((symmDiff B B').card : ℝ) := by
  exact_mod_cast card_symmDiff_union_le A A' B B'

/-- **Singleton-entropy subadditivity for binary union (`A ∪ B`) perturbations:**
`∑ x ∈ (A ∪ B) ∆ (A' ∪ B'), S_Ω({x}) ≤
  (∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem sum_singleton_symmDiff_union_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    ∑ x ∈ symmDiff (A ∪ B) (A' ∪ B'), vonNeumannEntropy Ω {x} ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
  (sum_singleton_vonNeumannEntropy_le_of_subset Ω hΩ
    (symmDiff_union_subset_union A A' B B')).trans
    (sum_singleton_vonNeumannEntropy_union_le Ω hΩ (symmDiff A A') (symmDiff B B'))

/-- **Direct symmetric-difference cardinality-to-boundary bridge for `A ∪ B` under
`properBox₂`:**
When `A ∆ A' ⊆ R₁ × S₁` and `B ∆ B' ⊆ R₂ × S₂` on proper boxes,
`|(A ∪ B) ∆ (A' ∪ B')| ≤
  min(|S₁|, |R₁|) * boundary (A ∆ A') + min(|S₂|, |R₂|) * boundary (B ∆ B')`. -/
theorem card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    ((symmDiff (A ∪ B) (A' ∪ B')).card : ℝ) ≤
      min (S₁.card : ℝ) (R₁.card : ℝ) * boundary (symmDiff A A') +
        min (S₂.card : ℝ) (R₂.card : ℝ) * boundary (symmDiff B B') :=
  (card_symmDiff_union_le_real A A' B B').trans (add_le_add
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff A A') S₁ R₁ hproperS₁ hproperR₁ hAS₁ hAR₁)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff B B') S₂ R₂ hproperS₂ hproperR₂ hBS₂ hBR₂))

/-- **Singleton-entropy perturbation bound for `vonNeumannEntropy` on binary intersection
(`A ∩ B`):**
`|S_Ω(A ∩ B) - S_Ω(A' ∩ B')| ≤ (∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem abs_vonNeumannEntropy_inter_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |vonNeumannEntropy Ω (A ∩ B) - vonNeumannEntropy Ω (A' ∩ B')| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
  abs_vonNeumannEntropy_sub_le_of_sum_singleton_le Ω hΩ (A ∩ B) (A' ∩ B') _
    (sum_singleton_symmDiff_inter_le Ω hΩ A A' B B')

/-- **Cardinality perturbation bound for `vonNeumannEntropy` on binary intersection (`A ∩ B`):**
`|S_Ω(A ∩ B) - S_Ω(A' ∩ B')| ≤ (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_vonNeumannEntropy_inter_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |vonNeumannEntropy Ω (A ∩ B) - vonNeumannEntropy Ω (A' ∩ B')| ≤
      (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q :=
  abs_vonNeumannEntropy_sub_le_of_card_le Ω hΩ (A ∩ B) (A' ∩ B') _
    (card_symmDiff_inter_le_real A A' B B')

set_option linter.style.longLine false in
/-- **Separate-box `properBox₂` bound on binary intersection (`A ∩ B`) `vonNeumannEntropy`
perturbation:**
`|S_Ω(A ∩ B) - S_Ω(A' ∩ B')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_vonNeumannEntropy_inter_sub_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |vonNeumannEntropy Ω (A ∩ B) - vonNeumannEntropy Ω (A' ∩ B')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have h0 := abs_vonNeumannEntropy_sub_le_of_card_le Ω hΩ (A ∩ B) (A' ∩ B') _
    (card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
  linarith

/-- **Singleton-entropy perturbation bound for `vonNeumannEntropy` on binary union (`A ∪ B`):**
`|S_Ω(A ∪ B) - S_Ω(A' ∪ B')| ≤ (∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem abs_vonNeumannEntropy_union_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω (A' ∪ B')| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} :=
  abs_vonNeumannEntropy_sub_le_of_sum_singleton_le Ω hΩ (A ∪ B) (A' ∪ B') _
    (sum_singleton_symmDiff_union_le Ω hΩ A A' B B')

/-- **Cardinality perturbation bound for `vonNeumannEntropy` on binary union (`A ∪ B`):**
`|S_Ω(A ∪ B) - S_Ω(A' ∪ B')| ≤ (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_vonNeumannEntropy_union_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω (A' ∪ B')| ≤
      (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q :=
  abs_vonNeumannEntropy_sub_le_of_card_le Ω hΩ (A ∪ B) (A' ∪ B') _
    (card_symmDiff_union_le_real A A' B B')

set_option linter.style.longLine false in
/-- **Separate-box `properBox₂` bound on binary union (`A ∪ B`) `vonNeumannEntropy`
perturbation:**
`|S_Ω(A ∪ B) - S_Ω(A' ∪ B')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_vonNeumannEntropy_union_sub_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω (A' ∪ B')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have h0 := abs_vonNeumannEntropy_sub_le_of_card_le Ω hΩ (A ∪ B) (A' ∪ B') _
    (card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
  linarith

/-- **Singleton-entropy perturbation bound for `conditionalEntropy` with `A ∩ B` subject:**
`|S_Ω(A ∩ B | C) - S_Ω(A' ∩ B' | C')| ≤
  (∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) + 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_conditionalEntropy_inter_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalEntropy Ω (A ∩ B) C - conditionalEntropy Ω (A' ∩ B') C'| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} :=
  abs_conditionalEntropy_both_sub_le_of_sum_singleton_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' _ _
    (sum_singleton_symmDiff_inter_le Ω hΩ A A' B B') le_rfl

/-- **Cardinality perturbation bound for `conditionalEntropy` with `A ∩ B` subject:**
`|S_Ω(A ∩ B | C) - S_Ω(A' ∩ B' | C')| ≤ (|A ∆ A'| + |B ∆ B'| + 2 * |C ∆ C'|) * log q`. -/
theorem abs_conditionalEntropy_inter_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalEntropy Ω (A ∩ B) C - conditionalEntropy Ω (A' ∩ B') C'| ≤
      (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        2 * (symmDiff C C').card) * Real.log q :=
  abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' _ _
    (card_symmDiff_inter_le_real A A' B B') le_rfl

set_option linter.style.longLine false in
/-- **Separate-box `properBox₃` bound on `conditionalEntropy` with `A ∩ B` subject:**
`|S_Ω(A ∩ B | C) - S_Ω(A' ∩ B' | C')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_conditionalEntropy_inter_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |conditionalEntropy Ω (A ∩ B) C - conditionalEntropy Ω (A' ∩ B') C'| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' _ _
    (card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
  linarith

/-- **Singleton-entropy perturbation bound for `conditionalEntropy` with `A ∪ B` subject:**
`|S_Ω(A ∪ B | C) - S_Ω(A' ∪ B' | C')| ≤
  (∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) + 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_conditionalEntropy_union_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalEntropy Ω (A ∪ B) C - conditionalEntropy Ω (A' ∪ B') C'| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} :=
  abs_conditionalEntropy_both_sub_le_of_sum_singleton_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' _ _
    (sum_singleton_symmDiff_union_le Ω hΩ A A' B B') le_rfl

/-- **Cardinality perturbation bound for `conditionalEntropy` with `A ∪ B` subject:**
`|S_Ω(A ∪ B | C) - S_Ω(A' ∪ B' | C')| ≤ (|A ∆ A'| + |B ∆ B'| + 2 * |C ∆ C'|) * log q`. -/
theorem abs_conditionalEntropy_union_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalEntropy Ω (A ∪ B) C - conditionalEntropy Ω (A' ∪ B') C'| ≤
      (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        2 * (symmDiff C C').card) * Real.log q :=
  abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' _ _
    (card_symmDiff_union_le_real A A' B B') le_rfl

set_option linter.style.longLine false in
/-- **Separate-box `properBox₃` bound on `conditionalEntropy` with `A ∪ B` subject:**
`|S_Ω(A ∪ B | C) - S_Ω(A' ∪ B' | C')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_conditionalEntropy_union_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |conditionalEntropy Ω (A ∪ B) C - conditionalEntropy Ω (A' ∪ B') C'| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' _ _
    (card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
  linarith

/-- **Singleton-entropy perturbation bound for `mutualInformation` with `A ∩ B` left slot:**
`|I_Ω(A ∩ B : C) - I_Ω(A' ∩ B' : C')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) + ∑ x ∈ C ∆ C', S_Ω({x}))`. -/
theorem abs_mutualInformation_inter_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |mutualInformation Ω (A ∩ B) C - mutualInformation Ω (A' ∩ B') C'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) :=
  abs_mutualInformation_both_sub_le_of_sum_singleton_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' _ _
    (sum_singleton_symmDiff_inter_le Ω hΩ A A' B B') le_rfl

/-- **Cardinality perturbation bound for `mutualInformation` with `A ∩ B` left slot:**
`|I_Ω(A ∩ B : C) - I_Ω(A' ∩ B' : C')| ≤ 2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) * log q`. -/
theorem abs_mutualInformation_inter_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |mutualInformation Ω (A ∩ B) C - mutualInformation Ω (A' ∩ B') C'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card) * Real.log q :=
  abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' _ _
    (card_symmDiff_inter_le_real A A' B B') le_rfl

set_option linter.style.longLine false in
/-- **Separate-box `properBox₃` bound on `mutualInformation` with `A ∩ B` left slot:**
`|I_Ω(A ∩ B : C) - I_Ω(A' ∩ B' : C')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_mutualInformation_inter_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |mutualInformation Ω (A ∩ B) C - mutualInformation Ω (A' ∩ B') C'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' _ _
    (card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
  linarith

/-- **Singleton-entropy perturbation bound for `mutualInformation` with `A ∪ B` left slot:**
`|I_Ω(A ∪ B : C) - I_Ω(A' ∪ B' : C')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) + ∑ x ∈ C ∆ C', S_Ω({x}))`. -/
theorem abs_mutualInformation_union_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |mutualInformation Ω (A ∪ B) C - mutualInformation Ω (A' ∪ B') C'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) :=
  abs_mutualInformation_both_sub_le_of_sum_singleton_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' _ _
    (sum_singleton_symmDiff_union_le Ω hΩ A A' B B') le_rfl

/-- **Cardinality perturbation bound for `mutualInformation` with `A ∪ B` left slot:**
`|I_Ω(A ∪ B : C) - I_Ω(A' ∪ B' : C')| ≤ 2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) * log q`. -/
theorem abs_mutualInformation_union_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |mutualInformation Ω (A ∪ B) C - mutualInformation Ω (A' ∪ B') C'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card) * Real.log q :=
  abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' _ _
    (card_symmDiff_union_le_real A A' B B') le_rfl

set_option linter.style.longLine false in
/-- **Separate-box `properBox₃` bound on `mutualInformation` with `A ∪ B` left slot:**
`|I_Ω(A ∪ B : C) - I_Ω(A' ∪ B' : C')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_mutualInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |mutualInformation Ω (A ∪ B) C - mutualInformation Ω (A' ∪ B') C'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' _ _
    (card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
  linarith

/-- **Joint (`A ∪ B` subject, `A ∩ B` conditioner) singleton-entropy perturbation bound for
`conditionalEntropy`:**
Combining the asymmetric `(1, 2)` slot weights of `conditionalEntropy` across `A ∪ B` and `A ∩ B`
for a single perturbed pair `(A, B) → (A', B')` gives weight `1 + 2 = 3`:
`|S_Ω(A ∪ B | A ∩ B) - S_Ω(A' ∪ B' | A' ∩ B')| ≤
  3 * ((∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x}))`. -/
theorem abs_conditionalEntropy_union_inter_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω (A ∪ B) (A ∩ B) -
        conditionalEntropy Ω (A' ∪ B') (A' ∩ B')| ≤
      3 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) := by
  have h0 := abs_conditionalEntropy_both_sub_le_of_sum_singleton_le Ω hΩ
    (A ∪ B) (A' ∪ B') (A ∩ B) (A' ∩ B') _ _
    (sum_singleton_symmDiff_union_le Ω hΩ A A' B B')
    (sum_singleton_symmDiff_inter_le Ω hΩ A A' B B')
  linarith

/-- **Joint (`A ∪ B` subject, `A ∩ B` conditioner) cardinality perturbation bound for
`conditionalEntropy`:**
`|S_Ω(A ∪ B | A ∩ B) - S_Ω(A' ∪ B' | A' ∩ B')| ≤ 3 * (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_conditionalEntropy_union_inter_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω (A ∪ B) (A ∩ B) -
        conditionalEntropy Ω (A' ∪ B') (A' ∩ B')| ≤
      3 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q := by
  have h0 := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') (A ∩ B) (A' ∩ B') _ _
    (card_symmDiff_union_le_real A A' B B')
    (card_symmDiff_inter_le_real A A' B B')
  linarith

set_option linter.style.longLine false in
/-- **Separate-box `properBox₂` bound on joint (`A ∪ B` subject, `A ∩ B` conditioner)
`conditionalEntropy` perturbation:**
`|S_Ω(A ∪ B | A ∩ B) - S_Ω(A' ∪ B' | A' ∩ B')| ≤
  (3 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (3 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_conditionalEntropy_union_inter_sub_le_add_three_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |conditionalEntropy Ω (A ∪ B) (A ∩ B) -
        conditionalEntropy Ω (A' ∪ B') (A' ∩ B')| ≤
      (3 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (3 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have h0 := abs_conditionalEntropy_both_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') (A ∩ B) (A' ∩ B') _ _
    (card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
  linarith

/-- **Joint (`A ∩ B` left, `A ∪ B` right) singleton-entropy perturbation bound for
`mutualInformation`:**
Combining the symmetric `(2, 2)` slot weights of `mutualInformation` across `A ∩ B` and `A ∪ B`
for a single perturbed pair `(A, B) → (A', B')` gives weight `2 + 2 = 4`:
`|I_Ω(A ∩ B : A ∪ B) - I_Ω(A' ∩ B' : A' ∪ B')| ≤
  4 * ((∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x}))`. -/
theorem abs_mutualInformation_inter_union_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω (A ∩ B) (A ∪ B) -
        mutualInformation Ω (A' ∩ B') (A' ∪ B')| ≤
      4 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) := by
  have h0 := abs_mutualInformation_both_sub_le_of_sum_singleton_le Ω hΩ
    (A ∩ B) (A' ∩ B') (A ∪ B) (A' ∪ B') _ _
    (sum_singleton_symmDiff_inter_le Ω hΩ A A' B B')
    (sum_singleton_symmDiff_union_le Ω hΩ A A' B B')
  linarith

/-- **Joint (`A ∩ B` left, `A ∪ B` right) cardinality perturbation bound for
`mutualInformation`:**
`|I_Ω(A ∩ B : A ∪ B) - I_Ω(A' ∩ B' : A' ∪ B')| ≤ 4 * (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_mutualInformation_inter_union_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω (A ∩ B) (A ∪ B) -
        mutualInformation Ω (A' ∩ B') (A' ∪ B')| ≤
      4 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q := by
  have h0 := abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (A ∩ B) (A' ∩ B') (A ∪ B) (A' ∪ B') _ _
    (card_symmDiff_inter_le_real A A' B B')
    (card_symmDiff_union_le_real A A' B B')
  linarith

set_option linter.style.longLine false in
/-- **Separate-box `properBox₂` bound on joint (`A ∩ B` left, `A ∪ B` right)
`mutualInformation` perturbation:**
`|I_Ω(A ∩ B : A ∪ B) - I_Ω(A' ∩ B' : A' ∪ B')| ≤
  (4 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (4 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_mutualInformation_inter_union_sub_le_add_four_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |mutualInformation Ω (A ∩ B) (A ∪ B) -
        mutualInformation Ω (A' ∩ B') (A' ∪ B')| ≤
      (4 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (4 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have h0 := abs_mutualInformation_both_sub_le_of_card_le Ω hΩ
    (A ∩ B) (A' ∩ B') (A ∪ B) (A' ∪ B') _ _
    (card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
  linarith

/-- **Lattice-absorption collapse of `S_Ω(A ∩ B | A ∪ B)`:**
Because `A ∩ B ⊆ A ∪ B`, `(A ∩ B) ∪ (A ∪ B) = A ∪ B` and therefore
`conditionalEntropy Ω (A ∩ B) (A ∪ B) = 0` identically. -/
theorem conditionalEntropy_inter_union_eq_zero
    {q : ℕ} (Ω : State L q) (A B : Finset (Vertex L)) :
    conditionalEntropy Ω (A ∩ B) (A ∪ B) = 0 := by
  unfold conditionalEntropy
  have habs : (A ∩ B) ∪ (A ∪ B) = A ∪ B :=
    Finset.union_eq_right.mpr (Finset.inter_subset_left.trans Finset.subset_union_left)
  rw [habs, sub_self]

/-- **Lattice-absorption reduction of `I_Ω(A ∩ B : A ∪ B)`:**
Because `(A ∩ B) ∪ (A ∪ B) = A ∪ B`, `S_Ω(A ∪ B)` cancels in
`I_Ω(A ∩ B : A ∪ B) = S_Ω(A ∩ B) + S_Ω(A ∪ B) - S_Ω((A ∩ B) ∪ (A ∪ B)) = S_Ω(A ∩ B)`. -/
theorem mutualInformation_inter_union_eq_vonNeumannEntropy_inter
    {q : ℕ} (Ω : State L q) (A B : Finset (Vertex L)) :
    mutualInformation Ω (A ∩ B) (A ∪ B) = vonNeumannEntropy Ω (A ∩ B) := by
  unfold mutualInformation
  have habs : (A ∩ B) ∪ (A ∪ B) = A ∪ B :=
    Finset.union_eq_right.mpr (Finset.inter_subset_left.trans Finset.subset_union_left)
  rw [habs, add_sub_cancel_right]

/-- **Absorption-sharpened weight-2 singleton-entropy bound for `S_Ω(A ∪ B | A ∩ B)`:**
Using `(A ∪ B) ∪ (A ∩ B) = A ∪ B` to expand `S_Ω(A ∪ B | A ∩ B) = S_Ω(A ∪ B) - S_Ω(A ∩ B)`
sharpens the generic combinator's weight `1 + 2 = 3` down to weight `1 + 1 = 2`:
`|S_Ω(A ∪ B | A ∩ B) - S_Ω(A' ∪ B' | A' ∩ B')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x}))`. -/
theorem abs_conditionalEntropy_union_inter_sub_le_two_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω (A ∪ B) (A ∩ B) -
        conditionalEntropy Ω (A' ∪ B') (A' ∩ B')| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) := by
  have habs : (A ∪ B) ∪ (A ∩ B) = A ∪ B :=
    Finset.union_eq_left.mpr (Finset.inter_subset_left.trans Finset.subset_union_left)
  have habs' : (A' ∪ B') ∪ (A' ∩ B') = A' ∪ B' :=
    Finset.union_eq_left.mpr (Finset.inter_subset_left.trans Finset.subset_union_left)
  have hrew : conditionalEntropy Ω (A ∪ B) (A ∩ B) -
      conditionalEntropy Ω (A' ∪ B') (A' ∩ B') =
      (vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω (A' ∪ B')) -
        (vonNeumannEntropy Ω (A ∩ B) - vonNeumannEntropy Ω (A' ∩ B')) := by
    unfold conditionalEntropy
    rw [habs, habs']
    ring
  rw [hrew]
  have htri := abs_sub (vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω (A' ∪ B'))
    (vonNeumannEntropy Ω (A ∩ B) - vonNeumannEntropy Ω (A' ∩ B'))
  have hu := abs_vonNeumannEntropy_union_sub_le_sum_singleton Ω hΩ A A' B B'
  have hi := abs_vonNeumannEntropy_inter_sub_le_sum_singleton Ω hΩ A A' B B'
  linarith

/-- **Absorption-sharpened weight-1 singleton-entropy bound for `I_Ω(A ∩ B : A ∪ B)`:**
Using `I_Ω(A ∩ B : A ∪ B) = S_Ω(A ∩ B)` sharpens the generic combinator's weight `2 + 2 = 4`
by a factor of `4×` down to weight `1`:
`|I_Ω(A ∩ B : A ∪ B) - I_Ω(A' ∩ B' : A' ∪ B')| ≤
  (∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem abs_mutualInformation_inter_union_sub_le_sum_singleton_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω (A ∩ B) (A ∪ B) -
        mutualInformation Ω (A' ∩ B') (A' ∪ B')| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} := by
  rw [mutualInformation_inter_union_eq_vonNeumannEntropy_inter,
    mutualInformation_inter_union_eq_vonNeumannEntropy_inter]
  exact abs_vonNeumannEntropy_inter_sub_le_sum_singleton Ω hΩ A A' B B'

/-! ## (51) Sharp Lattice-Absorption Card & `properBox₂` Bounds, Absorption CMI & Tripartite
Identities, and Binary `∩`/`∪` CMI & Tripartite Perturbation Stability -/

/-- **Absorption-sharpened weight-2 cardinality bound for `S_Ω(A ∪ B | A ∩ B)`:**
Using `(A ∪ B) ∪ (A ∩ B) = A ∪ B` to expand `S_Ω(A ∪ B | A ∩ B) = S_Ω(A ∪ B) - S_Ω(A ∩ B)`
sharpens the generic combinator's weight `1 + 2 = 3` down to weight `1 + 1 = 2`:
`|S_Ω(A ∪ B | A ∩ B) - S_Ω(A' ∪ B' | A' ∩ B')| ≤ 2 * (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_conditionalEntropy_union_inter_sub_le_two_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω (A ∪ B) (A ∩ B) -
        conditionalEntropy Ω (A' ∪ B') (A' ∩ B')| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q := by
  have habs : (A ∪ B) ∪ (A ∩ B) = A ∪ B :=
    Finset.union_eq_left.mpr (Finset.inter_subset_left.trans Finset.subset_union_left)
  have habs' : (A' ∪ B') ∪ (A' ∩ B') = A' ∪ B' :=
    Finset.union_eq_left.mpr (Finset.inter_subset_left.trans Finset.subset_union_left)
  have hrew : conditionalEntropy Ω (A ∪ B) (A ∩ B) -
      conditionalEntropy Ω (A' ∪ B') (A' ∩ B') =
      (vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω (A' ∪ B')) -
        (vonNeumannEntropy Ω (A ∩ B) - vonNeumannEntropy Ω (A' ∩ B')) := by
    unfold conditionalEntropy
    rw [habs, habs']
    ring
  rw [hrew]
  have htri := abs_sub (vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω (A' ∪ B'))
    (vonNeumannEntropy Ω (A ∩ B) - vonNeumannEntropy Ω (A' ∩ B'))
  have hu := abs_vonNeumannEntropy_union_sub_le_card Ω hΩ A A' B B'
  have hi := abs_vonNeumannEntropy_inter_sub_le_card Ω hΩ A A' B B'
  linarith

set_option linter.style.longLine false in
/-- **Absorption-sharpened weight-2 `properBox₂` bound on `S_Ω(A ∪ B | A ∩ B)` perturbation:**
Using `(A ∪ B) ∪ (A ∩ B) = A ∪ B` sharpens the generic weight-3 bound to weight `2`:
`|S_Ω(A ∪ B | A ∩ B) - S_Ω(A' ∪ B' | A' ∩ B')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_conditionalEntropy_union_inter_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |conditionalEntropy Ω (A ∪ B) (A ∩ B) -
        conditionalEntropy Ω (A' ∪ B') (A' ∩ B')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have habs : (A ∪ B) ∪ (A ∩ B) = A ∪ B :=
    Finset.union_eq_left.mpr (Finset.inter_subset_left.trans Finset.subset_union_left)
  have habs' : (A' ∪ B') ∪ (A' ∩ B') = A' ∪ B' :=
    Finset.union_eq_left.mpr (Finset.inter_subset_left.trans Finset.subset_union_left)
  have hrew : conditionalEntropy Ω (A ∪ B) (A ∩ B) -
      conditionalEntropy Ω (A' ∪ B') (A' ∩ B') =
      (vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω (A' ∪ B')) -
        (vonNeumannEntropy Ω (A ∩ B) - vonNeumannEntropy Ω (A' ∩ B')) := by
    unfold conditionalEntropy
    rw [habs, habs']
    ring
  rw [hrew]
  have htri := abs_sub (vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω (A' ∪ B'))
    (vonNeumannEntropy Ω (A ∩ B) - vonNeumannEntropy Ω (A' ∩ B'))
  have hu := abs_vonNeumannEntropy_union_sub_le_add_min_colRow_log_bdry_of_properBox₂ Ω hΩ
    A A' B B' S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂
  have hi := abs_vonNeumannEntropy_inter_sub_le_add_min_colRow_log_bdry_of_properBox₂ Ω hΩ
    A A' B B' S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂
  linarith

/-- **Absorption-sharpened weight-1 cardinality bound for `I_Ω(A ∩ B : A ∪ B)`:**
Using `I_Ω(A ∩ B : A ∪ B) = S_Ω(A ∩ B)` sharpens the generic combinator's weight `2 + 2 = 4`
by a factor of `4×` down to weight `1`:
`|I_Ω(A ∩ B : A ∪ B) - I_Ω(A' ∩ B' : A' ∪ B')| ≤ (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_mutualInformation_inter_union_sub_le_card_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω (A ∩ B) (A ∪ B) -
        mutualInformation Ω (A' ∩ B') (A' ∪ B')| ≤
      (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q := by
  rw [mutualInformation_inter_union_eq_vonNeumannEntropy_inter,
    mutualInformation_inter_union_eq_vonNeumannEntropy_inter]
  exact abs_vonNeumannEntropy_inter_sub_le_card Ω hΩ A A' B B'

set_option linter.style.longLine false in
/-- **Absorption-sharpened weight-1 `properBox₂` bound on `I_Ω(A ∩ B : A ∪ B)` perturbation:**
Using `I_Ω(A ∩ B : A ∪ B) = S_Ω(A ∩ B)` sharpens the generic weight-4 bound by `4×` to weight `1`:
`|I_Ω(A ∩ B : A ∪ B) - I_Ω(A' ∩ B' : A' ∪ B')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_mutualInformation_inter_union_sub_le_add_min_colRow_log_bdry_of_properBox₂_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |mutualInformation Ω (A ∩ B) (A ∪ B) -
        mutualInformation Ω (A' ∩ B') (A' ∪ B')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  rw [mutualInformation_inter_union_eq_vonNeumannEntropy_inter,
    mutualInformation_inter_union_eq_vonNeumannEntropy_inter]
  exact abs_vonNeumannEntropy_inter_sub_le_add_min_colRow_log_bdry_of_properBox₂ Ω hΩ
    A A' B B' S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂

/-- **Lattice-inclusion collapse of `I_Ω(A ∩ B : C | A ∪ B)`:**
Because `A ∩ B ⊆ A ∪ B`, `conditionalMutualInformation Ω (A ∩ B) C (A ∪ B) = 0` identically. -/
theorem conditionalMutualInformation_inter_left_union_cond_eq_zero
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω (A ∩ B) C (A ∪ B) = 0 :=
  conditionalMutualInformation_subset_left Ω
    (Finset.inter_subset_left.trans Finset.subset_union_left)

/-- **Symmetric lattice-inclusion collapse of `I_Ω(C : A ∩ B | A ∪ B)`:**
Because `A ∩ B ⊆ A ∪ B`, `conditionalMutualInformation Ω C (A ∩ B) (A ∪ B) = 0` identically. -/
theorem conditionalMutualInformation_inter_right_union_cond_eq_zero
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω C (A ∩ B) (A ∪ B) = 0 :=
  conditionalMutualInformation_subset_right Ω
    (Finset.inter_subset_left.trans Finset.subset_union_left)

/-- **Lattice-absorption reduction of `I₃(A ∩ B : C : A ∪ B)`:**
Because `I_Ω(A ∩ B : C | A ∪ B) = 0`,
`tripartiteInformation Ω (A ∩ B) C (A ∪ B) = I_Ω(A ∩ B : C)`. -/
theorem tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω (A ∩ B) C (A ∪ B) = mutualInformation Ω (A ∩ B) C := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation,
    conditionalMutualInformation_inter_left_union_cond_eq_zero, sub_zero]

/-- **Lattice-absorption reduction of `I_Ω(C : A ∪ B | A ∩ B)`:**
Because `(A ∪ B) ∪ (A ∩ B) = A ∪ B`,
`I_Ω(C : A ∪ B | A ∩ B) = S_Ω(C | A ∩ B) - S_Ω(C | A ∪ B)`. -/
theorem conditionalMutualInformation_union_right_inter_cond_eq_sub_conditionalEntropy
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω C (A ∪ B) (A ∩ B) =
      conditionalEntropy Ω C (A ∩ B) - conditionalEntropy Ω C (A ∪ B) := by
  unfold conditionalMutualInformation
  have habs : (A ∪ B) ∪ (A ∩ B) = A ∪ B :=
    Finset.union_eq_left.mpr (Finset.inter_subset_left.trans Finset.subset_union_left)
  rw [habs]

/-- **Symmetric lattice-absorption reduction of `I_Ω(A ∪ B : C | A ∩ B)`:**
Because `(A ∪ B) ∪ (A ∩ B) = A ∪ B`,
`I_Ω(A ∪ B : C | A ∩ B) = S_Ω(C | A ∩ B) - S_Ω(C | A ∪ B)`. -/
theorem conditionalMutualInformation_union_left_inter_cond_eq_sub_conditionalEntropy
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω (A ∪ B) C (A ∩ B) =
      conditionalEntropy Ω C (A ∩ B) - conditionalEntropy Ω C (A ∪ B) := by
  rw [conditionalMutualInformation_comm,
    conditionalMutualInformation_union_right_inter_cond_eq_sub_conditionalEntropy]

/-- **Lattice-absorption reduction of `I₃(C : A ∩ B : A ∪ B)`:**
Because `I_Ω(C : A ∩ B | A ∪ B) = 0`,
`tripartiteInformation Ω C (A ∩ B) (A ∪ B) = I_Ω(C : A ∩ B)`. -/
theorem tripartiteInformation_inter_union_right_eq_mutualInformation_inter_right
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω C (A ∩ B) (A ∪ B) = mutualInformation Ω C (A ∩ B) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation,
    conditionalMutualInformation_inter_right_union_cond_eq_zero, sub_zero]

/-- **Absorption-sharpened weight-`[2, 2, 2]` singleton-entropy bound for
`I₃(A ∩ B : C : A ∪ B)`:**
Using `I₃(A ∩ B : C : A ∪ B) = I_Ω(A ∩ B : C)` sharpens the generic 3-slot combinator's `(A, B)`
weights from `2 + 2 = 4` down to `2`:
`|I₃(A ∩ B : C : A ∪ B) - I₃(A' ∩ B' : C' : A' ∪ B')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) + ∑ x ∈ C ∆ C', S_Ω({x}))`. -/
theorem abs_tripartiteInformation_inter_union_sub_le_sum_singleton_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A ∩ B) C (A ∪ B) -
        tripartiteInformation Ω (A' ∩ B') C' (A' ∪ B')| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) := by
  rw [tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left,
    tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left]
  exact abs_mutualInformation_inter_left_sub_le_sum_singleton Ω hΩ A A' B B' C C'

/-- **Absorption-sharpened weight-`[2, 2, 2]` cardinality bound for `I₃(A ∩ B : C : A ∪ B)`:**
`|I₃(A ∩ B : C : A ∪ B) - I₃(A' ∩ B' : C' : A' ∪ B')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) * log q`. -/
theorem abs_tripartiteInformation_inter_union_sub_le_card_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A ∩ B) C (A ∪ B) -
        tripartiteInformation Ω (A' ∩ B') C' (A' ∪ B')| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card) * Real.log q := by
  rw [tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left,
    tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left]
  exact abs_mutualInformation_inter_left_sub_le_card Ω hΩ A A' B B' C C'

set_option linter.style.longLine false in
/-- **Absorption-sharpened weight-`[2, 2, 2]` `properBox₃` bound on `I₃(A ∩ B : C : A ∪ B)`
perturbation:**
`|I₃(A ∩ B : C : A ∪ B) - I₃(A' ∩ B' : C' : A' ∪ B')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_tripartiteInformation_inter_union_sub_le_add_two_min_colRow_log_bdry_of_properBox₃_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |tripartiteInformation Ω (A ∩ B) C (A ∪ B) -
        tripartiteInformation Ω (A' ∩ B') C' (A' ∪ B')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  rw [tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left,
    tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left]
  exact abs_mutualInformation_inter_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃ Ω hΩ
    A A' B B' C C' S₁ R₁ S₂ R₂ S₃ R₃
    hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂ hproperS₃ hproperR₃ hCS₃ hCR₃

/-- **Lattice-absorption reduction of `I₃(C : A ∪ B : A ∩ B)`:**
Because `(A ∪ B) ∪ (A ∩ B) = A ∪ B`, `I_Ω(C : A ∪ B)` cancels in
`I₃(C : A ∪ B : A ∩ B) = I_Ω(C : A ∪ B) + I_Ω(C : A ∩ B) - I_Ω(C : (A ∪ B) ∪ (A ∩ B))`. -/
theorem tripartiteInformation_union_inter_right_eq_mutualInformation_inter_right
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω C (A ∪ B) (A ∩ B) = mutualInformation Ω C (A ∩ B) := by
  unfold tripartiteInformation
  have habs : (A ∪ B) ∪ (A ∩ B) = A ∪ B :=
    Finset.union_eq_left.mpr (Finset.inter_subset_left.trans Finset.subset_union_left)
  rw [habs]
  ring

/-- **Singleton-entropy perturbation bound for `conditionalMutualInformation` with `A ∩ B` left
slot:**
`|I_Ω(A ∩ B : C | D) - I_Ω(A' ∩ B' : C' | D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_inter_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (A ∩ B) C D -
        conditionalMutualInformation Ω (A' ∩ B') C' D'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) :=
  abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' D D' _ _ _
    (sum_singleton_symmDiff_inter_le Ω hΩ A A' B B') le_rfl le_rfl

/-- **Cardinality perturbation bound for `conditionalMutualInformation` with `A ∩ B` left slot:**
`|I_Ω(A ∩ B : C | D) - I_Ω(A' ∩ B' : C' | D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_conditionalMutualInformation_inter_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (A ∩ B) C D -
        conditionalMutualInformation Ω (A' ∩ B') C' D'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q :=
  abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' D D' _ _ _
    (card_symmDiff_inter_le_real A A' B B') le_rfl le_rfl

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `conditionalMutualInformation` with `A ∩ B` left slot:**
`|I_Ω(A ∩ B : C | D) - I_Ω(A' ∩ B' : C' | D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_conditionalMutualInformation_inter_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |conditionalMutualInformation Ω (A ∩ B) C D -
        conditionalMutualInformation Ω (A' ∩ B') C' D'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' D D' _ _ _
    (card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff D D') S₄ R₄ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Singleton-entropy perturbation bound for `conditionalMutualInformation` with `A ∪ B` left
slot:**
`|I_Ω(A ∪ B : C | D) - I_Ω(A' ∪ B' : C' | D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_union_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (A ∪ B) C D -
        conditionalMutualInformation Ω (A' ∪ B') C' D'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) :=
  abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' D D' _ _ _
    (sum_singleton_symmDiff_union_le Ω hΩ A A' B B') le_rfl le_rfl

/-- **Cardinality perturbation bound for `conditionalMutualInformation` with `A ∪ B` left slot:**
`|I_Ω(A ∪ B : C | D) - I_Ω(A' ∪ B' : C' | D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_conditionalMutualInformation_union_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (A ∪ B) C D -
        conditionalMutualInformation Ω (A' ∪ B') C' D'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q :=
  abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' D D' _ _ _
    (card_symmDiff_union_le_real A A' B B') le_rfl le_rfl

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `conditionalMutualInformation` with `A ∪ B` left slot:**
`|I_Ω(A ∪ B : C | D) - I_Ω(A' ∪ B' : C' | D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_conditionalMutualInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |conditionalMutualInformation Ω (A ∪ B) C D -
        conditionalMutualInformation Ω (A' ∪ B') C' D'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' D D' _ _ _
    (card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff D D') S₄ R₄ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Singleton-entropy perturbation bound for `conditionalMutualInformation` with `C ∩ D`
conditioner:**
`|I_Ω(A : B | C ∩ D) - I_Ω(A' : B' | C' ∩ D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_inter_cond_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B (C ∩ D) -
        conditionalMutualInformation Ω A' B' (C' ∩ D')| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    A A' B B' (C ∩ D) (C' ∩ D') _ _ _
    le_rfl le_rfl (sum_singleton_symmDiff_inter_le Ω hΩ C C' D D')
  linarith

/-- **Cardinality perturbation bound for `conditionalMutualInformation` with `C ∩ D` conditioner:**
`|I_Ω(A : B | C ∩ D) - I_Ω(A' : B' | C' ∩ D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_conditionalMutualInformation_inter_cond_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B (C ∩ D) -
        conditionalMutualInformation Ω A' B' (C' ∩ D')| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    A A' B B' (C ∩ D) (C' ∩ D') _ _ _
    le_rfl le_rfl (card_symmDiff_inter_le_real C C' D D')
  linarith

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `conditionalMutualInformation` with `C ∩ D` conditioner:**
`|I_Ω(A : B | C ∩ D) - I_Ω(A' : B' | C' ∩ D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_conditionalMutualInformation_inter_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |conditionalMutualInformation Ω A B (C ∩ D) -
        conditionalMutualInformation Ω A' B' (C' ∩ D')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    A A' B B' (C ∩ D) (C' ∩ D') _ _ _
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff A A') S₁ R₁ hproperS₁ hproperR₁ hAS₁ hAR₁)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff B B') S₂ R₂ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂ C C' D D' S₃ R₃ S₄ R₄
      hproperS₃ hproperR₃ hCS₃ hCR₃ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Singleton-entropy perturbation bound for `conditionalMutualInformation` with `C ∪ D`
conditioner:**
`|I_Ω(A : B | C ∪ D) - I_Ω(A' : B' | C' ∪ D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_union_cond_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B (C ∪ D) -
        conditionalMutualInformation Ω A' B' (C' ∪ D')| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    A A' B B' (C ∪ D) (C' ∪ D') _ _ _
    le_rfl le_rfl (sum_singleton_symmDiff_union_le Ω hΩ C C' D D')
  linarith

/-- **Cardinality perturbation bound for `conditionalMutualInformation` with `C ∪ D` conditioner:**
`|I_Ω(A : B | C ∪ D) - I_Ω(A' : B' | C' ∪ D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_conditionalMutualInformation_union_cond_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B (C ∪ D) -
        conditionalMutualInformation Ω A' B' (C' ∪ D')| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    A A' B B' (C ∪ D) (C' ∪ D') _ _ _
    le_rfl le_rfl (card_symmDiff_union_le_real C C' D D')
  linarith

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `conditionalMutualInformation` with `C ∪ D` conditioner:**
`|I_Ω(A : B | C ∪ D) - I_Ω(A' : B' | C' ∪ D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_conditionalMutualInformation_union_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |conditionalMutualInformation Ω A B (C ∪ D) -
        conditionalMutualInformation Ω A' B' (C' ∪ D')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    A A' B B' (C ∪ D) (C' ∪ D') _ _ _
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff A A') S₁ R₁ hproperS₁ hproperR₁ hAS₁ hAR₁)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff B B') S₂ R₂ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂ C C' D D' S₃ R₃ S₄ R₄
      hproperS₃ hproperR₃ hCS₃ hCR₃ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Singleton-entropy perturbation bound for `tripartiteInformation` with `A ∩ B` left slot:**
`|I₃(A ∩ B : C : D) - I₃(A' ∩ B' : C' : D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_tripartiteInformation_inter_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A ∩ B) C D -
        tripartiteInformation Ω (A' ∩ B') C' D'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) :=
  abs_tripartiteInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' D D' _ _ _
    (sum_singleton_symmDiff_inter_le Ω hΩ A A' B B') le_rfl le_rfl

/-- **Cardinality perturbation bound for `tripartiteInformation` with `A ∩ B` left slot:**
`|I₃(A ∩ B : C : D) - I₃(A' ∩ B' : C' : D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_tripartiteInformation_inter_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A ∩ B) C D -
        tripartiteInformation Ω (A' ∩ B') C' D'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q :=
  abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' D D' _ _ _
    (card_symmDiff_inter_le_real A A' B B') le_rfl le_rfl

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `tripartiteInformation` with `A ∩ B` left slot:**
`|I₃(A ∩ B : C : D) - I₃(A' ∩ B' : C' : D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_tripartiteInformation_inter_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |tripartiteInformation Ω (A ∩ B) C D -
        tripartiteInformation Ω (A' ∩ B') C' D'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (A ∩ B) (A' ∩ B') C C' D D' _ _ _
    (card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff D D') S₄ R₄ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Singleton-entropy perturbation bound for `tripartiteInformation` with `A ∪ B` left slot:**
`|I₃(A ∪ B : C : D) - I₃(A' ∪ B' : C' : D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_tripartiteInformation_union_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A ∪ B) C D -
        tripartiteInformation Ω (A' ∪ B') C' D'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) :=
  abs_tripartiteInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' D D' _ _ _
    (sum_singleton_symmDiff_union_le Ω hΩ A A' B B') le_rfl le_rfl

/-- **Cardinality perturbation bound for `tripartiteInformation` with `A ∪ B` left slot:**
`|I₃(A ∪ B : C : D) - I₃(A' ∪ B' : C' : D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_tripartiteInformation_union_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A ∪ B) C D -
        tripartiteInformation Ω (A' ∪ B') C' D'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q :=
  abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' D D' _ _ _
    (card_symmDiff_union_le_real A A' B B') le_rfl le_rfl

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `tripartiteInformation` with `A ∪ B` left slot:**
`|I₃(A ∪ B : C : D) - I₃(A' ∪ B' : C' : D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_tripartiteInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |tripartiteInformation Ω (A ∪ B) C D -
        tripartiteInformation Ω (A' ∪ B') C' D'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' D D' _ _ _
    (card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff D D') S₄ R₄ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Joint (`A ∪ B` left, `A ∩ B` conditioner) singleton-entropy perturbation bound for
`conditionalMutualInformation`:**
Since both `A ∪ B` (weight `2`) and `A ∩ B` (weight `2`) depend on `(A, B)`, their combined weight
on `(A ∆ A', B ∆ B')` is `2 + 2 = 4` while `C ∆ C'` carries weight `2`:
`|I_Ω(A ∪ B : C | A ∩ B) - I_Ω(A' ∪ B' : C' | A' ∩ B')| ≤
  4 * ((∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})) + 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_conditionalMutualInformation_union_left_inter_cond_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (A ∪ B) C (A ∩ B) -
        conditionalMutualInformation Ω (A' ∪ B') C' (A' ∩ B')| ≤
      4 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' (A ∩ B) (A' ∩ B') _ _ _
    (sum_singleton_symmDiff_union_le Ω hΩ A A' B B') le_rfl
    (sum_singleton_symmDiff_inter_le Ω hΩ A A' B B')
  linarith

/-- **Joint (`A ∪ B` left, `A ∩ B` conditioner) cardinality perturbation bound for
`conditionalMutualInformation`:**
`|I_Ω(A ∪ B : C | A ∩ B) - I_Ω(A' ∪ B' : C' | A' ∩ B')| ≤
  (4 * (|A ∆ A'| + |B ∆ B'|) + 2 * |C ∆ C'|) * log q`. -/
theorem abs_conditionalMutualInformation_union_left_inter_cond_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (A ∪ B) C (A ∩ B) -
        conditionalMutualInformation Ω (A' ∪ B') C' (A' ∩ B')| ≤
      (4 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card) +
        2 * (symmDiff C C').card) * Real.log q := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' (A ∩ B) (A' ∩ B') _ _ _
    (card_symmDiff_union_le_real A A' B B') le_rfl
    (card_symmDiff_inter_le_real A A' B B')
  linarith

set_option linter.style.longLine false in
/-- **Three-box `properBox₃` bound on joint (`A ∪ B` left, `A ∩ B` conditioner)
`conditionalMutualInformation` perturbation:**
`|I_Ω(A ∪ B : C | A ∩ B) - I_Ω(A' ∪ B' : C' | A' ∩ B')| ≤
  (4 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (4 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_conditionalMutualInformation_union_left_inter_cond_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |conditionalMutualInformation Ω (A ∪ B) C (A ∩ B) -
        conditionalMutualInformation Ω (A' ∪ B') C' (A' ∩ B')| ≤
      (4 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (4 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') C C' (A ∩ B) (A' ∩ B') _ _ _
    (card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
    (card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
  linarith

/-- **Joint (`A ∪ B` first, `A ∩ B` second) singleton-entropy perturbation bound for
`tripartiteInformation`:**
`|I₃(A ∪ B : A ∩ B : C) - I₃(A' ∪ B' : A' ∩ B' : C')| ≤
  4 * ((∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})) + 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_tripartiteInformation_union_inter_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A ∪ B) (A ∩ B) C -
        tripartiteInformation Ω (A' ∪ B') (A' ∩ B') C'| ≤
      4 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (A ∪ B) (A' ∪ B') (A ∩ B) (A' ∩ B') C C' _ _ _
    (sum_singleton_symmDiff_union_le Ω hΩ A A' B B')
    (sum_singleton_symmDiff_inter_le Ω hΩ A A' B B') le_rfl
  linarith

/-- **Joint (`A ∪ B` first, `A ∩ B` second) cardinality perturbation bound for
`tripartiteInformation`:**
`|I₃(A ∪ B : A ∩ B : C) - I₃(A' ∪ B' : A' ∩ B' : C')| ≤
  (4 * (|A ∆ A'| + |B ∆ B'|) + 2 * |C ∆ C'|) * log q`. -/
theorem abs_tripartiteInformation_union_inter_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A ∪ B) (A ∩ B) C -
        tripartiteInformation Ω (A' ∪ B') (A' ∩ B') C'| ≤
      (4 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card) +
        2 * (symmDiff C C').card) * Real.log q := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') (A ∩ B) (A' ∩ B') C C' _ _ _
    (card_symmDiff_union_le_real A A' B B')
    (card_symmDiff_inter_le_real A A' B B') le_rfl
  linarith

set_option linter.style.longLine false in
/-- **Three-box `properBox₃` bound on joint (`A ∪ B` first, `A ∩ B` second)
`tripartiteInformation` perturbation:**
`|I₃(A ∪ B : A ∩ B : C) - I₃(A' ∪ B' : A' ∩ B' : C')| ≤
  (4 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (4 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_tripartiteInformation_union_inter_left_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |tripartiteInformation Ω (A ∪ B) (A ∩ B) C -
        tripartiteInformation Ω (A' ∪ B') (A' ∩ B') C'| ≤
      (4 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (4 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (A ∪ B) (A' ∪ B') (A ∩ B) (A' ∩ B') C C' _ _ _
    (card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
  linarith

/-! ## (52) Symmetric-Difference & Relative-Complement Lattice-Absorption Sharpening and Binary
`∆`/`\` CMI & Tripartite Perturbation Stability -/

/-- **Lattice-inclusion collapse of `S_Ω(A \ B | A ∆ B)`:**
Because `A \ B ⊆ A ∆ B`, `(A \ B) ∪ (A ∆ B) = A ∆ B` and therefore
`conditionalEntropy Ω (A \ B) (symmDiff A B) = 0` identically. -/
theorem conditionalEntropy_sdiff_symmDiff_eq_zero
    {q : ℕ} (Ω : State L q) (A B : Finset (Vertex L)) :
    conditionalEntropy Ω (A \ B) (symmDiff A B) = 0 := by
  unfold conditionalEntropy
  have hsub : A \ B ⊆ symmDiff A B :=
    fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx))
  rw [Finset.union_eq_right.mpr hsub, sub_self]

/-- **Lattice-absorption reduction of `I_Ω(A ∆ B : A \ B)`:**
Because `A \ B ⊆ A ∆ B`, `(A ∆ B) ∪ (A \ B) = A ∆ B` and `S_Ω(A ∆ B)` cancels in
`I_Ω(A ∆ B : A \ B) = S_Ω(A ∆ B) + S_Ω(A \ B) - S_Ω((A ∆ B) ∪ (A \ B)) = S_Ω(A \ B)`. -/
theorem mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff
    {q : ℕ} (Ω : State L q) (A B : Finset (Vertex L)) :
    mutualInformation Ω (symmDiff A B) (A \ B) = vonNeumannEntropy Ω (A \ B) := by
  unfold mutualInformation
  have hsub : A \ B ⊆ symmDiff A B :=
    fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx))
  rw [Finset.union_eq_left.mpr hsub]
  ring

/-- **Absorption-sharpened weight-2 singleton-entropy bound for `S_Ω(A ∆ B | A \ B)`:**
Using `(A ∆ B) ∪ (A \ B) = A ∆ B` to expand `S_Ω(A ∆ B | A \ B) = S_Ω(A ∆ B) - S_Ω(A \ B)`
sharpens Section `(49)`'s generic combinator weight `1 + 2 = 3` down to weight `1 + 1 = 2`:
`|S_Ω(A ∆ B | A \ B) - S_Ω(A' ∆ B' | A' \ B')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x}))`. -/
theorem abs_conditionalEntropy_symmDiff_sdiff_sub_le_two_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω (symmDiff A B) (A \ B) -
        conditionalEntropy Ω (symmDiff A' B') (A' \ B')| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) := by
  have habs : symmDiff A B ∪ (A \ B) = symmDiff A B :=
    Finset.union_eq_left.mpr
      (fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx)))
  have habs' : symmDiff A' B' ∪ (A' \ B') = symmDiff A' B' :=
    Finset.union_eq_left.mpr
      (fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx)))
  have hrew : conditionalEntropy Ω (symmDiff A B) (A \ B) -
      conditionalEntropy Ω (symmDiff A' B') (A' \ B') =
      (vonNeumannEntropy Ω (symmDiff A B) - vonNeumannEntropy Ω (symmDiff A' B')) -
        (vonNeumannEntropy Ω (A \ B) - vonNeumannEntropy Ω (A' \ B')) := by
    unfold conditionalEntropy
    rw [habs, habs']
    ring
  rw [hrew]
  have htri := abs_sub
    (vonNeumannEntropy Ω (symmDiff A B) - vonNeumannEntropy Ω (symmDiff A' B'))
    (vonNeumannEntropy Ω (A \ B) - vonNeumannEntropy Ω (A' \ B'))
  have hs := abs_vonNeumannEntropy_symmDiff_sub_le_sum_singleton Ω hΩ A A' B B'
  have hd := abs_vonNeumannEntropy_sdiff_sub_le_sum_singleton Ω hΩ A A' B B'
  linarith

/-- **Absorption-sharpened weight-2 cardinality bound for `S_Ω(A ∆ B | A \ B)`:**
Using `(A ∆ B) ∪ (A \ B) = A ∆ B` sharpens the generic weight `1 + 2 = 3` down to weight `2`:
`|S_Ω(A ∆ B | A \ B) - S_Ω(A' ∆ B' | A' \ B')| ≤ 2 * (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_conditionalEntropy_symmDiff_sdiff_sub_le_two_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω (symmDiff A B) (A \ B) -
        conditionalEntropy Ω (symmDiff A' B') (A' \ B')| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q := by
  have habs : symmDiff A B ∪ (A \ B) = symmDiff A B :=
    Finset.union_eq_left.mpr
      (fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx)))
  have habs' : symmDiff A' B' ∪ (A' \ B') = symmDiff A' B' :=
    Finset.union_eq_left.mpr
      (fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx)))
  have hrew : conditionalEntropy Ω (symmDiff A B) (A \ B) -
      conditionalEntropy Ω (symmDiff A' B') (A' \ B') =
      (vonNeumannEntropy Ω (symmDiff A B) - vonNeumannEntropy Ω (symmDiff A' B')) -
        (vonNeumannEntropy Ω (A \ B) - vonNeumannEntropy Ω (A' \ B')) := by
    unfold conditionalEntropy
    rw [habs, habs']
    ring
  rw [hrew]
  have htri := abs_sub
    (vonNeumannEntropy Ω (symmDiff A B) - vonNeumannEntropy Ω (symmDiff A' B'))
    (vonNeumannEntropy Ω (A \ B) - vonNeumannEntropy Ω (A' \ B'))
  have hs := abs_vonNeumannEntropy_symmDiff_sub_le_card Ω hΩ A A' B B'
  have hd := abs_vonNeumannEntropy_sdiff_sub_le_card Ω hΩ A A' B B'
  linarith

set_option linter.style.longLine false in
/-- **Absorption-sharpened weight-2 `properBox₂` bound on `S_Ω(A ∆ B | A \ B)` perturbation:**
Using `(A ∆ B) ∪ (A \ B) = A ∆ B` sharpens the generic weight-3 bound to weight `2`:
`|S_Ω(A ∆ B | A \ B) - S_Ω(A' ∆ B' | A' \ B')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_conditionalEntropy_symmDiff_sdiff_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |conditionalEntropy Ω (symmDiff A B) (A \ B) -
        conditionalEntropy Ω (symmDiff A' B') (A' \ B')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have habs : symmDiff A B ∪ (A \ B) = symmDiff A B :=
    Finset.union_eq_left.mpr
      (fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx)))
  have habs' : symmDiff A' B' ∪ (A' \ B') = symmDiff A' B' :=
    Finset.union_eq_left.mpr
      (fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx)))
  have hrew : conditionalEntropy Ω (symmDiff A B) (A \ B) -
      conditionalEntropy Ω (symmDiff A' B') (A' \ B') =
      (vonNeumannEntropy Ω (symmDiff A B) - vonNeumannEntropy Ω (symmDiff A' B')) -
        (vonNeumannEntropy Ω (A \ B) - vonNeumannEntropy Ω (A' \ B')) := by
    unfold conditionalEntropy
    rw [habs, habs']
    ring
  rw [hrew]
  have htri := abs_sub
    (vonNeumannEntropy Ω (symmDiff A B) - vonNeumannEntropy Ω (symmDiff A' B'))
    (vonNeumannEntropy Ω (A \ B) - vonNeumannEntropy Ω (A' \ B'))
  have hs := abs_vonNeumannEntropy_symmDiff_sub_le_add_min_colRow_log_bdry_of_properBox₂ Ω hΩ
    A A' B B' S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂
  have hd := abs_vonNeumannEntropy_sdiff_sub_le_add_min_colRow_log_bdry_of_properBox₂ Ω hΩ
    A A' B B' S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂
  linarith

/-- **Absorption-sharpened weight-1 singleton-entropy bound for `I_Ω(A ∆ B : A \ B)`:**
Using `I_Ω(A ∆ B : A \ B) = S_Ω(A \ B)` sharpens Section `(49)`'s generic weight `2 + 2 = 4` by a
factor of `4×` down to weight `1`:
`|I_Ω(A ∆ B : A \ B) - I_Ω(A' ∆ B' : A' \ B')| ≤
  (∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})`. -/
theorem abs_mutualInformation_symmDiff_sdiff_sub_le_sum_singleton_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω (symmDiff A B) (A \ B) -
        mutualInformation Ω (symmDiff A' B') (A' \ B')| ≤
      (∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} := by
  rw [mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff,
    mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff]
  exact abs_vonNeumannEntropy_sdiff_sub_le_sum_singleton Ω hΩ A A' B B'

/-- **Absorption-sharpened weight-1 cardinality bound for `I_Ω(A ∆ B : A \ B)`:**
Using `I_Ω(A ∆ B : A \ B) = S_Ω(A \ B)` sharpens the generic weight `2 + 2 = 4` by `4×` to
weight `1`:
`|I_Ω(A ∆ B : A \ B) - I_Ω(A' ∆ B' : A' \ B')| ≤ (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_mutualInformation_symmDiff_sdiff_sub_le_card_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω (symmDiff A B) (A \ B) -
        mutualInformation Ω (symmDiff A' B') (A' \ B')| ≤
      (((symmDiff A A').card : ℝ) + (symmDiff B B').card) * Real.log q := by
  rw [mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff,
    mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff]
  exact abs_vonNeumannEntropy_sdiff_sub_le_card Ω hΩ A A' B B'

set_option linter.style.longLine false in
/-- **Absorption-sharpened weight-1 `properBox₂` bound on `I_Ω(A ∆ B : A \ B)` perturbation:**
Using `I_Ω(A ∆ B : A \ B) = S_Ω(A \ B)` sharpens the generic weight-4 bound by `4×` to weight `1`:
`|I_Ω(A ∆ B : A \ B) - I_Ω(A' ∆ B' : A' \ B')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_mutualInformation_symmDiff_sdiff_sub_le_add_min_colRow_log_bdry_of_properBox₂_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |mutualInformation Ω (symmDiff A B) (A \ B) -
        mutualInformation Ω (symmDiff A' B') (A' \ B')| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  rw [mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff,
    mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff]
  exact abs_vonNeumannEntropy_sdiff_sub_le_add_min_colRow_log_bdry_of_properBox₂ Ω hΩ
    A A' B B' S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂

/-- **Lattice-inclusion collapse of `I_Ω(A \ B : C | A ∆ B)`:**
Because `A \ B ⊆ A ∆ B`, `conditionalMutualInformation Ω (A \ B) C (symmDiff A B) = 0`
identically. -/
theorem conditionalMutualInformation_sdiff_left_symmDiff_cond_eq_zero
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω (A \ B) C (symmDiff A B) = 0 :=
  conditionalMutualInformation_subset_left Ω
    (fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx)))

/-- **Symmetric lattice-inclusion collapse of `I_Ω(C : A \ B | A ∆ B)`:**
Because `A \ B ⊆ A ∆ B`, `conditionalMutualInformation Ω C (A \ B) (symmDiff A B) = 0`
identically. -/
theorem conditionalMutualInformation_sdiff_right_symmDiff_cond_eq_zero
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω C (A \ B) (symmDiff A B) = 0 :=
  conditionalMutualInformation_subset_right Ω
    (fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx)))

/-- **Lattice-absorption reduction of `I₃(A \ B : C : A ∆ B)`:**
Because `I_Ω(A \ B : C | A ∆ B) = 0`,
`tripartiteInformation Ω (A \ B) C (symmDiff A B) = I_Ω(A \ B : C)`. -/
theorem tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω (A \ B) C (symmDiff A B) = mutualInformation Ω (A \ B) C := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation,
    conditionalMutualInformation_sdiff_left_symmDiff_cond_eq_zero, sub_zero]

/-- **Lattice-absorption reduction of `I_Ω(C : A ∆ B | A \ B)`:**
Because `(A ∆ B) ∪ (A \ B) = A ∆ B`,
`I_Ω(C : A ∆ B | A \ B) = S_Ω(C | A \ B) - S_Ω(C | A ∆ B)`. -/
theorem conditionalMutualInformation_symmDiff_right_sdiff_cond_eq_sub_conditionalEntropy
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω C (symmDiff A B) (A \ B) =
      conditionalEntropy Ω C (A \ B) - conditionalEntropy Ω C (symmDiff A B) := by
  unfold conditionalMutualInformation
  have habs : symmDiff A B ∪ (A \ B) = symmDiff A B :=
    Finset.union_eq_left.mpr
      (fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx)))
  rw [habs]

/-- **Symmetric lattice-absorption reduction of `I_Ω(A ∆ B : C | A \ B)`:**
Because `(A ∆ B) ∪ (A \ B) = A ∆ B`,
`I_Ω(A ∆ B : C | A \ B) = S_Ω(C | A \ B) - S_Ω(C | A ∆ B)`. -/
theorem conditionalMutualInformation_symmDiff_left_sdiff_cond_eq_sub_conditionalEntropy
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω (symmDiff A B) C (A \ B) =
      conditionalEntropy Ω C (A \ B) - conditionalEntropy Ω C (symmDiff A B) := by
  rw [conditionalMutualInformation_comm,
    conditionalMutualInformation_symmDiff_right_sdiff_cond_eq_sub_conditionalEntropy]

/-- **Lattice-absorption reduction of `I₃(C : A \ B : A ∆ B)`:**
Because `I_Ω(C : A \ B | A ∆ B) = 0`,
`tripartiteInformation Ω C (A \ B) (symmDiff A B) = I_Ω(C : A \ B)`. -/
theorem tripartiteInformation_sdiff_symmDiff_right_eq_mutualInformation_sdiff_right
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω C (A \ B) (symmDiff A B) = mutualInformation Ω C (A \ B) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation,
    conditionalMutualInformation_sdiff_right_symmDiff_cond_eq_zero, sub_zero]

/-- **Absorption-sharpened weight-`[2, 2, 2]` singleton-entropy bound for
`I₃(A \ B : C : A ∆ B)`:**
Using `I₃(A \ B : C : A ∆ B) = I_Ω(A \ B : C)` sharpens the generic 3-slot combinator's `(A, B)`
weights from `2 + 2 = 4` down to `2`:
`|I₃(A \ B : C : A ∆ B) - I₃(A' \ B' : C' : A' ∆ B')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) + ∑ x ∈ C ∆ C', S_Ω({x}))`. -/
theorem abs_tripartiteInformation_sdiff_symmDiff_sub_le_sum_singleton_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A \ B) C (symmDiff A B) -
        tripartiteInformation Ω (A' \ B') C' (symmDiff A' B')| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) := by
  rw [tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left,
    tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left]
  exact abs_mutualInformation_sdiff_left_sub_le_sum_singleton Ω hΩ A A' B B' C C'

/-- **Absorption-sharpened weight-`[2, 2, 2]` cardinality bound for `I₃(A \ B : C : A ∆ B)`:**
`|I₃(A \ B : C : A ∆ B) - I₃(A' \ B' : C' : A' ∆ B')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) * log q`. -/
theorem abs_tripartiteInformation_sdiff_symmDiff_sub_le_card_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A \ B) C (symmDiff A B) -
        tripartiteInformation Ω (A' \ B') C' (symmDiff A' B')| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card) * Real.log q := by
  rw [tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left,
    tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left]
  exact abs_mutualInformation_sdiff_left_sub_le_card Ω hΩ A A' B B' C C'

set_option linter.style.longLine false in
/-- **Absorption-sharpened weight-`[2, 2, 2]` `properBox₃` bound on `I₃(A \ B : C : A ∆ B)`
perturbation:**
`|I₃(A \ B : C : A ∆ B) - I₃(A' \ B' : C' : A' ∆ B')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_tripartiteInformation_sdiff_symmDiff_sub_le_add_two_min_colRow_log_bdry_of_properBox₃_sharp
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |tripartiteInformation Ω (A \ B) C (symmDiff A B) -
        tripartiteInformation Ω (A' \ B') C' (symmDiff A' B')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  rw [tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left,
    tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left]
  exact abs_mutualInformation_sdiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃ Ω hΩ
    A A' B B' C C' S₁ R₁ S₂ R₂ S₃ R₃
    hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂ hproperS₃ hproperR₃ hCS₃ hCR₃

/-- **Lattice-absorption reduction of `I₃(C : A ∆ B : A \ B)`:**
Because `(A ∆ B) ∪ (A \ B) = A ∆ B`, `I_Ω(C : A ∆ B)` cancels in
`I₃(C : A ∆ B : A \ B) = I_Ω(C : A ∆ B) + I_Ω(C : A \ B) - I_Ω(C : (A ∆ B) ∪ (A \ B))`. -/
theorem tripartiteInformation_symmDiff_sdiff_right_eq_mutualInformation_sdiff_right
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω C (symmDiff A B) (A \ B) = mutualInformation Ω C (A \ B) := by
  unfold tripartiteInformation
  have habs : symmDiff A B ∪ (A \ B) = symmDiff A B :=
    Finset.union_eq_left.mpr
      (fun _ hx => Finset.mem_symmDiff.mpr (Or.inl (Finset.mem_sdiff.mp hx)))
  rw [habs]
  ring

/-- **Singleton-entropy perturbation bound for `conditionalMutualInformation` with `A ∆ B` left
slot:**
`|I_Ω(A ∆ B : C | D) - I_Ω(A' ∆ B' : C' | D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_symmDiff_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (symmDiff A B) C D -
        conditionalMutualInformation Ω (symmDiff A' B') C' D'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) :=
  abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' D D' _ _ _
    (sum_singleton_symmDiff_symmDiff_le Ω hΩ A A' B B') le_rfl le_rfl

/-- **Cardinality perturbation bound for `conditionalMutualInformation` with `A ∆ B` left slot:**
`|I_Ω(A ∆ B : C | D) - I_Ω(A' ∆ B' : C' | D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_conditionalMutualInformation_symmDiff_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (symmDiff A B) C D -
        conditionalMutualInformation Ω (symmDiff A' B') C' D'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q :=
  abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' D D' _ _ _
    (card_symmDiff_symmDiff_le_real A A' B B') le_rfl le_rfl

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `conditionalMutualInformation` with `A ∆ B` left slot:**
`|I_Ω(A ∆ B : C | D) - I_Ω(A' ∆ B' : C' | D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_conditionalMutualInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |conditionalMutualInformation Ω (symmDiff A B) C D -
        conditionalMutualInformation Ω (symmDiff A' B') C' D'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' D D' _ _ _
    (card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff D D') S₄ R₄ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Singleton-entropy perturbation bound for `conditionalMutualInformation` with `A \ B` left
slot:**
`|I_Ω(A \ B : C | D) - I_Ω(A' \ B' : C' | D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_sdiff_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (A \ B) C D -
        conditionalMutualInformation Ω (A' \ B') C' D'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) :=
  abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (A \ B) (A' \ B') C C' D D' _ _ _
    (sum_singleton_symmDiff_sdiff_le Ω hΩ A A' B B') le_rfl le_rfl

/-- **Cardinality perturbation bound for `conditionalMutualInformation` with `A \ B` left slot:**
`|I_Ω(A \ B : C | D) - I_Ω(A' \ B' : C' | D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_conditionalMutualInformation_sdiff_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (A \ B) C D -
        conditionalMutualInformation Ω (A' \ B') C' D'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q :=
  abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (A \ B) (A' \ B') C C' D D' _ _ _
    (card_symmDiff_sdiff_le_real A A' B B') le_rfl le_rfl

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `conditionalMutualInformation` with `A \ B` left slot:**
`|I_Ω(A \ B : C | D) - I_Ω(A' \ B' : C' | D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_conditionalMutualInformation_sdiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |conditionalMutualInformation Ω (A \ B) C D -
        conditionalMutualInformation Ω (A' \ B') C' D'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (A \ B) (A' \ B') C C' D D' _ _ _
    (card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff D D') S₄ R₄ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Singleton-entropy perturbation bound for `conditionalMutualInformation` with `C ∆ D`
conditioner:**
`|I_Ω(A : B | C ∆ D) - I_Ω(A' : B' | C' ∆ D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_symmDiff_cond_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B (symmDiff C D) -
        conditionalMutualInformation Ω A' B' (symmDiff C' D')| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    A A' B B' (symmDiff C D) (symmDiff C' D') _ _ _
    le_rfl le_rfl (sum_singleton_symmDiff_symmDiff_le Ω hΩ C C' D D')
  linarith

/-- **Cardinality perturbation bound for `conditionalMutualInformation` with `C ∆ D` conditioner:**
`|I_Ω(A : B | C ∆ D) - I_Ω(A' : B' | C' ∆ D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_conditionalMutualInformation_symmDiff_cond_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B (symmDiff C D) -
        conditionalMutualInformation Ω A' B' (symmDiff C' D')| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    A A' B B' (symmDiff C D) (symmDiff C' D') _ _ _
    le_rfl le_rfl (card_symmDiff_symmDiff_le_real C C' D D')
  linarith

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `conditionalMutualInformation` with `C ∆ D` conditioner:**
`|I_Ω(A : B | C ∆ D) - I_Ω(A' : B' | C' ∆ D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_conditionalMutualInformation_symmDiff_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |conditionalMutualInformation Ω A B (symmDiff C D) -
        conditionalMutualInformation Ω A' B' (symmDiff C' D')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    A A' B B' (symmDiff C D) (symmDiff C' D') _ _ _
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff A A') S₁ R₁ hproperS₁ hproperR₁ hAS₁ hAR₁)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff B B') S₂ R₂ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂ C C' D D' S₃ R₃ S₄ R₄
      hproperS₃ hproperR₃ hCS₃ hCR₃ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Singleton-entropy perturbation bound for `conditionalMutualInformation` with `C \ D`
conditioner:**
`|I_Ω(A : B | C \ D) - I_Ω(A' : B' | C' \ D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_conditionalMutualInformation_sdiff_cond_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B (C \ D) -
        conditionalMutualInformation Ω A' B' (C' \ D')| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    A A' B B' (C \ D) (C' \ D') _ _ _
    le_rfl le_rfl (sum_singleton_symmDiff_sdiff_le Ω hΩ C C' D D')
  linarith

/-- **Cardinality perturbation bound for `conditionalMutualInformation` with `C \ D` conditioner:**
`|I_Ω(A : B | C \ D) - I_Ω(A' : B' | C' \ D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_conditionalMutualInformation_sdiff_cond_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B (C \ D) -
        conditionalMutualInformation Ω A' B' (C' \ D')| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    A A' B B' (C \ D) (C' \ D') _ _ _
    le_rfl le_rfl (card_symmDiff_sdiff_le_real C C' D D')
  linarith

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `conditionalMutualInformation` with `C \ D` conditioner:**
`|I_Ω(A : B | C \ D) - I_Ω(A' : B' | C' \ D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_conditionalMutualInformation_sdiff_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |conditionalMutualInformation Ω A B (C \ D) -
        conditionalMutualInformation Ω A' B' (C' \ D')| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    A A' B B' (C \ D) (C' \ D') _ _ _
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff A A') S₁ R₁ hproperS₁ hproperR₁ hAS₁ hAR₁)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff B B') S₂ R₂ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂ C C' D D' S₃ R₃ S₄ R₄
      hproperS₃ hproperR₃ hCS₃ hCR₃ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Singleton-entropy perturbation bound for `tripartiteInformation` with `A ∆ B` left slot:**
`|I₃(A ∆ B : C : D) - I₃(A' ∆ B' : C' : D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_tripartiteInformation_symmDiff_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |tripartiteInformation Ω (symmDiff A B) C D -
        tripartiteInformation Ω (symmDiff A' B') C' D'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) :=
  abs_tripartiteInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' D D' _ _ _
    (sum_singleton_symmDiff_symmDiff_le Ω hΩ A A' B B') le_rfl le_rfl

/-- **Cardinality perturbation bound for `tripartiteInformation` with `A ∆ B` left slot:**
`|I₃(A ∆ B : C : D) - I₃(A' ∆ B' : C' : D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_tripartiteInformation_symmDiff_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |tripartiteInformation Ω (symmDiff A B) C D -
        tripartiteInformation Ω (symmDiff A' B') C' D'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q :=
  abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' D D' _ _ _
    (card_symmDiff_symmDiff_le_real A A' B B') le_rfl le_rfl

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `tripartiteInformation` with `A ∆ B` left slot:**
`|I₃(A ∆ B : C : D) - I₃(A' ∆ B' : C' : D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_tripartiteInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |tripartiteInformation Ω (symmDiff A B) C D -
        tripartiteInformation Ω (symmDiff A' B') C' D'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' D D' _ _ _
    (card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff D D') S₄ R₄ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Singleton-entropy perturbation bound for `tripartiteInformation` with `A \ B` left slot:**
`|I₃(A \ B : C : D) - I₃(A' \ B' : C' : D')| ≤
  2 * ((∑ x ∈ A ∆ A', S_Ω({x})) + (∑ x ∈ B ∆ B', S_Ω({x})) +
    (∑ x ∈ C ∆ C', S_Ω({x})) + ∑ x ∈ D ∆ D', S_Ω({x}))`. -/
theorem abs_tripartiteInformation_sdiff_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A \ B) C D -
        tripartiteInformation Ω (A' \ B') C' D'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff D D', vonNeumannEntropy Ω {x}) :=
  abs_tripartiteInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (A \ B) (A' \ B') C C' D D' _ _ _
    (sum_singleton_symmDiff_sdiff_le Ω hΩ A A' B B') le_rfl le_rfl

/-- **Cardinality perturbation bound for `tripartiteInformation` with `A \ B` left slot:**
`|I₃(A \ B : C : D) - I₃(A' \ B' : C' : D')| ≤
  2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'| + |D ∆ D'|) * log q`. -/
theorem abs_tripartiteInformation_sdiff_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L)) :
    |tripartiteInformation Ω (A \ B) C D -
        tripartiteInformation Ω (A' \ B') C' D'| ≤
      2 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card +
        (symmDiff C C').card + (symmDiff D D').card) * Real.log q :=
  abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (A \ B) (A' \ B') C C' D D' _ _ _
    (card_symmDiff_sdiff_le_real A A' B B') le_rfl le_rfl

set_option linter.style.longLine false in
/-- **Four-box `properBox₄` bound on `tripartiteInformation` with `A \ B` left slot:**
`|I₃(A \ B : C : D) - I₃(A' \ B' : C' : D')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C') +
    (2 * min(|S₄|, |R₄|) * log q) * boundary (D ∆ D')`. -/
theorem abs_tripartiteInformation_sdiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' D D' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ S₄ R₄ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃)
    (hproperS₄ : ∃ j₀ : Fin L, j₀ ∉ S₄) (hproperR₄ : ∃ i₀ : Fin L, i₀ ∉ R₄)
    (hDS₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → j ∈ S₄)
    (hDR₄ : ∀ i j : Fin L, (i, j) ∈ symmDiff D D' → i ∈ R₄) :
    |tripartiteInformation Ω (A \ B) C D -
        tripartiteInformation Ω (A' \ B') C' D'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') +
        (2 * min (S₄.card : ℝ) (R₄.card : ℝ) * Real.log q) * boundary (symmDiff D D') := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (A \ B) (A' \ B') C C' D D' _ _ _
    (card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff D D') S₄ R₄ hproperS₄ hproperR₄ hDS₄ hDR₄)
  linarith

/-- **Joint (`A ∆ B` left, `A \ B` conditioner) singleton-entropy perturbation bound for
`conditionalMutualInformation`:**
Since both `A ∆ B` (weight `2`) and `A \ B` (weight `2`) depend on `(A, B)`, their combined weight
on `(A ∆ A', B ∆ B')` is `2 + 2 = 4` while `C ∆ C'` carries weight `2`:
`|I_Ω(A ∆ B : C | A \ B) - I_Ω(A' ∆ B' : C' | A' \ B')| ≤
  4 * ((∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})) + 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_conditionalMutualInformation_symmDiff_left_sdiff_cond_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (symmDiff A B) C (A \ B) -
        conditionalMutualInformation Ω (symmDiff A' B') C' (A' \ B')| ≤
      4 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' (A \ B) (A' \ B') _ _ _
    (sum_singleton_symmDiff_symmDiff_le Ω hΩ A A' B B') le_rfl
    (sum_singleton_symmDiff_sdiff_le Ω hΩ A A' B B')
  linarith

/-- **Joint (`A ∆ B` left, `A \ B` conditioner) cardinality perturbation bound for
`conditionalMutualInformation`:**
`|I_Ω(A ∆ B : C | A \ B) - I_Ω(A' ∆ B' : C' | A' \ B')| ≤
  (4 * (|A ∆ A'| + |B ∆ B'|) + 2 * |C ∆ C'|) * log q`. -/
theorem abs_conditionalMutualInformation_symmDiff_left_sdiff_cond_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω (symmDiff A B) C (A \ B) -
        conditionalMutualInformation Ω (symmDiff A' B') C' (A' \ B')| ≤
      (4 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card) +
        2 * (symmDiff C C').card) * Real.log q := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' (A \ B) (A' \ B') _ _ _
    (card_symmDiff_symmDiff_le_real A A' B B') le_rfl
    (card_symmDiff_sdiff_le_real A A' B B')
  linarith

set_option linter.style.longLine false in
/-- **Three-box `properBox₃` bound on joint (`A ∆ B` left, `A \ B` conditioner)
`conditionalMutualInformation` perturbation:**
`|I_Ω(A ∆ B : C | A \ B) - I_Ω(A' ∆ B' : C' | A' \ B')| ≤
  (4 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (4 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_conditionalMutualInformation_symmDiff_left_sdiff_cond_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |conditionalMutualInformation Ω (symmDiff A B) C (A \ B) -
        conditionalMutualInformation Ω (symmDiff A' B') C' (A' \ B')| ≤
      (4 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (4 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_conditionalMutualInformation_three_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') C C' (A \ B) (A' \ B') _ _ _
    (card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
    (card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
  linarith

/-- **Joint (`A ∆ B` first, `A \ B` second) singleton-entropy perturbation bound for
`tripartiteInformation`:**
`|I₃(A ∆ B : A \ B : C) - I₃(A' ∆ B' : A' \ B' : C')| ≤
  4 * ((∑ x ∈ A ∆ A', S_Ω({x})) + ∑ x ∈ B ∆ B', S_Ω({x})) + 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_tripartiteInformation_symmDiff_sdiff_left_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω (symmDiff A B) (A \ B) C -
        tripartiteInformation Ω (symmDiff A' B') (A' \ B') C'| ≤
      4 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_sum_singleton_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') (A \ B) (A' \ B') C C' _ _ _
    (sum_singleton_symmDiff_symmDiff_le Ω hΩ A A' B B')
    (sum_singleton_symmDiff_sdiff_le Ω hΩ A A' B B') le_rfl
  linarith

/-- **Joint (`A ∆ B` first, `A \ B` second) cardinality perturbation bound for
`tripartiteInformation`:**
`|I₃(A ∆ B : A \ B : C) - I₃(A' ∆ B' : A' \ B' : C')| ≤
  (4 * (|A ∆ A'| + |B ∆ B'|) + 2 * |C ∆ C'|) * log q`. -/
theorem abs_tripartiteInformation_symmDiff_sdiff_left_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω (symmDiff A B) (A \ B) C -
        tripartiteInformation Ω (symmDiff A' B') (A' \ B') C'| ≤
      (4 * (((symmDiff A A').card : ℝ) + (symmDiff B B').card) +
        2 * (symmDiff C C').card) * Real.log q := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') (A \ B) (A' \ B') C C' _ _ _
    (card_symmDiff_symmDiff_le_real A A' B B')
    (card_symmDiff_sdiff_le_real A A' B B') le_rfl
  linarith

set_option linter.style.longLine false in
/-- **Three-box `properBox₃` bound on joint (`A ∆ B` first, `A \ B` second)
`tripartiteInformation` perturbation:**
`|I₃(A ∆ B : A \ B : C) - I₃(A' ∆ B' : A' \ B' : C')| ≤
  (4 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (4 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_tripartiteInformation_symmDiff_sdiff_left_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hAS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hAR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hBS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hBR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hCS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hCR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |tripartiteInformation Ω (symmDiff A B) (A \ B) C -
        tripartiteInformation Ω (symmDiff A' B') (A' \ B') C'| ≤
      (4 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (4 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have h0 := abs_tripartiteInformation_three_sub_le_of_card_le Ω hΩ
    (symmDiff A B) (symmDiff A' B') (A \ B) (A' \ B') C C' _ _ _
    (card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂ A A' B B' S₁ R₁ S₂ R₂
      hproperS₁ hproperR₁ hAS₁ hAR₁ hproperS₂ hproperR₂ hBS₂ hBR₂)
    (card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
      (symmDiff C C') S₃ R₃ hproperS₃ hproperR₃ hCS₃ hCR₃)
  linarith


/-! ## Tests and controls (Lattice-Absorption & Binary Perturbation) -/

-- Nonzero binary symmetric-difference (`symmDiff`) entropy perturbation witness at `L = 2` on
-- `bellGridState`: `A : ∅ → {(0, 1)}` (`A ∆ A' = {(0, 1)} ⊆ {0} × {1}`) and `B : ∅ → ∅`
-- (`B ∆ B' = ∅ ⊆ {0} × {0}`), where `S_Ω(∅ ∆ ∅) = 0` and `S_Ω({(0, 1)} ∆ ∅) = log 2`, proving
-- both the exact nonzero shift `log 2` and the `properBox₂` boundary upper bound.
set_option linter.style.longLine false in
example :
    |vonNeumannEntropy bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) -
        vonNeumannEntropy bellGridState
          (symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))| =
        Real.log 2 ∧
      |vonNeumannEntropy bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) -
        vonNeumannEntropy bellGridState
          (symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))| ≤
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) := by
  refine ⟨?_,
    abs_vonNeumannEntropy_symmDiff_sub_le_add_min_colRow_log_bdry_of_properBox₂
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  have hs : symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hs' : symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [hs, hs', vonNeumannEntropy_empty bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero joint (`symmDiff` subject, `sdiff` conditioner) conditional-entropy perturbation
-- witness at `L = 2` on `bellGridState`: `A : ∅ → ∅` (`A ∆ A' = ∅ ⊆ {0} × {0}`) and
-- `B : ∅ → {(0, 1)}` (`B ∆ B' = {(0, 1)} ⊆ {0} × {1}`), where `∅ \ {(0, 1)} = ∅` annihilates the
-- conditioner while `∅ ∆ {(0, 1)} = {(0, 1)}` retains `{(0, 1)}` as subject
-- (`S_Ω(∅ | ∅) = 0`, `S_Ω({(0, 1)} | ∅) = log 2`), proving both the exact nonzero shift `log 2`
-- and the weight-3 `properBox₂` boundary upper bound.
set_option linter.style.longLine false in
example :
    |conditionalEntropy bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          ((∅ : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2))) -
        conditionalEntropy bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2)))
          ((∅ : Finset (Vertex 2)) \ ({(0, 1)} : Finset (Vertex 2)))| =
        Real.log 2 ∧
      |conditionalEntropy bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          ((∅ : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2))) -
        conditionalEntropy bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2)))
          ((∅ : Finset (Vertex 2)) \ ({(0, 1)} : Finset (Vertex 2)))| ≤
      (3 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) +
      (3 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) := by
  refine ⟨?_,
    abs_conditionalEntropy_symmDiff_sdiff_sub_le_add_three_min_colRow_log_bdry_of_properBox₂
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  have hs : symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hs' : symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hd : (∅ : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hd' : (∅ : Finset (Vertex 2)) \ ({(0, 1)} : Finset (Vertex 2)) = ∅ := by decide
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [hs, hs', hd, hd', conditionalEntropy_empty_left,
    conditionalEntropy_empty_right bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero three-box (`properBox₃`) mutual-information perturbation witness with `symmDiff` left
-- slot at `L = 2` on `bellGridState`: `A : ∅ → {(0, 1)}`, `B : ∅ → ∅`, and
-- `C : univ → {(0, 1)}ᶜ` (`C ∆ C' = {(0, 1)} ⊆ {0} × {1}`), where `I_Ω(∅ : univ) = 0` and
-- `I_Ω({(0, 1)} : {(0, 1)}ᶜ) = 2 log 2`, proving both the exact nonzero shift `2 log 2` and the
-- `properBox₃` boundary upper bound.
set_option linter.style.longLine false in
example :
    |mutualInformation bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2)) -
        mutualInformation bellGridState
          (symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ| =
        2 * Real.log 2 ∧
      |mutualInformation bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2)) -
        mutualInformation bellGridState
          (symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ) := by
  refine ⟨?_,
    abs_mutualInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  have hs : symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hs' : symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hlog : 0 < 2 * Real.log 2 := mul_pos zero_lt_two (Real.log_pos (by norm_num))
  rw [hs, hs', mutualInformation_empty_left bellGridState bellGridState_norm,
    mutualInformation_compl_right bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero binary intersection (`A ∩ B`) entropy perturbation witness at `L = 2` on
-- `bellGridState`: `A : ∅ → {(0, 1)}` (`A ∆ A' = {(0, 1)} ⊆ {0} × {1}`) and `B : univ → univ`
-- (`B ∆ B' = ∅ ⊆ {0} × {0}`), where `S_Ω(∅ ∩ univ) = 0` and `S_Ω({(0, 1)} ∩ univ) = log 2`,
-- proving both the exact nonzero shift `log 2` and the `properBox₂` boundary upper bound.
set_option linter.style.longLine false in
example :
    |vonNeumannEntropy bellGridState
          ((∅ : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2))) -
        vonNeumannEntropy bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)))| =
        Real.log 2 ∧
      |vonNeumannEntropy bellGridState
          ((∅ : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2))) -
        vonNeumannEntropy bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)))| ≤
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (Finset.univ : Finset (Vertex 2)) (Finset.univ : Finset (Vertex 2))) := by
  refine ⟨?_,
    abs_vonNeumannEntropy_inter_sub_le_add_min_colRow_log_bdry_of_properBox₂
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (Finset.univ : Finset (Vertex 2)) (Finset.univ : Finset (Vertex 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  have hi : (∅ : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)) = ∅ := by decide
  have hi' : ({(0, 1)} : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [hi, hi', vonNeumannEntropy_empty bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero joint (`A ∪ B` subject, `A ∩ B` conditioner) conditional-entropy perturbation witness
-- at `L = 2` on `bellGridState`: `A : ∅ → {(0, 1)}` (`A ∆ A' = {(0, 1)} ⊆ {0} × {1}`) and
-- `B : ∅ → ∅` (`B ∆ B' = ∅ ⊆ {0} × {0}`), where `{(0, 1)} ∩ ∅ = ∅` keeps the conditioner empty
-- while `{(0, 1)} ∪ ∅ = {(0, 1)}` activates the subject (`S_Ω(∅ | ∅) = 0`,
-- `S_Ω({(0, 1)} | ∅) = log 2`), proving both the exact nonzero shift `log 2` and the weight-3
-- `properBox₂` boundary upper bound.
set_option linter.style.longLine false in
example :
    |conditionalEntropy bellGridState
          ((∅ : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          ((∅ : Finset (Vertex 2)) ∩ (∅ : Finset (Vertex 2))) -
        conditionalEntropy bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          (({(0, 1)} : Finset (Vertex 2)) ∩ (∅ : Finset (Vertex 2)))| =
        Real.log 2 ∧
      |conditionalEntropy bellGridState
          ((∅ : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          ((∅ : Finset (Vertex 2)) ∩ (∅ : Finset (Vertex 2))) -
        conditionalEntropy bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          (({(0, 1)} : Finset (Vertex 2)) ∩ (∅ : Finset (Vertex 2)))| ≤
      (3 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (3 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) := by
  refine ⟨?_,
    abs_conditionalEntropy_union_inter_sub_le_add_three_min_colRow_log_bdry_of_properBox₂
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  have hu : (∅ : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hu' : ({(0, 1)} : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hi : (∅ : Finset (Vertex 2)) ∩ (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hi' : ({(0, 1)} : Finset (Vertex 2)) ∩ (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [hu, hu', hi, hi', conditionalEntropy_empty_left,
    conditionalEntropy_empty_right bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero three-box (`properBox₃`) mutual-information perturbation witness with `A ∪ B` left slot
-- at `L = 2` on `bellGridState`: `A : ∅ → {(0, 1)}`, `B : ∅ → ∅`, and
-- `C : univ → {(0, 1)}ᶜ` (`C ∆ C' = {(0, 1)} ⊆ {0} × {1}`), where `I_Ω(∅ : univ) = 0` and
-- `I_Ω({(0, 1)} : {(0, 1)}ᶜ) = 2 log 2`, proving both the exact nonzero shift `2 log 2` and the
-- `properBox₃` boundary upper bound.
set_option linter.style.longLine false in
example :
    |mutualInformation bellGridState
          ((∅ : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2)) -
        mutualInformation bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ| =
        2 * Real.log 2 ∧
      |mutualInformation bellGridState
          ((∅ : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2)) -
        mutualInformation bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ) := by
  refine ⟨?_,
    abs_mutualInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  have hu : (∅ : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hu' : ({(0, 1)} : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hlog : 0 < 2 * Real.log 2 := mul_pos zero_lt_two (Real.log_pos (by norm_num))
  rw [hu, hu', mutualInformation_empty_left bellGridState bellGridState_norm,
    mutualInformation_compl_right bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero absorption-sharpened weight-1 (`properBox₂_sharp`) mutual-information perturbation
-- witness on `(A ∩ B, A ∪ B)` at `L = 2` on `bellGridState`: `A : ∅ → {(0, 1)}`
-- (`A ∆ A' = {(0, 1)} ⊆ {0} × {1}`) and `B : univ → univ` (`B ∆ B' = ∅ ⊆ {0} × {0}`), where
-- `I_Ω(∅ ∩ univ : ∅ ∪ univ) = S_Ω(∅) = 0` and
-- `I_Ω({(0, 1)} ∩ univ : {(0, 1)} ∪ univ) = S_Ω({(0, 1)}) = log 2`, proving both the exact
-- nonzero shift `log 2` and the weight-1 `properBox₂_sharp` boundary upper bound.
set_option linter.style.longLine false in
example :
    |mutualInformation bellGridState
          ((∅ : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)))
          ((∅ : Finset (Vertex 2)) ∪ (Finset.univ : Finset (Vertex 2))) -
        mutualInformation bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)))
          (({(0, 1)} : Finset (Vertex 2)) ∪ (Finset.univ : Finset (Vertex 2)))| =
        Real.log 2 ∧
      |mutualInformation bellGridState
          ((∅ : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)))
          ((∅ : Finset (Vertex 2)) ∪ (Finset.univ : Finset (Vertex 2))) -
        mutualInformation bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)))
          (({(0, 1)} : Finset (Vertex 2)) ∪ (Finset.univ : Finset (Vertex 2)))| ≤
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (Finset.univ : Finset (Vertex 2)) (Finset.univ : Finset (Vertex 2))) := by
  refine ⟨?_,
    abs_mutualInformation_inter_union_sub_le_add_min_colRow_log_bdry_of_properBox₂_sharp
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (Finset.univ : Finset (Vertex 2)) (Finset.univ : Finset (Vertex 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  rw [mutualInformation_inter_union_eq_vonNeumannEntropy_inter,
    mutualInformation_inter_union_eq_vonNeumannEntropy_inter]
  have hi : (∅ : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)) = ∅ := by decide
  have hi' : ({(0, 1)} : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [hi, hi', vonNeumannEntropy_empty bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero absorption-sharpened weight-`[2, 2, 2]` (`properBox₃_sharp`) tripartite-information
-- perturbation witness on `(A ∩ B, C, A ∪ B)` at `L = 2` on `bellGridState`:
-- `A : ∅ → {(0, 1)}`, `B : univ → univ`, and `C : univ → {(0, 1)}ᶜ`, where
-- `I₃(∅ ∩ univ : univ : ∅ ∪ univ) = I_Ω(∅ : univ) = 0` and
-- `I₃({(0, 1)} ∩ univ : {(0, 1)}ᶜ : {(0, 1)} ∪ univ) = I_Ω({(0, 1)} : {(0, 1)}ᶜ) = 2 log 2`,
-- proving both the exact nonzero shift `2 log 2` and the weight-`[2, 2, 2]` `properBox₃_sharp`
-- boundary upper bound.
set_option linter.style.longLine false in
example :
    |tripartiteInformation bellGridState
          ((∅ : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2))
          ((∅ : Finset (Vertex 2)) ∪ (Finset.univ : Finset (Vertex 2))) -
        tripartiteInformation bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ
          (({(0, 1)} : Finset (Vertex 2)) ∪ (Finset.univ : Finset (Vertex 2)))| =
        2 * Real.log 2 ∧
      |tripartiteInformation bellGridState
          ((∅ : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2))
          ((∅ : Finset (Vertex 2)) ∪ (Finset.univ : Finset (Vertex 2))) -
        tripartiteInformation bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ
          (({(0, 1)} : Finset (Vertex 2)) ∪ (Finset.univ : Finset (Vertex 2)))| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (Finset.univ : Finset (Vertex 2)) (Finset.univ : Finset (Vertex 2))) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ) := by
  refine ⟨?_,
    abs_tripartiteInformation_inter_union_sub_le_add_two_min_colRow_log_bdry_of_properBox₃_sharp
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (Finset.univ : Finset (Vertex 2)) (Finset.univ : Finset (Vertex 2))
      (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  rw [tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left,
    tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left]
  have hi : (∅ : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)) = ∅ := by decide
  have hi' : ({(0, 1)} : Finset (Vertex 2)) ∩ (Finset.univ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hlog : 0 < 2 * Real.log 2 := mul_pos zero_lt_two (Real.log_pos (by norm_num))
  rw [hi, hi', mutualInformation_empty_left bellGridState bellGridState_norm,
    mutualInformation_compl_right bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero four-box (`properBox₄`) conditional-mutual-information perturbation witness with `A ∪ B`
-- left slot at `L = 2` on `bellGridState`: `A : ∅ → {(0, 1)}`, `B : ∅ → ∅`, `C : univ → {(0, 1)}ᶜ`,
-- and `D : ∅ → ∅`, where `I_Ω(∅ ∪ ∅ : univ | ∅) = 0` and
-- `I_Ω({(0, 1)} ∪ ∅ : {(0, 1)}ᶜ | ∅) = I_Ω({(0, 1)} : {(0, 1)}ᶜ) = 2 log 2`, proving both the
-- exact nonzero shift `2 log 2` and the `properBox₄` boundary upper bound.
set_option linter.style.longLine false in
example :
    |conditionalMutualInformation bellGridState
          ((∅ : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2))
          (∅ : Finset (Vertex 2)) -
        conditionalMutualInformation bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ
          (∅ : Finset (Vertex 2))| =
        2 * Real.log 2 ∧
      |conditionalMutualInformation bellGridState
          ((∅ : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2))
          (∅ : Finset (Vertex 2)) -
        conditionalMutualInformation bellGridState
          (({(0, 1)} : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ
          (∅ : Finset (Vertex 2))| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) := by
  refine ⟨?_,
    abs_conditionalMutualInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  have hu : (∅ : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hu' : ({(0, 1)} : Finset (Vertex 2)) ∪ (∅ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hlog : 0 < 2 * Real.log 2 := mul_pos zero_lt_two (Real.log_pos (by norm_num))
  rw [hu, hu', conditionalMutualInformation_empty_left,
    conditionalMutualInformation_empty_cond bellGridState bellGridState_norm,
    mutualInformation_compl_right bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero absorption-sharpened weight-1 (`properBox₂_sharp`) mutual-information perturbation
-- witness on `(A ∆ B, A \ B)` at `L = 2` on `bellGridState`: `A : ∅ → {(0, 1)}`
-- (`A ∆ A' = {(0, 1)} ⊆ {0} × {1}`) and `B : ∅ → ∅` (`B ∆ B' = ∅ ⊆ {0} × {0}`), where
-- `I_Ω(∅ ∆ ∅ : ∅ \ ∅) = S_Ω(∅) = 0` and
-- `I_Ω({(0, 1)} ∆ ∅ : {(0, 1)} \ ∅) = S_Ω({(0, 1)}) = log 2`, proving both the exact
-- nonzero shift `log 2` and the weight-1 `properBox₂_sharp` boundary upper bound.
set_option linter.style.longLine false in
example :
    |mutualInformation bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          ((∅ : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2))) -
        mutualInformation bellGridState
          (symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          (({(0, 1)} : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)))| =
        Real.log 2 ∧
      |mutualInformation bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          ((∅ : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2))) -
        mutualInformation bellGridState
          (symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          (({(0, 1)} : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)))| ≤
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) := by
  refine ⟨?_,
    abs_mutualInformation_symmDiff_sdiff_sub_le_add_min_colRow_log_bdry_of_properBox₂_sharp
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  rw [mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff,
    mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff]
  have hd : (∅ : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hd' : ({(0, 1)} : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [hd, hd', vonNeumannEntropy_empty bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero absorption-sharpened weight-`[2, 2, 2]` (`properBox₃_sharp`) tripartite-information
-- perturbation witness on `(A \ B, C, A ∆ B)` at `L = 2` on `bellGridState`:
-- `A : ∅ → {(0, 1)}`, `B : ∅ → ∅`, and `C : univ → {(0, 1)}ᶜ`, where
-- `I₃(∅ \ ∅ : univ : ∅ ∆ ∅) = I_Ω(∅ : univ) = 0` and
-- `I₃({(0, 1)} \ ∅ : {(0, 1)}ᶜ : {(0, 1)} ∆ ∅) = I_Ω({(0, 1)} : {(0, 1)}ᶜ) = 2 log 2`,
-- proving both the exact nonzero shift `2 log 2` and the weight-`[2, 2, 2]` `properBox₃_sharp`
-- boundary upper bound.
set_option linter.style.longLine false in
example :
    |tripartiteInformation bellGridState
          ((∅ : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2))
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) -
        tripartiteInformation bellGridState
          (({(0, 1)} : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ
          (symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))| =
        2 * Real.log 2 ∧
      |tripartiteInformation bellGridState
          ((∅ : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2))
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) -
        tripartiteInformation bellGridState
          (({(0, 1)} : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ
          (symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ) := by
  refine ⟨?_,
    abs_tripartiteInformation_sdiff_symmDiff_sub_le_add_two_min_colRow_log_bdry_of_properBox₃_sharp
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  rw [tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left,
    tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left]
  have hd : (∅ : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hd' : ({(0, 1)} : Finset (Vertex 2)) \ (∅ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hlog : 0 < 2 * Real.log 2 := mul_pos zero_lt_two (Real.log_pos (by norm_num))
  rw [hd, hd', mutualInformation_empty_left bellGridState bellGridState_norm,
    mutualInformation_compl_right bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]

-- Nonzero four-box (`properBox₄`) conditional-mutual-information perturbation witness with `A ∆ B`
-- left slot at `L = 2` on `bellGridState`: `A : ∅ → {(0, 1)}`, `B : ∅ → ∅`, `C : univ → {(0, 1)}ᶜ`,
-- and `D : ∅ → ∅`, where `I_Ω(∅ ∆ ∅ : univ | ∅) = 0` and
-- `I_Ω({(0, 1)} ∆ ∅ : {(0, 1)}ᶜ | ∅) = I_Ω({(0, 1)} : {(0, 1)}ᶜ) = 2 log 2`, proving both the
-- exact nonzero shift `2 log 2` and the `properBox₄` boundary upper bound.
set_option linter.style.longLine false in
example :
    |conditionalMutualInformation bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2))
          (∅ : Finset (Vertex 2)) -
        conditionalMutualInformation bellGridState
          (symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ
          (∅ : Finset (Vertex 2))| =
        2 * Real.log 2 ∧
      |conditionalMutualInformation bellGridState
          (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          (Finset.univ : Finset (Vertex 2))
          (∅ : Finset (Vertex 2)) -
        conditionalMutualInformation bellGridState
          (symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)))
          ({(0, 1)} : Finset (Vertex 2))ᶜ
          (∅ : Finset (Vertex 2))| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) +
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))) := by
  refine ⟨?_,
    abs_conditionalMutualInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
      bellGridState bellGridState_norm
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      (Finset.univ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ
      (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
      ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩
  have hs : symmDiff (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)) = ∅ := by decide
  have hs' : symmDiff ({(0, 1)} : Finset (Vertex 2)) (∅ : Finset (Vertex 2)) =
      {(0, 1)} := by decide
  have hlog : 0 < 2 * Real.log 2 := mul_pos zero_lt_two (Real.log_pos (by norm_num))
  rw [hs, hs', conditionalMutualInformation_empty_left,
    conditionalMutualInformation_empty_cond bellGridState bellGridState_norm,
    mutualInformation_compl_right bellGridState bellGridState_norm,
    bellGridState_entropy, zero_sub, abs_neg, abs_of_pos hlog]


#check abs_vonNeumannEntropy_sub_le_of_sum_singleton_le
#check abs_vonNeumannEntropy_sub_le_of_card_le
#check sum_singleton_vonNeumannEntropy_union_le
#check symmDiff_symmDiff_eq_symmDiff_symmDiff
#check symmDiff_symmDiff_subset_union
#check card_symmDiff_symmDiff_le
#check card_symmDiff_symmDiff_le_real
#check sum_singleton_symmDiff_symmDiff_le
#check card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂
#check symmDiff_sdiff_subset_union
#check card_symmDiff_sdiff_le
#check card_symmDiff_sdiff_le_real
#check sum_singleton_symmDiff_sdiff_le
#check card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂
#check abs_vonNeumannEntropy_symmDiff_sub_le_sum_singleton
#check abs_vonNeumannEntropy_symmDiff_sub_le_card
#check abs_vonNeumannEntropy_symmDiff_sub_le_add_min_colRow_log_bdry_of_properBox₂
#check abs_vonNeumannEntropy_sdiff_sub_le_sum_singleton
#check abs_vonNeumannEntropy_sdiff_sub_le_card
#check abs_vonNeumannEntropy_sdiff_sub_le_add_min_colRow_log_bdry_of_properBox₂
#check abs_conditionalEntropy_symmDiff_left_sub_le_sum_singleton
#check abs_conditionalEntropy_symmDiff_left_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalEntropy_symmDiff_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
#check abs_conditionalEntropy_sdiff_left_sub_le_sum_singleton
#check abs_conditionalEntropy_sdiff_left_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalEntropy_sdiff_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
#check abs_mutualInformation_symmDiff_left_sub_le_sum_singleton
#check abs_mutualInformation_symmDiff_left_sub_le_card
set_option linter.style.longLine false in
#check abs_mutualInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check abs_mutualInformation_sdiff_left_sub_le_sum_singleton
#check abs_mutualInformation_sdiff_left_sub_le_card
set_option linter.style.longLine false in
#check abs_mutualInformation_sdiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check abs_conditionalEntropy_symmDiff_sdiff_sub_le_sum_singleton
#check abs_conditionalEntropy_symmDiff_sdiff_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalEntropy_symmDiff_sdiff_sub_le_add_three_min_colRow_log_bdry_of_properBox₂
#check abs_mutualInformation_symmDiff_sdiff_sub_le_sum_singleton
#check abs_mutualInformation_symmDiff_sdiff_sub_le_card
set_option linter.style.longLine false in
#check abs_mutualInformation_symmDiff_sdiff_sub_le_add_four_min_colRow_log_bdry_of_properBox₂
#check symmDiff_inter_subset_union
#check card_symmDiff_inter_le
#check card_symmDiff_inter_le_real
#check sum_singleton_symmDiff_inter_le
#check card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂
#check symmDiff_union_subset_union
#check card_symmDiff_union_le
#check card_symmDiff_union_le_real
#check sum_singleton_symmDiff_union_le
#check card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂
#check abs_vonNeumannEntropy_inter_sub_le_sum_singleton
#check abs_vonNeumannEntropy_inter_sub_le_card
#check abs_vonNeumannEntropy_inter_sub_le_add_min_colRow_log_bdry_of_properBox₂
#check abs_vonNeumannEntropy_union_sub_le_sum_singleton
#check abs_vonNeumannEntropy_union_sub_le_card
#check abs_vonNeumannEntropy_union_sub_le_add_min_colRow_log_bdry_of_properBox₂
#check abs_conditionalEntropy_inter_left_sub_le_sum_singleton
#check abs_conditionalEntropy_inter_left_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalEntropy_inter_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
#check abs_conditionalEntropy_union_left_sub_le_sum_singleton
#check abs_conditionalEntropy_union_left_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalEntropy_union_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
#check abs_mutualInformation_inter_left_sub_le_sum_singleton
#check abs_mutualInformation_inter_left_sub_le_card
set_option linter.style.longLine false in
#check abs_mutualInformation_inter_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check abs_mutualInformation_union_left_sub_le_sum_singleton
#check abs_mutualInformation_union_left_sub_le_card
set_option linter.style.longLine false in
#check abs_mutualInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check abs_conditionalEntropy_union_inter_sub_le_sum_singleton
#check abs_conditionalEntropy_union_inter_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalEntropy_union_inter_sub_le_add_three_min_colRow_log_bdry_of_properBox₂
#check abs_mutualInformation_inter_union_sub_le_sum_singleton
#check abs_mutualInformation_inter_union_sub_le_card
set_option linter.style.longLine false in
#check abs_mutualInformation_inter_union_sub_le_add_four_min_colRow_log_bdry_of_properBox₂
#check conditionalEntropy_inter_union_eq_zero
#check mutualInformation_inter_union_eq_vonNeumannEntropy_inter
#check abs_conditionalEntropy_union_inter_sub_le_two_sum_singleton
#check abs_mutualInformation_inter_union_sub_le_sum_singleton_sharp
#check abs_conditionalEntropy_union_inter_sub_le_two_card
set_option linter.style.longLine false in
#check abs_conditionalEntropy_union_inter_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
#check abs_mutualInformation_inter_union_sub_le_card_sharp
set_option linter.style.longLine false in
#check abs_mutualInformation_inter_union_sub_le_add_min_colRow_log_bdry_of_properBox₂_sharp
#check conditionalMutualInformation_inter_left_union_cond_eq_zero
#check conditionalMutualInformation_inter_right_union_cond_eq_zero
#check tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left
#check conditionalMutualInformation_union_right_inter_cond_eq_sub_conditionalEntropy
#check conditionalMutualInformation_union_left_inter_cond_eq_sub_conditionalEntropy
#check tripartiteInformation_inter_union_right_eq_mutualInformation_inter_right
#check abs_tripartiteInformation_inter_union_sub_le_sum_singleton_sharp
#check abs_tripartiteInformation_inter_union_sub_le_card_sharp
set_option linter.style.longLine false in
#check abs_tripartiteInformation_inter_union_sub_le_add_two_min_colRow_log_bdry_of_properBox₃_sharp
#check tripartiteInformation_union_inter_right_eq_mutualInformation_inter_right
#check abs_conditionalMutualInformation_inter_left_sub_le_sum_singleton
#check abs_conditionalMutualInformation_inter_left_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_inter_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_conditionalMutualInformation_union_left_sub_le_sum_singleton
#check abs_conditionalMutualInformation_union_left_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_conditionalMutualInformation_inter_cond_sub_le_sum_singleton
#check abs_conditionalMutualInformation_inter_cond_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_inter_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_conditionalMutualInformation_union_cond_sub_le_sum_singleton
#check abs_conditionalMutualInformation_union_cond_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_union_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_tripartiteInformation_inter_left_sub_le_sum_singleton
#check abs_tripartiteInformation_inter_left_sub_le_card
set_option linter.style.longLine false in
#check abs_tripartiteInformation_inter_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_tripartiteInformation_union_left_sub_le_sum_singleton
#check abs_tripartiteInformation_union_left_sub_le_card
set_option linter.style.longLine false in
#check abs_tripartiteInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_conditionalMutualInformation_union_left_inter_cond_sub_le_sum_singleton
#check abs_conditionalMutualInformation_union_left_inter_cond_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_union_left_inter_cond_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
#check abs_tripartiteInformation_union_inter_left_sub_le_sum_singleton
#check abs_tripartiteInformation_union_inter_left_sub_le_card
set_option linter.style.longLine false in
#check abs_tripartiteInformation_union_inter_left_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
#check conditionalEntropy_sdiff_symmDiff_eq_zero
#check mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff
#check abs_conditionalEntropy_symmDiff_sdiff_sub_le_two_sum_singleton
#check abs_conditionalEntropy_symmDiff_sdiff_sub_le_two_card
set_option linter.style.longLine false in
#check abs_conditionalEntropy_symmDiff_sdiff_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
#check abs_mutualInformation_symmDiff_sdiff_sub_le_sum_singleton_sharp
#check abs_mutualInformation_symmDiff_sdiff_sub_le_card_sharp
set_option linter.style.longLine false in
#check abs_mutualInformation_symmDiff_sdiff_sub_le_add_min_colRow_log_bdry_of_properBox₂_sharp
#check conditionalMutualInformation_sdiff_left_symmDiff_cond_eq_zero
#check conditionalMutualInformation_sdiff_right_symmDiff_cond_eq_zero
#check tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left
#check conditionalMutualInformation_symmDiff_right_sdiff_cond_eq_sub_conditionalEntropy
#check conditionalMutualInformation_symmDiff_left_sdiff_cond_eq_sub_conditionalEntropy
#check tripartiteInformation_sdiff_symmDiff_right_eq_mutualInformation_sdiff_right
#check abs_tripartiteInformation_sdiff_symmDiff_sub_le_sum_singleton_sharp
#check abs_tripartiteInformation_sdiff_symmDiff_sub_le_card_sharp
set_option linter.style.longLine false in
#check abs_tripartiteInformation_sdiff_symmDiff_sub_le_add_two_min_colRow_log_bdry_of_properBox₃_sharp
#check tripartiteInformation_symmDiff_sdiff_right_eq_mutualInformation_sdiff_right
#check abs_conditionalMutualInformation_symmDiff_left_sub_le_sum_singleton
#check abs_conditionalMutualInformation_symmDiff_left_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_conditionalMutualInformation_sdiff_left_sub_le_sum_singleton
#check abs_conditionalMutualInformation_sdiff_left_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_sdiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_conditionalMutualInformation_symmDiff_cond_sub_le_sum_singleton
#check abs_conditionalMutualInformation_symmDiff_cond_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_symmDiff_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_conditionalMutualInformation_sdiff_cond_sub_le_sum_singleton
#check abs_conditionalMutualInformation_sdiff_cond_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_sdiff_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_tripartiteInformation_symmDiff_left_sub_le_sum_singleton
#check abs_tripartiteInformation_symmDiff_left_sub_le_card
set_option linter.style.longLine false in
#check abs_tripartiteInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_tripartiteInformation_sdiff_left_sub_le_sum_singleton
#check abs_tripartiteInformation_sdiff_left_sub_le_card
set_option linter.style.longLine false in
#check abs_tripartiteInformation_sdiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
#check abs_conditionalMutualInformation_symmDiff_left_sdiff_cond_sub_le_sum_singleton
#check abs_conditionalMutualInformation_symmDiff_left_sdiff_cond_sub_le_card
set_option linter.style.longLine false in
#check abs_conditionalMutualInformation_symmDiff_left_sdiff_cond_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
#check abs_tripartiteInformation_symmDiff_sdiff_left_sub_le_sum_singleton
#check abs_tripartiteInformation_symmDiff_sdiff_left_sub_le_card
set_option linter.style.longLine false in
#check abs_tripartiteInformation_symmDiff_sdiff_left_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃

assert_pure_kernel abs_vonNeumannEntropy_sub_le_of_sum_singleton_le
assert_pure_kernel abs_vonNeumannEntropy_sub_le_of_card_le
assert_pure_kernel sum_singleton_vonNeumannEntropy_union_le
assert_pure_kernel symmDiff_symmDiff_eq_symmDiff_symmDiff
assert_pure_kernel symmDiff_symmDiff_subset_union
assert_pure_kernel card_symmDiff_symmDiff_le
assert_pure_kernel card_symmDiff_symmDiff_le_real
assert_pure_kernel sum_singleton_symmDiff_symmDiff_le
assert_pure_kernel card_symmDiff_symmDiff_le_add_min_colRow_mul_bdry_of_properBox₂
assert_pure_kernel symmDiff_sdiff_subset_union
assert_pure_kernel card_symmDiff_sdiff_le
assert_pure_kernel card_symmDiff_sdiff_le_real
assert_pure_kernel sum_singleton_symmDiff_sdiff_le
assert_pure_kernel card_symmDiff_sdiff_le_add_min_colRow_mul_bdry_of_properBox₂
assert_pure_kernel abs_vonNeumannEntropy_symmDiff_sub_le_sum_singleton
assert_pure_kernel abs_vonNeumannEntropy_symmDiff_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_vonNeumannEntropy_symmDiff_sub_le_add_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_vonNeumannEntropy_sdiff_sub_le_sum_singleton
assert_pure_kernel abs_vonNeumannEntropy_sdiff_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_vonNeumannEntropy_sdiff_sub_le_add_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_conditionalEntropy_symmDiff_left_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_symmDiff_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_symmDiff_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_conditionalEntropy_sdiff_left_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_sdiff_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_sdiff_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_mutualInformation_symmDiff_left_sub_le_sum_singleton
assert_pure_kernel abs_mutualInformation_symmDiff_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_mutualInformation_sdiff_left_sub_le_sum_singleton
assert_pure_kernel abs_mutualInformation_sdiff_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_sdiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_conditionalEntropy_symmDiff_sdiff_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_symmDiff_sdiff_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_symmDiff_sdiff_sub_le_add_three_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_mutualInformation_symmDiff_sdiff_sub_le_sum_singleton
assert_pure_kernel abs_mutualInformation_symmDiff_sdiff_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_symmDiff_sdiff_sub_le_add_four_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel symmDiff_inter_subset_union
assert_pure_kernel card_symmDiff_inter_le
assert_pure_kernel card_symmDiff_inter_le_real
assert_pure_kernel sum_singleton_symmDiff_inter_le
assert_pure_kernel card_symmDiff_inter_le_add_min_colRow_mul_bdry_of_properBox₂
assert_pure_kernel symmDiff_union_subset_union
assert_pure_kernel card_symmDiff_union_le
assert_pure_kernel card_symmDiff_union_le_real
assert_pure_kernel sum_singleton_symmDiff_union_le
assert_pure_kernel card_symmDiff_union_le_add_min_colRow_mul_bdry_of_properBox₂
assert_pure_kernel abs_vonNeumannEntropy_inter_sub_le_sum_singleton
assert_pure_kernel abs_vonNeumannEntropy_inter_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_vonNeumannEntropy_inter_sub_le_add_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_vonNeumannEntropy_union_sub_le_sum_singleton
assert_pure_kernel abs_vonNeumannEntropy_union_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_vonNeumannEntropy_union_sub_le_add_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_conditionalEntropy_inter_left_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_inter_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_inter_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_conditionalEntropy_union_left_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_union_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_union_left_sub_le_add_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_mutualInformation_inter_left_sub_le_sum_singleton
assert_pure_kernel abs_mutualInformation_inter_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_inter_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_mutualInformation_union_left_sub_le_sum_singleton
assert_pure_kernel abs_mutualInformation_union_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_conditionalEntropy_union_inter_sub_le_sum_singleton
assert_pure_kernel abs_conditionalEntropy_union_inter_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_union_inter_sub_le_add_three_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_mutualInformation_inter_union_sub_le_sum_singleton
assert_pure_kernel abs_mutualInformation_inter_union_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_inter_union_sub_le_add_four_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel conditionalEntropy_inter_union_eq_zero
assert_pure_kernel mutualInformation_inter_union_eq_vonNeumannEntropy_inter
assert_pure_kernel abs_conditionalEntropy_union_inter_sub_le_two_sum_singleton
assert_pure_kernel abs_mutualInformation_inter_union_sub_le_sum_singleton_sharp
assert_pure_kernel abs_conditionalEntropy_union_inter_sub_le_two_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_union_inter_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_mutualInformation_inter_union_sub_le_card_sharp
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_inter_union_sub_le_add_min_colRow_log_bdry_of_properBox₂_sharp
assert_pure_kernel conditionalMutualInformation_inter_left_union_cond_eq_zero
assert_pure_kernel conditionalMutualInformation_inter_right_union_cond_eq_zero
assert_pure_kernel tripartiteInformation_inter_left_union_right_eq_mutualInformation_inter_left
assert_pure_kernel conditionalMutualInformation_union_right_inter_cond_eq_sub_conditionalEntropy
assert_pure_kernel conditionalMutualInformation_union_left_inter_cond_eq_sub_conditionalEntropy
assert_pure_kernel tripartiteInformation_inter_union_right_eq_mutualInformation_inter_right
assert_pure_kernel abs_tripartiteInformation_inter_union_sub_le_sum_singleton_sharp
assert_pure_kernel abs_tripartiteInformation_inter_union_sub_le_card_sharp
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_inter_union_sub_le_add_two_min_colRow_log_bdry_of_properBox₃_sharp
assert_pure_kernel tripartiteInformation_union_inter_right_eq_mutualInformation_inter_right
assert_pure_kernel abs_conditionalMutualInformation_inter_left_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_inter_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_inter_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_conditionalMutualInformation_union_left_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_union_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_conditionalMutualInformation_inter_cond_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_inter_cond_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_inter_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_conditionalMutualInformation_union_cond_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_union_cond_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_union_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_tripartiteInformation_inter_left_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_inter_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_inter_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_tripartiteInformation_union_left_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_union_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_union_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_conditionalMutualInformation_union_left_inter_cond_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_union_left_inter_cond_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_union_left_inter_cond_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_tripartiteInformation_union_inter_left_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_union_inter_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_union_inter_left_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel conditionalEntropy_sdiff_symmDiff_eq_zero
assert_pure_kernel mutualInformation_symmDiff_sdiff_eq_vonNeumannEntropy_sdiff
assert_pure_kernel abs_conditionalEntropy_symmDiff_sdiff_sub_le_two_sum_singleton
assert_pure_kernel abs_conditionalEntropy_symmDiff_sdiff_sub_le_two_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_symmDiff_sdiff_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_mutualInformation_symmDiff_sdiff_sub_le_sum_singleton_sharp
assert_pure_kernel abs_mutualInformation_symmDiff_sdiff_sub_le_card_sharp
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInformation_symmDiff_sdiff_sub_le_add_min_colRow_log_bdry_of_properBox₂_sharp
assert_pure_kernel conditionalMutualInformation_sdiff_left_symmDiff_cond_eq_zero
assert_pure_kernel conditionalMutualInformation_sdiff_right_symmDiff_cond_eq_zero
assert_pure_kernel tripartiteInformation_sdiff_left_symmDiff_right_eq_mutualInformation_sdiff_left
assert_pure_kernel conditionalMutualInformation_symmDiff_right_sdiff_cond_eq_sub_conditionalEntropy
assert_pure_kernel conditionalMutualInformation_symmDiff_left_sdiff_cond_eq_sub_conditionalEntropy
assert_pure_kernel tripartiteInformation_sdiff_symmDiff_right_eq_mutualInformation_sdiff_right
assert_pure_kernel abs_tripartiteInformation_sdiff_symmDiff_sub_le_sum_singleton_sharp
assert_pure_kernel abs_tripartiteInformation_sdiff_symmDiff_sub_le_card_sharp
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_sdiff_symmDiff_sub_le_add_two_min_colRow_log_bdry_of_properBox₃_sharp
assert_pure_kernel tripartiteInformation_symmDiff_sdiff_right_eq_mutualInformation_sdiff_right
assert_pure_kernel abs_conditionalMutualInformation_symmDiff_left_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_symmDiff_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_conditionalMutualInformation_sdiff_left_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_sdiff_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_sdiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_conditionalMutualInformation_symmDiff_cond_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_symmDiff_cond_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_symmDiff_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_conditionalMutualInformation_sdiff_cond_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_sdiff_cond_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_sdiff_cond_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_tripartiteInformation_symmDiff_left_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_symmDiff_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_symmDiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_tripartiteInformation_sdiff_left_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_sdiff_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_sdiff_left_sub_le_add_two_min_colRow_log_bdry_of_properBox₄
assert_pure_kernel abs_conditionalMutualInformation_symmDiff_left_sdiff_cond_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_symmDiff_left_sdiff_cond_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_symmDiff_left_sdiff_cond_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_tripartiteInformation_symmDiff_sdiff_left_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_symmDiff_sdiff_left_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_symmDiff_sdiff_left_sub_le_add_four_two_min_colRow_log_bdry_of_properBox₃
end PhysProof.GridAreaLaw
