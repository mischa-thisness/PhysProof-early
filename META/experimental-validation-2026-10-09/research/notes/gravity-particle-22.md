---
id: gravity-particle-22
title: "FLAG 2021 strong coupling"
url: "https://arxiv.org/abs/2111.09849"
type: note
tags: [physics-validation-expansion]
---

# FLAG 2021 strong coupling

FLAG gives alpha_MS^(5)(M_Z)=0.1184(8), Eq.396; section 9.11 combines lattice determinations with systematic-quality criteria. This is a lattice-based compilation, not an independent scattering experiment. The dimensionless normalization is fitted; positivity of a beta coefficient does not derive it.

Evidence kind: **compilation**. Inspection grade: A: original PDF equation 396 inspected. Uncertainty: compiled lattice uncertainty.

Repository declaration: `PhysProof.Constructive.betaCoefficient_SUN_pos (lattice vs. world-average alpha_s consistency)` in `PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean`. Status: new compilation candidate; do not count as independent experiment.

Derivation: Related repository declaration: PhysProof.Constructive.betaCoefficient_SUN_pos (lattice vs. world-average alpha_s consistency). Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: FLAG averages calculations, with overlapping ensembles/inputs possible. alpha_s normalization is empirical; betaCoefficient_SUN_pos gives asymptotic-freedom sign under pure gauge assumptions but not the fitted value.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
