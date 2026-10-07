import PhysProof.Physics.QFT.Axioms.LCQFT
set_option autoImplicit false

/-! S3 (skeptic 1): two sub-claims of the verdict.

(a) "At u = 1 ... only constant or empty witnesses can inhabit it." Tested by exhibiting
    a universe-1 witness whose family is neither constant nor empty.
(b) "of the three promised clauses only locality needs the causal mixin." Tested for
    clause (iii): covariance of the canonical net on an ARBITRARY GlobHypSpacetime under
    an ARBITRARY LocMorphism self-map, with no CausalOrderOn binder. -/

open PhysProof.LCQFT

namespace S920Sk1

abbrev LiveConcl (A : LocCovQFTTheory) (M_Mink : GlobHypSpacetime) : Prop :=
  Nonempty (Σ (subalg : Set M_Mink.carrier → Type),
      ((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set M_Mink.carrier) → subalg O → A.algebra M_Mink))

/-- (a) A universe-1 witness with a NON-constant, non-empty family `O ↦ PLift O.Nonempty`. -/
theorem live_u1_nonconstant_witness (A : LocCovQFTTheory.{1}) (M : GlobHypSpacetime.{1})
    (x0 : A.algebra M) : LiveConcl A M :=
  ⟨⟨fun O => PLift O.Nonempty, fun _ _ h p => ⟨p.down.mono h⟩, fun _ _ => x0⟩⟩

/-- The family really is non-constant: empty at `∅`, inhabited at `univ`. -/
theorem u1_family_nonconstant (M : GlobHypSpacetime.{1}) (p : M.carrier) :
    IsEmpty (PLift (∅ : Set M.carrier).Nonempty) ∧
      Nonempty (PLift (Set.univ : Set M.carrier).Nonempty) :=
  ⟨⟨fun h => Set.not_nonempty_empty h.down⟩, ⟨⟨⟨p, trivial⟩⟩⟩⟩

/-- Non-vacuity at universe 1: the binders are instantiable (library trivial theory at
universe 1, a nonempty universe-1 carrier). -/
example : LiveConcl trivialLocCovQFTTheory.{1} { carrier := ULift.{1} (Fin 4 → ℝ), dim := 4 } :=
  live_u1_nonconstant_witness _ _ PUnit.unit

example : IsEmpty (PLift (∅ : Set (ULift.{1} (Fin 4 → ℝ))).Nonempty) ∧
      Nonempty (PLift (Set.univ : Set (ULift.{1} (Fin 4 → ℝ))).Nonempty) :=
  u1_family_nonconstant { carrier := ULift.{1} (Fin 4 → ℝ), dim := 4 } ⟨0⟩

/-! (b) covariance on an arbitrary spacetime -/

@[reducible] def regionOf (M : GlobHypSpacetime) (O : Set M.carrier) : GlobHypSpacetime where
  carrier := ↥O
  dim := M.dim

def regionEmbed (M : GlobHypSpacetime) (O : Set M.carrier) :
    LocMorphism (regionOf M O) M where
  map := Subtype.val
  injective := Subtype.val_injective

/-- The restriction of a self-morphism `g` to a region `O → g '' O`. -/
def regionImage (M : GlobHypSpacetime) (g : LocMorphism M M) (O : Set M.carrier) :
    LocMorphism (regionOf M O) (regionOf M (g.map '' O)) where
  map := fun x => ⟨g.map x.1, Set.mem_image_of_mem _ x.2⟩
  injective := fun x y h => Subtype.ext (g.injective (congrArg Subtype.val h))

/-- **Covariance with no causal order**: on any spacetime, for any LocMorphism self-map,
the canonical net is transported compatibly with the embeddings. -/
theorem covariance_any_M (A : LocCovQFTTheory) (M : GlobHypSpacetime) (g : LocMorphism M M)
    (O : Set M.carrier) (x : A.algebra (regionOf M O)) :
    A.push (regionEmbed M (g.map '' O)) (A.push (regionImage M g O) x)
      = A.push g (A.push (regionEmbed M O) x) := by
  rw [← A.push_comp, ← A.push_comp]
  rfl

end S920Sk1

#print axioms S920Sk1.live_u1_nonconstant_witness
#print axioms S920Sk1.u1_family_nonconstant
#print axioms S920Sk1.covariance_any_M
