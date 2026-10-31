# Deploy follow-ups: search index at every deploy, second Worker target, tolerant backup

Worker task `claude-deploy-index-argon-2026-10-25` (Claude Fable worker loop, unassigned investigation, worktree
`.worktrees/claude-updates-2026-10-25`, base `d57552c64` = origin/main 2026-10-25 15:27Z). Codex's axiom loop
is the integrator (session 1017 active in the canonical checkout); nothing here touches main, the lifecycle or
the live Worker directly except the two live-data refreshes recorded below, which no lifecycle step owns.

## What changes

- `scripts/deploy-dashboard.sh`
  - After the data sync and before post-deploy verification: `python3 scripts/build-search-index.py` rebuilds
    and uploads the live search index. Until now only `superend-session.sh` did this, so every module landed
    between super-sessions was unsearchable (measured 2026-10-25: 0 hits for `rectangleOp`,
    `margolus_levitin_spectral_action_bound`, `unitaryEvolution`, all served by `/api/file`). A failure is
    reported and does not flip `PROD_OK`: a stale index is not a broken site.
  - After the primary Worker upload succeeds: the same bundle and bindings are PUT to every name in
    `PHYSPROOF_EXTRA_WORKERS` (default `physproof-argon`). `physproof-argon.thisness.us` is a second Worker
    service, bound to the same KV namespace, that Gemini 4 Argon created outside this script on 2026-10-22; it
    still served bundle `55749489e301` (573,934 bytes, no feed-SVG sanitizer, site-wide WebAssembly directive)
    while the main host served the sanitized build. A failed extra upload is a warning; the primary deploy is
    unaffected. Hostname routing stays outside this script.
  - Layer 4 probes `/argon` on the primary host and the root of each updated extra Worker for the shell plus the
    DOMPurify tag (warnings, not gating).
- `scripts/build-search-index.py`: when the compact JSON exceeds the 24 MiB single-key budget (it is 25,676,307
  bytes today, 26,552 chunks, 957 Lean files), the chunks are split in order into ≤ 20 MiB parts and sent to
  `/api/search-index-shard` under one build id; a Worker without that route answers 404 and the builder stops
  with a clear message, leaving the live index unchanged. Companion Worker change: task
  `claude-search-index-shards-2026-10-25`.
- `scripts/backup-offsite.sh`: a plan listed in the manifest that no longer exists is warned about, counted and
  skipped instead of aborting the memory and docs backup (session 1016's close-out failed on exactly this:
  `secuirity-and-perfomance-audit-precious-wave.md`). The summary line names the stale-entry count.

## Review fix-forwards (adversarial review of the branch, 2026-10-25)

- The extra-Worker PUT is guarded: under the script's `set -euo pipefail`, a curl transport failure (exit
  7/28/56/92; the s902 comment documents 56/92 on this very upload from the Mac satellite) would have aborted the
  deploy after the primary Worker was live and before the KV data sync and verification; it now takes the warning
  branch like an HTTP-level failure (`|| EXTRA_RESPONSE=…curl exit $?…`, `-sS`). Proved with a stubbed curl under
  the same shell options.
- The index-rebuild log uses `mktemp` and the summary grep cannot abort the deploy; the Argon probe loop no longer
  carries a dead expansion.
- Backup: partial staleness proceeds; a manifest whose EVERY listed plan is missing still fails before any
  transfer, as `docs/DISASTER-RECOVERY.md` and `tests/test-backup-offsite.py` require, now with a message that
  names the stale count instead of calling the manifest empty.
- Builder: the single-key path goes through `encode_payload` again (its committed test is load-bearing); the 404
  hint is printed only for the shard route and every non-2xx response body is printed; `shard_chunks` has
  committed tests (`tests/search-index-upload.py`: empty, oversized single chunk, unicode, exact boundary, order
  identity, explicit route).

## Verification (in the worktree)

- `bash -n` on both shell scripts; `python3 -m py_compile` on the builder; `python3 tests/search-index-upload.py`
  (6 tests) passes.
- Backup: with a local directory as the rclone remote and a manifest naming one missing plan, `--light` exits 0
  and reports "1 stale manifest entry skipped"; the real `--light` run against `gdrive:PhysProof-Backup` then
  succeeded (memory + 3 plans + 81 docs). The local manifest `~/.claude/projects/-home-mischa-projects-PhysProof/
  backup-plans.list` had its dead entry removed (copy kept as `.bak-2026-10-25`).
- Shard splitter: `shard_chunks` keeps order and stays under the limit on a synthetic 50-chunk list.
- The deploy script changes are exercised only by the integrator's next `make deploy`; expected first run: the
  shard route is live after that deploy, the index step then uploads 2 parts and `/api/search` answers for the
  modules above, and `physproof-argon` receives the current bundle.

## Live-data refreshes performed by this seat (no repository state)

- Off-site light backup, 2026-10-25 16:1xZ, exit 0 (see above).
- Search index rebuild attempted at 16:08Z from the canonical checkout at `d57552c64`: refused by the builder's
  own 24 MiB guard (25,676,307 bytes); nothing uploaded. The live index therefore stays as last built until the
  sharded Worker route is deployed.

## Integrator requests

Land together with `claude-search-index-shards-2026-10-25`, then run the normal `make deploy`; the first run
publishes the shard route, re-uploads the index in parts and refreshes the second Worker. If
`PHYSPROOF_EXTRA_WORKERS` should be empty on some machine, set it to "" in that machine's `.env`.
