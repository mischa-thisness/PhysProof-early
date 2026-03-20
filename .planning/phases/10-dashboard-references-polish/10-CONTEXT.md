# Phase 10: Dashboard References + Polish - Context

**Gathered:** 2026-03-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Display structured references in the node detail panel with typed colored badges and clickable links. Ship 4 carryover polish items: fix graph blank space, dynamic OG preview image with stats, self-host fonts, touch pan/zoom on SVG graph. Phase 09 provides the reference data via `/api/references`.

</domain>

<decisions>
## Implementation Decisions

### Reference display in detail panel (REF-05)
- Colored pill badges per type: PAPER (--blue), TEXTBOOK (--purple), EXPERIMENT (--green), OPEN (--amber)
- Each reference entry shows: [TYPE] citation + description/relevance text below
- Citations with URLs are clickable links (opens in new tab) — citation text itself is the link, no separate URL display
- References without URLs show as plain text (not linked)
- References section appears in detail panel below existing node info (sorry status, dependencies)
- Data comes from `refData` already fetched from `/api/references`

### OG preview image (OG-01)
- Layout: U-loop logo on left, "PhysProof" + "Formal Physics in Lean4" centered, stats bar at bottom showing proved/open counts
- Dark background (matches dashboard dark theme)
- 1200x630px SVG (existing approach from Phase 08)
- Stats are dynamic — read from KV at request time (already implemented in index.js)

### Graph blank space fix (FIX-01)
- Root cause unknown — requires investigation during execution
- Claude's discretion on the fix approach

### Font self-hosting (FONT-01)
- Try Cloudflare Fonts first (single toggle in CF dashboard if available for Workers)
- Fallback: download JetBrains Mono WOFF2 files, serve from Worker or inline

### Touch pan/zoom (TOUCH-01)
- ~80 lines vanilla JS for pinch-to-zoom and drag-to-pan on SVG graph
- Only applies to SVG graph view (tablet/desktop), not phone list view
- Claude's discretion on implementation details

### Claude's Discretion
- Exact pill badge CSS (padding, border-radius, font-size)
- Graph blank space root cause investigation and fix
- Font self-hosting technique (Cloudflare Fonts vs. inline WOFF2)
- Touch event handler implementation details
- OG image SVG layout specifics (exact positioning, font sizes)

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Reference data (Phase 09 output)
- `scripts/scan-references.py` — Scanner that produces `.references-db`
- `.references-db` — JSON with reference data keyed by file path
- `dashboard/src/api/routes.js` line 132 — `/api/references` endpoint
- `dashboard/src/html/shell.js` line 2525-2560 — Existing `renderDetail()` references rendering code

### Dashboard source
- `dashboard/src/html/shell.js` — Detail panel rendering, graph SVG, touch events
- `dashboard/src/styles/base.js` — Graph CSS, existing reference styles if any
- `dashboard/src/index.js` — OG image route (`/og-image.png`), `buildSpaHtml()` with OG tags

### Research
- `.planning/research/ARCHITECTURE.md` — Data flow, rendering changes needed
- `.planning/research/STACK.md` — Cloudflare Fonts, touch pan/zoom approach

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `refData` already fetched lazily from `/api/references` (shell.js line 3901)
- `renderDetail()` already has a References section rendering `node.ref`, `node.links[]`, and matched sources
- `/og-image.png` route exists with static SVG (Phase 08) — extend with dynamic stats
- Existing CSS color vars: `--blue`, `--purple`, `--green`, `--amber` for pill badge colors

### Established Patterns
- Pill badges used elsewhere (difficulty badges: `--diff-easy`, `--diff-medium`, etc.)
- `color-mix(in srgb)` for semi-transparent badge backgrounds
- SVG generated as template literal string in Worker

### Integration Points
- `renderDetail()` in shell.js — add reference badge rendering after existing sections
- `/og-image.png` route in index.js — update SVG to include dynamic stats
- Graph SVG container — add touch event listeners for pan/zoom

</code_context>

<specifics>
## Specific Ideas

No specific requirements beyond what's captured in decisions above.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 10-dashboard-references-polish*
*Context gathered: 2026-03-20*
