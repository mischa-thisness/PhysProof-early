import PhysProof.Physics.QFT.Axioms.LCQFT
set_option autoImplicit false

/-! P1 (s920 wall re-verify): the live statement of
`haagKastler_is_lcqft_on_minkowski_unconditional` is degenerately provable,
and is equivalent to `True` for every `A` and `M_Mink`. -/

open PhysProof.LCQFT

-- The live statement, with its universe parameters.
#check @haagKastler_is_lcqft_on_minkowski_unconditional
set_option pp.universes true in
#check @haagKastler_is_lcqft_on_minkowski_unconditional
set_option pp.universes true in
#check @LocCovQFT.algebra

/-- The live conclusion, copied verbatim as a predicate of `A` and `M_Mink`. -/
abbrev LiveConcl (A : LocCovQFTTheory) (M_Mink : GlobHypSpacetime) : Prop :=
  Nonempty (Σ (subalg : Set M_Mink.carrier → Type),
      ((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set M_Mink.carrier) → subalg O → A.algebra M_Mink))

/-- The live statement's type equals `LiveConcl` (sanity: we are probing the
right proposition, not a paraphrase). -/
example (A : LocCovQFTTheory) (M_Mink : GlobHypSpacetime) : LiveConcl A M_Mink =
    (Nonempty (Σ (subalg : Set M_Mink.carrier → Type),
      ((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set M_Mink.carrier) → subalg O → A.algebra M_Mink))) := rfl

/-- **Degenerate proof of the live statement, verbatim type.** The empty
assignment: `subalg := fun _ => PEmpty`; both maps are `PEmpty.elim`. -/
theorem live_statement_degenerate_proof
    (A : LocCovQFTTheory) (M_Mink : GlobHypSpacetime) :
    Nonempty (Σ (subalg : Set M_Mink.carrier → Type),
      ((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set M_Mink.carrier) → subalg O → A.algebra M_Mink)) :=
  ⟨⟨fun _ => PEmpty, fun _ _ _ e => e.elim, fun _ e => e.elim⟩⟩

/-- **Exact characterisation: live statement ↔ True**, uniformly in `A`, `M_Mink`. -/
theorem live_iff_true (A : LocCovQFTTheory) (M_Mink : GlobHypSpacetime) :
    LiveConcl A M_Mink ↔ True :=
  ⟨fun _ => trivial, fun _ => live_statement_degenerate_proof A M_Mink⟩

/-- **A-independence**: the conclusion mentions `A` only through the codomain
type `A.algebra M_Mink`, and holds for ANY codomain type `X` and ANY carrier
type `C` — so it carries no information about `A`'s axioms (Einstein causality,
time-slice) or about Minkowski space. -/
theorem live_shape_holds_for_any_types (C : Type*) (X : Type*) :
    Nonempty (Σ (subalg : Set C → Type),
      ((O₁ O₂ : Set C) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set C) → subalg O → X)) :=
  ⟨⟨fun _ => PEmpty, fun _ _ _ e => e.elim, fun _ e => e.elim⟩⟩

/-- **Non-vacuity of the binders**: there is a `LocCovQFTTheory` and a
`GlobHypSpacetime` to instantiate the statement at (library witnesses), and
the statement is then "proved" — so it is not vacuous, merely empty of content. -/
example : LiveConcl trivialLocCovQFTTheory { carrier := Fin 4 → ℝ, dim := 4 } :=
  live_statement_degenerate_proof _ _

/-- **The empty theory**: `algebra := fun _ => PEmpty` is ALSO a
`LocCovQFTTheory` (timeSlice: every map into an empty type is surjective;
einsteinCausality: vacuous over empty observables). The live conclusion holds
for it too: it carries no observable content at all. -/
def emptyLocCovQFTTheory : LocCovQFTTheory where
  algebra := fun _ => PEmpty
  push := fun _ => id
  push_id := fun _ _ => rfl
  push_comp := fun _ _ _ => rfl
  einsteinCausality := fun _ _ _ _ _ _ _ _ => rfl
  timeSlice := fun _ _ _ _ b => b.elim

example (M : GlobHypSpacetime) : LiveConcl emptyLocCovQFTTheory M :=
  live_statement_degenerate_proof _ _

/-- A second, non-empty degenerate witness: the global algebra assigned to
every region, all maps the identity. Also closes the live statement whenever
`A.algebra M_Mink : Type` (universe 0), showing the empty witness is not the
only gaming route. -/
theorem live_statement_constant_witness
    (A : LocCovQFTTheory.{0}) (M_Mink : GlobHypSpacetime.{0}) :
    LiveConcl A M_Mink :=
  ⟨⟨fun _ => A.algebra M_Mink, fun _ _ _ x => x, fun _ x => x⟩⟩

#print axioms live_statement_degenerate_proof
#print axioms live_iff_true
#print axioms live_shape_holds_for_any_types
#print axioms emptyLocCovQFTTheory
#print axioms live_statement_constant_witness
