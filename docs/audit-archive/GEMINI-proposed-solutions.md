# Proposed Solutions and Architectural Improvements

> **Resolution (Session 214, 2026-04-15):**
> (1) Contagion: source-level count (33) is correct; kernel transitive closure (139) now surfaced alongside it. `constructiveProofChain` is infrastructure, not math — deprioritized.
> (2) `native_decide`: already isolated in dedicated files. Certified evaluator is aspirational, not near-term.
> (3) Spectral bottleneck: `stepApprox_convergence` axiomatized in session 211 via `MathLibDebt.lean`.
> (4) Mathlib gaps: already isolated in `Axioms/MathLibDebt.lean`.
> (5) CI contagion: `sorryInDef` build-gated linter already prevents new def-level sorrys.

## 1. Addressing Axiom Contagion (Immediate Priority)
The most dangerous structural flaw is the presence of `sorry` inside definitions (`def`, `instance`, `abbrev`), which poisons downstream computations.
- **Action:** Refactor the 13 sorry'd definitions (identified in `.contagion-db`). 
- **Critical Target:** `constructiveProofChain` (17 downstream dependencies). Provide a mocked or trivial structure to fulfill the typechecker so that computation can proceed without `sorry`.
- **High Target:** `segalFieldFn` and `freeScalarField`. Resolving these or providing a non-computable axiomatization instead of a `sorry` definition will unblock the `free_scalar_has_mass_gap` milestone.

## 2. Resolving `native_decide` Warnings
The usage of `native_decide` in the Brainfuck execution proofs (`GapCorrectnessComputation.lean`) is a pragmatic choice to bypass Lean's symbolic execution bottlenecks (reducing 2-hour compilations to seconds).
- **Short-term Solution:** Keep the `native_decide` proofs isolated in specific files (as is already done) and clearly document them as part of the Trusted Code Base (TCB). Suppress or explicitly acknowledge the warnings during the build.
- **Long-term Formalization:** Migrate toward "Computational Reflection". Instead of `native_decide`, write a certified evaluator in Lean and prove its correctness against the operational semantics. While `native_decide` trusts the compiler, a certified evaluator executed with `reduceBool` or `decide` (if performance allows) could stay within the kernel. If the evaluation is still too slow, the project must rely on Lean4Lean's verifier to validate the compiler's output, anchoring the `native_decide` trust.

## 3. Breaking the Spectral Theory Bottleneck
The project explicitly identifies `stepApprox_convergence` as the architectural blocker for Pillar 1 (Yang-Mills Mass Gap).
- **Action:** Shift resources to finalize the design choice for unbounded operators. Implementing the bounded transform restructure is likely more mathematically robust in Lean than managing manual 1/m-width interval limits. Completing this will cascade through the dependency graph, unlocking `spectral_measure`, `stones_thm`, and eventually the Wightman axioms.

## 4. Bridging Mathlib Gaps
The codebase has a dedicated `Axioms/MathLibDebt.lean` layer.
- **Action:** Continue isolating Mathlib gaps (e.g., `noSmallSubgroups`, `simply_connected` spaces). Treat these as explicit axioms in the `MathLibDebt` layer rather than scattering `sorry` throughout the `LieGroup` files. This keeps the physics proofs clean and clearly delineates what relies on pending upstream Lean community efforts.

## 5. CI / Verification Pipeline
- **Action:** Integrate `scripts/axiom-contagion.py` into the CI build step (`make build`). The build should fail if a new `sorry` is introduced into a `def` or `instance`, enforcing a strict "no new contagion" policy.
