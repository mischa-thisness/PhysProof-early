import «META».«s1062-degenerate-witness-reverify».verbatim.«targets-meta».MetatheoryModels
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1062 RQ-3 control: closing the constants' types removes the T-CONST contradiction

META evidence for the open decision `s919-degenerate-restatement-queue`, item RQ-3
(`s919-restate-typecheck-sound`, `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`).

RQ-3's ordering constraint rests on the s919 refutation
`S919.TargetsMeta.isDefEq_TConst_yields_false` (`verbatim/targets-meta/MetatheoryModels.lean`):
over PhysProof's unrestricted `VEnv`, the axiom `IsDefEq.closedN'` together with Lean4Lean's
T-CONST rule derives `False`, because `VEnv` lets a constant's declared type be the open term
`bvar 0` (`openConstEnv`). RQ-3 therefore asks that the `IsDefEq.*` axioms carry
well-formedness hypotheses before `IsDefEq` becomes an inductive. This file is the positive
control for that diagnosis, in the s919 model: restricting T-CONST to constants whose declared
type is closed removes the contradiction (a joint model exists), and dropping the restriction
restores it (for every relation satisfying the abstraction).

Throughout, "T-CONST" is the s919 restriction of Lean4Lean's rule: constants with zero
universe parameters, used at the empty level list (where `instL [] = id`; PhysProof's
`VExpr` has no `instL`). `R env n ctx (.const c []) (.const c []) ci.type` whenever
`env.constants c = some (some ci)` and `ci.uvars = 0`.

## What is proved (sorry-free; each declaration carries `#print axioms` and `assert_pure_kernel`)

* `closedRel_TConstClosedTypes`: the s919 closedness relation `closedRel`
  (`MetatheoryModels.lean:81`) satisfies T-CONST for every constant whose declared type is
  `Closed 0`.
