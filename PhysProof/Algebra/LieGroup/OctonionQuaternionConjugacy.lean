import PhysProof.Algebra.LieGroup.OctonionQuaternionStabilizer

/-!
# Explicit conjugators for unit real quaternions

Unit quaternions with equal real parts are conjugate by an actual unit
quaternion. A nonzero intertwiner is normalized using its genuine positive
norm. The usual intertwiner r-star(q) is used when nonzero; the exceptional
case r=star(q) has an explicit orthogonal imaginary intertwiner. This includes
the scalar unit quaternions 1 and -1 without normalizing a zero vector.

This leaf proves conjugacy only. Normal-subgroup classification and simplicity
remain separate constructions, and no SU2 simplicity theorem is imported.
-/

noncomputable section
open scoped Quaternion

namespace PhysProof.Octonion

/-- Normalize a genuine nonzero quaternion into the unit sphere. -/
def normalizedUnitQuaternion (s : Quaternion ℝ) (hs : s ≠ 0) : UnitQuaternion :=
  ⟨‖s‖⁻¹ • s, by
    have hn : ‖s‖ ≠ 0 := norm_ne_zero_iff.mpr hs
    rw [Quaternion.normSq_smul, Quaternion.normSq_eq_norm_mul_self]
    field_simp⟩

#check normalizedUnitQuaternion

/-- A nonzero quaternion intertwiner gives an actual unit conjugator after
normalization. The input quaternions themselves need not have unit norm. -/
theorem unitQuaternion_conjugator_of_intertwiner (q r s : Quaternion ℝ)
    (hs : s ≠ 0) (h : s * q = r * s) :
    ∃ u : UnitQuaternion, u.val * q * star u.val = r := by
  let u := normalizedUnitQuaternion s hs
  have hu : u.val * q = r * u.val := by
    change (‖s‖⁻¹ • s) * q = r * (‖s‖⁻¹ • s)
    rw [smul_mul_assoc, mul_smul_comm, h]
  refine ⟨u, ?_⟩
  rw [hu, mul_assoc, Quaternion.self_mul_star, u.property]
  simp

/-- Every real quaternion is conjugate to its star by a genuine unit
quaternion. The axis case includes all real scalars, particularly 1 and -1. -/
theorem unitQuaternion_exists_conjugate_star (q : Quaternion ℝ) :
    ∃ u : UnitQuaternion, u.val * q * star u.val = star q := by
  by_cases hxy : q.imI = 0 ∧ q.imJ = 0
  · -- I remains a nonzero intertwiner even when every imaginary coordinate is zero.
    let i : Quaternion ℝ := ⟨0, 1, 0, 0⟩
    have hi : i ≠ 0 := by
      intro he
      have hh := congrArg (fun x : Quaternion ℝ => x.imI) he
      norm_num [i] at hh
    apply unitQuaternion_conjugator_of_intertwiner q (star q) i hi
    ext <;> simp [i, hxy.1, hxy.2]
  · -- This imaginary quaternion is orthogonal to q.im and nonzero in this branch.
    let s : Quaternion ℝ := ⟨0, -q.imJ, q.imI, 0⟩
    have hs : s ≠ 0 := by
      intro he
      apply hxy
      constructor
      · simpa [s] using congrArg (fun x : Quaternion ℝ => x.imJ) he
      · simpa [s] using congrArg (fun x : Quaternion ℝ => x.imI) he
    apply unitQuaternion_conjugator_of_intertwiner q (star q) s hs
    ext <;> simp [s] <;> ring

/-- Equal real parts suffice for conjugacy of actual norm-one real
quaternions, including the exceptional conjugate pair and scalar unit cases. -/
theorem unitQuaternion_exists_conjugator_of_re_eq (q r : UnitQuaternion)
    (hre : q.val.re = r.val.re) :
    ∃ u : UnitQuaternion, u.val * q.val * star u.val = r.val := by
  by_cases heq : r.val = star q.val
  · obtain ⟨u, hu⟩ := unitQuaternion_exists_conjugate_star q.val
    exact ⟨u, hu.trans heq.symm⟩
  · have hs : r.val - star q.val ≠ 0 := sub_ne_zero.mpr heq
    have he : r.val - star q.val = q.val - star r.val := by
      ext <;> simp [hre] <;> ring
    have hq : star q.val * q.val = 1 := by
      rw [Quaternion.star_mul_self, q.property]
      rfl
    have hr : r.val * star r.val = 1 := by
      rw [Quaternion.self_mul_star, r.property]
      rfl
    apply unitQuaternion_conjugator_of_intertwiner q.val r.val (r.val - star q.val) hs
    calc
      (r.val - star q.val) * q.val = r.val * q.val - 1 := by rw [sub_mul, hq]
      _ = r.val * (q.val - star r.val) := by rw [mul_sub, hr]
      _ = r.val * (r.val - star q.val) := by rw [he]

#check unitQuaternion_conjugator_of_intertwiner
#check unitQuaternion_exists_conjugate_star
#check unitQuaternion_exists_conjugator_of_re_eq

-- Scalar unit controls exercise the exceptional branch without a zero normalization.
example : ∃ u : UnitQuaternion, u.val * (1 : Quaternion ℝ) * star u.val = 1 := by
  exact unitQuaternion_exists_conjugator_of_re_eq ⟨1, by simp⟩ ⟨1, by simp⟩ rfl

example : ∃ u : UnitQuaternion, u.val * (-1 : Quaternion ℝ) * star u.val = -1 := by
  exact unitQuaternion_exists_conjugator_of_re_eq ⟨-1, by simp⟩ ⟨-1, by simp⟩ rfl

-- Distinct noncentral units with equal real parts: I is conjugate to J.
example :
    let i : Quaternion ℝ := ⟨0, 1, 0, 0⟩
    let j : Quaternion ℝ := ⟨0, 0, 1, 0⟩
    ∃ u : UnitQuaternion, u.val * i * star u.val = j := by
  intro i j
  exact unitQuaternion_exists_conjugator_of_re_eq
    ⟨i, by norm_num [i, Quaternion.normSq_def']⟩
    ⟨j, by norm_num [j, Quaternion.normSq_def']⟩ rfl

-- The exceptional branch also handles a noncentral unit and its negative.
example :
    let k : Quaternion ℝ := ⟨0, 0, 0, 1⟩
    ∃ u : UnitQuaternion, u.val * k * star u.val = -k := by
  intro k
  have hk : star k = -k := by ext <;> simp [k]
  simpa only [hk] using unitQuaternion_exists_conjugate_star k

-- The real-part restriction is substantive: the two scalar units are not conjugate.
example : ¬ ∃ u : UnitQuaternion,
    u.val * (1 : Quaternion ℝ) * star u.val = -1 := by
  rintro ⟨u, hu⟩
  rw [_root_.mul_one, Quaternion.self_mul_star, u.property] at hu
  have hh := congrArg (fun x : Quaternion ℝ => x.re) hu
  norm_num at hh

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.normalizedUnitQuaternion
assert_pure_kernel PhysProof.Octonion.unitQuaternion_conjugator_of_intertwiner
assert_pure_kernel PhysProof.Octonion.unitQuaternion_exists_conjugate_star
assert_pure_kernel PhysProof.Octonion.unitQuaternion_exists_conjugator_of_re_eq
#print axioms PhysProof.Octonion.unitQuaternion_exists_conjugator_of_re_eq
