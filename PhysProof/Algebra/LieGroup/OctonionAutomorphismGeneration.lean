import PhysProof.Algebra.LieGroup.OctonionAutomorphismConnected

/-!
# Finite quaternion generation of the actual octonion automorphism group

The coordinate normalization is retained with its actual quaternion parameters.
Every automorphism is a product of six factors from three fixed conjugate
quaternion families. Consequently the pointwise quaternion stabilizer normally
generates the full group. Four explicit automorphisms also have trivial common
centralizer, so the center of the full group is trivial.

These are concrete algebraic results, not a simplicity theorem. In particular,
no assertion that every nontrivial normal subgroup meets the quaternion fixer
noncentrally is assumed or proved here.
-/

noncomputable section
open scoped Quaternion

namespace PhysProof.Octonion

/-- The two quaternion parameters in the reduction to the I,J plane. -/
theorem exists_twoFactor_reduce_to_IJ (x : Space) (hx : x.1.re = 0) :
    ∃ q r : UnitQuaternion, ∃ t : ℝ, 0 ≤ t ∧
      equiv (rotateFixingI r * unitQuaternionAut q) x = (⟨0, x.1.imI, t, 0⟩, 0) := by
  obtain ⟨q, hq⟩ := exists_unitQuaternion_mul_norm x.2
    (⟨0, 0, 1, 0⟩ : Quaternion ℝ) (by norm_num [Quaternion.normSq_def'])
  let y : Quaternion ℝ := ⟨x.1.imJ, x.1.imK, -‖x.2‖, 0⟩
  obtain ⟨r, hr⟩ := exists_unitQuaternion_mul_norm y 1 (by simp)
  have hfirst : equiv quaternionExchangeAut⁻¹ (equiv (unitQuaternionAut q) x) =
      (⟨0, x.1.imI, 0, 0⟩, y) := by
    rw [equiv_unitQuaternionAut, hq]
    ext <;> simp [hx, y]
  refine ⟨q, r, ‖y‖, norm_nonneg _, ?_⟩
  change equiv (quaternionExchangeAut * unitQuaternionAut r *
    quaternionExchangeAut⁻¹ * unitQuaternionAut q) x = _
  simp only [equiv_mul_apply]
  rw [hfirst, equiv_unitQuaternionAut, hr]
  ext <;> simp

/-- Two factors normalize a unit vector perpendicular to I while fixing I. -/
theorem exists_twoFactor_map_to_J (x : Space) (hx : x.1.re = 0)
    (hI : x.1.imI = 0) (hn : normSq x = 1) :
    ∃ q r : UnitQuaternion,
      equiv (rotateFixingI r * unitQuaternionAut q) x = axisJ := by
  obtain ⟨q, r, t, ht, hgt⟩ := exists_twoFactor_reduce_to_IJ x hx
  have ht2 : t ^ 2 = 1 := by
    have h := equiv_normSq (rotateFixingI r * unitQuaternionAut q) x
    rw [hgt, hn] at h
    simpa [normSq, Quaternion.normSq_def', hI] using h
  have ht1 : t = 1 := by nlinarith
  exact ⟨q, r, by simpa [axisJ, hI, ht1] using hgt⟩

/-- Three factors normalize any unit imaginary vector to I. -/
theorem exists_threeFactor_map_to_I (x : Space) (hx : x.1.re = 0)
    (hn : normSq x = 1) :
    ∃ q r s : UnitQuaternion,
      equiv (rotateIJ s * (rotateFixingI r * unitQuaternionAut q)) x = axisI := by
  obtain ⟨q, r, t, _, hgt⟩ := exists_twoFactor_reduce_to_IJ x hx
  let z : Quaternion ℝ := ⟨x.1.imI, t, 0, 0⟩
  have hz : Quaternion.normSq z = 1 := by
    have h := equiv_normSq (rotateFixingI r * unitQuaternionAut q) x
    rw [hgt, hn] at h
    simpa [z, normSq, Quaternion.normSq_def', add_comm] using h
  let s : UnitQuaternion := ⟨star z, by simpa using hz⟩
  have hy : equiv quaternionReorientAut (0, z) = (⟨0, x.1.imI, t, 0⟩, 0) := by
    ext <;> simp [z]
  refine ⟨q, r, s, ?_⟩
  rw [equiv_mul_apply, hgt, ← hy]
  simp only [rotateIJ, equiv_mul_apply, equiv_inv_apply, equiv_unitQuaternionAut]
  change equiv quaternionReorientAut (0, star z * z) = axisI
  rw [Quaternion.star_mul_self, hz]
  ext <;> simp [axisI]

/-- Every automorphism has a six-factor expression in the three explicit
quaternion families. No subgroup-generation premise is required. -/
theorem exists_sixFactor_decomposition (g : Aut) :
    ∃ q₁ q₂ q₃ q₄ q₅ q₆ : UnitQuaternion,
      g = (rotateIJ q₃ * (rotateFixingI q₂ * unitQuaternionAut q₁))⁻¹ *
        (rotateFixingI q₅ * unitQuaternionAut q₄)⁻¹ * unitQuaternionAut q₆ := by
  obtain ⟨q₁, q₂, q₃, ha⟩ := exists_threeFactor_map_to_I (equiv g axisI)
    (by simp [axisI]) (by rw [equiv_normSq]; norm_num [axisI, normSq, Quaternion.normSq_def'])
  let a := rotateIJ q₃ * (rotateFixingI q₂ * unitQuaternionAut q₁)
  have hai : equiv (a * g) axisI = axisI := ha
  obtain ⟨q₄, q₅, hb⟩ := exists_twoFactor_map_to_J (equiv (a * g) axisJ)
    (by simp [axisJ]) (by rw [equiv_imI_of_fixI _ hai]; rfl)
    (by rw [equiv_normSq]; norm_num [axisJ, normSq, Quaternion.normSq_def'])
  let b := rotateFixingI q₅ * unitQuaternionAut q₄
  have hbi : equiv b axisI = axisI := by
    change equiv (rotateFixingI q₅) (equiv (unitQuaternionAut q₄) axisI) = axisI
    rw [unitQuaternionAut_axisI, rotateFixingI_axisI]
  have hk : b * (a * g) ∈ quaternionSubalgebraFixer := by
    apply mem_quaternionFixer_of_fix_axes
    · rw [equiv_mul_apply, hai, hbi]
    · exact hb
  obtain ⟨q₆, hq₆⟩ := (mem_quaternionSubalgebraFixer_iff _).mp hk
  refine ⟨q₁, q₂, q₃, q₄, q₅, q₆, ?_⟩
  change g = a⁻¹ * b⁻¹ * unitQuaternionAut q₆
  rw [← hq₆]
  group

/-- Containing the concrete quaternion fixer forces a normal subgroup to be
the whole automorphism group, by the six-factor expression. -/
theorem normal_eq_top_of_quaternionFixer_le (N : Subgroup Aut) [N.Normal]
    (hN : quaternionSubalgebraFixer ≤ N) : N = ⊤ := by
  have hF (q : UnitQuaternion) : unitQuaternionAut q ∈ N := hN (unitQuaternionAut_mem q)
  have hB (q : UnitQuaternion) : rotateFixingI q ∈ N :=
    (inferInstance : N.Normal).conj_mem _ (hF q) quaternionExchangeAut
  have hC (q : UnitQuaternion) : rotateIJ q ∈ N :=
    (inferInstance : N.Normal).conj_mem _ (hF q) quaternionReorientAut
  apply top_unique
  intro g _
  obtain ⟨q₁, q₂, q₃, q₄, q₅, q₆, rfl⟩ := exists_sixFactor_decomposition g
  exact N.mul_mem (N.mul_mem
    (N.inv_mem (N.mul_mem (hC q₃) (N.mul_mem (hB q₂) (hF q₁))))
    (N.inv_mem (N.mul_mem (hB q₅) (hF q₄)))) (hF q₆)

/-- The pointwise quaternion stabilizer normally generates actual Aut. -/
theorem normalClosure_quaternionFixer_eq_top :
    Subgroup.normalClosure (quaternionSubalgebraFixer : Set Aut) = ⊤ :=
  normal_eq_top_of_quaternionFixer_le _ Subgroup.le_normalClosure

private theorem equiv_of_commute (g h : Aut) (hgh : Commute g h) (x : Space) :
    equiv g (equiv h x) = equiv h (equiv g x) :=
  congrArg (fun f : Aut => equiv f x) hgh.eq

/-- Four explicitly constructed automorphisms have trivial common centralizer. -/
theorem eq_one_of_commute_coordinate_auts (g : Aut)
    (hgrade : Commute g gradingAut) (hhalf : Commute g halfTurnAut)
    (hcycle : Commute g cycleAut) (hexchange : Commute g quaternionExchangeAut) : g = 1 := by
  have hgr := equiv_of_commute g gradingAut hgrade axisI
  have hht := equiv_of_commute g halfTurnAut hhalf axisI
  have hgI : equiv gradingAut axisI = axisI := by simp [gradingAut, gradingEquiv, axisI]
  have hhI : equiv halfTurnAut axisI = axisI := by
    ext <;> simp [halfTurnAut, ofQuaternionAutomorphism, quaternionHalfTurn, axisI]
  rw [hgI] at hgr
  rw [hhI] at hht
  have hr := equiv_re g axisI
  have hn := equiv_normSq g axisI
  have hIform : ∃ a : ℝ, equiv g axisI = a • axisI := by
    have hg2 : (equiv g axisI).2 = -(equiv g axisI).2 := by
      exact congrArg Prod.snd hgr
    have hJ : (equiv g axisI).1.imJ = -(equiv g axisI).1.imJ :=
      congrArg (fun x : Space => x.1.imJ) hht
    have hK : (equiv g axisI).1.imK = -(equiv g axisI).1.imK :=
      congrArg (fun x : Space => x.1.imK) hht
    refine ⟨(equiv g axisI).1.imI, ?_⟩
    have h2r := congrArg QuaternionAlgebra.re hg2
    have h2i := congrArg QuaternionAlgebra.imI hg2
    have h2j := congrArg QuaternionAlgebra.imJ hg2
    have h2k := congrArg QuaternionAlgebra.imK hg2
    change (equiv g axisI).2.re = -(equiv g axisI).2.re at h2r
    change (equiv g axisI).2.imI = -(equiv g axisI).2.imI at h2i
    change (equiv g axisI).2.imJ = -(equiv g axisI).2.imJ at h2j
    change (equiv g axisI).2.imK = -(equiv g axisI).2.imK at h2k
    ext <;> simp [axisI] at * <;> linarith
  obtain ⟨a, hIa⟩ := hIform
  have hJa : equiv g axisJ = a • axisJ := by
    have h := equiv_of_commute g cycleAut hcycle axisI
    change equiv g axisJ = equiv cycleAut (equiv g axisI) at h
    rw [hIa, map_smul] at h
    exact h
  let axisK : Space := (⟨0, 0, 0, 1⟩, 0)
  have hKa : equiv g axisK = a • axisK := by
    have h := equiv_of_commute g cycleAut hcycle axisJ
    change equiv g axisK = equiv cycleAut (equiv g axisJ) at h
    rw [hJa, map_smul] at h
    exact h
  have ha2 : a ^ 2 = 1 := by
    rw [hIa] at hn
    simpa [normSq, axisI, Quaternion.normSq_def', pow_two] using hn
  have haa : a = a ^ 2 := by
    have h := equiv_mul g axisI axisJ
    have hm : mul axisI axisJ = axisK := by ext <;> norm_num [axisI, axisJ, axisK, mul]
    rw [hm, hKa, hIa, hJa] at h
    have hc := congrArg (fun x : Space => x.1.imK) h
    simpa [axisI, axisJ, axisK, mul, pow_two] using hc
  have ha : a = 1 := by linarith
  have hfix : g ∈ quaternionSubalgebraFixer :=
    mem_quaternionFixer_of_fix_axes g (by simpa [ha] using hIa) (by simpa [ha] using hJa)
  obtain ⟨q, rfl⟩ := (mem_quaternionSubalgebraFixer_iff g).mp hfix
  have hl := equiv_of_commute (unitQuaternionAut q) quaternionExchangeAut hexchange axisJ
  have hq : q.val = 1 := by
    have h := congrArg (fun x : Space => x.2) hl
    simp only [axisJ, equiv_quaternionExchangeAut, Quaternion.re_zero, Quaternion.imI_zero,
      Quaternion.imJ_zero, neg_zero, Quaternion.imK_zero, equiv_unitQuaternionAut,
      MulZeroClass.mul_zero] at h
    change q.val * (1 : Quaternion ℝ) = 1 at h
    simpa using h
  apply aut_ext
  intro x
  change (x.1, q.val * x.2) = x
  simp [hq]

/-- The concrete octonion automorphism group has trivial center. -/
theorem center_aut_eq_bot : Subgroup.center Aut = ⊥ := by
  apply bot_unique
  intro g hg
  rw [Subgroup.mem_bot]
  apply eq_one_of_commute_coordinate_auts
  all_goals exact (Subgroup.mem_center_iff.mp hg _).symm

#check exists_sixFactor_decomposition
#check normalClosure_quaternionFixer_eq_top
#check center_aut_eq_bot

-- The generation statement applies to the explicit exchange automorphism.
example : ∃ q₁ q₂ q₃ q₄ q₅ q₆ : UnitQuaternion,
    quaternionExchangeAut = (rotateIJ q₃ * (rotateFixingI q₂ * unitQuaternionAut q₁))⁻¹ *
      (rotateFixingI q₅ * unitQuaternionAut q₄)⁻¹ * unitQuaternionAut q₆ :=
  exists_sixFactor_decomposition _

-- The normally generating subgroup is nontrivial and proper.
example : quaternionSubalgebraFixer ≠ ⊥ := by
  intro h
  have hg : gradingAut ∈ quaternionSubalgebraFixer := by
    intro a
    simp [gradingAut, gradingEquiv]
  rw [h, Subgroup.mem_bot] at hg
  exact gradingAut_ne_one hg

example : quaternionExchangeAut ∉ quaternionSubalgebraFixer := by
  intro h
  have hj := h (⟨0, 0, 1, 0⟩ : Quaternion ℝ)
  have hc := congrArg (fun x : Space => x.1.imJ) hj
  norm_num at hc

example : gradingAut ∉ Subgroup.center Aut := by
  rw [center_aut_eq_bot, Subgroup.mem_bot]
  exact gradingAut_ne_one

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.exists_twoFactor_reduce_to_IJ
assert_pure_kernel PhysProof.Octonion.exists_threeFactor_map_to_I
assert_pure_kernel PhysProof.Octonion.exists_sixFactor_decomposition
assert_pure_kernel PhysProof.Octonion.normal_eq_top_of_quaternionFixer_le
assert_pure_kernel PhysProof.Octonion.normalClosure_quaternionFixer_eq_top
assert_pure_kernel PhysProof.Octonion.eq_one_of_commute_coordinate_auts
assert_pure_kernel PhysProof.Octonion.center_aut_eq_bot
#print axioms PhysProof.Octonion.exists_sixFactor_decomposition
#print axioms PhysProof.Octonion.normalClosure_quaternionFixer_eq_top
#print axioms PhysProof.Octonion.center_aut_eq_bot
