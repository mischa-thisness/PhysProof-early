# s920 header freshness audit — slice: roadmap

Read-only audit. Every claim cites file:line or a command and its output. Anything not checked is marked UNCHECKED.

## F1. The header Roadmap summary carries no number

- `dashboard/src/html/roadmap.js:229-231` — `renderRoadmapSummary()` takes no argument and returns a constant link:
  `<strong>Roadmap</strong><span>· open items and their decisions</span>` pointing at `/roadmap`.
- Mounted at `dashboard/src/html/client-app.js:8326-8327` inside `.pp-summary-links`, beside `renderProgressSummary()`.
- Consequence: the header summary itself cannot be stale (it states no count, revision or date). Freshness only matters in the
  `/roadmap` view it links to: the "Roadmap text" receipt (synced_at, revision, uncommitted flag), the decision tally and
  the per-decision badges (`roadmap.js:172-196`, `198-227`).

## F2. Live /api/roadmap equals the working-tree ROADMAP.md right now

- `curl -sS https://physproof.thisness.us/api/roadmap` at 2026-10-07T00:35:54Z returned HTTP 200 with
  `{'schema_version': 1, 'source': 'sync', markdown: 20569 JS chars (20660 bytes), 'revision': '50f5f1589674f48ff9809d2718bbdab00e9d2a68', 'uncommitted': True, 'synced_at': '2026-10-07T00:32:43.688Z'}`.
- `diff ROADMAP.md live-ROADMAP.md` → identical (LIVE==DISK). `stat ROADMAP.md` mtime 2026-10-06 18:28:21 -0600 (00:28:21Z), i.e. the
  sync at 00:32:43Z postdates the last disk write.
- `git log -1 --format=%H -- ROADMAP.md` = 50f5f1589674… = `git rev-parse HEAD`. `git diff HEAD -- ROADMAP.md` is one line: the
  AUTO-STATE:session marker 919 → 920 (start-session rewrite for s920). So `uncommitted: True` is accurate.
- Chain: ROADMAP.md (working tree, not HEAD) → `scripts/push-dashboard.sh:1191-1215` `_load_roadmap()` (revision = last commit touching
  the file, `git log -1 --format=%H -- ROADMAP.md`; uncommitted = `git diff --quiet HEAD -- ROADMAP.md`) → payload key `roadmap`
  (`push-dashboard.sh:1254-1255`, only when not None) → Worker POST handler `dashboard/src/api/routes.js:707-708` (validated) and
  `:747-749` (KV "roadmap", synced_at stamped by the Worker) → GET `/api/roadmap` `routes.js:212-225` (source "sync") → client
  `roadmap.js:270-285` `rmLoad` → receipts `roadmap.js:172-181`.
- Note: `revision` is the last commit to touch ROADMAP.md, not HEAD. The receipt reads "ROADMAP.md as of commit X, with edits not yet
  committed at sync time" (`roadmap.js:176`), which is accurate wording for that field.

## F3. ROADMAP.md AUTO-STATE markers match their stores right now, and the axiom count matches source

- ROADMAP.md carries 15 distinct AUTO-STATE markers (`grep -n AUTO-STATE ROADMAP.md`: lines 7, 13, 15, 17, 19, 21, 105, 107, 278).
- Importing `scripts/update-doc-state.py` read-only and calling `RENDERERS[key]()` for each marker in ROADMAP.md (no write; `process_file`
  writes only when `not dry_run`, `update-doc-state.py:519-520`): all 15 SAME (session 920, counts:open 7, sorrys:permanent 32,
  counts:headline "650 = 559 genuine + 21 specified + 70 axiom-discharged (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive)",
  counts:total 863, axioms 133, axioms:levels "L2 45 · L3 19 · L4 68 · L5 1", trust-avg 1.87, coverage-pct 37.6%, experiments 329,
  validation-files 78, passfail "324 pass / 5 fail", lean-files 459, lean-loc 332293, dashboard-nodes 469).
- Renderers read cached stores, not primary sources (`update-doc-state.py:83-104`, `160-167`, `268-272`, `295-312`, `347-361`):
  `.proof-kind-summary.json` (generated 2026-10-07T00:31:48Z), `.axiom-stratification.json` (00:31:54Z), `.axiom-dependency-matrix.json`
  (00:19:07Z, unmodified vs HEAD), `data/experiment-benchmark.json` (00:31:48Z), `.sorry-db` (18:31:27 local), `.session-number`.
  Only lean-files / lean-loc are computed from the filesystem at render time (`update-doc-state.py:252-292`).
