/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

import PhysProof.Linter
import PhysProof.Util.PhysTagAttribute

/-!
# Regression Suite: PhysProof Kernel Linter Robustness & Tag Normalization

Standalone MetaM verification of the `PhysProof.Linter` blind-spot fixes:
1. `private` declaration mangling (`_private.*.PhysProof.*`) is unwrapped across all linters.
2. `vacuousDecl` flags `True`, `True ∧ True`, nested `∃ x y, True`, and `Prop`-valued `def`
   bodies (`def ... : Prop := True`, `def ... : Nat → Prop := fun _ => ∃ y : Nat, True`),
   while passing genuine propositions and predicates (`def Pos (n : Nat) : Prop := n > 0`,
   dependent inhabitation bundles).
3. `sorryInDef` flags both direct `sorryAx` in `def` values (including `private def` and
   proof fields) and `sorryAx` hidden inside elaborator-abstracted `_proof_*` auxiliary
   constants where the outer `def` value itself has `val.value.hasSorry = false`.
4. `PhysProof.Tag.addLitRef` normalizes 4-character `STACKS` locators to uppercase.
-/

set_option linter.unusedVariables false

namespace PhysProof.LinterRobustnessTest

open Lean Meta

/-! ## 1. Positive fixtures (must be flagged -> `some msg`) -/

private theorem privVacTrue : True := trivial

private theorem privVacNestedExists : ∃ x y : Nat, True := ⟨0, 0, trivial⟩

private theorem privVacAndTrue : True ∧ True := ⟨trivial, trivial⟩

def defVacTrue : Prop := True

def defVacPredExists : Nat → Prop := fun _ => ∃ y : Nat, True

private def privDefVacTrue : Prop := True

