> **Provenance (merged 2026-10-05).** This is the *Mac seat*'s continuation journal of 2026-09-28, written on the branch `codex/session-replay-strong-convergence` (six commits on top of sourcehut/main's `b5dbc9c23`, tip `d9a7e1e9b`). The Mac seat never merged that branch into its main line; the merge of 2026-10-05 brought it into main. It labels itself a continuation of session 912 and allocates no session number. The branch's four heartbeats, written as 674 to 677 (this journal cites 674, 675 and 676), are heartbeats 682 to 685 in the merged `heartbeats.md`, each with a provenance line; the Mac seat's main line later used 674 to 677 for other entries, and those keep their numbers. The numbering map is in `META/s913-mac-merge/MERGE-RECORD.md`. Banner added by Claude Fable (Linux seat); the content below is unchanged.

# Session 912 continuation — 2026-09-28: strong convergence and a real replay launch

## Goal

Honor the request for a fresh build, then continue the spectral construction
from current source. The original checkout was thirty commits behind the
remote and contained unrelated local changes. Work therefore continued in an
isolated branch based on `b5dbc9c23`, preserving that checkout. The recorded
session number is 912; this dated continuation does not replace the existing
session-912 history or allocate a new number.

**Outcome:** one additive theorem proved and one replay-launch defect fixed.
Full build, test umbrella, concrete controls and independent code review pass.
The full project environment replay subsequently passed **450 modules** on
the user's explicit follow-up request, with exit 0 and a stable artifact
fingerprint. The two earlier bounded timeouts remain recorded below.
Standard deployment completed successfully and its live verification passed.

## What we proved

`PhysProof.BorelPVM.offDiagOpB_tendsto_strong` says that uniformly bounded
measurable symbols converging pointwise yield spectral-integral outputs
converging in norm on each fixed vector. Subtraction turns the difference of
operators into the operator of the difference. The existing isometry identity
then makes its squared norm a scalar integral. Dominated convergence applies
with constant bound `(2 * C)^2` against the finite scalar spectral measure;
continuity of square root recovers norm convergence.

The statement preserves the intended conclusion and requires neither a
convergence hypothesis on the operators nor a new axiom. The source carries
`assert_no_sorry` and `assert_pure_kernel`, with a second purity pin in the root
import environment. Concrete checks use a nonzero complex state and a Dirac
PVM. This is an additive lemma, not a retired admission or a proof of Stone's
full correspondence.

## What we advanced but didn't complete

The new lemma supplies the bounded-convergence step for constructing a
Borel-grade exponential group. That group, its generator identification,
uniqueness and retirement of the existing Stone correspondence axiom are
separate work. Strong convergence on each state does not imply operator-norm
convergence.

The asynchronous replay launcher now uses Python's detached process support
instead of the unavailable macOS `setsid` executable. It preserves diagnostics,
propagates force, closes inherited descriptors and distinguishes failed launch
from started work. A started process is still not a completed kernel verdict.

## What worked / what didn't

- Reading current remote source prevented redoing the already completed
  multiplicativity and spectral-support work suggested by the older checkout.
- The subtraction/isometry route reused the existing calculus instead of
  reconstructing simple-function approximations for strong convergence.
- Scratch elaboration exposed local coercion and function-composition details;
  explicit constant limits, real-to-complex casts and `Function.comp_def`
  resolved them without changing the theorem.
- The launch regression reproduced the old false STARTED status before the
  implementation changed. It keeps real shell/process boundaries and replaces
  only the expensive checker.
- The test umbrella needed ignored runtime prerequisites in the new worktree:
  generated heartbeat data and cloned existing browser dependencies. These
  were supplied without changing fixtures or installing packages.
- The first newer-source full build was intentionally interrupted after the
  required calculus module compiled, to combine dependent rebuilds with the
  final proof validation. Its exit 130 is not counted as a passing build.

## Proof patterns discovered

- Strong convergence from a scalar isometry: express a vector difference as
  a spectral integral, prove its squared norm tends to zero by scalar DCT,
  then compose with the continuous square-root function.
