---
id: qa-barreiro2008-audit
title: "Barreiro 2008 capacity and uncertainty audit"
url: https://arxiv.org/pdf/1009.5128
type: note
tags: [physics-validation-expansion, corpus-critic-fill]
---

The arXiv identity is confirmed: Barreiro, Wei and Kwiat, Nature Physics 4, 282–286 (2008), DOI 10.1038/nphys919. The author manuscript was deposited in 2010 and includes its supplement. Main text p.3 reports measured capacity **1.630(6) bits**, extracted from conditional detection probabilities. It separately reports **1.64(2) bits** predicted from an imperfection model; the latter uncertainty must not be attached to the measured central value. Figure 4, p.5, explicitly describes statistical error bars as ±1 standard deviation. Main text states “all reported errors from Monte Carlo simulations”. Hence 1.630 ± 0.006 has source support as a one-standard-deviation statistical width. The source does not give the measured capacity as 1.63 ± 0.02.

This is an inferred communication-channel quantity, not a raw count. Extra orbital-angular-momentum entanglement supplies an ancillary resource beyond the conventional polarization-only setup. Its result does not refute a no-go theorem under unchanged resources. The supplement's normally sampled imperfection parameters describe the separate simulation and should not be conflated with the measurement estimator's complete uncertainty model.

Repository finding: `PhysProof/Validation/QuantumInfo/SuperDenseCodingTest.lean` encodes `barreiro_2008_sdc_capacity.uncertainty = 2/100` and calls this a 1σ interval while its own source prose reports 0.006. Git history followed through the move to `QuantumInfo/` reaches initial commit `540c5dc921b7f9dd1a0baaf42a0e12a0246ece6a`; the inconsistency already appears there. The later tightening commit `343bd54880403b354fe24c3005a846813e9fd363` changes the theory band's lower endpoint, not the measured width. Inspected history supplies no evidence that 0.02 was intentionally chosen as a conservative enclosure. Such intent must not be inferred merely because it contains the published interval.

Status: verified source discrepancy, retained in the repair queue; no Lean or dashboard files edited. A later repair should synchronize the measurement, annotation, interval endpoints, comments and affected proof statements. The interval change is [1.61,1.65] to [1.624,1.636]; both remain above log2(3) and below 2, so the old arithmetic ordering can remain true despite incorrect measurement metadata. Do not count a repaired record as a new independent experiment.

Evidence: primary full article pp.3 and 5 plus supplementary distinction; exact source https://arxiv.org/pdf/1009.5128. Local raw files, when download succeeds: `research/raw/barreiro2008-audit.pdf` and `.txt`. Grade: A. Evidence kind: fit. Uncertainty type: statistical one-standard-deviation width from Monte Carlo propagation, per main-text statement and Figure 4 caption.
