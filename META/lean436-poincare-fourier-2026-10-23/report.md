# Poincare Fourier compatibility with Lean 4.36.0-rc1

`PhysProof/Physics/QFT/FreeField/PoincareFourierAction.lean` now compiles with Lean/Mathlib 4.36.0-rc1. The targeted wrapper run exited 0 with **18,193 jobs**, preserving all **12 declaration headers** and **eight existing assertions** exactly. The file still has zero `sorry` tokens; no options, imports, axioms, definitions or mathematical statements changed.

Two explicit `change` steps resolve the new elaboration behavior. The volume pushforward proof exposes the matrix-vector function underlying `Matrix.toLin'`. The concrete rational-boost control exposes the same raw `sl2cToLorentzMatrix` before its existing finite-coordinate calculation. The latter's simplifier no longer needs to unfold the surrounding monoid homomorphism.

## Inputs and validation

The coordinator authorized this successor lane in the clean Wilson worktree, on branch `codex/lean436-poincare-fourier-2026-10-23` at exact predecessor `bae868f4102bc12040ae2b1142b2fae9098f79d0`. Task `lean436-poincare-fourier-2026-10-23` owns only this Lean file and this evidence directory, and depends on the canonical-frontier task. The predecessor's two Wilson source repairs and evidence are already separately submitted.

The validation privately borrowed 63 current combined Lean/config inputs, listed with exact SHA256 hashes and source provenance in `borrowed-inputs.json`. `borrowed-inputs.patch` preserves the exact differences needed to reproduce those inputs from this submitted source. All borrowed tracked files were restored before commit. Previously completed project artifacts were copied privately as recorded in `cache-reuse.json`; no shared build-directory symlinks were used.

`build-receipt.json` records the wrapper command, environment, wrapper hash, timestamps, exit status, and before/after source/configuration hashes. All 64 owned-plus-borrowed inputs were stable. `statement-audit.json` records preservation checks, and `source-hashes.json` identifies the passing source bytes. The build includes all existing inline controls and axiom assertions.

For an isolated checkout with the declared dependency packages available:

```sh
git apply META/lean436-poincare-fourier-2026-10-23/borrowed-inputs.patch
python3 META/lean436-poincare-fourier-2026-10-23/validate.py
```

The validator checks borrowed hashes, invokes the absolute local `scripts/lake-build.sh` wrapper with `LAKE_NO_EMIT=1`, `LAKE_QUIET=1`, `LEAN_NUM_THREADS=2`, and CPU affinity 2,3, and rechecks hashes afterward.

This is successful incremental local compilation with private reused artifacts. It is not an independent clean build, whole-environment replay, strict multi-kernel certification, canonical integration, or publication. The coordinator owns those remaining integration-wide gates; this worker has not changed the canonical checkout or run global lifecycle/publishing commands.
