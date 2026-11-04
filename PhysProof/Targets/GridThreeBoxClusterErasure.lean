import PhysProof.Targets.GridThreeBoxClusterMarginals

/-!
# Losing either repeated-bit site erases the cluster-pair label

The actual cluster and its orthogonal partner have identical reduced matrices
on every region omitting F=(1,2) or G=(1,1), with no cardinality restriction.
Each changed-sign coherence joins branches differing at both of those sites;
omitting either site kills all eight cross-sector matrix entries. Trace duality
then identifies the actual reduced matrices, not just their entropy.

Every finite-outcome POVM on such a region has the same outcome law for the
two states. Every binary strategy has equal-prior success exactly one half.
In particular, even the other eight sites cannot retain this classical label
after F or G is discarded. This is a fixed-state discrimination statement,
not a general quantum error-correction or recovery-map theorem. The omission
condition is sufficient, not necessary; no assertion about erasing H or K is made.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridAreaLaw
open GridQuantumState
open PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination

private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem basis_energy (T : Operator 3 2) (i j : Fin 4) :
    inner ℂ (b i) (asMap T (b j)) = T (c i) (c j) := by
  simp [b, productGround, EuclideanSpace.inner_single_left, asMap_apply, PiLp.single_apply]

private theorem energy_eq_of_missing_site {T : Operator 3 2} {A : Finset (Vertex 3)}
    (hT : SupportedOn T A) (hA : (1, 2) ∉ A ∨ (1, 1) ∉ A) :
    inner ℂ threeBoxClusterState (asMap T threeBoxClusterState) =
      inner ℂ threeBoxClusterPartner (asMap T threeBoxClusterPartner) := by
  obtain ⟨v, hvA, hv⟩ : ∃ v : Vertex 3, v ∉ A ∧ (v = (1, 2) ∨ v = (1, 1)) := by
    rcases hA with hF | hG
    · exact ⟨(1, 2), hF, Or.inl rfl⟩
    · exact ⟨(1, 1), hG, Or.inr rfl⟩
  have hcoord (i : Fin 4) : c i v = c i (1, 2) := by
    rcases hv with rfl | rfl <;> rfl
  have hz (i j : Fin 4) (hij : c i (1, 2) ≠ c j (1, 2)) : T (c i) (c j) = 0 := by
    obtain ⟨a, rfl⟩ := hT
    apply ite_eq_right
    intro hext
    apply hij
    simpa only [hcoord] using hext v hvA
  have hc : T (c 0) (c 2) - T (c 0) (c 3) + T (c 1) (c 2) - T (c 1) (c 3) +
      T (c 2) (c 0) + T (c 2) (c 1) - T (c 3) (c 0) - T (c 3) (c 1) = 0 := by
    rw [hz 0 2 (by decide), hz 0 3 (by decide), hz 1 2 (by decide), hz 1 3 (by decide),
      hz 2 0 (by decide), hz 2 1 (by decide), hz 3 0 (by decide), hz 3 1 (by decide)]
    ring
  rw [cluster_superposition, threeBoxClusterPartner]
  simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
    inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy]
  norm_num only [map_div₀, map_one, map_ofNat]
  linear_combination (1 / 2 : ℂ) * hc

/-- Omitting either F or G makes the actual reduced matrices equal, at any region size. -/
theorem threeBoxCluster_reducedDensity_eq_of_missing_site (A : Finset (Vertex 3))
    (hA : (1, 2) ∉ A ∨ (1, 1) ∉ A) :
    reducedDensity threeBoxClusterState A = reducedDensity threeBoxClusterPartner A := by
  apply Matrix.ext_iff_trace_mul_left.mpr
  intro a
  rw [← inner_liftLocal_eq_trace_reducedDensity,
    ← inner_liftLocal_eq_trace_reducedDensity]
  exact energy_eq_of_missing_site ⟨a, rfl⟩ hA

