# Architecture Patterns: Cloudflare Deployment for PhysProof Studio

**Domain:** Deploying Rust/Axum + Leptos WASM observatory to Cloudflare edge
**Researched:** 2026-04-11

## Recommended Architecture

**Pure static deployment on Cloudflare Workers with Static Assets.**

Do NOT run Axum on Workers. Instead, pre-bake all project data at build time, deploy the Leptos WASM client as a CSR SPA with bundled JSON data, and serve everything as static assets from a Cloudflare Worker. The Worker itself handles only SPA routing (serve `index.html` for all non-asset paths).

### Why Not Axum-on-Workers

The `axum-cloudflare-adapter` crate (v0.14.0, Jan 2025) exists and can bridge Axum to Workers. However, for observatory mode it creates more problems than it solves:

1. **Worker size limit:** Free plan = 3 MB gzip / 64 MB uncompressed. The Axum server binary + `rusqlite` + all server deps would exceed this.
2. **No `rusqlite`:** SQLite's C library cannot compile to `wasm32-unknown-unknown` (Workers target). D1 exists but requires rewriting all data access code.
3. **No filesystem:** Workers have no filesystem. The file watcher, `load_project_data()`, `discover_lake_project()` -- all filesystem-dependent code is dead on Workers.
4. **No WebSocket:** Workers support WebSocket via Durable Objects, but the current `ws.rs` uses `tokio-tungstenite` which won't work. Observatory mode doesn't need live updates anyway.
5. **No `tokio::spawn`:** Workers are single-threaded V8 isolates with 128MB memory and 10ms CPU (free). The Axum server's background tasks (watcher loop, update loop) are impossible.
6. **Complexity budget:** Rewriting the server for Workers would be a significant engineering effort for no user-visible benefit in observatory mode.

**Confidence: HIGH** -- verified via official Cloudflare Workers limits documentation and workers-rs crate capabilities.

### Component Boundaries

| Component | Responsibility | Location | Modified? |
|-----------|---------------|----------|-----------|
| **Build pipeline** | Pre-bake DB data to JSON, compile Leptos WASM, bundle JS islands, produce `dist/` | CI / local | NEW |
| **Leptos WASM client** | Render observatory UI (sorry table, graphs, charts, health grading) | Browser | MODIFIED -- data fetched from bundled JSON, not API |
| **JS islands** | graph-island (d3-dag), graph-3d-island (Three.js) | Browser | UNCHANGED -- loaded as static `<script>` tags |
| **Worker (thin shim)** | SPA routing: serve `index.html` for non-asset paths | Cloudflare Edge | NEW -- ~20 lines |
| **Static Assets** | `dist/` directory: HTML, CSS, WASM, JS bundles, baked JSON | Cloudflare CDN | NEW config |
| **DNS** | CNAME for `phystudio.thisness.us` -> Worker route | Cloudflare DNS | NEW |

### Data Flow

```
BUILD TIME:
  .sorry-db ─┐
  .contagion-db ─┤
  .audit-db ─┤   build-data.py    Trunk (WASM)    esbuild (JS)
  .proof-metrics-db ─┤─────> baked-data.json ────> dist/ <──── js/dist/
  .references-db ─┤                                  |
  .narratives-db ─┘                                  |
                                                     v
DEPLOY TIME:                                    wrangler deploy
                                                     |
                                                     v
RUNTIME:                                     Cloudflare Edge
  Browser ──GET /──> Worker ──> index.html (SPA)
  Browser ──GET /pkg/*.wasm──> Static Assets (CDN, free)
  Browser ──GET /js/dist/*.js──> Static Assets (CDN, free)
  Browser ──GET /data/baked-data.json──> Static Assets (CDN, free)
  Leptos WASM ──fetch("/data/baked-data.json")──> Parse & render
```

## Architecture Decision: CSR SPA with Baked Data

### What
Compile Leptos in CSR (client-side rendering) mode via Trunk. All project data is pre-baked into a JSON file at build time. The WASM app fetches this JSON on load and renders locally.

