# Project Research Summary

**Project:** PhysProof Studio v1.1 -- Observatory Mode on Cloudflare
**Domain:** Static SPA deployment of Rust/Leptos WASM application to Cloudflare edge
**Researched:** 2026-04-11
**Confidence:** HIGH

## Executive Summary

PhysProof Studio v1.1 is a deployment project, not a feature project. The goal is to take the existing v1.0 Studio (Leptos WASM client + Axum server, built for Docker) and deploy it as a read-only public observatory at phystudio.thisness.us on Cloudflare. All four research tracks converge on the same architecture: a pure static SPA with pre-baked JSON data served from Cloudflare Workers Static Assets. No server-side compute, no database, no WebSockets. The Axum server, rusqlite, tokio, notify, and WebSocket code are all fundamentally incompatible with Cloudflare Workers and must be completely bypassed -- not adapted.

The recommended approach is straightforward but has one hard blocker: the Leptos WASM client cannot currently compile for `wasm32-unknown-unknown` due to Send/Sync trait violations in Leptos 0.8 reactive primitives. This is documented in PROJECT.md and confirmed via Leptos GitHub issue #3664. Fixing this is the critical path -- every other task (data baking, build pipeline, deployment config, DNS) depends on producing a working `dist/` directory from `trunk build --release`. The fix involves replacing `Action::new()` with `Action::new_unsync()`, `Resource::new()` with `LocalResource::new()`, and auditing all closures for non-Send captures.

The key risks are: (1) the Send/Sync fix has uncertain scope and could touch many components; (2) the 13.8 MB editor-island bundle must be explicitly excluded or observatory load times will be catastrophic; and (3) DNS/Worker configuration must use distinct names to avoid overwriting the existing physproof.thisness.us dashboard. The good news: the existing dashboard already proves this deployment model works on the same Cloudflare account, and the incremental cost is $0 beyond the already-paid $5/month Workers plan.

## Key Findings

### Recommended Stack

The stack is minimal because this is a static deployment. No new runtime dependencies are introduced -- the project reuses existing build tooling (Trunk, esbuild, Tailwind CSS 4.1) and deployment infrastructure (Cloudflare Workers, Wrangler CLI). The only new artifact is a Python data-baking script that extracts project state from .sorry-db, .contagion-db, .audit-db, .proof-metrics-db, and other DB files into static JSON.

**Core technologies:**
- **Cloudflare Workers Static Assets**: Serves WASM, JS, CSS, and JSON from CDN edge with zero Worker invocations for static files. SPA routing via `not_found_handling = "single-page-application"`.
- **Trunk (latest)**: Compiles Leptos WASM in CSR mode, produces `dist/` directory with fingerprinted assets. Already configured in Trunk.toml with `opt-level = 'z'`, LTO, and `codegen-units = 1`.
- **Wrangler CLI 4.x**: Deploys Worker + static assets. Single command: `npx wrangler deploy`.
- **Python 3.10+ data baking script**: Extracts all project DB data into `baked-data.json` and `graph-data.json`. Reuses logic from existing `push-dashboard.sh`.
- **Leptos 0.8 (CSR mode)**: Existing reactive UI framework, unchanged. Needs Send/Sync fixes for WASM target.

**Critical version requirement:** `wasm-bindgen-cli` must exactly match the `wasm-bindgen` crate version in `Cargo.lock`. Even patch mismatches cause cryptic import errors.

### Expected Features

**Must have (table stakes):**
- SPA fallback routing (direct URL access, page refresh)
- Static data baking from all project DBs
- Sorry table with client-side filtering/sorting
- 2D dependency graph (d3-dag island, 163 KB)
- 3D force-directed graph (Three.js island, 1.3 MB, lazy-loaded)
- Health grading and integrity scores
- Proof metrics burndown charts
- Loading states (two-phase: WASM hydration, then data fetch)
- Asset fingerprinting with cache headers
- HTTPS with security headers
- Observatory-mode tab filtering (exclude Editor and Agent tabs)
- WebSocket graceful degradation (show "Snapshot from [date]" instead of connection errors)
- Mobile-responsive layout
- DNS routing to phystudio.thisness.us

