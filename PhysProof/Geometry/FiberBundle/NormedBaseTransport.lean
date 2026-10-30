/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.OpenPlanarTransport

/-!
# Unitary transport over a real normed base

The base coordinate space is no longer fixed to the plane. Actual path
velocities pull back a locally smooth one-form; compactness supplies the ODE
bound. The fibre algebra and its noncommutative multiplication are unchanged.
This is coordinate-space transport, not an arbitrary manifold atlas.
-/
set_option autoImplicit false
noncomputable section
open Set
open scoped NNReal BigOperators

namespace PhysProof.UnitaryBundleLift

/-- A normed-space path with actual continuous velocity on a closed interval. -/
structure BaseIntervalPath (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E]
    (a b : ℝ) where
  pos : ℝ → E
  vel : ℝ → E
  deriv : ∀ t ∈ Icc a b, HasDerivWithinAt pos (vel t) (Icc a b) t
  cont_vel : ContinuousOn vel (Icc a b)

namespace BaseIntervalPath
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {a b c d : ℝ}

theorem continuousOn (γ : BaseIntervalPath E a b) : ContinuousOn γ.pos (Icc a b) :=
  HasDerivWithinAt.continuousOn γ.deriv

def restrict (γ : BaseIntervalPath E a b) (h : Icc c d ⊆ Icc a b) :
    BaseIntervalPath E c d where
  pos := γ.pos
  vel := γ.vel
  deriv := fun t ht => (γ.deriv t (h ht)).mono h
  cont_vel := γ.cont_vel.mono h

end BaseIntervalPath

/-- A smooth skew-valued one-form on an open subset of a real normed space. -/
structure OpenBaseConnection (E 𝔸 : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸] where
  domain : Set E
  isOpen_domain : IsOpen domain
  form : E → E →L[ℝ] 𝔸
  smooth : ContDiffOn ℝ ⊤ form domain
  anti : ∀ x ∈ domain, ∀ v, star (form x v) = -form x v

namespace OpenBaseConnection
variable {E 𝔸 : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸] {a b c d : ℝ}

def along (P : OpenBaseConnection E 𝔸) (γ : BaseIntervalPath E a b) (t : ℝ) : 𝔸 :=
  P.form (γ.pos t) (γ.vel t)

def Contains (P : OpenBaseConnection E 𝔸) (γ : BaseIntervalPath E a b) : Prop :=
  MapsTo γ.pos (Icc a b) P.domain

/-- Horizontality uses the actual derivative and no exterior regularity. -/
def Horizontal (P : OpenBaseConnection E 𝔸) (γ : BaseIntervalPath E a b)
    (g : ℝ → 𝔸) : Prop :=
  ∀ t ∈ Icc a b, HasDerivWithinAt g (-(P.along γ t * g t)) (Icc a b) t

theorem along_continuousOn (P : OpenBaseConnection E 𝔸) (γ : BaseIntervalPath E a b)
    (h : P.Contains γ) : ContinuousOn (P.along γ) (Icc a b) :=
  (P.smooth.continuousOn.comp γ.continuousOn h).clm_apply γ.cont_vel

/-- Only the actual compact time interval needs a coefficient bound. -/
theorem along_bounded (P : OpenBaseConnection E 𝔸) (γ : BaseIntervalPath E a b)
    (h : P.Contains γ) : ∃ C : ℝ≥0, ∀ t ∈ Icc a b, ‖P.along γ t‖₊ ≤ C := by
  obtain ⟨C, hC⟩ := isCompact_Icc.exists_bound_of_continuousOn (P.along_continuousOn γ h)
  refine ⟨⟨max C 0, le_max_right _ _⟩, fun t ht => ?_⟩
  exact_mod_cast (hC t ht).trans (le_max_left C 0)

