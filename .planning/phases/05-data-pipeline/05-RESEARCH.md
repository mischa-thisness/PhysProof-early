# Phase 5: Data Pipeline - Research

**Researched:** 2026-03-27
**Domain:** Cloudflare Worker server-side data fetching, KV caching, external physics API integration
**Confidence:** HIGH

## Summary

Phase 5 adds a server-side data pipeline to the existing PhysProof Cloudflare Worker dashboard. The Worker already serves HTML, API routes, and uses KV storage extensively (binding name `PHYSPROOF`, namespace ID `3997ceb3dec04d4b87bfbaaa20262a23`). The pipeline fetches live physics data from three external sources -- PDG REST API (particle masses), NIST/CODATA ASCII file (fundamental constants), and HEPData (experimental measurements) -- caches parsed results in the existing KV namespace with tiered TTLs, and serves structured JSON through new `/api/data/:dataset` endpoints.

The existing codebase is well-structured for extension: `dashboard/src/api/routes.js` handles all API routing via a single `handleApiRequest()` function, the esbuild bundler (`esbuild.config.mjs`) produces a single ES module, and deployment uses the Cloudflare API via 1Password (NOT wrangler deploy). The client already has `PHYS_DATASETS` (5 bundled datasets, 40+ measurements) and a placeholder `refreshFromAPI()` function that only does HEAD requests -- the pipeline replaces this with real server-proxied data fetching.

**Primary recommendation:** Reuse the existing `PHYSPROOF` KV namespace with `data:` key prefixes for cached API responses. Add a new `dashboard/src/api/data.js` module for data route handlers. Keep all three data sources (PDG, CODATA, HEPData) as separate handler functions. Use the existing `PHYS_DATASETS` object as bundled fallback verbatim.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Three new API routes in the Worker: `/api/data/pdg`, `/api/data/codata`, `/api/data/hepdata`. Each returns structured JSON with measurement values, uncertainties, units, and source metadata.
- **D-02:** Response format follows the existing `PHYS_DATASETS` structure from `shell.js` -- same field names so the client can consume either bundled or live data seamlessly.
- **D-03:** Use Cloudflare KV with tiered TTLs: PDG data = 30 days, CODATA fundamentals = 90 days, HEPData = 7 days. Physics constants update annually or less frequently.
- **D-04:** Cache key format: `data:{dataset}:{version}` -- version allows cache busting when upstream formats change.
- **D-05:** On KV miss: fetch from upstream API, parse, store in KV, return. On KV hit: return cached data directly.
- **D-06:** Bundled fallback data embedded in the Worker code (the current `PHYS_DATASETS` object). When both upstream API AND KV cache are unavailable, return bundled data with a `source: "bundled"` flag.
- **D-07:** Response includes `meta.source` field: `"live"`, `"cached"`, or `"bundled"` so the client knows data freshness.
- **D-08:** Client can POST to `/api/data/:dataset/refresh` to force a fresh fetch (bypasses KV cache). Returns the new data with `source: "live"`.
- **D-09:** Rate limit refresh requests to 1 per dataset per minute to avoid API abuse.

