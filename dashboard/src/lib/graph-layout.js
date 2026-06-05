// Client-side graph layout + node/edge building — NAVIGATION MAP.
// Lives in ../html/shell.js HTML_BODY <script> (stringified, not modules). See
// views/graph.js for the broader map and META/graph-view-audit-2026-06-04.md.
//
// DATA (shell.js):
//   NODE_LAYOUT      ~4596 — hand-placed {x,y} seed coords (129 nodes)
//   FALLBACK_NODES   ~4669 — planned/default nodes not yet in API data
//   NAMED_PATHWAYS   ~1705 — curated story arcs for the Story dropdown
//   CRITICAL_PATH*   ~4856 — hardcoded milestone-storyline id arrays (3) — these
//                            are CURATED, not a computed critical path. The real
//                            computed critical path is the longest spine over the
//                            import DAG, drawn under the Imports overlay (s612).
//
// BUILD (shell.js):
//   buildNodes(apiNodes, sorrys) ~4710 — merge API + fallbacks; build EDGES from
//                                        curated blocks/blockedBy (CONCEPTUAL, not
//                                        Lean imports — the real import DAG is in
//                                        intelData.module_graph)
//   mergeApiData(sorrys)         ~6413 — live status/kind/recency-source per node
//   _computeGraphDerivedScalars  ~1813 — blocks_count, distances, trust_max
//   deriveSemanticAxes / SEMANTIC_PATH_RULES ~1570 — layer/track/pillar/cluster
//   _bandKeyForLens(lens, node)  ~1899 — Phase/Layer/Track/Pillar/Cluster/Frontier
//   getNodeStyle(node)           ~6509 — per-node fill/stroke for the active color mode

export const CLIENT_GRAPH_LAYOUT_DOC = 'Navigation map only — layout/build live in shell.js HTML_BODY <script>.';
