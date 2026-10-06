import PhysProof.Foundations.Metatheory.Soundness

set_option autoImplicit false

/-!
s919 axiom sweep, group targets-meta: models for the IsDefEq axiom family
(Soundness.lean) and the four Lean4Lean adapter glue axioms
(Lean4LeanAdapter.lean).

* `IsDefEqTheory R` is the conjunction of the five Soundness.lean property
  axioms with the uninterpreted constant `IsDefEq` replaced by a variable
  relation `R`. `IsDefEqTheory IsDefEq` is checked against the five live
  axioms (copy fidelity), then two models are exhibited.
* `typeCheck_sound` is proved outright from the `.outOfFuel` stub.
* `closedN'` is shown incompatible with Lean4Lean's T-CONST rule over the
  unrestricted PhysProof `VEnv` (no well-formedness hypothesis).
* `AdapterTheory A W O` is the conjunction of the four adapter axioms with the
  opaque `AgreesWithLean4Lean`, `WFEnv`, `OnCtx` replaced by variables.
-/

namespace S919.TargetsMetaRecheck

open PhysProof.Metatheory
open PhysProof.Metatheory.Lean4LeanAdapter

abbrev Rel := VEnv → Nat → VCtx → VExpr → VExpr → VExpr → Prop

/-- The five Soundness.lean axioms about `IsDefEq`, abstracted over the relation. -/
def IsDefEqTheory (R : Rel) : Prop :=
  (∀ (env : VEnv) (n : Nat) (ctx : VCtx) (e e' α : VExpr),
      R env n ctx e e' α →
        e.Closed ctx.length ∧ e'.Closed ctx.length ∧ α.Closed ctx.length) ∧
  (∀ (env : VEnv) (n : Nat) (ctx ctx' : VCtx) (e e' α : VExpr),
      R env n ctx e e' α → R env n (ctx ++ ctx') e e' α) ∧
  (∀ (env : VEnv) (n : Nat) (ctx : VCtx) (e α : VExpr),
      R env n ctx e e α → ∃ u : VLevel, R env n ctx α α (VExpr.sort u)) ∧
  (∀ (env : VEnv) (n : Nat) (ctx : VCtx) (e α β : VExpr),
      R env n ctx e e α → R env n ctx e e β →
      ∃ u : VLevel,
        R env n ctx α α (VExpr.sort u) ∧
        R env n ctx β β (VExpr.sort u) ∧
        R env n ctx α β (VExpr.sort u)) ∧
  (∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      typeCheck env decl fuel = .accepted →
      ∃ u : VLevel, R env decl.uvars [] decl.type decl.type (VExpr.sort u))

/-- Copy fidelity: the abstraction instantiated at the live constant is exactly
    the five live axioms (each component elaborates against the axiom's type). -/
example : IsDefEqTheory IsDefEq :=
  ⟨IsDefEq.closedN', IsDefEq.weakN, IsDefEq.isType, IsDefEq.uniq, typeCheck_sound⟩

/-- The `IsDefEq` declaration itself is a Prop-valued constant; its type is inhabited. -/
example : type_of% @IsDefEq := fun _ _ _ _ _ _ => False

/-- **typeCheck_sound is provable as stated**, without the axiom: the local
    `typeCheck` is the constant `.outOfFuel` stub, so the hypothesis is false. -/
theorem typeCheck_sound_free : type_of% @typeCheck_sound := by
  intro env decl fuel h
  exact absurd h (by simp [typeCheck])

/-- Closedness is monotone in the bound. -/
theorem VExpr.Closed.mono : ∀ (e : VExpr) {n m : Nat}, n ≤ m → e.Closed n → e.Closed m
  | .bvar _, _, _, h, hc => Nat.lt_of_lt_of_le hc h
  | .sort _, _, _, _, _ => trivial
  | .const _ _, _, _, _, _ => trivial
  | .app f a, _, _, h, hc => ⟨VExpr.Closed.mono f h hc.1, VExpr.Closed.mono a h hc.2⟩
  | .lam t b, _, _, h, hc =>
      ⟨VExpr.Closed.mono t h hc.1, VExpr.Closed.mono b (Nat.succ_le_succ h) hc.2⟩
  | .forallE t b, _, _, h, hc =>
      ⟨VExpr.Closed.mono t h hc.1, VExpr.Closed.mono b (Nat.succ_le_succ h) hc.2⟩

/-- Model 1 (degenerate): the empty relation satisfies all five axioms. -/
theorem isDefEqTheory_empty : IsDefEqTheory (fun _ _ _ _ _ _ => False) :=
  ⟨fun _ _ _ _ _ _ h => h.elim,
   fun _ _ _ _ _ _ _ h => h.elim,
   fun _ _ _ _ _ h => h.elim,
   fun _ _ _ _ _ _ h _ => h.elim,
   fun _ _ _ h => absurd h (by simp [typeCheck])⟩

/-- The "all three sides closed in the context" relation. -/
def closedRel : Rel := fun _ _ ctx e e' α =>
  e.Closed ctx.length ∧ e'.Closed ctx.length ∧ α.Closed ctx.length

/-- Model 2 (non-empty): the closedness relation satisfies all five axioms. -/
theorem isDefEqTheory_closed : IsDefEqTheory closedRel := by
  refine ⟨fun _ _ _ _ _ _ h => h, ?_, ?_, ?_, ?_⟩
  · intro env n ctx ctx' e e' α h
    have hle : ctx.length ≤ (ctx ++ ctx').length := by simp
    exact ⟨VExpr.Closed.mono e hle h.1, VExpr.Closed.mono e' hle h.2.1,
      VExpr.Closed.mono α hle h.2.2⟩
  · intro env n ctx e α h
    exact ⟨.zero, h.2.2, h.2.2, trivial⟩
  · intro env n ctx e α β ha hb
    exact ⟨.zero, ⟨ha.2.2, ha.2.2, trivial⟩, ⟨hb.2.2, hb.2.2, trivial⟩,
      ⟨ha.2.2, hb.2.2, trivial⟩⟩
  · intro env decl fuel h
    exact absurd h (by simp [typeCheck])

/-- Independence: the total relation violates `closedN'`, so the axiom is not
    provable from nothing about an uninterpreted relation. -/
theorem closedN'_fails_total :
    ¬ IsDefEqTheory (fun _ _ _ _ _ _ => True) := by
  intro h
  have := (h.1 { constants := fun _ => none, defeqs := fun _ => False } 0 []
    (.bvar 0) (.bvar 0) (.bvar 0) trivial).1
  exact absurd this (by simp [VExpr.Closed])

/-- An environment with one constant whose declared type is the open term `bvar 0`.
    PhysProof's `VEnv` has no well-formedness field, so this is a legal `VEnv`. -/
def openConstEnv : VEnv :=
  { constants := fun _ => some (some { uvars := 0, type := .bvar 0 }),
    defeqs := fun _ => False }

/-- **closedN' (as stated, no WF-env hypothesis) is incompatible with
    Lean4Lean's T-CONST rule.** Any relation closed under T-CONST (restricted
    here to zero universe parameters and the empty level list, where
    `instL [] = id`) violates the closedN' schema on `openConstEnv`. -/
theorem closedN'_schema_refutes_TConst (R : Rel)
    (hconst : ∀ (env : VEnv) (n : Nat) (ctx : VCtx) (c : Lean.Name) (ci : VConstant),
      env.constants c = some (some ci) → ci.uvars = 0 →
      R env n ctx (.const c []) (.const c []) ci.type)
    (hclosed : ∀ (env : VEnv) (n : Nat) (ctx : VCtx) (e e' α : VExpr),
      R env n ctx e e' α →
        e.Closed ctx.length ∧ e'.Closed ctx.length ∧ α.Closed ctx.length) :
    False := by
  have h := hconst openConstEnv 0 [] `x { uvars := 0, type := .bvar 0 } rfl rfl
  have := (hclosed _ _ _ _ _ _ h).2.2
  exact absurd this (by simp [VExpr.Closed])

/-- Live form: the axiom `IsDefEq.closedN'` plus the T-CONST rule for `IsDefEq`
    (what the docstring's discharge path "replace by Lean4Lean's inductive"
    would supply) derives `False`. -/
theorem isDefEq_TConst_yields_false
    (hconst : ∀ (env : VEnv) (n : Nat) (ctx : VCtx) (c : Lean.Name) (ci : VConstant),
      env.constants c = some (some ci) → ci.uvars = 0 →
      IsDefEq env n ctx (.const c []) (.const c []) ci.type) : False :=
  closedN'_schema_refutes_TConst IsDefEq hconst IsDefEq.closedN'

/-! ### Adapter glue axioms -/

abbrev ARel := VEnv → Nat → VCtx → VExpr → VExpr → VExpr → Prop

/-- The four adapter axioms abstracted over the three opaque predicates. -/
def AdapterTheory (A : ARel) (W : VEnv → Prop) (O : VEnv → Nat → List VExpr → Prop) :
    Prop :=
  (∀ (env : VEnv) (n : Nat) (ctx : VCtx) (e α β : VExpr),
      W env → O env n (toVExprCtx ctx) → CtxClosed (toVExprCtx ctx) →
      A env n ctx e e α → A env n ctx e e β →
      ∃ u : VLevel, A env n ctx α β (VExpr.sort u)) ∧
  (∀ (env : VEnv) (n : Nat) (ctx : VCtx) (e e' α : VExpr),
      W env → O env n (toVExprCtx ctx) → CtxClosed (toVExprCtx ctx) →
      A env n ctx e e' α →
      e.Closed ctx.length ∧ e'.Closed ctx.length ∧ α.Closed ctx.length) ∧
  (∀ (env : VEnv) (n : Nat) (ctx ctx' : VCtx) (e e' α : VExpr),
      W env → O env n (toVExprCtx ctx) → CtxClosed (toVExprCtx ctx) →
      O env n (toVExprCtx (ctx ++ ctx')) →
      A env n ctx e e' α → A env n (ctx ++ ctx') e e' α) ∧
  (∀ (env : VEnv) (n : Nat) (ctx : VCtx) (e α : VExpr),
      W env → O env n (toVExprCtx ctx) → CtxClosed (toVExprCtx ctx) →
      A env n ctx e e α →
      ∃ u : VLevel, A env n ctx α (VExpr.sort u) (VExpr.sort u))

/-- Copy fidelity for the four adapter axioms. -/
example : AdapterTheory AgreesWithLean4Lean WFEnv OnCtx :=
  ⟨uniq_through_adapter, closedN'_through_adapter, weakN_through_adapter,
   isType_through_adapter⟩

/-- Adapter model 1 (degenerate): `AgreesWithLean4Lean := False`. -/
theorem adapterTheory_empty :
    AdapterTheory (fun _ _ _ _ _ _ => False) (fun _ => True) (fun _ _ _ => True) :=
  ⟨fun _ _ _ _ _ _ _ _ _ h _ => h.elim,
   fun _ _ _ _ _ _ _ _ _ h => h.elim,
   fun _ _ _ _ _ _ _ _ _ _ _ h => h.elim,
   fun _ _ _ _ _ _ _ _ h => h.elim⟩

/-- Adapter model 2 (non-empty, all side conditions `True`): the closedness relation. -/
theorem adapterTheory_closed :
    AdapterTheory closedRel (fun _ => True) (fun _ _ _ => True) := by
  refine ⟨?_, fun _ _ _ _ _ _ _ _ _ h => h, ?_, ?_⟩
  · intro env n ctx e α β _ _ _ ha hb
    exact ⟨.zero, ha.2.2, hb.2.2, trivial⟩
  · intro env n ctx ctx' e e' α _ _ _ _ h
    have hle : ctx.length ≤ (ctx ++ ctx').length := by simp
    exact ⟨VExpr.Closed.mono e hle h.1, VExpr.Closed.mono e' hle h.2.1,
      VExpr.Closed.mono α hle h.2.2⟩
  · intro env n ctx e α _ _ _ h
    exact ⟨.zero, h.2.2, trivial, trivial⟩

/-- Joint model of all nine (IsDefEq family + adapter family): they share no
    constant, so the product of the two closedness models satisfies both. -/
theorem joint_model :
    IsDefEqTheory closedRel ∧ AdapterTheory closedRel (fun _ => True) (fun _ _ _ => True) :=
  ⟨isDefEqTheory_closed, adapterTheory_closed⟩

end S919.TargetsMetaRecheck

#print axioms S919.TargetsMetaRecheck.typeCheck_sound_free
#print axioms S919.TargetsMetaRecheck.isDefEqTheory_empty
#print axioms S919.TargetsMetaRecheck.isDefEqTheory_closed
#print axioms S919.TargetsMetaRecheck.closedN'_fails_total
#print axioms S919.TargetsMetaRecheck.closedN'_schema_refutes_TConst
#print axioms S919.TargetsMetaRecheck.isDefEq_TConst_yields_false
#print axioms S919.TargetsMetaRecheck.adapterTheory_empty
#print axioms S919.TargetsMetaRecheck.adapterTheory_closed
#print axioms S919.TargetsMetaRecheck.joint_model
