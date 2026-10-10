---
id: qa-hensen2016
title: "Loophole-free Bell test using electron spins in diamond: second experiment and additional analysis"
url: https://arxiv.org/abs/1603.05705
type: note
tags: [physics-validation-expansion]
---

Primary second-run report gives S2=2.35±0.18 for 300 trials collected over 210 hours. It explicitly distinguishes conventional p=.029, assuming independent trials, perfect RNGs and Gaussian statistics, from complete p=.061, allowing memory and imperfect randomness. Combined with the first experiment the reported S is 2.38±0.14; do not count that combination as an independent experiment. This is a useful statistical-semantics stress case: a one-error-bar interval wholly above 2 is not equivalent to the robust p-value passing .05. The repo can check rational interval geometry, while significance must retain the experimental analysis assumptions.

Repository bridge: `PhysProof.chsh_inequality` in `PhysProof/Physics/Quantum/BellTheorem.lean`. PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirelson.chsh_tsirelson_ceiling (upper edge 2√2); wiring pattern BellTest.chsh_tsirelson_matches_derived; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: A statistically justified lower confidence bound above 2 rejects the applicable LHV model; above 2sqrt(2) would challenge the quantum prediction plus apparatus assumptions. An upper interval edge crossing a bound alone is not a significant violation.

Evidence: value-verified; kind primary_measurement; uncertainty gaussian_analysis_standard_error.

Inspected primary extraction: `research/temp/quantum-primary/1603.05705.txt` (source PDF stored alongside).
