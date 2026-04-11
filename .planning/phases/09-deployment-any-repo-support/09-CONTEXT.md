---
phase: 09
name: Deployment & Any-Repo Support
created: 2026-04-11
---

# Phase 9 Context: Deployment & Any-Repo Support

## Domain Boundary

Any Lean4 researcher can point Studio at their repository and get a working observatory, with PhysProof pre-loaded as the reference demonstration. Production-ready Docker setup with fast cold starts.

## Requirements

- **INFRA-02**: Support any Lean4 git repository: user points Studio at a repo, it auto-discovers lakefile structure, builds dependency graph, and surfaces sorry tracking
- **INFRA-05**: Ships with PhysProof as the pre-loaded reference project demonstrating all features at scale (500+ declarations, 111 sorrys, 541 proofs)
- **Success criterion**: Docker image starts within 60 seconds on a fresh machine with cached Mathlib oleans

## Decisions

### D-01: Any-Repo Discovery Strategy — Graceful degradation + feature tier hints
Both approaches combined. Studio never crashes on missing data — parsers return empty results for absent `.sorry-db`, `.contagion-db`, `.audit-db`, `@experiment` blocks. Dependency graph and sorry tracking work for any Lean4 repo by scanning source files directly (grep `sorry` tokens, parse imports for graph). Panels that require enriched metadata (attempt history, contagion chains, audit findings, experimental data) show empty states with subtle hints about what features unlock with metadata files. No blocking errors, no feature gates — just progressive enhancement.

### D-02: Repo Onboarding UX — First-run wizard
When no repo is configured, Studio shows a welcome screen with:
- "Open Repository" button (file/path picker or paste path)
- Recent repos list (persisted in local storage or config file)
- "Try PhysProof Demo" shortcut button
This replaces the current env-var-only approach as the primary UX, though `PROJECT_DIR` env var remains as a headless/CI override.

### D-03: PhysProof Reference Loading — Git clone on demand
"Try PhysProof Demo" clones the PhysProof repository on first click. No PhysProof snapshot bundled in the Docker image — keeps image small and always delivers the latest code. Requires network access. Studio's parsers kick in after clone completes. Clone target: a named Docker volume or `~/.physproof-studio/demo/` so it persists across restarts.

### D-04: Production Hardening — All three, startup speed priority
1. **Startup speed** (primary): Pre-pull Mathlib oleans into a named Docker volume, parallel service startup in Compose, lazy LSP initialization (don't start Lean4 process until user opens a file in editor). Target: 60s cold start with cached oleans.
2. **Image size** (secondary): Multi-stage builds already in place. Strip debug symbols, minimize runtime dependencies, target <500MB for studio image (excluding Lean4/Mathlib volumes).
3. **CI/CD** (tertiary): GitHub Actions pipeline — build images, run `cargo test` + `npx vitest run`, push to GHCR with tagged releases. Reproducible builds via lockfiles.

### D-05: Lakefile Auto-Discovery — Claude's Discretion
Researcher/planner decides how to detect lakefile structure. Key requirements: find `lakefile.lean` or `lakefile.toml`, extract package name and dependencies, determine source directories. Must work for standard Lake project layouts without PhysProof-specific assumptions.

### D-06: Feature Degradation Matrix — Claude's Discretion
Researcher/planner defines the exact matrix of which features work at each tier:
- **Tier 1 (any Lean4 repo)**: Dependency graph, sorry count, file tree, editor with LSP
- **Tier 2 (with .sorry-db)**: Attempt history, difficulty ratings, burndown charts
- **Tier 3 (with .contagion-db + .audit-db)**: Contagion chains, audit findings, health grades
- **Tier 4 (PhysProof-enriched)**: Experimental data, narratives, Kolmogorov density

## Specifics

- Docker Compose 3-service architecture is locked (studio + lean4 + agent) from Phase 1
- Lean4 LSP memory limit 12GB with watchdog process (Phase 5 decision)
- Existing Dockerfiles: `docker/Dockerfile.studio` (multi-stage Rust build), `docker/Dockerfile.lean4`, `docker/Dockerfile.agent`
- Existing `docker-compose.yml` with `PROJECT_DIR` env var, named volumes for mathlib-cache and agent-sessions
- Welcome screen is a new client component — follows existing Leptos component patterns

## Canonical Refs

- `dashboard/.planning/physproof-studio/docker-compose.yml` — existing 3-service Compose config
- `dashboard/.planning/physproof-studio/docker/Dockerfile.studio` — multi-stage studio build
- `dashboard/.planning/physproof-studio/docker/Dockerfile.lean4` — Lean4 LSP container
- `dashboard/.planning/physproof-studio/docker/Dockerfile.agent` — Agent OS sidecar
- `dashboard/.planning/physproof-studio/Cargo.toml` — feature flags (server/client)
- `dashboard/.planning/physproof-studio/Trunk.toml` — WASM build config

## Deferred Ideas

None — this is the final phase.
