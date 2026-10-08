# s920 header freshness — slice: progress

Auditor: subagent (read-only). HEAD at start = 50f5f1589674f48ff9809d2718bbdab00e9d2a68 (2026-10-06 18:19:38 -0600).

## F1 — Client render chain (header Progress summary)
- `dashboard/src/html/progress.js:257-266` renderProgressSummary: reads `PP_PROGRESS.data.dividends` panel; picks the item with max `session`
  among items whose status is available|verified and that carry arrays `retired_axioms`, `newly_pure`; text =
  "Latest reviewed: <label> · N assumptions retired · M declarations made kernel-pure"; appends " · stale evidence"/" · partial evidence"
  only when the *dividends panel* status is stale|partial (not when other panels or the receipts are stale).
- `dashboard/src/html/client-app.js:8326` renderStats inserts it; `client-app.js:8333` calls initProgressView() → `progress.js` poLoad(false).
- poLoad(false) returns cached data once phase!=='idle' (progress.js poLoad, first lines). renderStats is re-run on every data push
  (`client-app.js:21799`) and navigation (`21409`, `18539`) but the progress payload is fetched ONCE per page load; only the
  /progress Refresh button (poLoad(true)) or a reload refetches. GAP(client): a long-open tab shows the payload from page-load time.

## F2 — Server + store chain
- `dashboard/src/api/routes.js:227-235` GET /api/progress returns KV `progress-observatory` verbatim if `supportedProgress`
  (`routes.js:57-64`: schema_version 1, source_revision string, evidence, methodology, six panels with status+items). No
  `synced_at` is stamped (contrast roadmap at `routes.js:746-748`), so the API cannot say when the payload was synced; only the
  producer's own `generated_at` is present.
- KV write: `routes.js:745` (`if (body.progress) ... put("progress-observatory", ...)`) inside POST /api/sync (`routes.js:684`).
- Shipper: `scripts/push-dashboard.sh:1216-1219` reads `.progress-observatory.json` (fails on schema!=1) and puts it at payload key
  `progress` (`push-dashboard.sh:1248`).
- Producer: `scripts/build-progress-observatory.py` (605 lines). Inputs (from `build()`): `data/progress-evidence.json` (hand-authored
  annotation: reviewed_revision, comparisons, landmarks, scope_gains, reuse_candidates, frontier, dead_ends), working-tree
  `PhysProof/**/*.lean` + `PhysProof.lean`, `git rev-parse HEAD`, `.axiom-closure-census.json`, `.axiom-closure-pure.json`,
  historical `git show <rev>:.axiom-closure-census.json` + `git archive <rev>`, `.lake/build/lib/lean/**/*.ilean` (reuse),
  `META/*/publication-receipt.json`, `.envcheck-result`, `.last-build-output.exit`.
- Regeneration: `scripts/refresh-dashboard-metrics.sh:38` runs the producer with `--output .progress-observatory.json`.
  `push-dashboard.sh:77` calls refresh-dashboard-metrics.sh UNCONDITIONALLY (added 53888e285, 2026-09-22); `deploy-dashboard.sh:51`
  also calls it. So the s902 lesson "publish path re-measures nothing" no longer holds for THIS store: every push regenerates it.
  BUT the producer re-measures only its cheap inputs; it does NOT regenerate `.axiom-closure-census.json`, `.envcheck-result`,
  publication receipts, or `data/progress-evidence.json` (see F4-F6).

## F3 — Live vs local right now (2026-10-06 ~18:40 -0600)
Command: `curl -sS https://physproof.thisness.us/api/progress` → 200, 48628 B (saved scratch/live-progress.json).
- live generated_at 2026-10-07T00:32:12.759437Z, source_revision 50f5f1589 (= HEAD). Local `.progress-observatory.json` mtime
  2026-10-06 18:32:12 -0600, identical content key-by-key (python diff: no differing keys). So the KV is not behind the local store.
- Panel statuses (live): dividends available(1) · landmarks stale(7) · scope_gains stale(5) · reuse stale(5) · frontier stale(1) ·
  dead_ends stale(6); methodology.annotation_status=stale, annotation_revision=f9793841f (s914, 2026-10-04 12:59), census_status
  available (binding source-mtime).
- Header text that renders from this payload (progress.js:262): "Progress · Latest reviewed: Session 914 · Stone correspondence ·
  1 assumption retired · 2 declarations made kernel-pure" — NO stale suffix, because only the dividends panel status is consulted
  (progress.js:264) and dividends is "available".

