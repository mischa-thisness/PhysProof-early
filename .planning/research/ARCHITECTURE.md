# Architecture Patterns

**Domain:** WASM-native theorem proving observatory (PhysProof Studio)
**Researched:** 2026-04-07

## Recommended Architecture

PhysProof Studio is a **five-layer system** running inside an Agent OS kernel, with clear component boundaries and unidirectional data flow. The core insight: Agent OS's kernel provides the OS primitives (filesystem, process table, IPC), so the app itself is a set of cooperating processes inside that kernel, not a traditional client-server split.

```
+------------------------------------------------------------------+
|                     Agent OS Kernel                               |
|  +-------------------+  +------------------+  +----------------+  |
|  | Leptos WASM App   |  | Lean4 Server     |  | Claude Agent   |  |
|  | (UI Process)      |  | (Lake serve)     |  | (V8 Isolate)   |  |
|  |                   |  |                  |  |                |  |
|  | +------+ +------+ |  | Watchdog         |  | Anthropic API  |  |
|  | |Monaco| |Graph | |  |  -> FileWorkers  |  | Tool executor  |  |
|  | |(JS)  | |(JS)  | |  |  -> Snapshots    |  | Lean4 tools    |  |
|  | +------+ +------+ |  +--------+---------+  +-------+--------+  |
|  |   ^         ^     |           |                     |          |
|  |   | JS      |     |           | LSP/WebSocket       |          |
|  |   | interop |     |           |                     |          |
|  +---+----+----+-----+     +-----+-----+        +-----+-----+    |
|           |                 |           |        |           |    |
|  +--------+-----------------+-----------+--------+-----------+   |
|  |                    Message Bus                             |   |
|  |  (Agent OS pipes + kernel IPC + WebSocket bridges)        |   |
|  +------------------------------------------------------------+  |
|                                                                  |
|  +------------------------------------------------------------+  |
|  |                  Virtual Filesystem                        |  |
|  |  /repo     -> host mount (git repo)                       |  |
|  |  /data     -> parsed DBs (sorry-db, contagion-db, etc.)   |  |
|  |  /state    -> app state persistence (SQLite or overlay)   |  |
|  +------------------------------------------------------------+  |
+------------------------------------------------------------------+
```

### Component Boundaries

| Component | Responsibility | Communicates With | Runtime |
|-----------|---------------|-------------------|---------|
| **Leptos UI** | Rendering, routing, reactive state, user input | Monaco (JS interop), Graph (JS interop), Message Bus | WASM in browser |
| **Monaco Editor** | Lean4 code editing, syntax highlighting, inline diagnostics | Leptos (wasm-bindgen), Lean4 Server (WebSocket/LSP) | JS in browser |
| **Graph Renderer** | 3D force-directed + 2D DAG dependency visualization | Leptos (wasm-bindgen), Data Store (read) | JS in browser |
| **Lean4 Server** | Type checking, elaboration, goal state, completions | Monaco (LSP over WebSocket), Claude Agent (LSP tools) | Native process in Agent OS |
| **Claude Agent** | Proof strategy, explanation, statement verification | Lean4 Server (tool use), Leptos UI (streaming responses), Data Store (read/write) | V8 isolate in Agent OS |
| **Data Parser** | Parse .sorry-db, .contagion-db, .audit-db, .proof-metrics-db, Lean source files | Virtual FS (read), Data Store (write) | Rust (compiled to WASM, runs in Leptos app) |
| **Data Store** | Reactive in-memory graph of all project data | All components (read), Data Parser (write), Claude Agent (write) | Leptos Store (reactive signals) |
| **Virtual FS** | Mount host git repo, watch for changes, persist state | Agent OS kernel, Data Parser (triggers) | Agent OS kernel service |

### Data Flow

```
Git Repo (host filesystem)
    |
    v (mount at /repo)
Agent OS Virtual FS
    |
    v (file watch / polling)
Data Parser (Rust/WASM)
    |  - Parses .sorry-db JSON -> SorryEntry[]
    |  - Parses .contagion-db JSON -> ContagionChain[]
    |  - Parses .audit-db JSON -> AuditFinding[]
    |  - Parses .proof-metrics-db JSON -> MetricsSnapshot[]
    |  - Extracts Lean4 import graph -> DepNode[]
    |  - Extracts theorem declarations -> TheoremInfo[]
    v
Data Store (Leptos Store, reactive)
    |
    +---> Leptos UI components (reactive reads, fine-grained updates)
    |       - Dashboard panels read store fields
    |       - Graph reads dependency data
    |       - Editor sidebar reads sorry info
    |
    +---> Claude Agent (reads for context)
    |
    +---> Graph Renderer (reads dep graph, sorry states)
```