### Why
1. **Simplest deployment path.** CSR mode is already configured (`leptos = { features = ["csr"] }`). Trunk produces a `dist/` directory that maps 1:1 to Workers Static Assets.
2. **No server needed.** Observatory mode is read-only. The data doesn't change between deployments. SSR would add complexity for zero benefit.
3. **Free static asset delivery.** Cloudflare serves WASM, JS, and CSS from CDN with no Worker invocations. Only the initial `index.html` request hits the Worker (and even that can be a static asset with `single-page-application` routing).
4. **Consistent with existing dashboard.** The current `physproof.thisness.us` dashboard is already a fully static SPA served by a Worker with KV. This follows the same pattern but simpler.

### When
Always for observatory mode. If interactive features are added later (Lean4 editing, agent integration), those would need a separate origin running the full Axum server.

### Trade-offs
- Data staleness: requires redeploy to update. Acceptable for observatory mode (data changes per-session, ~1-3x/day).
- Initial load size: WASM binary + baked JSON + JS bundles. Mitigated by CDN caching and code splitting.
- No real-time updates: No WebSocket. Observatory shows last-deployed state only.

**Confidence: HIGH** -- Leptos CSR-on-Pages is well-documented, and the existing dashboard proves the static SPA pattern works.

## Architecture Decision: Pre-Baked JSON over D1/KV

### What
Run a Python or Rust script at build time to parse `.sorry-db`, `.contagion-db`, `.audit-db`, `.proof-metrics-db`, `.references-db`, `.narratives-db` and emit a single `baked-data.json` that the WASM client loads.

### Why NOT D1
- D1 Rust bindings are alpha (`worker` crate, feature-gated).
- Would require rewriting all data access from `rusqlite` to D1's SQL API.
- Observatory data is read-only and small (~2-5 MB). A database is overkill.
- D1 has 10 MB database size limit on free plan, 10 GB on paid.

### Why NOT KV
- The existing dashboard already uses KV (`PHYSPROOF` namespace). Reusing it would create coupling.
- KV values are limited to 25 MB. The full project data fits, but bundling into the static deploy is simpler.
- KV reads count against request limits and add latency vs. CDN-cached static files.

### Why baked JSON
- Zero runtime dependencies. No binding configuration. No API keys.
- CDN-cached globally. Subsequent loads are instant.
- The `push-dashboard.sh` script already does exactly this -- it builds a JSON payload from all DB files. The build script can reuse that logic.
- Studio's `load_project_data()` function already parses the same files. Can compile that as a standalone binary or use the existing Python.

### Implementation
```
# Option A: Reuse existing Python payload builder (simplest)
python3 scripts/bake-studio-data.py > dist/data/baked-data.json

# Option B: Standalone Rust binary (type-safe, shares Studio's parsers)
cargo run --bin bake-data --features server -- --project-dir . --output dist/data/baked-data.json
```

Option A is recommended for v1.1 -- it's fast to implement and the `push-dashboard.sh` Python already handles all the parsing logic. Option B can come later if type safety matters.

**Confidence: HIGH** -- pattern proven by existing dashboard.

## Architecture Decision: Workers with Static Assets (Not Pages)

### What
Use `wrangler deploy` with `[assets]` configuration, not `wrangler pages deploy`.

### Why
Cloudflare is consolidating Pages into Workers. As of March 2026, Workers has full feature parity with Pages for static assets. All new investment goes into Workers. Pages is in maintenance mode (not deprecated, but not the future).

The existing dashboard at `physproof.thisness.us` already runs as a Worker. Studio should follow the same pattern for consistency.

### Configuration
```toml
# wrangler.toml for phystudio.thisness.us
name = "physproof-studio"
main = "worker/index.js"
compatibility_date = "2026-04-11"
workers_dev = false
account_id = "0e9177e2217d7e43ef702b28ef906314"

[assets]
directory = "./dist"
binding = "ASSETS"

[assets.serve_directly]
not_found_handling = "single-page-application"
```

The `single-page-application` handling means ALL non-matching paths return `index.html`, which is exactly what a CSR SPA needs. The Worker script can be minimal or even empty (just for the binding).

**Confidence: HIGH** -- verified via official Cloudflare Workers docs and migration guide.

## Patterns to Follow

