---
phase: 09-deployment-any-repo-support
plan: 02
subsystem: client-onboarding
tags: [welcome-screen, project-state, recent-repos, demo-clone, websocket]
dependency_graph:
  requires: ["09-01"]
  provides: ["welcome-screen", "project-state-machine", "demo-clone-api", "recent-repos-localstorage"]
  affects: ["app.rs", "store.rs", "ws_client.rs", "project_manager.rs", "ws.rs", "main.rs"]
tech_stack:
  added: []
  patterns: ["signal-driven conditional rendering", "localStorage persistence", "async fetch with error handling", "mutex-guarded clone"]
key_files:
  created:
    - dashboard/.planning/physproof-studio/src/client/components/welcome/mod.rs
    - dashboard/.planning/physproof-studio/src/client/components/welcome/welcome_screen.rs
    - dashboard/.planning/physproof-studio/src/client/components/welcome/recent_repos.rs
  modified:
    - dashboard/.planning/physproof-studio/src/client/store.rs
    - dashboard/.planning/physproof-studio/src/client/components/mod.rs
    - dashboard/.planning/physproof-studio/src/client/ws_client.rs
    - dashboard/.planning/physproof-studio/src/app.rs
    - dashboard/.planning/physproof-studio/src/server/project_manager.rs
    - dashboard/.planning/physproof-studio/src/server/api.rs
    - dashboard/.planning/physproof-studio/src/server/ws.rs
    - dashboard/.planning/physproof-studio/src/main.rs
decisions:
  - "Client-side ProjectInfoResponse struct instead of importing server module (feature-gated modules cannot cross-reference)"
  - "Leptos Callback uses run() not call() (verified from existing sorry_picker.rs patterns)"
  - "RequestInit uses set_method/set_body/set_headers (non-deprecated web-sys API)"
  - "Server starts with empty ProjectData when no PROJECT_DIR configured (welcome screen handles onboarding)"
metrics:
  duration: 15min
  completed: 2026-04-11
  tasks_completed: 2
  tasks_total: 2
  files_created: 3
  files_modified: 8
---

# Phase 9 Plan 02: Welcome Screen & Onboarding UX Summary

Welcome screen with first-run wizard, recent repos localStorage persistence, PhysProof demo clone-on-demand API, and ProjectState signal-driven conditional rendering.

## Commits

| Task | Commit | Description |
|------|--------|-------------|
| 1 | 94fd57ba | Welcome screen, project state signals, recent repos with localStorage |
| 2 | cbcb0eeb | Demo clone API, WebSocket project lifecycle, startup initialization |

## What Was Built

### Task 1: Client-Side Welcome Screen and State Management

**ProjectState signal** (`store.rs`): Three-state enum (NoProject, Loading, Loaded) drives the entire app UX. FeatureTierSignal and LakeProjectSignal carry project metadata.

**WelcomeScreen component** (`welcome_screen.rs`): Catppuccin dark theme, centered layout with three sections:
- Open Repository: text input + POST /api/project/open
- Recent Projects: embedded RecentRepos component
- Try PhysProof Demo: POST /api/project/demo with loading state

**RecentRepos component** (`recent_repos.rs`): localStorage persistence via `physproof_studio_recent_repos` key. Dedup by path, cap at 10, tier badges, delete buttons, click-to-open.

**Conditional rendering** (`app.rs`): App component checks ProjectStateSignal:
- NoProject -> WelcomeScreen
- Loading -> centered loading overlay with progress text
- Loaded -> Layout (existing IDE panel structure)

**Startup check** (`ws_client.rs`): check_project_state() fetches /api/project/info on mount. If server has a project loaded (via PROJECT_DIR env var), skips welcome screen.

### Task 2: Server-Side Demo Clone and Project Lifecycle

**Demo clone handler** (`project_manager.rs`): clone_demo_project() clones PhysProof from sourcehut with `git clone --depth 1`. Hardcoded URL (T-09-08), 120s timeout (T-09-09), mutex for concurrent clone prevention. If already cloned, does git pull instead.

**WebSocket messages** (`ws.rs`): ProjectChanged and DemoProgress variants with broadcast helper functions. Progress stages: cloning, discovering, scanning, ready.

**API route** (`api.rs`): POST /api/project/demo registered in api_router.

**Startup initialization** (`main.rs`): Server can now start without PROJECT_DIR. If set, auto-discovers and loads project (headless/CI mode). If not set, starts with empty ProjectData -- welcome screen handles onboarding.

## Verification Results

1. `cargo check --features server` -- passes (1 pre-existing warning)
2. `cargo check --features client` -- 9 pre-existing errors in agent/decomposition.rs and other files, zero errors in Plan 02 files
3. All key symbols verified: WelcomeScreen, RecentRepos, ProjectState, clone_demo_project, project_changed

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Client cannot import server module**
- **Found during:** Task 1
- **Issue:** welcome_screen.rs referenced `crate::server::project_manager::ProjectInfo` which is gated behind `cfg(feature = "server")`
- **Fix:** Created local `ProjectInfoResponse` deserialization struct in welcome_screen.rs
- **Files modified:** welcome_screen.rs
- **Commit:** 94fd57ba

**2. [Rule 1 - Bug] Wrong Callback API method**
- **Found during:** Task 1
- **Issue:** Used `Callback::call()` but Leptos 0.8 uses `Callback::run()`
- **Fix:** Changed to `.run()` matching existing sorry_picker.rs patterns
- **Files modified:** recent_repos.rs
- **Commit:** 94fd57ba

**3. [Rule 1 - Bug] Deprecated RequestInit methods**
- **Found during:** Task 1
- **Issue:** `RequestInit::method()`, `body()`, `headers()` are deprecated in newer web-sys
- **Fix:** Changed to `set_method()`, `set_body()`, `set_headers()`
- **Files modified:** welcome_screen.rs
- **Commit:** 94fd57ba

## Threat Model Compliance

| Threat ID | Status | Implementation |
|-----------|--------|---------------|
| T-09-07 | Mitigated | Server-side path canonicalization in open_project (Plan 01, unchanged) |
| T-09-08 | Mitigated | DEMO_CLONE_URL constant hardcoded to sourcehut URL |
| T-09-09 | Mitigated | 120s timeout + TokioMutex prevents concurrent clones |
| T-09-10 | Accepted | serde fallback returns empty vec on malformed localStorage |
| T-09-11 | Mitigated | broadcast_project_changed sends name only, not filesystem path |

## Known Stubs

None -- all data flows are wired to real API endpoints.

## Self-Check: PASSED

All files exist and both commits verified.
