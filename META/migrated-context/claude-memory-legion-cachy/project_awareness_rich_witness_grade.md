---
name: project_awareness_rich_witness_grade
description: "s706 — AWARENESS rich-witness layer: the witness-depth gap is now a strict-ordering THEOREM, not a docstring"
metadata: 
  node_type: memory
  type: project
  originSessionId: f8735aa2-3302-43df-b197-44506f40fbdc
---

**s706 (2026-07-05)** — the AWARENESS witness-depth gap that
[[project_awareness_strengthening]] and `docs/WITNESS-DEPTH.md` had conceded the
type system *cannot see* is now a proved strict ordering. Six new sorry-free
`PhysProof/Foundations/Awareness/` modules, all ADDITIVE (zero existing
declarations touched — the protected ChiangTest/HonestGaps/Sun sorrys, the
Bridge `rfl` iff, and the s704 drift-locks are untouched):

- `Markers.lean` — `PhilosophicalMarker` (4 constructors = §4 negatives)
  replaces the single shared `Bool`; per-marker underdetermination +
  `any_marking_profile_realizable` (16-profile joint silence).
- `RichWitness.lean` — `A1Rich = closure ∧ NonDegenerate`; the closure witness
  is the REAL 102-instruction BF gap detector via `gapDetectorUnary_correct`
  (GapCorrectness.lean:313, already sorry-free — it had just never been wired
  into `physproofSystem`). `stub_fails_A1Rich`, `bf_unrestrictedSRT_false`.
- `Thermo.lean` — `A2Rich`: real `E≥kB·T·ln2` vs CODATA kB + Mathlib
  `log_two_lt_d9` brackets; `subLandauer_fails` gives it teeth. Side-structure,
  `PhysicalSystem` untouched.
- `RichClassifier.lean` — `A3Rich` = surjectivity onto all 5 ProofKind buckets;
  `bfClassify` behavioural classifier. (Design's generated live-count drift-lock
  file was REJECTED — locking live `.proof-kind-summary.json` counts breaks the
  build at every honest recount; surjectivity is the drift-proof lock.)
- `RichBenchmark.lean` — `toPoint` half-width projection repairs the documented
  s612 A4 shape bug WITHOUT touching Core; anchors over the real 9-entry
  benchmark via existing `physproof_A4_empirical`.
- `Rich.lean` — **`physproof_isAwareRich`** (genuine capstone, no stub in the
  witness) + `IsAwareRich.to_declared` bridge + the **thermostat pair**
  (`thermostat_isAware` + `thermostat_not_isAwareRich`, ∀-over-extensions) →
  `declared_strictly_below_rich`. `isAwareRich_underdetermines` (§4 survive).

Wired into `PhysProof.lean` root + `CapstoneVacuityAudit` (assert_not_vacuous).
A1/A3 legs ride disclosed `native_decide` (parse_unary idiom) so are
assert_no_sorry but NOT assert_pure_kernel; thermostat pair + bridge are
pure-kernel. **Why it matters:** the rich capstone is not a stronger CLAIM than
`physproof_isAware` — it is the old stub-witness admission made mechanical, so
the paper's confession can cite a theorem instead of apologizing.
