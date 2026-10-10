---
id: qa-nadlinger2022
title: "Experimental quantum key distribution certified by Bell's theorem"
url: https://arxiv.org/abs/2109.14600
type: note
tags: [physics-validation-expansion]
---

Primary full text Fig.3 and link-characterization section report S=2.677(6), with quantum bit error rate 1.44(2) percent. This is a separate characterization dataset, not the finite-key protocol parameter itself. Supplement Table I uses 1,920,000 characterization rounds and labels the underlying probability uncertainties multinomial standard errors. The paper notes that measurements are not spacelike separated from the other party setting choices. Device independence in the implemented cryptographic setting uses laboratory isolation assumptions, not a loophole-free spacetime Bell test. CHSH range validation is distinct from deriving the security proof or the 95,884 secret bits produced in the protocol.

Repository bridge: `PhysProof.chsh_inequality` in `PhysProof/Physics/Quantum/BellTheorem.lean`. PhysProof.chsh_inequality + PhysProof.Tsirelson.chsh_tsirelson_ceiling; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: A statistically justified lower confidence bound above 2 rejects the applicable LHV model; above 2sqrt(2) would challenge the quantum prediction plus apparatus assumptions. An upper interval edge crossing a bound alone is not a significant violation.

Evidence: value-verified; kind primary_measurement; uncertainty multinomial_standard_error.

Inspected primary extraction: `research/temp/quantum-primary/2109.14600.txt` (source PDF stored alongside).
