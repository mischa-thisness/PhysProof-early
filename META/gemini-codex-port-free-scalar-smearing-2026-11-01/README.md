# Codex RC2 port, batch `free-scalar-smearing`

Evidence for registry task `claude-codex-port-free-scalar-smearing-2026-11-01`. It carries Codex's 3 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` plus batch(es) `free-scalar-locality` integrated first |
| Codex heads merged | `b8c1b14ee1abb2152f3eb0c38e301094a94a32f3` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `ca4333e547a89123523a549c63d7e03994be929f` |
| Patched tree | `0d69826f116533264338ee00a413ecb9ad5ba8d5` (local candidate commit `f78a07eaa5a38dbc84621e663f2b323ec9825664`) |
| port.patch | sha256 `4ee7bdd0b2e4b01aa22891eb1e4e09c2a69a621523edf558b64e023d60f7803e`, files: `PhysProof/Analysis/CStarAlgebra/FourExponentialDecomposition.lean`, `PhysProof/Analysis/CStarAlgebra/StrongExponentialApproximation.lean`, `PhysProof/Analysis/Distribution/SchwartzCutoffApproximation.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarCompactSmearingApproximation.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarNormControlledApproximation.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarUniformCovarianceTransfer.lean`, `PhysProof/Physics/QFT/FreeField/SegalSmearingStrongContinuity.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `free-scalar-compact-smearing-approximation-2026-10-26` | `157081aa296fa19d3d654db3c9cf0a337a7c08fa` | `codex/free-scalar-compact-smearing-approximation-2026-10-26` | `META/free-scalar-compact-smearing-approximation-2026-10-26`, `PhysProof/Analysis/Distribution/SchwartzCutoffApproximation.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarCompactSmearingApproximation.lean`, `PhysProof/Physics/QFT/FreeField/SegalSmearingStrongContinuity.lean` | submitted |
| `free-scalar-norm-controlled-approximation-2026-10-27` | `00363bf7dd8a9fdbd14a736a9854d5cda8b35f15` | `codex/free-scalar-norm-controlled-approximation-2026-10-27` | `META/free-scalar-norm-controlled-approximation-2026-10-27`, `PhysProof/Analysis/CStarAlgebra/FourExponentialDecomposition.lean`, `PhysProof/Analysis/CStarAlgebra/StrongExponentialApproximation.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarNormControlledApproximation.lean` | submitted |
| `free-scalar-uniform-covariance-transfer-2026-10-27` | `b8c1b14ee1abb2152f3eb0c38e301094a94a32f3` | `codex/free-scalar-uniform-covariance-transfer-2026-10-27` | `META/free-scalar-uniform-covariance-transfer-2026-10-27`, `PhysProof/Physics/QFT/FreeField/FreeScalarUniformCovarianceTransfer.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:12Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> <main with free-scalar-locality integrated>
git merge --no-ff b8c1b14ee1abb2152f3eb0c38e301094a94a32f3
git apply --index META/claude-codex-port-2026-11-01/free-scalar-smearing/port.patch
git write-tree   # expect 0d69826f116533264338ee00a413ecb9ad5ba8d5 on the candidate base recorded in candidate.json
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| SchwartzCutoffApproximation | multiplier_derivative_bound (theorem) | Changed `exact Finset.prod_le_one (fun _ _ => norm_nonneg _) (fun _ _ => dilation_norm n)` to `exact Finset.prod_le_one₀ (...)`. The arguments are unchanged. | Mathlib renamed the lemma. In RC2, `Finset.prod_le_one` is the ordered-commutative-monoid version with one hypothesis (Mathlib/Algebra/Order/BigOperators/Group/Finset.lean:172; old `prod_le_one'` is deprecated at :175, since 2026-09-01). The two-hypothesis nonnegativity version is now `Finset.prod_le_one₀` (Mathlib/Algebra/Order/BigOperators/GroupWithZero/Finset.lean:78). | no |
| SegalSmearingStrongContinuity | cutoffFamily (def; only its proof field `map_smul'` changed) | In the `map_smul'` proof field, changed `simpa only [RCLike.real_smul_eq_coe_smul (K := ℂ)] using` to `... using!`. The header and every data field (`toFun`, the mkContinuous bound and the bound proof) are byte-identical. This is still a change inside a data def's body, so I am reporting it here. | `simpa ... using h` now closes at reducible transparency. `using!` restores the default-transparency close (Lean core: Lean/Elab/Tactic/Simpa.lean:54,169; Init/Tactics.lean:816-831). The two sides differed only by `cutoffOperator N g Ψ` vs `segalField g Ψ` and `(RingHom.id ℝ) r`, which are defeq by unfolding. | no |
| SegalSmearingStrongContinuity | continuous_small_core (theorem) | Changed `((continuous_iterated ⟨N, hN⟩ n).comp continuous_subtype_val).const_smul _` to `....fun_const_smul _`. | `Continuous.const_smul` now concludes `Continuous (c • g)` (the Pi-instance smul). `@[to_fun]` generates the lambda-form `Continuous.fun_const_smul` (Mathlib/Topology/Algebra/ConstMulAction.lean:110-111). | no |
| FreeScalarCompactSmearingApproximation | continuous_shellSchwartz (theorem) | Changed `simpa only [toComplexSchwartz_eq] using` to `... using!`. | `simpa using` closes at reducible transparency in RC2 (Lean/Elab/Tactic/Simpa.lean:54,169). The remaining gap is `SchwartzSpace4` vs `SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℝ`: a def plus its topology instance, defeq only at default transparency. | no |
| FreeScalarCompactSmearingApproximation | continuous_massShellRestriction (theorem) | Changed `simpa only [massShellRestriction_eq_toLp] using` to `... using!`. | Same reducible-transparency simpa close (Lean/Elab/Tactic/Simpa.lean:54,169). The gap is `(fun f => f.toLp 2 μ) ∘ massShellRestrictionSchwartz m hm` vs `massShellRestriction m hm` into `OneParticleSpace m hm`, defeq only at default transparency. | no |
| FourExponentialDecomposition | norm_sub_one_lt_two (theorem) | Changed `simpa only [norm_one, AddSubgroupClass.coe_norm] using norm_sub_le (1 : A) (ℜ (u : A))` to `... using! ...`. | Reducible-transparency simpa close (Lean/Elab/Tactic/Simpa.lean:54,169). The gap is `Real.instLE` vs `Real.instPreorder.toLE`, plus a subtype-norm coercion. | no |
| StrongExponentialApproximation | tendsto_expRealPart_apply (theorem) | Changed `simpa only [norm_smul, Complex.norm_I, one_mul, AddSubgroupClass.coe_norm] using` to `... using!`. | Reducible-transparency simpa close (Lean/Elab/Tactic/Simpa.lean:54,169). The gap is `Real.instPreorder.toLE` vs `Real.instLE`, and `‖ℜ x‖` vs `‖↑(ℜ x)‖`. | no |
| StrongExponentialApproximation | tendsto_star_expRealPart_apply (theorem) | Changed `simpa only [norm_smul, norm_neg, Complex.norm_I, one_mul, AddSubgroupClass.coe_norm] using` to `... using!`. | Same as tendsto_expRealPart_apply: reducible-transparency simpa close (Lean/Elab/Tactic/Simpa.lean:54,169). | no |
| FreeScalarNormControlledApproximation | bounded_operator_approximation (theorem) | Changed `simp only [map_sum, map_smul] at he` to `simp only [map_sum, StarSubalgebra.subtype_apply, SetLike.val_smul] at he`. The rest of the proof is unchanged. | Using `map_smul` on `S.subtype : ↥S →⋆ₐ[ℂ] Op m hm` needs `MulActionSemiHomClass (↥S →⋆ₐ[ℂ] Op m hm) ?_ ?_ ?_`. On RC2 that instance search hits the 20000-heartbeat synthInstance limit (deterministic timeout). I did not find out why. The fix rewrites the subtype hom to the coercion (Mathlib/Algebra/Star/Subalgebra.lean:200, `StarSubalgebra.subtype_apply`) and pushes the coercion through the smul with `SetLike.val_smul` (Mathlib/GroupTheory/GroupAction/SubMulAction.lean:120). The resulting `he` has the same shape that the later `change` and `exact` steps expect. No heartbeat option was added. | no |
| FreeScalarUniformCovarianceTransfer | vacuumCovariance_eq_inner_star (theorem) | Replaced `rw [vacuumCovariance, ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_left]` with `rw [vacuumCovariance, ContinuousLinearMap.star_eq_adjoint]`, then `congr 1`, then `exact (ContinuousLinearMap.adjoint_inner_left A _ _).symm`. | Two RC2 changes combine here. (1) Lean core's new `backward.isDefEq.respectTransparency.types` (default true; Lean/Meta/ExprDefEq.lean:57-60, 534-544, 674) stops the transparency bump to default when checking a metavariable assignment's type. So `vacuum (OneParticleSpace m hm) : BoseFockSpace _` no longer unifies at instances transparency with a mvar of type `ScalarFockSpace m hm`, which is a plain def (PhysProof/Physics/QFT/FreeField/ScalarField.lean:936). (2) In RC2 the `_` in `@inner ℂ (ScalarFockSpace m hm) _` elaborates to `CStarModule.toInner` through `WithCStarModule.instCStarModuleComplex` (Mathlib/Analysis/CStarAlgebra/Module/Constructions.lean:353; I saw this with pp.explicit `#print` in a scratch copy). Mathlib's own note there says this instance is not reducibly defeq to `InnerProductSpace.toInner`. So the keyed `rw` finds no match. `exact` unifies at default transparency. | no |
| FreeScalarUniformCovarianceTransfer | zero_covariance_control (theorem) | Replaced `simp [vacuumCovariance]` with `simp only [vacuumCovariance]`, then `set v : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)`, then `simp`. | Same mvar-type transparency change (Lean/Meta/ExprDefEq.lean:57, 674). `inner_zero_right` and `ContinuousLinearMap.zero_apply` cannot take a `BoseFockSpace`-typed vacuum where `ScalarFockSpace m hm` is expected. `set` retypes the vector as `ScalarFockSpace m hm`, and plain `simp` then closes the goal. | no |
| FreeScalarUniformCovarianceTransfer | identity_covariance_control (theorem) | Kept the existing `have hn` and the final `simp`. Replaced `simp only [vacuumCovariance, ContinuousLinearMap.one_apply, inner_self_eq_norm_sq_to_K]` and `erw [hn]` with: `simp only [vacuumCovariance]`; then `set v : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)`; then `have hvv : @inner ℂ (ScalarFockSpace m hm) _ v v = 1`, proved by `have h : ... = ((‖v‖ : ℝ) : ℂ) ^ 2 := inner_self_eq_norm_sq_to_K v` followed by `rw [h, show ‖v‖ = 1 from hn]` and `simp`; then `simp only [ContinuousLinearMap.one_apply, hvv]`. | Same two causes as vacuumCovariance_eq_inner_star: the mvar-type transparency change (Lean/Meta/ExprDefEq.lean:57, 674) and the inner instance now being the CStarModule one (Mathlib/Analysis/CStarAlgebra/Module/Constructions.lean:353). Together they stopped `one_apply` and `inner_self_eq_norm_sq_to_K` from firing, so the `erw [hn]` pattern `‖vacuum‖` never appeared. The lemma is now applied by `have`/`exact` at default transparency instead. | no |

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Analysis.CStarAlgebra.FourExponentialDecomposition PhysProof.Analysis.CStarAlgebra.StrongExponentialApproximation PhysProof.Analysis.Distribution.SchwartzCutoffApproximation PhysProof.Physics.QFT.FreeField.FreeScalarCompactSmearingApproximation PhysProof.Physics.QFT.FreeField.FreeScalarNormControlledApproximation PhysProof.Physics.QFT.FreeField.FreeScalarUniformCovarianceTransfer PhysProof.Physics.QFT.FreeField.SegalSmearingStrongContinuity` exited 0 after 4.7 s: Build completed successfully (20421 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
- **Honesty detectors** (`detector-diff.json`, run with `--root` on exported trees of the base and the candidate; keys exclude line numbers):

| Detector | Base | Candidate | Added | Removed |
|---|---|---|---|---|
| conditional-form | 28 | 28 | 0 | 0 |
| unused-hyp | 481 | 487 | 6 | 0 |
| axiom-discharge | 56 | 56 | 0 | 0 |
| exfalso | 1 | 1 | 0 | 0 |
  - added `unused-hyp`: `tendsto_apply_of_bound` (PhysProof/Analysis/CStarAlgebra/StrongExponentialApproximation.lean:23, low)
  - added `unused-hyp`: `bounded_operator_approximation` (PhysProof/Physics/QFT/FreeField/FreeScalarNormControlledApproximation.lean:144, low)
  - added `unused-hyp`: `uniform_covariance_of_bounded` (PhysProof/Physics/QFT/FreeField/FreeScalarUniformCovarianceTransfer.lean:164, low)
  - added `unused-hyp`: `series_bound` (PhysProof/Physics/QFT/FreeField/SegalSmearingStrongContinuity.lean:110, low)
  - added `unused-hyp`: `uniformRadius_le` (PhysProof/Physics/QFT/FreeField/SegalSmearingStrongContinuity.lean:103, low)
  - added `unused-hyp`: `uniformRadius_pos` (PhysProof/Physics/QFT/FreeField/SegalSmearingStrongContinuity.lean:98, low)

  All 6 added finding(s) are in files this batch adds, and every one is already reported by the same detectors on Codex's unported source (`5bbe7080f` against main): they belong to Codex's submitted content, and the port adds none. They are low-confidence unused-hypothesis hits unless marked high.

- **Statement preservation** (`preservation-receipt.json`, `tools/preserve-port.py`). The ported, Lake-built declarations are compared with (a) Codex's original source compiled on the same RC2 toolchain by the probe frontend `tools/ForceFrontend.lean.txt` (structural type hashes, and data-value hashes with proof subterms erased), (b) Codex's own Lean 4.30 build in Codex's task worktree (pretty-printed types), and (c) source text: declaration headers, `assert_pure_kernel`/`assert_no_sorry` lines byte-identical, `#print axioms` set, and no added sorry/admit/native_decide/axiom/opaque/implemented_by/maxHeartbeats tokens.

