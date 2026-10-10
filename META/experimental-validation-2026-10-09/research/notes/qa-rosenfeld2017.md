---
id: qa-rosenfeld2017
title: "Event-Ready Bell Test Using Entangled Atoms Simultaneously Closing Detection and Locality Loopholes"
url: https://arxiv.org/abs/1611.04604
type: note
tags: [physics-validation-expansion]
---

The event-ready experiment used two heralded rubidium atoms separated by 398 m. The current arXiv version (v2, 16 June 2017), abstract and main text, reports S=2.221±0.033; Supplement Table S9 reports event-based 2.221±0.0332. Two prepared Bell-state subsets are combined; their separate values are 2.240±0.047 and 2.204±0.047. The paper reports a local-realist hypothesis-test bound P<2.57e-9 and 6.7 statistical standard deviations. Detection and locality loopholes were addressed together. The corpus should count this as one experiment with correlated subset statistics, not three independent replications. The existing CHSH/Tsirelson mathematics supplies model ceilings; it does not reconstruct trial-level hypothesis testing.

Repository bridge: `PhysProof.chsh_inequality` in `PhysProof/Physics/Quantum/BellTheorem.lean`. PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirelson.chsh_tsirelson_ceiling / PhysProof.Quantum.PauliCHSH.chsh_pauli_norm (upper edge 2√2); wiring pattern already exists as BellTest.chsh_tsirelson_matches_derived; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: A statistically justified lower confidence bound above 2 rejects the applicable LHV model; above 2sqrt(2) would challenge the quantum prediction plus apparatus assumptions. An upper interval edge crossing a bound alone is not a significant violation.

Evidence: value-verified; kind primary_measurement; uncertainty statistical_standard_deviation.

Inspected primary extraction: `research/temp/quantum-primary/1611.04604.txt` (source PDF stored alongside).
