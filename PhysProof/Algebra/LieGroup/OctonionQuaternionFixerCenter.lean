import PhysProof.Algebra.LieGroup.OctonionQuaternionCommutator
import Mathlib.GroupTheory.Subgroup.Center

/-!
# The finite center of the quaternion fixer

The actual pointwise quaternion fixer has exactly two central elements: identity
and the grading involution. A nonconstant path in its intersection with a
subgroup therefore contains a noncentral element, even when its endpoint is the
central grading involution. No connectedness of the intersection is assumed.
This supplies the noncentral input for a later normal-subgroup classification;
that classification and simplicity are not asserted here.
-/

noncomputable section
open scoped Quaternion

namespace PhysProof.Octonion

/-- The grading involution as an element of the actual quaternion fixer. -/
def quaternionFixerGrading : quaternionSubalgebraFixer :=
  ⟨gradingAut, by intro a; simp [gradingAut, gradingEquiv]⟩

#check quaternionFixerGrading

theorem quaternionFixerGrading_ne_one : quaternionFixerGrading ≠ 1 := by
  intro h
  exact gradingAut_ne_one (congrArg Subtype.val h)

/-- Grading is central in the fixer, although it is not the identity. -/
theorem quaternionFixerGrading_mem_center :
    quaternionFixerGrading ∈ Subgroup.center quaternionSubalgebraFixer := by
  rw [Subgroup.mem_center_iff]
  intro g
  obtain ⟨q, hq⟩ := mem_quaternionSubalgebraFixer_iff g.val |>.mp g.property
  apply Subtype.ext
  change g.val * gradingAut = gradingAut * g.val
  rw [hq]
  apply aut_ext
  intro x
  simp [equiv_mul_apply, gradingAut, gradingEquiv]

