---
id: gravity-particle-19
title: "Corrected LEP light-neutrino count"
url: "https://arxiv.org/abs/1912.02067v2"
type: note
tags: [physics-validation-expansion]
---

# Corrected LEP light-neutrino count

Janot and Jadach obtain N_nu=2.9963±0.0074 after a revised Bhabha prediction and luminosity corrections. The correction is to the existing LEP dataset, not a new collider experiment. DOI 10.1016/j.physletb.2020.135319. Corrected numerical count is already present in ChargeAndUnitarityTest.

Evidence kind: **fit**. Inspection grade: A: quantitative primary abstract. Uncertainty: fit uncertainty.

Repository declaration: `PhysProof.uniquelyThreeLightSpecies / lepNeutrinoCountDischarge` in `PhysProof/Validation/ParticlePhysics/NeutrinoTest.lean`. Status: existing corrected analysis.

Derivation: Related repository declaration: PhysProof.uniquelyThreeLightSpecies / lepNeutrinoCountDischarge. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Corrected analysis reuses LEP events and depends on Standard Model Z widths and luminosity calculations. N_nu means accessible light active Z-coupled species; it does not prove there are exactly three neutrinos of every possible type.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
