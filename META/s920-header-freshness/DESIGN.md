# Header freshness: fix design (s920)

This is a design only; nothing has been implemented. It was written read-only against `/home/mischa/projects/PhysProof` at HEAD `50f5f1589`, which is also the revision the live data names.

**Requirement.** DIRECTIVES.md, "Dashboard freshness (session 920)" (working tree, around :333-345): "every path that publishes dashboard data regenerates the stores the header reads before it sends them, and a post-publish check compares the live header inputs with a fresh local derivation and says so loudly when they differ. Do not fix a stale header number by hand; fix the wiring that let it go stale."

**Approval.** CLAUDE.md General Principles say a design must be confirmed before it is implemented. §5.8 lists which edits the s837 blanket level-2 authorisation covers (DIRECTIVES.md:98-107) and which stay gated.

**Evidence.** Each gap is cited by its verifier record in this directory (`verify-core-counts.md`, `verify-empirical.md`, `verify-honesty-axioms.md`, `verify-physics-signature.md`, `verify-progress.md`, `verify-roadmap.md`, `verify-publish-paths.md`). Measurements I took for this design are marked **[m]** and listed in §7.

---

## 0. The design in brief

1. **One regeneration funnel.**
   - Every write of a KV key the header reads already goes through `scripts/push-dashboard.sh`. It is the only script that POSTs `/api/sync` (:1296), and it always calls `scripts/refresh-dashboard-metrics.sh` (:77).
   - That helper should regenerate every store the header reads. Today eight are missing: the census, pillars, rigor detectors, honesty, literature, axiom matrix, emission analytics, and ROADMAP AUTO-STATE. A ninth step, heartbeats extraction, moves into the helper from push-dashboard.sh.
   - The two slow producers get input-fingerprint skips, so the double call inside `make deploy` costs once.
   - The side writers go: the standalone `compute-universe-metrics.py` POSTs. After that the funnel is the only writer of header data, except heartbeats, which get their own small summary key.
2. **Producers that are wrong even when they run get fixed.** This covers build-status derivation, the census cache, rigor inputs, the pillar crash mode, the UTC stamp and the end-session session-id parse. Each publish also gets a provenance stamp: nonce, full revision, dirty flag and seat.
3. **One client repaint rule.** The stats row is repainted whenever a header input arrives or changes: intel, heartbeats, progress, roadmap, or a new sync. Age text keeps ticking. This closes the first-load race that most intel-backed pills share. It was observed live at 4x, 6x and 20x CPU throttle, and on a loaded machine (verify-core-counts, verify-honesty-axioms F1-F8).
4. **Ordering.** A pusher may not overwrite a live revision that is not an ancestor of, or equal to, what it publishes. This starts as a pusher-side check now. A worker compare-and-swap follows once the Mac seat runs the new script. Ten of the last 500 syncs were rollbacks or divergent overwrites (verify-publish-paths L1-L10).
5. **Proof after every publish.**
   - `scripts/check-dashboard-freshness.py` compares, for each stat, the **live** value against the **shipped** value against a value **re-derived independently** of the helper. It exits non-zero on any mismatch.
   - It blocks in `make deploy` and in every push (fidelity tier). It is loud but non-blocking in `make end` and the loop.
   - It is self-tested with planted-stale mutants.
6. **Cadence (opt-in).** A coalescing autosync runs when the tree moves (commit, merge, rewrite, a new session record). "Regenerate on publish" cannot help when nothing publishes: λ₂, S_vN, classical and K/decl were 8h25m behind HEAD on 2026-10-05 (verify-physics-signature).

---

## 1. (a) The single regeneration entry point

### 1.1 Why `scripts/refresh-dashboard-metrics.sh`, not `push-dashboard.sh`

- **It is already on every path that writes header KV.**
  - push-dashboard.sh:77 calls it unconditionally under `set -euo pipefail` (:13).
  - deploy-dashboard.sh:51 calls it before the atlas preflight (:58) and the bundle (:87), and again through the push at :863.
  - Every lifecycle caller reaches KV only through push-dashboard.sh: start-session.sh:1101/1103, end-session.sh:1744, superend-session.sh:906 (and its deploy at :916), deploy-dashboard.sh:863, session-loop.sh `loop_publish` (via deploy), start-parallel-session.sh:275, push.sh:69 and Makefile:300/881/896.
  - `.githooks/post-commit` syncs only nature and heartbeats.
- **Its contract makes it testable offline.** The file header (:2-4) says: "No credentials, network requests, or Lean builds." `tests/push-dashboard-prerequisites.py:146-152` already pins its exact command sequence and its fail-closed stop, and runs in `make test` (Makefile:533). A producer dropped from the helper therefore turns the build red.
- **It keeps the atlas and the header on one snapshot.** deploy builds the atlas from the same stores (comment :32-33). Today the header data and the atlas come from snapshots taken minutes apart (publish-paths note 9).
- **What push-dashboard.sh keeps** is only the work that needs payload assembly, credentials or the network: build status, the `plg_summary` aggregate, provenance, the ordering guard and the post-send fidelity check (§2.3).

### 1.2 Cost

The current helper takes about 55-60 s wall. On the s920 start-session push the first post-scan store, `.conditional-form-report.json`, was written at 18:31:30.1 local. sorry-scan alone takes about 9.9 s (verify-physics-signature). The last step, `.session-continuity.json`, was written at 18:32:12.9 [m: `stat` of the stores]. Payload assembly and the POST add about 30 s: heartbeats.json was written at 18:32:13.2 and live `lastSync` is 00:32:43.688Z, i.e. 18:32:43.7 local. A whole push takes about 85-90 s.

| Added step | Wall cost | Source |
|---|---|---|
| `axiom-closure-census.py`, cache hit | an mtime walk of the .lean tree (sub-second; exact time UNCHECKED) | axiom-closure-census.py:115-123 |
| `axiom-closure-census.py`, cache miss | **UNCHECKED**: one `lake env lean` over 21,981 declarations, `--timeout` default 900 (:367) | census store `scanned` [m] |
| `pillar-progress.py` | 0.47 s | verify-publish-paths (pillars) |
| 9 rigor detectors + `rigor-summary.py` | 68.8 s sequential; about 38 s CPU / 8.4 s wall in parallel; 0.12 s for the aggregator | verify-honesty-axioms R1-R7; verify-publish-paths (rigor) |
| `test-honesty-detectors.py --quiet` | 0.61-0.88 s | verify-publish-paths (honesty, rejected); verify-honesty-axioms H |
| `extract-literature.py --quiet` | 0.08 s | verify-publish-paths (sources) |
| `axiom-dependency-matrix.py` | 37.8 s | verify-roadmap B |
| `emission-analytics.py` | 2.58 s | verify-publish-paths S |
| `update-doc-state.py ROADMAP.md` | 0.08 s | verify-roadmap B |
| `envcheck.sh --fingerprint` (new mode) | about 0.53 s | verify-progress F |
| heartbeats extraction (moved from push-dashboard.sh:80-84) | already paid today | — |

**Net cost per push:**
- Unchanged inputs: about +5 s.
- After a Lean edit: about +50 s (rigor 8.4 s wall plus matrix 37.8 s), plus a census miss.
- `make deploy` runs the helper twice; with §1.3 the second call adds about 5 s.
- The start-session push runs in the foreground (start-session.sh:1101-1103), so its share lands on session start.

### 1.3 Input-fingerprint skip, for slow producers only

