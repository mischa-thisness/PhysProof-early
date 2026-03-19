# Phase 05: Architecture + Performance Foundation - Context

**Gathered:** 2026-03-19
**Status:** Ready for planning

<domain>
## Phase Boundary

Split the monolithic 5400-line Cloudflare Worker into logical modules, set up an esbuild build pipeline, extract all hardcoded colors to CSS custom properties (preparing for Phase 06 theming), and add prefers-reduced-motion support. Zero visual change to the deployed dashboard.

</domain>

<decisions>
## Implementation Decisions

### File split strategy
- Claude's discretion on exact module boundaries (by-concern split: ~7-8 files recommended by research)
- Milestone essays (Fun-100-Done, Crazy-200-Done) move to KV storage, fetched on demand — shrinks bundle
- Claude's discretion on HTML assembly approach (template + esbuild inlining recommended)

### Color extraction
- Claude's discretion on SVG color approach (JS color map vs getComputedStyle — pick for simplicity + theme-switch speed)
- Light theme palette: same accent colors (green, amber, red, etc.) at adjusted brightness for light backgrounds — consistent identity across themes
- All CSS colors converted to var() references
- All JS-generated SVG hex colors extracted to a theme-aware source (CSS or JS map)

### Reduced-motion
- Kill ALL animations when prefers-reduced-motion: reduce is set — everything static, no exceptions
- This includes decorative (rainbow, ants, sparks), functional (proven-glow, node-pulse), and transitions
- Simplest and safest approach

### Build pipeline
- Claude's discretion on build output location (dist/ recommended — clean source/output separation)
- Claude's discretion on dev workflow (esbuild watch + wrangler dev recommended)
- Claude's discretion on esbuild installation (devDependency recommended)
- Deploy script needs only WORKER_FILE path change to point at build output

### Claude's Discretion
- Exact module boundaries and file naming
- HTML template assembly approach
- SVG color extraction technique (JS map vs getComputedStyle)
- Build output directory and dev workflow setup
- esbuild configuration details
- Whether to split CSS into a separate file or keep as JS string

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dashboard source
- `dashboard/src/index.js` — The monolithic source file being split (5400 lines)
- `dashboard/wrangler.toml` — Worker config: main module path, KV namespace binding
- `dashboard/package.json` — Current dependencies (wrangler only)

### Deploy pipeline
- `scripts/deploy-dashboard.sh` — Deploy script that uploads single JS file via Cloudflare API. WORKER_FILE on line 14 is the path to update.

### Research findings
- `.planning/research/STACK.md` — Technology recommendations: esbuild, CSS custom properties, GPU compositing
- `.planning/research/ARCHITECTURE.md` — File split boundaries, esbuild integration, theming patterns
- `.planning/research/PITFALLS.md` — 246+ inline colors, deploy script constraint, animation CPU issues

</canonical_refs>

<code_context>
## Existing Code Insights

### Natural Split Boundaries (from section headers in index.js)
- Lines 1-361: Embedded essays (FUN100_MD, CRAZY200_MD) — move to KV
- Lines 362-834: API route handlers (fetch event, auth, sync, session, analytics, RSS, reports, diagrams)
- Lines 874-1717: SPA HTML template with CSS (~670 lines of styles)
- Lines 1717-1990: Shared constants, helpers, global state, graph data/layout
- Lines 1990-2122: Markdown renderer, target file resolution
- Lines 2122-2644: Header/stats rendering
- Lines 2644-3943: Graph view (~1300 lines)
- Lines 3943-4522: Live view (~600 lines)
- Lines 4522-4891: Router, learn view
- Lines 4891-5034: Data fetching, initialization
- Lines 5034-5351: Analytics modal
- Lines 5351-5401: Privacy policy page

### CSS Custom Properties Already Defined
- `:root` block at line 894 with 10 named vars: --bg, --bg1, --bg2, --border, --text, --text2, --text3, --green, --amber, --red, --blue, --purple, --coral, --pink, --gray, --cyan
- These are the foundation — extend, don't replace

### Animation Declarations (36 total)
- `@keyframes spark-in` (logo spark)
- `@keyframes node-pulse`, `proven-glow`, `node-spin-color` (graph nodes)
- `@keyframes rainbow-flow` (SVG edge animation — CPU spike source)
- `@keyframes rainbow-border`, `rainbow-border-subtle` (modal borders)
- `@keyframes ant1/ant2/ant3`, `cargo1/cargo2/cargo3`, `legs-walk-l/legs-walk-r` (ant swarm)
- Various transition properties on hover/focus states

### Integration Points
- `make deploy` calls `scripts/deploy-dashboard.sh` which reads `WORKER_FILE`
- `wrangler dev` for local development (reads wrangler.toml `main` field)
- KV namespace "PHYSPROOF" for state storage
- `/api/fun100` and `/api/crazy200` endpoints serve essays — must still work after KV migration

</code_context>

<specifics>
## Specific Ideas

No specific requirements — open to standard approaches. User gave broad discretion on implementation details.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 05-architecture-performance-foundation*
*Context gathered: 2026-03-19*