### Pattern 1: Lazy Data Loading with Leptos Resources
**What:** Load baked JSON via `fetch()` in a Leptos `Resource`, show loading skeleton until ready.
**When:** App initialization.
**Example:**
```rust
#[component]
fn App() -> impl IntoView {
    let data = Resource::new(
        || (),
        |_| async { fetch_baked_data().await }
    );

    view! {
        <Suspense fallback=|| view! { <LoadingSkeleton /> }>
            {move || data.get().map(|d| view! { <Observatory data=d /> })}
        </Suspense>
    }
}
```

### Pattern 2: JS Island Initialization via wasm-bindgen
**What:** After Leptos mounts the DOM, initialize JS islands (d3-dag, Three.js) by calling global IIFE functions.
**When:** Graph/3D views are rendered.
**Example:**
```rust
// In Leptos component, after mount:
create_effect(move |_| {
    if let Some(container) = document().get_element_by_id("graph-container") {
        let graph_data = /* serialize dependency graph to JsValue */;
        js_sys::eval("GraphIsland.init(document.getElementById('graph-container'), ...)")
    }
});
```

### Pattern 3: Feature Flags for Observatory vs Full Mode
**What:** Use Cargo features to strip server-only code from the WASM build.
**When:** Always.
**Example:**
```toml
[features]
observatory = ["client"]  # CSR-only, baked data
full = ["client", "server"]  # Full Studio with live Axum server
```

This is already partially in place (`client` vs `server` features).

### Pattern 4: Two-Origin Architecture for Future Interactive Mode
**What:** Observatory at `phystudio.thisness.us` (static), full Studio at `localhost:8080` (Docker).
**When:** If interactive features (Lean4 editing, agent) are needed on the web.
**Why:** Cloudflare can't run Lean4 LSP or Claude agents. The interactive features require a proper server. Keep the observatory as a static showcase; interactive mode runs locally via Docker.

## Anti-Patterns to Avoid

### Anti-Pattern 1: Running Axum on Workers
**What:** Trying to compile the Axum server to WASM and run it as a Worker.
**Why bad:** rusqlite fails to compile, tokio's full runtime is incompatible, filesystem access impossible, WebSocket architecture differs, Worker size limits exceeded. Would require rewriting 80%+ of server code.
**Instead:** Static SPA with baked data.

### Anti-Pattern 2: D1 for Read-Only Observatory Data
**What:** Migrating rusqlite schema to D1 and querying at runtime.
**Why bad:** Adds operational complexity, D1 Rust bindings are alpha, data is read-only and small enough for a static JSON file, D1 costs money at scale.
**Instead:** Pre-baked JSON in static assets.

### Anti-Pattern 3: Separate Worker for API Endpoints
**What:** Creating an API Worker that mirrors the Axum REST API.
**Why bad:** Unnecessary indirection. The WASM client can load all data from a static file. No API needed for read-only observatory mode.
**Instead:** Bundle data as a static JSON file served from CDN.

### Anti-Pattern 4: Bundling lean4monaco in Observatory Mode
**What:** Including the 13.8 MB editor-island bundle in the static deploy.
**Why bad:** Observatory mode is read-only. No Lean4 editing. The bundle adds 13.8 MB for zero functionality.
**Instead:** Conditionally exclude `editor-island.bundle.js` from the observatory build. Only include `graph-island` (163 KB) and `graph-3d-island` (1.3 MB).

## Bundle Size Analysis

| Asset | Size | Observatory Needed? | Notes |
|-------|------|--------------------|----|
| Leptos WASM binary | ~2-4 MB (gzip ~800KB-1.5MB) | YES | Core UI |
| graph-island (d3-dag) | 163 KB | YES | 2D dependency graph |
| graph-3d-island (Three.js) | 1.3 MB | YES | 3D force-directed graph |
| editor-island (lean4monaco) | 13.8 MB | NO | Lean4 editing not in observatory |
| agent-island | ~50 KB | NO | Agent integration not in observatory |
| narrative-island | ~30 KB | MAYBE | Depends on narrative view inclusion |
| baked-data.json | ~2-5 MB | YES | All project data |
| Tailwind CSS | ~50-100 KB | YES | Styles |

