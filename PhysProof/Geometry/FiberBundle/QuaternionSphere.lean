/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.SmoothPlanarConnection
import Mathlib.Geometry.Manifold.Instances.Sphere

/-!
# A concrete manifold for unitary quaternion fibres

The unit sphere in the quaternions is an inhabited nonabelian analytic Lie
group. Its inclusion differential has exactly the ambient tangent constraint
used by the planar connection form. This is a concrete model, not a migration
of the legacy principal-bundle interface.
-/
set_option autoImplicit false
noncomputable section
open Set Metric
open scoped Manifold ContDiff RealInnerProductSpace

namespace PhysProof.UnitaryBundleLift

abbrev QuaternionSphere := sphere (0 : Quaternion ℝ) 1

namespace QuaternionSphere

instance quaternionDimension : Fact (Module.finrank ℝ (Quaternion ℝ) = 3 + 1) :=
  ⟨Quaternion.finrank_eq_four⟩

theorem mem_unitary_iff (q : Quaternion ℝ) :
    q ∈ unitary (Quaternion ℝ) ↔ q ∈ sphere 0 1 := by
  constructor
  · intro h
    simpa only [mem_sphere_zero_iff_norm] using CStarRing.norm_of_mem_unitary h
  · intro h
    have hn : Quaternion.normSq q = 1 := by
      rw [Quaternion.normSq_eq_norm_mul_self, mem_sphere_zero_iff_norm.mp h, one_mul]
    rw [Unitary.mem_iff, Quaternion.star_mul_self, Quaternion.self_mul_star, hn]
    simp

/-- This identification preserves the actual quaternion and multiplication. -/
def unitaryEquiv : unitary (Quaternion ℝ) ≃* QuaternionSphere where
  toFun q := ⟨q, (mem_unitary_iff q).mp q.2⟩
  invFun q := ⟨q, (mem_unitary_iff q).mpr q.2⟩
  left_inv _ := rfl
  right_inv _ := rfl
  map_mul' _ _ := rfl

@[simp] theorem coe_unitaryEquiv (q : unitary (Quaternion ℝ)) :
    (unitaryEquiv q : Quaternion ℝ) = q := rfl

theorem coe_inv (q : QuaternionSphere) :
    ((q⁻¹ : QuaternionSphere) : Quaternion ℝ) = star (q : Quaternion ℝ) := by
  have h := (mem_unitary_iff (q : Quaternion ℝ)).mpr q.2
  exact inv_eq_of_mul_eq_one_right (Unitary.mul_star_self_of_mem h)

