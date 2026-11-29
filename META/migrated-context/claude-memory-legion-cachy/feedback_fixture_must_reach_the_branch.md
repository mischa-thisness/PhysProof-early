---
name: feedback_fixture_must_reach_the_branch
description: s859 — a green self-test over a fixture that never instantiates the input a branch needs is not a test of that branch
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2cd22df8-121b-4c95-a15a-5171fd344499
  modified: 2026-08-20T20:20:17.219Z
---

**s859** — A passing `--self-test` proves nothing about code its fixture cannot
reach. Twice in one afternoon:

- `detect-unrealized-clause` gained a cross-declaration index. Folding *parameter*
  binders into it dropped the detector's own founding instance off its findings
  list — and the self-test stayed **green**, because the fixture named
  `LorentzianManifold` in a binder but never *defined* it, so the index was always
  empty during the test and the index path never ran.
- `detect-kernel-trust-extension`'s self-test runs `scan_file` on one fixture and
  never builds the import graph, so `shortest_path_to` and `transitive_closure`
  never execute — and those two functions produce the *18.8% transitively
  compiler-trusted* figure `docs/RIGOR-DETECTORS.md` publishes. Roster: 11/11 PASS.

**Why:** the house already knows a detector's first run measures the detector
([[new_detector_first_run]]) and that a control which never negated reads as
strength ([[validate_the_control_negated]]). This is the same family one level in:
the *fixture* is an instrument too, and a fixture with the right shape but the
wrong contents certifies the branch it skips.

**How to apply:** when adding a filter, index, or heuristic to a detector, ask
what input the fixture would need for the new code to run at all — then put it in
the fixture. Screen the whole roster with
`python3 scripts/audit-selftest-coverage.py` (s859): it traces each `--self-test`
and buckets unrun lines into plumbing / whole-tree traversal / **analysis**. Only
the third bucket is a signal; a fixture-based self-test legitimately skips the
other two, and forgetting that split makes the screen itself wrong (it did, twice,
before the split existed). Related: [[docstring_is_a_proposition]],
[[a_gate_audits_its_scanner]], [[validate_the_instrument_first]].
