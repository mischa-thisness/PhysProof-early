# Adversarial review: publish area (s920 header freshness)

Reviewer run, 2026-10-07 (local 2026-10-06 ~22:00-22:40 MDT). Read-only on
every owned file; the only file written in the real tree is this one.
Scope: scripts/push-dashboard.sh, scripts/_build_status.py,
scripts/session-vitals.py, scripts/end-session.sh, scripts/superend-session.sh,
Makefile, scripts/freshness-watchdog.py, .gitignore,
scripts/dashboard-autosync.sh, .githooks/post-commit, .githooks/post-merge,
.githooks/post-rewrite, scripts/session-record.py — against DESIGN.md §2.2 R12,
§2.3 P1-P8, §2.4 L1, L3-L8, §2.7 and the orchestrator decisions.

## Validation re-run by the reviewer

| Command | Result |
|---|---|
| `bash -n` on push-dashboard.sh, end-session.sh, superend-session.sh, dashboard-autosync.sh, post-commit, post-merge, post-rewrite | all OK |
| `python3 -m py_compile` _build_status.py, session-vitals.py, freshness-watchdog.py, session-record.py | OK |
| `python3 tests/push-dashboard-prerequisites.py` | 10 tests OK (the producers area has since added 2) |
| `python3 tests/session-vitals-regression.py` | 13 OK |
| `python3 tests/test-session-workflow.py` / `tests/test-emission-identity.py` | 23 OK / 6 OK |
| `python3 tests/dashboard-freshness-check.py` under bwrap, real tree read-only (the line L7 adds to `make test`) | 24 tests OK, 45 s; so `make test` no longer fails on the missing file |
| `make -n dashboard-freshness dashboard-freshness-selftest test` | expected recipes; `test` lists prerequisites then dashboard-freshness-check |
| `git check-ignore` on 11 record/lock/tmp names | all ignored; no `.dashboard-*` file is tracked |
| implementer harness `test-p2-guard.sh` (bwrap, no net) | 21 passed, 0 failed |
| implementer harness `test-autosync.py` (bwrap, no net) | 30 passed, 0 failed |
| reviewer mutants on dashboard-autosync.sh (`busy_reason` always free / `trigger_reason` always due / 600 s minimum removed / "published, not retried" branch removed) | 3 / 1 / 1 / 1 cases fail respectively; the harness catches each mutant |
| implementer harness `test-l3.sh`, `test-watchdog.py` | 8/0 and 13/0 |
| reviewer P1 fixture (real push-dashboard.sh, stub helper, bwrap no net): lock held + `PUBLISH_LOCK_WAIT=1` / `PUBLISH_LOCK_WAIT=abc` / http URL | exit 75 after 1.00 s / exit 64 / exit 0 "must use https"; the helper never ran |
| reviewer P2 amend demo (exact revision-guard block, throwaway repo) | published B, amended to B' -> `revision_guard B` rc=1 "diverged from HEAD; pull first" |
| real checker, `--tier fidelity --url https://dash.invalid`, network unshared, real tree read-only | exit 1: FIDELITY 1 ("publish nonce", window 0.01 s), INSTRUMENT 25 |
| /proc probe of who holds .lake-build.lock / .session-loop.lock / .dashboard-publish.lock now | nobody, so autosync is not wedged busy |

Agreed interfaces honoured: P5 seven keys (identical dicts in
`sorry_db.publish` and `intelligence.publish`); P6 six keys plus context, and the
checker cross-checks the record nonce against both payload nonces; P8; the checker
CLI (`--tier fidelity --url --root`, `--tier full --root [--url]`); R2
`census_current`/`census_generated` forwarded; R6 provenance passed through with a
warning when it is missing; `expected_git_hash` sent only when the live history is
non-empty; old pushers that send no `expected_git_hash` are unaffected.

## Defects

### D1 (major): an amended or rebased commit that was already published blocks every later publish
- Where: scripts/push-dashboard.sh, `revision_guard` (:174-212; the refusal is printed at :210); triggered by .githooks/post-rewrite and by autosync's default-on.
- What happens: this seat publishes commit B (autosync now publishes intermediate commits by default). Then the owner runs `git commit --amend`, and HEAD becomes B'. B is known locally but is not an ancestor of HEAD, so the guard says "diverged from HEAD" and exits 1. From then on:
  - every push is refused: the next autosync that has a trigger (3 tries over about 20 min, then it gives up), make end Phase E ("NOT synced"), and `make deploy`, which ends with PROD_OK=false and exit 2, because deploy-dashboard.sh:863 makes the push mandatory;
  - the header stays at B until someone sets ALLOW_REVISION_REGRESS=1 by hand;
  - the printed remedy, "pull first", is wrong, because nothing upstream has changed.