* `closedRel_TConst_of_constTypesClosed`: the environment-level form: in every environment
  all of whose constant types are `Closed 0` (`ConstTypesClosed env`, the closedness part of
  Lean4Lean's environment well-formedness), `closedRel` satisfies T-CONST.
* `wf_TConst_joint_model`: `closedRel` satisfies the five-axiom abstraction
  `IsDefEqTheory` (s919's `isDefEqTheory_closed`) AND T-CONST restricted to closed types,
  jointly. So the closedN' schema and the restricted T-CONST rule are consistent together.
* `closedRel_not_TConstUnrestricted` and `openConstEnv_not_constTypesClosed`: `closedRel`
  violates the unrestricted T-CONST, at `openConstEnv` (`MetatheoryModels.lean:110`), whose
  only constant type `bvar 0` is not `Closed 0`.
* `TConstUnrestricted_incompatible`: no relation satisfying `IsDefEqTheory` satisfies the
  unrestricted T-CONST (the s919 refutation, restated in this file's vocabulary).
* `empty_not_TConstClosedTypes`: the restricted rule is not vacuous: s919's degenerate empty
  model (`isDefEqTheory_empty`) fails it, at `closedConstEnv` (every name a constant of type
  `sort 0`: the shape of s919's `openConstEnv`, with a closed type in place of `bvar 0`).
  So `wf_TConst_joint_model` needs a non-empty relation, and `closedRel` is one.

## What is NOT proved

* Nothing about a real Lean4Lean `IsDefEq`: `closedRel` is a model of the stated axiom
  shapes, not of the typing judgement. Only T-CONST is added here; the other Lean4Lean rules
  (T-BVAR, T-APP, …) and their own well-formedness side conditions are not checked against
  `closedRel`.
* Universe-polymorphic constants (`uvars > 0`, nonempty level lists) are outside the
  restriction, as they were in the s919 refutation.
* That `ConstTypesClosed` suffices for the full RQ-3 restatement: Lean4Lean's environment
  well-formedness says more (each type is well typed, not only closed). This file shows only
  that closedness of constant types is the condition the s919 contradiction turns on.
* `typeCheck_sound` and the five `IsDefEq.*` axioms are neither used nor changed (the
  imported s919 file mentions them; nothing here depends on them, as `#print axioms` shows).
-/

namespace PhysProof.S1062Reverify.RQ3

open PhysProof.Metatheory
open S919.TargetsMeta (Rel IsDefEqTheory closedRel openConstEnv isDefEqTheory_closed
  closedN'_schema_refutes_TConst)

/-- T-CONST (s919 restriction: zero universe parameters, empty level list), unrestricted:
    every declared constant has its declared type. -/
def TConstUnrestricted (R : Rel) : Prop :=
  ∀ (env : VEnv) (n : Nat) (ctx : VCtx) (c : Lean.Name) (ci : VConstant),
    env.constants c = some (some ci) → ci.uvars = 0 →
    R env n ctx (.const c []) (.const c []) ci.type

/-- T-CONST restricted to constants whose declared type is closed (`Closed 0`). -/
def TConstClosedTypes (R : Rel) : Prop :=
  ∀ (env : VEnv) (n : Nat) (ctx : VCtx) (c : Lean.Name) (ci : VConstant),
    env.constants c = some (some ci) → ci.uvars = 0 → ci.type.Closed 0 →
    R env n ctx (.const c []) (.const c []) ci.type

/-- Every constant declared in `env` has a closed type: the closedness part of Lean4Lean's
    environment well-formedness. -/
def ConstTypesClosed (env : VEnv) : Prop :=
  ∀ (c : Lean.Name) (ci : VConstant), env.constants c = some (some ci) → ci.type.Closed 0

/-- An environment in which every name is a constant of type `sort 0` (closed). Same shape as
    s919's `openConstEnv` (every name a constant of type `bvar 0`), with a closed type. -/
def closedConstEnv : VEnv :=
  { constants := fun _ => some (some { uvars := 0, type := .sort .zero }),
    defeqs := fun _ => False }

/-- **`closedRel` satisfies T-CONST for constants with closed types.** -/
theorem closedRel_TConstClosedTypes : TConstClosedTypes closedRel := by
  intro env n ctx c ci _ _ hcl
  exact ⟨trivial, trivial, S919.TargetsMeta.VExpr.Closed.mono ci.type (Nat.zero_le _) hcl⟩

/-- **Environment-level form:** in every environment whose constant types are all closed,
    `closedRel` satisfies T-CONST (no per-constant closedness hypothesis needed). -/
theorem closedRel_TConst_of_constTypesClosed (env : VEnv) (henv : ConstTypesClosed env)
    (n : Nat) (ctx : VCtx) (c : Lean.Name) (ci : VConstant)
    (hc : env.constants c = some (some ci)) (hu : ci.uvars = 0) :
    closedRel env n ctx (.const c []) (.const c []) ci.type :=
  closedRel_TConstClosedTypes env n ctx c ci hc hu (henv c ci hc)

/-- **Joint model (the RQ-3 control).** `closedRel` satisfies the five-axiom abstraction
    `IsDefEqTheory` and T-CONST restricted to closed constant types, together. -/
theorem wf_TConst_joint_model : IsDefEqTheory closedRel ∧ TConstClosedTypes closedRel :=
  ⟨isDefEqTheory_closed, closedRel_TConstClosedTypes⟩

/-- `openConstEnv`'s constant type `bvar 0` is not closed. -/
theorem openConstEnv_not_constTypesClosed : ¬ ConstTypesClosed openConstEnv := by
  intro h
  have := h `x { uvars := 0, type := .bvar 0 } rfl
  exact absurd this (by simp [VExpr.Closed])

/-- **`closedRel` violates the unrestricted T-CONST**, at `openConstEnv`. -/
theorem closedRel_not_TConstUnrestricted : ¬ TConstUnrestricted closedRel := by
  intro h
  have := h openConstEnv 0 [] `x { uvars := 0, type := .bvar 0 } rfl rfl
  exact absurd this.2.2 (by simp [VExpr.Closed])

/-- The s919 refutation in this file's vocabulary: no relation satisfying the five-axiom
    abstraction satisfies the unrestricted T-CONST. -/
theorem TConstUnrestricted_incompatible (R : Rel) (hR : IsDefEqTheory R) :
    ¬ TConstUnrestricted R :=
  fun h => closedN'_schema_refutes_TConst R h hR.1

/-- `closedConstEnv` satisfies `ConstTypesClosed`. -/
theorem closedConstEnv_constTypesClosed : ConstTypesClosed closedConstEnv := by
  intro c ci h
  simp only [closedConstEnv, Option.some.injEq] at h
  subst h
  trivial

/-- **The restricted rule is not vacuous**: s919's degenerate empty model fails it. -/
theorem empty_not_TConstClosedTypes : ¬ TConstClosedTypes (fun _ _ _ _ _ _ => False) :=
  fun h => h closedConstEnv 0 [] `x { uvars := 0, type := .sort .zero } rfl rfl trivial

/-- Concrete instance: `closedRel` derives T-CONST's conclusion at `closedConstEnv`
    through the environment-level form. -/
example : closedRel closedConstEnv 0 [] (.const `x []) (.const `x []) (.sort .zero) :=
  closedRel_TConst_of_constTypesClosed closedConstEnv closedConstEnv_constTypesClosed
    0 [] `x { uvars := 0, type := .sort .zero } rfl rfl

end PhysProof.S1062Reverify.RQ3

#check @PhysProof.S1062Reverify.RQ3.closedRel_TConstClosedTypes
#check @PhysProof.S1062Reverify.RQ3.wf_TConst_joint_model
#check @PhysProof.S1062Reverify.RQ3.closedRel_not_TConstUnrestricted

#print axioms PhysProof.S1062Reverify.RQ3.TConstUnrestricted
#print axioms PhysProof.S1062Reverify.RQ3.TConstClosedTypes
#print axioms PhysProof.S1062Reverify.RQ3.ConstTypesClosed
#print axioms PhysProof.S1062Reverify.RQ3.closedConstEnv
#print axioms PhysProof.S1062Reverify.RQ3.closedRel_TConstClosedTypes
#print axioms PhysProof.S1062Reverify.RQ3.closedRel_TConst_of_constTypesClosed
#print axioms PhysProof.S1062Reverify.RQ3.wf_TConst_joint_model
#print axioms PhysProof.S1062Reverify.RQ3.openConstEnv_not_constTypesClosed
#print axioms PhysProof.S1062Reverify.RQ3.closedRel_not_TConstUnrestricted
#print axioms PhysProof.S1062Reverify.RQ3.TConstUnrestricted_incompatible
#print axioms PhysProof.S1062Reverify.RQ3.closedConstEnv_constTypesClosed
#print axioms PhysProof.S1062Reverify.RQ3.empty_not_TConstClosedTypes

assert_pure_kernel PhysProof.S1062Reverify.RQ3.TConstUnrestricted
assert_pure_kernel PhysProof.S1062Reverify.RQ3.TConstClosedTypes
assert_pure_kernel PhysProof.S1062Reverify.RQ3.ConstTypesClosed
assert_pure_kernel PhysProof.S1062Reverify.RQ3.closedConstEnv
assert_pure_kernel PhysProof.S1062Reverify.RQ3.closedRel_TConstClosedTypes
assert_pure_kernel PhysProof.S1062Reverify.RQ3.closedRel_TConst_of_constTypesClosed
assert_pure_kernel PhysProof.S1062Reverify.RQ3.wf_TConst_joint_model
assert_pure_kernel PhysProof.S1062Reverify.RQ3.openConstEnv_not_constTypesClosed
assert_pure_kernel PhysProof.S1062Reverify.RQ3.closedRel_not_TConstUnrestricted
assert_pure_kernel PhysProof.S1062Reverify.RQ3.TConstUnrestricted_incompatible
assert_pure_kernel PhysProof.S1062Reverify.RQ3.closedConstEnv_constTypesClosed
assert_pure_kernel PhysProof.S1062Reverify.RQ3.empty_not_TConstClosedTypes
