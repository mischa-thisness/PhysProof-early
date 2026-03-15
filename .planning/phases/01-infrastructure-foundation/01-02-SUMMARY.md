---
phase: 01-infrastructure-foundation
plan: 02
subsystem: infra
tags: [bash, python, sorry-scanner, event-pipeline, kv-seeding, lean-parser]

# Dependency graph
requires:
  - phase: 01-01
    provides: Deployed v2 Worker with /api/state and /api/event endpoints, KV namespace, X-Sync-Key auth
provides:
  - Independent sorry scanner that extracts sorrys, dependency edges, and proof bodies from PhysProof/*.lean
  - Event emission script for real-time activity streaming to v2 dashboard
  - KV seeding script that populates dashboard with current sorry-db state
  - Complete data pipeline from Lean source files to deployed v2 dashboard
affects: [03-websocket-integration, 02-dependency-graph, 04-live-feed]

# Tech tracking
tech-stack:
  added: []
  patterns: [bash-python-embedded-scanner, fire-and-forget-curl, dns-resolve-cloudflare, env-file-loading]

key-files:
  created:
    - dashboard-v2/scripts/scan.sh
    - dashboard-v2/scripts/emit.sh
    - dashboard-v2/scripts/seed.sh
  modified: []

key-decisions:
  - "Scanner extracts 153 sorrys (vs v1's 139 open) -- difference is v2 counts all sorry-containing declarations without filtering by status"
  - "Scanner captures 212 proved theorem bodies (> 3 lines, capped at 2KB each) for proof showcase"
  - "58 dependency edges extracted from PhysProof internal imports for D3 graph rendering"
  - "emit.sh uses UTC ISO timestamps (datetime.now(timezone.utc)) for consistency with Worker"

patterns-established:
  - "Scanner pattern: bash wrapper with embedded Python, JSON to stdout, summary to stderr"
  - "DNS resolution: dig @1.1.1.1 + curl --resolve to bypass local DNS overrides"
  - "Phase classification: files grouped by top-level directory (Analysis, Geometry, Physics/Classical, etc.)"
  - "Annotation preservation: v2 scanner reads .sorry-db to carry forward description/strategy/difficulty"

requirements-completed: [INFRA-03, INFRA-04, RT-03]

# Metrics
duration: 3min
completed: 2026-03-15
---

# Phase 1 Plan 2: Sorry Scanner + Event Pipeline Summary

**Standalone sorry scanner with dependency edges and proof bodies, event emission script, and KV seeding -- 153 sorrys, 58 edges, 212 proofs now live at gsd.physproof.thisness.us**

## Performance

- **Duration:** 3 min
- **Started:** 2026-03-15T02:27:23Z
- **Completed:** 2026-03-15T02:30:54Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments
- Created v2 sorry scanner that independently reads PhysProof/*.lean files and extracts sorry entries, dependency edges (import relationships), and proved theorem bodies
- Created fire-and-forget event emission script with full v2 event taxonomy (13 event types)
- Seeded production KV with real data: 153 sorrys, 58 edges, 212 proofs -- dashboard shows actual PhysProof state immediately
- Complete data pipeline established: local Lean files -> scanner -> v2 API -> KV -> dashboard

## Task Commits

Each task was committed atomically:

1. **Task 1: Create sorry scanner** - `047c3f8` (feat)
2. **Task 2: Create emit and seed scripts** - `3565346` (feat)

## Files Created/Modified
- `dashboard-v2/scripts/scan.sh` - Standalone sorry/proof scanner with dependency edge extraction, embedded Python, JSON output + API POST
- `dashboard-v2/scripts/emit.sh` - Fire-and-forget event emission to v2 API with full event taxonomy
- `dashboard-v2/scripts/seed.sh` - First-deploy KV seeding script that runs scanner and populates dashboard

## Decisions Made
- Scanner counts 153 sorry-containing declarations (slightly more than v1's 139 because v2 includes all declarations with sorry tokens, not just those with specific status)
- Proved theorem bodies capped at 2KB each and minimum 3 lines to exclude trivial #check wrappers
- Phase classification uses top-level directory names (Analysis, Geometry, Algebra, Physics/Classical, Physics/Quantum, Physics/QFT, Foundations, Targets)
- emit.sh uses UTC timestamps for consistency with Worker-side received_at timestamps

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None.

## User Setup Required
None - scripts use existing .env configuration (PHYSPROOF_V2_URL and PHYSPROOF_SYNC_KEY already set from Plan 01-01).

## Next Phase Readiness
- Data pipeline complete: scanner produces sorry/edge/proof data, emit pushes live events, seed populates KV
- Ready for Plan 01-03 (WebSocket end-to-end integration verification)
- Dashboard at gsd.physproof.thisness.us/api/state returns 153 sorrys and 58 edges
- All three scripts are self-contained in dashboard-v2/scripts/ with zero v1 coupling

## Self-Check: PASSED

All 3 created files verified present. All 2 task commits verified in git log.

---
*Phase: 01-infrastructure-foundation*
*Completed: 2026-03-15*
