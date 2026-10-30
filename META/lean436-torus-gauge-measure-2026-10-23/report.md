# Lean 4.36 Wilson torus gauge measure compatibility

This worker ports `PhysProof/Physics/QFT/Constructive/WilsonTorusGaugeMeasure.lean` from the exact signed predecessor `a79dcaed149c67f7f5abbf00e913ab0a827401fa`, using the coordinator-authorized successor branch `codex/lean436-torus-gauge-measure-2026-10-23`.

Two proof-body changes adapt the current Mathlib API: `inferInstance` supplies the probability measure instance for a pushforward, and the existing measurability proof for the site gauge is supplied explicitly to `Measure.map_smul`. Exact replacement checking confirms that every other byte is unchanged, including computational definitions, theorem statements, imports and options. The declaration audit includes same-line attributes and preserves 18 headers and 15 assertion commands. No sorry tokens or new options were introduced.

The targeted absolute `scripts/lake-build.sh` invocation passed with 6,875 jobs, exit 0, and unchanged input hashes. It ran with `LAKE_NO_EMIT=1`, `LAKE_QUIET=1`, `LEAN_NUM_THREADS=2` and CPU affinity 2,3. The receipt records the exact command and inputs. This is an incremental local compilation using private reused dependency artifacts; it is not a clean full-library build or a separate multi-kernel certificate.

The 74 borrowed source/configuration inputs are the same private snapshot used for the passing constructive4 predecessor. Their hashes and snapshot provenance are in `borrowed-inputs.json`; the exact patch is in `borrowed-inputs.patch`. All were restored to this branch's HEAD before commit. No other seat's files, global lifecycle state, canonical reports or publication state were changed.

Evidence: `build-receipt.json`, `build-final.log`, `build-final-console.log`, `statement-audit.json`, `preservation-review.json`, `source-hashes.json`, `baseline.json` and `validate.py`. Reproduction requires applying the recorded borrowed-input patch on the stated base, using the pinned private dependency environment, then running the validator. Submission, integration and publication remain separate.
