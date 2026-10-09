/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.QuaternionSphereAction

/-!
# Moving frames on the quaternion sphere

Differentiate a left frame change on the actual product manifold. Its base
derivative contributes the inhomogeneous term required by gauge covariance.
-/
set_option autoImplicit false
noncomputable section
open scoped Manifold ContDiff

namespace PhysProof.UnitaryBundleLift.QuaternionSphere

abbrev totalModel := (𝓘(ℝ, ℝ × ℝ)).prod (𝓡 3)
abbrev ambientModel := (𝓘(ℝ, ℝ × ℝ)).prod 𝓘(ℝ, Quaternion ℝ)

/-- The fibre coordinate after a genuine, base-dependent left frame change. -/
def frameFiber (u : SmoothUnitaryFrame (Quaternion ℝ))
    (z : (ℝ × ℝ) × QuaternionSphere) : QuaternionSphere :=
  ⟨u.val z.1 * (z.2 : Quaternion ℝ), (mem_unitary_iff _).mp
    ((unitary (Quaternion ℝ)).mul_mem (u.mem_unitary z.1)
      ((mem_unitary_iff _).mpr z.2.2))⟩

theorem frameFiber_smooth (u : SmoothUnitaryFrame (Quaternion ℝ)) :
    ContMDiff totalModel (𝓡 3) ∞ (frameFiber u) := by
  apply ContMDiff.codRestrict_sphere
  have hf : ContMDiff ambientModel 𝓘(ℝ, Quaternion ℝ) ∞
      (fun z : (ℝ × ℝ) × Quaternion ℝ => u.val z.1 * z.2) := by
    rw [ambientModel, ← modelWithCornersSelf_prod, chartedSpaceSelf_prod]
    exact ((u.smooth.comp contDiff_fst).mul contDiff_snd).contMDiff.of_le le_top
  exact hf.comp (contMDiff_id.prodMap contMDiff_coe_sphere)

/-- The actual manifold differential includes both base and fibre motion. -/
def dFrameFiber (u : SmoothUnitaryFrame (Quaternion ℝ)) (x : ℝ × ℝ)
    (g : QuaternionSphere) : ((ℝ × ℝ) × TangentSpace (𝓡 3) g) →L[ℝ]
      TangentSpace (𝓡 3) (frameFiber u (x, g)) :=
  mfderiv totalModel (𝓡 3) (frameFiber u) (x, g)

set_option backward.isDefEq.respectTransparency false in
theorem dInclude_dFrameFiber (u : SmoothUnitaryFrame (Quaternion ℝ))
    (x v : ℝ × ℝ) (g : QuaternionSphere) (w : TangentSpace (𝓡 3) g) :
    dInclude (frameFiber u (x, g)) (dFrameFiber u x g (v, w)) =
      fderiv ℝ u.val x v * (g : Quaternion ℝ) + u.val x * dInclude g w := by
  let F : (ℝ × ℝ) × Quaternion ℝ → Quaternion ℝ := fun z => u.val z.1 * z.2
  let e : (ℝ × ℝ) × QuaternionSphere → (ℝ × ℝ) × Quaternion ℝ :=
    Prod.map id ((↑) : QuaternionSphere → Quaternion ℝ)
  have hcoe : ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) 1
      ((↑) : QuaternionSphere → Quaternion ℝ) := contMDiff_coe_sphere
  have he : ContMDiff totalModel ambientModel 1 e :=
    contMDiff_id.prodMap hcoe
  have hu : HasFDerivAt (fun z : (ℝ × ℝ) × Quaternion ℝ => u.val z.1)
      ((fderiv ℝ u.val x).comp (ContinuousLinearMap.fst ℝ (ℝ × ℝ) (Quaternion ℝ)))
      (x, (g : Quaternion ℝ)) :=
    (u.hasFDerivAt x).comp (x, (g : Quaternion ℝ)) hasFDerivAt_fst
  have hv : HasFDerivAt (fun z : (ℝ × ℝ) × Quaternion ℝ => z.2)
      (ContinuousLinearMap.snd ℝ (ℝ × ℝ) (Quaternion ℝ)) (x, (g : Quaternion ℝ)) :=
    hasFDerivAt_snd
  have hF := hu.mul' hv
  have hFm : MDifferentiableAt ambientModel 𝓘(ℝ, Quaternion ℝ) F
      (x, (g : Quaternion ℝ)) := by
    rw [ambientModel, ← modelWithCornersSelf_prod, chartedSpaceSelf_prod]
    exact hF.differentiableAt.mdifferentiableAt
  have hFv (z : (ℝ × ℝ) × Quaternion ℝ) :
      mfderiv ambientModel 𝓘(ℝ, Quaternion ℝ) F (x, (g : Quaternion ℝ)) z =
        fderiv ℝ u.val x z.1 * (g : Quaternion ℝ) + u.val x * z.2 := by
    rw [ambientModel, ← modelWithCornersSelf_prod, chartedSpaceSelf_prod]
    erw [mfderiv_eq_fderiv, hF.fderiv]
    exact add_comm _ _
  have h₁ := mfderiv_comp_apply (x, g)
    (hcoe.mdifferentiable one_ne_zero (frameFiber u (x, g)))
    ((frameFiber_smooth u).mdifferentiable (by simp) (x, g)) (v, w)
  have h₂ := mfderiv_comp_apply (x, g) hFm
    (he.mdifferentiable one_ne_zero (x, g)) (v, w)
  have hfun : ((↑) : QuaternionSphere → Quaternion ℝ) ∘ frameFiber u = F ∘ e := rfl
  rw [hfun, h₂] at h₁
  erw [hFv] at h₁
  have heval : mfderiv totalModel ambientModel e (x, g) (v, w) =
      (v, dInclude g w) := by
    rw [mfderiv_prodMap mdifferentiableAt_id (hcoe.mdifferentiable one_ne_zero g),
      mfderiv_id]
    rfl
  rw [heval] at h₁
  exact h₁.symm

/-- The gauge-transformed form agrees after applying the actual differential
of the moving left frame, including its base derivative. -/
theorem connectionForm_frame (u : SmoothUnitaryFrame (Quaternion ℝ))
    (P : SmoothPlanarConnection (Quaternion ℝ)) (x v : ℝ × ℝ)
    (g : QuaternionSphere) (w : TangentSpace (𝓡 3) g) :
    connectionForm (u.gauge P) x (frameFiber u (x, g))
      (v, dFrameFiber u x g (v, w)) = connectionForm P x g (v, w) := by
  rw [connectionForm_apply, dInclude_dFrameFiber, connectionForm_apply]
  exact u.form_gauge P x v g (dInclude g w)

/-- A moving frame contributes nonzero fibre velocity even when the original
sphere tangent is zero. This catches omission of the base derivative term. -/
theorem rotating_frame_derivative :
    dInclude (frameFiber SmoothUnitaryFrame.rotating ((0, 0), 1))
      (dFrameFiber SmoothUnitaryFrame.rotating (0, 0) 1 ((1, 0), 0)) = quatI := by
  rw [dInclude_dFrameFiber, SmoothUnitaryFrame.rotating_fderiv_origin]
  simp

#check frameFiber
#check dFrameFiber
#check connectionForm_frame
assert_pure_kernel frameFiber_smooth
assert_pure_kernel dInclude_dFrameFiber
assert_pure_kernel connectionForm_frame
assert_pure_kernel rotating_frame_derivative

end PhysProof.UnitaryBundleLift.QuaternionSphere
