# Finite Hermitian gap mesh

This source proves an exact analytic characterization of a strict gap between the two lowest ordered eigenvalues of a Gaussian-integer Hermitian matrix of dimension at least two. The equivalent finite condition searches explicit rational mesh points, skips every vanishing leading principal minor, and requires Jacobi sign-change count exactly one. It preserves multiplicity and the original assembled-matrix Hermiticity condition.

Fresh base: `3aecebab5513f1cbebc199eb30ebd2efe37c6e10`. Reviewed mathematical dependencies: ComplexJacobiCount `344c83c9401b6c577eedf89096ea39eaee3dc489` and TensorDifference `cd79d34b16a0ae730f3a763e4d32c4e8b3e2d249` (which includes RationalComplexRootBounds `573908cfd65c7db7c6fed94901e45fe8a8599c68`). Owned source: `PhysProof/Analysis/Hermitian/FiniteGapMesh.lean`; owned evidence is this directory. No existing statement, original axiom, toolchain, canonical report, global lifecycle, or publication changed.

Public parameters: D=n*(n+1), C=spectralDifferenceCoeffBound n B, q=(D+2)*(C+1), radius=q*(n*B+1). Search k<2*radius+1 with threshold ((k:integer)-radius)/q. All parameters use only natural/integer/rational arithmetic. The proof uses floors to establish existence inside this fixed finite search; evaluating the algorithm never requires floor of an eigenvalue or choosing an algebraic root. The literal Fin n orderedEigenvalues sequence differs from Mathlib eigenvalues₀ only by the card(Fin n)=n index cast.

The bad-threshold polynomial is the product of all leading characteristic polynomials. It is monic, hence nonzero; its degree is at most D. D+1 consecutive mesh points cannot all be roots. The strict separation theorem places these points in the bottom gap, and the entry norm bound places them inside the finite search radius. Guarded Jacobi count one is equivalent to exactly one eigenvalue below the threshold, with multiplicity.

Validation: wrapper build06 passed3341 jobs with twenty strict pure-kernel guards and no owned warnings. Inherited warnings are existing long lines in CauchyInterlacing and KroneckerMulVec. Build05 already passed the complete mathematical layer. Earlier logs preserve API/cast/tactic failures; none are erased. Four scoped honesty scans each report zero findings. Source compilation is local wrapper evidence, not an independent clean replay or integration/publication receipt.

Controls: the actual Gaussian matrix [[0,i],[-i,0]] has a good mesh point; the explicit index183736 at n=2,B=1 equals threshold1/2. A zero2matrix cannot pass any guarded count-one test. Dimension1 has a count-one threshold despite lacking a second eigenvalue, establishing why n>=2 is explicit.

Remaining work: encode determinant/minor signs and the finite search as a computable predicate, connect the exact descriptor assembly and denominator clearing, and only then discharge finite_lattice_gap_decidable_axiom with its unchanged type. This module claims no new axiom retirement and no computability theorem.

Plain language: a computable spacing bound guarantees that a sufficiently fine finite grid hits every real spectral gap; a finite determinant-sign test identifies the gap above a unique lowest eigenvalue. Confidence95/100: the grid is intentionally enormous, so this establishes finite decidability infrastructure rather than a practical numerical solver.
