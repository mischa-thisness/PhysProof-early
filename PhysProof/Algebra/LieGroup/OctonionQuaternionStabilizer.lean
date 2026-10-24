import PhysProof.Algebra.LieGroup.OctonionAutomorphismNorm
import Mathlib.Analysis.Normed.Module.Connected

/-!
# The pointwise quaternion stabilizer in the octonion automorphism group

The standard quaternion subalgebra consists of pairs `(a, 0)`. Its pointwise
stabilizer consists exactly of the automorphisms `(a, b) ↦ (a, q * b)`, where
`q` is a unit quaternion. The parametrization is a homeomorphism, so this
stabilizer is path connected. This is a concrete classification inside the
existing Cayley–Dickson automorphism group. It does not assume the compact-simple
G₂ instance or assert connectedness of the full automorphism group.
-/

noncomputable section

open scoped Quaternion

namespace PhysProof.Octonion

/-- Real quaternions of squared norm one. -/
abbrev UnitQuaternion := {q : Quaternion ℝ // Quaternion.normSq q = 1}

/-- Equality of octonion automorphisms can be checked on their actions. -/
@[ext] theorem aut_ext {g h : Aut} (heq : ∀ x, equiv g x = equiv h x) : g = h := by
  apply Subtype.ext
  apply Units.ext
  apply ContinuousLinearMap.ext
  intro x
  exact heq x

/-- Left multiplication by a unit quaternion on the second summand. -/
def unitQuaternionEquiv (q : UnitQuaternion) : Space ≃ₗ[ℝ] Space where
  toFun x := (x.1, q.val * x.2)
  invFun x := (x.1, star q.val * x.2)
  left_inv x := by
    apply Prod.ext
    · rfl
    · change star q.val * (q.val * x.2) = x.2
      rw [← mul_assoc, Quaternion.star_mul_self, q.property]
      simp
  right_inv x := by
    apply Prod.ext
    · rfl
    · change q.val * (star q.val * x.2) = x.2
      rw [← mul_assoc, Quaternion.self_mul_star, q.property]
      simp
  map_add' x y := by
    apply Prod.ext
    · rfl
    · exact _root_.mul_add _ _ _
  map_smul' r x := by
    apply Prod.ext
    · rfl
    · exact Algebra.mul_smul_comm r q.val x.2

@[simp] theorem unitQuaternionEquiv_apply (q : UnitQuaternion) (x : Space) :
    unitQuaternionEquiv q x = (x.1, q.val * x.2) := rfl

theorem unitQuaternionEquiv_mul (q : UnitQuaternion) (x y : Space) :
    unitQuaternionEquiv q (mul x y) =
      mul (unitQuaternionEquiv q x) (unitQuaternionEquiv q y) := by
  have hq : star q.val * q.val = 1 := by
    rw [Quaternion.star_mul_self, q.property]
    rfl
  have hc : star (q.val * y.2) * (q.val * x.2) = star y.2 * x.2 := by
    rw [star_mul]
    calc
      (star y.2 * star q.val) * (q.val * x.2) =
          star y.2 * (star q.val * q.val) * x.2 := by simp only [mul_assoc]
      _ = star y.2 * x.2 := by rw [hq]; simp
  change (x.1 * y.1 - star y.2 * x.2,
      q.val * (y.2 * x.1 + x.2 * star y.1)) =
    (x.1 * y.1 - star (q.val * y.2) * (q.val * x.2),
      q.val * y.2 * x.1 + q.val * x.2 * star y.1)
  apply Prod.ext
  · rw [hc]
  · simp only [_root_.mul_add, mul_assoc]

/-- Each unit quaternion supplies an actual octonion automorphism. -/
def unitQuaternionAut (q : UnitQuaternion) : Aut :=
  ofLinearEquiv (unitQuaternionEquiv q) (unitQuaternionEquiv_mul q)

@[simp] theorem equiv_unitQuaternionAut (q : UnitQuaternion) (x : Space) :
    equiv (unitQuaternionAut q) x = (x.1, q.val * x.2) := rfl

theorem unitQuaternionAut_injective : Function.Injective unitQuaternionAut := by
  intro q r h
  apply Subtype.ext
  have hh := congrArg (fun g : Aut => (equiv g (0, 1)).2) h
  simpa using hh

/-- Automorphisms fixing the standard quaternion subalgebra pointwise. -/
def quaternionSubalgebraFixer : Subgroup Aut where
  carrier := {g | ∀ a : Quaternion ℝ, equiv g (a, 0) = (a, 0)}
  one_mem' := by intro a; rfl
  mul_mem' := by
    intro g h hg hh a
    rw [equiv_mul_apply, hh, hg]
  inv_mem' := by
    intro g hg a
    apply (equiv g).injective
    rw [← equiv_mul_apply, mul_inv_cancel, hg]
    rfl

@[simp] theorem mem_quaternionSubalgebraFixer (g : Aut) :
    g ∈ quaternionSubalgebraFixer ↔
      ∀ a : Quaternion ℝ, equiv g (a, 0) = (a, 0) := Iff.rfl

theorem unitQuaternionAut_mem (q : UnitQuaternion) :
    unitQuaternionAut q ∈ quaternionSubalgebraFixer := by
  intro a
  simp

/-- A quaternion anticommuting with each standard imaginary unit is zero. -/
theorem quaternion_eq_zero_of_twisted_commutation (u : Quaternion ℝ)
    (hu : ∀ a : Quaternion ℝ, u * a = star a * u) : u = 0 := by
  have hi := hu ⟨0, 1, 0, 0⟩
  have hj := hu ⟨0, 0, 1, 0⟩
  have hk := hu ⟨0, 0, 0, 1⟩
  have hir := congrArg (fun q : Quaternion ℝ => q.re) hi
  have hii := congrArg (fun q : Quaternion ℝ => q.imI) hi
  have hjr := congrArg (fun q : Quaternion ℝ => q.re) hj
  have hkr := congrArg (fun q : Quaternion ℝ => q.re) hk
  simp at hir hii hjr hkr
  ext <;> simp <;> linarith

/-- Fixing the first quaternion summand forces the image of the doubling unit
to lie entirely in the second summand. -/
theorem fixer_doublingUnit_fst (g : Aut) (hg : g ∈ quaternionSubalgebraFixer) :
    (equiv g (0, 1)).1 = 0 := by
  apply quaternion_eq_zero_of_twisted_commutation
  intro a
  have h : mul (0, 1) (a, 0) = mul (star a, 0) (0, 1) := by simp [mul]
  have hh := congrArg (equiv g) h
  rw [equiv_mul, equiv_mul, hg a, hg (star a)] at hh
  simpa [mul] using congrArg Prod.fst hh

theorem fixer_doublingUnit_normSq (g : Aut) (hg : g ∈ quaternionSubalgebraFixer) :
    Quaternion.normSq (equiv g (0, 1)).2 = 1 := by
  have h := equiv_normSq g (0, 1)
  simpa [normSq, fixer_doublingUnit_fst g hg] using h

/-- The action of a pointwise quaternion stabilizer is determined by one
unit quaternion, namely the second component of the image of `(0, 1)`. -/
theorem fixer_apply (g : Aut) (hg : g ∈ quaternionSubalgebraFixer)
    (a b : Quaternion ℝ) :
    equiv g (a, b) = (a, (equiv g (0, 1)).2 * b) := by
  have hd : equiv g (0, 1) = (0, (equiv g (0, 1)).2) :=
    Prod.ext (fixer_doublingUnit_fst g hg) rfl
  have hx : (a, b) = (a, 0) + mul (b, 0) (0, 1) := by simp [mul]
  calc
    equiv g (a, b) = equiv g ((a, 0) + mul (b, 0) (0, 1)) := congrArg _ hx
    _ = equiv g (a, 0) + mul (equiv g (b, 0)) (equiv g (0, 1)) := by
      rw [map_add, equiv_mul]
    _ = (a, (equiv g (0, 1)).2 * b) := by rw [hg a, hg b, hd]; simp [mul]

/-- Exact classification of the pointwise quaternion stabilizer. -/
theorem mem_quaternionSubalgebraFixer_iff (g : Aut) :
    g ∈ quaternionSubalgebraFixer ↔ ∃ q : UnitQuaternion, g = unitQuaternionAut q := by
  constructor
  · intro hg
    refine ⟨⟨(equiv g (0, 1)).2, fixer_doublingUnit_normSq g hg⟩, ?_⟩
    apply aut_ext
    rintro ⟨a, b⟩
    exact fixer_apply g hg a b
  · rintro ⟨q, rfl⟩
    exact unitQuaternionAut_mem q

/-- The algebraic parametrization has no redundant parameter. -/
def quaternionFixerEquiv : UnitQuaternion ≃ quaternionSubalgebraFixer where
  toFun q := ⟨unitQuaternionAut q, unitQuaternionAut_mem q⟩
  invFun g := ⟨(equiv g.val (0, 1)).2, fixer_doublingUnit_normSq g.val g.property⟩
  left_inv q := by apply Subtype.ext; simp
  right_inv g := by
    apply Subtype.ext
    apply aut_ext
    rintro ⟨a, b⟩
    exact (fixer_apply g.val g.property a b).symm

/-- Both the operator and its inverse vary continuously with the quaternion. -/
theorem continuous_unitQuaternionAut : Continuous unitQuaternionAut := by
  apply Continuous.subtype_mk
  apply Units.continuous_iff.mpr
  constructor
  · apply continuous_clm_apply.mpr
    intro x
    change Continuous (fun q : UnitQuaternion => (x.1, q.val * x.2))
    fun_prop
  · apply continuous_clm_apply.mpr
    intro x
    change Continuous (fun q : UnitQuaternion => (x.1, star q.val * x.2))
    fun_prop

theorem continuous_quaternionFixerEquiv : Continuous quaternionFixerEquiv :=
  continuous_unitQuaternionAut.subtype_mk _

theorem continuous_quaternionFixerEquiv_symm : Continuous quaternionFixerEquiv.symm := by
  apply Continuous.subtype_mk
  change Continuous (fun g : quaternionSubalgebraFixer =>
    ((g.val.val : Space →L[ℝ] Space) (0, 1)).2)
  have h : Continuous (fun g : quaternionSubalgebraFixer =>
      (g.val.val : Space →L[ℝ] Space)) :=
    Units.continuous_val.comp (continuous_subtype_val.comp continuous_subtype_val)
  exact (h.clm_apply continuous_const).snd

/-- The pointwise quaternion stabilizer has precisely the topology of the
unit quaternions, with no compact-simple group assumption. -/
def quaternionFixerHomeomorph : UnitQuaternion ≃ₜ quaternionSubalgebraFixer where
  toEquiv := quaternionFixerEquiv
  continuous_toFun := continuous_quaternionFixerEquiv
  continuous_invFun := continuous_quaternionFixerEquiv_symm

theorem unitQuaternion_set_eq_sphere :
    {q : Quaternion ℝ | Quaternion.normSq q = 1} = Metric.sphere 0 1 := by
  ext q
  simp only [Set.mem_setOf_eq, mem_sphere_zero_iff_norm,
    Quaternion.normSq_eq_norm_mul_self]
  constructor
  · intro h
    nlinarith [norm_nonneg q]
  · intro h
    simp [h]

/-- Unit real quaternions form a three-sphere and are path connected. -/
instance instPathConnectedSpaceUnitQuaternion : PathConnectedSpace UnitQuaternion := by
  apply isPathConnected_iff_pathConnectedSpace.mp
  change IsPathConnected {q : Quaternion ℝ | Quaternion.normSq q = 1}
  rw [unitQuaternion_set_eq_sphere]
  apply isPathConnected_sphere ?_ 0 (by norm_num)
  rw [← Module.finrank_eq_rank, Quaternion.finrank_eq_four]
  norm_num

/-- A concrete connected stabilizer toward the connectedness construction for
the full octonion automorphism group. -/
instance instPathConnectedSpaceQuaternionFixer :
    PathConnectedSpace quaternionSubalgebraFixer :=
  quaternionFixerHomeomorph.surjective.pathConnectedSpace
    quaternionFixerHomeomorph.continuous

theorem quaternionFixer_connected : ConnectedSpace quaternionSubalgebraFixer :=
  inferInstance

/-- The already constructed grading automorphism lies in the identity path
component of the full automorphism group. -/
theorem joined_one_gradingAut : Joined (1 : Aut) gradingAut := by
  have hg : gradingAut ∈ quaternionSubalgebraFixer := by
    intro a
    simp [gradingAut, gradingEquiv]
  obtain ⟨p⟩ := PathConnectedSpace.joined (1 : quaternionSubalgebraFixer) ⟨gradingAut, hg⟩
  exact ⟨p.map continuous_subtype_val⟩

#check unitQuaternionAut
#check mem_quaternionSubalgebraFixer_iff
#check quaternionFixerEquiv
#check quaternionFixerHomeomorph
#check quaternionFixer_connected
#check joined_one_gradingAut

example : unitQuaternionAut ⟨1, by simp⟩ = 1 := by
  apply aut_ext
  intro x
  change (x.1, (1 : Quaternion ℝ) * x.2) = x
  simp

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.unitQuaternionAut
assert_pure_kernel PhysProof.Octonion.mem_quaternionSubalgebraFixer_iff
assert_pure_kernel PhysProof.Octonion.quaternionFixerEquiv
assert_pure_kernel PhysProof.Octonion.quaternionFixerHomeomorph
assert_pure_kernel PhysProof.Octonion.instPathConnectedSpaceQuaternionFixer
assert_pure_kernel PhysProof.Octonion.quaternionFixer_connected
assert_pure_kernel PhysProof.Octonion.joined_one_gradingAut
#print axioms PhysProof.Octonion.mem_quaternionSubalgebraFixer_iff
#print axioms PhysProof.Octonion.quaternionFixer_connected
#print axioms PhysProof.Octonion.joined_one_gradingAut
