/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.QuaternionAtlasLift
import Mathlib.Geometry.Manifold.Diffeomorph

/-!
# Explicit smooth geometry of the quaternion product bundle

The frame maps are diffeomorphisms over the plane and commute with the smooth
right action. The action is free and transitive on each fibre, and its division
map is smooth. These are constructed facts about the concrete prototype.
-/
set_option autoImplicit false
noncomputable section
open scoped Manifold ContDiff

namespace PhysProof.UnitaryBundleLift.QuaternionSphere

/-- The complete frame map preserves the base and changes the sphere coordinate. -/
def frameTotal (u : SmoothUnitaryFrame (Quaternion ℝ)) (z : Total) : Total :=
  (z.1, frameFiber u z)

theorem frameTotal_smooth (u : SmoothUnitaryFrame (Quaternion ℝ)) :
    ContMDiff totalModel totalModel ∞ (frameTotal u) :=
  contMDiff_fst.prodMk (frameFiber_smooth u)

theorem frameTotal_inv (u : SmoothUnitaryFrame (Quaternion ℝ)) (z : Total) :
    frameTotal u.inv (frameTotal u z) = z := by
  refine Prod.ext ?_ ?_
  · rfl
  apply Subtype.ext
  change star (u.val z.1) * (u.val z.1 * (z.2 : Quaternion ℝ)) = (z.2 : Quaternion ℝ)
  rw [← mul_assoc, Unitary.star_mul_self_of_mem (u.mem_unitary z.1), one_mul]

theorem frameTotal_inv_rev (u : SmoothUnitaryFrame (Quaternion ℝ)) (z : Total) :
    frameTotal u (frameTotal u.inv z) = z := by
  refine Prod.ext ?_ ?_
  · rfl
  apply Subtype.ext
  change u.val z.1 * (star (u.val z.1) * (z.2 : Quaternion ℝ)) = (z.2 : Quaternion ℝ)
  rw [← mul_assoc, Unitary.mul_star_self_of_mem (u.mem_unitary z.1), one_mul]

/-- A smooth frame is an actual diffeomorphism of the total manifold. -/
def frameDiffeomorph (u : SmoothUnitaryFrame (Quaternion ℝ)) :
    Total ≃ₘ⟮totalModel, totalModel⟯ Total where
  toFun := frameTotal u
  invFun := frameTotal u.inv
  left_inv := frameTotal_inv u
  right_inv := frameTotal_inv_rev u
  contMDiff_toFun := frameTotal_smooth u
  contMDiff_invFun := frameTotal_smooth u.inv

theorem frameTotal_derivative (u : SmoothUnitaryFrame (Quaternion ℝ))
    (z : Total) (v : TangentSpace totalModel z) :
    mfderiv totalModel totalModel (frameTotal u) z v =
      (v.1, dFrameFiber u z.1 z.2 v) := by
  change mfderiv totalModel totalModel (fun z : Total => (z.1, frameFiber u z)) z v = _
  erw [mfderiv_prodMk mdifferentiableAt_fst
    ((frameFiber_smooth u).mdifferentiable (by simp) z), mfderiv_fst]
  rfl

/-- Gauge covariance as an equality on the actual total tangent bundle. -/
theorem totalConnectionForm_frame (u : SmoothUnitaryFrame (Quaternion ℝ))
    (P : SmoothPlanarConnection (Quaternion ℝ)) (p : TangentBundle totalModel Total) :
    totalConnectionForm (u.gauge P) (tangentMap totalModel totalModel (frameTotal u) p) =
      totalConnectionForm P p := by
  change connectionForm (u.gauge P) p.1.1 (frameFiber u p.1)
    (mfderiv totalModel totalModel (frameTotal u) p.1 p.2) = connectionForm P p.1.1 p.1.2 p.2
  rw [frameTotal_derivative]
  exact connectionForm_frame u P p.1.1 p.2.1 p.1.2 p.2.2

/-- The right group action on the actual total space. -/
def rightAction (p : Total × QuaternionSphere) : Total := (p.1.1, p.1.2 * p.2)

