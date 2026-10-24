import PhysProof.Algebra.LieGroup.OctonionQuaternionStabilizer

/-!
# Connectedness of the concrete octonion automorphism group

Quaternion multiplication rotates the second quaternion summand. An explicit
change of Cayley–Dickson generators gives two further conjugate families.
These families normalize the images of the first two imaginary units; the
remaining automorphism fixes the standard quaternion subalgebra pointwise.
Every normalization factor is joined to the identity. No compact-simple G₂
instance, orbit-surjectivity assumption, or continuous choice of factors is used.
-/

noncomputable section
open scoped Quaternion

namespace PhysProof.Octonion

def axisI : Space := (⟨0, 1, 0, 0⟩, 0)
def axisJ : Space := (⟨0, 0, 1, 0⟩, 0)

/-- A unit quaternion sends any quaternion to any prescribed unit direction,
scaled by its norm. The zero case is included. -/
theorem exists_unitQuaternion_mul_norm (b u : Quaternion ℝ)
    (hu : Quaternion.normSq u = 1) :
    ∃ q : UnitQuaternion, q.val * b = ‖b‖ • u := by
  by_cases hb : b = 0
  · refine ⟨⟨1, by simp⟩, ?_⟩
    simp [hb]
  · have hn : ‖b‖ ≠ 0 := norm_ne_zero_iff.mpr hb
    let q : Quaternion ℝ := ‖b‖⁻¹ • (u * star b)
    have hq : Quaternion.normSq q = 1 := by
      simp only [q, Quaternion.normSq_smul, map_mul, Quaternion.normSq_star,
        hu, Quaternion.normSq_eq_norm_mul_self]
      field_simp
    refine ⟨⟨q, hq⟩, ?_⟩
    change (‖b‖⁻¹ • (u * star b)) * b = ‖b‖ • u
    rw [smul_mul_assoc, mul_assoc, Quaternion.star_mul_self,
      Quaternion.mul_coe_eq_smul, smul_smul, Quaternion.normSq_eq_norm_mul_self]
    congr 1
    field_simp

/-- Exchange the quaternion generator J and the doubling generator L, keeping
I fixed. The signs on JL and KL are forced by octonion multiplication. -/
def quaternionExchangeEquiv : Space ≃ₗ[ℝ] Space where
  toFun x := (⟨x.1.re, x.1.imI, x.2.re, x.2.imI⟩,
    ⟨x.1.imJ, x.1.imK, -x.2.imJ, -x.2.imK⟩)
  invFun x := (⟨x.1.re, x.1.imI, x.2.re, x.2.imI⟩,
    ⟨x.1.imJ, x.1.imK, -x.2.imJ, -x.2.imK⟩)
  left_inv x := by ext <;> simp
  right_inv x := by ext <;> simp
  map_add' x y := by ext <;> simp <;> ring
  map_smul' r x := by ext <;> simp

theorem quaternionExchangeEquiv_mul (x y : Space) :
    quaternionExchangeEquiv (mul x y) =
      mul (quaternionExchangeEquiv x) (quaternionExchangeEquiv y) := by
  ext <;> simp [quaternionExchangeEquiv, mul] <;> ring

def quaternionExchangeAut : Aut :=
  ofLinearEquiv quaternionExchangeEquiv quaternionExchangeEquiv_mul

@[simp] theorem equiv_quaternionExchangeAut (x : Space) :
    equiv quaternionExchangeAut x =
      (⟨x.1.re, x.1.imI, x.2.re, x.2.imI⟩,
        ⟨x.1.imJ, x.1.imK, -x.2.imJ, -x.2.imK⟩) := rfl

@[simp] theorem equiv_quaternionExchangeAut_inv (x : Space) :
    equiv quaternionExchangeAut⁻¹ x =
      (⟨x.1.re, x.1.imI, x.2.re, x.2.imI⟩,
        ⟨x.1.imJ, x.1.imK, -x.2.imJ, -x.2.imK⟩) := rfl

/-- This reorientation sends the second quaternion summand to the span of
I, J, IL and JL. -/
def quaternionReorientAut : Aut := cycleAut * cycleAut * quaternionExchangeAut

@[simp] theorem equiv_quaternionReorientAut (x : Space) :
    equiv quaternionReorientAut x =
      (⟨x.1.re, x.2.re, x.2.imI, x.1.imI⟩,
        ⟨x.1.imJ, -x.2.imJ, -x.2.imK, x.1.imK⟩) := rfl

theorem equiv_inv_apply (g : Aut) (x : Space) : equiv g⁻¹ (equiv g x) = x := by
  rw [← equiv_mul_apply, inv_mul_cancel]
  rfl

theorem joined_one_unitQuaternionAut (q : UnitQuaternion) :
    Joined (1 : Aut) (unitQuaternionAut q) := by
  obtain ⟨p⟩ := PathConnectedSpace.joined (1 : quaternionSubalgebraFixer)
    ⟨unitQuaternionAut q, unitQuaternionAut_mem q⟩
  exact ⟨p.map continuous_subtype_val⟩

