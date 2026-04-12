# Feature Landscape: Cloudflare Observatory Deployment

**Domain:** Deploying PhysProof Studio as a public-facing proof observatory on Cloudflare
**Researched:** 2026-04-11
**Overall confidence:** HIGH (anchored by existing physproof.thisness.us CF Workers deployment, Cloudflare docs, studio codebase analysis)

## Table Stakes

Features the observatory deployment must have. Missing any = site feels broken or unfinished for public visitors.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| **SPA fallback routing** | WASM SPA uses `leptos_router` for client-side routing; direct URL access or page refresh returns 404 without fallback | Low | `not_found_handling = "single-page-application"` in wrangler.toml `[assets]` section. Cloudflare serves `/index.html` with 200 for unmatched navigation requests |
| **Static data baking** | Observatory needs project data (sorry-db, contagion-db, audit-db, proof-metrics-db, experimental, narratives, graph) without a running Axum server | Medium | Bake JSON into `dist/data/` as static files fetched at client init. Reuse extraction logic from existing `scripts/push-dashboard.sh`. Client replaces `fetch("/api/data")` with `fetch("/data/project-data.json")` |
| **Sorry table with filtering/sorting** | Core observatory data; most-viewed feature on existing physproof.thisness.us dashboard | Low | Already built in Leptos. Needs data source switch from API to baked JSON; all filtering/sorting runs client-side in WASM |
| **2D dependency graph (d3-dag)** | Visual proof architecture is Studio's primary differentiator over LeanBlueprint's static SVGs | Low | JS island already built (~163 KB). Mount unchanged. Needs graph data baked as `dist/data/graph-data.json` |
| **3D force-directed graph (Three.js)** | Exploration view; no other Lean4 project has this publicly accessible | Low | JS island already built (~1.3 MB). Mount unchanged. Lazy-load to avoid blocking initial render |
| **Health grading / integrity scores** | Observatory mode's purpose is showing project health at a glance | Low | Already computed client-side from sorry-db + contagion-db data. Render in Leptos as-is |
| **Proof metrics / burndown charts** | Trend visualization shows project trajectory over time | Low | SVG charts already built. Data from .proof-metrics-db baked into static JSON |
| **Loading states** | WASM binary loads async (2-5MB compressed), then data loads async. Blank screen without indicators | Low | Inline CSS spinner in `index.html` `<body>` appears before WASM initializes. Leptos `Suspense` or signal-driven skeletons for data panels. Two-phase: WASM hydration then data fetch |
| **Asset fingerprinting + cache headers** | WASM binary and JS bundles are large; stale versions break the app | Low | Trunk already fingerprints outputs (`physproof-studio-{hash}_bg.wasm`). Add `_headers` file in dist: fingerprinted assets get `Cache-Control: public, max-age=31536000, immutable`; `index.html` gets `Cache-Control: no-cache` to pick up new hashes |
| **WASM compression** | Uncompressed WASM can be 2-5MB; critical for first-load performance | Low | Cloudflare automatically applies Brotli compression at the edge. Trunk release profile already configured: `opt-level = 'z'`, `lto = true`, `codegen-units = 1` |
| **HTTPS + security headers** | Public site must enforce HTTPS, prevent clickjacking, disable MIME sniffing | Low | Cloudflare provides TLS automatically. Add `_headers` file: `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy: camera=(), microphone=(), geolocation=()`. Copies existing dashboard pattern |
| **DNS routing to phystudio.thisness.us** | Domain must resolve and serve the observatory | Low | CNAME record in thisness.us zone. Same Cloudflare account as existing physproof.thisness.us. Wrangler `routes` config or CF dashboard custom domain binding |
| **Observatory-mode tab filtering** | Editor and Agent tabs must not appear; 4-tab becomes 2-tab (Dashboard, Graph) | Medium | Compile-time feature flag: `#[cfg(not(feature = "observatory"))]` guards Editor/Agent in `TabId::ALL`, Layout, and component imports. `TabId::ALL` becomes `[Dashboard, Graph]` |
| **WebSocket graceful degradation** | Client connects to `ws://` for live updates from Axum. No server in observatory mode; must not show persistent disconnect errors | Medium | `ConnectionStatus` enum needs `StaticMode` variant. Client detects no WS server and shows "Snapshot from [date]" in status bar. Data loads from baked JSON only |
| **Open Graph / social meta tags** | Sharing links on social media must show meaningful preview with project stats | Low | OG meta tags in `index.html`: `og:title`, `og:description`, `og:image`. Reuse dynamic SVG OG image pattern from existing physproof.thisness.us, or bake static PNG |
| **Mobile-responsive layout** | Public visitors may use mobile; IDE panel layout breaks on small screens | Low | Existing dashboard has responsive breakpoints (`flex-col lg:flex-row`). Default sidebar and bottom panel to collapsed on mobile. Two-column layout collapses at `< 1024px` already |
| **Dark theme / observatory aesthetic** | Visual identity already implemented. Must carry through to deployment | Low | Tailwind CSS already configured. No changes needed |
| **Sidebar adaptation** | Sidebar shows "File tree will appear here" placeholder without Editor tab; needs meaningful content | Low | Replace placeholder with: project name, sorry stats summary, health grade badge, last-updated timestamp, links to GitHub repo and existing physproof.thisness.us |