- Primary-source check for the axiom marker: a comment-stripped regex scan of `PhysProof/**/*.lean` for `axiom` declarations found 136
  hits; diffed by (file, line) against `.axiom-stratification.json` `axioms[]` the only 3 extras are prose false positives
  (`PhysProof/Linter.lean:206`, `PhysProof/Util/AxiomCarriers.lean:504`, `:627`). So 133 is correct now.
- Other markers (proof-kind counts, benchmark, coverage-pct) checked only against their store, not re-derived from source: UNCHECKED at the
  primary-source level here (they belong to the header-stats / progress slices).
- Ordering observation: ROADMAP.md mtime 00:28:21Z precedes the store regenerations at 00:31:48-54Z, yet values are equal, so nothing
  changed in that regen. See F5 for whether a regen can land after update-doc-state and before a push.

## F4. Decision badges: live /api/session-continuity decisions equal a fresh build right now; the event archive already lags

- Chain: `JOURNAL/continuity/*.json` (immutable authored records) + `JOURNAL/events/*/*.json` → `scripts/_session_continuity.py:231-331`
  `build_report()` (decision `effective_status` computed at `:302-317` from the decision record plus its follow-ups; `source_revision` =
  `git rev-parse HEAD` at `:327`) → `scripts/build-session-continuity.py:11-23` (writes `.session-continuity.json`, or `--output`) →
  `scripts/push-dashboard.sh:1168-1185` `_load_session_continuity()` (reads the file on disk and validates shape only; it does not rebuild) →
  payload `session_continuity` (`push-dashboard.sh:1249`) → Worker `routes.js:704-705` (validated) and `:746` (KV "session-continuity", no
  synced_at stamp of its own) → GET `/api/session-continuity` `routes.js:206-211` → client `roadmap.js:275-280` → `rmDecisionIndex`
  `roadmap.js:148-159` → badge `roadmap.js:160-171`, receipt "report generated <generated_at> from commit <source_revision>" `roadmap.js:178`.
- Fresh derivation: `python3 scripts/build-session-continuity.py --output META/s920-header-freshness/scratch/session-continuity.fresh.json`
  (the `--output` flag is `build-session-continuity.py:14-16`; tracked `.session-continuity.json` untouched). Output:
  "Session continuity: 7 capsules, 141 archived events, 0 explicit warnings".
- Comparison (fresh 00:37:58Z vs disk 00:32:12Z vs live 00:32:12Z, all source_revision 50f5f15896):
  decisions 34/34/34, follow-ups 25/25/25, investigations 3/3/3, sessions 7/7/7; decision tuples (id, decision_id, effective_status, status,
  conflict, followup_ids) fresh==disk==live → True. Events: fresh 141, disk 135, live 135 — 6 session-920 events written after the
  00:32:12Z build are not live.
- Verdict for this slice: badges and tally are NOT stale right now. The event archive (not used by the roadmap view, used elsewhere) lags
  by 6 events within ~6 minutes of the last push, which shows the report goes stale as soon as any continuity input is written after the
  last rebuild.
- The live disk file is the one pushed (identical generated_at), and `.session-continuity.json` is ` M` vs HEAD, so something rebuilt it at
  00:32:12Z before the 00:32:43Z sync. Which path did that is traced in F5.

## F5. GAP (structural): no publish path re-fills ROADMAP.md's AUTO-STATE markers after it regenerates their stores

- `push-dashboard.sh:77` runs `scripts/refresh-dashboard-metrics.sh` unconditionally (since 53888e285, 2026-09-22, `git blame -L 70,80`),
  which regenerates `.sorry-db` (sorry-scan.sh, `refresh-dashboard-metrics.sh:21`), `.proof-kind-summary.json` (`:26`),
  `data/experiment-benchmark.json` (`:29`), `.axiom-stratification.json` (`:30`), `.progress-observatory.json` (`:38`) and
  `.session-continuity.json` (`:39`). It does NOT run `update-doc-state.py`; `_load_roadmap()` (`push-dashboard.sh:1191`) then reads
  ROADMAP.md as it sits on disk.
- `deploy-dashboard.sh:51` (refresh) and `:863` (push-dashboard.sh, which refreshes again) — `grep -n update-doc-state scripts/deploy-dashboard.sh`
  returns nothing. `session-loop.sh:218-286` `loop_publish` = `git push` + `deploy-dashboard.sh`; no doc-state step of its own.