**Data flow is unidirectional.** The Data Store is the single source of truth for all project state. Components read from it reactively. Mutations flow through explicit actions:
- User edits file -> Monaco -> Lean4 LSP -> diagnostics update -> Data Parser re-parses -> Store updates
- Claude proves theorem -> tool writes file -> git change detected -> Data Parser re-parses -> Store updates
- User changes view/filter -> Leptos signal updates -> UI re-renders (no store mutation needed)

## Component Details

### 1. Leptos UI Application

**Architecture: SPA with nested routing and layout components.**

Confidence: HIGH (based on official Leptos 0.7 docs)

```
App (root)
  +-- provide_context(AppStore)
  +-- <Router>
      +-- <Route path="/" view=Layout>
          +-- <Route path="" view=Dashboard />        // Observatory home
          +-- <Route path="/editor" view=EditorView /> // Monaco + InfoView
          +-- <Route path="/graph" view=GraphView />   // Dependency explorer
          +-- <Route path="/sorry" view=SorryView />   // Sorry-db browser
          +-- <Route path="/audit" view=AuditView />   // Audit findings
          +-- <Route path="/agent" view=AgentView />   // Claude interaction
          +-- <Route path="/metrics" view=MetricsView />// Proof metrics
```

**Layout component** persists across routes: sidebar navigation, status bar (build status, sorry count, agent activity), and notification area.

**State management** uses Leptos 0.7 Stores:

```rust
#[derive(Store, Default)]
struct AppStore {
    project: ProjectInfo,        // repo path, toolchain, lakefile
    sorrys: Vec<SorryEntry>,     // from .sorry-db
    contagion: ContagionData,    // from .contagion-db
    audit: AuditData,            // from .audit-db
    metrics: Vec<MetricsSnapshot>, // from .proof-metrics-db
    dep_graph: DepGraph,         // import/theorem dependency graph
    lean_status: LeanServerStatus, // connected/building/idle/error
    agent_status: AgentStatus,   // idle/thinking/streaming
    active_file: Option<String>, // currently open file
    build_output: Vec<Diagnostic>, // current build diagnostics
}
```

Stores give field-level reactivity: updating `sorrys` does not trigger re-renders in components only reading `metrics`. This is critical for 60fps observatory updates.

### 2. Monaco Editor Integration

**Architecture: JS island inside Leptos, connected via wasm-bindgen.**

Confidence: MEDIUM (rust-monaco crate exists but Leptos-specific integration is uncharted)

The key pattern for embedding Monaco in Leptos:

```rust
#[component]
fn LeanEditor() -> impl IntoView {
    let container_ref = NodeRef::<Div>::new();
    let (editor_handle, set_editor_handle) = signal(None::<JsValue>);

    // Mount Monaco after DOM element exists
    Effect::new(move |_| {
        if let Some(container) = container_ref.get() {
            let handle = js_sys::eval("createMonacoEditor(container)")
                .expect("Monaco init");
            set_editor_handle.set(Some(handle));
        }
    });

    view! { <div node_ref=container_ref class="editor-container" /> }
}
```

**Critical design decision: Monaco owns its DOM subtree.** Leptos must not attempt to reconcile Monaco's DOM. The boundary is:
- Leptos manages the container `<div>` lifecycle (mount/unmount)
- Monaco manages everything inside that div
- Communication is via JS function calls through wasm-bindgen, not DOM observation

**lean4monaco is the right library.** It wraps Monaco + LSP + InfoView into a cohesive package:
- `LeanMonaco` singleton manages Monaco Services and VSCode API setup
- `LeanMonacoEditor` instances attach to DOM containers with file paths and initial content
- InfoView component attaches to a separate DOM container
- WebSocket URL configurable for pointing at the Lean4 server

**JS interop bridge needed:**

```
Leptos (Rust/WASM)
    |
    | wasm-bindgen #[wasm_bindgen] extern "C" { ... }
    v
Bridge Layer (TypeScript)
    |
    | - createLeanMonaco(wsUrl, container, infoviewContainer)
    | - openFile(path, content)
    | - getGoalState() -> Promise<GoalState>
    | - onDiagnostics(callback)
    | - dispose()
    v
lean4monaco (TypeScript)
    |
    | WebSocket
    v
Lean4 Language Server
```