- How likely: the reflog has 3 amends in its last 400 entries. Before default-on, only explicit pushes published, so an amended commit was rarely live.
- Reproduced: see the amend demo row above.
- Fix: before refusing, check whether the live revision is this seat's own last publish. That holds when `.dashboard-last-sync.json` `git_hash`/`git_hash_full` matches LIVE and its `seat` is this host. Overwriting your own rewritten publish rolls back no one else's work. In that case allow the push with a loud "rewritten locally" notice, or at least print the correct remedy. Add the amend case to a repo test.

### D2 (major, design gap exposed by default-on): autosync does not skip while make end / superend / start-session run
- Where: scripts/dashboard-autosync.sh `busy_reason` (:191-199), which checks only .lake-build.lock, .session-loop.lock and .dashboard-publish.lock.
- What happens:
  - end-session.sh Phase B runs, outside any publish lock, the same producers as the refresh helper: effort, stratification, conditional-form, axiom matrix, benchmark, pillars (HEAD :404-412), plus rigor, census and honesty. Phase D then commits those stores.
  - A mid-session commit ("draft journal") arms autosync. Its push starts 90 s later and runs for about 3-3.5 min (02:13:31Z → 02:16:50Z for 64d2113ec).
  - If `make end` starts in that window, two processes write the same tracked stores at once. Only sorry-scan serialises (it holds .sorry-db.lock). Phase D can then commit a store the helper is halfway through rewriting, or a reader can crash on a torn JSON file.
  - The same applies to superend and to a start-session that follows a commit.
- Fix: the lifecycle scripts hold a lock that autosync treats as busy, for example `exec 8>.session-lifecycle.lock` for their whole run. It cannot be `.dashboard-publish.lock`, because their own push takes that one. Alternatively, autosync checks /proc for running end-session.sh, superend-session.sh or start-session.sh. Add the case to the autosync test.

### D3 (major, owner decision): default-on is not limited to this seat
- Where: dashboard-autosync.sh `guards_ok` (:106-128) has no seat condition. The header comment (:11) says "DEFAULT ON on this seat", but the code is on everywhere.
- What happens: once these files are committed and the Mac seat pulls, its shared .githooks fire autosync there too.
  - Whether it then publishes depends only on whether `flock(1)` is installed on the Mac. Without it the waiter exits at :280 and pending marks accumulate.
  - DESIGN §2.7 and §5.1 mark the cross-seat cutover as ROLLOUT and the Mac's hooks, timers and Python as UNCHECKED. The orchestrator's decision reads "DEFAULT-ON on this seat".
- Fix (choose one):
  - a seat condition, such as a hostname allowlist or a gitignored per-seat enable file;
  - creating `.dashboard-autosync.disabled` on the Mac before it pulls;
  - an explicit owner OK for both seats.

### D4 (major, cross-area: checker; inherited through P7): a network blip right after a 200 fails the push
- Where: P7 mapping in push-dashboard.sh (:1684-1692) is correct per the agreed mapping (checker 1 → push 1). The defect is in scripts/check-dashboard-freshness.py.
- What happens: with every endpoint unreachable, the real checker exits 1. The nonce poll stops after one attempt (window 0.01 s of a 90 s cap) and emits a FIDELITY row beside 25 INSTRUMENT rows (reproduced above). The consequences:
  - the push prints "PUSHED BUT NOT LIVE" and exits 1;
  - `make deploy` ends with PROD_OK=false and exit 2 (deploy-dashboard.sh:863);
  - superend retries the whole push twice;
  - autosync logs "published but the check failed";
  - the watchdog turns RED.
  DESIGN §3.1 says that an endpoint not answering 200 is exit 2.
- Fix: in the checker, exit 2 when no live fetch succeeded and keep polling until the cap. Nothing to change on the publish side.

### D5 (minor): when the post-200 record write fails, P7 checks the previous publish
- Where: push-dashboard.sh RECORDPY block (the failure warning is at :1672; P7 still runs at :1684).
- What happens: if writing both files fails, the previous `.dashboard-last-sync.json` and `.dashboard-last-payload.json.gz` survive as a consistent pair. P7 then polls for the old nonce while the live site carries the new one. The result is FIDELITY "propagation timeout", reported as "PUSHED BUT NOT LIVE": a wrong diagnosis, though a loud one. Autosync also sees an unchanged nonce and re-POSTs.
  - A half-written pair is caught: the checker cross-checks the record nonce against `sorry_db.publish.nonce` and `intelligence.publish.nonce`, and exits 2.
- Fix: when RECORDPY fails, skip P7 and print "not verified". Also write the payload copy before the record, so a record never points at the wrong copy.

### D6 (minor): the unattended autosync push inherits publish overrides
- Where: dashboard-autosync.sh :331, which sets only the SKIP_* variables. The detached spawner (:260-263) drops only GIT_* variables.
- What happens: an exported `ALLOW_REVISION_REGRESS=1`, `DASHBOARD_PAYLOAD_OUT`, `PUBLISH_LOCK_WAIT` or `REQUIRE_DASHBOARD_SYNC` in the shell that commits is carried into every later unattended publish. It can override the ordering guard silently, or turn the autosync into a payload-only run that publishes nothing.
- Fix: run the push as `env -u ALLOW_REVISION_REGRESS -u DASHBOARD_PAYLOAD_OUT -u PUBLISH_LOCK_WAIT -u REQUIRE_DASHBOARD_SYNC`.

