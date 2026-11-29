---
name: project_dashboard_payload_cap
description: "push-dashboard.sh's 8MB self-imposed cap was ~55KB from firing; raised to 16MB — the durable fix is splitting the monolith, not raising the number"
metadata: 
  node_type: memory
  type: project
  originSessionId: 14a999bb-3fd1-4c56-821b-f5b3649bf460
  modified: 2026-07-26T20:12:43.955Z
---

**s738-adjacent (2026-07-26)** — `scripts/push-dashboard.sh` builds ONE monolithic
JSON payload for `/api/sync` and fails it above a **self-imposed** cap. The real
Cloudflare KV value limit is 25MB; the script's cap was 8MB "as a safety net".

The payload had quietly grown to **~8.33MB — about 55KB of headroom**. It was
therefore set to fire on whatever landed next, regardless of merit: 30 `@dashboard`
graph annotations (~85KB of `.sorry-db`) tripped it with
`❌ Payload too large (8411568 bytes > 8MB). Truncate CLAUDE.md or sorry-db.`

**Raised 8MB → 16MB** (still 9MB under the KV ceiling). Deleting live content to
fit a self-imposed number would have been the dishonest fix — nothing in the
payload was stale.

**THE CAPS ARE A MATCHED PAIR — raise BOTH or neither.** The script's cap is
mirrored by a server-side one in `dashboard/src/api/routes.js` at the
`/api/sync` POST (`rawBody.length > N * 1024 * 1024`). Raising only the client
side converts a clean, instant local failure into `❌ Sync failed (HTTP 413):
{"error":"Request too large"}` **after** a multi-minute upload. I did exactly
that on the first attempt. Both are now 16 MiB. The server change is worker
CODE, so it needs `make deploy` — `push-dashboard.sh` alone will not apply it.

**Composition (measure before trimming):** `sorry_db` ~2.6MB, `heartbeats` ~1.9MB,
plus docs/narratives/references/briefing (briefing capped at 500KB).

**Do NOT "optimize" by dropping `heartbeats` from the payload.** It looks like
pure duplication — `sync-heartbeats.sh` POSTs the same data straight to
`/api/heartbeats`, and the dashboard reads heartbeats ONLY from that endpoint
(zero `appData.heartbeats` reads in shell.js). But `routes.js` `/api/sync` has a
`if (body.heartbeats) … put("heartbeats", …)` branch: the sync payload is a
deliberate second writer of the same KV key. Removing it deletes a fallback.

**How to apply:** when the 16MB net is next approached, split the monolith into
per-key syncs (heartbeats is the largest separable block) rather than raising the
number again — the client fetches this payload whole, so size is also a load-time
cost. Note the sync takes minutes at this size; run it with `run_in_background`
(a foreground call will hit the tool timeout). Needs `PHYSPROOF_DASH_URL` set
explicitly — see [[feedback_push_dashboard_url]] and [[feedback_deploy_vs_push]]
(data-only changes use this script; code changes need `make deploy`).
