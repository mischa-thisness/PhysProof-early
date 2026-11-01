# Codex RC2 port, batch `spin10`

Evidence for registry task `claude-codex-port-spin10-2026-11-01`. It carries Codex's 3 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` |
| Codex heads merged | `3d50ac9d3775232f1b007392e5f7e2a0bb1a9529` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `e61f789a14429c9927bd74f25e2d343fed076ab1` |
| Patched tree | `83cc78e913f2ae885ac9887e2edb8a71f5440f2b` (local candidate commit `cc0743f7c462d54c05d339701d563a75a58cee8e`) |
| port.patch | sha256 `9ed25165375a04be3060324deeffbafc5d9c6848bdb7ab5ec15e828a813e6af8`, files: `PhysProof/Algebra/LieGroup/EuclideanSpin10BivectorTrace.lean`, `PhysProof/Algebra/LieGroup/EuclideanSpin10LieAction.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `euclidean-spin10-bivector-trace-2026-10-26` | `bd28ac96e03c79daf4a31f8c5b4850435474d715` | `codex/euclidean-spin10-bivector-trace-2026-10-26` | `META/euclidean-spin10-bivector-trace-2026-10-26`, `PhysProof/Algebra/LieGroup/EuclideanSpin10BivectorTrace.lean` | submitted |
| `euclidean-spin10-irreducible-2026-10-26` | `737fad631309eb663ba3c1f320db8711c89b381e` | `codex/euclidean-spin10-irreducible-2026-10-26` | `META/euclidean-spin10-irreducible-2026-10-26`, `PhysProof/Algebra/LieGroup/EuclideanSpin10SpinorIrreducible.lean` | submitted |
| `euclidean-spin10-lie-action-2026-10-26` | `3d50ac9d3775232f1b007392e5f7e2a0bb1a9529` | `codex/euclidean-spin10-lie-action-2026-10-26` | `META/euclidean-spin10-lie-action-2026-10-26`, `PhysProof/Algebra/LieGroup/EuclideanSpin10LieAction.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:07Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> 6e341a1436d059a9c86ec545f910422becbad5ae
git merge --no-ff 3d50ac9d3775232f1b007392e5f7e2a0bb1a9529
git apply --index META/claude-codex-port-2026-11-01/spin10/port.patch
git write-tree   # expect 83cc78e913f2ae885ac9887e2edb8a71f5440f2b when based on 6e341a1436d059a9c86ec545f910422becbad5ae
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| EuclideanSpin10BivectorTrace | chiralTrace_split | `simpa only [Bool.not_eq_false] using h` -> `using! h` | Lean core simpa transparency (chiralTrace / Matrix.trace unfold only at default) | no |
| EuclideanSpin10BivectorTrace | diracMatrix_pairSpin | local `have he`: `simpa only [Pi.basisFun_apply] using vector_basis u` -> `using!` | Lean core simpa transparency (`Pi.single u 1` vs `EuclideanSpin.axis u`) | no |
| EuclideanSpin10BivectorTrace | diracMatrix_rotationSpin | local `have he`: `using` -> `using!` | Lean core simpa transparency (same as diracMatrix_pairSpin) | no |
| EuclideanSpin10LieAction | module (new top-level line after `open scoped Matrix`) | added `attribute [local instance 100] LieRing.ofAssociativeRing` with a 4-line `-- RC2:` comment. No existing line changed | RC2 makes `LieRing.ofAssociativeRing` an `@[instance_reducible] def` instead of a global priority-100 instance (Mathlib/Algebra/Lie/OfAssociative.lean:44-52,63). Without it the headers of `diracLieHom` and `chiralLieHom` (`→ₗ⁅ℝ⁆ Module.End ℂ ...`) fail to synthesize `LieRing`, and `neg_lie` cannot match the bracket. The same fix is already on main in E8GeckCompactAutomorphism/Derivation/Dual/Construction (batch 2/3 precedent). A pp.explicit probe shows `end_bracket` now elaborates its bracket through `LieRingModule.toBracket … LieRing.ofAssociativeRing`, the 4.30 global-instance route, not `Ring.instBracket` | no |
| EuclideanSpin10LieAction | gamma_pair_bracket | `simpa only [if_pos rfl,if_neg hik,sub_zero] using gamma_pair_bracket_right i k hik` -> `using!` | Lean core simpa transparency. RC2 simp leaves `if True then 2 • gamma i else 0`, which reduces to `2 • gamma i` only at default | no |
| EuclideanSpin10LieAction | dirac_pairSpin | `simpa only [map_mul] using diracMatrix_pairSpin i j` -> `using!` | Lean core simpa transparency (diracMatrix vs matrixOf ∘ diracRep, bivector vs product) | no |

One top-level line is added to `EuclideanSpin10LieAction.lean`: `attribute [local instance 100] LieRing.ofAssociativeRing`, with a comment. RC2 Mathlib turned `LieRing.ofAssociativeRing` from `instance (priority := 100)` into a `def` (Mathlib/Algebra/Lie/OfAssociative.lean:47) and uses this same local-instance line itself (:63, :174). Main already carries it in six PhysProof files (E8GeckContravariantForm, E8GeckCompactDual, E8GeckConstruction, E8GeckCompactDerivation, PositiveAdjointMatrixLieAlgebra, E8GeckCompactAutomorphism). It is `local`, so it does not leak to importers. Without it RC2 cannot elaborate the headers of `diracLieHom` and `chiralLieHom`.

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Algebra.LieGroup.EuclideanSpin10BivectorTrace PhysProof.Algebra.LieGroup.EuclideanSpin10LieAction PhysProof.Algebra.LieGroup.EuclideanSpin10SpinorIrreducible` exited 0 after 9.3 s: Build completed successfully (20413 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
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
| EuclideanSpin10BivectorTrace | 75/75/75 | 0 | 0 | 0 | yes | yes | yes |
| EuclideanSpin10LieAction | 39/38/39 | 24 | 5 | 0 | yes | yes | yes, after manual review (`manual-review.json`) |
| EuclideanSpin10SpinorIrreducible | 20/20/20 | 0 | 0 | 0 | yes | yes | yes |

Mechanical check: EuclideanSpin10LieAction is marked for manual review because its structural type and data hashes differ from the RC2 compile of Codex's original. That compile is broken in exactly the way the added line repairs: the original fails instance resolution, so `diracLieHom`, `chiralLieHom` and `chiralLieHom_coe` have sorry types and `diracLieHom_injective` is missing. Against Codex's own Lean 4.30 build, all 39 declarations are present with identical pretty-printed types (`pp_types_identical_to_v430: true`), headers, guards and `#print axioms` lines are byte-identical, and no sorry, axiom or native_decide token is added. Verdict after review: statements preserved; see `manual-review.json`.

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- none

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- **minor**: The port adds one top-level command that is not inside a proof: `attribute [local instance 100] LieRing.ofAssociativeRing`, with a 4-line `-- RC2:` comment. It changes how instances resolve in statements of this file (the headers of diracLieHom and chiralLieHom, and the bracket in end_bracket and chiral_end_bracket), so the porter's 'proof-only' claim is not literally true. The porter disclosed this line, and every check I ran says it restores the 4.30 meaning rather than changing it.

## For the integrator

- The three Spin10 leaves are reachable from the root only through `AnomalyCancellation`, which imports `EuclideanSpin10LieAction` only in batch `spin10-anomaly-refinement`. Land that batch, or wire the leaves into `PhysProof.lean`, so the default build compiles them.
- None of this batch's new modules is imported by `PhysProof.lean`, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
