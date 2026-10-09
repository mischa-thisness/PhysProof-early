/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.QuaternionSphere
import Mathlib.Geometry.Manifold.MFDeriv.FDeriv

/-!
# The right action on genuine quaternion sphere tangents

The manifold chain rule identifies the ambient image of the right-action
differential. The connection form is equivariant under this actual differential.
-/
set_option autoImplicit false
noncomputable section
open scoped Manifold ContDiff

namespace PhysProof.UnitaryBundleLift.QuaternionSphere

/-- Differentiate right multiplication in the sphere's manifold charts. -/
def dRight (g k : QuaternionSphere) :
    TangentSpace (𝓡 3) g →L[ℝ] TangentSpace (𝓡 3) (g * k) :=
  mfderiv (𝓡 3) (𝓡 3) (fun q : QuaternionSphere => q * k) g

/-- The manifold differential agrees with ambient multiplication by `k`. -/
theorem dInclude_dRight (g k : QuaternionSphere) (w : TangentSpace (𝓡 3) g) :
    dInclude (g * k) (dRight g k w) = dInclude g w * (k : Quaternion ℝ) := by
  have hcoe : ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) 1
      ((↑) : QuaternionSphere → Quaternion ℝ) := contMDiff_coe_sphere
  have hr : ContMDiff (𝓡 3) (𝓡 3) 1 (fun q : QuaternionSphere => q * k) :=
    contMDiff_id.mul contMDiff_const
  let L : Quaternion ℝ →L[ℝ] Quaternion ℝ :=
    (ContinuousLinearMap.mul ℝ (Quaternion ℝ)).flip (k : Quaternion ℝ)
  have hL : ContMDiff 𝓘(ℝ, Quaternion ℝ) 𝓘(ℝ, Quaternion ℝ) 1 L :=
    L.contDiff.contMDiff
  have h₁ := mfderiv_comp_apply g
    (hcoe.mdifferentiable one_ne_zero (g * k)) (hr.mdifferentiable one_ne_zero g) w
  have h₂ := mfderiv_comp_apply g
    (hL.mdifferentiable one_ne_zero (g : Quaternion ℝ))
    (hcoe.mdifferentiable one_ne_zero g) w
  have hf : (((↑) : QuaternionSphere → Quaternion ℝ) ∘
      (fun q : QuaternionSphere => q * k)) =
      L ∘ ((↑) : QuaternionSphere → Quaternion ℝ) := rfl
  rw [hf] at h₁
  rw [h₂, mfderiv_eq_fderiv, L.fderiv] at h₁
  exact h₁.symm

/-- Equivariance now acts on genuine manifold tangents, with its right-action
differential proved rather than specified as an ambient velocity. -/
theorem connectionForm_right_equivariant (P : SmoothPlanarConnection (Quaternion ℝ))
    (x v : ℝ × ℝ) (g k : QuaternionSphere) (w : TangentSpace (𝓡 3) g) :
    connectionForm P x (g * k) (v, dRight g k w) =
      star (k : Quaternion ℝ) * connectionForm P x g (v, w) * (k : Quaternion ℝ) := by
  rw [connectionForm_apply, dInclude_dRight, connectionForm_apply]
  exact P.form_right_equivariant x v g (unitaryEquiv.symm k) (dInclude g w)

example (w : TangentSpace (𝓡 3) (1 : QuaternionSphere)) :
    dInclude (1 * 1) (dRight 1 1 w) = dInclude 1 w := by
  simpa using dInclude_dRight 1 1 w

#check dRight
#check connectionForm_right_equivariant
assert_pure_kernel dInclude_dRight
assert_pure_kernel connectionForm_right_equivariant

end PhysProof.UnitaryBundleLift.QuaternionSphere
