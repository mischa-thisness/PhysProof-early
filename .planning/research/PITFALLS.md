# Domain Pitfalls: Cloudflare Deployment of PhysProof Studio

**Domain:** Deploying Rust/Leptos WASM observatory app to Cloudflare (phystudio.thisness.us)
**Researched:** 2026-04-11
**Overall Confidence:** HIGH -- based on official Cloudflare docs, existing codebase analysis, and patterns from the existing physproof.thisness.us dashboard Worker.

---

## Critical Pitfalls

Mistakes that cause deployment failure, architectural rework, or weeks of debugging.

---

### Pitfall 1: Leptos WASM Send/Sync Compilation Failure (KNOWN BLOCKER -- Critical Path)

**What goes wrong:** The PROJECT.md states: "WASM client compilation has pre-existing Send/Sync issues blocking human verification." This is the single biggest pre-existing blocker. Leptos 0.8 with CSR mode requires that certain reactive primitives (`Action`, `Resource`) satisfy `Send + Sync` bounds. Browser WASM (`wasm32-unknown-unknown`) is single-threaded, so types like `Rc<RefCell<...>>`, `JsFuture`, and `wasm_bindgen` types do not implement `Send`. Components holding non-Send types (`web_sys::Element`, `JsValue`) trigger compilation errors.

