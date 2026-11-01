# Codex RC2 port, batch `poisson-sprinkling`

Evidence for registry task `claude-codex-port-poisson-sprinkling-2026-11-01`. It carries Codex's 4 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` |
| Codex heads merged | `c97ce39ca73da1225e3bff536ae28e934b511050`, `d9510e76f4ae13d302b3873e98a0214055760032` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `d4a4ec6e47ba4cca81e1078b5a59a769a0ebd690` |
| Patched tree | `f2e27521693ed19beb495ca734d2fc10923acce9` (local candidate commit `699f843ce8da983cc4b71c5884d1c03a974248b5`) |
| port.patch | sha256 `16a6e25595b18e3a350d47607da05245eeff408133bb2fa54ba36279b65c059d`, files: `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiFiniteVolumeLaw.lean`, `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiFirstMoment.lean`, `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiInfiniteRegion.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `poisson-minkowski-first-moment-2026-10-27` | `28873e059a170036214b2546e565e0f22f4cd9d5` | `codex/poisson-minkowski-first-moment-2026-10-27` | `META/poisson-minkowski-first-moment-2026-10-27`, `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiFirstMoment.lean` | submitted |
| `poisson-minkowski-finite-volume-law-2026-10-27` | `eda0094852531ee2584e694ca8f1abbf609933aa` | `codex/poisson-minkowski-finite-volume-law-2026-10-27` | `META/poisson-minkowski-finite-volume-law-2026-10-27`, `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiFiniteVolumeLaw.lean` | submitted |
| `poisson-minkowski-infinite-region-2026-10-27` | `c97ce39ca73da1225e3bff536ae28e934b511050` | `codex/poisson-minkowski-infinite-region-2026-10-27` | `META/poisson-minkowski-infinite-region-2026-10-27`, `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiInfiniteRegion.lean` | submitted |
| `sprinkling-expected-count-boundary-2026-10-27` | `d9510e76f4ae13d302b3873e98a0214055760032` | `codex/sprinkling-expected-count-boundary-2026-10-27` | `META/sprinkling-expected-count-boundary-2026-10-27`, `PhysProof/Foundations/Pregeometry/SprinklingExpectedCountBoundary.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:09Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> 6e341a1436d059a9c86ec545f910422becbad5ae
git merge --no-ff c97ce39ca73da1225e3bff536ae28e934b511050 d9510e76f4ae13d302b3873e98a0214055760032
git apply --index META/claude-codex-port-2026-11-01/poisson-sprinkling/port.patch
git write-tree   # expect f2e27521693ed19beb495ca734d2fc10923acce9 when based on 6e341a1436d059a9c86ec545f910422becbad5ae
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| PoissonMinkowskiFirstMoment | unboundedWindow_volume | `simpa only [PoissonMinkowskiCovariance.unitCube_volume] using` -> `using!` | simpa reducible close: `unboundedWindow` needs delta unfolding, and the LE instance paths differ (ENNReal.instLE vs instPartialOrder.toLE) (Lean Simpa.lean:54) | no |
| PoissonMinkowskiFiniteVolumeLaw | family_charFun_exhaustion_tendsto | two `measurable_pi_lambda _ (fun i => ...)` -> `Measurable.of_eval (fun i => ...)` | Deprecated alias with a changed signature (Mathlib/MeasureTheory/MeasurableSpace/Constructions.lean:596-600) | no |
| PoissonMinkowskiFiniteVolumeLaw | finiteVolume_count_family_law | haveI proof `Measure.isProbabilityMeasure_map (measurable_pi_lambda _ ...).aemeasurable` -> `inferInstance` | Lemma removed; unconditional map instance at Mathlib/MeasureTheory/Measure/Typeclasses/Probability.lean:124 | no |
| PoissonMinkowskiFiniteVolumeLaw | finiteVolume_count_marginal | haveI proof `fun _ => Measure.isProbabilityMeasure_map ...` -> `fun _ => inferInstance`; `measurable_pi_lambda _ (...)` -> `Measurable.of_eval (...)` in the rw | Probability.lean:124 map instance; measurable_pi_lambda signature change (Constructions.lean:596-600) | no |
| PoissonMinkowskiFiniteVolumeLaw | countingMeasureLaw_finiteVolume_family | `measurable_pi_lambda _ (...)` -> `Measurable.of_eval (...)` | measurable_pi_lambda signature change (Constructions.lean:596-600) | no |
| PoissonMinkowskiFiniteVolumeLaw | thinBox | HEADER: added the modifier `noncomputable` before `def thinBox`. Binders, type and data body are byte-identical | RC2 code generation: 'failed to compile definition, consider marking it as noncomputable because it depends on Real.instDivInvMonoid'. `Set` is now a structure (Mathlib/Data/Set/Defs.lean:48), so a `Set`-valued def is compiled, where the old `α → Prop` was erased. The file has no `noncomputable section`. No proof-body edit can fix a code-generation error. Precedent: main's Lean 4.36 port recorded three `noncomputable` annotations on real-valued set definitions as explicit header exceptions (META/lean436-main-frontier-2026-10-23/report.md:7,9) | yes |
| PoissonMinkowskiFiniteVolumeLaw | positiveTailWindow | HEADER: added the modifier `noncomputable` before `def positiveTailWindow`. Type and data body are byte-identical | Code generation: 'failed to compile definition ... depends on thinBox, which is noncomputable'. Same `Set`-structure cause and precedent as thinBox | yes |
| PoissonMinkowskiInfiniteRegion | poisson_lowerTail_tendsto | `tendsto_finset_sum` -> `tendsto_finsetSum`; `simpa only [...] using h` -> `using! h` | finset_sum -> finsetSum rename; simpa reducible close leaves `Function.comp` unreduced in h (Lean Simpa.lean:54) | no |

