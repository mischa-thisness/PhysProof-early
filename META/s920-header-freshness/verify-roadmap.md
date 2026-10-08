# s920 header freshness — adversarial verify: /roadmap "Roadmap text" receipt + markdown body

Verifier: read-only. Claim under test is the mapper's roadmap-text stat (gaps 1-4). Every claim cites file:line or command+output; UNCHECKED where not checked.
Started 2026-10-07 (UTC) — findings appended one at a time.


---
## [verifier B] adversarial verify: /roadmap per-decision status badges + tally (session-continuity)

Claim under test: mapper's "/roadmap per-decision status badges + tally ('22 decisions named': open 17, resolved 2, revised 2, answered 1)", stale_now=no, gap = "rebuilt only when a push runs" + 'unverified' label missing + two-seat LWW. Read-only; appended one finding at a time.

---
## [verifier C] adversarial verify: /roadmap "Decision statuses" receipt ("Connected session records, report generated <generated_at> from commit <source_revision>")

Claim under test: mapper says the receipt is not stale now (live 2026-10-07T00:32:12Z from 50f5f1589 = HEAD), with the gap that the report has no uncommitted flag even though build_report reads untracked inputs. Read-only. Findings are appended one at a time.


---
## [verifier D] adversarial verify: badge for `s917-push-dashboard-continuity-rebuild` (shown 'open')

Claim under test: mapper says the badge (roadmap.js:160-171) is current w.r.t. records but the records lag the facts — the decision's premise ("push-dashboard sends the tracked file as is") no longer holds (push-dashboard.sh:77 -> refresh-dashboard-metrics.sh:39 rebuilds .session-continuity.json) and no follow-up records that. Read-only. Findings appended one at a time.

---
## [verifier C] adversarial verify: header status-line link "Roadmap · open items and their decisions"

Claim under test: mapper says this header item "cannot be stale because it states nothing", stale_now=no, and proposes an optional
count. Read-only; checked 2026-10-07T00:48Z.

### C1. Cited lines confirmed, local and live
- `dashboard/src/html/roadmap.js:229-231`: `renderRoadmapSummary()` takes no argument and returns the constant
  `<a class="pp-observatory-summary" href="/roadmap" data-roadmap-route="true"><strong>Roadmap</strong><span>· open items and their decisions</span></a>`.
- `dashboard/src/html/client-app.js:8324-8327`: comment "its link is static (no fetch on every page), the /roadmap view loads its own data",
  then `<div id="roadmap-summary">' + renderRoadmapSummary() + '</div>`. Both added in 1e0894b55 (2026-10-05, `git blame`).
- Live: `curl -sS https://physproof.thisness.us/` (HTTP 200, 2203401 bytes), extracted `function renderRoadmapSummary()` body = the same constant.
  Evaluating `ROADMAP_JS` in node vm and calling `renderRoadmapSummary()` gives the same string. `/roadmap` returns 200
  (`dashboard/src/index.js:855-859` SPA_ROUTES).

### C2. No path writes a value into the header item
- `grep -rln renderRoadmapSummary dashboard/src scripts` → only roadmap.js and client-app.js. `#roadmap-summary` is written only at
  client-app.js:8327. `rmUpdateMounted()` (roadmap.js:233-239) replaces only `#roadmap-view`; unlike `poUpdateMounted()` (progress.js:302-303),
  which re-renders `#progress-summary`, nothing re-renders `#roadmap-summary`.
- So there is no store, producer, or publish path for this item, and no missed regeneration path to find. It shows no count, date or revision,
  so it cannot show an old value.

### C3. The link text is not false
- "open items and their decisions": the /roadmap view renders ROADMAP.md's sections, marking "Open items" sections (roadmap.js:213-216), puts
  status badges on named decision ids (roadmap.js:160-171, 210), and lists unnamed non-affirmative decisions in `rmUnnamed` (roadmap.js:190-196).
- Reproduced from live data (`/api/roadmap` synced_at 2026-10-07T00:32:43.688Z rev 50f5f1589 uncommitted=true;
  `/api/session-continuity` generated_at 00:32:12.908Z rev 50f5f1589, 34 decisions) with the client's own functions in node:
  22 named ids {open 17, resolved 2, revised 2, answered 1}; 7 open unnamed (s918-node-trust-kernel-census and six s919-*), listed only
  inside the collapsed `<details>` "Recorded decisions still open that this roadmap does not name · 7". The mapper's numbers are correct.

### C4. Verdict: real = false (for this header item)
- The item holds no value, so it has no staleness gap. The mapper says the same (stale_now "no"). The rest of their "gap" is a feature
  request: the header does not summarise roadmap state. That is not staleness.
- The freshness questions the user's "roadmap" wording points at are on the /roadmap page, not in this header link: AUTO-STATE figures in
  ROADMAP.md are not refilled by push/deploy (mapper F5), and the hand-written open items stop at s917 (mapper F8, confirmed in C3). Those are
  other verifiers' stats.
- On the proposed fix: putting counts in the header would ADD something that can go stale. It would follow the continuity rebuild-on-push
  chain, and it would need either a ~213 KB `/api/session-continuity` fetch plus a 21 KB `/api/roadmap` fetch on every page
  (`wc -c` of the live responses: 213216 and 21137 bytes), which client-app.js:8324-8325 avoids on purpose, or a new summary field in the stats
  payload. If the owner wants it anyway, the smallest change is: after `rmLoad` resolves, have `rmUpdateMounted()` also set
  `#roadmap-summary` from `marked.ids` and the continuity index (as progress.js:302-303 does). Counts then show only once roadmap data has been
  fetched in that page load, and the static text stays as the fallback. No fix is needed to keep this item current.

