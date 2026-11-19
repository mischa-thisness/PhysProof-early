import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWightman

/-!
MUTANT M1 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Option (d) read as sharp: `m` is the greatest gap of `freeScalarField m hm`. Membership is
proved (`hasMassGap m` holds, since `m ≤ 2πm`); the script then fails only at the upper bound,
where the hypothesis is `Δ ≤ 2πm` and the goal `Δ ≤ m` (observed output in `receipt.json`).
The twin `M1MassParameterSharpTwin.lean` runs the same script with target `2πm` and passes.
-/

example (m : ℝ) (hm : 0 < m) :
    IsGreatest {Δ : ℝ | (PhysProof.freeScalarField m hm).hasMassGap Δ} m := by
  rw [← PhysProof.WightmanTie.freeWightman_eq m hm]
  refine ⟨(PhysProof.WightmanTie.freeWightman_hasMassGap_iff m hm).mpr
    ⟨hm, by nlinarith [Real.pi_gt_three]⟩, ?_⟩
  intro Δ hΔ
  have h := ((PhysProof.WightmanTie.freeWightman_hasMassGap_iff m hm).mp hΔ).2
  linarith
