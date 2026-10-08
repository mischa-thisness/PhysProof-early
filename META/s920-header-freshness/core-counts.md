# s920 header freshness audit -- slice: core-counts

Checkpoint file, appended one finding at a time. READ-ONLY audit; no tracked file edited.

## F1 (client map) renderStats/renderHeader inputs
- renderStats: dashboard/src/html/client-app.js:7937-8357. Reads appData.state.sorry_db.stats (7940-7951),
  appData.sessions + db.session for sessionCount (7956-7961), intelData.trust_weighted (8025), intelData.effort (8056),
  intelData.pillars.pillars (8106), appData.state.build_status (8266), appData.lastSync || state.synced_at (8264), recentProofTrend() from intelData.proof_kind.history (3460).
- appData <- fetchData() GET /api/state?include=sessions,events,sysmetrics[&lite=1] (client-app.js:21492).
- intelData <- loadIntelData() GET /api/intelligence (client-app.js:5942), deferred to requestIdleCallback (22676, 8820).

## F2 (live vs local at 2026-10-07T00:37Z) -- all core counts currently match
- Live /api/state: sorry_db.stats done=650 open=7 ready=7 blocked=0 stuck=0 in_progress=0; sorry_db.session=920; build_status=clean; git_hash=50f5f1589; synced_at/lastSync=2026-10-07T00:32:43.688Z; lastActivity=00:36:30Z.
- Local .sorry-db (mtime 00:31:48Z): same stats. .session-number=920.
- Live intel trust_weighted 650 -> 599.8 (0.9228), generated 00:31:54Z == local .trust-weighted.json.
- Live intel effort.counts total_attackable=2 total_open=7 yellow=2 red=0 == local .effort-summary.json (00:31:48Z).
- Live intel pillars 2/6 SHAPED (generated 00:19:07Z) == fresh read-only `release-audit.py --pillar X --json` for all 6 keys (awareness/bootstrap SHAPED, yang-mills/gup/riemann/qcu BLOCKED 1 blocker each).

## F3 pillars pill: producer not on push/deploy path
- .pillar-progress.json written only by scripts/pillar-progress.py, called from scripts/end-session.sh:412 and scripts/superend-session.sh:588.
- NOT called by scripts/refresh-dashboard-metrics.sh (full list lines 21-40) which push-dashboard.sh:78 runs. push-dashboard.sh:1049-1056 ships whatever .pillar-progress.json is on disk.
- Gap: a mid-session push / loop deploy ships the pillar verdicts measured at the last make end, even if docs/pillar-criteria.json, .axiom-stratification.json, .proof-kind-summary.json or .refuted-axioms.json (release-audit.py inputs, lines 38-43) changed since. Not stale right now.

## F4 fresh derivation of sorry counts (read-only)
- Extracted the Python heredoc of scripts/sorry-scan.sh, pointed it at a scratch COPY of .sorry-db (mkstemp dir patched to the scratch dir), ran from repo root:
  result total=8 open=7 orphaned=1 done(scanner)=664 ready=7 blocked=0 stuck=0 in_progress=0 permanent=32 vacuous=3.