- **New shared module `scripts/_input_fingerprint.py`.** `fingerprint(spec)` combines two parts:
  - (path, size, mtime_ns) for each listed glob;
  - sha256 of the canonical JSON of each listed store, with volatile keys removed (`generated`, `generated_at`, `updated`, `timestamp`, `computed_at`).
- **New flag `--if-stale`.** The producer records `inputs_fingerprint` in its output. When the fingerprint has not changed, it exits 0 without writing.
- **Where it applies.**
  - **axiom-dependency-matrix.py.** Its inputs are PhysProof/**/*.lean (:263, :428, :739), the status projection of `.sorry-db` (:526) and `.contagion-db` (:567).
  - **Each rigor detector.** Its inputs are PhysProof/**/*.lean and the detector's own script, plus `.sorry-db` for orphan-premise (detect-orphan-premise.py:217).
- **Two consequences.**
  - A producer whose inputs are unchanged now leaves its tracked store byte-identical, so there is less churn after commits.
  - A checkout or merge bumps mtimes, so the fingerprint can trigger when nothing changed. That errs on the safe side.

### 1.4 New body of the helper (order matters)

```
 1  bash scripts/sorry-scan.sh                                        (:21, existing)
 2  python3 scripts/axiom-closure-census.py --publish-mode            NEW (§2.2 R1)
      exit 0 = current/cached; exit 4 = this tree cannot be measured → continue (disclosed);
      anything else → exit
 3-6 detect-conditional-form / -axiom-discharge / -exfalso-vacuous / -conclusion-defeq   (:22-25)
 7  classify-proof-kind.py --summary   (:26; now records census_current, §2.2 R2)
 8  effort-check.py --write-json .effort-summary.json                   (:27)
 9  export-module-import-graph.py                                       (:28)
10  extract-experiment-benchmark.py                                     (:29)
11  axiom-stratification.py                                             (:30)
12  pillar-progress.py > /dev/null                                      NEW (needs 1, 11)
13  compute-trust-weighted.py --summary                                 (:31)
14  scan-references.py                                                  (:34)
15  signature-registry.py --summary                                     (:35)
16  rigor-summary.py --refresh-stale                                    NEW (needs 1, 7; §2.2 R4)
17  hst=0; test-honesty-detectors.py --quiet || hst=$?; [ $hst -le 1 ] || exit $hst   NEW
18  extract-literature.py --quiet                                       NEW
19  compute-universe-metrics.py --local > "$METRICS_OUTPUT"             (:36)
20  build-decl-index.py                                                 (:37)
21  axiom-dependency-matrix.py --if-stale > /dev/null                   NEW (needs 1)
22  build-progress-observatory.py --output .progress-observatory.json   (:38)
23  build-session-continuity.py --output .session-continuity.json       (:39)
24  [ -f heartbeats.md ] && extract-heartbeats.py > /dev/null           MOVED from push-dashboard.sh:80-84, now fail-closed
25  emission-analytics.py --summary > /dev/null                         NEW
26  update-doc-state.py ROADMAP.md                                      NEW, LAST (reads 1, 7, 10, 11, 21, 24)
```

Every step ends in `|| exit $?` (fail closed), with two deliberate degrade-with-disclosure exceptions:

- **Step 2, census exit 4: the tree cannot be measured.** This covers three cases: a .lean is newer than its .ilean, `.lake-build.lock` is held, or the Lean query failed.
  - Why not fail closed: make end never builds (end-session.sh:880). Failing closed would block every close-out push after an unbuilt edit.
  - Instead, step 7 records `census_current=false` and the header says so (§2.6 C13).
- **Step 17, honesty exit 1: the report was written and the verdict is red.** The red verdict must still publish. Exit 2 (corpus missing, test-honesty-detectors.py:397-399) or a crash fails closed. The mapper's `|| true` would have failed open there.

Step 26 runs `update-doc-state.py ROADMAP.md` only. The bare form also rewrites README, CLAUDE.md and docs/* on every push, and none of those feeds the header. update-doc-state writes only when a value changes ("No AUTO-STATE markers needed updating", verify-roadmap B), so it adds no churn when nothing moved.

Also add the 10 new names, in the same order, to the pinned list at `tests/push-dashboard-prerequisites.py:146-152`.

---

## 2. (b) Edits per verified gap

**Authorisation levels:**
- **L2**: covered by the s837 blanket (infra and tooling; record it in the journal and feed, no proposal needed).
- **GATED**: changes a public count's definition or value semantics, a Lean statement or the honest-count taxonomy, so file it and wait.
- **ROLLOUT**: L2 in kind, but its cutover needs the owner because it affects the other seat or a quota.

**How each edit reaches the live site:**
- **data**: on the next push.
- **deploy**: needs `make deploy`. `make end` never deploys code (memory `make_end_never_deploys_code`).

### 2.1 Regeneration wiring (helper, §1.4)

| Gap (verifier) | Edit | Live via | Auth |
|---|---|---|---|
| pillars: verdict regenerated only by end-session.sh:412 and superend:588 (verify-core-counts pillars; verify-publish-paths pillars) | step 12; pin in prerequisites test | data | L2 |
| sources: regenerated only by end-session.sh:413 and superend:589; a Literature edit after Phase A missed (s906, 7510fc235) | step 18 | data | L2 |
| honesty: regenerated only by end-session.sh:470; superend never runs it | step 17 with rc ≤ 1 tolerated | data | L2 |
| rigor: nine detector reports dated 2026-07-30 to 10-06; live 35 vs fresh 40, including undisclosed `isOpen_cexP` (GaugeTransformation.lean:959) | step 16 (§2.2 R4) | data | L2 |
| closed (trust-weighted): census not refreshed on make sync / regenerate / push.sh / start-parallel / superend's first push; classify-proof-kind.py:216-220 fails open | step 2 + R1 + R2 | data | L2 |
| Roadmap AUTO-STATE: 15 markers filled only by start/end/superend/journal commits; s919 22:27Z deploy 216 Lean lines behind | step 26 | data | L2 |
| Roadmap coverage-pct: `.axiom-dependency-matrix.json` written only by end-session.sh:410 and `make axiom-matrix` | step 21 (+ R5) | data | L2 |
| heartbeats pill / AUTO-STATE ordering: extraction runs after the helper (push-dashboard.sh:80-84, `|| true`) | step 24, fail-closed when heartbeats.md exists | data | L2 |
| emission tooltip analytics only at make end and start-session | step 25 (the trend itself needs L4) | data | L2 |

### 2.2 Producer correctness

**R1. `scripts/axiom-closure-census.py`** (verify-publish-paths V1-V5; verify-core-counts census)
- Today the cache key is the max .lean mtime only (:115-123, :245-255), while the content comes from the oleans on disk via `lake env lean` (:143-164). end-session.sh:457 can stamp a census of an unbuilt tree as fresh.
- Add a refusal: when any PhysProof/**/*.lean is newer than its .ilean, reuse `build-proof-atlas.py:376-392`.
- Add a refusal when `flock -n .lake-build.lock` fails.
- Make `cache_usable` reject a census whose `generated` is older than the newest `.lake/build/lib/lean/PhysProof/**/*.olean`.
- Add a `--publish-mode` flag: every refusal or query failure exits 4 and leaves the cache untouched.
- L2. Covered by `tests/test-axiom-census-cache.py` (Makefile:523); add cases there.

**R2. census disclosure**
- `classify-proof-kind.py` writes `census_current` and `census_generated` into `.proof-kind-summary.json`.
- `compute-trust-weighted.py` carries both into `.trust-weighted.json`, and push-dashboard.sh:841-848 forwards them.
- L2. This is a label, not a count.

