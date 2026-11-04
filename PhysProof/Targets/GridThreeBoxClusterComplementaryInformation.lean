import PhysProof.Targets.GridThreeBoxClusterRegionInformation
import PhysProof.Targets.GridThreeBoxClusterCoherentRegionInformation

/-!
# Complementary regional information in the two cluster ensembles

For the actual original cluster/partner pair and its coherent plus/minus pair,
the region criteria are Boolean duals under complementation. The original
pair has unequal reductions on A exactly when the coherent pair has equal
reductions on A's complement.

Operationally, one of these crossed ensembles admits an actual binary POVM
extracting log 2 nats, while every finite-outcome POVM on the other ensemble
has zero label information. The uniform priors describe separate preparations;
this is not a simultaneous measurement or a general uncertainty, recovery,
or quantum error-correction theorem. Both ensembles can be informative on the
same region, as the final control demonstrates.
-/
set_option autoImplicit false
noncomputable section
universe u
open scoped Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState
open PhysProof.QuantumDarwinism.FiniteQuantumPOVMInformation

private theorem criterion_compl (A : Finset (Vertex 3)) :
    ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) ↔
      ¬ ((1, 2) ∈ Aᶜ ∨ (1, 1) ∈ Aᶜ ∨ ((0, 1) ∈ Aᶜ ∧ (0, 0) ∈ Aᶜ)) := by
  simp only [Finset.mem_compl]
  tauto

/-- Actual original-pair separation is dual to coherent-pair equality on the complement. -/
theorem threeBoxCluster_complementary_reducedDensity (A : Finset (Vertex 3)) :
    reducedDensity threeBoxClusterState A ≠ reducedDensity threeBoxClusterPartner A ↔
      reducedDensity threeBoxClusterCoherentPlus Aᶜ =
        reducedDensity threeBoxClusterCoherentMinus Aᶜ := by
  rw [threeBoxCluster_reducedDensity_ne_iff]
  constructor
  · intro hA
    by_contra hne
    exact (criterion_compl A).mp hA
      ((threeBoxClusterCoherent_reducedDensity_ne_iff Aᶜ).mp hne)
  · intro heq
    apply (criterion_compl A).mpr
    intro hA
    exact ((threeBoxClusterCoherent_reducedDensity_ne_iff Aᶜ).mpr hA) heq

/-- Across complementary regions, one specified ensemble has a full-bit binary readout
and the other has zero information for every finite-outcome POVM. -/
theorem threeBoxCluster_complementary_information_dichotomy (A : Finset (Vertex 3)) :
    ((∃ Λ : POVM (Fin 2) (RegionConfiguration 2 A),
        measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
          (threeBoxClusterRegionEnsemble A) Λ = Real.log 2) ∧
      ∀ (X : Type u) [Fintype X] [DecidableEq X]
        (Λ : POVM X (RegionConfiguration 2 Aᶜ)),
        measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
          (threeBoxClusterCoherentRegionEnsemble Aᶜ) Λ = 0) ∨
    ((∀ (X : Type u) [Fintype X] [DecidableEq X]
        (Λ : POVM X (RegionConfiguration 2 A)),
        measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
          (threeBoxClusterRegionEnsemble A) Λ = 0) ∧
      ∃ Λ : POVM (Fin 2) (RegionConfiguration 2 Aᶜ),
        measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
          (threeBoxClusterCoherentRegionEnsemble Aᶜ) Λ = Real.log 2) := by
  by_cases hA : (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)
  · left
    refine ⟨⟨threeBoxClusterRegionReadout A hA,
      threeBoxClusterRegionReadout_information A hA⟩, ?_⟩
    intro X _ _ Λ
    exact threeBoxClusterCoherent_measuredInformation_zero_of_not_criterion
      Aᶜ ((criterion_compl A).mp hA) Λ
  · right
    have hc : (1, 2) ∈ Aᶜ ∨ (1, 1) ∈ Aᶜ ∨ ((0, 1) ∈ Aᶜ ∧ (0, 0) ∈ Aᶜ) := by
      by_contra hn
      exact hA ((criterion_compl A).mpr hn)
    refine ⟨?_, ⟨threeBoxClusterCoherentRegionReadout Aᶜ hc,
      threeBoxClusterCoherentRegionReadout_information Aᶜ hc⟩⟩
    intro X _ _ Λ
    exact threeBoxCluster_measuredInformation_zero_of_not_criterion A hA Λ

