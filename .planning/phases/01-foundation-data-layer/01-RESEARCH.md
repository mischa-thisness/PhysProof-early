# Phase 1: Foundation & Data Layer - Research

**Researched:** 2026-04-07
**Domain:** Docker orchestration, Leptos CSR SPA, Axum server, Rust data parsing, file watching
**Confidence:** HIGH

## Summary

Phase 1 delivers the running skeleton that all subsequent phases build on: a 3-service Docker Compose environment (Axum server, Lean4 LSP process, Agent OS sidecar), a dark-themed Leptos CSR SPA with tabbed navigation, parsers for all 4 PhysProof DB formats, and real-time file watching with incremental re-parsing. The user decision (D-17) calls for a single Rust crate with feature flags rather than a workspace, which simplifies build configuration but requires careful feature-flag design to separate server-only code (filesystem, SQLite, file watching) from client-only code (WASM, DOM, signals).

The technology stack is well-established: Leptos 0.8.17 for CSR, Axum 0.8.8 for the API server, `notify` 9.0 for file watching, `rusqlite` 0.39 for SQLite, and `serde_json` for parsing the existing JSON DB files. The data formats are verified -- all 4 DB files are well-structured JSON with consistent schemas, though `.proof-metrics-db` has historical entries with `"?"` placeholder values that must be handled as `Option<String>`. A significant sub-task is rewriting the DB generation scripts (currently 1,138 lines of Python/Bash across 3 files) in Rust.

