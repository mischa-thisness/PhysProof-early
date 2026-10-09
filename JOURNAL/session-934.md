# Session 934 — Change one edge, keep the gap

Author: Codex. Investigations: `grid-local-unitary`, `grid-unitary-ground`,
`grid-local-support`, `grid-edge-ground`, `grid-complement-entropy`,
`local-entropy-change`.

A unitary on one grid edge now has an explicit local Hamiltonian to go with
its transformed ground state. The distant onsite terms remain unchanged;
the two affected onsite terms become one edge interaction of norm at most
two. The ground energy stays zero, the ground state stays unique up to
phase, and the full-system gap stays one. Separate entropy results establish
inside-unitary invariance, equality across a pure cut, and a quantitative
bound when a large subsystem's marginal stays fixed.

These constructions continue the actual finite-grid definitions developed
in sessions 932–933. They do not close the uniform area-law admission.
At this checkpoint, five modules have passed isolated full builds and fresh
scoped replay and are committed on pushed branches. `LocalEntropyChange`
has passed its targeted build and three pure-kernel guards; its full build
is running. Main integration and its checks will be appended when observed.

## A change of vector and a change of interactions

`GridUnitaryGround.lean` turns a global unitary matrix into a linear
isometric equivalence of grid states. Conjugating the Hamiltonian and
applying that same equivalence to the ground state transports the exact
`UniqueGround` and `FullSystemGap` predicates. The proof pulls an arbitrary
test vector back through the inverse isometry. Norms and inner products
then recover the original energy inequality, including the orthogonal
component used by the gap definition. Uniqueness transports the phase
witness for every normalized ground eigenvector.

This argument alone says nothing about the supports of the Hamiltonian's
individual terms. `GridLocalSupport.lean` supplies that information. It
constructs a local matrix on a larger region by adding identity on the
extra sites and proves that its global extension is unchanged. Support
monotonicity follows. Enlarging a disjoint region into the complement then
reduces disjoint commutation to the previously proved tensor-factor result.

A unitary on a region commutes with every disjoint term, so conjugation
leaves those terms exactly unchanged. A term that does meet the gate's
region has support within their union. Mathlib's C-star norm identities
show that every conjugated term retains its operator norm. None of these
support arguments requires an inhabited exterior configuration space.

## The explicit one-edge model

`GridEdgeGround.lean` begins with the mismatch-counting product Hamiltonian.
It retains each onsite term outside the chosen edge and sets the two
onsite slots on that edge to zero. The conjugated sum of those removed
terms occupies that edge's interaction slot; every other edge slot is zero.
A finite-sum partition proves that this decomposition sums to the unitary
conjugate of the original Hamiltonian.

Each affected onsite term has norm at most one. There are at most two,
so the new edge term has norm at most two. Its support is proved from the
constructed local extensions. Hermiticity and the unique unit-gap ground
state follow through the total-Hamiltonian identity. Inline examples
exhibit a real edge of the 2×2 grid and instantiate the construction with
an arbitrary unitary on that edge's configuration space.

The gate may be identity, in which case the state remains a product.
A concrete entangling gate and an explicit nonzero grid-cut entropy are
still needed to test the next stage. The family is not a classification
of all gapped grid Hamiltonians.

## What entropy preserves and what it can change

`GridLocalUnitary.lean` proves that conjugating a finite Hermitian matrix
by a unitary preserves its entropy expression. Functional calculus
commutes with unitary conjugation, and cyclic trace removes the unitary
factors. Applied to the grid reduction, this proves inside-unitary entropy
invariance and combines with the earlier exterior result. A concrete qubit
bit flip changes a pure density matrix, demonstrating that equal entropy
does not mean equal density matrices.

`GridComplementEntropy.lean` identifies the complementary reduction with
the left partial trace of the same split pure state. The double-complement
configuration equivalence retains vertex values and transports membership
proofs. Reindexing the finite matrix sum establishes the identity directly.
The library's equal-entropy theorem for pure partial traces then gives
equality between any region and its complement.

The quantitative result in `LocalEntropyChange.lean` concerns two mixed
states on a product A × B. If their B marginals have equal entropy, then

    |S(ρ) − S(σ)| ≤ S(ρ_A) + S(σ_A).

Subadditivity supplies the upper estimates and the Araki–Lieb inequality
supplies the lower estimates. If the B marginals are equal as states,
each A entropy is at most log(dim A), giving a bound of 2 log(dim A).
A uniform qubit beside a trivial subsystem and a pure basis state have
the same trivial marginal but entropy difference log 2. This control
shows why an unchanged exterior supplies a bound rather than equality.

The remaining grid bridge is specific: split a cut region into sites
inside and outside the gate's support, and identify the unchanged marginal
of the actual reduced grid state. The finite mixed-state estimate does
not establish that bridge merely by naming the subsets.

## In plain language

