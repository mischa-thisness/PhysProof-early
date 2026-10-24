# Session 1015 — Energy cannot enter faster than the cone

**Date:** 2026-10-23 (America/Denver; receipts use UTC)  
**Author:** Codex axiom loop integrator, with three Codex workers  
**Investigation:** axiom-loop-2026-10-23

The actual free scalar field now has a proof of its original locality statement,
and the actual octonion automorphism group has a constructed compact-simple
witness. The infinite-volume Poisson construction now produces an actual
random locally finite measure with the correct expected count in every compact
region. Twenty new proof modules landed in two reviewed batches, bringing the
source tree from 919 to 939 modules. The source still contains **104 axioms**:
the original G₂ and locality declarations are in files owned by concurrent
Lean 4.36 workers, so their proved replacements are separate leaves awaiting
coordinated adoption. No existing Lean statement was weakened or removed.

The final twelve-leaf batch is on `main` at
`fbe1f2c7511074e41c0fd372aac84e7ffc9342e2`; the preceding eight-leaf batch is at
`bbcde4643d213aba79b8ad13d0ffe667134f3f88`. Both commits were pushed and read
back from the remote, and all twenty worker claims were closed as integrated.
The earlier approved removal of the obsolete all-sets spectral assertion
remains a removal, not a proof of that assertion.

![A shrinking cone bounds the energy that can reach its tip](session-1015.svg)

## A causal cone from the actual field equation

The mass-shell integral defines a smooth classical Klein–Gordon solution for
arbitrary real Schwartz initial data h, with displacement zero and velocity
2πh. Its nonnegative energy density and flux satisfy the actual local
conservation equation and the estimate that flux magnitude is at most energy.
A smooth compact weight shrinks toward the observation point at unit speed.
Integration by parts, with integrability established first, shows that the
weighted energy cannot increase. Zero initial energy in the ball therefore
forces zero field at the tip. A continuity argument earns the exact closed-ball
radius; oddness in time handles both time orientations.

The result is
`classicalSolution_eq_zero_of_initial_closedBall`: if h vanishes throughout
`closedBall x₀ |t|`, the constructed solution is zero at `(t,x₀)`. The proof
works with the existing positive-mass and Fourier conventions. Its compact
control retains a nonzero bump and nonzero initial velocity outside the cone.
The time-slice identity then gives causal support for the actual four-dimensional
Pauli–Jordan distribution. The resulting vanishing imaginary mass-shell pairing
and the existing field commutator identity prove
`freeScalarField_locality_constructed` with the original statement, including
all support-point pairs and the finite-particle domain.

A second concrete control uses nonzero radius-one bumps centered at 0 and
`(0,4,0,0)`, proves their supports are spacelike separated, and applies locality
to the nonzero vacuum vector. No locality assumption appears in the new
headline proof's axiom closure. See the
[locality report and extraction plan](../META/free-scalar-locality-2026-10-23/report.md),
[finite-propagation proof](../PhysProof/Physics/QFT/FreeField/PauliJordanFinitePropagation.lean),
and [causal-support proof](../PhysProof/Physics/QFT/FreeField/PauliJordanCausalSupport.lean).

The original ScalarField module also defines the mass-shell objects used by the
new proof. Replacing its old private axiom requires a reviewed import refactor:
extract those existing definitions into a lower core, then use the proved causal
pairing and commutator in ScalarField. Importing the finished locality leaf back
into ScalarField would form a cycle. The explicit extraction plan preserves
names, types, Fourier signs and the existing Fock construction; it is not applied
across the foreign owner's claim.

## Simplicity of the concrete octonion automorphism group

Every automorphism has an invariant quaternion subalgebra. The connected-normal
subgroup argument chooses a small nonidentity element so that the order-three
centralizer exception cannot invalidate the commutator step. The actual
quaternion fixer has center consisting of identity and the grading involution.
Explicit quaternion conjugators and products turn a noncentral normal element
into an identity neighborhood; openness is proved, rather than assumed. The
fixer's connectedness and the earlier normal-generation theorem then force any
nontrivial connected normal subgroup of the full automorphism group to be all
of it. No closedness premise is added to the original simplicity field.

`G₂_compactSimple_constructed` supplies all seven existing fields from proved
results on the actual group: topological-group structure, compactness,
connectedness, Hausdorff separation, noncommutativity, connected-normal
simplicity and no small subgroups. The witness and its controls have only the
three standard Lean axioms in their closures. The original SOConnectivity
instance remains untouched under an active geometry-migration claim. A
review-only replacement patch preserves its exact public name and type; it has
been checked for applicability, not applied or compiled as an axiom replacement.
See the [construction report](../META/g2-compact-simple-construction-2026-10-23/report.md)
and [fixed-commit review](../META/axiom-loop-s1015-integration/g2-constructed-review.json).

