---
name: refuted_axiom_has_no_bucket
description: "s826 — a theorem whose closure contains a KNOWN-REFUTED axiom is `genuine` to every detector the project runs, and warrants nothing. There is no bucket for warrant-empty, on either the theorem side or the axiom side."
metadata: 
  node_type: memory
  type: project
  originSessionId: 2f083237-1403-4f48-87bc-5d6a83a796f5
  modified: 2026-08-12T16:20:46.870Z
---

**The gap.** When a theorem's transitive axiom closure contains an axiom this
project has itself **refuted** (`weighted_stepFun_L2_convergence`,
`constructive_yang_mills_existence_axiom`,
`integralBounded_indicatorBdd_tendsto_axiom`,
`constructSpectralPVM_domain_scalarMeasure_axiom`, …), the theorem establishes
**nothing** — the same inconsistent premise yields its negation. Every
instrument reads it as a proof anyway:

- `assert_no_sorry` — passes (no `sorryAx`).
- `assert_pure_kernel` — fails, but only tells you *which* axioms, never that
  one of them is known-false.
- `detect-axiom-discharge` — passes (the body does real work).
- `classify-proof-kind` — returns **`genuine`**.
- `.sorry-db` `proof_kind` — has no slot meaning *warrant-empty*.

**Why the existing buckets don't reach it.** `vacuous` means proved from a
false *hypothesis in the statement*; the classifier never inspects the closure.
`axiom-discharged` means the body IS an axiom invocation. Neither describes
"the proof is fine and the ground it stands on is known to be false."

**The same hole on the axiom side** (s822): `.axiom-stratification.json`'s
levels L2–L5 have no value meaning *known false*, so `make stratification`
still reports `weighted_stepFun_L2_convergence` as Mathlib-debt. Two surfaces,
one missing concept, answered in prose both times.

**How s826 hit it.** Proved `spectralLaplace = spectralLaplaceC` and wrote a
docstring saying it made deleting the old chain "provably content-preserving."
`#print axioms` showed it carried the refuted axiom. The theorem was correct
and the sentence was false: **an equality inherited from a refutation is not
evidence.** `assert_axiom_carriers_confined` then flagged all three such
theorems as NEW carriers, and the honest answer to that gate was **deletion,
not acknowledgement** — acknowledging them would have grown a suppression list
with declarations that establish nothing (the s788 one-sided-guard decay).

**What to build.** `prop-2026-08-12-012` has been scoped as a *prose* linter
(finding "Mathlib-debt" language describing a refuted axiom; s826 re-measured
that at 20 lines across 21 files, unrepaired since s822). That is the smaller
half. The instrument wants: a **registry of known-refuted axioms** (the
refutation theorems already exist in-tree and name them) plus a **closure
check** over every declaration, flagging Lean first and prose second.

**The reflex until it exists.** After `#print axioms`, do not stop at "which
axioms" — check the list against the refuted set. A red `assert_pure_kernel` is
information; a green `assert_no_sorry` on an impure declaration is not.

Related: [[wickrotation_two_chains]], [[refutation_needs_a_tripwire]],
[[integralbounded_is_the_defect]], [[axiom_set_consistency_is_unchecked]],
[[axiom_carriers_instrument]], [[red_gate_asks_which_side_is_wrong]].
