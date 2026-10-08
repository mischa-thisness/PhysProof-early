# Adversarial verify — header stat "axioms" (s920)

Verifier: subagent, 2026-10-06. Target: mapper claim in honesty-axioms.md that the
"axioms" header pill has no staleness gap (every publish path regenerates
.axiom-stratification.json), with one PLAUSIBLE client race.

Findings appended one at a time below.

## F1. Cited client / endpoint / store lines — CONFIRMED

- client: `dashboard/src/html/client-app.js:8191-8207`. Line 8191 reads
  `intelData.axiom_stratification`, line 8192 falls back to `intelData.axioms`.
  The pill shows `axL.length` and a stacked bar of counts per `a.level`. The mapper's
  8192-8205 range is right to within a line or two.
- endpoint: `dashboard/src/api/routes.js:548-551` GET /api/intelligence reads KV `intelligence`.
  The only writer of that key is `routes.js:744` (`if (body.intelligence) ... put("intelligence", ...)`).
  Command: `grep -rn "PHYSPROOF.put(" dashboard/src | grep -v src/html`. The generic-key writes
  (data.js:159 cacheKey, data.js:222 `data-refresh-ts:*`, routes.js:1261 analytics cacheKey) are not `intelligence`.
- No direct wrangler KV writes anywhere: `grep -rn "kv key put|kv:key put|kv bulk" scripts Makefile` returns nothing.
- The only script that POSTs /api/sync is `scripts/push-dashboard.sh:1296`
  (`grep -rln api/sync scripts .githooks Makefile` lists push-dashboard.sh, plus
  deploy-dashboard.sh:534, which is only a comment).
- store shipping: `scripts/push-dashboard.sh:571-580` loads `.axiom-stratification.json`; `intelligence['axioms'] = ax['axioms']`
  (:576), `axiom_stats`/`trust_stats` = `ax['stats']` (:580-581). Live payload has no `axiom_stratification`
  key (checked below), so the client always takes the :8192 fallback.

## F2. Live value vs fresh local value — NOT STALE NOW (CONFIRMED)

Commands: `curl -s https://physproof.thisness.us/api/intelligence -o scratch/vh-live-intel.json` (19:03 MDT),
then imported scripts/axiom-stratification.py with `OUTPUT` pointed at `scratch/vh-axstrat.fresh.json` and ran `main()`.
The tracked store's sha256 was unchanged before and after (`sha256sum -c scratch/vh-axstrat.sha.before` gave OK).
- live: 133 axioms, by level {2:45, 3:19, 4:68, 5:1}; axiom_stats.avg_axiom_level 3.19, nodes_total 469; `axiom_stratification` key absent.
- disk `.axiom-stratification.json`: generated 2026-10-07T00:31:54Z, 133 axioms. The (name,file,level) set equals live, and stats equal live.
- fresh (scratch): 133, the same set and the same stats dict, field for field (`stats equal True`, no diffs).
The mapper's fresh_local_value and live_value are reproduced exactly.


---

# Adversarial verify — header stat "plain-lang" (s920)

Verifier: separate subagent, 2026-10-06. Target: mapper claim (honesty-axioms.md F6 + F7) that the
plain-lang pill's DATA is current but the DISPLAYED number is absent after load and route-dependent.
Findings appended one at a time below (prefix PL-).



---

# Adversarial verify — header stat "heartbeats" (s920)

Verifier: separate subagent, 2026-10-06. Target: mapper claim that the heartbeats header pill
(intelligence.heartbeats_summary) lags the /api/heartbeats store after a heartbeat-only commit.
Findings appended one at a time below (prefix HB-).

## HB-1. Cited lines — CONFIRMED (one off by ~3 lines)

- client: the pill is at `dashboard/src/html/client-app.js:8281-8284` (mapper said 8278-8281). It reads
  `intelData.heartbeats_summary.count`, with `svg_count` only in the title attribute. The click-through
  stat tip `client-app.js:4968-4977` reads the same `intelData.heartbeats_summary`, so it has the same freshness.
  `grep -n heartbeats_summary -r dashboard/src scripts` finds only those two client sites and the producer
  `scripts/push-dashboard.sh:1086`.
- endpoint: `routes.js:548-551` GET /api/intelligence reads KV `intelligence`. Its only writer is `routes.js:744`, inside /api/sync.
- POST /api/heartbeats: `routes.js:557-567` writes only KV `heartbeats` (`:566`). It does not touch `intelligence`.
- /api/sync writes KV `heartbeats` too (`routes.js:723`), so the full sync updates both keys.
- store: `push-dashboard.sh:467-470` loads heartbeats.json, and `:1080-1093` builds `heartbeats_summary`
  {count, svg_count, latest_label, generated}. Regeneration happens before every send at `push-dashboard.sh:80-84`.
- post-commit: `.githooks/post-commit:33-45`. `git config core.hooksPath` = `.githooks`. When a commit touches heartbeats.md
  it runs extract-heartbeats.py, extract-heartbeat-signals.py and `scripts/sync-heartbeats.sh`, and the POST is at
  `sync-heartbeats.sh:97`.

## HB-2. Mapper missed the primary fast path: emit-heartbeat.sh (it widens the gap)

`grep -rn sync-heartbeats scripts .githooks Makefile` finds a second caller: `scripts/emit-heartbeat.sh:57,290`.
That is the canonical heartbeat writer. It prepends to heartbeats.md (`:262`), regenerates heartbeats.json (`:268-272`),
then awaits `sync-heartbeats.sh` (`:290`). It never calls push-dashboard.sh, and no commit is needed.
So the trigger for the gap is wider than "a heartbeat-only commit": every `emit-heartbeat.sh` run
publishes N+1 to KV `heartbeats` right away and leaves KV `intelligence.heartbeats_summary` at N.
The post-commit hook is a second fast path that has the same effect.

## HB-3. Live value vs fresh local value: NOT STALE NOW (CONFIRMED)

Commands were run at 2026-10-07T01:05:23Z: `curl -s .../api/intelligence` and `curl -s .../api/heartbeats`, both saved under scratch/vhb-*.
- live intelligence.heartbeats_summary: {count 687, svg_count 160, latest_label '688', generated 2026-10-07T00:32:13+00:00}.
- live /api/heartbeats: count 687, latest_label 688, generated 2026-10-07T00:32:13+00:00, 687 entries, 160 with svg. ETag "hb2680286-89701b0".
- disk heartbeats.json (mtime 18:32:13 -0600 = 00:32:13Z): the same 687/688/160 and the same `generated`.
- fresh: `extract-heartbeats.py --json > scratch/vhb-fresh-hb.json` gives 687, latest 688, 160 svg. This `--json` branch only prints
  (`extract-heartbeats.py:312-314`); the write is at `:316`, and the heartbeats.json mtime was unchanged afterwards.
  Separately, `grep -cE '^### Heartbeat' heartbeats.md` = 687, and `grep -cE '^### Heartbeat [0-9]+'` also = 687.
- heartbeats.md mtime 17:57:22 -0600 is older than heartbeats.json, so the store is current with its source.
The mapper's fresh and live values are reproduced exactly. The count of 687 against latest #688 comes from gaps in the label numbering, not from staleness.
## PL-1. Cited client / endpoint / store / producer lines — CONFIRMED, one mapper error

- client: `client-app.js:8287-8308` computes the mean in the browser from `refData.files[*].plain.confidence`, then
  `narrativeData.files[*].plain_confidence` only where `refData.files[k].plain` is absent, then
  `heartbeatsData.entries[*].plg.confidence`. Rounding is `Math.round` (:8304). It emits nothing when `_plgVals` is empty (:8303).
- loaders: `_schedulePanelData` :5901-5907 (requestIdleCallback, 6 s timeout), `loadPanelData` :5908-5926. On landing it
  calls only `renderDetail()`, and only if `selectedNode` is set (:5921-5924). `fetchHeartbeats` :16319-16345 calls back
  `hydrateHeartbeatsPanel`. `ensureHeartbeats` :16397-16401 returns early unless `#hb-scroll` exists. It is called from :17045
  (live render). `loadHeartbeatsIntoNature` :16405 is the Nature modal path. Command: `grep -n "api/heartbeats\|api/references\|api/narratives" dashboard/src/html/*.js`.
  The only client fetches of these three endpoints are at :5912, :5913 and :16328, so none is missed.