## F4 — Fresh derivation (producer re-run to scratch) == live
Command: `python3 scripts/build-progress-observatory.py --output META/s920-header-freshness/scratch/progress-observatory.fresh.json`
(14.8 s; read-only on tracked files — `git status --porcelain -- .progress-observatory.json` unchanged by the run) →
"dividends=1 (available), landmarks=7 (stale), scope_gains=5 (stale), reuse=5 (stale), frontier=1 (stale), dead_ends=6 (stale)".
Deep diff fresh vs live: only `/generated_at` differs. => Relative to the producer's own logic the live payload is CURRENT
(stale_now=no for the mechanical chain). The census it reads is mtime-fresh: `.axiom-closure-census.json` lean_max_mtime
1791331797.356 == newest .lean mtime (PhysProof/Targets/GrandUnification.lean), so census_status=available.

## F5 — The header summary is frozen at a hand-authored comparison (semantic staleness; the main gap)
- Dividends items come ONLY from `data/progress-evidence.json` `comparisons[]` (`build-progress-observatory.py` build(), loop
  `for event in annotation.get("comparisons",[])`), and each needs a hand-pinned `historical_census_review`
  (before/after revision + source fingerprint + census fingerprint) or it is "unavailable". There is exactly one: `stone-914`
  (before 261de203b → after 3af4a3c40, session 914). `data/progress-evidence.json` last committed 71ce327de (s918) and its
  `reviewed_revision` is f9793841f (s914, 2026-10-04 12:59) — `git rev-list --count f9793841f..HEAD` = 63 commits;
  `git diff --stat f9793841f HEAD -- PhysProof PhysProof.lean` = 71 files, +21758/−2294.
- Fresh derivation of what the same method would report for 3af4a3c40 (s914 after) → HEAD, using the producer's own
  `compare_snapshots` on `git archive` + `git show <rev>:.axiom-closure-census.json` (scratchpad script cmp.py, read-only):
  cohort matched 11378; retired_axioms 10; newly_pure 177; reduced_assumptions 191; regressions 2; statement_changes 36;
  unknown 10; introduced 889; removed 1. Retired: QuantumDarwinism.strongSubadditivity_axiom,
  RiemannHypothesis.berry_keating_operator_existence_axiom, UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom,
  bosonGramPerm_cons_laplace, fermionDualMapExt(+_add,_smul,_ιMulti), multivariate_continuous_to_shallow_relu_uat_axiom,
  transferMatrix_contraction_axiom.
- So the header reads "Latest reviewed: Session 914 · Stone correspondence · 1 assumption retired · 2 declarations made
  kernel-pure" while s918 (Nelson) and s919 (axiom sweep) retirements exist and are mechanically detectable. The word
  "reviewed" makes this technically true, but the line is stale relative to the tree by 3 sessions of retirements.
  CAVEAT: the derived numbers are UNREVIEWED (no historical_census_review pin) and rely on census contents that s919's open
  decision `s919-lean-axiom-cache-defect` questions; they are evidence of lag, not a publishable count.
- No stale marker reaches the header: progress.js:264 appends a suffix only when `dividends.status` is stale|partial;
  dividends status is "available" iff every comparison item is available (producer `result=dict(... dividends=panel(...
  "available" if dividends and all(...)...`), and a pinned historical pair stays available forever. annotation_status=stale
  (reviewed_revision source fingerprint != working tree) affects landmarks/scope/reuse/frontier/dead_ends but never dividends.

## F6 — Five of six /progress panels are stale by construction after ANY Lean edit
- Producer: `annotation_status="available" if reviewed_hash==source_hash else "stale"` where reviewed_hash is the WHOLE-TREE
  fingerprint of `git archive <reviewed_revision> PhysProof PhysProof.lean` and source_hash the working tree's. Any Lean change
  anywhere after reviewed_revision (f9793841f, s914) flips landmarks/scope_gains/reuse/frontier/dead_ends to "stale"
  (`annotation_panel_status=census_status if annotation_status=="available" else annotation_status`). tests/test-progress-observatory.py:202-221
  pins this ("reviewed scope is stale after source change even with fresh census").
- Knock-on effects in the live payload (scratch/live-progress.json):
  * landmarks: every assumption category is "unclassified" (producer: categories={} unless annotation available) — e.g.
    freeScalarField_isWightman 15 assumptions all unclassified; yang_mills_existence_and_mass_gap_unconditional 2 unclassified.
  * dead_ends: all 6 have verification_status "stale" → /progress jump tile (progress.js poJump) renders "0 / 0 Refutations /
    model separations · Verified records · Stale evidence · 6 unverified", although all six witnesses still exist.
  * scope_gains: all 5 "stale".
  * reuse: panel status "stale" although compiler coverage is complete (modules_measured 460, missing/stale/malformed 0) and the
    consumer counts (6,5,1,3,4) are current — the label mis-describes a fresh measurement.
