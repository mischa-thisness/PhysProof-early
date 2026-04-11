---
phase: 09-deployment-any-repo-support
plan: 03
subsystem: infra
tags: [docker, buildkit, lean4, olean-cache, docker-compose, multi-stage-build]

# Dependency graph
requires:
  - phase: 09-01
    provides: "Initial Dockerfiles and docker-compose.yml for 3-service architecture"
provides:
  - "BuildKit-optimized Dockerfile.studio with cache mounts for cargo registry/git/target"
  - "Parameterized Dockerfile.lean4 with LEAN_VERSION build arg and olean cache validation"
  - "Production docker-compose.yml with parallel startup, demo-repo volume, named volumes"
  - "entrypoint-lean4.sh cache sentinel script for olean version mismatch detection"
affects: [09-04]

# Tech tracking
tech-stack:
  added: [buildkit-cache-mounts]
  patterns: [cache-sentinel-validation, parallel-service-startup, named-docker-volumes]

key-files:
  created:
    - dashboard/.planning/physproof-studio/docker/entrypoint-lean4.sh
  modified:
    - dashboard/.planning/physproof-studio/docker/Dockerfile.studio
    - dashboard/.planning/physproof-studio/docker/Dockerfile.lean4
    - dashboard/.planning/physproof-studio/docker/Dockerfile.agent
    - dashboard/.planning/physproof-studio/docker-compose.yml

key-decisions:
  - "Parallel startup: removed depends_on from studio for D-04 60s cold start target"
  - "lean4 /repo mount changed to :rw for lake build/cache get compatibility (Pitfall 6)"
  - "demo-repo volume shared across all 3 services: studio writes, agent reads :ro"
  - "Cache sentinel pattern: compare lean-toolchain to .cache-version file, refresh on mismatch"

patterns-established:
  - "BuildKit cache mounts: --mount=type=cache for cargo registry, git, and target directories"
  - "Cache sentinel validation: entrypoint script compares toolchain version to cached sentinel"
  - "Named Docker volumes with explicit names for cross-restart persistence"

requirements-completed: [INFRA-05]

# Metrics
duration: 2min
completed: 2026-04-11
---

# Phase 09 Plan 03: Docker Infrastructure Summary

**BuildKit-optimized Dockerfiles with cargo cache mounts, parameterized Lean4 version, olean cache validation entrypoint, and parallel-startup docker-compose with demo-repo volume**

## Performance

- **Duration:** 2 min
- **Started:** 2026-04-11T18:44:53Z
- **Completed:** 2026-04-11T18:47:31Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments
- Dockerfile.studio now uses 3 BuildKit cache mounts (cargo registry, git, target) for fast rebuilds, includes git+ca-certificates in runtime for D-03 demo clone support
- Dockerfile.lean4 parameterizes Lean version via LEAN_VERSION build arg (default v4.30.0-rc1) and uses entrypoint script for olean cache validation
- docker-compose.yml removes depends_on for parallel startup (D-04), adds demo-repo named volume shared across all services (D-03/INFRA-05), changes lean4 mount to :rw (Pitfall 6)
- entrypoint-lean4.sh implements cache sentinel pattern: compares lean-toolchain to .cache-version file, runs lake exe cache get on mismatch

## Task Commits

Each task was committed atomically:

1. **Task 1: Optimize Dockerfiles with BuildKit cache mounts and parameterized versions** - `6f400497` (feat)
2. **Task 2: Docker Compose production configuration with volumes and parallel startup** - `0f974adf` (feat)

## Files Created/Modified
- `dashboard/.planning/physproof-studio/docker/Dockerfile.studio` - Multi-stage build with BuildKit cache mounts, git in runtime, stripped binary
- `dashboard/.planning/physproof-studio/docker/Dockerfile.lean4` - Parameterized Lean4 version, olean cache validation entrypoint
- `dashboard/.planning/physproof-studio/docker/Dockerfile.agent` - Deterministic builds with npm ci --omit=dev
- `dashboard/.planning/physproof-studio/docker/entrypoint-lean4.sh` - Cache validation script comparing lean-toolchain to sentinel file
- `dashboard/.planning/physproof-studio/docker-compose.yml` - 3-service config with demo-repo volume, parallel startup, correct mounts

## Decisions Made
- Removed depends_on from studio service: parallel startup is critical for D-04 60-second cold start target. Studio serves welcome screen immediately; LSP and agent connect lazily.
- Changed lean4 /repo mount from :ro to :rw: required for lake exe cache get and lake build which write to .lake/ directory (Pitfall 6 from research).
- Used cache sentinel pattern for olean validation: simple file comparison is fast and reliable; alternative (hash-based) adds complexity for no benefit.
- Agent mounts demo-repo as :ro for security: only studio needs write access to clone demos (T-09-15 mitigation).

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- All Docker infrastructure optimized and ready for 09-04 (CI/CD pipeline)
- docker compose build should succeed for all three services
- Cold start with cached oleans targets under 60 seconds with parallel startup

## Self-Check: PASSED

All 6 files verified present. Both task commits (6f400497, 0f974adf) verified in git log.

---
*Phase: 09-deployment-any-repo-support*
*Completed: 2026-04-11*
