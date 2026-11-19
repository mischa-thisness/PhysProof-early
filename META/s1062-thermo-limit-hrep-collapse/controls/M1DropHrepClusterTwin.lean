import «META».«s1062-thermo-limit-hrep-collapse».ThermoLimitHrepCollapse

/-!
TWIN of mutant M1 -- EXPECTED TO PASS (positive control for the mutant harness).

Identical to `M1DropHrepCluster.lean` except that the `_hrep` binder is kept and closes the
`suffices` goal. It passes, so M1 fails exactly because `_hrep` was dropped.
-/

open PhysProof PhysProof.Constructive PhysProof.S1062ThermoHrep

example : ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ) (hm : 0 < m)
    (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
      |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
        C * Real.exp (-m * ↑L)),
    familyReproducedByOSTheory d family →
    ClusterConclusion (schwinger_limit d family m C hm hC hdec) := by
  intro d family m C hm hC hdec h
  suffices hrep : familyReproducedByOSTheory d family by
    rw [schwinger_limit_eq_trivial_of_hrep d family m C hm hC hdec hrep]
    exact trivial_clusterConclusion
  exact h
