---
id: qa-codata2018
title: "CODATA recommended values of the fundamental physical constants: 2018"
url: https://pml.nist.gov/cuu/pdf/JPCRD2018CODATA.pdf
type: note
tags: [physics-validation-expansion]
---

NIST's full CODATA2018 adjustment (JPCRD version of the same adjustment) verifies m_e c²=.51099895000(15) MeV. The paper explicitly defines standard uncertainties as one-standard-deviation quantities and performs a correlated least-squares adjustment using measurements plus theoretical observational equations. This is a fitted/adjusted constant, not a single apparatus measurement. The 2022 adjustment instead reports .51099895069(16) MeV. A cross-epoch Rydberg/alpha/electron-mass identity is a consistency check using shared adjustment inputs, not independent experimental support for the identity or a first-principles mass derivation.

Repository bridge: `PhysProof.rydbergEnergy_derived_eV` in `PhysProof/Validation/FundamentalConstantsTest.lean`. PhysProof.rydbergEnergy_derived_eV formula + alpha_inverse_codata2018/2022 + the new 2018 m_e literal — exact ℚ; actual CODATA-22 value 0.510 998 950 69 differs from the prediction by 3.6e-12 MeV = 0.02σ; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: observed 2018→2022 shift (3.1σ, 1σ intervals disjoint) not equal to −2×(α shift) within σ

Evidence: value-verified; kind fit; uncertainty codata_standard_uncertainty.

Inspected primary extraction: `research/temp/quantum-primary/codata2018.txt` (source PDF stored alongside).
