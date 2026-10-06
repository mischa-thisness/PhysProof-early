import PhysProof.Physics.QFT.FreeField.FockSpace

set_option autoImplicit false

/-!
Controls for BosonLaplaceIndependent.lean. EXPECTED: exactly two errors (M1, M2 `example`s),
and the structural check prints `false` for both mutants and `true` for the faithful copy.
-/

open TensorProduct
universe u
namespace PhysProof
open private bosonGramPerm bosonGramPerm_cons_laplace from PhysProof.Physics.QFT.FreeField.FockSpace

abbrev FaithfulStmt : Prop :=
  ∀ (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : h) (g : Fin n → h) (k : Fin (n + 1) → h),
    bosonGramPerm h (Fin.cons f g) k =
      ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) *
        bosonGramPerm h g (fun i => k (j.succAbove i))

/-- M1: column of the minor taken as `i.succ` instead of `j.succAbove i`. -/
abbrev Mutant1 : Prop :=
  ∀ (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : h) (g : Fin n → h) (k : Fin (n + 1) → h),
    bosonGramPerm h (Fin.cons f g) k =
      ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) *
        bosonGramPerm h g (fun i => k i.succ)

/-- M2: inner-product arguments swapped (conjugate), `⟪k j, f⟫` instead of `⟪f, k j⟫`. -/
abbrev Mutant2 : Prop :=
  ∀ (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : h) (g : Fin n → h) (k : Fin (n + 1) → h),
    bosonGramPerm h (Fin.cons f g) k =
      ∑ j : Fin (n + 1), @inner ℂ h _ (k j) f *
        bosonGramPerm h g (fun i => k (j.succAbove i))

example : FaithfulStmt.{u} := @bosonGramPerm_cons_laplace.{u}
example : Mutant1.{u} := @bosonGramPerm_cons_laplace.{u}   -- M1: must FAIL
example : Mutant2.{u} := @bosonGramPerm_cons_laplace.{u}   -- M2: must FAIL

open Lean Elab Command in
run_cmd do
  let ax ← liftCoreM <| realizeGlobalConstNoOverload (mkIdent `bosonGramPerm_cons_laplace)
  let axI ← getConstInfo ax
  for s in [`PhysProof.FaithfulStmt, `PhysProof.Mutant1, `PhysProof.Mutant2] do
    let sI ← getConstInfo s
    let v := sI.value!.instantiateLevelParams sI.levelParams (axI.levelParams.map Level.param)
    logInfo m!"{s}: structurally equal to axiom type = {axI.type == v}"

end PhysProof
