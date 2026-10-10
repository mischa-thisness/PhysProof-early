---
id: qa-matsukevich2008
title: "(resolved via arXiv abstract page carrying the PRL reference; Crossref check issued in parallel — see narrative)"
url: https://arxiv.org/abs/0801.2184
type: note
tags: [physics-validation-expansion]
---

Primary report and Table I give S=2.22±.07 from 2,276 heralded ion-ion events, more than three standard deviations above 2. Heralded events are followed by measurement of both ion states, addressing the detection loophole; there is no claim of simultaneous locality closure. The experiment uses remote Yb ions and photon-mediated heralding. This is a separate physical platform supporting the same abstract CHSH bounds, not an independent derivation of quantum axioms.

Repository bridge: `PhysProof.chsh_inequality` in `PhysProof/Physics/Quantum/BellTheorem.lean`. PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirelson.chsh_tsirelson_ceiling (upper edge 2√2); wiring pattern BellTest.chsh_tsirelson_matches_derived; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: A statistically justified lower confidence bound above 2 rejects the applicable LHV model; above 2sqrt(2) would challenge the quantum prediction plus apparatus assumptions. An upper interval edge crossing a bound alone is not a significant violation.

Evidence: value-verified; kind primary_measurement; uncertainty statistical_standard_deviation.

Inspected primary extraction: `research/temp/quantum-primary/0801.2184.txt` (source PDF stored alongside).
