# Phase 2: Worker Integration - Context

**Gathered:** 2026-04-03
**Status:** Ready for planning

<domain>
## Phase Boundary

Wire paradigm-data.json into the existing Cloudflare Worker dashboard: add `/paradigm` route, `/api/paradigm` endpoint, KV sync via existing `/api/sync`, and navigation link. No rendering logic — just the plumbing so Phase 3+ can render into the page.

</domain>

<decisions>
## Implementation Decisions

### KV Sync
- **D-01:** Extend existing `/api/sync` POST endpoint to accept a `paradigm_data` field in the sync payload. One endpoint, one auth check, follows existing pattern.
- **D-02:** `push-dashboard.sh` reads `.paradigm-data.json` and includes it in the sync payload as `paradigm_data`
- **D-03:** Worker stores paradigm data in KV key `paradigm-data` (same naming pattern as `current-state`)

### Navigation
- **D-04:** Paradigm tab appears as 2nd tab (after Graph, before Live): graph | paradigm | live | journals | data
- **D-05:** Mobile tab bar gets 5 tabs — may need slight spacing adjustment

### Route & API
- **D-06:** `/paradigm` route serves the SPA shell (same as `/`, `/live`, `/data`) — add to the path condition in `index.js:166`
- **D-07:** `/api/paradigm` GET endpoint returns paradigm-data JSON from KV — add to `routes.js` following `/api/state` pattern
- **D-08:** `navigateTo('paradigm')` in shell.js calls a stub `renderParadigmView()` — Phase 3 implements the actual rendering

### Claude's Discretion
- Loading placeholder text for the stub renderParadigmView()
- Error handling for missing KV data (fallback message)
- Mobile tab bar spacing details

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dashboard Code
- `dashboard/src/index.js` — Worker entry, line 166 has SPA route condition to amend
- `dashboard/src/html/shell.js` — line 6081 (`navigateTo`), line 6555 (`renderDataView` as template for new view)
- `dashboard/src/api/routes.js` — line 25 (`handleApiRequest`), line 198 (`/api/sync` POST handler to amend)

### Sync Pipeline
- `scripts/push-dashboard.sh` — existing sync pipeline, needs paradigm_data field added

### Phase 1 Output
- `scripts/extract-paradigm-data.py` — produces `.paradigm-data.json` (132KB)
- `.planning/phases/01-data-extraction-pipeline/01-CONTEXT.md` — D-11: section-based + nodes[] schema

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `renderDataView()` at shell.js:6555 — template for creating a new view function
- `/api/state` handler in routes.js — template for creating `/api/paradigm` GET endpoint
- `/api/sync` POST handler in routes.js:198 — extend with paradigm_data field

### Established Patterns
- SPA routing: index.js serves same HTML shell for all routes; client JS renders view based on path
- `navigateTo(viewId)` at shell.js:6081 dispatches to `render{View}View()` functions
- KV reads: `env.KV.get('key', 'json')` pattern used throughout routes.js
- Sync: POST to `/api/sync` with JSON body, authenticated via `X-Sync-Key` header

### Integration Points
- `index.js:166` — add `"/paradigm"` to the SPA route condition
- `routes.js` — add `/api/paradigm` GET handler + extend `/api/sync` POST
- `shell.js` — add nav tab + `navigateTo` case + stub `renderParadigmView()`
- `push-dashboard.sh` — add paradigm_data to sync payload

</code_context>

<specifics>
## Specific Ideas

- The stub `renderParadigmView()` should show a "Loading paradigm data..." skeleton that Phase 3 replaces
- Nav tab label: "Paradigm" (matches URL path)

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 02-worker-integration*
*Context gathered: 2026-04-03*
