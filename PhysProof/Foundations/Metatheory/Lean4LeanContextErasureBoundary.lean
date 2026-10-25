import PhysProof.Foundations.Metatheory.Lean4LeanAdapter
import PhysProof.Util.AssertPureKernel

/-!
# What the existing context adapter forgets

The existing `toVExprCtx` retains declaration types but drops both let values
and the distinction between lambda and let declarations. This file proves
that loss on concrete closed syntax, and supplies a lossless syntax encoding
which records each type together with an optional let value.

These are statements about the actual local data types. No typing judgment,
well-formed environment, upstream agreement, or soundness theorem is assumed
or discharged. Noninjectivity alone does not rule out a semantics-preserving
adapter with additional substitution/environment data. It does rule out
recovering arbitrary original contexts from the erased type list alone.
-/

set_option autoImplicit false

namespace PhysProof.Metatheory.Lean4LeanContextErasureBoundary

open Lean4LeanAdapter

/-- The old map forgets whether a declaration is a lambda or a let. -/
theorem erases_declaration_kind (A v : VExpr) :
    toVExprCtx [VLocalDecl.vlam A] = toVExprCtx [VLocalDecl.vlet A v] := rfl

/-- It also forgets every let value, even when the declaration kind is fixed. -/
theorem erases_let_value (A v w : VExpr) :
    toVExprCtx [VLocalDecl.vlet A v] = toVExprCtx [VLocalDecl.vlet A w] := rfl

/-- This information loss already occurs on expressions without dangling indices.
Closed syntax is asserted here; no well-typedness claim is made. -/
theorem closed_let_collision :
    ∃ A v w : VExpr, A.Closed 0 ∧ v.Closed 0 ∧ w.Closed 0 ∧ v ≠ w ∧
      toVExprCtx [VLocalDecl.vlet A v] = toVExprCtx [VLocalDecl.vlet A w] ∧
      ([VLocalDecl.vlet A v] : VCtx) ≠ [VLocalDecl.vlet A w] := by
  refine ⟨.sort .zero, .sort .zero, .sort (.succ .zero), ?_, ?_, ?_, ?_, rfl, ?_⟩
  · trivial
  · trivial
  · trivial
  · intro he
    cases he
  · intro he
    cases he

/-- Choosing a lambda declaration for every type gives a section of erasure. -/
def lambdaContext (Γ : List VExpr) : VCtx := Γ.map VLocalDecl.vlam

/-- This is a syntactic round-trip identity, not a typing assertion. -/
theorem erase_lambdaContext (Γ : List VExpr) : toVExprCtx (lambdaContext Γ) = Γ := by
  induction Γ with
  | nil => rfl
  | cons A Γ ih =>
    simpa only [lambdaContext, List.map_cons, toVExprCtx_cons, toVExpr] using
      (congrArg (List.cons A) ih)

theorem erasure_surjective : Function.Surjective toVExprCtx :=
  fun Γ => ⟨lambdaContext Γ, erase_lambdaContext Γ⟩

theorem erasure_not_injective : ¬ Function.Injective toVExprCtx := by
  intro hi
  obtain ⟨A, v, w, _, _, _, _, he, hn⟩ := closed_let_collision
  exact hn (hi he)

/-- No reconstruction using just the erased types can recover every original context. -/
theorem no_left_inverse :
    ¬ ∃ restore : List VExpr → VCtx, Function.LeftInverse restore toVExprCtx := by
  rintro ⟨restore, hrestore⟩
  exact erasure_not_injective hrestore.injective

/-- A retained optional value distinguishes lambda declarations from let declarations. -/
def retainDecl : VLocalDecl → VExpr × Option VExpr
  | .vlam A => (A, none)
  | .vlet A v => (A, some v)

def restoreDecl : VExpr × Option VExpr → VLocalDecl
  | (A, none) => .vlam A
  | (A, some v) => .vlet A v

/-- Syntactic round-trip for the value-retaining declaration encoding. -/
theorem restore_retain (d : VLocalDecl) : restoreDecl (retainDecl d) = d := by
  cases d <;> rfl

/-- Syntactic round-trip in the other direction. -/
theorem retain_restore (p : VExpr × Option VExpr) : retainDecl (restoreDecl p) = p := by
  rcases p with ⟨A, v⟩
  cases v <;> rfl

/-- A lossless encoding of the actual local contexts, without any metatheory premise. -/
def contextWithValuesEquiv : VCtx ≃ List (VExpr × Option VExpr) where
  toFun Γ := Γ.map retainDecl
  invFun Γ := Γ.map restoreDecl
  left_inv Γ := by
    induction Γ with
    | nil => rfl
    | cons d Γ ih => simpa only [List.map_cons, restore_retain] using congrArg (List.cons d) ih
  right_inv Γ := by
    induction Γ with
    | nil => rfl
    | cons d Γ ih => simpa only [List.map_cons, retain_restore] using congrArg (List.cons d) ih

/-- The original erasure is exactly the type projection of the richer encoding. -/
theorem erasure_eq_type_projection (Γ : VCtx) :
    toVExprCtx Γ = (contextWithValuesEquiv Γ).map Prod.fst := by
  induction Γ with
  | nil => rfl
  | cons d Γ ih =>
    cases d <;> simpa only [toVExprCtx, contextWithValuesEquiv, Equiv.coe_fn_mk,
      List.map_cons, retainDecl, toVExpr] using congrArg (List.cons _) ih

#check contextWithValuesEquiv
#check no_left_inverse

example (A v : VExpr) :
    contextWithValuesEquiv [VLocalDecl.vlet A v] = [(A, some v)] := rfl

assert_pure_kernel closed_let_collision
assert_pure_kernel erase_lambdaContext
assert_pure_kernel erasure_surjective
assert_pure_kernel erasure_not_injective
assert_pure_kernel no_left_inverse
assert_pure_kernel contextWithValuesEquiv
assert_pure_kernel erasure_eq_type_projection

#print axioms closed_let_collision
#print axioms no_left_inverse
#print axioms contextWithValuesEquiv
#print axioms erasure_eq_type_projection

end PhysProof.Metatheory.Lean4LeanContextErasureBoundary
