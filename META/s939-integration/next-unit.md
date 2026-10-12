# U4 investigation handoff

Read-only scout: Codex next-unit scout, session 939. These are proposed statements and source-level observations, not newly compiled theorems.

The next scoped module is `WilsonActivatedDomination.lean`, consuming the genuine U3 measure. Write q = 1 - exp(-2β), β ≥ 0. For p ∈ P, an outside mark B ⊆ P.erase p, and measurable link event S, prove the undivided inequality

    J(S × {B ∪ {p}}) ≤ q * (J(S × {B}) + J(S × {B ∪ {p}})).

This retains zero-mass conditioning. Pointwise, w(B ∪ {p}) = w(B) f(p), and the scalar activation bound gives f(p) ≤ q(1 + f(p)). Multiply by the nonnegative actual fiber weight, integrate and use `activatedJoint_fiber`. No independence of the integrated activation marginal is assumed.

The finite-set acceptance target is, for R ⊆ P and B ⊆ P \ R,

    J(S × {A : A \ R = B and R ⊆ A})
      ≤ q^|R| * J(S × {A : A \ R = B}).

The subset expansion supplies the denominator's product of (1 + f). Summing outside marks then gives J{R ⊆ A} ≤ q^|R|. This is a prescribed-set bound; full stochastic domination for every increasing event would require an additional coupling or induction theorem.

Use `activationProbability_eq_ratio`, `activationProbability_le_uniform`, `uniformActivation_le_two_mul`, U3's rectangle/fiber formulas, Finset product/subset identities, `lintegral_mono`, `lintegral_finset_sum`, `lintegral_const_mul` and the nonnegative ENNReal conversion lemmas. Estimated medium difficulty; subtype/powerset reindexing is the primary formalization cost. Preserve β=0, empty-family, zero-mass and actual SU(2) endpoint controls. A repeated path uses the number of distinct plaquettes, not its number of repeated visits. Individual marginal bounds alone do not yield product bounds: identical Bernoulli(1/2) bits are a counterexample.

The subsequent `WilsonCovarianceComparison.lean` needs a separate duplicated-system construction. The connected components are defined by plaquettes active in either copy. A component swap must exchange **both link values and activation labels** between copies. A links-only swap generally fails density invariance: with A={p}, B=empty, U=identity and V=centerFlip, a positive active density becomes zero if the marks stay fixed. Swapping the marks repairs that pointwise obstruction.

For two independent joint copies the conditional union parameter is bounded by q2 = 1 - (1-q)^2 = 1 - exp(-4β) ≤ 4β. The existing four-dimensional degree bound 20 therefore gives sufficient β < 1/80 for the direct duplicated path-tail route. The existing β < 1/40 estimate only bounds the single-copy 20q and must not be silently reused for the union.

Further obligations: prove the swap is an involution, preserves the active union and product Haar, preserves the joint density, flips the first observable difference and leaves the second fixed away from connection. Overlapping observable supports must count as a zero-length connection through a shared link. Only after these steps should covariance symmetrization yield the expected bound by 2 ||F||∞ ||G||∞ times the actual connection probability. No covariance, decay, continuum or mass-gap result is established by this handoff.
