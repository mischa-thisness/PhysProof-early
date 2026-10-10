---
id: gravity-particle-30
title: "BASE antiproton-proton charge-mass ratio"
url: "https://arxiv.org/abs/2311.16006"
type: note
tags: [physics-validation-expansion]
---

# BASE antiproton-proton charge-mass ratio

The author preprint arXiv:2311.16006 gives -(q/m)_p/(q/m)_pbar = 1.000000000003(16). The queue describes the inverse ratio with the same +3e-12 sign. This reciprocal convention requires audit: inverse deviation is approximately -3e-12, although both intervals contain zero. The experiment measures q/m, not mass alone.

Evidence kind: **primary_measurement**. Inspection grade: A: quantitative primary author preprint. Uncertainty: fractional error 16 parts per trillion.

Repository declaration: `PhysProof.cpt_implies_equal_masses / cpt_implies_equal_masses_unconditional / cplear_mass_test_bound` in `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean`. Status: existing record; reciprocal/sign convention audit.

Derivation: Related repository declaration: PhysProof.cpt_implies_equal_masses / cpt_implies_equal_masses_unconditional / cplear_mass_test_bound. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: The quotient convention must match the primary source; inverse ratio reverses the tiny central deviation to first order. q/m agreement does not separately prove charge or mass equality. CPT structural premises remain mathematical assumptions.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
