# Actual KG regularization before finite-tube unique continuation

Read-only research/proposal, 2026-10-27. No successor worktree, claim, source or build. Reviewed fixed predecessor: 2132e69709b4f78715a55224b62e5290e3800f7f.

## Primary theorem and exact remaining proof

Strohmaier, *On the local structure of the Klein–Gordon field on curved spacetimes*, Theorem 3.2, treats distributional solutions of a wave operator with smooth lower-order terms and coefficients locally analytic in a timelike coordinate. Vanishing on an open set propagates to its envelope. Section 3 explicitly invokes noncharacteristic unique continuation; endpoint chronology is not its proof. The field-algebra application in Theorem 5.1 concerns von Neumann closures in continuous quasifree representations, not an equality of norm-closed local C*-algebras. [Primary paper](https://arxiv.org/pdf/math-ph/0008043), pp.8–10,12.

A more concrete target is Laurent–Léautaud, *Lectures on unique continuation for waves*, Theorem 3.24: on a connected Riemannian spatial manifold, a solution in H¹loc of ∂t²u−Δgu+qu=0 with time-independent locally bounded q, vanishing on (−T,T)×ω for nonempty open ω, vanishes where dist(x,ω)<T−|t|. The flat case q=(2πm)² matches our equation. Their proof uses local noncharacteristic uniqueness (Theorem 3.1), propagated through explicit hypersurfaces. The analytic estimate is a time-Gaussian-regularized Carleman inequality (Theorem 3.4); ordinary smooth energy uniqueness does not replace it. [Authors’ primary proof](https://arxiv.org/pdf/2307.02155), pp.24–28,31–38.

Neither theorem is formalized by citing it. Targeted pinned-code searches found actual Fourier derivative, Gaussian Fourier-transform and local energy APIs, but no ready Holmgren/Tataru unique-continuation theorem. The remaining Lean route must either prove the constant-coefficient local Holmgren theorem or prove the required Gaussian Carleman estimate, then the flat cylinder propagation. The second route has a complete explicit primary proof, but its coercive estimate and cutoff errors remain substantial work.

## The support convention can be handled by geometric margin

The current local-real theorem quantifies over compact real Schwartz f with Function.support f⊆O. Standard C∞c(O) requires compact tsupport f⊆O. These test classes are not definitionally interchangeable: a bump positive on an open ball has function support that ball, but topological support its closed ball. Input annihilation on our larger class does imply annihilation on standard tests. The reverse target implication requires an argument.

For the actual target box, inward dilation is not necessary if the larger cylinder uniqueness region is earned. Let cT=(T+16,0,0), T≥8. Every point (t,x) of the **closed** target box satisfies

    |t| + ‖x−cT‖ ≤ |T−8| + 6 = T−2.

This follows from the coordinate bounds 3/2 and norm≤l1, with closure bounds earned by continuity. Thus closure(separatedBox) lies strictly inside the open region |t|+‖x−cT‖<T−r whenever 0<r<1/4. If Function.support f⊆separatedBox, then tsupport f⊆closure(separatedBox); the two-unit margin puts the entire compact topological support inside the future earned uniqueness region. No general support-class equivalence is needed. The proposed next leaf should prove this exact margin rather than assert it from chronological inclusion.

## Smallest substantive next leaf

Proposed task: free-scalar-klein-gordon-regularization-2026-10-27. One new PhysProof/Physics/QFT/FreeField/FreeScalarKleinGordonRegularization.lean plus matching META, exact fixed base2132e69709b4f78715a55224b62e5290e3800f7f. Usual fresh seats/registry/claim, unassigned/private/noemit/CPU22–23. No claim until approval.

Use the existing PauliJordan.ClassicalParameter = ℝ × Momentum and its actual shell pushforward. For z=(t,x), let a(z)=Fin.cons t (WithLp.ofLp x). Define the actual real smoothed coefficient

    regularizedCoefficient m hm (v:H) (f:SchwartzSpace4) z :=
      realFunctional m hm v (poincareActTestFn (a(z),1) f).

The implementation must earn the following, without energy-moment assumptions on v:

1. Exact convergent shell integral: the integrand is exp(2πi(ωp*t+p·x)) times inner ℂ (v p) (massShellRestrictionSchwartz m hm f p), followed by real part. Preserve the public inverse-Fourier positive sign.
2. For every n, the shell amplitude has integrable moment ωp^n times its norm. Construct the actual Schwartz multiplier ωp^n Rf and use its L² membership with v∈L² through Cauchy–Schwarz. This is the required analytic content; do not take moment integrability as a premise.
3. Joint ContDiff ℝ ∞ regularizedCoefficient, and the actual pointwise equation

       deriv (deriv (fun s => u (s,x))) t
         − Δ (fun y => u (t,y)) x + (2πm)^2*u(t,x) = 0.

   Derive first/second coordinate Fourier formulas from the earned moments and actual shell dispersion. This meets the smooth regularity needed for the constant-coefficient cylinder theorem, without identifying a complex tempered-distribution alias.
4. The uniform scalar bound |u(z)|≤‖v‖*‖massShellRestriction f‖ from the actual translation unitary/inner product.
5. If v annihilates local real tests in tube T and tsupport f⊆closedBall0 r with 0<r<1/4, then u vanishes on the **explicit eroded cylinder** |t|<T−r and |xj−cTj|<1/4−r. Earn the translated-test support inclusion using the actual public pullback. No unique continuation is included in this conclusion.
6. The closed target-box margin above and tsupport containment for its compact pointwise-supported tests.
7. Genuine nonzero control: v=modeVector and f=modeTest gives u(0)=‖modeVector‖²>0. Include the zero-vector control and the actual bump counterexample to automatic tsupport containment in an open support region.

## Pinned API route

- Current FreeScalarLocalRealKleinGordon: realFunctional_apply, realFunctional_kleinGordon, mode_positive_control; preserve this leaf unchanged.
- PoincareActionLaw.lean:78 poincareActTestFn_translation_apply; PoincareFourierAction.lean:153 fourierInv_translation.
- ScalarField: massShellRestrictionSchwartz_eq, massShellRestrictionFn_memLp, massShellMeasure_hasTemperateGrowth, onShellEnergy_hasTemperateGrowth.
- PauliJordanClassicalSolution.lean: classicalShell, classicalShellMeasure, classicalPairing, norm_classicalShell; its moment proof and contDiff_classicalFourier provide a checked normalization template. Its existing solution has a different amplitude, so do not apply its regularity theorem to our arbitrary v without proving the new amplitude obligations.
- Mathlib Analysis/Distribution/SchwartzSpace/Basic.lean: smulLeftCLM, memLp (:1308), coeFn_toLp (:1317). MeasureTheory/Function/L2Space.lean: L2.integrable_inner (:173). These earn arbitrary-v moment integrability.
- Mathlib Analysis/Fourier/FourierTransformDeriv.lean: VectorFourier.contDiff_fourierIntegral (:509), iteratedFDeriv_fourierIntegral (:521). The integral-map step must bind the actual shell pushforward and ae representatives.
- Mathlib Topology/Algebra/Support.lean: tsupport=closure(Function.support), subset_tsupport, closure_mono. Existing FreeScalarFiniteTubeGeometry.spatial_norm_le_l1 supplies the finite-coordinate norm estimate.

## What the subsequent uniqueness proof still owes

This leaf would earn actual smooth KG solutions and exact initial cylinder vanishing, not propagation beyond that cylinder. A later proof must establish the local analytic uniqueness estimate and propagate it to the explicit dist(x,ω)<T−|t| region. To return from all small-kernel coefficients to arbitrary compact target tests, use a finite smooth partition of unity on their compact tsupport, translating each small piece to a kernel supported near zero. Mathlib Geometry/Manifold/PartitionOfUnity.lean:563 SmoothPartitionOfUnity.exists_isSubordinate is a candidate; the finite decomposition, product Schwartz membership and exact reconstruction must be earned. This avoids silently introducing a common mollifier limit or assuming the distribution alias.

Only after these steps may the reviewed real closure criterion supply tube-to-box real density. Fixed-norm operator approximation then remains a separate obligation. No original HK/OS interface change, unconditional refutation, norm-closed/von-Neumann identification or publication claim is included.
