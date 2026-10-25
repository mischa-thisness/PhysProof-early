# Bounded successor proposal

The completed leaf supplies actual upper-half-plane holomorphy, boundary values, spectral gap bounds and nonzero controls. A useful next bounded construction is the lower-half-plane companion for actual bounded observables and a proved equality of the two real boundary functions on a genuine commutation interval.

Define the lower function from the existing continuation with observables reversed and complex time negated. Earn its analyticity and gap bound by composition. On the real axis, vacuum invariance rewrites its value as the reversed product `ω(α_t(B) A) - ω(A)ω(B)`. Actual locality gives equality with the upper boundary whenever `A` and `α_t(B)` commute. If using local region embeddings, prove this from the existing covariance and locality APIs under an explicit spacelike time-collar hypothesis. The collar must not be supplied by assuming the desired exponential correlation estimate.

A subsequent analytic gluing result needs a continuous function across that real interval and a genuine Morera/Cauchy argument. Mathlib's `Analysis/Complex/HasPrimitives.lean` contains the rectangle-integral form of Morera (`Complex.IsConservativeOn.isExactOn_ball`); it is a candidate foundation, not a completed gluing theorem. The final estimate at zero still needs to be proved from the complex-domain bounds.

The all-pairs Lorentz-square condition in the original `HKTheory.hasMassGap` predicate must be related to a useful commutation domain by a separate geometric proof. A time collar of radius `d` does not follow merely from a separation with Lorentz square at most `-d²`: as an elementary real calculation, a time difference 10 and spatial squared norm 101 have square -1, while increasing the time difference by 1/2 gives square 37/4. This rules out that naive inference; it is not a refutation of the full HK target. Lorentz covariance or stronger geometry may be required.

Keep generic reconstruction, equality to private historical representations and the paused Schwartz OS work separate. This document is a read-only successor proposal: no successor source, claim, worktree request or build was started.
