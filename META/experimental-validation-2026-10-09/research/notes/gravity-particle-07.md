---
id: gravity-particle-07
title: "Fermi GRB vacuum-dispersion limits"
url: "https://arxiv.org/abs/1305.3463"
type: note
tags: [physics-validation-expansion]
---

# Fermi GRB vacuum-dispersion limits

The abstract describes four Fermi-LAT bursts, three complementary dispersion techniques, and conservative treatment of intrinsic spectral evolution. Its 7.6 E_Pl bound requires the specific no-intrinsic-dispersion subluminal model; that numerical paragraph was not independently reread in this pass.

Evidence kind: **fit**. Inspection grade: B: primary abstract inspected; numeric detail pending. Uncertainty: 95% lower limit conditional on source-emission assumptions.

Repository declaration: `PhysProof.livDispersion_deviation_antitone` in `PhysProof/Validation/QuantumGravity/LorentzViolationGRBTest.lean`. Status: candidate; numeric detail pending.

Derivation: Related repository declaration: PhysProof.livDispersion_deviation_antitone. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: The strongest numerical bound in the prior queue was not reread. Source-intrinsic dispersion assumptions distinguish robust and no-intrinsic-dispersion limits.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