**Should have (differentiators):**
- Interactive graph exploration (click nodes, see details) -- already built
- Deep-link to specific sorry (URL query parameters)
- Data snapshot timestamp with git commit hash
- Proof narrative browser with KaTeX rendering -- already built
- Kolmogorov density visualization -- already built
- Contagion visualization -- already built
- Embeddable status badge (SVG for GitHub README)

**Defer (v2+):**
- Lean4 editor / Monaco (13.8 MB bundle, no LSP server on Cloudflare)
- Agent/Claude integration (requires server-side API keys)
- Live WebSocket updates (requires Durable Objects, adds cost and complexity)
- Build triggering / terminal (requires Lean4 toolchain)
- Automatic KV data refresh pipeline
- Multi-project support

### Architecture Approach

Pure static CSR SPA with pre-baked JSON data. The architecture has exactly 5 components: (1) a build pipeline that bakes DB files into JSON and compiles WASM; (2) the Leptos WASM client running in the browser, modified to fetch from bundled JSON instead of API endpoints; (3) unchanged JS islands for graph rendering; (4) a thin Worker shim (~20 lines) for SPA routing; (5) Cloudflare Workers Static Assets serving everything from CDN. No server-side compute exists at runtime.

**Major components:**
1. **Build pipeline** -- Bakes project data to JSON, compiles Leptos WASM via Trunk, bundles JS islands via esbuild (excluding editor-island and agent-island), produces `dist/`
2. **Leptos WASM client** -- Renders observatory UI; data source switched from `/api/data` to `/data/baked-data.json`; WebSocket code disabled; Editor/Agent tabs excluded via `#[cfg(feature)]` flags
3. **Worker + Static Assets** -- Minimal JS Worker serves `index.html` for all non-asset paths; static assets (WASM, JS, CSS, JSON) served directly from CDN at zero cost
4. **DNS** -- CNAME for `phystudio.thisness.us` pointing to the `physproof-studio` Worker, distinct from existing `physproof-dash` Worker

### Critical Pitfalls

1. **WASM Send/Sync compilation failure** -- The single blocker preventing any progress. Fix by replacing `Action::new()` with `Action::new_unsync()` and `Resource::new()` with `LocalResource::new()`. Audit all closures for non-Send captures. Must be resolved before any other work.
2. **Axum server is fundamentally incompatible with Workers** -- rusqlite, tokio, notify, filesystem access all impossible. Do not attempt to port. Use static data + baked JSON. If you find yourself writing `#[cfg(target_arch = "wasm32")]` in server code, stop.
3. **Editor island bundle leak (13.8 MB)** -- Observatory build must explicitly exclude `editor-island.bundle.js`. Create observatory-specific esbuild config or index.html. Target: initial load under 1 MB gzipped.
4. **Worker name collision** -- Using `name = "physproof-dash"` instead of `name = "physproof-studio"` in wrangler.toml will overwrite the existing dashboard. Verify before first deploy.
5. **SPA routing 404s on direct URL access** -- Must configure `not_found_handling = "single-page-application"` in wrangler.toml. Without this, bookmarks and shared links all return 404.

## Implications for Roadmap

Based on research, the project decomposes into 4 sequential phases plus a fast-follow. The ordering is dictated by a strict dependency chain: nothing works until WASM compiles, nothing deploys until the build pipeline works, and the site is not public until DNS is configured.

