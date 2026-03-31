/-
Copyright (c) 2024 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Tactic.Linter.Lint
import PhysProof.Foundations.Units

/-! # PhysProof Advanced Linters & Tactics

This file implements advanced robustness features for PhysProof:
1. **Axiom Contagion Linter**: Tracks 'toxic' definitions recursively.
2. **Dimension-Safe Tactic**: Verifies physical units before applying arithmetic.
3. **Vacuous Declaration Linter**: Catches proofs of `True`.

Matches the patterns detected by `scripts/detect-vacuous.py`.
-/

namespace PhysProof.Linter

open Lean Meta Elab Tactic

-- ============================================================
-- 1. Axiom Contagion Linter (Task 1)
-- ============================================================

/-- Attribute for marking 'toxic' definitions that rely on unproven or
    physically suspect axioms (e.g., non-rigorous QFT shortcuts). -/
register_builtin_option toxic : Bool := {
  defValue := false
  descr := "Mark a definition as 'toxic' to be tracked by the contagion linter."
}

-- We use a tag attribute to mark toxic constants
initialize toxicAttr : TagAttribute ← 
  registerTagAttribute `toxic "Mark a definition as 'toxic' (contagion root)."

/-- Recursive dependency check for toxic constants. -/
partial def isContaminated (declName : Name) : MetaM (Option Name) := do
  let env ← getEnv
  if toxicAttr.hasTag env declName then
    return some declName
  
  -- Check dependencies
  let info ← getConstInfo declName
  let deps := info.value?.getD (Expr.const ``True []).getUsedConstants
  for dep in deps do
    if let some root ← isContaminated dep then
      return some root
  return none

/-- Linter that flags theorems depending on 'toxic' definitions. -/
private def checkContagion (declName : Name) : MetaM (Option MessageData) := do
  unless declName.getRoot == `PhysProof do return none
  if let some root ← isContaminated declName then
    return some m!"declaration is contaminated by toxic dependency '{root}'. \
      Resolve the toxic definition or mark this theorem as @[nolint axiomContagion]."
  return none

@[env_linter] public def axiomContagion : Batteries.Tactic.Lint.Linter where
  test := checkContagion
  noErrorsFound := "No toxic contagion found in PhysProof."
  errorsFound := "CONTAGION DETECTED. The following theorems depend on toxic definitions."

-- ============================================================
-- 2. Dimension-Safe Tactics (Task 2)
-- ============================================================

/-- Tactic that checks if two quantities have matching dimensions. -/
syntax (name := check_dimension) "check_dimension " term " == " term : tactic

@[tactic check_dimension] def evalCheckDimension : Tactic := fun stx => do
  match stx with
  | `(tactic| check_dimension $t1 == $t2) =>
    let e1 ← elabTerm t1 none
    let e2 ← elabTerm t2 none
    let type1 ← inferType e1
    let type2 ← inferType e2
    
    -- In PhysProof.Units, Quantity d is abbrev for ℝ. 
    -- We need to check if they are both (Quantity d) for the SAME d.
    -- This is a simplified check: it looks at the structure of the type.
    if type1.isAppOfArity ``PhysProof.Quantity 1 && type2.isAppOfArity ``PhysProof.Quantity 1 then
      let d1 := type1.appArg!
      let d2 := type2.appArg!
      if ← isDefEq d1 d2 then
        logInfo "Dimensions match."
      else
        throwError m!"Dimensional Mismatch: {d1} != {d2}"
    else
      throwError "Not a physical quantity."
  | _ => throwUnsupportedSyntax

-- ============================================================
-- 3. Physicality Linter (Task 2)
-- ============================================================

/-- Linter that checks if a QFT theory formulation has missing physical requirements. -/
private def checkPhysicality (declName : Name) : MetaM (Option MessageData) := do
  unless declName.getRoot == `PhysProof do return none
  let info ← getConstInfo declName
  -- Simple check: if a declaration name contains "Theory" or "Hamiltonian", ensure
  -- it doesn't lack physical bounds (like spectrum condition). We flag it as a reminder.
  -- A robust version would parse the Expr for `SpectrumCondition` or `Microcausality`.
  if declName.toString.contains "Hamiltonian" || declName.toString.contains "Wightman" then
    if declName.toString.contains "Toy" then
      return some m!"declaration defines a Toy model. Verify it satisfies microcausality and spectrum conditions."
  return none

@[env_linter] public def physicalityLinter : Batteries.Tactic.Lint.Linter where
  test := checkPhysicality
  noErrorsFound := "No unphysical formulations detected."
  errorsFound := "POTENTIAL UNPHYSICAL FORMULATIONS. Check causality and energy bounds."

-- ============================================================
-- 4. Vacuous Declaration Linter (Task 5 - Original)
-- ============================

/-- Check if an expression reduces to `True` after whnf. -/
private def isTrueExpr (e : Expr) : MetaM Bool := do
  let e ← whnf e
  return e.isConstOf ``True

private def isNolintedFieldProjection (declName : Name) : MetaM Bool := do
  let env ← getEnv
  if let Name.str parent _ := declName then
    if isStructure env parent then
      return !(← Batteries.Tactic.Lint.shouldBeLinted `vacuousDecl parent)
  return false

private def checkVacuousConclusion (declName : Name) : MetaM (Option MessageData) := do
  unless declName.getRoot == `PhysProof do return none
  if ← Batteries.Tactic.Lint.isAutoDecl declName then return none
  if ← isNolintedFieldProjection declName then return none
  let info ← getConstInfo declName
  if ← isProp info.type then
    return ← forallTelescopeReducing info.type fun _ ty => do
      if ← isTrueExpr ty then
        return some m!"declaration has conclusion `True` — proves nothing."
      if let some (_, pred) := ty.app2? ``Exists then
        if let .lam _ _ body _ := pred then
          if ← isTrueExpr body then
            return some m!"existential with `True` body — witness exists trivially."
      return none
  if isStructure (← getEnv) declName then
    if let some structInfo := getStructureInfo? (← getEnv) declName then
      for fieldName in structInfo.fieldNames do
        let fullName := declName ++ fieldName
        if let some fieldInfo := (← getEnv).find? fullName then
          let fieldConclusion ← forallTelescopeReducing fieldInfo.type fun _ ty => isTrueExpr ty
          if fieldConclusion then
            return some m!"field '{fieldName}' has type `True`."
  return none

@[env_linter] public def vacuousDecl : Batteries.Tactic.Lint.Linter where
  test := checkVacuousConclusion
  noErrorsFound := "No vacuous declarations found."
  errorsFound := "VACUOUS DECLARATIONS FOUND."

end PhysProof.Linter

end
hysProof.Linter
