# Domain Pitfalls

**Domain:** WASM-native interactive theorem proving observatory (PhysProof Studio)
**Researched:** 2026-04-07

## Critical Pitfalls

Mistakes that cause rewrites, month-long delays, or fundamental architecture changes.

---

### Pitfall 1: Lean4 Cannot Run In-Browser via WASM — The LSP Must Be Server-Side

**What goes wrong:** The project description says "Lean4 embedded in Agent OS (compiled to WASM or running in a managed process within the kernel)." The WASM path does not exist in any production-ready form. Lean4's Emscripten build is experimental, slower than native, requires the Emscripten runtime, has no thread support, and Lean4's C++ exception model is not fully standardized in WASM. The Lean server routinely consumes 4-14GB of RAM for Mathlib projects. WASM's hard memory limit is 4GB (Memory64 extends to 16GB but with performance penalties and limited browser support). There is no way to run a Lean4 LSP server inside a WASM sandbox or V8 isolate for a project of PhysProof's size.

**Why it happens:** The lean4web project looks like it runs in the browser, but it actually runs Lean4 on a server and proxies LSP messages over WebSocket. The Lean Playground at live.lean-lang.org is the same architecture. lean2wasm exists but is explicitly "for testing things out" and "somewhat unrefined." Nobody has shipped Lean4-in-browser for production Mathlib-scale projects.

**Consequences:** If you design the architecture assuming Lean4 runs inside Agent OS's WASM/V8 kernel, you discover months in that it cannot. The entire data flow, deployment model, and agent architecture must be redesigned.

**Prevention:**
- Accept from day one: Lean4 LSP is a server-side native process, period.
- Architecture must be: Browser/WASM UI <-> WebSocket <-> Lean4 LSP server process (native Linux binary in Docker).
- Follow lean4web's proven architecture: Express.js WebSocket proxy with URI transformation, Bubblewrap sandboxing in production.
- The Agent OS V8 isolate handles the UI and AI agent, NOT Lean4 compilation.

**Detection:** Ask: "How much RAM does Lean4 need for this project?" If the answer exceeds 4GB, WASM is out.

**Phase:** Must be resolved in Phase 1 (Architecture). Every downstream decision depends on this.

**Confidence:** HIGH. Verified across Lean community Zulip archives, lean4web architecture docs, Lean4 GitHub issues #6753 and #5321, and WASM spec limitations.

---

### Pitfall 2: Agent OS Is v0.1.1 Beta — Building Your Entire App Platform on It Is a Single-Point-of-Failure

**What goes wrong:** Agent OS is at version 0.1.1 (released April 2, 2026) with 5 total releases. Critical features are "coming soon" (Claude Code support, Git integration, Make build tool). The API surface is minimal (`create`, `createSession`, `prompt`, `readFile`, `writeFile`, `exec`). You build the entire application on these APIs, then discover missing capabilities, breaking changes between versions, or performance limits that require architectural workaround.

**Why it happens:** Agent OS's promise (6ms coldstarts, virtual filesystem, deny-by-default security) is compelling. But v0.1 of any platform has undocumented constraints. V8 isolates have hard limits: no persistent TCP connections, no native addons, no filesystem access (only virtual mounts), per-request CPU limits (typically 50ms on similar platforms like Cloudflare Workers). The documented memory per full coding agent is ~131MB — far short of what Lean4 requires.

**Consequences:** You hit a wall where Agent OS can't do something critical (e.g., maintain long-running WebSocket to Lean4 LSP, exceed CPU time limits for graph layout computation, handle the ~1.5MB sorry-db JSON parsing in a V8 isolate). You either workaround (ugly) or eject from the platform (expensive).

**Prevention:**
- Treat Agent OS as the AI agent runtime, not the entire application platform.
- Build the web UI as a standard Leptos WASM application served from Docker, NOT embedded in Agent OS isolates.
- Use Agent OS exclusively for: Claude AI agent orchestration, sandboxed code execution, proof attempt workflows.
- Keep a clean abstraction boundary so Agent OS can be replaced if needed.
- Test Agent OS constraints empirically in Phase 1: can it maintain WebSocket connections? What are actual CPU/memory limits? How does virtual filesystem performance compare to direct?

