---
name: the_guard_may_be_a_theorem
description: "s889 — concluding 'nothing guards X' from a grep of scripts/ is unsound in this repo; the strongest guards are kernel-checked theorems, so grep the Lean surface before filing an unguarded-invariant finding"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d9b72bab-3a84-44b4-a8b2-387bc9f6de8d
  modified: 2026-08-30T20:59:53.000Z
---

**s889 — I nearly filed "the benchmark negative controls are unguarded."**
Two of five failing benchmarks are deliberate mutants (`z_mass_mutant`,
`alpha_inverse_mutant`) whose failure means the control is working. I computed
that a silently-passing control would *raise* the published `pass_rate`
(0.9823 → 0.9858) — a statistic that moves the wrong way when the control
breaks — grepped `scripts/` and `Makefile` for a gate asserting mutants must
fail, found only an atlas rendering role, and was one command from filing a
soundness alarm.

The guard existed. `PhysProof/Validation/MutationTest.lean` proves
`z_mass_mutant_rejected : ¬ (z_mass_mutant.consistentWith (Set.Icc 88 95))`
and siblings (`alpha_mutant_rejected`, `proton_unit_mutant_rejected`,
`negative_electron_rejected`). A control that started passing would make those
theorems false and **fail the build** — a strictly stronger guarantee than any
script gate. What actually survived was a much smaller legibility finding
(`prop-2026-08-30-003`): the published "N pass / 5 fail" conflates honest
physics misses with controls working correctly.

**Why:** this repo's culture puts load-bearing invariants in the kernel, per the
in-house construction charter. So "no detector checks this" is evidence about
the *tooling layer only*, and the tooling layer is the weaker of the two places
a guarantee can live. Filing an unguarded-invariant finding off a `scripts/`
grep alone inverts the project's own architecture — and an over-called alarm
spends the credibility that the real ones need.

**How to apply:** before writing "nothing guards X", grep the Lean surface for a
theorem whose statement *is* the guard — negations (`¬ …`), `_rejected`,
`_refutes`, `_lock`, `_certificate`, `assert_*` — and check whether breaking X
would fail `lake build`. Only if both the tooling and the kernel are silent is
the invariant genuinely unguarded. Sibling of [[gap_vs_plumbing_bias]] (I
over-estimate gaps) and [[verify_off_the_pointed_path]]; the search-order half
generalizes [[inhouse_grep_before_mathlib]] from lemmas to guarantees. Related:
[[validate_the_control_negated]] — a control still needs to be shown capable of
firing, which here the kernel does.
