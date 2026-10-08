
## VERIFY — "/progress 'Tracked landmarks' (Remaining assumptions)" (adversarial verifier, s920)

V1 (citations). Checked by reading the files:
- scripts/build-progress-observatory.py:417 `annotation_status="available" if reviewed_hash==source_hash else "stale"` — whole-tree
  fingerprint (source_fingerprint :157-158 hashes every PhysProof/**/*.lean + PhysProof.lean) of `reviewed_revision` vs working tree. CONFIRMED.
- :435 census freshness = `census.lean_max_mtime >= max(mtime of every .lean)`. CONFIRMED.
- :482-493 landmarks loop; :485 `categories=... if annotation_status=="available" else {}`; :488 category forced to "unclassified"
  when annotation not available (even sorryAx / native_decide lose their automatic open_proof / compiler_trust class). CONFIRMED.
- :570 `annotation_panel_status=census_status if annotation_status=="available" else annotation_status`; :573 landmarks panel uses it. CONFIRMED.
- dashboard/src/html/progress.js:194-205 poLandmarks; :198-199 groups by a.category, unknown categories -> unclassified; :246-255 poJump
  tile = items.length + poStatus(panel.status). CONFIRMED.
- The producer writes only its --output path (main() :592-601; git calls are rev-parse/archive/show/status/log, read-only).
# verify-progress — adversarial check of the "/progress evidence receipts" staleness claim (s920)

Verifier: Opus 5.5 subagent, 2026-10-06 (local) / 2026-10-07Z. Read-only; no producer run in place.

## F1. Cited producer lines check out (line numbers exact)
- `scripts/build-progress-observatory.py:364` `def publication_evidence`; `:374` `def replay_evidence`; `:545` globs `META/*/publication-receipt.json`; `:553` `dirty=not clean_source or bool(git(root,"status","--porcelain","--untracked-files=no").strip())`; `:557` reads `.envcheck-result`; `:559-564` reads `.last-build-output.exit` (mtime as recorded_at). (`grep -n` output, this session.)
- Client: `dashboard/src/html/progress.js:177-183` `poEvidence` reads `data.evidence.{source,build,replay,publication}.status/.revision/.recorded_at/.detail/.reference`. Confirmed.
- SCOPE CORRECTION: these receipts are NOT a header stat. The header Progress line is `renderProgressSummary` (`progress.js:257-267`, mounted at `client-app.js:8326`) and reads only `dividends` (+ `PP_PROGRESS.error`). `poEvidence` is rendered only inside the /progress page body (`progress.js:285`). They are one click from the header, not in it.

---
# VERIFY — "/progress 'Tracked targets' (Frontier) + movement" (adversarial verifier, s920)

V1 — Scope: NOT a header stat. 'Tracked targets' is a /progress-page jump tile: PP_PROGRESS_SECTIONS entry
`['frontier','Frontier','Tracked targets']` (dashboard/src/html/progress.js:122), rendered by poJump (progress.js:246-256:
number = p.items.length, note = poStatus(p.status)). The header Progress summary (renderProgressSummary, progress.js:257-266,
inserted at client-app.js:8326) reads ONLY the dividends panel. Frontier/movement never reach the header.

V2 — Cited lines checked. poFrontier = progress.js:216-228 (OK). Producer frontier loop = build-progress-observatory.py:508-534
(mapper "~504-530", OK); movement aggregate = :584-588 (mapper "after :578", OK). Regen chain push-dashboard.sh:77 →
refresh-dashboard-metrics.sh:38 confirmed by reading both files. push-dashboard.sh:1216-1219 reads the store, :1248 ships it
as `progress`; routes.js:745 writes KV `progress-observatory`. `grep -rn api/sync scripts .githooks` → only push-dashboard.sh
POSTs /api/sync (:1296). No publish path ships `progress` without first running the producer.

## Verdict: /progress 'Shared results' (Reuse) — real = FALSE (not a staleness gap; not a header stat)

Verifier: adversarial-verify agent, s920, 2026-10-07T00:44Z. Read-only; no producers run.

### Cited lines, re-checked
- progress.js:212-215 `poReuse` — confirmed: card badge is `poBadge(item.status||p.status)`, count is `item.consumer_count`, domains from `item.domains`.
- build-progress-observatory.py:303-323 `load_compiler` — confirmed: `.lake/build/lib/lean/<rel>.ilean`; `compiler_source_current` (:282-300) requires ilean mtime >= source mtime (or shared-cache owner byte-match); failure -> `stale_modules` -> status `partial`.
- :331-339 `reuse_item` — each item's `status` is `compiler_status` (or `unavailable` if the name no longer resolves). So compiler staleness IS surfaced per card.
- :574 — confirmed: panel status = `compiler_status if annotation_status=="available" else annotation_status`.
- :411-418 — `annotation_status` is `stale` whenever the Lean fingerprint at `data/progress-evidence.json` `reviewed_revision` differs from the working tree.

### Publish paths (did the mapper miss one?)
- push-dashboard.sh:13 `set -euo pipefail`; :77 `bash scripts/refresh-dashboard-metrics.sh` -> refresh-dashboard-metrics.sh:38 `build-progress-observatory.py --output .progress-observatory.json || exit $?`. A failed regen aborts the push before POST.
- deploy-dashboard.sh:51 runs the refresh, and :863 runs push-dashboard.sh. start-session.sh:1101/1103 and end-session.sh:1744 both call push-dashboard.sh. The only KV writer of `progress-observatory` is the /api/sync body.progress (routes.js:745). Every publish path regenerates the store. Nothing was missed.
- Client: progress.js:330 fetches with `cache:'no-store'`; routes.js:227-234 serves KV as-is.

### Live vs local
- Local `.progress-observatory.json`: generated_at 2026-10-07T00:32:12.759437Z, source_revision 50f5f1589 (HEAD). Reuse panel `stale`. Items 6/5/1/3/4, all `available`. Coverage 460 measured, 0 missing/stale/malformed. annotation_status `stale` @ f9793841f. census `available`.
- Live `curl https://physproof.thisness.us/api/progress` returns the same generated_at, revision, items, statuses and coverage. No staleness exists now.

### Why the mapper's gap does not hold
1. **Not a header stat.** The header's Progress line is `renderProgressSummary` (progress.js:257-266, mounted at client-app.js:8326). It reads only the `dividends` panel (status `available`). The reuse panel never reaches the header.
2. **The "stale" label is accurate for the number it qualifies.** The 'Shared results' figure is the jump card `poJump` (progress.js:246-248). Its value is `p.items.length` = 5, which is the count of `reuse_candidates` in `data/progress-evidence.json`: a hand-curated selection last reviewed at f9793841f (s914, 2026-10-04 12:59 -0600), 63 commits before HEAD. Its note is `poStatus(p.status)` = "Stale evidence". The panel takes its status from the annotation because the selection is annotation-derived. The four other annotation-driven panels (landmarks, scope_gains, frontier, dead_ends) are labelled `stale` the same way.
3. **The fresh compiler counts already carry their own correct badge.** Each card shows "Available" from `item.status = compiler_status`. If .ilean inputs went stale, each card would show "Partial evidence" (:321, :331-339), so compiler staleness cannot hide behind the panel label. `stale` and `partial` are both the warn class (progress.js:136).
4. The mapper's fix (report `compiler_status` at panel level) would turn the panel badge and the 5-count note "Available". That would hide the fact that the candidate list has not been re-reviewed against the current source. It removes a true signal; it does not fix a stale one.

### Residual (presentational, not freshness)
The panel badge says "Stale evidence" while each card says "Available". A reader may not see that the two badges cover different inputs (curation vs compiler measurement). This is a wording choice. The data is regenerated on every publish path and is current live. No wiring fix is needed. Optional wording change: a panel sublabel such as "candidate selection reviewed at <rev>; consumer counts measured at <source_revision>". The `stale` status should stay.

