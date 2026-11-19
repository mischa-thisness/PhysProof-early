import PhysProof.Physics.QFT.Axioms.CausalMixin
set_option autoImplicit false

/-! P2 (s920 wall re-verify): the live statement is ALSO closed by the honest
canonical net (not only by the PEmpty witness), for an ARBITRARY
`M_Mink : GlobHypSpacetime` at universe 0 — and the canonical net satisfies
isotony-as-law there without any `CausalOrderOn` instance. So neither the
existential nor the isotony clauses need Minkowski or a causal order; only
locality does. Universe caveat recorded at the end. -/

open PhysProof PhysProof.LCQFT

namespace S920HK

/-- A region of an arbitrary spacetime as its own spacetime skeleton. -/
@[reducible] def regionOf (M : GlobHypSpacetime) (O : Set M.carrier) : GlobHypSpacetime where
  carrier := ↥O
  dim := M.dim

def regionEmbed (M : GlobHypSpacetime) (O : Set M.carrier) :
    LocMorphism (regionOf M O) M where
  map := Subtype.val
  injective := Subtype.val_injective

def regionIncl (M : GlobHypSpacetime) {O₁ O₂ : Set M.carrier} (h : O₁ ⊆ O₂) :
    LocMorphism (regionOf M O₁) (regionOf M O₂) where
  map := Set.inclusion h
  injective := Set.inclusion_injective h

/-- The live conclusion, verbatim. -/
abbrev LiveConcl (A : LocCovQFTTheory) (M_Mink : GlobHypSpacetime) : Prop :=
  Nonempty (Σ (subalg : Set M_Mink.carrier → Type),
      ((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set M_Mink.carrier) → subalg O → A.algebra M_Mink))

/-- **The canonical-net witness, arbitrary M (universe 0).** -/
theorem live_closed_by_canonical_net
    (A : LocCovQFTTheory.{0}) (M_Mink : GlobHypSpacetime.{0}) : LiveConcl A M_Mink :=
  ⟨⟨fun O => A.algebra (regionOf M_Mink O),
    fun _ _ h => A.push (regionIncl M_Mink h),
    fun O => A.push (regionEmbed M_Mink O)⟩⟩

/-- Isotony as LAW for the canonical net on an ARBITRARY spacetime: identity. -/
theorem canonical_incl_refl (A : LocCovQFTTheory) (M : GlobHypSpacetime)
    (O : Set M.carrier) (x : A.algebra (regionOf M O)) :
    A.push (regionIncl M (Set.Subset.refl O)) x = x :=
  A.push_id _ x

/-- Isotony as LAW: composition. -/
theorem canonical_incl_trans (A : LocCovQFTTheory) (M : GlobHypSpacetime)
    {O₁ O₂ O₃ : Set M.carrier} (h₁ : O₁ ⊆ O₂) (h₂ : O₂ ⊆ O₃)
    (x : A.algebra (regionOf M O₁)) :
    A.push (regionIncl M (h₁.trans h₂)) x
      = A.push (regionIncl M h₂) (A.push (regionIncl M h₁) x) :=
  A.push_comp (regionIncl M h₂) (regionIncl M h₁) x

/-- Isotony as LAW: embedding compatibility. -/
theorem canonical_embed_incl (A : LocCovQFTTheory) (M : GlobHypSpacetime)
    {O₁ O₂ : Set M.carrier} (h : O₁ ⊆ O₂) (x : A.algebra (regionOf M O₁)) :
    A.push (regionEmbed M O₂) (A.push (regionIncl M h) x) = A.push (regionEmbed M O₁) x :=
  (A.push_comp (regionEmbed M O₂) (regionIncl M h) x).symm

/-- On `minkowskiGlobHyp` the arbitrary-M construction IS the library canonical
net (`canonicalNet`, `canonicalIncl`, `canonicalEmbed` of CausalMixin.lean), by rfl. -/
example (A : LocCovQFTTheory.{0}) (O : Set MinkowskiSpace) :
    A.algebra (regionOf minkowskiGlobHyp O) = canonicalNet A O := rfl
example (A : LocCovQFTTheory.{0}) {O₁ O₂ : Set MinkowskiSpace} (h : O₁ ⊆ O₂) :
    A.push (regionIncl minkowskiGlobHyp h) = canonicalIncl A h := rfl
example (A : LocCovQFTTheory.{0}) (O : Set MinkowskiSpace) :
    A.push (regionEmbed minkowskiGlobHyp O) = canonicalEmbed A O := rfl

/-- The library canonical net closes the live statement at `minkowskiGlobHyp`. -/
theorem live_closed_by_library_canonical_net (A : LocCovQFTTheory.{0}) :
    LiveConcl A minkowskiGlobHyp :=
  ⟨⟨canonicalNet A, fun _ _ h => canonicalIncl A h, canonicalEmbed A⟩⟩

-- **Universe caveat.** At universe level 1 the canonical net does NOT fit the
-- live `subalg : Set _ → Type` slot (`A.algebra _ : Type 1`). Recorded as an
-- elaboration failure (logged as info by `#check_failure`, not an error).
#check_failure (fun (A : LocCovQFTTheory.{1}) (M : GlobHypSpacetime.{1}) =>
  (⟨⟨fun O => A.algebra (regionOf M O),
    fun _ _ h => A.push (regionIncl M h),
    fun O => A.push (regionEmbed M O)⟩⟩ : LiveConcl A M))

end S920HK

#print axioms S920HK.live_closed_by_canonical_net
#print axioms S920HK.canonical_incl_refl
#print axioms S920HK.canonical_incl_trans
#print axioms S920HK.canonical_embed_incl
#print axioms S920HK.live_closed_by_library_canonical_net
