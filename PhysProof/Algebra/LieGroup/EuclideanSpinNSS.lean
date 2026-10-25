import PhysProof.Algebra.LieGroup.EuclideanSpinConnected
import PhysProof.Algebra.LieGroup.OctonionAutomorphismNSS
import Mathlib.Analysis.Normed.Module.FiniteDimension

/-!
# No small subgroups of the actual Euclidean Spin group

The continuous vector action takes values in a real Banach algebra of continuous
endomorphisms. Its power neighborhood pulls back to Spin; intersecting with the
open complement of Clifford value minus one removes the remaining kernel value.
The action is not assumed faithful. The existing Clifford topology and carrier
are unchanged, and the proof includes dimensions zero and one.

This earns the no-small-subgroups field, without asserting simplicity or a
covering theorem. The generic Banach-algebra theorem is reused from the
octonion construction; no octonion compact-simple instance is used.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open Filter
open scoped Topology

/-- The actual vector action, regarded as continuous real endomorphisms. -/
def vectorActionCLM (n : ℕ) : Spin n →* ((Fin n → ℝ) →L[ℝ] (Fin n → ℝ)) where
  toFun g := LinearMap.toContinuousLinearMap (vectorAction n g).toLinearMap
  map_one' := by
    apply ContinuousLinearMap.ext
    intro x
    change vectorAction n 1 x = x
    rw [map_one]
    rfl
  map_mul' g h := by
    apply ContinuousLinearMap.ext
    intro x
    change vectorAction n (g * h) x = vectorAction n g (vectorAction n h x)
    rw [map_mul]
    rfl

@[simp] theorem vectorActionCLM_apply {n : ℕ} (g : Spin n) (x : Fin n → ℝ) :
    vectorActionCLM n g x = vectorAction n g x := rfl

/-- Finite-dimensional pointwise continuity gives operator-norm continuity. -/
theorem continuous_vectorActionCLM (n : ℕ) : Continuous (vectorActionCLM n) := by
  apply continuous_clm_apply.mpr
  intro x
  change Continuous (fun g : Spin n => vectorAction n g x)
  have hj : Continuous (fun g : Spin n => (g, x)) :=
    continuous_id.prodMk continuous_const
  have h := (continuous_vectorAction n).comp hj
  exact h

theorem vectorActionCLM_eq_one_iff {n : ℕ} (g : Spin n) :
    vectorActionCLM n g = 1 ↔ vectorAction n g = 1 := by
  constructor
  · intro h
    apply LinearEquiv.ext
    intro x
    exact congrArg (fun f : (Fin n → ℝ) →L[ℝ] (Fin n → ℝ) => f x) h
  · intro h
    apply ContinuousLinearMap.ext
    intro x
    exact congrArg (fun f : (Fin n → ℝ) ≃ₗ[ℝ] (Fin n → ℝ) => f x) h

/-- A genuine identity neighborhood excludes minus one and every nontrivial
element whose entire sequence of natural powers remains inside it. -/
theorem spin_exists_power_neighborhood (n : ℕ) :
    ∃ U ∈ nhds (1 : Spin n),
      (∀ g ∈ U, g.val ≠ -1) ∧
      ∀ g : Spin n, (∀ k : ℕ, g ^ k ∈ U) → g = 1 := by
  obtain ⟨V, hV, hpower⟩ := RealBanachAlgebra.exists_power_neighborhood
    ((Fin n → ℝ) →L[ℝ] (Fin n → ℝ))
  have hpre : vectorActionCLM n ⁻¹' V ∈ nhds (1 : Spin n) :=
    (continuous_vectorActionCLM n).continuousAt.preimage_mem_nhds (by simpa using hV)
  have hne : (1 : Clifford n) ≠ -1 := by
    intro h
    have hr : (1 : ℝ) = -1 := (algebraMap ℝ (Clifford n)).injective (by
      simpa only [map_neg, map_one] using h)
    norm_num at hr
  have haway : {g : Spin n | g.val ≠ -1} ∈ nhds (1 : Spin n) :=
    (isOpen_ne_fun continuous_subtype_val continuous_const).mem_nhds hne
  refine ⟨vectorActionCLM n ⁻¹' V ∩ {g : Spin n | g.val ≠ -1},
    inter_mem hpre haway, fun g hg => hg.2, ?_⟩
  intro g hg
  have hact : vectorActionCLM n g = 1 := hpower _ (by
    intro k
    have hk := (hg k).1
    change vectorActionCLM n (g ^ k) ∈ V at hk
    simpa only [map_pow] using hk)
  rcases (vectorAction_kernel_iff g).mp ((vectorActionCLM_eq_one_iff g).mp hact) with h | h
  · exact Subtype.ext h
  · exact ((hg 1).2 (by simpa using h)).elim

