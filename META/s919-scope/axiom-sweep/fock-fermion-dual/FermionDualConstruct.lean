import Mathlib.LinearAlgebra.ExteriorPower.Pairing
import Mathlib.Analysis.InnerProductSpace.Basic

set_option autoImplicit false

/-!
# s919 axiom sweep, group fock-fermion-dual: construction of the
conjugate-linear exterior-power dual lift (standalone, Mathlib-only imports).

Idea: a conjugate-linear map `⋀[ℂ]^n h → W` is the same thing as a ℂ-linear map
`⋀[ℂ]^n h →ₗ[ℂ] ConjTarget W`, where `ConjTarget W` is `W` with the scalar action
twisted by `starRingEnd ℂ` (`Module.compHom`).  The map
`g ↦ ιMulti (fun i => innerₛₗ ℂ (g i))` is ℂ-multilinear and alternating INTO the
twisted target, so the ordinary (linear) universal property
`exteriorPower.alternatingMapLinearEquiv` applies.  No semilinear universal property
is needed.
-/

universe u v

namespace PhysProof.FermionDualSweep

/-- `W` with complex scalars acting through complex conjugation. -/
def ConjTarget (W : Type v) : Type v := W

instance (W : Type v) [AddCommGroup W] : AddCommGroup (ConjTarget W) :=
  inferInstanceAs (AddCommGroup W)

noncomputable instance (W : Type v) [AddCommGroup W] [Module ℂ W] : Module ℂ (ConjTarget W) :=
  (Module.compHom W (starRingEnd ℂ) : Module ℂ W)

/-- Identity into the twisted copy. -/
def toConj {W : Type v} (w : W) : ConjTarget W := w
/-- Identity out of the twisted copy. -/
def ofConj {W : Type v} (w : ConjTarget W) : W := w

/-- The alternating map `g ↦ ιMulti (innerₛₗ ℂ ∘ g)`, ℂ-multilinear into the twisted target. -/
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

/-- **The construction.** Conjugate-linear exterior-power dual lift
`⋀[ℂ]^n h → ⋀[ℂ]^n (Module.Dual ℂ h)`; same binder shape as the axiom
`PhysProof.fermionDualMapExt`. -/
noncomputable def fermionDualMapExt' (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} :
    ⋀[ℂ]^n h → ⋀[ℂ]^n (Module.Dual ℂ h) :=
  fun x => ofConj (exteriorPower.alternatingMapLinearEquiv (fermionDualAlt h n) x)

/-- Replaces axiom `fermionDualMapExt_ιMulti` (statement verbatim, constant replaced). -/
theorem fermionDualMapExt'_ιMulti (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (g : Fin n → h) :
    fermionDualMapExt' h (exteriorPower.ιMulti ℂ n g) =
    exteriorPower.ιMulti ℂ n (fun i => innerₛₗ ℂ (g i)) := by
  simp only [fermionDualMapExt', exteriorPower.alternatingMapLinearEquiv_apply_ιMulti]
  rfl

/-- Replaces axiom `fermionDualMapExt_add` (statement verbatim, constant replaced). -/
theorem fermionDualMapExt'_add (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (x y : ⋀[ℂ]^n h) :
    fermionDualMapExt' h (x + y) = fermionDualMapExt' h x + fermionDualMapExt' h y := by
  simp only [fermionDualMapExt', map_add]
  rfl

/-- Replaces axiom `fermionDualMapExt_smul` (statement verbatim, constant replaced). -/
theorem fermionDualMapExt'_smul (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (c : ℂ) (x : ⋀[ℂ]^n h) :
    fermionDualMapExt' h (c • x) = (starRingEnd ℂ c) • fermionDualMapExt' h x := by
  simp only [fermionDualMapExt', map_smul]
  rfl

/-- Uniqueness: any function satisfying the three characterising properties agrees
with the construction (so the quartet pins the map down; it is not underdetermined). -/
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

#check @fermionDualMapExt'
#check @fermionDualMapExt'_ιMulti
#check @fermionDualMapExt'_add
#check @fermionDualMapExt'_smul
#print axioms fermionDualMapExt'
#print axioms fermionDualMapExt'_ιMulti
#print axioms fermionDualMapExt'_add
#print axioms fermionDualMapExt'_smul
#print axioms eq_fermionDualMapExt'_of_spec

end PhysProof.FermionDualSweep
