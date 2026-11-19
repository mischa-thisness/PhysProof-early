import PhysProof.Physics.QFT.Axioms.LCQFT
set_option autoImplicit false

/-! P1b: the degenerate proof's type is DEFINITIONALLY the live theorem's type, at every
universe — so `live_statement_degenerate_proof` is a drop-in body for the sorry. -/

open PhysProof.LCQFT

universe u

theorem live_degenerate_universe_poly :
    ∀ (A : LocCovQFTTheory.{u}) (M_Mink : GlobHypSpacetime.{u}),
    Nonempty (Σ (subalg : Set M_Mink.carrier → Type),
      ((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set M_Mink.carrier) → subalg O → A.algebra M_Mink)) :=
  fun _ _ => ⟨⟨fun _ => PEmpty, fun _ _ _ e => e.elim, fun _ e => e.elim⟩⟩

/-- Type-match check: the live statement's type (read off the constant, sorry body
discarded by `type_of%`) is defeq to the one proved above. -/
example : (type_of% @haagKastler_is_lcqft_on_minkowski_unconditional.{u}) =
    (type_of% @live_degenerate_universe_poly.{u}) := rfl

/-- And the live constant can be REPLACED by the degenerate proof (same Prop). -/
example : ∀ (A : LocCovQFTTheory.{u}) (M_Mink : GlobHypSpacetime.{u}),
    Nonempty (Σ (subalg : Set M_Mink.carrier → Type),
      ((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set M_Mink.carrier) → subalg O → A.algebra M_Mink)) :=
  live_degenerate_universe_poly

#print axioms live_degenerate_universe_poly
#print axioms haagKastler_is_lcqft_on_minkowski_unconditional
