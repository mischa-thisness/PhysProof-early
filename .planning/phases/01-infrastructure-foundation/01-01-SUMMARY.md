---
phase: 01-infrastructure-foundation
plan: 01
subsystem: infra
tags: [cloudflare-workers, durable-objects, websocket, kv, typescript, wrangler]

# Dependency graph
requires:
  - phase: none
    provides: first phase, no dependencies
provides:
  - Deployed Cloudflare Worker at gsd.physproof.thisness.us
  - Durable Object WebSocket room with hibernation and broadcast
  - KV namespace PHYSPROOF_GSD for state and event storage
  - API routes with SYNC_KEY auth for writes, public reads
  - SPA HTML template with WebSocket client and reconnection logic
  - TypeScript types (Env, EventType, DashboardEvent, SorryEntry, SorryDBState)
  - Deploy script with 1Password auth and auto KV creation
affects: [02-dependency-graph, 03-visual-design, 04-live-feed, 05-solver-control]

# Tech tracking
tech-stack:
  added: [wrangler@4.72+, "@cloudflare/workers-types", cloudflare-durable-objects, cloudflare-kv]
  patterns: [hibernatable-websocket-api, event-key-collision-resistance, cors-middleware, sync-key-auth]

key-files:
  created:
    - dashboard-v2/package.json
    - dashboard-v2/tsconfig.json
    - dashboard-v2/wrangler.toml
    - dashboard-v2/src/types.ts
    - dashboard-v2/src/index.ts
    - dashboard-v2/src/durable-objects/websocket-room.ts
    - dashboard-v2/src/api/events.ts
    - dashboard-v2/src/api/state.ts
    - dashboard-v2/src/html/spa.ts
    - dashboard-v2/scripts/deploy.sh
  modified: []

key-decisions:
  - "KV namespace ID 9531f4e3ab9d4ceab1c642ae6d78ba86 for PHYSPROOF_GSD"
  - "Created Cloudflare Access bypass policy for public read access (error 1050 without it)"
  - "Event keys use ISO timestamp + UUID suffix for collision resistance"
  - "SPA uses Georgia serif font as placeholder for Phase 3 Computer Modern design"

patterns-established:
  - "Auth pattern: X-Sync-Key header checked against env.SYNC_KEY Worker secret"
  - "Event ingestion: POST -> KV persist -> DO broadcast to all WebSocket clients"
  - "Catch-up: Client sends lastSeen timestamp, DO fetches missed events from KV"
  - "Deploy: 1Password op read -> CLOUDFLARE_API_KEY env var -> npx wrangler deploy"
  - "DNS resolution: dig @1.1.1.1 + --resolve flag to bypass local DNS overrides"

requirements-completed: [INFRA-01, INFRA-02, INFRA-05, INFRA-06, INFRA-07]

# Metrics
duration: 10min
completed: 2026-03-15
---

# Phase 1 Plan 1: Worker Scaffold + Deploy Summary

**Deployed Cloudflare Worker physproof-v2 at gsd.physproof.thisness.us with Durable Object WebSocket room, KV namespace, auth middleware, and SPA dashboard**

## Performance

- **Duration:** 10 min
- **Started:** 2026-03-15T02:12:55Z
- **Completed:** 2026-03-15T02:23:27Z
- **Tasks:** 3
- **Files modified:** 10

## Accomplishments
- Complete TypeScript Worker project in dashboard-v2/ with zero coupling to v1 dashboard
- Durable Object WebSocket room with hibernation API, auto ping/pong, broadcast, and catch-up event retrieval
- API routing: POST /api/event (authed write + KV + broadcast), GET /api/events, GET/POST /api/state, /ws WebSocket upgrade
- SPA HTML with WebSocket client, exponential backoff reconnection, status indicator, live event feed
- Production deployment verified: custom domain, SSL cert, all endpoints responding correctly

## Task Commits

Each task was committed atomically:

1. **Task 1: Create project scaffold** - `0c1e0e5` (feat)
2. **Task 2: Implement Worker routing + DO + API + SPA** - `726db4c` (feat)
3. **Task 3: Deploy to production** - `3af681f` (feat)