### 3. Lean4 Server Process

**Architecture: Native Lean4 process managed by Agent OS kernel, exposed via WebSocket.**

Confidence: HIGH (lean4web architecture is proven, Lean4 server architecture is well-documented)

**Lean4 runs as a native process, not compiled to WASM.** This is a critical architectural decision:
- Lean4-to-WASM compilation is experimental and incomplete (LOW confidence it's production-ready)
- lean4web runs Lean4 server-side and it works well
- Agent OS can spawn and manage native processes
- Mathlib's ~1M LOC cannot realistically run in a WASM sandbox
- PhysProof depends on Mathlib; the project needs `lake build` which needs native toolchain

**Process lifecycle inside Agent OS:**

```
Agent OS Kernel
    |
    +-- Process: lean4-server
    |   |-- Spawned via: lake serve -- (or lean --server)
    |   |-- Working dir: /repo (mounted git repo)
    |   |-- Stdin/Stdout: LSP JSON-RPC
    |   |-- Lifecycle: starts on app launch, restarts on crash
    |   |-- Resource limits: CPU time, memory (Agent OS permissions)
    |
    +-- WebSocket Bridge (Node.js in V8 isolate)
        |-- Listens on ws://localhost:{port}/websocket
        |-- Forwards LSP messages bidirectionally
        |-- URI transformation: virtual paths <-> real paths
        |-- Handles connection lifecycle (cleanup on disconnect)
```

**Lean4 server internal architecture** (from official docs):
- **Watchdog process**: Coordinates per-file workers, minimal state
- **FileWorker processes**: One per open file, handles elaboration, evaluation, completions
- **Snapshot system**: Incremental recompilation within files
- **InfoTree**: Metadata for goal states, subterms, elaboration contexts
- **Custom LSP extensions**: `plainGoal`, `plainTermGoal` for proof state; RPC sessions for interactive diagnostics

**For PhysProof Studio, the WebSocket bridge mirrors lean4web's architecture** but runs inside Agent OS rather than as a standalone Express.js server. The bridge:
1. Accepts WebSocket connections from lean4monaco in the browser
2. Spawns/connects to the Lean4 server process via stdin/stdout
3. Transforms URIs between virtual browser paths and real filesystem paths
4. Cleans up FileWorkers when files are closed

### 4. Graph Renderer

**Architecture: Two JS libraries (3d-force-graph + dagre/d3-dag), embedded as JS islands in Leptos.**

Confidence: HIGH (3d-force-graph is battle-tested, dagre is stable)

**3D View: 3d-force-graph (vasturiano)**
- ThreeJS/WebGL rendering, d3-force-3d physics engine
- Vanilla JS API: `ForceGraph3D()(domElement).graphData(data)`
- Custom node geometry via Three.js Object3D for theorem-type coloring
- Interactive: click to navigate, hover for info, zoom/pan/rotate
- Performance: handles 1000+ nodes at 60fps (PhysProof has ~650 declarations)

**2D View: dagre for layered DAG layout + D3/SVG for rendering**
- dagre computes the layout (x,y positions with layering)
- D3 or raw SVG renders nodes and edges
- Better for structural analysis: see layers, identify bottlenecks
- dagre is unmaintained but stable and has no practical alternative for layered DAG in JS

**Both share the same data source** from the Data Store's `dep_graph` field. The Leptos component provides a container div and passes serialized graph data to JS via wasm-bindgen. Updates are pushed when the store's dep_graph changes.

**Graph data model:**

```typescript
interface DepGraph {
    nodes: DepNode[];
    links: DepLink[];
}

interface DepNode {
    id: string;           // fully qualified Lean name
    file: string;         // source file path
    kind: "theorem" | "def" | "structure" | "instance" | "axiom";
    status: "proved" | "sorry" | "sorry-contagion" | "false" | "stuck";
    phase: number;        // PhysProof phase (0-9)
    difficulty: string;   // from sorry-db
    tags: string[];       // from sorry-db
}

interface DepLink {
    source: string;       // id of dependency
    target: string;       // id of dependent
    kind: "import" | "uses" | "contagion";
}
```

### 5. Claude Agent

**Architecture: V8 isolate in Agent OS, communicating via Anthropic API with Lean4 tool use.**

Confidence: MEDIUM (Agent OS agent sessions are documented; specific Lean4 tool integration is novel)

The Claude agent runs as a persistent session in Agent OS, with tools that give it access to Lean4:

```
User (via Leptos UI)
    |
    | Prompt + context (selected theorem, sorry info, goal state)
    v
Claude Agent (V8 isolate in Agent OS)
    |
    | Anthropic Messages API (streaming, tool_use)
    |
    +-- Tool: lean4_check(code) -> diagnostics
    |   (sends code to Lean4 server, returns errors/goals)
    |
    +-- Tool: lean4_goal(file, line, col) -> goal state
    |   (queries Lean4 server for proof state at position)
    |
    +-- Tool: read_file(path) -> content
    |   (reads from mounted git repo)
    |
    +-- Tool: write_file(path, content) -> success
    |   (writes to mounted git repo)
    |
    +-- Tool: sorry_context(name) -> sorry entry + contagion + attempts
    |   (reads from parsed data store)
    |
    +-- Tool: search_mathlib(query) -> results
    |   (searches Mathlib for relevant lemmas)
    |
    v
Streaming responses -> Leptos UI
    (SSE from Agent OS session events -> reactive signal updates)
```

**Communication pattern:** The Leptos UI sends prompts to the Claude agent via Agent OS's session API (`vm.prompt(sessionId, ...)`). Agent OS streams events back via `vm.onSessionEvent(sessionId, ...)`. The Leptos app receives these as a stream of SSE events, updating a reactive signal that drives the agent response panel.

**The agent does NOT proxy through the browser for Lean4 access.** It communicates directly with the Lean4 server process within Agent OS's kernel, avoiding round-trips through the browser. This is a key architectural advantage of running everything inside Agent OS.

### 6. Data Parser

**Architecture: Pure Rust library compiled to WASM, runs in the Leptos app.**

Confidence: HIGH (parsing JSON is straightforward Rust; Lean4 import extraction is well-defined)

The parser is a Rust crate that:
1. Reads `.sorry-db`, `.contagion-db`, `.audit-db`, `.proof-metrics-db` as JSON (serde_json)
2. Extracts Lean4 import graph by scanning `import` statements in `.lean` files
3. Extracts theorem/def declarations with their sorry status
4. Builds a unified `DepGraph` with cross-references between all data sources

**This runs inside the Leptos WASM app**, not as a separate process. The parser is invoked:
- On initial load (parse all DBs + scan all .lean files)
- On file system change notifications (re-parse affected files/DBs)
- On explicit refresh (user action)

**Parsing strategy for any Lean4 repo (not just PhysProof):**
- Import graph: regex/parser for `import` statements in .lean files
- Declaration extraction: regex for `theorem`, `def`, `lemma`, `structure`, `instance`, `axiom`, `class` with sorry detection
- DB files: optional -- if `.sorry-db` etc. exist, parse them; if not, derive sorry info from source scanning only
- Lakefile parsing: extract project name, dependencies, source roots

### 7. Virtual Filesystem

**Architecture: Agent OS kernel mount of host directory + overlay for state.**

Confidence: MEDIUM (Agent OS supports host mounts, but specific git watch patterns need validation)

```
/repo          -> host mount (read-write) of the git repository
/repo/.git     -> git metadata (for branch/commit info)
/state         -> overlay filesystem for Studio-specific state
/state/studio.db -> SQLite database for session state, preferences
```

**File change detection:** Agent OS's virtual filesystem should support change notifications (like inotify/fswatch). If not available natively, the app polls key files:
- `.sorry-db` (mtime check, re-parse on change)
- `.contagion-db` (mtime check)
- `.audit-db` (mtime check)
- `.lean` files (mtime check for import graph updates)

The Lean4 server handles its own file watching for compilation; Studio only needs to watch for DB file changes and new/deleted .lean files.

## Patterns to Follow

### Pattern 1: JS Island in Leptos
**What:** Embed a JS-owned DOM subtree inside a Leptos component without ownership conflicts.
**When:** Monaco editor, 3d-force-graph, dagre renderer -- any JS library that manages its own DOM.
**Example:**
```rust
#[component]
fn JsIsland(
    #[prop(into)] init_fn: String,  // JS function name to call
    #[prop(optional)] data: Option<Signal<JsValue>>,
) -> impl IntoView {
    let container = NodeRef::<Div>::new();

    // Initialize JS component after mount
    Effect::new(move |_| {
        if let Some(el) = container.get() {
            let _ = js_sys::eval(&format!("{}(document.getElementById('{}'))",
                init_fn, el.id()));
        }
    });

    // Push data updates to JS component
    if let Some(data_signal) = data {
        Effect::new(move |_| {
            let d = data_signal.get();
            // Call JS update function with new data
            let _ = js_sys::eval(&format!("updateJsIsland('{}')", /* serialized */));
        });
    }

    view! { <div node_ref=container class="js-island" /> }
}
```

### Pattern 2: Store-Driven Reactive Dashboard
**What:** Use Leptos 0.7 Stores for fine-grained reactivity across dashboard panels.
**When:** Multiple panels showing different facets of the same data (sorry counts, graph stats, build status).
**Why:** Stores give field-level tracking. Updating `store.sorrys` does not re-render the metrics panel.

### Pattern 3: WebSocket Bridge for LSP
**What:** A thin Node.js/TS process in Agent OS that bridges WebSocket connections to Lean4's stdin/stdout LSP.
**When:** Connecting lean4monaco (which expects WebSocket) to Lean4 server (which speaks stdio).
**Why:** Proven by lean4web. Handles URI transformation, process lifecycle, and connection cleanup.

### Pattern 4: Agent Tool Loop
**What:** Claude agent iterates: read context -> attempt proof -> check with Lean4 -> refine.
**When:** User asks agent to prove a sorry or explain a theorem.
**Why:** This is the standard LLM+tool_use pattern. Agent OS manages the session lifecycle and event streaming.

## Anti-Patterns to Avoid

### Anti-Pattern 1: Lean4 in WASM
**What:** Compiling Lean4 itself to WebAssembly to run in the browser.
**Why bad:** Lean4-to-WASM is experimental. Mathlib requires native compilation. Performance would be unacceptable for a project with 650+ declarations importing Mathlib. The entire lean4web ecosystem chose server-side Lean4 for good reason.
**Instead:** Run Lean4 as a native process in Agent OS, connect via WebSocket bridge.

### Anti-Pattern 2: Leptos Managing Monaco DOM
**What:** Using Leptos's reactive DOM reconciliation on elements that Monaco also manages.
**Why bad:** Both frameworks will fight over DOM ownership, causing crashes, lost state, and rendering glitches.
**Instead:** Give Monaco an opaque container div. Communicate via function calls only (wasm-bindgen).

### Anti-Pattern 3: Polling for Everything
**What:** Timer-based polling of all data sources for changes.
**Why bad:** Wasteful, introduces latency, and scales poorly.
**Instead:** Use Agent OS filesystem notifications where available. For the Lean4 LSP, push diagnostics via WebSocket. Only fall back to polling for DB files if no notification mechanism exists.

### Anti-Pattern 4: Monolithic State Signal
**What:** Putting all app state in a single `RwSignal<AppState>`.
**Why bad:** Any mutation re-renders every subscriber. Dashboard panels flicker on unrelated updates.
**Instead:** Use Leptos 0.7 Stores with `#[derive(Store)]` for field-level reactivity.

### Anti-Pattern 5: Browser-Proxied Agent-to-Lean4 Communication
**What:** Claude agent -> browser -> WebSocket -> Lean4 server for tool calls.
**Why bad:** Unnecessary round-trip through browser. Adds latency and complexity.
**Instead:** Agent OS kernel IPC lets the Claude agent communicate directly with the Lean4 process.

## Scalability Considerations

| Concern | PhysProof (~650 decls) | 2K declarations | 10K declarations |
|---------|------------------------|-----------------|-------------------|
| Import graph rendering | 3d-force-graph handles easily | May need clustering | Must cluster + LOD |
| Data parsing | Sub-second | 1-2s acceptable | Need incremental parsing |
| Lean4 server memory | ~2GB (Mathlib) | ~2GB (shared oleans) | ~4GB+ |
| Sorry-db size | 112 entries, trivial | ~500 entries, trivial | ~2K entries, still trivial |
| Store reactivity | No issues | No issues | May need pagination in lists |
| Graph layout (dagre) | Sub-second | 1-2s | Need async/worker |

## Suggested Build Order (Dependencies Between Components)

The build order is driven by **what unblocks what**. Each layer depends on the layer before it.

### Phase 1: Foundation (no dependencies)
1. **Leptos app scaffold** -- routing, layout, empty pages, dark theme
2. **Data parser crate** -- parse all 4 DB formats + Lean4 source scanning
3. **Agent OS integration skeleton** -- mount host FS, spawn process stub

*Rationale:* These three are independent and can be built in parallel. The parser is pure Rust with no external dependencies. The Leptos scaffold is standard framework setup. Agent OS integration is configuration.

### Phase 2: Data Layer (depends on Phase 1)
4. **Data Store (Leptos Store)** -- reactive state populated by parser
5. **Dashboard panels** -- sorry burn-down, contagion map, audit findings, metrics charts
6. **Graph data model** -- build DepGraph from parsed data

*Rationale:* Once you can parse data and have a reactive store, you can build all the read-only dashboard views. This gives immediate visual value without needing the editor or agent.

### Phase 3: Lean4 Integration (depends on Phase 1)
7. **Lean4 server process** -- spawn via Agent OS, manage lifecycle
8. **WebSocket bridge** -- LSP message forwarding with URI transformation
9. **Monaco + lean4monaco** -- JS island in Leptos, connected to bridge

*Rationale:* The editor is the highest-complexity component. It requires Agent OS process management, WebSocket bridging, and JS interop. Build it after the data layer proves the overall architecture works.

### Phase 4: Visualization (depends on Phase 2)
10. **3D force-directed graph** -- 3d-force-graph JS island, reads from store
11. **2D layered DAG** -- dagre layout + SVG/D3 rendering, reads from store
12. **Graph-editor linking** -- click node -> open in editor

*Rationale:* Graphs need the data model from Phase 2 and benefit from the editor (Phase 3) for click-to-open. But the graph rendering itself is independent.

### Phase 5: Agent Integration (depends on Phase 3)
13. **Claude agent session** -- Agent OS V8 isolate, Anthropic API
14. **Lean4 tools for agent** -- check, goal, read, write tools
15. **Agent UI panel** -- streaming response display, context injection

*Rationale:* The agent needs the Lean4 server (Phase 3) for its tools. It also needs the data store (Phase 2) for sorry context. This is the capstone feature.

### Phase 6: Polish (depends on all)
16. **File watching** -- auto-refresh on git changes
17. **Any-repo support** -- project discovery, lakefile parsing, graceful degradation without PhysProof DBs
18. **Docker packaging** -- single-command deploy

## Sources

- [Agent OS (Rivet) GitHub](https://github.com/rivet-dev/agent-os) -- kernel architecture, filesystem, process model
- [Agent OS documentation](https://rivet.dev/agent-os/) -- API surface, session management
- [lean4web DeepWiki](https://deepwiki.com/leanprover-community/lean4web/1-overview) -- architecture, WebSocket bridge, process management
- [lean4web backend](https://deepwiki.com/leanprover-community/lean4web/2.2-backend-services) -- URI transformation, Bubblewrap, resource management
- [lean4monaco GitHub](https://github.com/hhu-adam/lean4monaco) -- API classes, WebSocket config, InfoView integration
- [Lean4 Server README](https://github.com/leanprover/lean4/blob/master/src/Lean/Server/README.md) -- watchdog-worker, snapshots, InfoTree
- [Lean4 LSP Extensions](https://github.com/leanprover/lean4/blob/master/src/Lean/Data/Lsp/Extra.lean) -- plainGoal, plainTermGoal, RPC
- [Leptos book: Global State](https://book.leptos.dev/15_global_state.html) -- Stores, context, signals
- [Leptos book: JS Integration](https://book.leptos.dev/web_sys.html) -- wasm-bindgen, NodeRef, DOM ownership
- [rust-monaco](https://github.com/siku2/rust-monaco) -- Rust WASM bindings for Monaco
- [3d-force-graph](https://github.com/vasturiano/3d-force-graph) -- 3D graph visualization, vanilla JS API
- [dagre](https://github.com/dagrejs/dagre) -- layered DAG layout algorithm
- [Claude API streaming](https://platform.claude.com/docs/en/build-with-claude/streaming) -- SSE, tool_use streaming
- [Lean4 WASM status](https://leanprover-community.github.io/archive/stream/270676-lean4/topic/lol.20another.20WASM.20question.html) -- experimental, not production-ready
