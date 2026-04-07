# Project Research Summary

**Project:** PhysProof Studio
**Domain:** Interactive theorem proving observatory / formal proof management tool
**Researched:** 2026-04-07
**Confidence:** MEDIUM-HIGH

## Executive Summary

PhysProof Studio is a Rust/WASM observatory for managing and navigating the PhysProof Lean4 formalization project. The central finding across all four research tracks is an architecture pivot: **Agent OS cannot host the web application** and **Lean4 cannot run in the browser via WASM**. The viable architecture is a three-service Docker Compose setup: (1) an Axum server that serves the Leptos CSR SPA and proxies WebSocket connections, (2) a native Lean4 LSP process following lean4web's proven architecture, and (3) Agent OS running exclusively as the Claude AI agent sandbox. This is not a simplification -- it is the only architecture that works for Mathlib-scale projects where Lean4 routinely consumes 4-14GB of RAM.

The recommended approach is Leptos 0.8 (finest-grained reactivity in the Rust WASM ecosystem, ~200KB bundles) with Monaco editor loaded lazily via wasm-bindgen interop, lean4monaco for LSP integration, 3d-force-graph for 3D dependency visualization, and d3-dag for 2D layered DAG views. The MVP should prioritize the dependency graph with status coloring and the sorry tracking dashboard -- these are the features that make Studio worth using over VS Code + LeanBlueprint. The Lean4 editor is table stakes but HIGH complexity; it should come in Phase 3 after the data layer proves the architecture.

The top risks are: Lean4 LSP memory leaks killing long-running Docker processes (mitigation: watchdog with RSS monitoring and auto-restart), Monaco bundle size blowing past acceptable load times (mitigation: lazy-load as separate JS chunk, never compile into WASM binary), and Leptos-Monaco JS interop being uncharted territory with no production examples (mitigation: thin JS bridge file, budget 2-3 weeks not 2-3 days). Agent OS at v0.1.1 is a secondary risk -- treat it as a replaceable AI agent runtime, not a platform dependency.

## Key Findings

### Recommended Stack

Leptos 0.8.17 CSR SPA built with Trunk, served by Axum 0.8 which also provides the REST API and WebSocket proxy to Lean4 LSP. Monaco editor via wasm-bindgen JS interop (no Leptos crate exists -- custom bridge required). All three JS libraries (Monaco, 3d-force-graph, d3-dag) use the same "JS Island" pattern: Leptos owns a container div via NodeRef, JS library owns everything inside it, communication via wasm-bindgen function calls.

**Core technologies:**
- **Leptos 0.8 (CSR):** UI framework -- finest-grained reactivity, smallest WASM bundles, signal-based model matches real-time updates
- **Axum 0.8:** Backend server -- serves SPA static files, REST API for data, WebSocket proxy to Lean4 LSP
- **Monaco + lean4monaco:** Code editor -- industry standard, lean4monaco provides Lean4 LSP glue (syntax, errors, infoview)
- **3d-force-graph + d3-dag:** Graph visualization -- 3D exploration (WebGL, handles 4K nodes) + 2D structured DAG (Sugiyama layout)
- **Agent OS 0.1.1:** AI agent sandbox only -- Claude agent with Lean4 tool use, NOT application hosting
- **Docker Compose:** Orchestration -- three services (Axum app, Lean4 LSP, Agent OS)

### Critical Architecture Insight

**Agent OS is an agent sandbox, not a web server.** It provides V8 isolates for running AI agents with virtual filesystems and network control. It does NOT support serving HTTP, hosting frontends, or running arbitrary web applications. The PROJECT.md assumption that the app runs inside Agent OS's WASM/V8 kernel is architecturally unsound. This is the single biggest finding that changes the original plan.

**Lean4 WASM is not production-viable.** Lean4's Emscripten build is experimental, has no thread support, and WASM's 4GB memory limit is insufficient for Mathlib-scale projects (Lean4 routinely uses 4-14GB). Every production Lean4 web tool (lean4web, live.lean-lang.org) runs Lean4 server-side and proxies LSP over WebSocket. PhysProof Studio must do the same.

### Table Stakes Features

Features that must be in v1 or the tool is unusable for the target audience:

