# Wilson activation compatibility with Lean 4.36.0-rc1

The two owned modules compile with Lean/Mathlib 4.36.0-rc1. The final targeted wrapper run exited 0 with **6,737 jobs**. All **81 declaration headers** and **63 existing assertion commands** are preserved exactly; both modules still contain zero `sorry` tokens. No options, axioms, imports, definitions, or theorem statements were added or weakened.

## Scope and changes

- `PhysProof/Physics/QFT/Constructive/WilsonActivatedConnectivity.lean`: keep the plaquette-graph adjacency proof explicitly typed before concatenating a walk, and project its shared-edge witness without destructing the adjacency proof used by a walk constructor. This lets subsequent rewriting use the original graph type under the new transparency rules.
- `PhysProof/Physics/QFT/Constructive/WilsonActivatedTwoCopy.lean`: update finite-product and lower-integral lemma names; use the current probability-map instance and explicit measurability argument to `Measure.map_smul`; use the nonnegative-real product inequality; normalize multiplication directly in the prescribed-links bound; and keep the zero-mass comparison explicitly at zero.

The mathematical definitions, physical scope, zero-coupling controls, and original axiom checks are unchanged.

## Exact validation inputs

The reviewed dependency base is `5c79255e03100e7eae9dbfc7bcc2299566e06fc8`, the coordinator's combined upgrade tree. The new worker branch is `codex/lean436-wilson-two-copy-2026-10-23`. Registry task `lean436-wilson-two-copy-2026-10-23` owns only these two Lean paths and this evidence directory, and depends on the umbrella upgrade task.

Validation privately borrowed 58 Lean/config inputs from the coordinator's combined working tree. Their full hashes, source location, and observation time are in `borrowed-inputs.json`; `borrowed-inputs.patch` captures their exact differences from the dependency base. These inputs are validation dependencies, not changes submitted by this worker. They were restored before committing. `cache-reuse.json` records a private reflink copy of already completed dependency and project build artifacts from the trust-audit worker; there are no shared build-directory symlinks.

`build-receipt.json` records the exact wrapper command, environment, wrapper hash, start/end times, exit status, and before/after source and configuration hashes. All 60 owned-plus-borrowed inputs were stable during the successful run. `source-hashes.json` identifies the two passing source files, and `statement-audit.json` records the header/assertion/admission checks. The first failed iteration is retained as `build01.log` and its receipt; its one remaining error was an extra explicit argument to the now-implicit `zero_le` lemma.

To repeat this local compilation in an isolated checkout of the submitted commit with the declared dependencies available:

```sh
git apply META/lean436-wilson-two-copy-2026-10-23/borrowed-inputs.patch
python3 META/lean436-wilson-two-copy-2026-10-23/validate.py
```

The validator checks the borrowed hashes before invoking the absolute worker `scripts/lake-build.sh` path with `LAKE_NO_EMIT=1`, `LAKE_QUIET=1`, `LEAN_NUM_THREADS=2`, and affinity to CPUs 2 and 3. It checks hashes again afterward. The checked targets are the two complete modules, including their existing inline controls and guards.

## Evidence limits and handoff

This is a successful incremental local compilation with private reused artifacts and explicit guard checks. It is not an independent clean build, a whole-environment replay, a strict multi-kernel certificate, canonical integration, or publication. The coordinator must compose this fixed submission with the other upgrade ports and run integration-wide validation and verification. This worker has not modified the canonical checkout or run global lifecycle/publishing commands.
