---
id: qa-brandt2022
title: "Measurement of the 2S1/2−8D5/2 Transition in Hydrogen"
url: https://arxiv.org/abs/2111.08554
type: note
tags: [physics-validation-expansion]
---

Primary arXiv:2111.08554 full paper, abstract, Eq.3 and uncertainty table verify hyperfine-centroid 770,649,561,570.9(2.0) kHz for the 2S1/2-8D5/2 transition. Cryogenic-beam spectroscopy corrects AC/DC Stark shifts and other systematic effects. Combining with 1S-2S and theory gives rp=.8584(51) fm, 3.1 combined standard deviations from the CODATA2018 radius. That is a tension in a joint inference with shared inputs, not a direct failure of the n^-2 spectral relation. The repo leading-order ladder can expose correction residuals but cannot validate the result at 2 kHz without those corrections.

Repository bridge: `PhysProof.rydbergTransition` in `PhysProof/Validation/ParticlePhysics/SpectralTest.lean`. PhysProof.rydbergTransition + reducedMassFactor + bohrTolerance; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: outside band (actual deviation −1.63e-5; ratio deviation 7.0e-6)

Evidence: value-verified; kind primary_measurement; uncertainty combined_reported_uncertainty.

Inspected primary extraction: `research/temp/quantum-primary/brand2022.txt` (source PDF stored alongside).
