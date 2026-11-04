import PhysProof.Targets.GridThreeBoxClusterCoherentPair

/-!
# Physical logical Pauli action on the actual coherent cluster span

The full eight-dimensional local unitary X_F X_G Z_H exchanges the coherent
plus/minus code columns. The existing singleton phase Z_F gives their opposite
signs. Their action is proved for arbitrary complex coefficients, so these are
actual intertwiners of the two-column encoding, not only expectation witnesses.

The X representative has support cardinality three, and every operator with
this exact code action has support cardinality at least three. The lower bound
uses the actual original pair's equal expectations on every at-most-two-site
operator; it assumes neither Hermiticity nor unitarity of the competing operator.
The singleton Z action prevents interpreting this result as quantum distance
three. No generic code-distance, decoder or all-region classification is claimed.
The private coordinate construction follows the finite grid gate predecessors.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
open Kronecker
namespace PhysProof.GridAreaLaw
open GridQuantumState

private abbrev S : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 1)}
private abbrev Triple := Fin 2 × (Fin 2 × Fin 2)
private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private abbrev p := threeBoxClusterCoherentPlus
private abbrev m := threeBoxClusterCoherentMinus
private def r : ℂ := (Real.sqrt (1 / 2 : ℝ) : ℂ)
private def restriction (x : Configuration 3 2) : RegionConfiguration 2 S := fun v => x v.val

private def coordinates : RegionConfiguration 2 S ≃ Triple where
  toFun x := (x ⟨(1, 2), by decide⟩,
    (x ⟨(1, 1), by decide⟩, x ⟨(0, 1), by decide⟩))
  invFun x := fun v => if v.val = (1, 2) then x.1
    else if v.val = (1, 1) then x.2.1 else x.2.2
  left_inv x := by
    funext ⟨v, hv⟩
    simp only [S, Finset.mem_insert, Finset.mem_singleton] at hv
    rcases hv with rfl | rfl | rfl <;> simp
  right_inv x := by simp

private def pauliUnitary (twist : Bool) : Matrix.unitaryGroup Triple ℂ :=
  ⟨Qubit.X.val ⊗ₖ (Qubit.X.val ⊗ₖ (if twist then Qubit.Z.val else 1)),
    Matrix.kronecker_mem_unitary Qubit.X.property
      (Matrix.kronecker_mem_unitary Qubit.X.property
        (by cases twist <;> simp [Qubit.Z.property]))⟩

/-- The full local unitary X_F X_G Z_H, supported on the actual FGH triple. -/
def threeBoxClusterLogicalXGate : LocalGate 3 2 where
  support := {(1, 2), (1, 1), (0, 1)}
  unitary := reindexUnitary coordinates (pauliUnitary true)

private def permuted (i : Fin 4) : Fin 4 := ![2, 3, 0, 1] i
private def sign (twist : Bool) (i : Fin 4) : ℂ :=
  if twist ∧ (i = 1 ∨ i = 3) then -1 else 1

private theorem local_column (twist : Bool) (i : Fin 4) (u : RegionConfiguration 2 S) :
    (reindexUnitary coordinates (pauliUnitary twist)).val u (restriction (c i)) =
      if u = restriction (c (permuted i)) then sign twist i else 0 := by
  have hc (j : Fin 4) : coordinates (restriction (c j)) =
      ![(0, (0, 0)), (0, (0, 1)), (1, (1, 0)), (1, (1, 1))] j := by
    fin_cases j <;> rfl
  simp only [← coordinates.injective.eq_iff, reindexUnitary, Matrix.submatrix_apply]
  rw [hc, hc]
  rcases h : coordinates u with ⟨a, g, hbit⟩
  cases twist <;> fin_cases i <;> fin_cases a <;> fin_cases g <;> fin_cases hbit <;>
    norm_num [pauliUnitary, Qubit.X, Qubit.Z, Matrix.kroneckerMap_apply, h, permuted, sign]

private theorem exterior_unchanged (i : Fin 4) :
    ∀ v, v ∉ S → c i v = c (permuted i) v := by
  fin_cases i <;> decide