## Differentiators

Features that elevate the observatory beyond a static status page. Not expected, but create a "this is a real research tool" impression.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| **Interactive graph exploration** | Click nodes, see sorry details, navigate dependencies. LeanBlueprint has only static SVGs | Low (already built) | Works as-is in CSR mode. Both 2D and 3D views functional |
| **Client-side search/filter** | Filter sorrys by status, difficulty, file, strategy without page reload. Instant responsiveness | Low (already built) | Runs in WASM. No server round-trip. Already implemented |
| **Deep-link to specific sorry** | Visitors share URLs pointing to specific proof obligations for collaboration and academic citation | Medium | URL query parameter parsing in WASM router, scroll-to-row in SorryTable. High collaboration value |
| **Data snapshot timestamp** | Show when observatory data was last updated, with git commit hash | Low | Bake `last_updated` and `git_hash` into static JSON. Display in status bar. Visitors know data freshness |
| **Automatic data refresh pipeline** | CI/CD pushes new data snapshots without redeploying full WASM binary | Medium | Use existing KV namespace for data. Thin Worker route reads KV for fresh data, falls back to static JSON. Matches `push-dashboard.sh` pattern |
| **Proof narrative browser with KaTeX** | Public visitors read the formalization journey narrative with rendered math | Low (already built) | NarrativeBrowser component exists. Bake narrative data into deployment |
| **Kolmogorov density visualization** | Unique information-density metric not found in any other project | Low (already built) | Component exists. Bake density metrics JSON |
| **Experimental data with DOI/arXiv links** | Shows connection between formal proofs and empirical physics data | Low (already built) | ExperimentalPanel exists. Bake experimental data JSON |
| **Contagion visualization** | Shows sorry "poison" propagation through dependency graph; unique to PhysProof | Low (already built) | ContagionPanel exists. Requires graph data enrichment in baked JSON |
| **Instant load after first visit** | WASM + JSON cached at CDN edge globally. Sub-second repeat loads | Low | Automatic with Cloudflare CDN and fingerprinted asset caching |
| **Embeddable status badge** | SVG badge showing "575 proved / 106 open" for GitHub README | Low | Render dynamic SVG in Worker from KV data. shields.io pattern |

## Anti-Features

Features to explicitly NOT build for v1.1 observatory deployment.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| **Lean4 editor / Monaco** | ~200KB+ bundle for zero functionality (observatory is read-only). Requires LSP server | Exclude Editor tab via compile-time flag. Remove `editor-island.bundle.js` from dist. Add "Open in VS Code" deep links |
| **Agent/Claude integration** | Requires server-side API keys, compute resources. Security risk on public deployment | Remove Agent tab. Show agent activity logs from baked data if desired; no live agent |
| **Live WebSocket updates** | No server to push from. Connection attempts waste resources and show error states | Static data fetch at init. Show "Snapshot from [date]". Redeploy or KV sync for updates |
| **Build triggering / terminal** | `/api/build` requires Lean4 toolchain; impossible on Cloudflare | Remove build button. Remove bottom panel or collapse by default. Show build status from baked data |
| **Project switching / onboarding** | Observatory shows ONE project (PhysProof); no filesystem access on Cloudflare | Hardcode PhysProof as the project. Remove WelcomeScreen project picker |
| **SSR / server rendering** | No SEO benefit for technical observatory (d3/Three.js graphs are inherently client-side). Adds Worker invocation cost | CSR-only. WASM app renders everything client-side. Free static asset serving |
| **Tactic finder / Statement verifier** | Editor-only tools, meaningless without LSP connection | Remove with Editor tab via compile-time flag |
| **Write endpoints / sync API** | Observatory is read-only. Exposing mutation endpoints on public site is a security risk | No write endpoints. If Worker exists, only serve reads |
| **Full Axum server** | Too heavy for static observatory. Requires persistent compute, Docker | Cloudflare Workers (serverless) + static assets. Zero infrastructure |
| **Multi-project support** | Observatory mode serves single baked dataset. Multi-project is Docker-mode feature | Single-project baked JSON |

