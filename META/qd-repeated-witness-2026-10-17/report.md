# Fixed repeated target-witness test

Worker: Codex repeated witness worker. Investigation qd-repeated-witness-2026-10-17, session unassigned. Exact reviewed predecessor 69cb9b0055949cbc57e5e49e806dafa6996071e1 supplies the positive density, binary target POVM and all-cut finite represented-mixture ceiling. Only two new Lean modules and this META directory are changed.

## Derived protocol

`trials` constructs a normalized finite product distribution from an actual binary POVM's Born law. The fixed all-success event is the one sequence containing only true outcomes, and its mass is proved to be p^n. For a represented biseparable density, ideal target acceptance is at most c=(5+sqrt(5))/8. A separately supplied absolute calibration discrepancy transfers this to actual acceptance at most c+delta. The finite decision procedure therefore has false-positive probability at most (c+delta)^n. The concrete synthetic n=40, delta=1/100 protocol has false-positive probability strictly below 1/20.

The proof does not assume the final probability bound. It derives it from positive normalized Born distributions, their independent product, the previous physical-cut overlap theorem and a calibration premise. No empty type or impossible hypothesis closes the argument. Independence means fresh identically prepared copies; repeated projections on one disturbed specimen do not implement this law. The projector is a mathematical global measurement; local apparatus implementation is not proved.

## Inhabited controls and limitations

The ideal target passes with probability one. A represented product density attains c^n>0, so a successful sample is not an infallible proof of nonrepresentation. A concrete .99/.01 mixture of target and orthogonal phase-flipped densities gives p=.99 and a nonzero but imperfect all-success probability. An always-yes POVM produces false positives with probability one and fails the small calibration premise. A normalized copied-outcome law has larger acceptance than independent trials. Two independent chances to pass forty trials increase the null error. The phase-flipped nonrepresented target has zero power for every positive trial count. Empty trials always pass.

This is a one-sided fixed test, not a posterior probability or complete state classifier. Its all-success requirement can have very low power for imperfect alternatives. More useful count-threshold tests remain future work after the separate concentration dependency is integrated. No worker merge or silent import of absent metrology sources was performed.

## Primary-source boundary

The independent [protocol audit](protocol-report.md) binds primary source caches and existing model declarations through [its receipt](protocol-receipt.json). Chen's 729-setting tomography, reconstruction and 100-trial Monte Carlo error calculation are distinct from this hypothetical binary protocol. The reported B fidelity and uncertainty remain unchanged. Neither the old error bar nor the source count supplies the synthetic delta or n used here. Bourennane's witness and local decomposition likewise do not automatically yield this binary sampling model.

## Validation and handoff

Target03 passed 8,358 jobs with all 25 strict axiom-closure guards; its three whitespace warnings were then corrected without changing proof terms or statements. Final normal full04 explicitly targeted PhysProof and both new modules and passed 9,089 jobs, with zero new-module warnings and zero root-linter errors. The exact final theory/bridge hashes agree with independent review and frozen full-build snapshots. No no-build preflight is used as full-build evidence. The targeted attempt before whitespace cleanup and final normal full are both retained separately.

Two failed attempts are retained with source snapshots, logs and exits: target01's definitional simp goals, and target02's singleton/lambda/simp-loop bridge failures. Strict guards rejected their incomplete axiom closures. Scoped conditional-form, axiom-discharge, exfalso and PLAIN checks pass. Scholarly/reference self-tests pass 6 suites and20 checks. The offline audit's generated report was captured under META and restored to its exact original bytes; all previously tracked files remain unchanged. Four private-cache samples have distinct inodes and link count1; this is sampled cache evidence, not a complete census.

These are local incremental builds in a private writable cache, not a clean-environment kernel replay, hosted CI, integration, publication or empirical calibration. The named integrator must review fixed dependencies, add canonical imports, run combined checks and separately publish/read back. Normal hooks/signing and fixed-head registry submission complete the worker handoff; canonical sessions and generated stores remain untouched.
