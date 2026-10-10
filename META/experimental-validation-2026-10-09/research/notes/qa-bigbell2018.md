---
id: qa-bigbell2018
title: "Challenging local realism with human choices"
url: https://arxiv.org/abs/1805.04431
type: note
tags: [physics-validation-expansion]
---

The primary Big Bell Test paper Table I identifies experiment 7 (ETHZ, Zurich) as transmon qubits, S=2.3066±.0012 and p<10^-99, driven by human-generated setting bits. The table contains thirteen distinct experiments and several inequality conventions; assigning all thirteen CHSH S semantics would be wrong. Its statistical-significance note generally assumes independent and identically distributed trials unless stated otherwise. Human choices address freedom-of-choice concerns; this entry does not thereby close locality. The repo CHSH inequality supplies the relevant classical ceiling for this particular experiment only.

Repository bridge: `PhysProof.chsh_inequality` in `PhysProof/Physics/Quantum/BellTheorem.lean`. PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirelson.chsh_tsirelson_ceiling (upper edge 2√2); wiring pattern BellTest.chsh_tsirelson_matches_derived; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: A statistically justified lower confidence bound above 2 rejects the applicable LHV model; above 2sqrt(2) would challenge the quantum prediction plus apparatus assumptions. An upper interval edge crossing a bound alone is not a significant violation.

Evidence: value-verified; kind primary_measurement; uncertainty reported_statistical.

Inspected primary extraction: `research/temp/quantum-primary/1805.04431.txt` (source PDF stored alongside).
