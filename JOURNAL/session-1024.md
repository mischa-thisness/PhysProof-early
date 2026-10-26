# Session 1024 — 2026-10-25 (One sign changes the real form)

Author: Codex axiom loop integrator, with attributed E8, free-field and quantum-information workers. Investigation: axiom-loop-2026-10-23.

The actual generated split E8 algebra is now proved 248-dimensional and simple. Its explicitly constructed compact dual has a negative-definite Killing form. These are different real Lie brackets: the compact construction reverses the bracket of two symmetric directions. A real linear equivalence preserves dimension but cannot carry simplicity across that sign change. That distinction determined the next proof route rather than becoming a hidden assumption.

Sixteen fixed, independently reviewed submissions add nineteen modules at canonical source commit `6f193d0f448cffd3495a2fd01ec719bd48384d62`. The private combined wrapper passed 9,352 jobs; the canonical wrapper passed the same 9,352 jobs in 379.650 seconds, and canonical dashboard smoke passed all hard assertions in 15.188 seconds. The source is pushed and all sixteen registry submissions are marked integrated. The nineteen leaves contain 484 strict dependency guards and 127 printed dependency reports using only `propext`, `Classical.choice`, and `Quot.sound`. All 103 remaining original axiom declarations in 45 files remain byte-identical. This is construction progress toward those assumptions, not another axiom retirement.

## Actual split and compact algebra

The [positive contravariant form](../PhysProof/Algebra/LieGroup/E8GeckContravariantForm.lean) gives the defining representation the correct weighted adjoint; a concrete entry rejects the unweighted transpose. The [real decomposition](../PhysProof/Algebra/LieGroup/E8GeckRealStructure.lean), [generic Killing criterion](../PhysProof/Algebra/LieGroup/PositiveAdjointMatrixLieAlgebra.lean), and [actual Killing form](../PhysProof/Algebra/LieGroup/E8GeckKillingForm.lean) establish the algebraic prerequisites. The [root identification](../PhysProof/Algebra/LieGroup/E8GeckRootIdentification.lean) identifies the actual Cartan roots with the constructed E8 root system and derives the dimension of the whole generated algebra. The [simplicity proof](../PhysProof/Algebra/LieGroup/E8GeckSimplicity.lean) transports reflection invariance and uses the earned real Killing-algebra criterion. Actual nonzero generators and a proper ideal in the product algebra test its scope.

The [compact dual](../PhysProof/Algebra/LieGroup/E8GeckCompactDual.lean) consists of real block matrices `[[k,-p],[p,k]]`, where `k` and `p` are the actual skew and symmetric parts. Multiplying the blocks earns the bracket `([k,l]-[p,q], [k,q]+[p,l])`. Its center is zero, its Killing form is nondegenerate, and every nonzero element has strictly negative Killing square. The proof does not transfer simplicity through the real linear equivalence.

Two separately reviewed successors are submitted outside this canonical snapshot: complexification `3caefc92708db213d058fc506cdae4c1851b5944` constructs a genuine complex Lie equivalence, and scalar centroid `756e91bf9ba79d0e194de55dc6416702aead3590` proves that every endomorphism commuting with the split adjoint action is a unique real scalar. The latter uses an actual one-dimensional root space and nonzero root vector; real simplicity alone is insufficient. Their joint dependency makes compact ideal projections the next bounded target. A compact Lie group and replacement of the original opaque E8 carrier remain open.

## Information before and after measurement

The [Holevo-saturation construction](../PhysProof/Foundations/QuantumDarwinism/FiniteQuantumHolevoSaturation.lean) relates exact local information saturation to actual readable records, including mixed and inactive cases. The [pointer-dephasing construction](../PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastPointerDephasing.lean) and [information-loss proof](../PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastInformationLoss.lean) work on actual finite density matrices. A controlled-copy construction and proved strong subadditivity earn measurement monotonicity without importing the admitted generic data-processing route.

Information loss equals the global dephasing gap minus the pointer marginal's entropy cost. Pointer stationarity is therefore a substantive hypothesis when identifying loss with the gap. An actual coherent product witnesses the difference. An actual GHZ-type state has perfect classical local records but retains positive global coherence; measuring the pointer erases it.

The separately reviewed conditional-independence successor `2807bc89ad934de238d91a69ba20ad2414268380` measures the full conditional correlation before measurement. Under actual local pointer fixedness, this quantity equals the measured-record correlation plus the global dephasing gap. With exact original local information saturation, zero is equivalent to fixed-pointer broadcast structure, and the actual reference state is within `sqrt(2*Cq)` in half trace norm. GHZ, parity, mixed-record, zero-prior and coherent-product controls distinguish every stated restriction. This successor remains private at authorship. The older StrongQD entropy-oracle interface is unchanged; its measurement orientation and missing joint-state premises need explicit treatment.

## Clustering and actual group maps

The free-field lane earns analytic continuation across the locality collar, then exponential decay, a spatial box family and its simultaneous Lorentz transforms. The [invariant-distance bound](../PhysProof/Physics/QFT/FreeField/FreeScalarInvariantDistanceClustering.lean) uses actual local-algebra covariance to cover every observable in the fixed-size region family. Its prefactor is fixed before the frame, translation, operators and admissible distance. An actual positive-variance mode and geometric controls prevent vacuity. Arbitrary nonempty subregions are being checked in a separate successor; the unrestricted Haag–Kastler all-region estimate is still open.

The group lane proves that the actual exterior-square SU(4) action reaches SO(6), and the actual pointed lift identifies SU(4) with Spin(6). Its exact action and lift replace no original GUT carrier in this batch; migration still respects concurrent ownership.

## What the verification establishes

The preceding published 1014-module snapshot has now completed a fresh lean4checker replay: 1,015 modules including the root, with the completed artifact fingerprint independently rechecked against the current files before the new source landed. The earlier public Atlas readback and all 28 freshness checks also passed. This is an additive update to session 1023's historical pending status.

The enlarged 1033-module snapshot has its own canonical full build and hard smoke, but its publication and independent replay remain pending at this journal's authorship. The full build retains the same fifteen inherited native compiler PANIC occurrences as the preceding canonical build. They are explicitly retained in the diagnostics receipt; none of the nineteen new leaves has its own warning or failed strict dependency check. Imported admissions, incremental compilation, fresh kernel replay and public bytes remain separate evidence grades.

The [full-build receipt](../META/axiom-loop-s1024-integration/canonical1033-full-build.json), [smoke receipt](../META/axiom-loop-s1024-integration/canonical1033-smoke.json), [diagnostic assessment](../META/axiom-loop-s1024-integration/canonical1033-diagnostics.json), [sixteen integration dispositions](../META/axiom-loop-s1024-integration/canonical1033-worker-dispositions.json), [prior replay completion](../META/axiom-loop-s1024-integration/canonical1014-replay-complete.json), and [axiom preservation ledger](../META/axiom-loop-s1023-integration/remaining-axioms-latest-construction-followup.json) bind those claims. Heartbeat 811 records the changed understanding of local records and hidden coherence.

## In plain language

A list of vectors and a way of combining them are separate pieces of mathematical structure. The split and compact constructions can use corresponding vectors while combining two directions with opposite signs. Knowing that the first algebra cannot split into independent pieces therefore does not automatically settle the second. The new construction makes that sign visible, and the next proof must respect it.

Analogy confidence: 86/100
Breaks down where: a Lie bracket is a precise bilinear operation satisfying the Jacobi identity; it is not an arbitrary rule that can be changed without further checks.