theorem joined_one_conjugate (g h : Aut) (hh : Joined (1 : Aut) h) :
    Joined (1 : Aut) (g * h * g⁻¹) := by
  have hp : Joined (g * 1 * g⁻¹) (g * h * g⁻¹) :=
    ⟨hh.somePath.map (IsTopologicalGroup.continuous_conj g)⟩
  simpa using hp

def rotateFixingI (q : UnitQuaternion) : Aut :=
  quaternionExchangeAut * unitQuaternionAut q * quaternionExchangeAut⁻¹

def rotateIJ (q : UnitQuaternion) : Aut :=
  quaternionReorientAut * unitQuaternionAut q * quaternionReorientAut⁻¹

theorem joined_one_rotateFixingI (q : UnitQuaternion) :
    Joined (1 : Aut) (rotateFixingI q) :=
  joined_one_conjugate _ _ (joined_one_unitQuaternionAut q)

theorem joined_one_rotateIJ (q : UnitQuaternion) : Joined (1 : Aut) (rotateIJ q) :=
  joined_one_conjugate _ _ (joined_one_unitQuaternionAut q)

@[simp] theorem unitQuaternionAut_axisI (q : UnitQuaternion) :
    equiv (unitQuaternionAut q) axisI = axisI := by simp [axisI]

@[simp] theorem rotateFixingI_axisI (q : UnitQuaternion) :
    equiv (rotateFixingI q) axisI = axisI := by
  simp [rotateFixingI, equiv_mul_apply, axisI]
  rfl

