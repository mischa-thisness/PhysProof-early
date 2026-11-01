# Honesty evidence implementation and review

Codex implemented the requested census, declaration-review, compiled-control and
release-admission improvements in the claimed isolated task
`honesty-evidence-2026-10-31`, branch `codex/honesty-evidence-2026-10-31`, based on
`8662eb646037bcf304b973d225dbe65f7fb7b19a`. Production Lean sources, dependency
pins, permanent admissions and the canonical checkout are unchanged by this task.

The November 1 six-lens followup addresses reproduced defects in the submitted
implementation and supplies tested owner patches for integration. See
[six-lens-followup/README.md](six-lens-followup/README.md) for current results,
all 42 reported-finding dispositions, and remaining consumer adoption.
This is **not** final combined-candidate kernel acceptance, canonical integration
or publication. The final source includes other submitted work and needs its
own exact-commit evidence. Mischa assigned the unfinished integration lanes to
Gemini on November 1.

## Changes

- Census validity binds actual source, dependency, toolchain and proof-artifact
  bytes, the exact source module inventory, all compiled declarations, and both
  census siblings. Missing, changed, incomplete or inconsistent evidence is
  unverified. Git index flags cannot substitute for source-to-HEAD byte equality.
- Classifier diagnostics remain available, while confirmed display counts become
  null when incomplete. Module-qualified ambiguous or missing declarations remain
  unknown. A census-qualified work count still is not an external-kernel or
  scientific certificate.
- `ExportProofDeclarations.lean` and `proof-declaration-audit.py` record kernel
  expression DAGs, complete private/generated coverage, statement changes,
  changed-definition influence and explicit companion obligations. Structural
  changes require review; hashes alone do not establish logical equivalence.
- The compiled control tier exercises the actual purity guard with hidden sorry,
  helper-hidden custom axioms and native evaluation, plus positive and semantic
  controls. Valid conditional implications remain valid and honestly scoped.
- `validate-proof-release.py` admits only internally consistent evidence for a
  clean exact source. It parses the actual selected export, checks deterministic
  checker/rebuild/export argv, binds theorem types and the relevant project
  definition cone, recomputes contracts, and requires an explicit evidence review.
  `selected` and `release` have distinct obligations. It runs no new kernels.

Detailed interfaces and trust limits are in `docs/PROOF-EVIDENCE.md`,
`INTEGRATION.md`, and the three lane READMEs in `census/`, `declarations/` and
`release/`.

## Original development checks through f18d0011 (historical instruments)

| Check | Observed result | Limit |
|---|---|---|
| Census/cache/consumer tests | 67 controls pass | Synthetic compiler artifacts; actual content and Git manipulation |
| Declaration audit and compiled-runner tests | 18 + 4 controls pass | No scientific approval inferred |
| Release admission tests | 49 controls pass | Synthetic full evidence with actual parsers; not authenticated execution |
| Existing fast scanner corpus | All 10 detector groups pass | Source-pattern checks remain heuristics |
| Actual compiled fixture tier | 9 fixture builds and 5 semantic controls pass | Isolated fixtures; no production proof certificate |
| PhysProof root wrapper build | 20,407 jobs, exit 0 | Incremental private cache, not a cold rebuild |
| Full declaration export | 62,475 declarations in all 1,061 modules | Stable inspected artifacts; initial baseline remains review-required |
| Historical kernel-export cross-check | Four root types and 28 project-cone declarations matched | Earlier export; all five original input hashes now preserved in the neutral local archive listed by `six-lens-followup/hygiene/historical-selected-export-retention.json`; no kernel rerun |
| Expanded portfolio contract audit | 18 roots, zero violations or unknown reasons | Scope review of the recorded worker snapshot; no new six-checker acceptance |

The original Python/CLI suites totaled **138 controls**. The following records
retain commands, exits and log hashes; most also bind their instruments. The
old `declarations/verified-controls-receipt.json` did not bind its three Python
test/scanner source files, so it must not be cited as doing so. The November 1
combined followup receipt binds the current instruments and test files.
Historical records:

- `census/validation-final.json`
- `declarations/verified-controls-receipt.json`
- `declarations/compiled-verified/receipt.json`
- `declarations/full-production-attempt-1/build.command.json`
- `declarations/full-production-attempt-1/export.command.json`
- `release/python-controls-final-2-receipt.json`
- `release/retained-export-control-3.json`
- `portfolio-18-audit/command.json`

