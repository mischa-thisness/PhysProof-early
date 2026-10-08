# s920 header-freshness audit — slice: publish-paths

Auditor: subagent (read-only on repo). HEAD at start: 50f5f1589 (2026-10-06 18:19:38 -0600).
Findings appended one at a time below. Every claim cites file:line or a command.

## F1 — push-dashboard.sh is itself a partial regenerator (the common send step)

Every data publish funnels through `scripts/push-dashboard.sh` (POST /api/sync, push-dashboard.sh:1296).
Before building the payload it runs, unconditionally:
- `bash scripts/refresh-dashboard-metrics.sh "$UNIVERSE_FILE"` (push-dashboard.sh:77; `set -euo pipefail` at :13 so a failure aborts the push).
  refresh-dashboard-metrics.sh:21-39 regenerates, in order: `.sorry-db` (sorry-scan.sh), `.conditional-form-report.json`,
  `.axiom-discharge-report.json`, `.exfalso-vacuous-report.json`, `.conclusion-defeq-report.json`, `.proof-kind-summary.json`
  (classify-proof-kind.py), `.effort-summary.json`, `.module-import-graph.json`, `data/experiment-benchmark.json`,
  `.axiom-stratification.json`, `.trust-weighted.json`, `.references-db` (scan-references.py), `.signature-registry`,
  universe metrics -> a mktemp file (compute-universe-metrics.py --local), `.decl-index.json`, `.progress-observatory.json`,
  `.session-continuity.json`.
