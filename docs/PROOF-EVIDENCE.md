# Proof claims and their evidence

A proof claim names a Lean declaration, its exact statement and assumptions,
the source and dependencies that produced it, and the checks actually completed.
Compilation, environment replay, strict selected-kernel acceptance, statement
review, empirical calibration and public retrieval are separate evidence states.
An unknown or failed state cannot be promoted by a successful different check.

This process was authorized by Mischa on 2026-10-31 after the Lean 4.36.0-rc2
migration audit. The implementation follows the existing coordination contract:
workers use claimed isolated worktrees; the named integrator owns landing and
publication. It changes validation machinery, not scientific theorem statements,
permanent admissions or dependency pins.

## Honest status

The compiled axiom census is the source of transitive admission facts. Its
content binding covers source, dependencies, toolchain and proof artifacts,
with a complete declaration/module census and consistent pure-name sibling.
Missing, corrupt, stale or partial inputs establish an unverified status.
Stale or missing ileans conservatively refuse freshness; timestamps do not
establish source identity or compiler provenance. The portable content digest
excludes checkout paths and HEAD/tree diagnostics, while binding actual source,
dependency, toolchain, instrument and proof-artifact bytes. Its full inventory
lives in the gitignored pure sibling; the tracked census carries the digest.
A metadata-only commit or content-identical copy can reuse this observation.
A matching content inventory is measurement evidence;
it does not prove that arbitrary existing oleans were produced by the sources.
Strict source correspondence requires the selected verifier's private rebuild.

Proof-form classification remains a diagnostic observation. A residual source
pattern label such as genuine is not independently verified mathematical or
scientific validity. Certification eligibility must also consume current compiled
trust facts and the applicable statement contract. Explicit project axioms,
native-evaluation assumptions and sorry remain visible by exact declaration.
Open research and intentional admissions are retained under their actual status.

Display consumers use `confirmed_headline_done`, `confirmed_genuine_count`,
`counts_complete` and `evidence_status`. An incomplete census produces null
confirmed counts and an unknown display. The older numeric fields preserve
their raw proof-form arithmetic: `headline_done` and `.sorry-db.stats.done` equal
genuine + specified + axiom-discharged, and `honest_genuine_count` equals the raw
genuine bucket. These compatibility fields make no compiled-purity claim.
`confirmed_headline_done` excludes reachable sorry while permitting disclosed
other nonstandard axioms; `confirmed_genuine_count` requires only standard axioms.
Exact compiled names or bound declaration ranges resolve namespace ambiguities.
Obsolete scanner-generated identities remain unknown rather than guessed.
Strict kernel certification has its own named scope and policy.

## Changes to statements and meaning

The declaration audit records exact names, types, axiom dependencies, definition
bodies and dependency relationships. It reports removals, additions, changed
statements and changed definitions influencing otherwise unchanged statements.
Generated-name changes and cross-version encodings are review flags, not automatic
findings of weakening. A changed source hash invalidates previous evidence; it
does not prove a changed mathematical meaning.

Reviewed proof contracts state the intended claim, model restrictions, permitted
assumptions and any required companion. Companion rules apply where the reviewed
capstone contract calls for them; the mere presence of an ordinary conditional
lemma does not require inventing a new unconditional theorem. Equivalence or
implication lemmas can discharge particular representation changes. Otherwise,
the review obligation remains explicit.

For a physical claim, record the finite/infinite setting, operator domains,
normalizations, witness level and assumptions actually used. Useful hypotheses
and nonvacuity need explicit review and, where practical, concrete instances or
countermodels. A kernel-pure implication from False is logically valid. Its
acceptance does not establish that a physical model satisfies its hypothesis.
Empirical measurements and citations need their own provenance and calibration.

## Adversarial controls

Keep the existing fast text-scanner corpus and add the compiled control tier.
Each mutant identifies the expected rejecting layer. Hidden sorry, a custom
axiom behind a helper and native trust must fail the actual purity guard. Clean
proofs and valid conditional/False.elim examples must typecheck. Type weakening,
changed definitions and removed required companions must trigger contract review.
A stale receipt or altered export must fail evidence admission. Positive controls
protect against a detector that rejects everything.

