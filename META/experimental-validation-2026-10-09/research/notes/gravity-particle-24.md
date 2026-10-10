---
id: gravity-particle-24
title: "Continuum SU3 glueball spectrum"
url: "https://arxiv.org/abs/2007.06422"
type: note
tags: [physics-validation-expansion]
---

# Continuum SU3 glueball spectrum

Table17 gives m0++/sqrt(sigma)=3.405(21), m2++/sqrt(sigma)=4.894(22), m0-+/sqrt(sigma)=5.276(45), and r0 sqrt(sigma)=1.160(6). Eq9 sets sqrt(sigma)=485(6) MeV using its chosen r0. This single-source ratio lies below the existing lower band 3.5 even at three quoted errors.

Evidence kind: **lattice_computation**. Inspection grade: A: original PDF Table 17 inspected. Uncertainty: continuum-extrapolated lattice statistical/systematic error; scale conversion conditional.

Repository declaration: `PhysProof.WightmanTheory.hasMassGap (lattice side: areaLaw / stringTension)` in `PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean`. Status: new lattice record and contradiction to current mixed-scale band.

Derivation: Related repository declaration: PhysProof.WightmanTheory.hasMassGap (lattice side: areaLaw / stringTension). Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task. Numerical/analogue evidence cannot discharge a continuum-existence or spacetime axiom.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Pure gauge numerical continuum extrapolation is not experimental observation and is not a constructive Wightman existence proof. Scale choices differ from full QCD. Old mixed-source ratio cannot be called a derived theoretical prediction.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
