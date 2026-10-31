/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.NormedBaseTransport
import PhysProof.Geometry.FiberBundle.QuaternionSphereCurve

/-!
# Actual quaternion-bundle tangents over a real normed base

A locally smooth one-form gives a connection on the genuine product manifold
`E × S³`. Manifold horizontality recovers the coordinate ODE, so the existing
solver constructs horizontal curves from every initial sphere point. This is
an open coordinate domain, not an arbitrary manifold atlas or a legacy migration.
-/
set_option autoImplicit false
noncomputable section
open Set Metric
open scoped Manifold ContDiff

namespace PhysProof.UnitaryBundleLift.QuaternionBase
open QuaternionSphere (dInclude unitaryEquiv mem_unitary_iff existsUnique_tangent
  tangent_range mdifferentiableWithinAt_of_coe sphereExtend coe_sphereExtend
  sphereExtend_derivative)

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

abbrev Total (E : Type*) := E × QuaternionSphere
abbrev Ambient (E : Type*) := E × Quaternion ℝ
abbrev totalModel (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] :=
  (𝓘(ℝ, E)).prod (𝓡 3)
abbrev ambientModel (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] :=
  (𝓘(ℝ, E)).prod 𝓘(ℝ, Quaternion ℝ)

/-- The ambient connection form is continuous linear in the total vector. -/
def ambientForm (P : OpenBaseConnection E (Quaternion ℝ)) (x : E) (g : Quaternion ℝ) :
    (E × Quaternion ℝ) →L[ℝ] Quaternion ℝ :=
  (ContinuousLinearMap.mul ℝ (Quaternion ℝ) (star g)).comp
    (((ContinuousLinearMap.mul ℝ (Quaternion ℝ)).flip g).comp
      ((P.form x).comp (ContinuousLinearMap.fst ℝ E (Quaternion ℝ))) +
        ContinuousLinearMap.snd ℝ E (Quaternion ℝ))

@[simp] theorem ambientForm_apply (P : OpenBaseConnection E (Quaternion ℝ))
    (x v : E) (g w : Quaternion ℝ) :
    ambientForm P x g (v, w) = star g * (P.form x v * g + w) := rfl

theorem ambientForm_eq_zero_iff (P : OpenBaseConnection E (Quaternion ℝ))
    (x v : E) (g : QuaternionSphere) (w : Quaternion ℝ) :
    ambientForm P x g (v, w) = 0 ↔ w = -(P.form x v * (g : Quaternion ℝ)) := by
  have hu := (mem_unitary_iff (g : Quaternion ℝ)).mpr g.2
  constructor
  · intro h
    have h' := congrArg (fun q : Quaternion ℝ => (g : Quaternion ℝ) * q) h
    simp only [ambientForm_apply, ← mul_assoc, Unitary.mul_star_self_of_mem hu,
      one_mul, mul_zero] at h'
    exact eq_neg_of_add_eq_zero_right h'
  · intro h
    simp [h]

/-- Restrict the ambient form through the actual inclusion differential. -/
def connectionForm (P : OpenBaseConnection E (Quaternion ℝ)) (x : E)
    (g : QuaternionSphere) : (E × TangentSpace (𝓡 3) g) →L[ℝ] Quaternion ℝ :=
  (ambientForm P x g).comp
    ((ContinuousLinearMap.fst ℝ E (TangentSpace (𝓡 3) g)).prod
      ((dInclude g).comp (ContinuousLinearMap.snd ℝ E (TangentSpace (𝓡 3) g))))

@[simp] theorem connectionForm_apply (P : OpenBaseConnection E (Quaternion ℝ))
    (x v : E) (g : QuaternionSphere) (w : TangentSpace (𝓡 3) g) :
    connectionForm P x g (v, w) = ambientForm P x g (v, dInclude g w) := rfl

