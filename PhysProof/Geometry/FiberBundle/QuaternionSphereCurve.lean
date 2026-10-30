/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.QuaternionSphereSmooth
import PhysProof.Geometry.FiberBundle.OpenFrameChange

/-!
# Actual derivatives of interval curves on the quaternion sphere

Ambient differentiability of a sphere-valued curve gives manifold
differentiability, including one-sided endpoints. Identifying its velocity
with `mfderivWithin` needs a unique differential; a singleton is excluded.
-/
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
noncomputable section
open Set Metric
open scoped Manifold ContDiff RealInnerProductSpace

namespace PhysProof.UnitaryBundleLift.QuaternionSphere

/-- The stereographic chart transfers ambient differentiability to the sphere.
No smooth extension of the curve away from the set is assumed. -/
theorem mdifferentiableWithinAt_of_coe {g : ℝ → QuaternionSphere}
    {s : Set ℝ} {t : ℝ}
    (hg : DifferentiableWithinAt ℝ (fun r => (g r : Quaternion ℝ)) s t) :
    MDifferentiableWithinAt 𝓘(ℝ, ℝ) (𝓡 3) g s t := by
  rw [mdifferentiableWithinAt_iff_target]
  refine ⟨?_, ?_⟩
  · exact tendsto_subtype_rng.mpr hg.continuousWithinAt
  · let v := g t
    let U := (OrthonormalBasis.fromOrthogonalSpanSingleton (𝕜 := ℝ) 3
      (ne_zero_of_mem_unit_sphere (-v))).repr
    have hv : innerSL ℝ (-(v : Quaternion ℝ)) (v : Quaternion ℝ) ≠ 1 := by
      norm_num [norm_eq_of_mem_sphere v]
    have ho : IsOpen {q : Quaternion ℝ | innerSL ℝ (-(v : Quaternion ℝ)) q ≠ 1} :=
      isOpen_ne_fun (innerSL ℝ (-(v : Quaternion ℝ))).continuous continuous_const
    have hs := (contDiffOn_stereoToFun (v := -(v : Quaternion ℝ)) (n := 1)).contDiffAt
      (ho.mem_nhds hv)
    have h : DifferentiableAt ℝ U (stereoToFun (-(v : Quaternion ℝ)) (g t)) :=
      (U.contDiff.differentiable (show (1 : WithTop ℕ∞) ≠ 0 by norm_num)).differentiableAt
    have hc := (h.comp _ (hs.differentiableAt (by decide))).comp_differentiableWithinAt t hg
    convert hc.mdifferentiableWithinAt using 1 <;> rfl

/-- The inclusion of the actual manifold velocity is the proved ambient velocity. -/
theorem dInclude_mfderivWithin {g : ℝ → QuaternionSphere} {s : Set ℝ} {t : ℝ}
    {w : Quaternion ℝ}
    (hg : HasDerivWithinAt (fun r => (g r : Quaternion ℝ)) w s t)
    (hs : UniqueDiffWithinAt ℝ s t) :
    dInclude (g t) (mfderivWithin 𝓘(ℝ, ℝ) (𝓡 3) g s t 1) = w := by
  have hc : ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) 1
      ((↑) : QuaternionSphere → Quaternion ℝ) := contMDiff_coe_sphere
  have h := mfderiv_comp_mfderivWithin t (hc.mdifferentiable one_ne_zero (g t))
    (mdifferentiableWithinAt_of_coe hg.differentiableWithinAt) hs.uniqueMDiffWithinAt
  have heq := congrArg (fun L => L 1) h
  simp only [mfderivWithin_eq_fderivWithin] at heq
  change derivWithin (fun r => (g r : Quaternion ℝ)) s t =
    dInclude (g t) (mfderivWithin 𝓘(ℝ, ℝ) (𝓡 3) g s t 1) at heq
  rw [hg.derivWithin hs] at heq
  exact heq.symm