- **Live Lean4 editor with LSP** -- researchers will not switch to a tool that cannot edit proofs
- **Proof goal state display (Infoview)** -- THE Lean4 interaction paradigm; without it the editor is useless
- **Syntax highlighting + error squiggles** -- every IDE has them, LSP provides natively
- **Dependency graph with status coloring** -- LeanBlueprint's killer feature, proven essential by Tao's PFR project
- **Sorry tracking / progress dashboard** -- PhysProof's .sorry-db is the gold standard; wrap in interactive UI
- **Go-to-definition / hover / autocomplete** -- LSP standard, comes free with lean4monaco
- **Build status / error reporting** -- stream `lake build` output, show per-file status
- **Dark theme / data-rich layout** -- "observatory aesthetic" is a core design requirement

### Differentiating Features

Features that make PhysProof Studio worth using over VS Code + LeanBlueprint:

- **3D force-directed dependency graph** -- no existing tool offers 3D interactive exploration of proofs
- **Per-sorry attempt history with strategy log** -- no tool tracks what was tried and why it failed
- **AI agent with structured feedback loop** -- Claude sees attempt history + dependency context + goal state, not just the current goal
- **Contagion tracking visualization** -- click a sorry'd def, see the 34 things it silently poisons downstream
- **Blocker classification system** -- triage sorrys as architectural/circular/false/mathlib-blocked
- **Experimental data verification panel** -- link theorems to PDG/CODATA/LHC measurements with PASS/FAIL badges
- **Critical path highlighting** -- BFS from any node to the millennium prize targets

**Defer to v2+:**
- 3D force-directed graph (2D DAG is more useful for planning; 3D is impressive but not essential)
- Literate proof documents (high complexity, parse NARRATIVE blocks first)
- Statement verification protocol UI (researchers can do this manually)
- Mobile-responsive views (physics proof work requires large screens)
- Plugin/extension system (premature abstraction)

### Top 5 Pitfalls

Ranked by impact:

1. **Lean4 cannot run in-browser WASM** -- Accept server-side LSP from day one. Follow lean4web's WebSocket proxy architecture. Every downstream decision depends on this. (HIGH confidence)

2. **Agent OS v0.1.1 is too immature for full app platform** -- Use ONLY for Claude agent sandbox. Build the web UI as a standard Leptos SPA served from Axum/Docker. Keep a clean abstraction boundary so Agent OS can be replaced. (MEDIUM confidence)

3. **Monaco editor bundle size (15MB uncompressed)** -- Lazy-load Monaco as a separate JS bundle, never compile into the Leptos WASM binary. Target: WASM core < 2MB, Monaco lazy chunk < 4MB gzipped. (HIGH confidence)

4. **Lean4 LSP memory leaks exhaust RAM in hours** -- Process watchdog monitoring RSS, auto-restart at 8GB threshold, pre-cached Mathlib oleans for fast cold start, Docker memory limits with restart policy. (HIGH confidence)

5. **Leptos-Monaco JS interop is uncharted** -- No production examples exist. Use a thin JS bridge file (monaco-bridge.js) exposing minimal API, not full wasm-bindgen for Monaco's large API surface. Budget 2-3 weeks. (MEDIUM confidence)

## Implications for Roadmap

### Phase 1: Foundation + Architecture Spike
**Rationale:** All four research files agree that Phase 1 must resolve the architecture pivot (Agent OS role, Lean4 server-side, Docker services). Data parsing is independent and can proceed in parallel.
**Delivers:** Leptos app scaffold with routing and dark theme, data parser crate for all 4 DB formats + Lean source scanning, Docker Compose skeleton with 3 services, JSON Schema definitions for all data files.
**Addresses:** Build status display, dark theme, project structure.
**Avoids:** Pitfall 1 (Lean4 WASM assumption), Pitfall 2 (Agent OS over-reliance), Pitfall 9 (schema instability), Pitfall 10 (COOP/COEP -- decide threading model early).

### Phase 2: Data Layer + Dashboard
**Rationale:** Once parsing works and reactive store exists, all read-only dashboard views can be built without the editor or agent. This gives immediate visual value and proves the architecture.
**Delivers:** Leptos Store with fine-grained reactivity, sorry burndown charts, contagion map, audit findings panel, dependency graph data model, metrics dashboard.
**Uses:** Leptos signals, leptos-chartistry, serde_json, Data Parser crate.
**Implements:** Data Store component, Dashboard panels, Graph data model.
**Avoids:** Pitfall 9 (parser handles malformed entries gracefully).

