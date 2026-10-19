# Positive Hermitian spectral scaling

The source proves that positive real matrix scaling multiplies every descending ordered eigenvalue by the same factor, including all repeated eigenvalues. Any corresponding ordered eigenvalue difference is positive exactly when it was positive before scaling. This supplies the analytic denominator-clearing bridge needed by the finite-lattice decision construction.

Fresh origin/main base: `3aecebab5513f1cbebc199eb30ebd2efe37c6e10`. Owned source: `PhysProof/Analysis/Hermitian/PositiveScaling.lean`; owned evidence is this directory. Source imports only Mathlib and the existing strict kernel guard. No additional campaign dependency, original statement change, axiom retirement, toolchain change, canonical report regeneration, lifecycle, or publication.

Public API is in PhysProof.HermitianPositiveScaling. `eigenvalues₀_real_smul` proves the ordered spectrum formula. `eigenvalues₀_of_eq_real_smul hA hB hc hBA i` accepts a separately named B with B=c•A. `eigenvalues₀_sub_of_eq_real_smul` and `gap_pos_iff_of_eq_real_smul` transport the exact difference used at indices N-2 and N-1. Complex-cast scalar variants are included. `isHermitian_real_smul_iff` and `isHermitian_complex_smul_iff` require only a nonzero real scalar and prove the actual matrix Hermiticity equivalence.

Proof: spectral diagonalization gives the full characteristic polynomial of the scaled matrix. Its root multiset is the image of the original root multiset, retaining multiplicity. Positive multiplication transports descending sort, so every ordered index scales. The pair-gap equivalence follows from positivity of the same scalar. No simple-spectrum or nonzero-gap hypothesis is used to prove the scaling law.

Validation: wrapper build06 passed3330 jobs with17 strict pure-kernel guards and zero warnings. Build03 checked the core scaling theorem and build04 checked consumer interfaces. Failed builds01,02,05 remain preserved; build05 failed only because an exhaustive negative-control tactic attempted to continue after closing a contradictory branch. Four final scoped honesty scans each report zero findings. This is local targeted build evidence, not a clean independent kernel replay or integration/publication receipt.

Controls: scaling diag(2,0,0) by3 has characteristic polynomial X^2*(X-6), explicitly retaining the repeated zero roots. A concrete ordered-index example instantiates the main theorem on this matrix. Zero scaling collapses the nonzero matrix. A descending sequence (2,0,0) becomes non-descending under negative scaling, illustrating why positive scaling is required for the unchanged index order.

Remaining work belongs to the exact finite-lattice decision assembly: connect the positive denominator-clearing equality and computable finite determinant search, then discharge finite_lattice_gap_decidable_axiom without altering its type. This module alone claims no axiom retirement.

Plain language: changing the positive unit of energy rescales all energy levels and gaps without changing their order or degeneracy. Confidence98/100: the formal claim is finite-dimensional complex Hermitian linear algebra, not a continuum or numerical approximation claim.