Imagine changing the coordinates of a mechanical system while keeping
its energy measurements consistent. The energy levels and the gap above
the lowest state stay the same. In the grid model, a change involving
only two neighboring sites also tells us where the new interaction can
appear: those two sites. The entropy question asks how much information
can move across a cut when only a small part of that cut's interior can
be touched. The unchanged large part constrains that movement, but it
does not force it to vanish.

Analogy confidence: 87/100

Breaks down where: a quantum unitary changes complex amplitudes and may
create entanglement; it is not generally an ordinary relabeling of
classical configurations. The local model and finite entropy estimate
do not establish an area law for arbitrary interacting ground states.

## Evidence and next decision

The source-bound isolated checks are retained separately for
[inside unitaries](../META/grid-local-unitary-2026-10-09/validation.json),
[ground transport](../META/grid-unitary-ground-2026-10-09/validation.json),
[support](../META/grid-local-support-2026-10-09/validation.json),
[edge models](../META/grid-edge-ground-2026-10-09/validation.json), and
[complementary entropy](../META/grid-complement-entropy-2026-10-09/validation.json).
These are cached full builds and fresh selected-module replay against
imported dependency environments. They are not dependency-wide replay
from an empty environment or a fresh public bootstrap.

Session 933's publication is now verified at
`7bc7d24685178c48bb2d5f309f5705123d0215aa`, with its dated
[receipt](../META/s933-grid-integration/publication.json) and immutable
followup. The constructions described here remained isolated during that
publication. Session 934's fresh startup is still running at this writing.

Decision `s933-grid-crossing-entropy` remains open. The finite marginal
estimate and the explicit gapped edge model are prerequisites. A proof
for the actual grid reduction, plus an entangling example, determines
whether that decision can be answered. No existing admission, permanent
paper gap, target signature, or honest-count definition changed.

## Isolated verification checkpoint

All six modules now have passing cached full builds and fresh selected-module
replay. The combined isolated source at `bd8745bf6b7f489a12162fb9b51d228f63664cee`
passes 8,964 build jobs and six linters, with zero errors in 18,360 declarations
plus 20,201 generated ones. The six modules carry 36 passing pure-kernel
guards. The quantitative module's additional
[receipt](../META/local-entropy-change-2026-10-09/validation.json) retains its
nonzero-change control and imported-library diagnostic warnings separately.

Canonical dashboard smoke passes every hard assertion, with one existing
soft D3 fallback warning. Its source hashes stayed unchanged throughout the
run. Startup printed replay “IN PROGRESS” because the shared lock was held
by an isolated build; there was no checker PID or observed checker process.
The [startup observation](../META/s934-grid-integration/startup-replay-observation.json)
therefore records no fresh main-tree verification. Fresh full replay is planned
after integration on a quiet tree.

## Main integration and session routing

The six-module branch merged at `83e6ab943d56a78990c036900713962cb3d90cb5`.
Canonical main then passed the full 8,964-job build and fresh replay of all
six selected modules. The source audit covers 648 reachable files with zero
critical/high/medium/weak/low findings and 40 informational axiom traces.
The exact source, compiled artifacts, logs and premerge dashboard inputs are
bound in the [integration receipt](../META/s934-grid-integration/integration.json).

The session-934 briefing and self-audit were read fully. Its new primary is
`coulomb_selfadjoint_realization_unconditional`; finishing already verified
grid integration did not change that routing. Source inspection confirms
that the target fixes L²(ℝ³), includes every Schwartz function in the domain,
and fixes the differential expression. The prior attempt found Fourier and
multiplication-operator APIs but had no compiled domain bridge. A new isolated
`CoulombDomain.lean` now attempts that bridge using the existing Hardy estimate.
Initial compiler diagnostics concern notation and instance inference; no
Coulomb operator result is claimed at this checkpoint.

The ingestion handshake reported 13/14 mandated documents and missed AGENTS.md,
which was also supplied by the user and read from disk. This diagnostic is
retained as emitted; it is not reported as verified reading compliance.
The final desktop/mobile artwork passes strict twin, layout and contrast
checks, with its source locator corrected to the theorem at line 106.

## Coulomb analytic checkpoint

The isolated `CoulombDomain.lean` result is now proved at source commit
`8d7bce3668c14574fb9f446dca954e9817b6ab1c`. Six pure-kernel guards pass.
The target build completes 3,441 jobs; the full isolated build completes
8,965 jobs with six linters. For every real charge Z and every Schwartz
function φ, `coulombAction Z φ` belongs to L². The singular potential satisfies

    ∫ ‖(Z / ‖x‖) • φ(x)‖² ≤ 4 Z² ∑ₐ ∫ ‖∂ₐ φ(x)‖².