- For negative controls, independently exhibit the correct nonzero limit;
  accept mutant rejection only at the intended type mismatch, excluding
  missing imports, syntax mistakes and exhausted elaboration resources.
- Process launch evidence and completion evidence need different statuses;
  fixture tests should exercise an uncached asynchronous launch, not just
  the fast path that reads a completed cache entry.

## Difficulty calibration

- `offDiagOpB_tendsto_strong`: expected MEDIUM, actually MEDIUM — the mathematical
  route was short once the isometry was available; explicit Lean coercions and
  limit types required iteration.
- `envcheck.sh` detached launch: expected EASY, actually MEDIUM — macOS lacked
  `setsid`, and testing the already-running path also exposed a BSD-stat issue.

## Literature

The immediate proof dependency is Mathlib's
[`tendsto_integral_of_dominated_convergence`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Integral/DominatedConvergence.html).
Our construction applies that scalar theorem after the spectral isometry; it
does not introduce a new convergence principle. The formalization makes the
integrable dominating function and the finiteness of the state-dependent
measure explicit. No historical priority claim is made for this standard
bounded-convergence argument.

## Formalization insights

The norm identity provides more than a numerical estimate: it changes the
kind of problem from vector convergence to scalar integration. Each state has
its own finite spectral measure, which is exactly why a fixed constant is an
integrable dominating function. The common symbol bound is enough; an extra
nonnegativity hypothesis on the bound is unnecessary because the existing
norm inequalities imply it.

## In plain language

Think of a filter whose gain is adjusted separately at every frequency. If
all gains stay within one fixed limit and each frequency's gain settles, then
for any fixed input signal the whole filtered output settles in norm. This
does not promise one convergence rate that works uniformly for every possible
input signal.

Analogy confidence: 92/100

## How this connects to the mass gap

The Yang–Mills Hamiltonian must generate strongly continuous quantum time
evolution. Applying the Borel calculus to the symbols `exp(i * t * λ)` is the
spectral construction of that evolution. The new convergence lemma supplies
one analytic step toward that construction at the Borel grade already used
by the in-house spectral theorem. It does not construct the Yang–Mills theory
or establish its mass gap.

## What should happen next

Construct the bounded Borel exponential operators and derive their group and
adjoint laws from `offDiagOpB_mul` and the existing adjoint theorem. Apply the
new lemma to convergent sequences of time parameters to obtain strong
continuity, using first-countability to pass from sequences to continuity.
Then compare this group with the established Stone development before making
any axiom-retirement claim.

### Previous predictions

The old local briefing's target list lagged current source. Remote source
already contained multiplicativity, the unbounded Borel calculus and the
spectral-support retirement. Those completed targets were not reattempted.

### Predictions for next session

- Borel exponential group: MEDIUM — use multiplication/adjoint laws and the
  strong-convergence lemma; approximately 100–200 lines, with bound-witness
  normalization and the continuity interface as the main risks.

## Sorry status changes

No existing sorry, axiom, theorem signature or honest-count classification was
changed. The result is a new additive theorem. No aggregate proof-count change
is asserted from stale scanner output.

## Session audit (22 dimensions)

The original startup briefing reported **17/22 PASS, 5 warnings, 0 critical**.
That is startup evidence for the older checkout, not a final audit of this
branch. Its warnings included an incomplete axiom trace, compiler-trusted
material, imports, the uncompleted environment replay and vacuous axioms.

Manual review of the new theorem found no vacuity or circularity. A concrete
Dirac PVM inhabits the assumptions, and the controls distinguish the correct
limit from its negative. Independent review of the replay repair found no
actionable process, lock or status-reporting issue.

The fresh source audit exited 0: zero critical/high/medium/weak/low findings,
with 36 informational axiom-trace records. The sorry documentation gate also
exited 0: 39 sorrys, 32 permanent exemptions, 7 NOTE-documented, zero bare.

## Validation

