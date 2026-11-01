# Codex RC2 port, batch `e8`

Evidence for registry task `claude-codex-port-e8-2026-11-01`. It carries Codex's 6 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` |
| Codex heads merged | `e7c14ea7913ad66459f065d3ad9e413395700ee7` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `026a0a7b12c56e176d32dce9385ac0afb8967286` |
| Patched tree | `aff80d47b575da0f222530459b74e1f226cd2456` (local candidate commit `c8cbea686ddcc7fdeb23b8d5b82ed6237d36dda4`) |
| port.patch | sha256 `7d7644a6119627b509b1c20ee4e4b1ce38f1fe80edf8c32f300dc632a4eb9c5f`, files: `PhysProof/Algebra/LieGroup/E8GeckCompactCartan.lean`, `PhysProof/Algebra/LieGroup/E8GeckCompactManifold.lean`, `PhysProof/Algebra/LieGroup/E8GeckCompactTangent.lean`, `PhysProof/Algebra/LieGroup/E8GeckCompactTorus.lean`, `PhysProof/Algebra/LieGroup/E8GeckCompactTorusCentralizer.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `e8-geck-compact-manifold-2026-10-26` | `12ebe6c994830afd9d7ba4067c1d5cad1c9c210d` | `codex/e8-geck-compact-manifold-2026-10-26` | `META/e8-geck-compact-manifold-2026-10-26`, `PhysProof/Algebra/LieGroup/E8GeckCompactManifold.lean` | submitted |
| `e8-geck-compact-tangent-2026-10-26` | `5ce562d42418f0e817ce682fcc797ce1ec5a3551` | `codex/e8-geck-compact-tangent-2026-10-26` | `META/e8-geck-compact-tangent-2026-10-26`, `PhysProof/Algebra/LieGroup/E8GeckCompactTangent.lean` | submitted |
| `e8-geck-compact-cartan-2026-10-26` | `d36f9d4bb1683d8f39f4bc2f630d64ce0c408270` | `codex/e8-geck-compact-cartan-2026-10-26` | `META/e8-geck-compact-cartan-2026-10-26`, `PhysProof/Algebra/LieGroup/E8GeckCompactCartan.lean` | submitted |
| `e8-geck-compact-torus-2026-10-26` | `7843294c1fa03ec0fb89d6cfbf0c963820fd38f6` | `codex/e8-geck-compact-torus-2026-10-26` | `META/e8-geck-compact-torus-2026-10-26`, `PhysProof/Algebra/LieGroup/E8GeckCompactTorus.lean` | submitted |
| `e8-geck-compact-maximal-torus-2026-10-26` | `8627810620c4379b396ebfad3edaf0c58eb216a4` | `codex/e8-geck-compact-maximal-torus-2026-10-26` | `META/e8-geck-compact-maximal-torus-2026-10-26`, `PhysProof/Algebra/LieGroup/E8GeckCompactMaximalTorus.lean` | submitted |
| `e8-geck-compact-torus-centralizer-2026-10-26` | `e7c14ea7913ad66459f065d3ad9e413395700ee7` | `codex/e8-geck-compact-torus-centralizer-2026-10-26` | `META/e8-geck-compact-torus-centralizer-2026-10-26`, `PhysProof/Algebra/LieGroup/E8GeckCompactTorusCentralizer.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:07Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> 6e341a1436d059a9c86ec545f910422becbad5ae
git merge --no-ff e7c14ea7913ad66459f065d3ad9e413395700ee7
git apply --index META/claude-codex-port-2026-11-01/e8/port.patch
git write-tree   # expect aff80d47b575da0f222530459b74e1f226cd2456 when based on 6e341a1436d059a9c86ec545f910422becbad5ae
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| E8GeckCompactManifold | continuous_exponential | `simpa only [one_smul] using` -> `using!`; `hc.comp (continuous_const.smul continuous_subtype_val)` -> `hc.comp (continuous_const.fun_smul continuous_subtype_val)` | Lean core: `simpa ... using h` now closes at reducible transparency (Lean/Elab/Tactic/Simpa.lean; `using!` restores the default-transparency close). Mathlib: `Continuous.smul` now concludes `Continuous (f • g)` (Pi smul), and `@[to_fun]` generates `Continuous.fun_smul` for the pointwise lambda form (Mathlib/Topology/Algebra/MulAction.lean:131-133). The 4.30 unifier unfolded the Pi smul at default; RC2 checks the assignment at implicit transparency | no |
| E8GeckCompactManifold | sliceInverse_contDiffAt | `simpa only [slice_zero] using h` -> `using! h` | Lean core simpa reducible-transparency close (Lean/Elab/Tactic/Simpa.lean) | no |
| E8GeckCompactManifold | exponential_contDiff | `simpa only [operator_exponential] using he.comp ...` -> `using!` | Lean core simpa reducible-transparency close (the `exp ∘ subtypeL` vs `fun X => exp ↑X` mismatch) | no |
| E8GeckCompactManifold | transition_contDiffOn | `convert hc.contDiffWithinAt using 1` -> `convert! ...` | Mathlib `convert` now runs congr! with reducible post-transparency (Mathlib/Tactic/Convert.lean:80-86,119-125). `convert!` restores the 4.30 behaviour (:104-109,182-183) | no |
| E8GeckCompactManifold | multiplication_contMDiff | `convert h.contDiffWithinAt using 1` -> `convert!` | Mathlib convert transparency (Mathlib/Tactic/Convert.lean) | no |
| E8GeckCompactManifold | inversion_contMDiff | inner `simpa ... using hx` -> `using! hx`; `convert h.contDiffWithinAt using 1` -> `convert!` | Lean core simpa transparency; Mathlib convert transparency | no |
| E8GeckCompactManifold | operator_contMDiff | `convert h.contDiffAt.contDiffWithinAt using 1` -> `convert!` | Mathlib convert transparency | no |
| E8GeckCompactManifold | inclusion_hasMFDerivAt | `simpa only [...] using` -> `using!` (hd); `convert hd.hasFDerivWithinAt (s := Set.univ) using 1` -> `convert!` | Lean core simpa transparency (normed vs subtype instance paths, `exp ∘ subtypeL`); Mathlib convert transparency | no |
| E8GeckCompactManifold | tangent_adjoint | `simpa only [modelEquiv.apply_symm_apply] using (...)` -> `using!` | Lean core simpa transparency (TangentSpace 𝓘(ℝ,Operator) (operator 1) vs Space →L[ℝ] Space) | no |
| E8GeckCompactTangent | canonical_bracket_coordinates | appended final step `exact congrFun VectorField.lieBracketWithin_univ 0` | The `simp only [..., VectorField.lieBracketWithin_univ, ...]` rewrite no longer fires. After `identity_chart_center` rewrites, the target is not type-correct at implicit transparency (TangentSpace 𝓘 1 vs TangentSpace 𝓘 (extChartAt 1 1)). RC2 checks types at `.implicit` (backward.isDefEq.respectTransparency, Lean/Meta/ExprDefEq.lean:57-61), and the rw error names this. The leftover goal `lieBracketWithin V W univ 0 = lieBracket V W 0` is closed by the same Mathlib lemma (Mathlib/Analysis/Calculus/VectorField.lean:75-78) through elaboration at default transparency | no |
| E8GeckCompactTangent | chartField_differentiable | inserted `refine differentiableWithinAt_univ.mp ?_` before the unchanged simpa, and `using h` -> `using! h` | Same implicit-transparency type-correctness issue: simp cannot apply `differentiableWithinAt_univ` (Mathlib/Analysis/Calculus/FDeriv/Basic.lean:229) inside the hypothesis, so the lemma is applied to the goal by elaboration instead. Plus the simpa transparency change | no |
| E8GeckCompactTangent | inclusion_left_field | `using congrArg (fun L => L v) hc.symm` -> `using!` | Lean core simpa transparency (TangentSpace point mismatch g*1 vs g) | no |
| E8GeckCompactTangent | inclusionChart_contDiff | `simpa only [inclusionChart_eq] using exponential_contDiff` -> `using!` | Lean core simpa transparency | no |
| E8GeckCompactTangent | inclusionChart_derivative | `simpa only [...] using` -> `using!` | Lean core simpa transparency | no |
| E8GeckCompactTangent | inclusionChart_field | replaced `rw [hc]` with `have hcv : fderiv ℝ (operator ∘ φ.symm) X (chartField v X) = (mfderiv .. operator (φ.symm X)) ((mfderiv .. φ.symm X) (chartField v X)) := congrArg (fun L => L (chartField v X)) hc` then `rw [hcv]` | RC2 Mathlib `mfderiv_eq_fderiv` now reads `mfderiv% f x = (fromTangentSpace (f x)).symm ∘L fderiv 𝕜 f x ∘L fromTangentSpace x` (Mathlib/Geometry/Manifold/MFDeriv/NormedSpace.lean:786-790). So after `rw ... at hc` its LHS is no longer the bare `fderiv`, and `rw [hc]` finds no occurrence. `fromTangentSpace` is the identity cast (Mathlib/Geometry/Manifold/IsManifold/Basic.lean:1054-1064), so the applied equation is definitionally the old one | no |
| E8GeckCompactTangent | inclusion_bracket | two `simpa ... using` -> `using!` (ht and hp) | Lean core simpa transparency (`target ∈ 𝓝 0` vs `∀ᶠ X in 𝓝 0, X ∈ target`; `⇑L ∘ inclusionChart` vs lambda) | no |
| E8GeckCompactTangent | tangentEquiv (map_lie' proof field only; data `__ := modelEquiv.toLinearEquiv` unchanged) | `rw [adjointOperator_lie, model_adjoint, model_adjoint, model_adjoint]` -> `rw [adjointOperator_lie, model_adjoint (⁅v,w⁆ : Tangent), model_adjoint v, model_adjoint w]` | Lean core now checks metavariable assignment types at `.implicit` (Lean/Meta/ExprDefEq.lean:57-61,662-675). `?X : Model` cannot be assigned `⁅v,w⁆ : Tangent` because GroupLieAlgebra/TangentSpace unfolds to Model only at default. Explicit arguments elaborate at default | no |
| E8GeckCompactCartan | embedding (map_add' and map_smul' proof fields only; data `toFun` unchanged) | `simpa only [zero_add] using block_add 0 h 0 k` and `simpa only [smul_zero] using block_smul t 0 h` -> `using!` | Lean core simpa transparency (`↑(element 0 ..)` vs `block 0 ..`) | no |
| E8GeckCompactCartan | continuous_cartanExp | `(...).const_smul (-1)` -> `(...).fun_const_smul (-1)` | Mathlib `Continuous.const_smul` now concludes `Continuous (c • g)`, and `@[to_fun]` generates `fun_const_smul` for the lambda form (Mathlib/Topology/Algebra/ConstMulAction.lean:109-112) | no |
| E8GeckCompactCartan | cartanExp_derivative | final `simpa only [map_zero] using h` -> `using! h` | Lean core simpa transparency | no |
| E8GeckCompactCartan | exponential_rotation | `convert (ha.cos.smul_const x).add (ha.sin.smul_const y) using 1` -> `convert!` | Mathlib convert transparency. Plain convert left a function-equality goal `case e'_8` that 4.30 closed by defeq | no |
| E8GeckCompactCartan | rotation_skew | `simpa only [...] using h` -> `using! h` | Lean core simpa transparency (cartanAction unfolds only at default) | no |
| E8GeckCompactCartan | rotation_symmetric | `simpa only [...] using h` -> `using! h` | Lean core simpa transparency | no |
| E8GeckCompactCartan | orthogonal_plane_control | `norm_num [CartanMatrix.E₈]` -> `norm_num [CartanMatrix.E_eight_eq]` | `CartanMatrix.E₈` is now `@[deprecated] abbrev E₈ := E 8` over the if-formula family. The 4.30 Bourbaki literal is now the lemma `E_eight_eq` (Mathlib/LinearAlgebra/Matrix/Cartan/Basic.lean:57-107), which is the same substitution batch 1/2 made | no |
| E8GeckCompactTorus | period_of_identity | deleted the line `dsimp only at hi` | RC2 reports "`dsimp` made no progress": the hypothesis from `have hi := congrArg (fun v => ...) he` is already beta-reduced in RC2, so the line was a no-op that now errors. I did not trace this to a specific Lean source line | no |
| E8GeckCompactTorusCentralizer | splitEnd_fixes_cartan | `rw [forward_element]` -> `rw [forward_element (1 : ℂ) 0 (h : Algebra) skewAlgebra.zero_mem (cartan_dagger_fixed h.property)]` | After the unchanged `change`, the target holds `cartan_dagger_fixed h.property : dagger ↑h = ↑h` at a binder of type `↑h ∈ symmetricSpace`. It is therefore not type-correct at implicit transparency, and pattern `?hp` cannot be assigned (Lean/Meta/ExprDefEq.lean:57-61,662-675). Explicit arguments elaborate at default | no |
| E8GeckCompactTorusCentralizer | coefficient_root_mem | inner `simpa only [...] using hp` -> `using! hp` | Lean core simpa transparency (`⁅(h : Algebra), _⁆` vs LieSubalgebra action `⁅h, _⁆`) | no |

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Algebra.LieGroup.E8GeckCompactCartan PhysProof.Algebra.LieGroup.E8GeckCompactManifold PhysProof.Algebra.LieGroup.E8GeckCompactMaximalTorus PhysProof.Algebra.LieGroup.E8GeckCompactTangent PhysProof.Algebra.LieGroup.E8GeckCompactTorus PhysProof.Algebra.LieGroup.E8GeckCompactTorusCentralizer` exited 0 after 213.9 s: Build completed successfully (20419 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
- **Honesty detectors** (`detector-diff.json`, run with `--root` on exported trees of the base and the candidate; keys exclude line numbers):

| Detector | Base | Candidate | Added | Removed |
|---|---|---|---|---|
| conditional-form | 28 | 28 | 0 | 0 |
| unused-hyp | 479 | 479 | 0 | 0 |
| axiom-discharge | 56 | 56 | 0 | 0 |
| exfalso | 1 | 1 | 0 | 0 |

- **Statement preservation** (`preservation-receipt.json`, `tools/preserve-port.py`). The ported, Lake-built declarations are compared with (a) Codex's original source compiled on the same RC2 toolchain by the probe frontend `tools/ForceFrontend.lean.txt` (structural type hashes, and data-value hashes with proof subterms erased), (b) Codex's own Lean 4.30 build in Codex's task worktree (pretty-printed types), and (c) source text: declaration headers, `assert_pure_kernel`/`assert_no_sorry` lines byte-identical, `#print axioms` set, and no added sorry/admit/native_decide/axiom/opaque/implemented_by/maxHeartbeats tokens.

| Module | Decls (ported/RC2-orig/4.30) | Type hash changed | Data changed beyond proofs | pp type differs vs 4.30 | Headers identical | Guards identical | Preserved |
|---|---|---|---|---|---|---|---|
| E8GeckCompactCartan | 53/53/53 | 0 | 0 | 0 | yes | yes | yes |
| E8GeckCompactManifold | 53/53/53 | 0 | 0 | 1 | yes | yes | yes |
| E8GeckCompactMaximalTorus | 24/24/24 | 0 | 0 | 0 | yes | yes | yes |
| E8GeckCompactTangent | 33/33/32 | 0 | 0 | 0 | yes | yes | yes |
| E8GeckCompactTorus | 59/59/59 | 0 | 0 | 0 | yes | yes | yes |
| E8GeckCompactTorusCentralizer | 28/28/28 | 0 | 0 | 0 | yes | yes | yes |

`inclusion_hasMFDerivAt` prints differently from 4.30 only because RC2 Mathlib elides the model with corners through its `HasMFDerivAt%` notation; its structural type hash equals the RC2 compile of Codex's original. The data-bearing defs `embedding` and `tangentEquiv` changed only in proof fields (their proof-erased value hashes are identical). The verifier also notes upstream drift: unchanged statement text naming `CartanMatrix.E₈` now resolves to RC2's `@[deprecated] abbrev E₈ := E 8`, as in the earlier E8 RC2 batches.

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (e8-geck-compact-manifold/tangent/cartan/torus/maximal-torus/torus-centralizer-2026-10-26): None of the six new E8 leaves is reachable from the root module PhysProof.lean, and E8GeckCompactTorusCentralizer has no importer at all. lakefile.toml has defaultTargets = ["PhysProof"] and no globs, so the default build and root-level environment scans compile and census none of this chain.
- **minor** (e8-geck-compact-tangent-2026-10-26 (also e8-geck-compact-torus-centralizer-2026-10-26)): Some items the reports present as controls test nothing specific to E8. diagonal_bracket_control is `lie_self v` and holds in every Lie algebra, including an abelian or zero one. sign_control is derived from nonabelian_control by antisymmetry alone. In the centralizer file, the first conjunct of half_turn_control holds only because the half-turn is a torus element and the torus is abelian; it never uses centralizing_mem_torus.

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- **minor**: Two proof fields inside a data-bearing def changed: map_add' (line 44) and map_smul' (line 47) go from `simpa ... using` to `using!`. The data field toFun is unchanged. The porter disclosed both.
- **minor**: A proof field inside a data-bearing def changed: in map_lie', `rw [adjointOperator_lie, model_adjoint, model_adjoint, model_adjoint]` now passes explicit arguments, `model_adjoint (⁅v,w⁆ : Tangent)`, `model_adjoint v`, `model_adjoint w`. The data `__ := modelEquiv.toLinearEquiv` is unchanged. The porter disclosed this.
- **minor**: This is upstream drift, not a porter edit. Unchanged statement text that names `CartanMatrix.E₈` now resolves to RC2's `@[deprecated] abbrev E₈ := E 8` instead of the 4.30 literal def. The proof edit `norm_num [CartanMatrix.E₈]` -> `norm_num [CartanMatrix.E_eight_eq]` is proof-only. I checked that the meaning of the statements is preserved.

## For the integrator

- Wire the batch's new leaf modules into the root import list `PhysProof.lean` (integrator-owned) so that the default build and root-keyed census and environment scans see them. `E8GeckCompactTorusCentralizer` has no importer at all.
- None of this batch's new modules is imported by `PhysProof.lean`, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
