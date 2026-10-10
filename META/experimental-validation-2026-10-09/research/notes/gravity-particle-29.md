---
id: gravity-particle-29
title: "Bali static potentials and string scale"
url: "https://arxiv.org/abs/hep-lat/0003012"
type: note
tags: [physics-validation-expansion]
---

# Bali static potentials and string scale

TableVII gives sqrt(sigma)r0=1.133(+11/-8) at physical sea-quark mass; the paragraph gives about 445 MeV with two sea quarks and about 460 MeV quenched, using r0≈0.5 fm. It quotes external Regge estimate 429±2 MeV. It does not support 440±10 MeV as its own measurement.

Evidence kind: **lattice_computation**. Inspection grade: A: original PDF Table VII and paragraph inspected. Uncertainty: scale-setting convention plus lattice fit; 440±10 unsupported.

Repository declaration: `PhysProof.Constructive.stringTension / creutzRatio_areaLaw / areaLaw_implies_confinement / perimeterLaw_creutzRatio_zero` in `PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean`. Status: existing citation defect.

Derivation: Related repository declaration: PhysProof.Constructive.stringTension / creutzRatio_areaLaw / areaLaw_implies_confinement / perimeterLaw_creutzRatio_zero. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task. Numerical/analogue evidence cannot discharge a continuum-existence or spacetime axiom.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: The currently encoded440±10 MeV is unsupported by this source. 445 and460 MeV are scale-dependent estimates, not published errors around440. Retain dimensional vs dimensionless string-tension distinctions.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
