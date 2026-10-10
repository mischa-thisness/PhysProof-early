---
id: gravity-particle-10
title: "Double Pulsar strong-field tests"
url: "https://arxiv.org/abs/2112.06795"
type: note
tags: [physics-validation-expansion]
---

# Double Pulsar strong-field tests

Original PDF Table V gives GW-emission observed/GR ratio0.999963(63), Shapiro shape1.00009(18), time dilation1.00012(25). The abstract agreement level1.3e-4 is95% confidence and must not be relabeled1-sigma.

Evidence kind: **fit**. Inspection grade: A: primary abstract and timing-table inspection. Uncertainty: Table V bracket uncertainty; 1.3e-4 in abstract is95% test precision.

Repository declaration: `PhysProof.gr_prediction_mem_hulse_taylor_2sigma` in `PhysProof/Validation/CosmologyGravity/PrecisionGRTest.lean`. Status: new candidate; model-to-observable bridge missing.

Derivation: Related repository declaration: PhysProof.gr_prediction_mem_hulse_taylor_2sigma. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task. An experiment-specific forward-model derivation was not located; this remains an explicit bridge gap.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Independent tests in Table V determine masses from the remaining PK parameters. They are independent consistency checks in that sense, not mutually independent random data. Galactic acceleration, Shklovskii correction and spin-down mass loss are essential.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