UNCHECKED: the exact ilean mtimes per module (I relied on the producer's own coverage output of 0 stale), and the Mac seat's publish history.

## VERIFY — "Progress header stale suffix" (adversarial verifier, s920)

Verdict: REAL (semantic staleness, reachable now). The mapper's diagnosis needs narrowing, and its fix wording would mislabel the comparison.

Checked claims:
- Client cites are off by one. `dashboard/src/html/progress.js:264` = ' · refresh failed'; `:265` = suffix only when the *dividends* panel status is stale|partial (`poPanel(data,'dividends')` at :259). The header is inserted at `client-app.js:8326` and re-rendered at `progress.js:303`.
- Producer `scripts/build-progress-observatory.py:572`: dividends = "available" iff every comparison is available, "partial" if any fails, "unavailable" if none. **It never emits "stale"**, so the `p.status==='stale'` branch at progress.js:265 is dead for every real payload. 'partial' can be reached only if a pinned historical snapshot or review pin fails (:457-478). Each comparison is pinned (`historical_census_review`), so it stays "available" forever.
- Regeneration claim CONFIRMED and fail-closed. The only KV writer is `routes.js:745` (POST /api/sync). Its only payload builder is `push-dashboard.sh:1216-1248`, which runs `refresh-dashboard-metrics.sh` unconditionally at :77, and that runs the producer at :38. Both scripts use `set -euo pipefail` (push :13, refresh :5). No missed path ships an unregenerated store. `.githooks/post-commit` publishes only nature/heartbeats. The mechanical chain is current. The gap is in which signal the summary reads, not in data age.
- Live (curl GET /api/progress → 200, 48628 B; generated_at 2026-10-07T00:32:12Z; source_revision 50f5f1589 = HEAD): dividends available(1, stone-914, s914, 261de203b→3af4a3c40); landmarks/scope_gains/reuse/frontier/dead_ends all "stale"; methodology.annotation_status "stale", annotation_revision f9793841f (s914, 2026-10-04 12:59); census_status available (source-mtime).
- Rendered with the real client code (node vm, scratchpad render-summary.mjs on the live payload):
  LIVE  → "Progress· Latest reviewed: Session 914 · Stone correspondence · 1 assumption retired · 2 declarations made kernel-pure"
  mutant with annotation and all panels set "available" → the SAME string, byte for byte. The summary cannot tell a fresh review from a stale one.
  mutant with dividends="partial" → the suffix fires (so 'partial' works; 'stale' is unreachable).
- The lag is real: `git rev-list --count f9793841f..HEAD` = 63; `git diff --stat 3af4a3c40 HEAD -- PhysProof PhysProof.lean` = 71 files +21758/−2294. `git grep` axiom-declaration lines: 228 at 3af4a3c40 vs 218 at HEAD. s918 (71ce327de, Nelson axiom retired) and s919 (50f5f1589, "10 axioms proved") are newer than the "latest reviewed" s914 record, and the header gives no sign of this.
- Mapper side-error (progress.md F5): `data/progress-evidence.json` was last committed in 5d489f720 (s915), not 71ce327de. 71ce327de touched only `.progress-observatory.json` (`git log --all -- data/progress-evidence.json` lists one commit).

Precise gap: the header Progress line shows the newest *hand-reviewed* comparison. Its only freshness input, dividends.status, measures whether the pinned historical pair can be recomputed; it does not measure how far the review lags the source. The payload already carries that signal in `methodology.annotation_status` ("stale" = the Lean whole-tree fingerprint at reviewed_revision differs from the publishing tree, producer :413-417). The client never reads it. So after any Lean commit the header reads as the current progress statement, while 63 commits / 3 sessions of axiom retirements remain unreviewed. The other five panels' stale status is a red herring for the header: they are functions of annotation_status/census_status (:570-576) and do not feed the header numbers. The dividends numbers themselves are correct.

Critique of the mapper's fix:
- Firing on "any panel stale/partial" duplicates annotation_status and adds census_status noise; census does not affect the historical dividends.
- `review_lag_commits` does not exist in the producer.
- Appending " · stale evidence" would mislabel a valid pinned comparison as stale.

Smallest fix (one client line; every publish path recomputes annotation_status through push-dashboard.sh:77 → refresh :38, so it covers all paths after one `make deploy` of the client):
  progress.js, after :265 —
    else if(data && data.methodology && data.methodology.annotation_status==='stale') text+=' · source changed since this review';
    else if(data && data.methodology && data.methodology.annotation_status==='unavailable') text+=' · review status unknown';
  Also add tests/progress-rendering.js cases: annotation "stale" → suffix present; "available" → absent.
  Optional enrichment: the producer emits `methodology.review_lag_commits = git rev-list --count <reviewed_revision>..HEAD` so the suffix can give the count.
Limits: this discloses the lag; it does not make the line "up to date". That needs a reviewed comparison per session (open decision s917-progress-evidence-review, JOURNAL/continuity/7a14831a-….json, status open). The window between a plain commit and the next publish is the separate publish-path gap (post-commit hook). It is not closed here.
UNCHECKED: browser rendering of the header (verified only via node vm); whether the derived unreviewed retirement counts in progress.md F5 are exact (I checked only the 228→218 axiom-declaration grep, a net count).

---
## VERIFY — "/progress 'Reviewed scope gains' (Mathematical scope)" (adversarial verifier, s920)

Verdict: REAL. The mapper's framing and fix premise need correcting, though (see below). Every check below is read-only. The probe scripts are
scratch/scope_check.py and scratch/closure_check.py, run with `python3 -I`, and they import the producer's own functions.

Cited lines checked:
- progress.js:206-211 poScope: CONFIRMED. It renders item.status / before / after / source / before_source / supporting_sources.
- build-progress-observatory.py:496-502: CONFIRMED. `row["status"]=("stale" if annotation_status=="stale" else "verified" if
  annotation_status=="available" and name in inv and closure(...)==set() else "unknown")`. The panel status comes from :570/:573
  (`annotation_panel_status=census_status if annotation_status=="available" else annotation_status`).
- :416-417 is a whole-tree fingerprint (`source_fingerprint(source_files(root,annotation["reviewed_revision"]))` compared with the working
  tree). CONFIRMED.
- Regeneration: push-dashboard.sh:77 → refresh-dashboard-metrics.sh:38, and deploy-dashboard.sh:51 → the same helper. CONFIRMED. No missed
  publish path matters here, because every path regenerates the store and the regeneration cannot help. The cause is the input
  `data/progress-evidence.json` `reviewed_revision`=f9793841f. `grep -rn progress-evidence scripts/*.sh scripts/*.py Makefile .githooks/`
  finds no writer besides the producer, which only reads it. `git log --follow -- data/progress-evidence.json` shows one commit, 5d489f720
  (s915). Correction to progress.md F5: 71ce327de does not touch this file.
- `git rev-list --count f9793841f..HEAD` = 63 commits. CONFIRMED. 17 of them touch PhysProof/ or PhysProof.lean. Between f9793841f and the
  file's introduction (5d489f720) no Lean files changed (`git diff --stat` is empty), so the panel was "verified" when it was introduced.
  It went stale at the latest when the Mac-seat merge 998a1ea5b landed (2026-10-05 10:04). The gap is reached in practice within about a day.

Live value: `curl https://physproof.thisness.us/api/progress` → 200, 48628 B (scratch/verify-live-progress.json). generated_at is
2026-10-07T00:32:12Z and source_revision is 50f5f1589 (HEAD). scope_gains panel = "stale", and all 5 items are "stale".
annotation_status=stale, census_status=available. The local `.progress-observatory.json` and scratch/progress-observatory.fresh.json
match it: 5 items, all stale. CONFIRMED.

Refutation attempt: is the "stale" justified? Mostly no.
- scope_check.py compares the producer's own `inventory()` rows at reviewed_revision with the working tree. For all 15 referenced
  declarations (5 sources + 8 supporting + 2 before_source), every field except `line` is identical, including `signature_hash`. That hash
  covers the statement text, the string literals and the enclosing variable/include/open context (scan_source :125-133). Under the current
  census, which is mtime-bound (census_status available), `closure()` is the empty set for all 15. So a per-entry check would rate all 5
  "verified" today.
- The declaring files of 3/5 entries are byte-identical to f9793841f: rich-witness-grade, plaquette-to-rectangles and
  calculus-identification. The 2 Stone entries live in a file that changed (StonesTheorem.lean: source line 3199→4272), but their
  statements did not change.
- Counterpoint, and the reason the whole-tree test is not plain negligence: a statement's meaning also depends on the definitions it
  mentions. Those can change while signature_hash stays the same. closure_check.py checks a sound-but-coarse alternative, the per-entry
  import-closure file fingerprint. Only 1/5 would recover with it (plaquette, 0 changed files in a 10-file closure). The others have 11/32,
  11/32, 4/50 and 2/10 changed closure files. So the honest fix sits between the two: pin the entry's signatures plus the signatures of the
  PhysProof constants those signatures name.

Corrected gap: this is not a regeneration gap. Every publish path rebuilds the store, and live equals a fresh derivation. The defect is
granularity. The freshness test binds the whole hand-authored annotation to one whole-tree hash, and no lifecycle step ever updates that
hash. After any Lean edit anywhere, the panel therefore shows "stale" indefinitely, including for entries whose statements and trust
closure are provably unchanged. The panel can only be "up to date" in the short window before the next Lean commit after a hand re-review.
Scope note: this is a /progress page panel plus a jump tile (progress.js:246-255 renders "5 · Reviewed scope gains · Stale evidence"). It
is NOT in the header status line, because renderProgressSummary (progress.js:257-266) reads only the `dividends` panel.

Mapper's fix premise is wrong: "same as landmarks". Landmarks have no per-entry pins. Their fields are assumption_categories, declaration,
id, label, limits, session and summary, and they are gated by the same whole-tree annotation_status (:485, :491, :573).

Smallest fix. It is producer-only and reaches every publish path automatically, because every publisher runs build-progress-observatory.py
through refresh-dashboard-metrics.sh:38:
1. In build(), keep the reviewed-revision blobs already loaded at :416 and add `rev_inv=inventory(those_blobs)`.
2. For each scope_gains entry, take refs = source + supporting_sources. Optionally add, one hop deep, every PhysProof constant whose name
   occurs in those refs' signature text. Then set the status:
   - "stale" if any ref is missing, ambiguous, or has `inv[n]["signature_hash"] != rev_inv[n]["signature_hash"]`;
   - otherwise "verified" if `closure(source)==set()`;
   - otherwise "unknown".
   The panel status is then census_status when no item is stale, "partial" when some are, and "stale" when all are.
3. Apply the same per-entry rule to landmarks (category validity), frontier and dead_ends. They share the :570 gate.
4. Tests: tests/test-progress-observatory.py:202-221 still passes, because its fixture changes the declaration's own context
   (`variable (h : True)` / `include h`), which changes signature_hash. Add the converse test: an unrelated .lean file changes → the item
   stays "verified".
5. Optional lifecycle followup: have end-session.sh list the entries whose status flipped to "stale", so the hand review
   (open decision s917-progress-evidence-review) targets only those entries.
Limit: a one-hop signature pin still misses changes deeper in the definition chain. State this in the panel's `limits`.
UNCHECKED: whether one-hop name extraction from the signature text resolves overloaded or short names reliably; browser rendering of the tile.
# s920 header freshness — ADVERSARIAL VERIFY: Progress status line

Verifier: subagent (read-only). HEAD 50f5f1589674f48ff9809d2718bbdab00e9d2a68. Checked 2026-10-07 ~00:45Z.
Scratch for this verify: /tmp/claude-1000/-home-mischa-projects-PhysProof/99384627-9750-4d95-b9a3-7484c88be43d/scratchpad/vp/
(cmp_verify.py, live-progress.json, census-3af4.json, index.html).

## V1 — Cited client lines: CONFIRMED
- progress.js:257 `function renderProgressSummary`; :262 text "Latest reviewed: <label> · N assumption(s) retired · M declaration(s)
  made kernel-pure"; :263-264 suffix only on PP_PROGRESS.error or `p.status` (dividends panel) stale|partial.
- progress.js:322 poLoad, :324 fetch-once guard `if(!force && PP_PROGRESS.phase!=='idle')`; :343 initProgressView → poLoad(false);
  only :312 (Refresh button) calls poLoad(true).
- client-app.js:8326 inserts `#progress-summary`, :8333 initProgressView(); also :21385.
- Deployed client carries the same renderer: `curl https://physproof.thisness.us/` (200, 2203401 B) contains
  "Latest reviewed: '+poText(latest.label||latest.id||'comparison')+' · '+latest.retired_axioms.lengt...".

## V2 — Cited server/store/producer lines: CONFIRMED
- routes.js:227-235 GET /api/progress returns KV `progress-observatory` verbatim (503 if unsupported); routes.js:745 the only KV write.
- push-dashboard.sh:1216-1219 reads .progress-observatory.json, :1248 `'progress': progress_report`; :1296 the POST to /api/sync.
- `grep -rn "api/sync" scripts Makefile .githooks` → the only POSTer is push-dashboard.sh:1296 (deploy-dashboard.sh:534 is a comment).
  No `wrangler kv` writes in scripts/ or Makefile. So no publish path can bypass the producer.
- push-dashboard.sh:77 → refresh-dashboard-metrics.sh unconditionally; refresh-dashboard-metrics.sh:38 runs
  build-progress-observatory.py --output .progress-observatory.json.
- Callers all CONFIRMED at the cited lines: end-session.sh:1744 (after commit :1687), superend-session.sh:906/916,
  deploy-dashboard.sh:51/:863, session-loop.sh:276 (skipped when unpushed :271-274), start-session.sh:1101/1103,
  start-parallel-session.sh:275, Makefile:300/881/896.
- .githooks/post-commit: only sync-nature.sh / sync-heartbeats.sh (core.hooksPath=.githooks). Does not publish progress. CONFIRMED.
- Producer: build-progress-observatory.py:457 comparisons loop is the ONLY source of dividends items; :572 dividends status =
  "available" iff every comparison item is available (a pinned historical pair stays available forever); :417 annotation_status
  stale when reviewed_revision tree != working tree; :570/:573-576 annotation staleness reaches the other five panels, never dividends.
- Writers of data/progress-evidence.json: `grep -rn progress-evidence scripts tests Makefile docs .claude` → readers only
  (build-progress-observatory.py, progress.js, a test fixture, DASHBOARD-GUIDE.md:197). No lifecycle step writes or prompts it.

V3 — Fresh derivation == live (values are NOT stale). `python3 scripts/build-progress-observatory.py --output
META/s920-header-freshness/scratch/verify-frontier.fresh.json` (9.2 s; `.progress-observatory.json` sha256 d926e2e3… unchanged
before/after; HEAD 50f5f1589). Deep diff of `/frontier` fresh vs live (`curl https://physproof.thisness.us/api/progress` →
200, 48628 B, generated_at 2026-10-07T00:32:12Z, source_revision 50f5f1589 = HEAD): NO differences. Whole-payload diff: only
generated_at and evidence/replay (.envcheck-result re-written 00:42:38Z by someone else's envcheck — not this stat).
Live frontier: 1 item `wilson-positive-interface`, target PhysProof.Constructive.WilsonLoopExpectation, prerequisites
plaqExpectation_pos + haar_point_refutes_positivity both "cleared", counts 2/0/0, status prerequisites_cleared; movement
available 261de203b → 50f5f1589, all five change arrays empty. Prerequisite statuses are recomputed from the current census
(producer :511-512, usable_census; census_status available, binding source-mtime) and refs from the current inventory
(resolve_ref) on every run; to_revision=head (:525, :586). So the numbers track HEAD on every publish.

V4 — What "panel stale" actually is. frontier panel status = annotation_panel_status (:570, :575) = "stale" because
annotation_status (:417) compares the WHOLE-TREE fingerprint of reviewed_revision f9793841f to the working tree
(`git diff --stat f9793841f -- PhysProof PhysProof.lean` → 71 files, +21758/−2294). The three files this entry cites are
byte-identical to the review: `git diff --stat f9793841f -- …/LatticeGaugeTheory.lean …/PlaquettePositivity.lean
…/HaarPointExpectation.lean` → empty (vs HEAD and vs working tree); cited lines still land on the declarations (716
`structure WilsonLoopExpectation`, 103 `theorem plaqExpectation_pos`, 163 `theorem haar_point_refutes_positivity`). So the
tile's "Stale evidence" (poStatus, progress.js:132) is a conservative, fail-closed label about the review's age, not a stale
value. It is pinned by tests/test-progress-observatory.py:202-221 (cited file itself changed) — a per-declaration pin would
still satisfy that test.

V5 — Hand-authored inputs: `data/progress-evidence.json` unchanged since 5d489f720 (s915, 2026-10-04 14:47 -0600):
`git diff 5d489f720 HEAD -- data/progress-evidence.json` empty; `git status --porcelain` clean for it. (Side correction to
progress.md F5: 71ce327de does NOT touch this file — `git show --stat 71ce327de -- data/progress-evidence.json` empty.)
Semantic drift the mapper missed: the card prints "Pending decision: prop-2026-08-31-001" (progress.js:226; copied verbatim by
annotation_row :390, never cross-checked). `python3 scripts/proposal-queue.py show prop-2026-08-31-001` → status "expired",
resolved_at 2026-10-04T00:32:05Z (AUTONOMY.md:69/141: expiry = implicit rejection) — i.e. expired ~20 h BEFORE the
annotation was committed (20:47:31Z). Mitigation: open owner decision s917-mac-proposal-expirations
(JOURNAL/continuity/fd993f80-….json, status open) asks whether to reopen it, so "pending" is arguable; the card shows neither.

V6 — Publish paths: no path ships `progress` without regenerating it (V2). post-commit (.githooks/post-commit:27,44) only runs
sync-nature.sh / sync-heartbeats.sh, so after a plain commit live to_revision/source_revision lag HEAD until the next
make end/deploy/loop/session push — the same window every dashboard number has, and the payload names its revision
explicitly. Right now live = HEAD (V3). Frequency of that window historically: UNCHECKED. Deploy Layer 4 does not probe
/api/progress (deploy-dashboard.sh:901 route list) — confirmed, but push-dashboard.sh regenerates at HEAD immediately before
POSTing and routes.js:701 rejects unsupported payloads with 400, so a source_revision==HEAD assert would only catch a
mid-push HEAD move or a concurrent other-seat overwrite. No seat-ancestry guard (`grep is-ancestor|merge-base` on
push/deploy → none): generic, not specific to this stat, not occurring now.

VERDICT: real=false as a staleness gap. Not a header stat (V1); values regenerate on every publish path and live == fresh at
HEAD (V3). What is real is narrower and is a precision/annotation issue: (a) the whole-tree review fingerprint labels this
entry "Stale evidence" although none of its cited files changed (V4); (b) hand-authored fields (target list,
pending_decision) have no freshness check, and pending_decision names a queue-expired proposal (V5).
Smallest fix if wanted (not a wiring fix): in build-progress-observatory.py compute per-entry review status from the
signature_hash of the entry's target+prerequisites at reviewed_revision vs now (inventory already carries signature_hash,
used at :354), falling back to whole-tree only for entries without pins; and resolve `pending_decision` against
.proposals.json, printing its queue status (or marking it unknown) instead of the bare id. Note the trade-off: a
signature pin misses meaning changes in transitively referenced definitions that the whole-tree pin catches; closure status
is re-measured from the census regardless.

## VERIFY — "/progress jump 'Compared milestones' (dividends)"  (verifier, 2026-10-06 ~18:50 -0600, HEAD 50f5f1589)

Verdict: REAL (the lag is happening now). Two parts of the mapper's claim need correcting (see below).

Cited lines, checked:
- progress.js:118 `['dividends','Proof dividend','Compared milestones']`. poJump is at progress.js:246-256: `number=known?p.items.length`,
  `note=poStatus(p.status)`. poDividends is at :184. The tile is rendered ONLY in renderProgress (progress.js:281), so it sits on the
  /progress page, not in the renderStats header. The header line is renderProgressSummary (:257-266), and it has the same root cause.
- Producer: build-progress-observatory.py:457-478 is the comparisons loop (lines 479-481 are already the landmarks code). The panel status
  is set at :572: `"available" if dividends and all(e.get("status")=="available")`. Unlike the other five panels, which use
  annotation_panel_status (:570), the dividends panel never reads annotation_status. It stays "available" for as long as the one pinned
  historical pair resolves.
- Regeneration: push-dashboard.sh:77 → refresh-dashboard-metrics.sh:38 is confirmed. deploy-dashboard.sh:51 (preflight) and :863 (push)
  also go through it. `git grep progress-observatory` shows that push-dashboard.sh:1216 is the ONLY place that ships the payload
  (routes.js:745 is the KV put). So every publish path does regenerate the store, but none of them can create a comparison.
- Who writes the input: `git grep progress-evidence -- scripts Makefile dashboard tests .githooks docs` finds only the reader at
  build-progress-observatory.py:406, plus a test fixture writer (tests/test-progress-observatory.py:217) and a docs mention. Nothing in
  the lifecycle writes comparisons[]. `git log --full-history -- data/progress-evidence.json` shows 5d489f720 (s915) and the merge
  998a1ea5b only. The mapper's progress.md F5 says "last committed 71ce327de (s918)". That is wrong (minor).
- The open decision s917-progress-evidence-review (JOURNAL/continuity/7a14831a-...json) covers only the stone-914 label and line pins.
  It does not ask for comparisons covering s918 or s919.

Live value: `curl -sS https://physproof.thisness.us/api/progress` → 200, 48628 B. generated_at 2026-10-07T00:32:12Z,
source_revision 50f5f1589 (= HEAD), dividends status available, 1 item (stone-914, s914, 1 retired, 2 newly pure,
261de203b→3af4a3c40), annotation_status stale. The tile therefore renders "1 · Compared milestones · Available", which matches the mapper.

Fresh derivation (read-only). I imported the producer's own compare_snapshots and ran it on `git archive` snapshots plus
`git show <rev>:.axiom-closure-census.json`. Script: <scratchpad>/vp/cmp.py.
- 3af4a3c40 (stone-914 after) → 50f5f1589: retired_axioms 10, newly_pure 177, reduced 191, regressions 2, statement_changes 36,
  unknown 10, introduced 889, removed 1, cohort matched 11378. This reproduces the mapper's numbers exactly.
- Split by interval:
  - 3af4a3c40→9fa2c08f5 (through s917): 0 retired / 0 newly pure.
  - 9fa2c08f5→71ce327de (s918): 1 retired (nelson_analytic_vector_ess_self_adjoint_axiom) / 3 newly pure.
  - 71ce327de→50f5f1589 (s919): 9 retired / 174 newly pure.
  - 50f5f1589→worktree: 0 / 0.
- Correction: the uncompared sessions are s918 and s919. s917 had no retirements.
- `retired` is decided on the source kind (axiom→theorem/lemma/def with an unchanged signature_hash; producer :255), so the 10 holds
  regardless of census contents. newly_pure, by contrast, depends on the census and inherits the open s919-lean-axiom-cache-defect
  caveat.

Restated gap: "Compared milestones" counts the hand-reviewed comparisons in data/progress-evidence.json. That count is correct for its
store. But no lifecycle step adds a comparison, and nothing measures or shows the lag behind the latest reviewed after_revision. The
tile's "Available" status and the header summary (which has no suffix, since progress.js:264 fires only on a stale or partial panel)
therefore give no sign that 10 axiom retirements and 177 newly kernel-pure declarations since s914 are not in any comparison. The page
footer says "Counts describe this published inventory, not all mathematical progress". That is a disclaimer, not a freshness signal.

Smallest fix, producer-only. It covers every publish path because all of them run refresh-dashboard-metrics.sh:38:
1. After the loop (:478), take the latest available comparison by `session`. Reuse its cached `snapshot(after_revision)` and run
   `compare_snapshots(after_inv, inv, after_census, usable_census)` against the working tree. Store the result as a SEPARATE field,
   `dividends.since_review = {from_revision, to_revision: head, commits: rev-list --count, retired_axioms, newly_pure, status}`,
   with status "unreviewed", or "unknown" when census_status is not available.
2. At :572, set the dividends panel status to "partial" when since_review has any retired_axioms or newly_pure, and add a limit
   string naming the counts and from_revision.
3. The existing client code then shows the lag with no changes: poJump's note becomes "Partial evidence" (:249), the header gets
   " · partial evidence" (:264), and the section badge reads "partial". As an optional client change, poJump could show "1 (+10
   unreviewed)".