### Claude's Discretion
- Exact PDG API endpoint URLs and query parameters
- NIST/CODATA file parsing strategy (ASCII format)
- Error handling patterns (timeout, malformed response, partial data)
- KV namespace binding name in wrangler.toml
- Whether to add response headers for cache status
- Worker code organization (inline vs separate module)

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| DATA-01 | Server-side fetching from PDG API for particle masses and coupling constants | PDG REST API at `pdgapi.lbl.gov`, verified endpoints `/summaries/{PDGID}`, JSON response format documented, PDGIDs for all required particles identified |
| DATA-02 | Server-side fetching from NIST/CODATA for fundamental constants | NIST allascii.txt at `physics.nist.gov`, fixed-width ASCII format with space-grouped digits, parsing strategy documented |
| DATA-03 | KV caching with tiered TTLs (30d PDG, 90d CODATA, 7d HEPData) | KV `put()` with `expirationTtl` (minimum 60 seconds) and `metadata` (max 1024 bytes JSON) verified. Existing `PHYSPROOF` namespace reusable |
| DATA-04 | Client-triggered refresh for specific datasets with loading states | POST route handler pattern, rate limiting via KV timestamp, `refreshFromAPI()` client function exists as scaffold |
| DATA-05 | Fallback to bundled data when APIs are unavailable | `PHYS_DATASETS` object in shell.js serves as bundled fallback (5 datasets, 40+ entries). Move to shared module |
| DATA-06 | `/api/data/:dataset` endpoint returning structured JSON for each dataset | Extends `handleApiRequest()` in `routes.js`. Pattern: path prefix matching + delegation to data handler module |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Cloudflare Workers KV | (platform) | Caching layer with TTL | Already bound as `PHYSPROOF`. Supports `expirationTtl`, `metadata`, `getWithMetadata()` |
| esbuild | 0.25.12 | Bundle Worker from modules | Already configured in `esbuild.config.mjs` |
| Wrangler | 4.72.0 | Local dev server (`wrangler dev`) | Already installed. NOT used for deploy (Cloudflare API via 1Password instead) |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| Web Fetch API | (platform) | Fetch external APIs from Worker | Built into Workers runtime. For PDG API, NIST file, HEPData API |
| AbortController | (platform) | Timeout external fetches | Built into Workers runtime. Use for 10s timeout on upstream calls |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Reuse `PHYSPROOF` KV | New KV namespace `PHYSICS_DATA` | Would require updating `deploy-dashboard.sh` metadata bindings AND `wrangler.toml`. Not worth the complexity -- key prefixes achieve isolation |
| In-worker parsing of NIST ASCII | Pre-processed JSON file | Would require a build step. ASCII parsing is simple enough to do at runtime |
| PDG SQLite bulk import | Individual REST API calls | SQLite requires D1 binding or external storage. REST API is simpler for the ~10 constants we need |

**Installation:**
No new dependencies needed. Everything uses the existing Cloudflare Workers platform APIs.

## Architecture Patterns

### Recommended Project Structure
```
dashboard/src/
├── api/
│   ├── routes.js          # Existing — add delegation to data.js
│   ├── cors.js            # Existing — unchanged
│   └── data.js            # NEW — all data pipeline handlers
├── lib/
│   ├── constants.js       # Existing
│   └── bundled-data.js    # NEW — PHYS_DATASETS extracted from shell.js
├── html/
│   └── shell.js           # Modify — update refreshFromAPI(), remove PHYS_DATASETS (import from bundled-data.js)
└── index.js               # Existing — unchanged
```

### Pattern 1: Data Route Handler Module
**What:** Separate `data.js` module for all `/api/data/*` route handling
**When to use:** For any new route family that has its own logic domain
**Example:**
```javascript
// dashboard/src/api/data.js
import { corsHeaders } from './cors.js';
import { BUNDLED_DATA } from '../lib/bundled-data.js';

const TTLS = {
  pdg: 30 * 86400,      // 30 days
  codata: 90 * 86400,   // 90 days
  hepdata: 7 * 86400,   // 7 days
};

const DATA_VERSION = 'v1';

export async function handleDataRequest(request, env, path, url) {
  // Extract dataset name from path
  const match = path.match(/^\/api\/data\/(\w+)(\/refresh)?$/);
  if (!match) return null; // not a data route

  const dataset = match[1];
  const isRefresh = match[2] === '/refresh';

  if (isRefresh && request.method !== 'POST') {
    return new Response('Method not allowed', { status: 405 });
  }

  // ... handler logic
}
```

### Pattern 2: Cache-Through with Fallback
**What:** Three-tier data resolution: KV cache -> upstream API -> bundled fallback
**When to use:** For every data endpoint
**Example:**
```javascript
async function resolveData(env, dataset, forceRefresh) {
  const cacheKey = `data:${dataset}:${DATA_VERSION}`;

  // Tier 1: KV cache (skip if refresh requested)
  if (!forceRefresh) {
    const { value, metadata } = await env.PHYSPROOF.getWithMetadata(cacheKey, 'json');
    if (value) {
      return {
        data: value,
        meta: {
          source: 'cached',
          cached_at: metadata?.cached_at || null,
          ttl: TTLS[dataset],
        }
      };
    }
  }

  // Tier 2: Upstream API
  try {
    const fetcher = FETCHERS[dataset];
    if (!fetcher) throw new Error(`Unknown dataset: ${dataset}`);
    const data = await fetcher();

    // Store in KV
    await env.PHYSPROOF.put(cacheKey, JSON.stringify(data), {
      expirationTtl: TTLS[dataset],
      metadata: {
        cached_at: new Date().toISOString(),
        dataset,
        version: DATA_VERSION,
      }
    });

    return {
      data,
      meta: { source: 'live', cached_at: new Date().toISOString() }
    };
  } catch (err) {
    // Tier 3: Bundled fallback
    const bundled = BUNDLED_DATA[dataset];
    if (bundled) {
      return {
        data: bundled,
        meta: { source: 'bundled', error: err.message }
      };
    }
    throw err;
  }
}
```

