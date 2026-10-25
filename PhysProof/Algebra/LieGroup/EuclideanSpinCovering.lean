import PhysProof.Algebra.LieGroup.EuclideanSpinSimple
import Mathlib.Topology.Covering.Quotient
import Mathlib.Topology.Homeomorph.Lemmas

/-!
# The actual Spin covering of the special orthogonal group

The proved compactness, continuity, surjectivity and finite sign kernel give a
quotient covering in the existing Clifford and matrix topologies. Every fiber in positive
dimension consists of two distinct lifts, and every base point has an
actual local chart with fiber `Fin 2`. Dimension zero has one sheet. No global
section, universal-cover theorem or GUT inclusion is assumed or asserted.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open Topology

/-- The actual action kernel is finite, including the zero-dimensional boundary. -/
theorem toSpecialOrthogonal_kernel_finite (n : ℕ) :
    ((toSpecialOrthogonal n).ker : Set (Spin n)).Finite := by
  cases n with
  | zero =>
    simpa only [toSpecialOrthogonal_kernel, vectorAction_zero_kernel, Subgroup.coe_bot]
      using Set.finite_singleton (1 : Spin 0)
  | succ n =>
    rw [toSpecialOrthogonal_kernel_set (0 : Fin (n + 1))]
    exact (Set.finite_singleton (minusOne (0 : Fin (n + 1)))).insert 1

/-- Compactness of the actual source makes the continuous surjection a quotient
map; its finite kernel is discrete in the existing Hausdorff topology. -/
theorem toSpecialOrthogonal_isQuotientCoveringMap (n : ℕ) :
    IsQuotientCoveringMap (toSpecialOrthogonal n) (toSpecialOrthogonal n).ker := by
  letI : T2Space (SpecialOrthogonalGroup n) := instT2SpaceSubtype
  have hq : IsQuotientMap (toSpecialOrthogonal n) :=
    IsQuotientMap.of_surjective_continuous (toSpecialOrthogonal_surjective n)
      (continuous_toSpecialOrthogonal n)
  exact hq.isQuotientCoveringMap_of_isDiscrete_ker_monoidHom
    (toSpecialOrthogonal_kernel_finite n).isDiscrete

/-- A genuine covering theorem for the existing Spin-to-SO action, for all n. -/
theorem toSpecialOrthogonal_isCoveringMap (n : ℕ) :
    IsCoveringMap (toSpecialOrthogonal n) :=
  (toSpecialOrthogonal_isQuotientCoveringMap n).isCoveringMap

/-- The actual negative scalar is invisible to the vector action. -/
theorem toSpecialOrthogonal_minusOne {n : ℕ} (i : Fin n) :
    toSpecialOrthogonal n (minusOne i) = 1 := by
  apply (toSpecialOrthogonal_eq_one_iff _).mpr
  exact (mem_vectorAction_kernel_iff i _).mpr (Or.inr rfl)

/-- The two lifts of a rotation differ by the actual Clifford sign. -/
theorem toSpecialOrthogonal_fiber_set {n : ℕ} (i : Fin n) (g : Spin n) :
    (toSpecialOrthogonal n) ⁻¹' {toSpecialOrthogonal n g} = {g, g * minusOne i} := by
  ext x
  change toSpecialOrthogonal n x = toSpecialOrthogonal n g ↔
    x = g ∨ x = g * minusOne i
  constructor
  · intro hx
    have hk : g⁻¹ * x ∈ (toSpecialOrthogonal n).ker := by
      simp only [MonoidHom.mem_ker, map_mul, map_inv, hx, inv_mul_cancel]
    rw [toSpecialOrthogonal_kernel] at hk
    rcases (mem_vectorAction_kernel_iff i _).mp hk with h | h
    · left
      have hm := congrArg (fun y : Spin n => g * y) h
      simpa only [← mul_assoc, mul_inv_cancel, one_mul, mul_one] using hm
    · right
      have hm := congrArg (fun y : Spin n => g * y) h
      simpa only [← mul_assoc, mul_inv_cancel, one_mul] using hm
  · rintro (rfl | rfl)
    · rfl
    · rw [map_mul, toSpecialOrthogonal_minusOne, mul_one]

