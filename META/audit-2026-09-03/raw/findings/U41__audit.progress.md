# U41 — PhysProof/Physics (small-dirs group) — COMPLETE

## DONE (all 3 files read in full, line by line)
- PhysProof/Physics/Quantum/WheelerDeWitt.lean (293)      -> findings 001-006, 028
- PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean (372) -> 007-013, 024, 027
- PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean (528)    -> 014-023
- Cross-cutting: 025 (Mathlib/peer subsumption), 026 (best next theorem)

## Probes (all under scratchpad/agents/U41/)
- p2.lean: PhysProof.causallyPrecedes shadows the CausalStructure export (type-mismatch
  error proves it); `causallyPrecedes ![1,0,0,0] 0` accepted (orientation);
  the causal hypothesis in timeOrderedProduct_causal_factorization_unconditional is inert
  (same witness proves the hypothesis-free AND the spacelike variant);
  `sInf (∅ : Set ℕ) = 0`; distribution_extension_exists is `rfl`-independent of its `_sd`.
- p3.lean: zeroWDW : WheelerDeWittEquation built from Ψ ≡ 0 (degenerate model, all fields
  incl. `normalizable`); #print axioms on the three placeholders; #print WdwVsStoneHolds
  -> `opaque ... : Prop` (no body).

## External checks
- .lake mathlib pin 0c154d6710 (2026-04-04); TemperedDistribution.lean added 2025-12-12 -> stale blocker.
- Crossref: 5 wrong/nonexistent DOIs in EpsteinGlaser's REFERENCES (3 Epstein-Barr virology hits).
- git log -S over --all -- '*.lean': 0 commits for 5 phantom .sorry-db "done" YangMills2D names.

## OPEN QUESTIONS
- Does any generator consume .sorry-db provenance:"vanished" records for dashboard/journal narration?
  (If so, finding 016's phantom "done" confinement record leaks into prose.)
