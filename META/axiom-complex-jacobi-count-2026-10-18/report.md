# Complex Hermitian guarded Jacobi count

This source proves that the sign changes of real leading determinants of `A-tI` count all complex Hermitian eigenvalues below t, with multiplicity, when every nonempty leading minor is nonzero. It extends the existing real-rational Jacobi route independently using the existing complex Cauchy interlacing theorem. No Foundations import was introduced into Analysis.

Fresh base: `3aecebab5513f1cbebc199eb30ebd2efe37c6e10`. Owned source: `PhysProof/Analysis/Hermitian/ComplexJacobiCount.lean`. Existing signatures and axioms remain unchanged. No global lifecycle, canonical reports, toolchain changes, or publication. This support does not yet retire finite_lattice_gap_decidable_axiom.

Exports include count equality for both eigenvalue indexings, actual shifted-determinant factorization over the real eigenvalues, and minor-zero equivalence with a leading characteristic-polynomial root. That last bridge bounds bad mesh thresholds by polynomial degree.

Validation: wrapper build07 passed3332 jobs, twelve strict pure-kernel guards; no own warnings. Builds01,02,04,05,06 preserve failed tactic/API repairs; build03 already validated the core count. Positive control uses actual non-real matrix entries [[0,i],[-i,0]], a guarded threshold1/2 and exact count1. The same matrix has a zero leading minor at threshold0. Zero2matrix has count2 at threshold1, explicitly preserving repeated-root multiplicity. Four scoped honesty scans are stored alongside this report.

Plain language: as one row and column are added, the number of eigenvalues below a threshold can increase by at most one; the determinant sign tells exactly when it increases. Summing those sign changes counts all eigenvalues below the threshold. Confidence95/100: this omits the necessary nonzero-minor guard unless read with the first paragraph.