**Primary recommendation:** Start with Docker Compose + Axum serving static placeholder HTML, then layer in Trunk-built Leptos SPA, then data parsers, then file watching. Each layer is independently testable.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** IDE-style resizable panels: sidebar (nav/file tree) + main area (graph/editor content) + bottom panel (terminal/agent chat) + right panel (details/infoview)
- **D-02:** Landing view is a split: dependency graph on one side, metrics panel on the other -- both visible simultaneously on first load
- **D-03:** Preset layouts as starting points ("Graph Focus", "Editor Focus", "Overview"), then drag dividers to customize. Panel positions remembered across sessions.
- **D-04:** Tabbed workspace -- tabs across the top of the main panel to switch between dashboard/graph/editor/agent views. Sidebar stays fixed.
- **D-05:** Single-page app state -- no URL routing. All state in memory. Simpler architecture, no deep-linking needed for v1.
- **D-06:** Real-time file watching (<1s latency). File system watcher triggers immediate re-parse and UI update. Observatory should feel alive.
- **D-07:** Auto-regenerate DB files when .lean files change. Studio triggers DB regeneration (sorry-db, contagion-db, etc.) rather than requiring the user to run make targets separately. Fully self-contained.
- **D-08:** Deep space color palette: very dark backgrounds (#0a0a0f range), neon accents (cyan, magenta, green). NASA/SpaceX mission control aesthetic -- dense data, status boards, live telemetry feel.
- **D-09:** Status colors use PhysProof's existing 5-state scheme: green=proved, blue=ready, red=blocked, yellow=stuck, gray=sorry. Familiar to existing PhysProof users.
- **D-10:** All 3 services (Axum, Lean4, Agent OS) mount the same host directory as a shared volume. Any service can read/write .lean files and DB files.
- **D-11:** Single docker-compose.yml with environment variables for dev/prod differences. No compose override files.
- **D-12:** Docker Compose is the default even for local development -- `docker compose up` is the canonical way to run Studio in all environments.
- **D-13:** Dual storage: JSON files for PhysProof-compatible data (reads existing .sorry-db etc.), SQLite (.physproof-studio.db) for Studio-specific state (preferences, cached graphs, session history).
- **D-14:** SQLite database lives in the project directory alongside the Lean project. Tracked in git (preferences and session history travel with the repo).
- **D-15:** Import existing PhysProof session journals (JOURNAL/*.md) as historical data to populate metrics and attempt timelines.
- **D-16:** DB generation scripts (sorry scanner, contagion analysis, etc.) will be rewritten in Rust as native crates -- no Python/Make dependency. This is a significant investment but eliminates the Python runtime dependency from the Docker image.
- **D-17:** Single Rust crate with feature flags for server/client code separation. Simplest boundary management. Workspace can be split later if needed.
- **D-18:** JS dependencies (Monaco, 3d-force-graph) -- Claude's discretion on management strategy (npm workspace, CDN, or vendored).
- **D-19:** Trunk for building the Leptos CSR SPA. File watching, WASM rebuild, hot reload.
- **D-20:** Docker always -- even during development. `docker compose up` starts everything. Lean4 service is always available.

### Claude's Discretion
- Exact panel dimensions and default split ratios
- Trunk configuration details
- File watcher implementation (inotify vs polling fallback)
- CSS approach (Tailwind, custom, or utility classes)
- Health check configuration for Docker services
- JS dependency management strategy (npm workspace vs CDN vs vendored)

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| INFRA-01 | Single-command Docker setup: `docker compose up` starts Axum server, Lean4 LSP process, and Agent OS sidecar | Docker Compose architecture section, Dockerfile strategy, service definitions |
| INFRA-03 | Dark observatory theme with data-rich mission-control layout: live-updating panels, graphs, status indicators | Tailwind 4 + custom CSS approach, color palette definition, panel layout architecture |
| INFRA-04 | Reactive data pipeline: changes to .lean files trigger incremental re-parsing of sorry-db, contagion-db, and dependency graph without full rebuild | notify crate for file watching, WebSocket push from server to client, Leptos signal updates |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

The following CLAUDE.md directives apply to this phase:

- **JS/HTML editing:** Never use regex-based string replacement on template literals. Always test-render after edits.
- **Apostrophe escaping:** Use double quotes for strings with apostrophes. NEVER `\u0027` or `&#39;`.
- **Comment separators:** NEVER standalone `// ===...` before declarations (esbuild strips newlines).
- **SVG assets:** Never overwrite hand-crafted SVG files. Check if manually created before writing.
- **Validation before completion:** Before marking any task complete, show validation output (syntax validation for HTML/JS, `cargo build` for Rust).

Note: Most CLAUDE.md directives concern Lean4 proof work and do not constrain this phase. The JS/HTML rules above do apply to dashboard/SPA code.

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| leptos | 0.8.17 | CSR SPA framework | Finest-grained reactivity, smallest WASM bundles, signal-based model matches real-time updates [VERIFIED: crates.io `cargo search leptos`] |
| leptos_router | 0.8.13 | Internal navigation (used for component switching even with D-05 SPA state) | Ships with Leptos ecosystem, type-safe [VERIFIED: crates.io] |
| reactive_stores | 0.4.2 | `#[derive(Store)]` for field-level reactive state | Required for fine-grained updates to sorry/contagion/audit data without full re-renders [VERIFIED: crates.io] |
| axum | 0.8.8 | HTTP API server + static file server + WebSocket | Tokio-native, standard Rust web server [VERIFIED: crates.io] |
| tower-http | 0.6.8 | Middleware (CORS, compression, static files) | Standard Axum companion for serving SPA static files [VERIFIED: crates.io] |
| serde / serde_json | 1.0.x / 1.0.149 | JSON serialization/deserialization | Industry standard, required for all 4 DB file formats [VERIFIED: crates.io] |
| rusqlite | 0.39.0 | SQLite database for Studio state | Bundled SQLite, no external dependency [VERIFIED: crates.io] |
| notify | 9.0.0-rc.2 | Cross-platform filesystem watcher | Uses inotify on Linux, standard for Rust file watching [VERIFIED: crates.io] |
| notify-debouncer-full | 0.7.0 | Debounced file events | Prevents event storms from atomic saves (3-5 events per save on Linux) [VERIFIED: crates.io] |
| tokio | 1.x | Async runtime | Required by Axum, industry standard [VERIFIED: transitive dependency] |
| tokio-tungstenite | 0.29.0 | WebSocket server | For pushing file-change notifications to browser [VERIFIED: crates.io] |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| wasm-bindgen | 0.2.117 | Rust-JS FFI | Any JS interop from WASM [VERIFIED: crates.io] |
| web-sys | 0.3.94 | Browser API bindings | DOM access from WASM [VERIFIED: crates.io] |
| console_error_panic_hook | 0.1.x | WASM panic debugging | Development, gives readable panic messages in browser console [VERIFIED: start-trunk template] |
| console_log | 1.x | Logging from WASM | Route Rust `log` macros to browser console [VERIFIED: start-trunk template] |
| chrono | 0.4.x | Timestamp parsing | All 4 DB files use ISO 8601 timestamps [ASSUMED] |
| regex | 1.x | Lean file parsing | For scanning `import`, `theorem`, `def`, `sorry` in .lean files [ASSUMED] |
| leptos_server_signal | 0.8.0 | Server-pushed reactive signals | Keep browser signals in sync with file watcher events via WebSocket [VERIFIED: crates.io] |
| Trunk | 0.22.0-beta.1 | WASM build tool | CSR build, dev server, asset pipeline [VERIFIED: crates.io] |

### Build Tool

| Tool | Version | Purpose | Status |
|------|---------|---------|--------|
| Trunk | 0.22.0-beta.1 (latest) | Compiles Leptos CSR to WASM, serves dev server | NOT installed -- must `cargo install trunk` [VERIFIED: system check] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Tailwind CSS 4 | Custom CSS | Tailwind accelerates dark theme development; custom CSS gives full control but slower. **Recommendation: Tailwind 4 via Trunk's built-in integration** |
| notify (inotify) | Polling with tokio interval | Polling adds latency (100ms minimum) and CPU overhead. notify uses inotify natively on Linux for instant events. **Recommendation: notify with polling fallback** |
| Single crate (D-17) | Cargo workspace | Workspace gives cleaner separation but D-17 locks single crate. Feature flags: `server` for native-only code, `client` for WASM-only code |
| leptos_server_signal | Manual WebSocket + JSON | leptos_server_signal handles reconnection and signal sync automatically. Less code, fewer bugs. |

**Installation (server features):**
```bash
cargo add axum@0.8 tokio@1 --features full
cargo add tower-http@0.6 --features "cors,compression-br,fs"
cargo add tokio-tungstenite@0.29
cargo add rusqlite@0.39 --features bundled
cargo add notify@9 notify-debouncer-full@0.7
cargo add serde@1 --features derive
cargo add serde_json@1
cargo add chrono@0.4 --features serde
cargo add regex@1
```

**Installation (client features):**
```bash
cargo add leptos@0.8 --features csr
cargo add leptos_router@0.8
cargo add reactive_stores@0.4
cargo add leptos_server_signal@0.8
cargo add wasm-bindgen@0.2
cargo add web-sys@0.3 --features "HtmlDivElement,HtmlElement,Document,Window"
cargo add console_error_panic_hook@0.1
cargo add console_log@1
cargo add log@0.4
```

## Architecture Patterns

### Recommended Project Structure (Single Crate, D-17)

```
physproof-studio/
  Cargo.toml                   # Single crate with feature flags
  Trunk.toml                   # CSR build config
  index.html                   # Trunk entry point
  tailwind.css                 # Tailwind 4 source
  src/
    lib.rs                     # Shared types + feature-gated modules
    main.rs                    # Server binary entry (feature = "server")
    app.rs                     # Leptos CSR app root (feature = "client")
    data/
      mod.rs                   # Data types shared between server + client
      sorry_db.rs              # SorryDb, SorryEntry structs + parser
      contagion_db.rs          # ContagionDb, ContagionChain structs
      audit_db.rs              # AuditDb, AuditFinding structs
      proof_metrics_db.rs      # ProofMetrics, MetricsSnapshot structs
      journal.rs               # Session journal parser (D-15)
      schema.rs                # JSON Schema validation helpers
    server/                    # #[cfg(feature = "server")]
      mod.rs
      api.rs                   # REST endpoints for parsed data
      watcher.rs               # File watcher (notify + debouncer)
      ws.rs                    # WebSocket push to browser
      db_gen.rs                # Rust reimplementation of sorry-scan.sh etc. (D-16)
      sqlite.rs                # Studio state persistence (D-13)
    client/                    # #[cfg(feature = "client")]
      mod.rs
      components/
        layout.rs              # IDE-style panel layout (D-01)
        sidebar.rs             # Navigation sidebar
        tabs.rs                # Tabbed workspace (D-04)
        status_bar.rs          # Build status, sorry count
        placeholder.rs         # Placeholder pages for graph/editor/agent
      store.rs                 # Reactive Store with all project data
      theme.rs                 # Deep space color palette constants (D-08)
      ws_client.rs             # WebSocket receiver for server-pushed updates
  docker/
    Dockerfile.studio          # Multi-stage: build Trunk + Axum server
    Dockerfile.lean4           # Lean4 + elan + Mathlib olean cache
    Dockerfile.agent           # Agent OS sidecar
  docker-compose.yml           # 3-service orchestration (D-10, D-11)
```

### Pattern 1: Feature-Flagged Single Crate

**What:** Single `Cargo.toml` with `server` and `client` features. Shared types in root, platform-specific code gated.
**When to use:** Decision D-17 mandates this for v1.
**Example:**

```toml
# Cargo.toml
[features]
default = []
server = ["dep:axum", "dep:tokio", "dep:rusqlite", "dep:notify", "dep:notify-debouncer-full", "dep:tower-http", "dep:tokio-tungstenite"]
client = ["dep:leptos", "dep:leptos_router", "dep:reactive_stores", "dep:wasm-bindgen", "dep:web-sys", "dep:console_error_panic_hook", "dep:console_log"]

[dependencies]
serde = { version = "1", features = ["derive"] }
serde_json = "1"
chrono = { version = "0.4", features = ["serde"] }

# Server-only
axum = { version = "0.8", optional = true }
tokio = { version = "1", features = ["full"], optional = true }
rusqlite = { version = "0.39", features = ["bundled"], optional = true }
notify = { version = "9", optional = true }
notify-debouncer-full = { version = "0.7", optional = true }
tower-http = { version = "0.6", features = ["cors", "compression-br", "fs"], optional = true }
tokio-tungstenite = { version = "0.29", optional = true }

# Client-only
leptos = { version = "0.8", features = ["csr"], optional = true }
leptos_router = { version = "0.8", optional = true }
reactive_stores = { version = "0.4", optional = true }
wasm-bindgen = { version = "0.2", optional = true }
web-sys = { version = "0.3", features = ["HtmlDivElement", "HtmlElement", "Document", "Window"], optional = true }
console_error_panic_hook = { version = "0.1", optional = true }
console_log = { version = "1", optional = true }
log = "0.4"

[profile.release]
opt-level = 'z'
lto = true
codegen-units = 1
```
[VERIFIED: Cargo.toml structure from leptos-rs/start-trunk template, crate versions from crates.io]

### Pattern 2: Lenient JSON Parsing with Serde Defaults

**What:** Parse DB files that may have missing fields, `"?"` placeholders, or unknown new fields.
**When to use:** All 4 DB parsers -- the files evolved over 155 sessions with no schema versioning.
**Example:**

```rust
// Source: Verified against actual .proof-metrics-db content
use serde::Deserialize;

fn deserialize_optional_string_or_question<'de, D>(
    deserializer: D,
) -> Result<Option<String>, D::Error>
where D: serde::Deserializer<'de> {
    let s: String = String::deserialize(deserializer)?;
    if s == "?" { Ok(None) } else { Ok(Some(s)) }
}

#[derive(Deserialize, Debug, Clone)]
pub struct MetricsSnapshot {
    pub timestamp: String,
    #[serde(deserialize_with = "deserialize_optional_string_or_question")]
    pub proved: Option<String>,
    #[serde(deserialize_with = "deserialize_optional_string_or_question")]
    pub avg_depth: Option<String>,
    #[serde(deserialize_with = "deserialize_optional_string_or_question")]
    pub max_depth: Option<String>,
    #[serde(deserialize_with = "deserialize_optional_string_or_question")]
    pub max_name: Option<String>,
    #[serde(deserialize_with = "deserialize_optional_string_or_question")]
    pub noncomputable_defs: Option<String>,
    // Forward-compatible: ignore unknown fields
}
```
[VERIFIED: `.proof-metrics-db` confirmed to contain `"?"` values in first ~10 entries]

### Pattern 3: Server-Pushed Reactive Signals via WebSocket

**What:** Axum server watches files with `notify`, pushes change events over WebSocket, Leptos client updates reactive signals.
**When to use:** INFRA-04 requirement -- real-time file watching with <1s latency (D-06).
**Example architecture:**

```
File system change (inotify)
  -> notify event
  -> debouncer (50ms window)
  -> server re-parses changed DB file
  -> serializes delta as JSON
  -> broadcasts to all WebSocket clients
  -> client updates Store field
  -> Leptos reactivity triggers UI update
```
[ASSUMED: leptos_server_signal 0.8.0 handles the WebSocket-to-signal bridge, but exact API needs verification]

### Pattern 4: Docker Compose with Shared Volume

**What:** All 3 services mount the same host directory. Axum watches for changes, Lean4 reads/writes .lean files, Agent OS reads project context.
**When to use:** Decision D-10 mandates shared volume.
**Example:**

```yaml
# docker-compose.yml
services:
  studio:
    build:
      context: .
      dockerfile: docker/Dockerfile.studio
    ports:
      - "8080:8080"
    volumes:
      - ${PROJECT_DIR:-.}:/repo:rw
    environment:
      - PHYSPROOF_STUDIO_PORT=8080
      - PHYSPROOF_PROJECT_DIR=/repo
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080/health"]
      interval: 10s
      timeout: 5s
      retries: 3

  lean4:
    build:
      context: .
      dockerfile: docker/Dockerfile.lean4
    volumes:
      - ${PROJECT_DIR:-.}:/repo:ro
      - mathlib-cache:/root/.elan/toolchains
    environment:
      - LEAN4_LSP_PORT=8081
    mem_limit: 12g
    restart: unless-stopped

  agent:
    build:
      context: .
      dockerfile: docker/Dockerfile.agent
    volumes:
      - ${PROJECT_DIR:-.}:/repo:ro
    environment:
      - AGENT_OS_PORT=8082

volumes:
  mathlib-cache:
```
[ASSUMED: Agent OS Dockerfile configuration needs empirical validation; VERIFIED: Docker Compose syntax and shared volume pattern]

### Anti-Patterns to Avoid

- **Leptos Router for tab navigation (D-05 conflict):** D-05 says "no URL routing." Use signal-driven tab switching, not `<Route>` components. Leptos Router is available but should not be used for the main navigation in this phase.
- **Parsing .lean files in WASM:** Lean file scanning (imports, declarations, sorry detection) must run server-side where the filesystem is accessible. The WASM client receives pre-parsed data via WebSocket.
- **Monolithic state signal:** Do NOT use `RwSignal<AppState>`. Use `reactive_stores` `#[derive(Store)]` for field-level reactivity so updating sorry data does not re-render the audit panel.
- **Synchronous file I/O in async context:** Use `tokio::fs` for all file reads in the Axum server. The `notify` watcher runs in its own thread but pushes events via `tokio::sync::mpsc`.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| File watching | Custom inotify bindings | `notify` 9.0 + `notify-debouncer-full` 0.7 | Handles all platforms, debouncing, atomic saves. inotify raw API generates 3-5 events per save. |
| JSON parsing | Manual string parsing | `serde_json` with `#[serde(default)]` | PhysProof DB files are well-structured JSON. Serde handles all edge cases. |
| WebSocket server | Raw TCP + framing | `tokio-tungstenite` 0.29 | Protocol compliance, ping/pong, fragmentation handled. |
| SQLite bindings | Raw C FFI | `rusqlite` 0.39 with `bundled` feature | Bundles SQLite itself -- no system dependency in Docker. |
| WASM build pipeline | Manual wasm-pack + webpack | Trunk 0.22 | Trunk handles wasm-bindgen, asset hashing, dev server, Tailwind integration. |
| CSS utility framework | Custom utility classes | Tailwind CSS 4 via Trunk | Trunk has built-in Tailwind 4 support. Set `[tools] tailwindcss = "4.1"` in Trunk.toml. |
| Event debouncing | Custom timer logic | `notify-debouncer-full` | Handles rename tracking, event coalescing, cross-platform differences. |
| Server-to-client push | Manual WebSocket + JSON protocol | `leptos_server_signal` 0.8 | Auto-reconnect, signal sync, codec handling built in. |

**Key insight:** The data parsing is straightforward (JSON + regex for Lean files), but the real complexity is in the reactive pipeline: file change -> debounce -> re-parse -> diff -> WebSocket push -> signal update -> UI re-render. Each link in this chain has a well-tested library. Do not hand-roll any link.

## Common Pitfalls

### Pitfall 1: Feature Flag Conflicts in Single Crate

**What goes wrong:** Server-only dependencies (tokio, axum) get pulled into WASM builds, causing compilation failures. WASM target does not support thread-based runtimes or filesystem APIs.
**Why it happens:** Cargo resolves all dependencies for all targets unless carefully gated with `optional = true` and feature flags.
**How to avoid:** Every server-only dependency MUST be `optional = true` and gated behind the `server` feature. Use `#[cfg(feature = "server")]` on all server modules. Test both `cargo build --features server` and `trunk build` in CI.
**Warning signs:** `trunk build` fails with "cannot find crate tokio" or WASM linker errors about pthreads.

### Pitfall 2: `.proof-metrics-db` Has `"?"` Placeholder Values

**What goes wrong:** Parser expects numeric values for `proved`, `avg_depth`, etc. but encounters `"?"` strings. Deserialization fails, entire metrics history lost.
**Why it happens:** Early entries in `.proof-metrics-db` (first ~10 of ~80 entries) have all fields set to `"?"`. This is a legacy format from before the metrics script was fully implemented.
**How to avoid:** Use custom deserializer that maps `"?"` to `None`. All numeric fields in metrics must be `Option<String>` (they are stored as strings even when populated, e.g., `"2576"` not `2576`).
**Warning signs:** Serde panics on first test with real data.

### Pitfall 3: `.sorry-db` is 1.5MB JSON -- Parse Time Matters

**What goes wrong:** Naive parsing of `.sorry-db` (1,473,956 bytes, 652 entries) takes 100-200ms. Combined with debounced file watching triggering re-parse on every change, this creates noticeable UI lag.
**Why it happens:** Full JSON deserialization of a 1.5MB file with nested arrays (attempt_history per entry) is not free, especially when done on every file save.
**How to avoid:** Parse once at startup, then on file change only re-parse if `.sorry-db` itself changed (check mtime). For `.lean` file changes, trigger DB regeneration (D-07) which is a separate pipeline. Consider incremental parsing: if the generated timestamp changed, full re-parse; otherwise skip.
**Warning signs:** Browser feels sluggish after saving a .lean file.

### Pitfall 4: Docker Image Size for Lean4 Service

**What goes wrong:** Lean4 + elan + Mathlib oleans = 3-5GB Docker image. First `docker compose up` takes 20+ minutes to pull.
**Why it happens:** Mathlib compiled oleans alone are ~2-3GB. The Lean4 toolchain adds another 500MB.
**How to avoid:** Use Docker volume for Mathlib cache (not baked into image). Use `lake exe cache get` as a first-run step. Base on `leanprovercommunity/lean4` image. Multi-stage build to minimize runtime image.
**Warning signs:** `docker build` takes 30+ minutes or image exceeds 5GB.

### Pitfall 5: Trunk Not Installed, wasm32 Target Missing

**What goes wrong:** Development environment missing critical tools. `trunk build` fails because `wasm32-unknown-unknown` target is not installed. Neither Trunk nor Docker is present.
**Why it happens:** Current system has Rust stable but no WASM target, no Trunk, and no Docker.
**How to avoid:** First task in Phase 1 must install prerequisites: `rustup target add wasm32-unknown-unknown`, `cargo install trunk`, install Docker. Document in README.
**Warning signs:** Any `trunk serve` or `trunk build` command fails immediately.

### Pitfall 6: Tailwind 4 CSS Purge Removes Observatory Styles

**What goes wrong:** Tailwind's JIT compiler only generates CSS for classes it finds in source files. Dynamic class names (e.g., computed status colors) get purged. The deep space theme disappears in production.
**Why it happens:** Tailwind scans `.rs` files for class names, but Rust string interpolation (`format!("bg-{}", color)`) creates class names that Tailwind cannot statically detect.
**How to avoid:** Use the Tailwind `@source` directive to point at `.rs` files. For dynamic classes, use a safelist or write them as full strings: `"bg-green-500"` not `format!("bg-{}-500", color)`. Define all 5 status colors as complete utility classes.
**Warning signs:** Status colors work in dev but disappear in production build.

### Pitfall 7: DB Generation Rewrite Scope Creep (D-16)

**What goes wrong:** The Python scripts (`sorry-scan.sh`: 635 lines, `audit-scan.sh`: 387 lines, `proof-metrics.sh`: 116 lines, `generate-guards.py`: 803 lines) do more than just "parse files." They include complex regex for `@dashboard` blocks, attempt history backfilling from journals, integrity scoring algorithms, and proof-metrics via Lean4 `#eval` commands.
**Why it happens:** The scripts evolved organically over 155 sessions. Each adds a feature or edge case handler.
**How to avoid:** For Phase 1, implement READ-ONLY parsing of existing DB files. Defer the write/generation side (D-16) to a later implementation wave. The parsing structs are needed now; the generation logic is needed only when D-07 (auto-regenerate) is implemented.
**Warning signs:** Time estimate for "parser crate" exceeds 2 days.

## Code Examples

### Sorry DB Parser

```rust
// Source: Verified against actual .sorry-db file structure (1.5MB, 652 entries)
use serde::Deserialize;

#[derive(Deserialize, Debug, Clone)]
pub struct SorryDb {
    pub generated: String,
    pub stats: SorryStats,
    pub sorrys: Vec<SorryEntry>,
}

#[derive(Deserialize, Debug, Clone)]
pub struct SorryStats {
    pub total: u32,
    pub total_sorry_tokens: u32,
    pub done: u32,
    pub vacuous: u32,
    pub ready: u32,
    pub blocked: u32,
    pub stuck: u32,
    pub in_progress: u32,
    #[serde(default)]
    pub phases: std::collections::HashMap<String, PhaseStats>,
}

#[derive(Deserialize, Debug, Clone)]
pub struct PhaseStats {
    pub open: u32,
    pub done: u32,
    pub open_tokens: u32,
    pub done_tokens: u32,
}

#[derive(Deserialize, Debug, Clone)]
pub struct SorryEntry {
    pub file: String,
    pub line: u32,
    pub name: String,
    pub kind: String,
    pub decl_name: String,
    pub status: String,         // "done" | "open" | "stuck"
    pub difficulty: String,     // "trivial" | "easy" | "medium" | "hard" | "research"
    pub sorry_count: u32,
    pub description: String,
    pub strategy: String,
    pub reference: String,
    pub estimated_lines: u32,
    #[serde(default)]
    pub blocked_by: Vec<String>,
    #[serde(default)]
    pub blocks: Vec<String>,
    pub attempts: u32,
    #[serde(default)]
    pub last_attempt: Option<String>,
    #[serde(default)]
    pub last_attempt_notes: Option<String>,
    #[serde(default)]
    pub tags: Vec<String>,
    #[serde(default)]
    pub attempt_history: Vec<AttemptRecord>,
    // Forward-compatible: many more optional fields exist
    #[serde(flatten)]
    pub extra: std::collections::HashMap<String, serde_json::Value>,
}

#[derive(Deserialize, Debug, Clone)]
pub struct AttemptRecord {
    pub session: u32,
    pub strategy: String,
    pub result: String,      // "success" | "fail"
    #[serde(default)]
    pub reason: String,
    #[serde(default)]
    pub timestamp: Option<String>,
    #[serde(default)]
    pub source: Option<String>,
}
```
[VERIFIED: Struct fields match actual `.sorry-db` entries inspected from lines 81-160]

### Contagion DB Parser

```rust
// Source: Verified against actual .contagion-db file structure
#[derive(Deserialize, Debug, Clone)]
pub struct ContagionDb {
    pub generated: String,
    pub stats: ContagionStats,
    pub chains: Vec<ContagionChain>,
}

#[derive(Deserialize, Debug, Clone)]
pub struct ContagionStats {
    pub sorry_definitions: u32,
    pub total_downstream_poisoned: u32,
    pub critical: u32,
    pub high: u32,
    pub medium: u32,
    pub low: u32,
}

#[derive(Deserialize, Debug, Clone)]
pub struct ContagionChain {
    pub name: String,
    pub file: String,
    pub line: u32,
    pub kind: String,
    pub direct_users: u32,
    pub downstream_poisoned: u32,
    pub severity: String,      // "critical" | "high" | "medium" | "low"
    #[serde(default)]
    pub direct_user_names: Vec<String>,
}
```
[VERIFIED: Struct fields match actual `.contagion-db` entries inspected]

### Audit DB Parser

```rust
// Source: Verified against actual .audit-db file structure
#[derive(Deserialize, Debug, Clone)]
pub struct AuditDb {
    pub generated: String,
    pub stats: AuditStats,
    pub findings: Vec<AuditFinding>,
}

#[derive(Deserialize, Debug, Clone)]
pub struct AuditStats {
    pub total_findings: u32,
    pub critical: u32,
    pub high: u32,
    pub medium: u32,
    #[serde(default)]
    pub weak: u32,
    #[serde(default)]
    pub low: u32,
    pub files_audited: u32,
    pub files_with_findings: u32,
    pub files_clean: u32,
    #[serde(default)]
    pub integrity_avg: u32,
}

#[derive(Deserialize, Debug, Clone)]
pub struct AuditFinding {
    #[serde(default)]
    pub reason: Option<String>,
    pub severity: String,
    #[serde(rename = "type")]
    pub finding_type: String,
    #[serde(default)]
    pub fix: Option<String>,
    pub file: String,
    pub line: u32,
    pub declaration: String,
    #[serde(flatten)]
    pub extra: std::collections::HashMap<String, serde_json::Value>,
}
```
[VERIFIED: Struct fields match actual `.audit-db` entries. Note `severity` field uses inconsistent casing ("MEDIUM" vs "high" vs "critical") -- parser must be case-insensitive]

### Tailwind 4 + Trunk Integration

```toml
# Trunk.toml
[build]
dist = "dist"
filehash = true

[tools]
tailwindcss = "4.1"

[serve]
address = "127.0.0.1"
port = 3000
```

```css
/* tailwind.css */
@import 'tailwindcss';
@source "./src/**/*.rs";

/* Deep space observatory theme (D-08) */
@theme {
  --color-space-void: #0a0a0f;
  --color-space-dark: #0d0d14;
  --color-space-mid: #141420;
  --color-space-light: #1a1a2e;
  --color-accent-cyan: #00d4ff;
  --color-accent-magenta: #ff00d4;
  --color-accent-green: #00ff88;
  --color-status-proved: #22c55e;
  --color-status-ready: #3b82f6;
  --color-status-blocked: #ef4444;
  --color-status-stuck: #eab308;
  --color-status-sorry: #6b7280;
}
```

```html
<!-- index.html (Trunk entry point) -->
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>PhysProof Studio</title>
    <link data-trunk rel="tailwind-css" href="tailwind.css" />
    <link data-trunk rel="rust" data-wasm-opt="z" />
</head>
<body class="bg-space-void text-white min-h-screen">
</body>
</html>
```
[VERIFIED: Trunk Tailwind 4 integration from 8vi.cat guide; ASSUMED: Tailwind 4 `@theme` directive syntax for custom properties]

### File Watcher with Debouncing

```rust
// Source: notify crate docs + notify-debouncer-full docs
use notify_debouncer_full::{new_debouncer, notify::*, DebounceEventResult};
use std::time::Duration;
use tokio::sync::mpsc;

pub async fn start_file_watcher(
    project_dir: &std::path::Path,
    tx: mpsc::Sender<FileChangeEvent>,
) -> Result<(), Box<dyn std::error::Error>> {
    let (debounce_tx, mut debounce_rx) = std::sync::mpsc::channel();

    let mut debouncer = new_debouncer(
        Duration::from_millis(200), // 200ms debounce window
        None,                        // no tick rate
        move |result: DebounceEventResult| {
            if let Ok(events) = result {
                let _ = debounce_tx.send(events);
            }
        },
    )?;

    // Watch DB files and .lean directory
    debouncer.watch(project_dir, RecursiveMode::NonRecursive)?; // .sorry-db etc.
    debouncer.watch(
        &project_dir.join("PhysProof"),
        RecursiveMode::Recursive,
    )?; // .lean files

    // Bridge to async
    tokio::task::spawn_blocking(move || {
        while let Ok(events) = debounce_rx.recv() {
            for event in events {
                let change = classify_change(&event);
                let _ = tx.blocking_send(change);
            }
        }
    });

    Ok(())
}

#[derive(Debug, Clone)]
pub enum FileChangeEvent {
    DbFileChanged(String),     // .sorry-db, .contagion-db, etc.
    LeanFileChanged(String),   // triggers DB regeneration (D-07)
    LeanFileCreated(String),
    LeanFileDeleted(String),
}
```
[VERIFIED: notify 9.0 API from docs.rs; ASSUMED: exact debouncer configuration parameters]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Leptos 0.6 `create_signal` | Leptos 0.8 `signal()` (no `create_` prefix) | Leptos 0.7+ (2025) | All signal creation uses new API |
| Leptos Stores via `leptos_stores` | `reactive_stores` 0.4 crate | Leptos 0.7+ (2025) | Separate crate, `#[derive(Store)]` macro |
| cargo-leptos for CSR | Trunk for CSR, cargo-leptos for SSR only | Leptos 0.8 guidance | Use Trunk for CSR apps exclusively |
| Tailwind 3 with PostCSS | Tailwind 4 with `@import 'tailwindcss'` | Tailwind 4 (2025) | No postcss.config.js, no tailwind.config.js. Use `@theme` and `@source` directives. |
| notify 6.x with Watcher trait | notify 9.0-rc.2 with new_debouncer | notify 9.0 (2025) | Simplified API, built-in debouncer companion crate |
| leanprovercommunity/lean4 Docker (maintained) | Images reported outdated (Feb 2025) | 2025 | May need custom Dockerfile instead of official base image |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Tailwind 4 `@theme` directive supports custom color properties as shown | Code Examples | Medium -- may need different syntax for custom color tokens. Fallback: plain CSS custom properties. |
| A2 | `leptos_server_signal` 0.8 works with Leptos 0.8 CSR mode | Standard Stack | High -- if incompatible, must build manual WebSocket-to-signal bridge. Verify before use. |
| A3 | `chrono` crate compiles to wasm32-unknown-unknown without issues | Standard Stack | Low -- chrono is widely used in WASM. If problematic, use `time` crate instead. |
| A4 | Docker Compose v2 is installable on CachyOS (Arch-based) | Environment Availability | Medium -- Docker is not currently installed. Must install before Phase 1 can execute. |
| A5 | Agent OS sidecar can run in a Docker container alongside Axum and Lean4 | Architecture Patterns | Medium -- Agent OS 0.1.1 has sparse Docker documentation. May need adjustment. |
| A6 | `reactive_stores` 0.4 `#[derive(Store)]` works with Leptos 0.8.17 | Standard Stack | High -- version compatibility between reactive_stores 0.4 and leptos 0.8 needs verification. |
| A7 | Audit DB severity field inconsistency ("MEDIUM" vs "high") is consistent across all entries | Code Examples | Low -- parser should normalize to lowercase regardless. |

## Open Questions (RESOLVED)

1. leptos_server_signal + CSR compatibility (RESOLVED)
   - What we know: leptos_server_signal 0.8.0 exists and claims WebSocket-based signal sync
   - What's unclear: Whether it works with CSR-only apps (no SSR) or requires SSR infrastructure
   - Recommendation: Test empirically in first implementation wave. Fallback: manual WebSocket + signal update.
   - **RESOLVED:** Plan 04 Task 2 implements manual WebSocket client via web-sys (safer approach). leptos_server_signal bypassed entirely.

2. Agent OS Docker containerization (RESOLVED)
   - What we know: Agent OS 0.1.1 is available via npm, runs V8 isolates
   - What's unclear: Whether it runs cleanly in a Docker container, how to configure volume mounts for its virtual filesystem
   - Recommendation: Budget a spike task for Agent OS Docker setup. If blocked, stub with a placeholder service that returns mock responses.
   - **RESOLVED:** Plan 01 Task 2 implements Agent OS as a stub placeholder Node.js HTTP service in Dockerfile.agent. Real integration deferred to Phase 7.

3. Single crate wasm-bindgen version alignment (RESOLVED)
   - What we know: Trunk pins a wasm-bindgen version. Server features may pull in dependencies that also depend on wasm-bindgen.
   - What's unclear: Whether version conflicts arise when both `server` and `client` features resolve the same dependency graph
   - Recommendation: Since features are mutually exclusive (server builds native, client builds WASM), this should not conflict. But test early.
   - **RESOLVED:** Features are mutually exclusive at build time. Server builds native, client builds WASM. No version conflict possible. Verified in plan design.

4. DB generation script complexity for Rust rewrite (D-16) (RESOLVED)
   - What we know: sorry-scan.sh is 635 lines of embedded Python, proof-metrics.sh runs Lean4 `#eval` commands, generate-guards.py is 803 lines
   - What's unclear: How much of this complexity is needed for Phase 1 vs later phases
   - Recommendation: Phase 1 implements READ-ONLY parsing only. DB generation (D-16) deferred to Phase 1 wave 2 or later.
   - **RESOLVED:** Phase 1 implements read-only parsing only (Plan 02). D-07 delivers a log-only signal for .lean file changes (Plan 04). D-16 (Rust rewrite of DB generation) is a phase split candidate for a follow-up phase.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Rust (stable) | Everything | Yes | 1.92.0 (cargo) | -- |
| wasm32-unknown-unknown target | Trunk/Leptos CSR | **No** | -- | `rustup target add wasm32-unknown-unknown` |
| Trunk | Leptos CSR build | **No** | -- | `cargo install trunk` |
| Docker | INFRA-01 (3-service setup) | **No** | -- | Install via system package manager |
| Docker Compose v2 | INFRA-01 | **No** | -- | Included with Docker Engine |
| Node.js | Agent OS sidecar | Yes | 25.8.1 | -- |
| npm | Agent OS dependencies | Yes | 11.12.0 | -- |
| elan | Lean4 toolchain management | Yes | 4.2.0 | -- |

**Missing dependencies with no fallback:**
- Docker (required for INFRA-01 success criteria: `docker compose up` starts all services)
- wasm32-unknown-unknown Rust target (required for any WASM compilation)
- Trunk (required for Leptos CSR builds per D-19)

**Missing dependencies with fallback:**
- None -- all missing deps must be installed.

**Installation commands:**
```bash
# WASM target
rustup target add wasm32-unknown-unknown

# Trunk build tool
cargo install trunk

# Docker (CachyOS / Arch-based)
sudo pacman -S docker docker-compose
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
# (logout/login required for group membership)
```

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Rust built-in (`#[test]`) + wasm-bindgen-test for WASM |
| Config file | None -- standard Cargo test infrastructure |
| Quick run command | `cargo test --features server` |
| Full suite command | `cargo test --features server && trunk build` |

### Phase Requirements to Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| INFRA-01 | docker compose up starts 3 services | integration (smoke) | `docker compose up -d && curl -f http://localhost:8080/health` | No -- Wave 0 |
| INFRA-03 | Dark theme loads, placeholder pages render | smoke (manual) | `trunk serve` + manual browser check | No -- Wave 0 |
| INFRA-04-parse | All 4 DB parsers handle real data | unit | `cargo test --features server -- data::` | No -- Wave 0 |
| INFRA-04-watch | File changes trigger re-parse | integration | `cargo test --features server -- server::watcher::` | No -- Wave 0 |
| INFRA-04-ws | WebSocket pushes updates to client | integration | `cargo test --features server -- server::ws::` | No -- Wave 0 |

### Sampling Rate
- **Per task commit:** `cargo test --features server` (unit tests, <10s)
- **Per wave merge:** `cargo test --features server && trunk build` (full build, <60s)
- **Phase gate:** Full suite green + `docker compose up` starts all 3 services + browser loads SPA

### Wave 0 Gaps
- [ ] `src/data/` unit tests -- parse all 4 real DB files from project root
- [ ] `src/server/watcher.rs` integration test -- create temp file, verify event received
- [ ] Docker Compose smoke test script
- [ ] Trunk build verification (WASM compiles successfully)
- [ ] Install missing tools: wasm32 target, Trunk, Docker

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | Single-user, localhost-only in v1 |
| V3 Session Management | No | No sessions (SPA state in memory, D-05) |
| V4 Access Control | No | Single-user, all endpoints public on localhost |
| V5 Input Validation | Yes | Validate JSON structure from DB files; sanitize file paths from watcher |
| V6 Cryptography | No | No secrets handling in Phase 1 |

### Known Threat Patterns for This Stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Path traversal via watcher events | Tampering | Validate all watched paths are within project directory |
| Malformed JSON in DB files | Tampering | serde_json returns Result, never unwrap. Display parse errors in UI. |
| Docker volume escape | Elevation | Use `:ro` mount for Lean4 and Agent OS services. Only Studio service gets `:rw`. |
| WebSocket flood | Denial of Service | Rate-limit WebSocket broadcast (max 10 updates/second). Debouncer already handles this. |

## Sources

### Primary (HIGH confidence)
- crates.io registry -- verified versions for all 15+ crates via `cargo search` [VERIFIED]
- System toolchain check -- Rust 1.92.0, no wasm32 target, no Trunk, no Docker [VERIFIED]
- `.sorry-db` actual file -- 1.5MB, 652 entries, verified struct fields [VERIFIED]
- `.contagion-db` actual file -- 11KB, verified struct fields [VERIFIED]
- `.audit-db` actual file -- 45KB, verified struct fields + severity casing inconsistency [VERIFIED]
- `.proof-metrics-db` actual file -- 10.5KB, verified `"?"` placeholder values [VERIFIED]
- DB generation scripts -- sorry-scan.sh (635 lines), audit-scan.sh (387 lines), proof-metrics.sh (116 lines), generate-guards.py (803 lines) [VERIFIED: line counts]

### Secondary (MEDIUM confidence)
- [Leptos 0.8 + Tailwind 4 + Trunk guide](https://8vi.cat/leptos-0-8-tailwind4-daisyui5-for-easy-websites/) -- Trunk.toml `[tools] tailwindcss` configuration
- [leptos-rs/start-trunk template](https://github.com/leptos-rs/start-trunk) -- Cargo.toml structure, release profile
- [Leptos Book: Global State](https://book.leptos.dev/15_global_state.html) -- Store pattern
- [notify crate docs](https://docs.rs/notify) -- File watcher API
- [How to Build a File Watcher with Debouncing in Rust](https://oneuptime.com/blog/post/2026-01-25-file-watcher-debouncing-rust/view) -- Practical debouncing patterns
- [leanprovercommunity/lean4 Docker Hub](https://hub.docker.com/r/leanprovercommunity/lean4) -- Base image (potentially outdated)
- [Docker Hub images outdated issue](https://github.com/leanprover/lean4/issues/6996) -- May need custom Dockerfile

### Tertiary (LOW confidence)
- Agent OS 0.1.1 Docker containerization -- no verified documentation for running in Docker [ASSUMED]
- leptos_server_signal 0.8 + CSR compatibility -- no verified examples [ASSUMED]
- reactive_stores 0.4 + Leptos 0.8.17 version compatibility -- not explicitly verified [ASSUMED]

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all crate versions verified against crates.io registry
- Architecture: MEDIUM -- single-crate feature-flag pattern is sound but D-17's interaction with Trunk builds needs empirical validation
- Data parsing: HIGH -- all 4 DB file formats inspected, struct definitions verified against actual data
- File watching: HIGH -- notify crate is battle-tested, used by rust-analyzer and cargo-watch
- Docker setup: MEDIUM -- Docker not installed on system, Lean4 Docker images potentially outdated, Agent OS containerization unverified
- Pitfalls: HIGH -- based on verified data formats, known toolchain gaps, and documented upstream issues

**Research date:** 2026-04-07
**Valid until:** 2026-05-07 (30 days -- stable ecosystem, no rapid-moving dependencies)
