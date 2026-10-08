# s920 header freshness — slice: empirical

Auditor: subagent (read-only). Started 2026-10-06 18:36 MDT (2026-10-07 00:36 UTC).
Live snapshot: `curl -s https://physproof.thisness.us/api/intelligence` -> scratch/live-intelligence.json (HTTP 200, 1,393,414 B).

## F1 — "empirical" pill: render site + data path

- Render: dashboard/src/html/client-app.js:8124-8160 (renderStats). Reads
  `intelData.experiment_benchmark.stats.total_experiments` (headline),
  `Object.keys(stats.domains)` (domain silhouette via vzMicroColsSvg, client-app.js:2264),
  `experimentVerdicts()` (client-app.js:2452: stats.pass_count / stats.fail_count) for the amber "▲N" failing-row marker,
  and `experiment_benchmark.experiments[].pass === false` for the tooltip flag summary (experimentFlagSummary, client-app.js:2461).
- Tooltip second clause "N/M strict bounds cleared by measurement at 1σ" comes from
  `FORMAL_BOUNDS` (hardcoded array, client-app.js:18880) x `PHYS_DATASETS` (= `${JSON.stringify(BUNDLED_DATA)}`, client-app.js:18572,
  from dashboard/src/lib/bundled-data.js:9). These are CODE-bundled: they change only on a code deploy (make deploy), never on a data push.
- Tooltip third clause "Spans 15 orders of magnitude in precision" is a hardcoded literal (client-app.js:8147). Not derived.
- Store: data/experiment-benchmark.json, shipped by scripts/push-dashboard.sh:906-928 as `intelligence.experiment_benchmark`
  {stats, generated, experiments[trimmed rows]}. push-dashboard.sh only READS the file; it does not regenerate it.
- Producer: scripts/extract-experiment-benchmark.py. Inputs: PhysProof/Validation/**/*.lean (`@experiment` + `@dashboard` docstring blocks,
  producer lines ~100-160 + 250-260) and .sorry-db (`load_sorry_free_set`, producer ~line 163) for the sorry_free flag. `pass` is the
  DECLARED `pass:` field of each @experiment block (normalize_experiment ~line 235), not a kernel-checked verdict.

### F1 freshness right now
- Live `experiment_benchmark.generated` = 2026-10-07T00:31:48.730162+00:00; local data/experiment-benchmark.json `generated` identical, mtime
  2026-10-06 18:31:48 -0600 (`ls --time-style=full-iso`), i.e. regenerated ~4 min before this audit started and already shipped.
- Fresh derivation: `python3 scripts/extract-experiment-benchmark.py --json > scratch/eb-fresh.json` (stdout mode, producer lines 423-425; does
  NOT write the tracked store — verified file mtime unchanged after the run).
  Fresh: 329 experiments / 78 files / 7 domains / 324 pass / 5 fail. Live: identical in every stats key; row sets identical; no pass diffs.
  Failing rows (live == fresh): COVibrationTest co_vibrational_spacing_ratio, BBNDeuteriumTest bbn_lithium7_observed, DigitalTest
  hogan_holographic_noise_prediction, MutationTest z_mass_mutant_rejected, MutationTest alpha_inverse_mutant_rejected.
- stale_now: NO.
- Side observation (not staleness): the producer warns that 4 files declare domains not in VALID_DOMAINS ('metamathematics' x3:
  ExpositionChannelTest, ProofEconomyTest, VericodingTest; 'neuroscience': LanguageOfThoughtTest) and falls back to the filename
  classifier, which is part of why "other" = 74 is the 2nd-largest column in the silhouette (scratch/eb-fresh.err).

## F2 — publish paths for the "empirical" store (data/experiment-benchmark.json)