### Phase 3: Dependency Graph Visualization
**Rationale:** The dependency graph with status coloring is the #1 reason to use Studio over VS Code. 2D DAG first (more useful for planning), 3D force-directed as a stretch goal.
**Delivers:** Interactive 2D layered DAG (d3-dag), status coloring (5 colors from LeanBlueprint), click-to-inspect nodes, critical path highlighting, contagion overlay.
**Uses:** d3-dag, wasm-bindgen JS interop, Data Store.
**Avoids:** Pitfall 5 (force-graph scaling -- start with 2D DAG which is deterministic O(n), not iterative O(n^2)).

### Phase 4: Lean4 Editor Integration
**Rationale:** Highest complexity component. Requires WebSocket proxy, Monaco JS interop, and lean4monaco integration. Build after Phases 1-3 prove the architecture works end-to-end.
**Delivers:** Monaco editor with Lean4 syntax highlighting, LSP diagnostics, Infoview panel, go-to-definition, autocomplete, search.
**Uses:** Monaco, lean4monaco, @leanprover/infoview, tokio-tungstenite WebSocket proxy, wasm-bindgen.
**Implements:** Monaco Editor component, WebSocket Bridge, Lean4 Server process management.
**Avoids:** Pitfall 3 (lazy-load Monaco), Pitfall 4 (watchdog for memory leaks), Pitfall 6 (thin JS bridge), Pitfall 12 (WebSocket heartbeat + reconnect), Pitfall 13 (read lean-toolchain, elan-managed versions).

### Phase 5: AI Agent Integration
**Rationale:** Capstone feature. Needs the Lean4 server (Phase 4) for tool use and the Data Store (Phase 2) for sorry context. Start with simple chat interface, add sophisticated feedback loop.
**Delivers:** Claude agent session via Agent OS, Lean4 tools (check, goal, read, write), streaming response UI, sorry context injection, attempt history awareness.
**Uses:** Agent OS V8 isolate, Anthropic API, lean4 tools via kernel IPC.
**Implements:** Claude Agent component, Agent Tool Loop pattern.
**Avoids:** Pitfall 8 (sliding context window, 5-attempt budget, human review gate).

### Phase 6: Polish + Deployment
**Rationale:** Production hardening after all features work.
**Delivers:** File watching for auto-refresh, Docker packaging (multi-stage build, <4GB base image), any-repo support (graceful degradation without PhysProof DBs), CI gates for bundle size.
**Uses:** Docker multi-stage builds, inotify/polling, elan.
**Avoids:** Pitfall 7 (Docker image size), Pitfall 14 (WASM binary size creep).

### Phase Ordering Rationale

- Phases 1-2 before 3-4: The data layer and dashboard prove the architecture without the highest-risk component (Monaco/Lean4 integration). If the architecture pivot is wrong, you discover it early on cheap work.
- Phase 3 before 4: The graph is the primary differentiator and lower risk than the editor. It delivers unique value with only the data layer as a dependency.
- Phase 4 before 5: The AI agent needs the Lean4 server for its tools. Building the agent without a working LSP is impossible.
- Phase 6 last: Deployment polish is wasted effort if the architecture changes.

### Research Flags

Phases likely needing deeper research during planning:
- **Phase 1:** Agent OS empirical testing -- verify WebSocket support, CPU/memory limits, virtual FS performance. Sparse docs.
- **Phase 4:** Leptos-Monaco interop -- zero production examples. Needs a prototype spike before committing to timeline.
- **Phase 4:** lean4monaco API surface -- need to validate that its WebSocket URL is configurable for the Axum proxy setup.
- **Phase 5:** Agent OS session API for Claude integration -- documentation is minimal on streaming events and tool_use patterns.

Phases with standard patterns (skip research-phase):
- **Phase 2:** Leptos Store + dashboard panels -- well-documented in Leptos book, standard reactive pattern.
- **Phase 3:** d3-dag for 2D graph -- mature library, many examples, straightforward wasm-bindgen integration.
- **Phase 6:** Docker multi-stage builds -- extensively documented, no novel patterns.

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | Leptos 0.8 stable, verified versions. lean4monaco and lean4web proven. 3d-force-graph battle-tested. |
| Features | HIGH | Anchored by direct analysis of LeanBlueprint, Lean Copilot, LeanDojo, lean4monaco, existing PhysProof dashboard. |
| Architecture | MEDIUM | Core pattern (server-side Lean4 + WebSocket) is proven. Agent OS integration is novel and untested. Leptos-Monaco interop has no precedent. |
| Pitfalls | HIGH | Top pitfalls verified against Lean4 GitHub issues, WASM spec limits, lean4web architecture, and published benchmarks. |

