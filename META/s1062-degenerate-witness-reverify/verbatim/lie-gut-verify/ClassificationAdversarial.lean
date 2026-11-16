import PhysProof.Algebra.LieGroup.CompactSimple
set_option autoImplicit false

/-! s919 lie-gut re-run of META/s918-scope/ym-closure-audit/scope_csc.lean (namespace renamed).
    s918 ym-closure-audit: is `compact_simple_classification`, AS STATED, provable?
    Its `HasDynkinType G τ` never mentions G (s647 audit), so the claim is just
    "some irreducible root system with τ's invariants exists". Witness: A₁ in ℝ¹. -/

namespace PhysProof.S919LieGutVerifyCSC
open PhysProof

noncomputable def e1 : EuclideanSpace ℝ (Fin 1) := EuclideanSpace.single 0 1

lemma e1_ne_zero : e1 ≠ 0 := by
  intro h
  have := congrArg (fun v : EuclideanSpace ℝ (Fin 1) => v 0) h
  simp [e1] at this

lemma inner_e1 : @inner ℝ _ _ e1 e1 = (1 : ℝ) := by
  simp [e1]

lemma e1_ne_neg : e1 ≠ -e1 := by
  intro h
  have := congrArg (fun v : EuclideanSpace ℝ (Fin 1) => v 0) h
  simp [e1] at this
  norm_num at this

lemma eq_smul_e1 (v : EuclideanSpace ℝ (Fin 1)) : v = (v 0) • e1 := by
  ext i
  fin_cases i
  simp [e1]

noncomputable def A1 : RootSystem (EuclideanSpace ℝ (Fin 1)) where
  roots := {e1, -e1}
  roots_nonzero := by
    intro α hα
    simp only [Finset.mem_insert, Finset.mem_singleton] at hα
    rcases hα with rfl | rfl
    · exact e1_ne_zero
    · exact neg_ne_zero.mpr e1_ne_zero
  roots_span := by
    rw [eq_top_iff]
    intro v _
    rw [eq_smul_e1 v]
    apply Submodule.smul_mem
    apply Submodule.subset_span
    simp
  reduced := by
    intro α hα c hc
    simp only [Finset.mem_insert, Finset.mem_singleton] at hα hc
    have key : ∀ (a b : ℝ), a • e1 = b • e1 → a = b := by
      intro a b hab
      have := congrArg (fun v : EuclideanSpace ℝ (Fin 1) => v 0) hab
      simpa [e1] using this
    rcases hα with rfl | rfl
    · rcases hc with h | h
      · left; exact key c 1 (by simpa using h)
      · right; exact key c (-1) (by simpa using h)
    · rcases hc with h | h
      · right; have := key (-c) 1 (by rw [neg_smul, ← smul_neg]; simpa using h)
        linarith
      · left; have := key (-c) (-1) (by rw [neg_smul, ← smul_neg, neg_smul, one_smul]; simpa using h)
        linarith
  reflection_stable := by
    intro α hα β hβ
    simp only [Finset.mem_insert, Finset.mem_singleton] at hα hβ ⊢
    rcases hα with rfl | rfl <;> rcases hβ with rfl | rfl <;>
      simp only [inner_e1, inner_neg_left, inner_neg_right] <;> norm_num <;>
      first
        | module
        | (right; module)
        | (left; module)
  cartan_integers := by
    intro α hα β hβ
    simp only [Finset.mem_insert, Finset.mem_singleton] at hα hβ
    rcases hα with rfl | rfl <;> rcases hβ with rfl | rfl <;>
      simp only [inner_e1, inner_neg_left, inner_neg_right]
    · exact ⟨2, by norm_num⟩
    · exact ⟨-2, by norm_num⟩
    · exact ⟨-2, by norm_num⟩
    · exact ⟨2, by norm_num⟩

lemma A1_irreducible : A1.IsIrreducible := by
  rintro ⟨Φ₁, Φ₂, ⟨x, hx⟩, ⟨y, hy⟩, hU, hD, hO⟩
  have hx' : x ∈ ({e1, -e1} : Finset _) := by rw [show ({e1, -e1} : Finset _) = A1.roots from rfl, ← hU]; exact Finset.mem_union_left _ hx
  have hy' : y ∈ ({e1, -e1} : Finset _) := by rw [show ({e1, -e1} : Finset _) = A1.roots from rfl, ← hU]; exact Finset.mem_union_right _ hy
  have hxy : x ≠ y := fun h => Finset.disjoint_left.mp hD hx (h ▸ hy)
  have := hO x hx y hy
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx' hy'
  rcases hx' with rfl | rfl <;> rcases hy' with rfl | rfl
  · exact hxy rfl
  · rw [inner_neg_right, inner_e1] at this; norm_num at this
  · rw [inner_neg_left, inner_e1] at this; norm_num at this
  · exact hxy rfl