### Pattern 3: Rate Limiting via KV Timestamps
**What:** Store last-refresh timestamp per dataset in KV, reject requests within cooldown
**When to use:** For POST `/api/data/:dataset/refresh` endpoints
**Example:**
```javascript
async function checkRateLimit(env, dataset) {
  const key = `data-refresh-ts:${dataset}`;
  const lastRefresh = await env.PHYSPROOF.get(key);
  if (lastRefresh) {
    const elapsed = Date.now() - new Date(lastRefresh).getTime();
    if (elapsed < 60_000) { // 1 minute cooldown
      return { limited: true, retryAfter: Math.ceil((60_000 - elapsed) / 1000) };
    }
  }
  return { limited: false };
}

async function recordRefresh(env, dataset) {
  await env.PHYSPROOF.put(`data-refresh-ts:${dataset}`, new Date().toISOString(), {
    expirationTtl: 120, // auto-expire after 2 minutes
  });
}
```

### Pattern 4: NIST ASCII File Parsing
**What:** Fetch the entire NIST allascii.txt file, parse fixed-width columns, normalize values
**When to use:** For CODATA fundamental constants
**Example:**
```javascript
async function fetchCODATA() {
  const resp = await fetch('https://physics.nist.gov/cuu/Constants/Table/allascii.txt', {
    signal: AbortSignal.timeout(10_000),
  });
  if (!resp.ok) throw new Error(`NIST returned ${resp.status}`);
  const text = await resp.text();

  const entries = [];
  const lines = text.split('\n');

  for (const line of lines) {
    // Skip header lines (start with spaces or dashes)
    if (!line.trim() || line.startsWith('---') || line.startsWith('  ')) continue;
    if (line.includes('Quantity')) continue; // column header

    // Fixed-width columns: quantity (~60 chars), value (~25 chars), uncertainty (~25 chars), unit (rest)
    const quantity = line.substring(0, 60).trim();
    const valueStr = line.substring(60, 85).trim();
    const uncertStr = line.substring(85, 110).trim();
    const unit = line.substring(110).trim();

    if (!quantity || !valueStr) continue;

    // Strip internal spaces from numbers: "7.297 352 5643 e-3" -> "7.2973525643e-3"
    const value = parseFloat(valueStr.replace(/\s/g, ''));
    const uncertainty = uncertStr === '(exact)' ? 0 : parseFloat(uncertStr.replace(/\s/g, ''));

    if (!isNaN(value)) {
      entries.push({
        name: quantity,
        value,
        uncertainty: isNaN(uncertainty) ? null : uncertainty,
        unit: unit || '',
        exact: uncertStr === '(exact)',
      });
    }
  }

  return entries;
}
```

### Anti-Patterns to Avoid
- **Direct client-side API calls to PDG/NIST:** Browser CORS restrictions block these. The Worker MUST proxy all external API calls.
- **Storing raw upstream responses in KV:** Always parse and normalize before caching. The client expects `PHYS_DATASETS`-compatible format.
- **Creating a new KV namespace:** The existing `PHYSPROOF` namespace already works with key prefixes. Adding a new namespace requires updating both `wrangler.toml` AND `deploy-dashboard.sh` metadata bindings.
- **Parallel upstream API calls without rate limiting:** PDG API allows <2 req/s. Always serialize PDG requests and add delays if batching.
- **Using `import Mathlib`-style nuclear imports in JS:** The esbuild bundler tree-shakes unused exports, but keep imports explicit for readability.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Fetch timeout | Manual setTimeout + abort | `AbortSignal.timeout(ms)` | Built into Workers runtime, cleaner than manual AbortController |
| JSON response construction | Manual `new Response(JSON.stringify(...))` | `Response.json(data, { headers })` | Already used throughout `routes.js`, consistent |
| KV TTL management | Manual expiration tracking | `expirationTtl` option on `put()` | Built into KV, auto-expires, no cleanup needed |
| Rate limiting | In-memory counter (resets per isolate) | KV-based timestamp check | Workers are stateless -- in-memory counters reset unpredictably |
| CORS headers | Build custom header objects | Import from existing `cors.js` | Already defined and used everywhere |
| Auth checking | Custom header parsing | Import `checkAuth` from existing `cors.js` | Already handles SYNC_KEY validation |

