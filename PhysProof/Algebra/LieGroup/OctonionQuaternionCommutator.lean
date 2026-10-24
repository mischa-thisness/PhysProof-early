import PhysProof.Algebra.LieGroup.OctonionNormalSubgroupElements
import Mathlib.GroupTheory.Commutator.Basic

/-!
# Quaternion-fixer commutators in actual octonion automorphism subgroups

Setwise preservation of the standard quaternion subalgebra normalizes its
pointwise fixer. The coordinate centralizer calculation below isolates the
order-three exception to using that fixer and its quaternion-exchange conjugate.
The commutator paths lie in the actual subgroup intersection and yield a
nonidentity element joined to one there. Connectedness of the intersection is
not assumed, and the full simplicity theorem remains a separate obligation.
-/

noncomputable section
open scoped Quaternion commutatorElement

namespace PhysProof.Octonion

private theorem commute_equiv (g h : Aut) (hgh : Commute g h) (x : Space) :
    equiv g (equiv h x) = equiv h (equiv g x) :=
  congrArg (fun f : Aut => equiv f x) hgh.eq

private theorem quaternion_eq_zero_of_eq_neg (q : Quaternion ℝ) (h : q = -q) : q = 0 := by
  have hr := congrArg (fun x : Quaternion ℝ => x.re) h
  have hi := congrArg (fun x : Quaternion ℝ => x.imI) h
  have hj := congrArg (fun x : Quaternion ℝ => x.imJ) h
  have hk := congrArg (fun x : Quaternion ℝ => x.imK) h
  simp only [Quaternion.re_neg, Quaternion.imI_neg, Quaternion.imJ_neg,
    Quaternion.imK_neg] at hr hi hj hk
  ext <;> simp <;> linarith

private theorem unitQuaternionAut_neg_one :
    unitQuaternionAut ⟨-1, by simp⟩ = gradingAut := by
  apply aut_ext
  intro x
  simp [gradingAut, gradingEquiv]

