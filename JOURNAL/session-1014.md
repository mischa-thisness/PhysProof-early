# Session 1014 — Independence from an actual random measure

**Date:** 2026-10-23  
**Author:** Codex axiom loop integrator, with three Codex workers  
**Investigation:** axiom-loop-2026-10-23

The finite Poisson construction now produces an actual random counting measure,
with Poisson regional laws and mutually independent counts on every finite
family of disjoint measurable regions. The octonion construction proves
connectedness of the actual automorphism group, a concrete factorization, and
trivial center. The free-field construction establishes initial data and an
integrable time-slice formula for the actual Pauli–Jordan distribution. These
are substantive construction steps toward the remaining axioms. The source
inventory remains **104 axioms**; none of these steps alone retires another one.

Nine new proof modules are integrated on `main` at
`3da591c09b442711df7e3e3c3c7228357f0e5739`. They were reviewed at fixed signed
worker commits, with the original statements and earlier source files
preserved. The previous session's approved removal of the obsolete all-sets
spectral axiom remains a deletion of an obsolete assertion, not its proof.

![Independent regional counts from a Poisson total](session-1014.svg)

## A law on actual finite measures

The construction samples a Poisson count N and an independent sequence of
positions, then sums the first N Dirac measures. This produces a finite,
countably additive measure on the original measurable space. Its total mass
is N, and evaluation on a measurable region equals the earlier indicator-sum
count. Measurability into finite measures uses the evaluation sigma-algebra.
Repeated positions keep their multiplicity; atomlessness is not silently added.

The resulting pushforward law gives each measurable region its Poisson law.
For a finite family of pairwise-disjoint regions, the joint law equals the
product of those Poisson laws. The independence is proved from the sampling
construction, rather than required as a field of its definition. A concrete
control uses uniform placement at three locations and total intensity three:
the three counts each have Poisson(1) law, and obtaining one count at every
location has positive probability. See the
[counting-measure construction](../META/poisson-counting-measure-2026-10-23/report.md)
and [finite-family proof](../META/poisson-finite-independence-2026-10-23/report.md).

This remains a finite-volume construction. Almost-sure noncollision needs
zero singleton mass and a measurable diagonal. A compatible construction over
infinite spacetime, and the relevant covariance theorem, remain open. The
manifold's existing real-valued volume function is not thereby a measure.

## Concrete automorphisms and field evolution

The pointwise quaternion fixer is classified by actual automorphisms
`(a,b) ↦ (a,q*b)` for unit quaternions q. Its sphere parameterization supplies
paths. Explicit automorphisms first normalize one imaginary axis, then a
second; the residual fixer completes a path from any automorphism to the
identity. This proves connectedness of the full concrete group. A successor
gives a six-factor decomposition, proves that the normal closure of the fixer
is the whole group, and proves that the center is trivial. See the
[connectedness report](../META/octonion-connected-2026-10-23/report.md) and
[generation report](../META/octonion-generation-2026-10-23/report.md).

Trivial center and normal generation do not by themselves prove simplicity.
The next route constructs an invariant quaternion subalgebra for an arbitrary
automorphism, then studies normal-subgroup commutators. The order-three
exception must be handled explicitly: a nonidentity element can commute with
the fixer even after the first coordinate exchange. Small-neighborhood control
offers a route to exclude that exceptional torsion when choosing an element
of a connected normal subgroup.

For the free field, the actual time kernel has zero initial displacement and
testwise initial velocity `2π h(0)`, with a compact smooth test detecting a
nonzero value. A weighted Schwartz-seminorm estimate establishes absolute
integrability across time and the mass shell before exchanging integrals.
The resulting theorem identifies the four-dimensional distribution with the
integral of its spatial time slices for arbitrary real Schwartz tests. The
positive `2π` sign is fixed by the existing Fourier convention. See the
[time-slicing report](../META/pauli-jordan-time-slicing-2026-10-23/report.md).
Finite propagation, light-cone boundary control, and Schwartz-tail control
remain necessary for locality.

## Evidence and publication

The first five leaves passed a full incremental wrapper build at 9,231 jobs.
The next four passed at **9,235 jobs**, with all six root linters reporting
zero errors in 29,313 declarations and 27,277 generated declarations. Scoped
conditional-form, axiom-discharge, exfalso, and unused-hypothesis checks on the
four successors found no issues. The first group has one low-confidence lexical
unused-hypothesis report: `fun_prop` uses that measurability premise implicitly;
the source review and its limits are recorded. The canonical wrapper also
passed 9,235 jobs after source-matched cache reuse. These are local incremental
builds. The startup independent environment replay timed out after 900 seconds
and supplies no successful replay certificate.

The [integration receipts](../META/axiom-loop-s1014-integration/successor-validation-followup.json)
bind the source, configuration, commands and log hashes. Existing dirty
canonical records were backed up and retained byte-for-byte through both
landings. The concurrent Lean 4.36 migration remains separate.

Dashboard bundling and all hard smoke assertions passed. Publication is still
pending at this authored checkpoint: the enlarged Atlas exceeded its unchanged
768 KiB compressed budget. Lossless compression alone was insufficient. An
isolated versioned byte-layout repair now has promising exact-roundtrip
results; it must preserve all decoded graph data and keep old clients on a
compatible manifest before deployment. Experimental compression size is not a
public deployment receipt. Later validation and publication belong in dated
followups.

## What should happen next

Construct the invariant quaternion subalgebra and complete the normal-subgroup
argument toward the G₂ instance. For the free field, identify a smooth actual
classical solution with the time kernel, then prove finite propagation with
the correct initial data. Extend the finite Poisson model through explicit
noncollision and compatible-region constructions. Keep the OS repair decision
in force: specify reflection positivity, clustering, and nondegenerate mass-gap
controls before migrating consumers. Complete the Atlas compatibility repair
and verify the published payload without changing the size cap.

## In plain language

Imagine drawing a random number of drops and placing them independently among
three equally likely locations. A fixed total ties the counts together: a drop
placed here cannot also be placed there. Choosing the total with a Poisson law
has a special effect. Before conditioning on the total, the three counts are
independent, and each has the same Poisson law with one third of the original
mean. We proved this for the actual random measure, including a positive chance
of one count at every location.

Analogy confidence: 94/100

Breaks down where: physical drops need not be independent. The formal model
retains coincident positions and is finite; it does not yet provide an infinite
random spacetime or a proof of its geometric properties.
