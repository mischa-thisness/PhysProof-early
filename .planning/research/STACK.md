# Technology Stack

**Project:** PhysProof Studio
**Researched:** 2026-04-07

## Critical Architecture Pivot

**Agent OS cannot host a web application.** Research confirms Agent OS (rivet-dev/agent-os v0.1.1) is an agent sandbox, not an application server. It provides V8 isolates + WASM for running AI agents (Claude Code, Pi, etc.) with virtual filesystems and network control. It does **not** support serving HTTP, hosting frontends, or running arbitrary web applications inside its kernel. The PROJECT.md assumption that "the app runs entirely inside Agent OS's WASM/V8 kernel" is architecturally unsound.

**Revised architecture:** Leptos CSR SPA served from a standard web server (Axum or static file server), with Agent OS running as a **sidecar service** for the Claude AI agent component only. The Lean4 LSP runs as a separate managed process (following lean4web's proven architecture). Docker Compose orchestrates all three services.

Confidence: HIGH -- verified against Agent OS docs, GitHub README, and rivet.dev marketing. No evidence of HTTP serving capability.

## Recommended Stack

### Core Framework

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Leptos | 0.8.17 | UI framework (CSR SPA) | Finest-grained reactivity in Rust WASM ecosystem. No VDOM overhead. Smallest WASM bundles (~200KB gzipped). Signal-based model matches real-time observatory updates. Stable API since 0.8.0 (May 2025). |
| leptos_router | 0.8.x | Client-side routing | Ships with Leptos core. Isomorphic router with nested routes, type-safe params. No alternative needed. |
| Trunk | latest | WASM build tool | Official Leptos CSR build tool. Compiles to wasm32-unknown-unknown, serves dev server, handles asset pipeline. Use Trunk (not cargo-leptos) for CSR-only apps. |

### State Management

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Leptos signals (built-in) | 0.8.x | Core reactive state | Signal<T>, Memo, Effect are first-class. No external state library needed for 90% of cases. |
| leptos-use | 0.18.0 | Reactive hooks/utilities | 85 feature flags, WebSocket hook (`use_websocket`), mouse/keyboard/scroll hooks. VueUse-inspired. Essential companion crate. |
| leptos-fetch | latest | Async data fetching + cache | TanStack Query-inspired. Fetch, cache, invalidate. Use for all API calls to Lean4 LSP proxy and sorry-db. |

### Real-Time Communication

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| leptos-use `use_websocket` | 0.18.0 | WebSocket client | Built into leptos-use. Handles reconnect, codecs, binary/text modes. Connects to Lean4 LSP WebSocket proxy. |
| leptos_server_signal | latest | Server-pushed reactivity | Keeps Leptos signals in sync with server via WebSocket. Use for live proof status, sorry-db changes, build output streaming. |

### Editor (Lean4 Integration)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Monaco Editor | latest (via CDN/npm) | Code editor | Industry standard. lean4monaco built on it. VS Code-grade editing experience. |
| lean4monaco | latest | Lean4 language support | Provides Lean4 syntax highlighting, error reporting, infoview integration via LSP. Built by HHU Adam (Lean community). |
| @leanprover/infoview | latest | Goal state display | Official Lean infoview component. Shows proof state, expected types, etc. |
| wasm-bindgen | 0.2.x | Rust<->JS FFI | Required for Monaco integration. Leptos NodeRef + wasm-bindgen extern blocks for JS calls. |
| web-sys | 0.3.x | Browser API bindings | DOM manipulation for Monaco container element. |

**Monaco Integration Pattern (critical):**
Monaco is a DOM-manipulating JS library that conflicts with Leptos's declarative rendering. The correct pattern:
1. Create a `<div>` with `NodeRef` in Leptos
2. Use `create_effect` to initialize Monaco on the raw DOM element via wasm-bindgen
3. Let Monaco own its subtree entirely -- Leptos manages everything else
4. Communicate state changes via Leptos signals (not DOM events)
5. Never let Leptos re-render the Monaco container div

### Charting & Data Visualization

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| leptos-chartistry | latest | SVG charts (2D) | Pure Leptos, no JS dependency. Line, bar, scatter charts. Use for sorry burn-down, proof velocity, session metrics. |
| 3d-force-graph (JS) | 1.x | 3D dependency graph | vasturiano's ThreeJS-based force-directed graph. 3.7k GitHub stars, actively maintained. Best-in-class for interactive 3D graphs. Integrate via wasm-bindgen (same pattern as Monaco). |
| d3-dag (JS) | latest | 2D layered DAG layout | Sugiyama algorithm for structured dependency views. Replace deprecated dagre. Use for 2D DAG mode. |

**NOT leptos-helios.** Despite claiming "production ready," it has only 15 GitHub stars, 4k total downloads, and 71 commits. The "enterprise features" (OAuth2, SAML, RBAC) in a charting library are red flags for scope confusion. leptos-chartistry is more focused and battle-tested for SVG charts.

**NOT kiss3d.** Recently revived (Jan 2026) with wgpu backend, but it's a "keep it simple stupid" 3D engine for geometric primitives, not data visualization. Wrong tool for force-directed graphs.

**NOT Bevy.** Full game engine (18k stars) with WASM support, but massive overkill for graph visualization. Would add 10MB+ to bundle size.

### 3D Graph Architecture

The 3D force-directed graph uses the **hybrid JS+WASM pattern:**
- `3d-force-graph` handles rendering (ThreeJS/WebGL) in JS
- Physics simulation can optionally be offloaded to WASM via SharedArrayBuffer for large graphs (1000+ nodes)
- Leptos manages the surrounding UI and feeds graph data via wasm-bindgen
- This is the same architecture used by Webcola's WASM speedup (proven pattern)

### Data Persistence

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Server-side filesystem | N/A | Primary storage | PhysProof's .sorry-db, .contagion-db, .audit-db are text files. Read/write via Axum API endpoints. Simplest correct approach. |
| SQLite (server-side) | latest | Structured queries | For complex queries across sorry history, metrics aggregation. Run server-side via rusqlite, expose via REST API. |
| IndexedDB (client-side) | Browser API | Client cache | Cache fetched data client-side for offline exploration. Use via web-sys bindings. |

**NOT SQLite-in-WASM.** OPFS-backed SQLite (wa-sqlite OPFSCoopSyncVFS) is impressive but adds architectural complexity (Web Workers, COOP/COEP headers) for marginal benefit. PhysProof's data is small (< 1MB for all DBs). Server-side SQLite + REST is simpler and correct.

### Backend / API Server

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Axum | 0.8.x | HTTP API + static file server | Rust-native, tokio-based. Serves the Leptos SPA as static files AND provides REST API for data access. Same language as the frontend. |
| tower-http | latest | Middleware (CORS, compression, static files) | Standard middleware stack for Axum. Enable WASM compression (brotli) for production. |
| tokio-tungstenite | latest | WebSocket proxy | Proxy WebSocket connections from browser to Lean4 LSP server. Follow lean4web's pattern. |

### Lean4 LSP Service

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Lean4 (via elan) | Matching PhysProof's toolchain | Theorem prover + LSP | Runs as managed process, NOT in WASM. Lean4 has experimental Emscripten builds but they're not production-ready for browser use. Server-side is the only viable path (proven by lean4web). |
| lean4web architecture | N/A | Reference implementation | Fork/adapt the WebSocket proxy pattern: browser -> WS -> URI transform -> Lean4 LSP process. Per-connection process isolation. |
| bubblewrap | latest | Process sandboxing | lean4web's security model. Isolate each Lean4 process (filesystem, network, PID namespace). Critical for untrusted code execution. |

**Architecture: Browser <-> Axum WebSocket proxy <-> Lean4 LSP process (one per connection)**

### AI Agent Integration

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Agent OS | 0.1.1 | Claude agent sandbox | Use ONLY for running the Claude AI agent. Not for app hosting. Agent OS provides secure V8 isolate with virtual filesystem, perfect for sandboxed AI execution. |
| Anthropic API | latest | Claude integration | Agent OS connects to Claude. The app communicates with Agent OS via its npm API from the Axum backend. |

### Styling

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Tailwind CSS | 4.x | Utility-first CSS | Dark theme observatory aesthetic. JIT compilation. Trunk integrates with Tailwind via PostCSS. |
| Stylance | latest | Scoped CSS modules | For component-specific styles that Tailwind can't handle (complex animations, graph styling). |

### Infrastructure

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Docker | latest | Container orchestration | Multi-stage builds. Separate services for app, Lean4 LSP, Agent OS. |
| Docker Compose | latest | Service orchestration | Define 3 services: (1) Axum app server, (2) Lean4 LSP service, (3) Agent OS for Claude. Single `docker compose up`. |

## Docker Deployment Architecture

```
docker-compose.yml
  |
  +-- studio (Axum + Leptos SPA static files)
  |     Port 8080 (HTTP/WS)
  |     Volumes: project git repo, .sorry-db, etc.
  |
  +-- lean4-lsp (Lean4 + elan + Mathlib oleans)
  |     Internal only (no exposed port)
  |     WebSocket from studio service
  |     Volumes: project sources (read-only), Mathlib cache
  |
  +-- agent (Agent OS + Claude config)
        Internal only
        Volumes: project sources (read-only)
```

### Dockerfile Strategy (Lean4 Service)

Multi-stage build:
1. **Builder stage:** Install elan, download Lean4 toolchain matching project, `lake exe cache get` for Mathlib oleans
2. **Runtime stage:** Copy built toolchain + cached oleans, minimal runtime deps
3. **Key optimization:** Mathlib oleans are ~2GB. Cache them in a Docker volume, not the image layer.

The official `leanprovercommunity/lean4` Docker image exists on Docker Hub and can serve as a base.

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| UI Framework | Leptos 0.8 | Dioxus 0.6, Yew 0.21 | Leptos has finest reactivity, smallest bundles, most active ecosystem. Dioxus is React-like (VDOM). Yew is older, slower development. |
| Build Tool | Trunk | cargo-leptos | cargo-leptos is for SSR apps. Trunk is the correct tool for CSR-only SPAs. |
| Charts | leptos-chartistry | leptos-helios | Helios is immature (15 stars, unverified claims). Chartistry is focused and community-endorsed. |
| 3D Graphs | 3d-force-graph (JS) | kiss3d, Bevy | JS library is battle-tested for this exact use case. Pure-Rust alternatives are either too simple (kiss3d) or too heavy (Bevy). |
| 2D DAG | d3-dag | dagre-d3 | dagre is abandoned (2015, no updates). d3-dag is maintained with Sugiyama, Zherebko, Grid layouts. |
| Editor | Monaco (via wasm-bindgen) | CodeMirror 6 | Monaco is required -- lean4monaco is built on it. CodeMirror would need a ground-up Lean4 integration. |
| Lean4 runtime | Server-side process | WASM (Emscripten) | Lean4 Emscripten build is WIP, not production-ready. Browser WASM requires full Mathlib in memory. Lean4web proves server-side works. |
| Data storage | Server-side SQLite + REST | SQLite WASM + OPFS | OPFS adds Web Worker complexity for small data. Server SQLite is simpler and enables shared state across components. |
| App platform | Axum (standalone) | Agent OS (full platform) | Agent OS is an agent sandbox, not a web server. Cannot serve HTTP or host frontends. |
| Component library | Custom + Tailwind | Thaw UI 0.5-beta | Thaw follows Fluent Design (Microsoft aesthetic). Observatory needs custom dark theme, not a design system. |
| Monaco bindings | Direct wasm-bindgen | rust-monaco crate | rust-monaco (v0.4.0) has Yew components but no Leptos support. Easier to write minimal wasm-bindgen bindings directly. |

## Installation

```bash
# Rust toolchain
rustup target add wasm32-unknown-unknown
cargo install trunk

# Core Leptos app
cargo add leptos@0.8 --features csr
cargo add leptos_router@0.8
cargo add leptos-use@0.18 --features use_websocket
cargo add leptos-fetch
cargo add leptos-chartistry
cargo add wasm-bindgen@0.2
cargo add web-sys@0.3 --features "HtmlDivElement,HtmlElement,Document,Window"
cargo add serde@1 --features derive
cargo add serde_json@1

# Backend (Axum API server -- separate crate in workspace)
cargo add axum@0.8
cargo add tokio@1 --features full
cargo add tower-http --features "cors,compression-br,fs"
cargo add tokio-tungstenite
cargo add rusqlite --features bundled
cargo add serde@1 --features derive
cargo add serde_json@1

# Dev dependencies
cargo add --dev wasm-bindgen-test

# Frontend JS dependencies (via npm/CDN for Monaco)
# monaco-editor (CDN or bundled)
# lean4monaco (npm)
# @leanprover/infoview (npm)
# 3d-force-graph (npm)
# d3-dag (npm)

# Tailwind CSS
npm install -D tailwindcss@4
```

## Workspace Structure

```
physproof-studio/
  Cargo.toml (workspace)
  studio-app/          # Leptos CSR SPA (wasm32-unknown-unknown)
    Cargo.toml
    src/
    index.html         # Trunk entry point
    Trunk.toml
  studio-server/       # Axum API + WS proxy (native)
    Cargo.toml
    src/
  studio-shared/       # Shared types (sorry-db models, etc.)
    Cargo.toml
    src/
  docker/
    Dockerfile.app
    Dockerfile.lean4
    docker-compose.yml
  js/                  # Monaco, 3d-force-graph, lean4monaco
    package.json
```

## Sources

- [Leptos 0.8.17 on crates.io](https://crates.io/crates/leptos) -- current stable version verified
- [Leptos Book: JS Interop](https://book.leptos.dev/web_sys.html) -- NodeRef + wasm-bindgen pattern
- [Leptos Book: CSR Deployment](https://book.leptos.dev/deployment/csr.html) -- Trunk build process
- [Agent OS GitHub](https://github.com/rivet-dev/agent-os) -- v0.1.1, 63% Rust, agent-only platform
- [Agent OS Official Site](https://rivet.dev/agent-os/) -- confirms agent sandbox, no HTTP serving
- [lean4monaco GitHub](https://github.com/hhu-adam/lean4monaco) -- WebSocket to Lean4 LSP, requires server backend
- [lean4web GitHub](https://github.com/leanprover-community/lean4web) -- Express.js + WS proxy + bubblewrap architecture
- [lean4web Backend Architecture](https://deepwiki.com/leanprover-community/lean4web/2.2-backend-services) -- detailed process management
- [leptos-use 0.18.0](https://docs.rs/crate/leptos-use/latest/features) -- 85 feature flags
- [3d-force-graph](https://github.com/vasturiano/3d-force-graph) -- ThreeJS 3D force-directed graph
- [d3-dag](https://github.com/erikbrinkman/d3-dag) -- Sugiyama DAG layout
- [leptos-chartistry](https://github.com/feral-dot-io/leptos-chartistry) -- extensible Leptos charts
- [SQLite WASM persistence state 2025](https://www.powersync.com/blog/sqlite-persistence-on-the-web) -- OPFS vs IndexedDB analysis
- [rust-monaco v0.4.0](https://github.com/siku2/rust-monaco) -- Yew-only components, no Leptos
- [kiss3d revival blog](https://dimforge.com/blog/2026/01/09/reviving-kiss3d-a-simple-3d-and-2d-graphics-engine/) -- now wgpu-based
- [leanprovercommunity/lean4 Docker](https://hub.docker.com/r/leanprovercommunity/lean4) -- official Docker image
- [awesome-leptos ecosystem](https://github.com/leptos-rs/awesome-leptos) -- full ecosystem catalog
