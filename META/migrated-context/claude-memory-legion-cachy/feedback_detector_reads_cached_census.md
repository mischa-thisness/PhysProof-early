---
name: detector_reads_cached_census
description: "s905 — make warrant-empty reads a CACHED axiom-closure census; after deletions it reports already-deleted declarations as live carriers until make axiom-carriers is re-run"
metadata:
  node_type: memory
  type: feedback
---

**s905 (2026-09-18).** After deleting 32 contaminated declarations, the first
`make warrant-empty` in the worktree listed ten of them as live carriers —
`cauchySeq_stepApprox_measurable`, `functionalCalculus_polynomial`, `ib_indep`,
`norm_integralBounded_le`, `stones_theorem_forward`, `spectralGenerator_*` — all
gone from the tree minutes earlier. The detector reads
`.axiom-closure-census.json`, which `make axiom-carriers` writes; it does not
build the census itself.

**Why:** a report-form detector that consumes a cached artifact measures the
artifact's age, not the tree. The fix is one command and the evidence is printed
in the detector's own first line: `warrant-empty: registry 1 axiom(s) × census
19526 decls (0.0d old)` — the age is the check.

**How to apply:** `make axiom-carriers` **then** `make warrant-empty`, always,
and read the `(N.Nd old)` figure before quoting any carrier number. Same shape as
[[adhoc_requery_overrides_instrument]] and [[a_gate_audits_its_scanner]]: when a
count disagrees with what you just did to the tree, suspect the instrument's
inputs before the tree. Road-001's own U1 note said to do this; it was read as
housekeeping rather than as a precondition.

Related: [[print_json_keys_first]], [[new_detector_first_run]], [[verify_off_the_pointed_path]]
