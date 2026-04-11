# PhysProof Studio

## What This Is

PhysProof Studio is an Agent OS-powered observatory for formal physics proofs — a modern, interactive successor to LeanBlueprint, purpose-built for physics discovery and AI-assisted theorem proving. It runs entirely inside Agent OS's WASM/V8 kernel as a self-hosted web application, with Leptos (Rust) powering the UI, an embedded Lean4 environment for live editing and compilation, and Claude as an embedded AI agent for proving, explaining, and strategizing. Ships with PhysProof as the reference project but supports any Lean4 repository.

## Core Value

Physics researchers can see every theorem's full story — its dependency chain, proof attempts, blocker classification, experimental data links, and AI agent activity — in a single live observatory, then act on it with an embedded editor and AI agent.

## Current State

Shipped v1.0 on 2026-04-11. 9 phases, 38 plans, ~29,200 LOC (19,700 Rust + 9,500 JS).
All 35 v1 requirements satisfied at the integration level. WASM client compilation has pre-existing Send/Sync issues blocking human verification -- server target compiles cleanly.

## Requirements

### Validated

- Live Lean4 editor with syntax highlighting, error reporting, and goal state display -- v1.0
- Interactive dependency graph with dual views: 3D force-directed and 2D layered DAG -- v1.0
- Full Mathlib dependency chaining -- v1.0
- Per-theorem audit trail: attempt history, strategy log, difficulty ratings -- v1.0
- Claude agent integration: prove, explain, decompose, strategy library -- v1.0
- Physics discovery workflows: statement verification, blocker classification, contagion tracking -- v1.0
- Experimental data verification with citation/source tracking -- v1.0
- Proof metrics dashboard: burndown charts, health grading, calibration history -- v1.0
- DB visualization: sorry-db, contagion-db, audit-db, proof-metrics-db -- v1.0
- Observatory aesthetic: dark theme, mission-control layout -- v1.0
- Self-hosted Docker deployment with single-command setup -- v1.0
- Any Lean4 repository support with lakefile auto-discovery -- v1.0

### Active

- [ ] Fix WASM client Send/Sync compilation issues so Leptos UI builds and renders in browser
- [ ] Deploy Axum server serving WASM client with PhysProof project data
- [ ] Set up Cloudflare DNS for phystudio.thisness.us
- [ ] Serve sorry table, dependency graphs (2D + 3D), health grading, charts, experimental data views
- [ ] Bake PhysProof project data into deployment (static snapshots or bundled DB files)

## Current Milestone: v1.1 Studio Live

**Goal:** Deploy PhysProof Studio as a live observatory at phystudio.thisness.us -- observatory mode, no Lean4 LSP or Agent sidecar.

**Target features:**
- Fix WASM Send/Sync compilation to make the Leptos client renderable
- Deploy observatory-mode Studio on Cloudflare infrastructure
- Serve PhysProof proof state (sorry table, graphs, charts, health grading, experimental data)
- phystudio.thisness.us DNS and routing

### Out of Scope

- Multi-user collaboration / real-time cursors -- single-user per instance, share via git
- Mobile app -- web-first, desktop via browser
- Running Lean4 natively in the browser -- Lean4 runs inside Agent OS kernel
- Replacing PhysProof's existing CLI/Makefile workflows -- Studio complements, doesn't replace
- SaaS / multi-tenant hosting -- self-hosted only

## Context

**Existing ecosystem:**
- LeanBlueprint (PatrickMassot): static LaTeX-to-HTML pipeline with dependency graphs and status coloring. Good for documentation, but no interactivity, no live editing, no AI, no attempt history, no experimental data.
- lean4web / lean4monaco: browser-based Lean4 editors using Monaco + WebSocket to server-side LSP. Proven architecture for the editor component.
- Agent OS (Rivet): in-process OS kernel for AI agents — V8 isolates + WASM runtime, ~6ms coldstarts, virtual filesystem/network. Apache 2.0, npm package. 63% Rust.
- AI theorem proving: Lean Copilot, HERMES, APOLLO, DeepSeek-Prover-V2 demonstrate LLM + Lean4 feedback loops are production-viable.

**PhysProof state (reference project):**
- 155 sessions, 541 genuine proofs, 111 open sorrys
- Rich metadata: `.sorry-db` (attempt history, difficulty, strategies), `.contagion-db` (transitive sorry poisoning), `.audit-db` (21-dimension integrity), `.proof-metrics-db`
- 3 compile-time linters + 6 build-gated semantic linters
- Statement verification protocol (vacuity, circularity, type constraints, counterexample search)
- Blocker classification system (architectural, circular, false, mathlib-blocked)

**Tech decisions:**
- Leptos (Rust) for UI: fine-grained reactivity, no VDOM, near-vanilla-JS performance in krausest benchmarks, smallest WASM binaries, Rust synergy with Agent OS
- Monaco editor for Lean4 integration (JS interop via wasm-bindgen)
- Agent OS as the full application platform (not just agent runtime)
- Dual dependency graph: 3D force-directed (exploration) + 2D layered DAG (structured view)

## Constraints

- **Platform**: Must run inside Agent OS's WASM/V8 kernel — no native host dependencies at runtime
- **Language**: Rust (Leptos) for UI, with JS interop for Monaco editor only
- **Lean4 LSP**: Lean4 must be embedded in Agent OS (compiled to WASM or running in a managed process within the kernel)
- **Performance**: Observatory dashboard must handle live updates at 60fps — Leptos fine-grained reactivity is critical
- **Bundle size**: WASM binary should stay under 5MB for initial load (Leptos helps here)
- **Data format**: Must parse PhysProof's existing `.sorry-db`, `.contagion-db`, `.audit-db`, `.proof-metrics-db` formats
- **Git integration**: Must work with any Lean4 git repository, not just PhysProof

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Agent OS as full platform | Unified kernel for app + Lean4 + AI agents, no container orchestration needed | Shipped v1.0 |
| Leptos over Dioxus/Yew | Highest performance (no VDOM), smallest bundles, Rust-native like Agent OS | Shipped v1.0 -- WASM Send/Sync issues need resolution |
| Monaco for editor | Battle-tested Lean4 integration (lean4monaco exists), LSP support | Shipped v1.0 |
| Single-user architecture | Simpler auth model, researchers share via git, avoids real-time sync complexity | Shipped v1.0 |
| Dual dependency graph views | 3D for exploration/discovery, 2D for structured analysis -- serves different cognitive modes | Shipped v1.0 |
| Ship with PhysProof reference | Proves the platform on a real 500+ theorem project, not toy examples | Shipped v1.0 |
| 4-tier feature degradation | Any Lean4 repo works with graceful degradation based on metadata availability | Shipped v1.0 |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd-transition`):
1. Requirements invalidated? -> Move to Out of Scope with reason
2. Requirements validated? -> Move to Validated with phase reference
3. New requirements emerged? -> Add to Active
4. Decisions to log? -> Add to Key Decisions
5. "What This Is" still accurate? -> Update if drifted

**After each milestone** (via `/gsd-complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-04-11 after v1.1 milestone start*