/-- Two connected quaternion families reduce an imaginary octonion to the
I,J plane, while fixing I. No nonzero-coordinate hypothesis is needed. -/
theorem exists_reduce_to_IJ (x : Space) (hx : x.1.re = 0) :
    ∃ g : Aut, Joined (1 : Aut) g ∧ equiv g axisI = axisI ∧
      ∃ t : ℝ, 0 ≤ t ∧ equiv g x = (⟨0, x.1.imI, t, 0⟩, 0) := by
  obtain ⟨q, hq⟩ := exists_unitQuaternion_mul_norm x.2
    (⟨0, 0, 1, 0⟩ : Quaternion ℝ) (by norm_num [Quaternion.normSq_def'])
  let y : Quaternion ℝ := ⟨x.1.imJ, x.1.imK, -‖x.2‖, 0⟩
  obtain ⟨r, hr⟩ := exists_unitQuaternion_mul_norm y 1 (by simp)
  have hfirst : equiv quaternionExchangeAut⁻¹ (equiv (unitQuaternionAut q) x) =
      (⟨0, x.1.imI, 0, 0⟩, y) := by
    rw [equiv_unitQuaternionAut, hq]
    ext <;> simp [hx, y]
  let g := rotateFixingI r * unitQuaternionAut q
  refine ⟨g, ?_, ?_, ‖y‖, norm_nonneg _, ?_⟩
  · simpa [g] using (joined_one_rotateFixingI r).mul (joined_one_unitQuaternionAut q)
  · change equiv (rotateFixingI r) (equiv (unitQuaternionAut q) axisI) = axisI
    rw [unitQuaternionAut_axisI, rotateFixingI_axisI]
  · change equiv (quaternionExchangeAut * unitQuaternionAut r *
        quaternionExchangeAut⁻¹ * unitQuaternionAut q) x = _
    simp only [equiv_mul_apply]
    rw [hfirst, equiv_unitQuaternionAut, hr]
    ext <;> simp

/-- Any unit imaginary octonion perpendicular to I can be sent to J by an
automorphism fixing I and joined to the identity. -/
theorem exists_fixI_map_to_J (x : Space) (hx : x.1.re = 0)
    (hI : x.1.imI = 0) (hn : normSq x = 1) :
    ∃ g : Aut, Joined (1 : Aut) g ∧ equiv g axisI = axisI ∧ equiv g x = axisJ := by
  obtain ⟨g, hg, hgi, t, ht, hgt⟩ := exists_reduce_to_IJ x hx
  have ht2 : t ^ 2 = 1 := by
    have h := equiv_normSq g x
    rw [hgt, hn] at h
    simpa [normSq, Quaternion.normSq_def', hI] using h
  have ht1 : t = 1 := by nlinarith
  refine ⟨g, hg, hgi, ?_⟩
  simpa [axisJ, hI, ht1] using hgt

/-- Every unit imaginary octonion can be sent to I by three explicit
quaternion-family factors joined to the identity. -/
theorem exists_map_to_I (x : Space) (hx : x.1.re = 0) (hn : normSq x = 1) :
    ∃ g : Aut, Joined (1 : Aut) g ∧ equiv g x = axisI := by
  obtain ⟨g, hg, _, t, _, hgt⟩ := exists_reduce_to_IJ x hx
  let z : Quaternion ℝ := ⟨x.1.imI, t, 0, 0⟩
  have hz : Quaternion.normSq z = 1 := by
    have h := equiv_normSq g x
    rw [hgt, hn] at h
    simpa [z, normSq, Quaternion.normSq_def', add_comm] using h
  let q : UnitQuaternion := ⟨star z, by simpa using hz⟩
  have hy : equiv quaternionReorientAut (0, z) = (⟨0, x.1.imI, t, 0⟩, 0) := by
    ext <;> simp [z]
  have hq : equiv (rotateIJ q) (equiv g x) = axisI := by
    rw [hgt, ← hy]
    simp only [rotateIJ, equiv_mul_apply, equiv_inv_apply, equiv_unitQuaternionAut]
    change equiv quaternionReorientAut (0, star z * z) = axisI
    rw [Quaternion.star_mul_self, hz]
    ext <;> simp [axisI]
  refine ⟨rotateIJ q * g, ?_, ?_⟩
  · simpa using (joined_one_rotateIJ q).mul hg
  · exact hq

/-- Preservation of the I coordinate follows from real-part preservation of
the product with I. It requires no additional inner-product structure. -/
theorem equiv_imI_of_fixI (g : Aut) (hg : equiv g axisI = axisI) (x : Space) :
    (equiv g x).1.imI = x.1.imI := by
  have h := congrArg (fun y : Space => y.1.re) (equiv_mul g axisI x)
  change (equiv g (mul axisI x)).1.re = (mul (equiv g axisI) (equiv g x)).1.re at h
  rw [equiv_re, hg] at h
  simpa [axisI, mul] using h.symm

/-- Fixing I and J forces an octonion automorphism to fix their entire
quaternion subalgebra pointwise. -/
theorem mem_quaternionFixer_of_fix_axes (g : Aut)
    (hi : equiv g axisI = axisI) (hj : equiv g axisJ = axisJ) :
    g ∈ quaternionSubalgebraFixer := by
  let k : Space := (⟨0, 0, 0, 1⟩, 0)
  have hik : mul axisI axisJ = k := by ext <;> norm_num [axisI, axisJ, k, mul]
  have hk : equiv g k = k := by
    rw [← hik, equiv_mul, hi, hj]
  intro a
  have ha : (a, (0 : Quaternion ℝ)) =
      a.re • one + a.imI • axisI + a.imJ • axisJ + a.imK • k := by
    ext <;> simp [one, axisI, axisJ, k]
  rw [ha, map_add, map_add, map_add, map_smul, map_smul, map_smul, map_smul,
    equiv_one, hi, hj, hk]

/-- Every actual octonion automorphism is joined to the identity: normalize
its images of I and J, then use the connected pointwise quaternion stabilizer. -/
theorem joined_one_aut (g : Aut) : Joined (1 : Aut) g := by
  obtain ⟨a, ha, hag⟩ := exists_map_to_I (equiv g axisI)
    (by simp [axisI]) (by rw [equiv_normSq]; norm_num [axisI, normSq, Quaternion.normSq_def'])
  have hai : equiv (a * g) axisI = axisI := hag
  obtain ⟨b, hb, hbi, hbj⟩ := exists_fixI_map_to_J (equiv (a * g) axisJ)
    (by simp [axisJ]) (by rw [equiv_imI_of_fixI _ hai]; rfl)
    (by rw [equiv_normSq]; norm_num [axisJ, normSq, Quaternion.normSq_def'])
  have hk : b * (a * g) ∈ quaternionSubalgebraFixer := by
    apply mem_quaternionFixer_of_fix_axes
    · rw [equiv_mul_apply, hai, hbi]
    · exact hbj
  obtain ⟨p⟩ := PathConnectedSpace.joined (1 : quaternionSubalgebraFixer)
    ⟨b * (a * g), hk⟩
  have hp : Joined (1 : Aut) (b * (a * g)) := ⟨p.map continuous_subtype_val⟩
  have hab : Joined (1 : Aut) (b * a) := by simpa using hb.mul ha
  simpa [mul_assoc] using hab.inv.mul hp

instance instPathConnectedSpaceAut : PathConnectedSpace Aut where
  nonempty := ⟨1⟩
  joined g h := (joined_one_aut g).symm.trans (joined_one_aut h)

theorem aut_connected : ConnectedSpace Aut := inferInstance

#check exists_map_to_I
#check exists_fixI_map_to_J
#check joined_one_aut
#check aut_connected

example : Joined (1 : Aut) quaternionExchangeAut := joined_one_aut _

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.exists_unitQuaternion_mul_norm
assert_pure_kernel PhysProof.Octonion.quaternionExchangeAut
assert_pure_kernel PhysProof.Octonion.joined_one_rotateIJ
assert_pure_kernel PhysProof.Octonion.exists_map_to_I
assert_pure_kernel PhysProof.Octonion.exists_fixI_map_to_J
assert_pure_kernel PhysProof.Octonion.joined_one_aut
assert_pure_kernel PhysProof.Octonion.instPathConnectedSpaceAut
assert_pure_kernel PhysProof.Octonion.aut_connected
#print axioms PhysProof.Octonion.joined_one_aut
#print axioms PhysProof.Octonion.aut_connected
