---
id: qa-gaudenzi2018
title: "Quantum-enhanced Landauer erasure and storage (arXiv v2 title; published as 'Quantum Landauer erasure with a molecular nanomagnet'; publisher page cookie-walled, DOI redirect confirmed)"
url: https://arxiv.org/abs/1703.04607
type: note
tags: [physics-validation-expansion]
---

Primary full paper reports W=(1.1828±.3322)×10^-16 erg/molecule, compared with kBT ln2=.9570×10^-16 erg/bit at 1 K. The ratio is 1.23594566±.34712644. Appendix D explicitly propagates normally modeled standard deviations from susceptibility means and molecule-number calibration, and combines work uncertainties in quadrature. This supports a one-standard-deviation interpretation of the propagated work error. The model treats each Fe8 molecule as one effective spin bit. The paper's speed comparison includes extrapolated relaxation times; separate those inferred quantities from work measurements.

Repository bridge: `PhysProof.landauer_unit_matches_derived` in `PhysProof/Targets/DigitalPhysicsBootstrap.lean`. PhysProof.landauer_unit_matches_derived; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: Mean full-erasure work significantly below kBT ln2 with all law premises and reservoirs accounted for; individual trajectories or an error bar crossing the floor are not violations.

Evidence: value-verified; kind primary_measurement; uncertainty propagated_standard_deviation.

Inspected primary extraction: `research/temp/quantum-primary/1703.04607.txt` (source PDF stored alongside).
