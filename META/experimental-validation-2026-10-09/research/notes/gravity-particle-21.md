---
id: gravity-particle-21
title: "Qweak proton weak charge"
url: "https://arxiv.org/abs/1905.08283"
type: note
tags: [physics-validation-expansion]
---

# Qweak proton weak charge

Qweak reports proton weak charge 0.0719±0.0045 from parity-violating electron-proton asymmetry -226.5±9.3 ppb. DOI 10.1038/s41586-018-0096-0. Converting this into a low-energy weak mixing angle requires hadronic and radiative corrections absent from the current running-angle definition.

Evidence kind: **primary_measurement**. Inspection grade: A: quantitative primary abstract. Uncertainty: combined experimental/extraction uncertainty.

Repository declaration: `PhysProof.weinbergAngle_running (scale dependence of sin^2 theta_W)` in `PhysProof/Physics/GUT/CouplingUnification.lean`. Status: new candidate; electroweak observable bridge missing.

Derivation: Related repository declaration: PhysProof.weinbergAngle_running (scale dependence of sin^2 theta_W). Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task. An experiment-specific forward-model derivation was not located; this remains an explicit bridge gap.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Qweak weak charge is inferred using hadronic/radiative corrections; sin^2(theta_W) is not simply (1-Qw)/4 at the stated accuracy. Existing weinbergAngle_running alone does not implement that matching.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
