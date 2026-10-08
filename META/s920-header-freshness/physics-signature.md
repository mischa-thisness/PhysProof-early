# s920 header freshness — slice: physics-signature

Pills: spectral gap (λ₂), S_vN bits, energy / proof, classical, K / decl.
Audit is read-only. Findings appended one at a time.

## F0 — client render sites
- dashboard/src/html/client-app.js renderStats: `var um = appData && appData.universeMetrics;` (grep line 8224)
  - spectral gap: `um.spectral.spectral_gap`; S_vN: `um.spectral.von_neumann_entropy`
  - energy / proof: `um.energy.est_joules_per_proof` (>1000 → kJ rounded)
  - classical: `um.darwinism.classical_count / (classical+decoherent+quantum)`
  - K / decl: `um.kolmogorov.avg_density` + " B"

## F1 — worker routes (dashboard/src/api/routes.js)
- GET /api/state (full, non-lite) reads KV `universe-metrics` (routes.js:313) → `universeMetrics` (routes.js:336). Lite poll (routes.js:272-300) OMITS it.
- Two KV writers of `universe-metrics`:
  1. POST /api/sync `body.universe_metrics` (routes.js:750) — also writes `last-sync` (routes.js:761).
  2. POST /api/universe-metrics (routes.js:349-357) — writes key + bumps `last-activity` ONLY (not last-sync).
- GET /api/universe-metrics (routes.js:362) returns the raw KV value.

## F2 — producer scripts/compute-universe-metrics.py
- main() (cup.py:878-925): reads .sorry-db (stats/nodes/sorrys), .session-number, walks PhysProof/**/*.lean. `--local` prints JSON only; without it prints AND curl-POSTs /api/universe-metrics (cup.py:840-875, 921-925).
- spectral (λ₂, S_vN): Laplacian of the .sorry-db `nodes[].blockedBy/blocks` graph (cup.py:359-389, 534-641).
- darwinism (classical): R = count of direct dependents via `nodes[].blockedBy`; classical R>=5 (cup.py:645-722).
- kolmogorov (K/decl): gzip -9 per .lean file / count of `^(theorem|lemma|def|instance)\s`; avg of per-module densities (cup.py:114-155). Reads source tree directly — no .sorry-db dependence.
- energy: 486000 J / (stats.done / .session-number) (cup.py:265-297).
- Eig cache .universe-eig-cache.json (cup.py:401-455): key = sha256 of the full matrix content → exact; a hit cannot be stale wrt the matrix. Key omits eigensolver engine (numpy vs Jacobi) — a cached Jacobi result can be served on a numpy run (numerical-only difference, not staleness).

## F3 — live vs fresh (2026-10-06 18:37 MDT = 00:37Z)
- Live: `curl -s https://physproof.thisness.us/api/universe-metrics` → computed_at 2026-10-06T18:31:57.753037 (naive local MDT), λ₂=0.017944, S_vN=7.957, energy 687877 J (done 650 / sessions 920), classical 38/469, K/decl 795.1 (447 modules, 17486435 raw bytes). /api/state: lastSync 2026-10-07T00:32:43.688Z, git_hash 50f5f1589 (= HEAD), universeMetrics identical (same KV key).
- Fresh: copied producer into session scratchpad root with symlinks to .sorry-db/.session-number/PhysProof, ran `--local` with an EMPTY eig cache (stderr: "eigensolver = numpy eigvalsh · cache 0 hit / 2 miss"). Output META/s920-header-freshness/scratch/fresh-universe-metrics.json. All five header values IDENTICAL to live. Only diff: energy.landauer_ratio serialized 599195926025194300000 (live) vs 5.991959260251943e+20 (fresh) — same number; the JS-style integer formatting proves the live KV value was written by /api/sync (routes.js:750 JSON.stringify), not by /api/universe-metrics (routes.js:354 stores raw Python text).
- Inputs fresh: `find PhysProof -name '*.lean' -newer .sorry-db` → empty; .sorry-db mtime 18:31:48, .session-number=920 (18:28:18). Eig cache mtime 18:19:45 (live run 18:31:57 was a cache HIT; uncached recompute agrees → cache served a correct value).
- VERDICT now: NOT stale (all five pills).