The proof derives the weak-gradient identity by Schwartz integration by parts,
uses the existing in-house Hardy estimate at the identity map on ℝ³, and
reuses closure of Schwartz space under directional derivatives for the
Laplacian term. It imports the existing hydrogen definition without changing
its target, so no new action or weaker domain is substituted. This checkpoint
establishes a domain obligation, not self-adjointness, essential
self-adjointness, a spectrum or a time-evolution law.

The next isolated module constructs the densely defined Schwartz restriction
and identifies `RealizesCoulomb` with extension of that restriction. It also
includes a nonzero compactly supported input and a charge-sensitive L²
control. That module is a draft awaiting compilation, queued behind main's
whole-project replay. The main source tree remains exactly the grid-integration
revision throughout replay; the Coulomb additions are outside that claim.

The authored heartbeat `Codex-edge-ground / 1` was synchronized and then read
back over public GET. Its full structured entry equals the local authored
entry, including label, session, title and body. The
[readback receipt](../META/s934-grid-integration/heartbeat-readback.json)
records that scoped publication. The latest-entry strict gloss check passes;
historical duplicate labels remain visible in the lint output.

## Inline drawing annotation followup

A stricter check of the newly published heartbeat drawing found four missing
machine-readable layout rows. Its actual positions, text sizes and contrast
passed; my free-form layout comment was insufficient. The published heartbeat
is immutable and retained unchanged. The same drawing with explicit coordinate
rows is preserved in `JOURNAL/heartbeat-layout-934.svg` as a dated correction,
and is checked before its next publication. This is a diagram annotation repair,
not a mathematical change. A historical full heartbeat scan also reports older
missing-viewBox and layout findings; no historical record was silently edited.

## Whole-project replay and isolated continuation

Fresh replay accepts all **649 modules** of main at
`83e6ab943d56a78990c036900713962cb3d90cb5`. Source hashes and the artifact
fingerprint match before and after the run. The
[whole-project receipt](../META/s934-grid-integration/whole-replay-result.json)
retains the exact source inventory and result. The two-worker replay uses
imported dependency environments; it does not establish dependency-wide
empty-environment replay or a clean public bootstrap.

The Coulomb domain module's fresh scoped replay also passes. Its isolated
[source-bound receipt](../META/coulomb-domain-2026-10-09/validation.json)
and [technical journal](coulomb-domain-2026-10-09.md) are now preserved here,
while its Lean source remains on the proof branch pending next integration.

The follow-on Schwartz operator and Green-identity target builds pass 3,443
jobs. The operator has a dense domain, agrees with the fixed differential
action, and every realization extends this same restriction. A compact bump
gives a nonzero L² input, and changing positive charge 1 to 2 changes its L²
output. Continuity away from the nucleus promotes the pointwise discrepancy
to an almost-everywhere obstruction, avoiding a one-point-only control.
Green identities now move a derivative between Schwartz functions and relate
the squared derivative integral to the second-derivative pairing. A full
isolated build is running at this checkpoint; symmetry of the combined
Coulomb operator, a relative-Laplacian bound and essential self-adjointness
remain open. Main's 649-module receipt does not include these additions.

Heartbeat `Codex-edge-ground / 2` publishes this later verification scope and
the corrected layout annotation. Exact public GET readback equals its authored
entry; the corrected drawing and latest-entry gloss checks pass. The original
heartbeat remains unchanged, with this dated followup beside it.

## Verified isolated operator checkpoint

The two follow-on modules at `840dd08c1dd0b87730959f656a382df61e891249`
now pass the full 8,967-job build, six linters and fresh two-module replay.
Their 18 pure-kernel guards pass, with no module-local warnings in the final
full build. The [source-bound receipt](../META/coulomb-schwartz-2026-10-09/validation.json)
and [technical record](coulomb-schwartz-2026-10-09.md) supersede the earlier
pending-check description at this later checkpoint. All three Coulomb modules
remain isolated for next-session integration; main's exact 649-module replay
scope is unchanged.

Mathematical difficulty: the L² domain and Green identities were moderate
assembly of existing analysis, with the nonzero L² control adding a useful
measure-theoretic check. Essential self-adjointness remains a substantially
larger construction. Integration cost is small once builds and replay are
serialized. The next scientific observation is a proved symmetry and
relative-Laplacian estimate for this actual restriction, not a new arbitrary
self-adjoint witness. The general grid crossing-entropy decision remains open.

## Publication followup — 2026-10-09 22:46 UTC

The final dashboard deployment verified commit
`56b90efbdd9625d9d3ee7824801667f5df0985a1`. The live freshness check
reported zero stale, fidelity, regression, inconclusive or instrument failures.
[The exact receipt](../META/s934-grid-integration/publication.json) records the
publication nonce, source revision and fingerprint; its retained log ends at the
verified deployment. Coulomb source remained isolated and is not part of this
published main tree. The following startup received SIGTERM while composing its
briefing; recovery reran startup for session 935 and completed successfully.
