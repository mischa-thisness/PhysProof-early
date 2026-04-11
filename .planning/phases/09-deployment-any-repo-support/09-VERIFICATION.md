---
phase: 09
slug: deployment-any-repo-support
status: human_needed
score: 3/3
requirements_checked:
  - INFRA-02
  - INFRA-05
created: 2026-04-11
updated: 2026-04-11
---

# Phase 09 — Verification Report

## Goal
Users can point Studio at any Lean4 repository and get auto-discovery, feature-tiered functionality, and production Docker deployment.

## Must-Have Verification

### 1. Any-repo discovery (INFRA-02) -- PASS

| Check | Status | Evidence |
|-------|--------|----------|
| lakefile.toml parser | PASS | lake_project.rs (663 lines) — serde deserialization with LakefileToml intermediate struct |
| lakefile.lean parser | PASS | lake_project.rs — regex extraction for package name, lean_lib, require |
| discover_lake_project auto-detect | PASS | Prefers TOML over Lean, returns error if neither exists |
| Generic sorry scanner | PASS | generic_sorry.rs (423 lines) — comment/string-aware state machine, nested block comments |
| Feature tier detection | PASS | Tiers 1-4 based on .sorry-db, .contagion-db, .audit-db, @experiment presence |
| Generalized import scanner | PASS | classify_import uses LakeProject metadata, not hardcoded "PhysProof" |
| Project manager API | PASS | project_manager.rs (485 lines) — open/info/tier/clone endpoints |
| Tests | PASS | 100 Rust tests (89 unit + 11 integration), 12 vitest tests |

### 2. PhysProof reference project (INFRA-05) -- PASS

| Check | Status | Evidence |
|-------|--------|----------|
| Demo clone handler | PASS | clone_demo_project — git clone --depth 1 from sourcehut, 120s timeout, mutex |
| Demo persistence | PASS | demo-repo Docker volume shared across 3 services |
| WebSocket progress | PASS | Clone progress broadcast via WebSocket |

### 3. Docker deployment -- PASS

| Check | Status | Evidence |
|-------|--------|----------|
| BuildKit cache mounts | PASS | Dockerfile.studio — cargo registry/git/target cache mounts |
| Parameterized Lean4 version | PASS | Dockerfile.lean4 — LEAN_VERSION build arg |
| Olean cache validation | PASS | entrypoint-lean4.sh — cache sentinel check |
| Parallel startup | PASS | docker-compose.yml — no depends_on, all 3 services start independently |
| CI/CD pipeline | PASS | .github/workflows/ci.yml — test matrix + Docker build + GHCR push |

## Human Verification Required

6 items need human testing before phase can be marked complete:

1. **Welcome screen visual** — dark theme layout renders correctly with 3 sections (Open Repo, Recent Projects, Try Demo)
2. **Open project flow** — path input triggers loading state, transitions to dashboard on success
3. **Demo clone flow** — "Try PhysProof Demo" button triggers clone with progress, then transitions to dashboard
4. **Recent repos persistence** — localStorage persists recent repos across browser refreshes
5. **PROJECT_DIR bypass** — setting PROJECT_DIR env var skips welcome screen and loads directly
6. **Docker compose** — docker compose up builds and starts all 3 services with shared demo-repo volume

## Test Suite

```
cargo test --features server: 100 tests passed (89 unit + 11 integration)
vitest: 12 tests passed
```