- `renderStats()` has exactly three call sites: :18539 (switchView), :21409 (popstate) and :21799 (fetchData full re-render).
  Command: `grep -n "renderStats" dashboard/src/html/*.js`. None of them is inside a loader callback.
  `loadIntelData` (:5932-5985) also avoids it on purpose: comment :5963 "A TARGETED chip rewrite (not renderStats() ...".
- routes: `/api/references` routes.js:533-536 (KV put :740); `/api/narratives` :538-541 (put :741); POST `/api/heartbeats`
  :557-567 (put :566); GET :570+; `/api/sync` puts `heartbeats` at :718. All as cited.
- stores: push-dashboard.sh:419-422 (.references-db), :424-427 (.narratives-db), :467-470 (heartbeats.json). push-dashboard.sh:77
  runs refresh-dashboard-metrics.sh, which runs scan-references.py at :34 under `set -euo pipefail` (push-dashboard.sh:13,
  refresh:5). A failed scan therefore aborts the push; it does not ship a stale file. push-dashboard.sh:80-84 runs extract-heartbeats.py.
  `.githooks/post-commit:34-45` runs extract-heartbeats.py, then sync-heartbeats.sh (POST /api/heartbeats, sync-heartbeats.sh:97).
- every publish path goes through push-dashboard.sh: deploy-dashboard.sh:863, end-session.sh:1744, start-session.sh:1101/1103,
  Makefile:300/881/896. deploy-dashboard.sh:51 also runs refresh-dashboard-metrics.sh itself.
- MAPPER ERROR (does not change the verdict): "generate-narratives.py (LLM; no lifecycle caller)" is false. It is called by
  `make superend` (superend-session.sh:856, Phase F), `make supersession` (Makefile:292) and `make regenerate` (Makefile:872).
  `make end` only evicts (end-session.sh:376). It is still true that no push path regenerates .narratives-db. Its last commit is
  351245c01 (2026-10-05), and its `generated` stamp is 2026-07-30T17:04:06Z.

## PL-2. Data freshness — NOT STALE NOW (CONFIRMED by independent recompute)

Live GET at 2026-10-07T01:05:52Z: references 2196107 B, narratives 748064 B, heartbeats 2697252 B. Files are
`scratch/vpl-live-*.json`. I recomputed with a Python port of the client algorithm (scratchpad plg_client.py, JS `Math.round`):
- live: n=583 (427 ref + 0 narrative + 156 heartbeat), mean 79.101, shown **79**. Without heartbeats: n=427, mean 76.988, shown **77**.
- fresh: `scan-references.py PhysProof scratch/vpl-references-db.fresh.json` (argv[2] is the output path, scan-references.py:147-150;
  "Scanned 459 files ... 427 plain-language glosses"), plus `extract-heartbeats.py --json` (stdout only, :313-315), plus the tracked
  .narratives-db. The result is identical: 583, 79.101, 79 / 77. `sha256sum -c scratch/vpl-stores.sha.before` showed
  .references-db, .narratives-db and heartbeats.json unchanged after the runs (all OK).
- Per-item diff, live vs fresh: 427 ref plain keys on both sides, 0 key differences, 0 value differences. 687 heartbeats on both
  sides, (label, plg.confidence) lists equal.
- Narratives: all 290 files carry a plain_confidence and all 290 are shadowed by a ref plain block, so they contribute 0, as the
  mapper said. The narratives store is 68 days old by its stamp, but today that has no effect on the number. It would matter only
  if a ref PLAIN block were deleted, which would un-shadow a narrative of July vintage.

---

# Adversarial verify — header stat "rigor" (s920)

Verifier: subagent, 2026-10-06 (~19:05 MDT). Target: the mapper claim (honesty-axioms.md F4) that the "rigor" pill is
stale, because no publish path re-runs the nine detectors that `.rigor-suite.json` adds up. Findings are appended one at a time.
Scratch: `scratch/vr-rigor/`.

## R1. Client lines — CONFIRMED (two line numbers off by about 2)

- Pill: `dashboard/src/html/client-app.js:8257-8263`. :8257 gates on `intelData.rigor_suite.detector_count`, :8259 reads `actionable`,
  :8260 reads `by_severity.critical`, and :8262 renders `actionable/detector_count`. Nothing in the pill reads `inputs`.
- Modal: `:4860` reads `rg = intelData.rigor_suite`. `:4873-4876` keeps the MAX `files_scanned` across detectors (`rgScope`),
  and the subtitle shows it as "findings over N files". The `updatedLabel` is at **`:4899`** (the mapper wrote :4897):
  `relTime(rg.generated)`, which is the time the reports were added up.
- `grep -rn -E "stale_detectors|oldest_generated|files_scanned_min|newest_generated|live_lean_files" dashboard/src` returns no hits.
  No page or modal displays the `inputs` block.

## R2. Endpoint, store and producer — CONFIRMED

- `routes.js:548-551`: GET /api/intelligence returns KV `intelligence`. The only writer is `routes.js:744` (POST /api/sync `body.intelligence`).
  `grep -rn -E "[\"']intelligence[\"']" dashboard/src/api dashboard/src/index.js dashboard/src/lib` finds only these two lines.
  `grep -rln api/sync scripts .githooks Makefile` lists only push-dashboard.sh and deploy-dashboard.sh. In deploy-dashboard.sh the
  hits are a comment (:533) and the call to push-dashboard.sh (:863). The post-commit hook (`.githooks/post-commit:27,44`) calls only
  sync-nature.sh and sync-heartbeats.sh.
- `push-dashboard.sh:789-830` copies `.rigor-suite.json` verbatim into `intelligence['rigor_suite']`. `inputs` is passed through at `:818`.
- `rigor-summary.py`: `REPORT_PATH` is fixed at `:54`. `DETECTORS` `:57-86` is (key, label, script, report). `read_detector` `:166-202`
  only opens the report dotfile; the `script` field is a label and is never executed. `main()` writes `REPORT_PATH` at `:307`.
  The only subprocess in the file is `run_selftests` (`:257-268`), which runs `--self-test` and only when `--check-selftests` is passed.
- `_input_freshness` (`:208-254`, with the stale rule at `:241-248`) puts a key in `stale_detectors` only when
  `scope.metric == "files_scanned"` and `value < live_files`. It never compares `generated` with anything.
## F3. Regeneration list — CONFIRMED; no publish path skips the regeneration

Every cited line was read:
- `scripts/refresh-dashboard-metrics.sh:30` `python3 scripts/axiom-stratification.py || exit $?` (the file has `set -euo pipefail` at :5).
- `scripts/push-dashboard.sh:77` runs `bash scripts/refresh-dashboard-metrics.sh "$UNIVERSE_FILE"` under `set -euo pipefail` (:13).
  Nothing between :13 and :77 bypasses it. The only early exits are `skip_dashboard_sync` (:27-33), taken when
  DASH_URL or SYNC_KEY is missing or the URL is not https, and those exits ship nothing.
- `end-session.sh:408` (Phase A, `--json`, failure echoed as "(stratification unavailable)"); `:1744` Phase E push.
- `deploy-dashboard.sh:51` refresh, which aborts the deploy on failure (:51-55); `:863` push with REQUIRE_DASHBOARD_SYNC=1.
- `start-session.sh:598` (5g, waited at :744); `:1101`/`:1103` background push `|| true`.
- `session-loop.sh:275-276` runs deploy-dashboard.sh. The provenance-lag guard at :271 can SKIP the deploy entirely.
  That ships nothing, so it is not a stale ship.
- `Makefile:938` `stratification:`.
Callers of push-dashboard.sh that the mapper did not list, from `grep -rn push-dashboard scripts .githooks Makefile .claude`:
`superend-session.sh:906`, `start-parallel-session.sh:275`, `push.sh:69`, `Makefile:300/881/896`. All of them exec the same
script, so all of them pass through :77, and none skips the refresh. No `.githooks` file calls push-dashboard.sh.
Result: published_without_regen_by = [] is CONFIRMED.

## F4. The aggregate's inputs are all source files, so the "fresh stamp, stale inputs" trap does not apply

