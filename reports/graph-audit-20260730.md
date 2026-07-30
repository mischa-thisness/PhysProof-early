# Node dependency graph audit — session 764 (2026-07-30)

Directed session (Mischa): *"audit node dependency graph, ensure all theorems
are represented with inspect details, ensure that all nodes are accurately
categorized for each lens and filter view and path."*

Method: an Explore-agent structural map of the full pipeline (Lean `@dashboard`
blocks → `sorry-scan.sh` → `.sorry-db` → `push-dashboard.sh` → KV →
`client-app.js` buildNodes/lenses/filters/inspect), cross-checked by direct
re-derivation over all 362 nodes, the real import graph, and the two
regression harnesses (`dashboard-smoke`, `node-inspect-regression`).

## Coverage (what was already healthy)

- **Module coverage 352/352** — every `.lean` file has a `@dashboard` node;
  zero ghost nodes (files that vanished). The 2026-07-26 backfill is holding.
- **Node status truthfulness: 0 inconsistencies** — every `done`/`ready`
  status and every `sorry_count` agrees with the live sorry records
  (permanent-by-design sorrys counted in `sorry_count`, folded to `done`
  by the documented convention).
- **All 7 named pathways** (`?pathway=`) and **all 19 milestone-storyline ids**
  (`?cpath=1`) resolve to live nodes. Zero dangling path members.
- **Contagion overlay honestly empty** (0 tainted nodes).

## Findings fixed this session