## F4 — which lifecycle steps regenerate the store (all evidence file:line)
Store: none on disk — the universe JSON is computed into a mktemp file per publish. KV key `universe-metrics`.
- push-dashboard.sh:75-78 → refresh-dashboard-metrics.sh "$UNIVERSE_FILE" (set -euo pipefail → a failed refresh aborts the push; push-dashboard.sh:13) → refresh-dashboard-metrics.sh:21-36 runs sorry-scan.sh, 4 detectors, classify-proof-kind.py (rewrites stats.done), … then `compute-universe-metrics.py --local > OUTPUT` (refresh:36) → payload `universe_metrics` (push-dashboard.sh:1223) → /api/sync (routes.js:750). So EVERY push-dashboard.sh run regenerates before sending. Callers:
  - start-session.sh:1101/1103 (background, after .session-number bump) — produced the current live value (computed 18:31:57, .session-number written 18:28:18).
  - end-session.sh:1743-1745 Phase E (background).
  - deploy-dashboard.sh:51 (refresh into a discarded atlas tmp) and :863 (push-dashboard.sh again) — make deploy (Makefile:888-889); session-loop.sh loop_publish → make deploy.
  - Makefile supersession (271, :298-300) and regenerate (869, :878-882): a standalone POST then push-dashboard.sh.
- Standalone writer (no --local → POST /api/universe-metrics, cup.py:921-925): end-session.sh:1760-1764 (CONCURRENT with Phase E push-dashboard), superend-session.sh:1014-1017 (runs AFTER the synchronous push at :906 → it is the LAST writer), Makefile:298, :878 (before a push → overwritten).
- post-commit hook (.githooks/post-commit:21-44) syncs nature/heartbeats only → commits mid-session never refresh the physics pills.
- No publish path ships universe metrics WITHOUT regenerating them first. The only non-regenerated content is in the standalone path's race (F5).

## F5 — GAP: a /api/universe-metrics POST never reaches an already-open tab
- routes.js:349-357: POST stores the key and bumps `last-activity` only (comment: "so conditional requests don't keep 304ing").
- client-app.js:21523-21534: in lite mode the client splices its CACHED `appData.universeMetrics` back in; it refetches heavy blobs only when `lastSync` or `sessionsSig` changes (`heavyStale`, client-app.js:21531-21532). last-activity is not a trigger. Lite polls omit universe-metrics server-side (routes.js:272-300).
- Effect: the standalone writer's value is invisible to open tabs until the next /api/sync. superend-session.sh:1014-1017 runs it AFTER the sync at :906 → it is the final KV writer, but open tabs keep the sync's copy. Today the two copies hold the same values (same inputs, no rescan between :906 and :1015 — grep of superend 900-1030 shows no sorry-scan/classify), so the visible effect is nil; the routes.js:355 comment's intent is defeated by the later lite-poll design.

