---
id: gravity-particle-11
title: "Galileo redshift: Delva analysis"
url: "https://arxiv.org/abs/1812.03711"
type: note
tags: [physics-validation-expansion]
---

# Galileo redshift: Delva analysis

Using 1008 days of two accidentally eccentric Galileo satellites, Delva et al. infer fractional gravitational-redshift deviation (+0.19±2.48)e-5 at one sigma. DOI 10.1103/PhysRevLett.121.231101. This measures local position invariance, not COW neutron phase.

Evidence kind: **primary_measurement**. Inspection grade: A: quantitative primary abstract. Uncertainty: 1 sigma.

Repository declaration: `PhysProof.cow_neutron_phase_ep_deficit_falsified` in `PhysProof/Validation/CosmologyGravity/NeutronInterferometryTest.lean`. Status: new candidate; redshift bridge missing.

Derivation: Related repository declaration: PhysProof.cow_neutron_phase_ep_deficit_falsified. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task. An experiment-specific forward-model derivation was not located; this remains an explicit bridge gap.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: The same two satellites also occur in Herrmann analysis. Do not combine the analyses as independent experiments; no neutron-phase observable is measured.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
