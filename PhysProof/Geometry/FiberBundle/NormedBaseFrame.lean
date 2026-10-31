/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.QuaternionBaseManifold
import Mathlib.Geometry.Manifold.Diffeomorph

/-!
# Smooth changes of unitary frame over a real normed base

The actual derivative of the frame constructs the inhomogeneous connection
term. For quaternion fibres, it is the differential of a genuine product
manifold diffeomorphism. The open base domain is preserved.
-/
set_option autoImplicit false
noncomputable section
open Set
open scoped Manifold ContDiff

namespace PhysProof.UnitaryBundleLift
variable {E 𝔸 : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸]
  [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- A smooth unitary-valued frame on the normed base. -/
structure BaseUnitaryFrame (E 𝔸 : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸] where
  val : E → 𝔸
  mem_unitary : ∀ x, val x ∈ unitary 𝔸
  smooth : ContDiff ℝ ⊤ val

namespace BaseUnitaryFrame

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
theorem hasFDerivAt (u : BaseUnitaryFrame E 𝔸) (x : E) :
    HasFDerivAt u.val (fderiv ℝ u.val x) x :=
  (u.smooth.differentiable (by simp) x).hasFDerivAt

/-- Differentiate the actual unitary identity, rather than assuming its derivative. -/
theorem derivative_unitary (u : BaseUnitaryFrame E 𝔸) (x v : E) :
    fderiv ℝ u.val x v * star (u.val x) + u.val x * star (fderiv ℝ u.val x v) = 0 := by
  have h := (u.hasFDerivAt x).mul' (u.hasFDerivAt x).star
  have heq : u.val * (fun y => star (u.val y)) = (fun _ => (1 : 𝔸)) :=
    funext fun y => Unitary.mul_star_self_of_mem (u.mem_unitary y)
  rw [heq] at h
  have hv := congrArg (fun L : E →L[ℝ] 𝔸 => L v)
    (h.unique (hasFDerivAt_const (1 : 𝔸) x))
  simpa [add_comm] using hv

/-- The transformed continuous-linear form, including the frame derivative. -/
def gaugeForm (u : BaseUnitaryFrame E 𝔸) (P : OpenBaseConnection E 𝔸)
    (x : E) : E →L[ℝ] 𝔸 :=
  ((ContinuousLinearMap.mul ℝ 𝔸).flip (star (u.val x))).comp
    ((ContinuousLinearMap.mul ℝ 𝔸 (u.val x)).comp (P.form x) - fderiv ℝ u.val x)

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
@[simp] theorem gaugeForm_apply (u : BaseUnitaryFrame E 𝔸) (P : OpenBaseConnection E 𝔸)
    (x v : E) :
    u.gaugeForm P x v = (u.val x * P.form x v - fderiv ℝ u.val x v) * star (u.val x) := rfl

theorem gaugeForm_anti (u : BaseUnitaryFrame E 𝔸) (P : OpenBaseConnection E 𝔸)
    (x v : E) (hx : x ∈ P.domain) : star (u.gaugeForm P x v) = -u.gaugeForm P x v := by
  have hd := eq_neg_of_add_eq_zero_right (u.derivative_unitary x v)
  simp only [gaugeForm_apply, star_mul, star_sub, star_star, P.anti x hx v]
  noncomm_ring [hd]

/-- Smoothness is proved in the normed space of continuous-linear maps. -/
theorem gaugeForm_smooth (u : BaseUnitaryFrame E 𝔸) (P : OpenBaseConnection E 𝔸) :
    ContDiffOn ℝ ⊤ (u.gaugeForm P) P.domain := by
  have hl : ContDiff ℝ ⊤ (fun x => ContinuousLinearMap.mul ℝ 𝔸 (u.val x)) :=
    (ContinuousLinearMap.mul ℝ 𝔸).contDiff.comp u.smooth
  have hr : ContDiff ℝ ⊤ (fun x => (ContinuousLinearMap.mul ℝ 𝔸).flip (star (u.val x))) :=
    (ContinuousLinearMap.mul ℝ 𝔸).flip.contDiff.comp
      ((starL' ℝ : 𝔸 ≃L[ℝ] 𝔸).contDiff.comp u.smooth)
  exact hr.contDiffOn.clm_comp
    ((hl.contDiffOn.clm_comp P.smooth).sub (u.smooth.fderiv_right (by simp)).contDiffOn)

/-- A change of frame preserves the open domain and constructs new coefficients. -/
def gauge (u : BaseUnitaryFrame E 𝔸) (P : OpenBaseConnection E 𝔸) :
    OpenBaseConnection E 𝔸 where
  domain := P.domain
  isOpen_domain := P.isOpen_domain
  form := u.gaugeForm P
  smooth := u.gaugeForm_smooth P
  anti := fun x hx v => u.gaugeForm_anti P x v hx

/-- Inversion is pointwise star, with smoothness and unitarity constructed. -/
def inv (u : BaseUnitaryFrame E 𝔸) : BaseUnitaryFrame E 𝔸 where
  val := fun x => star (u.val x)
  mem_unitary := fun x => Unitary.star_mem (u.mem_unitary x)
  smooth := (starL' ℝ : 𝔸 ≃L[ℝ] 𝔸).contDiff.comp u.smooth

/-- The actual product rule carries an interval solution into the changed frame. -/
theorem horizontal_gauge (u : BaseUnitaryFrame E 𝔸) (P : OpenBaseConnection E 𝔸)
    {a b : ℝ} (γ : BaseIntervalPath E a b) {g : ℝ → 𝔸}
    (hg : P.Horizontal γ g) :
    (u.gauge P).Horizontal γ (fun t => u.val (γ.pos t) * g t) := by
  intro t ht
  have hd := ((u.hasFDerivAt (γ.pos t)).comp_hasDerivWithinAt t
    (γ.deriv t ht)).mul (hg t ht)
  have cancel (w : 𝔸) : star (u.val (γ.pos t)) * (u.val (γ.pos t) * w) = w := by
    rw [← mul_assoc, Unitary.star_mul_self_of_mem (u.mem_unitary _), one_mul]
  convert hd using 1 <;> try rfl
  change -((u.val (γ.pos t) * P.form (γ.pos t) (γ.vel t) -
    fderiv ℝ u.val (γ.pos t) (γ.vel t)) *
      star (u.val (γ.pos t)) * (u.val (γ.pos t) * g t)) = _
  simp only [sub_mul, mul_assoc, cancel, OpenBaseConnection.along, Function.comp_apply]
  noncomm_ring

end BaseUnitaryFrame

namespace QuaternionBase
open QuaternionSphere (dInclude unitaryEquiv mem_unitary_iff)

/-- The complete coordinate transformation acts on the genuine product manifold. -/
def frameFiber (u : BaseUnitaryFrame E (Quaternion ℝ))
    (z : Total E) : QuaternionSphere :=
  ⟨u.val z.1 * (z.2 : Quaternion ℝ), (mem_unitary_iff _).mp
    ((unitary (Quaternion ℝ)).mul_mem (u.mem_unitary z.1)
      ((mem_unitary_iff _).mpr z.2.2))⟩

theorem frameFiber_smooth (u : BaseUnitaryFrame E (Quaternion ℝ)) :
    ContMDiff (totalModel E) (𝓡 3) ∞ (frameFiber u) := by
  apply ContMDiff.codRestrict_sphere
  have hf : ContMDiff (ambientModel E) 𝓘(ℝ, Quaternion ℝ) ∞
      (fun z : Ambient E => u.val z.1 * z.2) := by
    rw [ambientModel, ← modelWithCornersSelf_prod, chartedSpaceSelf_prod]
    exact ((u.smooth.comp contDiff_fst).mul contDiff_snd).contMDiff.of_le le_top
  exact hf.comp (contMDiff_id.prodMap contMDiff_coe_sphere)

/-- The genuine manifold differential of the moving fibre coordinate. -/
def dFrameFiber (u : BaseUnitaryFrame E (Quaternion ℝ)) (x : E)
    (g : QuaternionSphere) : (E × TangentSpace (𝓡 3) g) →L[ℝ]
      TangentSpace (𝓡 3) (frameFiber u (x, g)) :=
  mfderiv (totalModel E) (𝓡 3) (frameFiber u) (x, g)

set_option backward.isDefEq.respectTransparency false in
theorem dInclude_dFrameFiber (u : BaseUnitaryFrame E (Quaternion ℝ))
    (x v : E) (g : QuaternionSphere) (w : TangentSpace (𝓡 3) g) :
    dInclude (frameFiber u (x, g)) (dFrameFiber u x g (v, w)) =
      fderiv ℝ u.val x v * (g : Quaternion ℝ) + u.val x * dInclude g w := by
  let F : E × Quaternion ℝ → Quaternion ℝ := fun z => u.val z.1 * z.2
  let e : E × QuaternionSphere → E × Quaternion ℝ :=
    Prod.map id ((↑) : QuaternionSphere → Quaternion ℝ)
  have hcoe : ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) 1
      ((↑) : QuaternionSphere → Quaternion ℝ) := contMDiff_coe_sphere
  have he : ContMDiff (totalModel E) (ambientModel E) 1 e :=
    contMDiff_id.prodMap hcoe
  have hu : HasFDerivAt (fun z : E × Quaternion ℝ => u.val z.1)
      ((fderiv ℝ u.val x).comp (ContinuousLinearMap.fst ℝ E (Quaternion ℝ)))
      (x, (g : Quaternion ℝ)) :=
    (u.hasFDerivAt x).comp (x, (g : Quaternion ℝ)) hasFDerivAt_fst
  have hv : HasFDerivAt (fun z : E × Quaternion ℝ => z.2)
      (ContinuousLinearMap.snd ℝ E (Quaternion ℝ)) (x, (g : Quaternion ℝ)) :=
    hasFDerivAt_snd
  have hF := hu.mul' hv
  have hFm : MDifferentiableAt (ambientModel E) 𝓘(ℝ, Quaternion ℝ) F
      (x, (g : Quaternion ℝ)) := by
    rw [ambientModel, ← modelWithCornersSelf_prod, chartedSpaceSelf_prod]
    exact hF.differentiableAt.mdifferentiableAt
  have hFv (z : E × Quaternion ℝ) :
      mfderiv (ambientModel E) 𝓘(ℝ, Quaternion ℝ) F (x, (g : Quaternion ℝ)) z =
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
  have heval : mfderiv (totalModel E) (ambientModel E) e (x, g) (v, w) =
      (v, dInclude g w) := by
    rw [mfderiv_prodMap mdifferentiableAt_id (hcoe.mdifferentiable one_ne_zero g),
      mfderiv_id]
    rfl
  rw [heval] at h₁
  exact h₁.symm

/-- Coordinate covariance holds on the actual total tangent vector. -/
theorem connectionForm_frame (u : BaseUnitaryFrame E (Quaternion ℝ))
    (P : OpenBaseConnection E (Quaternion ℝ)) (x v : E)
    (g : QuaternionSphere) (w : TangentSpace (𝓡 3) g) :
    connectionForm (u.gauge P) x (frameFiber u (x, g))
      (v, dFrameFiber u x g (v, w)) = connectionForm P x g (v, w) := by
  rw [connectionForm_apply, dInclude_dFrameFiber, connectionForm_apply]
  have hu := Unitary.star_mul_self_of_mem (u.mem_unitary x)
  have cancel (a : Quaternion ℝ) : star (u.val x) * (u.val x * a) = a := by
    rw [← mul_assoc, hu, one_mul]
  change star (u.val x * (g : Quaternion ℝ)) *
    (u.gaugeForm P x v * (u.val x * (g : Quaternion ℝ)) +
      (fderiv ℝ u.val x v * (g : Quaternion ℝ) + u.val x * dInclude g w)) = _
  rw [BaseUnitaryFrame.gaugeForm_apply]
  simp only [sub_mul, mul_add, mul_assoc, cancel, star_mul]
  noncomm_ring [hu]
  simp [cancel, ambientForm_apply, mul_add]

/-- The complete frame map preserves the base and changes the sphere coordinate. -/
def frameTotal (u : BaseUnitaryFrame E (Quaternion ℝ)) (z : Total E) : Total E :=
  (z.1, frameFiber u z)

theorem frameTotal_smooth (u : BaseUnitaryFrame E (Quaternion ℝ)) :
    ContMDiff (totalModel E) (totalModel E) ∞ (frameTotal u) :=
  contMDiff_fst.prodMk (frameFiber_smooth u)

theorem frameTotal_inv (u : BaseUnitaryFrame E (Quaternion ℝ)) (z : Total E) :
    frameTotal u.inv (frameTotal u z) = z := by
  refine Prod.ext ?_ ?_
  · rfl
  apply Subtype.ext
  change star (u.val z.1) * (u.val z.1 * (z.2 : Quaternion ℝ)) = (z.2 : Quaternion ℝ)
  rw [← mul_assoc, Unitary.star_mul_self_of_mem (u.mem_unitary z.1), one_mul]

theorem frameTotal_inv_rev (u : BaseUnitaryFrame E (Quaternion ℝ)) (z : Total E) :
    frameTotal u (frameTotal u.inv z) = z := by
  refine Prod.ext ?_ ?_
  · rfl
  apply Subtype.ext
  change u.val z.1 * (star (u.val z.1) * (z.2 : Quaternion ℝ)) = (z.2 : Quaternion ℝ)
  rw [← mul_assoc, Unitary.mul_star_self_of_mem (u.mem_unitary z.1), one_mul]

/-- A smooth frame is an actual diffeomorphism of the total manifold. -/
def frameDiffeomorph (u : BaseUnitaryFrame E (Quaternion ℝ)) :
    Total E ≃ₘ⟮(totalModel E), (totalModel E)⟯ Total E where
  toFun := frameTotal u
  invFun := frameTotal u.inv
  left_inv := frameTotal_inv u
  right_inv := frameTotal_inv_rev u
  contMDiff_toFun := frameTotal_smooth u
  contMDiff_invFun := frameTotal_smooth u.inv

theorem frameTotal_derivative (u : BaseUnitaryFrame E (Quaternion ℝ))
    (z : Total E) (v : TangentSpace (totalModel E) z) :
    mfderiv (totalModel E) (totalModel E) (frameTotal u) z v =
      (v.1, dFrameFiber u z.1 z.2 v) := by
  change mfderiv (totalModel E) (totalModel E) (fun z : Total E => (z.1, frameFiber u z)) z v = _
  erw [mfderiv_prodMk mdifferentiableAt_fst
    ((frameFiber_smooth u).mdifferentiable (by simp) z), mfderiv_fst]
  rfl

/-- Gauge covariance as an equality on the actual total tangent bundle. -/
theorem totalConnectionForm_frame (u : BaseUnitaryFrame E (Quaternion ℝ))
    (P : OpenBaseConnection E (Quaternion ℝ)) (p : TangentBundle (totalModel E) (Total E)) :
    totalConnectionForm (u.gauge P) (tangentMap (totalModel E) (totalModel E) (frameTotal u) p) =
      totalConnectionForm P p := by
  change connectionForm (u.gauge P) p.1.1 (frameFiber u p.1)
    (mfderiv (totalModel E) (totalModel E) (frameTotal u) p.1 p.2) =
      connectionForm P p.1.1 p.1.2 p.2
  rw [frameTotal_derivative]
  exact connectionForm_frame u P p.1.1 p.2.1 p.1.2 p.2.2

/-- Manifold horizontal curves remain horizontal after changing their frame. -/
theorem horizontal_frame (u : BaseUnitaryFrame E (Quaternion ℝ))
    {a b : ℝ} (P : OpenBaseConnection E (Quaternion ℝ)) (γ : BaseIntervalPath E a b)
    (g : ℝ → QuaternionSphere) (hab : a < b) (hg : IsHorizontal P γ g) :
    IsHorizontal (u.gauge P) γ (fun t => frameFiber u (γ.pos t, g t)) := by
  apply (horizontal_iff_ode _ _ _ hab).mpr
  exact u.horizontal_gauge P γ (hg.ode hab)

/-- The earlier rotating frame pulled back along two coordinates of a four-dimensional base. -/
def movingFourFrame : BaseUnitaryFrame NormedBaseExample.Base (Quaternion ℝ) where
  val := fun x => SmoothUnitaryFrame.rotating.val (x 0, x 1)
  mem_unitary := fun x => SmoothUnitaryFrame.rotating.mem_unitary (x 0, x 1)
  smooth := SmoothUnitaryFrame.rotating.smooth.comp (by fun_prop)

theorem movingFourFrame_derivative :
    fderiv ℝ movingFourFrame.val (0 : NormedBaseExample.Base) (Pi.single 0 1) = quatI := by
  let L : NormedBaseExample.Base →L[ℝ] ℝ × ℝ :=
    (ContinuousLinearMap.proj 0).prod (ContinuousLinearMap.proj 1)
  have hd := (SmoothUnitaryFrame.rotating.hasFDerivAt (0, 0)).comp
    (0 : NormedBaseExample.Base) L.hasFDerivAt
  change HasFDerivAt movingFourFrame.val _ _ at hd
  rw [hd.fderiv]
  simpa [L] using SmoothUnitaryFrame.rotating_fderiv_origin

theorem movingFourFrame_tangent :
    dInclude (frameFiber movingFourFrame (0, 1))
      (dFrameFiber movingFourFrame 0 1 (Pi.single 0 1, 0)) = quatI := by
  rw [dInclude_dFrameFiber, movingFourFrame_derivative]
  simp

example (z : QuaternionSphere) : ∃ g : ℝ → QuaternionSphere, g 0 = z ∧
    IsHorizontal (movingFourFrame.gauge fourCoordinateConnection) NormedBaseExample.path g :=
  exists_horizontal (movingFourFrame.gauge fourCoordinateConnection) _ zero_lt_one
    fourCoordinateConnection_contains z

#check BaseUnitaryFrame.gauge
#check frameDiffeomorph
#check totalConnectionForm_frame
assert_pure_kernel BaseUnitaryFrame.derivative_unitary
assert_pure_kernel BaseUnitaryFrame.gaugeForm_anti
assert_pure_kernel BaseUnitaryFrame.gaugeForm_smooth
assert_pure_kernel BaseUnitaryFrame.horizontal_gauge
assert_pure_kernel frameFiber_smooth
assert_pure_kernel dInclude_dFrameFiber
assert_pure_kernel connectionForm_frame
assert_pure_kernel frameDiffeomorph
assert_pure_kernel frameTotal_derivative
assert_pure_kernel totalConnectionForm_frame
assert_pure_kernel horizontal_frame
assert_pure_kernel movingFourFrame_derivative
assert_pure_kernel movingFourFrame_tangent
end QuaternionBase
end PhysProof.UnitaryBundleLift