lemma A1_card : A1.roots.card = 2 := by
  show ({e1, -e1} : Finset _).card = 2
  rw [Finset.card_insert_of_notMem (by simpa using e1_ne_neg)]
  simp

/-- The exact type of `PhysProof.compact_simple_classification`, proved. -/
theorem compact_simple_classification_as_stated (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    ∃ τ : DynkinType, HasDynkinType G τ :=
  ⟨.A 1 le_rfl, A1, A1_irreducible, by simpa [DynkinType.dim, DynkinType.rank] using A1_card⟩

end PhysProof.S919LieGutVerifyCSC

#print axioms PhysProof.S919LieGutVerifyCSC.compact_simple_classification_as_stated
-- type identity check against the axiom
example : (∀ (G : Type) [TopologicalSpace G] [Group G] [PhysProof.CompactSimpleLieGroup G],
    ∃ τ : PhysProof.DynkinType, PhysProof.HasDynkinType G τ) :=
  fun G _ _ _ => PhysProof.S919LieGutVerifyCSC.compact_simple_classification_as_stated G

-- same type as the axiom (universe-polymorphic): proof-irrelevant equality typechecks only if
-- the two propositions are definitionally the same type
universe u in
example (G : Type u) [TopologicalSpace G] [Group G] [PhysProof.CompactSimpleLieGroup G] :
    PhysProof.compact_simple_classification G =
      PhysProof.S919LieGutVerifyCSC.compact_simple_classification_as_stated G := rfl

-- exact elaborated type, universe-polymorphic
example : type_of% @PhysProof.compact_simple_classification.{0} :=
  fun G _ _ _ => PhysProof.S919LieGutVerifyCSC.compact_simple_classification_as_stated G

/-! ## Independent adversarial checks (s919 lie-gut-verify) -/

-- 0. What the library's olean actually contains for the axiom (compare with source text).
#check @PhysProof.compact_simple_classification
#print PhysProof.compact_simple_classification
#print PhysProof.HasDynkinType

namespace PhysProof.S919LieGutVerifyCSC
open PhysProof

universe u v

-- 1. Exact elaborated type at an ARBITRARY universe (not only .{0}).
example : type_of% @PhysProof.compact_simple_classification.{u} :=
  @compact_simple_classification_as_stated.{u}

-- 1b. As a named theorem whose type is literally the axiom's type, so #print axioms covers it.
theorem csc_exact : type_of% @PhysProof.compact_simple_classification.{u} :=
  fun G _ _ _ => compact_simple_classification_as_stated G

-- 2. The conclusion is G-free: one closed term with NO group in scope proves it for every G.
theorem csc_core : ∃ τ : DynkinType, ∃ Φ : RootSystem (EuclideanSpace ℝ (Fin τ.rank)),
    Φ.IsIrreducible ∧ Φ.roots.card = τ.dim - τ.rank :=
  ⟨.A 1 le_rfl, A1, A1_irreducible, by simpa [DynkinType.dim, DynkinType.rank] using A1_card⟩

theorem csc_from_core : type_of% @PhysProof.compact_simple_classification.{u} :=
  fun _ _ _ _ => csc_core

-- 3. HasDynkinType does not depend on G, definitionally, even across universes.
theorem hasDynkinType_G_independent (G : Type u) (H : Type v)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    [TopologicalSpace H] [Group H] [CompactSimpleLieGroup H] (τ : DynkinType) :
    HasDynkinType G τ ↔ HasDynkinType H τ := Iff.rfl

-- 3b. ... and lieDim is one constant for every compact simple group, by rfl.
theorem lieDim_G_independent (G : Type u) (H : Type v)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    [TopologicalSpace H] [Group H] [CompactSimpleLieGroup H] :
    lieDim G = lieDim H := rfl

-- 4. The instance arguments are never used: the predicate holds with the
--    CompactSimpleLieGroup instance replaced by ANY instance term (here: passed explicitly).
theorem hasDynkinType_ignores_instance (G : Type u) [TopologicalSpace G] [Group G]
    (i j : CompactSimpleLieGroup G) (τ : DynkinType) :
    @HasDynkinType G _ _ i τ ↔ @HasDynkinType G _ _ j τ := Iff.rfl

end PhysProof.S919LieGutVerifyCSC

#print axioms PhysProof.S919LieGutVerifyCSC.csc_exact
#print axioms PhysProof.S919LieGutVerifyCSC.csc_core
#print axioms PhysProof.S919LieGutVerifyCSC.csc_from_core
#print axioms PhysProof.S919LieGutVerifyCSC.hasDynkinType_G_independent
#print axioms PhysProof.S919LieGutVerifyCSC.lieDim_G_independent
#print axioms PhysProof.S919LieGutVerifyCSC.hasDynkinType_ignores_instance
