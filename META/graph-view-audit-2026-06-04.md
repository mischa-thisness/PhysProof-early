# Graph Dependency View — Comprehensive Audit (2026-06-04, session 612)

**Scope.** The dashboard's flagship *graph dependency view* — the lens-icon
EXPLORER panel: six layout lenses (Phase / Layer / Track / Pillar / Cluster /
Frontier), five COLOR modes (Status / Kind / Trust / Heat / Recency), three
FILTERs (Hide proved / Frontier only / Axioms only), four OVERLAYs
(Critical / Contagion / Deps / Timeline), the Story dropdown, and node search.

**Method.** Full ingest of the implementation (one 18,600-line file,
`dashboard/src/html/shell.js`, of which ~5,500–6,000 lines are this feature;
the `src/views/graph.js`, `src/lib/graph-layout.js`, `src/lib/search.js`
modules are empty doc-stubs), the data pipeline (`scripts/sorry-scan.sh`,
`scripts/audit-scan.sh`, `scripts/export-module-import-graph.py`,
`scripts/contagion-priority.py`, `scripts/push-dashboard.sh`), the worker
(`dashboard/src/api/{routes,data}.js`), and the live data files
(`.sorry-db`, `.audit-db`, `.module-import-graph.json`, `.contagion-db`,
`.contagion-heatmap.json`, `.paradigm-data.json`, `.session-number`).

**Headline.** The freshness-driven parts of this view are honest and
well-built. The *dependency story* overclaims — which is exactly the place a
project whose first principle is "no overclaiming" cannot afford to. One live
bug (Recency), two overclaiming overlays (Contagion, Deps), a hardcoded
"Critical" path pointing at already-proved work, and a genuine 454-edge Lean
import DAG that is generated every build and never drawn.

---

## How the data actually flows

```
.lean  /- @dashboard blocks:/blockedBy: -/  ──sorry-scan.sh──▶  .sorry-db nodes[273]
                                              (status/kind/recency from live sorrys)
audit-scan.sh ──▶ .audit-db nodes[273]  (integrity / tainted / contagion flags)
export-module-import-graph.py ──▶ .module-import-graph.json  (238 modules, 454 REAL import edges)
contagion-priority.py ──▶ .contagion-db, .contagion-heatmap.json  (transitive poison; all cascades 0 today)

push-dashboard.sh ──▶ KV:
   sorry_db  → /api/state  → appData.state.sorry_db   (the graph view reads THIS)
   audit     → /api/state  → appData.state.audit      (NOT shipped today: 0 tainted)
   intelligence.module_graph → /api/intelligence → intelData.module_graph  (NOT read by the graph view)
```

Browser: `buildNodes(sorry_db.nodes, sorry_db.sorrys)` (`shell.js:4692`) merges
API data with `FALLBACK_NODES` + hand-placed `NODE_LAYOUT` seeds, builds
`EDGES` from each node's `blocks`/`blockedBy`, then `_computeGraphDerivedScalars`
(`shell.js:1795`) derives blocks_count / distances / trust_max, and
`renderGraph()` lays out a banded grid and draws SVG.

**Counts (live, generated 2026-06-04T14:33):** 273 nodes (274 rendered: +1
client-only `leandojo_audit`); 633 curated edges (616 internal, 17 dangling);
824 sorrys (11 open / 812 done / 1 vacuous / 8 ready / 3 stuck); 0 tainted
audit nodes; real import DAG = 238 modules / 454 edges / 93 roots / 24 leaves.

---

## Findings

Severity: **(a)** accurate & grounded · **(b)** approximate but honestly
labeled · **(c)** misleading / overclaiming / stale / dead.

### 1. Recency color mode — (c) LIVE BUG
`shell.js:6544` computes the "now" reference as
`appData.state.session || 253`. The state payload (`.paradigm-data.json` /
`sorry_db`) carries **no `session` field** (verified), so the constant `253`
is always used while the real session is **612**. With node
`last_proved_session` values up to 606, `age = 253 − 606 < 0`, clamped to 0,
so every dated node renders bright-green "<3 sessions." The mode is a
non-discriminating wash that paints decade-old and brand-new work identically.
Compounding: only ~392/813 done sorrys carry a session number, so the rest
fall to grey "unknown" (that half is at least labeled honestly).

### 2. Deps overlay & all edges — (c) PHANTOM (presented as real)
Edges are built (`shell.js:4758-4778`) from hand-typed `blocks`/`blockedBy`
tags inside `/- @dashboard -/` comment blocks (parsed by `sorry-scan.sh`).
They are an author's *conceptual* "this depends on that," never verified
against Lean. Empirically: **0 of 1740** sorry-level `blocks` references
resolve to a real sorry name — every one is a category label
(`digital_physics`, `principal_bundle`, `ym_mass_gap`, …). The project's own
journal flags this: *"ALL blocked_by tags in sorry-db are PHANTOMS … category
labels not actual sorrys"* (`activity-2026-04.log:98709`). The Deps tooltip
(`shell.js:11601`) calls them "per-sorry 'blocks' relationships," overstating
their fidelity. Meanwhile the **real** import DAG
(`.module-import-graph.json`, 454 genuine `import` edges) is regenerated every
build, bundled into `/api/intelligence`, and **never drawn by the graph view**
(only the cohomology/paradigm panel uses it).

