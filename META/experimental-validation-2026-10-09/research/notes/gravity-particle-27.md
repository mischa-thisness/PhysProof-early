---
id: gravity-particle-27
title: "Super-K proton decay partial-lifetime limit"
url: "https://arxiv.org/abs/2010.16098"
type: note
tags: [physics-validation-expansion]
---

# Super-K proton decay partial-lifetime limit

The 450 kiloton-year search finds no e+pi0 candidates and one mu+pi0 candidate compatible with background. Limits tau/B(e+pi0)>2.4e34 years and tau/B(mu+pi0)>1.6e34 years are at 90% confidence. A partial lifetime includes its branching fraction.

Evidence kind: **primary_measurement**. Inspection grade: A: quantitative primary abstract. Uncertainty: one-sided 90% confidence lower bound.

Repository declaration: `PhysProof.protonLifetime_from_gut / GeorgiGlashow.protonLifetime_scaling / protonLifetime_scaling_eq_from_gut` in `PhysProof/Physics/GUT/CouplingUnification.lean`. Status: existing e+pi0; mu+pi0 separately available.

Derivation: Related repository declaration: PhysProof.protonLifetime_from_gut / GeorgiGlashow.protonLifetime_scaling / protonLifetime_scaling_eq_from_gut. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Bound is on partial lifetime tau/branching fraction, not directly total proton lifetime. Searches have channel-dependent efficiency and background. A GUT scale exclusion also needs matrix-element and operator assumptions.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
