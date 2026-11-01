# Codex RC2 port, batch `quantum-darwinism`

Evidence for registry task `claude-codex-port-quantum-darwinism-2026-11-01`. It carries Codex's 3 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` |
| Codex heads merged | `eee01ecf1e79fa211f039cb9c70f5bb63882c2e3` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `447051510fa1763100d6582a201e6c3bb17dd440` |
| Patched tree | `aa75a2f009f517ace11526778af63557cdc34677` (local candidate commit `e5e7b18f5a132a1537f52c56e7bf0731787ba535`) |
| port.patch | sha256 `fab71d44b96b9363ac944a53cb4d2c8abb6a7da7e4d0d641f1dcf4736eccec68`, files: `PhysProof/Foundations/QuantumDarwinism/FiniteQuantumPOVMOrthogonalization.lean`, `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastGeneralStateApproximation.lean`, `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIsometricApproximation.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `finite-quantum-povm-orthogonalization-2026-10-26` | `47fc46550e38221e079a0cdcd2f56615daa62bbd` | `codex/finite-quantum-povm-orthogonalization-2026-10-26` | `META/finite-quantum-povm-orthogonalization-2026-10-26`, `PhysProof/Foundations/QuantumDarwinism/FiniteQuantumPOVMOrthogonalization.lean` | submitted |
| `spectrum-broadcast-isometric-approximation-2026-10-26` | `6fd2375ac4f9e8c05b97650605f4c7071dd350e7` | `codex/spectrum-broadcast-isometric-approximation-2026-10-26` | `META/spectrum-broadcast-isometric-approximation-2026-10-26`, `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIsometricApproximation.lean` | submitted |
| `spectrum-broadcast-general-state-approximation-2026-10-26` | `eee01ecf1e79fa211f039cb9c70f5bb63882c2e3` | `codex/spectrum-broadcast-general-state-approximation-2026-10-26` | `META/spectrum-broadcast-general-state-approximation-2026-10-26`, `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastGeneralStateApproximation.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:10Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> 6e341a1436d059a9c86ec545f910422becbad5ae
git merge --no-ff eee01ecf1e79fa211f039cb9c70f5bb63882c2e3
git apply --index META/claude-codex-port-2026-11-01/quantum-darwinism/port.patch
git write-tree   # expect aa75a2f009f517ace11526778af63557cdc34677 when based on 6e341a1436d059a9c86ec545f910422becbad5ae
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| FiniteQuantumPOVMOrthogonalization | traceDistance_projected_le | Deleted the line `dsimp only at h` after `have h := congrArg (fun M : Matrix d d ℂ => M.trace.re) hbranch`. The rest of the proof is unchanged. | RC2 reports '`dsimp` made no progress'. On RC2 the `have h := congrArg (fun ..) hbranch` hypothesis is already beta-reduced, so the beta-only dsimp is a no-op, and a no-op is an error. | no |
| SpectrumBroadcastIsometricApproximation | noisyTriple_distance_tendsto | Final `simpa only [...] using h` -> `simpa only [...] using! h` (simp set unchanged) | The RC2 reducible-transparency simpa close (Init/Tactics.lean:816-831). The hypothesis has `TrDistance ρ σ`, while the squeeze_zero goal has its unfolding `1 / 2 * (ρ.m - σ.m).traceNorm`. | no |
| SpectrumBroadcastGeneralStateApproximation | inactive_canonical_conditionals | Second fin_cases branch: simp set entry `ProbDistribution.constant` (def unfolding) -> `ProbDistribution.constant_eq` (its equation lemma, .lake/packages/quantumInfo/ClassicalInfo/Distribution.lean:88). The rest of the simpa is unchanged. | On RC2, simp unfolds `ProbDistribution.constant` inside `cqState` into `⟨fun y ↦ if 0 = y then 1 else 0, ⋯⟩`, and `pointerPrior_cq` then no longer fires. This leaves `dite (¬ pointerPrior (cqState ⟨..⟩ _) 1 = 0)` and a simpa type mismatch. I checked that `simp only [pointerConditional, pointerPrior_cq]` fires when the constant is not unfolded. The likely root cause (not proved) is the RC2 Lean-core change that checks assignment types at implicit transparency (Lean/Meta/ExprDefEq.lean:57-61, 666-667, cited in META/claude-e8-rc2-batch1-2026-10-30/README.md): the anonymous-constructor term's type is the unfolded subtype, not `ProbDistribution (Fin 2)`. | no |

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Foundations.QuantumDarwinism.FiniteQuantumPOVMOrthogonalization PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastGeneralStateApproximation PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastIsometricApproximation` exited 0 after 5.9 s: Build completed successfully (20413 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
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
| FiniteQuantumPOVMOrthogonalization | 33/33/33 | 0 | 0 | 0 | yes | yes | yes |
| SpectrumBroadcastGeneralStateApproximation | 33/33/33 | 0 | 0 | 0 | yes | yes | yes |
| SpectrumBroadcastIsometricApproximation | 63/63/63 | 0 | 0 | 0 | yes | yes | yes |

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (spectrum-broadcast-general-state-approximation-2026-10-26): Most full-state controls never instantiate the new headline distance bounds. They pass user-supplied (p,τ) to decodedJointEmbedding and reduce, through decodedJointEmbedding_cq, to the predecessor's cq theorem (decoded_approximation). The bridge lemmas to the canonical (pointerPrior ρ, pointerConditional ρ) are proved but never used.

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- none

## For the integrator

- Wire the batch's new leaf modules into the root import list `PhysProof.lean` (integrator-owned) so that the default build and root-keyed census and environment scans see them.
- None of this batch's new modules is imported by `PhysProof.lean`, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
