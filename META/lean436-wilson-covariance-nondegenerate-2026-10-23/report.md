# Lean 4.36 Wilson covariance and nondegeneracy compatibility

This worker starts from signed predecessor `56fd7898eb2e6b26ce85bb56234287fc6724bd02` on coordinator-approved successor branch `codex/lean436-wilson-covariance-nondegenerate-2026-10-23`.

`WilsonCovarianceComparison.lean` adds explicit pointwise goal views before rewriting the absolute value of products. `WilsonTorusNondegenerate.lean` explicitly unfolds the two existing four-dimensional observable definitions in the corresponding center-flip proofs. Exact replacement comparison confirms that all other source bytes remain unchanged. All 62 declaration headers (including same-line attributes), 55 assertion commands, computational definitions, imports and options are preserved. There are no new admissions or options.

Both targets passed together through the absolute project wrapper: 7277 jobs, exit 0, with all 76 owned and borrowed input hashes unchanged. The receipt records the exact command, CPU affinity 2,3, two Lean threads, and `LAKE_NO_EMIT=1`. This is an incremental local compilation using private dependency artifacts; it does not establish a clean full build or independent multi-kernel replay.

The 74 borrowed source/configuration inputs were privately reinstalled from the same hash-bound snapshot used by the passing constructive4 predecessor, then restored to HEAD before commit. Their exact provenance and patch are recorded. No running canonical19 inputs, other seat sources, global lifecycle state, or public deployment were modified.

Evidence: `build-receipt.json`, `build-final.log`, `build-final-console.log`, `statement-audit.json`, `preservation-review.json`, `source-hashes.json`, `baseline.json`, `borrowed-inputs.json`, `borrowed-inputs.patch`, and `validate.py`. Submission, integration and publication remain separate.
