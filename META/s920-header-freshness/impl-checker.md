# Implementation log — checker area (s920 header freshness)

Owner files: `scripts/check-dashboard-freshness.py`, `scripts/dashboard-freshness/*`,
`tests/dashboard-freshness-check.py`. Design: `DESIGN.md` §3 and §4.1. One entry per item.


## Resume (second run) — audit of the stopped run's partial edits

- Found from the stopped run: `scripts/dashboard-freshness/render_header.mjs`,
  `scripts/dashboard-freshness/worker_shim.mjs` (untracked). No
  `scripts/check-dashboard-freshness.py`, no `manifest.json`, no
  `tests/dashboard-freshness-check.py`, no entries in this log.
- `render_header.mjs stats` against the live responses (fetched read-only to
  the scratchpad) crashed: `TypeError: isFinite is not a function` (the vm
  context Proxy resolved only its own target, so host builtins were missing).
  Verdict: keep the approach (run the shipped renderStats / PROGRESS_JS /
  ROADMAP_JS in a vm), rewrite the context and label extraction.
- `worker_shim.mjs`: reviewed; the real `handleApiRequest` over an in-memory KV
  is the right technique (tests/sync-universe-metrics.mjs). Kept, with
  additions recorded below.
- Live state at resume (2026-10-07T03:22Z): a new-style push already landed
  (02:16:50Z, nonce 0a004d3a…, HEAD 64d2113ec, tree_dirty false), and the real
  tree holds `.dashboard-last-sync.json` + `.dashboard-last-payload.json.gz`.
  So "shipped" is available for the first run, contrary to the task's
  expectation; the checker still supports the unavailable case.

## §3 checker core — scripts/check-dashboard-freshness.py + scripts/dashboard-freshness/{manifest.json,sandbox.py,render_header.mjs,worker_shim.mjs}

- render_header.mjs rewritten: host builtins resolve through the Proxy; pill
  `key` normalised (RELTIME / build glyph / "(census stale)" removed); `--variants all`
  adds a "maximal" variant (every conditional pill switched on) and a
  "tracked" variant (no trust-weighted block), so coverage is not limited to
  the pills today's data shows. Validation: `node --check` OK; against the live
  responses (read-only GETs saved in the scratchpad) it renders 24 labels in
  all three variants with `missing: []`.
- manifest.json: 33 producers (own commands, not the helper), 25 rows covering
  all 24 rendered labels (+ revision, emission tooltip), per-row primary inputs
  for the moved-since-ship test, isolation list, sandbox spec.
- sandbox.py: reflink copy when same filesystem (byte copy otherwise; the
  scratchpad is tmpfs), refuses symlinks into the real root except the
  read-only `.lake` link, own `.git` with alternates to the real object store,
  `lake/lean/curl/wget` shims exiting 97, bwrap confinement (real root
  read-only) when available, sha256 isolation hashing; collector
  `continuity_evidence` copies the evidence files continuity records name
  (without them every decision read `unverified`, found on the first run).
- Dev harness (scratchpad only): `dev/serve-shipped.sh` serves the recorded
  shipped payload through the real worker handler on 127.0.0.1, so the
  checker was iterated without hitting production.
- First full-tier run against that local shim: 97 s wall, exit 1. rigor
  fresh 40 = shipped 40 (OK); emission tooltip STALE (compliance.max_session
  912 < 920 − 1, the R10 symptom); Roadmap decisions differed only because the
  sandbox lacked continuity evidence (fixed by the collector above). Also
  fixed: derived stores (producer outputs such as data/experiment-benchmark.json)
  no longer count as "moved sources"; worker-stamped synced_at/lastSync are
  contract-checked against the recorded response_timestamp, not compared with
  a re-materialised copy.

## §4.1 — tests/dashboard-freshness-check.py (M0-M9 + refinements + instrument mutants)

Fixture: tmp git repo (commits A, B), two .lean files, stub producers
(`stubs/produce.py <name>` reading truth.json) declared in a fixture manifest,
fixture helper `refresh.sh`; the payload is POSTed to the REAL handleApiRequest
in `worker_shim.mjs serve` (in-memory KV, can stage/put/patch/fail), and the
ship record + gz payload are written as push-dashboard.sh P6 does.

Cases and what each asserts (exact rows, not just exit codes):
- M0 control: exit 0, every row OK, coverage complete, isolation clean; M0 fidelity tier: exit 0, nonce landed.
- M1 shipped pillars 2/6 vs fresh 3/6: exit 1, `{pillars: STALE}` only.
- M2 rigor oldest_generated 2020 < newest .lean: exit 1, `{rigor: STALE}`, reason "STALE: input".
- M3 KV intelligence put with an older publisher's values + state.git_hash = ancestor A: exit 1;
  sources/rigor/the work FIDELITY; revision REGRESSED ("ancestor of the shipped"); pillars (unchanged) OK.
