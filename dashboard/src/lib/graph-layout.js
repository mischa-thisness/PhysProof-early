// Client-side graph layout + node/edge building — NAVIGATION MAP.
// Lives in ../html/client-app.js (extracted from shell.js 2026-07-29; still a
// single template literal, not modules). See views/graph.js for the broader
// map and META/graph-view-audit-2026-06-04.md.
//
// DATA (client-app.js, line anchors as of s764):
//   NODE_LAYOUT      ~5843 — hand-placed {x,y} seed coords (129 nodes)
//   FALLBACK_NODES   ~5916 — planned/default nodes not yet in API data
//   NAMED_PATHWAYS   ~1426 — curated story arcs for the Story dropdown
//   CRITICAL_PATH*   ~6100 — hardcoded milestone-storyline id arrays (3) — these
//                            are CURATED, not a computed critical path. The real
//                            computed critical path is the longest spine over the
//                            import DAG, drawn under the Imports overlay (s612).
//
// BUILD (client-app.js):
//   buildNodes(apiNodes, sorrys) ~5957 — merge API + fallbacks; build EDGES from
//                                        curated blocks/blockedBy (CONCEPTUAL, not
//                                        Lean imports — the real import DAG is in
//                                        intelData.module_graph)
//   mergeApiData(sorrys)         ~7920 — live status/kind/recency-source per node
//   _computeGraphDerivedScalars  ~1532 — blocks_count, distances, trust_max
//   deriveSemanticAxes / SEMANTIC_PATH_RULES ~1395/~1218 — layer/track/pillar/cluster
//                                        (s764: catch-all now catches 0 nodes; the
//                                        graph-audit lens check keeps it that way)
//   _bandKeyForLens(lens, node)  ~1625 — Phase/Layer/Track/Pillar/Cluster/Frontier
//                                        (s764: track V banded; unassigned = 110)
//   getNodeStyle(node)           ~8025 — per-node fill/stroke for the active color mode

export const CLIENT_GRAPH_LAYOUT_DOC = 'Navigation map only — layout/build live in client-app.js (wrapped by shell.js).';