CORRECTION to the brief's lesson (memory feedback_publish_path_measures_nothing): since commit 53888e285 (2026-09-22
"Audit dashboard against Lean source and enforce fresh publication") scripts/push-dashboard.sh:77 runs
`bash scripts/refresh-dashboard-metrics.sh "$UNIVERSE_FILE"` UNCONDITIONALLY, under `set -euo pipefail` (push-dashboard.sh:13), and
refresh-dashboard-metrics.sh:29 runs `python3 scripts/extract-experiment-benchmark.py || exit $?`. So EVERY push-dashboard.sh
invocation regenerates the benchmark store from Lean source before shipping, and a producer failure aborts the push (fail-closed).
(`git log -S'refresh-dashboard-metrics.sh "$UNIVERSE_FILE"' -- scripts/push-dashboard.sh` -> only 53888e285.)

Regenerated before send (file:line):
- push-dashboard.sh:77 -> refresh-dashboard-metrics.sh:29 (all callers below inherit this)
- make deploy: deploy-dashboard.sh:51 (refresh, fail-closed) and again inside deploy-dashboard.sh:863 (push-dashboard.sh)
- make end: end-session.sh:411 (fail-open: `|| echo "(benchmark unavailable)"`) then end-session.sh:1744 push-dashboard.sh (re-regenerates)
- make supersession: Makefile:289 (`|| true`) then Makefile:300 push-dashboard.sh
- make sync (Makefile:896), make regenerate (Makefile:881), start-session.sh:1101/1103 (background push, `|| true`),
  superend-session.sh:906, start-parallel-session.sh:275, scripts/push.sh:69 -> all via push-dashboard.sh:77.
Published WITHOUT regeneration: none found for this store. (UNCHECKED: whether any other script POSTs `intelligence` to /api/sync
directly — grep of `intelligence` writers limited to push-dashboard.sh; routes.js /api/sync handler writes KV "intelligence" only from
body.intelligence, routes.js ~line 744.)

Residual gaps for this store:
- (G1) Inputs to the store that are not themselves regenerated by refresh: `sorry_free` reads .sorry-db, which IS regenerated first
  (refresh-dashboard-metrics.sh:21 sorry-scan.sh). OK.
- (G2) `pass` is a hand-declared docstring field (`pass:` in each @experiment block), so "324 pass / 5 fail" is fresh-as-declared,
  not re-measured: a Lean edit that moves a measurement out of its band breaks the BUILD, not this flag. Not a staleness gap; a
  provenance caveat.
- (G3) The ~5 KB "Spans 15 orders of magnitude in precision" tooltip text is a literal (client-app.js:8147); never recomputed.

## F3 — "derived" pill (⊢ N + file-coverage meter)

- Render: client-app.js:8162-8184. Reads `db.derived_bounds.{count, files_with, files_total}` where db = state.sorry_db
  (live: /api/state -> state.sorry_db.derived_bounds; KV key "current-state", routes.js /api/sync ~line 718 `put("current-state")`).
  Modal: client-app.js:2756 reads appData.state.sorry_db.derived_bounds.items.
- Store: none on disk. Computed INSIDE push-dashboard.sh:121-159 at push time by regex `^\s*theorem\s+(\w*_matches_derived\w*)\b`
  over PhysProof/Validation/**/*.lean, nested into the sorry_db payload (`.sorry-db` on disk has no derived_bounds key — verified).
  Exception handler is `except Exception: pass` (push-dashboard.sh:158-159): if the scan throws, the key is simply absent and the
  pill disappears (client renders only when count > 0) — fail-quiet, not stale.
- Regenerated by: every push-dashboard.sh run (all paths in F2). Published without regen: none.
- Freshness now: live (lastSync 2026-10-07T00:32:43.688Z, git_hash 50f5f1589) count=66, files_with=38, files_total=85, items=66.
  Fresh (same regex, python over the working tree): 66 / 38 / 85; item sets identical. stale_now: NO.
- Scope notes (not staleness): one `_matches_derived` theorem lives outside Validation/
  (PhysProof/Foundations/Holography/AreaTheorem.lean:305 gw150914_horizon_area_theorem_matches_derived) and is not counted by design.
  No `lemma`/`private theorem`/attribute-prefixed variants exist (grep returned none). The count is a source-text count: it does not
  consult the build; 4 files carrying derived theorems contain the token "sorry" only in comments (GUTTest:589, QuantumSpeedLimitTest:565,
  CyclicUniverseTest:317/448, InformationTheoryBenchmarksTest:470), so no sorry'd derivation is counted today.

