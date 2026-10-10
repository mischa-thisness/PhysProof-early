---
id: gravity-particle-25
title: "BMW ab-initio light-hadron masses"
url: "https://arxiv.org/abs/0906.3599"
type: note
tags: [physics-validation-expansion]
---

# BMW ab-initio light-hadron masses

Table1 gives nucleon mass 0.936(25)(22) GeV with Xi scale setting and 0.953(29)(19) with Omega scale setting, compared with 0.939 experiment. Pion and kaon inputs fix quark masses and Xi/Omega sets the scale. This is full QCD with quarks, distinct from pure Yang-Mills.

Evidence kind: **lattice_computation**. Inspection grade: A: original PDF Table 1 inspected. Uncertainty: separate statistical/systematic; quadrature 0.0333 GeV is an analyst transformation.

Repository declaration: `PhysProof.confinement_implies_stable_hadrons / proton_mass_supports_gap` in `PhysProof/Targets/SpectralGapHierarchy.lean`. Status: new lattice consistency record; does not prove pure-YM gap.

Derivation: Related repository declaration: PhysProof.confinement_implies_stable_hadrons / proton_mass_supports_gap. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task. Numerical/analogue evidence cannot discharge a continuum-existence or spacetime axiom.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Full QCD with quarks differs from pure Yang-Mills. Xi/Omega scale and pion/kaon mass inputs are calibration, not extra held-out predictions. Two scale choices are correlated alternatives.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