### 3. Contagion overlay — (c) SHALLOW + EMPTY + OVERCLAIMS
`shell.js:7643-7659` draws red dashed edges one hop along the *curated* edges
from `audit.nodes[].tainted` sources. `.audit-db` currently has **0 tainted**
nodes and the state payload ships no `audit` key, so the overlay renders
nothing. Its tooltip (`shell.js:11600`) claims "everything they poison
downstream" — implying a transitive closure it never computes. A real
transitive analysis exists (`.contagion-heatmap.json`, per-node
`poisons`/`poisoned_by`/`cascade`) but is unused (and all cascades are 0
today, so it too would render empty — the honest answer is an explicit
"no active contamination" state).

### 4. Critical overlay — (c) HARDCODED
Three literal id arrays (`shell.js:4835-4848`): `CRITICAL_PATH`,
`CRITICAL_PATH_ITFROMBIT`, `CRITICAL_PATH_SPECTRAL_BRIDGE`. No longest-path /
dominator computation. All 30 ids still exist (not stale in that sense), but
**all 10 nodes of the main `CRITICAL_PATH` are `status=done, sorry=0`** — the
"critical path to the unproved Millennium target" is itself entirely proved,
so the overlay points at finished work, not the open frontier. A *separate*
computed longest-chain (`shell.js:7728-7775`) does exist but is gated on the
Deps overlay and runs over the phantom edges.

### 5. Overclaiming prose — (c)
Deps tooltip (§2). Spectral-feature prose at `shell.js:3102` ("every Lean
module wired to the modules it leans on") and `shell.js:3185` ("an edge
wherever one declaration blocks or is blocked-by another") describe the
λ₂ / von-Neumann-entropy graph as if built from real Lean dependencies; it is
the curated edge set. The λ₂ numbers are computed correctly *on that graph* —
the graph is just not what the prose says it is.

### 6. Trust color — (b)
Real when present: `_mergeIntelTrustIntoNodes` (`shell.js:4504-4514`) maps
`intelligence.trust[id].trust_level` (axiom stratification) into `trust_max`.
The fallback (`shell.js:1836-1842`) is a self-described "placeholder"
(`axiom_count>0 → 2`, `sorry>0 → 3`). Legend and buckets are labeled
accurately; the fallback is coarser than the prose implies.

### 7. Heat color — (a)
Honest: hub fan-out by `blocks_count`, correctly labeled "bottleneck nodes."
Caveat: computed over the curated edges (inherits §2), so it measures
conceptual fan-out, not real import fan-out.

### 8. Frontier lens / filter — (a)
Grounded in live status: `status ∈ {open, stuck}` or `is_frontier` (from
priority-ranking), `shell.js:1899-1908`. The most trustworthy structural part
of the view. Narrative honestly notes the frontier includes permanent
paper-§8 admissions and scaffolding.

### 9. Legend / status / sorry counts — (a)
Live, mode-aware, well-labeled. `.sorry-db` regenerates every session;
node status/kind/recency-source/integrity are merged from live sorry data.
Most controls have descriptive tooltips; users are generally not left guessing.

### 10. Drift coverage — (b) → gap
`scripts/narrative-audit.py` audits every node's *prose* (coverage + claim
drift); `scripts/check-doc-freshness.py` audits *counts*. **Nothing audits the
graph's structure** — the hardcoded critical-path ids, the Recency "now"
reference, or the curated-vs-real edge ratio. The prose is audited; the
structure and color math are not.

---

## Keep as-is (the genuinely good)

- The **hand-rolled SVG banded-grid layout** with barycenter edge-crossing
  minimization + module-aware (same-directory) adjacency sort
  (`_renderGraphInner`, `shell.js:6931-8630`). Deterministic, fast, legible.
- The six **lenses** sharing one engine via `_bandKeyForLens`
  (`shell.js:1881-1912`).
- **Mode-aware legend** (`renderLegend`, `shell.js:11365-11431`).
- **Live status / kind / recency-source / integrity merge**
  (`mergeApiData`, `shell.js:6395-6472`).
- **Frontier lens** (§8), **Heat-as-fan-out** (§7).
- **Touch pan/zoom** (`initTouchPanZoom`, `shell.js:18242`) and the phone
  **list-view + detail-drawer** swap (`renderListView` `6567`, `initDrawer`
  `6680`).

These are not to be rewritten — only built upon.

---

## Remediation (the overhaul plan)

| Phase | Work | Dimension |
|-------|------|-----------|
| 1 | Recency bug fix; honest relabel of Contagion/Deps/spectral prose; relabel Critical as curated milestones | accuracy |
| 2 | New **Imports** overlay drawing the real 454-edge DAG alongside curated edges, visually distinguished (452/454 edges map to existing nodes) | accuracy + visual |
| 3 | Contagion empty-state + real transitive data; computed critical path over the import DAG restricted to the open-sorry frontier; demote hardcoded arrays to Story pathways | accuracy + informativeness |
| 4 | Detail panel splits conceptual vs import deps; a "what's actually unproved" frontier-flow surface; finalized edge-type legend; honest empty-states | informativeness + visual |
| 5 | `scripts/graph-audit.py` (standalone `make graph-audit`) closing the §10 structural-drift gap | accuracy |
| 6 | Extract the graph engine from `shell.js` into the dead ES-module stubs | maintainability |

**Bottom line.** Make the view tell the truth, and — where the truth is
*stronger* than the current claim (the real import DAG exists, unused) — draw
the stronger true thing rather than merely weakening a label.
