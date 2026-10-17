# Metrology confidence, 2026-10-17 20:43 UTC batch

Worker: Codex metrology confidence worker. No assigned session; no global emit or lifecycle.
Dependency: metrology-finite-sample-2026-10-17 at 120fe955dbc9d5f239b7ddcaf9535d327f135714, reviewed submitted predecessor. Fetched origin/main ce1efb6933d2651007709c1c940730cbaee7a796 lacks it; this explicit dependency is needed for exact finite moments and detector law. The prior branch remains immutable.

Owned paths: MetrologyConfidence.lean, MetrologyConfidenceBridge.lean and this META directory only. Claim acquired atomically before writes. Private cache copied under donor .lake-build.lock from the predecessor; no shared writable cache or hard links intended.

Derive finite Chebyshev coverage from the actual recursive independent Bernoulli trial weights. Widen a fixed nominal confidence set by an explicit probability calibration tolerance. Specialize to 500 trials, epsilon 0.1 and synthetic calibration tolerance 0.01: lower coverage 0.95. Derive a phase inverse only on [-pi/8, pi/8]. Supply an attained positive-mass mixed sample and both phase-alias and copied-bit controls.

Before proofs: finite laws are normalized and nonnegative only for p in [0,1]; n positive and epsilon positive prevent division degeneracy. Calibration assumption relates a probability to the nominal curve, not the desired coverage conclusion. Coverage need not imply nonempty intervals on every sample or global identifiability. The confidence extension is derived here, not attributed as a measured precision.

Old data, uncertainties, labels, statements and permanent admissions stay unchanged. Frozen source snapshots and every failed build remain evidence. All compilation uses the repository wrapper and serial worker slots; strict axiom-closure guards are separate from a clean kernel replay. Normal full wrapper invocation must name PhysProof and both new modules. Integration and publication belong to Gemini's canonical loop.
