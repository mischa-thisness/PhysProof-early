# Explicit polynomial root bounds

This support proves both Cauchy root radii and positive separation of nonzero roots using the reversed polynomial. Reversal handles arbitrary zero multiplicities. Gaussian-integer coefficients give the trailing-coefficient norm bound one. The product-of-linear-factors coefficient bound is `(1+R)^degree`, proved directly by recurrence, allowing a spectral algorithm to avoid polynomial codecs.

Fresh base: `3aecebab5513f1cbebc199eb30ebd2efe37c6e10`. Owned source only: `PhysProof/Analysis/Polynomial/RationalComplexRootBounds.lean`. No existing theorem, axiom, signature, Lean pin, canonical report, or lifecycle state was changed. This support does not itself retire the finite-lattice computability axiom.

Validation: wrapper build06 passed 3290 jobs and nine strict pure-kernel guards. Builds01–05 are preserved as failed API/notation repair evidence. Inline controls instantiate a 3+4i Gaussian integer, a nonzero root alongside arbitrary zero multiplicity, the repeated-zero factor coefficient bound, and the essential exclusion of zero roots. Four scoped honesty scans are stored alongside this report.

Plain language: reversing the polynomial turns a very small nonzero root into a very large reciprocal root; Cauchy's upper bound then prevents it from being arbitrarily small. Confidence 95/100: the metaphor faithfully describes the algebra, but the bound may be extremely conservative.
