// Client-side graph view — NAVIGATION MAP.
//
// The graph dependency view's client code (~6,000 lines) lives inside the
// HTML_BODY template literal in ../html/shell.js (one big inline <script>,
// shell.js lines ~473-18510). It is stringified text, not importable ES
// modules — so this file is a map, not a home. When extracting (a dedicated
// refactor session), slice the string into sub-modules the way styles/graph.js
// exports GRAPH_CSS. See META/graph-view-audit-2026-06-04.md (s612).
//
// ENTRY + RENDER (shell.js):
//   renderGraphView()        ~6810  — builds #graph-controls/#graph-svg/#legend shell
//   renderGraph()            ~6938  — resets _recencyNowCache, calls _renderGraphInner
//   _renderGraphInner(el)    ~6952  — the monolithic SVG layout + draw loop
//   renderGraphControls()    ~11459 — control bar (lens/color/filter/overlay/story/search)
//   renderLegend()           ~11388 — mode-aware legend + overlay rows
//   renderDetail()           ~9023  — inspector panel; renderDetailInDrawer() ~6696 (mobile)
//
// COLOR (getNodeStyle ~6509): status | kind | trust | heat | recency.
//   _recencyNow() ~6490 — live "now" from sorry_db.session (s612 fix; was 253).
//
// OVERLAYS (GRAPH_OVERLAYS ~1761; toggles ~11883-11912):
//   criticalPath — curated milestone storylines (CRITICAL_PATH* arrays ~4856)
//   contagion    — real transitive heatmap, else 1-hop; honest empty-state (s612)
//   sorryDeps    — curated "blocks" conceptual edges
//   imports      — REAL Lean import DAG from intelData.module_graph (s612) +
//                  computed critical path (longest real-import spine to a Target)
//   pathway      — NAMED_PATHWAYS story arcs ~1705
//
// AUDIT: scripts/graph-audit.py (make graph-audit) guards this view's structure.

export const CLIENT_GRAPH_VIEW_DOC = 'Navigation map only — graph view lives in shell.js HTML_BODY <script>. See scripts/graph-audit.py.';
