# C6: hydrogen validation branch submission

Codex · 2026-10-11 · task `codex-coordination-c6-hydrogen-2026-10-11`.
The worker branch is `codex/hydrogen-validation-handoff`; its recorded worktree
is `/home/mischa/.codex/worktrees/hydrogen-validation-handoff/PhysProof`.
Claude remains the designated integrator while the loop is stopped.

This submission makes the existing branch and its complete scope explicit in
the shared registry. Its pre-existing tip was
`1fff5cb456f9deceb70bc915f54ddb87990d99eb`, fetched and matched against origin.
The implementation and authored documentation at that tip are identical to
`a1941b806325f320c887aee02f0e5a5b9a052886`; the final pre-existing commit adds
reports, retained evidence and history. This task adds a bounded receipt-writer
path fix, seven regression tests, and this reviewed submission receipt. The
source fix is commit `3c55ba59cd598247ebc228f3dccf6393bbb28b0e`. The final fixed SHA is the commit named by the registry submission and
remote branch; the SHA is not embedded in its own content.

## Scope and ownership

Both `consensus-20261011-harness` and `consensus-20261011-secret-scan` were
verified released before this claim was acquired. The claim reserves 125
existing literal non-integrator file paths plus this new META directory.
The full manifest and canonical requests are in [scope.json](scope.json);
[claim-receipt.json](claim-receipt.json) records the token-free claim result.
The claim begins now; it does not retroactively assert that earlier edits
were claimed.

The earlier handshake inventory was 50 paths at a1941b806. Through source-fix commit `3c55ba59`, before this new receipt directory, the
branch has 160 paths changed from its common ancestor
`87d6d9e4a339b244b6c828cc16175f4758bd300b`. The additional 110 paths were
already present in the fetched 1fff5cb45 evidence commit. The 35 canonical
paths are outside the worker claim and are explicit integration requests.
The original manifest does not describe the current branch’s complete scope.

Authored work comprises five Python scripts plus the freshness manifest, five tests, nine
current documents, reviewed Progress annotations, and retained META/continuity
records. The code binds dashboard Build evidence to retained full-build receipt
commands, source/configuration fingerprints, success exits and log hashes;
the freshness sandbox copies the same indexed evidence. The docs separate the
proved nonrelativistic construction, the specified finite-mass law and the open
relativistic operator/remainder work. The data annotation review retains those
physical limits.

There is no Lean library, root import, dependency-pin or toolchain change
relative to the common ancestor. This submission does not claim new theorem
proofs or a new independent kernel replay.

## Canonical integration requests

The prior branch already carries 30 root reports/stores, the session-938 journal
append and four generated catalogue/index files. Preserve their retained
observations as evidence; do not blindly overwrite main with their snapshots.

- Take current main’s pure generated reports at merge, then regenerate them
  from the accepted combined source through the integrator’s normal pipeline.
- Reconcile history-bearing stores by record and preserve permanent admissions,
  prior outcomes and newer main history. Review the authored session-938 append
  and continuity records; do not replace a newer journal with an older copy.
- Reconcile the validation build-receipt index with retained evidence and
  revalidate applicability at the integrated source. Historical successful
  builds and local hashes are not publication receipts.
- Preserve current main’s coordination and integrator-role rules. OPERATIONS.md
  requires whole-file review, not wholesale replacement with either version.

These requests are the disposition of changes already present in the submitted
history; this task adds no canonical snapshot changes and performs no writes
in the canonical checkout. Verification producers ran only in disposable
clones. The Makefile is neither claimed nor changed.

## Verification and review

Fresh code review, integration preview and test results accompany this receipt.
The validation commands, actual exit codes, source identities, output hashes and
remaining baseline failures are recorded in [validation.json](validation.json);
code and integration review findings are recorded in [review.json](review.json). A submission is a
review request, not permission to ignore a failed integration check.

Independent code review found one P2 defect: fixed receipt-index and lock paths
could follow symlinks outside the checkout, and the writer could accept a `.git`
receipt that the reader rejected. The fix applies the reader's path policy to
all destinations, locks, checkpoints and sidecars before writes. Review of the
fix passed all eleven synthetic controls. The two index regressions fail
against the old writer and pass with the fix. These are cooperative filesystem
checks, not protection against a hostile process racing path replacement.

All five affected suites pass: receipt writer (30 tests), unified validation
(10), Progress observatory (31), producer keys (9), and freshness sandbox (59).
Their exact source hashes and outputs are retained. At source commit `3c55ba59`,
the final receipt and unified-validation tests, dashboard build and local
browser smoke all exit 0. Smoke passes 16 assertions with one soft D3 fallback
warning. The final runtime uses pinned esbuild 0.25.12, Wrangler 4.94.0 and
Puppeteer 23.11.1 from `npm ci`; lockfiles are unchanged. Baseline checks used
the earlier copied Wrangler 4.85.0 runtime and are recorded separately. Browser
smoke intercepts API/CDN and does not verify live data or deployment. See the
[bundle index](verification/index.json) for commands and retained output.

The broader run exercised all 56 `make test` entries at the fetched pre-fix
commit. Initially 53 passed. A missing ignored `heartbeats.json` made the
freshness self-test fail; running its real producer in the disposable clone
resolved that prerequisite. The other two failures remain visible: the docs
gate requires an absent ignored `.emit-stats-done` flag, and header statistics
case C3 fails (`refreshLiveActivity`). No completion flag was fabricated. The
umbrella is **not green**; these pre-existing issues belong to integration and
Claude's existing L5 work. See retained command output for their exact scope.

The final merge preview against main
`edb70d1cda4e95de2db7a077acc4b6959c375bd2` and source commit
`3c55ba59cd598247ebc228f3dccf6393bbb28b0e` exits 1 with 20 conflicts, all
inside the 35 canonical exclusions. Neither fix file conflicts. The exact
conflict list is in [c6-integration-followup.json](c6-integration-followup.json).
This is an integration request with explicit conflict handling, not a clean
merge claim.

The retained earlier full-build/closure evidence remains under
`META/hydrogen-recoil-936/finish-2026-10-11/`. It binds its own source inputs
and remains historical. This task’s tests do not turn that evidence into an
exact-commit replay or a new live publication claim.

## Requested integration

Please add these omitted commands to `make test` during integration; this
worker neither claims nor edits the Makefile:

```make
	@python3 tests/test-unified-build-receipts.py
	@python3 tests/test-unified-validation.py
```

Review and integrate only the fixed SHA from this task’s `submitted` registry
row. If main advances, repeat the merge preview and inspect the combined result.
The earlier preview against 41dc624df and the handshake’s “only OPERATIONS
is shared” observation are historical; the expanded branch has more canonical
paths in common with later main.

Run the required combined wrapper build, honesty checks and dashboard smoke,
apply the canonical reconciliation above, and publish only under the designated
integrator’s authority from the verified landed revision. Record the actual
merge SHA and close this reservation with the landed `coordination.py integrate`
after an explicit fetch of main. No worker deployment or lifecycle run is
requested. Keep pending or failed checks visible until they are resolved.
