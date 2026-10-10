---
id: gravity-particle-04
title: "GW250114 black-hole masses and area law"
url: "https://arxiv.org/abs/2509.08054"
type: note
tags: [physics-validation-expansion]
---

# GW250114 black-hole masses and area law

The paper reports primary mass 33.6 +1.2/-0.8 solar masses and secondary mass 32.2 +0.8/-1.3 solar masses, spins <=0.26 at 90% credibility. Independent cuts before/after merger support area increase. These values are already registered in GW250114MassesTest and ringdown tests.

Evidence kind: **fit**. Inspection grade: A: quantitative primary abstract. Uncertainty: asymmetric 90% credible intervals.

Repository declaration: `PhysProof.gw250114InitialAreaTest_consistent` in `PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean`. Status: existing: do not recount.

Derivation: Related repository declaration: PhysProof.gw250114InitialAreaTest_consistent. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Masses and areas are waveform-model inferences. Mass/spin posterior correlations and separate pre/post cuts matter; rectangular error boxes are conservative arithmetic only. No population universality follows.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
