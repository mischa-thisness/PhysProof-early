# Six-lens review followup — November 1, 2026

Codex reproduced and repaired the findings within task
`honesty-evidence-2026-10-31`, continuing from signed submission
`f18d00115603592a5d23ff82bf362d40da826ff4`. Mischa had authorized execution of
the honesty/validation improvements and assigned Gemini the unfinished Claude
integration lanes. Gemini's mailbox handoff identified the retained Claude
review; that peer message supplied evidence, not additional authorization.
Its review JSON SHA-256 is
`d0a92fab9c481fbca7f4c7ca20443fb2500529f920031a327d8da34157f62fe3`.

All 42 reported findings have an individual disposition in
`finding-dispositions.json`. Several report the same underlying defect through
different consumers. This is a worker followup with tested owner proposals;
consumer adoption, final-candidate acceptance and publication are still separate.
No production Lean declaration, statement, admission, guard or dependency pin
was edited by this followup.

## Repairs and measured limits

- Raw proof-form arithmetic is preserved independently of census validity.
  On the retained actual catalogue, the erroneous 638/491 headline/genuine
  values return to the original 650/565 and unchanged bucket breakdown.
  This corpus control deliberately supplied a current-status fixture to test
  arithmetic/resolution; it is not a new freshness or compiler receipt.
  Nullable evidence-qualified counts remain separate. Seven namespace
  collisions now resolve through content-bound compiler declaration ranges.
  Five obsolete synthetic-instance records remain unknown, with exact entries
  listed in `lane-a/real-corpus-results.json`; an integrator must reconcile their
  identity, rather than infer a proof from a nearby line or change the count.
- Census content identity excludes only root/HEAD/tree/location diagnostics.
  It still binds actual sources, pins, dependency revisions and bytes,
  artifacts, toolchain and instruments. The tracked census holds a digest;
  its gitignored pure sibling holds the full path-free inventory. Exact copies
  and metadata-only commits can reuse an observation, never manufacture
  source-to-artifact provenance. Stale/missing ileans remain a refusal.
- Release admission requires a committed regular manifest, disjoint bundle
  and checkout, and both declaration command records/logs bound through the
  reviewed snapshot. The reader uses an explicit verified toolchain and minimal
  subprocess environment; hostile BASH_ENV/PATH/ELAN settings no longer execute.
  Exact commit/tree and selected private-rebuild requirements remain strict.
- Missing export coverage, private definition influence, missing required roots,
  changed dependency sources and incomplete compiled-control verdicts now have
  regression tests that reject the corresponding seeded faulty implementations.
- Earlier attempt receipts remain immutable. `evidence-index.json` names exact
  receipt hashes and separates current instruments from historical executions.
  The five inputs to the old selected-export parser cross-check are retained
  in a neutral local archive with matching original hashes. No new kernel run
  is inferred from that retention. The old Python control receipt's missing
  source bindings are disclosed; the new combined run binds all tested files.

## Validation

The combined current-source run passed **190 Python tests** and **10 existing
source-detector groups**, with source/test hashes unchanged during execution:
`combined-controls-attempt-1/receipt.json`, SHA-256
`de447d1b1aee25475e028028a73dbf8c19db91dc6d472d5ce5fe065e4bdd3841`.
Lane A additionally killed 16 seeded mutations; Lane B reproduced seven mutants
surviving the old suites and rejected them with the new tests. Lane C retained
the four before/after validator attacks and an actual-wrapper API fixture.
These are controls of the instruments, not production theorem acceptance.

The owner proposals passed **20 wiring tests** and **11 root secret-policy
tests** after strict patch application to an extracted `6e341a143` fixture.
The actual CI shell retained review-required evidence and its original exit 3,
while failed or malformed generation remained failed. An actual nested Make
failure remained nonzero despite injected ignore-errors flags; an injected
Makefile did not execute. These controls do not govern a caller's outer Make or
provide a hermetic operating-system environment.

Commands and exact logs are recorded in the referenced lane receipts and
`owner-controls-attempt-1/receipt.json`. The owner controls can be repeated with:

```sh
python3 -B META/honesty-evidence-2026-10-31/six-lens-followup/check-owner-proposals.py \
  --output META/honesty-evidence-2026-10-31/six-lens-followup/NEW-owner-controls
```

No full production build, fresh production census/declaration export, ordinary
replay, six-checker run or production release admission was performed here.
The nine historical compiled Lean fixture builds predate the changed runner;
the final candidate pipeline must execute its current compiled tier.

