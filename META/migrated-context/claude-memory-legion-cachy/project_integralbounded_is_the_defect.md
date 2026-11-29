---
name: integralbounded_is_the_defect
description: "s803/s804 — TWO false axioms now trace to one definition: integralBounded's left-endpoint dyadic-Riemann reading. The defect is the definition, not the axioms, and the two repairs are one migration."
metadata: 
  node_type: memory
  type: project
  originSessionId: 75006270-e685-4e41-86e0-2397cdd09a3d
  modified: 2026-08-12T02:19:42.115Z
---

**The pattern that took two sessions to see.** `weighted_stepFun_L2_convergence`
(refuted s800/s801) and `integralBounded_indicatorBdd_tendsto_axiom` (refuted
s803, landed in-tree s804) are not two independent bad axioms. Both are
statements *about* `PhysProof.ProjectionValuedMeasure.integralBounded`, whose
definition reads a PVM integral as a **left-endpoint dyadic Riemann sum**
(`stepApprox`, sample points `k/2ⁿ`). Both refutations exploit the same gap:
**Riemann ≠ Borel**, and the sample points are chosen before the symbol's bad
point is known.

Carrier sets confirm it: the `indicatorBdd` axiom's carriers are a **strict
subset** of `weighted_stepFun`'s (set-difference computed empty). So it is
**one migration with one destination** — the clamp/Borel-grade chain in
`ClampedIntegral.lean`, already certified free of both by
`PVMIntegrationAxiomAudit.lean` — not two repairs. Priced against
`prop-2026-08-08-005`, which should be read as ~116 carriers across two axioms
rather than 54 across one.

**The canonical countermodel, reusable.** `H = ℂ`, point-mass PVM at `1/3`,
symbol `f t = |t − 1/3|⁻¹`. `1/3` is not dyadic, so every refinement samples
near it and never at it; `‖f‖` exceeds any bound there; the indicator truncates
to `0`; every other cell has projection `0`. Landed as
`ProjectionValuedMeasure.IndicatorBddRefutation` in `PVMIntegration.lean`.

Three things that made it survive adversarial review, worth copying:

1. **An axiom-clean core.** `dyadic_reading_refuted` mentions only `stepApprox`
   and `indicatorBdd`, never `integralBounded`, so it prints
   `[propext, Classical.choice, Quot.sound]`. Without this the refutation is
   worthless: `integralBounded`'s *definition* already carries the s800-refuted
   axiom, so every statement naming it derives `False` for free. **Any future
   refutation in this area must carry a core that avoids `integralBounded`.**
2. **Positive controls.** `control_const_one` (constant symbol → identity) and
   `control_bad_nonzero` (the *same* symbol → 1 at a coarser level) prove the
   countermodel machine is alive. A collapse-to-zero on a dead PVM would prove
   nothing, and this is the check the first auditor skipped.
3. **Non-vacuity witness** for the clean core's hypothesis (`IbW_spec`).

**A disposition is a claim.** The 2026-08-06 audit had marked this axiom
"⚠ JUNK-ENTANGLED … neither provable nor refutable" because `limUnder`
totalises diverging limits. Sound reasoning, false conclusion: at the
countermodel the approximations *converge*, so `limUnder` returns a genuine
limit. "Unfalsifiable" went five days unfalsified because it reads like a
finding rather than a hypothesis. Cf. [[refutation_needs_a_tripwire]],
[[stated_reasons_are_the_target]].

Related: [[axiom_carriers_instrument]] (the corrected 82), [[false_axiom_class]].
