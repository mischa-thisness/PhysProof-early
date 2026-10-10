---
id: gravity-particle-12
title: "Galileo redshift: Herrmann analysis"
url: "https://arxiv.org/abs/1812.09161"
type: note
tags: [physics-validation-expansion]
---

# Galileo redshift: Herrmann analysis

The gravitational-only violation parameter is alpha_rs=(4.5±3.1)e-5. Their joint redshift-plus-Doppler convention is a different observable: pooled alpha=(-0.9±1.4)e-5, with individual clock results -2.9±1.4, 0.3±1.9 and 2.2±1.6 in 1e-5. Do not average against Delva without shared-data covariance.

Evidence kind: **primary_measurement**. Inspection grade: A: original PDF conclusion and Table II inspected. Uncertainty: reported combined uncertainties; component distributions differ.

Repository declaration: `PhysProof.cow_neutron_phase_ep_deficit_falsified` in `PhysProof/Validation/CosmologyGravity/NeutronInterferometryTest.lean`. Status: new analysis of overlapping Galileo dataset.

Derivation: Related repository declaration: PhysProof.cow_neutron_phase_ep_deficit_falsified. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task. An experiment-specific forward-model derivation was not located; this remains an explicit bridge gap.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: alpha_rs and joint redshift/Doppler alpha are different parameter definitions. The same satellites overlap Delva data; likelihood and shared systematic correlations are needed for a combination.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