- update-doc-state.py runs only at: `start-session.sh:265` (Step 0c, BEFORE the build and before the classifier that start-session logs at
  `[18:29:23] pipeline_step | honesty | counts: ...` in `JOURNAL/activity.log`, and before the post-briefing push at `start-session.sh:1100-1103`
  whose refresh regenerates the stores again), `end-session.sh:927` (Phase B, after Phase A regen at `:199`, `:408-411`, `:459`; Phase E push at
  `:1744`), `superend-session.sh:639`, and the pre-commit `doc-freshness-guard.sh:45` (only when a `JOURNAL/session-NNN.md` is staged, `:39`).
- Today's start (s920) shows the order: ROADMAP.md written 00:28:21Z (Step 0c), stores regenerated 00:31:27-00:32:12Z by the push's refresh,
  KV synced 00:32:43Z. Values happened to be unchanged (F3), so nothing is stale now.
- Concrete failure scenario: mid-session a sorry closes, then `make deploy` (or the s615 "smoke passes → commit+push+make deploy" habit, or
  any standalone `push-dashboard.sh`) runs. refresh regenerates `.proof-kind-summary.json` (open 7 → 6), the header pills read the new store,
  but ROADMAP.md still says "Open sorrys: 7 attackable" / "Honest done: 650 = ..." / "133 axioms" until the next start/end/superend or a
  journal-carrying commit. The /roadmap view then disagrees with the header on the same page load. The receipt says "with edits not yet
  committed at sync time" but nothing says the AUTO-STATE figures predate the sync.
- Second-order: `.axiom-dependency-matrix.json` (feeds `axioms:coverage-pct`, `update-doc-state.py:295-299`) is regenerated only by
  `end-session.sh:410` — not by refresh-dashboard-metrics.sh — so even an update-doc-state run inside push/deploy would refill coverage-pct
  from a store last rebuilt at the previous `make end` (now 00:19:07Z, unmodified vs HEAD).
- Proposed wiring fix (not applied): in `push-dashboard.sh`, after line 77 (refresh), run `python3 scripts/update-doc-state.py ROADMAP.md`
  (or the full DEFAULT_TARGETS set, since README/claude_md/docs are also shipped) so the shipped AUTO-STATE values come from the stores the
  same push just regenerated; and add `scripts/axiom-dependency-matrix.py` to `refresh-dashboard-metrics.sh` before
  `axiom-stratification.py`. Alternatively have the Worker/client fill AUTO-STATE values at read time from the stores already in KV, so the
  roadmap prose cannot disagree with the header. Either fix changes the tracked working tree during a push, which interacts with the
  `uncommitted` flag (it will read true more often) — that flag is accurate, so this is acceptable.

## F6. The open decision s917-push-dashboard-continuity-rebuild: its premise does not hold in this tree, and its own observation test is met

- Record: `JOURNAL/continuity/b8ef4411-2d7d-440f-9bd9-61a688c0c5e9.json` (session 917, recorded 2026-10-06T02:10:09Z, status open). Text: push-dashboard.sh
  "now sends the tracked file as is"; the live report (generated 2026-10-06T01:40Z) lacked two follow-ups recorded 01:44-01:45Z; "the observation needed
  is a sync after a new record whose live /api/session-continuity contains that record."
- In this tree push-dashboard.sh DOES rebuild before sending: `push-dashboard.sh:77` → `refresh-dashboard-metrics.sh:39`
  `python3 scripts/build-session-continuity.py --output .session-continuity.json || exit $?` (that line since 3a630b6bc, 2026-10-04, `git blame -L 38,40`;
  the push-side call since 53888e285, 2026-09-22). `grep -rn build-session-continuity scripts/*.sh scripts/*.py Makefile .githooks/` → only that one caller.
  Both commits predate the s917 record. The 01:40Z → 01:44Z gap the record cites is explained by no push having run after 01:44Z, not by a missing rebuild
  (inference; the Mac seat's script at that time is UNCHECKED — the record's investigation is `two-seat-merge-2026-10-05`).
- Observation test met now: newest continuity record on disk is `e03dc47a-...json` (session 919 capsule, recorded 00:13:02Z, `ls -la --time-style=full-iso
  JOURNAL/continuity | sort | tail`); the live report (generated 00:32:12Z) contains it and every other record (F4: decisions/follow-ups/sessions equal
  to a fresh build). The 00:32 push was the start-session post-briefing push (`start-session.sh:1100`), whose refresh stamped the stores 00:31:27-00:32:12Z.