`scripts/axiom-stratification.py` derives the pill's two fields (the axiom list, and `level` per axiom) as follows:
- the list comes from `find_all_axioms()` (:286-356), a regex over the code view of the working-tree `PhysProof/**/*.lean`;
- the levels come from `classify_axiom()` (:359-545), which reads name, file, context and decl_text, plus four module-level sets
  loaded at import time from `PhysProof/Axioms/MathLibDebt.lean` (mathlib-debt and frontier lists),
  `PhysProof/Axioms/DegenerateStatements.lean` (a label only, :195-199) and `.refuted-axioms.json` (:210-233).
- `.refuted-axioms.json` is a hand-maintained tracked registry (last commit e844da3bc, s919; no generator writes it:
  `grep -rln refuted-axioms.json scripts` lists only readers).
- `.sorry-db` and `.contagion-db` feed only `trust_scores` and the node stats (:734-736). They do not feed the pill's count or bar.
So no cached intermediate sits between the source and the pill. A regeneration is a full re-measure.

## F5. Residual (1) of the mapper, regex census vs kernel census — checked: the regex ledger is complete for authored axioms

`.axiom-closure-census.json` is a Lean.collectAxioms sweep, generated 2026-10-07T00:16:14Z. Its `lean_max_mtime` is 18:09:57 MDT,
and `find PhysProof -name '*.lean' -newer .axiom-closure-census.json` is empty, so it is current.
- All 133 ledger names match a census carrier key, by exact match or dot-suffix: 0 unmatched.
- 35 census carriers are not in the ledger: `sorryAx`, plus 34 compiler-generated `*._native.native_decide.ax_1_1`
  auxiliaries (ItFromBit gap-correctness checks). They are not authored `axiom` declarations, and the kernel-trust
  detector covers them (detect-kernel-trust-extension.py), so leaving them out of the "named axioms" pill is a
  scope choice, not staleness.