**R3. `scripts/pillar-progress.py`**
- Refuse to overwrite when `.sorry-db` is missing, unparseable or empty. Otherwise release-audit.py:46-52/:156-157 treats every headline theorem as proved.
- Exit non-zero when any release-audit report has no `verdict`. Today it reports 100% (verify-core-counts pillars).
- L2.

**R4. `scripts/rigor-summary.py --refresh-stale`**
- For each DETECTORS row (:58) whose report is missing or whose fingerprint is stale (§1.3), run `python3 scripts/<det>.py --summary` in parallel, then aggregate. `--summary` exits 0 on findings (verify-honesty-axioms R: rc=0 for all nine).
- Extend `_input_freshness` (:241-248) so it also flags any row whose `generated` predates the newest .lean mtime. That covers measurement-hygiene, which has no `files_scanned` scope.
- Change end-session.sh:428 to use the same flag, and correct its comment at :422-427 ("after the detectors above have refreshed" is false today).
- L2.

**R5. `scripts/axiom-dependency-matrix.py --if-stale`** (§1.3). L2.

**R6. `scripts/compute-universe-metrics.py`**
- At :908, change `datetime.datetime.now().isoformat()` to `datetime.datetime.now(datetime.timezone.utc).isoformat()`. The modal age is skewed by the UTC offset; verify-physics-signature showed 15 min vs 375 min.
- Add `provenance = {source_revision, physproof_tree: git rev-parse HEAD:PhysProof, tree_dirty, deflate: zlib.ZLIB_RUNTIME_VERSION, seat}`. K/decl depends on the deflate library: 795.1 under zlib-ng vs 793.9 under classic zlib for the same tree (verify-physics-signature K).
- L2.

**R7. `scripts/build-progress-observatory.py`** (verify-progress)
- (i) Add `methodology.review_lag_commits = git rev-list --count <reviewed_revision>..HEAD`. Today it is 63. L2.
- (ii) In `replay_evidence` (:374-379), compare `.envcheck-result` line 1 with the new `envcheck.sh --fingerprint`. On mismatch set status `stale` ("replay verified artifacts since rebuilt"); if the fingerprint cannot be computed, set `unavailable`. Live replay today describes artifacts 155 oleans out of date. L2. This affects the /progress page only.
- (iii) Read publication receipts from an untracked, gitignored `.publication-receipt.json` written by P6 (glob at :545). L2, page only.
- (iv) `dividends.since_review` holds the producer's own `compare_snapshots(after_revision snapshot, current)`: axiom_to_theorem, new_axioms, regressions, newly_pure, statement_changes. It never uses the label "retired": berry_keating moved onto the new `riemann_hypothesis_axiom` and appears in both lists. GATED (§2.8).
- (v) Per-item gating by import cone for scope_gains, landmarks, frontier and dead_ends. GATED (§2.8).

**R8. `scripts/extract-literature.py`**
- The parser is frozen at s907: SECTION_RE :38 rejects `## Literature / Evidence`, and BULLET_RE :41 rejects plain bullets.
- Fix: widen both, and add a self-check that fails when the newest journal with a Literature heading yields 0 citations.
- GATED: the public number moves by about +10-35. The wiring (step 18) is L2 and lands first.

**R9. Blocked status.**
- Derive it in a `sorry-scan.sh` Pass 4 (after :818) and stop treating an entry's stored `blocked` status as node input (:725).
- GATED: it changes `stats.open` and therefore the closed-% denominator (sorry-scan.sh:833, _sorry_stats.py:65-72).
- Interim L2 change: reword the tooltip at client-app.js:8081 and the false modal claims at :4455/:4537 ("reclassify-unblocked.py flips this sorry's status to ready"; it does not).

**R10. Emission trend.** It froze at s912. The cause is end-session.sh:969, where `SID_NUM=$(ls -t … | head -1 | …)` under pipefail yields `$'919\n0'` and argparse rejects it with the error hidden at :970.
- Fix: replace it with `SID_NUM="$CURRENT_SID"` (set at :103-111). Apply the same idiom fix at :408 and :1195. L2.
- Backfill of 913-919 (`backfill-compliance.py --apply`): GATED, because it rewrites a published history.

**R11. Empirical tooltip strict-bound clause.** It comes from code-bundled `bundled-data.js`, which has drifted from the Lean source (α_s(m_τ) since s726, glueball σ since s797).
- Deriving it as `stats.strict_1sigma_*` in `extract-experiment-benchmark.py`: GATED (definition change).
- Interim L2 change: label the clause "code-bundled dataset" (§2.6 C12).

**R12. Shared build-status function.** Move `get_build_status` from `scripts/session-vitals.py:93-135` into `scripts/_build_status.py`, used by both session-vitals and push-dashboard. Add one rule: any .lean, lakefile, toolchain or manifest input newer than a failing sidecar gives `unknown`. L2.

### 2.3 `scripts/push-dashboard.sh` (payload, ordering, proof of publication)

**P1. Publish lock.** At the top, after the URL checks:
```
exec 9>.dashboard-publish.lock
flock -w "${PUBLISH_LOCK_WAIT:-900}" 9
```
On timeout, exit 75. This serialises the helper's ~25 store writers across concurrent pushes (autosync, make end Phase E, a manual sync). The s873 empty-payload incident (:100-107) is the same race class. L2.

**P2. Ordering guard.** Insert before the POST at :1296.
- `LIVE=$(curl -s --max-time 10 "$DASH_URL/api/history" | last git_hash)`. /api/history is about 6.7 KB [m] and served by routes.js:543-546.
- If LIVE is non-empty and differs from HEAD:
  - Run `git fetch -q --no-tags sourcehut` and `origin`, each with a 20 s timeout.
  - Require `git cat-file -e "$LIVE^{commit}"` and `git merge-base --is-ancestor "$LIVE" HEAD`.
  - Otherwise print "live revision $LIVE is not an ancestor of HEAD (behind / diverged / unknown); pull first or set ALLOW_REVISION_REGRESS=1" and exit 1.
- Send `expected_git_hash=$LIVE`. Today's worker ignores unknown top-level keys, so this is safe before W1.
- L2. It covers every path in §1.1, including make deploy (:863) and loop_publish.

**P3. Build status.**
- Replace `_build_status_from_disk` (:1126-1153) with a call to R12.
- Stop honouring the `BUILD_STATUS` environment override for this field (:1127-1131). After that, start-session.sh:1100-1104, superend:906 and :59-64 can no longer assert a status.
- At :59-64, map lake-build exit 75 (lock timeout, nothing built) to `unknown`, not `broken`.
- The producer then emits only {clean, broken, unknown}, which is the client's documented set (client-app.js:5236, :8267).
- This fixes two things: a failed build no longer makes the pill vanish ('errors'), and an older failed sidecar no longer overrides superend's private-log clean build (superend-session.sh:193).
- L2.

**P4. `intelligence['plg_summary']`.**
- Put it next to `heartbeats_summary` (:1080-1093): `{mean, n, n_ref, n_narr, n_hb, generated}`.
- Compute it from the `references`, `narratives` and `heartbeats` dicts already loaded at :418-427 and :467-470, using the client's `_hasRef` rule (client-app.js:8296).
- Same rule and scope as today: 583 glosses, mean 79.10 (verify-honesty-axioms PL). L2.
- Switching to `plg-confidence-metric.py`'s 1638-gloss scope would be a GATED scope change.

