# Phase 5: Data Pipeline - Context

**Gathered:** 2026-03-27
**Status:** Ready for planning
**Mode:** Auto-generated (autonomous smart discuss)

<domain>
## Phase Boundary

Add server-side API fetching, KV caching, and structured JSON endpoints to the existing Cloudflare Worker dashboard. The Worker already serves the `/data` view — this phase adds the data pipeline behind it: fetching from PDG, NIST/CODATA, and HEPData APIs, caching in Cloudflare KV with tiered TTLs, serving structured JSON via `/api/data/:dataset` endpoints, and falling back to bundled data when APIs are unreachable.

</domain>

<decisions>
## Implementation Decisions

### API Endpoints
- **D-01:** Three new API routes in the Worker: `/api/data/pdg`, `/api/data/codata`, `/api/data/hepdata`. Each returns structured JSON with measurement values, uncertainties, units, and source metadata.
- **D-02:** Response format follows the existing `PHYS_DATASETS` structure from `shell.js` — same field names so the client can consume either bundled or live data seamlessly.

### Caching Strategy
- **D-03:** Use Cloudflare KV with tiered TTLs: PDG data = 30 days, CODATA fundamentals = 90 days, HEPData = 7 days. Physics constants update annually or less frequently.
- **D-04:** Cache key format: `data:{dataset}:{version}` — version allows cache busting when upstream formats change.
- **D-05:** On KV miss: fetch from upstream API, parse, store in KV, return. On KV hit: return cached data directly.

### Fallback Strategy
- **D-06:** Bundled fallback data embedded in the Worker code (the current `PHYS_DATASETS` object). When both upstream API AND KV cache are unavailable, return bundled data with a `source: "bundled"` flag.
- **D-07:** Response includes `meta.source` field: `"live"`, `"cached"`, or `"bundled"` so the client knows data freshness.

### Client Refresh
- **D-08:** Client can POST to `/api/data/:dataset/refresh` to force a fresh fetch (bypasses KV cache). Returns the new data with `source: "live"`.
- **D-09:** Rate limit refresh requests to 1 per dataset per minute to avoid API abuse.

### Claude's Discretion
- Exact PDG API endpoint URLs and query parameters
- NIST/CODATA file parsing strategy (ASCII format)
- Error handling patterns (timeout, malformed response, partial data)
- KV namespace binding name in wrangler.toml
- Whether to add response headers for cache status
- Worker code organization (inline vs separate module)

</decisions>

<canonical_refs>
## Canonical References

### Existing Dashboard
- `dashboard/src/index.js` — Cloudflare Worker entry point, existing API routes
- `dashboard/src/html/shell.js` — Client-side JS, `PHYS_DATASETS` bundled data, `LIVE_DATA_APIS` endpoints

### Research
- `.planning/research/physics-data-apis.md` — Verified API endpoints, response formats, rate limits
- `.planning/research/interactive-science-viz.md` — CDN loading patterns for Cloudflare Workers

### Conventions
- `.planning/codebase/STACK.md` — Cloudflare Worker patterns
- `.planning/codebase/CONVENTIONS.md` — Dashboard coding conventions

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `PHYS_DATASETS` in shell.js — 5 bundled datasets with 40+ measurements (PDG, Bell tests, lattice QCD, Bekenstein, hydrogen). This becomes the fallback data.
- `LIVE_DATA_APIS` in shell.js — 3 API endpoint definitions (HEPData, PDG, INSPIRE) already defined but not yet wired.
- `handleApiRequest()` in index.js — existing API route handler to extend.

### Established Patterns
- Worker serves HTML shell + client-side JS rendering
- API routes return JSON via `Response` constructor
- No npm bundling — all code inline in the Worker

### Integration Points
- New routes register in `handleApiRequest()` in `index.js`
- KV namespace binds in `wrangler.toml` (or Cloudflare API deploy script)
- Client-side refresh buttons wire to `/api/data/:dataset/refresh`

</code_context>

<specifics>
## Specific Ideas

- The data pipeline should be invisible to users — the `/data` page just works faster with live data
- Response format must be backward-compatible with `PHYS_DATASETS` so existing rendering code doesn't break
- The `meta.source` field ("live"/"cached"/"bundled") enables the Live Computation phase (Phase 9) to show data freshness

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 05-data-pipeline*
*Context gathered: 2026-03-27 via autonomous smart discuss*
