---
name: universe-metrics-stat-modals-s-vn-energy-darwinism
description: "The self-referential header stats — where they live, the data pipeline, and the s581 accuracy/freshness overhaul (energy now dynamic)."
metadata: 
  node_type: memory
  type: project
  originSessionId: 473c21e8-b4ec-41ba-86cc-6df559fa3543
---

**s580** — The header "self-referential physics" pills (spectral gap λ₂,
von Neumann entropy S_vN, energy/proof, quantum-Darwinism classical) and
their click modals live in `dashboard/src/html/shell.js` →
`showStatTip(which)` (each a `renderMetricReport()` spec: header/hook/
definition/formula/significance/glance/drilldown/related/refs — same frame
as the gold-standard `proof-kind`/`the-work`/`validation` modals). Pills
render ~L5874-5894.

**Data pipeline:** `scripts/compute-universe-metrics.py` →
POST `/api/universe-metrics` → Cloudflare KV → `/api/state` →
`appData.universeMetrics`. Recomputed + pushed at session-end
(`end-session.sh`, `superend-session.sh`) and by `make metrics`. λ₂ and
S_vN are genuinely live (recomputed from `.sorry-db` `nodes`/`blockedBy`
graph via pure-Python Jacobi). The graph is the 253-node curated DAG, NOT
the ~812-proof set.

**s580 overhaul** (commit on main, deployed):
- **Energy was a frozen constant** (`45·3·3600/3.7 = 131 kJ`, never moved;
  the 3.7 divisor contradicted real velocity 812/580≈1.4). Now
  `est_joules_per_proof = est_session_joules / (total_proofs/session_count)`
  using `.session-number` → ~347 kJ, moves every session, agrees with the
  `/session` pill. Exports `proofs_per_session`, `session_count`.
- `compute_spectral` now also exports `component_count` (BFS), `max_degree`,
  `top_hubs` (degree-ranked id/file/degree/centrality), and
  `laplacian_eigs_top` (descending) so modal prose is data-driven, not
  hardcoded. The graph is a near-star: hubs `digital_physics` (deg 84) and
  `testable_prediction` (deg 53) are articulation points; λ₂≈0.049 is SMALL
  (bottleneck regime); 10 components.
- Accuracy fixes: Cheeger was written backwards + contradicted the glossary
  (→ ½λ₂ ≤ h(G) ≤ √(2λ₂)); spectral drilldown mislabeled Laplacian eigs as
  "adjacency"; `&sub;` entity bug (see [[feedback_dashboard]] §6); 4 stale
  Lean ref paths; graph energy E(G) is the lone adjacency-spectrum scalar.

Validated via render+`vm.Script` on unminified page JS (see
[[feedback_dashboard]] §5). Audited by an 8-agent workflow.

**s580 header EXPANSION** (commits on main, deployed). Bigger-expansion pass
adding 5 new pills + 2 consolidations + a categorized phone drawer:
- New pills (showStatTip branches reusing renderMetricReport): `pillars`,
  `literature`, `kolmogorov`, `honesty`, `heartbeats`. New helper
  `ensureReportModal(id)` creates report-modal DOM on demand (no static HTML
  per modal); `recentProofTrend()` reads `intelData.proof_kind.history`.
- **Pillars freshness gotcha**: `.pillar-progress.json` was a MONTH stale
  ("all 5 SHAPED 100%") because `scripts/pillar-progress.py` wasn't run at
  session-end. Now wired into end-session.sh + superend. Fresh data is honest:
  2 SHAPED (awareness/bootstrap), yang-mills 94.9%, gup 57.1%, riemann 40%.
  SHAPED = scaffold/DAG complete, NOT proven — the modal MUST say so (never a
  bare 5/5 ✓).
- **NEW `scripts/extract-literature.py`**: mines `## Literature` sections of
  JOURNAL/*.md → `.literature-index.json` (242 distinct sources / 278 citations
  from 62 of 506 journals; deduped by author·year; bold-lead bullets, multiline
  titles). Forgiving aggregate, not a bibliography.
- Data home: `push-dashboard.sh` folds `pillars`, `literature`,
  `heartbeats_summary` into the `intelligence` bundle (→ /api/intelligence →
  intelData). kolmogorov/critical_path already in universe-metrics. Velocity
  history is `intelData.proof_kind.history` (already shipped). NO new routes.
- Consolidations: 2 empirical pills → 1 (experiments·bounds·coverage%, opens
  renderValidationModal which gained a Coverage-breakdown chip); sessions +
  /session → 1 with a velocity trend arrow.
- Drawer: `.pp-stat-grouplabel` (base.js) groups extra pills into
  Physics·Integrity·Narrative — inline divider on desktop, full-width band on
  phone. Dropped critical-path (depth=1, trivial when blocked=0).

## Former index line (preserved verbatim at the s646 trim)

- [project_universe_metrics_stats.md](project_universe_metrics_stats.md) — **s580** — Self-referential header stats (λ₂/S_vN/energy/darwinism) in shell.js showStatTip(); fed by compute-universe-metrics.py → KV → /api/state. Energy now DYNAMIC (was frozen 131kJ → 347kJ); spectral exports component_count/top_hubs; darwinism exports top_classical. Accuracy fixes (Cheeger was backwards, &sub; bug, mislabeled eigs, dead drilldown).
