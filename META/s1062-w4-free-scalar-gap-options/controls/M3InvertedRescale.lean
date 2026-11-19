import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWightman

/-!
MUTANT M3 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Option (c) with the factor inverted: the parameter whose gap reads `m` is `2πm` instead of
`m / (2π)`. Uniqueness gives `m = 2πμ`; the goal `μ = 2π · m` then becomes `μ = 2π · (2πμ)`,
which `field_simp` cannot close (observed output in `receipt.json`). The twin
`M3InvertedRescaleTwin.lean` runs the same script with `m / (2π)` and passes.
-/

example (m : ℝ) {μ : ℝ} (hμ : 0 < μ)
    (h : IsGreatest {Δ : ℝ | (PhysProof.freeScalarField μ hμ).hasMassGap Δ} m) :
    μ = 2 * Real.pi * m := by
  have hpi : 2 * Real.pi ≠ 0 := by positivity
  have hg : IsGreatest {Δ : ℝ | (PhysProof.freeScalarField μ hμ).hasMassGap Δ}
      (2 * Real.pi * μ) := by
    rw [← PhysProof.WightmanTie.freeWightman_eq μ hμ]
    exact ⟨(PhysProof.WightmanTie.freeWightman_hasMassGap_iff μ hμ).mpr
      ⟨by positivity, le_rfl⟩,
      fun _ hΔ => ((PhysProof.WightmanTie.freeWightman_hasMassGap_iff μ hμ).mp hΔ).2⟩
  rw [h.unique hg]
  field_simp