- Live status of the decision is still `open`, `followup_ids: []`. So the /roadmap badge for this id says "open" about a question the code already
  answers. Proposed fix: an evidence-backed follow-up record (`scripts/session-record.py`) citing `push-dashboard.sh:77`, `refresh-dashboard-metrics.sh:39`
  and this observation, so the badge turns answered/resolved. That is an authored record, not a hand edit of the report. Not done here (read-only audit).
- Residual real gap the decision gestures at: the report is rebuilt only when a push runs. Continuity records and events written after the last push
  are not live until the next push (F4: 6 events already behind). Nothing pushes on record creation.

## F7. Bundled fallback ("Not yet synced from the repository") is reachable only when KV "roadmap" is absent or invalid

- Served by `routes.js:219-222` only when `supportedRoadmap(stored)` fails (`routes.js:73-84`). The Worker writes KV "roadmap" only from a body that
  passed `supportedRoadmapInput` (`routes.js:707-708`) and with no `expirationTtl` (`routes.js:747-749`), so a stored copy does not expire.
- Live now: `source: "sync"` (F2). The fallback would appear after a KV wipe/namespace change, a KV read exception (`routes.js:214` catch → null), or a
  later deploy that tightens `roadmapFields` (e.g. lowers `ROADMAP_MAX_CHARS`, `routes.js:71`) so the stored copy fails validation.
- Its content is ROADMAP.md as of the code build (`dashboard/esbuild.config.mjs:49-71`, `:85` define), with the same revision/uncommitted semantics.
  `deploy-dashboard.sh:863` pushes data right after the code deploy, so in the deploy path the window is the seconds between deploy and sync. The receipt
  labels it plainly (`roadmap.js:175`). No gap found beyond that window.
- If ROADMAP.md exceeds 256K chars, push-dashboard omits it with a WARNING (`push-dashboard.sh:1198-1200`) and the Worker keeps the old KV copy; the
  receipt's synced_at then shows its age. ROADMAP.md is 20660 bytes now, far from that.

## F8. GAP (content, not sync): ROADMAP.md's hand-written open items stop at session 917; 7 open decisions from s918-s919 are not named

- `grep -n '^## \|^### ' ROADMAP.md`: section "## Open items from session 917" (`ROADMAP.md:109`). `git show 50f5f1589 -- ROADMAP.md` and
  `git show 71ce327de -- ROADMAP.md` (the s919 and s918 close-outs) change only AUTO-STATE values.
- Running the client's own parser (`ROADMAP_JS` evaluated in node; script at the scratchpad, `rmMarkDecisions`/`rmDecisionIndex`/`rmBadgeStatus`) on the live
  markdown: 22 named decision ids, badges live = fresh = {open 17, resolved 2, revised 2, answered 1}. All 22 ids are s917-or-earlier.
- Live report decisions not named and not affirmative (what `rmUnnamed`, `roadmap.js:190-196`, lists in the collapsed details): 7 —
  s918-node-trust-kernel-census, s919-free-scalar-gap-normalisation, s919-published-paper-revisions, s919-lean-axiom-cache-defect,
  s919-ssa-subadditivity-misnomer, s919-degenerate-restatement-queue, s919-rh-ledger-placement (all open).
- So the roadmap view is current as a sync of the file, but the file's prose is two sessions behind the decision records; the newest owner decisions
  (the ones CLAUDE.md "Next Priority" lists) appear only inside a closed `<details>` at the bottom. The header link text "open items and their decisions"
  does not say this.
- Proposed wiring fix: a close-out step (end-session Phase B, beside `update-doc-state.py`) or a check in `scripts/session-record.py check` that fails/warns
  when an open decision recorded in the closing session is not named in ROADMAP.md; or render the unnamed-open count in the header summary
  ("Roadmap · 22 named · 7 open unnamed") from `/api/session-continuity`. Not applied.

## F9. Client loads /roadmap data once per page load

- `roadmap.js:270-273`: `rmLoad(false)` returns the cached copy whenever `PP_ROADMAP.phase!=='idle'`. `initRoadmapView()` (`roadmap.js:287`) is the only
  caller from routing (`client-app.js:21386-21388`), always with `force=false`; `grep -n "rmLoad\|PP_ROADMAP" dashboard/src/html/*.js` finds no other trigger.
  So an open tab keeps the first-fetched roadmap and decision statuses across SPA navigation until the Refresh button (`roadmap.js:250`, `rmLoad(true)`) or
  a reload. No polling, no refresh on the live feed's session_end.
