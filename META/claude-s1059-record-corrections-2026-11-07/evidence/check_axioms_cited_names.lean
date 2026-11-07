import PhysProof.Physics.Quantum.GridDiagonalGround
import PhysProof.Physics.Quantum.GridProductGround
import PhysProof.Targets.GridThreeBoxClusterRegionClassification
import PhysProof.Targets.GridThreeBoxClusterCoherentRegionClassification
import PhysProof.Targets.GridThreeBoxClusterCoherentRegionInformation
import PhysProof.Targets.GridThreeBoxClusterPhaseLoss
import PhysProof.Targets.GridThreeBoxClusterCodePrivacy
import PhysProof.Targets.GridThreeBoxClusterRegionDecoder
import PhysProof.Targets.GridThreeBoxClusterRegionRecovery
import PhysProof.Targets.GridThreeBoxClusterOperatorAccess

-- Every theorem name the corrected dashboard and papers-index text cites.
open PhysProof.GridQuantumState in
#check @diagonal_uniqueGround_eq_phase_productGround
open PhysProof.GridQuantumState in
#check @diagonal_uniqueGround_entropy_zero
open PhysProof.GridQuantumState in
#check @productHamiltonian_gap
open PhysProof.GridQuantumState in
#check @zeroHamiltonian_gap_control
#print axioms PhysProof.GridQuantumState.diagonal_uniqueGround_eq_phase_productGround
#print axioms PhysProof.GridQuantumState.diagonal_uniqueGround_entropy_zero
#print axioms PhysProof.GridQuantumState.productHamiltonian_gap
#print axioms PhysProof.GridQuantumState.zeroHamiltonian_gap_control
#print axioms PhysProof.GridAreaLaw.threeBoxCluster_minimal_distinguishing_iff
#print axioms PhysProof.GridAreaLaw.threeBoxClusterCoherent_minimal_distinguishing_iff
#print axioms PhysProof.GridAreaLaw.threeBoxClusterCoherent_reducedDensity_ne_iff
#print axioms PhysProof.GridAreaLaw.threeBoxClusterCoherentRegionReadout_information
#print axioms PhysProof.GridAreaLaw.threeBoxClusterCoherent_full_information_iff
#print axioms PhysProof.GridAreaLaw.threeBoxClusterCoherent_cross_reducedDensity_zero_iff
#print axioms PhysProof.GridAreaLaw.threeBoxClusterCoherent_code_private_iff
#print axioms PhysProof.GridAreaLaw.threeBoxCluster_region_decoder_exists_iff
#print axioms PhysProof.GridAreaLaw.threeBoxClusterRegionDecoder_channel_identity
#print axioms PhysProof.GridAreaLaw.threeBoxCluster_region_correction_iff_complement_private
#print axioms PhysProof.GridAreaLaw.threeBoxCluster_supported_code_action_iff

-- Control (uses the theorem): the triple F,H,K is NOT an inclusion-minimal distinguishing
-- region, so the theorem's two-triple list is load-bearing and excludes a third 3-site set.
open PhysProof.GridQuantumState PhysProof.GridAreaLaw in
example : ¬ (reducedDensity threeBoxClusterState ({(1, 2), (0, 1), (0, 0)} : Finset (Vertex 3)) ≠
      reducedDensity threeBoxClusterPartner ({(1, 2), (0, 1), (0, 0)} : Finset (Vertex 3)) ∧
    ∀ B : Finset (Vertex 3), B ⊂ {(1, 2), (0, 1), (0, 0)} →
      reducedDensity threeBoxClusterState B = reducedDensity threeBoxClusterPartner B) := by
  intro h
  rcases (threeBoxCluster_minimal_distinguishing_iff _).mp h with h1 | h1 <;>
    exact absurd h1 (by decide)
