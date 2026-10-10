---
id: qa-co-nist
title: "Molecular Spectra and Molecular Structure"
url: https://webbook.nist.gov/cgi/cbook.cgi?ID=C630080&Mask=1000
type: note
tags: [physics-validation-expansion]
---

NIST Chemistry WebBook ground-state12C16O table gives ωe=2169.81358 cm^-1 and ωexe=13.28831 cm^-1. Applying the quadratic Dunham truncation yields (ωe−4ωexe)/(ωe−2ωexe)= .98759977524837, consistent with the queued .9875997752 to its printed precision. Higher Dunham terms, explicitly omitted here, affect high precision. The constants are compiled fitted spectroscopic parameters, not raw independent band origins. No uncertainties/covariances are printed for these table values; absent uncertainty is unknown, not physical zero. The observed anharmonicity limits the harmonic model's applicability without refuting the harmonic-oscillator theorem.

Repository bridge: `PhysProof.co_harmonic_prediction_matches_derived` in `PhysProof/Validation/COVibrationTest.lean`. PhysProof.HO_spacing_ratio_one (via co_harmonic_prediction_matches_derived); mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: Measured vibrational spacings inconsistent with unity delimit the harmonic approximation; fit-derived constants and unreported errors require a provenance-aware model test.

Evidence: value-verified; kind compilation; uncertainty not_reported.
