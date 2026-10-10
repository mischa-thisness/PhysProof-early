---
id: qa-weihs1998
title: "Violation of Bell's inequality under strict Einstein locality conditions"
url: https://arxiv.org/abs/quant-ph/9810080
type: note
tags: [physics-validation-expansion]
---

Primary full text reports a typical S=2.73±0.02 from 14,700 coincidences in 10 s and describes the significance as 30 standard deviations assuming statistical errors. Alice and Bob were 400 m apart with fast random analyzer settings and independent recording. The paper separately discusses detector asymmetries and modulator-voltage errors; the quoted statistical error should not be relabeled a comprehensive systematic interval. This experiment addresses locality, while the detected sample requires fair sampling. The existing CHSH/Tsirelson bounds are compatible with its central value and reported interval; the mathematical theorem alone does not establish loophole closure.

Repository bridge: `PhysProof.chsh_inequality` in `PhysProof/Physics/Quantum/BellTheorem.lean`. PhysProof.chsh_inequality + PhysProof.Tsirelson.chsh_tsirelson_ceiling (pattern: BellTest.chsh_tsirelson_matches_derived); mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: A statistically justified lower confidence bound above 2 rejects the applicable LHV model; above 2sqrt(2) would challenge the quantum prediction plus apparatus assumptions. An upper interval edge crossing a bound alone is not a significant violation.

Evidence: value-verified; kind primary_measurement; uncertainty statistical_standard_deviation.

Inspected primary extraction: `research/temp/quantum-primary/quant-ph_9810080.txt` (source PDF stored alongside).
