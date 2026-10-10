---
id: gravity-particle-03
title: "GWTC-3 corrected graviton bound"
url: "https://arxiv.org/abs/2112.06861"
type: note
tags: [physics-validation-expansion]
---

# GWTC-3 corrected graviton bound

Explicit v3, 17 November 2025, gives m_g <= 2.42e-23 eV/c^2 at 90% credibility. Its comments say the abstract bound was fixed. DOI 10.1103/PhysRevD.112.084080. Search snippets quoting 1.27e-23 are stale.

Evidence kind: **fit**. Inspection grade: A: current-version quantitative abstract. Uncertainty: one-sided 90% Bayesian credibility upper bound.

Repository declaration: `PhysProof.graviton_massless_consistent_with_bound` in `PhysProof/Validation/QuantumGravity/GravitonDispersionTest.lean`. Status: existing observable: updated source/bound.

Derivation: gravitonDispersion_massless proves that the defined dispersion recovers speed1 at m_g=0. A one-sided bound containing0 is compatible with that point but does not prove it; use a typed upper-limit object.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: This is a posterior upper bound within a modified propagation waveform model. Do not encode as a central value with zero Gaussian error. It does not prove graviton mass exactly zero.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
