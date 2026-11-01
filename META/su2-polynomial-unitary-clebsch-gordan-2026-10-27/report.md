# Symmetry separates the channels and fixes their norms

The actual polynomial Clebsch–Gordan decomposition is now unitary in the standard Euclidean Hilbert spaces. Its cross-Gram maps intertwine the native SU(2) actions. Distinct irreducible degrees force the cross-Gram maps to vanish, while complex Schur's lemma makes each self-Gram map scalar. Evaluating the highest-vector entry identifies that scalar with an explicit strictly positive finite squared-norm sum. Positive inverse square roots normalize the constructed channels without changing their determinant-polarization coefficients or phases arbitrarily.

The new leaf proves both rectangular matrix identities `Cᴴ * C = 1` and `C * Cᴴ = 1`. The first uses the earned Gram identities; the second uses surjectivity of the previously proved actual injection sum. Their resulting `LinearIsometryEquiv` has the actual coefficient formula, conjugate-transpose inverse, and native block/product equivariance. No independent dimension permutation stands in for this construction.

In the fundamental example, the raw triplet has squared norm four and scales by 1/2; the alternating singlet has squared norm two and scales by 1/sqrt(2). Every ordered coefficient is checked. The all-vector map agrees with the earlier singlet-first unitary after an explicit degree-first/singlet-first reordering, including the opposite signs of the two singlet off-diagonal entries. Both scalar-factor Gram norms are one in every degree, and the zero-degree coefficient is one. The raw triplet Gram matrix is explicitly unequal to the identity, showing why injective equivariance alone did not give an isometry.

## Scope and dependency

Only `PhysProof/Algebra/LieGroup/SU2PolynomialUnitaryClebschGordan.lean` and its matching META directory are owned. The exact predecessor is independently reviewed, signed, submitted algebraic CG commit `b4eeb89d03969d0ff0336bbeb76fdd5afb7b633f`. All 2,661 previously tracked Lean files, including historical snapshots, and four configuration/build-wrapper files are checked against both their initial hashes and exact predecessor Git blobs. No predecessor source, foreign-owned SU2Irreps interface, or original axiom changes.

The proposal's scalar self-Gram argument is implemented with the pinned native `Representation.IsIrreducible.algebraMap_intertwiningMap_bijective_of_isAlgClosed` API. Its primary proof reduces finite-dimensional irreducible endomorphisms over the algebraically closed complex field to scalars. The actual Gram equivariance, actual irreducibility premises, positive scalar identification, and both norm identities remain earned here. The corresponding API files are explicitly pinned. This avoids duplicating the primary algebraic result and changes neither theorem strength nor assumptions.

## Validation and retained attempts

Final attempt 10 passed all 8,299 targeted wrapper jobs in 16.605 seconds. The 704-line leaf has 73 active named strict guards and twelve complete standard-only printed closures. It has zero own warnings or errors, no admission, and no PANIC. The raw replay includes 533 inherited dependency warnings and two unchanged Connection admission diagnostics; these are disclosed separately from the new declaration closures.

All ten complete attempted sources, raw logs, and terminal receipts are retained externally and as deterministic tracked gzip copies with exact roundtrip hashes. Attempts 01–04 diagnose the Gram layer; attempt 04 retains an inherited typeclass-heartbeat failure repaired by targeted simplification, without increasing a limit. Attempt 05 passes the Gram prerequisite. Attempts 06–09 add the full unitary construction and concrete controls, retaining each finite-index/scalar elaboration failure. Final attempt 10 checks all endpoints and controls together. There are no interrupted or truncated diagnostic prefixes in this task.

Eight scoped heuristic scans have zero findings. Their full output, isolated-root limitations and definitional-closure classifications are retained. Ten dependency repositories are checked clean at their exact manifest revisions. The private `.lake` is a reflink copy of the reviewed predecessor cache; the unchanged wrapper runs with CPU affinity 20–21, two Lean threads, explicit investigation identity, no borrowed session, and `LAKE_NO_EMIT=1`.

This is a private targeted incremental wrapper build plus strict named declaration-closure evidence. It is not an independent cache-free replay, an external kernel certificate, canonical integration, or publication. The imported environment is not claimed admission-free.

## Remaining boundary

The concrete native all-degree unitary CG construction is proved. Its channel scale is an explicit finite squared-norm computation, not a claimed new closed factorial formula. This task does not establish Haar-integral matrix-coefficient orthogonality, classification of every abstract SU(2) representation, 6j/recoupling identities, or a universal phase convention beyond the checked construction. The foreign-owned opaque CG interface still requires a separately reviewed interface migration. Independent full source/API/evidence review is required before normal signed branch submission.