private theorem basis_action (twist : Bool) (i : Fin 4) :
    asMap (liftLocal S (reindexUnitary coordinates (pauliUnitary twist)).val) (b i) =
      sign twist i • b (permuted i) := by
  ext x
  change asMap (liftLocal S (reindexUnitary coordinates (pauliUnitary twist)).val) (b i) x =
    sign twist i * b (permuted i) x
  rw [asMap_apply]
  simp only [b, productGround, PiLp.single_apply, mul_ite, mul_one, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, ite_true]
  change (if ∀ v, v ∉ S → x v = c i v then
    (reindexUnitary coordinates (pauliUnitary twist)).val (restriction x) (restriction (c i))
    else 0) = if x = c (permuted i) then sign twist i else 0
  rw [local_column]
  have heq : (∀ v, v ∉ S → x v = c i v) ∧
      restriction x = restriction (c (permuted i)) ↔ x = c (permuted i) := by
    constructor
    · rintro ⟨he, hl⟩
      funext v
      by_cases hv : v ∈ S
      · exact congrFun hl ⟨v, hv⟩
      · exact (he v hv).trans (exterior_unchanged i v hv)
    · rintro rfl
      exact ⟨fun v hv => (exterior_unchanged i v hv).symm, rfl⟩
  simp only [← heq, ite_and]

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem coherent_superposition :
    threeBoxClusterCoherentPlus = r • (b 0 + b 1) ∧
    threeBoxClusterCoherentMinus = r • (b 2 - b 3) := by
  rw [threeBoxClusterCoherentPlus, threeBoxClusterCoherentMinus,
    cluster_superposition, threeBoxClusterPartner]
  unfold r
  constructor <;> module

private theorem X_exchanges : threeBoxClusterLogicalXGate.apply p = m ∧
    threeBoxClusterLogicalXGate.apply m = p := by
  change asMap (liftLocal S (reindexUnitary coordinates (pauliUnitary true)).val)
    threeBoxClusterCoherentPlus = threeBoxClusterCoherentMinus ∧
    asMap (liftLocal S (reindexUnitary coordinates (pauliUnitary true)).val)
      threeBoxClusterCoherentMinus = threeBoxClusterCoherentPlus
  rw [coherent_superposition.1, coherent_superposition.2]
  simp only [map_smul, map_add, map_sub]
  have h0 := basis_action true 0
  have h1 := basis_action true 1
  have h2 := basis_action true 2
  have h3 := basis_action true 3
  norm_num [sign, permuted] at h0 h1 h2 h3
  rw [h0, h1, h2, h3]
  constructor <;> module

/-- Exact logical X/Z action on arbitrary complex code coefficients,
with an achieved three-site X. -/
theorem threeBoxClusterLogicalPauli_action (α β : ℂ) :
    threeBoxClusterLogicalXGate.support.card = 3 ∧
    threeBoxClusterLogicalXGate.apply
        (α • threeBoxClusterCoherentPlus + β • threeBoxClusterCoherentMinus) =
      β • threeBoxClusterCoherentPlus + α • threeBoxClusterCoherentMinus ∧
    threeBoxClusterPhaseGate.apply
        (α • threeBoxClusterCoherentPlus + β • threeBoxClusterCoherentMinus) =
      α • threeBoxClusterCoherentPlus - β • threeBoxClusterCoherentMinus := by
  refine ⟨by decide, ?_, ?_⟩
  · change asMap _ (α • p + β • m) = _
    simp only [map_add, map_smul]
    change α • threeBoxClusterLogicalXGate.apply p + β • threeBoxClusterLogicalXGate.apply m = _
    rw [X_exchanges.1, X_exchanges.2]
    module
  · change asMap _ (α • p + β • m) = _
    simp only [map_add, map_smul]
    change α • threeBoxClusterPhaseGate.apply p + β • threeBoxClusterPhaseGate.apply m = _
    rw [threeBoxClusterCoherent_phase_eigen_expectation.1,
      threeBoxClusterCoherent_phase_eigen_expectation.2.1]
    module

private theorem reconstruct : threeBoxClusterState = r • (p + m) ∧
    threeBoxClusterPartner = r • (p - m) := by
  have hr : r * r = (1 / 2 : ℂ) := by
    rw [r, ← Complex.ofReal_mul, Real.mul_self_sqrt (by norm_num)]
    norm_num
  unfold p m threeBoxClusterCoherentPlus threeBoxClusterCoherentMinus
  change _ = r • (r • (_ + _) + r • (_ - _)) ∧
    _ = r • (r • (_ + _) - r • (_ - _))
  simp only [smul_add, smul_sub, smul_smul, hr]
  constructor <;> module

