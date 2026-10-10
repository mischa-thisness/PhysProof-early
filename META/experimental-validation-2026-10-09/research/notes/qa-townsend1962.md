---
id: qa-townsend1962
title: "Investigation by Electron Tunneling of the Superconducting Energy Gaps in Nb, Ta, Sn, and Pb"
url: https://doi.org/10.1103/PhysRev.128.591
type: note
tags: [physics-validation-expansion]
---

APS primary abstract identifies the correct paper: P. Townsend and J. Sutton, Physical Review128,591 (1962), from Plessey's Caswell laboratory. Its limiting full gaps are Nb3.05±.05 meV, Ta1.40±.05 meV, Sn1.15±.06 meV; lead has two values2.67±.05 and2.90±.05 meV tentatively attributed to anisotropy. These are measured gap energies, not a universal measured ratio3.53±.02. Converting to 2Δ/kBTc requires material-specific Tc with provenance and uncertainty. Weak-coupling BCS scope matters: strong-coupling lead need not satisfy its universal-ratio approximation. Full article retrieval failed, so no unprinted Tc or confidence convention has been supplied.

Repository bridge: `PhysProof.bcsGapRatio_mem_band` in `PhysProof/Physics/CondensedMatter/BCSGapRatio.lean`. PhysProof.bcsGapRatio_mem_band; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: Pb (strong coupling, ≈4.3-4.5) correctly lies OUTSIDE the weak-coupling band — a built-in refutation of 'universal' if read naively

Evidence: value-verified; kind primary_measurement; uncertainty reported_unspecified.