theorem connectionForm_anti (P : OpenBaseConnection E (Quaternion ℝ))
    (x v : E) (hx : x ∈ P.domain) (g : QuaternionSphere)
    (w : TangentSpace (𝓡 3) g) :
    star (connectionForm P x g (v, w)) = -connectionForm P x g (v, w) := by
  have hw := (tangent_range g _).mp ⟨w, rfl⟩
  have hw' : star (dInclude g w) * g = -(star (g : Quaternion ℝ) * dInclude g w) :=
    eq_neg_of_add_eq_zero_left hw
  simp only [connectionForm_apply, ambientForm_apply, star_mul, star_add,
    star_star, P.anti x hx v]
  noncomm_ring [hw']

/-- A base velocity selects exactly one horizontal sphere tangent. -/
theorem unique_horizontal (P : OpenBaseConnection E (Quaternion ℝ))
    (x v : E) (hx : x ∈ P.domain) (g : QuaternionSphere) :
    ∃! w : TangentSpace (𝓡 3) g, connectionForm P x g (v, w) = 0 := by
  have ht : SmoothPlanarConnection.IsUnitaryTangent (g : Quaternion ℝ)
      (-(P.form x v * (g : Quaternion ℝ))) := by
    simp only [SmoothPlanarConnection.IsUnitaryTangent, star_neg, star_mul, P.anti x hx v]
    noncomm_ring
  have h := existsUnique_tangent g _ ht
  simp only [connectionForm_apply, ambientForm_eq_zero_iff]
  convert h using 1 <;> rfl

def totalInclude : Total E → Ambient E := Prod.map id ((↑) : QuaternionSphere → Quaternion ℝ)

theorem totalInclude_smooth :
    ContMDiff (totalModel E) 𝓘(ℝ, Ambient E) ∞ (totalInclude (E := E)) := by
  have hc : ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) ∞
      ((↑) : QuaternionSphere → Quaternion ℝ) := contMDiff_coe_sphere
  have h : ContMDiff (totalModel E) (ambientModel E) ∞ (totalInclude (E := E)) :=
    contMDiff_id.prodMap hc
  rw [ambientModel, ← modelWithCornersSelf_prod, chartedSpaceSelf_prod] at h
  exact h

theorem totalInclude_derivative (z : Total E) (v : TangentSpace (totalModel E) z) :
    mfderiv (totalModel E) 𝓘(ℝ, Ambient E) totalInclude z v =
      (v.1, dInclude z.2 v.2) := by
  have hc : ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) 1
      ((↑) : QuaternionSphere → Quaternion ℝ) := contMDiff_coe_sphere
  have h : mfderiv (totalModel E) (ambientModel E) totalInclude z v =
      (v.1, dInclude z.2 v.2) := by
    rw [totalInclude, mfderiv_prodMap mdifferentiableAt_id
      (hc.mdifferentiable one_ne_zero z.2), mfderiv_id]
    rfl
  rw [ambientModel, ← modelWithCornersSelf_prod, chartedSpaceSelf_prod] at h
  exact h

/-- Smooth evaluation on the actual tangent bundle over the open base domain. -/
def totalConnectionForm (P : OpenBaseConnection E (Quaternion ℝ))
    (p : TangentBundle (totalModel E) (Total E)) : Quaternion ℝ :=
  connectionForm P p.1.1 p.1.2 p.2

