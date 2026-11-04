import PhysProof.Targets.GridThreeBoxClusterCoherentRegionReadout

/-!
# Actual measured information in the coherent cluster pair

The ensemble consists of actual reductions of the normalized orthogonal
coherent plus/minus vectors, with a uniform classical label in Fin 2. On regions
containing F=(1,2), G=(1,1), or both H=(0,1) and K=(0,0), the already constructed
binary POVM extracts log 2 nats, or one bit. Its actual Born laws earn the
perfect-readout information bridge; no information conclusion is assumed.

Outside that criterion the actual reduced states coincide, so every finite-outcome
POVM has zero classical label information. Existence of a binary measurement
with log 2 information therefore has exactly the same region criterion.
Eligible regions still admit uninformative measurements. No accessible-information
supremum, general recovery, or quantum error-correction claim is made.

The proof pattern adapts the reviewed original-pair RegionInformation leaf,
which is not imported or required by this package.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState
open PhysProof.QuantumDarwinism.FiniteQuantumPerfectRecords
open PhysProof.QuantumDarwinism.FiniteQuantumHolevoSaturation
open PhysProof.QuantumDarwinism.FiniteQuantumPOVMInformation

/-- The actual two-label local ensemble; the information theorems use a uniform prior. -/
def threeBoxClusterCoherentRegionEnsemble (A : Finset (Vertex 3)) :
    Fin 2 → MState (RegionConfiguration 2 A) :=
  ![reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A,
    reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 A]

/-- The specified region POVM extracts the full classical bit from the actual pair. -/
theorem threeBoxClusterCoherentRegionReadout_information (A : Finset (Vertex 3))
    (hA : (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)) :
    measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
      (threeBoxClusterCoherentRegionEnsemble A) (threeBoxClusterCoherentRegionReadout A hA) =
        Real.log 2 := by
  have hp := threeBoxClusterCoherentRegionReadout_perfect A hA
  have hw : weightedSuccess (ProbDistribution.uniform : ProbDistribution (Fin 2))
      (threeBoxClusterCoherentRegionEnsemble A)
      (threeBoxClusterCoherentRegionReadout A hA) = 1 := by
    apply (weightedSuccess_eq_one_iff _ _ _).mpr
    intro i _
    fin_cases i
    · exact hp.1
    · exact hp.2.2.2.1
  have hi : measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
      (threeBoxClusterCoherentRegionEnsemble A) (threeBoxClusterCoherentRegionReadout A hA) =
        Hₛ (ProbDistribution.uniform : ProbDistribution (Fin 2)) := by
    rw [measuredInformation, perfect_readout_state _ _ _ hw]
    apply (cq_mutualInfo_eq_pointerEntropy_iff _ coordinateRecord).mpr
    intro i j hij _ _
    exact coordinateRecord_orthogonal i j hij
  simpa only [Hₛ_uniform, Finset.card_univ, Fintype.card_fin, Nat.cast_ofNat] using hi

/-- Outside the actual region criterion, every finite-outcome measurement has zero information. -/
theorem threeBoxClusterCoherent_measuredInformation_zero_of_not_criterion
    (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)))
    {X : Type*} [Fintype X] [DecidableEq X]
    (Λ : POVM X (RegionConfiguration 2 A)) :
    measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
      (threeBoxClusterCoherentRegionEnsemble A) Λ = 0 := by
  have heq : reducedDensity threeBoxClusterCoherentPlus A =
      reducedDensity threeBoxClusterCoherentMinus A := by
    by_contra hne
    exact hA ((threeBoxClusterCoherent_reducedDensity_ne_iff A).mp hne)
  have hm : reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A =
      reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 A :=
    MState.ext_m heq
  have hr : threeBoxClusterCoherentRegionEnsemble A =
      fun _ => reducedMState threeBoxClusterCoherentPlus
        threeBoxClusterCoherent_norm_orthogonal.1 A := by
    funext i
    fin_cases i
    · rfl
    · exact hm.symm
  unfold measuredInformation readoutState
  rw [hr]
  exact identical_records_information _ _

/-- A full classical bit is obtainable by a binary POVM exactly on eligible regions. -/
theorem threeBoxClusterCoherent_full_information_iff (A : Finset (Vertex 3)) :
    (∃ Λ : POVM (Fin 2) (RegionConfiguration 2 A),
      measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
        (threeBoxClusterCoherentRegionEnsemble A) Λ = Real.log 2) ↔
      (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A) := by
  constructor
  · rintro ⟨Λ, hΛ⟩
    by_contra hA
    have hz := threeBoxClusterCoherent_measuredInformation_zero_of_not_criterion A hA Λ
    have hp : 0 < Real.log 2 := Real.log_pos (by norm_num)
    rw [hΛ] at hz
    linarith
  · intro hA
    exact ⟨threeBoxClusterCoherentRegionReadout A hA,
      threeBoxClusterCoherentRegionReadout_information A hA⟩

private abbrev F : Finset (Vertex 3) := {(1, 2)}
private abbrev G : Finset (Vertex 3) := {(1, 1)}
private abbrev HK : Finset (Vertex 3) := {(0, 1), (0, 0)}
private abbrev six : Finset (Vertex 3) := ({(1, 2), (1, 1), (0, 1)} : Finset (Vertex 3))ᶜ

-- All three minimal distinguishing regions actually supply a full classical bit.
example : measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
    (threeBoxClusterCoherentRegionEnsemble F)
    (threeBoxClusterCoherentRegionReadout F (by decide)) = Real.log 2 :=
  threeBoxClusterCoherentRegionReadout_information F (by decide)

example : measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
    (threeBoxClusterCoherentRegionEnsemble G)
    (threeBoxClusterCoherentRegionReadout G (by decide)) = Real.log 2 :=
  threeBoxClusterCoherentRegionReadout_information G (by decide)

example : measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
    (threeBoxClusterCoherentRegionEnsemble HK)
    (threeBoxClusterCoherentRegionReadout HK (by decide)) = Real.log 2 :=
  threeBoxClusterCoherentRegionReadout_information HK (by decide)

-- Even this six-site region has no information for any finite-outcome POVM.
example {X : Type*} [Fintype X] [DecidableEq X]
    (Λ : POVM X (RegionConfiguration 2 six)) :
    six.card = 6 ∧
      measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
        (threeBoxClusterCoherentRegionEnsemble six) Λ = 0 :=
  ⟨by decide, threeBoxClusterCoherent_measuredInformation_zero_of_not_criterion six (by decide) Λ⟩

-- Eligibility does not force an arbitrary measurement to retain label information.
example : measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 2))
    (threeBoxClusterCoherentRegionEnsemble F) uninformativePOVM = 0 :=
  uninformative_information _ _

#check threeBoxClusterCoherentRegionEnsemble
#check threeBoxClusterCoherentRegionReadout_information
#check threeBoxClusterCoherent_measuredInformation_zero_of_not_criterion
#check threeBoxClusterCoherent_full_information_iff
assert_pure_kernel threeBoxClusterCoherentRegionEnsemble
assert_pure_kernel threeBoxClusterCoherentRegionReadout_information
assert_pure_kernel threeBoxClusterCoherent_measuredInformation_zero_of_not_criterion
assert_pure_kernel threeBoxClusterCoherent_full_information_iff
#print axioms threeBoxClusterCoherentRegionEnsemble
#print axioms threeBoxClusterCoherentRegionReadout_information
#print axioms threeBoxClusterCoherent_measuredInformation_zero_of_not_criterion
#print axioms threeBoxClusterCoherent_full_information_iff
end PhysProof.GridAreaLaw