| Module | Decls (ported/RC2-orig/4.30) | Type hash changed | Data changed beyond proofs | pp type differs vs 4.30 | Headers identical | Guards identical | Preserved |
|---|---|---|---|---|---|---|---|
| FourExponentialDecomposition | 6/6/6 | 0 | 0 | 0 | yes | yes | yes |
| StrongExponentialApproximation | 15/15/15 | 0 | 0 | 0 | yes | yes | yes |
| SchwartzCutoffApproximation | 37/37/37 | 0 | 0 | 0 | yes | yes | yes |
| FreeScalarCompactSmearingApproximation | 41/41/45 | 0 | 0 | 0 | yes | yes | yes |
| FreeScalarNormControlledApproximation | 10/10/11 | 0 | 0 | 0 | yes | yes | yes |
| FreeScalarUniformCovarianceTransfer | 18/18/18 | 0 | 0 | 0 | yes | yes | yes |
| SegalSmearingStrongContinuity | 19/19/19 | 0 | 0 | 0 | yes | yes | yes |

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **critical** (free-scalar-uniform-covariance-transfer-2026-10-27): Suspected unsatisfiable premise. BoundedCovarianceEstimate m hm Δ C is very likely false for the free scalar net at every Δ>0 and every C. If so, hasMassGap_of_bounded_estimate is vacuous, uniform_covariance_of_bounded has no nontrivial instance (for Δ≤0 its conclusion is close to the trivial bound |cov| ≤ 2‖A‖‖B‖), and the report and next-step.md point at a false target when they name the 'geometry-independent bounded-region estimate' as the remaining obligation to prove.
- **minor** (free-scalar-uniform-covariance-transfer-2026-10-27): With respect to the mass gap, the capstone is in conditional form: its premise is hasMassGap's own covariance clause restricted to bounded regions, with the same C, Δ, d and norm shape. No honest _unconditional companion is added; conditional-contract.md argues an exemption because the theorem is restriction removal.
- **minor** (free-scalar-norm-controlled-approximation-2026-10-27): Every positive control instantiates the headline theorems only on box-local or compactly supported inputs, where bounded-region approximation is trivially available. No control witnesses the theorems' content for an operator or test that is not already in a bounded-region algebra. 'Acts nontrivially ... even when applied through the unbounded full-region algebra' overstates what the control shows.
- **minor** (free-scalar-norm-controlled-approximation-2026-10-27): The 'zero' control does not exercise bounded_operator_approximation. It picks V = ∅ and B = 0 by hand, proves only trivial facts (0 ∈ algebra ∅, ‖0‖ ≤ 4‖0‖), and omits the adjoint-error clause of the endpoint.
- **minor** (free-scalar-norm-controlled-approximation-2026-10-27): The docstring overstates the control. It shows only that -1 ∈ unitary ℂ with ‖-1-1‖ = 2. It does not show that the four-exponential decomposition, or the 2‖x‖ normalization, actually needs the strict chart premise, since -1 = exp(iπ) is still an exponential of a selfadjoint element.

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- **minor**: The edit is inside a def body: the `map_smul'` proof field of `cutoffFamily` changed from `simpa ... using` to `using!`. The porter reported it, and it changes no data.

