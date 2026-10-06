# refute-counts-C-13 findings

## F1 (REASONED, reproduced) — the four cited lines exist as claimed
sed of HaagKastler.lean 660-700, SpectralGapUndecidability.lean 680-710, MathLibDebt.lean 435-460 and 655-680 at HEAD (fa82c1040):
- HaagKastler.lean: "Cf. the session-250 template at `transferMatrix_spectral_square_root_exists` (TransferMatrix.lean) + `multivariate_UAT_relu_mlp_certified` (NeuralApproximation.lean) + `stones_theorem_bijection_nontrivial_axiom` (StonesTheorem.lean)."
- SpectralGapUndecidability.lean: "Cf. session-250 template at `borchers_wightman_hk_net` + `borchers_wightman_hk_gap_transfer` (HaagKastler.lean) and `stones_theorem_bijection_nontrivial_axiom` (StonesTheorem.lean)."
- MathLibDebt.lean ~447: "(using the in-house stones_theorem_bijection_nontrivial discharge from L1)" ; ~666: "(use stones_theorem_bijection_nontrivial discharge from L1)". Both followed by "Depends on: stones_theorem_bijection_nontrivial_axiom (above) ... a theorem since s913".