## Owner proposals and immutable application

Gemini retains ownership of integration, dashboard consumers and publication.
The following patches are proposals tested against exact base
`6e341a1436d059a9c86ec545f910422becbad5ae`; actual owner files were not edited.

| Proposal | SHA-256 | Owner paths |
|---|---|---|
| `wiring/owner-wiring.patch` | `0f15afb1888ef20124dc0b1811b041987af072c90877a6169e863d586e4c263d` | verify-checkout, Makefile, CI, routing test, reproducibility docs |
| `hygiene/owner-gitleaks.patch` | `9485e6aee21b56a19f23ff64c3053ac4376e1c7136059b835468472c57be2a93` | root gitleaks policy and its tests |

The wiring runs one census and one forced ordinary replay before downstream
classification/integrity. It invokes offline tests directly, preserves the raw
declaration exit 3, and strips inherited nested Make controls. CI succeeds only
to upload a complete, explicitly review-required bundle with
`publication_admitted=false`; it never manufactures semantic approval.
Raw exports remain archived for admission; rebuild and fixture caches are omitted.

The root-policy proposal preserves default and both custom secret rules. Its
exception is limited to the exact public source-hash line in three historical
reports. Changed hashes, other paths, altered lines and real-format credential
fixtures still fail. This is an explicit root-policy adoption proposal; a
submitter's alternate GITLEAKS_CONFIG is not an integration acceptance decision.

Use the full signed commit from the final submission message, verify it, and
extract immutable blobs. Set the task-specific variables to the actual accepted
40-character SHA and a new directory outside the integration checkout:

```sh
git verify-commit "$proof_fix_commit"
mkdir "$proof_patch_dir"
git show "$proof_fix_commit:META/honesty-evidence-2026-10-31/six-lens-followup/wiring/owner-wiring.patch" > "$proof_patch_dir/owner-wiring.patch"
git show "$proof_fix_commit:META/honesty-evidence-2026-10-31/six-lens-followup/hygiene/owner-gitleaks.patch" > "$proof_patch_dir/owner-gitleaks.patch"
printf '0f15afb1888ef20124dc0b1811b041987af072c90877a6169e863d586e4c263d  %s\n' "$proof_patch_dir/owner-wiring.patch" | sha256sum -c -
printf '9485e6aee21b56a19f23ff64c3053ac4376e1c7136059b835468472c57be2a93  %s\n' "$proof_patch_dir/owner-gitleaks.patch" | sha256sum -c -
git apply --check --whitespace=error-all "$proof_patch_dir/owner-wiring.patch"
git apply --check --whitespace=error-all "$proof_patch_dir/owner-gitleaks.patch"
```

After owner review, apply the checked patches only in the claimed integration
worktree and run their tests there. If another branch changed those files,
reconcile explicitly and retest the resulting files; do not force the patch or
treat the extracted-base tests as validation of a different merged result.
Do not apply the superseded `release/integration-wiring.patch` by mutable path.

## Remaining integration obligations

Gemini confirmed ownership of findings #6/#10/#11 consumer migration and
#35/#38 release/root-policy adoption. Its exact accepted dependency
`eec1b41d584939991471d2bfcc40d119d7af1134` supplies the required envcheck API and
18-name selected manifest. The real wrapper's fingerprint path was tested under
hostile ambient variables; the old wrapper was rejected. This is fixture-level
integration evidence, not a current project replay.

Consumers must carry raw-versus-qualified labels and nullable status, use strict
`census_status`, and disclose that v2 includes private/generated constants.
A sandbox lacking proof artifacts cannot establish current compiled evidence
merely because root paths are now portable. Reconcile the five historical
instance identities without guessing, or retain their unknown status.

Freeze one combined signed candidate after owner changes, then obtain its actual
source-bound full build, declaration/census/replay bundle, fresh selected six-
checker acceptance and execution-bound review. Consume that real bundle through
`validate-proof-release.py --claim release`; the complete producer-to-consumer
production acceptance is still outstanding. All 18 scope reviews already exist;
rebind them and review actual deltas, rather than inventing a new unreviewed
scope. No result certifies every project theorem or physical interpretation.
Public-only clone evidence and a genuine off-LAN QuantumInfo fetch remain
distinct. The original off-LAN uncertainty has not been resolved by these tests.
