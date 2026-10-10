---
id: qa-beyer2017
title: "The Rydberg constant and proton size from atomic hydrogen"
url: https://pml.nist.gov/cuu/pdf/JPCRD2018CODATA.pdf
type: note
tags: [physics-validation-expansion]
---

The primary MPQ apparatus page confirms a 2.3-kHz uncertainty for hydrogen 2S-4P spectroscopy and identifies the Science 2017 publication. The numerical centroid 616,520,931,626.8(2.3) kHz was independently checked in the full NIST CODATA2018 primary adjustment, input table A9. The original Science full paper was not obtained in this pass, so this numeric record is explicitly compilation-mediated. The centroid involves fine-structure weighting and systematic line-shape corrections. Leading Rydberg algebra gives ratio 1/4 to 1S-2S; accurate QED/nuclear corrections are needed to match the measurement precision.

Repository bridge: `PhysProof.rydbergTransition` in `PhysProof/Validation/ParticlePhysics/SpectralTest.lean`. PhysProof.rydbergTransition + PhysProof.rydbergFrequency + PhysProof.reducedMassFactor (HydrogenSpectrumTest:401) + PhysProof.bohrTolerance (:416); mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: datum outside the reduced-mass band (relative deviation is −1.84e-5); infinite-mass Bohr band (3/16)R∞c = 616 845 367 547 kHz is refuted at 5.3e-4

Evidence: value-verified; kind compilation; uncertainty codata_standard_uncertainty.

Inspected primary extraction: `research/temp/quantum-primary/codata2018.txt` (source PDF stored alongside).
