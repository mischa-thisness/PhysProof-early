import PhysProof.Foundations.Metatheory.Soundness

set_option autoImplicit false

/-!
s919 adversarial verification of the scout verdict DEGENERATE_TRUE for
`PhysProof.Metatheory.typeCheck_sound` (Soundness.lean:322).

Independent of the scout's probe:
* the statement is copied VERBATIM from the source and checked against the
  axiom in both directions (`:= @typeCheck_sound` and `= type_of% ...` by `rfl`);
* the proof is a pure term (no `simp`), so no `propext` from the simp set;
* the degeneracy is stated as its own theorem: the hypothesis is unsatisfiable
  for every input, because `typeCheck` is definitionally `.outOfFuel`;
* the conclusion carries no content of its own: for an uninterpreted judgment
  `R`, the conclusion schema fails in the empty model, so everything the
  axiom-free proof uses is the false hypothesis.
-/

namespace S919.TargetsMetaVerify

open PhysProof.Metatheory

/-- The stub at the definitional level: every call returns `.outOfFuel`. -/
theorem typeCheck_is_stub (env : VEnv) (decl : VConstant) (fuel : Nat) :
    typeCheck env decl fuel = .outOfFuel := rfl

/-- Degeneracy witness: the axiom's hypothesis is never satisfiable. -/
theorem typeCheck_never_accepts (env : VEnv) (decl : VConstant) (fuel : Nat) :
    typeCheck env decl fuel ≠ .accepted :=
  fun h => TypeCheckResult.noConfusion ((typeCheck_is_stub env decl fuel).symm.trans h)

/-- The statement, copied verbatim from Soundness.lean:322-324 (binders made
    explicit with `∀`), proved WITHOUT the axiom by a pure term. -/
theorem typeCheck_sound_verbatim :
    ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      typeCheck env decl fuel = .accepted →
      ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u) :=
  fun env decl fuel h => absurd h (typeCheck_never_accepts env decl fuel)

/-- Copy fidelity, direction 1: the axiom inhabits the verbatim copy. -/
example :
    ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      typeCheck env decl fuel = .accepted →
      ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u) :=
  @PhysProof.Metatheory.typeCheck_sound

/-- Copy fidelity, direction 2: the axiom-free proof inhabits the axiom's
    elaborated type. -/
example : type_of% @PhysProof.Metatheory.typeCheck_sound := typeCheck_sound_verbatim

/-- Copy fidelity, syntactic: the two types are definitionally (here, literally) equal. -/
example :
    (∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      typeCheck env decl fuel = .accepted →
      ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u))
    = type_of% @PhysProof.Metatheory.typeCheck_sound := rfl

/-- The conclusion alone has no content independent of the judgment: in the
    empty model of the judgment it is false (so the axiom-free proof draws
    everything from the unsatisfiable hypothesis). -/
theorem conclusion_fails_in_empty_model (env : VEnv) (decl : VConstant) :
    ¬ ∃ u : VLevel,
      (fun (_ : VEnv) (_ : Nat) (_ : VCtx) (_ _ _ : VExpr) => False)
        env decl.uvars [] decl.type decl.type (VExpr.sort u) :=
  fun ⟨_, h⟩ => h

end S919.TargetsMetaVerify

set_option pp.universes true in
#check @PhysProof.Metatheory.typeCheck_sound
#print PhysProof.Metatheory.typeCheck_sound
#print PhysProof.Metatheory.typeCheck

#print axioms S919.TargetsMetaVerify.typeCheck_is_stub
#print axioms S919.TargetsMetaVerify.typeCheck_never_accepts
#print axioms S919.TargetsMetaVerify.typeCheck_sound_verbatim
#print axioms S919.TargetsMetaVerify.conclusion_fails_in_empty_model