/-- The center of the concrete quaternion fixer consists exactly of identity
and grading. Two coordinate commutations suffice for the forward implication. -/
theorem quaternionFixer_mem_center_iff (g : quaternionSubalgebraFixer) :
    g ∈ Subgroup.center quaternionSubalgebraFixer ↔
      g = 1 ∨ g = quaternionFixerGrading := by
  constructor
  · intro hg
    obtain ⟨q, hq⟩ := mem_quaternionSubalgebraFixer_iff g.val |>.mp g.property
    have hcomm (r : UnitQuaternion) : r.val * q.val = q.val * r.val := by
      have h := Subgroup.mem_center_iff.mp hg (quaternionFixerEquiv r)
      have hh := congrArg (fun f : quaternionSubalgebraFixer => (equiv f.val (0, 1)).2) h
      change (equiv (unitQuaternionAut r * g.val) (0, 1)).2 =
        (equiv (g.val * unitQuaternionAut r) (0, 1)).2 at hh
      simpa [equiv_mul_apply, hq] using hh
    let i : Quaternion ℝ := ⟨0, 1, 0, 0⟩
    let j : Quaternion ℝ := ⟨0, 0, 1, 0⟩
    have hi := hcomm ⟨i, by norm_num [i, Quaternion.normSq_def']⟩
    have hj := hcomm ⟨j, by norm_num [j, Quaternion.normSq_def']⟩
    have hiJ : -q.val.imK = q.val.imK := by
      simpa [i] using congrArg (fun x : Quaternion ℝ => x.imJ) hi
    have hiK : q.val.imJ = -q.val.imJ := by
      simpa [i] using congrArg (fun x : Quaternion ℝ => x.imK) hi
    have hjK : -q.val.imI = q.val.imI := by
      simpa [j] using congrArg (fun x : Quaternion ℝ => x.imK) hj
    have hI : q.val.imI = 0 := by linarith
    have hJ : q.val.imJ = 0 := by linarith
    have hK : q.val.imK = 0 := by linarith
    have hr : q.val.re ^ 2 = 1 := by
      simpa [Quaternion.normSq_def', hI, hJ, hK] using q.property
    rcases sq_eq_one_iff.mp hr with hr | hr
    · left
      have hval : q.val = 1 := by ext <;> simp [hr, hI, hJ, hK]
      apply Subtype.ext
      change g.val = 1
      rw [hq]
      apply aut_ext
      intro x
      change (x.1, q.val * x.2) = x
      simp [hval]
    · right
      have hval : q.val = -1 := by ext <;> simp [hr, hI, hJ, hK]
      apply Subtype.ext
      change g.val = gradingAut
      rw [hq]
      apply aut_ext
      intro x
      simp [hval, gradingAut, gradingEquiv]
  · rintro (rfl | rfl)
    · exact (Subgroup.center quaternionSubalgebraFixer).one_mem
    · exact quaternionFixerGrading_mem_center

/-- A path in the actual intersection with distinct endpoints cannot remain
in the two-point center. Its noncentral point need not be its endpoint. -/
theorem exists_noncentral_of_joined_ne_one (N : Subgroup Aut)
    (k : ↥(N ⊓ quaternionSubalgebraFixer)) (hk : k ≠ 1)
    (hp : Joined (1 : ↥(N ⊓ quaternionSubalgebraFixer)) k) :
    ∃ f : quaternionSubalgebraFixer,
      f.val ∈ N ∧ f ∉ Subgroup.center quaternionSubalgebraFixer := by
  obtain ⟨p⟩ := hp
  let incl : ↥(N ⊓ quaternionSubalgebraFixer) → quaternionSubalgebraFixer :=
    fun x => ⟨x.val, x.property.2⟩
  have hc : Continuous incl := continuous_subtype_val.subtype_mk _
  let q := p.map hc
  by_contra h
  push Not at h
  have hsubset : Set.range q ⊆ {1, quaternionFixerGrading} := by
    rintro f ⟨t, rfl⟩
    have hf : q t ∈ Subgroup.center quaternionSubalgebraFixer := h (q t) (p t).property.1
    simpa only [Set.mem_insert_iff, Set.mem_singleton_iff] using
      (quaternionFixer_mem_center_iff (q t)).mp hf
  have hfinite : (Set.range q).Finite :=
    ((Set.finite_singleton quaternionFixerGrading).insert 1).subset hsubset
  have hne : incl 1 ≠ incl k := by
    intro he
    apply hk
    apply Subtype.ext
    exact (congrArg Subtype.val he).symm
  have hinfinite : (Set.range q).Infinite :=
    (isPreconnected_range q.continuous).infinite_of_nontrivial
      ⟨incl 1, q.source_mem_range, incl k, q.target_mem_range, hne⟩
  exact hinfinite hfinite

/-- Every nontrivial connected normal subgroup of actual octonion
automorphisms has a noncentral element in the quaternion fixer. -/
theorem exists_noncentral_quaternion_inter (N : Subgroup Aut) [N.Normal]
    [ConnectedSpace N] (hN : N ≠ ⊥) :
    ∃ f : quaternionSubalgebraFixer,
      f.val ∈ N ∧ f ∉ Subgroup.center quaternionSubalgebraFixer := by
  obtain ⟨k, hk, hp⟩ := exists_joined_ne_one_quaternion_inter N hN
  exact exists_noncentral_of_joined_ne_one N k hk hp

#check quaternionFixer_mem_center_iff
#check exists_noncentral_of_joined_ne_one
#check exists_noncentral_quaternion_inter

-- The endpoint may be central and nonidentity at the same time.
example : quaternionFixerGrading ≠ 1 ∧
    quaternionFixerGrading ∈ Subgroup.center quaternionSubalgebraFixer :=
  ⟨quaternionFixerGrading_ne_one, quaternionFixerGrading_mem_center⟩

-- A path ending at central grading still has a noncentral intermediate point.
example : ∃ f : quaternionSubalgebraFixer,
    f.val ∈ quaternionSubalgebraFixer ∧ f ∉ Subgroup.center quaternionSubalgebraFixer := by
  let incl : quaternionSubalgebraFixer →
      ↥(quaternionSubalgebraFixer ⊓ quaternionSubalgebraFixer) :=
    fun f => ⟨f.val, f.property, f.property⟩
  have hc : Continuous incl := continuous_subtype_val.subtype_mk _
  obtain ⟨p⟩ := PathConnectedSpace.joined (1 : quaternionSubalgebraFixer) quaternionFixerGrading
  apply exists_noncentral_of_joined_ne_one quaternionSubalgebraFixer (incl quaternionFixerGrading)
  · intro h
    exact gradingAut_ne_one (congrArg Subtype.val h)
  · exact ⟨p.map hc⟩

-- The normal connected endpoint is instantiated on the whole actual group.
example : ∃ f : quaternionSubalgebraFixer, f ∉ Subgroup.center quaternionSubalgebraFixer := by
  letI : ConnectedSpace (⊤ : Subgroup Aut) :=
    Subtype.connectedSpace (show IsConnected (↑(⊤ : Subgroup Aut) : Set Aut) from
      isConnected_univ)
  have htop : (⊤ : Subgroup Aut) ≠ ⊥ := by
    intro h
    have hg : gradingAut ∈ (⊤ : Subgroup Aut) := Subgroup.mem_top _
    rw [h, Subgroup.mem_bot] at hg
    exact gradingAut_ne_one hg
  obtain ⟨f, _, hf⟩ := exists_noncentral_quaternion_inter ⊤ htop
  exact ⟨f, hf⟩

-- The bottom subgroup cannot satisfy the conclusion.
example : ¬ ∃ f : quaternionSubalgebraFixer,
    f.val ∈ (⊥ : Subgroup Aut) ∧ f ∉ Subgroup.center quaternionSubalgebraFixer := by
  rintro ⟨f, hf, hc⟩
  have he : f = 1 := Subtype.ext (Subgroup.mem_bot.mp hf)
  exact hc (he ▸ (Subgroup.center quaternionSubalgebraFixer).one_mem)

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.quaternionFixerGrading_mem_center
assert_pure_kernel PhysProof.Octonion.quaternionFixer_mem_center_iff
assert_pure_kernel PhysProof.Octonion.exists_noncentral_of_joined_ne_one
assert_pure_kernel PhysProof.Octonion.exists_noncentral_quaternion_inter
#print axioms PhysProof.Octonion.quaternionFixer_mem_center_iff
#print axioms PhysProof.Octonion.exists_noncentral_quaternion_inter
