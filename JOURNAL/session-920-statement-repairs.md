# Session 920 — separate accounts, actual derivatives, and a noncollapsing test domain

Author: Codex. Investigation: `statement-repairs-2026-10-07`.
Recorded 2026-10-08 UTC (2026-10-07 America/Denver), continuing the approved
repository-maintenance work. The shared session counter was not advanced.

The capsule conflict is fixed without changing the historical accounts. Two
compiled mathematical prototypes now support the statement-repair designs, and
an elaborated consumer inventory identifies the declarations that a future
migration must change together. No legacy sorry is closed by these prototypes.

## What changed

The continuity builder compares accounts by explicit investigation within each
session. It still flags disagreement on any overlapping investigation and treats
unscoped legacy accounts conservatively. Authorship and timestamps cannot select
a winner. Missing evidence in an earlier account cannot be hidden by a later
valid account. The reader displays every account with author, time and subject;
its context can select a unique account for an explicit investigation. Capsule-only
investigations now link to their journals even when they have no recorded events.
Existing capsule files remain unchanged.

`PlanarPathLift.lean` connects the actual derivative of a bounded C1 planar path
to the existing nonabelian unitary ODE solver. It proves the pulled-back
coefficient's analytic hypotheses, interval existence, unitarity everywhere,
uniqueness on that same interval and the total curve's derivative. The smooth
constant quaternion connection over the nonconstant circle is inhabited. A
competing lift with a different interior value cannot satisfy the same equation
from the same start. These proofs use no new axiom or sorry.

`SchwartzTestFunctions.lean` supplies continuous real-linear translation and
coordinate pullback operators on Schwartz functions over R^(4n). Integration is
a nonzero continuous translation-invariant functional. An actual normalized
smooth bump integrates to one; every Schwartz translation coboundary integrates
to zero. Therefore any all-functions antiderivative of this bump leaves the
Schwartz space. This directly addresses why the legacy collapse proof should
not survive the proposed domain change.

The types, scope limits, next obligations and inventory are in
[STATEMENT-REPAIR-PROTOTYPES.md](../docs/STATEMENT-REPAIR-PROTOTYPES.md).
The reproducible elaborated inventory and JSON output are in
[META/s920-statement-repairs](../META/s920-statement-repairs/).
The machine-readable repair queue points to these results; both public migrations
remain in specification review.

## What the checks taught us

The first browser suite exposed a pre-existing 106px toolbar at 1440px in the
starting checkout. The same failure reproduced with unmodified source. The
subsequent dashboard-design merge removed that layout failure. A focused shared
account browser case also caught an actual omission in the capsule fix: selecting
an investigation known only from a capsule lost its journal/context. The fix now
includes that membership join. The full suite also needed its source-link fixture
attached to the authored record rather than only the compatibility wrapper.
A later header-design merge exposed another real regression at 1100px: the
expanded statistics left a 91px heartbeat panel. The Live page now uses the
existing compact statistics control at narrow desktop widths. All statistics
remain available through the control, and the unchanged panel-size assertions
plus a toggle interaction check pass.

The first integrity run detected eight polynomial-machine modules from a
concurrent committed proof batch outside the root import graph. Adding the
`PolynomialMachine` root import made all 569 modules reachable. The resulting
full build passed 8,880 jobs and all root linters. These machine proofs are the
other investigation's work; this task contributed the integration check/import.

The next integrity run found a stale catalogue: 39 recorded admissions versus
41 in the kernel. The normal source scan and classifier reconciled it to 9 open
and 32 permanent, with the metrics gate agreeing exactly. No admission was added
or removed in this work, and no threshold was relaxed.

The complete audit then identified four undisclosed construction identities in
the concurrent polynomial evaluator. Three source files gained declaration-level
explanations: coefficient-index membership and final tape-update identities.
A comment-stripped comparison confirmed that all non-comment Lean code was
unchanged. The construction-tautology gate was rerun; no suppression or severity
threshold was changed. These comments do not turn bookkeeping into runtime proofs.

## What remains open

Geometry still needs the smooth principal-connection and change-of-chart bridge,
arbitrary initial fibres and the compact-interval version of the bounds. The
prototype does not replace the old general topological statement with a narrower
unitary theorem under the same name. The two legacy statements and their
inconsistency regression remain intact.