theorem rightAction_smooth :
    ContMDiff (totalModel.prod (𝓡 3)) totalModel ∞ rightAction :=
  contMDiff_fst.fst.prodMk (contMDiff_fst.snd.mul contMDiff_snd)

@[simp] theorem rightAction_one (z : Total) : rightAction (z, 1) = z := by
  simp [rightAction]

theorem rightAction_mul (z : Total) (g h : QuaternionSphere) :
    rightAction (rightAction (z, g), h) = rightAction (z, g * h) := by
  simp [rightAction, mul_assoc]

def rightTranslate (g : QuaternionSphere) (z : Total) : Total := rightAction (z, g)

theorem rightTranslate_derivative (g : QuaternionSphere) (z : Total)
    (v : TangentSpace totalModel z) :
    mfderiv totalModel totalModel (rightTranslate g) z v =
      (v.1, dRight z.2 g v.2) := by
  have hr : ContMDiff (𝓡 3) (𝓡 3) 1 (fun q : QuaternionSphere => q * g) :=
    contMDiff_id.mul contMDiff_const
  change mfderiv totalModel totalModel
    (Prod.map id (fun q : QuaternionSphere => q * g)) z v = _
  rw [mfderiv_prodMap mdifferentiableAt_id (hr.mdifferentiable one_ne_zero z.2), mfderiv_id]
  rfl

/-- Right equivariance of the connection evaluated on the genuine total tangent map. -/
theorem totalConnectionForm_right (P : SmoothPlanarConnection (Quaternion ℝ))
    (g : QuaternionSphere) (p : TangentBundle totalModel Total) :
    totalConnectionForm P (tangentMap totalModel totalModel (rightTranslate g) p) =
      star (g : Quaternion ℝ) * totalConnectionForm P p * (g : Quaternion ℝ) := by
  change connectionForm P p.1.1 (p.1.2 * g)
    (mfderiv totalModel totalModel (rightTranslate g) p.1 p.2) = _
  rw [rightTranslate_derivative]
  exact connectionForm_right_equivariant P p.1.1 p.2.1 p.1.2 g p.2.2

/-- Every two points over the same base are related by exactly one group element. -/
theorem rightAction_torsor (p q : Total) (hx : p.1 = q.1) :
    ∃! g : QuaternionSphere, rightAction (p, g) = q := by
  refine ⟨p.2⁻¹ * q.2, ?_, ?_⟩
  · exact Prod.ext hx (by simp [rightAction])
  · intro g hg
    have h := congrArg Prod.snd hg
    change p.2 * g = q.2 at h
    exact (eq_inv_mul_iff_mul_eq).mpr h

/-- Division is defined smoothly on all pairs, hence also on the fibre product. -/
def division (p : Total × Total) : QuaternionSphere := p.1.2⁻¹ * p.2.2

theorem division_smooth :
    ContMDiff (totalModel.prod totalModel) (𝓡 3) ∞ division :=
  contMDiff_fst.snd.inv.mul contMDiff_snd.snd

/-- The left frame maps respect the right action, with noncommutative order intact. -/
theorem frameTotal_rightAction (u : SmoothUnitaryFrame (Quaternion ℝ))
    (z : Total) (g : QuaternionSphere) :
    frameTotal u (rightAction (z, g)) = rightAction (frameTotal u z, g) := by
  refine Prod.ext ?_ ?_
  · rfl
  apply Subtype.ext
  exact (mul_assoc _ _ _).symm

example : Total ≃ₘ⟮totalModel, totalModel⟯ Total :=
  frameDiffeomorph SmoothUnitaryFrame.rotating

#check frameDiffeomorph
#check rightAction_torsor
assert_pure_kernel frameDiffeomorph
assert_pure_kernel frameTotal_derivative
assert_pure_kernel totalConnectionForm_frame
assert_pure_kernel rightAction_smooth
assert_pure_kernel rightTranslate_derivative
assert_pure_kernel totalConnectionForm_right
assert_pure_kernel rightAction_torsor
assert_pure_kernel division_smooth
assert_pure_kernel frameTotal_rightAction

end PhysProof.UnitaryBundleLift.QuaternionSphere