- Matches live stats (scanner done 664 == live done_scanner_raw 664; published done 650 is classify-proof-kind's repair, done_source field).
- Newest PhysProof/**/*.lean mtime = 2026-10-07T00:09:57Z < .sorry-db mtime 00:31:48Z, census stamp == current lean_max_mtime -> no un-scanned Lean edits right now.
- Real .sorry-db untouched (mtime still 00:31:48Z).

## F5 (client) intel landing never re-renders the stats row
- loadIntelData success path (client-app.js:5942-5972) swaps intelData then calls only refreshHardNowChip() (15565-15578, rewrites #hardnow-chip). Comment at 5963 says explicitly "not renderStats()".
- renderStats callers: 21799 (full data re-render), 21409 (popstate), 18539 (navigateTo). None on intel arrival.
- Pills that read intelData in renderStats: closed trust-weighted (8025-8038, else fallback raw done/(open+done) 8039-8047), the work (8056-8067, else readyCount/(ready+stuck+blocked)), pillars (8106, hidden when null), latest-session trend arrow (recentProofTrend 3460 -> intelData.proof_kind.history).
- First load: /api/state is preloaded in head (fetchData 21503-21509) while intel starts on requestIdleCallback (22676). If state lands first, header shows fallback "650 / 657 closed (tracked) 99%" and "the work 7/7" instead of "650 -> 599.8 92%" and "2/7", with no pillars pill, until the next full renderStats.
- After a push: lite tick sets heavyStale -> loadIntelData(true) + setTimeout(fetchData,80) (21540-21556). Full state re-render uses whatever intelData exists then; if the forced intel refetch lands after it, header keeps the PREVIOUS push's trust-weighted/the-work/pillars values.
- Measured transfer (gzip): /api/state 1,073,127 B 1.13 s; /api/intelligence 207,791 B 0.42 s (curl -w size_download,time_total, 2026-10-07T00:4xZ). Race usually favours intel, so PLAUSIBLE, not observed.

## F6 (client) /live incremental-event path skips renderStats
- client-app.js:21691-21749: when only events changed and currentView==='live', new events are prepended and the function returns before renderHeader/renderStats (21798-21799).
- Idle lite tick early return (21683-21689) also skips renderStats.
- So on /live the stats row re-renders only when lastSync or sessionsSig changes (or on navigation). Combined with F5 the stale-intel state can persist for a whole push interval on /live.

## F7 (client) "Last activity ... | build: ..." line is never rendered; the ⧖ pill freezes
- renderHeader computes syncHtml = 'Last activity ' + relTime(latestTime) + ' | build: ' + buildStatus (client-app.js:7130) but renderHeaderHtml(navHtml) (7523-7559) never receives or emits syncHtml; grep "syncHtml" -> only 7115/7130/7133/7136. Dead string. Only isRecent (live dot, 7139) is used.
- The ⧖ pill (8272-8274) renders relTime(appData.lastSync || state.synced_at) -- lastSync only, not lastActivity -- once per renderStats.
- updateRelativeTimes (16759-16764, every 30 s via 22687) refreshes only '.event-time[title]' elements; updateGaugeAgeLabels (15839) only '.gauge-age'. Neither touches the ⧖ pill, so its "Nm ago" text is frozen at the value computed at the last full re-render (F6: on /live that can be one push interval).

## F8 build pill: producer/consumer vocabulary mismatch hides non-clean states
- Client renders the build pill only when state.build_status is 'clean' or 'broken' (client-app.js:8267-8271).
- Producer push-dashboard.sh:1126-1154 _build_status_from_disk returns 'clean', 'unknown' (stamp older than a .lean/lakefile/toolchain), or 'errors' (.last-build-output.exit != 0); env 'broken' passes through (push-dashboard.sh:63, start-session.sh:1103).
- deploy-dashboard.sh:863 and session-loop make deploy pass SKIP_BUILD=1 with no BUILD_STATUS -> default 'unknown' (push-dashboard.sh:58) -> disk check -> 'errors'/'unknown' possible -> pill silently disappears instead of showing a red/unknown verdict.
- start-session.sh:296-298 maps a lake lock timeout (exit 75, nothing built) to ERRORS=1 -> BUILD_STATUS="broken" (1103): publishes a failed verdict for an unmeasured tree.
- Now: live 'clean'; fresh disk: .last-build-output.exit=0, .last-build-output.target='' (full build), .build-clean-stamp 2026-10-07T00:11:27Z, no PhysProof/**/*.lean newer than the stamp (find -newer), log tail "Build completed successfully (8770 jobs)". Not stale.

## F9 burndown sparkline: not rendered (dead + shape-broken)
- renderBurndownSpark (client-app.js:16584-16602) has no caller: `grep -rn renderBurndownSpark dashboard/src/` -> only its definition. No burndown appears in the header.
- Its data: deriveBurndownHistory (16559) returns appData.history <- /api/state history.slice(-100) (routes.js:329) <- KV "history", appended once per /api/sync (routes.js:764-772) with fields {timestamp,total,done,ready,blocked,stuck,git_hash}. renderBurndownSpark reads p.open, which those rows do not carry -> would plot NaN if it were wired.
- History append is a non-atomic KV read-modify-write (routes.js:480-490 comment); rows are per-sync (live: 3 rows within 12 min, 00:20/00:27/00:32Z), not per-session.
- Live last row total=8 done=650 ready=7 blocked=0 stuck=0 git_hash=50f5f1589 == fresh scan.

## F10 "blocked" / "in progress" / "unblocked" semantics
- blocked pill (8081) and in-progress pill (8082) render only when > 0; both 0 live and fresh.
- stats.blocked/in_progress count ENTRY statuses (sorry-scan.sh:843,846). Entry status is inherited from the previous db row (sorry-scan heredoc line ~433 'status' in carried fields); node-level dependency blocking (heredoc 705-717) does not feed stats.blocked. The only writer of 'in-progress' is scripts/update-sorry.py --status (no expiry, no automated reset found by grep). Tooltip "an agent is attempting right now" is therefore a persisted manual mark, regenerated per push but not a liveness signal.
- "unblocked": no separate pill since s577; it is the onclick key of "the work" (8076, showStatTip('unblocked')).
- the work = effort.counts total_attackable/total_open (8058-8062) <- .effort-summary.json <- effort-check.py --write-json (refresh-dashboard-metrics.sh:27). Fresh `effort-check.py --write-json <scratch>` -> attackable 2, open 7, yellow 2, red 0 == live.

## F11 "latest session" (sessionCount) chain and lag windows
- Client: sessionCount = max(state.sorry_db.session, max parseInt(id) over appData.sessions) (client-app.js:7956-7961); pill at 8313-8319; trend arrow from intelData.proof_kind.history (3460-3470).
- sorry_db.session is injected at push time from .session-number (push-dashboard.sh:116-121); .session-number is written ONLY by start-session.sh:190.
- appData.sessions = KV "sessions" (capped 100, routes.js:837) sliced to last 30 by /api/state (routes.js:326); written by /api/session POSTs (journals, end-session path).
- Live: sorry_db.session=920, sessions max id=919 -> pill 920. Fresh: .session-number=920 (mtime 2026-10-07T00:28:18Z). Not stale.
- Lag windows: (a) between start-session.sh:190 bump and its push at :1101 -- measured this session 00:28:18Z -> lastSync 00:32:43Z = 4m25s showing 919; (b) start-parallel-session.sh:33-35 derives SESSION_NUM from JOURNAL files but never writes .session-number, then pushes (:275) the old value; (c) a push from the other seat replaces current-state wholesale (routes.js:710-718) with that seat's .session-number -- the client max() only floors it at the newest pushed journal id (N-1 during a live session).
- Unrelated trap: /api/state also returns a top-level `sessionCount` = length of the capped blob (100, routes.js:301/327), not a session number; the header does not read it.

## F12 publish-path matrix (who regenerates before sending)
- push-dashboard.sh:78 ALWAYS runs refresh-dashboard-metrics.sh (sorry-scan.sh :21, 4 detectors :22-25, classify-proof-kind :26, effort-check :27, axiom-stratification :30, compute-trust-weighted :31, ...). Added 53888e285 (2026-09-22). So closed/the work/blocked/in progress/ready are re-measured on every publish path that goes through push-dashboard.sh: start-session.sh:1101/1103, end-session.sh:1744, superend-session.sh:906, deploy-dashboard.sh:51+863, Makefile sync:896, regenerate:881, supersession:300, start-parallel-session.sh:275, session-loop loop_publish -> make deploy.
- NOT re-measured on push: .pillar-progress.json (only end-session.sh:412, superend-session.sh:588); .axiom-closure-census.json (classifier input for warrant_empty/sorry_transitive; only start-session.sh:647, end-session.sh:457, cached on .lean mtime); .session-number (start-session.sh:190); build verdict (all lifecycle callers pass SKIP_BUILD=1; push reads disk stamps, push-dashboard.sh:1126-1154).
- Aggregate-older-than-inputs right now: .pillar-progress.json 00:19:07Z vs its release-audit inputs .proof-kind-summary.json 00:31:48Z and .axiom-stratification.json 00:31:54Z (fresh release-audit verdicts coincide, so no visible staleness).
- No state push between lifecycle events: .githooks/post-commit syncs only Claude.Nature.md/heartbeats.md. In an interactive (non-loop) session the header counts reflect the start-session push until make end / make deploy, regardless of commits that close sorrys.
- Silent abort: refresh is fail-closed (`|| exit $?`; sorry-scan flock -w 120 at sorry-scan.sh:26, count-floor guard heredoc ~867), push aborts under set -e, and start-session swallows it (`|| true`, 1101) while end-session only prints "(dashboard sync failed)" (1799). Live then keeps the previous push's numbers with no client-visible marker except the ⧖ age (F7: frozen).

## Line-number correction (file lines, not heredoc lines)
- Status carry-over: scripts/sorry-scan.sh:467 (fields list incl. 'status'); node dependency blocking: sorry-scan.sh:739-751; flock: sorry-scan.sh:26; count-floor guard: sorry-scan.sh:867.

## UNCHECKED
- Re-running classify-proof-kind.py / compute-trust-weighted.py to a scratch path: both write fixed in-repo paths (.proof-kind-summary.json even with --no-write, classify-proof-kind.py:682; .trust-weighted.json at compute-trust-weighted.py:255), so the published 650 / 599.8 were not independently recomputed; freshness inferred from store mtimes (00:31:48Z / 00:31:54Z) postdating the newest .lean edit (00:09:57Z) and a current census stamp.
- Mac seat's push-dashboard.sh version (whether it carries the refresh step): not inspectable from here.
- Browser-side race order in F5 (not reproduced in a browser).
