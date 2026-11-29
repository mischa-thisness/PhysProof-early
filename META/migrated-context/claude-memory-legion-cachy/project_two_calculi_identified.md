---
name: project_two_calculi_identified
description: "s906 — pvmBorelOp and offDiagOp were the SAME operator, built twice on two development lines that never met; CalculusIdentification.lean now relates them. The general lesson: sibling modules under a common parent are invisible to each other, so parallel constructions can coexist for sessions"
metadata: 
  node_type: memory
  type: project
  originSessionId: 0192243d-a2e3-41eb-befe-5f21c2389637
  modified: 2026-09-19T22:19:34.830Z
---

**s906 (2026-09-19).** PhysProof built the bounded Borel functional calculus of
a projection-valued measure twice:

- `pvmBorelOp` — `Analysis/UnboundedOperator/SpectralMeasure.lean`, s902, the
  main line's axiom-free successor to the kernel-refuted `integralBounded`.
  Carried the *analytic* results: sharp norm bound, multiplicativity
  (`pvmBorelOp_mul`), indicator calculus, the continuous bridge.
- `offDiagOp` — `Analysis/UnboundedOperator/OffDiagOperator.lean`, the Mac
  line. Carried the *algebraic* results: additivity, homogeneity, the indicator
  value, the general adjoint formula `(T_f)* = T_{conj f}`, self-adjointness
  for real symbols.

The s905 merge recorded in road-001's ledger that "no theorem in either line
relates them", and left three units open to re-prove each line's results on the
other, priced at ~120, ~200 and ~300 lines.

**They are the same operator.** Both are characterised by
`⟪x, T y⟫ = offDiagIntegral E f x y` — stated in exactly those words on both
sides (`offDiagOp_inner`, `inner_pvmBorelOp`) — and `eq_offDiagOp_of_inner`
already proved that identity determines the operator.
`PhysProof/Analysis/UnboundedOperator/CalculusIdentification.lean` (s906) holds
the identification and three inherited theorems, all pure kernel, 11 lines of
proof total. road-001 went from four open units to one.

**Why a separate module:** `PVMIntegration.lean` and `OffDiagOperator.lean` are
siblings — both import `SpectralMeasure.lean` and neither imports the other —
so *nothing in the tree could see both calculi at once* until that file
existed. The import graph made the duplication structurally invisible.

**The transfer runs both ways.** `pvmBorelOp` had self-adjointness only for
real symbols; the general adjoint formula existed only on the other line and
came back the other direction as `pvmBorelOp_adjoint`. Two constructions of the
same object prove different theorems about it — which is the argument for
identifying them rather than picking a winner and deleting the loser.

**Open question worth a sweep.** How many other pairs of parallel constructions
sit unidentified for the same reason? A candidate detector: same namespace,
sibling modules, no import edge between them, similar `def` shapes or
characterising lemmas with the same right-hand side.

Related: [[project_road001_calculus_constructed]],
[[feedback_break_the_target_that_discharges_four_things]],
[[inhouse_grep_before_mathlib]], [[sibling_module_before_pricing]].