## For the integrator

- Scientific flag (not a port defect; the Lean is an honest implication and ports unchanged). The audit agent found, and three independent skeptics (geometry, analysis, literature lenses; `masgap-verify.json`) could not refute, that `BoundedCovarianceEstimate m hm Δ C` (FreeScalarUniformCovarianceTransfer.lean:151) is false for the free scalar net for every Δ > 0 and C, modulo the classical, unformalized one-particle timelike-tube density (Holmgren-John unique continuation for Klein-Gordon; Borchers 1961, Araki 1963). Then `hasMassGap_of_bounded_estimate` (:213) and `uniform_covariance_of_bounded` (:163) are vacuous implications. The root cause is main's `HKTheory.hasMassGap` (PhysProof/Physics/QFT/Axioms/HaagKastler.lean:464-478 at 6e341a143), whose pairwise-interval separation is not invariant under causal completion. Codex's later task `free-scalar-finite-tube-covariance-reduction-2026-10-27` (batch `free-scalar-covariance`) already proves the implication in Lean (`no_bounded_estimate_of_tube_approximation`). A separate project thread, "Fix the vacuous mass-gap definition", owns the definition question; nothing here changes main.
- Depends on batch `free-scalar-locality` by Git ancestry (Codex's chain is linear), although no module here imports it.
- Wire the batch's new leaf modules into the root import list `PhysProof.lean` (integrator-owned) so that the default build and root-keyed census and environment scans see them.
- None of this batch's new modules is imported by `PhysProof.lean`, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
