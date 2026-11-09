/-
Dedicated to the public domain under CC0 1.0 Universal (see LICENSE),
with third-party Apache-2.0 exceptions recorded in NOTICE.md.

Ported from AxiomMath/Stacks (Copyright (c) 2026 Axiom Math, Apache-2.0 license)
at commits `f8e70c5dd04bfabcb423d5e325461f527c85a5d6` and
`5ed82d14634e8d9576bb844c7bd4e3da66d450e7` (all eight files byte-identical across those commits):
- `StacksCore/Topology/Compact/ShrinkCover.lean` (Stacks Tag 09UV)
- `StacksCore/Topology/Bases/RefineCover.lean` (Stacks Tag 004Q)
- `StacksCore/Topology/Bases/OfCollection.lean` (Stacks Tag 0D5P)
- `StacksCore/Topology/Compact/LocallyQuasiCompact.lean` (Stacks Tag 0068)
- `StacksCore/Topology/Proper/TubeLemma.lean` (Stacks Tag 005N)
- `StacksCore/Topology/Profinite/ClopenRefinement.lean` (Stacks Tag 08ZZ)
- `StacksCore/Topology/Stratification/LocallyFiniteFamily.lean` (Stacks Tag 0BDS)
- `StacksCore/Topology/Compact/FiniteIntersection.lean` (Stacks Tag 005D)
-/

/- @dashboard
id: stacks_core_cover
label: StacksCore Open-Cover Shrinking & Basis Refinement
phase: 1
difficulty: medium
blocks:
blockedBy: phys_tag_attribute, assert_pure_kernel
desc: Pure-kernel port of AxiomMath/Stacks StacksCore topology cover/refinement lemmas
  (Tags 09UV, 004Q, 0D5P, 0068, 005N, 08ZZ, 0BDS, 005D).
relevance: Supplies index-preserving open-cover shrinking (closure (V i) ⊆ U i), basis
  cover refinement, and locally compact open neighbourhood pushforwards for Layer 7.
ref: PhysProof/CategoryTheory/CechSetCohomology.lean, PhysProof/Util/PhysTagAttribute.lean
links:
  - Stacks Project, Tag 09UV: Shrinking an open cover | https://stacks.math.columbia.edu/tag/09UV | doc
  - Stacks Project, Tag 004Q: Refining a cover by a basis | https://stacks.math.columbia.edu/tag/004Q | doc
  - Axiom Math 2026: Stacks Project in Lean | https://github.com/AxiomMath/Stacks | code
integrity: 100
findings: 0
contagion: 0
---
# StacksCore Open-Cover Shrinking & Basis Refinement

Pure-kernel topological cover and refinement infrastructure ported from
`AxiomMath/Stacks` (`StacksCore/Topology/*`) to Lean `v4.36.0-rc2`, tagged with
`@[phys_tier core]`, `@[phys_tag]`, and `@[lit_ref]`.
-/

/- NARRATIVE
Constructive gauge theory and principal bundle trivializations (Yang-Mills
Charter Layer 7) repeatedly require refining or shrinking an open cover without
losing track of its index set or local compactness. This module ports eight
human-reviewed topological results from Axiom Math's `StacksCore/Topology`
library into PhysProof on Lean `v4.36.0-rc2` under the Apache-2.0 license:
1. **Stacks 09UV (`relatively_compact_refinement`):** every open cover `U : I → Set X`
   of a compact Hausdorff space admits an open cover `V : I → Set X` with the
   *same index set* `I` such that `closure (V i) ⊆ U i` for every `i`, proved by
   extracting a finite subcover, replacing off-subcover charts by `∅` to make the
   cover point-finite, and applying the shrinking lemma.
2. **Stacks 004Q (`refine_open_cover_by_basis`):** any open cover `𝓤 : I → Set X`
   of an open subset `U` is refined by the basis elements contained in some `𝓤 i`.
3. **Stacks 0D5P (`isTopologicalBasis_generateFrom`):** a covering family closed
   under local pairwise intersection refinement forms a topological basis for
   `TopologicalSpace.generateFrom B`.
4. **Stacks 0068 (`LocallyCompactSpace`) and `IsOpenMap.hasBasis_nhds_isOpen_isCompact`:**
   registers `LocallyCompactSpace` on Tag 0068 and proves the companion lemma that a
   continuous open surjection pushes forward a fundamental system of compact open
   neighbourhoods.
