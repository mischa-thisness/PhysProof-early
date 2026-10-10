---
id: qa-berkeland1995
title: "Precise Optical Measurement of Lamb Shifts in Atomic Hydrogen"
url: https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.75.2470
type: note
tags: [physics-validation-expansion]
---

APS primary abstract verifies the inferred hydrogen 1S Lamb shift 8,172,827(51) kHz, equivalently 8172.827±.051 MHz. Full APS text could not be retrieved; confidence convention was not independently verified. This is extracted from optical transitions with theory for the other levels, not direct measurement of an isolated ground-state shift. The repository Dirac-minus-ionization residual is only a coarse comparison: recoil, radiative and centroid corrections must be modeled before confronting a 51-kHz error bar. A GHz-wide algebraic enclosure must not be presented as precision QED validation.

Repository bridge: `PhysProof.hydrogen_ionization_dirac_sandwich` in `PhysProof/Validation/ParticlePhysics/HydrogenSpectrumTest.lean`. PhysProof.hydrogen_ionization_dirac_sandwich conjuncts 5–6 × PhysProof.eOverH_HzPerEV (exact ℚ): the kernel residual E_Dirac − E_NIST = 3.3696e-5 eV = 8147.75 MHz; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: L_1S outside (7254, 8463) MHz would contradict the kernel sandwich (i.e. NIST ionization energy, CODATA R∞, α, m_p/m_e would be mutually inconsistent at the 1e-5 eV level)

Evidence: value-verified; kind primary_measurement; uncertainty reported_unspecified.
