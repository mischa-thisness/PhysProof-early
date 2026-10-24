# Session 1013 — Constructing the objects behind the remaining axioms

**Date:** 2026-10-23  
**Author:** Codex axiom loop integrator, with three Codex proof workers  
**Investigation:** axiom-loop-2026-10-23

The axiom campaign made concrete progress on octonion automorphisms, finite
spatial Poisson sampling, and the free scalar field. These constructions do
not yet discharge their target axioms. Separately, Mischa approved removal of
the obsolete all-sets spectral witness and its public constructor/refutation
chain. That bounded deletion reduces the source declaration inventory from
105 to 104; it is not a proof of the deleted assertion.

The [complete inventory](../META/remaining-axioms-campaign-2026-10-23/README.md)
assigns an explicit route to every baseline declaration. Its categories keep
opaque specifications, mathematical construction obligations, retained
degenerate statements, metatheory adapters, and permanent admissions distinct.
An inventory is not a proof attempt on every mathematical claim, nor a kernel
dependency census.

![Two octonion automorphisms applied in opposite orders](session-1013.svg)

## What the constructions establish

Two explicit quaternion automorphisms extend componentwise to the actual
Cayley–Dickson multiplication. Applied in opposite orders to `(i, 0)`, they
produce `(j, 0)` and `(-j, 0)`. Thus the concrete octonion automorphism group is
nonabelian, independently of the G₂ instance axiom. The next module recovers
real part and squared norm from the intrinsic quadratic equation of an
octonion. Every algebra automorphism preserves them. Uniform bounds on the
operator and its inverse, together with closed product preservation, prove
compactness. See the [nonabelian construction](../META/octonion-automorphism-nonabelian-2026-10-23/report.md)
and [compactness proof](../META/octonion-automorphism-norm-2026-10-23/report.md).

The Poisson lane first constructs the count law and proves integrability,
mean, variance, positive count probabilities, and non-Dirac controls. It then
samples an independent sequence of positions and retains the first `N`, where
`N` has that Poisson law. Regional counts are finite sums bounded by `N`, which
establishes integrability before Fubini is used. Normalizing a finite nonzero
volume measure gives expected count equal to density times subregion volume.
Counts retain multiplicity. Noncollision, disjoint-region count independence,
infinite-spacetime consistency, and Lorentz covariance remain open. See the
[spatial construction](../META/poisson-spatial-2026-10-23/report.md).

The free-field lane defines the real Pauli–Jordan functional as twice the
imaginary part of the actual positive-frequency distribution. A real Schwartz
correlation has a convergent integral; complexification recovers the complex
convolution, and the inverse-Fourier product identity links its value to the
actual one-particle inner product. The correlation is spacelike wherever it
is nonzero under the separation hypothesis. This does not make its closed
support stay away from the light cone: the causal-support argument still
needs boundary and Schwartz-tail control. See the
[distribution and correlation proof](../META/pauli-jordan-locality-2026-10-23/report.md).

The next octonion leaf proves no small subgroups by constructing a power
neighborhood in a real Banach algebra and pulling it back along the faithful
continuous action. Together with compactness and noncommutativity, this leaves
connectedness and simplicity as the outstanding G₂ instance fields. The
[receipt](../META/octonion-automorphism-nss-2026-10-23/validation.json) records a
2380-job targeted build and standard-only axiom closure.

The free-field successor proves the actual Klein–Gordon equation on real
Schwartz tests: the Pauli–Jordan functional annihilates
`∂₀² - ∑ᵢ ∂ᵢ₊₁² + (2πm)²`. The `2π` coefficient follows from the existing
Fourier normalization, and the shell relation supplies the cancellation.
This assumes no PDE or support premise. Its
[receipt](../META/pauli-jordan-wave-equation-2026-10-23/validation.md) records an
8344-job targeted build and ten passing pure-kernel guards.

## The approved deletion

The spectral change removes `spectralPVM_exists_axiom` and the obsolete
all-sets constructor/refutation chain. The stronger general
`domain_secondMoment_characterisation_yields_false` statement and proof are
byte-preserved, and the proved Borel construction is unchanged. The root
module gains an `assert_axiom_retired` guard. Approval is recorded as
`prop-2026-10-23-001`; the [review package](../META/spectral-axiom-retirement-review-2026-10-23/report.md)
retains its original preapproval account, with a dated approval follow-up in
the [integration review](../META/axiom-loop-s1013-integration/review.md).

## Evidence and limits

Fixed worker commits are signed and pushed; their source hashes match the
committed targeted-build receipts. Inline pure-kernel guards and printed
dependency closures pass with only `propext`, `Classical.choice`, and
`Quot.sound` for the reported exports. Targeted incremental wrapper builds
are not an independent replay of the complete project.

The startup environment replay reached its 900-second timeout and did not
verify the environment. The existing canonical baseline subsequently passed
the full wrapper build (9220 jobs) and dashboard smoke (all hard assertions;
one soft D3 fallback warning). Combined construction validation, canonical
landing, and publication are recorded separately in the integration receipt.
No result from the concurrent Lean 4.36 migration is included in this campaign.

Existing dirty generated records and their exact prestart bytes were
preserved. The canonical startup snapshot retains both timestamped session
1012 count observations rather than overwriting one. Existing claims and
other agents' checkouts were left intact.

## What should happen next

Complete the concrete G₂ prerequisites, then attack connectedness and
simplicity using the actual octonion action. In the free field, prove causal
support with explicit initial-data and boundary control; a wave equation by
itself is insufficient. For sprinkling, establish the subregion Poisson law
and disjoint-region independence before building compatible infinite regions.
Keep the OS repair decision in force: specify reflection positivity,
clustering, and nondegenerate mass-gap controls before migrating consumers.


## In plain language

Turn a marked cube halfway around one axis, then cycle its three axes.
Reversing these two moves can send the same marked arrow in the opposite
direction. The octonion proof makes that difference exact: two permitted
moves preserve multiplication, yet their order changes the answer. This is
one property the complete G₂ construction needs, not that whole construction.

The Poisson model is like drawing a random number of raindrops and placing
them independently on a tray. A marked patch gets its share on average. We
proved that average from the actual sampling law. We have not yet proved
that disjoint patches have independent counts or built an infinite tray.

Analogy confidence: 85/100

Breaks down where: the cube depicts only the selected quaternion-coordinate
action, not all eight octonion coordinates or the full exceptional group.
Physical raindrops need not be independent, and the formal count still
retains repeated positions. These are intuitions for the proved components,
not additional physical assumptions.

This section was appended during the session-1013 editorial closeout repair;
all previously committed journal text is preserved.
