/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.OpenPlanarTransport

/-!
# Smooth changes of frame on overlaps

The connection law is required only on the intersection of chart domains.
Its derivative is the actual Fréchet derivative of a smooth local frame.
The ODE product rule proves covariance, and uniqueness identifies the
independently selected transports. No global frame extension is required.
-/
set_option autoImplicit false
noncomputable section
open Set
namespace PhysProof.UnitaryBundleLift
variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- A left coordinate change compatible with the two local connection forms.
This is local geometric input; covariance of solved lifts is proved below. -/
structure OpenFrameChange (P Q : OpenPlanarConnection 𝔸) where
  val : (ℝ × ℝ) → 𝔸
  smooth : ContDiffOn ℝ ⊤ val (P.domain ∩ Q.domain)
  mem_unitary : ∀ x ∈ P.domain ∩ Q.domain, val x ∈ unitary 𝔸
  law : ∀ x ∈ P.domain ∩ Q.domain, ∀ v,
    Q.form x v = (val x * P.form x v - fderiv ℝ val x v) * star (val x)

namespace OpenFrameChange
variable {P Q : OpenPlanarConnection 𝔸} {a b : ℝ}

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Openness turns local smoothness into an actual ambient derivative. -/
theorem hasFDerivAt (u : OpenFrameChange P Q) {x : ℝ × ℝ}
    (hx : x ∈ P.domain ∩ Q.domain) : HasFDerivAt u.val (fderiv ℝ u.val x) x :=
  ((u.smooth.differentiableOn (by simp)).differentiableAt
    ((P.isOpen_domain.inter Q.isOpen_domain).mem_nhds hx)).hasFDerivAt

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- Actual differentiation of the changing coordinates preserves horizontality. -/
theorem horizontal (u : OpenFrameChange P Q) (γ : IntervalPath a b)
    (hP : P.Contains γ) (hQ : Q.Contains γ) {g : ℝ → 𝔸}
    (hg : P.Horizontal γ g) : Q.Horizontal γ (fun t => u.val (γ.pos t) * g t) := by
  intro t ht
  have hx : γ.pos t ∈ P.domain ∩ Q.domain := ⟨hP ht, hQ ht⟩
  have hd := ((u.hasFDerivAt hx).comp_hasDerivWithinAt t (γ.deriv t ht)).mul (hg t ht)
  have cancel (w : 𝔸) : star (u.val (γ.pos t)) * (u.val (γ.pos t) * w) = w := by
    rw [← mul_assoc, Unitary.star_mul_self_of_mem (u.mem_unitary _ hx), one_mul]
  convert hd using 1
  · rfl
  · change -(Q.form (γ.pos t) (γ.vel t) * (u.val (γ.pos t) * g t)) = _
    rw [u.law _ hx]
    simp only [sub_mul, mul_assoc, cancel, OpenPlanarConnection.along, Function.comp_apply]
    noncomm_ring

/-- The new initial fibre coordinate represents the same point in the other frame. -/
def start (u : OpenFrameChange P Q) (γ : IntervalPath a b) (hab : a ≤ b)
    (hP : P.Contains γ) (hQ : Q.Contains γ) (z : unitary 𝔸) : unitary 𝔸 :=
  ⟨u.val (γ.pos a) * z, (unitary 𝔸).mul_mem
    (u.mem_unitary _ ⟨hP ⟨le_rfl, hab⟩, hQ ⟨le_rfl, hab⟩⟩) z.2⟩

/-- Endpoint covariance compares separately solved ODEs, with the required
initial coordinate change and with multiplication in the original order. -/
theorem transport [CompleteSpace 𝔸] (u : OpenFrameChange P Q) (γ : IntervalPath a b)
    (hab : a ≤ b) (hP : P.Contains γ) (hQ : Q.Contains γ) (z : unitary 𝔸) :
    (Q.transport γ hab hQ (u.start γ hab hP hQ z) : 𝔸) =
      u.val (γ.pos b) * (P.transport γ hab hP z : 𝔸) := by
  exact Q.transport_eq γ hab hQ _
    (u.horizontal γ hP hQ (P.lift_spec γ hab hP z).2.1)
    (by rw [(P.lift_spec γ hab hP z).1]; rfl)

#check horizontal
#check transport
assert_pure_kernel horizontal
assert_pure_kernel transport
end OpenFrameChange

namespace SmoothPlanarConnection
/-- The previously proved globally smooth connection restricts to any open domain. -/
def onDomain (P : SmoothPlanarConnection 𝔸) (U : Set (ℝ × ℝ)) (hU : IsOpen U) :
    OpenPlanarConnection 𝔸 where
  domain := U
  isOpen_domain := hU
  form := P.baseForm
  smooth := by
    have h₁ := (ContinuousLinearMap.smulRightL ℝ (ℝ × ℝ) 𝔸
      (ContinuousLinearMap.fst ℝ ℝ ℝ)).contDiff.comp P.smooth₁
    have h₂ := (ContinuousLinearMap.smulRightL ℝ (ℝ × ℝ) 𝔸
      (ContinuousLinearMap.snd ℝ ℝ ℝ)).contDiff.comp P.smooth₂
    exact (h₁.add h₂).contDiffOn
  anti := fun x _ v => P.baseForm_anti x v
end SmoothPlanarConnection

namespace SmoothUnitaryFrame
/-- Global smooth-frame covariance supplies an inhabited local compatibility law. -/
def onDomains (u : SmoothUnitaryFrame 𝔸) (P : SmoothPlanarConnection 𝔸)
    (U V : Set (ℝ × ℝ)) (hU : IsOpen U) (hV : IsOpen V) :
    OpenFrameChange (P.onDomain U hU) ((u.gauge P).onDomain V hV) where
  val := u.val
  smooth := u.smooth.contDiffOn
  mem_unitary := fun x _ => u.mem_unitary x
  law := fun x _ v => by
    change (u.gauge P).baseForm x v = _
    rw [u.gauge_baseForm, gaugeForm_apply]
    rfl
end SmoothUnitaryFrame

assert_pure_kernel SmoothPlanarConnection.onDomain
assert_pure_kernel SmoothUnitaryFrame.onDomains
end PhysProof.UnitaryBundleLift