/-- A base path paired with a sphere-valued curve lives in the genuine product manifold. -/
def totalCurve {a b : ℝ} (γ : IntervalPath a b) (g : ℝ → QuaternionSphere) : ℝ → Total :=
  fun t => (γ.pos t, g t)

theorem totalCurve_mdifferentiableWithinAt {a b t : ℝ} (γ : IntervalPath a b)
    (g : ℝ → QuaternionSphere) (ht : t ∈ Icc a b)
    (hg : DifferentiableWithinAt ℝ (fun r => (g r : Quaternion ℝ)) (Icc a b) t) :
    MDifferentiableWithinAt 𝓘(ℝ, ℝ) totalModel (totalCurve γ g) (Icc a b) t :=
  (γ.deriv t ht).differentiableWithinAt.mdifferentiableWithinAt.prodMk
    (mdifferentiableWithinAt_of_coe hg)

theorem totalCurve_derivative {a b t : ℝ} (γ : IntervalPath a b)
    (g : ℝ → QuaternionSphere) (hab : a < b) (ht : t ∈ Icc a b)
    (w : Quaternion ℝ)
    (hg : HasDerivWithinAt (fun r => (g r : Quaternion ℝ)) w (Icc a b) t) :
    let v := mfderivWithin 𝓘(ℝ, ℝ) totalModel (totalCurve γ g) (Icc a b) t 1
    (v.1, dInclude (g t) v.2) = (γ.vel t, w) := by
  have hu := uniqueDiffOn_Icc hab t ht
  have h := mfderiv_comp_mfderivWithin t
    (totalInclude_smooth.mdifferentiable (by simp) (totalCurve γ g t))
    (totalCurve_mdifferentiableWithinAt γ g ht hg.differentiableWithinAt)
    hu.uniqueMDiffWithinAt
  have heq := congrArg (fun L => L 1) h
  simp only [mfderivWithin_eq_fderivWithin] at heq
  change derivWithin (totalInclude ∘ totalCurve γ g) (Icc a b) t =
    mfderiv totalModel 𝓘(ℝ, Ambient) totalInclude (totalCurve γ g t)
      (mfderivWithin 𝓘(ℝ, ℝ) totalModel (totalCurve γ g) (Icc a b) t 1) at heq
  have hd := (γ.deriv t ht).prodMk hg
  have hval : derivWithin (totalInclude ∘ totalCurve γ g) (Icc a b) t =
      (γ.vel t, w) := hd.derivWithin hu
  rw [hval] at heq
  exact (totalInclude_derivative _ _).symm.trans heq.symm

/-- The genuine product tangent of a horizontal ODE solution is in the
kernel of the smooth total-space connection form. -/
theorem totalCurve_horizontal {a b t : ℝ} (P : SmoothPlanarConnection (Quaternion ℝ))
    (γ : IntervalPath a b) (g : ℝ → QuaternionSphere) (hab : a < b)
    (ht : t ∈ Icc a b)
    (hg : HasDerivWithinAt (fun r => (g r : Quaternion ℝ))
      (-(P.baseForm (γ.pos t) (γ.vel t) * (g t : Quaternion ℝ))) (Icc a b) t) :
    totalConnectionForm P ⟨totalCurve γ g t,
      mfderivWithin 𝓘(ℝ, ℝ) totalModel (totalCurve γ g) (Icc a b) t 1⟩ = 0 := by
  have h := totalCurve_derivative γ g hab ht _ hg
  let v := mfderivWithin 𝓘(ℝ, ℝ) totalModel (totalCurve γ g) (Icc a b) t 1
  change P.form (γ.pos t) (g t : Quaternion ℝ) (v.1, dInclude (g t) v.2) = 0
  rw [h]
  exact (P.form_eq_zero_iff (γ.pos t) (γ.vel t) (unitaryEquiv.symm (g t)) _).mpr rfl

