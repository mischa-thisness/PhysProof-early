---
id: gravity-particle-26
title: "ATLAS Higgs coupling map"
url: "https://arxiv.org/abs/2207.00092"
type: note
tags: [physics-validation-expansion]
---

# ATLAS Higgs coupling map

The two-parameter fit gives kappa_V=1.035±0.031 and kappa_F=0.95±0.05, with positive correlation 39%. It assumes no invisible/undetected Higgs decays and positive relative coupling sign. Exact kappa=1 is an SM prediction only under that fit framework.

Evidence kind: **fit**. Inspection grade: A: original PDF combined-fit paragraph inspected. Uncertainty: conditional joint-fit errors; covariance 39%.

Repository declaration: `PhysProof.higgsVev_derived (SM Higgs couplings g_hVV = 2 m_V^2 / v)` in `PhysProof/Validation/ParticlePhysics/HiggsTest.lean`. Status: new candidate; coupling derivation absent.

Derivation: Related repository declaration: PhysProof.higgsVev_derived (SM Higgs couplings g_hVV = 2 m_V^2 / v). Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task. An experiment-specific forward-model derivation was not located; this remains an explicit bridge gap.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Assumptions on invisible decays, loop couplings and signs define the fit. kappa_V and kappa_F are correlated. The in-repo derived v and lambda are insufficient to claim derived coupling-modifier predictions.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