**Why it happens:** Leptos 0.8 introduced stricter Send bounds for SSR support. In CSR-only mode (`features = ["csr"]`), these bounds should theoretically be relaxed, but user code often accidentally introduces Send requirements through:
- `Action::new()` closures capturing non-Send types (confirmed in Leptos GitHub issue #3664)
- Server-side type imports leaking into client code (feature gate errors)
- Using `reqwest` (requires Send for futures in non-WASM targets)

**Consequences:** No WASM binary output. No `dist/` directory. Nothing to deploy. Every downstream task (bundling, deploying, testing, DNS) is blocked.

**Prevention:**
- Fix Send/Sync errors BEFORE any deployment work. This is Phase 0.
- Common fixes: wrap non-Send types in `SendWrapper`, use `StoredValue` instead of `RwSignal` for JS types, restructure component boundaries.
- Audit every `Action::new()`, `Resource::new()`, and `create_effect()` for non-Send captures.
- Use `#[cfg(not(target_arch = "wasm32"))]` guards on server-only imports.
- Test: `cargo build --target wasm32-unknown-unknown --features client --no-default-features`
- Check Leptos 0.8.x changelog for Send/Sync fixes (active upstream work).

**Detection:** `trunk build --release` or `cargo build --target wasm32-unknown-unknown --features client` fails with "X is not Send" or "X is not Sync" errors.

**Phase:** Must be resolved before any deployment work begins. This IS the critical path.

**Confidence:** HIGH. Confirmed by PROJECT.md and Leptos GitHub issue #3664.

---

### Pitfall 2: Axum Server Cannot Run on Cloudflare Workers -- The Entire Server Architecture Must Be Bypassed

**What goes wrong:** The Studio server (`main.rs`) is an Axum/Tokio application: TCP listener on port 8080, file watchers via `notify`, in-memory `Arc<RwLock<ProjectData>>` state, background tasks via `tokio::spawn`, long-lived WebSocket connections. None of this is compatible with Cloudflare Workers. Workers are stateless request-response handlers with 128MB memory, no persistent processes, no TCP listeners, no `tokio::spawn`, no filesystem access.

**Why it happens:** v1.0 was built for self-hosted Docker. Cloudflare Workers are serverless V8 isolates. The crate dependency chain proves it: `tokio` (full runtime), `notify` (filesystem watcher via inotify), `rusqlite` (native C SQLite bindings), `tower-http` (TCP middleware) all require OS primitives absent from Workers.

**Consequences:** Attempting to compile the server to WASM fails immediately on multiple crates. There is no adaptation path -- `axum-cloudflare-adapter` exists but cannot bridge `rusqlite`, full `tokio`, or `notify`. Developers waste days trying to make incompatible code compile.

**Prevention:**
- For v1.1 observatory mode: serve the Leptos CSR WASM binary + pre-baked JSON as static assets. No server logic needed -- browser fetches static JSON instead of calling `/api/data`.
- Data baking: run the Axum server locally, export `ProjectData` as static JSON, include in deployment bundle.
- The existing dashboard at physproof.thisness.us demonstrates this: a Cloudflare Worker serving HTML + reading data from KV. Follow the same architecture.
- Do NOT attempt to port Axum to Workers. If you find yourself writing `#[cfg(target_arch = "wasm32")]` in server code, stop.

**Detection:** If `Cargo.toml` for the deployment target includes `axum`, `tokio`, `notify`, or `rusqlite` as active dependencies, the architecture is wrong.

**Phase:** Must be resolved in Phase 1 (Architecture). Every other decision depends on this.

**Confidence:** HIGH. Verified against Cloudflare Workers docs and crate dependency chains.

---

### Pitfall 3: Editor Island Bundle (13.8MB) Leaks Into Observatory Deploy

**What goes wrong:** The Studio ships JS island bundles: editor-island at 13.8MB (Monaco + lean4monaco) and graph-3d-island at 1.3MB (Three.js + 3d-force-graph). For observatory mode, the editor is explicitly out of scope (no Lean4 LSP server to connect to). But if the build process copies all `dist/` contents indiscriminately, the 13.8MB editor bundle is served to users who can never use it.

Additionally, the 3D graph at 1.3MB should be lazy-loaded, not part of the initial bundle. The 2D DAG (d3-dag at 163KB bundled) is sufficient for initial load.

**Why it happens:** The build pipeline (`esbuild.config.mjs`) builds all islands by default. The `index.html` includes `<script>` tags for all islands. No build-time exclusion mechanism exists for observatory mode.

**Consequences:** 13.8MB download for zero functionality. 15+ second load times on mobile. Users see a broken editor UI that connects to nothing. The observatory loses credibility before it renders a single data point.

**Prevention:**
- Create an observatory-specific `index.html` that excludes editor and agent script tags.
- Modify esbuild config to skip `editor-island` and `agent-island` in observatory builds (or simply do not copy them to `dist/`).
- Lazy-load `graph-3d-island.bundle.js` only when user clicks "3D View". Ship only `graph-island.bundle.js` (163KB) in initial load.
- Target: initial load < 1MB gzipped (WASM + 2D graph + CSS).
- Enable Brotli compression (Cloudflare enables by default for proxied traffic).
- Use `Cache-Control: public, max-age=31536000, immutable` for hashed asset filenames.

**Detection:** Check `dist/` size after build. If > 3MB total JS, editor bundle leaked in.

**Phase:** Phase 2 (Build Pipeline). But the observatory build configuration must be designed in Phase 1.

**Confidence:** HIGH. Bundle sizes verified: `graph-3d-island.bundle.js = 1.3MB`, `graph-island.bundle.js = 163KB`.

---

### Pitfall 4: rusqlite Cannot Compile for WASM -- Client Build Poisoned by Server Imports

**What goes wrong:** The Studio uses `rusqlite` v0.39 with `bundled` feature (compiles SQLite from C source). This fundamentally cannot compile to `wasm32-unknown-unknown` -- no C compiler for browser WASM, no filesystem, no file locking. If ANY client code transitively imports from `server::sqlite`, the entire client WASM build fails.

**Why it happens:** `rusqlite` with `bundled` invokes `cc` to compile SQLite's C code during build. The WASM target has no C toolchain. Even `libsql` and other SQLite alternatives have the same constraint.

**Consequences:** `cargo build --target wasm32-unknown-unknown --features client` fails with CC compilation errors if any code path touches rusqlite types.

**Prevention:**
- The `Cargo.toml` already feature-gates `rusqlite` behind `server` feature -- verify no client code imports from `server::sqlite` module.
- For client-side persistence: use browser `localStorage` via `web-sys::Storage` (already in dependencies). Panel layout, preferences, theme stored in localStorage.
- For deployed data: bake into static JSON files served alongside WASM binary. No database at runtime.
- If future versions need server-side persistence on Cloudflare: use Cloudflare D1 (SQLite-compatible, accessed via `workers-rs` bindings) or KV. NOT rusqlite.

**Detection:** `cargo build --target wasm32-unknown-unknown --features client` fails with errors mentioning `cc`, `sqlite3`, or `rusqlite`.

**Phase:** Phase 1 (Architecture). Verify feature gate isolation before any build work.

**Confidence:** HIGH. Fundamental WASM/native C FFI incompatibility.

---

## Moderate Pitfalls

---

### Pitfall 5: File Watcher and Live Updates Are Impossible on Cloudflare -- Data Must Be Static

**What goes wrong:** The Studio's live update pipeline: `notify` filesystem watcher -> debounce -> re-parse DB files -> WebSocket broadcast to clients. On Cloudflare Workers, there is no filesystem, no persistent processes, no `notify`, no long-lived WebSocket without Durable Objects. The entire pipeline is server-side infrastructure that does not exist.

**Why it happens:** v1.0 assumes a running server with filesystem access. Workers are stateless request handlers.

**Consequences:** If not addressed, observatory shows stale data frozen at deploy time with no mechanism for updates.

**Prevention:**
- For v1.1: accept static data. Bake current project state at deploy time. Show "Last updated: [deploy timestamp]."
- For future live updates, two paths:
  1. **CI/CD redeployment:** GitHub Actions triggers redeployment when `.sorry-db` changes on push to main.
  2. **KV sync:** Follow existing dashboard pattern (`push-dashboard.sh` writes to KV, Worker reads from KV). The dashboard already uses `env.PHYSPROOF.get("current-state", "json")`.
- Do NOT attempt to port `notify` to WASM or Workers. It requires OS inotify/kqueue/FSEvents.

**Detection:** If `Cargo.toml` includes `notify` or `notify-debouncer-full` in the deployment build, the architecture is wrong.

**Phase:** Phase 1 (Architecture).

**Confidence:** HIGH. `notify` requires OS filesystem APIs absent from Workers.

---

### Pitfall 6: WebSocket Connections Require Durable Objects -- Complexity and Cost Explosion

**What goes wrong:** The Studio uses WebSocket for real-time push: build output, graph updates, LSP messages, agent streaming. On Cloudflare, standard Workers cannot maintain WebSocket connections. WebSocket support requires Durable Objects: a separate product with different pricing ($5/month Workers Paid minimum), a different programming model (single-threaded actors), and significant engineering complexity (DO classes, hibernation, per-connection state).

**Why it happens:** Workers are request-response. WebSocket is long-lived. Durable Objects bridge this gap but add $0.15/M requests + $0.50/GB-month + $12.50/M GB-s duration charges.

**Consequences:** Naive WebSocket attempts: connection closes immediately after response. Implementing Durable Objects: weeks of engineering for a feature (live updates) that v1.1 does not need.

**Prevention:**
- For v1.1: do NOT use WebSockets. Serve static data. Browser fetches JSON on page load.
- For future live updates: use Server-Sent Events (SSE) instead. Workers support SSE with no duration limit, no Durable Objects required. SSE is one-directional (server-to-client), sufficient for data push.
- The existing dashboard uses NO WebSockets -- it uses KV reads on page load. Follow this proven pattern.

**Detection:** If Worker code imports `WebSocket` or references Durable Objects in wrangler.toml, evaluate whether the complexity is justified.

**Phase:** Phase 1 (Architecture). v1.1 should explicitly exclude live updates.

**Confidence:** HIGH. Verified against Cloudflare Workers WebSocket docs and Durable Objects pricing.

---

### Pitfall 7: SPA Client-Side Routing Returns 404 for Direct URL Access

**What goes wrong:** Leptos CSR with `leptos_router` handles routes client-side. URLs like `phystudio.thisness.us/dashboard/sorry` work when navigated to from within the app, but return 404 when accessed directly (bookmark, refresh, shared link) because Cloudflare tries to serve a static file at that path.

**Why it happens:** The server (Cloudflare) does not know about client-side routes. It tries to match URL paths to static files.

**Consequences:** Bookmarked URLs, shared links, and page refreshes all return 404. Only the root URL works.

**Prevention:**
- Configure `not_found_handling = "single-page-application"` in `wrangler.toml` under `[assets]`. This serves `index.html` for all unmatched paths, letting Leptos Router handle routing.
- For Pages: add `/* /index.html 200` to `_redirects` file.
- For Worker with custom routing: serve `index.html` as fallback when no static file matches.
- Test by directly navigating to a sub-route URL after deployment.

**Detection:** Navigate to `https://phystudio.thisness.us/dashboard` directly. If 404, SPA fallback is not configured.

**Phase:** Phase 2 (Build Pipeline / Deployment Config).

**Confidence:** HIGH. Standard SPA deployment issue, well-documented.

---

### Pitfall 8: DNS CNAME and Worker Route Must Be Configured in Correct Order

**What goes wrong:** Adding `phystudio.thisness.us` CNAME record BEFORE associating the domain in Workers dashboard results in 522 errors. The domain resolves but Cloudflare has no Worker bound to it.

Additionally, both `physproof.thisness.us` (dashboard) and `phystudio.thisness.us` (studio) share the `thisness.us` zone on the same Cloudflare account (`account_id = "0e9177e2217d7e43ef702b28ef906314"`). Route conflicts or DNS misconfiguration can cause one Worker to shadow the other.

**Why it happens:** Custom domain association is two-step: (1) add domain in Workers/Pages dashboard (creates route binding), (2) add DNS record. CLI deployments via `wrangler` require manual DNS configuration.

**Consequences:** Domain returns 522/521/523 errors. Or the Studio Worker accidentally responds to dashboard URLs or vice versa.

**Prevention:**
- Use the Cloudflare dashboard to add the custom domain -- it guides through both route and DNS record.
- In `wrangler.toml`: `routes = [{ pattern = "phystudio.thisness.us/*", zone_name = "thisness.us" }]`
- Verify DNS record is proxied (orange cloud), not DNS-only. SSL only works with proxied records.
- Use distinct Worker names: `name = "physproof-studio"` (NOT `physproof-dash`).
- After deployment: `curl -I https://phystudio.thisness.us` -- verify `cf-ray` header present.
- Verify existing dashboard still works: `curl -I https://physproof.thisness.us`.

**Detection:** 522/521/523 errors. Check Cloudflare DNS for CNAME existence + proxy status. Check Workers -> Routes for correct binding.

**Phase:** Phase 3 (DNS/Deployment).

**Confidence:** HIGH. #1 reported issue for custom domains on Workers/Pages.

---

### Pitfall 9: Workers Bundle Size Limits (3MB Free / 10MB Paid) vs WASM Serving Strategy

**What goes wrong:** Cloudflare Workers bundle size limits: 3MB compressed (free), 10MB compressed (paid). This limit applies to the Worker code (JS + Worker-side WASM), NOT static assets. Confusion arises because "WASM" appears in two contexts: the Leptos client WASM (a static asset served to the browser) and a potential Workers-side WASM (server logic compiled via `workers-rs`).

If the Leptos WASM binary is mistakenly included as a Worker module import (instead of a static asset), it counts against the bundle limit and will likely exceed it.

**Why it happens:** Workers documentation discusses WASM modules as Worker imports. Developers confuse "WASM module imported by the Worker" with "WASM file served as a static asset to the browser."

**Consequences:** Deployment fails with "Script too large" error if WASM binary is included in Worker bundle.

**Prevention:**
- Serve Leptos WASM binary as a static asset (in the `assets` directory). Static assets have 25MB per-file limit and are NOT subject to Worker bundle limits.
- The Worker code itself should be minimal JavaScript (or tiny `workers-rs` WASM): route requests, serve fallback HTML. Under 100KB.
- The existing dashboard Worker (`dist/index.js`) is a single JS file -- follow this pattern.
- Set CI gate: Worker bundle > 5MB compressed triggers review.

**Detection:** `wrangler deploy` fails with "bundle too large." Check with `wrangler dev --dry-run`.

**Phase:** Phase 2 (Build Pipeline).

**Confidence:** HIGH. Verified against official Cloudflare Workers limits (3MB free, 10MB paid compressed; 64MB uncompressed).

---

### Pitfall 10: WASM Content-Type Header Mismatch Causes Silent Load Failure

**What goes wrong:** Browsers require `Content-Type: application/wasm` to use `WebAssembly.instantiateStreaming()`. If Cloudflare serves `.wasm` with `application/octet-stream`, the browser falls back to slower instantiation or fails entirely in strict CSP environments.

**Why it happens:** Workers static assets auto-detect MIME types and should handle `.wasm` correctly. But if assets are served from KV (like the existing dashboard serves data), KV does not auto-set content types -- you must set them manually.

**Consequences:** WASM module fails to load: `TypeError: Incorrect response MIME type. Expected 'application/wasm'.` Blank page with only console error.

**Prevention:**
- Use Workers static assets (not KV) to serve `.wasm` files. Wrangler sets correct MIME type.
- Add a `_headers` file:
  ```
  /*.wasm
    Content-Type: application/wasm
    Cache-Control: public, max-age=31536000, immutable
  ```
- If using custom Worker routing: explicitly set `Content-Type: application/wasm` header.
- Test: DevTools -> Network -> find `.wasm` request -> verify Content-Type.

**Detection:** Console error: `TypeError: Incorrect response MIME type` or `CompileError: Wasm decoding failed`.

**Phase:** Phase 2 (Build Pipeline).

**Confidence:** MEDIUM. Workers static assets usually handle this correctly, but custom routing or KV breaks it.

---

### Pitfall 11: CORS Between phystudio.thisness.us and physproof.thisness.us

**What goes wrong:** If Studio fetches data from the existing dashboard API (or vice versa), these are cross-origin requests. The existing dashboard's `corsHeaders` are configured for `physproof.thisness.us`, not `phystudio.thisness.us`. Browser blocks the request.

**Why it happens:** Different subdomains = different origins under Same-Origin Policy.

**Consequences:** API calls return opaque responses. "Empty data" with no obvious cause. Error only visible in browser console.

**Prevention:**
- For v1.1 with baked data: CORS is irrelevant. All data served from same origin.
- If cross-origin needed: update dashboard Worker CORS to include `phystudio.thisness.us`.
- Alternatively: use shared KV namespace between Workers to avoid cross-origin entirely.

**Detection:** Browser console: `blocked by CORS policy`. Test: `curl -H "Origin: https://phystudio.thisness.us" https://physproof.thisness.us/api/data -v`.

**Phase:** Only relevant if cross-origin fetching introduced post-v1.1.

**Confidence:** HIGH. Standard web security, existing dashboard has CORS config needing update.

---

## Minor Pitfalls

---

### Pitfall 12: wasm-bindgen Version Mismatch Between CLI and Crate

**What goes wrong:** `wasm-bindgen-cli` version must exactly match the `wasm-bindgen` crate version in `Cargo.lock`. Even patch version differences cause cryptic errors: "expected 92 imports, got 91" or "import object field not found."

**Prevention:**
- Pin versions: `cargo install wasm-bindgen-cli --version $(cargo pkgid wasm-bindgen | cut -d# -f2)`
- In CI: always install from lockfile version, never system-wide.
- If using `trunk`: it manages this automatically.

**Detection:** WASM loads but crashes immediately with `LinkError` or import mismatch.

**Phase:** Phase 2 (Build Pipeline).

**Confidence:** HIGH. #1 reported wasm-bindgen issue.

---

### Pitfall 13: Baked JSON Data Exceeds Inline Embedding Size

**What goes wrong:** `.sorry-db` is ~1.5MB JSON. Adding contagion, audit, metrics, experimental data pushes total to 3-4MB uncompressed. Inlining into HTML or JS bloats initial page weight.

**Prevention:**
- Serve as separate static JSON files (e.g., `/data/sorry-db.json`), NOT inline.
- Fetch with `fetch()` after initial render with loading skeleton.
- Brotli compression: 1.5MB JSON -> ~150KB. Cloudflare enables Brotli by default.
- Consider merging all DBs into single `project-state.json` (one network request).
- Use `Cache-Control: public, max-age=3600` for data files.

**Phase:** Phase 2 (Build Pipeline).

**Confidence:** HIGH. Data sizes verified from project.

---

### Pitfall 14: KV Eventual Consistency Shows Stale Data After Sync

**What goes wrong:** If using Cloudflare KV for data (following dashboard pattern), writes are eventually consistent across 300+ PoPs. Up to 60 seconds propagation delay.

**Prevention:**
- For v1.1 with baked static data: irrelevant (data is part of atomic deployment).
- If using KV: include `data_version` / `last_updated` timestamp. Show in UI.
- For critical freshness: use `cacheTtl` in KV reads.
- Consider R2 for large files (strong consistency, unlike KV).

**Phase:** Post-v1.1 if KV sync implemented.

**Confidence:** MEDIUM. Only applies if KV is used.

---

### Pitfall 15: Worker Name Collision Overwrites Existing Dashboard

**What goes wrong:** If the Studio `wrangler.toml` accidentally uses `name = "physproof-dash"`, `wrangler deploy` overwrites the existing dashboard code. physproof.thisness.us goes down.

**Prevention:**
- Use `name = "physproof-studio"` (distinct from `physproof-dash`).
- Verify `wrangler.toml` name and routes before first deploy.
- Keep Studio config in separate directory from dashboard.
- After deploying Studio: verify dashboard still works at `physproof.thisness.us`.

**Detection:** Dashboard returns wrong content or errors after Studio deployment.

**Phase:** Phase 3 (DNS/Deployment).

**Confidence:** HIGH. Simple config mistake with severe consequences.

---

### Pitfall 16: Trunk Build Timeout on CI (> 20 Minutes)

**What goes wrong:** Compiling Leptos + wasm-opt with `opt-level = 'z'` and LTO takes > 20 minutes, exceeding Cloudflare Pages build timeout or CI runner limits.

**Prevention:**
- Build locally or on dedicated CI runner (GitHub Actions), NOT Cloudflare's build system.
- Cache `target/` directory between builds.
- Consider relaxing `opt-level` to `'s'` -- size difference is marginal, build time halves.

**Phase:** Phase 2 (Build Pipeline).

**Confidence:** MEDIUM. Depends on project size and CI configuration.

---

### Pitfall 17: JS Island Initialization Race Condition

**What goes wrong:** Leptos WASM initializes and calls `GraphIsland.init()` before the JS bundle has loaded. The graph div is empty with a console error.

**Prevention:**
- Load critical graph-island JS synchronously (no `defer`).
- Leptos components should check for global function existence before calling.
- Use `requestAnimationFrame` or `MutationObserver` as fallback.

**Phase:** Phase 2 (Build Pipeline).

**Confidence:** MEDIUM. Standard JS/WASM interop timing issue.

---

### Pitfall 18: Cloudflare Workers Cold Start with Large WASM (2.5-3s Observed)

**What goes wrong:** If using `workers-rs` for any server-side logic, cold starts for Workers with moderate WASM binaries have been observed at 2.5-3 seconds. After the Worker is "hot" in a PoP, subsequent requests are fast (10-50ms). But first requests after idle periods hit cold start.

**Prevention:**
- Minimize Worker-side logic. Use a tiny JS Worker (like the existing dashboard) instead of `workers-rs`.
- Static assets are served from CDN cache without invoking the Worker, avoiding cold start for most requests.
- If using Workers-side WASM: use `wasm-opt -Oz`, strip debug symbols.

**Phase:** Post-v1.1 if server-side Worker logic is needed.

**Confidence:** MEDIUM. Observed in community reports; Cloudflare has improved V8 GC since 2025.

---

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| Phase 0: Fix WASM Build | Send/Sync compilation (Pitfall 1) | Fix before anything else -- this IS the critical path |
| Phase 1: Architecture | Axum incompatible with Workers (Pitfall 2) | Static assets + baked data architecture from day one |
| Phase 1: Architecture | File watcher irrelevant (Pitfall 5) | Accept static data, plan KV sync for future |
| Phase 1: Architecture | WebSocket needs Durable Objects (Pitfall 6) | Exclude live updates from v1.1, use static data |
| Phase 1: Architecture | rusqlite incompatible (Pitfall 4) | Verify feature gates, use localStorage for client state |
| Phase 2: Build Pipeline | Editor bundle leaked in (Pitfall 3) | Observatory-specific build excluding Monaco/agent islands |
| Phase 2: Build Pipeline | wasm-bindgen mismatch (Pitfall 12) | Pin CLI to Cargo.lock version |
| Phase 2: Build Pipeline | WASM content-type (Pitfall 10) | Workers static assets + _headers file |
| Phase 2: Build Pipeline | SPA routing 404s (Pitfall 7) | `not_found_handling = "single-page-application"` |
| Phase 2: Build Pipeline | Data size (Pitfall 13) | Separate compressed JSON files, not inline |
| Phase 2: Build Pipeline | Build timeout (Pitfall 16) | Build locally/GitHub Actions, cache target/ |
| Phase 3: DNS/Deployment | DNS record ordering (Pitfall 8) | Worker route THEN DNS record |
| Phase 3: DNS/Deployment | Worker name collision (Pitfall 15) | Use distinct name "physproof-studio" |
| Phase 3: DNS/Deployment | CORS between subdomains (Pitfall 11) | Bake data to avoid cross-origin |
| Post-v1.1 | KV consistency (Pitfall 14) | Include data_version timestamp |
| Post-v1.1 | Worker bundle size (Pitfall 9) | Serve WASM as static asset, not Worker module |

---

## Sources

### Cloudflare Workers Platform
- [Cloudflare Workers Limits](https://developers.cloudflare.com/workers/platform/limits/) -- 3MB free / 10MB paid bundle, 128MB memory, CPU time limits
- [Cloudflare Workers WebAssembly](https://developers.cloudflare.com/workers/runtime-apis/webassembly/) -- shares 128MB memory with JS heap
- [Cloudflare Workers WebSockets](https://developers.cloudflare.com/workers/runtime-apis/websockets/) -- requires Durable Objects for persistent connections
- [Cloudflare Workers Static Assets](https://developers.cloudflare.com/workers/static-assets/) -- recommended for SPAs, free static serving
- [Cloudflare Workers Rust Support](https://developers.cloudflare.com/workers/languages/rust/) -- workers-rs crate
- [Workers Cold Start Performance](https://community.cloudflare.com/t/fixed-cloudflare-workers-slow-with-moderate-sized-webassembly-bindings/184668) -- 2.5-3s cold start observed

### Cloudflare Durable Objects
- [Durable Objects Limits](https://developers.cloudflare.com/durable-objects/platform/limits/) -- 30s CPU per request, 32MB WebSocket message limit
- [Durable Objects WebSockets](https://developers.cloudflare.com/durable-objects/best-practices/websockets/) -- Hibernation API

### Cloudflare Pages and Static Assets
- [Pages Limits](https://developers.cloudflare.com/pages/platform/limits/) -- 25MB per file, 20K files free / 100K paid
- [Pages Custom Domains](https://developers.cloudflare.com/pages/configuration/custom-domains/) -- CNAME configuration
- [Pages Headers](https://developers.cloudflare.com/pages/configuration/headers/) -- _headers file, CORS
- [Pages vs Workers 2026](https://www.morphllm.com/comparisons/cloudflare-pages-vs-workers) -- Workers now recommended over Pages

### Cloudflare D1 and KV
- [D1 Limits](https://developers.cloudflare.com/d1/platform/limits/) -- 10GB max, 2MB row, single-threaded
- [KV Eventual Consistency](https://developers.cloudflare.com/kv/) -- ~60s propagation

### Cloudflare DNS/SSL
- [Create Subdomain Records](https://developers.cloudflare.com/dns/manage-dns-records/how-to/create-subdomain/)
- [Universal SSL Limitations](https://developers.cloudflare.com/ssl/edge-certificates/universal-ssl/limitations/) -- first-level subdomains only
- [Custom Domain Requirements](https://www.silvermine.ai/newsletter/2026-03-13-cloudflare-pages-custom-domain-requirements) -- launch checklist

### Leptos WASM
- [Leptos Action::new Send Trait Issue #3664](https://github.com/leptos-rs/leptos/issues/3664) -- Send requirement in WASM
- [Leptos Binary Size Optimization](https://book.leptos.dev/deployment/binary_size.html) -- wasm-opt, LTO, codegen-units=1
- [Deploy Leptos CSR on Cloudflare Pages](https://bytegoblin.io/blog/deploy-leptos-csr-on-cloudflare-pages-with-github-actions.mdx) -- GitHub Actions workflow

### Existing Codebase
- PhysProof Studio `Cargo.toml` -- feature-gated server/client dependencies
- PhysProof Studio `main.rs` -- Axum server architecture (port 8080, tokio, watcher)
- PhysProof Studio `ws.rs` -- WebSocket broadcaster (incompatible with Workers)
- PhysProof Studio `sqlite.rs` -- rusqlite StudioDb (native C bindings)
- PhysProof Dashboard `wrangler.toml` -- existing Worker config (account_id, KV namespace)
- PhysProof Dashboard `index.js` -- existing Worker pattern (HTML + KV reads)
