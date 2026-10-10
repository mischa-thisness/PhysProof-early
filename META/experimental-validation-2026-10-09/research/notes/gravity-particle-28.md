---
id: gravity-particle-28
title: "Chen glueball spectrum"
url: "https://arxiv.org/abs/hep-lat/0510074"
type: note
tags: [physics-validation-expansion]
---

# Chen glueball spectrum

The continuum table gives 0++=1710(50)(80), 2++=2390(30)(120), 0-+=2560(35)(120) MeV under r0 inverse 410 MeV scale setting. These are quenched lattice states. Real scalar mesons can mix with quark states; observing their positive masses does not construct a continuum Wightman theory.

Evidence kind: **lattice_computation**. Inspection grade: A: original PDF continuum table inspected. Uncertainty: two quoted lattice/scale errors; 94 MeV is rounded quadrature.

Repository declaration: `PhysProof.WightmanTheory.hasMassGap / yang_mills_existence_and_mass_gap / yang_mills_existence_and_mass_gap_unconditional` in `PhysProof/Targets/YangMillsMassGap.lean`. Status: existing lattice record.

Derivation: Related repository declaration: PhysProof.WightmanTheory.hasMassGap / yang_mills_existence_and_mass_gap / yang_mills_existence_and_mass_gap_unconditional. Source-to-declaration mapping is a research lead. No fresh kernel dependency certificate was produced by this source-inspection task. Numerical/analogue evidence cannot discharge a continuum-existence or spacetime axiom.

Falsifier: A pre-specified alternative forward model whose predicted observable confidence region is incompatible with the source likelihood after nuisance parameters and correlations are handled. Interval non-membership alone is an arithmetic diagnostic, not automatic statistical rejection.

Limitations: Quenched lattice glueballs are not unambiguous identified experimental mesons; scalar mixing matters. Error components and scale setting are explicit. Positive lattice masses cannot discharge continuum construction axioms.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.