| # | Finding | Scale | Fix |
|---|---------|-------|-----|
| 1 | `graph-audit.py` audited `shell.js`, but the graph client moved to `client-app.js` (2026-07-29 extraction) — its two headline checks (milestone integrity, recency wiring) were silently vacuous; the reported error/warning were artifacts | audit tool blind | reads both files; 4 new checks (track-key completeness, catch-all pressure, dead-filter guard, import-graph freshness), each self-tested |
| 2 | `.module-import-graph.json` 41 days stale: 303 modules/587 edges vs 352/759 live — the Imports overlay + computed critical path were missing **172 real edges** (the whole spectral Stage 0–2 arc, CMCB, LoT) | paths/overlay | regenerated; freshness check added |
| 3 | Phase clamp `phase > 9 → 5` in `buildNodes` folded **127 nodes** (all phase-10 AWARENESS/paper-compilation modules + 4 phase-11 sheaf modules) into "The Prize" band on the DEFAULT lens | phase lens, ⅓ of graph | clamp lifted to real range; bands 10 "Participatory Capstones" / 11 "Sheaf Cohomology" named+colored |
| 4 | `_TRACK_KEYS` lacked `V` although `TRACK_NAMES.V`/`TRACK_COLORS.V` exist — **~91 validation/tooling nodes** banded "Unassigned" on the Track lens | track lens | V banded (109); Unassigned → 110 |
| 5 | **21 nodes** matched only the SEMANTIC_PATH_RULES catch-all (unassigned on 3 of 4 axes): `Wheeler/`×8, `Physics/Cosmology/CyclicUniverse/`×8, `Util/`×3, `CategoryTheory/`, `Combinatorics/` | pillar/track/layer/cluster lenses | 5 explicit routes placed by import graph + subject; +3 cluster-only splits (cognition / information-theory / proof-economy) un-merge the generic foundations bucket. Re-derivation diff: exactly 34 nodes changed, 13 cluster-only, 0 sub_phase drift, catch-all now 0 |
| 6 | "Axioms only" filter tested `n.kind === 'axiom'`, a value that never occurs in sorry records — **matched zero nodes since it shipped** | filter view | keys on `axiom_count > 0`; tooltip honest |
| 7 | "Frontier only" filter AND the Frontier lens omitted status `ready` — the attackable pool vanished from its own view when intel had not loaded | filter + lens | `ready` included in both |
| 8 | Inspect-panel joins used substring matching — prefix-sharing files absorbed each other's records (`DiagonalOperator` ⊃ `DiagonalOperatorMaximal`/`Spectrum`, `Pauli` ⊃ `PauliCHSH`, `TransferMatrix` ⊃ `TransferMatrixKernelAudit`, `FockSpace` ⊃ `FockSpaceContinuityHarness`) in Open-sorrys, proof-intelligence, and Audit-findings sections | inspect details | 4 join sites exact-match on normalized path |
| 9 | **9 severed curated edges**: `blocks`/`blockedBy` refs in 7 Lean `@dashboard` blocks pointed at near-miss ids (`stones_theorem`, `pauli_matrices`, `tsirelson_bound`, `mermin_ghz`, `transfer_matrix`, `fockspace`, `awareness_empirical`, 2 triangle refs) | deps overlay/edges | repaired at source, each verified against real imports; unresolved refs 21 → 12, all remaining are the documented category-label pattern |
| 10 | No inspect surface listed a node's full declaration set — "all theorems represented" had no witness | inspect details | new **Declarations** section: full outline from `/api/decl-index` (8,093 decls / 353 files) with kind, line, open-sorry flag, honest-count detector marks, click-to-source |
| 11 | **54 node files lacked narratives** and 30 lacked reference-db entries (the July-26 annotation batch + s738–s763 modules) — empty inspect prose | inspect details | 6-agent fan-out authored PLG narratives (honesty-constrained, per-file verification notes), merged via `plg-merge-narratives.py` |
| 12 | Stale prose: DASHBOARD-GUIDE said critical-path edges are "blue" (they are `--edge-critical` lavender; blue = Imports), lens table missed Cluster, overlay table missed Imports/Story, "~250 nodes", stale Imports tooltip counts, navigation maps (`views/graph.js`, `lib/graph-layout.js`) still pointed at shell.js | docs | all updated |
| 13 | Robustness (found by the s667 all-node harness against fix #10): `lean-refs.outlineFor` threw on a malformed/empty `/api/decl-index` payload, taking every panel down | inspect | tolerant guards in lean-refs + a never-throw wrapper in the section |

## Verification

- `graph-audit.py`: **0 errors, 0 warnings** across 9 checks (was 1 error /
  1 warning, both artifacts of the stale path).
- `validate-dashboard-js.js` + esbuild: green.
- `dashboard-smoke.js`: all hard assertions pass.
- `node-inspect-regression.js`: **renderDetail never throws — all 363 nodes**;
  every panel non-empty; no malformed titles; no page errors.
- Semantic re-derivation diff over all 362 nodes: exactly the intended 34
  changed (list in commit b5f2f2d29).

## Reviewed and deliberately left

- `leandojo_audit` ×6 + 5 future-theorem labels (`transfer_positive`,
  `spectral_truncation`, `spectral_measure_uniqueness`, `spin_statistics`,
  `fockspace_completeness`) — the documented category-label pattern;
  `leandojo_audit` resolves to a client-side fallback node.
- `getNodeGrounding` fragment matching stays bidirectional-fuzzy by design
  (deduped, low-stakes; over-match surfaces extra grounding rows, not wrong
  attribution of proof records).
- `mergeApiData` has no `permanent` branch — files whose only non-done
  sorrys are permanent keep the scanner's `done`, which is the documented
  convention (sorry tokens still shown honestly via `sorry_count`).
- The 30 files without `/- REFERENCES -/` blocks keep their citation surface
  via `@dashboard links:` (rendered in the panel); adding formal REFERENCES
  blocks stays open as optional enrichment.

## Agent-surfaced prose defects (docstring-is-a-proposition class)

- `SignedRiesz.lean` module docstring still says "Status: Scaffolding only
  (s402)" over complete proofs — fixed this session.
- `CognitiveArchitectureTest.lean` `@dashboard` said "Twelve Measurement
  records"; the file defines thirteen — fixed this session.
