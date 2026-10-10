---
id: qa-ansmann2009
title: "Violation of Bell's inequality in Josephson phase qubits"
url: https://qudev.phys.ethz.ch/static/website-2008-2015/content/courses/QSIT09/pdfs/Ansmann2009.pdf
type: note
tags: [physics-validation-expansion]
---

Publisher record and author-paper PDF hosted by ETH were inspected. Two Josephson phase qubits yield S=2.0732±.0003, described as 244 standard deviations above the classical ceiling. Measurement efficiency and cross-talk control are essential apparatus conditions. The chip-scale experiment tests quantum behavior of macroscopic electrical circuits; it is not a spacelike separated loophole-free Bell test. The quoted tiny statistical error should not erase those scope limits.

Repository bridge: `PhysProof.chsh_inequality` in `PhysProof/Physics/Quantum/BellTheorem.lean`. PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirelson.chsh_tsirelson_ceiling (upper edge 2√2); wiring pattern BellTest.chsh_tsirelson_matches_derived; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: A statistically justified lower confidence bound above 2 rejects the applicable LHV model; above 2sqrt(2) would challenge the quantum prediction plus apparatus assumptions. An upper interval edge crossing a bound alone is not a significant violation.

Evidence: value-verified; kind primary_measurement; uncertainty statistical_standard_deviation.

Inspected primary extraction: `research/temp/quantum-primary/ansmann2009.txt` (source PDF stored alongside).