/-- The exact no-small-subgroups field for the actual Spin carrier and topology. -/
theorem spin_noSmallSubgroups (n : ℕ) :
    ∃ U ∈ nhds (1 : Spin n),
      ∀ H : Subgroup (Spin n), (H : Set (Spin n)) ⊆ U → H = ⊥ := by
  obtain ⟨U, hU, _, hpower⟩ := spin_exists_power_neighborhood n
  refine ⟨U, hU, fun H hH => (Subgroup.eq_bot_iff_forall H).mpr ?_⟩
  intro g hg
  exact hpower g (fun k => hH (H.pow_mem hg k))

/-- The proof does not mistake the vector action for a faithful representation. -/
theorem spin_power_neighborhood_excludes_kernel_control {n : ℕ} (i : Fin n) :
    ∃ U ∈ nhds (1 : Spin n), minusOne i ∉ U ∧
      vectorActionCLM n (minusOne i) = 1 ∧ minusOne i ≠ 1 ∧
      ∀ g : Spin n, (∀ k : ℕ, g ^ k ∈ U) → g = 1 := by
  obtain ⟨U, hU, haway, hpower⟩ := spin_exists_power_neighborhood n
  refine ⟨U, hU, fun h => haway _ h rfl, ?_, minusOne_ne_one i, hpower⟩
  apply (vectorActionCLM_eq_one_iff _).mpr
  exact (vectorAction_kernel_iff _).mpr (Or.inr rfl)

/-- Spin(0) is a singleton; no nonexistent minus-one Spin element is introduced. -/
theorem spin_zero_nss_control :
    (∀ g : Spin 0, g = 1) ∧
      (-1 : Clifford 0) ∉ spinGroup (quadraticForm 0) ∧
      ∃ U ∈ nhds (1 : Spin 0),
        ∀ H : Subgroup (Spin 0), (H : Set (Spin 0)) ⊆ U → H = ⊥ :=
  ⟨spin_zero_eq_one, minus_one_not_spin_zero, spin_noSmallSubgroups 0⟩

/-- Spin(1) has two distinct elements despite its identically trivial action. -/
theorem spin_one_nss_control :
    (∀ g : Spin 1, g = 1 ∨ g = minusOne 0) ∧
      ∃ U ∈ nhds (1 : Spin 1), minusOne 0 ∉ U ∧
        vectorActionCLM 1 (minusOne 0) = 1 ∧ minusOne (0 : Fin 1) ≠ 1 ∧
        ∀ g : Spin 1, (∀ k : ℕ, g ^ k ∈ U) → g = 1 :=
  ⟨spin_one_two_elements.1, spin_power_neighborhood_excludes_kernel_control 0⟩

/-- The operator representation has a concrete nonidentity value in dimension two. -/
theorem spin_two_nss_action_control :
    ∃ g : Spin 2, vectorActionCLM 2 g ≠ 1 := by
  obtain ⟨g, hg, _⟩ := halfTurn_specialOrthogonal_control
  refine ⟨g, fun h => hg ?_⟩
  exact (toSpecialOrthogonal_eq_one_iff g).mpr ((vectorActionCLM_eq_one_iff g).mp h)

/-- The earned no-small-subgroups field needed by the actual Spin(10). -/
theorem spin10_noSmallSubgroups :
    ∃ U ∈ nhds (1 : Spin 10),
      ∀ H : Subgroup (Spin 10), (H : Set (Spin 10)) ⊆ U → H = ⊥ :=
  spin_noSmallSubgroups 10

#check vectorActionCLM
#check spin_exists_power_neighborhood
#check spin_noSmallSubgroups
example : CompactSpace (Spin 10) := inferInstance
example : ConnectedSpace (Spin 10) := inferInstance
example : ¬ ∀ g h : Spin 10, g * h = h * g := spin10_not_commutative

assert_pure_kernel vectorActionCLM
assert_pure_kernel continuous_vectorActionCLM
assert_pure_kernel vectorActionCLM_eq_one_iff
assert_pure_kernel spin_exists_power_neighborhood
assert_pure_kernel spin_noSmallSubgroups
assert_pure_kernel spin_power_neighborhood_excludes_kernel_control
assert_pure_kernel spin_zero_nss_control
assert_pure_kernel spin_one_nss_control
assert_pure_kernel spin_two_nss_action_control
assert_pure_kernel spin10_noSmallSubgroups

#print axioms spin_exists_power_neighborhood
#print axioms spin_noSmallSubgroups
#print axioms spin10_noSmallSubgroups

end PhysProof.EuclideanSpin