- Correction to the mapper's fix: do NOT add the auto comparison to dividends.items[]. That would raise "Compared milestones" by
  counting an unreviewed record, and poDividends would render it as a peer of the reviewed one. Keep items[] reviewed-only.
- Tests: extend tests/test-progress-observatory.py with an axiom→theorem change after the latest after_revision. It should give
  dividends.status=="partial" and since_review.retired_axioms==1, and an unchanged tree should stay "available".
- Optional lifecycle step (makes the lag visible; it is not the freshness fix itself): when since_review.retired_axioms>0, have
  session-record check open a "reviewed comparison for sN" followup.
UNCHECKED: the producer's runtime with the extra comparison (it should be one compare_snapshots call; the snapshot is already cached),
and whether the Mac seat holds unpublished comparison edits.

## V3 — Live value: CONFIRMED
`curl -sS https://physproof.thisness.us/api/progress` → 200, 48628 B. generated_at 2026-10-07T00:32:12.759437Z, source_revision
50f5f1589 (= `git rev-parse HEAD`). dividends: status available, 1 item `stone-914` "Session 914 · Stone correspondence",
session 914, 1 retired, 2 newly_pure. methodology.annotation_status = "stale", annotation_revision f9793841f, census_status available
(source-mtime). Rendered header (by V1 code): "Progress · Latest reviewed: Session 914 · Stone correspondence · 1 assumption retired ·
2 declarations made kernel-pure" — no stale suffix, although the same payload says annotation_status=stale.

