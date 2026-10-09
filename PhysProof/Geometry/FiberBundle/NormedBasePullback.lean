/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.NormedBaseGeometry

/-!
# Pullback of connections through smooth base maps

The pulled-back one-form uses the actual derivative of the base map. Path
velocities obey its chain rule, and the quaternion product-manifold connection
obeys pullback under the genuine total tangent map. This supplies coordinate
covariance; it does not assemble an arbitrary manifold atlas.
-/
set_option autoImplicit false
noncomputable section
open Set
open scoped Manifold ContDiff

namespace PhysProof.UnitaryBundleLift
variable {E F H 𝔸 : Type*}
  [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]
  [NormedAddCommGroup H] [NormedSpace ℝ H]
  [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸]

/-- A smooth map sends a path to a path with the actual chain-rule velocity. -/
def BaseIntervalPath.map {a b : ℝ} (γ : BaseIntervalPath E a b)
    (f : E → F) (hf : ContDiff ℝ ⊤ f) : BaseIntervalPath F a b where
  pos := fun t => f (γ.pos t)
  vel := fun t => fderiv ℝ f (γ.pos t) (γ.vel t)
  deriv := by
    intro t ht
    have hd := (hf.differentiable (by simp) (γ.pos t)).hasFDerivAt
    exact hd.comp_hasDerivWithinAt t (γ.deriv t ht)
  cont_vel := by
    have hdf : Continuous (fderiv ℝ f) :=
      (hf.fderiv_right (m := 0) (by simp)).continuous
    exact (hdf.comp_continuousOn γ.continuousOn).clm_apply γ.cont_vel

/-- Pull back a local one-form by its actual Fréchet derivative. -/
def OpenBaseConnection.pullback (P : OpenBaseConnection F 𝔸)
    (f : E → F) (hf : ContDiff ℝ ⊤ f) : OpenBaseConnection E 𝔸 where
  domain := f ⁻¹' P.domain
  isOpen_domain := P.isOpen_domain.preimage hf.continuous
  form := fun x => (P.form (f x)).comp (fderiv ℝ f x)
  smooth := (P.smooth.comp hf.contDiffOn (fun _ h => h)).clm_comp
    (hf.fderiv_right (by simp)).contDiffOn
  anti := fun x hx v => P.anti (f x) hx (fderiv ℝ f x v)

namespace OpenBaseConnection

theorem pullback_form (P : OpenBaseConnection F 𝔸) (f : E → F)
    (hf : ContDiff ℝ ⊤ f) (x v : E) :
    (P.pullback f hf).form x v = P.form (f x) (fderiv ℝ f x v) := rfl

theorem contains_map_iff {a b : ℝ} (P : OpenBaseConnection F 𝔸)
    (γ : BaseIntervalPath E a b) (f : E → F) (hf : ContDiff ℝ ⊤ f) :
    P.Contains (γ.map f hf) ↔ (P.pullback f hf).Contains γ := Iff.rfl

/-- Actual path differentiation makes both coordinate equations identical. -/
theorem horizontal_pullback_iff {a b : ℝ} (P : OpenBaseConnection F 𝔸)
    (γ : BaseIntervalPath E a b) (f : E → F) (hf : ContDiff ℝ ⊤ f) (g : ℝ → 𝔸) :
    (P.pullback f hf).Horizontal γ g ↔ P.Horizontal (γ.map f hf) g := Iff.rfl

/-- Pullbacks compose by the actual Fréchet chain rule. -/
theorem pullback_comp_form (P : OpenBaseConnection H 𝔸) (f : E → F) (g : F → H)
    (hf : ContDiff ℝ ⊤ f) (hg : ContDiff ℝ ⊤ g) (x v : E) :
    (P.pullback (g ∘ f) (hg.comp hf)).form x v =
      ((P.pullback g hg).pullback f hf).form x v := by
  simp only [pullback_form]
  rw [fderiv_comp x (hg.differentiable (by simp) (f x)) (hf.differentiable (by simp) x)]
  rfl

theorem pullback_id_form (P : OpenBaseConnection E 𝔸) (x v : E) :
    (P.pullback id contDiff_id).form x v = P.form x v := by
  simp [pullback_form]

end OpenBaseConnection
namespace QuaternionBase

/-- The base map paired with the identity on the actual sphere fibre. -/
def baseMap (f : E → F) : Total E → Total F := Prod.map f id

theorem baseMap_smooth (f : E → F) (hf : ContDiff ℝ ⊤ f) :
    ContMDiff (totalModel E) (totalModel F) ∞ (baseMap f) :=
  (hf.contMDiff.of_le le_top).prodMap contMDiff_id

