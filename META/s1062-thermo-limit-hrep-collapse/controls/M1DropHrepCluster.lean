import «META».«s1062-thermo-limit-hrep-collapse».ThermoLimitHrepCollapse

/-!
MUTANT M1 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

`mathlib_debt_limit_cluster_decomposition` with the `_hrep` binder dropped, attacked with the
exact proof of `cluster_decomposition_exact_type`. The proof reaches the pin, asks for
`familyReproducedByOSTheory d family`, and fails exactly there: the goal is not derivable
from `hdec`. The main file proves the mutant statement false
(`cluster_type_without_hrep_false`, witness `constTwoFamily 4`).
-/

open PhysProof PhysProof.Constructive PhysProof.S1062ThermoHrep

example : ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ) (hm : 0 < m)
    (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
      |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
        C * Real.exp (-m * ↑L)),
    ClusterConclusion (schwinger_limit d family m C hm hC hdec) := by
  intro d family m C hm hC hdec
  suffices hrep : familyReproducedByOSTheory d family by
    rw [schwinger_limit_eq_trivial_of_hrep d family m C hm hC hdec hrep]
    exact trivial_clusterConclusion