**Key insight:** The Worker codebase has well-established patterns for routing, auth, CORS, and JSON responses. Phase 5 extends these patterns -- it does NOT introduce new architectural concepts.

## Common Pitfalls

### Pitfall 1: CORS Blocks on Client-Side API Calls
**What goes wrong:** The current `refreshFromAPI()` in shell.js attempts direct `fetch()` calls to `pdg.lbl.gov` and `hepdata.net` from the browser. These fail due to CORS -- neither API sets `Access-Control-Allow-Origin` headers.
**Why it happens:** The existing code uses `mode: 'no-cors'` HEAD requests as a workaround, which returns opaque responses with no usable data.
**How to avoid:** All external API calls MUST go through the Worker. The client calls `/api/data/pdg`, the Worker calls `pdgapi.lbl.gov`, parses the response, and returns it.
**Warning signs:** `fetch()` calls to external domains in client-side code; `mode: 'no-cors'` usage.

### Pitfall 2: PDG API Rate Limiting
**What goes wrong:** PDG allows <2 requests per second. Exceeding this triggers a 5-minute IP block. Repeat offenders get permanently blocked.
**Why it happens:** If the Worker fetches multiple PDGIDs in parallel (e.g., all 10 particle masses at once), it easily exceeds the rate limit.
**How to avoid:** Serialize PDG API calls with 600ms delays between them. Better: fetch all needed PDGIDs in a single batch (the Worker makes one pass, caches the result for 30 days). The rate limit is per-IP -- all Worker instances share the Cloudflare egress IP, so even low per-request rates can compound.
**Warning signs:** HTTP 429 responses from PDG API; intermittent failures every 5 minutes.

### Pitfall 3: NIST File Format Quirks
**What goes wrong:** Parsing the NIST allascii.txt fails on certain lines because the fixed-width columns are not perfectly regular.
**Why it happens:** Some quantity names exceed 60 characters, pushing value and uncertainty columns right. Some values have unusual formats (e.g., `1 e-10` with extra space). The file has several blank lines and non-data lines.
**How to avoid:** Use generous column parsing with fallback regex. Skip lines that don't parse cleanly. Validate that at least the core constants (alpha, hbar, c, G, electron mass, proton mass) are present after parsing. If any are missing, fall back to bundled data.
**Warning signs:** Parsed constant count drops below expected minimum; key constants have `NaN` values.

### Pitfall 4: KV Metadata Size Limit
**What goes wrong:** KV metadata is limited to 1024 bytes serialized JSON. Attempting to store too much metadata causes a write failure.
**Why it happens:** Metadata is per key-value pair, not a general storage bucket. Including full provenance data (all source URLs, timestamps, descriptions) can exceed the limit.
**How to avoid:** Keep metadata minimal: `cached_at`, `dataset`, `version`, `source_url`. Put detailed provenance in the value itself.
**Warning signs:** KV `put()` throws without clear error message.

### Pitfall 5: Worker CPU Time Limit
**What goes wrong:** Parsing large responses (the NIST file is ~50KB, HEPData responses can be larger) within the Worker's CPU time budget.
**Why it happens:** Workers have a 10ms CPU time limit on the free plan, 30ms on paid. Network wait time does NOT count, but parsing does.
**How to avoid:** Parse only what's needed. For NIST, filter to the ~20 constants PhysProof uses, don't parse all 350+. For HEPData, limit search results. The PhysProof Worker is on a paid plan (it has a custom domain), so the 30ms limit applies.
**Warning signs:** `Error: CPU time limit exceeded` in Worker logs.

