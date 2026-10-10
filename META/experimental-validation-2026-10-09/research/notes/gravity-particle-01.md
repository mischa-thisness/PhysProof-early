---
id: gravity-particle-01
title: "LHAASO LIV bounds, version 3"
url: "https://arxiv.org/abs/2402.06009"
type: note
tags: [physics-validation-expansion]
---

# LHAASO LIV bounds, version 3

The current 2026-02-13 v3 abstract gives E_QG,1 > 10 E_Pl and E_QG,2 > 6e-8 E_Pl, both at 95% confidence. DOI 10.1103/PhysRevLett.133.071501. The 12e18 GeV repository number is a weaker bound, not the printed result.

Evidence kind: **primary_measurement**. Inspection grade: A: quantitative primary abstract. Uncertainty: one-sided 95% confidence lower bound.

Repository declaration: `PhysProof.liv_deviation_at_grb_bound_exact` in `PhysProof/Validation/QuantumGravity/LorentzViolationGRBTest.lean`. Status: existing: correction needed.

Derivation: PhysProof.livDispersion_deviation and livDispersion_deviation_antitone derive the fractional speed deficit E/E_QG and monotonic weakening as E_QG grows. Insert the actual lower limit with its95% provenance, not an exact observed mass/energy.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Limit depends on the LIV dispersion and source-emission likelihood model. No detected violation and no quantum-gravity theory is proved. Keep Planck-energy convention explicit.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