## F4 — "validated" sub-count (strict bounds N/M inside the empirical pill tooltip; no separate pill)

- There is no standalone "validated" pill any more: the s577/s581 merge folded it into "empirical"; showStatTip('validated') is an alias
  that opens the same modal (client-app.js:4096). The surviving header surface is the tooltip clause
  "N/M strict bounds cleared by measurement at 1σ" (client-app.js:8143) and, only when experiment_benchmark is absent, the pill value
  itself in amber/green (client-app.js:8154-8156).
- Computation: client-app.js:8084-8101 loops FORMAL_BOUNDS (hardcoded, client-app.js:18880, 17 bounds, 12 with `.bound`) over
  PHYS_DATASETS (client-app.js:18572 `${JSON.stringify(BUNDLED_DATA)}`, hand-curated dashboard/src/lib/bundled-data.js; per-dataset
  `updated:` stamps run 2006-03-01 .. 2026-04-04; last commit touching the file b38e77a2a 2026-08-05) via checkBound (client-app.js:19077).
- Store/endpoint: NONE at runtime. It is compiled into the worker bundle; only `make deploy` (deploy-dashboard.sh code path) changes it.
  No data push can update it, and no Lean source feeds it.
- Live vs fresh: evaluated FORMAL_BOUNDS+PHYS_DATASETS+checkBound extracted from the LIVE HTML (curl GET /, 2,203,401 B) with node
  (scratchpad valcount.js): 18/22. Same evaluation on the working tree (client-app.js + bundled-data.js): 18/22, checkBound byte-identical.
  stale_now: NO (relative to code). It is "fresh" only in the sense that nothing upstream exists to drift from.
- Not staleness but material for the reader: the 4 "failures" are artifacts of a strict `value − σ > bound` test applied to
  saturating/equality measurements, and the detail string is the Bell-test text "(does not violate LHV)" for every bound type:
  landauer-bound Q_erase 3e-21±2e-22 and Q_quantum 2.92e-21±1.5e-22 vs kT ln2 = 2.87e-21; glueball-hierarchy 0⁺⁺ 1.71−0.05 = 1.66 ≤ 1.66;
  asymptotic-freedom α_s(1.5T) 0.087−0.006 ≤ 0.0829 (scratchpad valfail.js output). This channel disagrees with the Lean-declared
  pass/fail of the empirical pill (5 fails, different rows — F1), so the tooltip shows two unreconciled verdict systems side by side.

## F5 — "sources" pill (literature)

- Render: client-app.js:8278-8280, reads `intelData.literature.total_distinct`.
- Endpoint: /api/intelligence -> KV "intelligence" (routes.js:548-551), written by /api/sync body.intelligence.
- Ship: push-dashboard.sh:1063-1078 copies `.literature-index.json` (untracked; `git ls-files --error-unmatch` fails) into
  intelligence.literature. push-dashboard.sh does NOT regenerate it: refresh-dashboard-metrics.sh (lines 21-39) has no
  extract-literature.py call.
- Producer: scripts/extract-literature.py (writes OUT_PATH=.literature-index.json, line 35/159; no alternate-path flag). Inputs:
  JOURNAL/session-*.md `## Literature` sections, filtered by SESSION_RE = r"session-(\d+)\.md$" (line 43).
- Regenerated before send ONLY by: end-session.sh:413 (fail-open `|| echo`) -> pushed at end-session.sh:1744; superend-session.sh:589
  (fail-open) -> pushed at superend-session.sh:906.
- Published WITHOUT regen: make deploy (deploy-dashboard.sh:863), make sync (Makefile:896), make regenerate (Makefile:881),
  make supersession (Makefile:300), start-session.sh:1101/1103, start-parallel-session.sh:275, scripts/push.sh:69, and therefore
  session-loop.sh loop_publish (session-loop.sh:275-276 bash scripts/deploy-dashboard.sh).
