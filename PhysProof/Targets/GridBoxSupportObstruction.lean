/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.Quantum.GridState
import PhysProof.Util.AssertPureKernel

/-!
# Complement boxes of disjoint regions meeting every grid line

If `F` and `G` are disjoint and `G` meets every row and column, any Cartesian
box containing `Fᶜ` must be the full grid. Consequently, allowing independent
boxes for the complements of two disjoint regions does not avoid this
obstruction when both regions meet every row and column.

These are finite-set support facts, with no entropy, Hamiltonian or area-law
conclusion. They also apply to the empty grid. The family corollary uses the
explicit row and column support hypotheses of the existing `biUnion` bounds.
The controls distinguish this obstruction from a mixed narrow-box situation,
where `F` and `Gᶜ` (rather than both complements) fit in a proper box.
-/

set_option autoImplicit false

namespace PhysProof.GridAreaLaw

open GridQuantumState

variable {L : ℕ}

/-- Full row and column coverage of a disjoint region forces a complement box
to use every row and column. No positivity assumption on `L` is needed. -/
theorem complement_box_eq_univ_of_disjoint_everyLine
    (F G : Finset (Vertex L)) (R S : Finset (Fin L))
    (hFG : Disjoint F G)
    (hrow : ∀ i : Fin L, ∃ j : Fin L, (i, j) ∈ G)
    (hcol : ∀ j : Fin L, ∃ i : Fin L, (i, j) ∈ G)
    (hbox : Fᶜ ⊆ R ×ˢ S) :
    R = Finset.univ ∧ S = Finset.univ := by
  constructor
  · apply Finset.eq_univ_iff_forall.mpr
    intro i
    obtain ⟨j, hj⟩ := hrow i
    have hnot : (i, j) ∉ F := fun hf => Finset.disjoint_left.mp hFG hf hj
    exact (Finset.mem_product.mp (hbox (Finset.mem_compl.mpr hnot))).1
  · apply Finset.eq_univ_iff_forall.mpr
    intro j
    obtain ⟨i, hi⟩ := hcol j
    have hnot : (i, j) ∉ F := fun hf => Finset.disjoint_left.mp hFG hf hi
    exact (Finset.mem_product.mp (hbox (Finset.mem_compl.mpr hnot))).2

/-- Independent complement boxes are both full when the two disjoint regions
each meet every row and every column. The boxes need not be equal a priori. -/
theorem independent_complement_boxes_eq_univ_of_disjoint_everyLine
    (F G : Finset (Vertex L)) (R₁ S₁ R₂ S₂ : Finset (Fin L))
    (hFG : Disjoint F G)
    (hFrow : ∀ i : Fin L, ∃ j : Fin L, (i, j) ∈ F)
    (hFcol : ∀ j : Fin L, ∃ i : Fin L, (i, j) ∈ F)
    (hGrow : ∀ i : Fin L, ∃ j : Fin L, (i, j) ∈ G)
    (hGcol : ∀ j : Fin L, ∃ i : Fin L, (i, j) ∈ G)
    (hFbox : Fᶜ ⊆ R₁ ×ˢ S₁) (hGbox : Gᶜ ⊆ R₂ ×ˢ S₂) :
    R₁ = Finset.univ ∧ S₁ = Finset.univ ∧
      R₂ = Finset.univ ∧ S₂ = Finset.univ := by
  obtain ⟨hR₁, hS₁⟩ := complement_box_eq_univ_of_disjoint_everyLine
    F G R₁ S₁ hFG hGrow hGcol hFbox
  obtain ⟨hR₂, hS₂⟩ := complement_box_eq_univ_of_disjoint_everyLine
    G F R₂ S₂ hFG.symm hFrow hFcol hGbox
  exact ⟨hR₁, hS₁, hR₂, hS₂⟩

/-- The same obstruction for selected anchors of disjoint region unions, using
the coordinate-support form of the complement-box hypotheses. Other family
members need not meet every line or satisfy any support condition. -/
theorem independent_anchor_boxes_eq_univ_of_disjoint_biUnion_everyLine
    {ι κ : Type*}
    (I : Finset ι) (J : Finset κ)
    (f : ι → Finset (Vertex L)) (g : κ → Finset (Vertex L))
    (k₀ : ι) (l₀ : κ) (hk₀ : k₀ ∈ I) (hl₀ : l₀ ∈ J)
    (R₁ S₁ R₂ S₂ : Finset (Fin L))
    (hdisj : Disjoint (I.biUnion f) (J.biUnion g))
    (hFrow : ∀ i : Fin L, ∃ j : Fin L, (i, j) ∈ f k₀)
    (hFcol : ∀ j : Fin L, ∃ i : Fin L, (i, j) ∈ f k₀)
    (hGrow : ∀ i : Fin L, ∃ j : Fin L, (i, j) ∈ g l₀)
    (hGcol : ∀ j : Fin L, ∃ i : Fin L, (i, j) ∈ g l₀)
    (hRf : ∀ i j, (i, j) ∉ f k₀ → i ∈ R₁)
    (hSf : ∀ i j, (i, j) ∉ f k₀ → j ∈ S₁)
    (hRg : ∀ i j, (i, j) ∉ g l₀ → i ∈ R₂)
    (hSg : ∀ i j, (i, j) ∉ g l₀ → j ∈ S₂) :
    R₁ = Finset.univ ∧ S₁ = Finset.univ ∧
      R₂ = Finset.univ ∧ S₂ = Finset.univ := by
  have hanchors : Disjoint (f k₀) (g l₀) := by
    apply Finset.disjoint_left.mpr
    intro v hf hg
    exact Finset.disjoint_left.mp hdisj
      (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hf⟩)
      (Finset.mem_biUnion.mpr ⟨l₀, hl₀, hg⟩)
  apply independent_complement_boxes_eq_univ_of_disjoint_everyLine
    (f k₀) (g l₀) R₁ S₁ R₂ S₂ hanchors hFrow hFcol hGrow hGcol
  · intro v hv
    exact Finset.mem_product.mpr
      ⟨hRf v.1 v.2 (Finset.mem_compl.mp hv), hSf v.1 v.2 (Finset.mem_compl.mp hv)⟩
  · intro v hv
    exact Finset.mem_product.mpr
      ⟨hRg v.1 v.2 (Finset.mem_compl.mp hv), hSg v.1 v.2 (Finset.mem_compl.mp hv)⟩

