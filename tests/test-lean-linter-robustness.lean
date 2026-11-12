/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

import PhysProof
import PhysProof.Axioms.LiveAxiomInventory
import PhysProof.Foundations.Complexity.CookLevin.ExprCompiler
import PhysProof.Linter
import PhysProof.Util.PhysTagAttribute

/-!
# Regression Suite: PhysProof Kernel Linter Robustness, Axiom Inventory Sync & Tag Normalization

Standalone MetaM verification of `PhysProof.Linter`, `PhysProof.Axioms.LiveAxiomInventory`,
and `PhysProof.Tag`:
1. `assert_live_axiom_inventory_matches_env` and `assert_live_axiom_inventory_synced` verify
   exact two-sided (`96 == 96`) bijection between all non-`native_decide`
   `ConstantInfo.axiomInfo` declarations under `PhysProof.*` (including `private axiom`s) and
   `allLiveAxiomItems` across `import PhysProof`, and fail when an unlisted `PhysProof.*`
   axiom is injected in `withoutModifyingEnv`.
2. `private` declaration mangling (`_private.*.PhysProof.*`) is unwrapped across all linters.
3. `vacuousDecl` flags `True`, `True ∧ True`, nested `∃ x y, True`, and `Prop`-valued `def`
   bodies (`def ... : Prop := True`, `def ... : Nat → Prop := fun _ => ∃ y : Nat, True`),
   while passing genuine propositions and predicates (`def Pos (n : Nat) : Prop := n > 0`,
   dependent inhabitation bundles).
4. `sorryInDef` flags both direct `sorryAx` in `def` values (including `private def` and
   proof fields) and `sorryAx` hidden inside elaborator-abstracted `_proof_*` auxiliary
   constants where the outer `def` value itself has `val.value.hasSorry = false`.
5. `unusedPhysicsHyp` (`findUnusedExplicitPropHyps`) bounds outer lambda peeling by
   `ty.getNumHeadForalls`, handling `def`-wrapped quantified conclusions
   (`ExprCompiler.correct_lit` pattern), outer hypotheses referenced only inside inner
   binder types/bodies, and proofs with fewer syntactic lambdas than head `∀`s.
6. `findBarePropFields` peels `indVal.numParams + 1` projection binders to flag bare
   `Prop` fields (`smooth : Prop`) while passing relations (`R : Nat → Nat → Prop`),
   predicates (`p : Nat → Prop`), and specific propositions (`h : 0 < n`).
7. `PhysProof.Tag.addLitRef` normalizes 4-character `STACKS` locators to uppercase.
-/

-- Full-library two-sided environment sync (`96 == 96`) against `import PhysProof`:
assert_live_axiom_inventory_matches_env
assert_live_axiom_inventory_synced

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

/-! ## 3b. `unusedPhysicsHyp` & `findBarePropFields` fixtures -/

-- `def`-wrapped quantified conclusion (`ExprCompiler.correct_lit` style):
-- `WrappedCompilerCorrect r n` unfolds to a 4-binder `∀`, so `thmWrappedClean` has
-- `getNumHeadForalls = 2` in its type and `6` syntactic lambdas in its proof value.
def WrappedCompilerCorrect (r n : Nat) : Prop :=
  ∀ (k m : Nat) (hunused_inner : k > r) (heq : m = n), m = n

theorem thmWrappedClean (r n : Nat) : WrappedCompilerCorrect r n :=
  fun k m hunused_inner heq => heq

-- Same `def`-wrapped conclusion, WITH a genuinely unused outer `Prop` hypothesis `hpos`:
theorem thmWrappedWithUnusedOuter (r n : Nat) (hpos : r > 0) : WrappedCompilerCorrect r n :=
  fun k m hunused_inner heq => heq

-- Outer `Prop` hypothesis `hP` referenced ONLY inside an inner binder's type/body
-- beneath a `def`-wrapped conclusion (must NOT be flagged):
def WrappedUnitEq : Prop := ∀ u : Unit, u = u

theorem thmOuterUsedInInnerDepType (P : Prop) (hP : P) : WrappedUnitEq :=
  fun u =>
    let f : { _x : Unit // hP = hP } → u = u := fun _w => rfl
    f ⟨(), rfl⟩

-- Fewer syntactic lambdas than `getNumHeadForalls` (`xs.size = 2 < 3`):
theorem helperForallRefl : ∀ m : Nat, m = m := fun m => rfl

theorem thmFewerLamsUnused (n : Nat) (hunused : n > 0) : ∀ m : Nat, m = m :=
  helperForallRefl

-- Bare `Prop` structure fixtures for `findBarePropFields`:
structure StructWithBareProp (α : Type) where
  val : α
  smooth : Prop
  rel : α → α → Prop
  pred : α → Prop

structure StructWithoutBareProp (n : Nat) where
  pos : 0 < n
  rel : Nat → Nat → Prop
  subset : Set Nat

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

  -- `unusedPhysicsHyp` bounded-telescope checks
  assertClean PhysProof.Linter.unusedPhysicsHyp ``thmWrappedClean
    "def-wrapped quantified conclusion (ExprCompiler.correct_lit pattern)"
  assertClean PhysProof.Linter.unusedPhysicsHyp
    ``PhysProof.CookLevin.BoundedExpr.Expr.correct_lit
    "actual CookLevin.BoundedExpr.Expr.correct_lit without @[nolint]"
  assertFlagged PhysProof.Linter.unusedPhysicsHyp ``thmWrappedWithUnusedOuter
    "def-wrapped conclusion with unused outer Prop hypothesis"
  assertClean PhysProof.Linter.unusedPhysicsHyp ``thmOuterUsedInInnerDepType
    "outer Prop hypothesis used only inside inner binder type"
  assertFlagged PhysProof.Linter.unusedPhysicsHyp ``thmFewerLamsUnused
    "fewer syntactic lambdas than getNumHeadForalls with unused Prop hypothesis"

  -- `findBarePropFields` checks
  let bareFound ← PhysProof.Linter.findBarePropFields ``StructWithBareProp
  unless bareFound == #[`smooth] do
    throwError m!"[FAIL] Expected findBarePropFields on StructWithBareProp = #[smooth], got: \
      {bareFound}"
  let bareClean ← PhysProof.Linter.findBarePropFields ``StructWithoutBareProp
  unless bareClean.isEmpty do
    throwError m!"[FAIL] Expected findBarePropFields on StructWithoutBareProp = #[], got: \
      {bareClean}"

  -- Negative check on `collectEnvPhysProofAxioms` / `allLiveAxiomItems` sync:
  -- injecting an unlisted `PhysProof.*` axiom in `withoutModifyingEnv` increases count to 97
  -- and produces a non-empty unlisted set.
  withoutModifyingEnv do
    addDecl <| Declaration.axiomDecl {
      name := `PhysProof.LinterRobustnessTest.injectedUnlistedAxiom
      levelParams := []
      type := mkConst ``True
      isUnsafe := false
    }
    let envAx := PhysProof.Axioms.collectEnvPhysProofAxioms (← getEnv)
    let unlisted := envAx.filter fun (_, s) => !PhysProof.Axioms.allLiveAxiomItems.contains s
    unless envAx.size == 97 && unlisted.map Prod.snd == #["injectedUnlistedAxiom"] do
      throwError m!"[FAIL] Expected injected axiom to surface as 97th unlisted axiom, got \
        size={envAx.size}, unlisted={unlisted}"

end PhysProof.LinterRobustnessTest