theorem ambientForm_smooth (P : OpenBaseConnection E (Quaternion ℝ)) :
    ContDiffOn ℝ ⊤ (fun z : Ambient E × Ambient E => ambientForm P z.1.1 z.1.2 z.2)
      {z | z.1.1 ∈ P.domain} := by
  have hbase : ContDiffOn ℝ ⊤ (fun z : Ambient E × Ambient E => P.form z.1.1)
      {z | z.1.1 ∈ P.domain} :=
    P.smooth.comp (contDiff_fst.fst.contDiffOn) (fun _ h => h)
  change ContDiffOn ℝ ⊤ (fun z : Ambient E × Ambient E =>
    star z.1.2 * (P.form z.1.1 z.2.1 * z.1.2 + z.2.2)) _
  exact ((starL' ℝ : Quaternion ℝ ≃L[ℝ] Quaternion ℝ).contDiff.comp
    contDiff_fst.snd).contDiffOn.mul
      (((hbase.clm_apply contDiff_snd.fst.contDiffOn).mul contDiff_fst.snd.contDiffOn).add
        contDiff_snd.snd.contDiffOn)

theorem totalConnectionForm_smooth (P : OpenBaseConnection E (Quaternion ℝ)) :
    ContMDiffOn (totalModel E).tangent 𝓘(ℝ, Quaternion ℝ) ∞ (totalConnectionForm P)
      {p | p.1.1 ∈ P.domain} := by
  let embedding : TangentBundle (totalModel E) (Total E) → Ambient E × Ambient E := fun p =>
    (totalInclude p.1, mfderiv (totalModel E) 𝓘(ℝ, Ambient E) totalInclude p.1 p.2)
  have he : ContMDiff (totalModel E).tangent 𝓘(ℝ, Ambient E × Ambient E) ∞ embedding := by
    have h := (contMDiff_tangentBundleModelSpaceHomeomorph (I := 𝓘(ℝ, Ambient E))
      (n := (∞ : WithTop ℕ∞))).comp
        (totalInclude_smooth.contMDiff_tangentMap (by simp))
    rw [← modelWithCornersSelf_prod] at h
    exact h
  have hform := ((ambientForm_smooth P).contMDiffOn.of_le
    (show (∞ : WithTop ℕ∞) ≤ ⊤ from le_top)).comp he.contMDiffOn
      (show MapsTo embedding {p | p.1.1 ∈ P.domain} {z | z.1.1 ∈ P.domain} from fun _ h => h)
  have heq : (fun p : TangentBundle (totalModel E) (Total E) =>
      ambientForm P (embedding p).1.1 (embedding p).1.2 (embedding p).2) =
        totalConnectionForm P := by
    funext p
    change ambientForm P p.1.1 (p.1.2 : Quaternion ℝ)
      (mfderiv (totalModel E) 𝓘(ℝ, Ambient E) totalInclude p.1 p.2) = _
    rw [totalInclude_derivative]
    rfl
  exact heq ▸ hform

/-- A base path paired with a sphere-valued curve lives in the genuine product manifold. -/
def totalCurve {a b : ℝ} (γ : BaseIntervalPath E a b) (g : ℝ → QuaternionSphere) : ℝ → Total E :=
  fun t => (γ.pos t, g t)

theorem totalCurve_mdifferentiableWithinAt {a b t : ℝ} (γ : BaseIntervalPath E a b)
    (g : ℝ → QuaternionSphere) (ht : t ∈ Icc a b)
    (hg : DifferentiableWithinAt ℝ (fun r => (g r : Quaternion ℝ)) (Icc a b) t) :
    MDifferentiableWithinAt 𝓘(ℝ, ℝ) (totalModel E) (totalCurve γ g) (Icc a b) t :=
  (γ.deriv t ht).differentiableWithinAt.mdifferentiableWithinAt.prodMk
    (mdifferentiableWithinAt_of_coe hg)

theorem totalCurve_derivative {a b t : ℝ} (γ : BaseIntervalPath E a b)
    (g : ℝ → QuaternionSphere) (hab : a < b) (ht : t ∈ Icc a b)
    (w : Quaternion ℝ)
    (hg : HasDerivWithinAt (fun r => (g r : Quaternion ℝ)) w (Icc a b) t) :
    let v := mfderivWithin 𝓘(ℝ, ℝ) (totalModel E) (totalCurve γ g) (Icc a b) t 1
    (v.1, dInclude (g t) v.2) = (γ.vel t, w) := by
  have hu := uniqueDiffOn_Icc hab t ht
  have h := mfderiv_comp_mfderivWithin t
    (totalInclude_smooth.mdifferentiable (by simp) (totalCurve γ g t))
    (totalCurve_mdifferentiableWithinAt γ g ht hg.differentiableWithinAt)
    hu.uniqueMDiffWithinAt
  have heq := congrArg (fun L => L 1) h
  simp only [mfderivWithin_eq_fderivWithin] at heq
  change derivWithin (totalInclude ∘ totalCurve γ g) (Icc a b) t =
    mfderiv (totalModel E) 𝓘(ℝ, Ambient E) totalInclude (totalCurve γ g t)
      (mfderivWithin 𝓘(ℝ, ℝ) (totalModel E) (totalCurve γ g) (Icc a b) t 1) at heq
  have hd := (γ.deriv t ht).prodMk hg
  have hval : derivWithin (totalInclude ∘ totalCurve γ g) (Icc a b) t =
      (γ.vel t, w) := hd.derivWithin hu
  rw [hval] at heq
  exact (totalInclude_derivative _ _).symm.trans heq.symm

/-- The genuine product tangent of a horizontal ODE solution is in the
kernel of the smooth total-space connection form. -/
theorem totalCurve_horizontal {a b t : ℝ} (P : OpenBaseConnection E (Quaternion ℝ))
    (γ : BaseIntervalPath E a b) (g : ℝ → QuaternionSphere) (hab : a < b)
    (ht : t ∈ Icc a b)
    (hg : HasDerivWithinAt (fun r => (g r : Quaternion ℝ))
      (-(P.form (γ.pos t) (γ.vel t) * (g t : Quaternion ℝ))) (Icc a b) t) :
    totalConnectionForm P ⟨totalCurve γ g t,
      mfderivWithin 𝓘(ℝ, ℝ) (totalModel E) (totalCurve γ g) (Icc a b) t 1⟩ = 0 := by
  have h := totalCurve_derivative γ g hab ht _ hg
  let v := mfderivWithin 𝓘(ℝ, ℝ) (totalModel E) (totalCurve γ g) (Icc a b) t 1
  change ambientForm P (γ.pos t) (g t : Quaternion ℝ) (v.1, dInclude (g t) v.2) = 0
  rw [h]
  exact (ambientForm_eq_zero_iff P (γ.pos t) (γ.vel t) (g t) _).mpr rfl

/-- Horizontality stated using the actual manifold derivative of the total curve. -/
def IsHorizontal {a b : ℝ} (P : OpenBaseConnection E (Quaternion ℝ))
    (γ : BaseIntervalPath E a b) (g : ℝ → QuaternionSphere) : Prop :=
  ∀ t ∈ Icc a b,
    MDifferentiableWithinAt 𝓘(ℝ, ℝ) (totalModel E) (totalCurve γ g) (Icc a b) t ∧
    totalConnectionForm P ⟨totalCurve γ g t,
      mfderivWithin 𝓘(ℝ, ℝ) (totalModel E) (totalCurve γ g) (Icc a b) t 1⟩ = 0

/-- The manifold kernel condition recovers the ODE; no velocity equation is
assumed as an extra premise of manifold horizontality. -/
theorem IsHorizontal.ode {a b : ℝ} {P : OpenBaseConnection E (Quaternion ℝ)}
    {γ : BaseIntervalPath E a b} {g : ℝ → QuaternionSphere} (hg : IsHorizontal P γ g)
    (hab : a < b) :
    ∀ t ∈ Icc a b, HasDerivWithinAt (fun r => (g r : Quaternion ℝ))
      (-(P.form (γ.pos t) (γ.vel t) * (g t : Quaternion ℝ))) (Icc a b) t := by
  intro t ht
  have hc : ContMDiff (𝓡 3) 𝓘(ℝ, Quaternion ℝ) 1
      ((↑) : QuaternionSphere → Quaternion ℝ) := contMDiff_coe_sphere
  have hd := ((hc.mdifferentiable one_ne_zero (g t)).comp_mdifferentiableWithinAt t
    (hg t ht).1.snd).differentiableWithinAt.hasDerivWithinAt
  have h := totalCurve_derivative γ g hab ht _ hd
  have hz := (hg t ht).2
  let v := mfderivWithin 𝓘(ℝ, ℝ) (totalModel E) (totalCurve γ g) (Icc a b) t 1
  change ambientForm P (γ.pos t) (g t : Quaternion ℝ) (v.1, dInclude (g t) v.2) = 0 at hz
  rw [h] at hz
  have hv := (ambientForm_eq_zero_iff P (γ.pos t) (γ.vel t) (g t) _).mp hz
  exact hd.congr_deriv hv

/-- The geometric kernel condition is equivalent to the coordinate equation. -/
theorem horizontal_iff_ode {a b : ℝ} (P : OpenBaseConnection E (Quaternion ℝ))
    (γ : BaseIntervalPath E a b) (g : ℝ → QuaternionSphere) (hab : a < b) :
    IsHorizontal P γ g ↔ P.Horizontal γ (fun r => (g r : Quaternion ℝ)) := by
  constructor
  · exact fun h => h.ode hab
  · intro h t ht
    exact ⟨totalCurve_mdifferentiableWithinAt γ g ht (h t ht).differentiableWithinAt,
      totalCurve_horizontal P γ g hab ht (h t ht)⟩

/-- Uniqueness is on the specified time interval, with no condition on exterior representatives. -/
theorem horizontal_unique {a b : ℝ} {P : OpenBaseConnection E (Quaternion ℝ)}
    {γ : BaseIntervalPath E a b} {g k : ℝ → QuaternionSphere}
    (hab : a < b) (hc : P.Contains γ) (hg : IsHorizontal P γ g) (hk : IsHorizontal P γ k)
    (h0 : g a = k a) : EqOn g k (Icc a b) := by
  have h := P.horizontal_unique γ hc
    (hg.ode hab) (hk.ode hab) (congrArg Subtype.val h0)
  intro t ht
  exact Subtype.ext (h ht)

/-- Every initial sphere point has a horizontal manifold lift. Its derivative
and vanishing connection form are constructed from the existing ODE solver. -/
theorem exists_horizontal {a b : ℝ} (P : OpenBaseConnection E (Quaternion ℝ))
    (γ : BaseIntervalPath E a b) (hab : a < b) (hc : P.Contains γ) (z : QuaternionSphere) :
    ∃ g : ℝ → QuaternionSphere, g a = z ∧ IsHorizontal P γ g := by
  obtain ⟨g, h0, hd, hu⟩ := P.exists_horizontal
    γ hab.le hc (unitaryEquiv.symm z)
  let hs : ∀ t ∈ Icc a b, g t ∈ sphere (0 : Quaternion ℝ) 1 :=
    fun t ht => (mem_unitary_iff (g t)).mp (hu t ht)
  let k := sphereExtend (Icc a b) g hs
  have hk (t : ℝ) (ht : t ∈ Icc a b) : HasDerivWithinAt (fun r => (k r : Quaternion ℝ))
      (-(P.form (γ.pos t) (γ.vel t) * (k t : Quaternion ℝ))) (Icc a b) t := by
    simpa only [k, coe_sphereExtend hs ht, OpenBaseConnection.along] using
      sphereExtend_derivative hs ht (hd t ht)
  refine ⟨k, ?_, fun t ht => ⟨?_, ?_⟩⟩
  · apply Subtype.ext
    exact (coe_sphereExtend hs ⟨le_rfl, hab.le⟩).trans h0
  · exact totalCurve_mdifferentiableWithinAt γ k ht (hk t ht).differentiableWithinAt
  · exact totalCurve_horizontal P γ k hab ht (hk t ht)

/-- Changing a point on the interval destroys horizontality from the same start. -/
theorem not_horizontal_of_ne {a b : ℝ} {P : OpenBaseConnection E (Quaternion ℝ)}
    {γ : BaseIntervalPath E a b} {g k : ℝ → QuaternionSphere}
    (hab : a < b) (hc : P.Contains γ) (hg : IsHorizontal P γ g)
    (h0 : g a = k a) {t : ℝ} (ht : t ∈ Icc a b) (hne : g t ≠ k t) :
    ¬ IsHorizontal P γ k := fun hk => hne (horizontal_unique hab hc hg hk h0 ht)

/-- A proper open base domain containing the four-coordinate example path. -/
def fourCoordinateConnection : OpenBaseConnection NormedBaseExample.Base (Quaternion ℝ) where
  domain := {x | -1 < x 0}
  isOpen_domain := isOpen_lt continuous_const (continuous_apply 0)
  form := NormedBaseExample.connection.form
  smooth := NormedBaseExample.connection.smooth.mono (subset_univ _)
  anti := fun x _ v => NormedBaseExample.connection.anti x (mem_univ _) v

theorem fourCoordinateConnection_contains :
    fourCoordinateConnection.Contains NormedBaseExample.path := by
  intro t ht
  change -1 < t ^ (0 + 1)
  norm_num
  linarith [ht.1]

theorem fourCoordinateConnection_domain_proper :
    (fun _ => (-2 : ℝ)) ∉ fourCoordinateConnection.domain := by
  norm_num [fourCoordinateConnection]

example (z : QuaternionSphere) : ∃ g : ℝ → QuaternionSphere, g 0 = z ∧
    IsHorizontal fourCoordinateConnection NormedBaseExample.path g :=
  exists_horizontal _ _ zero_lt_one fourCoordinateConnection_contains z

example (z : QuaternionSphere) : ∃ g : ℝ → QuaternionSphere, g 0 = z ∧
    IsHorizontal NormedBaseExample.connection NormedBaseExample.path g :=
  exists_horizontal _ _ zero_lt_one (fun _ _ => mem_univ _) z

#check connectionForm
#check totalConnectionForm_smooth
#check exists_horizontal
#check horizontal_unique
assert_pure_kernel ambientForm_eq_zero_iff
assert_pure_kernel connectionForm_anti
assert_pure_kernel unique_horizontal
assert_pure_kernel totalInclude_derivative
assert_pure_kernel totalConnectionForm_smooth
assert_pure_kernel totalCurve_derivative
assert_pure_kernel totalCurve_horizontal
assert_pure_kernel IsHorizontal.ode
assert_pure_kernel horizontal_iff_ode
assert_pure_kernel not_horizontal_of_ne
assert_pure_kernel fourCoordinateConnection_contains
assert_pure_kernel fourCoordinateConnection_domain_proper
assert_pure_kernel horizontal_unique
assert_pure_kernel exists_horizontal
end PhysProof.UnitaryBundleLift.QuaternionBase