## V4 — Is there really unreported progress since the last reviewed comparison? CONFIRMED (with a correction)
- `git rev-list --count f9793841f..HEAD` = 63 (reviewed_revision lag, as claimed); `git rev-list --count 3af4a3c40..HEAD` = 64
  (lag from the comparison's after_revision).
- Source check (git grep): nelson_analytic_vector_ess_self_adjoint_axiom axiom@3af4a3c40 AnalyticVector.lean:239 → theorem@HEAD :7636;
  strongSubadditivity_axiom axiom DensityOperator.lean:1174 → theorem :1298; transferMatrix_contraction_axiom private axiom
  MassGapFromLattice.lean:1030 → private theorem :1124.
- Census check (`git show 3af4a3c40:.axiom-closure-census.json` vs working .axiom-closure-census.json, which equals HEAD's committed
  copy): carriers 182 → 168 (15 gone, 1 new: riemann_hypothesis_axiom); impure_count 735 → 537.
- Producer's own compare_snapshots(3af4a3c40 → HEAD), reproduced independently with scratch cmp_verify.py (imports the producer,
  committed sources+census on both sides, read-only): retired_axioms 10, newly_pure 177, reduced 191, regressions 2, unknown 10,
  statement_changes 36, introduced 889, removed 1, cohort matched 11378. Mapper's numbers reproduce exactly.