theorem baseMap_derivative (f : E → F) (hf : ContDiff ℝ ⊤ f)
    (z : Total E) (v : TangentSpace (totalModel E) z) :
    mfderiv (totalModel E) (totalModel F) (baseMap f) z v =
      (fderiv ℝ f z.1 v.1, v.2) := by
  rw [baseMap, mfderiv_prodMap (hf.differentiable (by simp) z.1).mdifferentiableAt
    mdifferentiableAt_id, mfderiv_eq_fderiv, mfderiv_id]
  rfl

/-- Pullback covariance is an equality on the genuine total tangent bundle. -/
theorem totalConnectionForm_pullback (P : OpenBaseConnection F (Quaternion ℝ))
    (f : E → F) (hf : ContDiff ℝ ⊤ f) (p : TangentBundle (totalModel E) (Total E)) :
    totalConnectionForm (P.pullback f hf) p =
      totalConnectionForm P (tangentMap (totalModel E) (totalModel F) (baseMap f) p) := by
  change connectionForm (P.pullback f hf) p.1.1 p.1.2 p.2 =
    connectionForm P (f p.1.1) p.1.2
      (mfderiv (totalModel E) (totalModel F) (baseMap f) p.1 p.2)
  rw [baseMap_derivative f hf]
  rfl

/-- The actual manifold horizontality conditions agree after the base map. -/
theorem horizontal_pullback_iff {a b : ℝ} (P : OpenBaseConnection F (Quaternion ℝ))
    (γ : BaseIntervalPath E a b) (f : E → F) (hf : ContDiff ℝ ⊤ f)
    (g : ℝ → QuaternionSphere) (hab : a < b) :
    IsHorizontal (P.pullback f hf) γ g ↔ IsHorizontal P (γ.map f hf) g := by
  rw [horizontal_iff_ode _ _ _ hab, horizontal_iff_ode _ _ _ hab]
  exact P.horizontal_pullback_iff γ f hf (fun t => (g t : Quaternion ℝ))

namespace ShearExample
abbrev Base := NormedBaseExample.Base

/-- A linear coordinate shear mixing the first two coordinates. -/
def shear : Base →L[ℝ] Base := ContinuousLinearMap.pi fun i : Fin 4 =>
  if i = 0 then (ContinuousLinearMap.proj 0 : Base →L[ℝ] ℝ) + ContinuousLinearMap.proj 1
    else ContinuousLinearMap.proj i

theorem shear_second_direction : shear (Pi.single 1 1) = ![1, 1, 0, 0] := by
  ext i
  fin_cases i <;> norm_num [shear, Pi.single_apply]

/-- The off-diagonal derivative really contributes to the connection coefficient. -/
theorem mixed_connection_coefficient :
    (NormedBaseExample.connection.pullback shear shear.contDiff).form
      (fun _ => 1) (Pi.single 1 1) = (2 : ℝ) • quatI + quatJ := by
  simp only [OpenBaseConnection.pullback_form, ContinuousLinearMap.fderiv,
    shear_second_direction]
  change NormedBaseExample.fourForm (shear (fun _ => 1)) ![1, 1, 0, 0] = _
  norm_num [NormedBaseExample.fourForm_apply, shear, NormedBaseExample.generator,
    Fin.sum_univ_succ]

theorem mixed_path_velocity :
    ((NormedBaseExample.path.map shear shear.contDiff).vel 1) 0 = 3 := by
  simp only [BaseIntervalPath.map, ContinuousLinearMap.fderiv]
  norm_num [NormedBaseExample.path, shear]

example (z : QuaternionSphere) : ∃ g : ℝ → QuaternionSphere, g 0 = z ∧
    IsHorizontal (NormedBaseExample.connection.pullback shear shear.contDiff)
      NormedBaseExample.path g :=
  exists_horizontal _ _ zero_lt_one (fun _ _ => mem_univ _) z

end ShearExample
#check totalConnectionForm_pullback
#check horizontal_pullback_iff
assert_pure_kernel BaseIntervalPath.map
assert_pure_kernel OpenBaseConnection.pullback
assert_pure_kernel OpenBaseConnection.horizontal_pullback_iff
assert_pure_kernel OpenBaseConnection.pullback_comp_form
assert_pure_kernel OpenBaseConnection.pullback_id_form
assert_pure_kernel baseMap_derivative
assert_pure_kernel totalConnectionForm_pullback
assert_pure_kernel horizontal_pullback_iff
assert_pure_kernel ShearExample.shear_second_direction
assert_pure_kernel ShearExample.mixed_connection_coefficient
assert_pure_kernel ShearExample.mixed_path_velocity
end QuaternionBase
end PhysProof.UnitaryBundleLift