### Pitfall 6: Deploy Script KV Bindings
**What goes wrong:** Adding a new KV namespace binding requires updating the `METADATA` variable in `deploy-dashboard.sh`, not just `wrangler.toml`.
**Why it happens:** The project uses Cloudflare API deployment (via 1Password), not `wrangler deploy`. The wrangler.toml KV bindings only apply to `wrangler dev` (local development). Production bindings are set in the deploy script's `-F "metadata=..."` payload.
**How to avoid:** Reuse the existing `PHYSPROOF` namespace. Use key prefixes (`data:pdg:v1`, `data:codata:v1`, `data:hepdata:v1`) for isolation. No infrastructure changes needed.
**Warning signs:** New KV namespace works locally with `wrangler dev` but returns `undefined` in production.

### Pitfall 7: Response Format Mismatch
**What goes wrong:** The client rendering code (`renderDatasetSection`, `renderDataView`) expects the exact `PHYS_DATASETS` structure. If the API returns data in a different shape, the rendering silently produces blank or malformed HTML.
**Why it happens:** The live API data format differs from the bundled format. PDG API returns `{ pdg_values: [{ value, error_positive, error_negative, unit }] }` but the client expects `{ entries: [{ name, symbol, value, uncertainty, unit, physproofRef, status, note }] }`.
**How to avoid:** The Worker MUST transform API responses into `PHYS_DATASETS`-compatible format before returning. The transformation is part of the data pipeline, not a client concern.
**Warning signs:** Data view renders with missing values, `undefined` in measurement cards, empty dataset sections.

## Code Examples

### PDG API Fetch and Transform
```javascript
// Source: PDG REST API docs (pdgapi.lbl.gov/doc/restapi.html)
// Verified live: 2026-03-26

const PDG_IDS = {
  'fine_structure_constant': { pdgid: null, source: 'codata' }, // Not in PDG REST
  'strong_coupling': { pdgid: 'S016ASZ', source: 'pdg' },
  'w_boson_mass':    { pdgid: 'S043M', source: 'pdg' },
  'z_boson_mass':    { pdgid: 'S044M', source: 'pdg' },
  'top_quark_mass':  { pdgid: 'Q007M', source: 'pdg' },
  'higgs_mass':      { pdgid: 'S126M', source: 'pdg' },
  'proton_mass':     { pdgid: 'S016M', source: 'pdg' },
};

async function fetchPDGSummary(pdgid) {
  const resp = await fetch(`https://pdgapi.lbl.gov/summaries/${pdgid}`, {
    signal: AbortSignal.timeout(10_000),
    headers: { 'Accept': 'application/json' },
  });
  if (!resp.ok) throw new Error(`PDG API ${resp.status} for ${pdgid}`);
  const data = await resp.json();

  // Response shape:
  // { pdgid, description, edition, pdg_values: [{ value, error_positive, error_negative, unit, value_text, type }] }
  const val = data.pdg_values?.[0];
  if (!val) throw new Error(`No values for ${pdgid}`);

  return {
    value: val.value,
    uncertainty: Math.max(Math.abs(val.error_positive), Math.abs(val.error_negative)),
    unit: val.unit || '',
    value_text: val.value_text || '',
    edition: data.edition,
    type: val.type, // "OUR AVERAGE", "OUR FIT", "OUR EVALUATION"
  };
}
```

### Existing PHYS_DATASETS Entry Format (shell.js lines 4792-4802)
```javascript
// This is the FORMAT the API responses must match
{
  name: 'Higgs boson mass',
  symbol: 'm_H',
  value: 125.20,
  uncertainty: 0.11,
  unit: 'GeV/c\u00b2',
  physproofRef: 'PhysProof.Physics.QFT.Axioms.WightmanAxioms',
  status: 'planned',
  note: 'Discovered 2012 at LHC. Completes the Standard Model particle content.'
}
```

### Existing Route Handler Pattern (routes.js)
```javascript
// Source: dashboard/src/api/routes.js — existing pattern for all API routes
export async function handleApiRequest(request, env, path, url) {
  // Pattern: if-chain on path, return Response.json() or new Response()
  if (path === "/api/state") {
    // ... fetch from KV, compose response
    return Response.json({ ... }, { headers: apiHeaders });
  }

  // Data routes should follow same pattern:
  if (path.startsWith("/api/data/")) {
    return handleDataRequest(request, env, path, url);
  }

  return new Response("Not found", { status: 404, headers: apiHeaders });
}
```

### KV Write with TTL and Metadata (verified)
```javascript
// Source: Cloudflare KV API docs (developers.cloudflare.com/kv/api/write-key-value-pairs/)
await env.PHYSPROOF.put(
  'data:pdg:v1',
  JSON.stringify(pdgData),
  {
    expirationTtl: 30 * 86400,  // 30 days in seconds (minimum is 60)
    metadata: {
      cached_at: new Date().toISOString(),
      dataset: 'pdg',
      version: 'v1',
      edition: '2025',
    }
  }
);