**Detection:** Track every time you write a workaround for an Agent OS limitation. If you hit 3+ in one phase, reconsider the boundary.

**Phase:** Phase 1 (Architecture). Must define Agent OS boundary before any implementation.

**Confidence:** MEDIUM. Agent OS documentation is sparse; actual limits may be better or worse than V8 isolate analogues suggest.

---

### Pitfall 3: Monaco Editor Bundle Size Blows Past the 5MB WASM Budget

**What goes wrong:** The project constraint says "WASM binary should stay under 5MB for initial load." Monaco Editor alone is 15MB uncompressed, with production bundles regularly reaching 4-10MB even with aggressive optimization. Adding Monaco to a Leptos WASM binary means the combined initial load could be 8-15MB+ before gzip. First-load times on average connections become 5-10 seconds.

**Why it happens:** Monaco is designed as a desktop-class editor (it IS VS Code's editor). It ships with full language infrastructure, TextModel, diff engine, etc. Tree-shaking helps but Monaco's internal architecture has deep coupling. The rust-monaco bindings (v0.5.0) provide Yew integration but NOT Leptos integration — you need custom wasm-bindgen interop.

**Consequences:** Unacceptable initial load times. Users stare at a blank screen for 5-10 seconds. Mobile users on cellular connections effectively can't use the app.

**Prevention:**
- Load Monaco as a separate lazy-loaded JS bundle, NOT compiled into the Leptos WASM binary.
- Use code splitting: the initial WASM binary loads the observatory dashboard (graph, metrics, audit). Monaco loads on-demand when user opens the editor.
- Strip Monaco features you don't need (minimap, multiple cursors, word suggest) via webpack/esbuild configuration.
- Target: WASM core < 2MB, Monaco lazy chunk < 4MB gzipped, total initial < 3MB.
- The rust-monaco crate supports Yew but not Leptos. You will need custom wasm-bindgen glue code for Leptos integration. Budget 1-2 weeks for this.

**Detection:** Measure bundle size after every dependency addition. Set CI gate at 5MB total gzipped.

**Phase:** Phase 2 (Editor). But the lazy-loading architecture must be decided in Phase 1.

**Confidence:** HIGH. Monaco bundle size issues are extensively documented in GitHub issues and community reports.

---

### Pitfall 4: Lean4 LSP Memory Leaks Kill Long-Running Server Processes

**What goes wrong:** Lean4's language server has documented memory leaks (GitHub issue #6753). Reprocessing large definitions with complex types (common in PhysProof — induction principles with 9+ branches) causes 1-2GB memory spikes per edit cycle. Memory accumulates to 14-18GB and never gets garbage collected. For a self-hosted Docker deployment serving a single user editing Mathlib-dependent files, the Lean4 process can exhaust available RAM within hours.

**Why it happens:** Lean4's elaborator performs expensive implicit type inference during reprocessing. Each edit cycle allocates memory for type-checking that is not reclaimed. This is a known upstream issue in Lean4 core, not something the Studio can fix.

**Consequences:** The Docker container OOM-kills the Lean4 process mid-session. User loses in-progress work. Restart takes 30-60 seconds for cold start (loading Mathlib oleans).

**Prevention:**
- Implement a Lean4 process watchdog: monitor RSS, restart when it exceeds a configurable threshold (e.g., 8GB).
- Use lean4web's approach: per-session process spawning with `ulimit -t 3600` (1-hour CPU limit) and automatic cleanup on WebSocket disconnect.
- Pre-cache Mathlib oleans (`.lake/build/lib/*.olean`) in the Docker image to minimize cold-start time after restarts.
- Advise users to explicitly type-annotate large definitions (the documented workaround that makes "memory consumption negligible").
- Set Docker container memory limits with restart policy: `--memory=12g --restart=unless-stopped`.

**Detection:** Monitor Lean4 process RSS in the health dashboard. Alert at 80% of container memory limit.

**Phase:** Phase 3 (Lean4 integration). But Docker memory limits must be configured in Phase 1.

**Confidence:** HIGH. Verified via Lean4 GitHub issues #6753 and #5321 with reproduction steps and memory measurements.

---

## Moderate Pitfalls

---

### Pitfall 5: 3D Force-Directed Graph Chokes on 500+ Nodes with Mathlib Dependencies

**What goes wrong:** PhysProof has 650+ declarations (541 done + 111 open). Including Mathlib transitive dependencies expands this to potentially thousands of nodes. Force-directed layout algorithms are O(n^2) per iteration (or O(n log n) with Barnes-Hut approximation). At 500+ nodes with edges, the layout simulation consumes 100-500ms per frame, dropping below 60fps and making the visualization laggy. At 2000+ nodes, it becomes unusable.

**Why it happens:** D3-force/three.js force graphs are designed for ~50-300 node graphs. The 3d-force-graph library (vasturiano) works well for moderate sizes but degrades with large datasets. GPU-accelerated layout (WebGPU compute shaders) helps but adds complexity.

**Prevention:**
- Implement hierarchical clustering: show module-level graph (20-30 nodes) by default, expand on click to show individual declarations.
- Use level-of-detail (LOD): render distant nodes as simple points, nearby nodes with full detail.
- Pre-compute layout server-side (Rust, using petgraph) and only send coordinates to the browser. Don't run force simulation in real-time for large graphs.
- For the 2D DAG view: use Dagre/ELK layout algorithms which are deterministic and O(n) per render, not iterative.
- Limit Mathlib dependency display to 1-2 levels of transitive deps, with an "expand" button for deeper exploration.
- WebGPU compute shaders for layout are viable now (all major browsers ship WebGPU since September 2025), but add complexity. Consider as Phase 4+ optimization, not initial implementation.

**Detection:** Test with PhysProof's actual dependency graph (650+ nodes) in Phase 3. If FPS drops below 30, implement clustering immediately.

**Phase:** Phase 3 (Graph visualization). Clustering architecture should be decided in Phase 1.

**Confidence:** HIGH. Force-graph performance at scale is well-documented; GraphWaGu and ParaGraphL research confirms the scaling limits.

---

### Pitfall 6: Leptos-Monaco JavaScript Interop Is Uncharted Territory

**What goes wrong:** Leptos is Rust/WASM. Monaco is a JavaScript library. There is no Leptos-Monaco integration crate. rust-monaco exists but only provides Yew bindings. You must build custom wasm-bindgen glue code to: mount Monaco in a Leptos component, forward LSP messages from WebSocket to Monaco's language client, handle Monaco events (cursor position, content changes) in Rust, and manage Monaco's lifecycle (creation, disposal, theme switching).

**Why it happens:** wasm-bindgen JS interop is low-level: you manually define JS function imports via `#[wasm_bindgen]` annotations. Monaco's API surface is large (hundreds of methods). Global code executed via wasm-bindgen runs on every page, potentially causing errors on pages where Monaco isn't needed. Libraries that depend on specific JS frameworks (React) are hard to integrate; Monaco has its own DOM management that may conflict with Leptos's fine-grained reactivity.

**Consequences:** Weeks of debugging subtle interop issues: Monaco tries to manage DOM elements that Leptos also manages, causing double-renders or lost state. Event handlers leak memory because Rust closures aren't properly freed. Monaco's web workers for syntax highlighting fail to load because WASM applications require custom worker bundling.

**Prevention:**
- Mount Monaco in an iframe or a Leptos `NodeRef` div that Leptos does NOT manage reactively. Let Monaco own its DOM subtree entirely.
- Use a thin JS bridge file (not wasm-bindgen for everything): a small `monaco-bridge.js` that exposes a minimal API (createEditor, setContent, getContent, onDidChangeContent, setLanguageClient). Call this bridge from Rust via `js_sys::eval` or a small wasm-bindgen interface.
- Study lean4monaco (the existing Lean4 + Monaco integration) as reference architecture for LSP message formatting.
- Budget 2-3 weeks for Monaco integration, not the 2-3 days you'd expect for "just embedding an editor."

**Detection:** If you can't get Monaco to render and accept keystrokes inside a Leptos app within the first 3 days of attempting, the bridge approach is wrong. Pivot.

**Phase:** Phase 2 (Editor integration).

**Confidence:** MEDIUM. Leptos + Monaco has no known production examples. Risk is based on analogous Yew/Dioxus + JS library integration pain reports.

---

### Pitfall 7: Docker Image Size Becomes Unmanageable (10GB+ for Lean4 + Mathlib + Agent OS)

**What goes wrong:** A Lean4 Docker image with full Mathlib oleans, the Lean4 toolchain, elan, and lake is 3-5GB. Adding Agent OS runtime, the Leptos WASM application, Monaco editor, and all dependencies pushes the image to 8-12GB. Users downloading the image on first `docker pull` face a 20-40 minute wait. Self-hosted deployment becomes impractical.

**Why it happens:** Mathlib's compiled oleans alone are ~3GB. The Lean4 toolchain is another 500MB. These are not optional — without cached oleans, Lean4 takes 30-60 minutes to compile any file that imports Mathlib.

**Prevention:**
- Multi-stage Docker build: final image only contains runtime binaries and cached oleans, not build tools.
- Separate the Lean4 + Mathlib environment into a base image that users pull once and update rarely. The Studio application layers on top as a thin image.
- Offer a `docker-compose.yml` with volume mounts for Mathlib cache so users who already have Mathlib locally can reuse their cache.
- Investigate `lake exe cache get` as a first-run step instead of baking all oleans into the image.
- Target: base image < 4GB, application layer < 500MB.

**Detection:** Measure image size after every dependency addition. Set a 6GB target for the combined image.

**Phase:** Phase 5 (Deployment). But Docker structure must be decided in Phase 1.

**Confidence:** HIGH. Based on known Mathlib olean sizes and Lean4 Docker image measurements.

---

### Pitfall 8: AI Agent Token Context Rot Causes Silent Proof Quality Degradation

**What goes wrong:** Claude agent working on proof attempts accumulates context: the theorem statement, Lean4 error messages, previous attempt history, Mathlib API information, PhysProof-specific conventions. After 100K+ tokens of accumulated context, LLM performance drops 50%+ due to the "lost in the middle" phenomenon (accuracy peaks at beginning and end of context, drops in the middle 40-60%). The agent produces increasingly irrelevant proof strategies without any error signal.

**Why it happens:** Long proof sessions generate extensive back-and-forth. Each Lean4 error message is verbose (full type information, goal state). Mathlib API exploration adds context. The agent doesn't "feel" its own degradation — it continues generating plausible-looking but wrong proofs.

**Consequences:** Users see the AI agent "working" but producing garbage. They lose trust in the tool. Worse, the agent might produce superficially correct but semantically wrong proofs (weakened types, vacuous statements — exactly what PhysProof's CLAUDE.md warns against).

**Prevention:**
- Implement sliding context window: keep only the current theorem statement, last 3 error messages, and a summarized attempt history. Never let raw context exceed 50K tokens.
- After every failed attempt, summarize what was tried and why it failed in 2-3 sentences. Feed the summary, not the full transcript, into the next attempt.
- Implement a "strategy budget": maximum 5 attempts per theorem before requiring human review. Display attempt count prominently.
- Use PhysProof's existing blocker classification (architectural, circular, false, mathlib-blocked) to help the agent recognize when to stop.
- Never let the agent auto-commit proofs. All proofs go through human review in the UI before being accepted.

**Detection:** Track proof attempt success rate per session. If it drops below 10% after attempt 3, the agent is context-rotted.

**Phase:** Phase 4 (AI agent integration).

**Confidence:** MEDIUM. Based on published LLM context degradation research and PhysProof's own experience with false statements (12% rate found in sessions 148-153).

---

### Pitfall 9: PhysProof Data Format Parsing Assumes Current Schema Is Stable

**What goes wrong:** The `.sorry-db` is a 1.5MB JSON file with nested structures (per-declaration metadata, attempt histories, phase stats). The `.contagion-db`, `.audit-db`, and `.proof-metrics-db` are similarly structured JSON. These files evolved organically over 155 sessions. There is no schema version field. Fields have been added, renamed, and deprecated. Building a parser that handles the current format means it breaks on the next PhysProof session that adds a new field or changes a structure.

**Why it happens:** PhysProof's data files are generated by Python scripts (`scripts/generate-guards.py`, etc.) that evolve session-to-session. No formal schema exists. The `.proof-metrics-db` already has entries with all `"?"` values, indicating incomplete schema migration from earlier formats.

**Consequences:** Studio parses the sorry-db fine today, breaks tomorrow after a session adds a new field. Users see cryptic parse errors or missing data. Worse, silent data loss if a parser silently ignores unknown fields that contain critical information.

**Prevention:**
- Define JSON Schema (.json-schema) files for each data format NOW, before writing any parsers.
- Make parsers lenient: accept unknown fields (forward-compatible), provide defaults for missing fields (backward-compatible).
- Add a `"schema_version": 1` field to each db file. Bump on breaking changes.
- Ship a `physproof-db` Rust crate that both PhysProof's Python scripts and Studio's Rust code validate against.
- The `.proof-metrics-db` has `"?"` placeholder values — the parser must handle these as `Option<T>` / nullable, not expect all fields populated.

**Detection:** Run the parser against every historical version of each db file (available in git history). If any fail, the parser is too strict.

**Phase:** Phase 2 (Data parsing). Schema definitions should be in Phase 1.

**Confidence:** HIGH. Verified by inspecting actual data files — proof-metrics-db already has malformed entries.

---

### Pitfall 10: COOP/COEP Headers Required for SharedArrayBuffer Break Third-Party Embeds

**What goes wrong:** If you ever need SharedArrayBuffer (for WASM threads, better performance timers), you must set `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp` headers. These headers break: loading Monaco's web workers from CDN, embedding external content (documentation links, MathJax from CDN, external images), and any third-party scripts. Every cross-origin resource must explicitly opt in via CORS headers or be proxied.

**Why it happens:** Browser security policy requires cross-origin isolation for SharedArrayBuffer. This is a fundamental web platform constraint, not a bug.

**Consequences:** You enable COOP/COEP for WASM threading, then Monaco's web workers fail to load because they come from a different origin. Or MathJax CDN resources are blocked. You spend days debugging "why did the editor stop working" before finding the header conflict.

**Prevention:**
- Design without SharedArrayBuffer initially. Leptos WASM and Monaco both work fine single-threaded.
- If threading is needed later (graph layout, large file parsing), use a service worker to selectively apply COEP headers only to pages that need threading.
- Host ALL resources (Monaco workers, fonts, MathJax) from the same origin. No CDN dependencies in the self-hosted deployment.
- If you must use COOP/COEP: test Monaco initialization, web worker loading, and all external resource loading with the headers enabled BEFORE committing to them.

**Detection:** Set COOP/COEP headers in development from day one. If anything breaks, you find it immediately instead of months later.

**Phase:** Phase 1 (Architecture decisions about threading model).

**Confidence:** HIGH. Well-documented browser security requirement; lean4web and similar projects have encountered this.

---

## Minor Pitfalls

---

### Pitfall 11: Single-User Architecture Embeds Assumptions That Block Multi-User Later

**What goes wrong:** The project explicitly scopes out multi-user. But single-user designs leak assumptions everywhere: no user IDs on proof attempts, no authentication layer, file locks assumed exclusive, session state stored in process memory, Docker volume mounts with host permissions. If multi-user is ever needed (e.g., a research group sharing an instance), you face a rewrite of: data storage (add user ownership), session management (add auth), Lean4 process pooling (one per user), and UI state management.

**Prevention:**
- Include a `user_id` field in all data structures even if it's always "default" for now. This is 5 minutes of work that saves weeks later.
- Use a database (SQLite) rather than flat JSON files for the Studio's own state. SQLite handles concurrent access; JSON files don't.
- Abstract Lean4 process management behind a pool interface that can handle 1-N processes.
- Keep authentication as a middleware slot (even if it's a no-op passthrough for single-user).

**Phase:** Phase 1 (Architecture). These are structural decisions, not features.

**Confidence:** MEDIUM. Multi-user may never be needed, but the cost of preparation is minimal.

---

### Pitfall 12: WebSocket Connection Drops Between Browser and Lean4 LSP

**What goes wrong:** The Lean4 LSP connection is a long-lived WebSocket. Network interruptions (laptop sleep, WiFi switch, Docker container restart) drop the connection. The Monaco editor shows stale error squiggles, auto-complete stops working, and the user doesn't realize the LSP is disconnected.

**Prevention:**
- Implement WebSocket heartbeat (ping/pong every 30 seconds).
- Show a clear "LSP disconnected" banner in the UI with a "Reconnect" button.
- On reconnect: re-send the current file content to Lean4 LSP to re-sync state.
- Handle Docker container restarts gracefully: the frontend should retry connection with exponential backoff.

**Phase:** Phase 3 (Lean4 integration).

**Confidence:** HIGH. Standard WebSocket reliability issue; lean4web handles this with its proxy architecture.

---

### Pitfall 13: Lean4 Toolchain Version Drift Between Studio and Target Project

**What goes wrong:** PhysProof pins a specific Lean4 toolchain version in `lean-toolchain`. Studio ships with a specific Lean4 version in its Docker image. When these diverge (PhysProof updates to a new nightly, Studio lags), Lean4 fails to load the project's oleans or produces incompatible error messages.

**Prevention:**
- Read the target project's `lean-toolchain` file and install the matching toolchain version via elan at first run.
- Cache multiple toolchain versions in the Docker volume (not the image).
- Display the active toolchain version prominently in the UI.
- Add a "Toolchain mismatch" warning if the project's toolchain differs from the cached one.

**Phase:** Phase 3 (Lean4 integration).

**Confidence:** HIGH. Standard issue in the Lean4 ecosystem; elan solves it but only if integrated properly.

---

### Pitfall 14: Rust WASM Binary Size Creep from Dependency Inflation

**What goes wrong:** Each Rust crate added to the Leptos frontend (serde, petgraph, chrono, reqwest, etc.) increases the WASM binary. Serde alone adds ~100KB. petgraph adds ~50KB. The WASM binary grows from 500KB to 3MB as features are added, even without Monaco.

**Prevention:**
- Use `wasm-opt -Oz` on every release build.
- Audit dependencies with `cargo bloat --release --target wasm32-unknown-unknown` regularly.
- Prefer wasm-friendly crates: `serde-wasm-bindgen` over full serde, `gloo` over raw web-sys where possible.
- Set a CI gate: WASM binary > 2MB triggers a review.
- Use `lto = true` and `opt-level = "z"` in Cargo.toml for release builds.

**Phase:** Ongoing from Phase 1.

**Confidence:** HIGH. Standard Rust/WASM development challenge.

---

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| Phase 1: Architecture | Assuming Lean4 runs in WASM (Pitfall 1) | Accept server-side LSP from day one |
| Phase 1: Architecture | Over-reliance on Agent OS (Pitfall 2) | Define clear Agent OS boundary (AI agent only) |
| Phase 1: Architecture | No schema versioning (Pitfall 9) | Define JSON Schemas before writing parsers |
| Phase 2: Editor | Monaco bundle size (Pitfall 3) | Lazy-load Monaco as separate JS bundle |
| Phase 2: Editor | Leptos-Monaco interop (Pitfall 6) | Use thin JS bridge, not full wasm-bindgen |
| Phase 3: Graph | Force-graph scaling (Pitfall 5) | Hierarchical clustering, pre-computed layout |
| Phase 3: Lean4 | Memory leaks (Pitfall 4) | Process watchdog, restart policy, olean caching |
| Phase 3: Lean4 | WebSocket reliability (Pitfall 12) | Heartbeat, reconnect banner, state re-sync |
| Phase 3: Lean4 | Toolchain drift (Pitfall 13) | Read lean-toolchain, elan-managed versions |
| Phase 4: AI Agent | Context rot (Pitfall 8) | Sliding window, attempt budget, human review gate |
| Phase 5: Deploy | Docker size (Pitfall 7) | Multi-stage build, separate base image |
| Phase 5: Deploy | COOP/COEP headers (Pitfall 10) | Same-origin hosting, test headers early |

## Sources

### Lean4 WASM Feasibility
- [Lean4 Zulip: WASM question](https://leanprover-community.github.io/archive/stream/270676-lean4/topic/lol.20another.20WASM.20question.html)
- [lean2wasm (T-Brick)](https://github.com/T-Brick/lean2wasm) — experimental, not production-ready
- [Lean4 GitHub Issue #6753: Memory leak](https://github.com/leanprover/lean4/issues/6753) — 14-18GB consumption documented
- [Lean4 GitHub Issue #5321: Excessive memory](https://github.com/leanprover/lean4/issues/5321)
- [lean4web architecture](https://deepwiki.com/leanprover-community/lean4web/2.2-backend-services) — proven server-side LSP architecture

### Agent OS
- [Agent OS GitHub](https://github.com/rivet-dev/agent-os) — v0.1.1 beta, Apache 2.0
- [Agent OS landing page](https://rivet.dev/agent-os/) — ~131MB for full coding agent

### WASM Limitations
- [WebAssembly Limitations 2025](https://qouteall.fun/qouteall-blog/2025/WebAsembly%20Limitations) — memory never shrinks, thread restrictions
- [WASM Memory64 proposal](https://github.com/WebAssembly/memory64) — shipped in Chrome 133/Firefox 134, 16GB cap
- [WASM 3.0 spec finalized](https://progosling.com/en/dev-digest/wasm-3-0-released) — September 2025

### Monaco Editor
- [Monaco webpack plugin Issue #40](https://github.com/Microsoft/monaco-editor-webpack-plugin/issues/40) — 4MB+ minimum
- [monaco-vscode-api Issue #383](https://github.com/CodinGame/monaco-vscode-api/issues/383) — 81MB in production builds
- [rust-monaco](https://github.com/siku2/rust-monaco) — v0.5.0, Yew bindings only, no Leptos

### Graph Visualization
- [3d-force-graph](https://github.com/vasturiano/3d-force-graph) — Three.js-based, tested up to ~300 nodes
- [GraphWaGu](https://stevepetruzza.io/pubs/graphwagu-2022.pdf) — GPU layout, D3-force still faster for large graphs
- [WebGPU browser support](https://www.webgpu.com/news/webgpu-hits-critical-mass-all-major-browsers/) — all major browsers since September 2025

### AI Agent Reliability
- [Multi-agent systems fail 41-87% in production](https://www.augmentcode.com/guides/why-multi-agent-llm-systems-fail-and-how-to-fix-them)
- [12-Factor Agent](https://www.learn-agentic-ai.com/en/blog/12-factor-agents-building-reliable-llm-applications) — context rot, token monitoring

### COOP/COEP
- [Making your website cross-origin isolated](https://web.dev/articles/coop-coep) — SharedArrayBuffer requirements
- [WASM threads and SharedArrayBuffer](https://web.dev/articles/webassembly-threads)

### Leptos/WASM Interop
- [Leptos book: Integrating with JavaScript](https://book.leptos.dev/web_sys.html) — wasm-bindgen patterns
- [Leptos WASM architecture 2026](https://calmops.com/programming/rust/leptos-rust-web-framework-wasm-2026/)