## F6 — GAP (end-session race, plausible, timing UNCHECKED): standalone compute can read the raw-done window
- end-session.sh:1743-1745 starts push-dashboard.sh (→ refresh: sorry-scan.sh writes the scanner's raw stats.done, classify-proof-kind.py later rewrites it to the headline, classify-proof-kind.py:667-690) and at :1760-1764 starts compute-universe-metrics.py (no --local) CONCURRENTLY.
- The standalone reads .sorry-db FOUR separate times (cup.py:880 load_sorry_db, :888-889 energy, :363 spectral adjacency, :649 darwinism, :731 bekenstein) — one run can mix snapshots. If the energy read falls between the refresh's sorry-scan write and classify write it uses done_scanner_raw (now 664, .sorry-db stats) → 486000*920/664 = 673373 J ("673 kJ") instead of 687877 J ("688 kJ").
- Whether that ever wins: its POST lands before /api/sync in the normal case (numpy run ≈3.4 s, measured above; the refresh pipeline runs sorry-scan+4 detectors+classify first) and /api/sync then overwrites. It is the surviving value only if push-dashboard.sh fails after the standalone POST (e.g. its degenerate-db refusal, push-dashboard.sh:96-108, or network). Not observed; timing of sorry-scan on this seat UNCHECKED.

## F7 — GAP: the freshness stamp the pill modals show is timezone-naive
- cup.py:908 `"computed_at": datetime.datetime.now().isoformat()` → e.g. "2026-10-06T18:31:57.753037" (no offset). Modals render `relTime(um.computed_at)` (client-app.js:3501, :4105); relTime = `new Date(iso)` (client-app.js:1844), which parses an offset-less date-time as the VIEWER's local time.
- Measured (node, now = 00:37Z, true age 5 min): America/Denver age 5 min; UTC 365 min; Europe/Berlin 485 min; Pacific/Honolulu −235 min (renders "just now" — masks up to ~4 h of real staleness). The comment at client-app.js:4102-4104 ("computed_at honestly reveals a stale metrics push") holds only for MDT viewers, and a seat in another zone stamps its own local time.
(line-number correction applied above: energy read cup.py:888-889, computed_at cup.py:908 — verified by grep -n.)

## F8 — GAP (structural, the main one): pills refresh only at publish moments, never on commit
- No daemon publishes state (.daemon-registry.json lists only `sysmetrics` and `inverter`); post-commit (.githooks/post-commit:21-44) syncs nature/heartbeats only. So λ₂ / S_vN / classical (depend on @dashboard nodes in .sorry-db), K/decl (depends on every .lean file), energy (depends on stats.done and .session-number) move only when push-dashboard.sh runs: session start, `make end`, `make deploy`/loop_publish, make sync/regenerate/supersession.
- Measured window: `curl /api/history` (scratch/history.json) shows syncs at 2026-10-04T23:30:07Z (89dc79c94) then 2026-10-06T01:21:30Z (efe996b27). `git log -- 'PhysProof/**/*.lean'` shows Lean commits in between at 2026-10-05T16:04Z (998a1ea5b merge), 16:56Z (58ea7ba6b, Kolmogorov layer 1), 17:01Z, 17:38Z, 17:52Z (847b3168f) — the published physics pills lagged HEAD for ≥9 h 17 min (from 16:04Z to 01:21Z) in that window.
- All 82 distinct git hashes in the last 120 /api/history rows are ancestors of local HEAD (`git merge-base --is-ancestor`) — no row published from a commit unknown here.

## F9 — GAP: the universe blob carries no provenance and no ordering guard
- The payload has `computed_at` only (cup.py:907-919); no git revision, no source fingerprint, no seat. /api/universe-metrics (routes.js:349-357) accepts any authenticated body and does not update current-state.git_hash, so the header's revision and the physics pills can name different trees. Neither KV writer rejects an older computation (no compare on computed_at / revision) → a seat publishing from a behind tree overwrites a newer value silently. Mac-seat behaviour UNCHECKED (cannot reach it from here).
- Both kolmogorov (os.walk over PhysProof/, cup.py:117) and the .sorry-db nodes come from the WORKING TREE, so a dirty or untracked .lean file is counted while state.git_hash names HEAD. Today: `git status --porcelain -- PhysProof` shows no dirty Lean files under PhysProof/ (untracked fixture .lean files exist only under META/s920-header-freshness/scratch/hst-sandbox, outside the walk).

## F10 — eig cache: cannot serve a stale result
- .universe-eig-cache.json (git-ignored, .gitignore:192) key = sha256 over every matrix entry (cup.py:406-413) → a hit is exact for that matrix; the graph change that matters (nodes/edges) changes the key. Live run 18:31:57 was a hit (cache mtime 18:19:45 unchanged); the uncached numpy recompute gave identical λ₂/S_vN. Caveats only: key omits the eigensolver (numpy vs pure-python Jacobi results share entries; s860 measured max |Δ| 2.9e-13 between them on a 397×397 Laplacian per the docstring at cup.py:464-470; not re-measured here) and the 32-entry insertion-order eviction (cup.py:446-447) is perf-only.
- HTTP: /api/state served `cache-control: public, max-age=10, stale-while-revalidate=60` (routes.js:174-178; confirmed with curl -D) → ≤70 s extra lag; /api/universe-metrics is no-store.

## F11 — cross-checks
- Energy denominator agrees with the "closed" headline: /api/intelligence trust_weighted.raw_headline_done = 650 (generated 2026-10-07T00:31:54Z), proof_kind.headline_done = 650, universe energy.total_proofs = 650.
- Deployed page (curl / → scratch/live-index.html, 2.2 MB) contains the same pill labels ("K / decl", "S<sub>vN</sub> bits", "energy / proof") and the `heavyStale` lite-merge logic → the served client reads the fields mapped in F0.
- Naming: the header "S" pill is the graph's von Neumann entropy (um.spectral.von_neumann_entropy = 7.957), NOT the token Shannon entropy um.entropy.entropy (8.907), which no header pill shows.

## Summary / proposed wiring fixes (not applied — read-only audit)
1. Single writer: delete the standalone `compute-universe-metrics.py` (no --local) calls at end-session.sh:1760-1764, superend-session.sh:1014-1017, Makefile:298 and :878 — every push-dashboard.sh already regenerates and ships the blob through /api/sync. Removes F5 and F6. If a standalone POST must stay, make routes.js:349-357 rotate `last-sync` (or a `metrics-rev` key the lite response returns and heavyStale compares).
2. cup.py:908 → `datetime.datetime.now(datetime.timezone.utc).isoformat()` (F7).
3. Stamp `source_revision` (git rev-parse HEAD), `tree_dirty`, and the seat into the blob; reject in the worker a write whose computed_at is older than the stored one (F9).
4. Mid-session freshness (F8): a backgrounded, flock-guarded `SKIP_BUILD=1 push-dashboard.sh` from post-commit when the commit touches PhysProof/**/*.lean (or a HEAD-vs-last-synced-hash watcher in the existing daemon set), so the pills follow commits rather than session boundaries.
