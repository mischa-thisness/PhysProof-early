---
id: gravity-particle-02
title: "M87 2018 persistent ring"
url: "https://discovery.ucl.ac.uk/id/eprint/10204544/"
type: note
tags: [physics-validation-expansion]
---

# M87 2018 persistent ring

The EHT 2024 author-institution record gives median diameter 43.3 +1.5/-3.1 microarcseconds. DOI 10.1051/0004-6361/202347932. The assigned arXiv 2311.08680 is a different Sgr A* source. The correct interval [40.2,44.8] and conservative symmetric enclosure [40.2,46.4] must remain distinct.

Evidence kind: **fit**. Inspection grade: A: primary full PDF, Table12 and method-combination paragraph inspected. Uncertainty: median and68%interval of a pooled diameter histogram; each analysis method receives equal weight, not Gaussian standard deviation.

Repository declaration: `PhysProof.m87_ring_bands_backed_by_kerr_thetag` in `PhysProof/Validation/CosmologyGravity/BlackHoleShadowTest.lean`. Status: new measurement; existing derived shadow bridge.

Derivation: m87_ring_bands_backed_by_kerr_thetag proves 2*sqrt(27)*3.8 in [38,46] and theta_g box [3.4,4.2] maps into [30,55]. New asymmetric measurement [40.2,44.8] fits [38,46]; symmetric43.3±3.1 extends to46.4 and does not. Exact recentering42.5±2.3 preserves the published interval but not its original median. This verifies broad-envelope compatibility only; point prediction39.49 is below40.2.

Falsifier: A ring diameter outside a pre-specified emission-calibrated shadow envelope would challenge the bridge/model combination. The fixed theta_g point is already outside this published interval; record that fact without claiming a Kerr refutation.

Limitations: Original ring diameter is an emission-image observable, not exactly the geometric shadow diameter. The fixed model point 2 sqrt(27)*3.8≈39.49 lies BELOW 40.2. Reject the inherited claim that it lies in both epochs. The model theta_g box and emission/ray-tracing calibration prevent interpreting nonoverlap of these quoted intervals as a Kerr refutation.

This is a finite repository-relative survey. Prior queue numbers are discovery leads, not fresh verification; only the inspection grade establishes what was read in this run.

Follow-up primary full-PDF inspection: https://www.osti.gov/servlets/purl/2468682 saved as research/raw/m87-2018-paper.pdf and .txt. Table12 repeats headline43.3 +1.5/-3.1; page29 method-combination paragraph states that diameter histograms are normalized to equally weigh each method, combined, then reported as median and68%interval. This is a pooled method distribution. Source extract: “We present the resulting median diameter and 68% intervals in the last column of Table12.”

Depth follow-up: full publisher paper retrieved through https://www.osti.gov/servlets/purl/2468682 and inspected as `research/raw/m87-2018-paper.txt`. Section preceding Table 12 explicitly constructs equal-method-weight diameter histograms and reports the pooled median and 68% intervals. This resolves the earlier abstract-only confidence limitation.