- M4a old nonce for 2 polls: exit 0, ≥3 attempts, first attempt saw the old nonce.
- M4b old nonce for the whole 1 s window: exit 1, publish nonce FIDELITY "propagation timeout".
- M5a /api/progress 500 / M5b stub exit 3 / M5c literature.total_distinct missing: exit 2 each, no finding verdicts.
- M6 A.lean edited after the ship + pillars differ: exit 3, pillars INCONCLUSIVE ("tree_fingerprint differs").
- M7 fixture manifest without `sources`: exit 2, uncovered == ["sources"], header coverage INSTRUMENT.
  M7b: the REAL manifest covers every label of the maximal header (24 labels incl. blocked,
  in progress, derived, build, both closed variants).
- M8 control: the real helper satisfies the real manifest (exit 0). Mutant: pillar-progress line moved
  before sorry-scan -> exit 1, problems exactly [pillars before sorry-scan, pillars before stratification].
  Membership mutant (extract-literature line dropped) -> exactly ["literature: the helper never calls extract-literature.py"].
- M9 stub writes the real root's .sorry-db (confine none): exit 2, "isolation breach … .sorry-db", and the
  plant is shown to have reached the real file. M9b same plant under bwrap: exit 2, real file unchanged.
- Refinements (false-alarm guards): W2 fast-path heartbeat POST newer than ship -> OK with note; an OLDER
  overwrite -> {heartbeats: FIDELITY}; a secondary key (progress-observatory) lagging 2 reads after the
  nonce lands -> settle waits, exit 0; lagging the whole window -> {Progress line: FIDELITY}; a commit after
  the ship -> {Progress line: INCONCLUSIVE} "HEAD moved", and the same state without the `head` input
  reads STALE (the input is load-bearing); shipped unavailable -> live vs fresh STALE, fidelity tier exit 2;
  foreign-seat publish without a ship record -> INCONCLUSIVE.
- Instrument mutants (the checker itself broken in a temp copy): fresh comparison disabled -> M1 plant
  exits 0; isolation hash ignored -> M9 plant exits 0; nonce wait accepts anything -> M4b plant exits 0.
  So each of those assertions is load-bearing.

Validation: `python3 -m py_compile tests/dashboard-freshness-check.py` OK;
`python3 tests/dashboard-freshness-check.py` -> "Ran 24 tests in 44.3s OK".

Also changed while doing this: the order probe now sources a COPY of the helper in a scratch tree and
writes a stub of each called step's declared outputs (the producers agent's new honesty-stamp guard in
the helper reads the store with `command python3`; probing the real helper in place failed it and would
have read real stores). Every other command a helper line might add (node, git, make, curl, timeout, env,
…) is shadowed and recorded, never executed. Isolation also checks the real counterpart of every path the
sandbox producers actually wrote (a hard-coded real-root write lands at the same relative path).

## First full-tier run against https://physproof.thisness.us (once, read-only) — META/s920-header-freshness/first-run.txt

2026-10-07T04:08:5xZ → 04:10:45Z, 110.6 s, exit 1. Shipped = the recorded 02:16:50Z push (nonce visible on
the first poll, 1.65 s; settle found no lagging key). Sandbox: byte copy on tmpfs, bwrap-confined; isolation
32 paths hashed, 0 changed, 31 sandbox writes, 0 real counterparts modified; header coverage 24/24 labels;
regeneration funnel order OK. Independent sha256 of 274 tracked root/data stores: only .daemon-registry.json
(modified 35 s after the run ended) and .emit-stats-done (stats daemon) changed.

Flags, exactly:
- STALE  emission tooltip: compliance.max_session 912 < published session 920 − 1 (the R10 parse bug froze
  the trend at s912; the 913-919 backfill is GATED, prop-2026-10-07-001).
- INCONCLUSIVE ×4, all because the tree moved after the 02:13:31Z refresh (concurrent edits to
  PhysProof/Analysis/Measure/{Cylindrical,Kolmogorov}.lean, their oleans rebuilt, scripts/rigor-summary.py):
  closed (trust-weighted) census_current shipped True vs census contract now False; K/decl 792.8 vs fresh
  791.5; rigor input-age contract (oldest report 02:15:35Z < newest .lean 04:07:29Z; the values themselves
  agree, 40/9); Roadmap page markdown sha256 (fresh AUTO-STATE differs).
- OK: publish nonce, closed (tracked), the work, blocked/in progress, pillars, empirical, derived, axioms,
  spectral gap, S_vN, classical, energy, honesty, build, revision, ⧖ sync, sources, heartbeats, plain-lang,
  latest session, Progress line, header coverage, regeneration funnel. No FIDELITY, no REGRESSED.
- The design's predicted first-run finding (rigor live 35 vs fresh 40) no longer reproduces: the 02:16Z push
  already carried 40, equal to the fresh re-derivation.

After the run (display only, not re-run on production): fidelity:false fields (Worker-stamped synced_at,
lastSync) no longer show the shim's own stamp in the shipped column. Suite re-run: 24 tests OK.