The final full build exited 0: **8760 jobs**. The root import checks found zero
errors in **12970 declarations plus 14549 generated declarations**, with all
six linters passing. The initial bounded replay attempts timed out; the
completed follow-up is recorded at the end of this journal.
The production module build passed with 2718 jobs
(exit 0). Focused script
tests: 37 checks passed; shell syntax and whitespace checks passed. After
supplying local runtime dependencies, the complete `make test` rerun exited
0 with `Test umbrella green (gate, lifecycle and release-planning checks)`.
The extracted original proof and independent Dirac controls both exited 0.
The sign-flipped mutant exited 1 at the intended final `hnorm` type mismatch;
the runner rejected unrelated environment, syntax and resource failures as
invalid controls. Its overall result was `passed: true`.

The strict close-out guard passed, including a zero count of source-less
build artifacts. The scanner and classifier were run together; all admission
records, statuses, proof kinds and headline statistics are unchanged. The
catalogue update is the new module description; scanner-only intermediate
counts are not published.

The first real detached replay reached its 900-second limit with one worker.
It reported TIMEOUT/NOT VERIFIED and did not create a result cache. After
checking 44% system memory availability, a second run was launched with two
workers and an 1800-second bound. This is a runtime allowance for this run;
the script's conservative defaults were not changed.

The second run also timed out after 1800 seconds. Both checker processes
exited, the pidfile was removed and no `.envcheck-result` was created. Its
diagnostics are preserved in `/tmp/physproof-session-912-replay-attempt-2.log`.
Read-only inspection of the pinned checker explains substantial repeated
work: each selected project module reloads its transitive imports before
replaying its own declarations. A process sample observed import reads,
not a launch deadlock. This diagnoses the workload, not a proof of eventual
success. At this stage no third speculative retry, reduced-coverage
substitute, timeout override or fabricated CLEAN verdict was used. Full
environment replay remained unresolved; ordinary compilation,
root purity guards and the focused controls passed.

The first standard deployment attempt stopped before publishing code: Atlas
reported 353 `.ilean` files older than their source files. The worktree's
fresh checkout gave unchanged sources new timestamps, whereas copied build
outputs retained old timestamps; Lake had accepted those outputs by content
hash. To satisfy the existing Atlas gate without a bypass or timestamp edit,
the 353 generated metadata files were preserved with SHA-256 hashes under
`/tmp/physproof-s912-ilean-recovery-mb7hfa8_` and removed from the build output.
A normal full wrapper build regenerated them and exited 0 (8760 jobs).
The explicit recount found zero stale and zero missing `.ilean` files; the
strict close-out guard passed again and all four tested source hashes are
unchanged. No source or gate logic was changed for this recovery.
Regeneration can also rewrite module `.olean`
and `.c` outputs. The timed-out replay attempts therefore precede this
artifact rebuild. At that point neither tree had a completed replay verdict;
the explicit follow-up below verifies the regenerated tree.

The metadata rebuild exposed an expensive pre-existing compilation step:
`GapCorrectnessStructureScanChecks.lean` completed successfully in 3588
seconds, exceeding its source's historical approximately 16-minute estimate.
A brief process sample showed execution inside `native_decide`, not a
network or lock wait. This is compiler-trusted certificate work in an
existing module, separate from the new theorem's pure-kernel guards.
Read-only inspection established a finite workload: four wide-tape checks
perform 75,741,184 tape reads, each potentially traversing prior-write
closures. The saved sample shows ARM64 IR-interpreter execution. The
interpreter documentation records why the earlier fast substitution was
removed; no substitute or proof change was made during this rebuild.

The standard deployment retry exited 0 with every gate enabled. It synced
450 Lean files and 843 session journals, then verified six live API routes,
session 912 and the 358919-byte compressed Atlas binary. The live Atlas
manifest matches the generated hash `7b5b615df0e9` (11926 nodes). An
independent direct HTTP check also confirmed that live detail node 2268
matches the complete local strong-convergence theorem record, including its
full statement, operator-norm caveat and empty admission closure. The
deployed source snapshot was `6a9af72e9`; subsequent close-out edits only
record these results. Log: `/tmp/physproof-session-912-deploy-retry.log`.

