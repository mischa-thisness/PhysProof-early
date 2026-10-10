---
id: gravity-particle-05
title: "LHAASO photons beyond 10 TeV"
url: "https://arxiv.org/abs/2310.08845"
type: note
tags: [physics-validation-expansion]
---

# LHAASO photons beyond 10 TeV

The abstract reports gamma rays up to 13 TeV, more than 140 photons above 3 TeV from 230 to 900 seconds, and redshift z=0.151. DOI 10.1126/sciadv.adj2778. This is the photon-observation paper, not the separate time-of-flight LIV-bound analysis. The prior ±2 TeV event uncertainty was not reread here.

Evidence kind: **primary_measurement**. Inspection grade: A: quantitative primary abstract. Uncertainty: event-energy uncertainty not independently reverified.

Repository declaration: `PhysProof.livDispersion_deviation` in `PhysProof/Validation/QuantumGravity/LorentzViolationGRBTest.lean`. Status: existing: observed photons distinct from inferred LIV bound.

Derivation: Related repository declaration: PhysProof.livDispersion_deviation. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: The photon observation does not itself establish a particular LIV energy bound. EBL absorption, intrinsic spectrum, energy response and emission timing are different uncertainties.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