## Fix pass (third run) — reviewer findings in review-checker.md

Started 2026-10-07. Working through BLOCKER 1, MAJOR 2-4, then the minors, one entry per item below.
- (in progress, code written, tests pending) B1 fidelity-tier advisories (checker add()/contract(), CURRENCY_CONTRACTS);
  M2 coverage fail-closed (render_header.mjs token-based pill parser + `unlabeled`; checker fails on 0 pills,
  unlabeled pills, manifest pills never rendered under --coverage-variants all); M4 sandbox.py Python-copy
  fallback when cp lacks GNU -a --reflink; N12 sandbox constructor cleanup; m5 nonce-endpoint failure ->
  INSTRUMENT row; m6 supersede = count, then stamp (manifest "supersede": {count, stamp}); m7 progress_revision
  falls back to git_hash; m8 null max_session -> STALE-class; m11 routes.js materializer state recorded + note;
  probe uses the bash on PATH.
- Suite after the code above + new cases (TierAndContracts, MovedAndGuards, CoverageMarkup; supersede/rollback,
  ghost session, BSD-cp cases): `python3 tests/dashboard-freshness-check.py` -> first run 21 failures, all one
  cause (the new rendered-pill field applied `leading_int` to the fresh int too; fixed with
  "fresh_transform": "identity" in manifest + fixture); second run "Ran 50 tests in 101.5s OK".
  Mutation re-measurement pending.
- B1 replay on the recorded production payload (review-checker's copies, served by `worker_shim.mjs serve` on
  127.0.0.1; `--tier fidelity --last-sync/--payload <copies> --json <scratch>`): exit 0 (was 1), every row OK,
  2 advisories printed (emission "STALE in the full tier: ... 912 < published session 920 − 1"; rigor
  "INCONCLUSIVE in the full tier: ... tree moved"). Census-false payload: exit 0 (was 1), advisory
  "STALE in the full tier: census: published census_current=False". Evidence: scratchpad
  fix-checker/live/fid-local.txt, fid-census.txt.
- m5 replay: same shim with /api/intelligence failing 500 -> exit 2 (was 1), "publish nonce INSTRUMENT: could not
  poll for nonce ...: /api/intelligence: HTTP 500 (after 0.06 s)" (fix-checker/live/fid-500.txt).
- M2 replay: the reviewer's client copy with data-v="1" before class at 21 pill sites -> 24 labels, none
  unrendered, none unlabeled (was 2 labels, exit 0); the real client: the same 24.
- M3 mutation re-measurement (scratchpad fix-checker/mutate.py: a mirror of the checker area per mutant, one
  single-site mutation, the FULL suite run against the mirror; 6 in parallel). Control: suite OK. 33 mutants =
  the reviewer's 17 (sites updated where this pass changed the code: emission_off, nonce_ep_fail_break_off) +
  16 for this pass's branches (tier advisory, currency INCONCLUSIVE, contract kind, nonce-failure row,
  supersede count/stamp, null max_session, git_hash fallback, coverage empty/unseen/unlabeled, ahead, rendered
  field not shipped-compared, fidelity:false reference, render-state fetch, BSD-cp fallback in sandbox.py).
  Result: 33/33 killed, each by its intended case (was 1/17). Results: fix-checker/mut/*.json.
- Final validation (2026-10-07 ~17:50-17:57 local): py_compile of the checker, sandbox.py and the suite OK;
  `node --check` render_header.mjs, worker_shim.mjs OK; manifest parses; `_input_fingerprint.py --self-test`
  PASS (10 checks); `tests/push-dashboard-prerequisites.py` 18 OK. Suite: one run at load ~55 (concurrent
  lake builds + a push-dashboard.sh) took 534 s with 1 ERROR, "shim did not start" (node took > 5 s to bind);
  the shim start wait is now 60 s and fails at once when node exits. Re-run of that case OK; full re-run
  "Ran 51 tests in 206.3s OK". Real-tree sha256 of tracked root/scripts/data files around the loaded run:
  only session-activity stores changed (.calibration-delta, .daemon-registry, .directive-audit,
  .emission-compliance, .emit-stats-done, .governance-state, .heartbeat-signals, heartbeats.md,
  JOURNAL/activity.log, .sorry-db.prev-briefing) and .dashboard-freshness.json (17:53, the concurrent
  push's P7); every checker call in the suite passes --json into its fixture dir, so none are the suite's.
- Not changed (disclosed): P8 is still not used by the checker; the derived-bounds regex is still a second copy
  (manifest row "about" says so); isolation hashes the declared subset plus the mirrored-write check, not every
  tracked store.
- m10 note: the rendered latest-session pill is checked in the full tier only (fidelity tier has no render;
  the field carries a note there). A pill ahead of .session-number reads INCONCLUSIVE (another seat or a ghost
  id), never STALE. Note that deploy Layer 5 treats exit 3 as a failure too, so a session started on the other
  seat before this seat's deploy still fails Layer 5 (as "inconclusive", which is what it is).