-- Silence compiler warning in test output while keeping actual `sorryAx` in the kernel term:
#guard_msgs(drop warning) in
def defWithSorryField : { n : Nat // n > 0 } := ⟨1, by sorry⟩

#guard_msgs(drop warning) in
private def privDefWithSorryField : { n : Nat // n > 0 } := ⟨1, by sorry⟩

private structure PrivVacStruct where
  trivialField : True

/-! ## 2. Construct an explicit abstracted `_proof_1` fixture at the kernel level -/

-- Build `PhysProof.LinterRobustnessTest.defAbstractedSorry._proof_1` containing `sorryAx`,
-- then build `PhysProof.LinterRobustnessTest.defAbstractedSorry` referencing ONLY that
-- `_proof_1` constant so `val.value.hasSorry == false`.
#guard_msgs(drop warning) in
run_elab do
  let baseName := `PhysProof.LinterRobustnessTest.defAbstractedSorry
  let proofName := Name.str baseName "_proof_1"
  let propTy ← Lean.Elab.Term.elabType (← `((1 : Nat) > 0))
  Lean.Elab.Term.synthesizeSyntheticMVarsNoPostponing
  let propTy ← instantiateMVars propTy
  let sorryProof ← mkSorry propTy false
  addDecl <| Declaration.thmDecl {
    name := proofName
    levelParams := []
    type := propTy
    value := sorryProof
  }
  let subtypeTy ← Lean.Elab.Term.elabType (← `({ n : Nat // n > 0 }))
  let predLam ← Lean.Elab.Term.elabTerm (← `(fun n : Nat => n > 0)) none
  Lean.Elab.Term.synthesizeSyntheticMVarsNoPostponing
  let subtypeTy ← instantiateMVars subtypeTy
  let predLam ← instantiateMVars predLam
  let defVal := mkApp4 (mkConst ``Subtype.mk [.succ .zero])
    (mkConst ``Nat) predLam (mkNatLit 1) (mkConst proofName)
  addAndCompile <| Declaration.defnDecl {
    name := baseName
    levelParams := []
    type := subtypeTy
    value := defVal
    hints := .abbrev
    safety := .safe
  }

/-! ## 3. Negative controls (valid declarations -> must return `none`) -/

private theorem privValidEq : 1 + 1 = 2 := rfl

private theorem privValidExists : ∃ x y : Nat, x + y = 3 := ⟨1, 2, rfl⟩

def Pos (n : Nat) : Prop := n > 0

private def PrivPos (n : Nat) : Prop := 0 < n

structure NonTrivialWitness (n : Nat) where
  k : Nat
  hk : k < n

-- Genuine dependent inhabitation predicate (empty at `n = 0`, nonempty at `n > 0`):
def HasWitness (n : Nat) : Prop := ∃ _ : NonTrivialWitness n, True

def cleanDef : { n : Nat // n > 0 } := ⟨1, Nat.zero_lt_one⟩

#guard_msgs(drop warning) in
theorem openHelperTheorem : 1 > 0 := by sorry

-- Referencing a named `theorem` with an open proof is NOT `sorryInDef` (the open theorem is
-- already tracked directly by the theorem scanner):
def defUsingNamedTheorem : { n : Nat // n > 0 } := ⟨1, openHelperTheorem⟩

/-! ## 4. Execute assertions -/

private def assertFlagged (linter : Batteries.Tactic.Lint.Linter) (decl : Name)
    (label : String) : MetaM Unit := do
  match ← linter.test decl with
  | some _ => pure ()
  | none => throwError m!"[FAIL] Expected `{label}` ({decl}) to be flagged, but got `none`"

private def assertClean (linter : Batteries.Tactic.Lint.Linter) (decl : Name)
    (label : String) : MetaM Unit := do
  match ← linter.test decl with
  | none => pure ()
  | some msg =>
    throwError m!"[FAIL] Expected `{label}` ({decl}) to pass cleanly, but got: {msg}"

run_elab do
  -- Positive checks: vacuousDecl
  assertFlagged PhysProof.Linter.vacuousDecl ``privVacTrue "private theorem : True"
  assertFlagged PhysProof.Linter.vacuousDecl ``privVacNestedExists
    "private theorem : ∃ x y, True"
  assertFlagged PhysProof.Linter.vacuousDecl ``privVacAndTrue "private theorem : True ∧ True"
  assertFlagged PhysProof.Linter.vacuousDecl ``defVacTrue "def : Prop := True"
  assertFlagged PhysProof.Linter.vacuousDecl ``defVacPredExists
    "def : Nat → Prop := fun _ => ∃ y, True"
  assertFlagged PhysProof.Linter.vacuousDecl ``privDefVacTrue "private def : Prop := True"

  -- Positive checks: sorryInDef
  assertFlagged PhysProof.Linter.sorryInDef ``defWithSorryField "def with sorry proof field"
  assertFlagged PhysProof.Linter.sorryInDef ``privDefWithSorryField
    "private def with sorry proof field"
  let absName := `PhysProof.LinterRobustnessTest.defAbstractedSorry
  let absInfo ← getConstInfo absName
  let directSorry : Bool := match absInfo.value? with | some v => v.hasSorry | none => false
  if directSorry then
    throwError "[FAIL] Fixture `defAbstractedSorry` unexpectedly has direct sorryAx in value"
  assertFlagged PhysProof.Linter.sorryInDef absName
    "def with sorryAx abstracted into _proof_1"

  -- Positive check: vacuousDecl on private structure with True field
  assertFlagged PhysProof.Linter.vacuousDecl ``PrivVacStruct
    "private structure with True field"

  -- Negative checks (must return `none`)
  assertClean PhysProof.Linter.vacuousDecl ``privValidEq "valid private theorem"
  assertClean PhysProof.Linter.vacuousDecl ``privValidExists "valid private existential"
  assertClean PhysProof.Linter.vacuousDecl ``Pos "def Pos (n : Nat) : Prop := n > 0"
  assertClean PhysProof.Linter.vacuousDecl ``PrivPos "private def PrivPos"
  assertClean PhysProof.Linter.vacuousDecl ``HasWitness "dependent witness predicate"
  assertClean PhysProof.Linter.sorryInDef ``cleanDef "clean Subtype def"
  assertClean PhysProof.Linter.sorryInDef ``openHelperTheorem "named theorem with sorry"
  assertClean PhysProof.Linter.sorryInDef ``defUsingNamedTheorem
    "def referencing named open theorem"

  -- STACKS tag casing normalization check (`09uv` -> `09UV`)
  PhysProof.Tag.addLitRef ``Pos "STACKS" " 09uv " "casing test"
  let refs := PhysProof.Tag.localLitRefs (← getEnv)
  unless refs.any (fun r =>
      r.declName == ``Pos && r.work == .stacks && r.locator == "09UV") do
    throwError m!"[FAIL] Expected STACKS locator '09uv' to normalize to '09UV', got: \
      {refs.toList.map (·.locator)}"

end PhysProof.LinterRobustnessTest
