# Dashboard progress observatory — implementation plan

Approved scope: the user asked to incorporate all six proposed statistics and
the evidence strip, and to hide the prominent Explainer link inside More.
The prior in-chat design is the approved brief. Implementation proceeds with
parallel specialists; no additional scope approval is needed.

Goal: make mathematical progress visible when existing proof totals stay flat.
Add one coherent Progress view to the existing dashboard, reachable from its
header, stats, and More menu. Preserve existing metrics and navigation.

## Constraints and review focus

- Preserve all Lean statements; this is a dashboard/data change.
- Compare named declarations on a common, explicitly scoped inventory. Separate
  additions, removals, regressions, and missing evidence from improvements.
- A disappearing axiom or declaration is not by itself a successful retirement.
- Kernel-pure describes axiom closure, not scientific truth or statement quality.
- Reuse uses compiler declaration-use edges, not import edges.
- Frontier readiness refers to recorded prerequisites, never proof feasibility.
- Reviewed scope gains and refutations carry source references and limits.
- Unknown/stale evidence displays as such; no absent measurement becomes zero.
- Keep the source, build, kernel replay, and publication revisions distinct.
- Protect pre-existing META/s912-unbounded-scope/PLAN.md; root owns lifecycle,
  integration, commits, deployment, and activity emissions.

## Work packages

- [x] Confirm scope, inspect dashboard/data, and create native isolated worktree.
- [x] Metrics: build-progress-observatory.py and focused semantic regressions.
- [x] Reviewed evidence: data/progress-evidence.json with real landmarks,
  mathematical scope gains, verified refutations, and historical comparison refs.
- [x] UI: progress.js renders six linked panels and an evidence strip; visual
  timelines, assumption stacks, scope cards, reuse branches, and frontier streams.
- [x] Integration: /progress route, navigation, stats summary, payload refresh,
  API, and Explainer only inside More.
- [x] Verification: missing/stale/renamed/deleted-data controls, syntax, browser
  desktop/phone interactions, source links, accessibility, existing test umbrella.
- [x] Session records: frequent activity, honest journal, heartbeat, SVG twins.
- [x] Review, commit/push, deploy, exact live checks, receipt, worktree archive.

## Interfaces

The backend owns the detailed versioned JSON contract and must communicate it
to root/UI before UI implementation. Top-level collections: dividends,
landmarks, scope_gains, reuse, frontier, dead_ends, evidence, methodology.
Each collection exposes availability/limits; references are objects containing
name, file, line, and optional revision. Source links open the existing viewer;
historical references link to the exact SourceHut revision. The UI must support
loading, empty, partial, stale, and failed requests, keyboard operation, 320px
phone layout, and reduced motion. Links to Atlas must produce a visible,
specific selection/highlight rather than a cosmetic state change.

Root integrates scripts/refresh-dashboard-metrics.sh, scripts/push-dashboard.sh,
dashboard/src/api/routes.js, dashboard/src/html/client-app.js, routing/index,
the Makefile test umbrella, docs/DASHBOARD-GUIDE.md, and browser tests. Agents
own disjoint files named in their dispatch; no concurrent edits to root files.

Tests must distinguish deleted declarations from promotions, non-standard
axioms from the kernel trio, self-edges from genuine consumers, missing compiler
evidence from no consumers, and stale publication/replay receipts from current
verification. Baseline reproduction and final green output are recorded.
