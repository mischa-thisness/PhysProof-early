---
name: project_graph_categorization_audit_s764
description: "s764 — full graph lens/filter/path/inspect audit: phase>9 clamp hid 127 nodes, V-track unbanded (91), dead axiomOnly filter, substring-join contamination, 41d-stale import graph; graph-audit.py now guards all of it"
metadata: 
  node_type: memory
  type: project
  originSessionId: fd86b16e-b3a5-41d4-8c26-8fa45d08d0e9
  modified: 2026-07-30T17:07:16.166Z
---

**s764 (2026-07-30, directed)** — full node-graph audit; 13 findings fixed, all
deployed + live-verified. Report: `reports/graph-audit-20260730.md`.

**The finding shape worth keeping: the DEFAULT surfaces were the drifted ones.**
The Phase lens (landing view) carried a pre-phase-10 clamp (`phase > 9 → 5` in
`buildNodes`) that silently folded 127/362 nodes — the whole AWARENESS/
Metatheory wing — into "The Prize" band. `_TRACK_KEYS` lacked `V` so ~91
validation/tooling nodes banded "Unassigned" while `TRACK_NAMES.V` sat unused.
The "Axioms only" filter keyed on `n.kind === 'axiom'`, a value that NEVER
occurs (node.kind = majority sorry-record kind) — it matched zero nodes since
it shipped. **Hypothesis: default views rot invisibly because everyone looks AT
them, nobody looks FOR them. Falsifier: next audit finds drift concentrated in
an exotic view instead.**

**Load-bearing facts (verify before reuse):**
- Graph client lives in `dashboard/src/html/client-app.js` (extracted from
  shell.js 2026-07-29; one giant template literal — NO backticks, NO `${`).
  `scripts/graph-audit.py` reads BOTH files since s764 (its milestone/recency
  checks were vacuous for a day against the old path) and now also checks:
  track-key completeness, SEMANTIC_PATH_RULES catch-all pressure (0 today),
  axiomOnly-predicate keying, import-graph freshness.
- `.module-import-graph.json` was 41 days stale (303 modules/587 edges vs
  352/759) — the Imports overlay had lost 172 real edges. Regenerate via
  `scripts/export-module-import-graph.py`; freshness is now audited.
- Inspect-panel joins were SUBSTRING (`indexOf(nodePath)`) at 4 sites →
  prefix-sharing files absorbed each other's records (DiagonalOperator ⊃
  DiagonalOperatorMaximal, Pauli ⊃ PauliCHSH, TransferMatrix ⊃
  TransferMatrixKernelAudit, FockSpace ⊃ ContinuityHarness). All exact-match
  on normalized path now. `getNodeGrounding` stays fuzzy BY DESIGN.
- NEW inspect section `sec_declarations` (registry `state/25`): full decl
  outline per node from `/api/decl-index` via `window.PPLeanRefs.outlineFor`
  (needs FULL `PhysProof/...` path; lean-refs `outlineFor/marksFor` now
  tolerate a malformed/empty index — the s667 all-node regression harness
  caught the throw immediately; run `make node-inspect-test` from REPO ROOT).
- Curated-edge hygiene: 9 near-miss ids repaired in Lean `@dashboard` blocks
  (verified against real imports). Remaining 12 unresolved refs = documented
  category labels (leandojo_audit ×6 resolves to a client FALLBACK node —
  fallback nodes render, so "unresolved in .sorry-db" ≠ "dangling in UI").
- Narratives: 6-agent fan-out → `<scratchpad>/plg-out/*.json` →
  `plg-merge-narratives.py` closed the 54-file gap (352/352 with PLAIN).
  generate-narratives.py only iterates references-db files — node files
  without REFERENCES/NARRATIVE blocks stay invisible to it; the merge path
  accepts them (empty-refs hash).
- Narrative fleet doubled as a docstring audit: 3 false-prose defects found
  (SignedRiesz "scaffolding only" over full proofs; UnbdMultSelfAdjoint two
  "pending plumbing" lines over complete proofs; CognitiveArchitectureTest
  "Twelve" vs 13 Measurements) — all fixed; the [[feedback_docstring_is_a_proposition]]
  pattern, again.
- SVG gate learnings: LAYOUT comment must enumerate EVERY text run as
  `(x, y, w, fs, "content")`; y 225-235 is a reserved gutter on 900×300;
  annotation columns must clear x=730 if a right card exists.

**Follow-up (same day, post-close, commit 07c669491) — all open items done:**
- PHASE_NARRATIVES 10/11 written; 4 planned FALLBACK_NODES planted
  (transfer_positive, spectral_truncation, spectral_measure_uniqueness,
  spin_statistics); fockspace_completeness retired at source (it pointed at
  the s328-329 completion that already landed — a curated edge can outlive
  its own fulfillment).
- 34 hand-composed `/- PLAIN -/` metaphor SVGs → 352/352 files carry
  analogy + drawing. MECHANISM: in-file PLAIN block (parsed by
  `plg_lib.parse_lean_plg` via scan-references) WINS over narratives-db
  fallback and is the ONLY svg source; 80×80, `currentColor`/`var(--*)`,
  text `stroke="none"` size 6-8. Four spectral-program files already had
  hand-authored TEXT-ONLY blocks — append the svg, never replace their text.
- narrative-audit count-matcher: number within a 2-word window of
  `axioms?/sorr(y|ies)` binds as an IN-FILE count; "axiom-backed" still
  matches; "pair of" and "formerly axioms" phrase inherited/historical
  mentions outside the window. DRIFT now zero. My own `tail -5` clipped the
  stale list 4→1 — the s763 denominator lesson, recommitted while cleaning
  up after it.

Related: [[project_graph_node_drift_audit]], [[project_narratives_db_cache_key_stale]],
[[feedback_new_detector_first_run]] (held again: my lens check's first run had
exactly 1 bug — the axiomOnly regex matched the aggregation line),
[[feedback_unread_surface_two_failures]] (the tail-5 clip).