theorem spin_sign_lifts_distinct {n : ℕ} (i : Fin n) (g : Spin n) :
    g ≠ g * minusOne i := by
  intro h
  have hm : (1 : Spin n) = minusOne i :=
    mul_left_cancel (show g * 1 = g * minusOne i by simpa using h)
  exact minusOne_ne_one i hm.symm

/-- Every positive-dimensional fiber has exactly two elements. -/
theorem toSpecialOrthogonal_fiber_ncard {n : ℕ} (hn : 0 < n)
    (A : SpecialOrthogonalGroup n) :
    ((toSpecialOrthogonal n) ⁻¹' {A}).ncard = 2 := by
  obtain ⟨g, rfl⟩ := toSpecialOrthogonal_surjective n A
  rw [toSpecialOrthogonal_fiber_set ⟨0, hn⟩ g]
  exact Set.ncard_pair (spin_sign_lifts_distinct ⟨0, hn⟩ g)

/-- Two-sheeted means actual evenly covered neighborhoods with fiber `Fin 2`,
not a claimed global product decomposition. -/
theorem toSpecialOrthogonal_two_sheeted {n : ℕ} (hn : 0 < n)
    (A : SpecialOrthogonalGroup n) :
    IsEvenlyCovered (toSpecialOrthogonal n) A (Fin 2) := by
  have h := toSpecialOrthogonal_isCoveringMap n A
  letI : DiscreteTopology ((toSpecialOrthogonal n) ⁻¹' {A}) := h.1
  have hc : Nat.card ((toSpecialOrthogonal n) ⁻¹' {A}) = 2 :=
    toSpecialOrthogonal_fiber_ncard hn A
  let e : ((toSpecialOrthogonal n) ⁻¹' {A}) ≃ Fin 2 :=
    (Nat.equivFinOfCardPos (by omega : Nat.card ((toSpecialOrthogonal n) ⁻¹' {A}) ≠ 0)).trans
      (finCongr hc)
  exact h.of_fiber_homeomorph (Homeomorph.ofDiscrete e)

/-- The actual zero-dimensional group has singleton fibers, not two signs. -/
theorem toSpecialOrthogonal_zero_fiber_set (A : SpecialOrthogonalGroup 0) :
    (toSpecialOrthogonal 0) ⁻¹' {A} = {1} := by
  have hA : A = 1 := by
    obtain ⟨g, rfl⟩ := toSpecialOrthogonal_surjective 0 A
    rw [spin_zero_eq_one g, map_one]
  ext g
  simp [hA, spin_zero_eq_one g]

theorem toSpecialOrthogonal_zero_fiber_ncard (A : SpecialOrthogonalGroup 0) :
    ((toSpecialOrthogonal 0) ⁻¹' {A}).ncard = 1 := by
  rw [toSpecialOrthogonal_zero_fiber_set, Set.ncard_singleton]

theorem toSpecialOrthogonal_zero_one_sheeted (A : SpecialOrthogonalGroup 0) :
    IsEvenlyCovered (toSpecialOrthogonal 0) A (Fin 1) := by
  have h := toSpecialOrthogonal_isCoveringMap 0 A
  letI : DiscreteTopology ((toSpecialOrthogonal 0) ⁻¹' {A}) := h.1
  have hc : Nat.card ((toSpecialOrthogonal 0) ⁻¹' {A}) = 1 :=
    toSpecialOrthogonal_zero_fiber_ncard A
  let e : ((toSpecialOrthogonal 0) ⁻¹' {A}) ≃ Fin 1 :=
    (Nat.equivFinOfCardPos (by omega : Nat.card ((toSpecialOrthogonal 0) ⁻¹' {A}) ≠ 0)).trans
      (finCongr hc)
  exact h.of_fiber_homeomorph (Homeomorph.ofDiscrete e)

/-- A two-sheeted covering need not have connected total space: Spin(1) does not. -/
theorem spin_one_covering_disconnected_control :
    (∀ A : SpecialOrthogonalGroup 1,
      IsEvenlyCovered (toSpecialOrthogonal 1) A (Fin 2)) ∧
      ¬ ConnectedSpace (Spin 1) := by
  refine ⟨fun A => toSpecialOrthogonal_two_sheeted (by omega) A, ?_⟩
  intro hc
  letI : ConnectedSpace (Spin 1) := hc
  have hn : (Set.univ : Set (Spin 1)).Nontrivial :=
    ⟨1, Set.mem_univ _, minusOne 0, Set.mem_univ _, (minusOne_ne_one 0).symm⟩
  have hf : (Set.univ : Set (Spin 1)).Finite :=
    ((Set.finite_singleton (minusOne (0 : Fin 1))).insert 1).subset (by
      intro g _
      rcases spin_one_two_elements.1 g with rfl | rfl <;> simp)
  exact isPreconnected_univ.infinite_of_nontrivial hn hf

/-- A nonidentity half-turn has two distinct actual lifts with the same image. -/
theorem spin_two_covering_halfTurn_control :
    ∃ g : Spin 2, toSpecialOrthogonal 2 g ≠ 1 ∧
      g ≠ g * minusOne 0 ∧
      toSpecialOrthogonal 2 (g * minusOne 0) = toSpecialOrthogonal 2 g ∧
      IsEvenlyCovered (toSpecialOrthogonal 2) (toSpecialOrthogonal 2 g) (Fin 2) := by
  obtain ⟨g, hg, _⟩ := halfTurn_specialOrthogonal_control
  refine ⟨g, hg, spin_sign_lifts_distinct 0 g, ?_,
    toSpecialOrthogonal_two_sheeted (by omega) _⟩
  rw [map_mul, toSpecialOrthogonal_minusOne, mul_one]

/-- The actual Spin(10) map has two sheets over every concrete SO(10) matrix. -/
theorem spin10_two_sheeted_control (A : SpecialOrthogonalGroup 10) :
    IsEvenlyCovered (toSpecialOrthogonal 10) A (Fin 2) ∧
      ((toSpecialOrthogonal 10) ⁻¹' {A}).ncard = 2 :=
  ⟨toSpecialOrthogonal_two_sheeted (by omega) A,
    toSpecialOrthogonal_fiber_ncard (by omega) A⟩

example : ((toSpecialOrthogonal 0) ⁻¹' {1}).ncard ≠ 2 := by
  rw [toSpecialOrthogonal_zero_fiber_ncard]
  norm_num

example : ¬ Joined (1 : Spin 1) (minusOne 0) := spin_one_not_joined_signs

#check toSpecialOrthogonal_isQuotientCoveringMap
#check toSpecialOrthogonal_isCoveringMap
#check toSpecialOrthogonal_two_sheeted
#check spin10_two_sheeted_control

assert_pure_kernel toSpecialOrthogonal_kernel_finite
assert_pure_kernel toSpecialOrthogonal_isQuotientCoveringMap
assert_pure_kernel toSpecialOrthogonal_isCoveringMap
assert_pure_kernel toSpecialOrthogonal_minusOne
assert_pure_kernel toSpecialOrthogonal_fiber_set
assert_pure_kernel spin_sign_lifts_distinct
assert_pure_kernel toSpecialOrthogonal_fiber_ncard
assert_pure_kernel toSpecialOrthogonal_two_sheeted
assert_pure_kernel toSpecialOrthogonal_zero_fiber_set
assert_pure_kernel toSpecialOrthogonal_zero_fiber_ncard
assert_pure_kernel toSpecialOrthogonal_zero_one_sheeted
assert_pure_kernel spin_one_covering_disconnected_control
assert_pure_kernel spin_two_covering_halfTurn_control
assert_pure_kernel spin10_two_sheeted_control
#print axioms toSpecialOrthogonal_isQuotientCoveringMap
#print axioms toSpecialOrthogonal_two_sheeted
#print axioms spin_one_covering_disconnected_control
#print axioms spin10_two_sheeted_control

end PhysProof.EuclideanSpin
