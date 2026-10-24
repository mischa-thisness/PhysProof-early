# Scalar joint spectral compatibility with Lean 4.36.0-rc1

`PhysProof/Physics/QFT/FreeField/ScalarJointSpectralConstruction.lean` now compiles with Lean/Mathlib 4.36.0-rc1. The targeted wrapper run exited 0 with **18,245 jobs**, preserving all **22 declaration headers** and **11 existing assertions** exactly. The file still has zero `sorry` tokens; no options, imports, axioms, definitions or mathematical statements changed.

The existing `measurable_frequency` proof now uses `measurable_pi_iff.mpr` for the constant one-coordinate tuple map. An explicit `change` exposes the same frequency function in the goal before simplifying the one-element finite sum. This preserves the original measurable map, frequency normalization and joint-PVM construction. The first iteration's insufficient simplifier-only attempt is retained in `build01.log` and its receipt.

## Inputs and validation

The coordinator authorized this successor lane in the clean Poincare Fourier worktree, on branch `codex/lean436-scalar-joint-2026-10-23` at exact predecessor `d7b072ed5d7923048375d5c90be5fdf65129d022`. Task `lean436-scalar-joint-2026-10-23` owns only this Lean file and this evidence directory, and depends on the canonical-frontier task. The predecessor's source repair and evidence are already separately submitted.

Validation reinstalled the 63 frozen combined Lean/config inputs used by the preceding Poincare Fourier run. `borrowed-inputs.json` preserves their exact SHA256 hashes and source provenance, and `borrowed-inputs.patch` contains the exact differences needed to reproduce them from this submitted source. Every borrowed tracked input was restored before commit. Completed project artifacts were copied privately as recorded in `cache-reuse.json`; there are no shared build-directory symlinks.

`build-receipt.json` records the wrapper command, environment, wrapper hash, timestamps, exit status, and before/after source/configuration hashes. All 64 owned-plus-borrowed inputs were stable. `statement-audit.json` records preservation checks, and `source-hashes.json` identifies the passing source bytes. The full module build includes all existing inline controls and axiom assertions.

For an isolated checkout with the declared dependency packages available:

```sh
git apply META/lean436-scalar-joint-2026-10-23/borrowed-inputs.patch
python3 META/lean436-scalar-joint-2026-10-23/validate.py
```

The validator checks borrowed hashes, invokes the absolute local `scripts/lake-build.sh` wrapper with `LAKE_NO_EMIT=1`, `LAKE_QUIET=1`, `LEAN_NUM_THREADS=2`, and CPU affinity 2,3, and rechecks hashes afterward.

This is successful incremental local compilation with private reused artifacts. It is not an independent clean build, whole-environment replay, strict multi-kernel certification, canonical integration, or publication. The coordinator owns those remaining integration-wide gates; this worker has not changed the canonical checkout or run global lifecycle/publishing commands.
