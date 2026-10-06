import PhysProof.Physics.QFT.FreeField.FockSpace

set_option autoImplicit false

/-!
# s919 axiom sweep, group fock-fermion-dual: tie the construction to the ORIGINAL axioms.

1. Re-states the construction (same code as `FermionDualConstruct.lean`).
2. `open private` brings the four private axioms of
   `PhysProof.Physics.QFT.FreeField.FockSpace` into scope.
3. A meta check takes each characterising axiom's ELABORATED type, substitutes the
   constant `fermionDualMapExt` by `FermionDualSweep.fermionDualMapExt'`, and checks the
   result against the elaborated type of the corresponding theorem, first by `==`
   (structural, up to binder names) and then by `isDefEq`.
4. The data axiom's type is checked `==` against the definition's type.
5. Live form: from the three axioms, the axiom constant equals the construction
   pointwise (the quartet determines the map uniquely), so a retirement is
   semantically invisible downstream.
-/

universe u v

namespace PhysProof.FermionDualSweep

def ConjTarget (W : Type v) : Type v := W

instance (W : Type v) [AddCommGroup W] : AddCommGroup (ConjTarget W) :=
  inferInstanceAs (AddCommGroup W)

noncomputable instance (W : Type v) [AddCommGroup W] [Module ℂ W] : Module ℂ (ConjTarget W) :=
  (Module.compHom W (starRingEnd ℂ) : Module ℂ W)

def toConj {W : Type v} (w : W) : ConjTarget W := w
def ofConj {W : Type v} (w : ConjTarget W) : W := w

noncomputable def fermionDualAlt (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) : h [⋀^Fin n]→ₗ[ℂ] ConjTarget (⋀[ℂ]^n (Module.Dual ℂ h)) where
  toFun g := toConj (exteriorPower.ιMulti ℂ n (fun i => innerₛₗ ℂ (g i)))
  map_update_add' g i x y := by
    have e : ∀ v : h, (fun k => innerₛₗ ℂ (Function.update g i v k)) =
        Function.update (fun k => innerₛₗ ℂ (g k)) i (innerₛₗ ℂ v) :=
      fun v => funext fun k => Function.apply_update (fun _ => innerₛₗ ℂ) g i v k
    simp only [toConj, e, map_add]
    exact (exteriorPower.ιMulti ℂ n).map_update_add _ i _ _
  map_update_smul' g i c x := by
    have e : ∀ v : h, (fun k => innerₛₗ ℂ (Function.update g i v k)) =
        Function.update (fun k => innerₛₗ ℂ (g k)) i (innerₛₗ ℂ v) :=
      fun v => funext fun k => Function.apply_update (fun _ => innerₛₗ ℂ) g i v k
    simp only [toConj, e, LinearMap.map_smulₛₗ]
    exact (exteriorPower.ιMulti ℂ n).map_update_smul _ i _ _
  map_eq_zero_of_eq' g i j hij hne := by
    simp only [toConj]
    exact (exteriorPower.ιMulti ℂ n).map_eq_zero_of_eq _ (by simp only [hij]) hne

noncomputable def fermionDualMapExt' (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} :
    ⋀[ℂ]^n h → ⋀[ℂ]^n (Module.Dual ℂ h) :=
  fun x => ofConj (exteriorPower.alternatingMapLinearEquiv (fermionDualAlt h n) x)