### D7 (minor): the new safety interlocks have no repo test
- Neither P2, autosync, L3 nor L5 is pinned by anything under tests/ or in `make test`.
- The harnesses that do test them live only in this session's scratchpad (`publish-tools/test-p2-guard.sh`, `test-autosync.py`, `test-l3.sh`, `test-watchdog.py`). They pass, and the mutants above show they bite, but they will be lost with the scratchpad.
- The revision-guard BEGIN/END markers exist for exactly this kind of extraction test, but no repo test uses them.
- A later edit can silently break the guard (memories `a_gate_audits_its_scanner`, `ungated_detector_and_unworked_queue`).
- Fix: move the four harnesses into tests/ and `make test`. That needs the owner of tests/, since the publish area did not own it.

### D8 (minor): make end's verdict can be about another push's record
- Where: end-session.sh L3, `DASH_SHIPPED` (~:1811-1814), which only tests "the record is newer than the marker".
- What happens: if an autosync push holds .dashboard-publish.lock when Phase E starts, make end's push waits up to 900 s. The autosync's record lands after the marker. If make end's own push then fails (for example a P2 refusal), Phase E prints "synced but NOT verified live" instead of "NOT synced", and the full tier judges the autosync's publish.
- Fix: the push writes its nonce to a caller-named file (or prints it), and Phase E compares that nonce.

### D9 (minor): superend retries pushes that cannot succeed by retrying
- Where: superend-session.sh :927. The `pipefail` fix is right.
- What happens: retry_cmd now re-runs a push that exited 1 twice more. Each run is a full refresh, a POST and up to a 90 s poll. That covers a P7 "pushed but not live", which re-sending the same data cannot fix, and a deterministic P2 refusal.
- Fix: do as autosync does and skip the retry when a new record appeared.

### D10 (minor): no backstop retries an abandoned pending mark
- Where: dashboard-autosync.sh :311 and :349. The waiter gives up after 1800 s busy or 3 failures and leaves the pending mark.
- The design's `daemon-watchdog.sh` backstop was SKIPPED because that file is not owned (disclosed). Until it lands, nothing retries the mark before the next commit or record.
- `.dashboard-autosync.log` also grows without bound: every push's full output is appended (:331).

### Nits
- push-dashboard.sh: exit 64 (bad PUBLISH_LOCK_WAIT) is missing from the header's exit-code list.
- `revision_guard` publishes without an ancestry check, after a warning, in two cases: a live value that is not a commit id (for example "unknown", which `_git_hash_from_disk` can publish), and a newest history row with no git_hash, which is treated as "nothing to protect". This is deliberate and loud, but it is a fail-open path.
- end-session.sh L3 parses PHYSPROOF_DASH_URL out of .env with sed, which breaks on an inline comment. The checker already resolves the URL from .env (`env_file_url`), so `--url` can simply be omitted.

## Checked and found sound
- P1: the lock is taken after the configuration skips. Long-lived children run with `9>&-`, and `func 9>&-` keeps the parent's lock. Exits 75 and 64 confirmed. Fidelity-tier P7 takes no lock, so there is no self-deadlock.
- P2: the pre-check comes before the refresh, and the authoritative check comes before the POST. A failed history read fails closed unless overridden. Fetching only for unknown commits is correct, because ancestry between two known commits cannot change. HTTP 409 writes no record.
- P3: BUILD_STATUS is no longer read in push-dashboard.sh. Only clean, broken or unknown is emitted. The test feeds BUILD_STATUS=broken/errors and still expects clean, so an env override cannot return unnoticed.
- R12: the logic is identical to the old session-vitals derivation, plus the failing-sidecar rule.
- P4: same rule as the client's `_plgVals` loop (client-app.js:8430-8445), including JS truthiness for `_hasRef` and exclusion of bools.
- P8: exits 0 before the credential checks, the guard and the POST; the payload copy is written 0600 via tmp + mv.
- L1: no caller of `compute-universe-metrics.py` without `--local` remains in scripts, the Makefile, hooks or tests.
- L4: `SID_NUM="$CURRENT_SID"` and superend's `.session-number` parse. The remaining `ls -t | head -1 || echo ""` sites (end-session :763, :1017, :1329, :1350; superend :651, :765) are harmless, because `$(...)` strips the extra empty line.
- L7: rigor-gate collects every gate's status and stays strict. The Makefile runs under `.SHELLFLAGS := -o pipefail -c`, so `supersession`'s `| sed` does not mask the push's exit.
- L8: complete.
- Hooks: lock fds 8 and 9 are closed. post-rewrite drains stdin. Linked worktrees are skipped; every sibling checkout here is a linked worktree. The session-record kick fires only for its own checkout, and the tests copy the script, so `make test` never kicks the real autosync.
