# Codex RC2 port, batch `free-scalar-covariance`

Evidence for registry task `claude-codex-port-free-scalar-covariance-2026-11-01`. It carries Codex's 5 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` plus batch(es) `free-scalar-locality`, `free-scalar-smearing` integrated first |
| Codex heads merged | `511728dc593258b3c258528ecc7c7493ab350df4` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `57c9096f4000e62a929e254fb3dfd37ca49aecdd` |
| Patched tree | `759fc2b85b323a8031227ec2d2b6d696e98aa4c7` (local candidate commit `060bacbf0639673ef13a0072190e7079f2b2eb32`) |
| port.patch | sha256 `48d3a7cd025ac7d92269b65242534ecf98aa16855d6e2d465d8e9a4693a3b687`, files: `PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeCovarianceReduction.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeGeometry.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarGaussianTimeLocalization.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarKleinGordonRegularization.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarLocalRealKleinGordon.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarSeparatedCovarianceNonzero.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `free-scalar-separated-covariance-nonzero-2026-10-27` | `905678ceb06765283c3905d650cee1d524c24b5c` | `codex/free-scalar-separated-covariance-nonzero-2026-10-27` | `META/free-scalar-separated-covariance-nonzero-2026-10-27`, `PhysProof/Physics/QFT/FreeField/FreeScalarSeparatedCovarianceNonzero.lean` | submitted |
| `free-scalar-finite-tube-covariance-reduction-2026-10-27` | `d94ef86eca0565f7b3fbabf2a032e09e4c9b3b2d` | `codex/free-scalar-finite-tube-covariance-reduction-2026-10-27` | `META/free-scalar-finite-tube-covariance-reduction-2026-10-27`, `PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeCovarianceReduction.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeGeometry.lean` | submitted |
| `free-scalar-local-real-klein-gordon-2026-10-27` | `2132e69709b4f78715a55224b62e5290e3800f7f` | `codex/free-scalar-local-real-klein-gordon-2026-10-27` | `META/free-scalar-local-real-klein-gordon-2026-10-27`, `PhysProof/Physics/QFT/FreeField/FreeScalarLocalRealKleinGordon.lean` | submitted |
| `free-scalar-klein-gordon-regularization-2026-10-27` | `7269247a1630a342ce28c62d43066f39283b11d9` | `codex/free-scalar-klein-gordon-regularization-2026-10-27` | `META/free-scalar-klein-gordon-regularization-2026-10-27`, `PhysProof/Physics/QFT/FreeField/FreeScalarKleinGordonRegularization.lean` | submitted |
| `free-scalar-gaussian-time-localization-2026-10-27` | `511728dc593258b3c258528ecc7c7493ab350df4` | `codex/free-scalar-gaussian-time-localization-2026-10-27` | `META/free-scalar-gaussian-time-localization-2026-10-27`, `PhysProof/Analysis/Measure/GaussianTimeLocalization.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarGaussianTimeLocalization.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:12Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> <main with free-scalar-locality, free-scalar-smearing integrated>
git merge --no-ff 511728dc593258b3c258528ecc7c7493ab350df4
git apply --index META/claude-codex-port-2026-11-01/free-scalar-covariance/port.patch
git write-tree   # expect 759fc2b85b323a8031227ec2d2b6d696e98aa4c7 on the candidate base recorded in candidate.json
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| FreeScalarSeparatedCovarianceNonzero | convex_futureTube | `simpa [hb1] using hw` -> `simpa [hb1] using! hw` (hw : w ∈ futureTube must close goal 0 < margin w by unfolding futureTube) | Lean RC2 simpa closes at reducible transparency; `using!` restores the default-transparency close (lean4 v4.36.0-rc2 src/lean/Lean/Elab/Tactic/Simpa.lean:54,121) | no |
| FreeScalarFiniteTubeGeometry | rate_tendsto_zero | `simpa only [neg_mul] using ht` -> `using! ht` (Neg.neg ∘ f vs fun n => -(f n) needs default-transparency close) | RC2 simpa reducible close (Lean/Elab/Tactic/Simpa.lean:54,121) | no |
| FreeScalarFiniteTubeCovarianceReduction | covariance_error_le | In `have he`: removed `inner_sub_right` from the simp set, added local `have hsub (x y z : ScalarFockSpace m hm) : inner ℂ x (y - z) = inner ℂ x y - inner ℂ x z := inner_sub_right x y z`, then `rw [hsub, hsub (vacuum (OneParticleSpace m hm))]` before the existing `ring`. In `have hright`: `simpa only [hΩ, one_mul] using norm_inner_le_norm Ω E` -> `using!`. | RC2 checks implicit/instance-implicit args and mvar-assignment types only at the new `.implicit` transparency (Lean/Meta/ExprDefEq.lean:323 withImplicitConfig, used at :395/:461/:471/:609), where 4.30-rc1 used at least `.default` (withInferTypeConfig, 4.30 Lean/Meta/InferType.lean:201-207 via ExprDefEq.lean:390/398). So `?x : ScalarFockSpace m hm := vacuum .. : BoseFockSpace (OneParticleSpace m hm)` fails (ScalarFockSpace is a plain def, ScalarField.lean:936), and `inner ℂ` here elaborates through `CStarModule.toInner` (Mathlib Analysis/CStarAlgebra/Module/Constructions.lean:353 instCStarModuleComplex), which no longer unifies with `InnerProductSpace.toInner` under `.implicit`. The term-mode `inner_sub_right x y z` is checked at default transparency. hright: RC2 simpa reducible close (Simpa.lean:121). | no |
| FreeScalarFiniteTubeCovarianceReduction | zero_approximation_control | Second bullet: inserted `rw [sub_self]` and `change ‖(0 : ScalarFockSpace m hm)‖ < ε` before the existing `simpa using hε`. | `ContinuousLinearMap.zero_apply` no longer fires on `(0 : Op m hm) (vacuum ..)`: assigning ?x : ScalarFockSpace m hm := vacuum .. : BoseFockSpace .. is type-checked at `.implicit` and ScalarFockSpace is a plain def (Lean/Meta/ExprDefEq.lean:609, ScalarField.lean:936); `change` checks at default transparency. | no |
| FreeScalarFiniteTubeCovarianceReduction | actual_pair_incompatibility_control | `simpa only [vacuumCovariance_eq_public, FreeScalarSubregionClustering.localCovariance] using hne` -> `using! hne` (goal `vacuumCovariance (star ↑C) ↑D ≠ 0` is closed from the localCovariance form by unfolding) | RC2 simpa reducible close (Lean/Elab/Tactic/Simpa.lean:54,121) | no |
| FreeScalarLocalRealKleinGordon | realFunctional_kleinGordon | Added `have h0 : inner ℂ v (0 : OneParticleSpace m hm) = 0 := inner_zero_right v` and used `h0` in place of `inner_zero_right` in the simp only set. | `inner ℂ v 0` elaborates via CStarModule.toInner (Mathlib Analysis/CStarAlgebra/Module/Constructions.lean:353). Matching it to `inner_zero_right`'s InnerProductSpace.toInner means unfolding `instInnerProductSpaceComplexOneParticleSpace` to L2's instance and then `OneParticleSpace m hm =?= ↥(Lp ℂ 2 ..)`, a plain def (ScalarField.lean:835). RC2 does this check only at `.implicit` transparency (Lean/Meta/ExprDefEq.lean:323,395), so simp and rw both fail. The isDefEq trace shows this failure. The term-mode proof checks at default transparency. | no |
| FreeScalarLocalRealKleinGordon | real_complex_control | `rw [inner_smul_right]` -> `rw [show inner ℂ (modeVector m hm) (Complex.I • modeVector m hm) = Complex.I * inner ℂ (modeVector m hm) (modeVector m hm) from inner_smul_right _ _ _]`; the following exact is unchanged | Same as above: CStarModule.toInner instance path vs InnerProductSpace.toInner under RC2 `.implicit` instance-argument transparency on the plain def OneParticleSpace (Lean/Meta/ExprDefEq.lean:323; Mathlib Constructions.lean:353) | no |
| FreeScalarKleinGordonRegularization | coefficientFourier_apply | simp only lemma `ContinuousLinearMap.toLinearMap₁₂_apply` -> `ContinuousLinearMap.toLinearMap₁₂_apply_apply_apply` | In RC2 Mathlib, toLinearMap₁₂ is a bundled linear map with `@[simps -isSimp apply]` (Mathlib/Topology/Algebra/Module/Spaces/ContinuousLinearMap.lean:305-312). So `toLinearMap₁₂_apply` now unfolds to `coeLMₛₗ ∘ₗ ↑L`, and the old `L.toLinearMap₁₂ v w = L v w` lemma (4.30 Mathlib same file :286) is now `toLinearMap₁₂_apply_apply_apply` (:311). | no |
| FreeScalarKleinGordonRegularization | regularizedCoefficient_kleinGordon | In `have he`: simp lemma `poincareActTestFn_apply` instantiated explicitly as `poincareActTestFn_apply (spacetime (t, x), (1 : SL2C))` (one line split for length) | Assigning ?g : PoincareCover := (spacetime (t,x), 1) : MinkowskiSpace × SL2C is type-checked at RC2 `.implicit` transparency. PoincareCover is a plain def (PhysProof/Physics/QFT/Axioms/PoincareGroup.lean:834), so `PoincareCover =?= MinkowskiSpace × SL2C` fails (isDefEq trace; Lean/Meta/ExprDefEq.lean:609). Explicit instantiation elaborates at default transparency. | no |
| FreeScalarGaussianTimeLocalization | dampedVector_zero_width | `simpa only [damping_zero, Complex.ofReal_one, one_mul] using hp` -> `using! hp` (representative vs ↑↑ coercion) | RC2 simpa reducible close (Lean/Elab/Tactic/Simpa.lean:54,121) | no |
| FreeScalarGaussianTimeLocalization | damped_difference_norm_sq | `simpa using norm_toLp_sq (Lp.memLp (dampedVector m hm ε v - v))` -> `simpa using! ...` | RC2 simpa reducible close (Lean/Elab/Tactic/Simpa.lean:54,121); representative vs ↑↑ coercion | no |
| FreeScalarGaussianTimeLocalization | regularizedCoefficient_sub | Added local `have hsub (x y u : OneParticleSpace m hm) : inner ℂ (x - y) u = inner ℂ x u - inner ℂ y u := inner_sub_left x y u` and used `hsub` in place of `inner_sub_left` in the simp only set | CStarModule.toInner instance path vs InnerProductSpace.toInner under RC2 `.implicit` instance-argument transparency on the plain def OneParticleSpace (Lean/Meta/ExprDefEq.lean:323; Mathlib Constructions.lean:353) | no |
| FreeScalarGaussianTimeLocalization | positive_mode_survives | In `have hnorm`: `simpa using norm_toLp_sq (Lp.memLp v)` -> `simpa using! norm_toLp_sq (Lp.memLp v)` | RC2 simpa reducible close (Lean/Elab/Tactic/Simpa.lean:54,121); representative vs ↑↑ coercion | no |

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Analysis.Measure.GaussianTimeLocalization PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeGeometry PhysProof.Physics.QFT.FreeField.FreeScalarGaussianTimeLocalization PhysProof.Physics.QFT.FreeField.FreeScalarKleinGordonRegularization PhysProof.Physics.QFT.FreeField.FreeScalarLocalRealKleinGordon PhysProof.Physics.QFT.FreeField.FreeScalarSeparatedCovarianceNonzero` exited 0 after 4.5 s: Build completed successfully (20445 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
- **Honesty detectors** (`detector-diff.json`, run with `--root` on exported trees of the base and the candidate; keys exclude line numbers):

| Detector | Base | Candidate | Added | Removed |
|---|---|---|---|---|
| conditional-form | 28 | 28 | 0 | 0 |
| unused-hyp | 487 | 500 | 13 | 0 |
| axiom-discharge | 56 | 56 | 0 | 0 |
| exfalso | 1 | 1 | 0 | 0 |
  - added `unused-hyp`: `kernel_gap_bound` (PhysProof/Analysis/Measure/GaussianTimeLocalization.lean:72, low)
  - added `unused-hyp`: `no_bounded_estimate_of_tube_approximation` (PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeCovarianceReduction.lean:64, low)
  - added `unused-hyp`: `center_mem_tube` (PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeGeometry.lean:57, low)
  - added `unused-hyp`: `center_not_mem_tube` (PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeGeometry.lean:148, low)
  - added `unused-hyp`: `diamond_margin` (PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeGeometry.lean:108, low)
  - added `unused-hyp`: `endpoints_mem` (PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeGeometry.lean:71, low)
  - added `unused-hyp`: `tube_bounded` (PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeGeometry.lean:35, low)
  - added `unused-hyp`: `tube_separation` (PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeGeometry.lean:78, low)
  - added `unused-hyp`: `gaussian_cylinder_leakage_scaled` (PhysProof/Physics/QFT/FreeField/FreeScalarGaussianTimeLocalization.lean:340, low)
  - added `unused-hyp`: `gaussian_cylinder_leakage` (PhysProof/Physics/QFT/FreeField/FreeScalarGaussianTimeLocalization.lean:317, low)
  - added `unused-hyp`: `closed_box_margin` (PhysProof/Physics/QFT/FreeField/FreeScalarKleinGordonRegularization.lean:443, low)
  - added `unused-hyp`: `erodedCylinder_nonempty` (PhysProof/Physics/QFT/FreeField/FreeScalarKleinGordonRegularization.lean:496, low)
  - added `unused-hyp`: `target_tsupport_margin` (PhysProof/Physics/QFT/FreeField/FreeScalarKleinGordonRegularization.lean:474, low)

  All 13 added finding(s) are in files this batch adds, and every one is already reported by the same detectors on Codex's unported source (`5bbe7080f` against main): they belong to Codex's submitted content, and the port adds none. They are low-confidence unused-hypothesis hits unless marked high.

- **Statement preservation** (`preservation-receipt.json`, `tools/preserve-port.py`). The ported, Lake-built declarations are compared with (a) Codex's original source compiled on the same RC2 toolchain by the probe frontend `tools/ForceFrontend.lean.txt` (structural type hashes, and data-value hashes with proof subterms erased), (b) Codex's own Lean 4.30 build in Codex's task worktree (pretty-printed types), and (c) source text: declaration headers, `assert_pure_kernel`/`assert_no_sorry` lines byte-identical, `#print axioms` set, and no added sorry/admit/native_decide/axiom/opaque/implemented_by/maxHeartbeats tokens.

