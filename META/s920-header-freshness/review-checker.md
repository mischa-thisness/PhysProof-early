# Adversarial review — checker area (s920 header freshness)

Reviewer, read-only on the owned files. Files reviewed: `scripts/check-dashboard-freshness.py`,
`scripts/dashboard-freshness/{manifest.json,sandbox.py,render_header.mjs,worker_shim.mjs}`,
`tests/dashboard-freshness-check.py`, against DESIGN.md §3, §4.1 and the call sites in
push-dashboard.sh (P7), deploy-dashboard.sh (Layer 5) and end-session.sh (L3).
Scratch evidence: `<scratchpad>/review-checker/` (fid-local.txt, fid-census.txt, fid-500.txt,
cov-mut.txt/json, mut/*.json, suite.log).

## Validation re-run

- py_compile of the checker, sandbox.py and the test file: OK. `node --check` on both .mjs: OK.
  manifest parses. `_input_fingerprint.py --self-test`: PASS (10 checks).
- `python3 tests/dashboard-freshness-check.py`: Ran 24 tests in 45.0 s, OK.
- `python3 tests/push-dashboard-prerequisites.py`: Ran 18 tests, OK.
- Real-tree sha256 of tracked root/scripts/data files before and after the suite: only `.daemon-registry.json`,
  `.sorry-db` and `scripts/deploy-dashboard.sh` changed, all written by a concurrent `make deploy`
  (PID 1170501, started 22:20:38; its refresh ran sorry-scan at 22:20:45) and another agent. The suite's
  M9 plants land in fixture roots only. No test writes the real tree.

## Defects

### BLOCKER 1. The fidelity tier exits 1 on STALE contracts, so P7 fails every push while live = shipped
- `scripts/check-dashboard-freshness.py:1015-1016` runs every row contract in every tier.
  `:1598-1599` maps any STALE to exit 1 in any tier.
- Contracts that produce STALE with live identical to shipped:
  - `emission_current` (:1153-1168);
  - census `true` (:1048-1059);
  - `rigor_inputs_current` (`stale_detectors`, or no movement);
  - `progress_revision` (:1170-1182).
- DESIGN §3.6 limits fidelity-tier blocking to FIDELITY and REGRESSED; push-dashboard.sh prints "PUSHED BUT NOT LIVE".
- **Seen in production.** The concurrent `make deploy` push at about 04:27Z (`/tmp/openai-math-deploy.log:687-718`):
  - every row was live = shipped;
  - `emission tooltip` was STALE (912 < 920 − 1), so the checker exited 1;
  - the push printed "❌ PUSHED BUT NOT LIVE" and exited 1, and the deploy push step failed.
- **Reproduced locally.** I served the recorded payload through `worker_shim.mjs serve` and ran
  `--tier fidelity --url <shim> --last-sync/--payload <copies>`. It exited 1, with emission STALE (fid-local.txt).
- **It also defeats §1.4 step 2.** The same payload with `trust_weighted.census_current=false` gave
  "STALE: census: published census_current=False" and exit 1 (fid-census.txt). That is the deliberately tolerated
  census exit-4 disclosure, which the design says must still publish.
- **Knock-on effects:**
  - superend retries the push and the deploy (`MAX_RETRIES=2`, superend-session.sh:80, :927);
  - make end reports "synced but NOT verified live";
  - autosync logs retries.
- **Fix:**
  - In the fidelity tier, run only fidelity-type checks, or demote STALE-verdict contracts to notes. Exit 1 there only
    for FIDELITY, REGRESSED or a propagation timeout.
  - Add a test: fidelity tier, live = shipped, stale contract → exit 0.

### MAJOR 2. The header-coverage cross-check fails open when the renderer parses no pills
- `render_header.mjs:126` only recognises a pill when `class="pp-stat…"` is the tag's first attribute.
- `check-dashboard-freshness.py:570-586` fails only on rendered labels that have no row. It never fails on manifest
  pills that did not render; `rows_without_rendered_pill` is report-only.
- **Demonstration.** In a client copy I inserted `data-v="1"` before `class` at 21 pill sites; the HTML is semantically
  identical. `--checks coverage` then:
  - exited 0 with "header coverage OK";
  - found only the labels `['Progress','Roadmap']`;
  - never rendered 22 of the manifest's pill labels (cov-mut.txt/.json).
- A single new pill written as `<div id=… class="pp-stat">` or `<a class="pp-stat">` escapes the same way. That breaks
  the design's "a new pill without a contract fails the check".
- **Fix:**
  - Match `class="[^"]*\bpp-stat\b[^"]*"` anywhere in the tag.
  - Return INSTRUMENT when the pill count is 0, or when the maximal variant leaves `rows_without_rendered_pill`
    non-empty.

### MAJOR 3. The self-test does not reach most verdict branches; two of its claims are false
- I applied 17 single-line mutants to a mirror copy (`mutate.py`, mut/*.json). 16 pass the full suite unchanged:
  - the `seat_dependent`/deflate guard (:1029);
  - the `.sorry-db` status-drift guard (:702);
  - the per-row "input newer than the refresh" test (:685);
  - the "producer did not rewrite its store" guard (:1323), which is the design's "fresh derives nothing" defence;
  - the census `true` contract;
  - the emission contract;
  - the progress_revision contract;
  - REGRESSED for unknown or diverged revisions (:1117, :1133);
  - the history-tail FIDELITY check;
  - the older-`synced_at` FIDELITY check;
  - the ship record/payload nonce consistency check (:393);
  - the mirrored-isolation check (:1550);
  - the inconclusive-while-building guard;
  - the full-tier publish lock;
  - the endpoint-failure break.
- Only the moved→INCONCLUSIVE path of the rigor contract was caught, by M6.
- The implementer's report says the deflate guard and the `.sorry-db` drift guard each have a test. No test mentions
  `seat_dependent`, `deflate` or `sorry_db_statuses`.
- **Fix:** add fixture rows and cases for each branch above (memory `fixture_must_reach_the_branch`).

### MAJOR 4. The full tier probably cannot run on the Mac seat
- `sandbox.py:57`/`:117` call `cp -a --reflink=…`, which is GNU-only. BSD `cp` rejects long options.
- On macOS without GNU coreutils first on PATH (UNCHECKED, design §5.1):
  - every full tier there ends in SandboxError and exit 2;
  - `make deploy` Layer 5 then sets `PROD_OK=false` (deploy-dashboard.sh:1003-1012);
  - the self-test suite fails.
- **Fix:** probe whether `--reflink` is supported; fall back to `cp -a` (or `cp -c` on Darwin) or to `shutil.copytree`.

### MINOR 5. An HTTP failure on a nonce endpoint is reported as "propagation timeout" FIDELITY (exit 1, not 2)
- Locations: `:436-437` (break), then `:923-930`.
- With `/api/intelligence` returning 500 it printed "propagation timeout … after 0.05 s (cap 90 s)" and exited 1
  (fid-500.txt). §3.1 says an endpoint that does not answer 200 is exit 2.
- In P7, a transient 500 therefore fails the push.
- **Fix:** when the loop broke on an endpoint failure, emit INSTRUMENT, not the timeout row.

### MINOR 6. The heartbeat supersede rule trusts the stamp alone
- Location: `:499-513`.
- The worker's own rule (`heartbeatsSummaryNewer`, routes.js W2 comment) says the stamp is not a content version. A
  checkout that is behind POSTs a newer stamp with a lower count.
- The fidelity tier accepts that `/api/heartbeats` rollback as a "fast-path update". Only the full tier catches it, and
  only against fresh.
- **Fix:** supersede only on a higher count, or an equal count with a newer stamp.

### MINOR 7. `contract_progress_revision` skips silently when the ship record has no `git_hash_full`
- Location: `:1175-1177`.
- `git_hash_full` is not in the P6 interface list. `contract_revision` falls back to `git_hash`; this contract does not.

### MINOR 8. `contract_emission_current` passes a present-but-null `max_session` without comment
- Location: `:1166`.
- A null is neither MISSING (so no INSTRUMENT) nor checked against the session.

### MINOR 9. The suite exits 0 when node is absent
- `tests/dashboard-freshness-check.py:737-740` prints SKIP and exits 0, so `make test` (Makefile:533) passes on a seat
  without node.
- The checker itself cannot run there (exit 2).

### MINOR 10. The "latest session" row checks only `state.sorry_db.session`
- The pill renders max(db.session, `appData.sessions` ids, `session_start` events capped at +2) (client-app.js:8053-8071).
- §3.4 also lists the "newest journal". A ghost journal id driving the pill goes unchecked.

### MINOR 11. The shipped column uses the working-tree `routes.js` (disclosed by the implementer)
- Between an undeployed `routes.js` edit and its deploy, P7 can report a code-version difference as FIDELITY.
- **Fix:** at least record `routes.js` dirtiness or its revision in the report.

### NIT 12. The sandbox directory leaks if the constructor fails
- `Sandbox.__init__` can raise after `mkdtemp` (`sandbox.py:97-100`, for example `--confine bwrap` without bwrap).
- The directory in `~/.cache/physproof-freshness` is then never removed.

## Not defects (checked)
- **Probe.** `command python3` in the helper's `honesty_stamp` bypasses the shadow but reads only the scratch tree's stub.
- **Probe directory.** The helper changes to the copy's parent, so the probe never touches the real tree.
- **Push lock.** The push closes fd 9 for the checker (`9>&-`), and deploy holds no publish lock, so the full tier's
  `take_publish_lock` cannot deadlock.
- **emission-analytics `--rebuild`.** It is a no-op flag, so the fresh emission derivation matches the helper's.
- **Production Layer 5** (same deploy, log :725-761):
  - exit 1 on emission STALE (912 < 919): the full-tier contract working as the design intends;
  - Progress line INCONCLUSIVE because HEAD moved.
  - So `make deploy` fails Layer 5 until `compliance.max_session` catches up (the R10/L4 fix at the next make end). The
    orchestrator should know this; it is not a checker defect.