// Read with metadata
const { value, metadata } = await env.PHYSPROOF.getWithMetadata('data:pdg:v1', 'json');
// value = parsed JSON data
// metadata = { cached_at, dataset, version, edition }
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `mode: 'no-cors'` HEAD checks | Server-proxied fetch via Worker | This phase | Enables actual data retrieval instead of reachability checks |
| Client-side bundled data only | Three-tier: live > cached > bundled | This phase | Data freshness with graceful degradation |
| `PHYS_DATASETS` hardcoded in shell.js | `PHYS_DATASETS` as shared module + live API overlay | This phase | Single source of truth for fallback data |

**Deprecated/outdated:**
- `refreshFromAPI()` current implementation: Only does opaque HEAD requests. Will be replaced with real Worker-proxied fetching.
- `LIVE_DATA_APIS` object: Currently points to raw API URLs for client-side fetching. Will be replaced with Worker API endpoints.

## Open Questions

1. **PDG alpha_s PDGID**
   - What we know: The fine structure constant (alpha) is sourced from NIST/CODATA. The strong coupling constant alpha_s(M_Z) is a PDG value, but its exact PDGID for the REST API is unclear. The research document lists `S016ASZ` but this needs live verification.
   - What's unclear: Whether alpha_s has a dedicated `/summaries/` endpoint or requires the Python API / SQLite database.
   - Recommendation: Try `S016ASZ` first. If it returns 404, fall back to the bundled value (0.1180 +/- 0.0009). This is a discretion area per CONTEXT.md.

2. **HEPData Response Volume**
   - What we know: HEPData search returns up to thousands of results. Downloading individual table data requires multiple API calls.
   - What's unclear: What specific HEPData records to fetch for PhysProof's use case. The current bundled data doesn't have a HEPData dataset -- the existing datasets are PDG, lattice QCD, Bell tests, Bekenstein, and spectral.
   - Recommendation: Start with a curated list of HEPData record IDs (e.g., CHSH experimental results). The `/api/data/hepdata` endpoint can return search results with metadata rather than bulk data downloads.

3. **Planck constant (hbar) exact value**
   - What we know: Since the 2019 SI redefinition, h (and therefore hbar) is exact. NIST marks this as `(exact)` with zero uncertainty.
   - What's unclear: Whether the NIST file format changed for the 2022 CODATA adjustment to reflect this.
   - Recommendation: Parse `(exact)` as uncertainty = 0 and `exact: true`. Already handled in the parsing example.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Node.js | esbuild bundler, wrangler dev | Yes | v25.7.0 | -- |
| npm | Dashboard devDependencies | Yes | (bundled with Node) | -- |
| esbuild | Bundle Worker source | Yes | 0.25.12 | -- |
| wrangler | Local dev server | Yes | 4.72.0 | -- |
| 1Password CLI (`op`) | Deploy to Cloudflare | Yes | (installed) | -- |
| Cloudflare KV namespace | Cache storage | Yes | ID: 3997ceb3... | -- |
| PDG API | Particle data | External | REST API | Bundled PHYS_DATASETS.pdg |
| NIST allascii.txt | Fundamental constants | External | Static file | Bundled PHYS_DATASETS.pdg (subset) |
| HEPData API | Experimental measurements | External | REST API | No bundled HEPData dataset yet |
| Puppeteer | Dashboard smoke tests | Yes | (in tests/node_modules) | -- |

**Missing dependencies with no fallback:** None.

