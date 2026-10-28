# Gaussian localization as an actual ingredient of the missing uniqueness estimate

Read-only proposal, 2026-10-27 local date. Fixed reviewed predecessor: 7269247a1630a342ce28c62d43066f39283b11d9. No successor claim, checkout, source or build exists.

## Exact missing analytic estimate

The current coefficient is an actual globally bounded C∞ solution of P u = 0, P=∂t²−Δx+(2πm)², and is zero on the explicit eroded cylinder. This does not imply the desired propagation without an additional theorem.

The primary proof in Laurent–Léautaud, Theorem 3.4 and Section 3.3.3, uses a quadratic pseudoconvex weight Φ and Q_{ε,τ}=exp(−ε|Dt|²/(2τ)) exp(τΦ). It needs a coercive weighted H¹ estimate with exponentially small remainder, followed by local noncharacteristic uniqueness and semiglobal propagation. Gaussian smoothing destroys compact time support; Lemma 3.20 controls the separated-cutoff remainder in L² and H¹. [Primary proof](https://arxiv.org/pdf/2307.02155), pp.25,33–34. Neither that coercive estimate nor local uniqueness has been earned here. A finite partition of unity is not a replacement.

The bounded next checkpoint below targets the actual Gaussian localization remainder used by that proof. It is not advertised as a local uniqueness theorem. The main weighted commutator/subelliptic estimate remains the next substantial analytical obligation after it.

## Proposed exact scope

Task free-scalar-gaussian-time-localization-2026-10-27, exact fixed base 7269247a1630a342ce28c62d43066f39283b11d9. Two additive leaves:

- PhysProof/Analysis/Measure/GaussianTimeLocalization.lean
- PhysProof/Physics/QFT/FreeField/FreeScalarGaussianTimeLocalization.lean
- matching META/free-scalar-gaussian-time-localization-2026-10-27

Fresh seats/registry/atomic exact claim only after coordinator approval. Private cache, explicit unassigned identity, noemit, CPU22–23, unchanged wrapper/configs; all failed/successful attempted sources/raw/terminal receipts retained. No original signatures or axioms change.

## Generic quantitative statements

For ε>0 define the actual normalized real Gaussian

    G ε s = (sqrt (4*π*ε))⁻¹ * exp (−s²/(4*ε)).

Prefer identifying this with the existing gaussianPDFReal 0 ⟨2ε, ...⟩; normalization, nonnegativity and integrability are then existing primary facts with explicit scaling. Prove its complex Fourier formula with the repository's 2π convention:

    ∫s, (G ε s : ℂ) * exp (−2π i ξ s) = exp (−4π² ε ξ²).

The first new quantitative lemma is the explicit tail estimate, ε>0 and δ>0:

    ∫s in {s | δ ≤ |s|}, G ε s ≤ sqrt 2 * exp (−δ²/(8ε)).

Proof: split the exponent into equal halves, use s²≥δ² on the tail, then normalize the remaining Gaussian of doubled variance. This requires no imported concentration inequality or probabilistic interpretation.

Earn a separated-cutoff L² estimate, not merely a pointwise kernel estimate. For measurable real cutoffs a,b with |a|,|b|≤1 and

    ∀t s, a t ≠ 0 → b s ≠ 0 → δ ≤ |t−s|,

and an actual L² complex function g, define the existing Bochner integral

    T ε a b g t = a t * ∫s, G ε (t−s) * (b s * g s).

Prove the expression is L², with all representative/ae obligations, and

    ‖T ε a b g‖₂ ≤ sqrt 2 * exp (−δ²/(8ε)) * ‖g‖₂.

This is the one-time-variable L² cutoff remainder needed for the later partial-time argument. It is not the full H¹ lemma or a general spatially varying cutoff theorem. The in-house proof uses the nonnegative tail kernel K, the weighted Cauchy–Schwarz bound

    ‖∫K(s) g(t−s)ds‖² ≤ (∫K) * ∫K(s)‖g(t−s)‖²ds,

and Tonelli/translation invariance to integrate in t. The targeted pinned scan found no ready Young L¹*L² convolution theorem; this special nonnegative-kernel bound is an explicit new obligation, not an assumed API. Complete the actual L² estimate before calling this checkpoint finished.

A genuine negative control must show smoothing does not preserve exact zero on an interval: a nonnegative smooth compact bump away from zero has positive Gaussian convolution at zero. Include zero-cutoff and positive-width tail controls.

## Actual free-scalar application

For the already earned actual u=regularizedCoefficient m hm v f and M=‖v‖‖Rf‖, define

    gaussianCoefficient ε v f (t,x) = ∫s, G ε s * u(t−s,x).

Earn Fubini from the Gaussian L¹ norm and the actual shell L¹ amplitude, then prove the exact shell multiplier exp(−4π² ε ωp²). There must be no hand-waved interchange of real part and two integrals.

Construct the damped actual Hilbert vector vε by multiplying the existing L² representative of v by exp(−4π² ε ωp²). Bound the multiplier by one, prove MemLp, and identify

    gaussianCoefficient ε v f z = regularizedCoefficient m hm vε f z.

The multiplier is real, so conjugate-linearity in the first inner-product slot gives the same damping sign. This earns joint C∞, the normalized KG equation and the coefficient bound from the current leaf, after the actual multiplier identification. Prove ‖vε‖≤‖v‖ and vε→v as ε→0+ by L² dominated convergence. The scalar coefficient convergence is then uniform in real spacetime, bounded by ‖vε−v‖‖Rf‖. No norm convergence of the original field or local operator algebra is asserted.

If v annihilates tube T, tsupport f⊆closedBall 0 r, and x lies in the earned eroded spatial box, prove for ε>0, δ>0 and |t|≤T−r−δ:

    |gaussianCoefficient ε v f (t,x)|
      ≤ sqrt 2 * M * exp (−δ²/(8ε)).

For |s|<δ the actual coefficient is zero by the already proved cylinder theorem; on the complement use its uniform bound and the earned Gaussian tail. Under ε=η/(2τ), this is the explicit remainder sqrt2*M*exp(−δ² τ/(4η)) used at the Carleman scale. Preserve the nontrivial positive local mode through the strong limit (some sufficiently small ε gives a positive coefficient at zero).

Entire complex-time extension is not required for this checkpoint and is deliberately deferred: it does not supply the missing coercivity. Likewise do not replace the L² cutoff endpoint by only the easier scalar leakage theorem.

## Pinned API evidence

- Mathlib Probability/Distributions/Gaussian/Real.lean:48 gaussianPDFReal; :61 gaussianPDFReal_pos; :82 integrable_gaussianPDFReal; :121 integral_gaussianPDFReal_eq_one.
- Analysis/SpecialFunctions/Gaussian/FourierTransform.lean:208 fourierIntegral_gaussian, :238 fourier_gaussian_pi. The angular frequency is 2πξ; therefore the damping is 4π²εξ².
- Analysis/SpecialFunctions/Gaussian/GaussianIntegral.lean:223 integral_gaussian and the preceding integrable_exp_neg_mul_sq facts.
- MeasureTheory/Integral/Bochner/Basic.lean:1232 integral_mul_le_Lp_mul_Lq_of_nonneg; MeasureTheory/Integral/MeanInequalities.lean has the corresponding nonnegative-lintegral Cauchy–Schwarz route.
- MeasureTheory/Integral/Prod.lean:532 integral_integral_swap, together with Tonelli and translation invariance; these require earned joint integrability/ae hypotheses.
- MeasureTheory/Function/LpSpace/Complete.lean:110–146 tendsto_Lp_iff_tendsto_eLpNorm and variants; MeasureTheory/Integral/DominatedConvergence.lean:70 tendsto_integral_filter_of_dominated_convergence.
- Current FreeScalarKleinGordonRegularization: actual representative, coefficientFourier_apply/eq_inner, shell_moment_integrable, contDiff_regularizedCoefficient, normalized KG, translation bound and cylinder support theorem.
- PhysProof/Analysis/ModularTheory/GaussianAverages.lean was inspected for reuse; it concerns a different modular operator system and does not provide this actual time-cutoff L² estimate. No unnecessary cross-module import is proposed.

The even-kernel Fourier sign and sqrt2 tail constant were independently checked read-only by su4_kernel. No new Lean theorem is claimed from that informal check.

## Beyond this checkpoint

The weighted conjugated wave-operator identity, the actual coercive/subelliptic H¹ estimate, its cutoff derivative terms, local unique continuation and propagation remain open. Gaussian leakage is a directly needed analytic ingredient, not a substitute. Only after the uniqueness theorem and finite target-test reconstruction are proved may the existing real closure criterion be used for finite-tube density. Fixed-norm operator approximation and the original all-regions HK statement remain separate.
