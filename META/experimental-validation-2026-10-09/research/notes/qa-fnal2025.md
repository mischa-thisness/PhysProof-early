---
id: qa-fnal2025
title: "Measurement of the Positive Muon Anomalous Magnetic Moment to 127 ppb"
url: https://arxiv.org/abs/2506.03069
type: note
tags: [physics-validation-expansion]
---

Primary final Muon g-2 paper verifies FNAL combined Runs1-6 a_mu=1165920705(148)×10^-12, with 127-ppb total uncertainty. Its new Run4-6 subset is 1165920710(162)×10^-12; the experimental world average is 1165920715(145)×10^-12. These are related estimates, not independent measurements. The theory comparison is separate from measuring the anomaly and depends on the chosen hadronic-vacuum-polarization calculation. The repo one-loop Schwinger band is far wider than this precision and does not derive the full Standard Model prediction; an old tension headline cannot be refreshed by swapping just the experimental number.

Repository bridge: `PhysProof.muon_gminus2_tension` in `PhysProof/Validation/ParticlePhysics/MuonGMinus2Test.lean`. PhysProof.muonGMinus2_band_contains_schwinger_derived (MuonGMinus2Test:373) via schwinger_term_in_band — the band, not the anomaly; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: 2025 exp vs WP2025: 0.6σ (NOT disjoint — the 5σ anomaly dissolves); 2025 exp vs WP2020: 5.8σ (still disjoint) — both provable by rational arithmetic on the new literals; a node must state that the SM moved (lattice HVP), not the experiment

Evidence: value-verified; kind primary_measurement; uncertainty combined_standard_uncertainty.

Inspected primary extraction: `research/temp/quantum-primary/2506.03069.txt` (source PDF stored alongside).