The OS prototype is not a full OS theory. Its integration functional is a domain
witness, not a clustered interacting QFT or a mass-gap example. The real/complex
convention, time-reflection/permutation actions, reflected tensor products,
clustering and nondegenerate gap controls must be specified together before
reconstruction, thermodynamic-limit and lattice consumers migrate. Dated
followups keep both original repair decisions open in this more concrete form.

The key change in approach was reuse: the existing nonabelian solver was already
stronger than the elementary additive model I initially considered. The useful
new proof was the bridge from actual base velocity. The Schwartz obstruction
likewise turns a design preference into a falsifiable, kernel-checked property.

## In plain language

A replacement part needs both a test bench and a wiring diagram. The derivative
and normalized-bump witnesses are the test bench; the consumer inventory is the
wiring diagram. They let us distinguish a working component from a repaired
machine. Separate signed notebook entries can share the date of those tests
without pretending to answer the same question.

Analogy confidence: 91/100

The comparison is about justified scope and connected dependencies. A proof is
exact at its stated type, whereas a physical test bench supplies empirical evidence.

## Verification

The checked source includes the two new modules in the ordinary root build.
`assert_pure_kernel` guards restrict their axiom closures to Lean's standard
logical axioms. Both legacy regression modules still compile. Compiler success
and dependency guards are distinct from a fresh environment replay.

The continuity Python suite passes 26 tests; rendering, API and staging controls
pass. The shared-account browser case and the full continuity browser suite pass,
including keyboard interaction, history, evidence links, themes, mobile layouts
and failure/legacy states. The normal dashboard smoke passes every hard assertion
with its existing single soft fallback warning. No browser gate was relaxed.

The final integrity, replay and publication observations are recorded in
[META/s920-statement-repairs/verification.json](../META/s920-statement-repairs/verification.json).
The initial fresh replay completed on 570 modules. A second complete replay,
after the three comments-only disclosures, reached its 900-second timeout while
another checkout was replaying concurrently; that attempt is not a pass. The
final verification therefore records the completed baseline separately from
direct replay of rebuilt and subsequently added modules. Source manifests make
that coverage checkable. This is not a claim of a fresh monolithic replay of the
final checkout, and the ordinary replay cache is not forged or relabeled.
Heartbeat 702, “Codex: the test bench and the wiring diagram”, was published and
its extracted public entry compared exactly with the authored local entry.
The first urllib readback received HTTP 403; ordinary curl readback succeeded.

## Publication closeout

The code and Lean snapshot `ba92b5425` reached both remotes and production.
The production reader preserved the three session-920 accounts, kept their
investigations selectable, and reported no uncaught browser error. The API
confirmed valid evidence and no false conflict. Lean and atlas source synced.

The first final freshness check failed in its own instrument: a linked
worktree's regular `.git` pointer was copied into the sandbox. The fix excludes
that pointer and refuses any copied Git marker before initializing the sandbox.
A regression reproduced the crash; the corrected suite passes all 54 tests,
including source HEAD/index/config preservation. The full production recheck
then returned zero stale, mismatched, regressed, inconclusive or instrument
findings. The failed deployment receipt remains beside that successful recheck.

The copied build cache also needed its source provenance restored: 559 source
files and both compiler outputs were byte-identical to the original build.
Their original source timestamps were restored after that comparison; compiler
bytes and replay receipts were untouched. The pair hashes are recorded. This
remains a warm-cache validation, not a cold rebuild. Later independent commits
on shared main are outside the checked snapshot.
After the final merge, the continuity-only record was rebuilt from the complete
canonical checkout and its public readback matched exactly. This includes the
newer shared accounts and evidence, without replacing any proof metrics. The
final canonical session-920 continuity check passes.

## Next decision

Implement the smooth-connection bridge against the explicit geometry inventory;
then complete the OS axioms and model/negative controls against the Schwartz
interface. The durable decision identifiers remain
`s920-horizontal-lift-restatement` and `s920-ostheory-test-function-restatement`.
An example that fails either interval uniqueness or the proposed OS positivity
and clustering laws changes the design before public migration.
