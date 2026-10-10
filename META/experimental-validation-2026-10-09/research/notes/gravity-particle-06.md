---
id: gravity-particle-06
title: "GWTC-2 corrected graviton bound"
url: "https://arxiv.org/abs/2010.14529"
type: note
tags: [physics-validation-expansion]
---

# GWTC-2 corrected graviton bound

The current v3, 10 September 2025, includes the erratum and gives m_g <= 3.09e-23 eV/c^2 at 90% credibility. Journal PRD 103 122002, erratum PRD 112 049902. A limit is not a zero-uncertainty central measurement.

Evidence kind: **fit**. Inspection grade: A: quantitative corrected primary abstract. Uncertainty: one-sided 90% Bayesian credibility upper bound.

Repository declaration: `PhysProof.gravitonDispersion_massless` in `PhysProof/Validation/QuantumGravity/GravitonDispersionTest.lean`. Status: existing: correction needed.

Derivation: gravitonDispersion_massless proves that the defined dispersion recovers speed1 at m_g=0. A one-sided bound containing0 is compatible with that point but does not prove it; use a typed upper-limit object.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: The erratum changes a numerical bound but not a derivation. GWTC-2 and GWTC-3 overlap substantially and cannot be counted as statistically independent experiments.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
