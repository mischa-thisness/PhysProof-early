---
id: qa-zhang2022
title: "A device-independent quantum key distribution system for distant users"
url: https://arxiv.org/abs/2110.00575
type: note
tags: [physics-validation-expansion]
---

Primary full text Fig.4 and the results section report S=2.578(75) and Q=.0779(91) for atom-atom correlations over 400 m. The caption explicitly identifies the plotted uncertainties as statistical errors of one standard deviation. Four correlations are -0.599(41), -0.664(36), .618(39), -.697(35). The paper presents a proof-of-concept link reaching a positive expected secret-key regime; finite-size key-rate simulation additionally assumes collective attacks and error-correction efficiency 1.15. This row should validate the CHSH range and retain the distinction between measured correlations and simulated/inferred security performance.

Repository bridge: `PhysProof.chsh_inequality` in `PhysProof/Physics/Quantum/BellTheorem.lean`. PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirelson.chsh_tsirelson_ceiling (upper edge 2√2); wiring pattern BellTest.chsh_tsirelson_matches_derived; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: A statistically justified lower confidence bound above 2 rejects the applicable LHV model; above 2sqrt(2) would challenge the quantum prediction plus apparatus assumptions. An upper interval edge crossing a bound alone is not a significant violation.

Evidence: value-verified; kind primary_measurement; uncertainty statistical_standard_deviation.

Inspected primary extraction: `research/temp/quantum-primary/2110.00575.txt` (source PDF stored alongside).