/-- Any operator implementing this logical X action requires at least three sites. -/
theorem threeBoxClusterLogicalX_support_lower_bound {T : Operator 3 2}
    {A : Finset (Vertex 3)} (hT : SupportedOn T A)
    (hp : asMap T threeBoxClusterCoherentPlus = threeBoxClusterCoherentMinus)
    (hm : asMap T threeBoxClusterCoherentMinus = threeBoxClusterCoherentPlus) :
    3 ≤ A.card := by
  by_contra hcard
  have heq := threeBoxCluster_supported_energy_eq hT (by omega : A.card ≤ 2)
  have hΩ : asMap T threeBoxClusterState = threeBoxClusterState := by
    rw [reconstruct.1, map_smul, map_add, hp, hm]
    congr 1
    exact add_comm _ _
  have hΞ : asMap T threeBoxClusterPartner = -threeBoxClusterPartner := by
    rw [reconstruct.2, map_smul, map_sub, hp, hm]
    module
  rw [hΩ, hΞ, inner_neg_right, inner_self_eq_norm_sq_to_K,
    inner_self_eq_norm_sq_to_K, threeBoxClusterState_norm,
    threeBoxClusterPartner_norm_orthogonal.1] at heq
  norm_num at heq

-- Both logical basis columns are exchanged by the same actual full local unitary.
example : threeBoxClusterLogicalXGate.apply threeBoxClusterCoherentPlus =
    threeBoxClusterCoherentMinus ∧
    threeBoxClusterLogicalXGate.apply threeBoxClusterCoherentMinus =
      threeBoxClusterCoherentPlus := X_exchanges

-- Omitting Z_H gives the wrong Bell phase and does not implement logical X.
example : asMap (liftLocal S (reindexUnitary coordinates (pauliUnitary false)).val)
    threeBoxClusterCoherentPlus ≠ threeBoxClusterCoherentMinus := by
  have h0 := basis_action false 0
  have h1 := basis_action false 1
  norm_num [sign, permuted] at h0 h1
  rw [coherent_superposition.1, coherent_superposition.2, map_smul, map_add, h0, h1]
  intro heq
  have h := congrArg (fun ψ : State 3 2 => ψ (c 3)) heq
  have hr : r ≠ 0 := by simp [r]
  have h23 : c 2 ≠ c 3 := by decide
  have hs : r = -r := by simpa [b, productGround, Ne.symm h23] using h
  exact hr (by linear_combination (1 / 2 : ℂ) * hs)

-- A singleton already implements a nontrivial logical Z; no quantum-distance-three claim follows.
example : threeBoxClusterPhaseGate.support.card = 1 ∧
    threeBoxClusterPhaseGate.apply threeBoxClusterCoherentPlus = threeBoxClusterCoherentPlus ∧
    threeBoxClusterPhaseGate.apply threeBoxClusterCoherentMinus = -threeBoxClusterCoherentMinus :=
  ⟨by decide, threeBoxClusterCoherent_phase_eigen_expectation.1,
    threeBoxClusterCoherent_phase_eigen_expectation.2.1⟩

-- The actual representatives anticommute on every vector in the code span.
example (α β : ℂ) : threeBoxClusterLogicalXGate.apply
    (threeBoxClusterPhaseGate.apply (α • p + β • m)) =
      -threeBoxClusterPhaseGate.apply (threeBoxClusterLogicalXGate.apply (α • p + β • m)) := by
  rw [(threeBoxClusterLogicalPauli_action α β).2.2,
    (threeBoxClusterLogicalPauli_action α β).2.1]
  rw [sub_eq_add_neg, ← neg_smul]
  rw [(threeBoxClusterLogicalPauli_action α (-β)).2.1,
    (threeBoxClusterLogicalPauli_action β α).2.2]
  module

#check threeBoxClusterLogicalXGate
#check threeBoxClusterLogicalPauli_action
#check threeBoxClusterLogicalX_support_lower_bound
assert_pure_kernel threeBoxClusterLogicalXGate
assert_pure_kernel threeBoxClusterLogicalPauli_action
assert_pure_kernel threeBoxClusterLogicalX_support_lower_bound
#print axioms threeBoxClusterLogicalXGate
#print axioms threeBoxClusterLogicalPauli_action
#print axioms threeBoxClusterLogicalX_support_lower_bound
end PhysProof.GridAreaLaw
