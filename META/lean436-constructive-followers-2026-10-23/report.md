# Constructive-field followers on Lean 4.36.0-rc1

The four owned modules compile with Lean/Mathlib 4.36.0-rc1. The combined targeted wrapper run exited 0 with **18,233 jobs**. All **141 declaration headers** and **105 existing assertion commands** are unchanged. The four files still contain zero `sorry` tokens. No options, imports, axioms, definitions or theorem statements were added or weakened.

## Changes

- `WilsonTorusGauge.lean`: explicitly unfold the two existing observable definitions in their center-flip controls.
- `WilsonActivatedConnectionBound.lean`: expose the existing `Active` membership proposition before the stationary-path simplification.
- `WilsonActivatedSwap.lean`: give the measurable coordinate projections explicit configuration-space domains, use the current product-measurability and finite-sum continuity APIs, remove a tactic after its goal is already closed, and simplify the resulting `True ∧ True` branch explicitly.
- `ThermodynamicLimit.lean`: update the two nested finite-sum limit lemma names.

The actual observables, activation events, swap map, measures, thermodynamic-limit hypotheses, and physical scope are unchanged. Original inline controls and axiom assertions remain part of each full-module build.

## Exact inputs and validation

This coordinator-authorized successor branch, `codex/lean436-constructive-followers-2026-10-23`, starts at the signed ScalarJoint submission `f2abe9f4b642dc9b57ff27c21d4eefe61fc6d51c`. Registry task `lean436-constructive-followers-2026-10-23` owns only these four files and this evidence directory, and depends on the umbrella upgrade task. The preceding Wilson, Poincare Fourier, and ScalarJoint source/evidence submissions retain their separate identities.

Validation privately borrowed 74 Lean/config inputs from the coordinator's combined tree at `5f91241f9d0a57df30a5faef747b3d055d30cff5` plus its recorded working changes. `borrowed-inputs.json` records every hash and the observation time; `borrowed-inputs.patch` preserves the exact differences from this worker's base. Borrowed tracked inputs were restored before commit. `cache-reuse.json` describes private reuse of previously completed artifacts; there are no shared build-directory symlinks.

`build-receipt.json` records the exact wrapper command, environment, wrapper hash, timestamps, exit status, and before/after input hashes. All **78 owned-plus-borrowed inputs** were stable during the successful run. `statement-audit.json` records preservation checks; `source-hashes.json` binds the passing source bytes. The first iteration is retained as `build01.log` with its receipt: three modules passed, while the remaining swap proof required explicit simplification of `True ∧ True`.

To repeat the local compilation in an isolated checkout of this submitted source with the declared dependency packages available:

```sh
git apply META/lean436-constructive-followers-2026-10-23/borrowed-inputs.patch
python3 META/lean436-constructive-followers-2026-10-23/validate.py
```

The validator checks borrowed hashes before invoking the absolute local `scripts/lake-build.sh` wrapper with `LAKE_NO_EMIT=1`, `LAKE_QUIET=1`, `LEAN_NUM_THREADS=2`, and CPU affinity 2,3, and checks hashes again afterward.

This establishes successful incremental local compilation with private reused artifacts and the original guards. It does not establish an independent clean build, whole-environment replay, strict multi-kernel certification, canonical integration, or publication. The coordinator owns those integration-wide gates. This worker has not changed the canonical checkout or run global lifecycle/publishing commands.