**Total observatory bundle: ~4-8 MB** (before gzip). Well within Cloudflare's 25 MB per-file limit. With gzip/brotli compression (automatic on Cloudflare CDN), actual transfer size ~2-4 MB.

**Individual file check:** No single file exceeds 25 MB (the lean4monaco bundle is excluded). All files pass Cloudflare's limits.

## DNS and Routing Setup

### DNS Configuration
Both domains use the same Cloudflare account (`0e9177e2217d7e43ef702b28ef906314`) in the `thisness.us` zone.

```
# Existing
physproof.thisness.us  -> Worker: physproof-dash

# New
phystudio.thisness.us  -> Worker: physproof-studio
```

### Setup Steps
1. Create the `physproof-studio` Worker via `wrangler deploy`
2. Add custom domain via Cloudflare dashboard or `wrangler routes add`
3. DNS CNAME record is automatically managed when using Workers custom domains

### Routing
```
phystudio.thisness.us/*  ->  physproof-studio Worker
  /                      ->  dist/index.html (SPA)
  /pkg/*.wasm           ->  dist/pkg/*.wasm (static, CDN cached)
  /js/dist/*.js         ->  dist/js/dist/*.js (static, CDN cached)
  /data/*.json          ->  dist/data/*.json (static, CDN cached)
  /assets/*             ->  dist/assets/* (static, CDN cached)
  /anything-else        ->  dist/index.html (SPA fallback)
```

## Scalability Considerations

| Concern | At 10 users | At 10K users | At 1M users |
|---------|-------------|--------------|-------------|
| Static asset delivery | Free (CDN) | Free (CDN) | Free (CDN) |
| Worker invocations | Negligible | Might hit free 100K/day limit | Need paid plan ($5/mo) |
| Data freshness | Redeploy manually | Automate via CI on git push | Same |
| WASM load time | Instant (cached) | Instant (CDN edge) | Instant (CDN edge) |

At current scale (single researcher + occasional visitors), the free plan is more than sufficient.

## Build Pipeline

```
┌─────────────────────────────────────────────────┐
│                  Build Steps                     │
├─────────────────────────────────────────────────┤
│ 1. bake-studio-data.py                          │
│    Parse .sorry-db, .contagion-db, etc.         │
│    Output: dist/data/baked-data.json            │
│                                                  │
│ 2. cd js/ && node esbuild.config.mjs            │
│    Bundle graph-island, graph-3d-island          │
│    (skip editor-island, agent-island)            │
│    Output: js/dist/*.bundle.js                   │
│                                                  │
│ 3. trunk build --release                         │
│    Compile Leptos WASM (CSR mode)                │
│    Copy js/dist/ into dist/ (via index.html)     │
│    Output: dist/ (HTML + WASM + CSS + JS)        │
│                                                  │
│ 4. cp dist/data/baked-data.json dist/data/       │
│    (if not already in dist/)                     │
│                                                  │
│ 5. wrangler deploy                               │
│    Upload dist/ as static assets                 │
│    Deploy thin Worker shim                       │
│    Route to phystudio.thisness.us                │
└─────────────────────────────────────────────────┘
```

## Sources

- [Cloudflare Workers Static Assets docs](https://developers.cloudflare.com/workers/static-assets/)
- [Cloudflare Workers limits](https://developers.cloudflare.com/workers/platform/limits/)
- [Cloudflare Pages limits](https://developers.cloudflare.com/pages/platform/limits/)
- [axum-cloudflare-adapter](https://github.com/logankeenan/axum-cloudflare-adapter)
- [Leptos CSR deployment](https://book.leptos.dev/deployment/csr.html)
- [Leptos Cloudflare example](https://github.com/DylanRJohnston/leptos-cloudflare-example)
- [workers-rs crate](https://github.com/cloudflare/workers-rs)
- [Cloudflare Pages to Workers migration](https://developers.cloudflare.com/workers/static-assets/migration-guides/migrate-from-pages/)
- [Cloudflare Pages and Workers convergence](https://blog.cloudflare.com/pages-and-workers-are-converging-into-one-experience/)
- [Cloudflare R2 public buckets](https://developers.cloudflare.com/r2/buckets/public-buckets/)
