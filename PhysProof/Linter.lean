/-
Copyright (c) 2024 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Tactic.Linter.Lint

/-! # PhysProof Vacuous Declaration Linter

Catches declarations with vacuous conclusions:
- Conclusion is literally `True`
- Existential with `True` body: `∃ x, True`
- Structure field typed as `True`

Matches the patterns detected by `scripts/detect-vacuous.py`.

Only checks `PhysProof.*` declarations; skips auto-generated names.
-/

public meta section

namespace PhysProof.Linter

open Lean Meta

/-- Check if an expression reduces to `True` after whnf. -/
private def isTrueExpr (e : Expr) : MetaM Bool := do
  let e ← whnf e
  return e.isConstOf ``True

/-- Check if a declaration is a structure field projection whose parent structure
has `@[nolint vacuousDecl]`. If so, skip it (the nolint covers the field too). -/
private def isNolintedFieldProjection (declName : Name) : MetaM Bool := do
  let env ← getEnv
  -- A field projection `Foo.bar` has parent name `Foo`
  if let Name.str parent _ := declName then
    if isStructure env parent then
      -- Check if parent has @[nolint vacuousDecl]
      return !(← Batteries.Tactic.Lint.shouldBeLinted `vacuousDecl parent)
  return false

/-- Check if a declaration has a vacuous conclusion.
Only checks `PhysProof.*` declarations; skips auto-generated names. -/
private def checkVacuousConclusion (declName : Name) : MetaM (Option MessageData) := do
  -- Only check PhysProof declarations
  unless declName.getRoot == `PhysProof do return none
  -- Skip auto-generated declarations
  if ← Batteries.Tactic.Lint.isAutoDecl declName then return none
  -- Skip field projections of nolinted structures
  if ← isNolintedFieldProjection declName then return none
  let info ← getConstInfo declName
  -- Check Prop-typed declarations (theorems/lemmas)
  if ← isProp info.type then
    return ← forallTelescopeReducing info.type fun _ ty => do
      -- Check: conclusion is literally True
      if ← isTrueExpr ty then
        return some m!"declaration has conclusion `True` — this proves nothing. \
          Use a real mathematical statement or mark as `sorry`."
      -- Check: ∃ x, True
      if let some (_, pred) := ty.app2? ``Exists then
        if let .lam _ _ body _ := pred then
          if ← isTrueExpr body then
            return some m!"existential with `True` body — witness exists trivially. \
              Strengthen the existential body to a real property."
      return none
  -- Check structures for True-typed fields
  if isStructure (← getEnv) declName then
    if let some structInfo := getStructureInfo? (← getEnv) declName then
      for fieldName in structInfo.fieldNames do
        let fullName := declName ++ fieldName
        if let some fieldInfo := (← getEnv).find? fullName then
          let fieldConclusion ← forallTelescopeReducing fieldInfo.type fun _ ty => do
            isTrueExpr ty
          if fieldConclusion then
            return some m!"structure field '{fieldName}' has type `True` — \
              this is a placeholder axiom with no mathematical content"
  return none

/-- Linter that flags vacuous declarations in PhysProof.

A "vacuous" declaration is one whose conclusion has no mathematical content:
- `True` as conclusion (proves nothing)
- `∃ x, True` (trivially satisfiable)
- Structure fields of type `True` (placeholder axioms)

Use `@[nolint vacuousDecl]` to suppress for known exceptions. -/
@[env_linter] public def vacuousDecl : Batteries.Tactic.Lint.Linter where
  test := checkVacuousConclusion
  noErrorsFound := "No vacuous declarations found in PhysProof."
  errorsFound := "VACUOUS DECLARATIONS FOUND. These declarations have conclusions \
    with no mathematical content."

end PhysProof.Linter
