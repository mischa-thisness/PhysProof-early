---
id: qa-grinin2020
title: "Two-photon frequency comb spectroscopy of atomic hydrogen"
url: https://www.agpohl.physik.uni-mainz.de/files/2022/01/Science_2020_Grinin.pdf
type: note
tags: [physics-validation-expansion]
---

The author-hosted full Science paper verifies the hyperfine-centroid 1S-3S frequency 2,922,743,278,665.79(72) kHz (Eq.5). Extraction corrects AC/DC Stark, Doppler, pressure, Zeeman, hyperfine and calibration effects. Combining it with 1S-2S and QED yields Rydberg constant and proton radius; those inferred constants are not independent tests if reused in the prediction. Its reported 2.1-combined-standard-deviation disagreement with the previous 1S-3S result is retained. The repo n^-2 relation yields the exact leading ratio 32/27 to 1S-2S; fine structure and Lamb shifts prevent treating that rational ratio as a prediction at sub-kHz precision.

Repository bridge: `PhysProof.rydbergTransition` in `PhysProof/Validation/ParticlePhysics/SpectralTest.lean`. PhysProof.energy_ratio / PhysProof.transition_1s_2s_fraction (SpectralTest:264/287): rydbergTransition R 1 3 / rydbergTransition R 1 2 = 32/27 for every R ≠ 0 — no physical constant enters; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: measured ratio off 32/27 by more than 3e-6 (the Dirac fine-structure difference between the 2S and 3S levels is 1.3e-6 of the ratio)

Evidence: value-verified; kind primary_measurement; uncertainty combined_reported_uncertainty.

Inspected primary extraction: `research/temp/quantum-primary/grinin2020.txt` (source PDF stored alongside).
