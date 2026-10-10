---
id: qa-somaschi2016
title: "Somaschi et al., Near-optimal single-photon sources in the solid state (2016)"
url: https://arxiv.org/abs/1510.06499
type: note
tags: [physics-validation-expansion]
---

Primary full main text and Fig.3 caption verify resonantly excited device QD3 at0.75Pπ gives g²(0)=.0028±.0012. The reported uncertainty convention could not be established; do not call it1σ. This is second-order autocorrelation (single-photon purity), not HOM visibility. The same device gives corrected HOM indistinguishability .9956±.0045 and uncorrected .989±.004, which are distinct quantities. The corrected interval slightly crosses1; that statistical behavior is not a physical violation and should not be repaired by clipping or inventing an error bar. The repo g2_poisson_eq_one and g2_fock_one_eq_zero provide rigorous coherent/Fock reference predictions; a general classical intensity inequality needs a separate bridge. No direct first-principles device-noise prediction for .0028 is present.

Repository bridge: Poisson factorial-moment sum proves g2=1; Fock one-photon distribution proves g2=0. Device model and full classical-mixture bridge remain additional assumptions.

Current-session update: `AntibunchingSourceTest.lean` now supplies `FiniteIntensityModel.one_le_g2`, a finite weighted variance derivation of the classical bound; this extends the baseline bridge described above.

## Publisher supplement verification

Publisher supplement pp.3–4, Analysis of photon statistics, was subsequently inspected in full. Correlation curves are fitted with multiple double-exponential peaks and a constant dark-count baseline; peak areas yield M and g2(0). The text attributes extracted errors to Poisson noise of the measured signal, excitation-power fluctuations, and errors on measured R, T and interferometer visibility (1−epsilon). It does not explicitly label a sigma or coverage level. Page4 reconfirms QD3 g2(0)=.0028±.0012 at .75Pπ. Thus error ingredients are known, while coverage convention remains unspecified. This remains a primary apparatus observation with a fitted estimator, not a direct first-principles device prediction.

Primary supplement: https://media.springernature.com/original/springer-static/esm/art%3A10.1038%2Fnphoton.2016.23/MediaObjects/41566_2016_BFnphoton201623_MOESM3_ESM.pdf

Local full extraction: research/temp/quantum-primary/somaschi2016-supplement.txt. The supplementary corrected HOM figure .9945±.0045 differs from the main-manuscript .9956±.0045; neither is substituted for g2, and this difference does not affect the present certificate.
