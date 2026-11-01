# Dashboard audit, round two, 2026-10-31

Branch `claude/friendly-robinson-2ad4d3`, based on main `8662eb646`, which
already carries round one (`META/claude-project/dashboard-audit-2026-10-31.md`).
Nothing was deployed and main was not touched. Registry tasks:

- `claude-dashboard-round2-2026-10-31`: the five round-two packages, the
  integration leftovers and this report.
- `claude-argon-decode-2026-10-31`: Argon reads the Atlas contract correctly.
- `claude-deploy-verdict-test-2026-10-31`: one test file for the deploy
  verdict.

Mischa approved round two on 2026-10-31 ("Do what is needed and proceed",
21:35Z), after the round-one report's recommendations: the Argon fix, Worker
304s, a 16 MiB heartbeat cap, the SPA fixes, deploy safety, retiring the v1
Atlas, deleting the studio prototype, `universe.json` and the Atlas popover,
and publishing hygiene.

## Verdict

Round two closes the four worst open problems from round one:

1. **Argon's numbers** (the wrong-counts page). See the Argon section below.
2. **Deploy safety.** The smoke test needs a free port, a wrangler that dies
   mid-test fails, every exit path stops wrangler, a third ordering check runs
   before the first KV write, and Layer 4 reads back the published Atlas.
3. **Heartbeats near the POST cap.** The cap is 16 MiB, with a warning at 85%.
4. **No 304s outside the Atlas.** `/api/state`, heartbeats, lessons,
   references, narratives and the declaration index now revalidate. A 304
   can never hide changed telemetry, because the stored telemetry text is part
   of the `/api/state` ETag.

It also repairs two broken SPA features (the Artwork Gallery and the header's
document listeners), takes 26.9% off every SPA page, and removes 141 files of
dead weight. Each package was built and verified in a scratch clone, reviewed
by an independent agent who rebuilt it and planted mutants, repaired, and then
checked as a whole by a completeness critic. I then moved it onto current main
and re-ran the build, the route snapshot and the tests here.

## What changes for visitors

- **Artwork Gallery works.** All five entry points show the artworks (204
  heartbeat artworks today, plus session artwork) instead of a permanent
  "Loading… Retry". A journal opens on its own artwork, including journals
  older than the last 30, fetched once on demand. The gallery works from the
  keyboard: focus moves inside, Tab stays inside, Escape returns focus.
- **Header extras.** The Strachey "···" quote closes on an outside click or
  Escape. The Wheeler quote toggles its video correctly after header and
  footer refreshes. The alffa mark, "···" and the Wheeler quote are reachable
  with Tab and open with Enter or Space.
- **Escape and focus.** Escape closes one layer at a time, including the
  palette over a modal. Focus survives the 5 s refreshes, back/forward and
  resizes.
- **Screen readers.** The stats row is no longer re-announced on every
  refresh. Cmd-K results are read as you arrow through them. Explore and the
  phone sheet are labelled groups of links, not menus. The page heading's
  accessible name now ends "alffa video" (accepted; moving the control is a
  header-layout change).
- **Contrast.** Footer attribution, the Analytics and Privacy links, the feed
  separator and the phone list counts reach 4.5:1 under the default lens.
- **Document modals.** CLAUDE.md, README and Claude.Nature say "Could not load
  X" on failure and retry when reopened.
- **Lighter SPA.** 3,119,310 to 2,280,172 B raw (−26.9%), 945,647 to 649,256 B
  gzip-9 (−31.3%). The hidden 191 KB JPEG, the palette's full glossary copy, 99
  dead declarations and the inactive paper promotion are gone.
- **Full README.** After the next sync, Explore > Docs > README shows the whole
  file. Today it is cut at 50,000 characters, mid-table.
- **/atlas.** The Atlas's own glossary popover is gone. Terms open the shared
  reader, which is what visitors already saw. If `/glossary-tooltips.js` fails
  to load, a term opens nothing.

## Public API changes

- `/api/data/*` and the v1 `/api/atlas/manifest` return 404. The unauthenticated
  `/api/data/*/refresh` no longer writes KV or calls PDG, NIST or HEPData.
- `/api/paper` HTML carries the site CSP and `X-Frame-Options`, so
  cross-origin framing is blocked. Rendering is identical across 470 documents.
- JSON errors are sent as `application/json`. The four plain-text 413s return
  `{"error":"Request too large"}`.
- The six revalidating routes change their ETag values once at deploy. For 5
  minutes after each sync or activity write, `/api/state` tags carry a
  settling mark, so a body read during KV propagation cannot sit behind a 304
  for hours.

## What changes for operators

- Heartbeats POST cap 16 MiB, with a non-fatal warning past 85%, printed
  before the POST.
- Journal uploads are incremental: after the first push, about 1 POST instead
  of 65. A failed chunk, or a newest journal the dashboard does not serve,
  exits 1. superend now names a journal-upload failure instead of pointing at
  the freshness check.
