---
id: qa-parthey2010
title: "Precision measurement of the hydrogen-deuterium 1S-2S isotope shift"
url: https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.104.233001
type: note
tags: [physics-validation-expansion]
---

APS primary abstract verifies the H-D 1S-2S isotope shift 670,994,334,606(15) Hz. It is a tenfold precision improvement over the earlier measurement. Its extraction of the squared nuclear-radius difference additionally uses theoretical corrections. The leading reduced-mass difference can be derived from the repo Rydberg formula once an explicitly sourced deuteron/electron mass ratio is supplied. The isotope shift cannot be claimed fully predicted by reduced mass alone, and constants extracted from the same spectroscopy must not be silently treated as independent calibration inputs. Full experimental uncertainty budget not retrieved.

Repository bridge: `PhysProof.reducedMassPrediction_1s_2s` in `PhysProof/Validation/ParticlePhysics/SpectralTest.lean`. PhysProof.rydbergPrediction_1s_2s × (μ_D/m_e − μ_H/m_e) with proton_electron_mass_ratio (CODATA 2022) and a NEW deuteron–electron mass ratio literal m_d/m_e = 3670.482 967 655(63) (NIST CUU 'mdsme', value-verified 2026-10-07); mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: datum outside band (actual: prediction 671 007 030 507 Hz, +1.89e-5 relative = 12.70 MHz high; the 12.7 MHz residual is the nuclear-size difference 3.82 fm² plus recoil/QED — the physics the paper extracts)

Evidence: value-verified; kind primary_measurement; uncertainty reported_unspecified.
