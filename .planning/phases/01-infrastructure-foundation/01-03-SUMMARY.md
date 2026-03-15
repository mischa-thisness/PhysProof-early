# Plan 01-03 Summary: WebSocket E2E Verification

**Status:** Complete
**Started:** 2026-03-14
**Completed:** 2026-03-14

## What was built

Verified the complete WebSocket real-time pipeline end-to-end and fixed two issues discovered during testing:

1. **DO broadcast bug** — Durable Object stubs don't support direct method calls. Fixed by routing broadcast through an internal `fetch('/broadcast')` endpoint on the DO.
2. **Event history on refresh** — SPA now fetches `/api/events` on page load so events persist across hard refreshes.

## Key changes

- `src/durable-objects/websocket-room.ts`: Added `/broadcast` POST route handler in DO's `fetch()` method
- `src/api/events.ts`: Changed `room.broadcast()` to `room.fetch('/broadcast')`
- `src/html/spa.ts`: Added `loadRecentEvents()` that fetches `/api/events` on init

## Verification results

All pipeline components verified working:
1. WebSocket connects (green indicator)
2. POST `/api/event` → KV storage + DO broadcast → browser receives in real-time
3. Events survive hard refresh (loaded from KV via `/api/events`)
4. Auth rejection works (401 without X-Sync-Key)
5. v1 dashboard unaffected

## Deviations

- 2 bugs found and fixed during verification (broadcast and history) — not in original plan but necessary for the pipeline to work correctly
- `/etc/hosts` entry needed for `gsd.physproof.thisness.us` due to Tailscale MagicDNS resolving to wrong IP locally
