---
id: qa-erven2014
title: "Experimental three-photon quantum nonlocality under strict locality conditions"
url: https://arxiv.org/abs/1309.1379
type: note
tags: [physics-validation-expansion]
---

Primary arXiv full text and published DOI association verified. Figure 2 and main text report M=2.77±0.08 from 2,472 four-fold coincidence events, with 1,232 used for the four Mermin correlations. Exact uncertainty quote: “Error bars represent one standard deviation based on Poisson statistics.” Strict locality and freedom-of-choice timing conditions are addressed; detection/fair-sampling assumptions remain. Appendix Table III retains greater precision, 2.7720±0.0824. Use one precision consistently. The existing concrete Pauli Mermin operator has norm 4 and deterministic local assignments have ceiling 2. These are appropriate derivation links, while transferring the operator statement to detected correlations additionally requires the measurement model and sampling assumptions.

Repository bridge: `PhysProof.Quantum.MerminGHZ.mermin_lhv_le_two` in `PhysProof/Physics/Quantum/MerminGHZ.lean`. PhysProof.Quantum.MerminGHZ.mermin_lhv_le_two (lower edge) + PhysProof.Quantum.MerminGHZ.norm_merminOp_eq_four / mermin_ghz_value (upper edge); existing wiring: MerminGHZTest.mermin_lhv_ceiling_matches_derived, mermin_quantum_value_matches_derived; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: A lower confidence bound above2 rejects the applicable local hidden-variable model; above4 would challenge the quantum prediction plus apparatus assumptions.

Evidence: value-verified; kind primary_measurement; uncertainty poisson_standard_deviation.

Inspected primary extraction: `research/temp/quantum-primary/1309.1379.txt` (source PDF stored alongside).
