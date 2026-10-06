import PhysProof.Physics.QFT.FreeField.FockSpace

set_option autoImplicit false

/-!
s919 axiom sweep, adversarial verification of the scout verdict
PROVABLE_AS_STATED for the private axiom `PhysProof.bosonGramPerm_cons_laplace`
(PhysProof/Physics/QFT/FreeField/FockSpace.lean:784).

Independent of the scout probe:
* V0  meta: resolve the private name, confirm it is an `axiomInfo`, print level params,
      type, and the declaration range stored in the olean (ties the olean to line 784).
* V1  a verbatim copy of the axiom statement, checked against the original
      (`example : Stmt := @bosonGramPerm_cons_laplace`).
* V2  an independent proof of the generic unsigned Laplace expansion (route:
      `Fintype.sum_equiv decomposeFin.symm` + `Fintype.sum_prod_type`, not the
      scout's `Finset.univ_perm_fin_succ` + `Finset.sum_map` route).
* V3  the exact statement proved without the axiom; `type_of%` both directions.
* V4  meta: structural (alpha-) equality of the elaborated types and equality of the
      level-parameter lists; programmatic axiom closure (no sorryAx, no project axiom).
-/

open TensorProduct

universe u

namespace PhysProof

open private bosonGramPerm bosonGramPerm_cons_laplace from PhysProof.Physics.QFT.FreeField.FockSpace

/-! ### V0: what is the target? -/
open Lean Elab Command in
run_cmd do
  let n ← liftCoreM <| realizeGlobalConstNoOverload (mkIdent `bosonGramPerm_cons_laplace)
  let ci ← getConstInfo n
  let isAx : Bool := match ci with | .axiomInfo _ => true | _ => false
  let r ← liftCoreM <| findDeclarationRanges? n
  let line := r.map (·.range.pos.line)
  let env ← getEnv
  let mod := (env.getModuleIdxFor? n).map fun i => env.allImportedModuleNames[i]?
  logInfo m!"V0 name: {n}\nisAxiom: {isAx}\nlevelParams: {ci.levelParams}\nmodule: {mod}\nline: {line}\ntype: {ci.type}"

/-! ### V1: verbatim copy of the statement, checked against the original. -/
/-- Verbatim copy of the binder list and conclusion at FockSpace.lean:784-788. -/
abbrev BosonLaplaceStmt : Prop :=
  ∀ (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : h) (g : Fin n → h) (k : Fin (n + 1) → h),
    bosonGramPerm h (Fin.cons f g) k =
      ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) *
        bosonGramPerm h g (fun i => k (j.succAbove i))

example : BosonLaplaceStmt.{u} := @bosonGramPerm_cons_laplace.{u}

/-! ### V2: independent proof of the generic expansion. -/
theorem permSum_laplace_v919 {R : Type*} [CommSemiring R] {n : ℕ}
    (A : Fin (n + 1) → Fin (n + 1) → R) :
    ∑ σ : Equiv.Perm (Fin (n + 1)), ∏ i, A i (σ i) =
      ∑ j : Fin (n + 1), A 0 j *
        ∑ τ : Equiv.Perm (Fin n), ∏ i : Fin n, A i.succ (j.succAbove (τ i)) := by
  rw [← Fintype.sum_equiv Equiv.Perm.decomposeFin.symm
      (fun p : Fin (n + 1) × Equiv.Perm (Fin n) =>
        ∏ i, A i ((Equiv.Perm.decomposeFin.symm p) i))
      (fun σ : Equiv.Perm (Fin (n + 1)) => ∏ i, A i (σ i)) (fun _ => rfl),
    Fintype.sum_prod_type]
  refine Fintype.sum_congr _ _ fun j => ?_
  simp only [Fin.prod_univ_succ, Equiv.Perm.decomposeFin_symm_apply_zero,
    Equiv.Perm.decomposeFin_symm_apply_succ, ← Finset.mul_sum]
  congr 1
  rcases Fin.eq_zero_or_eq_succ j with rfl | ⟨j', rfl⟩
  · simp
  · simp only [← Fin.succAbove_cycleRange]
    exact Equiv.sum_comp (Equiv.mulLeft (Fin.cycleRange j'))
      (fun τ : Equiv.Perm (Fin n) => ∏ i : Fin n, A i.succ (j'.succ.succAbove (τ i)))

#print axioms permSum_laplace_v919

/-! ### V3: the exact statement, without the axiom. -/
theorem bosonGramPerm_cons_laplace_v919 : BosonLaplaceStmt.{u} := by
  intro h _ _ n f g k
  show (∑ σ : Equiv.Perm (Fin (n + 1)), ∏ i, @inner ℂ h _ ((Fin.cons f g : Fin (n + 1) → h) i)
      (k (σ i))) = ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) *
        ∑ τ : Equiv.Perm (Fin n), ∏ i, @inner ℂ h _ (g i) (k (j.succAbove (τ i)))
  rw [permSum_laplace_v919 (fun i j => @inner ℂ h _ ((Fin.cons f g : Fin (n + 1) → h) i) (k j))]
  simp only [Fin.cons_zero, Fin.cons_succ]

#print axioms bosonGramPerm_cons_laplace_v919

example : type_of% @bosonGramPerm_cons_laplace.{u} := @bosonGramPerm_cons_laplace_v919.{u}
example : BosonLaplaceStmt.{u} := @bosonGramPerm_cons_laplace_v919.{u}
-- Drop the `Stmt` wrapper: the unfolded theorem term inhabits the axiom's type at a
-- fresh universe, and vice versa.
universe v
example : type_of% @bosonGramPerm_cons_laplace.{v} := @bosonGramPerm_cons_laplace_v919.{v}
example : type_of% @bosonGramPerm_cons_laplace_v919.{v} := @bosonGramPerm_cons_laplace.{v}

/-! ### V4: structural type equality + programmatic axiom closure. -/
open Lean Elab Command in
run_cmd do
  let ax ← liftCoreM <| realizeGlobalConstNoOverload (mkIdent `bosonGramPerm_cons_laplace)
  let th ← liftCoreM <| realizeGlobalConstNoOverload (mkIdent `bosonGramPerm_cons_laplace_v919)
  let axI ← getConstInfo ax
  let thI ← getConstInfo th
  -- unfold the `BosonLaplaceStmt` wrapper syntactically (delta, one step)
  let stmtI ← getConstInfo `PhysProof.BosonLaplaceStmt
  let thTy := thI.type.instantiateLevelParams thI.levelParams
    (thI.levelParams.map Level.param)
  let unfolded := match thTy with
    | .const c ls => if c == `PhysProof.BosonLaplaceStmt then
        stmtI.value!.instantiateLevelParams stmtI.levelParams ls else thTy
    | e => e
  let axTy := axI.type.instantiateLevelParams axI.levelParams
    (axI.levelParams.map Level.param)
  -- rename axiom level params to the theorem's
  let axTy' := axTy.instantiateLevelParams axI.levelParams (thI.levelParams.map Level.param)
  logInfo m!"V4 levelParams axiom={axI.levelParams} theorem={thI.levelParams} stmt={stmtI.levelParams}"
  logInfo m!"V4 structurally equal (alpha) after unfolding Stmt: {axTy' == unfolded}"
  let axs ← liftCoreM <| collectAxioms th
  logInfo m!"V4 axiom closure of theorem: {axs}"
  logInfo m!"V4 contains sorryAx: {axs.contains ``sorryAx}; contains target axiom: {axs.contains ax}"
  let axsAx ← liftCoreM <| collectAxioms ax
  logInfo m!"V4 control: closure of the axiom itself: {axsAx}"

/-! ### V5: concrete nontrivial instance (n = 1, h = ℂ) reached through the theorem. -/
example (a b c d : ℂ) :
    bosonGramPerm ℂ (Fin.cons a ![b]) ![c, d] =
      ∑ j : Fin 2, @inner ℂ ℂ _ a (![c, d] j) *
        bosonGramPerm ℂ ![b] (fun i => ![c, d] (j.succAbove i)) :=
  bosonGramPerm_cons_laplace_v919 ℂ a ![b] ![c, d]

end PhysProof