theorem fermionDualMapExt'_ιMulti (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (g : Fin n → h) :
    fermionDualMapExt' h (exteriorPower.ιMulti ℂ n g) =
    exteriorPower.ιMulti ℂ n (fun i => innerₛₗ ℂ (g i)) := by
  simp only [fermionDualMapExt', exteriorPower.alternatingMapLinearEquiv_apply_ιMulti]
  rfl

theorem fermionDualMapExt'_add (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (x y : ⋀[ℂ]^n h) :
    fermionDualMapExt' h (x + y) = fermionDualMapExt' h x + fermionDualMapExt' h y := by
  simp only [fermionDualMapExt', map_add]
  rfl

theorem fermionDualMapExt'_smul (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (c : ℂ) (x : ⋀[ℂ]^n h) :
    fermionDualMapExt' h (c • x) = (starRingEnd ℂ c) • fermionDualMapExt' h x := by
  simp only [fermionDualMapExt', map_smul]
  rfl

theorem eq_fermionDualMapExt'_of_spec (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ}
    (F : ⋀[ℂ]^n h → ⋀[ℂ]^n (Module.Dual ℂ h))
    (hι : ∀ g : Fin n → h, F (exteriorPower.ιMulti ℂ n g) =
      exteriorPower.ιMulti ℂ n (fun i => innerₛₗ ℂ (g i)))
    (hadd : ∀ x y, F (x + y) = F x + F y)
    (hsmul : ∀ (c : ℂ) x, F (c • x) = (starRingEnd ℂ c) • F x)
    (x : ⋀[ℂ]^n h) : F x = fermionDualMapExt' h x := by
  have hx : x ∈ Submodule.span ℂ (Set.range (exteriorPower.ιMulti ℂ n (M := h))) := by
    rw [exteriorPower.ιMulti_span]; trivial
  induction hx using Submodule.span_induction with
  | mem y hy =>
    obtain ⟨g, rfl⟩ := hy
    rw [hι, fermionDualMapExt'_ιMulti]
  | zero =>
    have h0 := hsmul 0 0
    have h0' := fermionDualMapExt'_smul h (0 : ℂ) (0 : ⋀[ℂ]^n h)
    simp only [zero_smul, map_zero] at h0 h0'
    rw [h0, h0']
  | add a b _ _ iha ihb => rw [hadd, fermionDualMapExt'_add, iha, ihb]
  | smul c a _ iha => rw [hsmul, fermionDualMapExt'_smul, iha]

end PhysProof.FermionDualSweep

namespace PhysProof

open private fermionDualMapExt fermionDualMapExt_ιMulti fermionDualMapExt_add
  fermionDualMapExt_smul from PhysProof.Physics.QFT.FreeField.FockSpace

-- The private axioms are now in scope; show their elaborated types.
#check @fermionDualMapExt
#check @fermionDualMapExt_ιMulti
#check @fermionDualMapExt_add
#check @fermionDualMapExt_smul

/- Mechanical exact-statement check: substitute the axiom constant by the definition
inside each characterising axiom's elaborated type and compare with the theorem's type. -/
open Lean Meta Elab Command Term in
run_cmd liftTermElabM do
  let axC ← realizeGlobalConstNoOverload (mkIdent `fermionDualMapExt)
  let defC := ``PhysProof.FermionDualSweep.fermionDualMapExt'
  let axInfo ← getConstInfo axC
  let defInfo ← getConstInfo defC
  logInfo m!"data axiom {axC}: kind axiom? {axInfo.isAxiom}, levelParams {axInfo.levelParams}"
  logInfo m!"definition {defC}: levelParams {defInfo.levelParams}"
  -- data: types must coincide (after renaming level params to the axiom's)
  let defTy := defInfo.type.instantiateLevelParams defInfo.levelParams
    (axInfo.levelParams.map mkLevelParam)
  if defTy == axInfo.type then
    logInfo m!"DATA TYPE: structurally equal (==) to the axiom's type"
  else if ← isDefEq defTy axInfo.type then
    logInfo m!"DATA TYPE: defeq (not ==) to the axiom's type"
  else
    throwError "DATA TYPE MISMATCH"
  let pairs : List (Name × Name) :=
    [(`fermionDualMapExt_ιMulti, ``PhysProof.FermionDualSweep.fermionDualMapExt'_ιMulti),
     (`fermionDualMapExt_add, ``PhysProof.FermionDualSweep.fermionDualMapExt'_add),
     (`fermionDualMapExt_smul, ``PhysProof.FermionDualSweep.fermionDualMapExt'_smul)]
  for (a, t) in pairs do
    let aN ← realizeGlobalConstNoOverload (mkIdent a)
    let aInfo ← getConstInfo aN
    let tInfo ← getConstInfo t
    unless aInfo.isAxiom do throwError "{aN} is not an axiom"
    let replaced := aInfo.type.replace fun e =>
      if e.isConstOf axC then some (mkConst defC e.constLevels!) else none
    let tTy := tInfo.type.instantiateLevelParams tInfo.levelParams
      (aInfo.levelParams.map mkLevelParam)
    if replaced == tTy then
      logInfo m!"{aN}: substituted axiom type == theorem type {t} (structural)"
    else if ← isDefEq replaced tTy then
      logInfo m!"{aN}: substituted axiom type defeq (not ==) to theorem type {t}"
    else
      throwError "{aN}: MISMATCH with {t}"

/-- Live form: the three characterising axioms force the axiom constant to coincide
pointwise with the construction. -/
theorem fermionDualMapExt_eq_construction (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (x : ⋀[ℂ]^n h) :
    fermionDualMapExt h x = FermionDualSweep.fermionDualMapExt' h x :=
  FermionDualSweep.eq_fermionDualMapExt'_of_spec h (fermionDualMapExt h)
    (fermionDualMapExt_ιMulti h) (fermionDualMapExt_add h) (fermionDualMapExt_smul h) x

-- The theorems also inhabit the substituted statements, written out by hand:
example : ∀ (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ} (g : Fin n → h),
    FermionDualSweep.fermionDualMapExt' h (exteriorPower.ιMulti ℂ n g) =
    exteriorPower.ιMulti ℂ n (fun i => innerₛₗ ℂ (g i)) :=
  @FermionDualSweep.fermionDualMapExt'_ιMulti
example : ∀ (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ} (g : Fin n → h),
    fermionDualMapExt h (exteriorPower.ιMulti ℂ n g) =
    exteriorPower.ιMulti ℂ n (fun i => innerₛₗ ℂ (g i)) :=
  @fermionDualMapExt_ιMulti

#print axioms FermionDualSweep.fermionDualMapExt'
#print axioms FermionDualSweep.fermionDualMapExt'_ιMulti
#print axioms FermionDualSweep.fermionDualMapExt'_add
#print axioms FermionDualSweep.fermionDualMapExt'_smul
#print axioms FermionDualSweep.eq_fermionDualMapExt'_of_spec
#print axioms fermionDualMapExt_eq_construction

end PhysProof

/- Negative control for the meta check above: the same substitute-and-compare
pipeline must REJECT a mismatched pair (ιMulti axiom vs `_add` theorem), and must
reject the unsubstituted axiom type against the theorem type. -/
namespace PhysProof
open private fermionDualMapExt fermionDualMapExt_ιMulti fermionDualMapExt_add
  fermionDualMapExt_smul from PhysProof.Physics.QFT.FreeField.FockSpace
open Lean Meta Elab Command Term in
run_cmd liftTermElabM do
  let axC ← realizeGlobalConstNoOverload (mkIdent `fermionDualMapExt)
  let defC := ``PhysProof.FermionDualSweep.fermionDualMapExt'
  let aN ← realizeGlobalConstNoOverload (mkIdent `fermionDualMapExt_ιMulti)
  let aInfo ← getConstInfo aN
  let replaced := aInfo.type.replace fun e =>
    if e.isConstOf axC then some (mkConst defC e.constLevels!) else none
  let wrong ← getConstInfo ``PhysProof.FermionDualSweep.fermionDualMapExt'_add
  let wrongTy := wrong.type.instantiateLevelParams wrong.levelParams
    (aInfo.levelParams.map mkLevelParam)
  let right ← getConstInfo ``PhysProof.FermionDualSweep.fermionDualMapExt'_ιMulti
  let rightTy := right.type.instantiateLevelParams right.levelParams
    (aInfo.levelParams.map mkLevelParam)
  logInfo m!"control 1 (ιMulti vs _add): == {replaced == wrongTy}, defeq {← isDefEq replaced wrongTy}"
  logInfo m!"control 2 (unsubstituted vs theorem): == {aInfo.type == rightTy}"
end PhysProof
