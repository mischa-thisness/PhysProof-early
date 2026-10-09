/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.QuaternionSphereCurve
import PhysProof.Geometry.FiberBundle.PlanarAtlasExamples

/-!
# The assembled quaternion lift is a manifold curve

For atlases presented by smooth frames of the concrete quaternion product
bundle, chartwise uniqueness identifies the assembled lift with the genuine
manifold solution. The conclusion includes seam and endpoint derivatives.
This does not install a manifold structure on arbitrary atlas fibre families.
-/
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
noncomputable section
open Set Metric
open scoped Manifold ContDiff

namespace PhysProof.UnitaryBundleLift.QuaternionSphere

/-- Changing exterior representatives preserves manifold horizontality on
the interval. -/
theorem IsHorizontal.congr {a b : ℝ} {P : SmoothPlanarConnection (Quaternion ℝ)}
    {γ : IntervalPath a b} {g k : ℝ → QuaternionSphere}
    (hg : IsHorizontal P γ g) (hab : a < b) (heq : EqOn k g (Icc a b)) :
    IsHorizontal P γ k := by
  intro t ht
  have hd := (hg.ode hab t ht).congr
    (fun r hr => congrArg Subtype.val (heq hr)) (congrArg Subtype.val (heq ht))
  have hk : HasDerivWithinAt (fun r => (k r : Quaternion ℝ))
      (-(P.baseForm (γ.pos t) (γ.vel t) * (k t : Quaternion ℝ))) (Icc a b) t := by
    simpa only [heq ht] using hd
  exact ⟨totalCurve_mdifferentiableWithinAt γ k ht hk.differentiableWithinAt,
    totalCurve_horizontal P γ k hab ht hk⟩

variable {ι : Type*} (P : SmoothPlanarConnection (Quaternion ℝ))
  (u : ι → SmoothUnitaryFrame (Quaternion ℝ))
  (U : ι → Set (ℝ × ℝ)) (hU : ∀ i, IsOpen (U i))
  {a b : ℝ} (γ : IntervalPath a b)

/-- A genuine manifold horizontal curve solves every framed chart ODE. -/
theorem IsHorizontal.in_atlas {g : ℝ → QuaternionSphere}
    (hg : IsHorizontal P γ g) (hab : a < b) :
    (PlanarTransportAtlas.ofFrames P u U hU).IsHorizontal γ
      (fun t => unitaryEquiv.symm (g t)) := by
  intro c d p
  have ho : (P.onDomain univ isOpen_univ).Horizontal γ (fun t => (g t : Quaternion ℝ)) :=
    hg.ode hab
  have hf := ((u p.chart).onDomains P univ (U p.chart) isOpen_univ (hU p.chart)).horizontal
    (γ.restrict p.subset) (fun _ _ => mem_univ _) p.contains (ho.restrict p.subset)
  refine ⟨fun t => (u p.chart).val (γ.pos t) * (g t : Quaternion ℝ), hf, ?_⟩
  intro t ht
  rfl

/-- The assembled sphere curve, represented on the real line by the identity
outside its prescribed interval. -/
def atlasCurve (q : (PlanarTransportAtlas.ofFrames P u U hU).Itinerary γ a b)
    (z : unitary (Quaternion ℝ)) (t : ℝ) : QuaternionSphere := by
  classical
  exact if ht : t ∈ Icc a b then
    unitaryEquiv ((PlanarTransportAtlas.ofFrames P u U hU).gluedLift γ q z ⟨t, ht⟩)
  else ⟨1, by simp⟩

@[simp] theorem atlasCurve_eq
    (q : (PlanarTransportAtlas.ofFrames P u U hU).Itinerary γ a b)
    (z : unitary (Quaternion ℝ)) {t : ℝ} (ht : t ∈ Icc a b) :
    atlasCurve P u U hU γ q z t =
      unitaryEquiv ((PlanarTransportAtlas.ofFrames P u U hU).gluedLift γ q z ⟨t, ht⟩) := by
  simp [atlasCurve, ht]

/-- The existing chart-assembled lift has the actual manifold derivative and
lies in the smooth connection form's kernel, even at seams and endpoints. -/
theorem atlasCurve_horizontal (hab : a < b)
    (q : (PlanarTransportAtlas.ofFrames P u U hU).Itinerary γ a b)
    (z : unitary (Quaternion ℝ)) : IsHorizontal P γ (atlasCurve P u U hU γ q z) := by
  obtain ⟨g, h0, hg⟩ := exists_horizontal P γ hab (unitaryEquiv z)
  have ha : (PlanarTransportAtlas.ofFrames P u U hU).IsHorizontal γ
      (fun t => unitaryEquiv.symm (g t)) := by
    intro c d p
    exact hg.in_atlas P u U hU γ hab p
  have heq := (PlanarTransportAtlas.ofFrames P u U hU).horizontal_unique γ q z
    (f := fun t => unitaryEquiv.symm (g t)) (@ha) (by
    change unitaryEquiv.symm (g a) = z
    rw [h0]
    exact unitaryEquiv.symm_apply_apply z)
  apply hg.congr hab
  intro t ht
  rw [atlasCurve_eq P u U hU γ q z ht, ← congrFun heq ⟨t, ht⟩]
  exact unitaryEquiv.apply_symm_apply (g t)

/-- The two-chart parabola with its nonconstant upper frame is an inhabited
instance; the seam may be chosen anywhere inside the proved overlap. -/
example (z : unitary (Quaternion ℝ)) :
    IsHorizontal SmoothPlanarConnection.linear PlanarAtlasExamples.path
      (atlasCurve SmoothPlanarConnection.linear PlanarAtlasExamples.frames
        PlanarAtlasExamples.domain PlanarAtlasExamples.domain_open PlanarAtlasExamples.path
        (PlanarAtlasExamples.itinerary (1 / 2) (by norm_num) (by norm_num)) z) :=
  atlasCurve_horizontal _ _ _ _ _ zero_lt_one _ z

#check atlasCurve_horizontal
assert_pure_kernel IsHorizontal.congr
assert_pure_kernel IsHorizontal.in_atlas
assert_pure_kernel atlasCurve_horizontal

end PhysProof.UnitaryBundleLift.QuaternionSphere