- Freshness now: live total_distinct=471 (generated 2026-10-07T00:19:07Z, journals_parsed 844); fresh derivation (module imported,
  OUT_PATH redirected to scratch/literature-fresh.json, so the shipped store was not touched — mtime still 18:19:07) = 471 / 844.
  stale_now: NO.
- Gap (concrete): any journal Literature edit between `make end` Phase A and a later `make deploy` / `make sync` / next
  `make session` push ships the old count; and because the file is untracked, each seat (Linux, Mac) ships its own local copy —
  whichever seat pushes last wins, regardless of which has the newer journals.
- Scope note: SESSION_RE drops 6 suffixed journals (session-738-spectral-stage1a.md, session-902m..905m.md, session-911m.md); 5 of
  them carry a `## Literature` header. Re-running with a widened regex (scratch/literature-wide.json) still gives 471 distinct /
  204 journals-with-literature, so no effect today. UNCHECKED why those 5 sections contribute 0 parsed entries.

## F6 — CLIENT-SIDE staleness: header never repaints when /api/intelligence lands after renderStats (CONFIRMED in headless Chrome)

Affects "empirical" and "sources" (and every other intelData-sourced pill — pillars, axioms, rigor, honesty, heartbeats; not
re-tested individually, UNCHECKED). Does NOT affect "derived" (reads state.sorry_db, which arrives with the same full-state fetch
that triggers renderStats).

Mechanism (file:line):
- loadIntelData success branch (client-app.js:5946-5968) swaps intelData, re-renders the graph only when currentView==='graph'
  (renderGraph/renderDetail/renderLegend, not renderStats), and calls refreshHardNowChip(). It deliberately does NOT call
  renderStats (comment client-app.js:5963-5967).
