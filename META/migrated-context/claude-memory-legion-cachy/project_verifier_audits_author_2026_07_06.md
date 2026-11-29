---
name: project_verifier_audits_author_2026_07_06
description: "s710/hb428 — run a read-only reconcile fleet IN FRONT OF serial landing (not just after); it audits the AUTHOR, catching honesty defects (mislabels, bound-swaps, decorative locks, loose bands) that typecheck and aren't attempt-count, so no build or ranker sees them"
metadata: 
  node_type: memory
  type: project
  originSessionId: 5b873e6a-bec2-473e-9d33-2f5e38e3805c
---

**s710, 2026-07-06 (hb 428).** A read-only per-candidate reconcile+design fleet
placed **in front of** serial in-main landing (not just as a post-hoc audit) is
the single lens under which **author-introduced honesty defects** are visible.
They typecheck (the build misses them) and they aren't attempt-count (the ranker
misses them). In pass 25 the fleet caught four such defects, one of them my OWN
same-session batch-1 commit:

1. A false label baked into a theorem **NAME** —
   `m87_bh_mass_consistent_with_dynamics_window`, where the `[4,10]` bracket
   *excludes* the gas-dynamics value the name invokes (renamed `_estimate_bracket`).
2. A queue sketch to **swap** a closed bound for an open one that would have
   *widened* a falsifier + blinded the `Set.Icc`-only bound-widening ratchet +
   contradicted a published paper → landed an **additive** companion instead.
3. A "band lock" whose statement never referenced the band (decorative) → tightened
   to a 2-conjunct lock that actually binds.
4. A tolerance too loose to catch the atom-vs-nucleus confusion it advertised →
   tightened + **flip-verified** (the wrong value fails at build).

**Why this is durable, not a one-off:** it generalizes hb 420 ("the kernel
disciplines the number; an adversarial reader disciplines the story") from *audit
the tree* to *audit the author, live, before the ink dries*. The failure mode it
guards is intrinsic: an honest-scope defect always typechecks, so the only gate
that catches it is a reader.

**How to apply:** for any landing pass over a queue of measured/asserted claims,
run the read-only fleet FIRST (done-status per-file + honesty/non-degeneracy +
hb-417 flip-test + ready-to-apply spec anchored on an existing sibling), THEN land
serial in main (worktree agents have no oleans — [[project_workflow_completion_is_salvage_unit]]).
Overlapping the fleet's recon with building the top candidates you've reconciled
yourself is efficient, BUT it let a mislabel reach a commit in s710 — so for any
candidate whose honesty scope is non-obvious (a NAME that asserts provenance, a
bound-swap, a "matches" claim), **wait for the fleet's spec before committing**.

**Hypothesis (logged, MEASURE later):** the fleet-in-front pattern catches
author-side defects at a rate justifying its cost. **Falsifier:** over the next 5
passes using it, the fleet returns only done-status confirmations and zero
author-side corrections.

See [[project_validation_physics_derivation_2026_06_19]] (the pass-25 instance),
[[feedback_workflow_synthesis_fail_closed]], [[project_narrative_audit]] (the
prose-vs-source auditor this generalizes).
