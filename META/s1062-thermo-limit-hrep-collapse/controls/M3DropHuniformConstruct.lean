import «META».«s1062-thermo-limit-hrep-collapse».ThermoLimitHrepCollapse

/-!
MUTANT M3 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

The type of `constructInfiniteVolumeLimit` with `huniform` dropped (`hdecay` kept), attacked
with the proof of `constructInfiniteVolumeLimit_exact_type`. It fails exactly at the goal
`familyReproducedByOSTheory d family`, which `hdecay` does not supply. The main file proves
the mutant statement false (`construct_type_without_huniform_false`, witness
`constTwoFamily 4`, `Δ₀ = 1`).
-/

open PhysProof PhysProof.Constructive PhysProof.S1062ThermoHrep

example : ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (Δ₀ : ℝ) (_hΔ₀ : 0 < Δ₀)
    (_hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L)),
    Nonempty (InfiniteVolumeLimitData d family Δ₀) := by
  intro d family Δ₀ hΔ₀ _hdecay
  suffices hrep : familyReproducedByOSTheory d family by
    exact nonempty_limitData_of_hrep d family hrep Δ₀ hΔ₀
