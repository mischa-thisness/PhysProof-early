---
name: purity_is_not_compatibility
description: "**s838** — a correct collectAxioms pre-flight priced a migration that was not executable; the replacement was pure AND abelian-only. Compare BINDERS, not just axiom closures."
metadata: 
  node_type: memory
  type: project
  originSessionId: 792ed26c-3065-4a9c-b0ce-165663fe2d4f
  modified: 2026-08-13T21:33:44.114Z
---

**s838, executing `prop-2026-08-08-003` (the horizontalLift ODE axiom pair).**

The s837 pre-flight ran `collectAxioms` on four premises and got four honest
PURE KERNEL verdicts. Every measurement was correct. The plan built on them —
"Stage 1: re-found `horizontalLift_exists` on `horizontalLift_deriv_existence`,
one hypothesis strengthened" — was still not executable, and the reason is a
statement fact discoverable in one command.

**`collectAxioms` answers *is this proved, and on what*. It cannot answer *is
this a theorem about the same objects*.** Printing `#check @old` next to
`#check @new` found **six** differences behind a plan that named one. The
load-bearing one: the replacement is stated only at `G := Multiplicative E` for
`E` a normed real vector space, and `CommGroup (Multiplicative E)` is found by
`inferInstance` — so the whole s799 replacement surface is an **abelian**-gauge-group
result, while the axioms it replaces quantify over an arbitrary topological
group. Yang-Mills needs `SU(N)`, non-abelian for `N ≥ 2`.

**Why:** purity and compatibility are orthogonal. A successor can be flawlessly
proved, pure-kernel, and about a strictly smaller world. Nothing in the honesty
machinery reads *what a theorem quantifies over* — every detector reads proof
bodies, axiom closures, or statement shapes — so a grade narrowing passes every
gate the project has and survives in prose as "the complete replacement surface."

**How to apply:** before pricing any "the successor is proved, migrate the
consumers" item, print both signatures and read for **binder changes**, not
hypothesis count. Two tells:
- a type class the old statement did not have becoming derivable from the new
  one (`inferInstance` succeeding where it should not) means the new statement
  is about a smaller world, and it will NOT show up in a hypothesis-by-hypothesis
  diff;
- new *analytic* hypotheses (bounds, continuity, completeness) arriving in a
  bundle usually mean the replacement moved to a different mathematical setting,
  not that it got slightly stronger.

Logged as `pexp-838-01`, metric `migration_grade_mismatch`, recheck ~s841.
Falsifier: the next three migration-shaped proposals all turn out
grade-compatible, so the check finds nothing and costs filing effort.

Related: [[stated_reasons_are_the_target]] (an in-plan justification never
executed — same family, different mechanism: there the reason was false, here
the measurement was true and the *inference from it* overreached),
[[narrative_unit_is_not_closure_unit]], [[refuted_axiom_has_no_bucket]].
