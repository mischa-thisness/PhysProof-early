import «META».«s1062-thermo-limit-hrep-collapse».ThermoLimitHrepCollapse

/-!
TWIN of mutant M3 -- EXPECTED TO PASS (positive control for the mutant harness).

Identical to `M3DropHuniformConstruct.lean` except that `huniform` is kept and closes the
`suffices` goal through `hrep_of_huniform`.
-/

open PhysProof PhysProof.Constructive PhysProof.S1062ThermoHrep

example : ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (Δ₀ : ℝ) (_hΔ₀ : 0 < Δ₀)
    (_hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (_huniform : ∃ (Cinf : ℝ), 0 < Cinf ∧ ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f),
    Nonempty (InfiniteVolumeLimitData d family Δ₀) := by
  intro d family Δ₀ hΔ₀ _hdecay huniform
  suffices hrep : familyReproducedByOSTheory d family by
    exact nonempty_limitData_of_hrep d family hrep Δ₀ hΔ₀
  exact hrep_of_huniform d family Δ₀ huniform