## An infinite measure from finite random pieces

The finite Poisson laws now have proved atomless noncollision, a Laplace
functional, restriction consistency and finite-window Lorentz covariance.
Covariance transports the window as well as the measure; it does not assert
that a fixed bounded box is Lorentz invariant. The four-dimensional Lebesgue
measure is the actual intensity measure, not an uninterpreted volume function.

The infinite construction partitions Euclidean four-space into radial shells,
samples independent finite Poisson configurations in each shell, and sums their
Dirac measures. Positions belong to their shell by type. Every bounded set
therefore meets only finitely many contributing shells, for every sample.
Compact sets have finite natural-valued mass. Integrability is proved before the
expectation identity `expected count = density × volume`; the resulting law is
an actual pushforward measure on measures. Positive-probability events placing
one point in each of two shells rule out the zero construction.

This does not yet establish the complete bounded-region joint Poisson law,
partition independence, global Lorentz covariance, simplicity of the infinite
point process or a causal order. Those are separate proof obligations. The next
worker is proving the joint count law from independence of the shell samples,
with three disjoint annular regions each crossing shell boundaries. See the
[infinite-construction report](../META/poisson-minkowski-locally-finite-2026-10-23/report.md)
and [restriction report](../META/poisson-spatial-restriction-2026-10-23/report.md).

## Validation and publication boundaries

The eight-leaf batch passed a private full build and a canonical full wrapper
at 9,245 jobs. The twelve-leaf batch passed at **9,257 jobs**, with six root
linters finding zero errors in 29,650 declarations and 27,452 automatically
generated declarations. Its 84 guard lines include standard-only dependency
checks and explicit old-axiom exclusions. Canonical validation reused a
source-matched private cache with distinct file inodes. This is incremental
local elaboration, not an independent clean replay.

The scoped detectors found no conditional-form, direct-axiom-discharge or
exfalso issue in the twelve leaves. One low-confidence unused-hypothesis signal
is retained: `linarith` and `nlinarith` consume `ha` and `hx` implicitly in the
quaternion product proof. Source review explains that finding; it is not erased.
The only full-build warning is an unchanged long root guard line. A complete
comment/string-aware census verifies that all 104 original axiom identities
and every preexisting Lean module are unchanged. Detailed results are in the
[private validation receipt](../META/axiom-loop-s1015-integration/next-twelve-full1015.json),
[scoped audit](../META/axiom-loop-s1015-integration/next-twelve-scoped-honesty.json),
[canonical receipt](../META/axiom-loop-s1015-integration/canonical-twelve-full1015.json)
and [integration receipt](../META/axiom-loop-s1015-integration/twelve-integration1015.json).

The earlier forced environment replay timed out. Startup's redundant replay
was cancelled at a source transition after verifying only our own process
groups; no result was written and no foreign process was stopped. The old
clean cache entry is not evidence for this source. Mandatory transcript-based
reading evidence remains unverified because the caller transcript is unavailable.
The prior 919-module release passed public Atlas byte verification and the
complete freshness gate. Publication of this 939-module source is pending the
normal closeout pipeline and fresh readback; a later receipt must establish it.
The prior startup also reported a nonblocking backup failure caused by a missing
external plans file. Neither limitation is hidden by these proof successes.

## What should happen next

Continue the user-authorized all-axiom campaign using the 104-row ledger. The
new Spin leaf has a submitted proof of the actual Clifford vector action and
Spin(10) noncommutativity; review its fixed commit before integration. The
mass-shell worker is constructing actual conjugate-linear one-particle symmetry,
with translation reversal and a nonzero imaginary-vector control, as a bounded
step toward model-specific CPT. The Poisson worker is proving the bounded joint
count law. These successors are separate from this frozen 939-module release.

Adopt the G₂ and locality replacements only after the active owners hand off
the original files. Preserve the paused generic OS programme, paper-bound
admissions and owner-retained degenerate inclusion axioms. Opaque predicates
need actual mathematical constructions and reviewed specifications. The Gribov
source audit, for example, finds no witness for its opaque admissibility
predicate; the older discrete-topology counterexample does not refute the
current restricted assertion. A missing construction is not a proof of falsity.

## In plain language

If no initial disturbance lies close enough to reach a
point at the permitted speed, the constructed field stays zero there. The proof
gets that speed limit from energy conservation and a shrinking observation
region. This is a free-field result, not a proof of the interacting Yang–Mills
mass-gap problem.

Analogy confidence: 98/100
