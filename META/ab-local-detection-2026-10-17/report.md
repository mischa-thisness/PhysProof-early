# Operational local detection for two specified AB extensions

Author: Codex AB local detection worker. Session unassigned. Exact reviewed dependency: ab-phase-channel-2026-10-17 at 88695b37ac2cb99bcad4af8fefca83b9eda3fb00. Scope is two new Lean modules plus this META directory.

## What is derived

The theory constructs path-Z projectors P_a and record-X projectors Q_b, then the local Kraus matrices P_a tensor I and I tensor Q_b. Completeness produces actual CPTP instruments. Their ordered products both equal P_a tensor Q_b. Thus the unnormalized selected branch is the same in either local order for every input matrix; for a density its trace is the Born probability of the constructed joint effect. Positivity is proved without normalizing a zero-probability branch.

The bridge proves that this Kraus-square effect equals the predecessor's jointReadout effect. Its sequential operational probability therefore agrees for every input density, not just the two numerical controls. This fills the implementation link from paired local operations to the existing joint observable. Local denotes separate tensor factors, not spacelike-separated particles.

## Fixed finite decision and controls

Paired outcome equality is explicitly coarse-grained from the normalized joint distribution. In the specified coherent extension it has probability 49/50; in the classically flagged extension it has probability 1/2. The finite decision samples five fresh copies through an explicit product distribution and declares the coherent alternative only when all five pairs agree. Its classical false-positive probability is exactly 1/32, strictly positive and below 1/20. Its coherent power is exactly (49/50)^5, above 9/10 and strictly below 1. Both wrong decisions remain possible. This is not a posterior probability or a universal environment classification.

The basis-access control replaces record X with an actual record-Z joint POVM. Its full outcome distributions agree for the two different states. The existing path-only equality is retained for every path POVM. The distinguishing protocol therefore needs access to the specified record basis and paired labels. All outcomes are retained; the settings, five-copy sample size and rule are fixed before data. Fresh-copy independence and preparation are model assumptions. Detector loss, efficiency mismatch, adaptive stopping and apparatus calibration are not established.

## Provenance, preservation and handoff

source-audit.md records the primary text inspected and its precise scope. The new rational weights and decision thresholds are synthetic model parameters. All prior observations, uncertainty provenance, theorem types and admissions remain unchanged. The branch depends explicitly on the reviewed phase-channel predecessor; no absent probability/metrology branches were merged or copied. The existing finite ProbDistribution product constructor supplies the small fixed experiment.

The private cache was copied with reflinks under the donor build lock; sampled inode/hash checks are in cache-isolation.json. Compilation uses the repository wrapper, explicit worker identity, no assigned session and LAKE_NO_EMIT=1. Every attempted candidate and failed log is retained. Final source-bound build/review receipts and preservation checks accompany this report. Compilation is local incremental evidence, separate from clean replay, integration, publication and empirical identification. Canonical root imports and combined integration remain the integrator's decisions.

## Failed-attempt evidence limits

Target01 retains its frozen sources, original wrapper console, exit and hash receipt. Its separate actual wrapper raw log and exit/target sidecars were not captured before target02 overwrote them. It therefore lacks the raw-log/sidecar binding of later attempts. Target02's actual wrapper log was checked byte-identical to its retained console and its sidecars were copied. From target03 onward the runner captures the actual wrapper log and sidecars directly, preserving a separate console if bytes differ. Final full validation requires exact actual raw-log binding.

Target03 still failed the record-Z normalization proof: after removing the Hermitian wrapper, matrix-sum application needed its own simplification. The repair adds that lemma without changing any definitions or theorem statements.

## Frozen target result

Target04 passed 8,324 jobs, all 27 strict pure-kernel guards and zero warnings in the two new modules. Existing predecessor warnings remain visible in the logs. Theory SHA256 is `89c68212472ed9805a8ae24d6ceae0a073cec7885ce9e85e2d17eeb9ca91b349`; bridge SHA256 is `614dd422fe2e366c727af777bbff46ad1bda0613bf25dfa9b7048d23097d7464`. No source changes are planned after this freeze. Full root-plus-both-module validation and independent final review are recorded separately below.

## Final validation and review

Full05 exited0 after the normal command `bash scripts/lake-build.sh PhysProof PhysProof.Physics.Quantum.AharonovBohmLocalMeasurement PhysProof.Validation.QuantumInfo.AharonovBohmLocalDetectionBridge`. It passed 9,087 jobs with zero owned-source warnings and zero root-linter errors. The 27 strict guards and source hashes match target04 and the independent final source review, copied unchanged as independent-review.json. Existing predecessor/root warnings remain in the raw logs.

The final package binds the actual wrapper raw log, its exit/target sidecars, both frozen source snapshots, receipt and archive-member hashes. All five attempts remain retained, including the three failed candidates and the documented target01 evidence limit. No source changed after the successful target freeze. Publication, clean replay and integration are not asserted.