**P5. Provenance and nonce.**
- `publish = {nonce: uuid4, git_hash_full, tree_dirty: bool(git status --porcelain -- PhysProof), seat: hostname, refresh_started_at, refresh_finished_at}`.
- Nest it as `sorry_db['publish']` and `intelligence['publish']`; both round-trip verbatim (the comment at :114-120 explains why it has to be nested).
- Also carry R6's provenance in `universe_metrics`.
- No worker schema change is needed. L2.

**P6. Record what shipped.** After HTTP 200 (:1306):
- Write `.dashboard-last-sync.json`: `{nonce, response_timestamp: BODY.timestamp (routes.js:773), git_hash, physproof_tree, tree_fingerprint}`.
- Write a gzip copy of the payload, `.dashboard-last-payload.json.gz`, mode 0600. It contains only data already public on the site; the sync key travels in a header (:1293-1297).
- Both files are gitignored. L2.

**P7. Fidelity check.** Run `python3 scripts/check-dashboard-freshness.py --tier fidelity` (§3) right after P6. On exit 1, the push exits 1: "pushed but not live". Exit 3 only prints. L2.

**P8. Payload-only mode.** `DASHBOARD_PAYLOAD_OUT=<path>` builds the payload, writes it and exits 0 before the credential checks (:27-53) and the POST. The self-test (§4) and the fresh tier use it. L2.

### 2.4 Lifecycle and side writers

- **L1. Delete the standalone `compute-universe-metrics.py` POSTs.**
  - Remove end-session.sh:1760-1764 and its wait at :1801, superend-session.sh:1014-1017 and its wait at :1058, Makefile:298 and Makefile:878.
  - Each of these runs next to a push-dashboard.sh that already ships a fresh copy. Leaving them in means two unordered writers of KV `universe-metrics` (routes.js:349-357 and :750). They also write when the push aborted (verify-publish-paths, rejected physics item).
  - L2.
- **L2. `deploy-dashboard.sh`.**
  - Add `/api/intelligence`, `/api/progress`, `/api/roadmap`, `/api/session-continuity` and `/api/universe-metrics` to the Layer 4 shape-probe list (:901).
  - Add a Layer 5 after Layer 4 (around :976): `check-dashboard-freshness.py --tier full`. A non-zero result sets `PROD_OK=false`, which leads to exit 2 at :983-989.
  - L2.
- **L3. `end-session.sh` Phase E.**
  - Capture the push's exit status instead of grepping its output at :1809. Output scans fail open (memory `output_scan_fails_open`).
  - After `wait $PID_DASH` (:1799), run `--tier full` in the background, then wait for it.
  - On failure: print the table, emit `pipeline_step dashboard_freshness_fail <failing stats>`, and keep `.dashboard-freshness.json`. Do not fail make end, which is already committed.
  - L2.
- **L4. Session-id parse fix** (R10). L2.
- **L5. `freshness-watchdog.py` `check_dashboard_sync` (:170-181).**
  - It reads `.emit-stats-done` (telemetry), so it cannot fire while the sysmetrics daemon runs. On 00:58Z it printed "synced 0.0h ago" against a 25.7-min-old sync (verify-publish-paths L).
  - Read `.dashboard-last-sync.json` and `.dashboard-freshness.json` instead:
    - RED when the last verdict failed;
    - YELLOW when `git rev-parse HEAD:PhysProof` differs from the last verified sync's tree, or the last sync is more than 6 h old;
    - GREEN otherwise.
  - L2.
- **L6. superend.** Its first push (:906) is redundant with deploy's push at :863 but harmless once P1 and §1.3 land. Keep it: it is the only data push if deploy fails before :863. Its missing honesty red gate is a close-out concern outside the header; either add end-session.sh:470-480 and :652-656 to superend Phase B, or correct docs/SESSION-PROTOCOL.md:191. L2.
- **L7. Makefile.**
  - Add `dashboard-freshness` (full tier, manual) and `dashboard-freshness-selftest` (§4).
  - Add the fast self-test to the `test:` umbrella (around :548) and the slow drill to `INTEGRITY_CHECKS` (:387).
  - Side fix: prefix the rigor-gate lines at :1591-1594 with `-` so rigor-gate-advisory runs all five gates (verify-publish-paths R).
  - L2.
- **L8. `.gitignore`.** Add `.dashboard-last-sync.json`, `.dashboard-last-payload.json.gz`, `.dashboard-freshness.json`, `.dashboard-publish.lock`, `.dashboard-sync.pending`, `.publication-receipt.json` and `.dashboard-autosync.log`. L2.

### 2.5 Worker (`dashboard/src/api/routes.js`), via deploy

- **W1. Compare-and-swap on `/api/sync`.**
  - Keep a small KV key `sync-meta` = `{git_hash, synced_at}`, written beside `last-sync` (:762).
  - Before the writes (:710), return 409 when the stored `git_hash` is non-empty, `body.expected_git_hash !== stored`, `body.git_hash !== stored`, and `body.force !== true`.
  - This closes the window between P2's check and the POST, and binds checkouts whose scripts cannot be edited. Examples are `.physproof-verify-s904` and `.physproof-merge`, which have old push scripts and an `.env` symlink to main's .env (verify-empirical).
  - KV has no atomic CAS, so two simultaneous syncs can still interleave within about 1 s. That is acceptable at this write rate; a Durable Object would be needed otherwise.
  - Cutover is ROLLOUT, because it refuses the Mac seat until that seat runs P2's script.