A detector pass is meaningful only when coverage is nonempty, every expected
case is accounted for, valid controls pass, and invalid controls fail for the
expected reason.
Timeout, failed compilation, unsupported case or incomplete export is unknown,
not absence of findings. Preserve failed attempt logs alongside corrected runs.

## Named external-kernel certification

Use scripts/verify-kernels.py and the committed selected-theorems manifest.
The original four theorem roots remain the baseline. Expand the portfolio around
important public claims and migration-sensitive interfaces after inspecting their
actual statements and compiled axiom closures. Record every selection or exclusion
with a reason; selecting more easy lemmas is not a substitute for covering a claim.

All six bundled checkers must accept each exported named dependency closure under
the strict axiom policy. The schema-2 runner rebuilds the selected module import
closure privately from recorded sources, without project/dependency artifact caches.
The installed compiler/runtime/standard library, exporter and sandbox remain stated
trust inputs. A selected closure certificate never covers every project theorem
by implication. Retain its export, manifest, binary identities, logs and receipt.

## Release evidence

The standalone admission checker validates a clean release checkout against an
immutable external evidence bundle. It checks exact source/commit/manifest identity,
required checker results and retained artifact hashes, compiled census and a
separate reviewed contract attestation. Missing evidence is an explicit refusal.
It also compares the reviewed project definition cone with the fresh selected
export, since matching only a root type hash would leave referenced definitions
unbound. Byte equality with the committed Git objects is checked directly;
index flags and clean-looking status output are insufficient. The selected
manifest must be a committed regular file. Both declaration command records and
logs are bound through the reviewed snapshot. Evidence and checkout trees must
be disjoint, including neither being an ancestor of the other.

Read-only subprocesses receive a minimal environment, with an explicit verified
toolchain prefix instead of ambient elan configuration. The compatible replay
wrapper's `elan which lean` request is handled by a fixed selector for that
prefix; other elan requests fail. The host Python runtime and /usr/bin and /bin
utilities remain trusted. This reader is not an operating-system sandbox.

Selected-certification admission and full release admission have different scope.
Full release also requires the declared full-build, ordinary replay and public-clone
receipts. Public clone/host execution is not inferred from a local network fetch.
An external runner must actually fetch the exact QuantumInfo pin without LAN-only
aliases or credentials. Hosted service availability and operating-system images
are separate from a theorem certificate. Failed evidence generation stays
failed. An explicitly complete `review_required` preparation may make an
artifact-transport job succeed while its unchanged receipt retains exit 3 and
`publication_admitted=false`. That job is not release admission. Missing review
or acceptance continues to block the release validator.

The integrator wires these results into the existing publication path and records
actual public readback. Keep the bundle outside the source tree to avoid circular
commit hashes. A later source or dependency change requires affected validation;
a metadata-only carry-forward requires an explicit, inspectable decision rather
than relabeling an old execution as a new run.

Admission checks the consistency of retained evidence; it does not authenticate
who executed a command or signed an informal review record. The named integrator
or trusted CI must endorse the exact bundle and its execution provenance. The
admission report records this trust boundary and never describes its read-only
checks as a fresh kernel run. Local path and replay-metadata bindings also need
to be measured in the actual release checkout; a relocated archive is not a
substitute for that checkout's current artifacts.

## Resource and ownership boundaries

Use private build state and scripts/lake-build.sh. Coordinate full builds,
environment replay and six-checker runs against a shared host budget before
starting them. Record actual workers, timeout and execution/queue times. A
resource failure remains not verified. A per-worktree build lock prevents local
writers racing but does not itself schedule every other worktree on the host.

Current implementation commands, tests, exact submissions and remaining integration
requirements are recorded in META/honesty-evidence-2026-10-31. Source implementation,
local validation, submission, integration and public acceptance remain separate.