/-- Every actual finite-outcome measurement has identical laws after either site is lost. -/
theorem threeBoxCluster_measure_eq_of_missing_site {X : Type*} [Fintype X]
    (A : Finset (Vertex 3)) (hA : (1, 2) ∉ A ∨ (1, 1) ∉ A)
    (Λ : POVM X (RegionConfiguration 2 A)) :
    Λ.measure (reducedMState threeBoxClusterState threeBoxClusterState_norm A) =
      Λ.measure
        (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 A) := by
  congr 1
  apply MState.ext_m
  exact threeBoxCluster_reducedDensity_eq_of_missing_site A hA

/-- No binary strategy improves on equal-prior guessing on a region missing either site. -/
theorem threeBoxCluster_binarySuccess_eq_half_of_missing_site
    (A : Finset (Vertex 3)) (hA : (1, 2) ∉ A ∨ (1, 1) ∉ A)
    (Λ : POVM (Fin 2) (RegionConfiguration 2 A)) :
    binarySuccess (reducedMState threeBoxClusterState threeBoxClusterState_norm A)
      (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 A) Λ =
        1 / 2 := by
  have he : reducedMState threeBoxClusterState threeBoxClusterState_norm A =
      reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 A := by
    apply MState.ext_m
    exact threeBoxCluster_reducedDensity_eq_of_missing_site A hA
  rw [← he]
  exact (identical_control _).2.2 Λ

-- The entire eight-site complement of F has no remaining label distinction.
example :
    (({(1, 2)} : Finset (Vertex 3))ᶜ).card = 8 ∧
      reducedDensity threeBoxClusterState ({(1, 2)} : Finset (Vertex 3))ᶜ =
        reducedDensity threeBoxClusterPartner ({(1, 2)} : Finset (Vertex 3))ᶜ := by
  exact ⟨by decide, threeBoxCluster_reducedDensity_eq_of_missing_site _
    (Or.inl (by simp))⟩

-- Losing G instead leaves the same equality on its full eight-site complement.
example :
    (({(1, 1)} : Finset (Vertex 3))ᶜ).card = 8 ∧
      reducedDensity threeBoxClusterState ({(1, 1)} : Finset (Vertex 3))ᶜ =
        reducedDensity threeBoxClusterPartner ({(1, 1)} : Finset (Vertex 3))ᶜ := by
  exact ⟨by decide, threeBoxCluster_reducedDensity_eq_of_missing_site _
    (Or.inr (by simp))⟩

-- The sufficient omission premise is not necessary: FG itself still has equal marginals.
example :
    (1, 2) ∈ ({(1, 2), (1, 1)} : Finset (Vertex 3)) ∧
      (1, 1) ∈ ({(1, 2), (1, 1)} : Finset (Vertex 3)) ∧
      reducedDensity threeBoxClusterState {(1, 2), (1, 1)} =
        reducedDensity threeBoxClusterPartner {(1, 2), (1, 1)} := by
  exact ⟨by decide, by decide, threeBoxCluster_reducedDensity_eq_partner _ (by decide)⟩

-- Equality is not global: a genuine three-site distinguishing region already exists.
example : ∃ A : Finset (Vertex 3), A.card = 3 ∧
    reducedDensity threeBoxClusterState A ≠ reducedDensity threeBoxClusterPartner A :=
  exists_three_site_cluster_reducedDensity_ne

#check threeBoxCluster_reducedDensity_eq_of_missing_site
#check threeBoxCluster_measure_eq_of_missing_site
#check threeBoxCluster_binarySuccess_eq_half_of_missing_site
assert_pure_kernel threeBoxCluster_reducedDensity_eq_of_missing_site
assert_pure_kernel threeBoxCluster_measure_eq_of_missing_site
assert_pure_kernel threeBoxCluster_binarySuccess_eq_half_of_missing_site
#print axioms threeBoxCluster_reducedDensity_eq_of_missing_site
#print axioms threeBoxCluster_measure_eq_of_missing_site
#print axioms threeBoxCluster_binarySuccess_eq_half_of_missing_site
end PhysProof.GridAreaLaw