- Initial boot: intel is deferred to requestIdleCallback (client-app.js:8820, timeout 3000; and 22676, 1200 ms fallback) while the
  first renderStats runs when state arrives (client-app.js:18539 / 21799). If intel is later, renderStats saw intelData===null:
  "empirical" falls back to the code-bundled FORMAL_BOUNDS count (amber "18/22", client-app.js:8154-8156) and "sources" is omitted
  (client-app.js:8278 guard). Idle lite polls then early-return without re-rendering (client-app.js:21676-21682), so nothing repaints.
  Comments that claim otherwise are stale: client-app.js:8817-8819 ("Every reader either awaits this promise ... or re-renders when it
  resolves") and client-app.js:16908-16911 ("loadIntelData re-renders /live exactly once when the fetch resolves").
- After a push in an open tab: the lite tick that sees lastSync rotate re-renders with the OLD intelData and fires
  loadIntelData(true) plus an 80 ms full-state refetch (client-app.js:21537-21556); if the 1.39 MB intel response lands after the
  full-state re-render (21799), the new intel is held in memory but never painted.

Evidence (puppeteer from tests/node_modules, all non-GET requests aborted; scripts in session scratchpad):
1. Normal load of / : intel response +1.4 s; pills at +5 s..+88 s = empirical "329", sources "471" (fresh).
2. /api/intelligence delayed 12 s (client-side interception only): on / AND /live, at +5 s empirical "18/22", sources ABSENT,
   intelLoaded=false; at +25 s and +65 s intelLoaded=TRUE but header still "18/22" and sources ABSENT.
3. Simulated push on /live (client sets appData.lastSync to an old value; the forced intel refetch is answered from a LOCAL mock with
   total_experiments=999, literature.total_distinct=777):
   - mock delayed 5 s: intelData.experiment_benchmark.stats.total_experiments=999 in memory, header stays "329"/"471" at +8, +15, +25 s.
     Request log: state FULL @0.23 and @0.50, intel served @5.20, then only lite polls.
   - CONTROL, mock served immediately (@0.27, before state FULL @0.30): header shows "999"/"777" at +8 s. So the repaint depends only
     on arrival order.
stale_now for a fresh visitor on a fast link: NO (case 1). Staleness window when it bites: until the next full renderStats
(next lastSync rotation, sessions change, non-live event re-render, or a route change).
Fix (wiring, not numbers): in loadIntelData's success branch, when intelData actually changed, re-run a TARGETED rewrite of the
intel-sourced pills (or renderStats when no modal/thread state is at risk), mirroring refreshHardNowChip(); alternatively have the
heavyStale path chain the full-state re-render on the forced intel promise. Then delete/correct the two stale comments.

## F7 — Last-writer-wins across seats; KV edge caching (applies to all four stats)

- /api/sync (routes.js:684-760) replaces KV "current-state" (carries sorry_db.derived_bounds) and "intelligence" (carries
  experiment_benchmark + literature) wholesale. `git_hash` is stored (routes.js:714) but never compared, and no `generated`
  monotonicity check exists. A push from an older checkout (the Mac seat, or this seat after a reset) silently regresses all four stats
  to that tree. push-dashboard.sh has no "behind remote" guard (grep for behind/fetch/is-ancestor in push-dashboard.sh: none).
- Right now: `git ls-remote sourcehut refs/heads/main` = 50f5f1589674f48ff9809d2718bbdab00e9d2a68 = local HEAD = live git_hash, and
  working tree has no Validation/ edits (`git status --short PhysProof/Validation` empty; data/experiment-benchmark.json differs from
  HEAD only in the `generated` stamp). So no cross-seat regression is live now.
- /api/intelligence is served `cache-control: no-cache, no-store` (curl -I), but routes.js:549 reads KV with default caching
  (UNCHECKED: no explicit cacheTtl seen; Cloudflare KV edge reads can lag a write by up to ~60 s). If the lite poll sees the new
  lastSync before the edge sees the new "intelligence", the one forced refetch (client-app.js:21553) gets the OLD blob and there is
  no second attempt until the next push. PLAUSIBLE, not reproduced (would require a real push).
- Fix: have /api/sync reject (or flag) a payload whose git_hash is not a descendant of the stored one unless forced; and on the
  client, retry the forced intel refetch until intelligence.experiment_benchmark.generated (or a push id written into both KV keys)
  matches the state's lastSync.

## F8 — Hardcoded literals in the empirical surfaces (do not track data)

- client-app.js:8143 tooltip "Spans 15 orders of magnitude in precision" and client-app.js:2588 modal "The precision ladder — 15 orders
  of magnitude". Fresh: 230 rows with value and uncertainty>0 span relative precision 3e-15 .. 11 = 15.6 orders (python over
  scratch/eb-fresh.json). True today, but a literal.
- client-app.js:2838 derived modal "DIRECTIVES.md s676, 28 passes and counting" — literal; UNCHECKED against the actual pass count.
- push-dashboard.sh:899 comment "~198 experiments across 7 physics domains" (comment only; live is 329).
- Proof Atlas derived-lock marks (scripts/build-proof-atlas.py:1295, same regex as the pill) are built only in make deploy
  (deploy-dashboard.sh:58), so between deploys the atlas and the header "derived" pill can disagree. Cross-surface, UNCHECKED live.

## Summary table (stale_now as of 2026-10-07 ~00:55Z)

| stat | live | fresh | stale_now |
|---|---|---|---|
| empirical (count / domains / ▲fail) | 329 / 7 / ▲5 | 329 / 7 / ▲5 | no |
| derived (⊢ N, files) | ⊢66, 38/85 | ⊢66, 38/85 | no |
| validated (strict bounds tooltip) | 18/22 (code) | 18/22 (code) | no |
| sources | 471 | 471 | no |
Live freshness holds because a push ran at 00:32:43Z (lastSync) after a full refresh at 00:31:48Z. The durable gaps are F5 (literature
not regenerated by push-dashboard.sh), F6 (client never repaints late intel — CONFIRMED), F7 (last-writer-wins / KV lag).
