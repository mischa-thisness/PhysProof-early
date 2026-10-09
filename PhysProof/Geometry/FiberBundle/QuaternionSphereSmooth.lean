/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.QuaternionSphereFrame
import Mathlib.Geometry.Manifold.ContMDiffMFDeriv

/-!
# Smoothness of the genuine tangent connection form

Pull the ambient form through the tangent map of the product inclusion. This
uses the tangent bundle topology, not a fixed-coordinate surrogate.
-/
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
noncomputable section
open scoped Manifold ContDiff

namespace PhysProof.UnitaryBundleLift.QuaternionSphere

abbrev Total := (ℝ × ℝ) × QuaternionSphere
abbrev Ambient := (ℝ × ℝ) × Quaternion ℝ

def totalInclude : Total → Ambient := Prod.map id ((↑) : QuaternionSphere → Quaternion ℝ)

theorem totalInclude_smooth : ContMDiff totalModel 𝓘(ℝ, Ambient) ∞ totalInclude := by
  have hc : ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) ∞
      ((↑) : QuaternionSphere → Quaternion ℝ) := contMDiff_coe_sphere
  have h : ContMDiff totalModel ambientModel ∞ totalInclude :=
    contMDiff_id.prodMap hc
  rw [ambientModel, ← modelWithCornersSelf_prod, chartedSpaceSelf_prod] at h
  exact h

theorem totalInclude_derivative (z : Total) (v : TangentSpace totalModel z) :
    mfderiv totalModel 𝓘(ℝ, Ambient) totalInclude z v =
      (v.1, dInclude z.2 v.2) := by
  have hc : ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) 1
      ((↑) : QuaternionSphere → Quaternion ℝ) := contMDiff_coe_sphere
  have h : mfderiv totalModel ambientModel totalInclude z v =
      (v.1, dInclude z.2 v.2) := by
    rw [totalInclude, mfderiv_prodMap mdifferentiableAt_id
      (hc.mdifferentiable one_ne_zero z.2), mfderiv_id]
    rfl
  rw [ambientModel, ← modelWithCornersSelf_prod, chartedSpaceSelf_prod] at h
  exact h

/-- Evaluation of the connection form on the genuine total tangent bundle. -/
def totalConnectionForm (P : SmoothPlanarConnection (Quaternion ℝ))
    (p : TangentBundle totalModel Total) : Quaternion ℝ :=
  connectionForm P p.1.1 p.1.2 p.2

theorem totalConnectionForm_smooth (P : SmoothPlanarConnection (Quaternion ℝ)) :
    ContMDiff totalModel.tangent 𝓘(ℝ, Quaternion ℝ) ∞ (totalConnectionForm P) := by
  let embedding : TangentBundle totalModel Total → Ambient × Ambient := fun p =>
    (totalInclude p.1, mfderiv totalModel 𝓘(ℝ, Ambient) totalInclude p.1 p.2)
  have he : ContMDiff totalModel.tangent 𝓘(ℝ, Ambient × Ambient) ∞ embedding := by
    have h := (contMDiff_tangentBundleModelSpaceHomeomorph (I := 𝓘(ℝ, Ambient))
      (n := (∞ : WithTop ℕ∞))).comp
        (totalInclude_smooth.contMDiff_tangentMap (by simp))
    rw [← modelWithCornersSelf_prod] at h
    exact h
  have hform := (P.form_smooth.contMDiff.of_le
    (show (∞ : WithTop ℕ∞) ≤ ⊤ from le_top)).comp he
  have heq : (fun p : TangentBundle totalModel Total =>
      P.form (embedding p).1.1 (embedding p).1.2 (embedding p).2) =
        totalConnectionForm P := by
    funext p
    change P.form p.1.1 (p.1.2 : Quaternion ℝ)
      (mfderiv totalModel 𝓘(ℝ, Ambient) totalInclude p.1 p.2) = _
    rw [totalInclude_derivative]
    rfl
  exact heq ▸ hform

example : Continuous (totalConnectionForm SmoothPlanarConnection.linear) :=
  (totalConnectionForm_smooth SmoothPlanarConnection.linear).continuous

#check totalConnectionForm
#check totalConnectionForm_smooth
assert_pure_kernel totalInclude_derivative
assert_pure_kernel totalConnectionForm_smooth

end PhysProof.UnitaryBundleLift.QuaternionSphere
