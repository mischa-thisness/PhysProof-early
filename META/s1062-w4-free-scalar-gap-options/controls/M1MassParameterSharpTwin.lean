import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWightman

/-!
TWIN of M1 -- EXPECTED TO PASS. The same script as `M1MassParameterSharp.lean`, with the
target `m` replaced by `2πm`. So M1 fails on its claim, not on the script.
-/

example (m : ℝ) (hm : 0 < m) :
    IsGreatest {Δ : ℝ | (PhysProof.freeScalarField m hm).hasMassGap Δ} (2 * Real.pi * m) := by
  rw [← PhysProof.WightmanTie.freeWightman_eq m hm]
  refine ⟨(PhysProof.WightmanTie.freeWightman_hasMassGap_iff m hm).mpr
    ⟨by positivity, by nlinarith [Real.pi_gt_three]⟩, ?_⟩
  intro Δ hΔ
  have h := ((PhysProof.WightmanTie.freeWightman_hasMassGap_iff m hm).mp hΔ).2
  linarith