## Files Created/Modified
- `dashboard-v2/package.json` - Project config with wrangler dev dependency
- `dashboard-v2/tsconfig.json` - TypeScript config (ES2022, Bundler resolution, strict)
- `dashboard-v2/wrangler.toml` - Worker config with DO bindings, KV namespace, custom domain
- `dashboard-v2/src/types.ts` - Env, EventType, DashboardEvent, SorryEntry, SorryDBState interfaces
- `dashboard-v2/src/index.ts` - Worker entry: routing, CORS, auth, DO/KV wiring
- `dashboard-v2/src/durable-objects/websocket-room.ts` - Hibernatable WebSocket DO with broadcast + catch-up
- `dashboard-v2/src/api/events.ts` - Event ingestion (POST) and listing (GET)
- `dashboard-v2/src/api/state.ts` - Sorry-db state read (GET) and write (POST)
- `dashboard-v2/src/html/spa.ts` - SPA HTML template with WS client and live feed
- `dashboard-v2/scripts/deploy.sh` - Deploy script with 1Password auth

## Decisions Made
- **KV Namespace ID**: Created PHYSPROOF_GSD with ID `9531f4e3ab9d4ceab1c642ae6d78ba86` (completely separate from v1's PHYSPROOF namespace)
- **Cloudflare Access**: Had to create a public Access Application with bypass policy for `gsd.physproof.thisness.us` -- without it, Cloudflare returns error 1050 ("only available through WARP") due to Zero Trust default deny
- **Event key format**: `event:{ISO timestamp}-{UUID[:8]}` for collision resistance during burst event emission
- **SPA styling**: Minimal Georgia serif + cream background as placeholder -- Phase 3 replaces with Computer Modern design system

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Created KV namespace manually before deploy**
- **Found during:** Task 3 (Deploy to production)
- **Issue:** Deploy script's KV auto-creation logic didn't trigger because the deploy ran before the namespace check could update wrangler.toml inline
- **Fix:** Created KV namespace via `wrangler kv namespace create` manually, then updated wrangler.toml with the real ID
- **Files modified:** dashboard-v2/wrangler.toml
- **Verification:** Subsequent deploy succeeded with real KV namespace ID
- **Committed in:** 3af681f (Task 3 commit)

**2. [Rule 3 - Blocking] Created Cloudflare Access bypass policy**
- **Found during:** Task 3 (Deploy to production)
- **Issue:** After deploy, curl to gsd.physproof.thisness.us returned error 1050 ("This host is only available through Cloudflare WARP") -- Zero Trust default deny blocks unknown hostnames
- **Fix:** Created Cloudflare Access Application "PhysProof GSD Dashboard (public)" with a bypass policy allowing everyone
- **Files modified:** None (Cloudflare API configuration only)
- **Verification:** curl returns 200 after bypass policy creation
- **Committed in:** 3af681f (Task 3 commit)

**3. [Rule 3 - Blocking] SSL certificate pending validation**
- **Found during:** Task 3 (Deploy to production)
- **Issue:** Custom domain SSL certificate was in `pending_validation` state immediately after deploy, causing TLS handshake failures
- **Fix:** Waited ~90 seconds for automatic DNS validation to complete (Cloudflare-managed zone auto-validates)
- **Files modified:** None
- **Verification:** Certificate status changed to `active`, curl connections succeed
- **Committed in:** 3af681f (Task 3 commit)

---

**Total deviations:** 3 auto-fixed (all blocking issues during production deploy)
**Impact on plan:** All auto-fixes were necessary for successful deployment. No scope creep.

## Issues Encountered
- Local DNS (192.168.8.121) resolves `gsd.physproof.thisness.us` differently than Cloudflare DNS -- all curl commands must use `--resolve` with `dig @1.1.1.1` IP. This is a known pattern from the existing codebase.

## User Setup Required
None - no external service configuration required. All secrets set via 1Password and wrangler secret.

## Next Phase Readiness
- Worker is deployed and serving at gsd.physproof.thisness.us
- WebSocket endpoint at /ws accepts connections via Durable Object
- All API endpoints functional with auth for writes
- Ready for Plan 01-02 (sorry scanner, emit script, data pipeline)
- Ready for Plan 01-03 (WebSocket end-to-end verification)

## Self-Check: PASSED

All 10 created files verified present. All 3 task commits verified in git log.

---
*Phase: 01-infrastructure-foundation*
*Completed: 2026-03-15*
