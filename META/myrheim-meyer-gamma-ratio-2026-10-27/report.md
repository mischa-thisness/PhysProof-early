# Explicit Gamma dimension ratio and the actual two-dimensional limit

This additive leaf proves analytic properties of the actual function
`f(d)=Gamma(d+1)*Gamma(d/2)/(4*Gamma(3*d/2))`. It supplies a missing analytic component of the dimension-estimator program, and directly links `f(2)` to the already earned actual diamond count strong law. It retires no axiom and changes no original interface.

## Proof and controls

For positive arguments, differentiating the genuine Gamma recurrence gives `Gprime(x+1)=1/x+Gprime(x)` for `G=log o Gamma`. The pinned Mathlib convexity theorem earns monotonicity of `Gprime`. Two explicit comparisons at dimensions at least two then give `logSlope(d)<=-1/d`, including all three chain-rule coefficients. Exponentiating the actual logarithm identity earns `fprime(d)<=-f(d)/d`, strict decrease, and nonincrease of `d*f(d)`.

Exact Gamma factorial identities give `f(2)=1/4` and `f(4)=1/20`. Comparing `d*f(d)` with its value at two yields `f(d)<=1/(2d)` and hence a real-variable limit of zero. Continuity and the intermediate value theorem establish the exact image `(0,1/4]` and a unique real dimension at least two for every value in that interval. Endpoint and dimension-four inverse controls, exclusion of zero, and the explicit mismatch `f(4)!=1/60` are checked. The untouched validation files use a different rational formula; this proof neither modifies nor identifies it with the Gamma expression.

The actual normalized raw count on the common infinite placement law of every nondegenerate1+1 diamond converges almost surely to `f(2)`, by the fixed reviewed strong-law predecessor. This is a proof about actual sampling at dimension two. Higher-dimensional geometric integrals, higher-dimensional stochastic convergence, and consistency of a random inverse estimator remain open.

## Scope and evidence

Base: `3656a7786020c69f3e13bb7e3d48f218e6e70ec4`, the reviewed strong-law submission. Sole new source: `PhysProof/Foundations/Pregeometry/MyrheimMeyerGammaRatio.lean`, 294 lines. All 2665 prior Lean/config files are byte-matched to their initial values and the exact base. Four configurations, ten clean manifest dependency pins, and twelve previously read manuals are bound by hashes. Selected primary source and compiler artifacts are recorded separately; they are not a claimed complete transitive closure.

Final targeted wrapper attempt05 passed 3516 jobs in 4.417 seconds, with 26 strict declaration guards, ten complete standard-only printed closures, zero errors, zero warnings, zero admission diagnostics and zero PANIC lines. The unchanged wrapper ran with no session emission, private reflink-seeded writable cache, CPU16–17 and two Lean threads. All five complete attempted sources, raw logs and terminal receipts are retained as fifteen gzip files with decompression-verified hashes. Attempts01 and03 failed and their complete diagnostics are retained; no failed candidate is presented as certified. No tactic/kernel budgets or checks were weakened.

This is an incremental local targeted build and strict closure check. Full integration build, independent external-kernel replay, canonical integration and publication remain separate. Independent source/API/evidence review is required before signed worker submission.

Eight honesty scanners report zero findings. The unused-hypothesis scanner has four low-confidence lexical flags: the positivity/dimension hypothesis is consumed by `linarith` inside the Gamma differentiation, logarithm and positivity proofs. Their individual dispositions are recorded in `honesty-review.json`; the raw scan remains retained without suppression.
