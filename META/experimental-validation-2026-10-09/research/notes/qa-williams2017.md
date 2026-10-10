---
id: qa-williams2017
title: "Superdense Coding over Optical Fiber Links with Complete Bell-State Measurements"
url: https://arxiv.org/abs/1609.00713
type: note
tags: [physics-validation-expansion]
---

The complete five-page arXiv paper was inspected. Table II gives raw conditional Bell-state counts recorded for five seconds per prepared state; the maximum-likelihood probabilities include accidental coincidences. Optimizing mutual information over input probabilities gives C=1.665±0.018 bits per transmitted polarization qubit (Fig.4, p.4). The uncertainty distribution or confidence convention is not stated in the inspected paper, so it remains reported-unspecified. Time-polarization hyperentanglement supplies extra resources allowing complete Bell-state discrimination with linear optics. The demonstrated link was 2 m of polarization-maintaining fiber; image transfer had 87% fidelity and effective protocol rate 1 bit/s. This is an estimated channel capacity, not throughput, and exceeding log2(3) does not contradict the resource-restricted no-go theorem. The repo proves orthogonal Bell states and log2(4)=2, but full channel-capacity optimization is a separate bridge.

Repository bridge: `PhysProof.Validation.sdc_quantum_max_matches_derived` in `PhysProof/Validation/QuantumInfo/SuperDenseCodingTest.lean`. upper edge: PhysProof.Validation.log2_four_eq_two + PhysProof.Quantum.MerminGHZ.bell_basis_pairwise_orthogonal (as in sdc_quantum_max_matches_derived); lower edge: sdc_log2_three_bracket (log2 3 enclosure, as in sdc_linear_optics_bound_matches_derived); mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: A rigorously assessed capacity above2 bits per transmitted qubit under the same resources would challenge the four-message model; exceeding log2(3) using hyperentanglement does not violate its restricted no-go theorem.

Evidence: value-verified; kind fit; uncertainty reported_unspecified.

Inspected primary extraction: `research/temp/quantum-primary/1609.00713.txt` (source PDF stored alongside).