| Module | Decls (ported/RC2-orig/4.30) | Type hash changed | Data changed beyond proofs | pp type differs vs 4.30 | Headers identical | Guards identical | Preserved |
|---|---|---|---|---|---|---|---|
| GaussianTimeLocalization | 28/28/28 | 0 | 0 | 0 | yes | yes | yes |
| FreeScalarFiniteTubeCovarianceReduction | 6/6/6 | 0 | 0 | 0 | yes | yes | yes |
| FreeScalarFiniteTubeGeometry | 27/27/27 | 0 | 0 | 0 | yes | yes | yes |
| FreeScalarGaussianTimeLocalization | 38/38/38 | 0 | 0 | 0 | yes | yes | yes |
| FreeScalarKleinGordonRegularization | 46/46/46 | 0 | 0 | 0 | yes | yes | yes |
| FreeScalarLocalRealKleinGordon | 25/25/25 | 0 | 0 | 0 | yes | yes | yes |
| FreeScalarSeparatedCovarianceNonzero | 21/21/21 | 0 | 0 | 0 | yes | yes | yes |

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (free-scalar-klein-gordon-regularization-2026-10-27; free-scalar-gaussian-time-localization-2026-10-27): The only witness for the tube-annihilation premise hvan is the degenerate v = 0, where the conclusions are trivially true. The positive-mode controls use modeVector, which is never shown to satisfy hvan, so neither file shows that the cylinder-vanishing and Gaussian-leakage theorems apply to any nonzero vector.

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- **minor**: The `using hne` -> `using! hne` edit makes the line 101 characters long, which adds a new linter.style.longLine warning. The line is inside the proof body and the change is cosmetic.

## For the integrator

- `no_bounded_estimate_of_tube_approximation` (FreeScalarFiniteTubeCovarianceReduction.lean:61) is Codex's Lean proof that tube approximation rules out the bounded covariance estimate; see the scientific flag in batch `free-scalar-smearing` and `masgap-verify.json`.
- Depends on batches `free-scalar-locality` and `free-scalar-smearing`.
- Wire the batch's new leaf modules into the root import list `PhysProof.lean` (integrator-owned) so that the default build and root-keyed census and environment scans see them.
- None of this batch's new modules is imported by `PhysProof.lean`, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
