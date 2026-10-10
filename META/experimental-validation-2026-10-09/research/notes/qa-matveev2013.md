---
id: qa-matveev2013
title: "Matveev 2013 hydrogen 1S–2S centroid"
url: https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.110.230801
type: note
tags: [physics-validation-expansion, post-critic-fill]
---

Publisher abstract independently reopened: Phys. Rev. Lett. 110, 230801, published 6 June 2013, DOI 10.1103/PhysRevLett.110.230801. It reports hydrogen 1S–2S frequency **2,466,061,413,187,018(11) Hz**, with relative uncertainty 4.5 × 10⁻¹⁵, measured against a remote cesium fountain through a stabilized 920 km fiber link. This exactly matches `PhysProof.hydrogen_1s_2s` in `PhysProof/Validation/ParticlePhysics/SpectralTest.lean`.

The previously inspected [full primary PDF hosted by PTB](https://www.ptb.de/emrp/PRL_110_230801_2013_Matveev_Precision_Measurement_of_the_Hydrogen_1S-2S_freq_via_fiber_link5c1c.pdf?cid=2108&did=5069&no_cache=1&sechash=3e9d2156), pp.1–2 and Eq.1, identifies the corrected hyperfine centroid and combines uncertainty contributions in quadrature. This is a corrected spectroscopic observable, not a bare detector count. The aggregate's later interval propagation is deterministic and does not itself establish a joint statistical confidence level.

Source distinction: Maisenbacher 2026 uses the **Parthey 2011** 1S–2S measurement in its own extraction (reference 18 in [its full text](https://arxiv.org/html/2602.14980v1)). PhysProof's new common-Rydberg-scale test instead uses the stored **Matveev 2013** record. Do not describe the two choices as the identical protocol. No additional independent experiment is created by rereading this existing record. Evidence grade: A; kind: primary measurement with spectroscopic corrections.
