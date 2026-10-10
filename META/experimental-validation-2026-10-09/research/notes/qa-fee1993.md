---
id: qa-fee1993
title: "Measurement of the positronium 1³S₁–2³S₁ interval by continuous-wave two-photon excitation"
url: https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.70.1397
type: note
tags: [physics-validation-expansion]
---

APS primary abstract verifies the positronium triplet 1S-2S interval 1,233,607,216.4±3.2 MHz. The total quoted 2.6-ppb uncertainty is mostly resonance determination relative to a Te2 line, with 1.5 ppb contributed by that line calibration against hydrogen 1S-2S. Therefore the positronium/hydrogen comparison has a shared calibration path. The exact equal-mass reduced-mass factor is one half, but annihilation, recoil, relativistic and radiative corrections separate precise positronium spectroscopy from the repo leading n^-2 formula. Full primary text inaccessible; abstract is sufficient for the datum, not for all systematic assumptions.

Repository bridge: `PhysProof.transition_1s_2s_fraction` in `PhysProof/Validation/ParticlePhysics/SpectralTest.lean`. PhysProof.transition_1s_2s_fraction with R = rydbergFrequency.value/2 — NO new literal (reduced mass of Ps is exactly 1/2); mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: datum outside the 1e-4 band. HONEST TWIST: at the hydrogen tolerance 3e-5 (bohrTolerance) the Bohr-Ps prediction is REFUTED (deviation 6.77e-5 relative = 83.5 GHz, 2.6e4 σ) — a kernel-checked statement that positronium's non-Bohr corrections (relativistic + recoil + virtual annihilation, all O(α²) with a 2× heavier weight) exceed hydrogen's

Evidence: value-verified; kind primary_measurement; uncertainty reported_unspecified.