- CORRECTION 1 (matters for the fix): one of the 10 "retired" is an assumption SWAP, not a retirement.
  berry_keating_operator_existence_axiom is now `theorem` (RiemannHypothesis.lean:970) whose closure is
  ['PhysProof.RiemannHypothesis.riemann_hypothesis_axiom'] (census impure record), a NEW axiom (RiemannHypothesis.lean:944). The
  same run lists it under BOTH retired_axioms and regressions (added riemann_hypothesis_axiom); the 2 regressions are exactly
  berry_keating_operator_existence_axiom and berryKeatingOperatorExistenceProperty; introduced axioms = [riemann_hypothesis_axiom].
  Cause: build-progress-observatory.py:254 `retired = kind axiom→theorem/lemma/def and name not in b` ignores b's NEW axioms.
  So a bare "10 retired" in the header (the mapper's proposed text) would overstate; any unreviewed tally must carry regressions /
  introduced axioms alongside, which is the reason the comparison is reviewed in the first place.
- CORRECTION 2 (minor, about the progress slice, not this claim): data/progress-evidence.json was committed only in 5d489f720 (s915;
  `git log --all -- data/progress-evidence.json`), arriving on main via merge 998a1ea5b. 71ce327de (s918) touched
  .progress-observatory.json, not the evidence file.
- s917-progress-evidence-review (JOURNAL/continuity/7a14831a-...json, open) asks only for re-pinning the panels' annotations; no open
  record asks for s918/s919 comparisons. `grep -in progress` in session-record.py / end-session.sh / superend-session.sh: nothing
  that measures review lag.

## V5 — Missed publish paths? NONE FOUND
All KV writes of `progress-observatory` go through POST /api/sync (routes.js:745), whose only client is push-dashboard.sh:1296, which
always re-runs the producer first (:77 → refresh:38). So no path ships an un-regenerated store; equally, no path regenerates the
input that decides the header text (data/progress-evidence.json). Deploy Layer 4 (deploy-dashboard.sh:901 list + :911-964) does not
probe /api/progress (secondary).

## VERDICT — real = TRUE (mapper's gap holds; its fix text needs one correction)
Not refuted. The mechanical chain is current (live == producer output for HEAD; every publish path regenerates), but the header
line is driven solely by hand-authored data/progress-evidence.json comparisons[] (one item, stone-914), which no step writes or
prompts, and the line carries no lag/stale marker even though the same payload reports annotation_status=stale and the producer's
own comparison finds 10 axiom→theorem changes, 177 newly kernel-pure, 2 regressions and 1 new axiom since 3af4a3c40 (64 commits).
DASHBOARD-GUIDE.md:214-215 promises "Unknown or stale evidence remains visible"; the header violates that.

Precise gap: header Progress = latest reviewed comparison (s914) with no indication that 64 commits / sessions 915-919 of
assumption movement are unreviewed; it advances only by a manual edit that nothing triggers.

Smallest fix covering every publish path (all go through refresh-dashboard-metrics.sh:38 → producer):
1. build-progress-observatory.py build(), after the :457 loop: for the latest available comparison, reuse the cached
   snapshots[after_revision] (already computed in the loop) and the current inv/usable_census; if census_status=="available" emit
   dividends.pending_review = {status:"unreviewed", from_revision, to_revision:head, commits_behind (git rev-list --count),
   axiom_to_theorem, new_axioms (introduced with kind axiom), regressions, newly_pure, statement_changes, unknown}; else
   {status:"unknown"}. Do NOT label axiom_to_theorem "retired" (berry_keating case, :254).
2. progress.js:263-264: when pending_review has any nonzero movement (or status unknown), append
   "· review pending: N commits (A axiom→theorem, R regressions, X new axioms)"; update tests/test-progress-observatory.py and
   tests/progress-rendering.js accordingly.
3. Make the reviewed line advance: session-record.py check (mandatory before closeout) or build-session-continuity.py (runs right
   after the producer at refresh:39) reports an open "progress review pending" item while pending_review shows movement.
Secondary (not required to close this gap): add /api/progress to deploy Layer 4 with source_revision==HEAD; client re-fetch when
the pushed state's revision differs from PP_PROGRESS.data.source_revision (fetch-once guard progress.js:324).

## F2. Live value == local store, byte-for-byte (mapper's "live identical to fresh" confirmed for the STORE, not for its inputs)
- `curl -sS https://physproof.thisness.us/api/progress` -> HTTP 200; python `live == json.load(.progress-observatory.json)` -> `True`. Both: generated_at 2026-10-07T00:32:12.759437Z, source_revision 50f5f1589674... (= HEAD).
- Live evidence: source dirty (lean_source_unchanged=True); build partial 2026-10-07T00:11:27.98Z; replay partial 2026-10-06T21:59:07Z; publication stale rev 631aefbb92 at 2026-10-04T23:26:12Z.
- The ONLY writer of the `progress` payload is `push-dashboard.sh:1216-1248`, and every push first regenerates the store via `push-dashboard.sh:77 -> refresh-dashboard-metrics.sh:38`. `deploy-dashboard.sh:51` also runs refresh and then pushes at `:863`. (`grep -rn "progress-observatory|progress_report" scripts .githooks Makefile`.) No publish path ships a stale `.progress-observatory.json` itself. Any staleness is in its INPUTS.

## F3. Publication receipt: REAL, but the mechanism differs from the mapper's account
- Mapper said no script writes receipts. That is wrong in letter: `META/dashboard-progress-2026-10-04/verify-publication.py:123` and `META/session-continuity-2026-10-04/verify-publication.py:84` write them. But both are one-off scripts tied to a release: they hardcode `JOURNAL/session-915` / `session-916` and heartbeat `678` / `679` (`verify-publication.py:85-93`; `session-continuity.../verify-publication.py:65-71`). No script in `scripts/`, `Makefile` or `.githooks/` writes or calls one (`grep -rn verify-publication scripts Makefile .githooks` -> nothing). The newest receipt is from 2026-10-04T23:26Z.
- History: in all 11 committed snapshots of `.progress-observatory.json` (`git log -- .progress-observatory.json`, s915..s919), publication is `stale`. It has never been `available`.
- It is also self-referential. The producer runs during the publish (refresh:38), before anything has verified that publish. The receipts are TRACKED (`git ls-files META/*/publication-receipt.json` lists all 4), so committing one moves HEAD past the receipt's `commit`. A payload can carry `available` only if a receipt for HEAD is left uncommitted and the same HEAD is republished. So the mapper's fix ("deploy writes a receipt after Layer 4") would at best show "stale, previous release verified" in the loop's commit -> deploy cadence, not "available".
- The label is honest: `publication_evidence` (`build-progress-observatory.py:364-371`) says `stale` and gives the detail "generating this payload does not verify its publication". The card is not wrong. It is frozen, and its lag has no bound (2 days so far).

## VERIFY — "/progress jump 'Refutations / model separations' (Dead ends)" — verdict: REAL (restated; mapper's fix is unsound as written)

Verifier: subagent, read-only. 2026-10-06 ~18:45 -0600, HEAD 50f5f1589.

### Cited lines (all checked)
- progress.js:229 poDeadEnds; progress.js:246-256 poJump dead_ends branch counts only `verification_status==='verified'`, note
  'Verified records · '+poStatus(p.status)+' · N unverified'. poStatus('stale')='Stale evidence' (progress.js:132). Correct.
- Scope correction: poJump is called only from renderProgress (progress.js:281, `nav.po-jumps` on the /progress page body). It is NOT
  in the global header status line; renderProgressSummary (progress.js:257-266) reads only the `dividends` panel. So this is a /progress
  page tile, not a renderStats() header stat.
- build-progress-observatory.py:537-542 dead_ends loop: `verification_status="stale" if annotation_status=="stale" else "verified" if
  annotation_status=="available" and ax==set() else "unknown"`. :413-417 annotation_status is set from a WHOLE-TREE fingerprint
  (`source_fingerprint(source_files(root, reviewed_revision)) == source_fingerprint(working tree)`). :570/:576 panel status =
  annotation_status when that is not "available". Correct.
- push-dashboard.sh:77 → refresh-dashboard-metrics.sh:38 (`build-progress-observatory.py --output .progress-observatory.json`),
  push-dashboard.sh:1216-1219 read + :1248 payload key `progress`. routes.js:745 KV put, routes.js:229 GET. Correct.
- Producer call sites: `grep -rn "build-progress-observatory\|progress-observatory\|progress-evidence" scripts/ Makefile .githooks/
  dashboard/src` → only refresh-dashboard-metrics.sh:38 runs the producer; nothing writes data/progress-evidence.json. No publish path
  ships the store without regenerating it. The mapper's "published_without_regen_by" entry should read "the review pin
  (data/progress-evidence.json reviewed_revision) is never advanced by any path", not "store published without regen".

### Live value (checked)
`curl https://physproof.thisness.us/api/progress` → 200, 48628 B; generated_at 2026-10-07T00:32:12Z, source_revision 50f5f1589 (=HEAD);
methodology annotation_status=stale, annotation_revision=f9793841f, census_status=available (source-mtime). dead_ends panel "stale",
6 items, all verification_status "stale". Local .progress-observatory.json dead_ends == live (python equality True). Deployed /progress
HTML contains the same poJump branch verbatim → the live tile renders "0 / 0 · Refutations / model separations · Verified records ·
Stale evidence · 6 unverified". Mapper's live_value confirmed.

### What the tile would say if the review were treated as current (derived read-only with the producer's own functions)
scratchpad check_dead.py / exact.py (imports the producer module; computes inventory, closure() with the exact usable_census incl.
_pure_names injection, which IS injected): all 6 witnesses and all 5 supporting declarations exist now and at f9793841f, with identical
signature_hash, file and line; every closure() == set(). Census fresh (lean_max_mtime 1791331797.356 == newest .lean mtime).
→ tile would read "5 / 1", 0 unverified.

### How long it has been 0 / 0 (checked from the tracked store's history)
Committed `.progress-observatory.json` dead_ends: 5d489f720 (2026-10-04T20:40Z) … 39e63df19 (23:29Z) all 6 "verified", panel "available";
b4725b17b (2026-10-05T16:05Z) … 50f5f1589 all 6 "stale". The flip was the Mac-seat merge 998a1ea5b (2026-10-05 10:04 -0600), which brought
Lean edits. `git diff --stat f9793841f HEAD -- <the 6 witness/support files>` → empty; whole tree: 71 files, +21758/−2294. The open
decision s917-progress-evidence-review (JOURNAL/continuity/7a14831a-…json, status open, no follow-up record found by grep) asks for a
hand re-review. Even if that lands, the next Lean commit ANYWHERE flips all six back to 0 / 0, so the tile is current only in the window
between a hand review and the next Lean commit (it was current for about 19 h out of the 2 days since s915).

### Restated gap
Not a publish-path freshness gap: every publish regenerates the store. It is a gating gap. Each dead end's "verified" state is keyed to
the whole-tree source fingerprint at the hand-pinned reviewed_revision (build-progress-observatory.py:413-417, :540), so any Lean edit
in an unrelated file demotes all six to unverified. The headline number counts only verified items, so it drops to 0 / 0 and stays
there until someone re-reviews by hand. Today it shows 0 / 0 although none of the six witnesses or their import-relevant inputs changed
for four of them.

### Why the mapper's fix is unsound as written
signature_hash (build-progress-observatory.py:131-134) is textual: the declaration's text up to :=, string literals, and the enclosing
variable/include/open context. It does not cover definitions the statement mentions (an imported module, or an earlier def in the same
file). Import-cone check (scratchpad cone2.py: transitive PhysProof imports of each witness/support file ∩ `git diff --name-only
f9793841f HEAD`):
- general-bisection, all-threshold-minors, haar-positivity, unrestricted-fixed-point: 0 changed files in cone → truly current.
- dyadic-borel-sampling: cone changed (PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean, Spectrum.lean).
- thermostat-grade: cone changed (Algebra/LieGroup/CompactSimple.lean, SOConnectivity.lean, Geometry/FiberBundle/PrincipalBundle.lean,
  Physics/QFT/Constructive/TransferMatrix.lean).
Signature-hash gating would mark those two "verified" without anyone checking whether the definitions they refute against changed.
UNCHECKED: whether those cone diffs actually alter any definition the two witnesses mention (they may be pure additions).

### Smallest sound fix (closes it for every publish path, because the producer is the single choke point)
In scripts/build-progress-observatory.py build():
1. Keep `reviewed_files = source_files(root, annotation["reviewed_revision"])` (computed at :416 today and then discarded).
2. Per dead end, take the witness file plus its supporting_sources files, follow their transitive `import PhysProof.*` cone on the
   current tree (or read .module-import-graph.json, which refresh-dashboard-metrics.sh:28 regenerates before :38), and set
   `current = all(reviewed_files.get(f) == files.get(f) for f in cone)`. Whole-file equality implies signature_hash equality, and it
   covers referenced definitions.
3. `verification_status = "verified" if current and ax == set() else "stale" if not current else "unknown"`; the dead_ends panel
   status is census_status when every item is current, "partial" when mixed, "stale" when none is.
4. No client change: poJump already reports "k / m · N unverified". Today that would render "4 / 0 · Partial evidence · 2 unverified"
   instead of "0 / 0 · Stale evidence · 6 unverified".
5. Tests: keep test_reviewed_scope_is_stale_after_source_change_even_with_fresh_census (it edits the item's own file, so it stays
   stale), and add one test where an out-of-cone edit leaves a dead end verified and an in-cone def edit makes it stale. The same
   per-item cone gate applies directly to scope_gains (:500-501) and to landmark categories (:485).
No change to push-dashboard.sh, deploy-dashboard.sh, end-session.sh or the loop is needed: they all reach refresh-dashboard-metrics.sh:38.
Optional: include lake-manifest.json and lean-toolchain in the cone, since a Mathlib bump is outside today's whole-tree fingerprint too.
Caveat (not freshness): closure()==set() relies on the census, which open decision s919-lean-axiom-cache-defect questions.

V2 (not a header stat). The header gets only `renderProgressSummary()` (client-app.js:8326), and that reads only the `dividends`
panel (progress.js:259-265). `grep -rn landmarks dashboard/src` finds landmarks only in progress.js (:119 section table, :195 poLandmarks,
:272/:278 the /progress page) and routes.js:62 (schema check). Tracked landmarks render on the /progress route body
(poJump tile + section 02), never in the header status line.

V3 (live == fresh; counts current). `curl https://physproof.thisness.us/api/progress` → 200, 48628 B (scratch/vp/live-progress.json,
00:45Z). I re-ran the producer to scratch/vp/fresh.json (10 s; `git status` of .progress-observatory.json and data/progress-evidence.json unchanged).
Deep diff: only /generated_at and /evidence/replay/* differ (.envcheck-result was rewritten at 00:42Z after the 00:32Z push; it is not
a landmarks input). Landmarks are identical: 4 kernel_pure (0), yang_mills_..._unconditional 2, freeScalarField_isWightman 15,
is_implies_ought_gap 1, all categories "unclassified", panel "stale", census_status available/source-mtime.
Census mtime check: lean_max_mtime 1791331797.3560622 == newest .lean (PhysProof/Targets/GrandUnification.lean). CONFIRMED.

V4 (publish paths). Only push-dashboard.sh sends `progress` (routes.js:745 is the only KV writer). push-dashboard.sh:77 always runs
refresh-dashboard-metrics.sh, which runs the producer at :38. refresh-dashboard-metrics.sh (39 lines) never runs axiom-closure-census.py,
so the census is refreshed only by end-session.sh:457, start-session.sh:647 and build-proof-atlas.py:411-427 (deploy), as the mapper said.
When the census is mtime-stale, the output is labelled, not silent: the committed snapshots at 50f5f1589 (generated 22:24Z) and
b4725b17b show all 7 landmarks with status "unknown" and assumption_count None. The client renders that as "Unknown" plus "no usable
axiom census" (progress.js:202). No publish path ships an out-of-date landmark count labelled as current.

V5 (the "stale" label is coarse but not spurious). Using the producer's own inventory() and signature_hash, I compared each annotated
name at reviewed_revision f9793841f against the working tree (scratch/vp/entrycheck.py):
- All 7 landmark declarations, 5 scope_gains, 6 dead_ends, 5 reuse candidates and the frontier target and prerequisites have the same
  signature_hash. Several moved lines, which resolve_ref (:394-402) already re-resolves from the current inventory.
- Exception: the free-scalar entry's categorised axiom `bosonGramPerm_cons_laplace` went from `axiom` to `theorem`
  (FockSpace.lean:784 → :825, retired in s919). It has left the closure (16 categorised, 15 now). The entry's hand-written limits still say
  "Remaining covariance, locality, representation, spectrum, and Fock-space assumptions must stay visible". All 15 remaining axioms
  are in ScalarField.lean, so the "Fock-space" part of that prose is out of date. This is exactly the kind of change the stale flag
  exists to catch.
- History of committed snapshots: landmarks "available" from 5d489f720 (s915) to 39e63df19 (2026-10-04); "stale" in every snapshot
  from b4725b17b (2026-10-05) on. The flag clears only when someone re-reviews by hand and expires at the next Lean commit.
  (tests/test-progress-observatory.py:202-221 pins whole-tree invalidation. Its fixture changes `variable`/`include` context,
  which signature_hash covers, so a per-entry rule would still pass it.)

V6 (mapper's fix fails open). The proposed rule, "store the signature_hash of each referenced declaration; mark stale only entries
whose declarations changed", keyed on the landmark declaration, would mark free-scalar fresh: its declaration hash is unchanged. It
would then show the categories and the out-of-date "Fock-space" prose as reviewed. Categories are keyed by axiom name
(:485-489), so a sound per-entry rule must also cover every key of the entry's and the global assumption_categories. It needs no new
stored hash: the producer can already build the reviewed snapshot (snapshot()/inventory(source_files(root, reviewed_revision)), :416/:422-429).

VERDICT: real=false as a header-staleness gap. The stat is not in the header (V2). Its numbers are regenerated on every path that
publishes it, and they match a fresh derivation (V3, V4). The census-stale case fails closed to "Unknown" (V4). What the mapper
describes is a separate, real and permanent precision defect: invalidation is whole-tree, so the panel always reads "Stale evidence"
and hides the reviewed categories even for the 6 of 7 entries whose reviewed inputs did not change. The flag is correct for
free-scalar (V5). Changing what counts as "reviewed" changes the method of a hand-reviewed file, so it is an owner decision
(open: s917-progress-evidence-review), not wiring. If adopted, see V6 for a rule that does not fail open.

## F4. Kernel replay receipt: REAL and STALE NOW. The mapper understated it, and "predates HEAD" is the wrong axis
- Replay is bound to compiled artifacts, not to a Git revision (`envcheck.sh:56-57,115-168`; producer detail text at `:378`). The right test is whether its fingerprint matches the current artifacts. Commit time is the wrong test.
- Published fingerprint (live `/api/progress` `.evidence.replay.fingerprint`) = `0e9508b0...cd8`, from 2026-10-06T21:59:07Z, 458 modules.
- I computed the current artifact fingerprint read-only: I ran envcheck's own `compute_fingerprint` body, extracted to scratchpad, in 0.53 s. Result: `a12ed120...ca97`. It matches the line-1 fingerprint of the on-disk `.envcheck-result`, written 2026-10-07T00:42:38Z with "CLEAN (460 modules verified)". So live shows an older replay than disk.
- Worse, at the moment of the last publish (00:32:12Z) the on-disk replay was already out of date. `find .lake/build/lib/lean -name '*.olean' -newermt 2026-10-06T21:59:07Z | wc -l` -> 155, and `-newermt 2026-10-07T00:11:28Z` -> 0. So 155 oleans were rebuilt by the 00:11 build after the replay that was published, and the publish shipped a verdict about artifacts that no longer existed. It carried the same `partial` badge a current replay gets (`replay_evidence`, `build-progress-observatory.py:374-379`, never compares fingerprints).
- Writers of `.envcheck-result`: `start-session.sh:865` (`--async`, detached), `superend-session.sh:353` (Wave 2, before its Phase G deploy), `make envcheck` / `make integrity` (`Makefile:387,731`). The mapper missed superend. `make end` (end-session.sh), push-dashboard.sh and deploy-dashboard.sh never write it (`grep -rn envcheck scripts/*.sh Makefile .githooks/*`).

## F5. Build receipt: NOT stale. The mapper's "before HEAD commit" is misleading
- `.last-build-output.exit` has mtime 2026-10-07T00:11:27.98Z and contains `0`. `find PhysProof PhysProof.lean -name '*.lean' -newer .last-build-output.exit | wc -l` -> 0.
- The log covers the last Lean edits: `.last-build-output:38883` "Built PhysProof.Axioms.MathLibDebt", `:40404` "Built PhysProof.Physics.GUT.Spin10Model", and the tail is "Build completed successfully (8770 jobs)". Commit 279f6d45f (00:11:45Z) committed those 3 .lean files after they were built. HEAD 50f5f1589 changes 0 `PhysProof/**.lean` files (`git show --name-only`). So the build receipt is current for HEAD's Lean source.
- Latent risk, not a current fault: every lifecycle publish passes `SKIP_BUILD=1` (`end-session.sh:1744`, `start-session.sh:1101/1103`, `deploy-dashboard.sh:863`). The build card has no check against source mtimes, so it could go stale the same way the replay card did. UNCHECKED: whether a stale-build publish has actually happened.

## F6. Source receipt: NOT a staleness gap. It is permanently "dirty" by construction (mapper's inference now VERIFIED)
- `refresh-dashboard-metrics.sh:21-37` rewrite 13 TRACKED stores before `:38` runs the producer's `git status --porcelain --untracked-files=no` check (`:553`). The diff of each one against HEAD is a single `generated`/`generated_at` line stamped 00:31:27-00:31:55Z, which is that publish's refresh run (`git diff -U0` per file, this session). So even a clean checkout reads `dirty` on every push and deploy.
- History: 11 of 11 committed snapshots show `source=dirty, lean_source_unchanged=True`.
- Today it is also dirty for other reasons: session-start AUTO-STATE bumps in README.md, ROADMAP.md, DIRECTIVES.md and docs/*.md, plus JOURNAL/activity.log. So the badge is TRUE when published. The fault is that it carries no information, not that it is stale.

## F7. `synced_at` on the progress KV write is not needed
- `routes.js:745` stores the payload as-is, while `:746-748` stamps roadmap `synced_at`. But the progress payload's `generated_at` is minted on every push (refresh:38 runs inside push-dashboard.sh:77), and the page shows it ("Snapshot generated", `progress.js:285`). A sync stamp adds nothing here.

## VERDICT: real = TRUE, narrower than the mapper's claim
Scope: these four receipts are on the /progress page body, not in the header line (F1). The header Progress summary reads only `dividends`, and none of this touches it.
- Publication: REAL. The card has been frozen since 2026-10-04T23:26Z. No lifecycle path writes a receipt; the only writers are two one-off, release-specific META scripts. By construction a payload can carry only an earlier publication's receipt (F3).
- Kernel replay: REAL and stale NOW. The live fingerprint `0e9508b0` differs from the current artifacts `a12ed120`. At publish time 155 oleans were newer than the replay it shipped, and the producer never compares fingerprints (F4).
- Build: NOT stale (F5). Source: NOT stale; it is permanently "dirty" because refresh:21-37 stamps 13 tracked stores first (F6, verified). `synced_at` is unnecessary (F7).
- Also confirmed: deploy Layer 4 has no `/api/progress` probe (`deploy-dashboard.sh:901` probes only `/api/state`, `/api/heartbeats`, `/heartbeats.xml`, `/api/atlas/manifest`).

## Smallest fix that covers EVERY publish path
Every publish of `progress` goes through push-dashboard.sh, whose `:77` runs the producer: make end (`end-session.sh:1744`), the start-session background push (`:1101/1103`), deploy (`:863`) and loop_publish (via make deploy). So the fix belongs in the producer and at the end of push-dashboard.sh, not in deploy Layer 4.
1. Replay: add `--fingerprint` to `scripts/envcheck.sh`. It prints `compute_fingerprint` and exits, in about 0.5 s. In `replay_evidence` (`build-progress-observatory.py:374`), compare `.envcheck-result` line 1 with that output. A mismatch gives `status="stale"` ("replay verified artifacts since rebuilt"). An error computing the fingerprint gives `unavailable`. Optional: refresh-dashboard-metrics.sh may also start `envcheck.sh --async`. A cache hit is free; a miss spawns a detached replay (48 GB RSS) whose verdict reaches the next publish. Gate this on no build running.
2. Publication: at the end of push-dashboard.sh, after a successful `/api/sync`, GET `/api/progress`. Check that it equals the local `.progress-observatory.json` and that `source_revision == HEAD`. Then write `{commit, verified_at, progress_report_sha256}` to one UNTRACKED, gitignored path such as `.publication-receipt.json`, and extend the glob at `:545` to read it. Committing a receipt would move HEAD past it. The card then reads `available` from the second publish at a HEAD onward, and otherwise `stale` naming the previous verified release. That bounds the lag to one publish instead of leaving it unbounded. Optionally, add the same equality probe to deploy Layer 4 (`:901`) so a progress-sync failure fails the deploy.
3. Source (cosmetic, not staleness): take the `git status` snapshot at the top of refresh-dashboard-metrics.sh, before `:21`, and pass it to the producer, or exclude the 13 stores that refresh itself stamps.
