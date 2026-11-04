import PhysProof.Physics.Quantum.GridLocalExpectations
import PhysProof.Targets.GridThreeBoxClusterGapObstruction

/-!
# The cluster and its orthogonal partner first differ on three-site marginals

The two actual normalized orthogonal vectors have identical reduced matrices on
every region of at most two sites, including separated pairs. Equality follows
from the earned complex expectation identity for every local matrix.

Some three-site region distinguishes them. Otherwise every term of the actual
three-site parent would have the same expectation on both vectors, contradicting
its gap lower bound one on the normalized orthogonal partner. This earns minimum
distinguishing region size three for these fixed states, not minimal support of
each parent term. No approximate, asymptotic or general area-law claim is made.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- Every at-most-two-site reduced matrix is exactly the same for the two actual vectors. -/
theorem threeBoxCluster_reducedDensity_eq_partner (A : Finset (Vertex 3))
    (hA : A.card ≤ 2) :
    reducedDensity threeBoxClusterState A = reducedDensity threeBoxClusterPartner A := by
  apply Matrix.ext_iff_trace_mul_left.mpr
  intro a
  rw [← inner_liftLocal_eq_trace_reducedDensity,
    ← inner_liftLocal_eq_trace_reducedDensity]
  exact threeBoxCluster_supported_energy_eq ⟨a, rfl⟩ hA

/-- An actual three-site reduced matrix differs, so the two-site equality is sharp. -/
theorem exists_three_site_cluster_reducedDensity_ne :
    ∃ A : Finset (Vertex 3), A.card = 3 ∧
      reducedDensity threeBoxClusterState A ≠ reducedDensity threeBoxClusterPartner A := by
  classical
  by_contra hn
  have hall (A : Finset (Vertex 3)) (hA : A.card ≤ 3) :
      reducedDensity threeBoxClusterState A = reducedDensity threeBoxClusterPartner A := by
    by_cases h3 : A.card = 3
    · by_contra hne
      exact hn ⟨A, h3, hne⟩
    · exact threeBoxCluster_reducedDensity_eq_partner A (by omega)
  have hterm (v : Vertex 3) :
      inner ℂ threeBoxClusterPartner
        (asMap (threeBoxClusterGroundTerm v) threeBoxClusterPartner) = 0 := by
    obtain ⟨a, ha⟩ := (threeBoxClusterGroundTerm_supported v).1
    have heq : inner ℂ threeBoxClusterPartner
        (asMap (threeBoxClusterGroundTerm v) threeBoxClusterPartner) =
        inner ℂ threeBoxClusterState
          (asMap (threeBoxClusterGroundTerm v) threeBoxClusterState) := by
      rw [ha, inner_liftLocal_eq_trace_reducedDensity,
        inner_liftLocal_eq_trace_reducedDensity,
        hall _ (threeBoxClusterGroundTerm_supported v).2]
    rw [heq, (threeBoxClusterGroundTerm_properties v).2.2.2, inner_zero_right]
  have hzero : inner ℂ threeBoxClusterPartner
      (asMap threeBoxClusterGroundHamiltonian threeBoxClusterPartner) = 0 := by
    simp only [threeBoxClusterGroundHamiltonian, asMap, map_sum, sum_apply, inner_sum]
    exact Finset.sum_eq_zero (fun v _ => hterm v)
  have hgap := threeBoxClusterGround_ground_gap.2.2 threeBoxClusterPartner
  rw [threeBoxClusterPartner_norm_orthogonal.1,
    threeBoxClusterPartner_norm_orthogonal.2, hzero] at hgap
  norm_num at hgap

-- The empty region is included in the exact marginal theorem.
example : reducedDensity threeBoxClusterState ∅ = reducedDensity threeBoxClusterPartner ∅ :=
  threeBoxCluster_reducedDensity_eq_partner ∅ (by simp)

-- A genuine separated pair is included, without a nearest-neighbor restriction.
example :
    ¬ ForwardAdjacent (L := 3) (0, 0) (0, 2) ∧
    ¬ ForwardAdjacent (L := 3) (0, 2) (0, 0) ∧
    reducedDensity threeBoxClusterState {(0, 0), (0, 2)} =
      reducedDensity threeBoxClusterPartner {(0, 0), (0, 2)} := by
  exact ⟨by norm_num [ForwardAdjacent], by norm_num [ForwardAdjacent],
    threeBoxCluster_reducedDensity_eq_partner _ (by decide)⟩

-- Normalized orthogonal vectors agree on all pairs but differ on an actual triple.
example : ‖threeBoxClusterState‖ = 1 ∧ ‖threeBoxClusterPartner‖ = 1 ∧
    inner ℂ threeBoxClusterState threeBoxClusterPartner = 0 ∧
    (∀ A : Finset (Vertex 3), A.card ≤ 2 →
      reducedDensity threeBoxClusterState A = reducedDensity threeBoxClusterPartner A) ∧
    ∃ A : Finset (Vertex 3), A.card = 3 ∧
      reducedDensity threeBoxClusterState A ≠ reducedDensity threeBoxClusterPartner A :=
  ⟨threeBoxClusterState_norm, threeBoxClusterPartner_norm_orthogonal.1,
    threeBoxClusterPartner_norm_orthogonal.2, threeBoxCluster_reducedDensity_eq_partner,
    exists_three_site_cluster_reducedDensity_ne⟩

#check threeBoxCluster_reducedDensity_eq_partner
#check exists_three_site_cluster_reducedDensity_ne
assert_pure_kernel threeBoxCluster_reducedDensity_eq_partner
assert_pure_kernel exists_three_site_cluster_reducedDensity_ne
#print axioms threeBoxCluster_reducedDensity_eq_partner
#print axioms exists_three_site_cluster_reducedDensity_ne
end PhysProof.GridAreaLaw