## Feature Dependencies

```
WASM Send/Sync fix (critical path blocker)
    |
    v
Trunk build produces working dist/
    |
    +---> index.html + physproof-studio-{hash}_bg.wasm
    +---> tailwind-{hash}.css
    +---> js/dist/ bundles (graph-island, graph-3d-island, narrative-island)
    |
    v
bake-studio-data script --> dist/data/project-data.json + graph-data.json
    |
    v
SPA fallback routing --> All client-side navigation works
    |
    v
WASM loads --> Loading states visible during hydration
    |
    v
Static data fetched --> All panels populate
    |
    +---> Sorry table renders (sorry-db JSON)
    +---> Dependency graph renders (graph JSON)
    +---> Health grades calculate (sorry-db + contagion-db)
    +---> Charts render (proof-metrics-db)
    +---> Experimental panel renders (experimental JSON)
    +---> Narrative browser renders (narratives JSON)
    +---> Kolmogorov density renders (density JSON)

Observatory-mode tab filtering --> Layout simplification
    +---> Sidebar adaptation (project info replaces file tree)
    +---> Right panel adaptation (no InfoView, no AgentPanel)
    +---> Bottom panel hidden/collapsed (no build terminal)

WebSocket degradation --> ConnectionStatus shows "Static snapshot"
    v
Data snapshot timestamp --> Visitors know data freshness

DNS routing --> phystudio.thisness.us accessible
    v
_headers + security --> Production-ready public site
```

**Critical path**: WASM Send/Sync fix must happen BEFORE Trunk can produce a working `dist/`. This is the blocking dependency for all downstream work.

## MVP Recommendation

Prioritize (in build order):
1. **Fix WASM Send/Sync compilation** -- without this, nothing renders in browser. Critical path blocker.
2. **Observatory feature flags** -- compile-time exclusion of Editor/Agent tabs, components, and JS islands
3. **Data baking script** -- produce `dist/data/project-data.json` + `graph-data.json` from project DBs. Reuse `push-dashboard.sh` extraction logic
4. **Leptos data source switch** -- change `fetch("/api/data")` to `fetch("/data/project-data.json")`, add loading states, handle WS absence
5. **Wrangler config + DNS** -- deploy `dist/` to phystudio.thisness.us with SPA routing, `_headers`, security headers
6. **Verify all panels render** -- sorry table, graphs, health grades, charts, experimental data, narratives

Defer to fast-follow:
- **3D graph view**: 1.3 MB bundle. Include but lazy-load after initial render
- **Deep-link to specific sorry**: High value but not blocking launch
- **Automatic KV data refresh**: Initial deploy uses manual data baking. Automated sync is fast-follow
- **Embeddable status badge**: Nice-to-have
- **Bottom panel repurpose**: Simply hide/collapse initially

## Data Baking Strategy

The most critical deployment decision: serving project data without the Axum server.

**Recommended: Static JSON baked at build time, with optional KV overlay for updates**

1. **Build time**: Data extraction script (reusing `push-dashboard.sh` logic) outputs to `dist/data/project-data.json` and `dist/data/graph-data.json`. Same JSON shape as Axum API responses.
2. **Client adaptation**: Replace API endpoint URLs. `fetch("/api/data")` becomes `fetch("/data/project-data.json")`. Same deserialization code.
3. **Update path (fast-follow)**: For data updates without redeploying WASM, add thin Worker checking KV first (fresh data via sync script), falling back to static JSON. Matches existing `push-dashboard.sh` KV pattern.
4. **Data size**: Current payload capped at 5MB. Static JSON in dist is fine (CF limit: 25MB per file, 100K files per Worker version on paid plan).

