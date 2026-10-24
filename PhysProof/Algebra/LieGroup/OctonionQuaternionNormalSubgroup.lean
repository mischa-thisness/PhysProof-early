import PhysProof.Algebra.LieGroup.OctonionQuaternionFixerCenter
import PhysProof.Algebra.LieGroup.OctonionQuaternionConjugacy
import Mathlib.Topology.Algebra.OpenSubgroup

/-!
# Normal subgroups of the actual quaternion fixer

A normal subgroup of the concrete quaternion fixer containing a noncentral
element contains an explicit real-part neighborhood of identity. Products of
two members of a quaternion conjugacy class supply that neighborhood. Openness
is therefore a conclusion, and connectedness of the already constructed fixer
forces the subgroup to be the whole fixer. No connectedness, closedness or
openness of the subgroup is assumed. Full octonion-automorphism normal-subgroup
assembly remains separate.
-/

noncomputable section
open scoped Quaternion Topology

namespace PhysProof.Octonion

/-- Quaternion multiplication agrees with the concrete fixer multiplication. -/
theorem quaternionFixerEquiv_mul (q r s : UnitQuaternion)
    (hs : s.val = q.val * r.val) :
    quaternionFixerEquiv q * quaternionFixerEquiv r = quaternionFixerEquiv s := by
  apply Subtype.ext
  change unitQuaternionAut q * unitQuaternionAut r = unitQuaternionAut s
  apply aut_ext
  intro x
  simp [equiv_mul_apply, hs, mul_assoc]

/-- A genuine quaternion conjugator gives conjugation in the actual fixer. -/
theorem quaternionFixerEquiv_conj (q u r : UnitQuaternion)
    (h : u.val * q.val * star u.val = r.val) :
    quaternionFixerEquiv u * quaternionFixerEquiv q * (quaternionFixerEquiv u)⁻¹ =
      quaternionFixerEquiv r := by
  have hu : star u.val * u.val = 1 := by
    rw [Quaternion.star_mul_self, u.property]
    rfl
  have hmul : u.val * q.val = r.val * u.val := by
    have hh := congrArg (fun x : Quaternion ℝ => x * u.val) h
    simpa only [mul_assoc, hu, _root_.mul_one] using hh
  rw [mul_inv_eq_iff_eq_mul]
  apply Subtype.ext
  change unitQuaternionAut u * unitQuaternionAut q = unitQuaternionAut r * unitQuaternionAut u
  apply aut_ext
  intro x
  simp only [equiv_mul_apply, equiv_unitQuaternionAut]
  apply Prod.ext
  · rfl
  · change u.val * (q.val * x.2) = r.val * (u.val * x.2)
    rw [← mul_assoc, hmul, mul_assoc]

/-- Normal membership transfers between unit-quaternion parameters with equal
real parts, using the explicitly constructed unit conjugator. -/
theorem quaternionFixer_normal_mem_of_re_eq
    (M : Subgroup quaternionSubalgebraFixer) [M.Normal] (q r : UnitQuaternion)
    (hq : quaternionFixerEquiv q ∈ M) (hre : q.val.re = r.val.re) :
    quaternionFixerEquiv r ∈ M := by
  obtain ⟨u, hu⟩ := unitQuaternion_exists_conjugator_of_re_eq q r hre
  have h := (inferInstance : M.Normal).conj_mem _ hq (quaternionFixerEquiv u)
  rwa [quaternionFixerEquiv_conj q u r hu] at h