Do not collapse attempts. Census attempt 1 rejected an unused tooling dependency;
attempt 2 exposed a generated Lean query syntax error; both are retained.
Attempt 3 measured a stable complete census but correctly remained unverified
because all checked-out sources were newer than their copied ileans. It also
predated the final HEAD-byte helper. B's later build changed artifact identities.
None of these records is relabeled as a current release census. No timestamps
were modified to manufacture freshness.

The additive `six-lens-followup/evidence-index.json` identifies one exact receipt
per current or explicitly historical claim and its SHA-256. Earlier receipts
retain their attempt-specific verdicts; a filename containing `final` gives no
current authority.

The first parent readback selected an older receipt whose directory name contained
`final`; its runner hash correctly failed. The failed readback and its script are
retained as `parent-review-attempt-1.*`. The corrected readback uses the final
hash-identified `compiled-verified` receipt documented by its producer. No old
receipt or test result was rewritten.

One generated helper in the historical kernel export differed only in binder
presentation. Pinned LeanExport interns expressions using Lean's equality that
ignores binder annotations. The admission bridge permits that precise equality
only for nonselected proof helpers, preserving both raw hashes. Selected roots,
logical constructors, constant names, universes and data interfaces are not
waived. `release/pole-proof-type-diagnostic.json` records the case.

Independent review also found that an early validator draft accepted inconsistent
command records despite valid hashes. That defect is fixed: substituted executables,
exports, scope and theorem names now fail. The original failing controls and
resolution are in `census/release-validator-review/`.

## Eighteen explicit claim contracts

`verification/proof-contracts.json` contains the original four contracts and the
fourteen additions in Gemini's exact manifest at signed remote commit
`474eab92ac3d4ba4454145e6c103da668c7b219d` (manifest SHA-256
`4d06cb8c49c62848a205f164ac807deb4f7aee53d6f8bccc60ec082fe103e279`). The matching
manifest is a companion submission, not changed in this Codex task. Consequently
this worker branch alone is not the final matching release profile.

Independent source reviews are in `wilson-contract-review.json`,
`declarations/e8-contract-review.json` and `census/portfolio-contract-review.json`.
The expanded report uses the retained complete worker snapshot without another
build. `contract-scope-review.json` records the exact reviewed type and definition
hashes; it deliberately is not a `proof-release-review` execution attestation.

The contracts expressly limit finite-lattice Wilson results, the constructed E8
carriers, proper-orthochronous Poincare invariance and the specified cube-density
limit. The information-bridge exponential is constructor evaluation with a supplied
positive parameter, not a physical mass-gap theorem. `it_from_bit` establishes a
finite-list gap detector's correctness with sufficient fuel, not a general physical
ontology. The elementary exponential-positivity root is labeled a sanity check.
No whole-QuantumInfo-library certificate, continuum Yang-Mills gap or empirical
validation is inferred from this selection.

## Coordinated work and remaining integration

Gemini submitted the 18-root manifest, replay corrections, read-only fingerprint
API and a heavy-job guard under its existing claims at `474eab92…`. Code review
reproduced a P1 in that guard: timeout releases the lock while descendants can
survive. `gemini-review/timeout-descendant-control.json` records a bounded private
lock/process fixture, not a production job. A repair and child-lifetime regression
were requested from Gemini before adopting the guard. This issue does not alter
the Codex proof-tool implementation or its completed checks.

Gemini's signed correction `b5e8f4e233acba2e375b6e40d98f6714d1e9d1d9`
passed all five owner controls and independent timeout/session-escape controls.
Independent review then exposed a distinct exit-status race: generic child
reaping can consume a direct child's failure status before `Popen.poll`, which
then reports zero. A real-child deterministic interleaving lost exit 37. The
bounded review and another requested correction are retained in
`gemini-review/fixed-b5e8/`. Submission and positive timeout controls therefore
do not yet constitute acceptance of the guard.

Claude's active dashboard owner has the null/unknown display and shared census API
contract. The named integrator has the standalone admission interface. Actual
consumer/CI/publication wiring, a final immutable combined SHA, current census,
fresh named six-checker acceptance, ordinary replay, public-only clone provenance
and public readback remain separate required integration work.