- Open decision `s917-progress-evidence-review` (JOURNAL/continuity/7a14831a-29f6-44a3-a867-3a51979ce6e7.json, status open,
  recorded 2026-10-06T02:10Z): asks for a reviewed edit of data/progress-evidence.json (label "Session 914 · Stone
  correspondence" + two unpinned line numbers) "so that /progress stops showing those panels as stale". NOTE: even if that edit
  lands and reviewed_revision is bumped, the panels go stale again on the next Lean commit — the decision fixes the instance,
  not the mechanism (META/s913-mac-merge/MERGE-RECORD.md:297-300 states the same dependency).

## F7 — Evidence receipts on /progress
- source: status "dirty" with lean_source_unchanged=true (live). Dirty test = `git status --porcelain --untracked-files=no` non-empty.
  refresh-dashboard-metrics.sh:21-37 rewrites tracked dotfiles (.sorry-db, detector reports, .effort-summary.json, ...) BEFORE the
  producer runs at :38, so a publish through push-dashboard.sh is expected to report "Uncommitted source" almost always
  (inferred from git status listing those files as ' M'; not reproduced in isolation — UNCHECKED as a strict invariant).
- build: "partial", recorded_at 2026-10-07T00:11:27Z from `.last-build-output.exit` mtime — before HEAD's commit time
  (00:19:38Z); no revision binding by design.
- replay: "partial", `.envcheck-result` recorded 2026-10-06T21:59:07Z ("CLEAN (458 modules verified)"), written only by
  scripts/envcheck.sh (make integrity / start-session.sh:862). Not refreshed by any publish path; predates HEAD by ~2h20m.
- publication: "stale", newest receipt META/session-continuity-2026-10-04/publication-receipt.json commit 631aefbb92,
  verified_at 2026-10-04T23:26Z. `grep -rln publication-receipt scripts/ Makefile` → only build-progress-observatory.py (reader).
  No script writes receipts; deploy-dashboard.sh's Layer 1-4 verification does not emit one, so this tile stays "stale" forever.

## F8 — Publish-path matrix for KV `progress-observatory`
Only `scripts/push-dashboard.sh` sends `progress` (grep: `api/sync` posters are push-dashboard.sh and deploy-dashboard.sh, the
latter only via push-dashboard.sh:863). push-dashboard.sh:77 runs refresh-dashboard-metrics.sh → producer (:38) on EVERY run.
REGENERATE before send (all via push-dashboard.sh:77):
- make end → scripts/end-session.sh:1744 (Phase E, after the Phase D commit at :1687, so source_revision = closing commit); census
  refreshed earlier at end-session.sh:457.
- make superend → scripts/superend-session.sh:906 (push) and :916 (deploy).
- make deploy → scripts/deploy-dashboard.sh:51 (refresh preflight) then build-proof-atlas.py (refreshes census if stale,
  build-proof-atlas.py:411-427) then :863 push (refresh again, with the fresh census).
- loop → scripts/session-loop.sh:276 (deploy-dashboard.sh each iteration; skipped when commits are unpushed, :271-274).
- make session → scripts/start-session.sh:1101/1103 (background push after briefing; census refreshed at :647).
- scripts/start-parallel-session.sh:275; Makefile targets `supersession` (:300), `regenerate` (:881), `sync` (:896); push.sh:69-70.
DO NOT publish progress: `.githooks/post-commit` (sync-nature.sh / sync-heartbeats.sh only) — after a plain commit the live
source_revision is behind HEAD until the next push/deploy. No daemon pushes (.daemon-registry.json: sysmetrics, inverter only).
NOT regenerated by ANY publish path (hand-authored or produced elsewhere): data/progress-evidence.json (reviewed_revision,
comparisons → the header line), META/*/publication-receipt.json, .envcheck-result (make integrity), .last-build-output.exit
(lake-build.sh), and — on `make sync`/`supersession`/`regenerate` — .axiom-closure-census.json (would make landmarks "unknown"
via census_status stale; labelled, not silent).

## F9 — Further gaps
- G-seat: no ancestry/monotonicity guard: `grep -n "is-ancestor\|merge-base" scripts/push-dashboard.sh scripts/deploy-dashboard.sh`
  → no match. A seat whose HEAD is behind (e.g. Mac before `git fetch`) overwrites KV with an older source_revision/annotation.
  Right now live source_revision = this seat's HEAD 50f5f1589, so not stale now.
- G-probe: deploy Layer 4 does not probe /api/progress: probed routes are /api/state, /api/heartbeats, /heartbeats.xml,
  /api/atlas/manifest, /api/atlas/bin/<hash>, /api/session/<N> (deploy-dashboard.sh ~901-964). A 503 (unsupported payload) or a
  source_revision != HEAD would pass deployment verification.
- G-stamp: KV value has no synced_at (routes.js:745 stores body.progress verbatim); generated_at is producer time, not sync time.
- G-client: fetch-once per page load (F1).
- G-tracked-copy: `.progress-observatory.json` is tracked; HEAD's committed copy names source_revision f3b6e4ff3 (generated
  2026-10-06T22:24:34Z), 4 commits behind HEAD, because Phase E regenerates after the Phase D commit. Any repo link to the file
  (routes.js:110 whitelists it as continuity evidence) shows an older payload than the live one. By construction, not a bug in KV.
- Header suffix ignores annotation staleness (F5) and receipts (F7).

Line refs for the producer logic cited above (scripts/build-progress-observatory.py): annotation_status :417; census mtime
binding :435; comparisons loop :457; categories cleared when annotation stale :485; dead_ends verification stale :540; dirty
check :553; build receipt :561; annotation_panel_status :570; dividends panel status :572; reuse panel status :574;
publication_evidence :364; replay_evidence :374. Client: PP_PROGRESS_SECTIONS progress.js:117, poEvidence :177, poJump :246,
renderProgressSummary :257, poLoad fetch-once guard :324.

Related correctness caveat (not freshness): open decision `s919-lean-axiom-cache-defect`
(JOURNAL/continuity/92c0fe4c-cd99-48ae-9e0c-d467d3e595a9.json, open) — Lean's exported axiom cache can drop axioms reached only
through a constructor; landmark "kernel_pure"/assumption counts and the F5 derived numbers inherit whatever the census contains.

## F10 — Proposed wiring fixes (no hand edits of numbers)
1. Header: producer emits `dividends.since_last_review` = compare_snapshots(last reviewed after_revision → working tree, current
   census), status "unreviewed", plus `review_lag_commits` (`git rev-list --count reviewed_revision..HEAD`); renderProgressSummary
   appends "· since review: N retired, M kernel-pure (unreviewed)" or "· review N commits behind". Keeps the reviewed record and
   makes the header current on every push (all publish paths already re-run the producer).
2. Header stale suffix: progress.js:264 should also fire on `methodology.annotation_status!=='available'` (and/or any panel
   stale), not only on dividends.status.
3. Per-entry annotation freshness: pin each annotation entry to the signature_hash of its referenced declarations at
   reviewed_revision (the producer already computes signature_hash in scan_source) instead of the whole-tree fingerprint at :417,
   so unrelated Lean edits stop flipping 5 panels to stale; keep categories/verification for unchanged entries.
4. Lifecycle: end-session (or session-record check) runs the item-1 comparison and, when retired_axioms>0 since the last reviewed
   comparison, opens a continuity followup "add reviewed comparison for sN" (fail-visible), instead of relying on s917-style
   manual decisions.
5. Publication receipt: deploy-dashboard.sh writes a receipt after Layer 4 passes (commit, verified_at, build status), so the next
   payload's publication tile can be current; or drop the hand-written-receipt dependence.
6. Deploy Layer 4: add `/api/progress:json` to the probe list and assert `source_revision == git rev-parse HEAD`.
7. Seat guard: push-dashboard.sh reads live /api/progress source_revision and refuses to send an ancestor of it (allow equal/
   descendant; override env for deliberate rollbacks).
8. Worker: stamp `synced_at` on the progress KV write (as roadmap does at routes.js:746-748).
9. Client: in the data-push re-render path (client-app.js:21799), call poLoad(true) when the pushed state's git hash differs from
   PP_PROGRESS.data.source_revision.

## Summary of stale_now (2026-10-06 ~18:45 -0600)
- Mechanical chain: NOT stale (live == fresh producer output; source_revision == HEAD; census mtime-current).
- Semantic: header "Latest reviewed: Session 914" lags 3 sessions with 10 retired axioms / 177 newly kernel-pure (unreviewed
  derivation); 5/6 panels flagged stale (annotation reviewed at f9793841f, 63 commits behind); publication receipt stale since
  2026-10-04; replay receipt predates HEAD.
