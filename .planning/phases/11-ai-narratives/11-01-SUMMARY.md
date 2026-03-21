---
phase: 11-ai-narratives
plan: 01
subsystem: tooling
tags: [anthropic, claude-opus, narrative-generation, python, makefile]

# Dependency graph
requires:
  - phase: 09-reference-scanning
    provides: ".references-db JSON with typed references per file"
  - phase: 10-dashboard-polish
    provides: "Dashboard reference rendering in detail panel"
provides:
  - "generate-narratives.py script calling Claude Opus 4.6 per file"
  - "make narratives standalone Makefile target"
  - ".narratives-db JSON cache with hash-based invalidation"
affects: [11-02-dashboard-integration]

# Tech tracking
tech-stack:
  added: [urllib.request (stdlib), hashlib (stdlib)]
  patterns: [dotenv-style .env loading, SHA-256 input hash caching, layered narrative prompt]

key-files:
  created: [scripts/generate-narratives.py]
  modified: [Makefile, .gitignore]

key-decisions:
  - "Used urllib.request instead of requests library -- zero external dependencies"
  - "Layered 4-part narrative prompt: accessible hook, technical context, experimental connection, formalization status"
  - "SHA-256 hash of references + sorry summary for cache invalidation (16-char truncation)"

patterns-established:
  - "Narrative generation as standalone command independent of session pipeline"
  - "Hash-based caching for expensive API calls across runs"

requirements-completed: [REF-06, REF-07]

# Metrics
duration: 3min
completed: 2026-03-21
---

# Phase 11 Plan 01: AI Narrative Generation Summary

**Claude Opus 4.6 narrative generator with hash-based caching, standalone `make narratives` target, and layered scientific prompt (hook, context, experiment, status)**

## Performance

- **Duration:** 3 min
- **Started:** 2026-03-21T00:05:07Z
- **Completed:** 2026-03-21T00:08:37Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments
- Created generate-narratives.py that reads .references-db + .sorry-db and calls Claude Opus 4.6 to produce layered scientific narratives per file
- Added `make narratives` target completely independent of `make end` pipeline (REF-07)
- Implemented SHA-256 hash-based caching so re-runs skip unchanged files
- Supports --dry-run mode for validation without API calls

## Task Commits

Each task was committed atomically:

1. **Task 1: Create generate-narratives.py script** - `cde850e` (feat)
2. **Task 2: Add Makefile target and .gitignore entry** - `a11734b` (chore)

## Files Created/Modified
- `scripts/generate-narratives.py` - Narrative generation script using Anthropic Messages API (urllib, no SDK)
- `Makefile` - Added narratives to .PHONY, help section, and target definition
- `.gitignore` - Added .narratives-db and .narratives-db.tmp

## Decisions Made
- Used urllib.request from stdlib instead of the requests library or anthropic SDK -- keeps the script dependency-free
- Retry logic uses 5s/15s delays on 429 and 5xx status codes (2 retries max)
- Docstring extraction concatenates unique body/description/desc fields from .sorry-db entries per file

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None

## User Setup Required

**External service requires manual configuration.** Before running `make narratives`:
- Set `ANTHROPIC_API_KEY` in `.env` file (format: `ANTHROPIC_API_KEY=sk-ant-...`)
- Get key from: https://console.anthropic.com/settings/keys -> Create Key
- Verify with: `python3 scripts/generate-narratives.py --dry-run`

## Next Phase Readiness
- .narratives-db output ready for dashboard integration (Plan 02)
- Dashboard push-dashboard.sh needs .narratives-db added to sync payload
- Detail panel rendering needs narrative text section above reference badges

## Self-Check: PASSED

- scripts/generate-narratives.py: FOUND
- 11-01-SUMMARY.md: FOUND
- Commit cde850e: FOUND
- Commit a11734b: FOUND

---
*Phase: 11-ai-narratives*
*Completed: 2026-03-21*