/-- The complete action of an automorphism centralizing the pointwise fixer
is determined by a genuine unit quaternion, acting on the right in the second
summand and by conjugation in the first. -/
theorem centralizer_quaternionFixer_action (g : Aut)
    (hg : ∀ q : UnitQuaternion, Commute g (unitQuaternionAut q)) :
    ∃ q : UnitQuaternion, ∀ a b : Quaternion ℝ,
      equiv g (a, b) = (star q.val * a * q.val, b * q.val) := by
  have hgrade : Commute g gradingAut := by
    rw [← unitQuaternionAut_neg_one]
    exact hg _
  have hH (a : Quaternion ℝ) : (equiv g (a, 0)).2 = 0 := by
    apply quaternion_eq_zero_of_eq_neg
    simpa [gradingAut, gradingEquiv] using
      congrArg Prod.snd (commute_equiv g gradingAut hgrade (a, 0))
  have hL : (equiv g (0, 1)).1 = 0 := by
    apply quaternion_eq_zero_of_eq_neg
    have h := congrArg Prod.fst (commute_equiv g gradingAut hgrade (0, 1))
    change (equiv g (0, -1)).1 = (equiv g (0, 1)).1 at h
    rw [show ((0, -1) : Space) = -(0, 1) by simp, map_neg] at h
    exact h.symm
  let q : Quaternion ℝ := (equiv g (0, 1)).2
  have hq : Quaternion.normSq q = 1 := by
    have hn := equiv_normSq g (0, 1)
    simpa [normSq, hL, q] using hn
  have hd : equiv g (0, 1) = (0, q) := Prod.ext hL rfl
  have hu (s : UnitQuaternion) : equiv g (0, s.val) = (0, s.val * q) := by
    have h := commute_equiv g (unitQuaternionAut s) (hg s) (0, 1)
    simpa [hd] using h
  have hb (b : Quaternion ℝ) : equiv g (0, b) = (0, b * q) := by
    let i : Quaternion ℝ := ⟨0, 1, 0, 0⟩
    let j : Quaternion ℝ := ⟨0, 0, 1, 0⟩
    let k : Quaternion ℝ := ⟨0, 0, 0, 1⟩
    have hi := hu ⟨i, by norm_num [i, Quaternion.normSq_def']⟩
    have hj := hu ⟨j, by norm_num [j, Quaternion.normSq_def']⟩
    have hk := hu ⟨k, by norm_num [k, Quaternion.normSq_def']⟩
    have he : ((0, b) : Space) = b.re • (0, 1) + b.imI • (0, i) +
        b.imJ • (0, j) + b.imK • (0, k) := by ext <;> simp [i, j, k]
    rw [he, map_add, map_add, map_add, map_smul, map_smul, map_smul, map_smul,
      hd, hi, hj, hk]
    ext <;> simp [i, j, k] <;> ring
  have hqa (a : Quaternion ℝ) : q * (equiv g (a, 0)).1 = a * q := by
    have h := equiv_mul g (a, 0) (0, 1)
    have hm : mul (a, 0) (0, 1) = (0, a) := by simp [mul]
    rw [hm, hb, hd] at h
    simpa [mul] using (congrArg Prod.snd h).symm
  have hqstar : star q * q = 1 := by rw [Quaternion.star_mul_self, hq]; rfl
  have ha (a : Quaternion ℝ) : equiv g (a, 0) = (star q * a * q, 0) := by
    apply Prod.ext
    · have h := congrArg (fun x : Quaternion ℝ => star q * x) (hqa a)
      simpa only [← mul_assoc, hqstar, _root_.one_mul] using h
    · exact hH a
  refine ⟨⟨q, hq⟩, ?_⟩
  intro a b
  have he : ((a, b) : Space) = (a, 0) + (0, b) := by simp
  rw [he, map_add, ha, hb]
  simp

/-- A quaternion in the real-I plane. -/
def realIQuaternion (c s : ℝ) : Quaternion ℝ := ⟨c, s, 0, 0⟩

#check realIQuaternion

/-- Fixing I restricts the centralizer quaternion to the real-I plane. -/
theorem centralizer_fixI_action (g : Aut) (hI : equiv g axisI = axisI)
    (hg : ∀ q : UnitQuaternion, Commute g (unitQuaternionAut q)) :
    ∃ c s : ℝ, c ^ 2 + s ^ 2 = 1 ∧
      ∀ a b : Quaternion ℝ, equiv g (a, b) =
        (star (realIQuaternion c s) * a * realIQuaternion c s,
          b * realIQuaternion c s) := by
  obtain ⟨q, hq⟩ := centralizer_quaternionFixer_action g hg
  have hnorm : q.val * star q.val = 1 := by
    rw [Quaternion.self_mul_star, q.property]
    rfl
  have h := hq ⟨0, 1, 0, 0⟩ 0
  change equiv g axisI = _ at h
  rw [hI] at h
  have hi := congrArg (fun x : Space => q.val * x.1) h
  have hcomm : q.val * axisI.1 = axisI.1 * q.val := by
    simpa only [axisI, ← mul_assoc, hnorm, _root_.one_mul] using hi
  have hj : q.val.imK = -q.val.imK := by
    simpa [axisI] using congrArg (fun x : Quaternion ℝ => x.imJ) hcomm
  have hk : -q.val.imJ = q.val.imJ := by
    simpa [axisI] using congrArg (fun x : Quaternion ℝ => x.imK) hcomm
  have hqj : q.val.imJ = 0 := by linarith
  have hqk : q.val.imK = 0 := by linarith
  have he : q.val = realIQuaternion q.val.re q.val.imI := by
    ext <;> simp [realIQuaternion, hqj, hqk]
  refine ⟨q.val.re, q.val.imI, ?_, ?_⟩
  · simpa [Quaternion.normSq_def', hqj, hqk, pow_two] using q.property
  · intro a b
    exact (hq a b).trans (congrArg (fun r : Quaternion ℝ => (star r * a * r, b * r)) he)

/-- Exchanging J and the doubling unit preserves the quaternion summand for
an I-fixing automorphism centralizing the quaternion fixer. -/
theorem exchange_preserves_quaternion_of_centralizer (g : Aut)
    (hI : equiv g axisI = axisI)
    (hg : ∀ q : UnitQuaternion, Commute g (unitQuaternionAut q)) :
    ∀ x : Space,
      (equiv (quaternionExchangeAut * g * quaternionExchangeAut⁻¹) x).2 = 0 ↔ x.2 = 0 := by
  obtain ⟨c, s, _, hform⟩ := centralizer_fixI_action g hI hg
  apply quaternion_preservation_iff
  apply quaternion_preserved_of_axes
  · change (equiv quaternionExchangeAut
      (equiv g (equiv quaternionExchangeAut⁻¹ axisI))).2 = 0
    rw [show equiv quaternionExchangeAut⁻¹ axisI = axisI by ext <;> simp [axisI], hI]
    ext <;> simp [axisI]
  · change (equiv quaternionExchangeAut
      (equiv g (equiv quaternionExchangeAut⁻¹ axisJ))).2 = 0
    rw [show equiv quaternionExchangeAut⁻¹ axisJ = (0, 1) by ext <;> simp [axisJ], hform]
    ext <;> simp [realIQuaternion]

/-- The only obstruction to noncommutation with both concrete fixer families
has cube one. This is an actual coordinate calculation, not a simplicity input. -/
theorem cube_eq_one_of_fixI_commute_fixers (g : Aut)
    (hI : equiv g axisI = axisI)
    (hg : ∀ q : UnitQuaternion, Commute g (unitQuaternionAut q))
    (hp : ∀ q : UnitQuaternion,
      Commute (quaternionExchangeAut * g * quaternionExchangeAut⁻¹) (unitQuaternionAut q)) :
    g ^ 3 = 1 := by
  obtain ⟨c, s, hn, hform⟩ := centralizer_fixI_action g hI hg
  let p := quaternionExchangeAut * g * quaternionExchangeAut⁻¹
  let j : Quaternion ℝ := ⟨0, 0, 1, 0⟩
  have hL : equiv p (0, 1) = (0, realIQuaternion (c ^ 2 - s ^ 2) (-2 * c * s)) := by
    simp only [p, equiv_mul_apply, equiv_quaternionExchangeAut_inv]
    rw [hform]
    ext <;> simp [realIQuaternion] <;> ring
  have hJ : equiv p (0, j) = (0, (⟨0, 0, c, -s⟩ : Quaternion ℝ)) := by
    simp only [p, equiv_mul_apply, equiv_quaternionExchangeAut_inv]
    rw [hform]
    ext <;> simp [realIQuaternion, j]
  have hc := commute_equiv p (unitQuaternionAut ⟨j, by norm_num [j, Quaternion.normSq_def']⟩)
    (hp _) (0, 1)
  simp only [equiv_unitQuaternionAut, _root_.mul_one] at hc
  rw [hJ, hL] at hc
  have hcr : c = c ^ 2 - s ^ 2 := by
    simpa [realIQuaternion, j] using congrArg (fun x : Space => x.2.imJ) hc
  have hci : -s = 2 * c * s := by
    simpa [realIQuaternion, j] using congrArg (fun x : Space => x.2.imK) hc
  let q := realIQuaternion c s
  have hq2 : q * q = star q := by
    ext <;> simp [q, realIQuaternion] <;> nlinarith
  have hqn : Quaternion.normSq q = 1 := by
    simpa [q, realIQuaternion, Quaternion.normSq_def', pow_two] using hn
  have hq3 : q * q * q = 1 := by
    rw [hq2, Quaternion.star_mul_self, hqn]
    rfl
  have hs3 : star q * star q * star q = 1 := by
    have h := congrArg star hq3
    simpa only [star_mul, star_one, ← mul_assoc] using h
  apply aut_ext
  rintro ⟨a, b⟩
  have hg3 : g ^ 3 = g * g * g := by simp [pow_succ]
  rw [hg3, equiv_mul_apply, equiv_mul_apply, hform, hform, hform]
  change (star q * (star q * (star q * a * q) * q) * q, ((b * q) * q) * q) = (a, b)
  apply Prod.ext
  · calc
      star q * (star q * (star q * a * q) * q) * q =
          (star q * star q * star q) * a * (q * q * q) := by simp only [mul_assoc]
      _ = a := by rw [hs3, hq3]; simp
  · calc
      ((b * q) * q) * q = b * (q * q * q) := by simp only [mul_assoc]
      _ = b := by rw [hq3]; simp

private theorem quaternion_preservation_inv (g : Aut)
    (hH : ∀ x : Space, (equiv g x).2 = 0 ↔ x.2 = 0) (x : Space) :
    (equiv g⁻¹ x).2 = 0 ↔ x.2 = 0 := by
  have h := hH (equiv g⁻¹ x)
  rw [← equiv_mul_apply, mul_inv_cancel] at h
  exact h.symm

private theorem quaternion_fixer_conj_mem (g h : Aut)
    (hH : ∀ x : Space, (equiv g x).2 = 0 ↔ x.2 = 0)
    (hh : h ∈ quaternionSubalgebraFixer) :
    g * h * g⁻¹ ∈ quaternionSubalgebraFixer := by
  intro a
  have hx : (equiv g⁻¹ (a, 0)).2 = 0 :=
    (quaternion_preservation_inv g hH (a, 0)).mpr rfl
  have he : equiv g⁻¹ (a, 0) = ((equiv g⁻¹ (a, 0)).1, 0) := Prod.ext rfl hx
  have hf : equiv h (equiv g⁻¹ (a, 0)) = equiv g⁻¹ (a, 0) := by
    rw [he]
    exact hh _
  change equiv g (equiv h (equiv g⁻¹ (a, 0))) = (a, 0)
  rw [hf, ← equiv_mul_apply, mul_inv_cancel]
  rfl

/-- Setwise preservation of the quaternion subalgebra normalizes its concrete
pointwise fixer. Both directions follow from the actual actions. -/
theorem quaternion_preserving_mem_normalizer (g : Aut)
    (hH : ∀ x : Space, (equiv g x).2 = 0 ↔ x.2 = 0) :
    g ∈ Subgroup.normalizer (quaternionSubalgebraFixer : Set Aut) := by
  rw [Subgroup.mem_normalizer_iff]
  intro h
  constructor
  · exact quaternion_fixer_conj_mem g h hH
  · intro hh
    have hk := quaternion_fixer_conj_mem g⁻¹ (g * h * g⁻¹)
      (quaternion_preservation_inv g hH) hh
    simpa [mul_assoc] using hk

/-- Every commutator along the fixer belongs to the normal subgroup and to
the fixer; this membership holds for the whole later path. -/
theorem quaternion_commutator_mem_inter (N : Subgroup Aut) [N.Normal]
    (g : Aut) (hg : g ∈ N)
    (hH : ∀ x : Space, (equiv g x).2 = 0 ↔ x.2 = 0)
    (h : Aut) (hh : h ∈ quaternionSubalgebraFixer) :
    ⁅g, h⁆ ∈ N ⊓ quaternionSubalgebraFixer := by
  constructor
  · have hc := (inferInstance : N.Normal).conj_mem g⁻¹ (N.inv_mem hg) h
    simpa [commutatorElement_def, mul_assoc] using N.mul_mem hg hc
  · simpa only [commutatorElement_def] using quaternionSubalgebraFixer.mul_mem
      (quaternion_fixer_conj_mem g h hH hh) (quaternionSubalgebraFixer.inv_mem hh)

/-- The commutator path is a path in the actual intersection subtype. No
connectedness or path connectedness of that intersection is assumed. -/
theorem joined_quaternion_commutator (N : Subgroup Aut) [N.Normal]
    (g : Aut) (hg : g ∈ N)
    (hH : ∀ x : Space, (equiv g x).2 = 0 ↔ x.2 = 0)
    (h : quaternionSubalgebraFixer) :
    Joined (1 : ↥(N ⊓ quaternionSubalgebraFixer))
      ⟨⁅g, h.val⁆, quaternion_commutator_mem_inter N g hg hH h.val h.property⟩ := by
  let c : quaternionSubalgebraFixer → ↥(N ⊓ quaternionSubalgebraFixer) := fun h =>
    ⟨⁅g, h.val⁆, quaternion_commutator_mem_inter N g hg hH h.val h.property⟩
  have hc : Continuous c := by
    apply Continuous.subtype_mk
    change Continuous (fun h : quaternionSubalgebraFixer => g * h.val * g⁻¹ * h.val⁻¹)
    fun_prop
  have hbase : c 1 = 1 := by apply Subtype.ext; simp [c]
  obtain ⟨p⟩ := PathConnectedSpace.joined (1 : quaternionSubalgebraFixer) h
  have hp : Joined (c 1) (c h) := ⟨p.map hc⟩
  change Joined (1 : ↥(N ⊓ quaternionSubalgebraFixer)) (c h)
  rw [← hbase]
  exact hp

/-- A nontrivial connected normal subgroup has a nonidentity element joined
to one inside its intersection with the concrete quaternion fixer. -/
theorem exists_joined_ne_one_quaternion_inter (N : Subgroup Aut) [N.Normal]
    [ConnectedSpace N] (hN : N ≠ ⊥) :
    ∃ k : ↥(N ⊓ quaternionSubalgebraFixer), k ≠ 1 ∧
      Joined (1 : ↥(N ⊓ quaternionSubalgebraFixer)) k := by
  obtain ⟨g, hgN, hcube, hI, hH⟩ := exists_quaternion_preserving_not_cube N hN
  have hex : ∃ a : Aut, a ∈ N ∧
      (∀ x : Space, (equiv a x).2 = 0 ↔ x.2 = 0) ∧
      ∃ q : UnitQuaternion, ¬ Commute a (unitQuaternionAut q) := by
    by_cases hcent : ∀ q : UnitQuaternion, Commute g (unitQuaternionAut q)
    · refine ⟨quaternionExchangeAut * g * quaternionExchangeAut⁻¹,
        (inferInstance : N.Normal).conj_mem g hgN quaternionExchangeAut,
        exchange_preserves_quaternion_of_centralizer g hI hcent, ?_⟩
      by_contra h
      push Not at h
      exact hcube (cube_eq_one_of_fixI_commute_fixers g hI hcent h)
    · push Not at hcent
      exact ⟨g, hgN, hH, hcent⟩
  obtain ⟨a, haN, haH, q, hq⟩ := hex
  let h : quaternionSubalgebraFixer := ⟨unitQuaternionAut q, unitQuaternionAut_mem q⟩
  refine ⟨⟨⁅a, h.val⁆, quaternion_commutator_mem_inter N a haN haH h.val h.property⟩,
    ?_, joined_quaternion_commutator N a haN haH h⟩
  intro heq
  apply hq
  exact commutatorElement_eq_one_iff_commute.mp (congrArg Subtype.val heq)

#check centralizer_quaternionFixer_action
#check cube_eq_one_of_fixI_commute_fixers
#check quaternion_commutator_mem_inter
#check joined_quaternion_commutator
#check exists_joined_ne_one_quaternion_inter

-- Exchange turns the grading involution into the explicit quaternion half-turn.
example : quaternionExchangeAut * gradingAut * quaternionExchangeAut⁻¹ = halfTurnAut := by
  apply aut_ext
  intro x
  ext <;> simp [equiv_mul_apply, gradingAut, gradingEquiv, halfTurnAut,
    ofQuaternionAutomorphism, quaternionHalfTurn]

-- This half-turn does not centralize the fixer: their actions differ at L.
example : ¬ Commute halfTurnAut
    (unitQuaternionAut ⟨⟨0, 0, 1, 0⟩, by norm_num [Quaternion.normSq_def']⟩) := by
  intro h
  have hh := congrArg (fun x : Space => x.2.imJ)
    (commute_equiv _ _ h (0, 1))
  norm_num [halfTurnAut, ofQuaternionAutomorphism, quaternionHalfTurn] at hh

-- The endpoint has an actual nontrivial normal subgroup instance.
example : ∃ k : ↥((⊤ : Subgroup Aut) ⊓ quaternionSubalgebraFixer), k ≠ 1 ∧
    Joined (1 : ↥((⊤ : Subgroup Aut) ⊓ quaternionSubalgebraFixer)) k := by
  letI : ConnectedSpace (⊤ : Subgroup Aut) :=
    Subtype.connectedSpace (show IsConnected (↑(⊤ : Subgroup Aut) : Set Aut) from
      isConnected_univ)
  apply exists_joined_ne_one_quaternion_inter (⊤ : Subgroup Aut)
  intro h
  have hg : gradingAut ∈ (⊤ : Subgroup Aut) := Subgroup.mem_top _
  rw [h, Subgroup.mem_bot] at hg
  exact gradingAut_ne_one hg

-- Nontriviality is essential; the bottom intersection has only the identity.
example : ¬ ∃ k : ↥((⊥ : Subgroup Aut) ⊓ quaternionSubalgebraFixer), k ≠ 1 := by simp

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.centralizer_quaternionFixer_action
assert_pure_kernel PhysProof.Octonion.centralizer_fixI_action
assert_pure_kernel PhysProof.Octonion.exchange_preserves_quaternion_of_centralizer
assert_pure_kernel PhysProof.Octonion.cube_eq_one_of_fixI_commute_fixers
assert_pure_kernel PhysProof.Octonion.quaternion_preserving_mem_normalizer
assert_pure_kernel PhysProof.Octonion.quaternion_commutator_mem_inter
assert_pure_kernel PhysProof.Octonion.joined_quaternion_commutator
assert_pure_kernel PhysProof.Octonion.exists_joined_ne_one_quaternion_inter
#print axioms PhysProof.Octonion.cube_eq_one_of_fixI_commute_fixers
#print axioms PhysProof.Octonion.exists_joined_ne_one_quaternion_inter