- `push-reports.sh`, `push-annotations.sh` and `push-diagrams.sh` exit 1 when
  the push fails. The sync key never appears in argv, in any script (the last
  two holdouts, `sync-annotations.py` and `compute-universe-metrics.py`, now
  feed it on stdin). curl has 60 s timeouts, and `generate-research-report.py`
  gives the report push 90 s.
- `make deploy`: the smoke port must be free; a wrangler that dies mid-test
  fails; a failed `/argon.js` fetch prints a FAIL line; three ordering checks;
  a Layer 4 Atlas readback (retried once on exit 3); no more 16.3 MB v1
  re-upload; wrangler always killed on exit. The verdict line names any
  warn-only failure (extra Worker upload or shell, search index) instead of a
  clean "✅ verified and live". With no journal on disk, the deploy no longer
  dies silently in the newest-journal lookup.
- Reference docs sync up to 150,000 characters each (the guide was at 99,988
  of 100,000); `tests/push-dashboard-doc-cuts.py` fails before any doc
  outgrows its cut.
- The repo loses the studio prototype (132 files, 1.48 MB) and `universe.json`
  (now gitignored). The build fails if an Atlas term has no shared glossary
  definition.
- Worker bundle 18,994,758 to 18,563,462 B (gzip-9 6,145,616 to 5,905,863).

## Integrator steps

1. **Tag the studio before merging.** `git tag -a archive/physproof-studio
   2d86159fa -m 'physproof-studio prototype as last committed'`. That commit
   holds the final studio tree `9de251a25`; the existing `v1.0-studio` tag
   holds an older tree.
2. **Makefile wiring is already committed on this branch.** After
   `agent-mailbox-sanitized-2026-10-31` released `Makefile`, commits `3ba36258b`
   and `0a174320b` wired the round-two dashboard tests directly into `Makefile`
   (`test-dashboard` and `test`), dropping the deleted
   `scripts/tests/test_atlas_legacy_retention.py` and keeping `make test-dashboard`
   free of a build.
3. Land all round-two changes together. `dashboard/src/lib/http.js` is imported by
   `index.js`, `routes.js` and `api/atlas.js`.
4. After deploy: the first sync makes the README whole; the 16.3 MB of v1
   Atlas keys stay in production KV, unread. Deleting them is Mischa's call.

## 2026-11-01 Handoff & Final-Review Repairs (`fix3`)

After the final 4-agent adversarial review (`wak4iu0l3.output`) and the three
`fix3` repair packages (`argon`, `deploy-push`, `worker-client`) completed in
`/home/mischa/projects/PhysProof-scratch/claude-dashboard-round2-2026-10-31/fix3/`
right as Claude Code hit its weekly token limit, Gemini (`Gemini 4 Argon
(Antigravity worker)`) picked up the branch at `0a174320b89d3e165388e79c52bb3bdf800e9091`
on `gemini/dashboard-round2-2026-11-01`, applied all three `fix3` packages,
rebuilt the bundles, and verified `make test-dashboard` (`Dashboard tests green`),
`tests/deploy-verdict.py` (31/31 OK), `tests/push-dashboard-journals.py` (21/21 OK),
`tests/argon-decode.mjs` (920 checks), `tests/atlas-verdict.mjs` (38 checks),
`tests/dashboard-etag-revalidation.mjs` (10 cases), and
`tests/spa-client-regressions.mjs` (5 groups). Exact file hashes and test receipts
are recorded in `META/gemini-dashboard-round2-2026-11-01/receipt.json`.

## Evidence

All of it is in `META/claude-dashboard-round2-2026-10-31/`: the per-package
ledger with every review issue and its repair, the critic's report, route
snapshots, the test summary and the Makefile patch.

- **Route snapshot**, 190 routes against the pre-round-two baseline: 14
  change, 4 differ only by their timestamps. The 14 are exactly the packages'
  claims: the 7 SPA shells, `/api/data/` gone, the cache header on references
  and narratives (same bytes), the content type of the `/api/session/` 404,
  `/argon.js`, and `/atlas` and `/atlas/` (105,935 B). Status codes and cache
  headers are unchanged everywhere else.
- **Tests**, run one by one (the summary lists each with its exit code and
  time).
- **Failures that predate this branch:** `glossary-generation`
  (`build-glossary.py --check`: the committed `glossary.js` is stale on main)
  and `test-unified-validation.py`.

## Still open

- **Owner calls.** A paged archive for `/api/heartbeats`; deleting the v1 KV
  keys; the 24 unused theme tokens.
- **Left with a reason** (each in the ledger): the sessions blob read by every
  lite poll (worker-02), `/api/intelligence` revalidation (perf-07), the
  declaration-index hash per request (needs a meta key written by the deploy),
  Atlas's own `hashString`, the eight duplicate report shells in `shell.js`,
  and theme.js contrast tokens with no owner this round.
- **Other owners.** `NOTICE.md:33` (Scrollama); `OPERATIONS.md:63` and `:115`;
  the `end-session.sh` dashboard message; other browser tests that still use
  fixed ports.