**Why not pure KV**: KV reads are billable Worker invocations. Static asset serving is free. Baking into `dist/` makes common page loads cost nothing.

**Why not pure static only**: Data updates require redeploying entire Worker version. KV overlay lets you update data independently of WASM binary.

## Wrangler Configuration

```toml
name = "physproof-studio"
compatibility_date = "2025-12-01"
workers_dev = false
account_id = "0e9177e2217d7e43ef702b28ef906314"

[assets]
directory = "./dist"
not_found_handling = "single-page-application"
# Optional: binding for KV data overlay
# binding = "ASSETS"
# run_worker_first = ["/api/*"]

# Optional: KV for data updates without WASM redeploy
# [[kv_namespaces]]
# binding = "PHYSSTUDIO"
# id = "<namespace-id>"
```

## _headers File (in dist/)

```
/*.wasm
  Cache-Control: public, max-age=31536000, immutable
  Content-Type: application/wasm

/*.js
  Cache-Control: public, max-age=31536000, immutable

/*.css
  Cache-Control: public, max-age=31536000, immutable

/index.html
  Cache-Control: no-cache
  X-Content-Type-Options: nosniff
  X-Frame-Options: DENY
  Referrer-Policy: strict-origin-when-cross-origin
  Permissions-Policy: camera=(), microphone=(), geolocation=()

/data/*
  Cache-Control: public, max-age=300
  X-Content-Type-Options: nosniff
```

## Complexity Assessment

| Feature Area | Estimated Effort | Reasoning |
|-------------|-----------------|-----------|
| WASM Send/Sync fix | 8-16 hours | Pre-existing Leptos compilation blocker. Uncertain scope. May require Leptos version pin or Send marker workarounds |
| Observatory feature flags | 4-8 hours | Rust `#[cfg(feature)]` to exclude Editor/Agent components, adapt TabId, Layout, Sidebar, bottom panel |
| Static data baking pipeline | 4-8 hours | Python/bash script extracting from .sorry-db, .contagion-db, etc. JSON shape must match client expectations |
| Client data fetch adaptation | 2-4 hours | Replace API URLs, add loading states, handle WebSocket absence gracefully |
| Cloudflare deployment config | 2-4 hours | wrangler.toml, _headers, DNS -- well-understood from existing physproof.thisness.us |
| Build pipeline (Trunk + deploy) | 4-8 hours | Trunk builds WASM + Tailwind, esbuild for JS islands, output to dist/, wrangler deploy |
| Testing and polish | 4-8 hours | Verify all panels render, check mobile, test cache behavior, security headers, load performance |

**Total estimated**: 28-56 hours (excluding WASM Send/Sync fix uncertainty)

## Sources

- [Cloudflare Workers Static Assets docs](https://developers.cloudflare.com/workers/static-assets/) -- HIGH confidence
- [Cloudflare SPA routing config](https://developers.cloudflare.com/workers/static-assets/routing/single-page-application/) -- HIGH confidence
- [Cloudflare Workers _headers docs](https://developers.cloudflare.com/workers/static-assets/headers/) -- HIGH confidence
- [Cloudflare Pages deprecation / migration to Workers](https://developers.cloudflare.com/workers/static-assets/migration-guides/migrate-from-pages/) -- HIGH confidence
- [Cloudflare static asset limits (100K files, 25MB per file)](https://developers.cloudflare.com/changelog/2025-09-02-increased-static-asset-limits/) -- HIGH confidence
- [Cloudflare Workers KV docs](https://developers.cloudflare.com/kv/) -- HIGH confidence
- [Trunk build tool](https://trunkrs.dev/) -- HIGH confidence
- [Leptos CSR deployment guide](https://book.leptos.dev/deployment/csr.html) -- HIGH confidence
- [Deploy Leptos CSR on Cloudflare](https://tpbabparn.medium.com/deploy-leptos-csr-on-cloudflare-pages-with-github-actions-8da6f87da07a) -- MEDIUM confidence
- [LeanBlueprint](https://github.com/PatrickMassot/leanblueprint) -- competitor reference
- Existing codebase: `dashboard/wrangler.toml`, `scripts/push-dashboard.sh`, studio `src/` tree -- HIGH confidence (direct analysis)
