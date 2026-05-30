# Journal-push HTTP 500 diagnosis (session 576, 2026-05-30)

User asked: "look into the 30 failed journal pushes" — from the THE WORK modal
deploy, which ended with `⚠ Pushed 471/501 journals (30 failed)` and
`⚠ Chunk 24/34 failed (HTTP 500)` / `⚠ Chunk 28/34 failed (HTTP 500)`.

## Where the code lives
- **Client push**: a Python heredoc inside `scripts/push-dashboard.sh`
  lines 769–948 (NOT a separate push-journals.sh — that file does not exist).
  - Globs `JOURNAL/session-*.md`, builds entries {session_id, goal, markdown,
    sorrys_proved, svg}, chunks them `CHUNK_SIZE=15`, POSTs each chunk to
    `<dash>/api/session` via curl, **`PARALLEL_WORKERS=8`** through a
    ThreadPoolExecutor (`_push_one_chunk`). 30 failed = exactly 2 chunks × 15.
- **Server handler**: `dashboard/src/api/routes.js` lines 406–460,
  `POST /api/session`:
  1. 4 MB body cap → 413 (not our case; we got 500 not 413).
  2. `JSON.parse(rawBody)`.
  3. **`const sessions = await env.PHYSPROOF.get("sessions","json") || []`**
     — reads the ONE shared `sessions` KV key.
  4. merge entries, dedupe, sort.
  5. **`await env.PHYSPROOF.put("sessions", JSON.stringify(deduped.slice(-100)))`**
     — writes the ONE shared key back.

## Root cause (high confidence)
Every chunk does **read-modify-write on the single `"sessions"` KV key**, and
8 chunks run concurrently. Two failure modes, both from that design:

1. **HTTP 500s (the visible symptom).** Cloudflare KV limits writes to the
   **same key to ~1 per second**. 8 parallel `put("sessions")` calls burst far
   over that; the throttled `put()`s reject, the Worker has no try/catch around
   the KV write, the exception propagates → **HTTP 500**. Which 2 of 34 chunks
   lose the race is timing-dependent, so re-running will likely fail on
   *different* chunks, not the same ones → this is **not content-specific**, it
   is a concurrency/rate-limit collision.
2. **Silent lost updates (worse, hidden).** Even the chunks that return 200 can
   clobber each other: chunk A reads {…}, chunk B reads the same stale {…},
   A writes {…}+A, B writes {…}+B (A's additions gone). KV is last-write-wins
   per key with no transactions. So "471 pushed" (client counts HTTP 200s) can
   overstate what actually persisted. The `slice(-100)` + dedupe only partially
   mask this.

So the 30 failures are a **transient symptom of a real architectural bug**:
parallel writers to a single KV key. Journals themselves are SAFE — they live in
`JOURNAL/*.md` locally and in git. This is a KV-sync issue, not data loss.

## DISCREPANCY — RESOLVED (was a false alarm)
An interim note worried that local journals were 178 vs the deploy's 501.
RESOLVED: the 178 was a GARBLED TOOL READ during a flaky-output window, not
reality. Re-checked clean: `glob('JOURNAL/session-*.md')` = **501**,
`ls JOURNAL/session-*.md | wc -l` = **501**, `git status --short JOURNAL/` shows
only `activity.log` modified (no deletions). No data loss; 34 chunks × 15 = 501
is correct. Chunks 24 (~211 KB) and 28 (~181 KB) are normal-sized, far under the
2 MB cap — confirming the 500 is NOT size-related (a too-big body returns 413).

## Fix options (PROPOSE to user — outward-facing, do not unilaterally deploy)
Ranked:
1. **Serialize the shared-key write** (smallest, safest): set
   `PARALLEL_WORKERS=1` for the journal push, OR keep parallel payload-prep but
   funnel the POSTs so only one writes the `sessions` key at a time. Cost: ~12–34
   sequential writes ≈ 1/sec each. Eliminates both 500s AND lost updates.
2. **Client retry-with-backoff** on failed chunks (handles the transient 500 but
   NOT the lost-update race) — complement, not a substitute.
3. **Server-side: per-session KV keys** (`session:<id>`) instead of one blob —
   removes the shared-key contention entirely and is the correct long-term shape,
   but touches the read path (`/api/state`, `/api/sessions`) too. Bigger refactor.
4. **Server-side bulk endpoint that does ONE get + ONE put for the whole set**
   (push all sessions in a single request, no chunking) — but the 4 MB cap /
   2 MB request limit is why chunking exists; would need the 25 MB KV value
   limit headroom check.

Recommended: **#1 (serialize)** as the minimal correct fix; note #3 as the real
architectural answer for later. NOTE: #1 is a CLIENT-only change
(`push-dashboard.sh PARALLEL_WORKERS`) — it needs NO worker deploy; it takes
effect on the next `make sync`/`make deploy` journal push. Retry (#2) alone is
INSUFFICIENT here: it masks the 500 but not the silent lost-update clobber, so
correctness requires workers=1 regardless.

## APPLIED (s576)
- `scripts/push-dashboard.sh`: `PARALLEL_WORKERS = 8 → 1` with a note. Local,
  reversible, no deploy. Fixes both the 500s and the lost-update race.
- NOT done (user's call — outward-facing): re-running the journal push to restore
  the 30 currently-missing-from-KV journals on the live dashboard, and the
  optional server-side hardening (#3/#4). The 30 journals are safe in git +
  JOURNAL/; the live /api/sessions list is just missing them until a re-push.
  To verify the fix + restore them: `make sync` (data-only) then
  `curl <dash>/api/sessions | jq .count` should approach the local count.

## Verify-the-fix recipe
After any change: re-run the journal push alone and confirm `0 failed`, then
`curl <dash>/api/sessions` and check `count` matches local journal count (catches
the lost-update bug, which a green push alone would not).