**Missing dependencies with fallback:**
- HEPData API has no bundled fallback dataset. If API is unreachable on first call, return empty results with error message. Consider adding a bundled HEPData dataset (curated Bell test records) as part of this phase.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Puppeteer-based smoke test + manual curl verification |
| Config file | `tests/package.json` (Puppeteer dependency) |
| Quick run command | `node tests/dashboard-smoke.js --skip-server` |
| Full suite command | `node tests/dashboard-smoke.js` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| DATA-01 | PDG API returns structured JSON | smoke | `curl -s http://localhost:8787/api/data/pdg \| jq .meta.source` | No -- Wave 0 |
| DATA-02 | CODATA API returns structured JSON | smoke | `curl -s http://localhost:8787/api/data/codata \| jq .meta.source` | No -- Wave 0 |
| DATA-03 | KV caching works (second request is "cached") | smoke | `curl -s http://localhost:8787/api/data/pdg \| jq .meta.source` (expect "cached" on repeat) | No -- Wave 0 |
| DATA-04 | Client-triggered refresh works | smoke | `curl -s -X POST http://localhost:8787/api/data/pdg/refresh \| jq .meta.source` (expect "live") | No -- Wave 0 |
| DATA-05 | Fallback returns bundled data | manual | Disconnect network, call endpoint, verify source="bundled" | No -- manual |
| DATA-06 | Endpoint returns correct structure | smoke | `curl -s http://localhost:8787/api/data/pdg \| jq '.data.entries[0].name'` | No -- Wave 0 |

### Sampling Rate
- **Per task commit:** `curl` smoke tests against `wrangler dev`
- **Per wave merge:** Full `node tests/dashboard-smoke.js`
- **Phase gate:** All 3 endpoints return valid JSON with correct structure

### Wave 0 Gaps
- [ ] `tests/data-pipeline-smoke.sh` -- curl-based smoke tests for all 3 endpoints + refresh + rate limiting
- [ ] Extend `tests/dashboard-smoke.js` -- add data view navigation + API endpoint checks
- [ ] `wrangler dev` must be running for API endpoint tests

## Project Constraints (from CLAUDE.md)

- **Deploy via Cloudflare API, NOT wrangler deploy:** `scripts/deploy-dashboard.sh` uses 1Password to fetch the Global API Key. The deploy script's `METADATA` JSON hardcodes KV bindings. Reusing the existing `PHYSPROOF` namespace avoids any deploy script changes.
- **Dashboard smoke test required:** Run `node tests/dashboard-smoke.js` after every edit. Never commit a failing state.
- **No npm bundling -- all code inline in the Worker:** The esbuild bundler produces a single `dist/index.js` from the `src/` module tree. New modules are fine as long as they're imported.
- **JavaScript template literal safety:** Never use regex-based string replacement. Use AST-safe editing or write to separate files.
- **CSS spec precision:** When modifying styles, apply exact CSS properties and confirm values match.

## Sources

### Primary (HIGH confidence)
- `dashboard/src/api/routes.js` -- Existing API route handler structure (read directly)
- `dashboard/src/html/shell.js` lines 4784-4995 -- `PHYS_DATASETS` and `LIVE_DATA_APIS` (read directly)
- `dashboard/wrangler.toml` -- KV namespace binding configuration (read directly)
- `scripts/deploy-dashboard.sh` -- Deployment mechanism and KV binding metadata (read directly)
- [Cloudflare KV Write API](https://developers.cloudflare.com/kv/api/write-key-value-pairs/) -- `put()` with `expirationTtl` and `metadata`
- [Cloudflare KV Read API](https://developers.cloudflare.com/kv/api/read-key-value-pairs/) -- `get()` and `getWithMetadata()`
- `.planning/research/physics-data-apis.md` -- Verified API endpoints with live response examples

### Secondary (MEDIUM confidence)
- [PDG REST API docs](https://pdgapi.lbl.gov/doc/restapi.html) -- Endpoint structure and rate limits
- [NIST Fundamental Constants](https://physics.nist.gov/cuu/Constants/) -- CODATA 2022 values
- [Cloudflare Workers Fetch docs](https://developers.cloudflare.com/workers/runtime-apis/fetch/) -- Subrequest limits and timeout behavior
- [Cloudflare Workers Limits](https://developers.cloudflare.com/workers/platform/limits/) -- CPU time, subrequest limits

### Tertiary (LOW confidence)
- PDG alpha_s PDGID (`S016ASZ`) -- needs live verification; sourced from research document extrapolation

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all components already in use, verified by reading existing source
- Architecture: HIGH -- extending existing patterns, no new concepts
- Pitfalls: HIGH -- all identified from direct code reading and verified API documentation
- External APIs: HIGH for PDG and NIST (verified with live requests in research), MEDIUM for HEPData (search verified, table downloads less tested)

**Research date:** 2026-03-27
**Valid until:** 2026-04-27 (stable -- physics APIs change yearly at most, Cloudflare KV API is stable)