### Phase 1: Fix WASM Send/Sync Compilation
**Rationale:** This is the hard blocker on the critical path. Every other phase depends on `trunk build --release` producing a working `dist/` directory. Zero parallel work is possible until this is resolved.
**Delivers:** A Leptos WASM binary that compiles for `wasm32-unknown-unknown` and renders in a browser.
**Addresses:** Table-stakes prerequisite for all features.
**Avoids:** Pitfall 1 (Send/Sync), Pitfall 4 (rusqlite leaking into client build).
**Estimated effort:** 8-16 hours (uncertain scope -- may touch many components).

### Phase 2: Observatory Mode Adaptation
**Rationale:** With WASM compiling, adapt the client for read-only observatory mode. This is the feature work -- stripping server-dependent features and switching data sources.
**Delivers:** Leptos client that loads data from static JSON, excludes Editor/Agent tabs, handles WebSocket absence gracefully, shows loading states.
**Addresses:** Observatory tab filtering, WebSocket degradation, sidebar adaptation, loading states, data source switch.
**Avoids:** Pitfall 3 (editor bundle leak), Pitfall 5 (file watcher dependency), Pitfall 6 (WebSocket/Durable Objects).
**Estimated effort:** 8-16 hours.

### Phase 3: Build Pipeline and Data Baking
**Rationale:** With the client adapted, create the end-to-end build pipeline: data baking script, observatory esbuild config, Trunk build, and asset assembly into `dist/`.
**Delivers:** A complete `dist/` directory with WASM, JS islands (excluding editor), CSS, baked JSON data, `_headers` file, and `index.html` with correct script tags.
**Addresses:** Static data baking, asset fingerprinting, cache headers, security headers, WASM compression, bundle size optimization.
**Avoids:** Pitfall 9 (Worker bundle size confusion), Pitfall 10 (WASM Content-Type), Pitfall 12 (wasm-bindgen mismatch), Pitfall 13 (inline data bloat), Pitfall 16 (build timeout), Pitfall 17 (JS island race condition).
**Estimated effort:** 8-16 hours.

### Phase 4: Cloudflare Deployment and DNS
**Rationale:** With `dist/` ready, deploy to Cloudflare and configure DNS. This is the final step because it depends on everything above.
**Delivers:** Public observatory live at phystudio.thisness.us with SPA routing, CDN caching, HTTPS, and security headers.
**Addresses:** DNS routing, SPA fallback, HTTPS, Open Graph meta tags, mobile responsiveness verification.
**Avoids:** Pitfall 7 (SPA 404s), Pitfall 8 (DNS ordering), Pitfall 11 (CORS), Pitfall 15 (Worker name collision).
**Estimated effort:** 4-8 hours.

### Phase 5 (Fast-Follow): Polish and Data Refresh
**Rationale:** After launch, add refinements that do not block the initial deployment.
**Delivers:** Deep-link to specific sorry, automatic KV data refresh, embeddable status badge, 3D graph lazy-loading optimization.
**Addresses:** Differentiator features, data freshness automation.
**Estimated effort:** 8-16 hours.

### Phase Ordering Rationale

- **Strict sequential dependency chain:** Phases 1 through 4 cannot be parallelized. Phase 1 output (compiled WASM) is input to Phase 2. Phase 2 output (adapted client) is input to Phase 3. Phase 3 output (`dist/` directory) is input to Phase 4.
- **Risk-first ordering:** Phase 1 carries the most uncertainty (Send/Sync scope is unknown). Tackling it first surfaces the hardest problem earliest.
- **Incremental verification:** Each phase produces a testable artifact. Phase 1: WASM loads in browser. Phase 2: observatory UI renders with mock data. Phase 3: full data renders from baked JSON. Phase 4: public URL works.
- **Phase 5 is decoupled:** All fast-follow features are independent of each other and of the core deployment.

### Research Flags

Phases likely needing deeper research during planning:
- **Phase 1 (WASM Send/Sync):** The scope is uncertain. The Leptos 0.8 Send/Sync issue may affect 5 components or 50. Need to compile first, assess the error list, then plan fixes. Consider checking if Leptos 0.9 or a newer 0.8.x patch resolves this upstream.
- **Phase 2 (Observatory Mode):** Moderate uncertainty around Cargo feature flag interaction. The `observatory` feature must correctly exclude Editor/Agent while preserving all graph, sorry table, and metrics components.