-- Both anchors can be nonempty and disjoint while meeting every line.
-- The diagonal and antidiagonal in the two-by-two grid satisfy all premises.
example :
    let F : Finset (Vertex 2) := {(0, 0), (1, 1)}
    let G : Finset (Vertex 2) := {(0, 1), (1, 0)}
    Disjoint F G ∧
      (∀ i, ∃ j, (i, j) ∈ F) ∧ (∀ j, ∃ i, (i, j) ∈ F) ∧
      (∀ i, ∃ j, (i, j) ∈ G) ∧ (∀ j, ∃ i, (i, j) ∈ G) ∧
      Fᶜ ⊆ (Finset.univ : Finset (Fin 2)) ×ˢ Finset.univ ∧
      Gᶜ ⊆ (Finset.univ : Finset (Fin 2)) ×ˢ Finset.univ := by decide

-- Even if their supporting boxes are chosen independently, these concrete
-- anchors force all four coordinate sets to be full.
example (R₁ S₁ R₂ S₂ : Finset (Fin 2))
    (hF : ({(0, 0), (1, 1)} : Finset (Vertex 2))ᶜ ⊆ R₁ ×ˢ S₁)
    (hG : ({(0, 1), (1, 0)} : Finset (Vertex 2))ᶜ ⊆ R₂ ×ˢ S₂) :
    R₁ = Finset.univ ∧ S₁ = Finset.univ ∧
      R₂ = Finset.univ ∧ S₂ = Finset.univ :=
  independent_complement_boxes_eq_univ_of_disjoint_everyLine
    {(0, 0), (1, 1)} {(0, 1), (1, 0)} R₁ S₁ R₂ S₂
    (by decide) (by decide) (by decide) (by decide) (by decide) hF hG

-- At L=0 the conclusion remains correct: the empty coordinate set is univ.
example : (∅ : Finset (Fin 0)) = Finset.univ ∧
    (∅ : Finset (Fin 0)) = Finset.univ := by
  apply complement_box_eq_univ_of_disjoint_everyLine
    (∅ : Finset (Vertex 0)) ∅ ∅ ∅ (by simp)
  · intro i; exact Fin.elim0 i
  · intro j; exact Fin.elim0 j
  · decide

-- Mixed support conditions are compatible with disjointness and a proper box:
-- a singleton F and its complement G have F and Gᶜ in that box, and G meets
-- every line. This is not the dual-complement hypothesis of the obstruction.
example :
    let F : Finset (Vertex 2) := {(0, 0)}
    let G := Fᶜ
    let R : Finset (Fin 2) := {0}
    let S : Finset (Fin 2) := {0}
    Disjoint F G ∧ F ⊆ R ×ˢ S ∧ Gᶜ ⊆ R ×ˢ S ∧
      (∀ i, ∃ j, (i, j) ∈ G) ∧ (∀ j, ∃ i, (i, j) ∈ G) ∧
      R ≠ Finset.univ ∧ S ≠ Finset.univ := by decide

-- The same mixed containments alone do not imply disjointness: G can be full.
example :
    let F : Finset (Vertex 2) := {(0, 0)}
    let G : Finset (Vertex 2) := Finset.univ
    let R : Finset (Fin 2) := {0}
    let S : Finset (Fin 2) := {0}
    F ⊆ R ×ˢ S ∧ Gᶜ ⊆ R ×ˢ S ∧
      (∀ i, ∃ j, (i, j) ∈ G) ∧ (∀ j, ∃ i, (i, j) ∈ G) ∧
      ¬Disjoint F G ∧ R ≠ Finset.univ ∧ S ≠ Finset.univ := by decide

#check complement_box_eq_univ_of_disjoint_everyLine
#check independent_complement_boxes_eq_univ_of_disjoint_everyLine
#check independent_anchor_boxes_eq_univ_of_disjoint_biUnion_everyLine
assert_pure_kernel complement_box_eq_univ_of_disjoint_everyLine
assert_pure_kernel independent_complement_boxes_eq_univ_of_disjoint_everyLine
assert_pure_kernel independent_anchor_boxes_eq_univ_of_disjoint_biUnion_everyLine
#print axioms complement_box_eq_univ_of_disjoint_everyLine
#print axioms independent_anchor_boxes_eq_univ_of_disjoint_biUnion_everyLine

end PhysProof.GridAreaLaw
