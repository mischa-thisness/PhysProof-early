---
id: qa-bezginov2019
title: "A measurement of the atomic hydrogen Lamb shift and the proton charge radius"
url: https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=958143
type: note
tags: [physics-validation-expansion]
---

The original Science abstract verifies a direct n=2 Lamb-shift experiment and the inferred proton radius .833±.010 fm, but does not print the numerical shift. The full NIST CODATA2022 input-data table independently records the Bezginov shift as 1,057,829.8(3.2) kHz, equivalent to 1057.8298±.0032 MHz. Thus the number is verified through a compilation, while the original full experimental paper was unavailable. Existing leading-order Lamb-shift formulae have much larger theoretical errors; using the narrow experimental box requires radiative, recoil and nuclear-size corrections and a consistent hyperfine convention.

Repository bridge: `PhysProof.lamb_shift_2s_2p` in `PhysProof/Validation/ParticlePhysics/LambShiftTest.lean`. PhysProof.lamb_shift_window_leading_order_bracket (LambShiftTest:431) — derived only at the 10 % level; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: outside [1050,1065]; new disjointness lock: Bezginov 1σ [1057.8266, 1057.8330] vs Lundeen–Pipkin 1σ [1057.836, 1057.854] are DISJOINT (1.6σ in quadrature), while Bezginov vs Eides-2001 theory overlap (0.6σ)

Evidence: value-verified; kind compilation; uncertainty codata_standard_uncertainty.

Inspected primary extraction: `research/temp/quantum-primary/codata2022.txt` (source PDF stored alongside).
