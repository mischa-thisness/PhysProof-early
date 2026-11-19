import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWightman

/-!
TWIN of M3 -- EXPECTED TO PASS. The same script as `M3InvertedRescale.lean` with the target
`2π · m` replaced by `m / (2π)`. So M3 fails on its claim, not on the script.
-/

example (m : ℝ) {μ : ℝ} (hμ : 0 < μ)
    (h : IsGreatest {Δ : ℝ | (PhysProof.freeScalarField μ hμ).hasMassGap Δ} m) :
    μ = m / (2 * Real.pi) := by
  have hpi : 2 * Real.pi ≠ 0 := by positivity
  have hg : IsGreatest {Δ : ℝ | (PhysProof.freeScalarField μ hμ).hasMassGap Δ}
      (2 * Real.pi * μ) := by
    rw [← PhysProof.WightmanTie.freeWightman_eq μ hμ]
    exact ⟨(PhysProof.WightmanTie.freeWightman_hasMassGap_iff μ hμ).mpr
      ⟨by positivity, le_rfl⟩,
      fun _ hΔ => ((PhysProof.WightmanTie.freeWightman_hasMassGap_iff μ hμ).mp hΔ).2⟩
  rw [h.unique hg]
  field_simp
