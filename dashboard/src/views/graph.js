// Client-side graph view — NAVIGATION MAP.
//
// The graph dependency view's client code lives in ../html/client-app.js
// (EXTRACTED from shell.js on 2026-07-29; shell.js is now a ~750-line
// template wrapper that interpolates CLIENT_APP_JS). client-app.js is still
// one giant template literal — stringified text, not importable ES modules —
// so this file remains a map, not a home. See META/graph-view-audit-2026-06-04.md
// (s612) and the s764 graph categorization audit.
//
// ENTRY + RENDER (client-app.js, line anchors as of s764):
//   renderGraphView()        ~8323  — builds #graph-controls/#graph-svg/#legend shell
//   renderGraph()            ~8498  — resets _recencyNowCache, calls _renderGraphInner
//   _renderGraphInner(el)    ~8529  — the monolithic SVG layout + draw loop
//   renderGraphControls()    ~14032 — control bar (lens/color/filter/overlay/story/search)
//   renderLegend()           ~13950 — mode-aware legend + overlay rows
//   renderDetail()           ~12365 — inspector panel; renderDetailInDrawer() ~8214 (mobile)
//   sec_declarations()       ~12271 — s764: full decl outline per node from /api/decl-index
//
// COLOR (getNodeStyle ~8025): status | kind | trust | heat | recency.
//   _recencyNow() ~8012 — live "now" from sorry_db.session (s612 fix; was 253).
//
// OVERLAYS (GRAPH_OVERLAYS ~1482):
//   criticalPath — curated milestone storylines (CRITICAL_PATH* arrays ~6100)
//   contagion    — real transitive heatmap, else 1-hop; honest empty-state (s612)
//   sorryDeps    — curated "blocks" conceptual edges
//   imports      — REAL Lean import DAG from intelData.module_graph (s612) +
//                  computed critical path (longest real-import spine to a Target)
//   pathway      — NAMED_PATHWAYS story arcs ~1426
//
// AUDIT: scripts/graph-audit.py (make graph-audit) guards this view's structure —
// since s764 it reads BOTH shell.js and client-app.js and additionally checks
// track-key completeness, semantic-rule catch-all pressure, the axiomOnly
// filter predicate, and .module-import-graph.json freshness.

export const CLIENT_GRAPH_VIEW_DOC = 'Navigation map only — graph view lives in client-app.js (wrapped by shell.js). See scripts/graph-audit.py.';