- `python3 scripts/extract-heartbeats.py` -> heartbeats.json (push-dashboard.sh:82-84, failure swallowed `|| true`).
- Live in the payload builder (not a file): `sorry_db.derived_bounds` grep of Validation/*.lean (:131-158), `audit_db.auto_checks`
  via structure-field-audit / tautology-audit / instance-sorry-audit run live (:171-182), weak-axiom grep (:324), lean_file_index glob,
  `build_status` from `.last-build-output.exit` + `.build-clean-stamp` mtime check (:1125-1156), git_hash, ROADMAP.md read raw (:1191-1213).
- Lake build: only when SKIP_BUILD is unset (push-dashboard.sh:59-65). deploy-dashboard.sh:863 passes SKIP_BUILD=1.

Sent AS-IS from disk (no regeneration anywhere in push-dashboard.sh) — header-relevant ones starred:
`.audit-db` base, `.narratives-db`* (plain-lang pill), `.priority-ranking.json` (hard-now chip, UNCHECKED which field),
`.triage-report.json`, `.sketch-db.json`, `.strategy-index.json`, `.empirical-slack-report.json`, `.axiom-closure-census.json`,
`.axiom-dependency-matrix.json`, `.unused-hypothesis-report.json`, `.honesty-self-test.json`* (honesty pill),
`.rigor-suite.json`* (rigor pill), `.witness-depth-report.json`, `.retrospective.json`, `.emission-analytics.json`* (sessions-pill tooltip),
`.contagion-heatmap.json`, `.file-confidence.json`, `.pillar-progress.json`* (pillars pill), `.literature-index.json`* (sources pill),
`.session-briefing.md`, `.last-build-output.exit`/`.build-clean-stamp` (build pill — read, never produced here),
`heartbeats.md` (source of heartbeats pill; heartbeats.json regenerated from it). Evidence: grep of `isfile('...')` in push-dashboard.sh
lines 162-1107 (command: `grep -n "isfile('" scripts/push-dashboard.sh`).

## F2 — `rigor` pill: aggregate stamp fresh, 3 of 9 inputs ~10 weeks old

`.rigor-suite.json` (rigor pill, client-app.js ~8249-8256 reads intelData.rigor_suite) is produced by scripts/rigor-summary.py, which
"Reads each detector's own report dotfile" (rigor-summary.py:5) — it never runs the nine detectors. The only lifecycle caller is
end-session.sh:428. The nine detectors themselves are called only from Makefile targets (`grep -ln detect-dimensional-inconsistency
scripts/*.sh Makefile .githooks/*` -> Makefile only; same for detect-empirical-slack). Measured now (stat + embedded `generated`):
- .rigor-suite.json                      generated 2026-10-07T00:19:07Z  (fresh stamp)
- .conjunct-independence-report.json     2026-07-30T01:22Z
- .orphan-premise-report.json            2026-07-30T01:22Z
- .phantom-enforcement-report.json       2026-07-30T01:22Z
- .empirical-slack-report.json           2026-08-30T20:57Z
- .measurement-hygiene-report.json       2026-09-01T18:24Z
- .unfalsifiable-prediction-report.json  2026-09-01T18:24Z
- .dimensional-consistency / .construction-tautology / .kernel-trust: 2026-10-05/06
=> No publish path regenerates the rigor inputs. STALE-BY-CONSTRUCTION (inputs), even though its own stamp is fresh.

## F3 — end-session.sh (make end): what Phase A/B regenerate, and Phase E races

Phase A (end-session.sh:174-510) regenerates, beyond what push's refresh re-does anyway: `.strategy-index.json` (:391),
`.triage-report.json` (:396), `.sketch-db.json` (:397), `.priority-ranking.json` + `.contagion-heatmap.json` (:398-399),
`.axiom-dependency-matrix.json` (:409), `.pillar-progress.json` (:412), `.literature-index.json` (:413), `.rigor-suite.json` (:428,
aggregate only — see F2), `.unused-hypothesis-report.json` (:443-447), `.axiom-closure-census.json` (:457), `.trust-factors.json` (:462),
`.honesty-self-test.json` (:470), `.witness-depth-report.json` (:487), `.emission-analytics.json` (:508).
Phase B (:873-977): `generate-guards.py`, CLAUDE.md context, doc AUTO-STATE refill incl. dashboard/src/html/glossary.js (:906-907) — CODE, not data.
Phase E (:1728-1800): push-dashboard.sh in background (:1743-1746, SKIP_BUILD=1, BUILD_STATUS=derive_build_status) — which re-runs
refresh-dashboard-metrics.sh (F1).
Races inside Phase E (all started with `&` in the same block):
- `compute-universe-metrics.py` WITHOUT `--local` (:1760-1763) — that mode POSTs /api/universe-metrics itself
  (compute-universe-metrics.py:859-866, 921-925), the same KV key "universe-metrics" that /api/sync writes (routes.js:750, :354).
  It reads `.sorry-db` while push's refresh is running `sorry-scan.sh`, which rewrites `.sorry-db`. Two writers, last-wins, no ordering.
- `retrospective.py` (:1768-1771) writes `.retrospective.json` concurrently with push reading it (push-dashboard.sh:868) -> the pushed copy is
  whichever finished first (normally the previous session's).
- `emit.sh session_end` (:1756) runs concurrently; header "latest session" reads sorry_db.session (.session-number) + appData.sessions.
Gate: Phase E (and therefore the ONLY data push of make end) is skipped entirely when COMMIT_OK=0 (:1725-1727): phantom session,
missing SVG, truth-critical integrity regression, vacuous cycle (:1582-1598) or a failed commit -> header keeps the previous publish.
Phase E is a DATA sync; glossary.js and any client code committed in Phase D are not deployed (end-session.sh:1838-1892 prints a notice;
outside the loop nothing deploys).

## F4 — session-loop.sh loop_publish (every `resume`)

Order per iteration: `end-session.sh --warm` (session-loop.sh:714; its Phase E push, F3) -> `loop_publish` (:727) =
`git push origin HEAD` (:229) -> `deploy-dashboard.sh` (:275-276) -> backup. Final `end` path: :895 then loop_publish :906.
`--warm` sets SKIP_REDUNDANT (end-session.sh:164-165), which skips only read-only Phase A checks (vacuous, sig-drift, contagion,
struct-field, instance-sorry, tautology, vacuous-axiom, nolint: end-session.sh:232-347); the store producers at :380-510 still run.
Gaps: (a) deploy is SKIPPED when the push failed and commits are unpushed (provenance-lag guard, :268-273) -> header keeps the
Phase-E data push but not code; (b) LOOP_SKIP_PUBLISH=1 skips everything (:219-222); (c) if end-session exits non-zero the loop
stops with nothing published (:714-721). Net per clean iteration: 2 data pushes (Phase E + deploy:863) + the next iteration's
start-session push (start-session.sh:1100-1104).

## F5 — Makefile targets that publish

- `make sync` (Makefile:895-896) and `make regenerate` (:866-881) and `make supersession` (:270-300) call push-dashboard.sh WITHOUT
  SKIP_BUILD -> the push itself runs `scripts/lake-build.sh` (push-dashboard.sh:59-65) before syncing. They also run
  `compute-universe-metrics.py` without --local (:878, :298) = a separate POST /api/universe-metrics ahead of the /api/sync write.
  `regenerate`/`supersession` additionally regenerate `.narratives-db` (generate-narratives.py :872, :292) and papers.
- `make deploy` (:888-889) = deploy-dashboard.sh (F6 below).
- `make superend` (:312-313) = superend-session.sh: push (superend-session.sh:906, BUILD_STATUS=clean asserted, but
  push-dashboard.sh:1125-1131 re-checks the stamp so 'clean' is not trusted) then deploy (:916). superend regenerates
  `.pillar-progress.json` (:588), `.literature-index.json` (:589), classify-proof-kind (:569), narratives (:856) — but NOT
  rigor-summary, test-honesty-detectors, emission-analytics, contagion-priority (grep of superend-session.sh for each: no hits).

## F6 — make deploy = deploy-dashboard.sh

1. refresh-dashboard-metrics.sh into a mktemp universe file that is then DELETED (deploy-dashboard.sh:50-55) — run only so the
   atlas preflight sees fresh reports; 2. build-proof-atlas.py (:58); 3. paper bundlers (:72-80); 4. `npm run build` (:84) — esbuild
   bundles client-app.js (incl. hand-coded FORMAL_BOUNDS/PHYS_DATASETS used by the empirical tooltip) and ROADMAP.md as the
   /api/roadmap fallback (dashboard/esbuild.config.mjs:49-85); 5. JS validation, narrative gate, wrangler smoke; 6. Worker PUT;
   7. KV puts: claude-md, lean-file:*, decl-index (rebuilds .decl-index.json again, :621), atlas, papers (.papers-db as-is);
   8. Layers 1-3 against prod; 9. push-dashboard.sh with REQUIRE_DASHBOARD_SYNC=1 SKIP_BUILD=1 (:863) -> refresh runs a SECOND time
   (push-dashboard.sh:77); 10. Layer 4 probes. So the atlas is built from refresh #1 and the header data from refresh #2, minutes apart.
   Stores make deploy never regenerates: everything in F1's "sent as-is" list (pillars, literature, honesty, rigor, emission analytics,
   priority, narratives, ...). A deploy issued between sessions ships whatever the last `make end` left.

## F7 — .githooks/post-commit (core.hooksPath=.githooks, `git config core.hooksPath` -> .githooks)

Only two partial syncs, backgrounded, each gated on the file being in the commit and its hash differing from the last sync:
- Claude.Nature.md -> sync-nature.sh -> POST /api/claude-nature (post-commit:19-29; sync-nature.sh:81).
- heartbeats.md -> extract-heartbeats.py + extract-heartbeat-signals.py + sync-heartbeats.sh -> POST /api/heartbeats
  (post-commit:31-44; sync-heartbeats.sh:97) = KV "heartbeats".
The header `heartbeats` pill does NOT read /api/heartbeats: it reads intelData.heartbeats_summary (client-app.js ~8283-8286), which
is built inside push-dashboard.sh (:1081-1094) and stored in KV "intelligence" (routes.js:744). So a heartbeat committed between full
pushes updates /api/heartbeats (and the plain-lang mean, which reads heartbeatsData from /api/heartbeats, client-app.js ~8303-8307)
but leaves the heartbeats pill count at the previous full push. Live check at 18:39 MDT: both read 687 / latest 688
(curl /api/intelligence .heartbeats_summary vs /api/heartbeats .count) — consistent NOW only because a full push ran at 00:32:43Z.
No other hook publishes (pre-commit does not; UNCHECKED beyond `grep -n curl .githooks/pre-commit`, see F8).

## F7b — timers / cron on this seat

`crontab -l` -> empty. `systemctl --user list-timers --all` -> physproof-daemons.timer (every 180s) runs scripts/daemon-watchdog.sh,
which only keeps emit-sysmetrics.py / push-inverter.sh alive and emits a loop-dormant alert (daemon-watchdog.sh body; start-daemons.sh
ensure_daemon sysmetrics/inverter). physproof-backup.timer runs backup-offsite.sh --auto. NO timer regenerates or publishes any
header store; nothing publishes header data while no session/loop/deploy is running. Mac seat timers: UNCHECKED (not reachable).

## F8 — existing post-publish checks compare liveness/shape, never values

- deploy-dashboard.sh Layer 1 (:~735-755): prod HTML size >= 1000 and contains "app-shell", id="header", id="content".
  Layer 2: inline JS parses (vm.Script). Layer 3: tests/dashboard-smoke.js Puppeteer (#app-shell/#header/#content visible).
  Layer 4 (:871-978): `/api/state?include=`, `/api/heartbeats`, `/heartbeats.xml`, `/api/atlas/manifest` -> HTTP 200 + JSON/XML
  parse only (probe_route :880-898); atlas hash == source preflight hash (:910-919) — the ONLY value comparison, and it covers the
  atlas, not header data; `/api/atlas/bin/<hash>` gzip size; `/api/session/<newest journal on disk>` 200.
  Nothing compares /api/state sorry_db.stats, /api/intelligence (trust_weighted, effort, pillars, rigor, honesty, literature,
  heartbeats_summary, experiment_benchmark, axioms), universe-metrics, /api/progress or /api/roadmap against local values, revision
  (state.git_hash) or generation stamps. /api/intelligence, /api/progress, /api/roadmap, /api/universe-metrics are not probed at all.
- push-dashboard.sh: success = HTTP 200 from /api/sync (:1302-1309) + `/api/session/<latest>` 200 (:1548-1566; failure only prints).
- tests/: header-producers-regression.py, header-stats-regression.mjs, progress-*.mjs, roadmap-*.mjs, push-dashboard-prerequisites.py,
  sync-universe-metrics.mjs are unit/fixture tests run by `make test` (Makefile:507-551); none fetches the live site.
- scripts/freshness-watchdog.py `dashboard_sync` (:170-181) measures the mtime of `.emit-stats-done` — touched by `emit.sh --stats`
  (telemetry) — not the time of the last /api/sync; the header data can be days old while this check is GREEN.

## F9 — start-session.sh (make session) push

The push is FOREGROUND, not background: start-session.sh:1100-1104 `BUILD_STATUS=clean|broken SKIP_BUILD=1 SKIP_BRIDGE=1
SKIP_JOURNALS=1 bash scripts/push-dashboard.sh 2>&1 | sed ... || true` (any failure is swallowed, printed only to the console).
Regenerated before it (steps 0-10): lake build (:270-300, cached in warm mode :274-276), freshness-watchdog --repair (:255 ->
strategy index / emission-analytics when stale, freshness-watchdog.py:287), sorry-scan, axiom-stratification (:598), conditional-form
(:604), axiom-dependency-matrix (:610), experiment-benchmark (:616), unused-hypothesis (:622), axiom-discharge (:628), exfalso (:634),
axiom-closure-census -> classify-proof-kind -> trust-factor (:647-649), triage/sketches/contagion-priority (:580-592), effort-check (:781).
NOT regenerated by start-session (grep -c = 0 for each): pillar-progress, extract-literature, rigor-summary, test-honesty-detectors,
generate-narratives, compute-trust-weighted (the push's refresh re-does trust-weighted). So pillars / sources / rigor / honesty pills
at session start carry the previous `make end`'s values.

## F10 — "closed (trust-weighted)" headline: census not refreshed by push/deploy (fails open)

Every push re-runs classify-proof-kind.py + compute-trust-weighted.py (refresh-dashboard-metrics.sh:26, :31) but NOT
axiom-closure-census.py. classify-proof-kind.py:216-220 says its sorry_transitive bucket "FAIL[S] OPEN — a stale or absent census
silently returns everything to `genuine` — so the census must be regenerated before the classifier"; warrant_empty reads the same
census (classify-proof-kind.py:10). Paths that run the census before sending: start-session.sh:647, end-session.sh:457. Paths that
do not: deploy-dashboard.sh standalone (`make deploy` mid-session after .lean edits), `make sync`, `make regenerate`, `make supersession`
(only via its start-session phase), superend-session.sh (grep: no axiom-closure-census). On those paths the header's "closed" and
"trust-weighted" values can carry a fresh `generated` stamp (trust-weighted.json:generated) over a stale census. Right now the census
is fresh: census.lean_max_mtime 1791331797.356 == newest .lean mtime (python check), so stale_now = no.

## F11 — build pill disappears instead of reporting a non-clean build

Client renders the build pill only for 'clean' or 'broken' (client-app.js ~8262: `if (buildStatus === 'clean' || buildStatus === 'broken')`).
push-dashboard.sh `_build_status_from_disk` (:1125-1156) returns 'errors' when `.last-build-output.exit` != 0 and 'unknown' when any
.lean is newer than `.build-clean-stamp`; only start-session passes an explicit 'broken' env (:1103). So on make deploy / make end /
loop pushes a failed or not-yet-verified build silently REMOVES the pill rather than showing ✗ or "?". Live now: build_status=clean,
`.last-build-output.exit`=0 and stamp 18:11:27 (stat), so stale_now = no.

## F12 — /api/sync is last-writer-wins: no revision/recency guard across paths or seats

routes.js:684-762 (/api/sync handler) validates schema only (progress, session_continuity, roadmap) and then overwrites
current-state, intelligence, universe-metrics, progress-observatory, roadmap, ... unconditionally, stamping synced_at=now
(:716, :762). It never compares body.git_hash / progress.source_revision with what is stored. So any push from an older
working tree — the Mac seat at an older revision, a worktree, or a push that read a store mid-rewrite — regresses every header
stat while making it LOOK fresh (synced_at, "⧖ just now"). Same for the second writer of "universe-metrics" (POST
/api/universe-metrics, routes.js:349-358; F3/F5). Live now: state.git_hash 50f5f1589 == local HEAD (curl /api/state).

## F13 — header "Last activity" is kept fresh by telemetry, independent of data age

renderHeader (client-app.js:7119-7130) shows `Last activity <relTime(max(lastSync,lastActivity))>`; lastActivity is bumped by every
event (routes.js:401, 416, 457, 467, 505), and physproof-daemons.timer (every 180s) keeps emit-sysmetrics.py alive (F7b). The stats
pill "⧖" (client-app.js:8264-8276) uses lastSync/synced_at only. So the masthead reads "Last activity Ns ago" while the header numbers
can be as old as the last /api/sync (no path runs between sessions; F7b).

## MATRIX — header-feeding store × publish path

Paths: P1 start-session push (start-session.sh:1100-1104) · P2 make end Phase E (end-session.sh:1743-1746) · P3 loop iteration
(P2 then loop_publish -> deploy, session-loop.sh:714,727,276) · P4 make deploy standalone (deploy-dashboard.sh:51,863) ·
P5 make sync (Makefile:896) · P5b make regenerate / supersession (Makefile:881 / :300) · P6 make superend (superend-session.sh:906,916) ·
P7 post-commit hook · P8 systemd timers/cron.
Legend: R = regenerated before send · S = sent as-is from disk (can be stale) · N = not sent. "R(push)" = regenerated by
push-dashboard.sh's own refresh-dashboard-metrics.sh call, i.e. on every path that pushes.

| store (header stat)                                   | P1 | P2 | P3 | P4 | P5 | P5b | P6 | P7 | P8 |
|-------------------------------------------------------|----|----|----|----|----|-----|----|----|----|
| .sorry-db (fallbacks, blocked, in-progress, hard chip)| R(push) all push paths ------------------------------| N  | N  |
| .trust-weighted.json/.proof-kind-summary (closed)     | R(push) all push paths ------------------------------| N  | N  |
| .axiom-closure-census.json (input: closed, Progress)  | R  | R  | R  | S  | S  | S/R*| S  | N  | N  |
| .effort-summary.json (the work)                       | R(push) all ------------------------------------------| N  | N  |
| .pillar-progress.json (pillars)                       | S  | R  | R  | S  | S  | S   | R  | N  | N  |
| data/experiment-benchmark.json (empirical)            | R(push) all ------------------------------------------| N  | N  |
| FORMAL_BOUNDS/PHYS_DATASETS in client-app.js (emp. tooltip) | N | N | R(build) | R(build) | N | N | R(build) | N | N |
| sorry_db.derived_bounds (derived; live grep)          | R(push) all ------------------------------------------| N  | N  |
| .axiom-stratification.json (axioms)                   | R(push) all ------------------------------------------| N  | N  |
| universe-metrics (physics pills; tmp file)            | R(push) all; + 2nd direct POST in P2,P3,P5b,P6 ---------| N  | N  |
| .honesty-self-test.json (honesty)                     | S  | R  | R  | S  | S  | S   | S  | N  | N  |
| .rigor-suite.json aggregate (rigor)                   | S  | R  | R  | S  | S  | S   | S  | N  | N  |
|   its 9 detector report dotfiles                      | S  | S  | S  | S  | S  | S   | S  | N  | N  |
| build status (.last-build-output.exit/.build-clean-stamp) | R | S | S | S | R(lake) | R(lake) | S | N | N |
| synced_at / last-sync (⧖)                             | worker stamps now on every /api/sync -----------------| N  | N  |
| .literature-index.json (sources)                      | S  | R  | R  | S  | S  | S   | R  | N  | N  |
| heartbeats.json -> heartbeats_summary (heartbeats)    | R(push) all ------------------------------------------| /api/heartbeats only, pill N | N |
| .references-db (plain-lang)                           | R(push) all ------------------------------------------| N  | N  |
| .narratives-db (plain-lang)                           | S  | S† | S† | S  | S  | R   | R  | N  | N  |
| .session-number / journals (latest session)           | R‡ | R  | R  | R  | R  | R   | R  | N  | N  |
| .proof-kind-history.jsonl (trend arrow)               | appended by every push itself ------------------------| N  | N  |
| .emission-analytics.json (sessions tooltip)           | R?§| R  | R  | S  | S  | S   | S  | N  | N  |
| .progress-observatory.json (Progress summary)         | R(push) all (inputs: hand-reviewed evidence + census row above) | N | N |
| ROADMAP.md (/roadmap; header summary is static text)  | read raw (working tree) on every push; bundled fallback only on build | N | N |

\* make supersession runs start-session.sh first (Makefile:279) so census R; make regenerate S.
† end-session.sh:376 only evicts stale narratives (evict-stale-narratives.py); generation is manual.
‡ P1 sends sorry_db.session but SKIP_JOURNALS=1 (start-session.sh:1101) so appData.sessions is not refreshed.
§ only when freshness-watchdog.py --repair (start-session.sh:255) flags the analytics DB (freshness-watchdog.py:284-287).

Live-vs-disk at 2026-10-06 18:39-18:45 MDT (scratchpad cmp.py over curl'd /api/state, /api/intelligence, /api/progress, /api/roadmap):
every header field equal to disk (done 650, open 7, session 920, trust 650->599.8 @0.9228, work 2/7, pillars 2/6, empirical 329,
derived 66 (38/85 files), axioms 133, honesty 10/10, rigor 35/9, sources 471, heartbeats 687, emission sessions 851, git 50f5f1589,
build clean, progress generated 00:32:12Z rev 50f5f15896, roadmap == working-tree ROADMAP.md (uncommitted=true)).
Last /api/sync 2026-10-07T00:32:43Z. So nothing is stale NOW; the gaps are structural.

## STORES THAT NO PATH REGENERATES BEFORE EVERY SEND

1. .axiom-closure-census.json — input to "closed (trust-weighted)" (fail-open, F10) and Progress (self-discloses 'stale'). Only P1/P2.
2. .pillar-progress.json — "pillars". Only P2 (end-session.sh:412) and P6 (superend-session.sh:588).
3. .honesty-self-test.json — "honesty". Only P2 (end-session.sh:470).
4. .rigor-suite.json — "rigor". Aggregate only in P2 (end-session.sh:428); its nine input reports are regenerated by NO lifecycle path
   (Makefile targets only) — 3 inputs dated 2026-07-30 (F2).
5. .literature-index.json — "sources". Only P2 (:413), P6 (:589).
6. .emission-analytics.json — "latest session" tooltip. P2 (:508); P1 only on watchdog repair.
7. .narratives-db — part of "plain-lang". Only make regenerate / supersession / superend.
8. build-status inputs — P2/P3/P4/P6 never build; they derive from the stamp, and 'errors'/'unknown' hide the pill (F11).
9. FORMAL_BOUNDS/PHYS_DATASETS (empirical tooltip strict-bounds count) — hand-coded in client-app.js, only a code build changes them.
10. heartbeats pill — fresh on every full push, but the commit-hook path (P7) updates /api/heartbeats without it (F7).
Plus between sessions NOTHING publishes (P8 timers publish telemetry only), and any push is last-writer-wins (F12).

Erratum (exact lines via grep -n): build pill test is client-app.js:8267 (F11 said ~8262); heartbeats pill 8281-8286; rigor 8257;
honesty 8246; physics 8224-8243; closed 8027; the work 8056; pillars 8106; empirical 8127; derived 8168; axioms 8192;
emission 8211; sync ⧖ 8264; sessions 7957/8313; Progress/Roadmap summaries 8326-8327.
UNCHECKED: Mac-seat timers/hooks; runtime cost of adding pillar-progress.py / test-honesty-detectors.py / the 9 rigor detectors /
axiom-closure-census.py to refresh-dashboard-metrics.sh; whether re-running the 9 rigor detectors would change "35 actionable".