A concrete owner-reviewable wiring patch is retained as
`release/integration-wiring.patch`, prepared against exact main
`6e341a1436d059a9c86ec545f910422becbad5ae`. Its extracted-fixture checks cover
patch application, Python/YAML/shell syntax, all six offline test routes and 12
routing cases, including incomplete evidence and the explicit exit-3 review
boundary. It proposes changes to the existing Makefile, checkout verifier and
SourceHut job. Those owner files were not edited in this worker. Publication
admission and artifact transport remain the named integrator's actions; this
patch neither creates an approval nor starts another lifecycle.

Remote main advanced to signed `6e341a1436d059a9c86ec545f910422becbad5ae` during
this worker task. The sanitized mailbox submission is an ancestor and its claim
is now recorded integrated. The old integration branch is not an ancestor. Our
worker evidence does not certify the later main or another Claude thread's newly
announced proof-port work. No old submitted claims were released by this task.

An actual off-LAN QuantumInfo fetch still needs an available authorized external
runner. The connected remote device was offline; a local anonymous HTTPS fetch
is not independent off-LAN evidence. No dependency pin was moved and no external
execution was fabricated.

## Large evidence retention

Original large logs, census inventories, the full raw declaration export and its
structural snapshot remain in this worktree. They are also preserved byte-for-byte
in the local `large-development-evidence.tar.gz`, with its contents, original
hashes and archive hash in `large-development-evidence.json`. This archive is
locally retained under the repository's archive-ignore policy; it is not a
published Git artifact or proof of public transport. Small receipts, source,
controls and review records are in the worker submission.

An integrator on this shared host can use the original paths or extract the archive
into an empty evidence directory. Independent release CI should retain its own
fresh evidence bundle rather than reuse these development records. The sealed
earlier RC2 audit was not modified.

## Supplemental minimal runner patch

After submission `3948091ab23d92c6d33cce3e7c3efbfefcbae8da`, Codex prepared
`gemini-review/proposed-b5e8-fix/heavy-job-guard.patch` against exact Gemini
`b5e8f4e233acba2e375b6e40d98f6714d1e9d1d9`. This is an owner-reviewable
artifact, not an edit to Gemini's checkout or the production guard. It preserves
Popen ownership of the direct child's wait status and adds one regression.
The old helper with proc supplied fails the actual exit-37 interleaving; the
patched helper and all six owner tests pass. Independent status, descendant
cleanup/no-overlap and applied-source whitespace controls also pass.

Independent source review found no new material exit-status bug. Adopted zombies
remain until the leader exits; the previous five-second residual cleanup and
discovery limitations remain. Root readback binds the patch, exact base and
retained results in the supplemental parent-review.json. Core implementation,
production theorem files, dependency pins and earlier receipts are unchanged.
At that submission, this proposal still needed owner adoption and a fixed signed submission.

Preserve this evidence directory. To replay its helper, copy only the original/
and patched/ source fixtures, heavy-job-guard.patch, and run-review-controls.py
into a new empty attempt directory and execute the copied script there. Do not
rerun it over the retained reports.

## Reviewed Gemini correction

Gemini subsequently submitted its independent correction at signed remote
`eec1b41d584939991471d2bfcc40d119d7af1134`, parent `b5e8f4e2`. The bounded
review in `gemini-review/fixed-eec1/` recommends acceptance for tested cooperative
Linux coordination with healthy local metadata. All seven owner tests and
independent exit-status, timeout, descendant/no-overlap, and known PID/PGID
residual exclusion controls pass. The exact signature, origin readback, both
registry submissions, source blobs and retained artifact hashes were checked.
The 18-root manifest and ordinary-replay wrapper are unchanged by this fix.

This owner fix supersedes the need to adopt our earlier proposed patch; preserve
that proposal and its failure/repair evidence without applying it over eec1.
A separate source review records a nonblocking hardening issue: unreadable or
malformed holder metadata is treated as empty, and holder writes can fail
silently. Residual exclusion is therefore qualified by successful persistence
and discovery, not a universal process-containment claim. No fresh Lean or
six-checker acceptance, canonical integration or publication occurred here.

Claude's active release-lane claim was verified; that existing integrator is
reviewing the core and coordinating the separately owned dashboard/Makefile
work before assembling a frozen candidate. Copied-cache census uncertainty
remains explicit. The final candidate needs its own complete acceptance, and
off-LAN fetching remains unverified without an available external runner.
