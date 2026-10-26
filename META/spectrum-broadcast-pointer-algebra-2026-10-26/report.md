# Actual common-pointer operator algebra

The new leaf proves `commonPointerLoss ρ = 0 ↔ BlocksCommute ρ` for actual finite density matrices with three environment fragments. `BlocksCommute` tests all pairs of system coefficient matrices obtained from the actual three partial traces. The unitary basis is shared by every fragment. Singular states and degenerate system spectra are included.

The actual SBS corollary retains `OriginalLocalSaturation ρ`. Under that premise, a basis with actual fixed-pointer SBS exists exactly when the coefficient family commutes and the original conditional total correlation vanishes. Neither hypothesis is discarded, and no original opaque predicate, axiom, or imported source is changed.

## Mathematical route

1. Hermiticity of each actual reduced density matrix identifies the adjoint of the coefficient indexed by `(x,y)` with the coefficient indexed by `(y,x)`. A system rotation conjugates every coefficient by the same unitary. Pointer fixedness is equivalent to diagonality of every coefficient.
2. The predecessor's attained common-loss criterion converts zero loss into simultaneous local fixedness. Diagonal matrices commute, and unitary conjugation is injective, giving the forward implication.
3. For the converse, the adjoint-closed commuting family supplies commuting Hermitian real and imaginary parts. Mathlib's `LinearMap.IsSymmetric.iSup_iInf_eq_top_of_commute` and `orthogonalFamily_iInf_eigenspaces` provide the joint eigenspace decomposition. Only nonzero joint eigenspaces are retained; their index type is finite by `iSupIndep.fintypeNeBotOfFiniteDimensional`. The subordinate orthonormal basis then produces an actual unitary. This does not assume a full-rank state, simple spectrum, or the sought diagonalizing basis.
4. The original coefficients are reconstructed from their two Hermitian parts. The resulting unitary diagonalizes all three fragments' coefficient matrices simultaneously. The earned common-loss criterion yields zero loss.

The generic simultaneous-diagonalization helper allows an arbitrary family index type. The finite-dimensional vector space makes the nonzero joint-eigenspace family finite. It does not incorrectly assume that the whole character function type is finite.

## Concrete controls

The negative control is an actual positive mixture of a correlated Z-basis pair and an X-basis pair, with independent white noise in the unused fragment. A pure third spectator makes the full state singular. Actual partial traces yield

- first fragment: `I/4 + (Z ⊗ Z)/8`;
- second fragment: `I/4 + (X ⊗ X)/8`;
- third fragment: the uniform qubit tensored with a pure record.

The first fragment is pointer fixed in the coordinate basis; the second is pointer fixed after the actual Hadamard system rotation. The third is a product state. Thus each independently optimized first-factor projective discord is zero. Two cross-fragment system coefficients have ordered-product entries `3/64` and `1/64`, so they do not commute and the attained common loss is strictly positive.

The system marginal is the uniform qubit. Every unitary is therefore admissible: this obstruction persists even when the degenerate marginal imposes no basis restriction. The third fragment has mutual information zero while the system entropy is `log 2 > 0`, proving that the example fails `OriginalLocalSaturation`. It is not a counterexample to the saturation-qualified SBS theorem.

The full matrix has diagonal entry `3/16`, whereas the corresponding squared-matrix entry is `5/128`, proving it is not a pure projector. An entire zero row earns determinant zero. Positive controls use three active mixed records, an inactive entangled and overlapping conditional block with a zero realized principal block, and a coherent product whose coordinate dephasing gap is positive although a common SBS basis exists.

## Validation and retained attempts

The final targeted build uses the unchanged project wrapper, `LAKE_NO_EMIT=1`, and inherited CPU affinity `18,19`. All 61 public declarations, including the index abbreviation and concrete definitions, have strict standard-axiom guards. Eleven load-bearing and control declarations have complete printed closures. The final build passes 8,334 jobs with no diagnostics from this leaf. Exact timing, hashes, artifact identities and inherited diagnostics are in `validation.json` and `imported-diagnostics.json`.

All nine attempted source snapshots, complete raw logs, and build receipts are retained as deterministic gzip files with exact roundtrip hashes in `retention-manifest.json`. Attempts 1–5 repaired beta reduction, namespace selection, the finite nonzero-joint-eigenspace index, dependent `Pi.single` inference and a conjunction projection. Attempt 6 passed the core construction. Attempt 7 added exact controls but needed explicit beta reduction before rewriting congruence equalities. Attempt 8 needed the qualified total-correlation namespace and line wrapping. Attempt 9 passes the full source, all controls and strict guards. No failed attempt is discarded.

All 2,310 preexisting Lean files and four configuration/wrapper files are checked both against their initial hashes and the exact predecessor Git blobs. All dependency packages remain tracked-clean at the manifest revisions. Explicit load-bearing primary inputs and produced artifacts are separately hashed. The primary-input list is not represented as a complete transitive import graph.

## Scope and limitations

This is an incremental targeted private-cache wrapper build, not an independent clean replay, a full-project integration build, or a publication receipt. Inherited imported admission warnings and cached native compiler PANIC diagnostics from `QuantumInfo.Finite.CPTPMap.CPTP` remain visible and are counted separately. No own PANIC, admission, or nonstandard named-declaration closure is introduced. Pure closure checks establish logical dependency limits; they do not certify unrelated native compilation or erase imported admissions.

No equivalence with environment-measured discord or arbitrary-POVM optimization is asserted. Individual optimized projective discords do not supply a shared basis, as the actual control demonstrates. There is no quantitative lower-bound formula for the positive common loss and no approximate record-orthogonalization claim. The original opaque StrongQD/SBS interface, original axioms and all predecessor sources remain unchanged. This is a substantive finite-state construction, not an original axiom retirement.

The exact dependency is reviewed commit `4acf65af0d0730c35267e2fd718181887fa5f507`. Session 1025 and the two exact owned paths are recorded in `setup.json`. The ordinary isolated worktree was explicitly authorized; no managed worktree request or task-specific managed failure is claimed. Source and evidence are to be frozen for independent review before normal signed submission. Integration, canonical lifecycle and publication remain the parent's responsibility.