instance : LieGroup (𝓡 3) ω QuaternionSphere where
  contMDiff_mul := by
    apply ContMDiff.codRestrict_sphere
    have h : ContMDiff (𝓘(ℝ, Quaternion ℝ).prod 𝓘(ℝ, Quaternion ℝ))
        𝓘(ℝ, Quaternion ℝ) ω
        (fun z : Quaternion ℝ × Quaternion ℝ => z.1 * z.2) := by
      rw [contMDiff_iff]
      exact ⟨continuous_mul, fun _ _ => contDiff_mul.contDiffOn⟩
    exact h.comp (contMDiff_coe_sphere.prodMap contMDiff_coe_sphere)
  contMDiff_inv := by
    apply ContMDiff.codRestrict_sphere
    change ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) ω
      (fun q : QuaternionSphere => (q : Quaternion ℝ)⁻¹)
    have heq : (fun q : QuaternionSphere => (q : Quaternion ℝ)⁻¹) =
        (fun q : QuaternionSphere => star (q : Quaternion ℝ)) :=
      funext coe_inv
    rw [heq]
    exact (starL' ℝ : Quaternion ℝ ≃L[ℝ] Quaternion ℝ).contDiff.contMDiff.comp
      contMDiff_coe_sphere

theorem noncommutative : ∃ g h : QuaternionSphere, g * h ≠ h * g := by
  refine ⟨unitaryEquiv ⟨quatI, quatI_mem_unitary⟩,
    unitaryEquiv ⟨quatJ, quatJ_mem_unitary⟩, ?_⟩
  intro h
  exact quatI_not_commute_quatJ ((commute_iff_eq _ _).mpr (congrArg Subtype.val h))

/-- The differentiated unitary equation is precisely orthogonality to the radius. -/
theorem tangent_iff (g w : Quaternion ℝ) :
    SmoothPlanarConnection.IsUnitaryTangent g w ↔ inner ℝ g w = 0 := by
  have hsum : star w * g + star g * w = ((2 * inner ℝ g w : ℝ) : Quaternion ℝ) := by
    ext <;> simp [Quaternion.inner_def] <;> ring
  rw [SmoothPlanarConnection.IsUnitaryTangent, hsum]
  constructor
  · intro h
    have hr := congrArg (fun q : Quaternion ℝ => q.re) h
    change 2 * inner ℝ g w = 0 at hr
    linarith
  · intro h
    simp [h]

theorem tangent_range (g : QuaternionSphere) (w : Quaternion ℝ) :
    w ∈ (mfderiv (𝓡 3) 𝓘(ℝ, Quaternion ℝ)
      ((↑) : QuaternionSphere → Quaternion ℝ) g).range ↔
      SmoothPlanarConnection.IsUnitaryTangent (g : Quaternion ℝ) w := by
  rw [range_mfderiv_coe_sphere, tangent_iff]
  exact Submodule.mem_orthogonal_singleton_iff_inner_right
    (𝕜 := ℝ) (u := (g : Quaternion ℝ)) (v := w)

/-- Every ambient vector satisfying the unitary constraint comes from exactly
one genuine manifold tangent vector. -/
theorem existsUnique_tangent (g : QuaternionSphere) (w : Quaternion ℝ)
    (hw : SmoothPlanarConnection.IsUnitaryTangent (g : Quaternion ℝ) w) :
    ∃! v : TangentSpace (𝓡 3) g,
      mfderiv (𝓡 3) 𝓘(ℝ, Quaternion ℝ)
        ((↑) : QuaternionSphere → Quaternion ℝ) g v = w := by
  obtain ⟨v, hv⟩ := (tangent_range g w).mpr hw
  exact ⟨v, hv, fun u hu => mfderiv_coe_sphere_injective g (hu.trans hv.symm)⟩

/-- The previously proved horizontal ambient velocity has a unique actual
sphere tangent representative. -/
theorem horizontal_tangent (P : SmoothPlanarConnection (Quaternion ℝ))
    (x v : ℝ × ℝ) (g : QuaternionSphere) :
    ∃! w : TangentSpace (𝓡 3) g,
      mfderiv (𝓡 3) 𝓘(ℝ, Quaternion ℝ)
        ((↑) : QuaternionSphere → Quaternion ℝ) g w =
          -(P.baseForm x v * (g : Quaternion ℝ)) :=
  existsUnique_tangent g _ (P.horizontal_isUnitaryTangent x v g)

/-- The genuine differential of the sphere's ambient inclusion. -/
def dInclude (g : QuaternionSphere) : TangentSpace (𝓡 3) g →L[ℝ] Quaternion ℝ :=
  mfderiv (𝓡 3) 𝓘(ℝ, Quaternion ℝ) ((↑) : QuaternionSphere → Quaternion ℝ) g

/-- The planar form evaluated on the base tangent and the actual sphere tangent. -/
def connectionForm (P : SmoothPlanarConnection (Quaternion ℝ)) (x : ℝ × ℝ)
    (g : QuaternionSphere) : ((ℝ × ℝ) × TangentSpace (𝓡 3) g) →L[ℝ] Quaternion ℝ :=
  (P.form x g).comp
    ((ContinuousLinearMap.fst ℝ (ℝ × ℝ) (TangentSpace (𝓡 3) g)).prod
      ((dInclude g).comp (ContinuousLinearMap.snd ℝ (ℝ × ℝ) (TangentSpace (𝓡 3) g))))

@[simp] theorem connectionForm_apply (P : SmoothPlanarConnection (Quaternion ℝ))
    (x v : ℝ × ℝ) (g : QuaternionSphere) (w : TangentSpace (𝓡 3) g) :
    connectionForm P x g (v, w) = P.form x g (v, dInclude g w) := rfl

theorem connectionForm_anti (P : SmoothPlanarConnection (Quaternion ℝ))
    (x v : ℝ × ℝ) (g : QuaternionSphere) (w : TangentSpace (𝓡 3) g) :
    star (connectionForm P x g (v, w)) = -connectionForm P x g (v, w) := by
  apply P.form_anti
  exact (tangent_range g _).mp ⟨w, rfl⟩

/-- Horizontality for a fixed base tangent selects a unique sphere tangent. -/
theorem unique_horizontal (P : SmoothPlanarConnection (Quaternion ℝ))
    (x v : ℝ × ℝ) (g : QuaternionSphere) :
    ∃! w : TangentSpace (𝓡 3) g, connectionForm P x g (v, w) = 0 := by
  have heq (w : TangentSpace (𝓡 3) g) : connectionForm P x g (v, w) = 0 ↔
      dInclude g w = -(P.baseForm x v * (g : Quaternion ℝ)) :=
    P.form_eq_zero_iff x v (unitaryEquiv.symm g) (dInclude g w)
  simp only [heq]
  convert horizontal_tangent P x v g using 1 <;> rfl

/-- A skew quaternion generates a genuine vertical tangent and the connection
form recovers that generator on this tangent. -/
theorem vertical_tangent (P : SmoothPlanarConnection (Quaternion ℝ))
    (x : ℝ × ℝ) (g : QuaternionSphere) (ξ : Quaternion ℝ) (hξ : star ξ = -ξ) :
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
  exact P.form_vertical x (unitaryEquiv.symm g) ξ

example : QuaternionSphere := 1
example : IsManifold (𝓡 3) ω QuaternionSphere := inferInstance
example : LieGroup (𝓡 3) ω QuaternionSphere := inferInstance
example : ∃! w : TangentSpace (𝓡 3) (1 : QuaternionSphere),
    connectionForm SmoothPlanarConnection.linear (0, 1) 1 ((1, 0), w) = 0 :=
  unique_horizontal _ _ _ _
#check unitaryEquiv
#check tangent_range
#check connectionForm
assert_pure_kernel mem_unitary_iff
assert_pure_kernel noncommutative
assert_pure_kernel tangent_range
assert_pure_kernel horizontal_tangent
assert_pure_kernel connectionForm_anti
assert_pure_kernel unique_horizontal
assert_pure_kernel vertical_tangent

end QuaternionSphere
end PhysProof.UnitaryBundleLift