Pre-existing non-blocking coverage warnings remain visible: the narrative
gate reports coverage gaps and stale underclaims but no overclaims, and
Atlas reports 58 axioms covered by its dependency matrix without a
datum-bearing closure. Neither warning is silently converted into evidence
of empirical grounding. They do not alter the new theorem's verified guards.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/BorelGradeCalculus.lean`: theorem,
  inline examples, guards and accurate module description.
- `PhysProof.lean`: whole-import-environment purity guard.
- `scripts/envcheck.sh` and `tests/envcheck-wrapper-regression.sh`: portable
  detached launch and regression coverage.
- `.gitignore`: keep the new machine-local replay diagnostic log out of Git.
- `META/session-912-continuation/`: scoped controls and validation record.
- This continuation journal; existing historical journal content is preserved.
- `.sorry-db` and classifier reports: refreshed description and audit evidence;
  no admission or classification changes.

## Activity log highlights

The live strategy update distinguished the completed original build, the
launcher fixture checks and the still-pending proof/replay validation. The
replay repair was committed independently as `18dee3a11` with hooks enabled.
The theorem and its executed controls were committed as `c5af87e11`.

Both implementation commits were pushed to
`codex/session-replay-strong-convergence` on the SourceHut remote. Heartbeat
674, "The filter settles; the inspector is still working", was authored and
published while the second replay was pending. A direct request to the live
heartbeat API returned HTTP 200, its title and `latest_label: "674"`.
That heartbeat records the state at publication; it does not claim a
completed replay. The original checkout and its uncommitted work remain
untouched by this branch's commits.

Heartbeat 675, "The cost of checking the full specification", records the
later metadata rebuild and its expensive bounded scan check. Its expected
title and `latest_label: "675"` were independently read from the live API
with direct HTTP 200. Both heartbeat entries and their signals were
committed as `c3890f003` and pushed while compilation continued.

Heartbeat 676, "Bounded filters, converging outputs", records the verified
deployment, successful metadata rebuild and unchanged replay limitation.
The standard bundlers changed only source-mtime comments in 23 generated
paper assets; executable contents were byte-identical after those comments
were excluded. That timestamp-only noise was removed from the final diff.

## User-requested full replay follow-up — 2026-09-28

The user then explicitly requested a full Lean replay. On source commit
`c7aa7663b59d8e7a3e9d78996b7eb699889b3203`, the canonical wrapper ran with
`--force`, `ENVCHECK_WORKERS=1`, `ENVCHECK_TIMEOUT=0` and
`LEAN_NUM_THREADS=4`. The timeout override applies only to this invocation;
the wrapper's default remains unchanged. No source or build artifacts were
modified during the run.

The checker completed after approximately 28 minutes, exiting **0** and
reporting **CLEAN — 450 modules**. At `2026-09-28T22:37:26Z`, the wrapper
saved the completed verdict under artifact fingerprint
`487d1390bfc2d20067a69f66cf2be29be93a61c65563bb2da620e2e616b446c1`.
Its before/after fingerprints matched; a subsequent canonical cache lookup
confirmed the current artifacts still match. The full receipt, pinned
checker/toolchain identity and exact output are preserved in
`META/session-912-continuation/full-replay.json` and `full-replay.txt`.

All 450 source modules have matching compiled artifacts, with no missing or
orphaned modules. Stored private declarations are included. This is replay
using Lean's own kernel, not an independent kernel implementation: unsafe
and partial declarations are skipped, external dependencies supply imported
environments, and axioms remain assumptions. In particular, native-decision
computations are not rerun or promoted to pure-kernel proofs, and intentional
`sorryAx` admissions remain admitted.

**In plain language:** the inspector finished revisiting every project room
and accepted the eligible work inside. The inspection still relies on the
building's imported foundations and declared assumptions. Confidence: 94/100;
the room analogy does not represent declaration dependency order or kernel
reduction rules.