- Transport is not cached: `/api/roadmap` and `/api/session-continuity` answer `cache-control: no-cache, no-store` with no `cf-cache-status` header (curl -D,
  00:35:54Z), and the client fetches with `cache:'no-store'` (`roadmap.js:262`). Cloudflare KV cross-colo propagation lag after a write: UNCHECKED.
- Proposed fix: refetch when the view is re-entered after N minutes, or on the live feed's `session_end` / sync events.

## F10. Two seats: last writer wins, with no ordering guard

- `routes.js:746-749` overwrite KV "session-continuity" and "roadmap" unconditionally on every authorised `/api/sync`; `grep -n "regress\|older\|monoton\|ancestor"
  dashboard/src/api/routes.js` shows no ordering check in the sync handler, and `grep -n "behind\|git fetch\|rev-list\|@{u}\|merge-base" scripts/push-dashboard.sh
  scripts/deploy-dashboard.sh` finds no behind-remote guard. A push from a seat whose tree is behind (older ROADMAP.md, fewer continuity records) replaces the
  newer live copy. The roadmap receipt shows only "last commit touching ROADMAP.md" + uncommitted bool, which does not identify the seat; the continuity
  receipt shows HEAD at build time.
- Now: live roadmap revision and continuity source_revision are both 50f5f1589 = this tree's HEAD = origin/main = sourcehut (`git for-each-ref refs/remotes`,
  local refs, not fetched), so no regression is visible now. Mac seat state: UNCHECKED.
- Proposed fix: send `git_hash` + a monotonic key (commit date of HEAD, or session number) with roadmap/continuity and have the Worker refuse or flag a write whose
  HEAD is an ancestor-older than the stored one; or have push-dashboard.sh refuse when `git rev-list --count HEAD..@{u}` > 0 after a fetch.

## F11. Display gaps that would mislabel a status (not freshness, noted for completeness)

- `_session_continuity.py:316` can emit `effective_status='unverified'`; `RM_LABELS` (`roadmap.js:159`) has no `unverified`, so `rmBadgeStatus`
  (`roadmap.js:160-164`) renders it as "status unknown" — the same label used when records are unavailable. Live now: 0 unverified
  (effective statuses {open 24, resolved 6, answered 2, revised 2}), so not visible today.
- The continuity report has no `uncommitted` flag, yet it reads untracked inputs (now: `JOURNAL/events/919/*.json` x5 and `JOURNAL/events/920/` untracked,
  `git status --short JOURNAL/events`); the receipt "from commit 50f5f1589" (`roadmap.js:178`) reads as if the report were that commit's content.
  `JOURNAL/continuity/` itself is fully tracked (69 files, 69 in `git ls-files`).
- Coupling: `push-dashboard.sh` is `set -euo pipefail` (`:13`) and `refresh-dashboard-metrics.sh` exits on the first failing producer (`:21-39`, `|| exit $?`),
  so any one of ~18 producers failing blocks the ROADMAP.md text sync too; the live copy then ages silently except for its synced_at.

## Summary (slice: roadmap) at 2026-10-07T00:42Z

- Header Roadmap summary: static text, no stat (F1) — cannot be stale; it also does not surface anything that is.
- /roadmap text: live == working tree, synced 00:32:43Z, revision 50f5f1589, uncommitted true (F2). Not stale now.
- ROADMAP.md AUTO-STATE values: equal to their stores; axioms 133 confirmed against source (F3). Not stale now. Structural gap: push/deploy regenerate the
  stores but never re-fill the markers, and start-session fills them before the regen (F5).
- Decision badges: live == fresh build (34 decisions, 22 named, tally {open 17, resolved 2, revised 2, answered 1}) (F4, F8). Not stale now. Event archive is
  6 events behind (not used by this view).
- s917-push-dashboard-continuity-rebuild: code already rebuilds on every push (`push-dashboard.sh:77` → `refresh-dashboard-metrics.sh:39`); the record's own
  observation test is met; the badge still says open for want of a follow-up record (F6).
- Bundled fallback: unreachable while KV "roadmap" holds a valid copy (no TTL); reachable only after KV loss or a validation tightening (F7).
- Content lag: ROADMAP.md open items stop at s917; 7 open s918/s919 decisions are unnamed and only appear in a collapsed details list (F8).