theorem unitQuaternion_re_sq_le_one (q : UnitQuaternion) : q.val.re ^ 2 ≤ 1 := by
  have h := q.property
  rw [Quaternion.normSq_def'] at h
  nlinarith [sq_nonneg q.val.imI, sq_nonneg q.val.imJ, sq_nonneg q.val.imK]

/-- A noncentral fixer parameter has strictly positive imaginary norm. -/
theorem quaternionFixer_noncentral_re_sq_lt_one (q : UnitQuaternion)
    (hq : quaternionFixerEquiv q ∉ Subgroup.center quaternionSubalgebraFixer) :
    q.val.re ^ 2 < 1 := by
  by_contra h
  have hr : q.val.re ^ 2 = 1 := le_antisymm (unitQuaternion_re_sq_le_one q) (le_of_not_gt h)
  have hn := q.property
  rw [Quaternion.normSq_def'] at hn
  have hi : q.val.imI = 0 := by
    nlinarith [sq_nonneg q.val.imI, sq_nonneg q.val.imJ, sq_nonneg q.val.imK]
  have hj : q.val.imJ = 0 := by
    nlinarith [sq_nonneg q.val.imJ, sq_nonneg q.val.imK]
  have hk : q.val.imK = 0 := by nlinarith [sq_nonneg q.val.imK]
  apply hq
  apply (quaternionFixer_mem_center_iff _).mpr
  rcases sq_eq_one_iff.mp hr with hr | hr
  · left
    have hval : q.val = 1 := by ext <;> simp [hr, hi, hj, hk]
    apply Subtype.ext
    apply aut_ext
    intro x
    change (x.1, q.val * x.2) = x
    simp [hval]
  · right
    have hval : q.val = -1 := by ext <;> simp [hr, hi, hj, hk]
    apply Subtype.ext
    change unitQuaternionAut q = gradingAut
    apply aut_ext
    intro x
    simp [hval, gradingAut, gradingEquiv]

/-- An explicit product of two unit quaternions with prescribed equal real
part reaches every real part strictly above the threshold 2*a^2-1. -/
theorem unitQuaternion_exists_product_re (a : ℝ) (ha : a ^ 2 < 1)
    (x : UnitQuaternion) (hx : 2 * a ^ 2 - 1 < x.val.re) :
    ∃ p r : UnitQuaternion, p.val.re = a ∧ r.val.re = a ∧
      (p.val * r.val).re = x.val.re := by
  let b := Real.sqrt (1 - a ^ 2)
  have hbpos : 0 < b := Real.sqrt_pos.mpr (by linarith)
  have hb2 : b ^ 2 = 1 - a ^ 2 := Real.sq_sqrt (by linarith)
  have hb2pos : 0 < b ^ 2 := sq_pos_of_pos hbpos
  let t := (x.val.re - a ^ 2) / b ^ 2
  have htmul : t * b ^ 2 = x.val.re - a ^ 2 := by
    dsimp [t]
    field_simp
  have hxle : x.val.re ≤ 1 := by nlinarith [unitQuaternion_re_sq_le_one x]
  have htlo : -1 < t := by nlinarith [htmul]
  have hthi : t ≤ 1 := by nlinarith [htmul]
  have ht2 : 0 ≤ 1 - t ^ 2 := by nlinarith
  have hsqrt : (Real.sqrt (1 - t ^ 2)) ^ 2 = 1 - t ^ 2 := Real.sq_sqrt ht2
  let v : Quaternion ℝ := realIQuaternion a b
  let w : Quaternion ℝ := ⟨a, -b * t, -b * Real.sqrt (1 - t ^ 2), 0⟩
  have hv : Quaternion.normSq v = 1 := by
    simp only [v, realIQuaternion, Quaternion.normSq_def']
    nlinarith [hb2]
  have hw : Quaternion.normSq w = 1 := by
    calc
      Quaternion.normSq w = a ^ 2 + b ^ 2 * (t ^ 2 + (Real.sqrt (1 - t ^ 2)) ^ 2) := by
        simp only [w, Quaternion.normSq_def']
        ring
      _ = a ^ 2 + b ^ 2 := by rw [hsqrt]; ring
      _ = 1 := by linarith [hb2]
  refine ⟨⟨v, hv⟩, ⟨w, hw⟩, rfl, rfl, ?_⟩
  change (v * w).re = x.val.re
  simp only [Quaternion.re_mul, v, w, realIQuaternion]
  nlinarith [htmul]

/-- A normal fixer subgroup containing a noncentral parameter contains the
entire explicit real-part region around identity. -/
theorem quaternionFixer_normal_contains_re_region
    (M : Subgroup quaternionSubalgebraFixer) [M.Normal] (q : UnitQuaternion)
    (hq : quaternionFixerEquiv q ∈ M)
    (hnc : quaternionFixerEquiv q ∉ Subgroup.center quaternionSubalgebraFixer)
    (x : UnitQuaternion) (hx : 2 * q.val.re ^ 2 - 1 < x.val.re) :
    quaternionFixerEquiv x ∈ M := by
  obtain ⟨p, r, hp, hr, hprod⟩ := unitQuaternion_exists_product_re q.val.re
    (quaternionFixer_noncentral_re_sq_lt_one q hnc) x hx
  have hpM := quaternionFixer_normal_mem_of_re_eq M q p hq hp.symm
  have hrM := quaternionFixer_normal_mem_of_re_eq M q r hq hr.symm
  let y : UnitQuaternion := ⟨p.val * r.val, by simp [map_mul, p.property, r.property]⟩
  have hy : quaternionFixerEquiv y ∈ M := by
    rw [← quaternionFixerEquiv_mul p r y rfl]
    exact M.mul_mem hpM hrM
  exact quaternionFixer_normal_mem_of_re_eq M y x hy hprod

/-- The real coordinate of the unique unit-quaternion fixer parameter. -/
def quaternionFixerRealPart (g : quaternionSubalgebraFixer) : ℝ :=
  (quaternionFixerEquiv.symm g).val.re

#check quaternionFixerRealPart

theorem continuous_quaternionFixerRealPart : Continuous quaternionFixerRealPart :=
  Quaternion.continuous_re.comp
    (continuous_subtype_val.comp continuous_quaternionFixerEquiv_symm)

@[simp] theorem quaternionFixerRealPart_one : quaternionFixerRealPart 1 = 1 := rfl

/-- The real-part region is an actual identity neighborhood, and the normal
subgroup contains it. Neither neighborhood containment nor openness is a premise. -/
theorem quaternionFixer_normal_contains_neighborhood
    (M : Subgroup quaternionSubalgebraFixer) [M.Normal] (q : UnitQuaternion)
    (hq : quaternionFixerEquiv q ∈ M)
    (hnc : quaternionFixerEquiv q ∉ Subgroup.center quaternionSubalgebraFixer) :
    {g | 2 * q.val.re ^ 2 - 1 < quaternionFixerRealPart g} ∈
        nhds (1 : quaternionSubalgebraFixer) ∧
      {g | 2 * q.val.re ^ 2 - 1 < quaternionFixerRealPart g} ⊆ (M : Set _) := by
  constructor
  · apply (isOpen_lt continuous_const continuous_quaternionFixerRealPart).mem_nhds
    change 2 * q.val.re ^ 2 - 1 < quaternionFixerRealPart 1
    rw [quaternionFixerRealPart_one]
    nlinarith [quaternionFixer_noncentral_re_sq_lt_one q hnc]
  · intro g hg
    have h := quaternionFixer_normal_contains_re_region M q hq hnc
      (quaternionFixerEquiv.symm g) hg
    simpa using h

/-- An actual normal subgroup of the quaternion fixer containing a noncentral
element is the whole fixer. Only the ambient fixer's earned connectedness is used. -/
theorem quaternionFixer_normal_noncentral_eq_top
    (M : Subgroup quaternionSubalgebraFixer) [M.Normal]
    (hM : ∃ g, g ∈ M ∧ g ∉ Subgroup.center quaternionSubalgebraFixer) : M = ⊤ := by
  obtain ⟨g, hg, hnc⟩ := hM
  let q := quaternionFixerEquiv.symm g
  have hq : quaternionFixerEquiv q = g := quaternionFixerEquiv.apply_symm_apply g
  obtain ⟨hU, hUM⟩ := quaternionFixer_normal_contains_neighborhood M q
    (hq.symm ▸ hg) (hq.symm ▸ hnc)
  have hopen : IsOpen (M : Set quaternionSubalgebraFixer) :=
    M.isOpen_of_mem_nhds (Filter.mem_of_superset hU hUM)
  have hclosed := M.isClosed_of_isOpen hopen
  have hall : (M : Set quaternionSubalgebraFixer) = Set.univ :=
    (show IsClopen (M : Set quaternionSubalgebraFixer) from ⟨hclosed, hopen⟩).eq_univ
      ⟨1, M.one_mem⟩
  apply SetLike.coe_injective
  exact hall

#check unitQuaternion_exists_product_re
#check quaternionFixer_normal_contains_neighborhood
#check quaternionFixer_normal_noncentral_eq_top

/-- The actual I parameter witnesses noncentrality in the concrete fixer. -/
theorem quaternionFixer_has_noncentral :
    ∃ g : quaternionSubalgebraFixer, g ∉ Subgroup.center quaternionSubalgebraFixer := by
  let q : UnitQuaternion :=
    ⟨realIQuaternion 0 1, by norm_num [realIQuaternion, Quaternion.normSq_def']⟩
  have hnc : quaternionFixerEquiv q ∉ Subgroup.center quaternionSubalgebraFixer := by
    intro hc
    rcases (quaternionFixer_mem_center_iff _).mp hc with he | he
    · have hh := congrArg (fun f : quaternionSubalgebraFixer => (equiv f.val (0, 1)).2.imI) he
      change (q.val * (1 : Quaternion ℝ)).imI = 0 at hh
      norm_num [q, realIQuaternion] at hh
    · have hh := congrArg (fun f : quaternionSubalgebraFixer => (equiv f.val (0, 1)).2.imI) he
      change (q.val * (1 : Quaternion ℝ)).imI = (- (1 : Quaternion ℝ)).imI at hh
      norm_num [q, realIQuaternion] at hh
  exact ⟨quaternionFixerEquiv q, hnc⟩

-- The complete normal-subgroup hypothesis has a concrete instance.
example : ∃ g : quaternionSubalgebraFixer,
    g ∈ (⊤ : Subgroup quaternionSubalgebraFixer) ∧
      g ∉ Subgroup.center quaternionSubalgebraFixer := by
  obtain ⟨g, hg⟩ := quaternionFixer_has_noncentral
  exact ⟨g, Subgroup.mem_top _, hg⟩

-- The identity lies strictly inside the explicitly constructed region for real part zero.
example : ∃ p r : UnitQuaternion, p.val.re = 0 ∧ r.val.re = 0 ∧ (p.val * r.val).re = 1 :=
  unitQuaternion_exists_product_re 0 (by norm_num) ⟨1, by simp⟩ (by norm_num)

-- Nonidentity alone does not suffice: the proper center contains grading.
example : quaternionFixerGrading ∈ Subgroup.center quaternionSubalgebraFixer ∧
    quaternionFixerGrading ≠ 1 ∧ Subgroup.center quaternionSubalgebraFixer ≠ ⊤ := by
  refine ⟨quaternionFixerGrading_mem_center, quaternionFixerGrading_ne_one, ?_⟩
  intro he
  obtain ⟨g, hg⟩ := quaternionFixer_has_noncentral
  apply hg
  rw [he]
  exact Subgroup.mem_top _

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.quaternionFixerEquiv_conj
assert_pure_kernel PhysProof.Octonion.quaternionFixer_normal_mem_of_re_eq
assert_pure_kernel PhysProof.Octonion.quaternionFixer_noncentral_re_sq_lt_one
assert_pure_kernel PhysProof.Octonion.unitQuaternion_exists_product_re
assert_pure_kernel PhysProof.Octonion.quaternionFixer_normal_contains_re_region
assert_pure_kernel PhysProof.Octonion.quaternionFixer_normal_contains_neighborhood
assert_pure_kernel PhysProof.Octonion.quaternionFixer_normal_noncentral_eq_top
assert_pure_kernel PhysProof.Octonion.quaternionFixer_has_noncentral
#print axioms PhysProof.Octonion.quaternionFixer_normal_noncentral_eq_top
