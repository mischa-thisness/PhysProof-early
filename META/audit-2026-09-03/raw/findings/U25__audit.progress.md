# U25 progress — COMPLETE

DONE (read in full, line by line):
- PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean (1843 lines)
- PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean (425 lines)

Probes (all compiled clean):
- agents/U25/p1.lean — axiom specialisation at n=3 (refutes the "#print axioms sees only [propext,choice,quot]" docstring claim)
- agents/U25/p2.lean — content_is_archimedean + degenerate_variant (physical_predictions_are_computable is invariant under computableZero)
- agents/U25/p3.lean — neural_extends_generalised (unused _hn/_hR) + neural_extends_for_n_le_4 (Weyl-axiom-free headline)

Cross-checks done: .axiom-closure-census.json, .sorry-db, pinned Mathlib (no eigenvalue
continuity / Courant-Fischer), peer libs (physlib CFC spectrum-continuity only; no overlap),
NeuralVerification.lean spectralGapMatrix/_continuous_split, FiniteDimSpectral.lean
computableSpectralGap/bisectNth axiom, ComputableReal.error_bound, references/DOIs (all correct).

15 findings appended (001-015). Nothing left open.
