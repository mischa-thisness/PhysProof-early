# Codex RC2 port, batch `singletons`

Evidence for registry task `claude-codex-port-singletons-2026-11-01`. It carries Codex's 2 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` |
| Codex heads merged | `bf6c021dd14de71fdeee775505fb11263f5a3c7c`, `f1746134dca2283ec8248ad49f6fa678ac219d52` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `c2e70939332bcefae9c453a50da1454d4af6b9b8` |
| Patched tree | `0f2174ebf3e1b706914e9f4bdbea5d339a66ed26` (local candidate commit `8af1866445147226b07e8e92eb5f43f9741cdb0b`) |
| port.patch | sha256 `b160042511ca1537b2046d950447de6214abffe6b355bf07646dc884f00cedb4`, files: `PhysProof/Physics/QFT/Constructive/WilsonGaugeAveraging.lean`, `PhysProof/Physics/Quantum/PageWoottersFiniteHamiltonian.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `page-wootters-finite-hamiltonian-2026-10-26` | `bf6c021dd14de71fdeee775505fb11263f5a3c7c` | `codex/page-wootters-finite-hamiltonian-2026-10-26` | `META/page-wootters-finite-hamiltonian-2026-10-26`, `PhysProof/Physics/Quantum/PageWoottersFiniteHamiltonian.lean` | submitted |
| `wilson-gauge-averaging-2026-10-26` | `f1746134dca2283ec8248ad49f6fa678ac219d52` | `codex/wilson-gauge-averaging-2026-10-26` | `META/wilson-gauge-averaging-2026-10-26`, `PhysProof/Physics/QFT/Constructive/WilsonGaugeAveraging.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:11Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> 6e341a1436d059a9c86ec545f910422becbad5ae
git merge --no-ff bf6c021dd14de71fdeee775505fb11263f5a3c7c f1746134dca2283ec8248ad49f6fa678ac219d52
git apply --index META/claude-codex-port-2026-11-01/singletons/port.patch
git write-tree   # expect 0f2174ebf3e1b706914e9f4bdbea5d339a66ed26 when based on 6e341a1436d059a9c86ec545f910422becbad5ae
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| PageWoottersFiniteHamiltonian | evolution_unitary | Inside `hskew`: deleted the trailing `ext i j` / `simp`, because the existing `simp only [...]` now closes the goal. Replaced the final `exact Unitary.mem_iff.mp (NormedSpace.exp_mem_unitary_of_mem_skewAdjoint hskew)` with a direct computation: `have hX := skewAdjoint.mem_iff.mp hskew`, `have hc : Commute X X := Commute.refl _`, `unfold evolution`, then `rw [← Matrix.exp_conjTranspose, hX, ← Matrix.exp_add_of_commute _ _ hc.neg_left, ← Matrix.exp_add_of_commute _ _ hc.neg_right, neg_add_cancel, add_neg_cancel, NormedSpace.exp_zero]` and `exact ⟨rfl, rfl⟩`. | (1) 'No goals to be solved' at `ext i j`: RC2 simp closes the skew-adjointness goal with the existing lemma set. (2) 'failed to synthesize ContinuousStar (Matrix C C ℂ)'. The file has `open scoped Matrix.Norms.Operator`, so `NormedSpace.exp_mem_unitary_of_mem_skewAdjoint` (Mathlib/Analysis/Normed/Algebra/Exponential.lean:540) takes its topology from the linfty-operator NormedRing (Mathlib/Analysis/Matrix/Normed.lean:497-509). The only Matrix ContinuousStar instance is for the product topology (Mathlib/Topology/Instances/Matrix.lean:127), and RC2 no longer unifies the two at instance transparency. Mathlib's own Matrix exp lemmas now need `set_option backward.isDefEq.respectTransparency false` (Mathlib/Analysis/Normed/Algebra/MatrixExponential.lean:127-177); I did not use that option. `evolution` itself is elaborated with the product topology `instTopologicalSpaceMatrix` (checked with pp.explicit). So the new proof uses the product-topology lemmas Matrix.exp_conjTranspose (MatrixExponential.lean:93) and Matrix.exp_add_of_commute (MatrixExponential.lean:128). | no |
| PageWoottersFiniteHamiltonian | example_total_generator_nonzero | Deleted the last two lines `change (0 : ℂ) * 1 + 1 = 0 at he` and `norm_num at he` | 'No goals to be solved' at the `change`. On RC2 the preceding `norm_num [exampleClockH, exampleSystemH, ...] at he` already reduces `he` to False and closes the goal. | no |
| WilsonGaugeAveraging | continuous_gaugeAverage | `simpa only [gaugeAverage, Measure.restrict_univ] using (...)` -> `... using! (...)` (simp set and term unchanged) | The RC2 reducible-transparency simpa close (Init/Tactics.lean:816-831). The goal `Continuous (gaugeAverage F)` (unapplied def, not unfolded by simp only) differs from the term's `Continuous fun x ↦ ∫ y, F (siteGauge y x) ∂configMeasure N (Site d L)` only by delta. | no |

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Physics.QFT.Constructive.WilsonGaugeAveraging PhysProof.Physics.Quantum.PageWoottersFiniteHamiltonian` exited 0 after 5.3 s: Build completed successfully (20411 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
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
| WilsonGaugeAveraging | 28/28/28 | 0 | 0 | 0 | yes | yes | yes |
| PageWoottersFiniteHamiltonian | 69/69/69 | 0 | 0 | 0 | yes | yes | yes |

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (wilson-gauge-averaging-2026-10-26): The report says this leaf 'directly corrects' the overbroad Elitzur docstring in SymmetryBreaking.lean, but that docstring is unchanged and still asserts the false claim.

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