5. **Stacks 005N, 08ZZ, 0BDS, 005D:** cross-reference registrations connecting
   Mathlib's `generalized_tube_lemma`, `exists_finite_nonempty_disjoint_clopen_cover`,
   `LocallyFinite`, and `CompactSpace.iInter_nonempty` to their canonical Stacks tags.
Every declaration in this file is verified pure-kernel (`verify_phys_tier_core` and
`assert_pure_kernel`).
-/

/- PLAIN
When patching together local coordinate charts on a curved space, two things can go
wrong at the seams: a chart's boundary can touch the edge where its coordinates blow
up, or the charts can be too coarse to fit a standard grid. The **shrinking lemma**
(Stacks 09UV) pulls every chart slightly inward so its closed boundary sits safely
inside the original chart without changing the chart labels, while **basis refinement**
(Stacks 004Q) replaces arbitrary open patches with standard grid blocks that still
cover the whole space.
confidence: 90
breaks: The seam-shrinking picture shows finite patches on a surface, whereas Stacks
  09UV starts with an arbitrary index type `I` and uses compactness to zero out all
  but finitely many indices before applying the point-finite shrinking lemma.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6"
  stroke-linecap="round" stroke-linejoin="round">
  <circle cx="32" cy="40" r="22" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <circle cx="32" cy="40" r="16" stroke="var(--green)" stroke-width="2"/>
  <circle cx="50" cy="40" r="20" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <circle cx="50" cy="40" r="14" stroke="var(--amber)" stroke-width="2"/>
  <line x1="21" y1="22" x2="25" y2="27" stroke="var(--green)"/>
  <line x1="59" y1="23" x2="55" y2="28" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
CODE: Axiom Math, "Stacks Project in Lean — StacksCore/Topology" (2026)
  url: https://github.com/AxiomMath/Stacks
  "Upstream Apache-2.0 formalization of Stacks tags 09UV, 004Q, 0D5P, 0068, 005N, 08ZZ, 0BDS, 005D"

ONLINE: The Stacks Project Authors, "The Stacks Project, Chapter 5: Topology" (2026)
  url: https://stacks.math.columbia.edu/browse
  "Tags 09UV, 004Q, 0D5P, 0068, 005N, 08ZZ, 0BDS, 005D"
-/

import Mathlib.Topology.ShrinkingLemma
import Mathlib.Topology.Bases
import Mathlib.Topology.Compactness.Compact
import Mathlib.Topology.Compactness.LocallyCompact
import Mathlib.Topology.LocallyFinite
import Mathlib.Topology.Separation.DisjointCover
import PhysProof.Util.PhysTagAttribute
import PhysProof.Linter

/-! # Open-Cover Shrinking and Basis Refinement (`StacksCore/Topology` Port)

This module ports self-contained topological cover and basis refinement results from
`AxiomMath/Stacks` (`StacksCore/Topology/*`) to Lean `v4.36.0-rc2` and registers them
in PhysProof's `@[phys_tier]`, `@[phys_tag]`, and `@[lit_ref]` environment extensions.
-/

open Set

namespace PhysProof.Topology.StacksCoreCover

/-! ## 1. Shrinking an Open Cover of a Compact Hausdorff Space (Stacks 09UV) -/

/-- **Stacks 09UV.** Let `X` be a quasi-compact Hausdorff space and `U : I → Set X` an open cover.
Then there is an open cover `V : I → Set X` with the same index set such that
`closure (V i) ⊆ U i` for every `i`.

A quasi-compact Hausdorff space is normal, so the shrinking lemma applies once the cover has been
made point-finite: extract a finite subcover indexed by `J : Finset I` and replace `U i` by `∅`
for `i ∉ J`.

Ported from `StacksCore/Topology/Compact/ShrinkCover.lean` (Apache-2.0). -/
@[phys_tier core "shrinking lemma",
  phys_tag "09UV" "closure V_i ⊆ U_i",
  lit_ref STACKS "09UV" "closure V_i ⊆ U_i"]
