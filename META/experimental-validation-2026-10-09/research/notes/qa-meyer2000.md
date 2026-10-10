---
id: qa-meyer2000
title: "Measurement of the 1s−2s Energy Interval in Muonium"
url: https://arxiv.org/abs/hep-ex/9907013
type: note
tags: [physics-validation-expansion]
---

Primary full paper verifies centroid muonium 1S-2S interval 2,455,528,941.0(9.8) MHz. The text attributes 9.1 MHz to statistics and 3.7 MHz to randomly distributed systematic shifts (calibration, lock stability, residual Doppler); its displayed table lists 3.5 MHz, a small reporting discrepancy that should be preserved rather than harmonized silently. The centroid subtracts 976.4 MHz hyperfine structure and .8 MHz second-order Doppler correction. No finite nuclear size is present, but QED and recoil corrections remain. Muon-mass inputs inferred from muonium create calibration correlations if reused in validation.

Repository bridge: `PhysProof.reducedMassPrediction_1s_2s` in `PhysProof/Validation/ParticlePhysics/SpectralTest.lean`. PhysProof.rydbergPrediction_1s_2s × muon_mass_mev.value/(muon_mass_mev.value + electron_mass_mev.value) — all three literals already in the repo; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: datum outside band (actual deviation −9.4e-6; infinite-mass Bohr fails at 4.8e-3). Ratio form: ν_Mu/ν_H = 0.995 729 031 measured vs μ_Mu/μ_H = 0.995 728 942 derived — 9.0e-8, i.e. the level-dependent α² corrections cancel in the ratio to 1e-7

Evidence: value-verified; kind primary_measurement; uncertainty statistical_and_systematic_quadrature.

Inspected primary extraction: `research/temp/quantum-primary/hep-ex_9907013.txt` (source PDF stored alongside).