- The census is regenerated only by end-session.sh:457, start-session.sh:647 and `make axiom-carriers` (Makefile:1508),
  never by refresh-dashboard-metrics.sh. It feeds only `dependents` (push-dashboard.sh:591-650) in the axiom
  simulator and modal, not this header pill. So that lag cannot move the header number. (Whether a stale census
  makes the simulator's dependents panel lag is out of scope for this header audit.)


## HB-4. The gap is reachable, by design, on every heartbeat emit (CONFIRMED by code; one instance reconstructed)

- KV `intelligence` has exactly one writer, `routes.js:744`, inside /api/sync. `grep -rln api/sync scripts .githooks Makefile` lists only
  push-dashboard.sh, plus a comment in deploy-dashboard.sh. KV `last-sync` is written only at `routes.js:762`, also inside /api/sync.
- Both fast paths, `emit-heartbeat.sh:290` and `.githooks/post-commit:44`, go through `sync-heartbeats.sh:97` and then POST /api/heartbeats,
  which writes only KV `heartbeats` (`routes.js:566`).
- So after any heartbeat emit, these show the new entry: /api/heartbeats, /heartbeats.xml (`routes.js:1309`), and the /live frame's
  "latest #L+1" (`client-app.js:16366-16369`). These stay at the previous value: the header pill count, its title's svg_count, and the
  stat tip's "Latest #L" (`client-app.js:4977-4996`). They catch up at the next push-dashboard.sh, which comes from make end Phase E
  (`end-session.sh:1744`), start-session (`start-session.sh:1101/1103`), make deploy (`deploy-dashboard.sh:863`), the Makefile targets at `:300/:881/:896`,
  or loop_publish.
- Reconstructed instance for heartbeat #688. The `.sync-heartbeats.log` line is `2026-10-06T23:57:15Z OK` (emit-heartbeat). The heartbeats.md date-line
  reads 17:57 MDT, and the post-commit re-sync is `2026-10-07T00:11:57Z OK` (commit 279f6d45f, 18:11:45 MDT). The next full sync
  was s919 make end. Its phase_d line is logged at 18:19:43 MDT (`JOURNAL/activity.log:4864`), and the push itself has no log line.
  The s920 start push followed; live `lastSync` = 2026-10-07T00:32:43.688Z.
  So the lag window was at least about 22 minutes, from 23:57:15Z to some time after 00:19:43Z. UNCHECKED: whether an unlogged
  full push landed inside it. push-dashboard.sh writes no log of its own (`grep -n 'LOG\|\.log' scripts/push-dashboard.sh` prints nothing).
- In interactive sessions the window has no upper bound: heartbeats are hourly, and a full push happens only at session start or end and
  on explicit deploys. In the autonomous loop the window is bounded by the iteration length, because loop_publish runs make deploy.
- It is not stale right now (HB-3): the last fast-path POST (00:11:57Z) came before the last full sync (00:32:43Z).

----
# Adversarial verify — header stat "honesty" (s920)

Verifier: separate subagent, 2026-10-07T01:0xZ. Target: mapper claim (honesty-axioms.md F3) that the honesty pill
is regenerated only at make end and can go stale on every other publish path. Findings appended one at a time.

## H1 — cited chain checks out (client / endpoint / store / producer)
- Client `dashboard/src/html/client-app.js:8246-8251` (mapper said 8243-8248; off by 3, same block): reads
  `intelData.honesty_self_test.{detectors_passed,detectors_total,all_pass}`, renders `passed/total` + check/cross.
- Endpoint `routes.js:548-551` GET /api/intelligence -> KV `intelligence`; written only at `routes.js:744` from
  `body.intelligence`. Only `scripts/push-dashboard.sh` POSTs /api/sync with an `intelligence` body
  (`grep -ln intelligence scripts/*.sh scripts/*.py | xargs grep -ln api/sync` -> push-dashboard.sh only).
- Store shipped at `push-dashboard.sh:772-782` (includes `generated`, `cases`).
- Producer `scripts/test-honesty-detectors.py`: `REPORT_PATH` fixed at `:36`, written `:426`; detectors run
  `--root CORPUS_DIR --json` at `:266-275`; trust-factor fixture `:306-341`. No alternate-output flag.

## HB-5. The mapper's two fixes are each incomplete, and one is hazardous as worded

(a) Client fix, "prefer heartbeatsData.count when loaded". Neither condition holds on every route, and preferring it outright can make the pill older.
- `heartbeatsData` is fetched only by `ensureHeartbeats()` (`client-app.js:16397-16400`). That returns early unless `#hb-scroll` exists, so in practice
  only /live (`:17045`) and the Nature modal fetch it. On every other route it stays null, or keeps the copy from the last /live visit,
  because the 60 s TTL refresh (`:16226`, `:16318-16337`) runs only while the frame is mounted.
- The bad case: visit /live and cache N. Navigate to /graph. A full push then lands; `lastSync` changes, so `loadIntelData(true)` makes intel N+1
  (`:21537-21554`). A pill that prefers heartbeatsData would now show N, older than the intel value it replaced. The fix has to pick the
  summary with the later `generated` stamp. Both producers stamp from the same `extract-heartbeats.py` value, so ISO strings in the same
  format compare correctly.
- The pill also re-renders only through `renderStats()`. That runs in the full render path (`:21799`), not in the heartbeats fetch callback,
  so a fresh heartbeatsData would show only at the next full re-render, unless the callback does a targeted pill rewrite the way
  `refreshHardNowChip()` does at `:5967`.

(b) Worker fix, "have POST /api/heartbeats also patch intelligence.heartbeats_summary". Done as a read-modify-write of the ~1.39 MB
`intelligence` blob (live payload size: 1393414 bytes, scratch/vhb-live-intel.json), this races /api/sync, and so it races across seats.
A POST that reads `intelligence` just before or while a push-dashboard.sh /api/sync writes it, or reads an edge copy that is still stale
under KV's eventual consistency, puts back an older blob in full. That would roll back every other header stat that blob carries, which is
worse than the gap it fixes. (UNCHECKED in-session: actual KV propagation timing. The hazard follows from the RMW shape alone.)
Even the safe version does not reach an already-open page. The client re-fetches intel only when `last-sync` changes (`:21537`),
and the heartbeat POST does not touch `last-sync`, which it should not do, since `last-sync` drives the "⧖ last sync" pill at `:8272`.
## PL-3. Scope disagreement with the canonical metric — CONFIRMED. A side finding: two prose claims are false

- `python3 scripts/plg-confidence-metric.py --local` (prints only, no write) gives count 1638, mean 79.2, median 80,
  bands {faithful 94, good 1522, lossy 22, mnemonic 0}. By surface: heartbeats 156/84.9, narratives 290/75.5,
  lean_plain 427/77.0, journals 765/80.7. That reproduces the mapper's 1638 / 79.2.
  The pill counts lean_plain + heartbeats only (583). It drops journals, and it drops narratives through ref-shadowing.
  The two means agree today to the integer (79 vs 79.2), so this is a scope and denominator difference, not a wrong value.
- The pill never uses this script. `grep -n plg scripts/push-dashboard.sh scripts/refresh-dashboard-metrics.sh scripts/deploy-dashboard.sh`
  has no hits. `git log -S plg-confidence -- scripts/push-dashboard.sh` and `git log -S plg_confidence -- scripts/push-dashboard.sh dashboard/src`
  are both empty: the store was never shipped. The live /api/intelligence (`scratch/vpl-live-intelligence.json`) has no key containing "plg" or "plain".
- So two pieces of prose are false. The script's docstring says "Outputs `.plg-confidence.json` (rides the dashboard sync)"
  (scripts/plg-confidence-metric.py:16). The Makefile comment says "...and rides the dashboard sync, so the public PLG stat showed
  mean 45.2" (Makefile:404-405). The only writer is `make plg-coverage` (Makefile:410-412). The tracked file on disk has count 1605
  (stamp Oct 5 10:14), against 1638 fresh. It is stale, but nothing publishes it.

## H2 — the mapper's input list is incomplete (12 inputs + corpus, not 10 + corpus)
- Manifest scripts (`test-honesty-detectors.py:107,122,142,166,183,196,209,224,246,319`): detect-conditional-form,
  detect-axiom-discharge, detect-exfalso-vacuous, detect-vacuous, detect-unused-hypothesis,
  detect-totalised-operator-axiom, tautology-audit, detect-degenerate-witness, lint-name-claim, trust-factor.
- MISSED: `scripts/test-honesty-detectors.py` itself (the expected-positive/negative/severity manifest lives in it,
  `CORPUS_MANIFEST` at `:104`), and `scripts/_lean_decl_re.py`, imported by 9 of the 10 detectors
  (e.g. `detect-conditional-form.py:41`, `detect-axiom-discharge.py:46`, `lint-name-claim.py:105`,
  `trust-factor.py:135`). A regex change in that shared module is the single most likely way to regress
  many detectors at once. Any input-hash fix must cover these two files too.

## HB-6. Aside (not the mapper's gap): a cross-seat full sync can roll heartbeats back. UNCHECKED whether it has happened

`/api/sync` overwrites KV `heartbeats` (`routes.js:723`) and `intelligence` (`:744`) with whatever this seat's heartbeats.md holds.
push-dashboard.sh regenerates heartbeats.json from it (`:80-84`) and has no behind-remote or count-regression guard:
`grep -n 'behind|rev-list|regress|origin/main|@{u}' scripts/push-dashboard.sh` finds no such check. If the Mac seat emits #N+1, which its
fast path publishes, and the Linux seat then runs a full push before pulling, both /api/heartbeats and the pill go back to N.
This is a regression rather than a lag, and no fix to the fast path closes it. It needs a monotonic guard: the worker refuses a smaller
`count`/`latest_label` unless forced, or push-dashboard checks `git rev-list HEAD..@{u} -- heartbeats.md` first.
I did not check whether this has ever happened.

## H3 — regenerators: make end confirmed; one citation wrong; no publish path the mapper missed regenerates it
- `scripts/end-session.sh:470` is top-level (not inside any `$SKIP_REDUNDANT`/warm branch; the branches in
  `:181-355` all close before it), so it runs on both cold and `--warm` make end, before Phase E push `:1744`.
- Citation fix: `Makefile:1354` is in target `honesty:` (`:1334`), not `integrity`. `make integrity` (`:389`)
  regenerates via `honesty-self-test` in `INTEGRITY_CHECKS` (`:387`) -> `:1270`. `make test` `:507` -> `:1270`.
- Searched every place that could run the producer: `grep -rln 'test-honesty-detectors|honesty-self-test'
  scripts Makefile .githooks .claude/hooks .claude/settings.json dashboard/src` -> only end-session.sh,
  push-dashboard.sh (ships, does not run), Makefile, and four files that mention it in comments/strings
  (detect-degenerate-witness.py:124, audit-the-audits.py:150, rigor-summary.py:13, atlas-gloss-gen.mjs:30).
  `.githooks/pre-commit` / `post-commit` run check-bound-widening / extract-heartbeats only.
- `scripts/refresh-dashboard-metrics.sh:1-39` (whole file read): 19 producers, none is the self-test.
- Confirmed NOT regenerating: push-dashboard.sh, refresh-dashboard-metrics.sh, deploy-dashboard.sh (`:51`
  refresh, `:863` push), start-session.sh (`:1101/:1103` push), session-loop.sh, `make sync` (`Makefile:896`),
  the regen target at `Makefile:881`, `Makefile:300`, `start-parallel-session.sh:275`.

## H4 — MISSED BY MAPPER: `make superend` is a CLOSE-OUT path that never runs the self-test, then pushes and deploys
- `Makefile:312-313` `superend:` runs only `scripts/superend-session.sh`; that script never calls end-session.sh
  (its `end-session.sh` mentions are comments, `:4`, `:237`, `:1158`) and never runs test-honesty-detectors.py
  (not in the grep of H3). Its Phase B honesty block (`superend-session.sh:560-592`) runs detect-unused-hypothesis,
  classify-proof-kind, emit-honesty-events, but not the self-test, then marks `"honesty audit refreshed"` (`:623`).
  It then pushes (`:906`) and deploys (`:916`, `:935`).
- `docs/SESSION-PROTOCOL.md:191` says superend does "Everything `make end` does plus full integrity". For this store
  that is false. So a session closed via superend leaves the store certifying the previous make end's detector
  code for the whole next session too (its start-session push ships it again), not just mid-session.
- Usage: no evidence of a recent superend run (no `/tmp/*superend*.log`; session-loop.sh has no superend call;
  no `superend` in JOURNAL/session-85x..91x.md except s905's file list). Reachable, apparently rare.
## F6. Client race (mapper residual 2) — OBSERVED, not just plausible. The pill can be ABSENT after first load

Code (confirmed): `loadIntelData` success branch `client-app.js:5945-5970` swaps `intelData` and calls
`_mergeIntel*`, a graph re-render (when currentView is graph) and `refreshHardNowChip()`. It never calls `renderStats()`.
`renderStats` (:7937) has no memoisation and is called only at :18539 (view switch), :21409 (popstate), and
:21799 (fetchData full-render path, i.e. a poll with a sync, sessions or non-incremental events change).
On first load, the intel fetch is deferred to idle (`:8820` in renderGraphView, `:22676` top level, rIC timeout 3000/1200 ms),
while the state comes from the head preload (`:21505-21511`). Nothing orders intel before the first renderStats.

Browser runs on the LIVE site (headless Chrome via CDP; my probe is the mapper's probe.mjs plus optional
Network.emulateNetworkConditions / CPU throttle and an axioms-pill value read; script in my session scratchpad
`vh/probe-throttle.mjs`; outputs under `scratch/vh-cdp-*.json`). GET only.
| run | throttle | intel landed | renderStats calls | axioms pill at end |
|---|---|---|---|---|
| / (graph), 30 s | none (4 Chromes running concurrently) | 3493 ms | 1 (1687 ms, intel=false) | **ABSENT**. honesty, rigor, pillars, sources and heartbeats pills also absent; label "closed (tracked)" |
| / (graph), 90 s | 4 Mbit/s 40 ms, CPU x4 | 3979 ms | 1 (6100 ms, intel=true) | present, "133" (45/19/68/1) |
| /progress, 90 s | 4 Mbit/s 40 ms, CPU x4 | 4004 ms | 1 (6147 ms, intel=true) | present, "133" |
Reading: on a slow link the 3.2 MB state lands late, so the idle-deferred intel wins. On a fast link the state can land
and render BEFORE the idle intel fetch even resolves, and then nothing re-renders the header. Two lite polls
followed in the 90 s windows (`&lite=1` at ~33 s and ~63 s), and neither called renderStats. The early-return at
:21676 (`!syncChanged && !eventsChanged && !sessionsChanged && newData.lite`) is taken, so an ABSENT pill
stays absent until the next push, sessions change or view switch. Between sessions that can be hours.
The mapper's 4/4 "intel first" (margins of 100-300 ms) and my 1 flip show the order is a race, not a guarantee.


## H5 — two mapper statements are overstated
- loop_publish is not a stale path in practice: `session-loop.sh:713` runs `end-session.sh --warm` (which runs the
  self-test at `:470`) and only then `loop_publish` (`:727`; second site `:906`). It ships a just-regenerated store.
- "The pill and its payload show no ... age": the payload DOES carry `generated` (`push-dashboard.sh:776`) and the
  click-through modal renders it: `client-app.js:4784` `updatedLabel: relTime(hs.generated)` -> `:245`
  "Updated ...". Only the pill omits it. Either way an age cannot reveal this gap: the stamp is the time of the
  last run, and says nothing about whether inputs changed after it. The input hash is the right signal.

## HB-7. VERDICT: real = TRUE. Mapper's trigger is too narrow; the fix needs two corrections

The mapper's cited lines and values reproduce (HB-1, HB-3). I could not refute the gap. It is wider than the mapper stated:
the primary trigger is every `scripts/emit-heartbeat.sh` run (`:290`), with or without a commit, and the post-commit hook is a second
path. Both reach POST /api/heartbeats, which writes only KV `heartbeats`, while the pill reads KV `intelligence`, written only by
/api/sync. Every heartbeat therefore opens a window, which was at least about 22 min for #688 and has no bound in an interactive session,
where /live, /api/heartbeats and /heartbeats.xml show #L+1 but the pill's count and svg_count, and the stat tip's "Latest #L",
show the previous value. The window closes at the next push-dashboard.sh. It is not stale now.

Smallest fix that closes it for every publish path, with no read-modify-write of the intelligence blob:
1. `dashboard/src/api/routes.js:557-567` (POST /api/heartbeats): after the size check, `JSON.parse(rawBody)` and derive
   `{count: d.count ?? entries.length, svg_count: entries with non-empty svg, latest_label, generated}`. This is the same shape as
   `push-dashboard.sh:1086-1091`. Then `put("heartbeats-summary", ...)` alongside the existing `put("heartbeats", rawBody)`.
2. `routes.js:548-551` (GET /api/intelligence): fetch `heartbeats-summary` in parallel. When its `generated` is later than
   `data.heartbeats_summary.generated`, or that is missing, put it in place of `data.heartbeats_summary` in the response. Only the
   response changes, not KV. Every page load on every route then shows the newer of the two paths.
3. For pages already open, in `client-app.js` `fetchHeartbeats` success (`:16331-16335`): derive the same summary from `heartbeatsData`.
   If its `generated` is later than `intelData.heartbeats_summary.generated`, assign it and rewrite the pill in place. The pill needs an id;
   follow the `refreshHardNowChip()` pattern at `:5967`. An open /live page then catches up within the 60 s TTL. Open pages on other routes
   still wait for the next full push or a reload. To close that too, add the ~100-byte `heartbeats-summary` to the lite /api/state response
   (optional, and larger).
Do not "prefer heartbeatsData" outright, because it can be older (HB-5a). Do not patch the intelligence blob in place, because of the RMW race (HB-5b).
Separately, a cross-seat full sync can roll back both stores (HB-6, UNCHECKED whether it has occurred).

## H6 — not stale now (live == disk == fresh)
- Live: `curl -s https://physproof.thisness.us/api/intelligence` at 2026-10-07T01:03:50Z ->
  `honesty_self_test` = generated 2026-10-07T00:19:19.805417Z, 10/10, failed 0, all_pass true; per-case flagged
  4/7/4/38/3/2/22/6/3/5, all passed. Identical to the main-tree `.honesty-self-test.json`.
- Fresh (my own run, separate from the mapper's sandbox): copied `scripts/` and `tests/honesty-fraud-corpus/` into
  the session scratchpad, ran `python3 -I scripts/test-honesty-detectors.py` there -> 10/10 PASS, same 10 flagged
  counts, 0.88 s wall. Main-tree store mtime 2026-10-06 18:19:19.805 -0600 unchanged afterwards.
- Side effects of a run (touch marker, run, `find -newer marker`): only `REPORT_PATH` plus one
  `/tmp/trust-factor-test-*/trust-factors.json` (the mkdtemp at `:309`, never removed). No in-tree report clobbered.
- Inputs: `git status --porcelain` over the 12 input scripts + corpus + store -> empty; `find <inputs> -newer
  .honesty-self-test.json -type f` -> none. HEAD 50f5f1589 at 18:19:38 -0600, 19 s after the stamp.

## H7 — reachability from history: the lag is routine; a WRONG number has never been observed at commit grain
- Commits since 2026-08-01 touching any of the 12 inputs or the corpus: 8 (`git log --since=2026-08-01 -- <inputs>`).
  In 8/8 the store was NOT in the same commit; the committed store at that commit predated the input change.
  Windows until the next store commit: 05393b6a8 (s904, store from 2026-09-09) 2 min; 8a832248e 6 min;
  1fcfd15ae 10 min; 2568f3104 18 min (Mac line; store from 2026-09-22); 8f2def84a 19 min; b4bd90f71 ~1.4 h;
  dfd1e0ae0 ~1.8 h; 359824855 (s849) -> b6faccbb0 (s850) ~20 h, spanning a session boundary. Any
  start-session push or make deploy in those windows shipped a verdict about older detector code. Whether
  one happened is UNCHECKED (deploys are not in git).
- But the VALUE never differed: all 723 committed versions of the store are all-pass (455x 5/5, 10x 6/6, 46x 7/7,
  212x 10/10). Each total change (fc1e44b20 ->6, e260ffb2c ->7, f18c1e9d0 ->10) was committed in the SAME commit as
  the manifest change. A red verdict cannot reach a commit: end-session.sh:477-480 + :652-656 make it
  INTEGRITY_CRITICAL, which skips Phase D (`:1592-1595`, COMMIT_OK=0) and therefore Phase E (`:1725-1727`).
- So the reachable failure is narrow: a detector or `_lean_decl_re.py` edit that regresses the corpus (or a
  manifest edit) followed by a mid-session `make deploy` / `make sync` / start-session push / superend, before the
  next make end. The pill then reads green for a red tree. Mid-session deploys are standing practice
  (memory feedback_auto_deploy_on_smoke), so the precondition is ordinary; the regression itself has no recorded
  instance.

## R3. No publish path re-runs the nine detectors — CONFIRMED, plus one path the mapper missed

- Callers of the aggregator: `grep -rn "rigor-summary" scripts .githooks Makefile .claude dashboard/src` (excluding the script itself) finds
  only `end-session.sh:428`, which runs unconditionally in Phase A, plus two prose mentions in client-app.js (:4911, :4962).
- Callers of the nine detector scripts: for each `detect-*.py`, `grep -rln` over scripts/.githooks/Makefile/.claude/hooks
  returns only the Makefile, rigor-summary.py (labels), audit-selftest-coverage.py, and docstring or import references. I checked the non-Makefile hits:
  - `build-proof-atlas.py:1409` runs detect-empirical-slack with `--root PhysProof --json`. Corpus mode prints and
    writes nothing (`detect-empirical-slack.py:1672` `if not corpus_mode`). The atlas refreshes in memory only (`:1395-1398`), so the tracked report is never rewritten.
  - axiom-stratification.py:48, axiom-dependency-matrix.py:44 and detect-conclusion-defeq-axiom.py:78 import kernel-trust as a
    module for its helpers. None of them calls its main(), so none writes the report.
- The Makefile runs the detectors only from `rigor` (:1514-1530; note that `make rigor` itself does NOT run rigor-summary.py), the single targets
  (:1411-1464), and `rigor-gate` / `rigor-gate-advisory` / `construction-tautology-gate` / `kernel-trust-gate`, which are INTEGRITY_CHECKS members (:387).
  `rigor-selftest` (:1574, called from :518) uses `--self-test`, which returns before any report write in all nine detectors.
- `make integrity` is called by no lifecycle script: `grep -rn -E "make (-[a-zA-Z-]+ )*integrity\b|MAKE\)? integrity|make rigor|rigor-gate" scripts .githooks .claude`
  finds only prose. The start-session integrity list (`start-session.sh:417-420`) contains none of the nine.
- Publish paths, all ending in `push-dashboard.sh`, the sole POSTer:
  - `push-dashboard.sh:77` calls `refresh-dashboard-metrics.sh`, which runs no detector from the nine and not rigor-summary (I read the whole file, lines 21-40).
  - `deploy-dashboard.sh:51` calls refresh, then `:863` calls push.
  - `start-session.sh:1101/1103` runs a background push.
  - `end-session.sh:1744` (Phase E push) runs after the :428 re-sum of the old inputs.
  - `session-loop.sh:276` calls deploy-dashboard.
  - **Missed by the mapper:** `superend-session.sh:906` (push) and `:916` (deploy). `make superend` never runs rigor-summary.py at all (grep: no hit), so on that path even the aggregate stamp is not refreshed.
- The comment at `end-session.sh:422-427` says "Aggregating after the detectors above have refreshed keeps the pill honest". The detectors above it
  are axiom-stratification, conditional-form and similar, not the nine. The comment describes a refresh that does not happen.

## R4. Live value vs fresh value — STALE NOW (CONFIRMED, reproduced independently)

- Live: `curl -s https://physproof.thisness.us/api/intelligence -o scratch/vr-rigor/live-intel.json` at 2026-10-07T01:06:18Z.
  `rigor_suite`: generated 2026-10-07T00:19:07Z, actionable **35**, detector_count 9, total 699, by_severity {0c, 35h, 142m, 108l, 414i}.
  `inputs`: oldest 2026-07-30T01:22Z, newest 2026-10-06T01:10Z, files_scanned_min 342, max 457, live_lean_files 459, and 8 stale_detectors
  (every detector except measurement-hygiene). The tracked `.rigor-suite.json` on disk, committed in 50f5f1589, matches field for field.
- Fresh: I built my own sandbox, separate from the mapper's hst-sandbox: `scratch/vr-rigor/sb/` = cp -r of scripts/, PhysProof/ and .sorry-db,
  plus tests/honesty-fraud-corpus. While I worked, a concurrent session added the untracked `PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean`
  (19:07). I removed it from the sandbox so the tree equals HEAD: `git diff --quiet HEAD -- PhysProof scripts` is clean, and the sandbox has 459 .lean files.
  I ran each detector as `python3 -I scripts/<det>.py --summary`, which is the Makefile recipe (all rc=0), then `rigor-summary.py --summary`:
  **`Rigor suite: 40 actionable (0 critical / 40 high) over 9 detectors · 737 findings total`**. All 9 scopes cover 459 files, and stale_detectors is [].
- Per detector, fresh vs live (actionable/total):
  - measurement-hygiene: 7/69 vs 5/51
  - unfalsifiable: 2/51 vs 2/49
  - construction-tautology: 1/366 vs 0/364
  - conjunct-independence: 0/33 vs 0/12
  - orphan-premise: 12/69 vs 10/58
  - phantom-enforcement: 1/36 vs 1/31
  - dimensional (16/117), empirical-slack (0/42) and kernel-trust (1/29) are unchanged.
  
  This matches the mapper's fresh_local_value exactly.
- The delta comes from the corpus, not the detectors: every detector script's last commit (2026-07-27 to 2026-08-20) predates its report's `generated` stamp.
  `find PhysProof -name '*.lean' -newermt 2026-10-06T01:10:22Z | wc -l` gives 50, and 152 files are newer than the measurement-hygiene report.
- Tracked stores untouched: `sha256sum -c scratch/vr-rigor/sha.before` reports OK for .rigor-suite.json and all nine reports.
- Timing (measured, which closes the mapper's UNCHECKED item): running the nine sequentially takes 8.0+1.3+10.7+8.4+8.4+11.9+2.8+9.5+7.8 = **68.8 s**,
  and the aggregator takes 0.12 s. Run in parallel, the slowest single detector is 11.9 s.

## H8 — smallest fix that closes it on every publish path
- Single choke point: KV `intelligence` is written only from push-dashboard.sh (H1), and push-dashboard.sh runs
  `refresh-dashboard-metrics.sh` at `:77` under `set -euo pipefail` (`:13`). make end Phase E (`:1744`), superend
  (`:906`), start-session (`:1101/:1103`), make deploy (`deploy-dashboard.sh:863`, plus `:51`), make sync
  (`Makefile:896`), `Makefile:300/:881`, start-parallel-session (`:275`), the loop, and the Mac seat all go
  through it. One line there covers all of them.
- Add to `scripts/refresh-dashboard-metrics.sh` (anywhere; it reads only the corpus, ~0.9 s, no in-tree side effects
  per H6):
  ```
  # Honesty self-test: the pill must certify the detector code being published.
  # Exit 1 = report written with a red verdict, which must still publish; >1 = no fresh report.
  hst_rc=0; python3 scripts/test-honesty-detectors.py --quiet || hst_rc=$?
  [ "$hst_rc" -le 1 ] || exit "$hst_rc"
  ```
  Prefer this to the mapper's `|| true`: `|| true` fails OPEN on exit 2 (corpus missing, `:397-399`) or a crash,
  silently shipping the old store; `|| exit $?` (the file's usual style) would wrongly abort a push whose verdict
  is red. Exit codes from `main()`: 0 all pass, 1 any fail (`:449`), 2 corpus missing (`:399`).
- Side cost: the store is tracked, so make end's Phase E run rewrites `generated` after the Phase D commit and
  leaves the file `M`, as already happens for the other tracked stores refresh rewrites (`.axiom-stratification.json`,
  `.progress-observatory.json` are `M` in this tree now). A deploy also runs it twice (`:51` and via `:863`).
- Separate, outside the header scope: superend's own commit (`superend-session.sh:794`) still records an
  un-rerun store and has no red-verdict gate; add the end-session.sh:470-480 + :652-656 block to superend Phase B,
  or correct `docs/SESSION-PROTOCOL.md:191`.

## VERDICT (honesty) — REAL, narrow; not stale now
- Mechanism confirmed: only make end (`end-session.sh:470`) and manual `make honesty`/`honesty-self-test`/`integrity`/`test`
  regenerate the store; every other publish path ships the disk copy. Mapper missed `make superend` (H4), which closes
  a session, pushes and deploys without ever running the producer. Mapper's input list missed the producer's own
  manifest and `_lean_decl_re.py` (H2). Two statements overstated (H5).
- Reachable in practice: 8/8 input-changing commits since 2026-08-01 left the store older than its inputs for 2 min
  to ~20 h (H7), and mid-session deploys are routine. Impact is narrow: the number shown has never been wrong at any
  commit (723/723 all-pass), and it can only be wrong after a detector regression or a manifest edit.
- Live = disk = fresh = 10/10 now (H6).
- Fix: H8, one guarded line in refresh-dashboard-metrics.sh.

## R5. Hole in the staleness disclosure — CONFIRMED, and it bites now

- The scope keys `read_detector` accepts (`rigor-summary.py:200-201`) are files_scanned, measurements_parsed, proof_decls_scanned,
  type_formers_found, escape_sites and theorems_scanned. The measurement-hygiene report's `stats` has none of them: its keys are records_parsed,
  literal_field_sites, findings_total and so on (checked with python on the tracked file). So its `scope` is None, and `_input_freshness` (`:241-248`) can never list it.
- That report is dated 2026-09-01T18:24Z and has moved from 5 to 7 high on HEAD (R4). So 2 of the 5 hidden actionable findings come from the one detector the
  disclosure cannot flag. A consumer reading `stale_detectors` would wrongly trust that row.

## R6. Side finding (not in the mapper's claim): the stale 0 hides a red strict integrity gate

- In the sandbox (HEAD tree), `python3 -I scripts/detect-construction-tautology.py --gate --summary` returns **rc=1**:
  "366 (87 undisclosed [1 high] / 279 disclosed)". The high finding is `isOpen_cexP` at `PhysProof/Geometry/FiberBundle/GaugeTransformation.lean:959`
  (undisclosed). That file last changed in e844da3bc (s919, 2026-10-06T17:56-06:00), after the tracked report's 2026-10-06T01:10Z stamp.
- `construction-tautology-gate` is a STRICT member of INTEGRITY_CHECKS (`Makefile:387`, comment at :1443-1451). So `make integrity` on HEAD would go red,
  while the header and modal show construction-tautology as 0 actionable. I did not run `make integrity` (read-only rules), so the claim that it would go red is UNCHECKED end to end.
## PL-4. Independent browser probe — the display gap is CONFIRMED, and it lasts longer than the mapper measured

I wrote my own probe (scratchpad `vpl/probe2.mjs`; raw output in scratchpad `vpl/out-{live,progress,roadmap}.json`). It loads the
LIVE site in headless Chrome. It does not wrap renderStats. Instead it samples the DOM for the `plain-lang` pill every 2 s and logs
every /api/ request through CDP Network. Then it calls the page's own `navigateTo(view)`, which is what a tab click runs. All
requests were GET. The only client POST, `client-app.js:21268`, is a user button. The live inline client matches the source:
`curl /progress` gives 2203401 B, and the snippets from :8287, :5921, :16399 and :5963 appear verbatim. renderStats has the same 3 call sites.

Run 2026-10-07T01:09Z, during active session 920:

| load | inputs landed (ms) | samples | pill |
|---|---|---|---|
| /live, 45 s | refs 3082, narratives 2974, heartbeats 3770 | t=2.4 s, t=4.4 s: ref/nar/hb all true, pill null | ABSENT for 45 s, 8 lite polls at 5 s |
| /progress, 100 s | refs 2337, narratives 2177, heartbeats never | t=2.4 s: pill null | ABSENT for 100 s, polls at 31/61/91 s |
| /roadmap, 100 s | refs 2789, narratives 2679, heartbeats never | pill null | ABSENT for 100 s |

In-page navigation afterwards (`navs`):
- /progress then navigateTo('roadmap'): **77/100, n=427**. Then navigateTo('live'): **77/100, n=427**, although heartbeats were then
  fetched (103970 ms). The reason: navigateTo calls renderStats (:18539) BEFORE renderCurrentView, and renderCurrentView is what calls
  ensureHeartbeats. Then navigateTo('progress'): **79/100, n=583**.
- /live then navigateTo('progress'): 79/100, n=583. Then navigateTo('roadmap'): 79/100, n=583.
- /roadmap then navigateTo('papers'): 77/100, n=427.

So the same /live route showed 77 (reached from /progress), and on a direct load it showed nothing. /progress showed 79 or 77
depending on whether /live had been visited earlier in the tab. The number depends on NAVIGATION HISTORY, not only on the route.
That is stronger than the mapper's "77 on /progress, 79 on /live".

Why the polls did not repaint it: on non-live views the poll is 30 s (`_pollDelay` :22695-22704). A lite tick with no
sync, session or event change takes the early return (:21677-21683), and no event arrived during the window. The last live event was
01:05:23Z (`scratch/vpl-live-state-lite.json`), and the probes ran 01:09-01:11Z. In this session events arrive every ~1-12 min.
So on a fresh load the pill is absent until (a) the user clicks a tab, (b) a new event lands while the view is not /live, or the
/live feed takes the non-incremental branch (:21689), or (c) a push. Between sessions, (b) and (c) do not happen, so the
pill stays absent for as long as the tab is open without navigation. The mapper's "25-30 s" is a lower bound, not the extent.

## PL-5. A further mode the mapper missed (code-reasoned; live occurrence UNCHECKED): a long-open tab never refetches refs/narratives

- `loadPanelData` fetches each input only `if (!refData)` / `if (!narrativeData)` (:5912-5913). Nothing ever resets them:
  `grep -n "refData = null\|narrativeData = null"` returns only the declarations :5928-5929. The comment at :21500 cites a
  `_refetchPanelData` that does not exist; grep finds only that comment.
- The post-push path (`heavyStale`, :21540-21556) force-refetches /api/intelligence only. So in a tab left open across a push
  that adds or edits Lean `/- PLAIN -/` blocks, every later renderStats shows the page-load ref glosses. That is genuinely old data,
  not absent data. `heartbeatsData` has a 60 s TTL (:16226) but is refreshed only by ensureHeartbeats on /live renders, or by the
  Nature modal.
- I did not observe this live, because no push happened during the probes. UNCHECKED empirically. The code path is unambiguous.

## R7. Verdict — REAL (CONFIRMED). The refutation attempt failed on every axis.

- I found no path, missed or otherwise, that regenerates the nine inputs before a publish (R3). The one path the mapper missed, `make superend`, makes things worse:
  it does not even re-sum the aggregate.
- The live value 35/9 differs from the HEAD value 40/9 (R4, reproduced independently). The gap is reachable on every publish:
  push-dashboard.sh is the only writer of KV `intelligence`, and it never runs the nine detectors.
- Precise gap: the pill and modal show `actionable` / `total_findings` from `.rigor-suite.json`. That file is a sum of nine tracked detector reports.
  No lifecycle or publish step rewrites those reports, so their age is the age of whoever last typed `make rigor` / `make <detector>` / `make integrity`;
  here that is 2026-07-30 to 2026-10-06T01:10Z, with 50 to 152 .lean files changed since.
  `end-session.sh:428` re-stamps the sum, which makes it look fresh. The only staleness signal is `inputs`, and it (a) is never rendered and
  (b) misses measurement-hygiene, which has no files_scanned scope (R5).

### Smallest wiring fix that closes it for every publish path

Every publish path reaches the KV through `push-dashboard.sh`, and push-dashboard.sh calls `refresh-dashboard-metrics.sh` unconditionally at `:77`, under `set -euo pipefail` (:13).
deploy-dashboard.sh also calls it at :51. So one edit, in that helper, covers make end, make superend, make deploy, the session-loop loop_publish,
the start-session background push, a manual push, and a Mac-seat push of its own tree.

1. `scripts/refresh-dashboard-metrics.sh`: after `classify-proof-kind.py` (orphan-premise reads `.sorry-db` statuses, `detect-orphan-premise.py:217`)
   and before `compute-universe-metrics.py`, add the nine Makefile recipes in the same fail-closed style:
   `python3 scripts/detect-dimensional-inconsistency.py --summary || exit $?` … through `detect-phantom-enforcement.py`, then
   `python3 scripts/rigor-summary.py --summary || exit $?`. Cost measured at 68.8 s sequential (R4). Keep the calls sequential: the test harness
   records the calls in order.
2. `tests/push-dashboard-prerequisites.py:147-151` pins the helper's exact ordered command list (`assertEqual(actual, commands + ['payload'])`),
   so the same 10 names must be inserted there, or the test goes red.
3. Optional belt and braces, not needed once (1) lands. In `_input_freshness`, also flag a row whose `generated` predates the newest PhysProof/*.lean mtime;
   that covers measurement-hygiene and any scope-less detector. The `end-session.sh:428` call then becomes redundant, but it does no harm.
   Rendering `inputs.stale_detectors` / `oldest_generated` in the pill (`client-app.js:8262`) and modal (`:4899`, which shows the aggregation time as "updated")
   protects only against a publish done outside push-dashboard.sh; R2 shows none exists.

### Corrections to the mapper's claim
- The modal's `updatedLabel` is at `client-app.js:4899`, not :4897.
- Missing from published_without_regen_by: `superend-session.sh:906/916`, which publishes without even the aggregate re-sum.
- The fix needs the paired `tests/push-dashboard-prerequisites.py` update, or the test goes red. Cost: 68.8 s measured, versus the mapper's "~1-2 min, not timed".
- Not in the claim, but surfaced by the fresh run: HEAD carries 1 undisclosed-high construction tautology (`isOpen_cexP`, GaugeTransformation.lean:959)
  that fails the strict `construction-tautology-gate` in the sandbox (R6). The stale pill hides it.
- UNCHECKED: the Mac seat's on-disk report ages (not observable from here); end-to-end `make integrity` behaviour (not run).
## PL-VERDICT — real = TRUE (a client render and fetch gap; NOT a publish-path gap)

Correction to my PL-4 line cite: the lite early return is :21676-21682, not :21677-21683.

Refutation attempts, and how each came out:
1. "Some publish path skips regeneration." Refuted. Every publish path runs push-dashboard.sh, which regenerates .references-db
   (refresh-dashboard-metrics.sh:34 under set -e) and heartbeats.json (:80-84). The post-commit hook regenerates heartbeats.json
   before it POSTs. .narratives-db is never regenerated on a push. superend, supersession and regenerate do run the LLM generator,
   contrary to the mapper, but the store contributes 0 values (290/290 shadowed).
2. "The live number is wrong." Refuted. Live and fresh are identical item by item: 583 glosses, mean 79.101, shown 79.
3. "The display gap is a probe artifact or too short to matter." Refuted. An independent DOM-sampling probe found the pill absent
   for 45 s on /live and 100 s on /progress and /roadmap, through 3 polls each, during an active session. Between sessions it
   stays absent until the user navigates. After navigation it read 77 (427 glosses) or 79 (583) depending on tab history. The same
   /live route showed 77 when reached from /progress.

Precise gap: renderStats is the only writer of the pill. It runs only on first full render, tab navigation, popstate, and
poll-detected sync/session/event changes. Its three inputs are fetched lazily and asynchronously AFTER the first render: refs and
narratives on idle; heartbeats only by /live's renderCurrentView, which runs after renderStats; or by the Nature modal. None of the
loaders re-renders it. So on every fresh load the pill is absent until an unrelated re-render. After that it shows the mean over
whichever inputs were in memory at that moment: 77 vs 79, with a tooltip denominator of 427 vs 583. In a tab left open across a push,
refs and narratives are never refetched (PL-5), so later renders reuse page-load data. Server data is current (stale_now = no).

Smallest wiring fix that covers every publish path. A bulleted list mixing "what", "where" and "why" wants a table; three facets
per step fit one row each:

| step | where | change |
|---|---|---|
| 1 | scripts/push-dashboard.sh, after the heartbeats_summary block (:1080-1093) | In the same heredoc, where `references` (:419-422), `narratives` (:424-427) and `heartbeats` (:467-470) are already loaded, already regenerated by :77 and :80-84, add `intelligence['plg_summary'] = {count, mean, ref_n, nar_n, hb_n}` using the pill's exact rule: ref plain.confidence; narrative plain_confidence only where there is no ref plain; heartbeat plg.confidence. Every publish path runs this, and routes.js:744 is the only writer of KV `intelligence`. |
| 2 | client-app.js:8287-8302 (and the modal recompute :5011-5030) | Read `intelData.plg_summary` instead of refData/narrativeData/heartbeatsData. Every route then shows the same number with no heartbeat download. |
| 3 | client-app.js loadIntelData success branch (:5948-5966) | Re-render the stats row when intel lands: renderStats(), or a targeted pill rewrite like refreshHardNowChip. This covers a late first landing and the post-push forced refetch (:21553). |
| 4 (optional, the one remaining path) | routes.js POST /api/heartbeats (:557-567) | The post-commit heartbeat sync (.githooks/post-commit:34-45 -> sync-heartbeats.sh:97) updates KV `heartbeats` but not `intelligence`. Patch `intelligence.plg_summary.hb_*` (and heartbeats_summary, the same F5 gap) from the posted entries. Without this step the heartbeat part lags by at most one push; each heartbeat moves the mean by about 0.01. |

On the mapper's fix: running `plg-confidence-metric.py` in refresh-dashboard-metrics.sh in its bare form WRITES the tracked
`.plg-confidence.json` on every push. It also silently changes what the pill measures, from 583 dashboard-surfaced glosses to 1638
including journals and double-counted narrative files. That is an owner scope decision, not wiring. If the owner picks the
canonical scope, call it as `--local` (stdout, no write) from push-dashboard.sh, not from the refresh helper.
(Correction to F6: the lite early return is at `client-app.js:21676`, not :21677. Checked with grep.)

## F7. Frequency of the race: 3 of 16 live loads left the axioms pill ABSENT, with no recovery inside the window

Runs were sequential, one Chrome at a time, unless noted. Outputs are in `scratch/vh-cdp-seq-*.json` and `scratch/vh-cdp-cpu6-*.json`.
| condition | runs | intel before 1st renderStats | pill absent at end |
|---|---|---|---|
| no throttle, single instance, / x5 and /live x3, 15 s | 8 | 8 (margins 123-478 ms) | 0 |
| network 4 Mbit/s plus CPU x4 (/ and /progress), 90 s; 1.44 Mbit/s 150 ms plus CPU x4 (/), 120 s | 3 | 3 | 0 |
| fast network, **CPU x6**, / x3 and /live x2, 25 s | 5 | 3 | **2** (/ run 3: renderStats 1638 ms intel=false, intel landed 10965 ms; /live run 2: renderStats 2220 ms intel=false, intel landed 3902 ms) |
| no throttle, but 4 Chromes running concurrently (F6 row 1) | 1 | 0 | **1** |
Mechanism: the top-level warm-up at `client-app.js:22676` is `requestIdleCallback(fn)` with NO timeout, and the
graph-view one at :8820 has a 3000 ms timeout. On a busy or slow CPU with a fast network, the head-preloaded state lands
and renders first. The idle callback fires late, and the intel that then lands repaints nothing in the header.
Whenever the pill was absent, all six intel-backed header pills were missing (12 pills instead of 18: axioms, honesty, rigor,
pillars shaped, sources, heartbeats). The headline pill's label also fell back from "closed (trust-weighted)" to
"closed (tracked)". That last one is a cross-slice observation; I did not compare its value (UNCHECKED).
Post-push variant: after a push the lite poll's own renderStats (:21799) draws the pill from the PREVIOUS intel. Then
`loadIntelData(true)` (:21553) and the full fetch (+80 ms, :21541) race. Intel starts first and is smaller (1.39 MB vs ~3.2 MB),
so it usually wins. If it loses, or the forced fetch fails (the catch at :5977-5980 does not retry), the pill stays one push behind
until the next push. NOT observed: I cannot trigger a push read-only (UNCHECKED).

## F8. Other channels that could make the number stale — all generic, none specific to this stat

- Two seats, last-writer-wins: each push regenerates from that seat's own working tree (F3). A push from a Mac checkout
  behind HEAD would publish its older count. The live hash now = 50f5f1589 = this HEAD (`git rev-parse HEAD`), and the
  live set = fresh set (F2). This is the generic /api/sync issue, already documented as publish-paths.md F12 and
  verify-publish-paths.md L8/L9. Nothing about it is specific to axioms.
- Fail-closed push leaves the old KV in place: if any producer in refresh-dashboard-metrics.sh fails, push-dashboard.sh aborts.
  start-session `|| true` (:1101). make end prints "(dashboard sync failed)" (end-session.sh:1799) and continues. The live
  value then stays at the last good push. This is also generic (it affects every stat) and is not observed now.
- Working-tree scan: the census reads uncommitted .lean edits, so a mid-edit push publishes a count AHEAD of the
  advertised git hash. That is not staleness. Re-checked at the end of this run: a concurrent agent now has uncommitted edits (`git status --short PhysProof/` shows Connection.lean, OsterwalderSchrader.lean and Reconstruction.lean modified, plus two new files). A second scratch re-run (`scratch/vh-axstrat.fresh2.json`; tracked store sha unchanged) still gives 133 with the identical set. The one `axiom` grep hit in the new files (HorizontalLiftChoice.lean:35) is docstring prose, and the code view drops it.

## VERDICT

- Data path (store -> KV -> /api/intelligence): mapper CONFIRMED. Every sync path, on both seats, runs
  `push-dashboard.sh:77 -> refresh-dashboard-metrics.sh:30 -> axiom-stratification.py`, fail-closed. That producer reads only source
  files (F4). Live = disk = fresh: 133, {2:45, 3:19, 4:68, 5:1} (F2). The kernel census confirms the ledger is complete
  for authored axioms (F5). Refutation of "no data staleness" FAILED.
- Client: the mapper's "latent, PLAUSIBLE" race is REAL and REACHABLE. It was observed in 3 of 16 live loads (2 of 5 at CPU x6), and each time
  the pill was ABSENT for the whole 15-30 s window with no self-repair (F6, F7). The post-push stale-by-one-push variant
  is UNCHECKED.
- real = true, for the client render-ordering gap only (absent pill; possibly one push behind). There is no publish-path gap.
- Smallest fix: one line in `loadIntelData`'s success branch, `client-app.js:5967`, right after `refreshHardNowChip();`:
  `try { if (appData) renderStats(); } catch (_) {}`. Every push already re-runs renderStats, so this adds one
  stats-row rewrite per intel load. It needs no publish-path change, and it also restores honesty, rigor, pillars, sources,
  heartbeats and the trust-weighted headline label. Optional hardening: give the :22676 rIC a timeout
  (`{ timeout: 1500 }`) so intel cannot be starved on a busy main thread. A retry on the forced-refetch catch (:5977)
  would close the post-push failure tail.
