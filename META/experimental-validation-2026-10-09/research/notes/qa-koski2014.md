---
id: qa-koski2014
title: "Experimental study of mutual information in a Maxwell Demon (arXiv title) / Experimental observation of the role of mutual information in the nonequilibrium dynamics of a Maxwell demon (PRL)"
url: https://arxiv.org/abs/1405.1272
type: note
tags: [physics-validation-expansion]
---

Primary full paper states that average extracted work approaches approximately .7 kBT ln2 as readout errors decrease (Fig.3a). This equals approximately .4852 kBT, not .7 kBT. The dependence on measurement error and feedback accuracy is essential; the headline is an approximate trend, not a precise datum with zero error. No numeric uncertainty accompanies this asymptotic sentence. A proposed work node should encode the actual protocol condition and observational uncertainty; the repo Szilard ceiling supplies only the ln2 arithmetic, with the information-work inequality still a physical premise.

Repository bridge: `PhysProof.szilard_ceiling_matches_derived` in `PhysProof/Validation/InformationEngineTest.lean`. Real.log_two bounds (ln 2 enclosure); mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: extracted work above kT ln 2 per bit

Evidence: value-verified; kind fit; uncertainty not_reported.

Inspected primary extraction: `research/temp/quantum-primary/1405.1272.txt` (source PDF stored alongside).
