# Noisy readout and selection for a target witness

Author: Codex witness readout worker. Investigation qd-readout-channel-2026-10-17; session unassigned. Exact reviewed dependency: qd-repeated-witness-2026-10-17 at 6d0d674d53bcc5f07a83af736a1411d8d5c7c5f0. Only the two new Lean files and this META directory are owned.

## Derived measurement model

A fixed classical reporting channel has alpha=P(report yes|ideal no) and beta=P(report no|ideal yes). `reportGiven` constructs both normalized conditional distributions. `confused` constructs positive effects E'_yes=(1-beta)E_yes+alpha E_no and E'_no=beta E_yes+(1-alpha)E_no. Their Born output is proved equal to classical postprocessing, with q=alpha+(1-alpha-beta)p. The input-independent rate bounds give the uniform discrepancy |q-p|≤max(alpha,beta) for every density. The monotone null transfer q≤alpha+(1-alpha-beta)c explicitly requires alpha+beta≤1.

The QD bridge constructs a nonzero symmetric one-percent channel. Its uniform discrepancy supplies the predecessor's calibration premise rather than assuming that final premise. Every finite represented cut-product mixture therefore has less than 1/20 probability of passing the fixed forty-copy all-success test. The sharper bound is (1/100+(98/100)c)^n, c=(5+sqrt5)/8. Actual ideal and orthogonal densities attain output probabilities 99/100 and 1/100. The noisy ideal state's forty-copy power is exactly (99/100)^40, strictly between 1/2 and 1. These percentages and trial count are synthetic model parameters.

## Loss, conditioning and a populated failure

Loss uses a separate three-outcome POVM: retained yes, retained no, and discard. Fixed efficiencies u,v give masses up,v(1-p),(1-u)p+(1-v)(1-p). Total retention D=up+v(1-p) is derived from the Born law. Only D>0 allows the normalized retained binary distribution. Its exact bias is p(1-p)(u-v)/D. Equal efficiencies recover the original probability when D>0; all-zero efficiencies give D=0 and no conditional interpretation.

The counterexample uses the existing represented boundary density with ideal acceptance c and fixed efficiencies u=9/10,v=1/100. All three raw outcome masses are strictly positive. Conditional yes acceptance exceeds 99/100 and, in the explicitly defined product law of forty retained outcomes, the all-success probability exceeds 1/2. Selection can therefore defeat the old below 1/20 guarantee if one silently carries ideal calibration over to the retained sample. There is no zero-denominator or impossible-hypothesis shortcut.

The retained product law is specified independently. Forty retained samples are not forty attempted copies. Equivalence to a random stopping or counting process over attempted copies is not proved. Outcome-dependent retention is different from fixed binary confusion; rates themselves remain fixed across input densities.

## Primary-source scope and preservation

The independent protocol audit is copied unchanged in protocol-report.md and protocol-receipt.json. It rechecked the primary-source cache hashes: [Chen's experiment](https://arxiv.org/html/1808.07388v2) reconstructs a density using 729 Pauli settings and Monte Carlo resampling; [Bourennane's witness paper](https://arxiv.org/html/quant-ph/0309043) distinguishes expectation from measurement decomposition. Neither establishes the new confusion rates, uniform apparatus discrepancy, equal retention, independent preparation or local implementation of the global target projector. No new empirical values are asserted or old values altered.

The null remains finite represented mixtures over physical bipartitions. A test result is not a posterior probability or an infallible state classification. Actual instrument calibration, local measurement implementation, trial independence, state preparation and any stopping rule require separate evidence. The theory imports only the existing quantum theory chain; the validation bridge imports its predecessor. No metrology modules were copied or merged.

## Checks and handoff

Target04 passed 8360 jobs with all 30 strict guards, including the reporting law and noisy/lossy/conditional constructors. Two style warnings were then corrected: one spacing change and sequential norm_num after convert. Final full-build results and exact source hashes are bound by validation.json, full-build-receipt.json and the archive manifest; the final summary is appended below after that build.

Targets01–03 failed on recorded elaboration/layout and rational-normalization issues. Every attempt has its original source, log and exit receipt. The completed mathematical statements were not weakened. The claim ledger maps precise declarations, premises and source hashes. Source-preservation checks retain all prior tracked files, including observations, predecessor proofs, root imports, toolchain and generated reports. Scholarly and reference self-tests pass 6 suites and 20 checks. The offline untitled audit writes only an owned custom report and preserves the default bytewise.

Compilation uses a private locked reflink snapshot and the wrapper with explicit worker identity, no assigned session and LAKE_NO_EMIT=1. It is incremental local evidence, not a clean-environment replay, combined integration, hosted CI, publication or empirical calibration. The named integrator retains dependency landing, canonical imports/stores, combined checks and publication/readback.

## Final frozen validation

The normal full wrapper invocation passed 9,091 jobs with zero new-module warnings and zero root-linter errors. All 30 strict pure-kernel guards are covered. Its exact command was `bash scripts/lake-build.sh PhysProof PhysProof.Physics.Quantum.BinaryReadoutChannel PhysProof.Validation.QuantumInfo.QDReadoutBridge`. The final conceptual review binds the same frozen sources:

- BinaryReadoutChannel.lean: `7f32e124a5aeb4cfc3d0355ef64a8e90e04f7a20d360789547879cd25a5ae99b`.
- QDReadoutBridge.lean: `9a80cb7e9841b63d2ce7e2ff30a43908a9f4328f168b601d30e417eb72f1f4f5`.

The archived full05 log, wrapper exit/target sidecars, frozen source snapshots and receipt bind this result. Targets01–03 remain failed attempts; target04 passed the preceding style bytes. Full05 started under an explicit compiler-slot grant; crossed coordination messages caused a brief overlap with Casimir target03. No exact overlap duration is available. The local journal records the observation without inferring timing.

This is a standalone worker submission with an explicit reviewed predecessor. The integrator must land that dependency and decide root imports before combined integration or publication. No canonical reports or experiment metadata changed.
