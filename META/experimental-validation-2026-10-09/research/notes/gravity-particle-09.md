---
id: gravity-particle-09
title: "Gravity Probe B final precession"
url: "https://arxiv.org/abs/1105.3456"
type: note
tags: [physics-validation-expansion]
---

# Gravity Probe B final precession

Geodetic drift is -6601.8±18.3 mas/year versus GR -6606.1; frame dragging is -37.2±7.2 mas/year versus -39.2. Four cryogenic gyroscopes were analyzed. DOI 10.1103/PhysRevLett.106.221101.

Evidence kind: **primary_measurement**. Inspection grade: A: quantitative primary abstract. Uncertainty: reported symmetric uncertainty.

Repository declaration: `PhysProof.gr_prediction_mem_ppn_gamma_interval` in `PhysProof/Validation/CosmologyGravity/PrecisionGRTest.lean`. Status: new candidate; precession derivation absent.

Derivation: Related repository declaration: PhysProof.gr_prediction_mem_ppn_gamma_interval. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task. An experiment-specific forward-model derivation was not located; this remains an explicit bridge gap.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Precession is a model-dependent observable with spacecraft-systematics calibration. The repository PPN gamma interval theorem is not a derivation of gyroscope drift.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