### B1. Live value re-measured — mapper's numbers confirmed; stale_now = no (CONFIRMED)
- `curl -s https://physproof.thisness.us/api/session-continuity` at 2026-10-07T00:50:09Z (saved scratch/vrB/sc-live.json): generated_at 2026-10-07T00:32:12.908484Z, source_revision 50f5f1589674f48ff9809d2718bbdab00e9d2a68 (= `git rev-parse HEAD`), 34 decisions, 25 follow-ups, 7 sessions, 135 events, 0 warnings; effective (conflict-first) tally open 24 / resolved 6 / answered 2 / revised 2. Response header `cache-control: no-cache, no-store` (route uses apiHeaders, routes.js:55 `"Cache-Control": "no-cache, no-store"`; the 10 s cachedHeaders at routes.js:174 are not applied).
- Fresh read-only rebuild `python3 scripts/build-session-continuity.py --output META/s920-header-freshness/scratch/vrB/sc-fresh.json` at 00:50:14Z: "7 capsules, 146 archived events, 0 explicit warnings". Decision tuples (id, decision_id, effective_status, status, conflict, followup_ids) IDENTICAL to live; follow-up ids, session ids, investigation ids identical. Only delta: 11 session-920 events (00:32:51Z..00:43:46Z) not live — events are not read by the badge/tally path (roadmap.js:148-189 reads only report.decisions).
- Newest record on disk: JOURNAL/continuity/e03dc47a-2e94-47da-91de-89a352953e2e.json mtime 2026-10-06 18:13:02 -0600 (= 00:13:02Z), before the 00:32:12Z build -> included. `git status --short JOURNAL/continuity` empty (all 69 records committed in 50f5f1589's ancestry).

---
## [verifier E] adversarial verify: bundled fallback receipt ("Not yet synced from the repository. This is the copy bundled with the deployed code…")

Claim under test: mapper F7 (roadmap.md:121-131). Mapper says stale_now=no, the bundled branch is reachable only when KV "roadmap" is missing/unreadable
or a later deploy tightens roadmapFields, and no fix is required. Read-only. Findings appended one at a time.
## V0. Live value re-checked — matches the mapper; not stale now

- `curl -sS -D hdr.txt https://physproof.thisness.us/api/roadmap` at 2026-10-07T00:48:25Z: HTTP 200, `cache-control: no-cache, no-store`,
  `{source:'sync', markdown 20569 chars, revision '50f5f1589674f48ff9809d2718bbdab00e9d2a68', uncommitted: True, synced_at '2026-10-07T00:32:43.688Z'}`.
  `diff ROADMAP.md live.md` -> IDENTICAL. `stat ROADMAP.md` mtime 18:28:21 -0600 (00:28:21Z) < synced_at. `git rev-parse HEAD` = 50f5f1589674...
- Remote check WITHOUT a stale tracking ref (the s911 trap): `git ls-remote sourcehut 'refs/heads/*'` (read-only, no local ref write) ->
  `refs/heads/main 50f5f1589674f48ff9809d2718bbdab00e9d2a68` = HEAD. So no seat has published a newer main to sourcehut. Mac seat's LOCAL unpushed
  state: UNCHECKED (not reachable from here).

## V1. Cited lines — all confirmed; mapper missed three publish callers (does not change the verdict)

- `dashboard/src/html/roadmap.js:172-177` rmReceipts reads r.source / r.synced_at / r.revision / r.uncommitted — confirmed (line 172 `function rmReceipts`, 175 bundled, 176 sync).
  Body `renderRoadmap` 198-227 confirmed; `rmLoad` 270-285 confirmed (271 `if(PP_ROADMAP.promise)`, 272 `if(!force && PP_ROADMAP.phase!=='idle') return Promise.resolve(...)`).
- `dashboard/src/api/routes.js:212-225` GET /api/roadmap — confirmed (KV "roadmap" -> source "sync"; else bundled; else 503).
  `routes.js:747-749` KV put with Worker-stamped `synced_at: new Date().toISOString()`, no expirationTtl — confirmed. Validation `routes.js:707-708`
  (`supportedRoadmapInput`, `routes.js:79-81`) checks shape only.
- `scripts/push-dashboard.sh:1191` `def _load_roadmap`, `:1205` `git log -1 --format=%H -- ROADMAP.md`, `:1209` `git diff --quiet HEAD -- ROADMAP.md`,
  `:1215` call, `:1254-1255` `if roadmap is not None: payload['roadmap'] = roadmap` — confirmed. `set -euo pipefail` `:13`; refresh `:77` — confirmed.
- Callers of push-dashboard.sh (`grep -n push-dashboard.sh scripts/*.sh Makefile .githooks/*`): deploy-dashboard.sh:863 (REQUIRE_DASHBOARD_SYNC=1),
  end-session.sh:1744, start-session.sh:1101/1103 (`|| true`), session-loop.sh via deploy-dashboard.sh (`:275-276`) — all as mapper said.
  MISSED by the mapper: `superend-session.sh:906` (retry_cmd dashboard-sync), `Makefile:300` (target block calling export-papers/metrics then push),
  `Makefile:881` and `Makefile:896` (`make sync`). All of them call the same push-dashboard.sh, so they read ROADMAP.md fresh the same way and carry the
  same (absent) guards. `.githooks/post-commit:21-44` syncs only Claude.Nature.md and heartbeats.md — committing ROADMAP.md publishes nothing.
- No missed path regenerates or guards the store: every path funnels through `_load_roadmap()` reading the working tree.


---
## [verifier A — roadmap TEXT receipt + markdown body] note
The file is shared by verifiers A-E. The unlabelled "V0" and "V1" sections above (live re-check; cited lines + three missed callers) are verifier A's,
for the stat "/roadmap 'Roadmap text' receipt + markdown body". From here on every A section is labelled "A-Vn". (A ran one `sed -i` on this file at
~00:50Z to fix two of its own line numbers; if a concurrent append by another verifier vanished at that moment, that is why. Appends only from now on.)

### C1. Cited file:line chain checked (all hold)
- Client `dashboard/src/html/roadmap.js:178` renders `'Connected session records, report generated '+rmDate(c.generated_at)+' from commit '+rmCommitLink(c.source_revision)`; rmCommitLink (roadmap.js:86) links `RM_REPO/commit/<rev>` and shows 12 chars. The data comes from `rmFetchJson('/api/session-continuity')` (roadmap.js:275,279).
- Endpoint `dashboard/src/api/routes.js:206-211` serves KV `session-continuity` as stored. The only KV writer is `/api/sync` at routes.js:746 (`grep -n session-continuity dashboard/src/*.js dashboard/src/api/*.js` gives only lines 208 and 746), after schema validation at routes.js:704/150. The Worker adds no synced_at to this key (contrast the roadmap key at routes.js:747-749), so `generated_at` is the producer's clock.
- Producer `scripts/_session_continuity.py:327-329`: `revision = git rev-parse HEAD` and `generated_at=utc_now()`. There is no dirty or untracked check anywhere in build_report (lines 245-331).
- Regeneration: `scripts/refresh-dashboard-metrics.sh:39` runs `build-session-continuity.py --output .session-continuity.json` (wired s916, commit 3a630b6bc). push-dashboard.sh:77 calls refresh-dashboard-metrics.sh before it loads the store at push-dashboard.sh:1168-1185, and payload key `session_continuity` is at :1249. deploy-dashboard.sh:51 runs the refresh, and deploy-dashboard.sh:863 runs push-dashboard.sh, which refreshes again.
- Every publish path regenerates: the callers of push-dashboard.sh (`grep -n push-dashboard` over scripts, Makefile and .githooks) are end-session.sh:1744, start-session.sh:1101/1103, deploy-dashboard.sh:863, and Makefile:300/881/896. All go through push-dashboard.sh:77. I found no path that publishes `session_continuity` without a rebuild, so the mapper's `published_without_regen_by: []` holds. (The refresh runs under `set -euo pipefail`, so a failed refresh aborts the push rather than shipping the old file.)


---
## [verifier C] adversarial verify: /roadmap "Recorded decisions still open that this roadmap does not name · N"

Claim under test: mapper F8 (`roadmap.md`), stat = rmUnnamed count, stale_now=no, gap = "content lag: ROADMAP.md open items stop at s917".
Read-only. Checked 2026-10-07T00:49-00:55Z.

### C1. Cited lines hold
- `dashboard/src/html/roadmap.js:190-196` `rmUnnamed(ids,report)`: returns '' when report is null; rows = report.decisions whose decision_id is not
  among the ids ROADMAP.md names and whose `effective_status||status` is not in `RM_AFFIRMATIVE` (`roadmap.js:80`: answered/resolved/verified), or conflict.
  Called once at the end of `renderRoadmap` (`roadmap.js:226`), so it sits in a closed `<details>` at the bottom of /roadmap, not in the header.
- Header Roadmap summary is a constant: `roadmap.js:229-231` (no number), mounted at `client-app.js:8326-8327`. So the stat under test is not a header stat.
- `push-dashboard.sh:77` runs `refresh-dashboard-metrics.sh`; `refresh-dashboard-metrics.sh:39` runs `build-session-continuity.py --output .session-continuity.json`.
  Holds.

### C2. Live value = 7, fresh value = 7 (client code evaluated, not re-implemented)
- `curl https://physproof.thisness.us/api/session-continuity` → 200 (00:49:43Z); `/api/roadmap` → 200. Imported `ROADMAP_JS` from roadmap.js in node and
  called the client's own `rmMarkDecisions`/`rmStripComments`/`rmUnnamed` (scratchpad `unnamed.mjs`): named 22, decisions 34 (34 unique ids, no dups),
  generated 2026-10-07T00:32:12.908Z from 50f5f1589; rendered summary text "does not name · 7": s918-node-trust-kernel-census,
  s919-free-scalar-gap-normalisation, s919-published-paper-revisions, s919-lean-axiom-cache-defect, s919-ssa-subadditivity-misnomer,
  s919-degenerate-restatement-queue, s919-rh-ledger-placement (all open).
- Fresh: `python3 scripts/build-session-continuity.py --output META/s920-header-freshness/scratch/sc-verify-roadmap.json` → "7 capsules, 146 archived
  events, 0 explicit warnings"; same script on it → same 7 ids, "does not name · 7". Not stale now. (Tracked `.session-continuity.json` untouched by me.)

### C3. No publish path ships either input without regenerating it
- Only senders of `/api/sync`: `grep -rln 'api/sync' scripts .githooks` → push-dashboard.sh, deploy-dashboard.sh. deploy's sync is
  `deploy-dashboard.sh:863` → push-dashboard.sh (which refreshes at :77). Payload key `session_continuity` only at `push-dashboard.sh:1249`; roadmap at
  `:1254-1255` read from disk by `_load_roadmap` (`:1191`). Worker writes both KV keys from the same request body (`routes.js:746-749`).
- So both inputs of N always come from the same push and the same tree; the count cannot be computed from mismatched snapshots except in the bundled-roadmap
  fallback window (`routes.js:219-222`; see F7). `published_without_regen_by: []` is correct.
- The generic between-push lag (a decision recorded after the last push is absent until the next one) applies to N as it does to every continuity value (F4/F6);
  it is not specific to this stat.

### C4. The "content lag" is real and present, but it is not staleness of this stat
- Named ids: all 22 are s915 or s917 (client parser over live markdown, scratchpad `named.mjs`). `ROADMAP.md:109` "## Open items from session 917".
- Origin: the section was hand-written after the s917 close-out (8bbb4b673, bd07d43d4, 1b4d3e334, 2026-10-05). s918 did hand-edit it once
  (fe5b01200 marked the in-class Bayes budget "Done in s918") but added no new items; 71ce327de (s918 close-out) and 50f5f1589 (s919 close-out) change only
  AUTO-STATE lines (`git show <c> -- ROADMAP.md | grep '^[-+]' | grep -v AUTO-STATE` empty). Mapper's "s918/s919 close-outs change only AUTO-STATE" is right
  for the close-out commits; the s918 mid-session edit is a minor omission.
- No mechanism writes open items into ROADMAP.md: `update-doc-state.py:444-478` RENDERERS has no decision/continuity key; no DIRECTIVES/PROTOCOLS/OPERATIONS/
  SESSION-PROTOCOL/SESSION-CONTINUITY rule names ROADMAP.md (grep empty); `check-doc-freshness.py ROADMAP.md` → "fresh" (it checks numbers, not decision coverage);
  `session-record.py check` (`_session_continuity.py:334`) does not read ROADMAP.md (grep -i roadmap empty).
- rmUnnamed exists precisely to disclose this lag (introduced with the view in 1e0894b55; `tests/roadmap-rendering.js:60-61,116-117` pin it). The number it
  shows is correct; what lags is the hand-authored prose it is compared against. The user's directive (DIRECTIVES.md:333-345, s920) asks that published values
  reflect the current tree on every publish; the published roadmap does equal the tree's ROADMAP.md (F2), and N equals a fresh derivation.

### Verdict (C): real = false as a freshness gap.
The stat is current on every publish path and equals the fresh value now. The mapper's observation that ROADMAP.md's prose is two sessions behind the decision
records is true, but it is a document-authoring lag, not a wiring defect, and the stat in question is the instrument that already reports it. If the owner wants
the header's Roadmap summary to carry roadmap currency (it carries nothing today, `roadmap.js:229-231`), the smallest change is to render the same rmUnnamed
count in `renderRoadmapSummary` from the two endpoints the view already fetches; a close-out warning in end-session Phase B (open decisions recorded in the
closing session that ROADMAP.md does not name) would prompt the hand edit. Neither is needed for freshness. UNCHECKED: Mac seat's tree; KV cross-colo lag.

**D1. Cited lines check out.**
- `dashboard/src/html/roadmap.js:148-171`: `rmDecisionIndex` takes `effective_status||status` from `report.decisions` (line 151); `rmBadgeStatus`/`rmBadge` (160-171) render that status. No client-side cache of the status beyond the fetched report.
- `scripts/push-dashboard.sh:77` = `bash scripts/refresh-dashboard-metrics.sh "$UNIVERSE_FILE"` under `set -euo pipefail` (line 13), unguarded: a refresh failure aborts the push, so no push can ship without the rebuild.
- `scripts/refresh-dashboard-metrics.sh:39` = `python3 scripts/build-session-continuity.py --output .session-continuity.json || exit $?`.
- `git blame`: push-dashboard.sh:77 is `53888e285` (2026-09-22T09:54-06:00); refresh-dashboard-metrics.sh:39 is `3a630b6bc` (2026-10-04T17:15-06:00). The record is `recorded_at 2026-10-06T02:10:09Z` (`JOURNAL/continuity/b8ef4411-….json:24`), committed in `bd07d43d4` (2026-10-05T20:10:30-06:00). `git merge-base --is-ancestor` confirms both 53888e285 and 3a630b6bc are ancestors of bd07d43d4, and `git show bd07d43d4:scripts/refresh-dashboard-metrics.sh` has the rebuild at :39 and `git show bd07d43d4:scripts/push-dashboard.sh` has the refresh call at :77. **The record's premise was already false in the tree that committed it.**

**D2. Stronger than the mapper: there was never a push that sent the report without rebuilding it — on either seat.**
- `git log -S"_load_session_continuity" -- scripts/push-dashboard.sh` and `git log -S"build-session-continuity.py" -- scripts/refresh-dashboard-metrics.sh` both return only `3a630b6bc` (Mac line's session 916, "connect research records"). The send (`push-dashboard.sh:1168-1185,1249`) and the rebuild (`refresh-dashboard-metrics.sh:39`) arrived in the *same* commit; `git show 3a630b6bc:scripts/push-dashboard.sh` already has `set -euo pipefail` (:13) and the refresh call (:77).
- `git merge-base --is-ancestor 3a630b6bc sourcehut/main` succeeds: the Mac seat's line carries it too. This retires the mapper's "Mac seat's script at the time of the record is UNCHECKED" for any Mac tree that could send `session_continuity` at all (a tree without 3a630b6bc sends no continuity report). What the Mac seat's *working copy* held on 2026-10-05 remains UNCHECKED (not reachable from here).

**D3. No publish path the mapper missed bypasses the rebuild.**
- Only writer of KV `session-continuity`: `dashboard/src/api/routes.js:746` (inside POST /api/sync; validated at :704). Read at :206-208 (GET /api/session-continuity).
- Only poster of `session_continuity`: `scripts/push-dashboard.sh:1249` (`grep -rn "api/sync" scripts/*.sh scripts/*.py .githooks/*` finds no other poster; deploy-dashboard.sh:534 is a comment).
- Every lifecycle caller goes through push-dashboard.sh, hence through :77: `start-session.sh:1101,1103`, `end-session.sh:1744`, `deploy-dashboard.sh:863` (deploy also runs refresh itself at :51). `session-loop.sh` has no direct sync (it calls `make deploy`). `.githooks/post-commit:27,44` syncs only nature/heartbeats.
- Only writer of the local file: `build-session-continuity.py` (`grep -rn "build-session-continuity\|refresh-dashboard-metrics" scripts/ .githooks/ Makefile .claude/hooks/` → refresh-dashboard-metrics.sh:39, push-dashboard.sh:77, deploy-dashboard.sh:51 only; `extract-carryforward.py:130` calls `build_report` in memory, no write).

**D4. Live value = fresh value; the decision's own observation test is met.**
- `curl -sS https://physproof.thisness.us/api/session-continuity` at 2026-10-07T00:50:53Z → HTTP 200, `generated_at 2026-10-07T00:32:12.908484Z`, `source_revision 50f5f1589…` (= HEAD); decision `s917-push-dashboard-continuity-rebuild`: `status open, effective_status open, followup_ids [], conflict false`. Saved: `scratch/verifyD/live-sc.json`.
- Fresh build to scratch (`python3 scripts/build-session-continuity.py --output META/s920-header-freshness/scratch/verifyD/fresh-sc.json`; the builder writes only `--output`, `build-session-continuity.py:16-20`) → same decision `open/open/[]`; 34 decisions, 25 follow-ups, 7 session capsules in both live and fresh. The local tracked `.session-continuity.json` has the identical `generated_at 00:32:12Z`.
- Observation test ("a sync after a new record whose live /api/session-continuity contains that record", record `text`): the s919 session capsule `e03dc47a…` (`recorded_at 2026-10-07T00:13:02Z`) is in the live report's `sessions["919"]`, generated 19 min later. Since D3 shows the only writer is the refresh helper run by push/deploy, that capsule reached the live report through the rebuild. Test met.
- The record's motivating observation: live report 01:40Z vs follow-ups `576d5acc…` (01:44:56Z) and `763f6594…` (01:45:09Z), both added in `9fa2c08f5` at 2026-10-05T19:45:19-06:00 (= 01:45:19Z). The report was a snapshot taken 4-5 min *before* those records existed; no rebuild could have included them. Whether any push ran between 01:45Z and 02:10Z is UNCHECKED (activity.log lines carry no date); if one had, D1-D3 say it would have rebuilt.

### B2. Cited file:line set re-checked; "published_without_regen_by: []" CONFIRMED (no missed path)
- Client: roadmap.js:90 rmMarkDecisions, :148 rmDecisionIndex (`d.conflict ? 'conflict' : rmText(d.effective_status||d.status)` at :151), :159 RM_LABELS, :160-164 rmBadgeStatus, :165-171 rmBadge, :183-189 rmTally — all as cited.
- Endpoint: routes.js:206-211 GET reads KV "session-continuity", 503 unless supportedContinuity (routes.js:150-157); only KV writer is routes.js:746 inside POST /api/sync (validated :704-705). `grep -rn -e session-continuity -e session_continuity scripts dashboard/src Makefile .githooks` finds no other writer (no wrangler kv put, no index.js route).
- Store producer: only `scripts/refresh-dashboard-metrics.sh:39` (`python3 scripts/build-session-continuity.py --output .session-continuity.json || exit $?`, under `set -euo pipefail` :5). push-dashboard.sh:77 runs refresh unconditionally before building the payload; :1168-1185 loads/validates; :1249 sends it. Only two scripts POST /api/sync: push-dashboard.sh:1296 and (via push) deploy-dashboard.sh:863 (also refresh at :51). end-session.sh:1744, start-session.sh:1101/1103, Makefile:300/881/896 and session-loop.sh:276 (loop_publish -> deploy-dashboard.sh) all go through push-dashboard.sh. .githooks post-commit: no continuity reference. So every KV write of "session-continuity" is preceded by a rebuild from disk in the same process — the store can never be older than the push that shipped it.
- The roadmap markdown (push-dashboard.sh:1189-1213) rides the same payload, so ROADMAP.md ids and decision statuses are always mutually consistent at publish time (live /api/roadmap markdown == ROADMAP.md on disk incl. the 1-line uncommitted edit; uncommitted=true, synced_at 2026-10-07T00:32:43.688Z).
- Live tally re-derived by running ROADMAP_JS in node vm on live /api/roadmap + /api/session-continuity (harness: scratchpad vrB/harness.mjs): 22 unique ids, open 17 / resolved 2 / revised 2 / answered 1 — matches mapper.

### B3. GAP THE MAPPER MISSED (CONFIRMED, reproduced): an open /roadmap tab never refetches the records after a push
- roadmap.js:262-264 `rmLoad(force)`: `if(!force && PP_ROADMAP.phase!=='idle') return Promise.resolve(PP_ROADMAP.roadmap);` — after the first load phase is 'ready' or 'failed' (roadmap.js:279) and never returns to 'idle'. roadmap.js:287 `initRoadmapView(){ ... return rmLoad(false); }`.
- The SPA poll (client-app.js:22705 `setInterval(fetchData, _pollDelay())`) detects a push (`syncChanged`, client-app.js:21572) and re-renders the current view (client-app.js:21819 `renderCurrentView()`), which for /roadmap is client-app.js:21386-21388 `content.innerHTML = renderRoadmap(); initRoadmapView();` -> rmLoad(false) -> cached copy. Nothing else touches PP_ROADMAP (`grep -n PP_ROADMAP dashboard/src/html/*.js` outside roadmap.js: no hits).
- Reproduction (node vm on ROADMAP_JS, mock fetch; scratchpad vrB/harness.mjs): first initRoadmapView -> 2 fetches, generated_at 2026-10-07T00:32:12.908484Z; server data then replaced (mutant generated_at 2099-01-01); 3x (renderRoadmap(); initRoadmapView()) as the poll would do -> still 2 fetches, generated_at unchanged; only rmLoad(true) (the Refresh button, roadmap.js:243) -> 4 fetches, new data.
- Consequence: badges + tally + "N decisions named" + the roadmap text itself are frozen at first-visit time for the life of the tab (also after navigating away and back within the SPA), across any number of pushes, unless the reader clicks Refresh or reloads. The receipt (roadmap.js:178-181) does print the frozen generated_at, so it is self-dated, not silently wrong — but it is not "always up to date". Same pattern for progress.js is UNCHECKED here (other verifier's slice).

### E1. Cited lines confirmed (with two line-number corrections)
- `dashboard/src/html/roadmap.js:175` is the `r.source==='bundled'` branch: "<strong>Not yet synced from the repository.</strong> This is the copy bundled
  with the deployed code: ROADMAP.md as of commit X[, with edits not yet committed when the code was built]".
- `dashboard/src/api/routes.js:212-225`: GET /api/roadmap reads KV "roadmap" (`:214`, `catch { stored = null; }`), serves source "sync" if
  `supportedRoadmap(stored)` (`:215-218`), else the bundled copy (`:219-222`), else 503 (`:224`). Validators at `:71-84` (ROADMAP_MAX_CHARS 256K at `:71`).
- Worker write: `:747-749` puts KV "roadmap" with `synced_at: new Date().toISOString()`, no `expirationTtl`. Input gate `:707-708` rejects the WHOLE
  sync body with 400 on an invalid roadmap.
- `dashboard/esbuild.config.mjs`: `bundledRoadmap()` is at `:55-70` (mapper said 49-71; 49-54 is its comment), `const BUNDLED_ROADMAP` `:71`,
  `define` `:85`. It reads the working-tree ROADMAP.md, revision = `git log -1 -- ROADMAP.md`, uncommitted from `git diff --quiet HEAD`.
- No path deletes or TTLs the key: `grep -rn -E '(kv_put|kv_put_file|values/)[^#]*roadmap|"roadmap"|key delete|-X DELETE' scripts .githooks Makefile dashboard/src`
  finds only the routes.js read/validate/write lines and a comment. The only Worker KV deletes (routes.js:929-957) touch "session:<id>".

### E2. Live value: the bundled branch is not being served (mapper CONFIRMED)
- `curl -sS https://physproof.thisness.us/api/roadmap` at 2026-10-07T00:51:07Z: HTTP 200, source "sync", revision 50f5f1589674… (= `git log -1 --format=%H -- ROADMAP.md`
  = HEAD), uncommitted true, synced_at 2026-10-07T00:32:43.688Z, markdown 20569 chars, byte-equal to the working-tree ROADMAP.md (python compare: True).
- What the bundled copy would say if it were served: the local `dashboard/dist/index.js` (mtime 2026-10-06 18:23:44 -0600 = 00:23:44Z) embeds
  `{schema_version:1, markdown:<20569 chars>, revision:"50f5f1589…", uncommitted:false}`. Extracted markdown `cmp` = `git show HEAD:ROADMAP.md`; its only diff
  from the working tree is line 7 (session AUTO-STATE 919 vs 920). `.last-lean-sync` = 50f5f1589 with mtime 18:24 -0600, which deploy-dashboard.sh advances
  only after the Worker upload at `:476`, so a deploy from this seat ran ~00:24Z with that bundle. Whether the deployed bytes equal local dist is UNCHECKED
  (`scripts/check-dashboard-build.sh:46` also rebuilds dist without deploying, and the Worker's bundle cannot be read from outside while KV is valid).

**D5. VERDICT (verifier D): real = false as a staleness gap; there is a real *content* defect, and it was never a lag.**
- The badge is not stale. Live = fresh build = local file: `open/open/[]` (D4). Every publish path that can change it rebuilds first (D1, D3). GET /api/session-continuity returns `cache-control: no-cache, no-store` (`curl -sSI`, 00:53:38Z). The client fetches the report once per page load and on the refresh control (`roadmap.js:270-286`); that is per-tab, not this claim.
- The mapper's "the records lag the facts" has the timing backwards. The premise "push-dashboard sends the tracked file as is" was false from the moment the push began sending the report: send and rebuild arrived in the same commit, 3a630b6bc (D2). It was also false in bd07d43d4, the commit that added the record (D1). Nothing changed after the record was written that a follow-up now needs to catch up with. The 01:40Z report was simply taken before the 01:44-01:45Z follow-ups existed (D4).
- What *is* wrong is the content, and it is reachable now: ROADMAP.md:205-210 (item 13), served live through /api/roadmap, says "`scripts/push-dashboard.sh` sends the tracked `.session-continuity.json` without rebuilding it". That is false. The open badge next to it (and the "open" count in the roadmap tally, `roadmap.js:183-188`) shows an open question that the code has already answered. No header stat is involved: `renderRoadmapSummary` (`roadmap.js:229-231`) is a static link with no count.
- Fix (owner/agent-authored; NOT done here; no wiring change, since none is needed):
  1. Write one follow-up record with `python3 scripts/session-record.py add --file <json>`, shaped like `576d5acc….json`: `subject {kind: decision, id: s917-push-dashboard-continuity-rebuild}`, `status resolved`, and evidence `scripts/push-dashboard.sh` (:13 set -euo, :77 refresh), `scripts/refresh-dashboard-metrics.sh` (:39), commit 3a630b6bc, and the observation (capsule e03dc47a 00:13:02Z present in the live report generated 00:32:12Z).
  2. Update ROADMAP.md item 13 so it no longer states the false premise.
  3. The next ordinary push (start-session, `make end`, `make deploy`) publishes both. The badge then becomes `resolved` through the record chain. The immutable decision record itself is left untouched.
- ERRATUM to B3 line cites (re-grepped `grep -n` on roadmap.js): rmLoad is roadmap.js:270, the cache short-circuit is :272, phase set to 'ready'/'failed' at :281, the Refresh click handler `rmLoad(true)` at :250, the receipt line at :178. initRoadmapView :287 is correct.
- Check on D5's "served live" claim: `curl -sS https://physproof.thisness.us/api/roadmap` returned `source sync`, `revision 50f5f1589…`, `synced_at 2026-10-07T00:32:43.688Z`, `uncommitted True`, and the markdown includes item 13's false sentence word for word.
- ERRATUM 2: the sync-path `renderCurrentView()` call is client-app.js:21820 (not :21819).

### B4. 'unverified' display defect — CONFIRMED, latent (0 instances live); and the tooltip is false, not just vague
- Producer emits effective_status 'unverified' when a decision's own local evidence is missing or it is affirmative with no evidence and no valid follow-up (_session_continuity.py:316); evidence validity is re-checked against files on the publishing seat's disk at every build (evidence_errors, _session_continuity.py:68-82, `if not p.is_file(): missing.append`). So a decision can flip to 'unverified' with no record change (an evidence file deleted/renamed, or absent on the other seat).
- RM_LABELS (roadmap.js:159) has no 'unverified' key -> rmBadgeStatus returns 'unknown' (roadmap.js:163). node vm test (scratchpad vrB/ub.mjs) on `{decision_id:'a-b', effective_status:'unverified'}`: badge `rm-badge-unknown ... title="Decision records are not available, so the status of a-b is unknown."` and tally "status unknown 1". That tooltip asserts the records are unavailable when they are available — a false statement, not only a missing label.
- Live: `evidence_valid false: []`, `unverified: []` (python over scratch/vrB/sc-live.json). Latent, not stale.

### B5. Server-side lag "until the next push" — REAL and measured, bounded by push cadence
- `curl -s https://physproof.thisness.us/api/history` (500 rows, one per /api/sync, routes.js:764-772): last syncs 2026-10-04T23:30:07Z, then nothing until 2026-10-06T01:21:30Z (26 h), ..., 2026-10-06T22:24:44Z, 2026-10-07T00:20:26Z, 00:27:54Z, 00:32:44Z.
- For each of the 69 JOURNAL/continuity records, minutes from its recorded_at to the first later sync (python over scratch/vrB/hist.json): median 21.2 min, max 588.3 min (the 11 s917 records of 2026-10-05T15:33:15Z waited for the 2026-10-06T01:21Z sync). s919 examples: 6 decisions recorded 23:50:47Z (incl. the three "owner decisions" CLAUDE.md lists) not publishable before 00:20:26Z (29.7 min); 4 follow-ups at 00:01:48Z waited 18.6 min. Caveat: this is the earliest a record COULD have been live; if the next sync came from a seat without the record the lag was longer (seat is not recorded in history rows — UNCHECKED per row).
- What this does to the stat: a follow-up that resolves/revises a roadmap-named decision mid-session leaves its badge at the old status (and the tally off by one) until the next push — in an interactive session that is normally `make end` Phase E (end-session.sh:1744) or a `make deploy`; a session that dies before close-out leaves it stale until the next session's start push (start-session.sh:1101). Not stale right now (B1).

### E3. Missed publish paths? None regenerate or skip the store differently; the mapper's deploy-window detail is wrong
- Every code-deploy path rebuilds the bundle: Makefile:889 `make deploy` -> `scripts/deploy-dashboard.sh`, and session-loop.sh:276 calls the same script;
  deploy-dashboard.sh:87 runs `npm run build` (= `node esbuild.config.mjs`, dashboard/package.json:7) before the Worker PUT at `:476-487`.
  The only code-deploy route that would ship an un-rebuilt dist is `npm run deploy` (package.json:9, `wrangler deploy`), and nothing calls it
  (`grep -rn -E 'npm run deploy|wrangler deploy' scripts Makefile .githooks` -> no hits). Data paths (push-dashboard.sh, end/start/loop) never touch the bundle.
- Mapper: "in the deploy path the window is the seconds between code deploy and the push at deploy-dashboard.sh:863". Two corrections:
  (1) in that window the bundled copy is NOT served, because KV still holds the previous sync's valid copy (no TTL, E1), so `routes.js:215` answers "sync";
  the window matters only if the key is already absent/invalid. (2) It is not seconds: between `:476` and `:863` come the docs/lean/atlas KV puts
  (`:526-673`) and post-deploy Layers 1-3 incl. Puppeteer (`:700-857`); the exact duration is UNCHECKED.
- Reachable cases for the bundled branch, each checked:
  (a) KV get throws (`routes.js:214` turns any error into null): transient Cloudflare KV errors, or a daily read quota if the account is on a free plan
      (plan UNCHECKED; nothing in the repo states it). Then the receipt says "Not yet synced from the repository", which is FALSE in that case (a sync
      exists; the read failed). The text shown is ROADMAP.md at the last code deploy, which runs every loop iteration. Every other KV route would fail at the same time.
  (b) Key absent: only before the first sync after the feature landed (1e0894b55, 2026-10-05). The same deploy run's push at `:863` wrote it. No delete path exists (E1).
  (c) A deploy tightens `roadmapFields`: the stored copy fails, the new bundle is served for that run, and the push at `:863` rewrites KV under the new rules.
      If ROADMAP.md itself fails the new rule, the bundle fails too (`:220` -> 503), the push gets 400 (`routes.js:707-708`), push-dashboard.sh:1305-1309
      exits 1, and deploy-dashboard.sh:863-865 sets PROD_OK=false. That is loud, not silent.
- Detection gap (minor): Layer 4 probes only `/api/state?include=`, `/api/heartbeats`, `/heartbeats.xml`, `/api/atlas/manifest` (deploy-dashboard.sh:901),
  and push-dashboard.sh does not read /api/roadmap back. A "bundled" answer after a deploy would go unnoticed by the gates (it would still be labelled on the page).

### E4. Verdict: real = false (staleness); one small labelling inaccuracy noted
- Not stale now (E2: live source "sync", byte-equal to disk). Every code deploy rebuilds the bundle (E3), so when shown it is at most one code deploy
  old, and its receipt names its own commit and uncommitted state correctly. The branch is reachable in practice only on a KV read error (a), which is
  rare and site-wide. Case (b) is historical. Case (c) heals in the same deploy run or fails it loudly. This is not a staleness gap in the header stats.
- What the mapper got wrong: the deploy window does not serve the bundle when KV holds a valid copy, and that window is longer than seconds (E3). The
  esbuild range is :55-70, not :49-71. The optional fix ("fall back to the bundled copy only when it is newer than nothing") does not say anything clear.
  If anything, the Worker prefers an OLDER synced copy over a NEWER bundle in the :476-:863 window, by design, and labels it with synced_at.
- Optional hardening, not needed for freshness:
  (1) routes.js:214: on a thrown `get`, serve the bundle with a different label (e.g. source "bundled", read_error true -> "The synced copy could not be
      read just now"), so case (a) does not claim "Not yet synced".
  (2) deploy-dashboard.sh:901: add `/api/roadmap:json` to the Layer 4 list and fail if `.source != "sync"` after the :863 push, so a fallback after a deploy gets noticed.
## A-V2. Gap (1) cross-seat last-writer-wins — CONFIRMED structurally, reachable; narrowed to seats that carry the roadmap code

- Worker: the /api/sync handler (`routes.js:689-773`) checks auth, rate limit, size and shape (`:700-708`) and then puts every key, "roadmap" included
  (`:747-749`), with no comparison against the stored value. `grep -n "regress\|older\|monoton\|ancestor\|seat" dashboard/src/api/routes.js` -> nothing in
  the handler (only unrelated cache comments at :46, :172, :258...). CONFIRMED.
- Seat side: `grep -n "behind\|git fetch\|rev-list\|@{u}\|merge-base\|is-ancestor" push-dashboard.sh deploy-dashboard.sh refresh-dashboard-metrics.sh
  session-loop.sh _session-lib.sh` -> only `session-loop.sh:246` (`git rev-list --count '@{u}..HEAD'`, an AHEAD count). `grep -n "git pull\|git fetch"` over
  start/end/superend-session.sh, deploy-dashboard.sh, push-dashboard.sh, Makefile -> none. So no publish path measures whether this seat is BEHIND another.
- Partial guard the mapper did not mention: `session-loop.sh:229-276` pushes git first and skips the deploy only when the push failed AND ahead>0
  (`:270-273`). That catches a diverged seat only when the push goes to the remote the other seat uses. On this seat `origin` is Forgejo
  (`git remote -v`: `git@forgejo:mischa/PhysProof.git`), which the Mac seat cannot reach (memory project_dashboard_published_from_absent_clone, s905),
  so a Linux loop push to origin succeeds while sourcehut holds Mac commits. And start-session (:1101/1103), end-session (:1744), superend (:906),
  `make sync`/`make deploy` have no guard at all.
- Reachable in practice: cross-seat publishing from divergent trees is recorded three times (same memory file: live data from a Mac tree at s902/s904;
  s911 "check ran on a stale ref and read 0 0"; s917 merge of Mac sessions 913-916, `998a1ea5b`). For KV "roadmap" specifically there is no recorded
  incident yet (the feature landed 2026-10-05 in 1e0894b55, `git log -S_load_roadmap -- scripts/push-dashboard.sh`).
- Narrowing (mapper did not check): a tree OLDER than 1e0894b55 cannot regress the roadmap, because its push-dashboard.sh sends no `roadmap` key and the
  Worker writes only `if (body.roadmap)` (`routes.js:747`). The three credentialed stale worktrees here (`.physproof-merge` at 8b0a50c80,
  `.physproof-verify-s904` at 1df553bf3 — both have a `.env` with a PHYSPROOF_SYNC_KEY line, value not read; `.physproof-merge-s913` has no .env) all
  predate it (`git merge-base --is-ancestor 1e0894b55 <c>` false; `grep -c _load_roadmap` = 0 in their push-dashboard.sh). So the reachable case is a seat at
  or after 1e0894b55 that is behind/diverged — in practice the Mac seat once it has pulled sourcehut main (which contains 1e0894b55: sourcehut main =
  50f5f1589 by ls-remote, V0) and then starts a session without pulling again.
- What the reader would see: synced_at is stamped by the Worker at write time (`routes.js:749`), so a behind-seat write shows "Synced <just now>" over the
  older markdown. The receipt's revision is `git log -1 -- ROADMAP.md` (`push-dashboard.sh:1205`), not HEAD and not a seat id; HEAD (`git_hash`) goes only
  into `current-state` (`routes.js:714`), which the roadmap receipt does not show (`roadmap.js:176`). A fresh stamp over stale content is the failure
  memory feedback_publish_path_measures_nothing names. Not stale now (V0).

(A-V2 correction: the /api/sync handler spans `routes.js:684-773`, not 689-773; checks at `:685-708`.)

## A-V3. Gap (3) open tab — CONFIRMED, and sharper than stated: the poll loop re-renders /roadmap on every new sync FROM THE CACHED COPY

- `roadmap.js:272`: `if(!force && PP_ROADMAP.phase!=='idle') return Promise.resolve(PP_ROADMAP.roadmap);` and `roadmap.js:287`
  `function initRoadmapView() { ...; return rmLoad(false); }`. The only force=true caller is the Refresh button (`roadmap.js:250`).
- Header stats poll: `client-app.js:22705` `setInterval(fetchData, _pollDelay())` (30 s off the live view, `:22695-22704`). In fetchData,
  `client-app.js:21572` `var syncChanged = ... appData.lastSync !== newData.lastSync;` and on a sync change the non-graph path calls
  `renderCurrentView()` (`client-app.js:21819`), whose roadmap branch is `content.innerHTML = renderRoadmap(); initRoadmapView();`
  (`client-app.js:21386-21388`). `renderRoadmap()` with no args renders `PP_ROADMAP.roadmap` (`roadmap.js:199`), and `initRoadmapView()` returns the
  cached promise. So after a new sync, an open /roadmap tab re-paints the header (sync time from `appData.lastSync`, `client-app.js:8264`) and re-paints
  the roadmap body from the copy fetched at page load. The same page then shows two different sync times.
- KV "last-sync" is written by the same request that writes "roadmap" (`routes.js:762` and `:747`), so the client already holds the exact
  signal ("a sync happened since I fetched the roadmap") and does not use it.
- Reachable in practice: any tab left on /roadmap across `make end`, `make deploy`, a start-session push or a loop iteration (s615 directive: the loop
  deploys every iteration). The view's own Refresh button or a reload clears it. The receipt shows the old synced_at, so it is not a false claim, just an
  old one beside a newer header.
- Not a transport cache: `/api/roadmap` answers `cache-control: no-cache, no-store` (V0 headers) and `rmFetchJson` uses `cache:'no-store'` (`roadmap.js:262`).
  KV edge-read lag after a write (Worker `get` without cacheTtl): UNCHECKED; at most the KV default, not a wiring gap.
- Same once-per-load pattern exists in `progress.js:322-324` `poLoad` / `:343` `initProgressView` (other verifier's stat).


---

# Verifier B (s920): ROADMAP.md AUTO-STATE figures on /roadmap — adversarial verify of the mapper's 15-marker stat

Read-only. Times are UTC unless marked local (-0600). Appended one finding at a time.

## B1. Cited file:lines — all checked, all hold (one off-by-a-few noted)

- `scripts/push-dashboard.sh:77` `bash scripts/refresh-dashboard-metrics.sh "$UNIVERSE_FILE"`; `:1191` `def _load_roadmap(path='ROADMAP.md', ...)` reads the file
  bytes, `:1210-1213` adds revision/uncommitted, `:1215` `roadmap = _load_roadmap()`. Nothing between :77 and :1215 re-fills markers.
- `grep -rn update-doc-state scripts/ Makefile .githooks/` (excluding the script itself) finds exactly: start-session.sh:265,
  end-session.sh:927-928, superend-session.sh:639-640, doc-freshness-guard.sh:45,66, Makefile:1047 (`make doc-state`, manual).
  NOT in push-dashboard.sh, deploy-dashboard.sh, refresh-dashboard-metrics.sh, session-loop.sh, start-parallel-session.sh.
- `scripts/refresh-dashboard-metrics.sh:21-39`: sorry-scan, 4 detectors, classify-proof-kind, effort, import-graph, extract-experiment-benchmark,
  axiom-stratification, trust-weighted, scan-references, signature-registry, universe-metrics, decl-index, progress-observatory,
  session-continuity. No axiom-dependency-matrix.py, no update-doc-state.py.
- `scripts/update-doc-state.py:83-104` (load_counts/.proof-kind-summary.json, load_session/.session-number, load_axioms/.axiom-stratification.json),
  `:160-167` (data/experiment-benchmark.json), `:268-272` dashboard-nodes from .axiom-stratification.json stats.nodes_total, `:280-292` lean-files/lean-loc
  counted from PhysProof/**/*.lean at render time, `:295-299` coverage-pct from .axiom-dependency-matrix.json, `:302-311` levels/trust from stratification,
  `:347-361` .sorry-db stats. Mapper's map is correct.
- `scripts/deploy-dashboard.sh:51` refresh, `:863` push-dashboard.sh; no doc-state call (grep above).
- `scripts/session-loop.sh:218` `loop_publish()`; `:714` end-session.sh --warm then `:727` loop_publish; final `:895` end-session then `:906` loop_publish.
  CORRECTION to mapper: in the loop path end-session Phase B (`end-session.sh:927`) re-fills the markers minutes before loop_publish, so the loop
  path is NOT a practical gap on its own (only if source changes between Phase B and deploy's refresh).
- `scripts/end-session.sh:199` sorry-scan, `:408` axiom-stratification, `:410` axiom-dependency-matrix, `:459` classify-proof-kind, `:927` update-doc-state
  (Phase B, backgrounded at `:925-933` alongside update-claude-context `:911-913` and the guards job), `:1744` push-dashboard.sh. Order holds.
- `scripts/start-session.sh:265` update-doc-state (Step 0c, before the build at `:291` and sorry-scan at `:368`), `:1101/:1103` push-dashboard.sh. Holds.
- `.githooks/pre-commit:78-80` -> `scripts/doc-freshness-guard.sh`; trigger `:39` only when `JOURNAL/session-NNN.md` is staged; heal `:45`. Holds.
- `dashboard/src/html/roadmap.js:89` rmStripComments removes the `<!-- -->` tags but keeps the values between them; `:198` renderRoadmap renders them as
  markdown; no read-time fill. `dashboard/src/api/routes.js:212-224` GET /api/roadmap returns KV "roadmap" as stored (`:747` write is pass-through).
  `grep -n AUTO-STATE dashboard/src/html/*.js dashboard/src/api/*.js` finds markers only in glossary.js data, no filler code.
- Coverage-pct producer claim: also `Makefile:1221` (`make axiom-matrix`, manual) writes it; `start-session.sh:610` and `compose-briefing.py:1927` run
  `--summary`, which returns before the write (`axiom-dependency-matrix.py:1180-1184` vs write at `:1190-1194`). So among lifecycle steps the mapper is right:
  end-session.sh:410 is the only writer.
### C2. Live value matches the mapper; it is not stale now
- `curl -s https://physproof.thisness.us/api/session-continuity` (2026-10-07 00:49Z) returned 200 with 213216 bytes: `generated_at 2026-10-07T00:32:12.908484Z`, `source_revision 50f5f1589674f48ff9809d2718bbdab00e9d2a68`. It holds 7 sessions, 34 decisions, 25 followups, 135 events and 0 warnings. `git rev-parse HEAD` gives 50f5f1589674…, the same commit.
- The deployed /roadmap bundle (`curl https://physproof.thisness.us/roadmap`, 200, 2203401 bytes) contains the exact roadmap.js:178 string, so deployed code equals source for this receipt.
- The commit link goes to `git.sr.ht/~thisness-us/PhysProof-alpha` (roadmap.js:79). `git branch -r --contains 50f5f1589` lists `sourcehut/main`. A direct curl of the sourcehut commit URL returned 418 (sourcehut's anti-bot response to non-browser clients), so whether the link resolves in a browser is UNCHECKED.

### C3. The mapper's concrete instance of the gap does not reach this stat
- The mapper is right that build_report reads untracked files and the report does not say so. Live, 21 of 135 events are absent from commit 50f5f1589: 16 from s920 and 5 from s919's post-commit close-out (phase_d, session_end, complete). I computed this by comparing live `event_id`s with `git ls-tree -r --name-only HEAD -- JOURNAL/events`. `git status --porcelain --untracked-files=all -- JOURNAL/continuity JOURNAL/events` lists 32 untracked event files, and on disk there are 146 events against 114 at HEAD.
- Those events do not feed the stat under test. The "Decision statuses" receipt sits over the page's decision badges and tally. /roadmap reads only `report.decisions` (`grep -n "events\|\.sessions\|followups\|investigations" dashboard/src/html/roadmap.js` finds only rmDecisionIndex at :148-156; line 244 is a DOM-listener guard). In build_report, a decision's `effective_status` (`_session_continuity.py:301-313`) depends only on decision records, followups whose subject kind is `decision`, and `evidence_valid`. Events affect only followups with event subjects (:285-289), which never reach a decision.
- Test: I extracted `git archive HEAD JOURNAL/continuity JOURNAL/events` plus every record's evidence file from HEAD into my session scratchpad (outside the repo) and ran `build_report` on that tree. Result: `HEAD vs live decisions 34 34 diffs {}` and `disk vs live … diffs {}`. All 79 distinct evidence paths exist at HEAD. JOURNAL/continuity is 69/69 tracked and unmodified. The badges and tally the receipt describes are therefore exactly commit 50f5f1589's content; the receipt is accurate today.
- One followup (on s917-regioncapacity-import-edge) cites `ROADMAP.md`, which is ` M` on disk. `evidence_valid` tests only existence (`_session_continuity.py:81`, `p.is_file()`), so the status is unaffected.

(A-V3 correction: the post-fetch `renderCurrentView()` call is `client-app.js:21820`, not 21819.)

## A-V4. Gap (2) producer failure blocks the roadmap push — CONFIRMED mechanically, but DISCLOSED and unobserved: not a staleness defect

- `push-dashboard.sh:13` `set -euo pipefail`; `:77` `bash scripts/refresh-dashboard-metrics.sh "$UNIVERSE_FILE"` (no `|| true`);
  `refresh-dashboard-metrics.sh:5` `set -euo pipefail` and 18 producers each `|| exit $?` (`:21-39`). In the payload heredoc, `_load_session_continuity()`
  raises on a bad report and `:1217-1219` raises on a progress schema mismatch. Any of these aborts the whole sync, roadmap included. CONFIRMED.
- This is deliberate fail-closed design: `refresh-dashboard-metrics.sh:18-20` ("Explicit exits remain fail-closed"), introduced in 53888e285
  ("Audit dashboard against Lean source and enforce fresh publication", 2026-09-22, `git log -- scripts/refresh-dashboard-metrics.sh`).
- Not silent: start-session pipes the push output to the terminal (`:1101` `| sed` ... `|| true`); end-session prints "(dashboard sync failed)"
  (`end-session.sh:1799`) and a Dashboard status line (`:1809-1813`); the loop emits `loop_deploy_fail` (`session-loop.sh:280-281`); deploy-dashboard.sh
  fails at `:51`/`:863`. On the page, the receipt prints the absolute synced_at (`roadmap.js:85` rmDate -> "YYYY-MM-DD HH:MM UTC", `:176`), which stays at the
  last successful sync — an accurate age, not a fresh-looking one.
- Observed? `grep -c "loop_deploy_fail\|dashboard sync failed" JOURNAL/activity.log` -> 0; `grep -rl "loop_deploy_fail\|loop_deploy_skip" JOURNAL/events` -> 0;
  journals s900-s929 mention one Phase E sync death (`JOURNAL/session-904m.md:837-844`, an emit.sh mktemp bug on the Mac, not a refresh producer).
  No recorded case of a refresh producer blocking a push.
- Note against any "roadmap-only sync" fix: a POST /api/sync that carries only `roadmap` is NOT safe — the handler unconditionally writes
  `current-state` with `sorry_db: body.sorry_db` (`routes.js:711-718`) and appends a zero row to `history` (`:764-772`). Decoupling would need its own route.
  Verdict for (2): speculative as a freshness gap; the page states the true age. No wiring change recommended.

## A-V5. Gap (4) content lag — CONFIRMED, but it is authoring, not publication, and the page discloses it

- `ROADMAP.md:109` `## Open items from session 917` (`grep -n '^## \|^### ' ROADMAP.md`). `git diff 71ce327de~1 50f5f1589 -- ROADMAP.md | grep '^[-+]' | grep -v AUTO-STATE`
  -> only the `---`/`+++` header lines: the s918 and s919 close-outs changed AUTO-STATE values only. CONFIRMED.
- No lifecycle step asks for ROADMAP.md open items: `grep -n -i roadmap docs/SESSION-PROTOCOL.md docs/SESSION-CONTINUITY.md .claude/skills/end/SKILL.md
  scripts/session-record.py` -> nothing; end-session.sh mentions ROADMAP.md only at `:922` (update-doc-state target list) and `:1637` (a file allow-list).
- The published copy equals the source (V0), so the sync is not stale. The age is stated twice on the page: the section heading itself says "session 917",
  and `rmUnnamed` (`roadmap.js:190-196`) renders a `<details>` whose visible summary is "Recorded decisions still open that this roadmap does not name · 7"
  (count reproduced by verifier C above, C3). It sits at the bottom of the page and is collapsed.
- Verdict for (4): a real content gap (the newest owner decisions, s918-s919, are absent from the hand-written text), not a staleness of a published value.
  Outside "keep the header stats up to date" unless the owner wants ROADMAP.md itself maintained each close-out.


## B2. Live value and fresh value — not stale now (15/15)

- `curl -sS https://physproof.thisness.us/api/roadmap` -> 200, `{schema_version:1, source:'sync', revision:'50f5f1589674...', uncommitted:true,
  synced_at:'2026-10-07T00:32:43.688Z'}`; `diff scratch/vr-live-ROADMAP.md ROADMAP.md` -> identical (checked 00:50:41Z).
- Importing `scripts/update-doc-state.py` (importlib, no process_file) and calling `RENDERERS[key]()` for each distinct marker in ROADMAP.md:
  `15 same 0 diff` (session 920, open 7, permanent 32, headline 650 = 559+21+70 (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive),
  total 863, 133 axioms, L2 45 · L3 19 · L4 68 · L5 1, trust 1.87, coverage 37.6%, 329, 78, 324 pass / 5 fail, 459, 332293, 469).
  `python3 scripts/update-doc-state.py --dry-run ROADMAP.md` -> "No AUTO-STATE markers needed updating." (mtime of ROADMAP.md unchanged, 18:28:21 local).
- Coverage-pct re-derived independently of its cached store: `python3 scripts/axiom-dependency-matrix.py --json > scratch/axiom-dependency-matrix.fresh.json`
  (stdout only; `.axiom-dependency-matrix.json` sha256 unchanged, `sha256sum -c` OK). Every key of `stats` equal; coverage 37.6 = 37.6, total_axioms 133 = 133.
  So the 00:19:07Z (18:19 local) matrix is still current despite not being regenerated by the push's refresh. Runtime 37.8 s.
- `find PhysProof -name '*.lean' -newer .proof-kind-summary.json` -> empty.
- UNCHECKED: proof-kind counts and benchmark pass/fail re-derived from source independently of their producers (only store equality checked).

## B3. Reachability — the gap was reached in session 919 (inferred from git + events; the KV history itself is not readable)

- s919 started 2026-10-06T21:49:03Z (`JOURNAL/events/919/*` earliest `session_start`), so start-session.sh:265 filled ROADMAP.md then.
- `git log -n4 -- ROADMAP.md`: 50f5f1589 (00:19:38Z s919 close), 71ce327de (s918 close). No commit touched ROADMAP.md during s919 before close,
  and no s919 commit before close staged a `JOURNAL/session-NNN.md` (`git show --stat f3b6e4ff3 | grep -c JOURNAL/session-` -> 0), so the
  pre-commit heal (doc-freshness-guard.sh:39) never fired; the only other fill is a manual `make doc-state` (not observed; UNCHECKED).
- 22:05:26Z commit 5ae63f88b added +217/-1 to `PhysProof/Geometry/FiberBundle/GaugeTransformation.lean` (+18 PhysProof.lean).
- 22:27:54Z event `milestone dashboard_live_frames`: "Published (deploy verified, 4 layers)" — a mid-session `make deploy` (f3b6e4ff3), whose
  refresh (deploy-dashboard.sh:51, push-dashboard.sh:77) re-measured the stores and whose push (:1191) shipped ROADMAP.md from disk.
- Tree LOC vs ROADMAP lean-loc marker (summing `git show c:f | wc -l` over `PhysProof/**/*.lean`):
    7b81e84b5 (pre-s919) tree 328466, marker 328466
    f3b6e4ff3 (the deploy) tree 328682, marker 328466   <- /roadmap said 328466 lines while the shipped source had 328682
    e844da3bc (sweep land) tree 332287 / 459 files, marker 328466; committed stratification 146 (the sweep's 146->133 was regenerated later)
    50f5f1589 (s919 close) tree 332293, marker 332293
  So at the 22:27Z publish the lean-loc marker was 216 lines behind the source the same deploy measured. Small, but a reached instance.
- The larger window (sweep landed 23:56Z, `milestone axiom-stratification` 00:12:33Z "146 -> 133 axioms") had no publish event before the
  00:19Z close in `JOURNAL/events/919` — had one run, /roadmap would have said 146 axioms / L2 54 while the header said 133 / L2 45.
- History scan (242 commits touching ROADMAP.md or the stores, committed-blob comparison): 6 commits where the committed ROADMAP `axioms`/`counts:total`
  marker disagrees with the committed store (00a45c2c5, 71c996c7c, b9c4699bb, 25af3fd54, 8eb8e555e, 2f7eb23e3). This shows the tree does hold
  marker/store disagreements; it does not by itself prove a publish in those windows.
- Mid-session deploys are the documented practice (memory `feedback_auto_deploy_on_smoke`: smoke passes -> commit+push+`make deploy`), and every proof
  landing changes at least lean-loc, usually open/done/axiom counts. So the reach condition is ordinary, not speculative.
- Start-session sub-case (mapper's second scenario): reachable only when the on-disk stores at :265 disagree with what the push's refresh at :1101 measures
  (stores left stale by a hand commit / another seat's commit). Today it was not reached (fill 00:28:21Z, refresh 00:31:27-00:32:12Z, push 00:32:43Z,
  15/15 equal). "For its whole duration" overstates it: it lasts until the next fill (journal commit / end / superend / `make doc-state`).
### C4. When the receipt could be wrong for decisions: the narrower case, and how often it has happened
- Mechanism: `session-record.py` writes each decision or followup as a new untracked `JOURNAL/continuity/<uuid>.json` (`add_record`, `_session_continuity.py:164-168`). If push-dashboard.sh or `make deploy` runs before the next commit, the published decision badges include that record under "from commit <HEAD>", and HEAD does not contain it.
- The lifecycle closes this window at its two automatic publish points. `make end` commits in Phase D (`end-session.sh:1687`) before the Phase E push (`end-session.sh:1744`), and `git_add_tracked` stages new JOURNAL/ files (`_session-lib.sh:108-111`). The start-session push (`start-session.sh:1101/1103`) runs before the new session has written any records. The window opens only for a mid-session `make deploy`, `make` push target (Makefile:300/881/896) or manual push-dashboard.sh run between recording and committing.
- History. `.session-continuity.json` is tracked, and its only writer is refresh-dashboard-metrics.sh:39, reached only from push-dashboard.sh:77 and deploy-dashboard.sh:51 (`grep -rn refresh-dashboard-metrics scripts .githooks Makefile`). So each committed version is the last refresh before that commit. I checked every committed version's record paths against `git ls-tree <its source_revision>`:
  - 89dc79c94 (s916): generated 23:28:37Z, 1 s after the "deployed and verified … continuity report" milestone, so very likely published. It held 2 followups (subjects heartbeat 679 and session-continuity) that were not in its source 631aefbb9; they were committed 18 s later. This was before /roadmap existed.
  - bd07d43d4 (s917): generated 02:10:13Z with 13 s917 decisions recorded 4 s earlier and not in 8bbb4b673. Whether it was published is unknown, and it predates /roadmap (page added in 1e0894b55 at 02:20:36Z).
  - 2591db350 (s917): generated 02:26:33Z with 1 'revised' followup on s917-regioncapacity-import-edge recorded in the same second, not in its source 1b4d3e334, and committed 34 s later. This is the only after-/roadmap case, and whether it was published is UNCHECKED (the commit message says "rebuild the continuity report", which suggests a manual rebuild).
  - 71ce327de (s918 close-out commit) holds the 02:50:08Z s918 start-push version, with 0 uncommitted records. So no refresh, and therefore no publish, ran during s918's working hours.
  - 50f5f1589 (s919 close-out commit) holds the 22:24:34Z deploy version, with 0 uncommitted records. All s919 records (22:51Z to 00:13Z) came after it, so no publish ran while they were uncommitted.
- Uncommitted events are present in 8 of 10 samples (for example 27 in 50f5f1589's version). Phase E's own pipeline events are written after the Phase D commit. A flag that included JOURNAL/events, as the mapper proposes, would therefore be on for almost every publish and would say nothing about decision statuses.
- This is a provenance-label issue, not staleness. When it happens, the published statuses are newer than the commit the label names, not older. The `generated_at` time stays accurate, since the producer stamps it on every rebuild and the Worker stores it unchanged.


## B4. VERDICT: REAL (structural, reached in s919 at small magnitude); NOT stale now

Refutation attempts that failed:
- No publish path the mapper missed re-fills the markers: every path that ships ROADMAP.md goes through push-dashboard.sh `_load_roadmap` (:1191),
  and the full caller list (start-session.sh:1101/1103, end-session.sh:1744, superend-session.sh:906, start-parallel-session.sh:275,
  deploy-dashboard.sh:863, push.sh:69 `dashboard`) shows doc-state filling only in the lifecycle steps listed in B1.
- The client and the Worker do not fill at read time (B1).

Corrections to the mapper:
- session-loop.sh loop_publish is NOT a practical gap: end-session.sh --warm (session-loop.sh:714, Phase B fill at end-session.sh:927) runs immediately before it.
- start-session sub-case lasts until the next fill, not "the whole duration", and needs stale on-disk stores at :265.
- lean-files / lean-loc are computed from source, but only when update-doc-state runs, so they go stale in the same window (the reached s919 instance was lean-loc).
- Besides end-session.sh:410, `make axiom-matrix` (Makefile:1221) also writes the coverage store; `--summary` callers do not.

Precise gap: `push-dashboard.sh` regenerates the marker stores (refresh at :77) and ships the header payload from them, but ships ROADMAP.md as last filled
by start-session.sh:265 / end-session.sh:927 / superend-session.sh:639 / a journal-staging commit / manual `make doc-state`. Any change to source
(.lean lines/files, sorry/proof-kind, axioms, benchmarks, session number) after the last fill, published by `make deploy` or a standalone push before the next fill,
puts /roadmap behind the header. Separately, coverage-pct's store `.axiom-dependency-matrix.json` is not regenerated by any publish path, so even a fill would
copy a stale coverage when axioms/experiments changed since the last `make end`. deploy-dashboard's esbuild bundle (esbuild.config.mjs:58,71) also bakes
ROADMAP.md before :863, the fallback copy served only until the first sync.

Smallest wiring fix that closes every publish path (one file, two lines): append to `scripts/refresh-dashboard-metrics.sh`
  after :30 (axiom-stratification.py):   `python3 scripts/axiom-dependency-matrix.py >/dev/null || exit $?`
  after :39 (last producer):             `python3 scripts/update-doc-state.py ROADMAP.md || exit $?`
Every publish runs this helper (push-dashboard.sh:77 on every push; deploy-dashboard.sh:51 before the code build, so the bundled fallback copy is filled too), and
the fill then reads stores the same run just wrote. Cost: about 38 s per push for the matrix (measured), 0.08 s for the fill. A bare `update-doc-state.py` instead of
`ROADMAP.md` would also cover the README/CLAUDE.md/docs copies push-dashboard ships as doc-* keys, at the price of rewriting those tracked files on every push.
Not applied (read-only task).
### C5. VERDICT (verifier C): real = false as a staleness gap; there is an optional labelling hardening
- Refuted parts. (1) The receipt is not stale. Live equals on disk (`.session-continuity.json` generated_at 2026-10-07T00:32:12.908484Z, 135 events), and the source revision equals HEAD. (2) No publish path skips the rebuild (C1). (3) The mapper's evidence, the untracked JOURNAL/events/919 and 920 files, cannot affect anything this receipt describes: rebuilt from HEAD alone, the 34 decision statuses are identical to live (C3).
- What remains true but narrower. A decision or followup record written mid-session is published under "from commit X" even though commit X lacks it, if a mid-session `make deploy` or push runs before the next commit. That is reachable, but the lifecycle's automatic publishes avoid it (C4). It has not been observed in a confirmed publish since /roadmap launched. It mislabels provenance for seconds to minutes until the commit; it does not make the shown number out of date.
- Optional hardening (smallest change; it covers every publish path because they all reach `build_report` via refresh-dashboard-metrics.sh:39). In `_session_continuity.py` build_report (:327-331), add `uncommitted_records` from `git -C root status --porcelain --untracked-files=all -- JOURNAL/continuity`: true if the output is non-empty, false if empty, null if git fails. Scope it to JOURNAL/continuity only, not JOURNAL/events: events never feed decision statuses and are uncommitted in 8 of 10 samples. In roadmap.js:178, append `', with records not yet committed at generation time'` when `c.uncommitted_records===true`, matching the roadmap-text wording at :175. The Worker needs no change: `supportedContinuity` (routes.js:150-157) has no top-level key whitelist and routes.js:746 stores the body whole. Add one case to tests/test-session-continuity.py with an untracked record in a temp git repo.
- Side observation, not this stat, UNCHECKED in practice: `dashboard/src/html/session-continuity.js:214` links non-Lean evidence paths to `git.sr.ht/…/tree/<source_revision>/item/<path>`. Evidence under an untracked directory (for example META/s920-header-freshness/ today) would get a link that 404s at that revision. The same flag could annotate those links.
(A-V4 correction: `const state = {...}` is `routes.js:710-717`.)

## A-VERDICT — real = TRUE (narrowed): two of the four sub-gaps survive; (2) is refuted as a freshness gap, (4) is reclassified

Live now: NOT stale (V0: live == disk byte-for-byte, synced 00:32:43Z after the 00:28:21Z write, revision = HEAD = sourcehut main by ls-remote).

Surviving gaps, restated precisely:
- (1) Cross-seat overwrite. Every publish path funnels through push-dashboard.sh — start-session.sh:1101/1103, end-session.sh:1744,
  superend-session.sh:906, deploy-dashboard.sh:863 (which session-loop.sh:275-276 calls), Makefile:300, :881, :896 — and none of them measures
  whether the publishing tree is BEHIND another seat's published main; the Worker overwrites KV "roadmap" unconditionally (routes.js:747-749) and
  stamps a fresh synced_at. A seat at or after 1e0894b55 that has not pulled the other seat's commits therefore replaces a newer roadmap with an
  older one that reads "Synced <just now>"; the receipt's revision (last commit touching ROADMAP.md, push-dashboard.sh:1205) does not name the tree.
  Trees older than 1e0894b55 (including the two credentialed stale worktrees here) cannot do it, since they send no `roadmap` key (routes.js:747).
  session-loop's push-then-deploy check (session-loop.sh:270-273) does not cover it on this seat, because origin is Forgejo and the Mac pushes only to sourcehut.
- (3) Open tab. /roadmap fetches once (roadmap.js:272, :287). The 30 s header poll sees each new sync (client-app.js:21572) and re-runs
  renderCurrentView() -> renderRoadmap()+initRoadmapView() (client-app.js:21820, :21386-21388), which re-paints the PAGE-LOAD copy. After any sync the
  header shows the new sync time (client-app.js:8264) while the roadmap body and its receipt stay old until Refresh or reload.

Refuted / reclassified:
- (2) A failing producer does block the roadmap push (push-dashboard.sh:13, :77; refresh-dashboard-metrics.sh:5, :21-39), by design (fail-closed since
  53888e285). The receipt then shows the true, older synced_at, and every caller prints or emits the failure. No recorded instance. Not a freshness defect.
- (4) ROADMAP.md's hand-written open items stop at s917 (ROADMAP.md:109; s918/s919 changed only AUTO-STATE). That is authoring, not publication; the
  heading and the `rmUnnamed` summary ("... does not name · 7") state it on the page.

Smallest wiring fix:
- For (1), one guard inside push-dashboard.sh covers every path above. Before the payload is built: for each reachable remote (sourcehut; origin when
  reachable), `R=$(git ls-remote <remote> refs/heads/main | cut -f1)`; if `git cat-file -e "$R^{commit}"` fails, or `git merge-base --is-ancestor "$R" HEAD`
  fails, this tree is behind or diverged. Then leave `roadmap` (and `session_continuity`, the same overwrite at routes.js:746) out of the payload with a
  WARNING, so the Worker keeps its newer copy; under REQUIRE_DASHBOARD_SYNC=1 (make deploy) exit non-zero unless ALLOW_BEHIND_REMOTE=1. If ls-remote fails
  (offline), warn "behind-check unmeasured" and send. Being ahead passes. Also send `head` = `git rev-parse HEAD` with the roadmap (add it to
  ROADMAP_INPUT_KEYS routes.js:72, store it at :747-749, print it in the receipt at roadmap.js:176) so the page names the tree that published it.
  A Worker-side "reject older write" by commit date, as the mapper proposed, cannot order diverged histories; the ancestry test needs git, so it belongs on the seat.
- For (3), in roadmap.js: when rmLoad succeeds, record `PP_ROADMAP.loadedSync = appData.lastSync` (null-guarded). Change initRoadmapView to
  `return rmLoad(!!(appData && appData.lastSync && PP_ROADMAP.loadedSync && appData.lastSync !== PP_ROADMAP.loadedSync));`. Because fetchData already
  calls initRoadmapView on every sync change, an open /roadmap refetches once per new sync, and SPA re-entry after a sync refetches too. The old copy stays
  on screen while loading (renderRoadmap blanks only when there is no copy, roadmap.js:203-206). progress.js:322-324/:343 needs the same change.
- (2): no change. (4): optional owner call — a warning in `scripts/session-record.py check` (already required before close-out) when an open decision
  recorded in session N is not named in ROADMAP.md.


### B6. Two-seat last-writer-wins — structurally possible, NOT observed in recent history
- routes.js:746 puts KV "session-continuity" unconditionally; no comparison of generated_at, source_revision or record-id set with the stored copy. A seat whose tree lacks the other seat's records would replace the live report with a smaller one, regressing badges.
- Observed: every git_hash in the last 40 /api/history rows (2026-09-25..2026-10-07) is an ancestor of local HEAD (`git merge-base --is-ancestor <h> HEAD` -> 0 for all 28 distinct hashes). That rules out a publish from an unmerged foreign commit in that window; it cannot rule out a seat publishing a merged revision with fewer uncommitted records (history rows carry no seat id). Classified: possible, unobserved.

### B7. Side finding: one of the 17 'open' badges is itself about this stat, and its premise is false
- ROADMAP.md:205-210 item 13 / decision `s917-push-dashboard-continuity-rebuild` (recorded 2026-10-06T02:10:09Z) says push-dashboard.sh "sends the tracked .session-continuity.json without rebuilding it" because the live report "generated 2026-10-06T01:40Z lacks the two follow-ups recorded at 19:44-19:45 MDT".
- But the rebuild was already wired: `git blame -L 39,39 scripts/refresh-dashboard-metrics.sh` -> 3a630b6bc (2026-10-04T17:15:35-06:00); `git show 351245c01:scripts/refresh-dashboard-metrics.sh | grep -c build-session-continuity` = 1 and `git show 351245c01:scripts/push-dashboard.sh | grep -c refresh-dashboard-metrics.sh` = 1 (351245c01 is the revision of the 2026-10-06T01:41:01Z sync). 19:44-19:45 MDT = 01:44-01:45Z, i.e. AFTER the 01:40Z build — the follow-ups were missing because they were written after the push (the B5 lag), and the next sync (02:31:24Z, 2591db350) would have included them.
- The decision's own "observation needed" (a sync after a new record whose live report contains it) now exists: record e03dc47a (recorded 2026-10-07T00:13:02Z) is in the live report generated 00:32:12Z (B1). No follow-up record targets this decision (live followups with subject.id == it: []). So that badge is faithful to the records, but the records lag the evidence; an authored follow-up (answered: premise false, push rebuilds since 3a630b6bc; real cause = between-push lag) would correct it. Not done here (read-only).
(A-VERDICT correction: the "no copy -> empty" branch of renderRoadmap is `roadmap.js:205-208`, not 203-206. Verifier A done 2026-10-07T00:57Z.)


### B8. Header note
- The header's Roadmap entry carries no number: client-app.js:8322-8326 renders `renderRoadmapSummary()`, which is the static link roadmap.js:229-231 ("Roadmap · open items and their decisions"). Nothing in the header roadmap slot can be stale; the stat under test lives only on /roadmap.

### VERDICT (verifier B): real = TRUE, but the gap is restated
- Mapper CONFIRMED on: every cited file:line; live value (22 named ids: open 17 / resolved 2 / revised 2 / answered 1); stale_now = no; no publish path ships the store without rebuilding it (B2); 'unverified' renders as 'status unknown' (B4).
- Mapper MISSED the larger gap (B3): the browser never refetches /api/roadmap or /api/session-continuity after the first visit — rmLoad(false) short-circuits on phase != 'idle' (roadmap.js:272), and the poll's sync re-render calls initRoadmapView -> rmLoad(false) (client-app.js:21386-21388, 21820). An open tab is frozen at first-visit data across any number of pushes until Refresh/reload.
- Server-side part is real but bounded (B5): records written between pushes are not live until the next push (median 21.2 min, max 588 min over all 69 records, from /api/history). Two-seat regression possible, unobserved (B6).
- Mapper's fix correction: a "narrow continuity-only sync" must NOT go through /api/sync — that handler writes KV current-state from body.sorry_db unconditionally (routes.js:710-718) and appends a history row from body.sorry_db.stats (routes.js:764-772), so a body with only session_continuity would blank the header state and log a 0/0 history point. It needs its own route or the full push.
- Smallest fix covering every publish path:
  1. roadmap.js: store the `appData.lastSync` value the data was loaded under; in initRoadmapView, when phase != 'idle', no request is in flight and `appData.lastSync` has changed, call a soft reload (like rmLoad(true) but without `PP_ROADMAP.continuity=null` on failure, roadmap.js:279-280). Every KV write of "roadmap"/"session-continuity" happens in the same /api/sync call that writes "last-sync" (routes.js:745-749, :762), and every publish path reaches KV only through that call (B2), so this covers all of them.
  2. session-record.py `add` branch (session-record.py:19-20), not `archive-event`: after the record is written, start a detached, debounced, single-flight `SKIP_BUILD=1 bash scripts/push-dashboard.sh` (= `make sync`), never fatal, re-run once if another record arrives during the push. This uses the existing validated path, turns over last-sync so (1) picks it up, and needs no Worker change. Cost: one full refresh-dashboard-metrics.sh per batch, which rewrites tracked stores mid-session; how long that takes is UNCHECKED (not run, because it rewrites stores in place).
  3. roadmap.js:159: add `unverified` to RM_LABELS with its own badge class, so the badge stops showing the false "Decision records are not available" tooltip (roadmap.js:167).
  4. Optional, for B6 only: in the /api/sync handler, before routes.js:746, keep the stored report if the incoming one does not contain all of its record ids (records are append-only by design). Whether any legitimate flow removes records is UNCHECKED.
- Separate data item (B7): open decision s917-push-dashboard-continuity-rebuild rests on a false premise, and the evidence it asked for now exists. An authored follow-up would correct its badge.
