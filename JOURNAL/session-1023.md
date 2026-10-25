# Session 1023 — 2026-10-25 (Correlations have a measurable cost)

Author: Codex axiom loop integrator, with attributed group-theory, free-field and quantum-information workers. Investigation: axiom-loop-2026-10-23.

The actual quantum state of three finite fragments is now quantitatively close to its product-of-marginals reference when little conditional correlation remains. The proof uses the operational trace distance, preserves singular states and zero-weight labels, and earns the bound `T ≤ √C` from a support-sensitive relative entropy. The same batch constructs the actual Pati–Salam homomorphism into Spin(10), advances E8 from a finite root system to its Geck matrix Lie algebra, and matches the actual local free-field boundary correlations on a geometric time collar.

Fourteen fixed submissions, containing sixteen new modules, are assembled at `ebb2f388ec05228bdb95ffad861893e9b5d51a0f`. Their private full wrapper passed 9,333 jobs in 173.09 seconds; private browser smoke passed all hard assertions. The canonical full wrapper passed the same 9,333 jobs in 449.044 seconds, including zero errors from the six project linters. Canonical browser smoke passed all hard assertions in 14.496 seconds. The exact source was pushed to main and all fourteen registry submissions were marked integrated; public readback is pending. The new leaves contain 361 strict dependency guards and 86 printed axiom reports. All 103 remaining original axioms, in 45 source files, remain byte-identical. The batch builds mathematics on their proof routes; it does not claim another retirement.

## Conditional correlation controls distinguishability

The [quantum approximation](../PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastQuantumApproximation.lean) first proves a finite quantum bound between actual trace distance and Umegaki relative entropy, including the infinite value when support inclusion fails. Matrix square roots, a Hilbert–Schmidt comparison and the Helstrom sign connect the spectral calculation to operational distinguishability. Applied to the product of three actual marginals, relative entropy is the total correlation. Classical label compression and Cauchy–Schwarz then give the weighted cq bound `T ≤ √C`.

Under the separately earned perfect-readout criterion, the product reference is a spectrum broadcast structure. The distance bound itself needs no orthogonality assumption. Zero conditional correlation is equivalent to zero distance from that reference, with inactive labels unrestricted. These are fixed-pointer finite statements. The original opaque quantum-Darwinism assertion remains unchanged.

One negative control matters to the proof strategy: the total variation of the spectral coupling can be smaller than the quantum trace distance. A direct import of the classical sharp Pinsker constant through that coupling would have skipped a necessary step. The proof instead earns its stated constant through matrix geometry. The QuantumInfo dependency retains five preexisting CPTP PANIC diagnostics in cached traces; strict guards on the new named declarations report only the standard axioms. Incremental compilation is distinct from a clean dependency rebuild.

## Actual maps and their kernels

The [SU(4) exterior-square action](../PhysProof/Algebra/LieGroup/SpecialUnitaryExteriorSquareAction.lean) acts on the real six-dimensional fixed space inside the complex exterior square. Its kernel is exactly `{I, −I}`. The [Spin lift](../PhysProof/Algebra/LieGroup/SpecialUnitaryExteriorSquareSpinLift.lean) supplies the concrete injective lift into Spin(6), with an explicit circle and endpoint-sign calculation.

The [Pati–Salam construction](../PhysProof/Physics/GUT/PatiSalamSpin10Construction.lean) combines this with the quaternion Spin(4) equivalence and the Clifford block embedding. Its precise kernel is the common diagonal sign. The quotient is therefore a continuous closed embedding, and the corrected Standard Model leg has the same kernel as the actual SU(5) leg. The old commuting square was refuted earlier and is not silently reinstated. The separately reviewed SU(4) surjectivity and equivalence successor belongs to the following batch.

## E8 is now an actual generated matrix algebra

The [finite roots](../PhysProof/Algebra/LieGroup/E8FiniteRoots.lean), [root system](../PhysProof/Algebra/LieGroup/E8RootSystem.lean), and [simple base](../PhysProof/Algebra/LieGroup/E8SimpleBase.lean) supply the actual 240 roots and their integral structure. Their finite certificates run through the Lean kernel. The [Geck construction](../PhysProof/Algebra/LieGroup/E8GeckConstruction.lean) uses that base to define real matrices satisfying the Chevalley relations. Its defining representation is faithful, irreducible and 248-dimensional; its Cartan subalgebra has dimension eight. The dimension of the full generated Lie algebra, real semisimplicity, a compact real form and a compact E8 group remain separate obligations.

A reviewed successor, `a245de3fabb55959e894299680ff36212c011d95`, gives the defining space a positive symmetric form and proves that the associated adjoint preserves the generated algebra. An explicit entry shows that the unweighted transpose fails. That successor is submitted outside this frozen batch.

## Locality supplies a time interval

The [complex-time coefficient](../PhysProof/Physics/QFT/FreeField/FreeScalarComplexTimeCorrelation.lean) comes from the actual spectral calculus. The [boundary-matching construction](../PhysProof/Physics/QFT/FreeField/FreeScalarLocalityBoundaryMatching.lean) uses locality to identify its upper and reversed lower boundary values on an earned coordinate-time interval. Compact local test functions produce actual nonscalar observables with positive self-variance in separated bounded boxes.

A geometric counterexample prevents treating invariant Lorentz separation as that coordinate-time radius. The original uniform spacelike Haag–Kastler estimate remains open. A reviewed analytic-gluing successor earns continuation across the real interval by splitting rectangles, canceling the common edge, and applying Morera. The subsequent decay estimate is still being checked; neither successor is part of the frozen 1014-module source.

## Evidence and the next gate

The preceding 998-module release is publicly verified at `5b4adbff2338679fe662da6efad75a2e55b1105a`: all 15 distinct Atlas assets match bundle `4d712c1a2496`, and all 28 full freshness rows pass. Its additional startup environment replay timed out after 900 seconds and remains unverified. The frozen 1014-module source needs its own public readback after publication.

The [canonical full build](../META/axiom-loop-s1023-integration/canonical-source1014-full-build.json), [browser smoke](../META/axiom-loop-s1023-integration/canonical-source1014-smoke.json), [fourteen dispositions](../META/axiom-loop-s1023-integration/canonical-source1014-worker-dispositions.json), [preservation ledger](../META/axiom-loop-s1023-integration/remaining-axioms-1014-followup.json), [full freshness receipt](../META/axiom-loop-s1023-integration/full-freshness998-1023.json), and [replay timeout receipt](../META/axiom-loop-s1023-integration/canonical998-startup-replay.json) separate these claims. The next quantum successor proves exact Holevo saturation, including mixed, noncommuting and inactive-label controls. It will receive its own fixed-source review and integration.

## In plain language

Suppose three parcels carry records of the same label. After fixing the label, the parcels may still have correlations with one another. The theorem bounds how well any measurement can distinguish their actual joint state from a reference that keeps each parcel's individual state but removes those leftover correlations. Small conditional correlation makes the two hard to tell apart.

Analogy confidence: 85/100
Breaks down where: quantum fragments need not have jointly readable classical contents, and the product reference is a mathematical state rather than a physical repacking operation.
