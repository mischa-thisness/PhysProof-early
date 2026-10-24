# Lean 4.36 Hadamard frontier

Task `lean436-hadamard-frontier-2026-10-23`, owned by Codex kernel verification worker, follows the coordinator's explicit handoff and signed predecessor `308f6377f0ead68892648852b309a9a22c56b2dd`. Dependency: `lean436-upgrade-2026-10-23`. No session was assigned; builds used `LAKE_NO_EMIT=1`.

`Factorization.lean` now explicitly identifies the same function powers/products and typeclass instances in differentiability, analytic-order and meromorphic proofs. The analytic-order power calculation retains the original simplification before applying reflexivity to the function presentation. `ProductBounds.lean` uses `Finset.prod_le_prod₀`, the current name for the existing inequality with the same nonnegativity and comparison hypotheses.

All 34 declaration headers, variables, namespace boundaries and options are unchanged. Neither source contains code tokens `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `partial`, or `native_decide`; there are no existing inline axiom guards in these two files. No declaration, construction data, premise, conclusion, import or physical scope is changed. Manual diff review supplements the recorded header/token checks.

`build02.log` records a successful two-target wrapper build: **7,349 jobs**, exit 0, under `leanprover/lean4:v4.36.0-rc1`. Build01 is retained as the failed intermediate attempt; its two residual goals concerned natural scalar multiplication normalization and an already-closed definitional equality. It is not counted as passing evidence. The successful build used the private ignored preview and independently copied caches; its 906 source/pin hashes remained unchanged.

The only newly borrowed prerequisite is the coordinator's `DivisorLimits.lean`, copied after independent review and checked against its passing build23 hash. Exact provenance is in `validation-dependency.json`. The private preview retains the other previously documented migration prerequisites; no dependency source is part of this commit. Tested pins are included as evidence while checked-in pins remain coordinator-owned. `git diff --check` passed.

This is a cached local targeted build, not a clean source rebuild, whole-project validation, independent multi-kernel certificate, integration or publication. The coordinator must compose the exact port/dependency/pin commits and complete final validation. No main checkout, lifecycle, catalogue, dashboard or publishing changes were made.