/-- A total representative for an interval-valued sphere curve. Only its
values on `s` are used in derivative statements; the exterior is constant. -/
def sphereExtend (s : Set ℝ) (g : ℝ → Quaternion ℝ)
    (hg : ∀ t ∈ s, g t ∈ sphere (0 : Quaternion ℝ) 1) (t : ℝ) : QuaternionSphere := by
  classical
  exact if ht : t ∈ s then ⟨g t, hg t ht⟩ else ⟨1, by simp⟩

@[simp] theorem coe_sphereExtend {s : Set ℝ} {g : ℝ → Quaternion ℝ}
    (hg : ∀ t ∈ s, g t ∈ sphere (0 : Quaternion ℝ) 1) {t : ℝ} (ht : t ∈ s) :
    (sphereExtend s g hg t : Quaternion ℝ) = g t := by
  simp [sphereExtend, ht]

theorem sphereExtend_derivative {s : Set ℝ} {g : ℝ → Quaternion ℝ}
    (hg : ∀ t ∈ s, g t ∈ sphere (0 : Quaternion ℝ) 1) {t : ℝ} (ht : t ∈ s)
    {w : Quaternion ℝ} (hd : HasDerivWithinAt g w s t) :
    HasDerivWithinAt (fun r => (sphereExtend s g hg r : Quaternion ℝ)) w s t := by
  exact hd.congr (fun r hr => coe_sphereExtend hg hr) (coe_sphereExtend hg ht)

/-- Horizontality stated using the actual manifold derivative of the total curve. -/
def IsHorizontal {a b : ℝ} (P : SmoothPlanarConnection (Quaternion ℝ))
    (γ : IntervalPath a b) (g : ℝ → QuaternionSphere) : Prop :=
  ∀ t ∈ Icc a b,
    MDifferentiableWithinAt 𝓘(ℝ, ℝ) totalModel (totalCurve γ g) (Icc a b) t ∧
    totalConnectionForm P ⟨totalCurve γ g t,
      mfderivWithin 𝓘(ℝ, ℝ) totalModel (totalCurve γ g) (Icc a b) t 1⟩ = 0

/-- The manifold kernel condition recovers the ODE; no velocity equation is
assumed as an extra premise of manifold horizontality. -/
theorem IsHorizontal.ode {a b : ℝ} {P : SmoothPlanarConnection (Quaternion ℝ)}
    {γ : IntervalPath a b} {g : ℝ → QuaternionSphere} (hg : IsHorizontal P γ g)
    (hab : a < b) :
    ∀ t ∈ Icc a b, HasDerivWithinAt (fun r => (g r : Quaternion ℝ))
      (-(P.baseForm (γ.pos t) (γ.vel t) * (g t : Quaternion ℝ))) (Icc a b) t := by
  intro t ht
  have hc : ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) 1
      ((↑) : QuaternionSphere → Quaternion ℝ) := contMDiff_coe_sphere
  have hd := ((hc.mdifferentiable one_ne_zero (g t)).comp_mdifferentiableWithinAt t
    (hg t ht).1.snd).differentiableWithinAt.hasDerivWithinAt
  have h := totalCurve_derivative γ g hab ht _ hd
  have hz := (hg t ht).2
  let v := mfderivWithin 𝓘(ℝ, ℝ) totalModel (totalCurve γ g) (Icc a b) t 1
  change P.form (γ.pos t) (g t : Quaternion ℝ) (v.1, dInclude (g t) v.2) = 0 at hz
  rw [h] at hz
  have hv := (P.form_eq_zero_iff (γ.pos t) (γ.vel t) (unitaryEquiv.symm (g t)) _).mp hz
  exact hd.congr_deriv hv

