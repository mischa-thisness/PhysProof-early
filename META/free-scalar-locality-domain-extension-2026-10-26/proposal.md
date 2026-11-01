# Proposed bounded successor: actual locality-domain continuation

Exact dependent base: 1ed9aa52a44878bc06a4d87be3be7c64da2f9e02, the independently reviewed, signed and submitted ambient construction. This is read-only design; no successor claim or source edit has been made.

Proposed task: free-scalar-locality-domain-extension-2026-10-26.
Owned leaves: PhysProof/Analysis/ComplexAnalysis/RealCenteredBallGluing.lean and PhysProof/Physics/QFT/FreeField/FreeScalarLocalityDomainExtension.lean, plus META/free-scalar-locality-domain-extension-2026-10-26. Unassigned investigation, CPU 22-23, private cache and LAKE_NO_EMIT=1, unchanged wrapper/configs. Ordinary isolated setup only after scope assignment and fresh seats/claim checks.

## Main endpoint and quantifier order

For actual bounded regions O,V, define one open set D(O,V) in Fin 4 -> Complex, using only their geometry. It contains the entire futureTube and pastTube, and its real trace is exactly the interior of localityDomain O V. Before any A or B, the region geometry fixes D. For every A : regionAlgebra m hm O and B : regionAlgebra m hm V, construct a function F(A,B) with:

* DifferentiableOn Complex F D, the earned joint complex Frechet grade.
* For every z in D, norm(F z) <= norm(A)*norm(B), with no extra constant.
* On futureTube, F equals the actual observableCorrelation of the embedded A,B; on pastTube it equals the actual lower reversed-order coefficient.
* At every real point of interior(localityDomain O V), F(ofRealSpace x) is the actual public vacuum covariance with action(translationElement x) applied to B.
* For each earned geometric patch, exact equality to that translated ambientCorrelation throughout its ball. Thus the function is independent of the geometric witness and patch chosen, not merely a choice of unrelated local values.

This supplies one genuine joint continuation across the entire interior locality boundary, retaining a common norm majorant on a domain chosen before the operators. It does not prove a multivariable power-series certificate, a geometry-independent continuation radius, or the original uniform exponential HK estimate.

## Explicit geometry and actual local formulas

Use an index p containing x : MinkowskiSpace, d>0, M>=0, and the actual pair bounds for O and V_x = poincareActOnRegion (translationElement x) V:
  forall a in O, b in V_x, d^2 <= lorentzInner(a-b)(a-b),
  forall a in O, b in V_x, norm(b-a) <= M.
Let r_p = ambientRadius d M hd hM > 0 and P_p = ball(ofRealSpace x) r_p. Define D = futureTube union pastTube union Union_p P_p.

The actual local value on P_p is ambientCorrelation for A and the actual transformed B in V_x, evaluated at z-ofRealSpace x. The existing transform/embed_transform/norm_transform theorems give the right operator and the exact norm prefactor. Translation covariance of the actual full-tube coefficient is proved first, not assumed:
  upper(A, action(translationElement x) B, z) = upper(A,B,ofRealSpace x+z)
for z in the closed future tube; the analogous lower identity holds on the closed past tube. At real points the public action_mul and vacuumState_invariant identities prove the formula directly. For strict tube points a bounded helper earns uniqueness from continuous real boundary values: glue the difference to zero below the real axis using RealAxisGluing, then use the ordinary analytic identity theorem. Alternatively the existing actual operator_add/operator_real and centered identities can prove translation directly if shorter. Neither route assumes a multivariate identity theorem or a complex Lorentz action.

Coverage is earned. If x is interior to localityDomain O V, choose delta>0 with a real ball around x inside localityDomain and use shifts x +/- (delta/2)*timeDirection. The two strict spacelike inequalities imply Q(b+x-a) >= (delta/2)^2 uniformly over a,b. This supplies d>0. Bounded O,V and bounded translation supply M using exists_pair_bound. Conversely each patch has radius at most neighborhoodRadius/16, so its real trace lies in an open locality neighborhood by the predecessor's explicit quadratic estimate. This earns ofRealSpace x in D iff x in interior(localityDomain O V), without assuming localityDomain itself is open.

## Generic overlap and gluing mathematics

RealCenteredBallGluing works in finite coordinate complex space, with the actual supremum norm. For two open balls centered at real points and two complex differentiable functions whose real boundaries agree on their overlap, prove equality on the entire overlap. Given z in the overlap, x=Re(z) remains strictly in both balls by norm(Re(z-c))<=norm(z-c). The preimage of the convex overlap under w -> ofRealSpace x + w * ofRealSpace(Im(z)) is open and real-convex, and contains 0 and i. On a real interval around 0, the two functions agree. Their one-variable compositions are analytic, so AnalyticOnNhd.eqOn_of_preconnected_of_mem_closure gives equality at i. The constant-direction case is included or handled directly. No multi-variable isolated-zero claim is used.

An explicit compatible open-cover gluing lemma constructs the function using Mathlib Set.iUnionLift (Data/Set/UnionLift.lean:55, iUnionLift_of_mem:73), or its total zero extension. Equality on each open patch gives differentiability locally by eventual equality, and transfers the exact common bound. All pairwise agreements are discharged: real-centered ball overlaps by the preceding theorem, ball-tube overlaps by actual translated ambient matching, and future-past overlap is empty. This is content-bearing analytic gluing, not an assumption that the desired continuation exists.

## Controls and boundaries

Positive real-patch control: the actual bounded box/rightBox geometry puts zero in D; the existing centered positive-variance nonscalar pair instantiates the constructed F and its exact tube matching. No separated cross coefficient is claimed nonzero.

Positive function control: for O=V=the actual bounded modeRegion, the existing positive-height control for (star C,C) gives a nonzero value of the new F at a strictly future imaginary-time point. This uses the actual embedded observable, not an abstract example.

Negative domain control: every r_p <= 1/16 by ambientRadius_le and neighborhoodRadius_le_one. The purely imaginary unit spatial vector is in neither tube and cannot belong to a ball of radius <=1/16 centered at a real point. Hence the constructed D is proper for every O,V. This is a limitation of the constructed domain, not a refutation of any larger physical continuation.

Retain the inherited hyperbola control showing that positive invariant separation alone does not make the real locality domain interior when boundedness is removed. The old all-pairs arbitrary-region HK signature and the generic OS pause remain unchanged. No integration/publication or axiom retirement is part of this task.

## Feasibility and review

The primary APIs have been read in the exact predecessor: actual public action and its multiplication/invariance; actual tube continuity and Frechet differentiation; RealAxisGluing.analyticOnNhd_glue; the ambient inverse and upper/lower matching; bounded-region pair bounds; Mathlib one-variable identity and Set.iUnionLift. Sibling read-only mathematical review found no overlap or interior-to-separation blocker. The substantive risks are elaboration of finite-dimensional line composition and the exact actual translation formulas; the statements themselves have explicit geometry and nonvacuous controls. Two leaves keep the reusable analytic uniqueness/gluing separate from the physical operator construction. Freeze full source and evidence for independent review after wrapper validation, preserving every attempt, before signed submission.
