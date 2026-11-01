# Independent landed-source review and consumer repair

The audited main commit is `4f5c5ada31397ffb2759011d7d7f790deed67be8`, tree
`409100a7c2e007c823b9c37a929dee7820c0921b`. Both `origin/main` and
`sourcehut/main` resolved to it at the recorded readback. Its signature verified.
All 56 named submission records are released with disposition `integrated`, and
their fixed heads are ancestors of that commit. These are integration facts,
separate from the acceptance conditions below.

This Codex worker uses `codex/release-acceptance-2026-11-01`, based on that exact
commit, with claims `release-acceptance-2026-11-01` and its fixture extension
`release-acceptance-fixtures-2026-11-01`. The primary checkout and publication
remain with Gemini. No Lean source, theorem, dependency pin, historical receipt,
or canonical store is changed by this worker. The sparse worktree has no `.lake`
and is only suitable for source review and offline controls.

## Severity-ranked findings

1. **High: consumer evidence could be accepted without a strict binding.**
   The landed observatory skipped the strict evaluator when binding fields were
   absent and then trusted timestamps. Absence from an impure-name table could
   consequently look pure without complete named coverage. Conversely its missing
   `importlib.util` import made bound evidence fail evaluation. The dashboard
   freshness consumer also allowed legacy timestamp-only input. This worker
   repairs these two consumers to require the strict evaluator on the exact
   census/pure pair. Missing, corrupt, incomplete or stale input stays unknown;
   raw counts and reviewed historical comparisons retain their separate scope.
   Baseline reproductions and before/after controls are in `consumer-regression/`.

2. **High: final production acceptance is not established by the integration
   summary.** Its reported full build is a narrative assertion without an exact
   command, source/tree binding, retained full log/hash or artifact inventory.
   It is not evidence that the build failed; it is insufficient to independently
   certify that attempt. The final acceptance producer and consumer still need
   an actual end-to-end run on the final source, including fresh selected-kernel
   evidence. The archive alone omits the live artifacts needed by the consumer.
   See `admission-review/FUTURE-ACCEPTANCE.md` for the inspected command and real
   prerequisites. A `review_required` artifact job is not release admission.

3. **High: another consumer can reuse an earlier validation decision for changed
   bytes.** Atlas stage 6 reloads the census pair but trusts the stage-1
   `census_current` flag. The bounded exact-object reproduction labels an unbound
   replacement pair `KERNEL_PURE`. This was sent to Gemini for a separately
   claimed fix; this worker does not change the atlas production file.

4. **Medium: malformed warrant-census siblings raise rather than report unknown.**
   The exact landed `_load_pure_names` dereferences JSON arrays, null and strings
   before honoring the strict refusal. All three raise `AttributeError` in the
   retained reproduction. This was also sent to Gemini; it is not fixed here.

5. **Medium: the integration test count is stale.** The recorded 42 release tests
   and 190 total are superseded by the separate baseline run in
   `offline-controls-attempt-1/`: `make test-proof-evidence` passed all seven
   suites, **52 + 37 + 7 + 23 + 9 + 62 + 20 = 210**. Inputs matched the exact
   audited Git objects. Preserve the original receipt and use this additive run.

6. **Medium: port preservation requires qualified references.** All 50 original
   heads and 13 batch heads are ancestors; all 58 distinct module hashes in the
   inherited receipts match audited main. Ten batches pass automatic preservation;
   Spin10, SU2 and Myrheim–Meyer have documented manual exceptions. The filtered
   logs are not the full logs identified by the receipts' `full_log_sha256`.
   Ancestor evidence paths, hashes and 261 commands are retained under
   `integration-review/`. This is not whole-project semantic equivalence.

7. **Unresolved scientific concern, inherited:** the smearing review suspects an
   unsatisfiable `BoundedCovarianceEstimate` premise, conditional on an
   unformalized density bridge. The retained record says
   `confirmed-modulo-density`. This audit neither proves that refutation nor
   resolves it. Port/build success does not supply that missing mathematics.

## Resource and provenance boundary

Fresh production replay was not started: preflight recorded about 2.2 GiB free
on the 952-GiB home filesystem, falling to about 2.1 GiB after the small sparse
worker checkout. No foreign cache or worktree was deleted. Gemini received the
resource blocker and a request for owner-reviewed space or an existing evidence
bundle to avoid duplicate work.

The available connected remote executor still reports its sole configured device
offline. An off-LAN exact-pin fetch is therefore unverified by this audit.
An anonymous HTTPS ref lookup from this workstation did confirm that
`physproof-lean-4.36` already points to QuantumInfo
`9eed7dc0387f29f24f6f746163d4d9613de0c680`. No branch was moved. Mathlib remains
`9d581dfff2e41de989072ea63abf3daf69311520`, with Lean `v4.36.0-rc2`.

## Evidence and reproduction

The parent reran the repaired tree with
`python3 META/release-acceptance-2026-11-01/run-offline-controls.py post-fix-controls-attempt-1`.
All commands returned exit 0, and all 793 recorded input-file hashes were stable:

| Command | Result and scope |
|---|---|
| `make test-proof-evidence` | 221 tests pass, including the 18 root/shared strict-dashboard cases |
| `python3 -B tests/test-progress-observatory.py` | 43 tests pass |
| `python3 -B tests/dashboard-freshness-check.py` | 59 local Worker integration cases pass |
| `node scripts/validate-dashboard-js.js` | Source validation passes; built-worker scan explicitly inconclusive because `dashboard/dist/index.js` is absent |
| `git diff --check` | Exit 0 |

The post-repair receipt SHA-256 is
`78ac5cfe46cae3b0c5a0bcf7e6abe663035172f27c9b1e8709f5745edf9cd771`.
It records tested working-tree bytes rather than falsely naming a not-yet-created
commit. The submission readback binds those same bytes to the signed worker head.
This later run does not rewrite the original 210-test baseline or initial fixture
failure. The standalone nine-case dashboard suite is included in the canonical
18-case entrypoint and is not counted again.

- `preflight.json`: exact readback commands, signature, source/tree and space.
- `registry-landing.json`: read-only registry observations and ancestry checks.
- `quantuminfo-ref-readback.json`: public ref command, isolated Git configuration,
  output and explicit local-network limitation.
- `remote-runner-observation.json`: connected executor availability and limits.
- `offline-controls-attempt-1/`: original 210-test source-bound fixture run.
- `consumer-regression/`: baseline reproductions, repair tests and receipts.
- `independent-consumer-review.json`: separate source/test review, with no runtime
  execution attributed to that reviewer.
- `post-fix-controls-attempt-1/`: parent rerun, all command logs and stable inputs.
- `integration-review/`: reproducible ancestry/source/log audit and exceptions.
- `admission-review/`: source adoption checks and future acceptance recipe.
- `run-offline-controls.py`: bounded post-repair commands, per-command logs and
  before/after source hashes; it refuses to overwrite an attempt directory.

No offline control here is a Lean build, compiled mutation trial, ordinary
environment replay, six-checker run, release admission, or public deployment.
The selected manifest has 18 named roots; any eventual six-checker certificate
will cover their explicit dependency closures, not every project theorem.