Phases with standard patterns (skip research-phase):
- **Phase 3 (Build Pipeline):** Well-documented patterns. Trunk build, esbuild config, Python scripting, `_headers` file -- all have clear precedent in the existing codebase and Cloudflare docs.
- **Phase 4 (Deployment):** Fully standard. The existing physproof.thisness.us dashboard proves the pattern. Copy, adapt, deploy.

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | Minimal stack; all tools already in use or officially documented by Cloudflare/Leptos |
| Features | HIGH | Most features already built in v1.0; this is deployment adaptation, not new development |
| Architecture | HIGH | Pattern proven by existing physproof.thisness.us dashboard; three independent sources confirm static SPA is correct |
| Pitfalls | HIGH | Critical pitfalls verified against official docs, crate dependency analysis, and PROJECT.md known issues |

**Overall confidence:** HIGH

### Gaps to Address

- **Send/Sync fix scope:** Cannot be determined without attempting compilation. Plan for 8-16 hours but could exceed this if the issue is deeply entangled with component architecture. Mitigation: compile first, count errors, estimate from there.
- **Leptos 0.8.x upstream fixes:** Check if a newer 0.8.x release has addressed Send/Sync issues. The Leptos team is actively working on this per issue #3664.
- **Observatory feature flag completeness:** The existing `client`/`server` feature split may not cleanly map to `observatory`/`full` modes. The Editor and Agent components may have dependencies that are not fully feature-gated. Validate during Phase 2.
- **baked-data.json schema:** The JSON structure must exactly match what the Leptos client expects. The Axum API response types define the schema. Need to verify the Python baking script produces identical structure.
- **Three.js 3D graph lazy loading:** Currently unknown whether the graph-3d-island can be loaded lazily without modification. May need a Leptos `create_effect` wrapper. Low risk but unverified.

## Sources

### Primary (HIGH confidence)
- [Cloudflare Workers Static Assets](https://developers.cloudflare.com/workers/static-assets/) -- SPA routing, static asset config, limits
- [Cloudflare Workers Limits](https://developers.cloudflare.com/workers/platform/limits/) -- bundle size, memory, CPU time
- [Leptos CSR Deployment Guide](https://book.leptos.dev/deployment/csr.html) -- Trunk build, dist/ output
- [Leptos Issue #3664](https://github.com/leptos-rs/leptos/issues/3664) -- Send/Sync WASM fix (Action::new_unsync)
- [Wrangler Configuration Reference](https://developers.cloudflare.com/workers/wrangler/configuration/) -- wrangler.toml format
- Existing codebase: `dashboard/wrangler.toml`, `scripts/push-dashboard.sh`, studio `Cargo.toml` feature flags

### Secondary (MEDIUM confidence)
- [Leptos Binary Size Optimization](https://book.leptos.dev/deployment/binary_size.html) -- wasm-opt, regex avoidance
- [axum-cloudflare-adapter](https://github.com/logankeenan/axum-cloudflare-adapter) -- confirmed insufficient for full Axum port
- [Workers Cold Start Performance](https://community.cloudflare.com/t/fixed-cloudflare-workers-slow-with-moderate-sized-webassembly-bindings/184668) -- 2.5-3s observed (post-v1.1 concern)

### Tertiary (LOW confidence)
- [Deploy Leptos CSR on Cloudflare Pages](https://tpbabparn.medium.com/deploy-leptos-csr-on-cloudflare-pages-with-github-actions-8da6f87da07a) -- GitHub Actions workflow (community guide, may be outdated given Pages-to-Workers migration)

---
*Research completed: 2026-04-11*
*Ready for roadmap: yes*
