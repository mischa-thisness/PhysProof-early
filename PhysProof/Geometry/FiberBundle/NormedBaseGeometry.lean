/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.NormedBaseFrame

/-!
# Group and connection laws on the normed-base quaternion bundle

Gauge changes compose and invert in their actual noncommutative order.
The total manifold has a smooth right action, a smooth division map, and
unique vertical tangents on which the connection recovers the generator.
-/
set_option autoImplicit false
noncomputable section
open Set
open scoped Manifold ContDiff

namespace PhysProof.UnitaryBundleLift
variable {E 𝔸 : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸]
  [StarModule ℝ 𝔸] [ContinuousStar 𝔸]
namespace BaseUnitaryFrame

/-- Successive frame changes retain their multiplication order. -/
def comp (v u : BaseUnitaryFrame E 𝔸) : BaseUnitaryFrame E 𝔸 where
  val := fun x => v.val x * u.val x
  mem_unitary := fun x => (unitary 𝔸).mul_mem (v.mem_unitary x) (u.mem_unitary x)
  smooth := v.smooth.mul u.smooth

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
theorem comp_fderiv (v u : BaseUnitaryFrame E 𝔸) (x a : E) :
    fderiv ℝ (v.comp u).val x a =
      fderiv ℝ v.val x a * u.val x + v.val x * fderiv ℝ u.val x a := by
  have h := congrArg (fun L : E →L[ℝ] 𝔸 => L a)
    ((v.hasFDerivAt x).mul' (u.hasFDerivAt x)).fderiv
  simpa [comp, Pi.mul_def, add_comm] using h

/-- Connection transformation composes in the same order as the coordinates. -/
theorem gauge_comp_form (v u : BaseUnitaryFrame E 𝔸) (P : OpenBaseConnection E 𝔸)
    (x a : E) :
    ((v.comp u).gauge P).form x a = (v.gauge (u.gauge P)).form x a := by
  change (v.comp u).gaugeForm P x a = v.gaugeForm (u.gauge P) x a
  rw [gaugeForm_apply, gaugeForm_apply, comp_fderiv]
  change ((v.val x * u.val x) * P.form x a -
    (fderiv ℝ v.val x a * u.val x + v.val x * fderiv ℝ u.val x a)) *
      star (v.val x * u.val x) =
      (v.val x * u.gaugeForm P x a - fderiv ℝ v.val x a) * star (v.val x)
  rw [gaugeForm_apply]
  have cancel (b : 𝔸) : u.val x * (star (u.val x) * b) = b := by
    rw [← mul_assoc, Unitary.mul_star_self_of_mem (u.mem_unitary x), one_mul]
  simp only [star_mul, sub_mul, add_mul, mul_sub, mul_assoc, cancel]
  noncomm_ring

/-- Inverting the frame restores the original coefficients. -/
theorem gauge_inv_form (u : BaseUnitaryFrame E 𝔸) (P : OpenBaseConnection E 𝔸)
    (x a : E) : (u.inv.gauge (u.gauge P)).form x a = P.form x a := by
  rw [← gauge_comp_form]
  change (u.inv.comp u).gaugeForm P x a = _
  rw [gaugeForm_apply]
  have hconst : (u.inv.comp u).val = fun _ => (1 : 𝔸) :=
    funext fun y => Unitary.star_mul_self_of_mem (u.mem_unitary y)
  rw [hconst]
  simp

/-- Coordinate horizontality is equivalent in the two frames. -/
theorem horizontal_gauge_iff (u : BaseUnitaryFrame E 𝔸) (P : OpenBaseConnection E 𝔸)
    {a b : ℝ} (γ : BaseIntervalPath E a b) (g : ℝ → 𝔸) :
    (u.gauge P).Horizontal γ (fun t => u.val (γ.pos t) * g t) ↔ P.Horizontal γ g := by
  constructor
  · intro h
    have hb := u.inv.horizontal_gauge (u.gauge P) γ h
    have hfun : (fun t => u.inv.val (γ.pos t) * (u.val (γ.pos t) * g t)) = g := by
      funext t
      change star (u.val (γ.pos t)) * (u.val (γ.pos t) * g t) = g t
      rw [← mul_assoc, Unitary.star_mul_self_of_mem (u.mem_unitary _), one_mul]
    rw [hfun] at hb
    intro t ht
    simpa only [OpenBaseConnection.along, gauge_inv_form] using hb t ht
  · exact u.horizontal_gauge P γ

end BaseUnitaryFrame
namespace QuaternionBase
open QuaternionSphere (dInclude dRight dInclude_dRight existsUnique_tangent mem_unitary_iff)

/-- The connection recovers the actual vertical tangent's Lie-algebra generator. -/
theorem vertical_tangent (P : OpenBaseConnection E (Quaternion ℝ))
    (x : E) (g : QuaternionSphere) (ξ : Quaternion ℝ) (hξ : star ξ = -ξ) :
    ∃! w : TangentSpace (𝓡 3) g,
      dInclude g w = (g : Quaternion ℝ) * ξ ∧ connectionForm P x g (0, w) = ξ := by
  have hg := (mem_unitary_iff (g : Quaternion ℝ)).mpr g.2
  have ht : SmoothPlanarConnection.IsUnitaryTangent (g : Quaternion ℝ)
      ((g : Quaternion ℝ) * ξ) := by
    simp only [SmoothPlanarConnection.IsUnitaryTangent, star_mul, hξ, neg_mul,
      mul_assoc, Unitary.star_mul_self_of_mem hg, mul_one]
    rw [← mul_assoc, Unitary.star_mul_self_of_mem hg, one_mul, neg_add_cancel]
  obtain ⟨w, hw, hu⟩ := existsUnique_tangent g _ ht
  refine ⟨w, ⟨hw, ?_⟩, fun u h => hu u h.1⟩
  rw [connectionForm_apply, show dInclude g w = (g : Quaternion ℝ) * ξ from hw]
  simp [ambientForm_apply, ← mul_assoc, Unitary.star_mul_self_of_mem hg]

/-- Equivariance uses the actual right-action differential on the sphere. -/
theorem connectionForm_right_equivariant (P : OpenBaseConnection E (Quaternion ℝ))
    (x v : E) (g k : QuaternionSphere) (w : TangentSpace (𝓡 3) g) :
    connectionForm P x (g * k) (v, dRight g k w) =
      star (k : Quaternion ℝ) * connectionForm P x g (v, w) * (k : Quaternion ℝ) := by
  rw [connectionForm_apply, dInclude_dRight, connectionForm_apply]
  simp only [ambientForm_apply]
  change star ((g : Quaternion ℝ) * (k : Quaternion ℝ)) *
    (P.form x v * ((g : Quaternion ℝ) * k) + dInclude g w * k) = _
  simp only [star_mul]
  noncomm_ring

/-- The right group action on the actual total space. -/
def rightAction (p : (Total E) × QuaternionSphere) : (Total E) := (p.1.1, p.1.2 * p.2)

theorem rightAction_smooth :
    ContMDiff ((totalModel E).prod (𝓡 3)) (totalModel E) ∞ (rightAction (E := E)) :=
  contMDiff_fst.fst.prodMk (contMDiff_fst.snd.mul contMDiff_snd)

omit [NormedAddCommGroup E] [NormedSpace ℝ E] in
@[simp] theorem rightAction_one (z : (Total E)) : rightAction (z, 1) = z := by
  simp [rightAction]

omit [NormedAddCommGroup E] [NormedSpace ℝ E] in
theorem rightAction_mul (z : (Total E)) (g h : QuaternionSphere) :
    rightAction (rightAction (z, g), h) = rightAction (z, g * h) := by
  simp [rightAction, mul_assoc]

def rightTranslate (g : QuaternionSphere) (z : (Total E)) : (Total E) := rightAction (z, g)

theorem rightTranslate_derivative (g : QuaternionSphere) (z : (Total E))
    (v : TangentSpace (totalModel E) z) :
    mfderiv (totalModel E) (totalModel E) (rightTranslate g) z v =
      (v.1, dRight z.2 g v.2) := by
  have hr : ContMDiff (𝓡 3) (𝓡 3) 1 (fun q : QuaternionSphere => q * g) :=
    contMDiff_id.mul contMDiff_const
  change mfderiv (totalModel E) (totalModel E)
    (Prod.map id (fun q : QuaternionSphere => q * g)) z v = _
  rw [mfderiv_prodMap mdifferentiableAt_id (hr.mdifferentiable one_ne_zero z.2), mfderiv_id]
  rfl

/-- Right equivariance of the connection evaluated on the genuine total tangent map. -/
theorem totalConnectionForm_right (P : OpenBaseConnection E (Quaternion ℝ))
    (g : QuaternionSphere) (p : TangentBundle (totalModel E) (Total E)) :
    totalConnectionForm P (tangentMap (totalModel E) (totalModel E) (rightTranslate g) p) =
      star (g : Quaternion ℝ) * totalConnectionForm P p * (g : Quaternion ℝ) := by
  change connectionForm P p.1.1 (p.1.2 * g)
    (mfderiv (totalModel E) (totalModel E) (rightTranslate g) p.1 p.2) = _
  rw [rightTranslate_derivative]
  exact connectionForm_right_equivariant P p.1.1 p.2.1 p.1.2 g p.2.2

omit [NormedAddCommGroup E] [NormedSpace ℝ E] in
/-- Every two points over the same base are related by exactly one group element. -/
theorem rightAction_torsor (p q : (Total E)) (hx : p.1 = q.1) :
    ∃! g : QuaternionSphere, rightAction (p, g) = q := by
  refine ⟨p.2⁻¹ * q.2, ?_, ?_⟩
  · exact Prod.ext hx (by simp [rightAction])
  · intro g hg
    have h := congrArg Prod.snd hg
    change p.2 * g = q.2 at h
    exact (eq_inv_mul_iff_mul_eq).mpr h

/-- Division is defined smoothly on all pairs, hence also on the fibre product. -/
def division (p : (Total E) × (Total E)) : QuaternionSphere := p.1.2⁻¹ * p.2.2

theorem division_smooth :
    ContMDiff ((totalModel E).prod (totalModel E)) (𝓡 3) ∞ (division (E := E)) :=
  contMDiff_fst.snd.inv.mul contMDiff_snd.snd

/-- The left frame maps respect the right action, with noncommutative order intact. -/
theorem frameTotal_rightAction (u : BaseUnitaryFrame E (Quaternion ℝ))
    (z : (Total E)) (g : QuaternionSphere) :
    frameTotal u (rightAction (z, g)) = rightAction (frameTotal u z, g) := by
  refine Prod.ext ?_ ?_
  · rfl
  apply Subtype.ext
  exact (mul_assoc _ _ _).symm

/-- The genuine manifold condition is equivalent after an actual frame change. -/
theorem horizontal_frame_iff (u : BaseUnitaryFrame E (Quaternion ℝ))
    {a b : ℝ} (P : OpenBaseConnection E (Quaternion ℝ)) (γ : BaseIntervalPath E a b)
    (g : ℝ → QuaternionSphere) (hab : a < b) :
    IsHorizontal (u.gauge P) γ (fun t => frameFiber u (γ.pos t, g t)) ↔
      IsHorizontal P γ g := by
  rw [horizontal_iff_ode _ _ _ hab, horizontal_iff_ode _ _ _ hab]
  exact u.horizontal_gauge_iff P γ (fun t => (g t : Quaternion ℝ))

example (p q : Total NormedBaseExample.Base) (h : p.1 = q.1) :
    ∃! g : QuaternionSphere, rightAction (p, g) = q := rightAction_torsor p q h

example : ∃! w : TangentSpace (𝓡 3) (1 : QuaternionSphere),
    dInclude 1 w = (1 : Quaternion ℝ) * quatI ∧
      connectionForm fourCoordinateConnection 0 1 (0, w) = quatI :=
  vertical_tangent _ _ _ _ star_quatI

#check rightAction_torsor
#check horizontal_frame_iff
assert_pure_kernel BaseUnitaryFrame.comp_fderiv
assert_pure_kernel BaseUnitaryFrame.gauge_comp_form
assert_pure_kernel BaseUnitaryFrame.gauge_inv_form
assert_pure_kernel BaseUnitaryFrame.horizontal_gauge_iff
assert_pure_kernel vertical_tangent
assert_pure_kernel connectionForm_right_equivariant
assert_pure_kernel rightAction_smooth
assert_pure_kernel rightAction_one
assert_pure_kernel rightAction_mul
assert_pure_kernel rightTranslate_derivative
assert_pure_kernel totalConnectionForm_right
assert_pure_kernel rightAction_torsor
assert_pure_kernel division_smooth
assert_pure_kernel frameTotal_rightAction
assert_pure_kernel horizontal_frame_iff
end QuaternionBase
end PhysProof.UnitaryBundleLift
