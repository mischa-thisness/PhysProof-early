---
phase: 05-data-pipeline
plan: 01
subsystem: api
tags: [cloudflare-workers, kv-cache, pdg-api, nist-codata, hepdata, data-pipeline]

# Dependency graph
requires:
  - phase: 04-testableprediction-generalization
    provides: TestablePrediction typeclass and data view infrastructure
provides:
  - Three /api/data/* endpoints (pdg, codata, hepdata) returning structured JSON
  - Three-tier data resolution (live API > KV cache > bundled fallback)
  - KV caching with tiered TTLs (30d/90d/7d)
  - Bundled data module (dashboard/src/lib/bundled-data.js)
  - Rate-limited refresh endpoint (POST /api/data/:dataset/refresh)
affects: [05-02-client-refresh, 06-live-computation, dashboard-deploy]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Three-tier data resolution: live > cached > bundled"
    - "KV cache-through with metadata and tiered TTLs"
    - "Rate limiting via KV timestamp entries"
    - "Server-proxied external API calls (no client-side CORS issues)"
    - "Template interpolation to inject server-side data into client HTML"

key-files:
  created:
    - dashboard/src/lib/bundled-data.js
    - dashboard/src/api/data.js
  modified:
    - dashboard/src/api/routes.js
    - dashboard/src/html/shell.js

key-decisions:
  - "Kept PHYS_DATASETS inline in client-side template via JSON.stringify injection rather than dynamic client-side fetch -- ensures data view works immediately without API call"
  - "Updated LIVE_DATA_APIS to point to Worker /api/data/ endpoints instead of raw external APIs"
  - "CODATA filter returns ~84 constants (all matching entries) rather than limiting to exact 20 -- more useful for the data view"
  - "HEPData search uses CHSH Bell test query as primary, falls back to bundled bellTests data"
  - "Fixed duplicate 404 return bug at end of routes.js"

patterns-established:
  - "Data module extraction: large data objects in template literals extracted to importable ES modules"
  - "Cache-through pattern: resolveData(env, dataset, forceRefresh) with three tiers"
  - "PDG API serialization: 600ms delays between requests to respect rate limit"

requirements-completed: [DATA-01, DATA-02, DATA-03, DATA-05, DATA-06]

# Metrics
duration: 10min
completed: 2026-03-27
---

# Phase 05 Plan 01: Data Pipeline Summary

**Three Worker API endpoints (/api/data/pdg, /api/data/codata, /api/data/hepdata) with three-tier resolution (live API > KV cache > bundled), tiered TTLs, and rate-limited refresh**

## Performance

- **Duration:** 10 min
- **Started:** 2026-03-27T23:11:42Z
- **Completed:** 2026-03-27T23:22:00Z
- **Tasks:** 2
- **Files modified:** 4

## Accomplishments
- Server-side data pipeline fetching live physics data from PDG REST API, NIST/CODATA, and HEPData
- Three-tier cache-through resolution: upstream API fetch, KV cache with tiered TTLs (30d/90d/7d), bundled fallback
- Extracted PHYS_DATASETS and MASSGAP_PIPELINE into shared bundled-data.js module (single source of truth)
- Replaced opaque no-cors HEAD requests with real Worker-proxied data fetching
- All endpoints verified working via wrangler dev (pdg: 10 entries, codata: 84 entries, hepdata: 10 entries)

## Task Commits

Each task was committed atomically:

1. **Task 1: Extract bundled data and create data handler module** - `8d818c2` (feat)
2. **Task 2: Wire data routes into Worker and verify endpoints** - `b75d686` (feat)

## Files Created/Modified
- `dashboard/src/lib/bundled-data.js` - Extracted PHYS_DATASETS and MASSGAP_PIPELINE as importable ES module
- `dashboard/src/api/data.js` - Three fetchers (PDG, CODATA, HEPData), cache-through resolution, rate limiting
- `dashboard/src/api/routes.js` - Added /api/data/* route delegation, fixed duplicate 404 return
- `dashboard/src/html/shell.js` - Template interpolation for bundled data, updated refreshFromAPI and LIVE_DATA_APIS

## Decisions Made
- Used template interpolation (`${JSON.stringify(BUNDLED_DATA)}`) to inject server-side data module into client HTML template literal, avoiding data duplication while keeping the data view working without API calls
- CODATA endpoint returns all matching constants (~84) rather than limiting to exact 20 -- provides richer data for the data view
- PDG API calls are serialized with 600ms delays (6 calls = ~3.6s minimum) to respect their <2 req/s rate limit
- Fixed a pre-existing bug: duplicate `return new Response("Not found", ...)` at the end of routes.js

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Template literal architecture prevents ES module imports in client code**
- **Found during:** Task 1 (shell.js modification)
- **Issue:** Plan specified `import { BUNDLED_DATA } from '../lib/bundled-data.js'` in shell.js, but PHYS_DATASETS lives inside a template literal served as client-side HTML -- ES module imports don't work there
- **Fix:** Used template interpolation `${JSON.stringify(BUNDLED_DATA)}` to inject the data from the server-side module into the client HTML at build time
- **Files modified:** dashboard/src/html/shell.js
- **Verification:** esbuild bundles cleanly, data view renders correctly

**2. [Rule 3 - Blocking] Missing styles/data.js in worktree**
- **Found during:** Task 1 (esbuild verification)
- **Issue:** `dashboard/src/styles/data.js` existed in main repo but was untracked, not present in worktree
- **Fix:** Copied from main repo and included in commit
- **Files modified:** dashboard/src/styles/data.js
- **Verification:** esbuild bundles without errors

**3. [Rule 1 - Bug] Duplicate 404 return in routes.js**
- **Found during:** Task 2 (routes.js modification)
- **Issue:** Two identical `return new Response("Not found", ...)` at lines 509-511 -- second was unreachable code
- **Fix:** Removed duplicate, placed data route delegation before the single remaining 404
- **Files modified:** dashboard/src/api/routes.js
- **Verification:** All routes work correctly via wrangler dev

---

**Total deviations:** 3 auto-fixed (2 blocking, 1 bug)
**Impact on plan:** All auto-fixes necessary for correct execution. No scope creep. The template interpolation approach is actually cleaner than the plan's import approach since it avoids data duplication.

## Issues Encountered
- PDG API first-fetch takes ~15 seconds (6 serialized requests with 600ms delays). This is by design to respect rate limits. Subsequent requests return from KV cache in <10ms.

## Known Stubs
None -- all endpoints return real data (live or bundled fallback).

## User Setup Required
None - no external service configuration required. The existing PHYSPROOF KV namespace is reused with data: key prefixes.

## Next Phase Readiness
- All three data endpoints ready for client-side integration (Plan 02)
- POST /api/data/:dataset/refresh endpoint ready for client refresh buttons
- Rate limiting operational (1 refresh per dataset per minute)
- Bundled data module available for import by future modules

## Self-Check: PASSED

- All 5 key files exist
- Both task commits found (8d818c2, b75d686)
- BUNDLED_DATA export verified in bundled-data.js
- handleDataRequest export verified in data.js
- handleDataRequest import verified in routes.js
- BUNDLED_DATA template interpolation verified in shell.js
- Inline PHYS_DATASETS definition confirmed removed from shell.js

---
*Phase: 05-data-pipeline*
*Completed: 2026-03-27*