**Overall confidence:** MEDIUM-HIGH

The high-confidence areas (stack choices, feature priorities, pitfalls) provide a solid foundation. The medium-confidence areas (Agent OS integration, Leptos-Monaco interop) are contained to specific phases and can be validated with early spikes.

### Gaps to Address

- **Agent OS actual limits:** Documentation is sparse. Need empirical testing of WebSocket support, CPU/memory limits, and virtual FS performance in Phase 1.
- **Leptos-Monaco integration pattern:** No production example exists. A 1-week prototype spike in Phase 1 would validate the JS bridge approach before committing.
- **lean4monaco WebSocket configuration:** Need to verify the library accepts a custom WebSocket URL pointing at the Axum proxy rather than a co-located server.
- **Lean4 `lake serve` vs `lean --server`:** Which command is appropriate for the LSP process in Docker? lean4web uses `lean --server` with custom flags.
- **Mathlib olean caching strategy:** Docker volume mount vs baked-into-image vs `lake exe cache get` at first run. Need to benchmark cold-start times.
- **Multi-user preparedness:** Research recommends adding user_id fields and SQLite even for single-user. Validate whether this adds meaningful complexity to Phase 1.

## Open Questions

These need early spikes or explicit decisions before Phase 2:

1. **Agent OS boundary validation:** Can Agent OS maintain long-lived WebSocket connections to the Lean4 process? What are actual CPU/memory limits per isolate? (Spike: 2-3 days in Phase 1)
2. **Monaco lazy-loading strategy:** iframe isolation vs same-document lazy chunk vs Web Component? Each has different implications for Leptos interop. (Decision: Phase 1)
3. **Data schema versioning:** Add schema_version fields to .sorry-db et al. now (requiring changes to PhysProof's Python scripts) or handle in the parser with heuristics? (Decision: Phase 1)
4. **COOP/COEP header policy:** Decide whether to use SharedArrayBuffer (better performance) or avoid it (simpler cross-origin story) before any CDN/worker decisions. (Decision: Phase 1)
5. **Graph clustering threshold:** At what node count does the 2D DAG need hierarchical clustering? Test with PhysProof's actual 650-node graph. (Spike: Phase 3)

## Sources

### Primary (HIGH confidence)
- [lean4web architecture](https://deepwiki.com/leanprover-community/lean4web/2.2-backend-services) -- proven server-side Lean4 LSP pattern
- [lean4monaco GitHub](https://github.com/hhu-adam/lean4monaco) -- Monaco + Lean4 LSP integration
- [Leptos 0.8.17 on crates.io](https://crates.io/crates/leptos) -- current stable version
- [Lean4 GitHub Issue #6753](https://github.com/leanprover/lean4/issues/6753) -- memory leak documentation (14-18GB)
- [3d-force-graph](https://github.com/vasturiano/3d-force-graph) -- 3D graph visualization benchmarks
- [LeanBlueprint](https://github.com/PatrickMassot/leanblueprint) -- dependency graph status coloring reference
- [Tao: Formalizing PFR](https://terrytao.wordpress.com/2023/11/18/formalizing-the-proof-of-pfr-in-lean4-using-blueprint-a-short-tour/) -- LeanBlueprint in practice

### Secondary (MEDIUM confidence)
- [Agent OS GitHub](https://github.com/rivet-dev/agent-os) -- v0.1.1, sparse documentation
- [rust-monaco](https://github.com/siku2/rust-monaco) -- Yew bindings only, no Leptos precedent
- [MA-LoT multi-agent framework](https://arxiv.org/html/2503.03205v2) -- AI agent architecture reference
- [COPRA agent](https://openreview.net/forum?id=V7HRrxXUhN) -- feedback loop for theorem proving

### Tertiary (LOW confidence)
- Agent OS actual performance limits -- inferred from V8 isolate analogues, not measured
- Leptos-Monaco integration feasibility -- no production examples, estimated from analogous Yew/Dioxus reports

---
*Research completed: 2026-04-07*
*Ready for roadmap: yes*
