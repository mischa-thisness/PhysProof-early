import PhysProof.Targets.GridThreeBoxClusterRegionClassification

-- MUTANT (must fail): claims the four-site region F,G,H,K is an inclusion-minimal
-- distinguishing region. threeBoxCluster_minimal_distinguishing_iff reduces this to
-- "FGHK = FGH ∨ FGHK = FGK", which is false, so `decide` must reject it.
open PhysProof.GridQuantumState PhysProof.GridAreaLaw in
example :
    reducedDensity threeBoxClusterState ({(1, 2), (1, 1), (0, 1), (0, 0)} : Finset (Vertex 3)) ≠
        reducedDensity threeBoxClusterPartner ({(1, 2), (1, 1), (0, 1), (0, 0)} : Finset (Vertex 3)) ∧
      ∀ B : Finset (Vertex 3), B ⊂ {(1, 2), (1, 1), (0, 1), (0, 0)} →
        reducedDensity threeBoxClusterState B = reducedDensity threeBoxClusterPartner B :=
  (threeBoxCluster_minimal_distinguishing_iff _).mpr (by decide)