/-- Uniqueness is on the specified time interval, with no condition on exterior representatives. -/
theorem horizontal_unique {a b : ℝ} {P : SmoothPlanarConnection (Quaternion ℝ)}
    {γ : IntervalPath a b} {g k : ℝ → QuaternionSphere}
    (hab : a < b) (hg : IsHorizontal P γ g) (hk : IsHorizontal P γ k)
    (h0 : g a = k a) : EqOn g k (Icc a b) := by
  have h := (P.onDomain univ isOpen_univ).horizontal_unique γ (fun _ _ => mem_univ _)
    (hg.ode hab) (hk.ode hab) (congrArg Subtype.val h0)
  intro t ht
  exact Subtype.ext (h ht)

/-- Every initial sphere point has a horizontal manifold lift. Its derivative
and vanishing connection form are constructed from the existing ODE solver. -/
theorem exists_horizontal {a b : ℝ} (P : SmoothPlanarConnection (Quaternion ℝ))
    (γ : IntervalPath a b) (hab : a < b) (z : QuaternionSphere) :
    ∃ g : ℝ → QuaternionSphere, g a = z ∧ IsHorizontal P γ g := by
  obtain ⟨g, h0, hd, hu⟩ := (P.onDomain univ isOpen_univ).exists_horizontal
    γ hab.le (fun _ _ => mem_univ _) (unitaryEquiv.symm z)
  let hs : ∀ t ∈ Icc a b, g t ∈ sphere (0 : Quaternion ℝ) 1 :=
    fun t ht => (mem_unitary_iff (g t)).mp (hu t ht)
  let k := sphereExtend (Icc a b) g hs
  have hk (t : ℝ) (ht : t ∈ Icc a b) : HasDerivWithinAt (fun r => (k r : Quaternion ℝ))
      (-(P.baseForm (γ.pos t) (γ.vel t) * (k t : Quaternion ℝ))) (Icc a b) t := by
    simpa only [k, coe_sphereExtend hs ht, OpenPlanarConnection.along,
      SmoothPlanarConnection.onDomain] using sphereExtend_derivative hs ht (hd t ht)
  refine ⟨k, ?_, fun t ht => ⟨?_, ?_⟩⟩
  · apply Subtype.ext
    exact (coe_sphereExtend hs ⟨le_rfl, hab.le⟩).trans h0
  · exact totalCurve_mdifferentiableWithinAt γ k ht (hk t ht).differentiableWithinAt
  · exact totalCurve_horizontal P γ k hab ht (hk t ht)

example (z : QuaternionSphere) : ∃ g : ℝ → QuaternionSphere, g 0 = z ∧
    IsHorizontal SmoothPlanarConnection.linear
      (IntervalPath.ofC1Path (C1PathOn.parabola 1)) g :=
  exists_horizontal _ _ zero_lt_one z

/-- A singleton accepts a spurious nonzero velocity even for a constant curve.
This regression explains the strict interval inequality above. -/
theorem singleton_velocity_not_identified :
    HasDerivWithinAt (fun _ : ℝ => (1 : Quaternion ℝ)) quatI (Icc 0 0) 0 ∧
    derivWithin (fun _ : ℝ => (1 : Quaternion ℝ)) (Icc 0 0) 0 ≠ quatI := by
  constructor
  · rw [Icc_self]
    exact HasFDerivWithinAt.singleton
  · intro h
    have hi := congrArg (fun q : Quaternion ℝ => q.imI) h
    norm_num [quatI] at hi

#check mdifferentiableWithinAt_of_coe
#check totalCurve_derivative
#check exists_horizontal
#check horizontal_unique
assert_pure_kernel mdifferentiableWithinAt_of_coe
assert_pure_kernel dInclude_mfderivWithin
assert_pure_kernel totalCurve_derivative
assert_pure_kernel totalCurve_horizontal
assert_pure_kernel sphereExtend_derivative
assert_pure_kernel IsHorizontal.ode
assert_pure_kernel horizontal_unique
assert_pure_kernel exists_horizontal
assert_pure_kernel singleton_velocity_not_identified

end PhysProof.UnitaryBundleLift.QuaternionSphere