/-- Every contained finite window lifts from every unitary start. -/
theorem exists_horizontal [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]
    (P : OpenBaseConnection E 𝔸) (γ : BaseIntervalPath E a b)
    (hab : a ≤ b) (h : P.Contains γ) (z : unitary 𝔸) :
    ∃ g : ℝ → 𝔸, g a = (z : 𝔸) ∧ P.Horizontal γ g ∧
      ∀ t ∈ Icc a b, g t ∈ unitary 𝔸 := by
  obtain ⟨C, hC⟩ := P.along_bounded γ h
  obtain ⟨g, hg0, hgd⟩ := exists_horizontalLift_Icc_of_linear (E := 𝔸)
    (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (P.along γ t)) hab C
    (fun t ht => (ContinuousLinearMap.opNorm_mul_apply_le ℝ 𝔸 _).trans
      (by exact_mod_cast hC t ht))
    (fun x => by
      convert ((P.along_continuousOn γ h).mul
        (continuousOn_const : ContinuousOn (fun _ : ℝ => x) (Icc a b))).neg using 1 <;> rfl)
    (z : 𝔸)
  have hg : P.Horizontal γ g := fun t ht => by
    simpa only [ContinuousLinearMap.mul_apply'] using hgd t ht
  exact ⟨g, hg0, hg, matrixLift_mem_unitary_Icc _ g C hC
    (fun t ht => P.anti _ (h ht) _) hg (by rw [hg0]; exact z.2)⟩

/-- The same interval and initial value determine the solution uniquely. -/
theorem horizontal_unique (P : OpenBaseConnection E 𝔸) (γ : BaseIntervalPath E a b)
    (h : P.Contains γ) {g k : ℝ → 𝔸} (hg : P.Horizontal γ g)
    (hk : P.Horizontal γ k) (h0 : g a = k a) : EqOn g k (Icc a b) := by
  obtain ⟨C, hC⟩ := P.along_bounded γ h
  exact horizontalLift_Icc_unique_of_linear
    (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (P.along γ t)) C
    (fun t ht => (ContinuousLinearMap.opNorm_mul_apply_le ℝ 𝔸 _).trans
      (by exact_mod_cast hC t (Ico_subset_Icc_self ht))) hg hk h0

/-- The total coordinate curve has the proved base and fibre derivative together. -/
theorem total_derivative {P : OpenBaseConnection E 𝔸} {γ : BaseIntervalPath E a b}
    {g : ℝ → 𝔸} (hg : P.Horizontal γ g) {t : ℝ} (ht : t ∈ Icc a b) :
    HasDerivWithinAt (fun r => (γ.pos r, g r))
      (γ.vel t, -(P.along γ t * g t)) (Icc a b) t :=
  (γ.deriv t ht).prodMk (hg t ht)

/-- An altered interior value cannot still be a solution from the same start. -/
theorem not_horizontal_of_ne {P : OpenBaseConnection E 𝔸} {γ : BaseIntervalPath E a b}
    (h : P.Contains γ) {g k : ℝ → 𝔸} (hg : P.Horizontal γ g)
    (h0 : g a = k a) {t : ℝ} (ht : t ∈ Icc a b) (hne : g t ≠ k t) :
    ¬ P.Horizontal γ k := fun hk => hne (P.horizontal_unique γ h hg hk h0 ht)

end OpenBaseConnection

/-- The planar interface embeds without changing either the path or its velocity. -/
def IntervalPath.toBase {a b : ℝ} (γ : IntervalPath a b) : BaseIntervalPath (ℝ × ℝ) a b :=
  ⟨γ.pos, γ.vel, γ.deriv, γ.cont_vel⟩

/-- The existing planar connection is a special case of the normed-base interface. -/
def OpenPlanarConnection.toBase {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]
    [StarRing 𝔸] (P : OpenPlanarConnection 𝔸) : OpenBaseConnection (ℝ × ℝ) 𝔸 :=
  ⟨P.domain, P.isOpen_domain, P.form, P.smooth, P.anti⟩

theorem OpenPlanarConnection.horizontal_toBase_iff {𝔸 : Type*}
    [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [StarRing 𝔸]
    (P : OpenPlanarConnection 𝔸) {a b : ℝ} (γ : IntervalPath a b) (g : ℝ → 𝔸) :
    P.toBase.Horizontal γ.toBase g ↔ P.Horizontal γ g := Iff.rfl

namespace NormedBaseExample
abbrev Base := Fin 4 → ℝ

def generator : Fin 4 → Quaternion ℝ := ![quatI, quatJ, quatI + quatJ, quatI - quatJ]

theorem generator_anti (i : Fin 4) : star (generator i) = -generator i := by
  fin_cases i <;> simp [generator, star_quatI, star_quatJ] <;> abel

/-- All four coordinate differentials carry a nonzero quaternion coefficient. -/
def fourForm (x : Base) : Base →L[ℝ] Quaternion ℝ :=
  ∑ i : Fin 4, x i • (ContinuousLinearMap.proj i).smulRight (generator i)

@[simp] theorem fourForm_apply (x v : Base) :
    fourForm x v = ∑ i : Fin 4, (x i * v i) • generator i := by
  simp [fourForm, smul_smul]

def connection : OpenBaseConnection Base (Quaternion ℝ) where
  domain := univ
  isOpen_domain := isOpen_univ
  form := fourForm
  smooth := by unfold fourForm; fun_prop
  anti := by
    intro x _ v
    simp only [fourForm_apply, star_sum, star_smul, star_trivial, generator_anti,
      smul_neg, Finset.sum_neg_distrib]

/-- A polynomial path with motion in each of the four base coordinates. -/
def path : BaseIntervalPath Base 0 1 where
  pos := fun t i => t ^ (i.val + 1)
  vel := fun t i => (i.val + 1 : ℝ) * t ^ i.val
  deriv := fun t _ => hasDerivWithinAt_pi.mpr fun i => by
    have h := ((hasDerivAt_id t).pow (i.val + 1)).hasDerivWithinAt (s := Icc 0 1)
    simp only [Nat.cast_add, Nat.cast_one, Nat.add_sub_cancel, id_eq, mul_one] at h
    convert h using 1 <;> rfl
  cont_vel := by fun_prop

theorem path_each_coordinate_moves (i : Fin 4) : path.pos 0 i ≠ path.pos 1 i := by
  simp [path]

theorem every_coefficient_nonzero (i : Fin 4) : generator i ≠ 0 := by
  intro h
  have hi := congrArg (fun q : Quaternion ℝ => q.imI + 2 * q.imJ) h
  fin_cases i <;>
    norm_num [generator, quatI, quatJ, Quaternion.imI_zero, Quaternion.imJ_zero] at hi

theorem fourForm_basis (i : Fin 4) :
    fourForm (fun _ => 1) (Pi.single i 1) = generator i := by
  simp [fourForm_apply, Pi.single_apply]

/-- None of the four base directions is merely a padded coordinate. -/
theorem every_base_direction_active (i : Fin 4) :
    fourForm (fun _ => 1) (Pi.single i 1) ≠ 0 := by
  rw [fourForm_basis]
  exact every_coefficient_nonzero i

theorem coefficients_noncommute : ¬ Commute (generator 0) (generator 1) := by
  simpa [generator] using quatI_not_commute_quatJ

example (z : unitary (Quaternion ℝ)) :
    ∃ g : ℝ → Quaternion ℝ, g 0 = (z : Quaternion ℝ) ∧ connection.Horizontal path g ∧
      ∀ t ∈ Icc (0 : ℝ) 1, g t ∈ unitary (Quaternion ℝ) :=
  connection.exists_horizontal path zero_le_one (fun _ _ => mem_univ _) z

#check path
#check connection
assert_pure_kernel path_each_coordinate_moves
assert_pure_kernel every_coefficient_nonzero
assert_pure_kernel fourForm_basis
assert_pure_kernel every_base_direction_active
assert_pure_kernel coefficients_noncommute
end NormedBaseExample

#check OpenBaseConnection.exists_horizontal
#check OpenBaseConnection.horizontal_unique
assert_pure_kernel OpenBaseConnection.along_bounded
assert_pure_kernel OpenBaseConnection.exists_horizontal
assert_pure_kernel OpenBaseConnection.horizontal_unique
assert_pure_kernel OpenBaseConnection.total_derivative
assert_pure_kernel OpenBaseConnection.not_horizontal_of_ne
assert_pure_kernel OpenPlanarConnection.horizontal_toBase_iff
end PhysProof.UnitaryBundleLift
