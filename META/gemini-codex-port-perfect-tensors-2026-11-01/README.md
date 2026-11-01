# Codex RC2 port, batch `perfect-tensors`

Evidence for registry task `claude-codex-port-perfect-tensors-2026-11-01`. It carries Codex's 5 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` |
| Codex heads merged | `65247ee19bc37b0862f29c9f5e9d21319902f321`, `361155af44fc170191b1bfa3388b14209fa85a79`, `886ef098338d2ee36dfbb707336f553a7e28cf78` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `a1a8d1da628071912b9ba9aeccffd85f18d8f22f` |
| Patched tree | `6cab9204a11ffa238a07f8c6073646aa2cbc6f75` (local candidate commit `0b2ce6eef8a4be28176253a566868800667fcb40`) |
| port.patch | sha256 `45d30823e3665107e83e83eb3b9825514f56c9140dc16b42f0345cc34176907a`, files: `PhysProof/Foundations/Pregeometry/ThreeQutritBulkEntropy.lean`, `PhysProof/Foundations/Pregeometry/ThreeQutritErasureCode.lean`, `PhysProof/Foundations/Pregeometry/TwoPerfectTensorContraction.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `four-qutrit-perfect-tensor-2026-10-27` | `1febc388aaad98ae5e5099ca52bc7dd030b1e9a1` | `codex/four-qutrit-perfect-tensor-2026-10-27` | `META/four-qutrit-perfect-tensor-2026-10-27`, `PhysProof/Foundations/Pregeometry/FourQutritPerfectTensor.lean` | submitted |
| `two-perfect-tensor-contraction-2026-10-27` | `65247ee19bc37b0862f29c9f5e9d21319902f321` | `codex/two-perfect-tensor-contraction-2026-10-27` | `META/two-perfect-tensor-contraction-2026-10-27`, `PhysProof/Foundations/Pregeometry/TwoPerfectTensorContraction.lean` | submitted |
| `three-qutrit-erasure-code-2026-10-27` | `6274849ca9d43f56f659777484fb5dd2095bf9a1` | `codex/three-qutrit-erasure-code-2026-10-27` | `META/three-qutrit-erasure-code-2026-10-27`, `PhysProof/Foundations/Pregeometry/ThreeQutritErasureCode.lean` | submitted |
| `three-qutrit-bulk-entropy-2026-10-27` | `361155af44fc170191b1bfa3388b14209fa85a79` | `codex/three-qutrit-bulk-entropy-2026-10-27` | `META/three-qutrit-bulk-entropy-2026-10-27`, `PhysProof/Foundations/Pregeometry/ThreeQutritBulkEntropy.lean` | submitted |
| `three-qutrit-operator-reconstruction-2026-10-27` | `886ef098338d2ee36dfbb707336f553a7e28cf78` | `codex/three-qutrit-operator-reconstruction-2026-10-27` | `META/three-qutrit-operator-reconstruction-2026-10-27`, `PhysProof/Foundations/Pregeometry/ThreeQutritOperatorReconstruction.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:10Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> 6e341a1436d059a9c86ec545f910422becbad5ae
git merge --no-ff 65247ee19bc37b0862f29c9f5e9d21319902f321 361155af44fc170191b1bfa3388b14209fa85a79 886ef098338d2ee36dfbb707336f553a7e28cf78
git apply --index META/claude-codex-port-2026-11-01/perfect-tensors/port.patch
git write-tree   # expect 6cab9204a11ffa238a07f8c6073646aa2cbc6f75 when based on 6e341a1436d059a9c86ec545f910422becbad5ae
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| TwoPerfectTensorContraction | network (Prop-valued `symm` proof field of the SimpleGraph def) | `symm := by intro u v h; exact h.symm` -> `symm := ⟨by intro u v h; exact h.symm⟩`. Header, the `Adj` data and `loopless` are byte-identical. Only the proof of the Prop field is wrapped in the class's anonymous constructor, so by proof irrelevance the def's value is unchanged. This is a proof inside a data def's body, so I am reporting it explicitly. | Mathlib RC2 changed the SimpleGraph field to `symm : Std.Symm Adj := by aesop_graph` (.lake/packages/mathlib/Mathlib/Combinatorics/SimpleGraph/Basic.lean:96). In the 4.30 Mathlib (.lake/packages.v430-2026-10-31/mathlib/Mathlib/Combinatorics/SimpleGraph/Basic.lean:95) it was `symm : Symmetric Adj`, a function type. `Std.Symm` is a class with field `symm : ∀ a b, r a b → r b a` (Lean src Init/Core.lean:2454), so `intro` found no binder ('introN failed'). | no |
| ThreeQutritErasureCode | decoder_logical | `fin_cases k <;> dsimp [split, decoder] <;> ring` -> `fin_cases k <;> simp [split, decoder] <;> ring` | On RC2, after fin_cases the dsimp call reduces the `![..] k` vectors but leaves the `(Equiv.ofBijective f hf) x` applications unreduced, so ring got unsolved goals. Even `dsimp only [split, decoder, Equiv.ofBijective_apply]` does not rewrite them, while `simp` does. I measured this in a scratch test. The lemma is unchanged: `@[simps (attr := grind =) apply]` at Mathlib/Logic/Equiv/Defs.lean:818 on RC2, and at :814 in 4.30. The Lean-core change behind the dsimp difference is not pinned down. | no |
| ThreeQutritBulkEntropy | entropy_pair | `simpa only [...] using h` -> `simpa only [...] using! h` (simp set unchanged) | Lean RC2 `simpa ... using h` closes at reducible transparency, and `using!` restores the default-transparency close (Lean src Init/Tactics.lean:816-831). The leftover mismatch was `Real.log ↑3` (Nat.cast of the card) against `Real.log 3` (OfNat literal), which differ only by instance unfolding. | no |

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Foundations.Pregeometry.FourQutritPerfectTensor PhysProof.Foundations.Pregeometry.ThreeQutritBulkEntropy PhysProof.Foundations.Pregeometry.ThreeQutritErasureCode PhysProof.Foundations.Pregeometry.ThreeQutritOperatorReconstruction PhysProof.Foundations.Pregeometry.TwoPerfectTensorContraction` exited 0 after 6.4 s: Build completed successfully (20417 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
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
| FourQutritPerfectTensor | 39/39/39 | 0 | 0 | 0 | yes | yes | yes |
| ThreeQutritBulkEntropy | 65/65/65 | 0 | 0 | 0 | yes | yes | yes |
| ThreeQutritErasureCode | 38/36/36 | 0 | 0 | 0 | yes | yes | yes |
| ThreeQutritOperatorReconstruction | 40/40/40 | 0 | 0 | 0 | yes | yes | yes |
| TwoPerfectTensorContraction | 52/52/52 | 0 | 0 | 0 | yes | yes | yes |

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (two-perfect-tensor-contraction-2026-10-27): The entropy/min-cut 'identity' links graph regions to state reductions only by naming, with no formal map from vertices to tensor legs. The theorem is a conjunction of two separately computed numbers.
- **minor** (two-perfect-tensor-contraction-2026-10-27): The docstring 'Graph geometry and bond dimension alone cannot supply an entropy equality' overstates a weak control. A related trivial conjunct appears in FourQutritPerfectTensor.product_entropy_control.

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- **minor**: This edit is inside a def body: it changes the structure-instance field `symm` of the data def `network : SimpleGraph (Fin 8)`. The field is Prop-valued, the porter reported it, and it changes no data.
- **minor**: The new proof `fin_cases k <;> simp [split, decoder] <;> ring` adds two linter warnings. They are cosmetic; the porter predicted them.

## For the integrator

- Wire the batch's new leaf modules into the root import list `PhysProof.lean` (integrator-owned) so that the default build and root-keyed census and environment scans see them.
- None of this batch's new modules is imported by `PhysProof.lean`, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