private abbrev FGH : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 1)}
private abbrev FG : Finset (Vertex 3) := {(1, 2), (1, 1)}

-- The original triple yields a full bit, while the coherent reductions on its complement agree.
example : measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
    (threeBoxClusterRegionEnsemble FGH) (threeBoxClusterRegionReadout FGH (by decide)) =
      Real.log 2 ∧
    reducedDensity threeBoxClusterCoherentPlus FGHᶜ =
      reducedDensity threeBoxClusterCoherentMinus FGHᶜ :=
  ⟨threeBoxClusterRegionReadout_information FGH (by decide),
    (threeBoxCluster_complementary_reducedDensity FGH).mp
      ((threeBoxCluster_reducedDensity_ne_iff FGH).mpr (by decide))⟩

-- The reverse alternative is inhabited: FG has no original-label information; its complement
-- retains H and K and supplies the coherent full-bit readout.
example (X : Type u) [Fintype X] [DecidableEq X]
    (Λ : POVM X (RegionConfiguration 2 FG)) :
    measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
        (threeBoxClusterRegionEnsemble FG) Λ = 0 ∧
      measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
        (threeBoxClusterCoherentRegionEnsemble FGᶜ)
        (threeBoxClusterCoherentRegionReadout FGᶜ (by decide)) = Real.log 2 := by
  rcases threeBoxCluster_complementary_information_dichotomy.{u} FG with h | h
  · obtain ⟨Λ₀, hΛ₀⟩ := h.1
    have hz := threeBoxCluster_measuredInformation_zero_of_not_criterion FG (by decide) Λ₀
    have hp : 0 < Real.log 2 := Real.log_pos (by norm_num)
    rw [hΛ₀] at hz
    linarith
  · exact ⟨h.1 X Λ, threeBoxClusterCoherentRegionReadout_information FGᶜ (by decide)⟩

-- Empty/full endpoints exchange which ensemble is locally distinguishable.
example :
    (reducedDensity threeBoxClusterState ∅ = reducedDensity threeBoxClusterPartner ∅ ∧
      reducedDensity threeBoxClusterCoherentPlus Finset.univ ≠
        reducedDensity threeBoxClusterCoherentMinus Finset.univ) ∧
    (reducedDensity threeBoxClusterState Finset.univ ≠
        reducedDensity threeBoxClusterPartner Finset.univ ∧
      reducedDensity threeBoxClusterCoherentPlus ∅ =
        reducedDensity threeBoxClusterCoherentMinus ∅) := by
  have ho : reducedDensity threeBoxClusterState Finset.univ ≠
      reducedDensity threeBoxClusterPartner Finset.univ :=
    (threeBoxCluster_reducedDensity_ne_iff _).mpr (by simp)
  refine ⟨⟨?_, (threeBoxClusterCoherent_reducedDensity_ne_iff _).mpr (by simp)⟩,
    ho, ?_⟩
  · by_contra hne
    simpa using (threeBoxCluster_reducedDensity_ne_iff ∅).mp hne
  · by_contra hne
    simpa using (threeBoxClusterCoherent_reducedDensity_ne_iff ∅).mp hne

-- This is cross-region complementarity: both specified readouts on the SAME FGH region
-- extract a full bit from their respective preparation ensembles.
example : measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
    (threeBoxClusterRegionEnsemble FGH) (threeBoxClusterRegionReadout FGH (by decide)) =
      Real.log 2 ∧
    measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
      (threeBoxClusterCoherentRegionEnsemble FGH)
      (threeBoxClusterCoherentRegionReadout FGH (by decide)) = Real.log 2 :=
  ⟨threeBoxClusterRegionReadout_information FGH (by decide),
    threeBoxClusterCoherentRegionReadout_information FGH (by decide)⟩

#check threeBoxCluster_complementary_reducedDensity
#check threeBoxCluster_complementary_information_dichotomy
assert_pure_kernel threeBoxCluster_complementary_reducedDensity
assert_pure_kernel threeBoxCluster_complementary_information_dichotomy
#print axioms threeBoxCluster_complementary_reducedDensity
#print axioms threeBoxCluster_complementary_information_dichotomy
end PhysProof.GridAreaLaw