`noncomputable` is added before `def thinBox` and `def positiveTailWindow` in `PoissonMinkowskiFiniteVolumeLaw.lean` (the RC2 compiler rejects them otherwise). Binders, types and data bodies are byte-identical.

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Foundations.Pregeometry.SprinklingExpectedCountBoundary PhysProof.Physics.QFT.FreeField.PoissonMinkowskiFiniteVolumeLaw PhysProof.Physics.QFT.FreeField.PoissonMinkowskiFirstMoment PhysProof.Physics.QFT.FreeField.PoissonMinkowskiInfiniteRegion` exited 0 after 64.2 s: Build completed successfully (20415 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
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
| SprinklingExpectedCountBoundary | 28/28/28 | 0 | 0 | 0 | yes | yes | yes |
| PoissonMinkowskiFiniteVolumeLaw | 29/29/29 | 0 | 0 | 0 | yes | yes | yes |
| PoissonMinkowskiFirstMoment | 28/28/28 | 0 | 0 | 0 | yes | yes | yes |
| PoissonMinkowskiInfiniteRegion | 30/30/30 | 0 | 0 | 0 | yes | yes | yes |

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (poisson-minkowski-first-moment-2026-10-27): The docstring calls this a 'genuinely unbounded window', but it is unbounded only through the null time lattice. It is almost-everywhere equal to the bounded unit cube, so the control does not exercise unbounded positive-volume support. The report and statement-boundary say so; the source docstring does not.
- **minor** (poisson-minkowski-infinite-region-2026-10-27): The module-doc opener is malformed: `/-!+# Actual infinite-region Poisson counts`, with a stray '+' that looks like a patch artifact. The heading renders as literal '+# ...'.

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- **minor**: The header modifier `noncomputable` was added to `def thinBox` (line 234) and `def positiveTailWindow` (line 287). Binders, types and data bodies are byte-identical. The porter reported both. Code generation fails without them, so they are needed, but they go beyond a name-only header change.

## For the integrator

- Wire the batch's new leaf modules into the root import list `PhysProof.lean` (integrator-owned) so that the default build and root-keyed census and environment scans see them.
- None of this batch's new modules is imported by `PhysProof.lean`, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