- **W2. Heartbeats summary key.**
  - POST `/api/heartbeats` (:557-568) parses the body once and puts `heartbeats-summary` = `{count, svg_count, latest_label, generated}`, the same shape as push-dashboard.sh:1086-1091.
  - `/api/sync` writes the same key from `body.intelligence.heartbeats_summary`.
  - GET `/api/intelligence` (:548-551) overlays `heartbeats_summary` from that key when its `generated` is newer.
  - It must be a separate key: a read-modify-write of the ~1.4 MB `intelligence` blob would race `/api/sync` and could roll every stat back.
  - This covers both fast paths, `emit-heartbeat.sh:290` and `.githooks/post-commit:33-45`, which today leave the pill one heartbeat behind for 23-25 min (#688).
  - L2.
- **W3. (optional) Lite `/api/state`.** Carry `sync-meta.git_hash` and `heartbeats-summary` (about 150 B) so open tabs see the revision and heartbeat count without the heavy refetch. L2.

The roadmap receipt needs no worker change. It can show `appData.state.git_hash`, because the roadmap and the state are written by the same `/api/sync` call. Adding a `head` key to the roadmap body would hit the strict `ROADMAP_INPUT_KEYS` check (:72, :80): an old live worker would answer 400 and the push would exit 1.

### 2.6 Client (`dashboard/src/html/client-app.js`, `progress.js`, `roadmap.js`), via deploy, L2 unless marked

Shipped JS lives inside template literals. Follow the DIRECTIVES "Dashboard / UI safety" rules: use double quotes for apostrophes, and no `\n` escapes inside HTML_BODY. `tests/header-stats-regression.mjs` runs the shipped `renderStats`, so it catches escaping mistakes.

- **C1. Repaint the stats row when intel lands.** This is the most important client edit.
  - In `loadIntelData`'s success branch, replace `refreshHardNowChip();` (:5966) with: `if (appData) { var _ex = document.querySelector(".pp-stats-extra.expanded"); try { renderStats(); } catch (_) { refreshHardNowChip(); } /* restore _ex */ } else { refreshHardNowChip(); }`.
  - `renderStats` already rebuilds the hard-now chip and writes only `#stats-inline`/`#stats-row` (:8331-8332), so the event feed is untouched.
  - It fixes every intel-backed pill at once: closed (trust-weighted), the work, pillars, empirical, axioms, honesty, rigor, sources, heartbeats, plain-lang and the trend arrow. Each of these verifiers reproduced it or confirmed it in code.
  - Correct the false comments at :5957-5965, :8817-8819, :16908-16911 and :22670-22674.
- **C2. Fetch intel sooner and retry.**
  - Pass `{ timeout: 1500 }` to the boot `requestIdleCallback` at :22676 (today it has no timeout).
  - Retry once after 5 s on the catch and empty branches (:5970-5981).
  - Optional: preload `/api/intelligence` in the head next to `__ppStatePreload`.
- **C3. Make the sync-age pill tick.**
  - At :8273, emit `<span data-reltime="ISO">` inside the label, with amber past 30 min and red past 360 min (the modal's thresholds at :5159-5160).
  - Add a `[data-reltime]` pass to `updateRelativeTimes` (:16759). The existing 30 s ticker (:22687) then keeps it current.
  - Call `updateRelativeTimes()` in the lite early return (:21677).
  - Recompute the nav live dot (`isRecent`, around :7121-7143) in the same pass. Today the pill froze at "just now" for 17.9 h on 2026-10-06 (verify-core-counts sync).
- **C4. Last-activity report.**
  - At :5150-5198, compute the staleness band from `lastSync` only, and show telemetry as a separate glance.
  - Show `state.git_hash` and `tree_dirty` in the pill title and the report.
  - Fix the formula text at :5185-5187: the worker stamps `synced_at`.
- **C5. Latest session.** In `renderStats` after :7961, raise `sessionCount` to the largest id in `appData.events` whose type is `session_start`, capped at max(journal id, db.session) + 2 so a ghost id cannot latch (start-session.sh:185-188). This closes the N-1 window from start-session.sh:202 to :1101, measured at 28 s to 12m20s per session. Every view already re-renders on new events, because the incremental /live path at :21689 is dead.
- **C6. Progress.**
  - (i) In the `heavyStale` branch next to `loadIntelData(true)` (:21553), add `try { if (typeof poLoad === "function") poLoad(true); } catch (_) {}`.
  - (ii) At progress.js:324, also refetch when `phase === "failed"`.
  - (iii) At progress.js:265, add `else if (methodology.annotation_status === "stale") " · source changed since this review"` plus `review_lag_commits` when present (" · 63 commits since review"), and `"unavailable"` → " · review status unknown".
  - Add cases to `tests/progress-rendering.js`.
  - The quantified `since_review` suffix is GATED (R7 iv).
- **C7. Roadmap.**
  - When `rmLoad` succeeds, set `PP_ROADMAP.loadedSync = appData.lastSync`.
  - In `initRoadmapView` (roadmap.js:287), do a soft reload when `appData.lastSync !== PP_ROADMAP.loadedSync`. A failure keeps the previous copy; it must not set `continuity = null` (:280).
  - Add `unverified` to `RM_LABELS` (:159) with its own badge, so it no longer reads "records are not available" (:167).
  - Show `appData.state.git_hash` in the receipt (:176).
  - Add cases to `tests/roadmap-rendering.js`.
- **C8. Heartbeats pill and modal** (:8281-8286, :4968-4977). Use whichever is newer by `generated`: the summary derived from `heartbeatsData` when loaded, or `intelData.heartbeats_summary`, which includes the W2 overlay. When `fetchHeartbeats` succeeds (:16331-16335), rewrite the pill in place.
- **C9. Plain-lang pill and modal** (:8287-8306, :5011-5030). Read `intelData.plg_summary` first and keep the in-browser computation as a fallback. Every route then shows the same number (today 77 or 79 depending on tab history) without the 2.7 MB heartbeats download.
- **C10. Build pill.** No change needed after P3. Optionally delete the dead `syncHtml`/`bsColor` in `renderHeader` (:7115-7136).
- **C11. Rigor title and modal** (:8261, :4899). Show `inputs.oldest_generated` and `inputs.stale_detectors.length`, not `relTime(rg.generated)` labelled "updated".
- **C12. Empirical tooltip** (:8142). Label the strict-bound clause "code-bundled dataset". Replacing it with Lean-derived data is GATED (R11).
- **C13. Closed pill.** Append " (census stale)" when `intelData.trust_weighted.census_current === false` (R2).
- **C14. Optional: SPA shell cache** (index.js:877, `max-age=300, stale-while-revalidate=3600`). After a code deploy, a browser can run the old header code for up to about 65 min. Consider `stale-while-revalidate=300`. This trades origin hits for code freshness on the deploys that land these fixes.

### 2.7 Cadence: publish when the tree moves

A design that only regenerates on publish leaves every header stat behind HEAD while nothing publishes. Observed: 8h25m on 2026-10-05/06, and a 33.6% time-weighted divergence from HEAD for the classical pill over 70 days (verify-physics-signature).

- **New `scripts/dashboard-autosync.sh`. Guards:**
  - primary worktree only (`git rev-parse --git-dir` = `--git-common-dir`);
  - branch `main`;
  - `PHYSPROOF_AUTOSYNC=1`;
  - `.env` present.
- **Trigger condition:** any of
  - `git rev-parse HEAD:PhysProof` differs from `.dashboard-last-sync.json:physproof_tree`;
  - JOURNAL/continuity has records newer than the last sync;
  - ROADMAP.md or heartbeats.md changed.
- **Pacing:** wait 90 s after the trigger, and at least 600 s between syncs (`PHYSPROOF_AUTOSYNC_MIN_S`).
- **Skip (leave `.dashboard-sync.pending`) when:**
  - `.lake-build.lock` is held;
  - `.session-loop.lock` is held (loop_publish covers it);
  - `flock -n .dashboard-publish.lock` fails (P1).
- **Run:** `SKIP_BUILD=1 SKIP_BRIDGE=1 SKIP_JOURNALS=1 bash scripts/push-dashboard.sh >> .dashboard-autosync.log`. P3 makes the build pill honestly `unknown` for unbuilt edits.
- **Callers:**
  - `.githooks/post-commit`, appended and detached;
  - new `.githooks/post-merge` and `.githooks/post-rewrite`, because a merge commit lists nothing in `diff-tree` at post-commit:17 and seat merges like 998a1ea5b would be missed;
  - `scripts/session-record.py add` (:19-20), detached and never fatal;
  - `scripts/daemon-watchdog.sh` as a backstop on the 180 s `physproof-daemons.timer`.
- **Seats and authorisation:** the Mac seat has the same hooks (shared `.githooks`); a launchd backstop there is UNCHECKED. ROLLOUT, default off: see §5.5 for KV writes and §5.3 for worktrees.

### 2.8 Gated items (file a proposal and wait)

- **Blocked status derived from the graph (R9) and the open-count denominator.** This is a public count definition.
- **Literature parser widening (R8).** The sources count moves.
- **Empirical strict-1σ count from Lean data (R11).** Definitional; it also fixes 6 vacuous passes in `checkBound` (client-app.js:19077-19085).
- **Progress (R7 iv, v).** The quantified unreviewed-movement counts on the header line, and per-item cone gating, which changes the /progress verified counts (dead ends "0 / 0" would become "4 / 0"). Both belong to `s917-progress-evidence-review` (record 7a14831a…), whose subject is `data/progress-evidence.json`, the Mac seat's hand-reviewed file. The design never adds a reviewed comparison automatically.
- **Emission compliance backfill for s913-s919.**
- **Plain-lang scope change to the 1638-gloss metric.**
- **Pruning stale worktrees or their `.env` symlinks** (`.physproof-merge`, `.physproof-verify-s904`). These are destructive actions outside the main checkout.
- **Cutovers (ROLLOUT): W1 enforcement and autosync default-on.**

---

## 3. (c) Post-publish freshness check: `scripts/check-dashboard-freshness.py`

### 3.1 Three columns per stat

- **live**: fetched now from the endpoints.
- **shipped**: the payload push-dashboard.sh actually POSTed (P6), turned into what the worker stores by running the real handler (`handleApiRequest` from routes.js with an in-memory KV, the technique of `tests/sync-universe-metrics.mjs`). The worker's transform (routes.js:710-772) is reused, not reimplemented.
- **fresh**: re-derived now, independently of `refresh-dashboard-metrics.sh` (§3.2), in a sandbox (§3.3).

**Verdict per row:**
- `OK`.
- `FIDELITY`: live differs from shipped after the propagation window. The cause is an overwrite, KV lag or a write failure.
- `STALE`: shipped differs from fresh. A producer did not run, or ran on stale inputs.
- `REGRESSED`: the live revision is not an ancestor of, or equal to, HEAD.
- `INCONCLUSIVE`: the tree moved since the ship (the `tree_fingerprint` in `.dashboard-last-sync.json` differs), a build is running, or a seat-dependent value comes from another seat's library.

**Exit codes:**
- 0: every row OK.
- 1: any FIDELITY, STALE or REGRESSED row.
- 2: instrument failure. An endpoint did not return 200, a body did not parse, a key or the manifest entry was missing, a fresh producer crashed, or a tracked store in the real tree changed during the run. This is never reported as a pass.
- 3: inconclusive only.

It writes `--json` output to `.dashboard-freshness.json`.

### 3.2 Independence from the helper

If the fresh column re-ran `refresh-dashboard-metrics.sh`, a store the helper forgot would be forgotten again and would compare equal. That is the exact blind spot this audit kept finding (memories `gate_blind_spot_is_its_imports`, `a_gate_audits_its_scanner`).

So the fresh derivations come from their own manifest, `scripts/dashboard-freshness/manifest.json`. Each entry is `{stat, pill_label, live: [endpoint, json-path], shipped: payload-path, fresh: {produce: [cmd…], read: [store, path]} | {contract: …}, tolerance, depends_on}`.

Two cross-checks keep the manifest, the helper and the header in agreement:

1. **Coverage.** Run the shipped `renderStats` and `renderProgressSummary` in a node vm on the live payload. The stubbed-context harness of `tests/header-stats-regression.mjs` already does this. Collect every rendered pill label and require each to have a manifest entry. A new pill without a freshness contract then fails the check.
2. **Order and membership.**
   - Every manifest producer must appear in the helper.
   - The manifest's `depends_on` DAG must be respected by the helper's call order. Read the order with the probe technique of `tests/push-dashboard-prerequisites.py:155-163`: shadow `python3`/`bash` and record the calls.

### 3.3 Sandbox

- **How it is copied.** `cp -a --reflink=always` of PhysProof/, PhysProof.lean, scripts/, data/, docs/pillar-criteria.json, JOURNAL/session-*.md, JOURNAL/continuity/, heartbeats.md, ROADMAP.md, tests/honesty-fraud-corpus/ and the dotfile stores. /home is btrfs [m: `df -T`], so the copy costs metadata only. Sizes: PhysProof 18M, scripts 13M, JOURNAL 104M [m].
- **Never hardlinks.** Producers write in place, and a hardlink would write through to the real tree.
- **No Lean.** The census row is a contract, not a re-run: `lean_max_mtime` must equal the newest .lean mtime, and `generated` must be at or after the newest .olean mtime.
- **Isolation check.** sha256 of every tracked store in the real tree is taken before and after the run; any change gives exit 2.

### 3.4 Manifest v1 rows

| Stat (pill) | live | fresh (sandbox unless noted) | Compare |
|---|---|---|---|
| closed (trust-weighted) | intelligence.trust_weighted.{raw_headline_done, trust_weighted_done, trust_ratio, census_current} | sorry-scan, then the 4 detectors, classify, stratification, compute-trust-weighted | exact to 0.1; `census_current=false` gives STALE(census) |
| closed (tracked fallback) | state.sorry_db.stats.{done, open, total} | sorry-scan | exact |
| the work | intelligence.effort.counts.{total_attackable, total_open, red, yellow} | `effort-check.py --write-json <sandbox>` | exact |
| blocked / in progress | state.sorry_db.stats.{blocked, in_progress} | sorry-scan | exact |
| pillars | intelligence.pillars.pillars[].{key, verdict} | pillar-progress.py | SHAPED set equal (pct excluded: seat-local sticky max) |
| empirical | intelligence.experiment_benchmark.stats + experiments[].pass | `extract-experiment-benchmark.py --json` (stdout) | exact |
| derived | state.sorry_db.derived_bounds | the push-dashboard.sh:131-158 regex, moved to a shared module | exact |
| axioms | intelligence.axiom_stratification (count, per-level) | axiom-stratification.py | exact |
| λ₂ / S_vN / classical / K/decl / energy | /api/universe-metrics spectral, darwinism, kolmogorov, energy | `compute-universe-metrics.py --local` | 1e-6 / 1e-3 / exact / 0.05 B (INCONCLUSIVE if `provenance.deflate` differs) / exact |
| honesty | intelligence.honesty_self_test.{detectors_passed, detectors_total, all_pass} | `test-honesty-detectors.py --quiet` (rc ≤ 1) | exact |
| rigor | intelligence.rigor_suite.{actionable, detector_count, total_findings} | the 9 detectors `--summary` in parallel, then rigor-summary | exact |
| build | state.build_status | R12 on the real tree (read-only) | exact; INCONCLUSIVE while `.lake-build.lock` is held |
| ⧖ sync / revision | state.synced_at, state.git_hash, /api/history tail | contract: `synced_at ≥ response_timestamp`; hash = shipped; `merge-base --is-ancestor` | exact |
| sources | intelligence.literature.{total_distinct, total_citations} | extract-literature.py | exact |
| heartbeats | intelligence.heartbeats_summary (with the W2 overlay) and /api/heartbeats count | `extract-heartbeats.py --json` (stdout) | exact |
| plain-lang | intelligence.plg_summary.{mean, n} | the P4 aggregate over sandbox stores | round(mean) and n exact |
| latest session + arrow | state.sorry_db.session, newest journal, intelligence.proof_kind.history tail | .session-number, history file | exact |
| emission tooltip | intelligence.emission_analytics.compliance.{trend, max_session} | emission-analytics.py | equal; contract `max_session ≥ current − 1` |
| Progress line | /api/progress, rendered by `renderProgressSummary` (PROGRESS_JS in a node vm) | `build-progress-observatory.py --output <sandbox>`, rendered the same way | rendered text equal; `source_revision` = shipped hash |
| Roadmap page | /api/roadmap markdown sha256; /api/session-continuity decision (id, status) tuples; ROADMAP_JS tally | `update-doc-state.py --dry-run ROADMAP.md` must report no change; `build-session-continuity.py --output <sandbox>` | equal |
| Roadmap header link | static text (roadmap.js:229-231) | — | asserted static |

### 3.5 KV propagation

- The push embeds a nonce in `sorry_db.publish` and `intelligence.publish` (P5).
- The checker polls `/api/state?include=` and `/api/intelligence` until both nonces equal the shipped one. It backs off at 0, 2, 5, 10, 20 and 40 s, with a 90 s cap. The worker reads KV with the default cache TTL, and same-colo visibility right after a write is UNCHECKED.
- A timeout is reported as `FIDELITY (propagation timeout)`, which is distinct from a value mismatch.
- Progress, roadmap, continuity and universe metrics are written in the same `Promise.all` (routes.js:760). They are compared by content once the nonce has landed.
- There is no CDN layer to bypass: routes.js uses no Cache API, and `Cache-Control: max-age=10, swr=60` (:176) affects browsers only.
- Measured fetch cost [m]: 8 endpoints take 3.1 s sequentially. The largest is `/api/state?include=` at 684 KB compressed, 0.89 s.

### 3.6 Tiers, wiring, blocking

| Where | Tier | Blocking | Why |
|---|---|---|---|
| push-dashboard.sh after HTTP 200 (P7) | fidelity, about 1-3 s plus any KV lag | **yes**: exit 1 on FIDELITY/REGRESSED | Every path inherits it. A push that did not land is not a success. start-session tolerates it by design (start-session.sh:1096-1099, `|| true`) and prints. |
| deploy-dashboard.sh Layer 5 (L2) | full, about one helper run in the sandbox (60-110 s) | **yes**: `PROD_OK=false` gives exit 2 | Deploy already promises "verified live" (:983-989). `loop_publish` inherits this: a deploy failure logs and emits `loop_deploy_fail` and never halts the loop (session-loop.sh:270-280, s397/s615). |
| end-session.sh Phase E (L3) | full | no, but loud: table, `pipeline_step dashboard_freshness_fail`, JSON kept | make end has already committed and cannot be undone. The next briefing and the watchdog surface the failure. |
| freshness-watchdog.py (L5) | reads the JSON | RED / YELLOW | This is the between-sessions alarm. |
| `make dashboard-freshness` | full | — | manual |

Output example (illustrative, not from a run):
```
stat              live              shipped           fresh             verdict
closed (tw)       650→599.8 92%     650→599.8 92%     650→599.8 92%     OK
rigor             35/9              35/9              40/9              STALE   (shipped ≠ fresh: 5 highs)
pillars           2/6               2/6               2/6               OK
revision          50f5f1589         50f5f1589         HEAD 50f5f1589    OK      (tree dirty: 5 paths)
exit 1 — 1 STALE, 0 FIDELITY, 0 REGRESSED (fidelity window 2.1 s)
```
The rigor row is the predicted first-run result on today's tree: live 35 vs a fresh 40 (verify-honesty-axioms R). That makes it the instrument's first validation target (memory `new_detector_first_run`).

---

## 4. (d) Self-test and mutation controls

There are two suites, both under the rule that a mutant counts as a control only once it has been shown to fail (memory `disguise_test_is_the_worst_case`). Each case asserts which rows fail, not just the exit code (memory `fixture_must_reach_the_branch`).

### 4.1 `tests/dashboard-freshness-check.py` (fast, in `make test`)

The fixture is a tmp root with small stores and two tiny .lean files. "Live" is served by the real `handleApiRequest` over an in-memory KV through a local `http.server` shim. The KV wrapper can lag or overwrite. Fresh producers are stub scripts declared in a fixture manifest.

| Case | Plant | Expected |
|---|---|---|
| M0 control | all consistent | exit 0, every row OK. If it fails, the suite is broken. |
| M1 stale store | shipped `.pillar-progress.json` has 2/6 SHAPED; the fresh stub gives 3/6 | exit 1; only `pillars` is STALE |
| M2 stale input | one rigor input report `generated` older than the newest fixture .lean | exit 1; `rigor` is STALE(input) |
| M3 overwrite | KV `intelligence` replaced by an older nonce; `git_hash` set to an ancestor | exit 1; intel-sourced rows FIDELITY, `revision` REGRESSED |
| M4a lag inside the window | the first 2 polls return the old nonce | exit 0. Proves the retry does not false-alarm. |
| M4b lag beyond the window (cap shortened by flag) | old nonce for the whole window | exit 1, "propagation timeout" |
| M5 instrument failure | `/api/progress` returns 500; then a fresh stub exits 3; then a JSON key is missing | exit 2 each time, never 0 |
| M6 tree moved | `tree_fingerprint` in `.dashboard-last-sync.json` differs from now | exit 3 |
| M7 coverage | remove the `sources` manifest entry from a temp copy | exit 2: `sources` pill has no contract |
| M8 order | temp copy of the helper with `pillar-progress.py` moved before `sorry-scan.sh` | order cross-check fails |
| M9 isolation | a fresh stub that writes into the real-root path | exit 2: isolation breach |

### 4.2 `make dashboard-freshness-selftest` (slow drill, in `INTEGRITY_CHECKS`; run in a quiet window per memory `integrity_needs_a_quiet_window`)

This is the planted-stale real-shape drill.

1. Reflink-copy the real tree into a sandbox. Build "shipped" with `DASHBOARD_PAYLOAD_OUT` (P8) from the sandbox's own stores, and serve it as "live" through the in-memory worker. Run the full tier: it must give exit 0 (control).
2. Plant staleness in the sandbox's shipped stores and re-ship. Each planted row must read STALE and every other row must stay OK:
   - `.literature-index.json` `total_distinct` reduced by 1;
   - `.honesty-self-test.json` `detectors_passed` reduced by 1;
   - `.rigor-suite.json` `actionable` reduced by 1;
   - `.pillar-progress.json` with one verdict flipped.

   If the fresh tier only read stores instead of re-deriving, the planted values would match shipped and the drill would fail. That catches a "fresh that derives nothing" instrument.
3. Converse: change a fresh input without re-shipping (edit sandbox `docs/pillar-criteria.json` so a pillar flips). `pillars` must read STALE. This shows that currency detection is driven by inputs, not by tampering with stores.
4. Real-tree sha256 must be unchanged before and after.

---

## 5. (e) Risks

### 5.1 Two seats
- The live data names this tree's HEAD. But both seats can publish, and `/api/sync` is last-writer-wins (routes.js:710-762). Ten rollbacks or divergent overwrites appear in the last 500 syncs (verify-publish-paths L).
- Rollout: P2 now, then W1 after the Mac seat has pulled the new script. Without that order, W1 would make the Mac seat's pushes fail with 409 and no explanation.
- `.pillar-progress.json` is gitignored (.gitignore:96) and holds a seat-local sticky `max_blockers`. Progress percentages can differ between seats, so the checker compares only the SHAPED set.
- K/decl depends on the seat's deflate library (R6). The checker returns INCONCLUSIVE, not STALE, when `provenance.deflate` differs.
- `data/progress-evidence.json` is reviewed on the Mac seat (decision 7a14831a). The Linux seat must not author it.
- The Mac seat's hooks, timers and Python are UNCHECKED.

### 5.2 Cost
- The details are in §1.2. The most notable figure is about +50 s per push after a Lean edit, half of it from the matrix.
- If that is too slow, the matrix can move to a background step whose staleness is disclosed (coverage-pct shows its own age). That is cheaper but weaker.
- The census miss cost is UNCHECKED. It is bounded by an explicit `--timeout` in publish mode (proposed: 600 s).
- The full checker tier roughly doubles the deploy-side refresh time (60-110 s). The fidelity tier costs about 1-3 s.

### 5.3 Races
- **A running build.**
  - Producers in the helper read .lean text, which is safe mid-build.
  - The census reads oleans, so R1 refuses while `.lake-build.lock` is held or ileans are stale.
  - The envcheck fingerprint only hashes files, and a mid-build mismatch is labelled stale, which is correct.
  - No lake runs anywhere on the publish path, consistent with the helper's contract.
- **Concurrent publishers on one seat.** P1 serialises them.
- **Concurrent edits.** sorry-scan already locks `.sorry-db` (sorry-scan.sh:23). The working tree moves during sessions. Right now it has uncommitted edits to Connection.lean, OsterwalderSchrader.lean and Reconstruction.lean plus two untracked .lean files, and `.sorry-db` was rewritten at 19:12:17 local, after the 18:31 push [m: `git status`, `stat`]. So publishes ship working-tree state; P5's `tree_dirty` discloses it, and the checker reports INCONCLUSIVE when the tree moved between ship and check.
- **Worktrees.** `core.hooksPath` is shared, so linked worktrees fire the same hooks (memory `worktree_session_side_effects`). The autosync guard requires the primary worktree on `main`.

### 5.4 Tracked-store churn
- Each push already rewrites about 13 tracked stores after make end's commit, by stamp only (verify-progress F). This design adds the rigor reports, `.honesty-self-test.json`, `.axiom-dependency-matrix.json`, `.emission-analytics.json` and, when a value moved, ROADMAP.md.
- §1.3 fingerprints keep unchanged stores byte-identical. With autosync on, the tree is dirty after most commits until the next make end. This is visible but harmless. The Source receipt is already "dirty by construction" (verify-progress).
- update-doc-state rewrites ROADMAP.md marker regions in place. A hand edit sitting unsaved in an editor during a push can conflict. This is a minor risk.

### 5.5 KV write budget
- One sync performs about 39 KV puts: 30 single-key `put` sites in the handler (routes.js:719-762, most of them conditional), the 8 `docs` keys written by the one `doc-` site (push-dashboard.sh:383-388) and `history` (:772).
- With autosync at its 600 s minimum, that is up to about 230 writes per hour while hot, plus events.
- The account's KV plan is UNCHECKED. On a 1,000-writes-per-day tier, autosync must stay off or run at 30-60 min intervals. This is why §2.7 is ROLLOUT, default off, and its first soak session must record its write count.

### 5.6 Client
- C1 rewrites `#stats-inline`, an `aria-live="polite"` region (:7543), once per load and once per push. Screen readers announce it, as they already do on every full re-render.
- An open mobile "more" panel would collapse; C1 restores its expanded state.
- Old shell code can survive a deploy for up to about 65 min (C14).

### 5.7 The two open decisions
- **`s917-push-dashboard-continuity-rebuild`** (b8ef4411). Its premise ("sends the tracked file as is") is false. Commit 3a630b6bc made push-dashboard rebuild the report through refresh :39 on every push, in every tree that could send it (verify-roadmap B). No edit is proposed. The decision asked for "a sync after a new record whose live /api/session-continuity contains it"; the checker's Roadmap/continuity row produces exactly that observation on every publish. The owner can close it with an authored follow-up. That follow-up is the owner's, not part of this infra change.
- **`s917-progress-evidence-review`** (7a14831a). The design only measures and discloses review lag. The qualitative suffix and commit count in C6 (iii) are L2. The quantified counts and per-item gating (R7 iv, v) are gated under this decision. Reviewed comparisons stay hand-authored.

### 5.8 Authorisation summary
- **L2 (s837 blanket):**
  - §1.4 wiring and the pinned-test update;
  - R1-R6, R7 (i)-(iii), R10 (the parse fix), R12;
  - P1-P8;
  - L1-L8;
  - W2, W3;
  - C1-C11, C13, C14.

  None of these changes a Lean statement, a count definition or the honest-count taxonomy. Several make a number current, for example rigor 35→40 and the build pill reappearing. That is the directive's purpose, not a redefinition.
- **ROLLOUT (owner sets the cutover):** W1 enforcement, autosync default-on.
- **GATED:** §2.8.

---

## 6. Rollout order (each phase shippable and validated on its own)

1. **Instrument first.** Land the checker, the manifest, §4.1, `DASHBOARD_PAYLOAD_OUT` (P8) and the P5/P6 records. Run it against today's live site. It is expected to flag `rigor` STALE and nothing else.
   - Validate with `python3 -m py_compile`, `python3 tests/dashboard-freshness-check.py`, and one `make dashboard-freshness` whose table is pasted into the journal.
2. **Data side** (reaches live on the next push).
   - Land §1.4, §1.3, R1-R6, R7 (i)-(iii), R10, R12, P1, P3, P4, P7, L1, L3-L5 and L8.
   - Validate with `bash -n` on every edited script, `make test` (prerequisites, header-producers, census-cache, progress and continuity suites), then one `make sync`. The fidelity tier must be green, and a full tier must show rigor OK.
3. **Client and worker** (`make deploy`).
   - Land C1-C11, C13, C14, W2, W3 and the deploy Layer 4/5 additions (L2).
   - Validate with `node tests/header-stats-regression.mjs`, `node tests/progress-rendering.js`, `node tests/roadmap-rendering.js` and `node tests/sync-universe-metrics.mjs`, then Layers 1-5 green.
   - Re-run the headless 6x-CPU probe from verify-core-counts. The pill must read trust-weighted within one intel load.
4. **Ordering.** Land P2 now. W1 enforcement follows after the Mac seat's script carries P2 (owner sets the date).
5. **Cadence.** Run autosync with `PHYSPROOF_AUTOSYNC=1` for one soak session, recording syncs and KV writes. Default-on is the owner's call.
6. **Gated items** (§2.8): each as its own proposal.

---

## 7. Measured for this design [m], and still UNCHECKED

**Measured (this run, read-only):**
- Store mtimes for the s920 start push (`stat`): `.conditional-form-report.json` 18:31:30.1 → `.session-continuity.json` 18:32:12.9 → `heartbeats.json` 18:32:13.2.
- Live `lastSync` 00:32:43.688Z (`curl /api/state?lite=1`).
- Endpoint fetch times and sizes (8 GETs, 3.1 s total).
- `df -T` shows btrfs.
- `du` of the sandbox inputs.
- `git status`: concurrent uncommitted Lean edits; `.sorry-db` mtime 19:12:17.
- Census store `scanned`=21981 and generated 00:16:14Z.
- File and line anchors re-read for the helper (39 lines), push-dashboard.sh:13-130 and :1120-1340, deploy-dashboard.sh:30-110 and :840-990, session-loop.sh:200-280, end-session.sh:405-430, :960-975 and :1735-1815, routes.js:57-80, :191-203, :540-568 and :700-773, client-app.js:5928-5986, :8262-8340, :21670-21690 and :22670-22690, progress.js:257-268 and :322-343, roadmap.js:159-170 and :229-287, tests/push-dashboard-prerequisites.py:130-170, Makefile:286-302, :387, :507 and :520-550.

**UNCHECKED:**
- Census cache-miss runtime.
- Same-colo KV read-after-write visibility.
- The KV plan and its write quota.
- The Mac seat's hooks, timers, Python/zlib and whether it still publishes.
- Autosync per-run cost under a real session.
- Whether any past publish landed inside a failed-build window.
- The exact wall time of the nine rigor detectors on a quiet machine. Two verifiers measured 68.8 s sequential and 8.4 s parallel on a loaded host.
- The behaviour of C1 on mobile widths (the probes ran at desktop sizes).
