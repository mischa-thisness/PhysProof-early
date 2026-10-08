# Implementation log: publish area (s920 header freshness)

Agent: publish. Design: `DESIGN.md` §2.2 R12, §2.3 P1-P8, §2.4 L1, L3-L8, §2.7.
Orchestrator decisions applied: autosync default-on (guarded), W1 CAS only when
`expected_git_hash` is sent, P2 pusher-side with `ALLOW_REVISION_REGRESS=1`, P7
exit mapping 1 -> fail / 2,3 -> loud, GATED items not implemented.

Entries are appended per item as they land (design ref, files, validation output).


## Run 2 (resumed after the usage-limit stop), started 2026-10-07T03:19Z

- Finding at start: the partial run-1 edits were LIVE. The orchestrator's
  commit 64d2113ec (20:11:59 local) fired `.githooks/post-commit` ->
  `scripts/dashboard-autosync.sh`, which ran the partial
  `scripts/push-dashboard.sh` and POSTed the live dashboard at
  2026-10-07T02:16:50.730Z (HTTP 200; record `.dashboard-last-sync.json`
  nonce 0a004d3a..., log `.dashboard-autosync.log`). The check after the
  push did not run because `scripts/check-dashboard-freshness.py` was
  missing at that time.
- Safety action: created `.dashboard-autosync.disabled` (gitignored; the
  autosync's own opt-out) so another commit cannot publish a half-reworked
  script. It is removed at the end of this run. **If it is still present,
  this run was interrupted and autosync is paused on purpose.**

### P1 publish lock (DESIGN §2.3 P1) — reviewed, one fix
- Files: scripts/push-dashboard.sh.
- Run-1 edit kept: `exec 9>.dashboard-publish.lock`, `flock -n` then
  `flock -w ${PUBLISH_LOCK_WAIT:-900}`, exit 75 on timeout, after the URL
  checks (configuration skips still exit before any lock or build).
- Fix: run 1 left fd 9 inherited by every child, so a daemon started under
  the refresh helper or lake-build would hold the publish lock forever (and
  make autosync see it as busy). Now `9>&-` on lake-build.sh, the refresh
  helper, the payload builder, bridge-journals, the journal push and the
  checker (fetch/curl already had it).
- Validation: `bash -n scripts/push-dashboard.sh` -> SYNTAX_OK. The
  behaviour is tested below (lock tests).

### P2 ordering guard (DESIGN §2.3 P2; orchestrator: pusher-side, ALLOW_REVISION_REGRESS=1) — DONE
- Files: scripts/push-dashboard.sh (`# BEGIN/END revision-guard` block; a
  pre-check before the refresh so a refused push costs nothing, and the
  authoritative check right before the POST; `expected_git_hash=$LIVE` is
  injected into the payload when the live history is non-empty; HTTP 409
  from the worker's W1 CAS is reported as "live revision changed between
  the check and the POST").
- Run-1 edit reviewed and kept unchanged.
- Validation: scratchpad `publish-tools/test-p2-guard.sh`, run under
  `bwrap --ro-bind <real tree> --unshare-net` (no network possible). It
  sources the exact shipped block and uses a throwaway git repo:
  equal full/short, ancestor full/short -> rc 0; diverged, behind,
  unrelated history, unknown everywhere, unknown-until-fetch (learned from a
  local bare "sourcehut") -> rc 1 with the reason printed; empty history and
  non-commit live value -> rc 0 with a warning; ALLOW_REVISION_REGRESS=1 ->
  rc 0 OVERRIDDEN; =0 -> still rc 1. read_live_revision with a curl shim:
  newest row wins, empty list, HTTP 500, not JSON, not a list, HTTP 000.
  Result: "P2 guard: 21 passed, 0 failed".
- Mutation control: the ancestry test replaced by `true` -> "16 passed,
  5 failed" (diverged, behind, unrelated, fetch->behind, override=0), so
  the harness is load-bearing.

### P8 payload-only mode (DESIGN §2.3 P8) — DONE
- Files: scripts/push-dashboard.sh. `DASHBOARD_PAYLOAD_OUT=<path>` skips the
  credential checks, the ordering pre-check and the Lean build, runs the
  refresh helper and the payload builder, writes the payload (umask 077,
  tmp + mv), prints its size, exits 0 before the size gate, guard and POST.
- Sandbox: /tmp is tmpfs, so a reflink copy is impossible; scratchpad
  `publish-tools/make-sandbox.sh 1` = rsync byte copy (no hardlinks;
  excludes .git/.lake/.venv/.work/META/.env/.dashboard-*), plus a
  `git clone --shared` .git so HEAD/HEAD:PhysProof/status are real; lake and
  lean shimmed to exit 97. Run through `publish-tools/in-sandbox.sh` =
  `bwrap --ro-bind <real tree> --unshare-net` (real tree read-only, no network).
- Command: `in-sandbox.sh $SB env -u PHYSPROOF_DASH_URL -u PHYSPROOF_SYNC_KEY
  DASHBOARD_PAYLOAD_OUT=$SP/p8-out-1/payload.json bash scripts/push-dashboard.sh`
  -> exit 0 in 52.8 s; "Payload written ... (13054600 bytes); nothing was
  sent."; 0 lines matching "Syncing to dashboard|Ordering"; no
  .dashboard-last-sync.json in the sandbox; payload mode 600.
- Payload: no `expected_git_hash`; `sorry_db.publish` == `intelligence.publish`
  = {nonce, git_hash_full 64d2113ec8bd..., physproof_tree 5b176475c1c8...,
  tree_dirty false, seat legion-cachy, refresh_started_at, refresh_finished_at};
  `universe_metrics.provenance` present (R6, deflate 1.3.1.zlib-ng);
  `intelligence.trust_weighted.census_current` false (the sandbox has no
  .lake, so the census correctly refused: "462 without one" .ilean).

### P5 provenance (DESIGN §2.3 P5) — DONE
- Run-1 edit kept. Keys exactly the shared interface {nonce, git_hash_full,
  physproof_tree, tree_dirty, seat, refresh_started_at, refresh_finished_at},
  nested in sorry_db and intelligence (verified in the P8 payload above).
  tree_dirty = None (unknown) when git status fails, never False.

### P4 plg_summary (DESIGN §2.3 P4) — DONE
- Run-1 edit kept. Validation: scratchpad `publish-tools/plg-client.mjs`
  lifts the client's own loop verbatim from client-app.js renderStats and
  runs it on the P8 payload's references/narratives/heartbeats:
  client n=584 mean 79.08904109589041, push n=584 mean 79.08904109589041
  -> "P4 MATCH". n_narr=0 is real: all 290 narratives with
  plain_confidence have a ref PLAIN gloss.

### End-to-end in the sandbox: P2 in situ, P6, P7 — DONE
- Harness (scratchpad `publish-tools/e2e-run.sh`, `e2e-batch.sh`): the real
  scripts/push-dashboard.sh in sandbox-publish-2 under bwrap
  (--unshare-net, real tree read-only) with PHYSPROOF_DASH_URL=https://dash.invalid,
  a fixture key, SKIP_BUILD/BRIDGE/JOURNALS=1, and a sandbox-only curl shim:
  GET /api/history serves a crafted history; POST /api/sync copies the body
  and stdin headers to a capture dir and answers a chosen code. A
  sandbox-only stub scripts/check-dashboard-freshness.py exits a chosen code.
  (A first batch was invalid: the Bash tool is zsh, `$spec` did not
  word-split, so every case ran as the success path. Discarded; rerun from
  a bash script in a fresh sandbox.)
- Results:
  | case | live (history tail) | sync code | checker | push exit | notes |
  |---|---|---|---|---|---|
  | unknown2 | fedcba98... (no such commit) | - | - | 1 (0 s) | refused by the pre-check, before the refresh; only GET /api/history called |
  | ancestor | f4c7143b4 (HEAD~1) | 200 | absent | 0 | "⚠⚠ ... is not installed: NOT verified" |
  | conflict409 | f4c7143b4 | 409 | absent | 1 | "Sync refused (HTTP 409) ..."; no record written |
  | check1 | 64d2113ec (HEAD) | 200 | exit 1 | 1 | "PUSHED BUT NOT LIVE" |
  | check2 | HEAD | 200 | exit 2 | 0 | "could not measure (instrument failure, exit 2) ... NOT verified" |
  | check3 | HEAD | 200 | exit 3 | 0 | "inconclusive (exit 3) ... NOT verified" |
- P6 (ancestor run): `.dashboard-last-sync.json` has all six interface keys
  {nonce, response_timestamp (the worker body's timestamp), git_hash,
  physproof_tree, tree_fingerprint, synced_at_local} plus git_hash_full,
  tree_dirty, seat, refresh_started_at/finished_at;
  `.dashboard-last-payload.json.gz` is mode 0600 and gunzips byte-identical
  to the POSTed body (13054634 B); body carries expected_git_hash=f4c7143b4;
  record nonce == sorry_db.publish.nonce == intelligence.publish.nonce;
  recorded tree_fingerprint == `tree_fingerprint('.')` recomputed after.
  The sync key is absent from curl's argv and present in the stdin headers.
- P7 checker invocation: `--tier fidelity --url <DASH_URL> --root <cwd>`.
- Fix during this step: the "unknown" refusal named "sourcehut and origin"
  even when only one remote exists; it now names the remotes actually
  fetched. P2 harness rerun: 21 passed, 0 failed.

### R12 shared build status (DESIGN §2.2 R12) — DONE
- Files: scripts/_build_status.py (new; `get_build_status(root, now)`,
  `build_status(root)`, CLI `--root/--json`), scripts/session-vitals.py
  (`get_build_status()` now delegates; loads the module by path).
- New rule: a build input (.lean under PhysProof/, PhysProof.lean,
  lakefile.*, lake-manifest.json, lean-toolchain) newer than a failing
  sidecar gives 'unknown'. Answers only clean/broken/unknown.
- Validation: `python3 -m py_compile scripts/session-vitals.py
  scripts/_build_status.py` OK; `python3 tests/session-vitals-regression.py`
  -> 13 tests OK; `python3 tests/push-dashboard-prerequisites.py`
  (test_build_status_uses_current_evidence_and_rejects_newer_inputs covers
  the new rule, the ignored BUILD_STATUS override and the module-missing
  fallback) -> 8 tests OK; `python3 scripts/_build_status.py --json` on
  the real tree -> {"build_status": "clean", ...}.

### P3 build status in the payload (DESIGN §2.3 P3) — DONE
- Files: scripts/push-dashboard.sh. `_build_status_from_disk()` calls
  scripts/_build_status.py; the BUILD_STATUS environment variable is no
  longer read anywhere in push-dashboard.sh (grep: only comments); the
  lake-build result is printed (exit 75 = "not run, lock timeout, nothing
  built") but not published; 'errors' can no longer be emitted.
  Callers stopped passing it: end-session.sh Phase E (`derive_build_status`
  no longer passed), superend Phase G (`BUILD_STATUS=clean` removed).
  start-session.sh (not owned) still exports it; it is now ignored.
- Validation: P8 payload `build_status` = "clean" from sandbox disk
  evidence; prerequisites test above.

### L1 standalone universe-metrics POSTs removed (DESIGN §2.4 L1) — DONE
- Files: scripts/end-session.sh (Phase E job + its wait), scripts/superend-session.sh
  (Phase H job + wait; header comment), Makefile (`supersession`, `regenerate`).
- Validation: `grep -rn compute-universe-metrics.py scripts/*.sh Makefile
  .claude/hooks | grep -v -- --local` -> empty; `grep -n PID_UNIV` in both
  close-out scripts -> empty. The only caller left is the refresh helper's
  `--local` step, whose output ships inside the push.

### L3 end-session Phase E (DESIGN §2.4 L3) — DONE (one deviation)
- Files: scripts/end-session.sh. The verdict comes from the push's exit
  status plus its own record (`.dashboard-last-sync.json` newer than a marker
  touched before the push), not from grepping "Dashboard synced". Full-tier
  check after the push; on failure: the table, one
  `pipeline_step dashboard_freshness_fail "<failing stats>"`, and the JSON
  is kept; never fails make end.
- Deviation from the design: the check starts after the other Phase E jobs
  (SourceHut, session_end emit, `emit.sh --stats`) have been waited for,
  not in parallel with them. The checker fails closed (exit 2) when a
  tracked store changes under it, and `emit.sh --stats` writes one. The URL
  is read from .env with sed (never sourced; the sync key is not loaded) and
  passed as `--url` when present.
- Validation: `bash -n scripts/end-session.sh` OK; scratchpad
  `publish-tools/test-l3.sh` extracts the real segment ("# Wait for network
  operations" .. "# Report journal push status") and drives it with fake
  jobs, a stub checker and a stub emit.sh: ok / shipped-but-push-exit-1 /
  checker 1 (emit "rigor=STALE") / checker 2 (emit) / checker 3 /
  skipped / not synced (exit 1) / checker absent -> "L3: 8 passed, 0 failed".
  Checker args seen: `--tier full --root <dir> --url https://dash.example`.

### L4 / R10 session-id parse (DESIGN §2.2 R10, §2.4 L4) — DONE
- Files: scripts/end-session.sh (compliance recording: `SID_NUM="$CURRENT_SID"`,
  stderr no longer discarded; proof-agent archive: `SID="$CURRENT_SID"`),
  scripts/superend-session.sh (emergency session_end in cleanup_on_exit:
  `.session-number` instead of the same `ls -t | head -1 | ... || echo "?"`
  idiom). The design's ":408" anchor has no such parse at HEAD (line 408 is
  the axiom-stratification step); end-session.sh:763 uses `|| echo ""`,
  whose empty line is stripped by $(...), so it is harmless and left alone.
- Validation: `bash -n` both OK; the old idiom under
  `set -euo pipefail` with the 850 journals -> malformed in 36/40 trials
  (verifier: 37/40); new superend parse -> "[920]" in the tree, "[?]" with
  no .session-number. Backfill of s913-s919 stays GATED (not run).

### §2.7 autosync, default-on (orchestrator decision) — DONE (daemon-watchdog backstop SKIPPED)
- Files: scripts/dashboard-autosync.sh (new), .githooks/post-commit (appended
  call), .githooks/post-merge and .githooks/post-rewrite (new),
  scripts/session-record.py (`add` kicks it, detached, never fatal, only for
  the checkout the script lives in).
- Guards: PHYSPROOF_AUTOSYNC (default 1; 0/false/no/off disable),
  .dashboard-autosync.disabled, primary worktree (git-dir = common-dir),
  branch main, .env present. Trigger: HEAD:PhysProof != record tree, a newer
  JOURNAL/continuity/*.json, ROADMAP.md or heartbeats.md newer than the
  record, or no record. Pacing: 90 s debounce, 600 s minimum since the last
  sync and the last attempt. Busy (pending kept): .lake-build.lock,
  .session-loop.lock, .dashboard-publish.lock open by any process (probed
  via /proc without taking the lock). Run: SKIP_BUILD=1 SKIP_BRIDGE=1
  SKIP_JOURNALS=1 push-dashboard.sh >> .dashboard-autosync.log, fd 7 (its
  own lock) closed; 3 consecutive failures -> stop, pending kept.
- Run-2 additions: `--dry-run` / PHYSPROOF_AUTOSYNC_DRY_RUN=1 (everything
  real except the publish, which is logged "DRY RUN: would run ..."; the flag
  propagates to the detached waiter), PHYSPROOF_AUTOSYNC_POLL_S (default
  30, floor 1) for the busy re-check interval.
- Validation: `bash -n` on the script and all three hooks OK; scratchpad
  `publish-tools/test-autosync.py` under bwrap (--unshare-net, real tree
  read-only), throwaway repos with a copy of the script and hooks and a stub
  push that only records its env: 29 passed, 0 failed (7 guards incl.
  linked worktree on main with .env; 5 triggers; debounce; 600 s minimum;
  3 busy locks; coalescing = exactly 1 sync for 3 triggers; real path calls
  the stub once with the three SKIP_ flags and fd 7 closed; failing push
  retried 3x then pending kept; post-commit, post-merge (fast-forward),
  post-rewrite (amend and alone); dry run never called the push; linked
  worktree commit -> nothing; commit returns in < 3 s with a 30 s debounce).
- Mutation control: guards_ok forced to `return 0` -> "17 passed, 12
  failed" (all 7 guard cases red), so the guard cases are load-bearing.
- SKIPPED: the `scripts/daemon-watchdog.sh` backstop caller (design §2.7)
  — not an owned file. `--wait` is the entry it would call (it exits at
  once when nothing is pending).
- Note: run 1's hooks were live during the stop; see "Run 2" above (one
  real autosync publish at 02:16:50Z).

### L5 freshness-watchdog check_dashboard_sync (DESIGN §2.4 L5) — DONE
- Files: scripts/freshness-watchdog.py. Reads .dashboard-last-sync.json and
  .dashboard-freshness.json instead of the telemetry stamp .emit-stats-done.
  RED: the verdict for the publish now on record failed (exit 1 or 2, or a
  FIDELITY/STALE/REGRESSED row), or a record/verdict is unreadable. YELLOW:
  no record; HEAD:PhysProof != shipped tree; sync > 6 h old; no verdict,
  an inconclusive one, or one about an earlier publish. GREEN otherwise.
- Run-2 fixes: (1) the verdict's nonce is now read from the checker's real
  report key `shipped_record.nonce` (run 1 looked only at top-level `nonce` /
  `publish.nonce`, which the checker does not write, so it always fell back
  to file mtimes); (2) a failed verdict about an EARLIER publish no longer
  turns the current one RED (it is "not verified ... judged an earlier
  publish", YELLOW).
- Validation: `python3 -m py_compile scripts/freshness-watchdog.py` OK;
  scratchpad `publish-tools/test-watchdog.py` (module imported with
  PROJECT_ROOT -> a throwaway git repo; verdicts in the checker's shape
  {exit_code, rows, shipped_record}) -> 13 passed, 0 failed. Real tree,
  function only (read-only): ('YELLOW', 'Dashboard synced 1.6h ago; not
  verified by the freshness check') — true: the 02:16Z autosync publish ran
  before the checker existed.
- P1 behaviour (sandbox-publish-2, bwrap, P8 mode, helper temporarily
  replaced by a stub that records /proc/$$/fd/9, then restored and `cmp`-ed
  with the real helper): lock held by another process + PUBLISH_LOCK_WAIT=1
  -> exit 75 after 1.01 s, "nothing was refreshed or sent", helper not run;
  PUBLISH_LOCK_WAIT=abc -> exit 64; lock free -> exit 0 and the helper saw
  "fd9=closed". Control: without `9>&-` a child sees fd 9 open.

### P7 fidelity check after HTTP 200 (DESIGN §2.3 P7; orchestrator mapping) — DONE
- Files: scripts/push-dashboard.sh. Runs
  `check-dashboard-freshness.py --tier fidelity --url "$DASH_URL" --root "$PWD"`
  (fd 9 closed; the checker takes the publish lock only for the full tier's
  fresh/isolation checks, so no self-deadlock). Exit 1 -> "PUSHED BUT NOT
  LIVE", push exits 1 (after the journal step, which still runs); 2 and 3 ->
  loud ⚠⚠ "NOT verified", push exits 0; any other code -> loud, exit 0;
  checker absent -> loud, exit 0.
- Validation: e2e table above (check1 -> 1, check2 -> 0, check3 -> 0,
  absent -> 0, with the messages quoted).

### L6 superend (notice/doc only, DESIGN §2.4 L6) — DONE
- Files: scripts/superend-session.sh. Phase G push kept (the only data
  push if the deploy fails before its own push), with a comment explaining
  why it is cheap now (P1 lock, §1.3 skips), `BUILD_STATUS=clean` dropped
  (P3), and `set -o pipefail` inside the retried `bash -c "... | tee"` so
  the retry sees push-dashboard.sh's exit status instead of tee's (before,
  a refused or failed push printed "Dashboard data: synced"). The missing
  honesty fraud-corpus gate on the superend path is recorded as a notice in
  that comment; porting the gate or correcting docs/SESSION-PROTOCOL.md is
  left to the owner (docs/ is not an owned file).
- Side effect to know: with pipefail a push that exits 1 (P2 refusal, P7
  "pushed but not live") is now retried MAX_RETRIES times by retry_cmd.
- Validation: `bash -n scripts/superend-session.sh` OK.

### L7 Makefile (DESIGN §2.4 L7) — DONE except INTEGRITY_CHECKS (SKIPPED)
- `dashboard-freshness` (full tier, manual) and
  `dashboard-freshness-selftest` (runs tests/dashboard-freshness-drill.py,
  exits 2 loudly while that §4.2 drill is not installed) added;
  `python3 tests/dashboard-freshness-check.py` added to `test:` after the
  prerequisites test (the checker agent owns that file; until it lands,
  `make test` fails at that line, loudly).
- rigor-gate side fix: instead of the design's `-` prefixes (which would
  make the strict `rigor-gate` always exit 0), the five gates run in one
  recipe line collecting the status (`|| fail=1` ... `exit $$fail`), so
  rigor-gate-advisory runs all five and rigor-gate stays strict.
- SKIPPED: adding `dashboard-freshness-selftest` to INTEGRITY_CHECKS. The
  §4.2 drill does not exist (not an owned file; the checker has no drill
  mode), so adding it would turn `make integrity` red on a missing test,
  not on a finding.
- Validation: `make -n dashboard-freshness dashboard-freshness-selftest
  rigor-gate` prints the expected recipes; `make -n test` lists
  push-dashboard-prerequisites.py then dashboard-freshness-check.py.

### L8 .gitignore (DESIGN §2.4 L8) — DONE
- The seven design entries plus .dashboard-autosync.lock,
  .dashboard-autosync.disabled and `.dashboard-*.tmp` (atomic-write
  temporaries). Validation: `git check-ignore -q` on each of the 11 names
  -> all ignored.

### session-record.py kick (DESIGN §2.7 callers) — DONE
- Files: scripts/session-record.py. `add` calls `_kick_dashboard_autosync`
  after the record is written: detached (new session, close_fds, std
  streams to /dev/null), exceptions swallowed, and only when --root is the
  checkout the script lives in (a fixture root never publishes).
- Validation: `python3 -m py_compile` OK; direct unit check on a temp copy
  with a stub autosync and fd 9 open in the caller: foreign root -> not
  kicked; own root -> stub got `--detach --reason session-record` with
  fd9=closed; stub absent -> returns quietly. `python3
  tests/test-session-workflow.py` (23 OK) and
  `python3 tests/test-emission-identity.py` (6 OK) still pass.
- Later P2 fix: GUARD_FETCHED is reset per fetch (the pre-check and the
  final check both call the guard). Check that `func 9>&-` keeps the
  lock: bash saves fd 9 close-on-exec during the call; another process's
  `flock -n` fails during and after, and children see no lock fd. P2 harness
  rerun after the edit: 21 passed, 0 failed.

### Autosync: no retry after a recorded publish — DONE (run-2 refinement)
- Files: scripts/dashboard-autosync.sh. If push-dashboard.sh exits non-zero
  but `.dashboard-last-sync.json` gained a new nonce during the attempt, the
  POST got HTTP 200 and only the P7 check failed; re-sending the same data
  cannot fix that, so it is logged ("published ... but the post-publish
  check failed; not retrying") and not retried. Other failures keep the
  3-in-a-row retry.
- Validation: harness case "published-but-unverified push (exit 1, new
  record) is not retried" (stub writes a record, exits 1 -> 1 call, no
  pending). Full harness rerun: 30 passed, 0 failed; no leftover waiters.

### Final e2e on the final script — DONE
- `e2e-run.sh final-unknown ...` -> exit 1 in 0 s (pre-check refusal);
  `final-ancestor` -> exit 0, gz == POSTed body, expected_git_hash
  f4c7143b4, nonce consistent.

### Integration with the REAL checker (observation for the checker area)
- Copied the real scripts/check-dashboard-freshness.py and
  scripts/dashboard-freshness/ into sandbox-publish-2 (network unshared)
  and ran the push against the shim: the CLI accepted
  `--tier fidelity --url https://dash.invalid --root <sandbox>`, printed its
  table, and exited 1 -> push exit 1 "PUSHED BUT NOT LIVE".
- Cause (checker side, not an owned file): with every live fetch failing
  (URLError), the nonce poll stops after one attempt (window 0.01 s of a
  90 s cap) and emits a FIDELITY "propagation timeout" row next to 25
  INSTRUMENT rows; findings outrank instrument failures, so exit 1. DESIGN
  §3.1 says an endpoint that does not return 200 is exit 2 (instrument
  failure). On this seat that maps a transient network outage right after a
  200 POST to "pushed but not live" (exit 1) instead of "not verified"
  (exit 0, loud). Autosync does not retry it (see above). Reported to the
  orchestrator; not changed here.
- The sandbox copies were removed afterwards.

### Autosync pause left in place (decision for the orchestrator)
- `.dashboard-autosync.disabled` is LEFT IN PLACE on purpose (text
  rewritten to say so). At finish (21:58 local) scripts/check-dashboard-freshness.py
  was still being edited by the checker agent (mtime 21:58:22). Lifting the
  pause would let the next commit's post-commit hook publish whatever those
  areas held at that moment, which is how run 1's partial state reached the
  live site at 02:16:50Z. The code default is ON; to turn it on:
  `rm .dashboard-autosync.disabled` after all areas are integrated.

## Fix pass (after review-publish.md), 2026-10-07

Every check ran under `bwrap --ro-bind <real tree> --unshare-net`, so nothing
could POST or write the checkout. Sandbox: `sandbox-publish-fix1` in the
scratchpad (an rsync byte copy; /tmp is tmpfs, so reflink is not possible).
Harnesses are preserved in `META/s920-header-freshness/publish-tests/`
(README there); moving them into `tests/` is for the owner of tests/ (D7).

### D1 (major) amended or rebased own publish blocked every later push — FIXED
- scripts/push-dashboard.sh: `read_live_revision` now also sets
  `LIVE_SYNCED_AT` (the newest history row's worker timestamp). The new
  `_guard_own_rewrite LIVE` allows a behind or diverged live revision, with a
  loud warning, only when all of these hold: `.dashboard-last-sync.json` has
  `response_timestamp` equal to that row's timestamp (nobody published
  after this checkout) and names LIVE (`git_hash_full` or `git_hash`); its
  `seat` is this host; LIVE is on no local branch
  (`git for-each-ref --contains`). The refusal now names the right remedy
  for each case (unknown: fetch and merge; behind: check out or
  fast-forward; diverged: merge or rebase), not "pull first".
- Validation: `publish-tests/test-p2-guard.sh` -> 34 passed, 0 failed (new:
  amended full/short -> 0; live ts differs / unknown, record from another
  seat, record names another commit, no record, still on a branch -> 1;
  reset away (behind) -> 0; reset away with no record -> 1; remedy texts;
  history timestamp read). Mutants: own-rewrite always true -> 15 fail;
  branch test removed -> 1 fail; timestamp test removed -> 1 fail.
- e2e (real script, sandbox, curl shim): dangling commit X with a matching
  record -> pre-check and final check both "own last publish", POST sent
  with expected_git_hash=X, exit 0; same with a newer live timestamp ->
  refused by the pre-check in 1 s, "merge or rebase onto it", one GET only.

### D2 (major) autosync during make end / superend / start-session — FIXED
- scripts/dashboard-autosync.sh: `busy_reason` also reports busy while this
  checkout's start-session.sh, end-session.sh, superend-session.sh,
  deploy-dashboard.sh (its atlas refresh runs the helper outside the publish
  lock) or refresh-dashboard-metrics.sh runs. Matched by command line in
  /proc (argv resolved against the process cwd; `ps` fallback without
  /proc), not by a lock, so a daemon one of them starts can never pin
  autosync busy. No edit to start-session.sh (not owned) was needed.
- Validation: test-autosync.py -> each of the five scripts running from the
  repo -> "still busy ... <name> is running (pid N)", pending kept; the same
  script from another checkout -> not busy (control); absolute path from
  another cwd -> busy. Mutant (lifecycle check removed) -> 6 fail.

### D3 (major, decision) default-on not limited to this seat — FIXED as the conservative reading
- Default-on only when `uname -n` is in `PHYSPROOF_AUTOSYNC_SEATS` (default
  `legion-cachy`, this seat). Elsewhere off until the seat opts in with
  `.dashboard-autosync.enabled` (gitignored) or `PHYSPROOF_AUTOSYNC=1`;
  `.dashboard-autosync.disabled` and `PHYSPROOF_AUTOSYNC=0` still win.
  `--status` names the reason.
- Validation: test-autosync.py: other seat -> nothing ("not enabled on seat");
  empty list -> nothing; other seat + enabled file -> syncs; other seat +
  =1 -> syncs; disabled beats both; this host listed among others -> syncs.
  Mutant (seat test removed) -> 2 fail.

### D4 (major, checker area) — no publish-side change; re-measured
- Real checker copied into the sandbox, `--tier fidelity --url
  https://dash.invalid`, network unshared: exit 2 in 0.8 s, 26 INSTRUMENT
  rows, 0 FIDELITY. The checker side has been fixed since the review; through
  the agreed mapping a blip after a 200 is now loud, push exit 0.

### D5 (minor) record write failure -> wrong P7 diagnosis — FIXED
- Payload copy written before the record; the record's temp file is removed
  on failure; `RECORD_OK=false` skips P7 with "⚠⚠ Fidelity check skipped:
  this publish was not recorded, so it is NOT verified." (exit 0).
- An e2e run caught an inverted condition in my first edit (`if !` kept);
  fixed before any other run. e2e: `.dashboard-last-sync.json` made a
  directory -> IsADirectoryError, the two ⚠⚠ lines, stub checker (exit 1) NOT
  called, exit 0, no nonce file, no temp file left.

### D6 (minor) unattended push inherited publish overrides — FIXED
- The autosync push runs under `env -u ALLOW_REVISION_REGRESS -u
  DASHBOARD_PAYLOAD_OUT -u DASHBOARD_RECORD_NONCE_OUT -u PUBLISH_LOCK_WAIT
  -u REQUIRE_DASHBOARD_SYNC`. test-autosync.py: all five set in the
  committing env -> the stub push sees all five unset. Mutant -> 1 fail.

### D8 (minor) make end judged another push's record — FIXED
- New `DASHBOARD_RECORD_NONCE_OUT=<path>` in push-dashboard.sh (written after
  HTTP 200 and a successful record; documented in the header). end-session
  Phase E passes `$TMPDIR_END/dashboard-sync.nonce` and is "shipped" only
  when the record's nonce equals it; a nonce that a later publish replaced
  is reported as "synced, but a later publish has replaced its record".
- Nit fixed: no `--url` from a sed parse of .env (broke on an inline
  comment); the checker reads .env itself, and PHYSPROOF_DASH_URL is dropped
  from its environment when .env sets it (the value the push used).
- Validation: test-l3.sh -> 13 passed, 0 failed (new: a concurrent record
  plus a failed push -> "NOT synced"; record replaced after mine ->
  superseded; .env with an inline comment -> no --url, env URL unset; no URL
  in .env -> shell URL kept). Mutants (nonce comparison removed / record
  presence only) -> 1 fail each.

### D9 (minor) superend retried unrecoverable pushes — FIXED
- Phase G uses its own loop: rc 0 -> synced; non-zero with this push's nonce
  written -> "published (HTTP 200, recorded) but NOT verified live; not
  retried"; otherwise retried MAX_RETRIES times. A P2 refusal costs one
  history GET per retry (the pre-check refuses before the refresh).
  e2e: P7 exit 1 -> push exit 1 with the nonce file written (the signal the
  loop reads). `bash -n` OK.

### D10 (minor) no backstop; unbounded log — FIXED within owned files
- freshness-watchdog.py: an autosync pending mark that no process holds
  `.dashboard-autosync.lock` for turns GREEN into YELLOW and asks for repair
  `autosync-wait`, which starts `dashboard-autosync.sh --wait --reason
  watchdog-backstop` detached (new session, fds closed, GIT_* dropped). It
  runs from start-session.sh (`--repair`) and `make freshness`. Paused
  autosync -> YELLOW, no repair. The daemon-watchdog.sh timer backstop is
  still not added (file not owned).
- Log: a waiter moves `.dashboard-autosync.log` to `.log.1` when it is over
  `PHYSPROOF_AUTOSYNC_LOG_MAX` (2 MB). .gitignore gains
  `.dashboard-autosync.log.1` and `.dashboard-autosync.enabled`
  (`git check-ignore` on 13 names: all ignored).
- Validation: test-watchdog.py -> 19 passed, 0 failed (new: abandoned mark,
  mark held by a waiter, paused, RED kept RED + repair, repair spawns
  `--wait --reason watchdog-backstop` with fd 9 closed in 0.05 s). Mutants:
  pending check removed -> 3 fail; waiter check removed -> 1 fail.
  test-autosync.py log rotation case; mutant -> 1 fail.

### D7 (minor) no repo test — PARTLY: harnesses preserved in META/.../publish-tests/; tests/ not owned.

### Nits
- exit 64 added to the push header's exit codes. The non-commit live value
  and the empty newest row stay fail-open with a loud warning (deliberate).

### Final validation (fix pass)
- `bash -n`: push-dashboard.sh, end-session.sh, superend-session.sh,
  dashboard-autosync.sh, post-commit, post-merge, post-rewrite: all OK.
- `python3 -m py_compile` _build_status.py, session-vitals.py,
  freshness-watchdog.py, session-record.py: OK.
- tests (bwrap, real tree read-only, no network): push-dashboard-prerequisites
  18 OK; session-vitals-regression 13 OK; test-session-workflow 23 OK;
  test-emission-identity 6 OK; dashboard-freshness-check 50 OK (98.6 s).
- `make -n dashboard-freshness dashboard-freshness-selftest test`: expected.
- Harnesses: P2 34/0, autosync 45/0, L3 13/0, watchdog 19/0.
- e2e real push in sandbox: ancestor (exit 0, nonce file = record nonce =
  both payload nonces, gz == body, mode 0600, checker args `--tier fidelity
  --url https://dash.invalid --root <sb>`); own rewrite (exit 0); foreign
  diverged (exit 1, 1 s); record failure (exit 0, P7 skipped); P7 exit 1
  (exit 1, nonce written).
- `.dashboard-autosync.disabled` is still in place in the real tree
  (unchanged); `--status` on the real tree: "SKIP — disabled".
