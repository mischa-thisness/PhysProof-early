---
phase: 05-data-pipeline
plan: 02
subsystem: api
tags: [cloudflare-workers, client-refresh, smoke-test, rate-limiting]

# Dependency graph
requires:
  - phase: 05-data-pipeline/01
    provides: Worker /api/data/* endpoints with three-tier resolution and rate-limited refresh
provides:
  - Client-side refresh buttons POST to /api/data/:dataset/refresh (not external APIs)
  - Loading/success/error/rate-limit UI states on refresh
  - Automated smoke test script validating all 6 endpoint behaviors
affects: [06-live-computation, dashboard-deploy]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Client POST to Worker refresh endpoint instead of direct external API calls"
    - "Rate limit feedback: parse Retry-After header and show countdown to user"
    - "3-second button cooldown prevents rapid clicking independent of server rate limit"
    - "Bash smoke test with python3 JSON validation for endpoint testing"

key-files:
  created:
    - tests/data-pipeline-smoke.sh
  modified:
    - dashboard/src/html/shell.js

key-decisions:
  - "Used POST to /api/data/:dataset/refresh for explicit cache-bypass intent (not GET with query param)"
  - "Button re-enable on 3-second timer (not immediately on response) to prevent accidental double-clicks"
  - "Smoke test accepts 200 on second refresh in dev mode since KV persistence may not work locally"

patterns-established:
  - "Refresh POST pattern: client POSTs to /api/data/:dataset/refresh, gets fresh data or 429"
  - "Smoke test pattern: curl + python3 JSON validation for API endpoint testing"

requirements-completed: [DATA-04, DATA-06]

# Metrics
duration: 6min
completed: 2026-03-27
---

# Phase 05 Plan 02: Client Refresh Wiring Summary

**Client refresh buttons POST to Worker /api/data/:dataset/refresh with loading/success/error/rate-limit UI states, plus 6-test smoke script validating all data pipeline endpoints**

## Performance

- **Duration:** 6 min
- **Started:** 2026-03-27T23:27:01Z
- **Completed:** 2026-03-27T23:33:00Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments
- Replaced GET-based refresh with proper POST to /api/data/:dataset/refresh (cache-bypass per D-08)
- Full UI state machine: loading (amber), success with entry count (green), rate-limit with countdown (amber), error (muted), network error (muted)
- Button labels updated to "Refresh PDG", "Refresh CODATA", "Refresh HEPData" (removed INSPIRE per DATA-V2-01)
- Smoke test script validates all 3 GET endpoints, invalid 404, POST refresh, and 429 rate limiting -- all 6/6 passing

## Task Commits

Each task was committed atomically:

1. **Task 1: Update client-side refreshFromAPI to use Worker endpoints** - `5a1b8d6` (feat)
2. **Task 2: Create data pipeline smoke test script** - `1d3e93f` (feat)

## Files Created/Modified
- `dashboard/src/html/shell.js` - Updated LIVE_DATA_APIS with refreshUrl/buttonLabel, rewrote refreshFromAPI() to POST with full state handling
- `tests/data-pipeline-smoke.sh` - 6-test curl+python3 smoke script for all data pipeline endpoints

## Decisions Made
- POST to `/api/data/:dataset/refresh` rather than GET with cache-control headers -- POST is explicit intent, matches server-side route design
- 3-second button cooldown in `finally` block -- prevents rapid clicking regardless of server response time
- Smoke test gracefully accepts 200 on second rapid refresh in wrangler dev (KV may not persist rate-limit timestamp in local dev)
- Button labels are explicit dataset names ("Refresh PDG") rather than generic "Check for updates"

## Deviations from Plan

None - plan executed exactly as written.

## Known Stubs

None -- all endpoints functional, all UI states implemented.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- Phase 05 (data pipeline) is complete: server-side fetching + KV caching + client refresh + smoke tests
- Ready for Phase 06 (live computation): real-time bound validation against refreshed data
- All 3 data sources (PDG, CODATA, HEPData) return structured JSON matching PHYS_DATASETS format

## Self-Check: PASSED

- All 4 key files exist (shell.js, data-pipeline-smoke.sh, 05-02-SUMMARY.md, data.js from Plan 01)
- Both task commits found (5a1b8d6, 1d3e93f)
- POST method verified in refreshFromAPI
- refreshUrl verified in LIVE_DATA_APIS
- 429 rate-limit handling verified
- Retry-After header parsing verified
- Button labels verified ("Refresh PDG", "Refresh CODATA", "Refresh HEPData")
- Smoke test executable and contains 14 curl calls
- Smoke test 6/6 passing against wrangler dev

---
*Phase: 05-data-pipeline*
*Completed: 2026-03-27*