theorem relatively_compact_refinement
    {X : Type*} [TopologicalSpace X] [T2Space X] [CompactSpace X]
    {I : Type*} (U : I → Set X) (hUopen : ∀ i, IsOpen (U i))
    (hUcov : ⋃ i, U i = Set.univ) :
    ∃ V : I → Set X, (∀ i, IsOpen (V i)) ∧ (⋃ i, V i = Set.univ) ∧
      (∀ i, closure (V i) ⊆ U i) := by
  classical
  obtain ⟨J, hJ⟩ : ∃ J : Finset I, (Set.univ : Set X) ⊆ ⋃ i ∈ J, U i :=
    isCompact_univ.elim_finite_subcover U hUopen hUcov.ge
  let U' : I → Set X := fun i ↦ if i ∈ J then U i else ∅
  have hU'_subset (i) : U' i ⊆ U i := by by_cases h : i ∈ J <;> simp [U', h]
  have hU'_open (i) : IsOpen (U' i) := by by_cases h : i ∈ J <;> simp [U', h, hUopen i]
  have hU'_cov : ⋃ i, U' i = Set.univ := by
    refine eq_univ_of_univ_subset fun x hx ↦ ?_
    obtain ⟨i, hiJ, hxU⟩ := mem_iUnion₂.mp (hJ hx)
    exact mem_iUnion.mpr ⟨i, by simp [U', hiJ, hxU]⟩
  have hU'_pointFinite (x : X) : {i | x ∈ U' i}.Finite :=
    J.finite_toSet.subset fun i hi ↦ by
      have hi' : i ∈ J ∧ x ∈ U i := by simpa [U'] using hi
      exact hi'.1
  obtain ⟨V, hVcov, hVopen, hVcl⟩ :=
    exists_iUnion_eq_closure_subset hU'_open hU'_pointFinite hU'_cov
  exact ⟨V, hVopen, hVcov, fun i ↦ (hVcl i).trans (hU'_subset i)⟩

/-! ## 2. Refining an Open Cover by a Topological Basis (Stacks 004Q & 0D5P) -/

/-- **Stacks 004Q.** A basis refines any open covering of an open set: given a topological basis
`ℬ` of `X` and an open covering `𝓤` of an open `U ⊆ X`, the set `V` of basis elements contained in
some `𝓤 i` satisfies `⋃₀ V = U`.

Ported from `StacksCore/Topology/Bases/RefineCover.lean` (Apache-2.0). -/
@[phys_tier core "basis refines cover",
  phys_tag "004Q" "basis cover refinement",
  lit_ref STACKS "004Q" "basis cover refinement"]
theorem refine_open_cover_by_basis
    {X : Type*} [TopologicalSpace X]
    {ℬ : Set (Set X)} (hℬ : TopologicalSpace.IsTopologicalBasis ℬ)
    {U : Set X}
    {I : Type*} (𝓤 : I → Set X) (h𝓤 : ∀ i, IsOpen (𝓤 i)) (hU : U = ⋃ i, 𝓤 i) :
    ∃ V : Set (Set X),
      V ⊆ ℬ ∧
      ⋃₀ V = U ∧
      ∀ v ∈ V, ∃ i, v ⊆ 𝓤 i := by
  refine ⟨{B | B ∈ ℬ ∧ ∃ i, B ⊆ 𝓤 i}, fun _ hB ↦ hB.left, ?_, fun _ hv ↦ hv.right⟩
  rw [hU]
  ext x
  simp only [Set.mem_sUnion, Set.mem_ofPred_eq, Set.mem_iUnion]
  refine ⟨fun ⟨_, ⟨_, i, hvi⟩, hxv⟩ ↦ ⟨i, hvi hxv⟩, fun ⟨i, hxi⟩ ↦ ?_⟩
  obtain ⟨B, hBℬ, hxB, hBUi⟩ := hℬ.exists_subset_of_mem_open hxi (h𝓤 i)
  exact ⟨B, ⟨hBℬ, i, hBUi⟩, hxB⟩

/-- **Stacks 0D5P (existence).** A collection `B` of subsets of `X` which covers `X` and which
refines its own pairwise intersections is a topological basis for the topology it generates.

Ported from `StacksCore/Topology/Bases/OfCollection.lean` (Apache-2.0). -/
@[phys_tier core "basis from collection",
  phys_tag "0D5P" "existence",
  lit_ref STACKS "0D5P" "existence"]
theorem isTopologicalBasis_generateFrom {X : Type*} {B : Set (Set X)}
    (hcov : ⋃₀ B = univ)
    (hinter : ∀ B₁ ∈ B, ∀ B₂ ∈ B, ∀ x ∈ B₁ ∩ B₂, ∃ B₃ ∈ B, x ∈ B₃ ∧ B₃ ⊆ B₁ ∩ B₂) :
    @TopologicalSpace.IsTopologicalBasis X (TopologicalSpace.generateFrom B) B :=
  @TopologicalSpace.IsTopologicalBasis.mk X (TopologicalSpace.generateFrom B) B hinter hcov rfl

add_to_phys_tag "0D5P" "uniqueness" TopologicalSpace.IsTopologicalBasis.eq_generateFrom
add_to_lit_ref STACKS "0D5P" "uniqueness" TopologicalSpace.IsTopologicalBasis.eq_generateFrom

/-! ## 3. Locally Quasi-Compact Spaces & Open Surjections (Stacks 0068) -/

add_to_phys_tag "0068" "locally quasi-compact" LocallyCompactSpace
add_to_lit_ref STACKS "0068" "locally quasi-compact" LocallyCompactSpace

/-- A continuous open surjection carries a fundamental system of quasi-compact open
neighbourhoods to one: the image of such a neighbourhood of a preimage of `y` is open because
the map is open, quasi-compact because it is continuous, and contains `y`.

Ported from `StacksCore/Topology/Compact/LocallyQuasiCompact.lean` (Apache-2.0; untagged
companion lemma in the file for Stacks 0068). -/
@[phys_tier core "compact-open nhds push"]
theorem IsOpenMap.hasBasis_nhds_isOpen_isCompact {X Y : Type*} [TopologicalSpace X]
    [TopologicalSpace Y] {f : X → Y} (hopen : IsOpenMap f) (hcont : Continuous f)
    (hsurj : Function.Surjective f)
    (hbasis : ∀ x : X, (nhds x).HasBasis (fun U : Set X ↦ IsOpen U ∧ IsCompact U ∧ x ∈ U) id)
    (y : Y) :
    (nhds y).HasBasis (fun V : Set Y ↦ IsOpen V ∧ IsCompact V ∧ y ∈ V) id := by
  obtain ⟨x, rfl⟩ := hsurj y
  have himage := (hbasis x).map f
  rw [hopen.map_nhds_eq hcont.continuousAt] at himage
  refine himage.to_hasBasis' ?_ ?_
  · rintro U ⟨hU, hUc, hxU⟩
    exact ⟨f '' U, ⟨hopen U hU, hUc.image hcont, ⟨x, hxU, rfl⟩⟩, Set.Subset.rfl⟩
  · rintro V ⟨hV, -, hxV⟩
    exact hV.mem_nhds hxV

/-! ## 4. Tube Lemma, Clopen Refinement, Locally Finite Families & FIP (005N, 08ZZ, 0BDS, 005D) -/

add_to_phys_tag "005N" "tube lemma" generalized_tube_lemma
add_to_lit_ref STACKS "005N" "tube lemma" generalized_tube_lemma

add_to_phys_tag "08ZZ" "disjoint clopen cover"
  TopologicalSpace.IsOpenCover.exists_finite_nonempty_disjoint_clopen_cover
add_to_lit_ref STACKS "08ZZ" "disjoint clopen cover"
  TopologicalSpace.IsOpenCover.exists_finite_nonempty_disjoint_clopen_cover

add_to_phys_tag "0BDS" "locally finite family" LocallyFinite
add_to_lit_ref STACKS "0BDS" "locally finite family" LocallyFinite

add_to_phys_tag "005D" "finite intersection" CompactSpace.iInter_nonempty
add_to_lit_ref STACKS "005D" "finite intersection" CompactSpace.iInter_nonempty

-- Pure-kernel and concrete instantiation checks
verify_phys_tier_core
assert_pure_kernel relatively_compact_refinement
assert_pure_kernel refine_open_cover_by_basis
assert_pure_kernel isTopologicalBasis_generateFrom
assert_pure_kernel IsOpenMap.hasBasis_nhds_isOpen_isCompact

#check @relatively_compact_refinement
#check @refine_open_cover_by_basis
#check @isTopologicalBasis_generateFrom
#check @IsOpenMap.hasBasis_nhds_isOpen_isCompact
#phys_tiers?
#phys_tags?
#lit_refs?

/-- Concrete instantiation of `relatively_compact_refinement` on `Unit` with the trivial
one-chart cover `fun (_ : Unit) => Set.univ`. -/
example :
    ∃ V : Unit → Set Unit,
      (∀ i, IsOpen (V i)) ∧ (⋃ i, V i = Set.univ) ∧ (∀ i, closure (V i) ⊆ Set.univ) :=
  relatively_compact_refinement (fun (_ : Unit) => (Set.univ : Set Unit))
    (fun _ => isOpen_univ) (iUnion_const Set.univ)

end PhysProof.Topology.StacksCoreCover

#lint only vacuousDecl sorryInDef barePropField universeBumpWitness unusedPhysicsHyp
