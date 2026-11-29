---
name: graph-dependency-view-architecture-s612-honesty-overhaul
description: "The dashboard graph view is ~6000 lines inside shell.js's HTML_BODY template literal; s612 made it honest (real-import overlay, computed critical path, contagion empty-state, Recency fix) + added make graph-audit. Full audit in META/graph-view-audit-2026-06-04.md."
metadata: 
  node_type: memory
  type: project
  originSessionId: 20a5b921-2235-46d0-a3f3-7f481848ed13
---

**s612** — Full audit + overhaul of the dashboard graph dependency view (the
lens-icon EXPLORER: Phase/Layer/Track/Pillar/Cluster/Frontier lenses · COLOR
Status/Kind/Trust/Heat/Recency · FILTER · OVERLAY · Story · search). Audit:
`META/graph-view-audit-2026-06-04.md`.

**Architecture facts (verify before editing):**
- The entire view (~5,500–6,000 lines) lives INSIDE the `HTML_BODY` backtick
  template literal in `dashboard/src/html/shell.js` (one inline `<script>`,
  ~lines 473–18510). It is stringified text, NOT importable modules — so
  `dashboard/src/{views/graph,lib/graph-layout,lib/search}.js` are doc-stubs
  (I rewrote them in s612 into accurate navigation maps; only
  `styles/graph.js`'s `GRAPH_CSS` is actually imported). Beware [[feedback_dashboard]]
  template-literal traps (esp. the slash-regex `/\//g`→`///g` that took down
  prod in s612).
- Hand-rolled SVG, banded-grid layout + barycenter crossing-min. No d3/cytoscape.
- Node data = curated `/- @dashboard -/` blocks → `.sorry-db nodes[]` (273). EDGES
  are curated `blocks`/`blockedBy` (CONCEPTUAL adjacencies, not Lean imports). The
  REAL 454-edge import DAG is `.module-import-graph.json` → `intelData.module_graph`
  (served at `/api/intelligence`, lazy `loadIntelData()`).

**What s612 changed (all live + verified on prod):**
- Recency bug fixed: was hardcoded "session 253" (vs real 612) → all-green wash.
  `push-dashboard.sh` injects `sorry_db['session']` (into the PAYLOAD, not the
  on-disk file — worker whitelist `routes.js:348` round-trips `sorry_db`); client
  reads via `_recencyNow()`.
- New **Imports overlay** draws the real import DAG (solid cyan, distinct from
  curated) + a **computed critical path** (longest real-import spine to a
  Target: GrandUnification→…→Brainfuck).
- Contagion: prefers real transitive `.contagion-heatmap.json` (now shipped in
  the intelligence payload), 1-hop fallback, honest "no active contamination"
  empty-state (currently 0 tainted / all cascades 0).
- Honest relabels of Contagion/Deps/Critical/spectral-prose (no overclaiming).
- Detail panel splits curated (conceptual) deps vs real Lean imports.

**`make graph-audit`** (`scripts/graph-audit.py`, standalone — NOT in the
24-count INTEGRITY_CHECKS, per [[project_doc_count_traps]]): milestone-id
integrity, Recency wiring, edge provenance, empty-overlay, import-mapping
coverage. `--self-test`, `STRICT=1`.

**Deferred:** full extraction of the ~6000 lines out of the template literal
into ES sub-modules (the `GRAPH_CSS` pattern) — high-risk string-slicing, zero
user value, deferred to a dedicated session.

## Former index line (preserved verbatim at the s646 trim)

- [project_graph_view_overhaul.md](project_graph_view_overhaul.md) — **s612** — Graph dependency view audit + honesty overhaul: ~6000 lines inside shell.js HTML_BODY template literal; real-import overlay (454-edge DAG) + computed critical path + contagion empty-state + Recency fix + honest relabels; `make graph-audit`. Full audit in META/graph-view-audit-2026-06-04.md.
