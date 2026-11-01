# Codex RC2 port, batch `myrheim-meyer`

Evidence for registry task `claude-codex-port-myrheim-meyer-2026-11-01`. It carries Codex's 8 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` |
| Codex heads merged | `b164394073aa0fa94a60be0092a6fd45cf95042c`, `1499aeaf4e9c0b9be36c92d15877eb07b0c7f8a4` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `3e6594ba5e8f4b5d1cef0baa6704619f12377d44` |
| Patched tree | `bc1d77baa220d2909c698cd2ff3d377bd6717f02` (local candidate commit `ccf9c9ffd177f7d7ef9ac04a8bb0901b600bfbc8`) |
| port.patch | sha256 `4a29c91f97e9fbbf7b53401e145f34d978987a9ffb053f6390d3aa240306968b`, files: `PhysProof/Foundations/Pregeometry/MyrheimMeyerConcentration.lean`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerDiamondTransport.lean`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerGammaRatio.lean`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerPoisson.lean`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerPoissonConsistency.lean`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerTwoDimensional.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `myrheim-meyer-two-dimensional-2026-10-26` | `ef1151e2d8830a76e917aa617138094c1119b738` | `codex/myrheim-meyer-two-dimensional-2026-10-26` | `META/myrheim-meyer-two-dimensional-2026-10-26`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerTwoDimensional.lean` | submitted |
| `myrheim-meyer-diamond-transport-2026-10-26` | `c2957e27a75ab5ff6da64efeaa2194f577f9a64a` | `codex/myrheim-meyer-diamond-transport-2026-10-26` | `META/myrheim-meyer-diamond-transport-2026-10-26`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerDiamondTransport.lean` | submitted |
| `myrheim-meyer-poisson-2026-10-27` | `15f3a1d754edf76c27396a677452cc8468f95677` | `codex/myrheim-meyer-poisson-2026-10-27` | `META/myrheim-meyer-poisson-2026-10-27`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerPoisson.lean` | submitted |
| `myrheim-meyer-concentration-2026-10-27` | `c8c6f1c24763fc77c64aafbc5d6ca72de3842293` | `codex/myrheim-meyer-concentration-2026-10-27` | `META/myrheim-meyer-concentration-2026-10-27`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerConcentration.lean` | submitted |
| `myrheim-meyer-strong-law-2026-10-27` | `3656a7786020c69f3e13bb7e3d48f218e6e70ec4` | `codex/myrheim-meyer-strong-law-2026-10-27` | `META/myrheim-meyer-strong-law-2026-10-27`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerStrongLaw.lean` | submitted |
| `myrheim-meyer-poisson-consistency-2026-10-27` | `b164394073aa0fa94a60be0092a6fd45cf95042c` | `codex/myrheim-meyer-poisson-consistency-2026-10-27` | `META/myrheim-meyer-poisson-consistency-2026-10-27`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerPoissonConsistency.lean` | submitted |
| `myrheim-meyer-gamma-ratio-2026-10-27` | `3003cee6a71d61263cceb4c4a0d394dc0a2f468f` | `codex/myrheim-meyer-gamma-ratio-2026-10-27` | `META/myrheim-meyer-gamma-ratio-2026-10-27`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerGammaRatio.lean` | submitted |
| `myrheim-meyer-dimension-consistency-2026-10-27` | `1499aeaf4e9c0b9be36c92d15877eb07b0c7f8a4` | `codex/myrheim-meyer-dimension-consistency-2026-10-27` | `META/myrheim-meyer-dimension-consistency-2026-10-27`, `PhysProof/Foundations/Pregeometry/MyrheimMeyerDimensionConsistency.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:08Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> 6e341a1436d059a9c86ec545f910422becbad5ae
git merge --no-ff b164394073aa0fa94a60be0092a6fd45cf95042c 1499aeaf4e9c0b9be36c92d15877eb07b0c7f8a4
git apply --index META/claude-codex-port-2026-11-01/myrheim-meyer/port.patch
git write-tree   # expect bc1d77baa220d2909c698cd2ff3d377bd6717f02 when based on 6e341a1436d059a9c86ec545f910422becbad5ae
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| MyrheimMeyerTwoDimensional | instance : IsProbabilityMeasure diamondLaw (Prop-valued instance, proof body only) | `Measure.isProbabilityMeasure_map measurable_event.aemeasurable` -> `by unfold diamondLaw; infer_instance` | Lemma removed: Mathlib now has an unconditional `instance {f} : IsProbabilityMeasure (map f μ)` (Mathlib/MeasureTheory/Measure/Typeclasses/Probability.lean:124); only `Measure.isProbabilityMeasure_map_iff` (line 139) remains | no |
| MyrheimMeyerTwoDimensional | diamondLaw_uniform | `simpa only [Measure.prod_restrict] using h` -> `using! h` | simpa now closes at reducible transparency (Lean src/lean/Lean/Elab/Tactic/Simpa.lean:54, useReducible; `using!` restores default) | no |
| MyrheimMeyerTwoDimensional | sample_pair_preserving | final `simpa only [...] using hp` -> `using! hp` | simpa reducible-transparency close (Lean Simpa.lean:54) | no |
| MyrheimMeyerTwoDimensional | relatedPairs_integrable | `integrable_finset_sum` -> `integrable_finsetSum` | Renamed with no alias left: Mathlib/MeasureTheory/Function/L1Space/Integrable.lean:443 | no |
| MyrheimMeyerTwoDimensional | expected_relatedPairs | `integral_finset_sum` -> `integral_finsetSum` | Renamed with no alias left: Mathlib/MeasureTheory/Integral/Bochner/Basic.lean:248 | no |
| MyrheimMeyerTwoDimensional | incomparable_probability | `simp only [event_precedes_iff]` -> `simp only [event_precedes_iff, Set.ofPred_and]` so `apply MeasurableSet.inter` sees an explicit intersection | `Set` is now a structure (Mathlib/Data/Set/Defs.lean:48), so `{p \| A ∧ B}` no longer unifies with `s₁ ∩ s₂` by defeq; rewrite with Mathlib/Data/Set/Basic.lean:251 `ofPred_and` | no |
| MyrheimMeyerDiamondTransport | Diamond.place_one | `ext <;> dsimp [place,linearPart,scaling,nullEquiv,widthU,widthV] <;> ring` -> derive from the already-proved `D.place_u (1,1)` and `D.place_v (1,1)`: `simp only [widthU,widthV,mul_one] at hu hv; ext <;> linarith` | dsimp no longer reduces a coerced `LinearEquiv` structure literal (from `trans`/`where`) applied to `(1,1)`, so `ring` saw an opaque application; adding `LinearEquiv.coe_mk` to the dsimp set did not fix it | no |
| MyrheimMeyerDiamondTransport | instance : IsProbabilityMeasure D.law (Prop-valued instance, proof body only) | `Measure.isProbabilityMeasure_map D.measurable_event.aemeasurable` -> `by unfold law; infer_instance` | Lemma removed; unconditional map instance at Mathlib/MeasureTheory/Measure/Typeclasses/Probability.lean:124 | no |
| MyrheimMeyerDiamondTransport | Diamond.law_uniform | added `fun_prop` after the `rw [..., Measure.map_smul, ...]` in `hm` to discharge the new side goal; `simpa only [Measure.prod_restrict] using` -> `using!` in `hc` | `Measure.map_smul` now takes `(hf : AEMeasurable f μ)` (Mathlib/MeasureTheory/Measure/Map.lean:142), so the rw leaves an AEMeasurable goal; simpa reducible close (Lean Simpa.lean:54) | no |
| MyrheimMeyerPoisson | measurable_samplePrefix | `measurable_pi_lambda _ (fun i => ...)` -> `Measurable.of_eval (fun i => ...)` | `measurable_pi_lambda` is now a deprecated alias of `Measurable.of_eval` with the function implicit (Mathlib/MeasureTheory/MeasurableSpace/Constructions.lean:596-600), so the old `_` argument fails | no |
| MyrheimMeyerPoisson | samplePrefix_preserving | `simpa only [...] using he` -> `using! he` | simpa reducible close (Lean Simpa.lean:54) | no |
| MyrheimMeyerPoisson | diamondLaw_noAtoms | HEADER: `instance diamondLaw_noAtoms : NoAtoms D.law` -> `instance diamondLaw_noAtoms : NullSingletonClass D.law`; body `letI : NoAtoms ... := inferInstanceAs (NoAtoms ...)` -> `NullSingletonClass` likewise | `NoAtoms` is now a deprecated alias of the class `NullSingletonClass` (Mathlib/MeasureTheory/Measure/Typeclasses/NullSingletonClass.lean:31-35). An alias is not a class, so the instance was rejected with 'should not be an instance as its return type is not a type class', and its users (`retained_injective_ae`, `PoissonSpatial.spatialLaw_ae_noCollisions`) failed to synthesize `NullSingletonClass D.law`. Same constant under its RC2 name, as in main's RC2 port of PoissonMinkowskiSimplicity (91c202987) | yes |
| MyrheimMeyerConcentration | causalCount_memLp | `memLp_finset_sum` -> `memLp_finsetSum` | Renamed: Mathlib/MeasureTheory/Function/LpSeminorm/TriangleInequality.lean:179 | no |
| MyrheimMeyerPoissonConsistency | lower_tail_tendsto_zero | inner `simpa ... using h` -> `using! h`; `tendsto_finset_sum` -> `tendsto_finsetSum` | simpa reducible close (Lean Simpa.lean:54) with `id` left in `h`; finset_sum -> finsetSum rename (used e.g. at Mathlib/Analysis/Normed/Group/Tannery.lean:78) | no |
| MyrheimMeyerPoissonConsistency | deviation_probability_mixture | final `simpa only [smul_eq_mul,mul_one] using` -> `using!` | simpa reducible close: `sliceProbability`/`deviationEvent` need delta unfolding (Lean Simpa.lean:54) | no |
| MyrheimMeyerPoissonConsistency | intensity_tendsto | `simpa only [intensity,NNReal.coe_mul,mul_comm] using h` -> `using! h` | simpa reducible close with `id` in `h` (Lean Simpa.lean:54) | no |
| MyrheimMeyerGammaRatio | logRatio_hasDeriv | `convert ... using 1` -> `convert! ... using 1` | convert now closes side goals at reducible transparency, so `logRatio = fun x => ...` (needs a delta unfold) stayed open; `convert!` uses default transparency (Mathlib/Tactic/Convert.lean:182) | no |
| MyrheimMeyerGammaRatio | dimension_mul_ratio_antitone | `convert (hasDerivAt_id d).mul (ratio_hasDeriv hd) using 1` -> `convert! ...` inside `hderiv` | convert reducible side-goal close changed the goals left, so the next `simp only [id_eq,one_mul]` made no progress (Mathlib/Tactic/Convert.lean:182) | no |

Forced header change in `MyrheimMeyerPoisson.lean`: `instance diamondLaw_noAtoms : NoAtoms D.law` becomes `: NullSingletonClass D.law` (and the matching `letI` in one proof). RC2 Mathlib renamed the class: `class NullSingletonClass` with `alias NoAtoms := NullSingletonClass` (Mathlib/MeasureTheory/Measure/Typeclasses/NullSingletonClass.lean:31, :35); an alias is not a class, so the instance was rejected. Same class, same field. Two anonymous instance bodies for a Prop class changed from a term to `by unfold ...; infer_instance` (proofs).

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Foundations.Pregeometry.MyrheimMeyerConcentration PhysProof.Foundations.Pregeometry.MyrheimMeyerDiamondTransport PhysProof.Foundations.Pregeometry.MyrheimMeyerDimensionConsistency PhysProof.Foundations.Pregeometry.MyrheimMeyerGammaRatio PhysProof.Foundations.Pregeometry.MyrheimMeyerPoisson PhysProof.Foundations.Pregeometry.MyrheimMeyerPoissonConsistency PhysProof.Foundations.Pregeometry.MyrheimMeyerStrongLaw PhysProof.Foundations.Pregeometry.MyrheimMeyerTwoDimensional` exited 0 after 6.6 s: Build completed successfully (20423 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
- **Honesty detectors** (`detector-diff.json`, run with `--root` on exported trees of the base and the candidate; keys exclude line numbers):

| Detector | Base | Candidate | Added | Removed |
|---|---|---|---|---|
| conditional-form | 28 | 28 | 0 | 0 |
| unused-hyp | 479 | 485 | 6 | 0 |
| axiom-discharge | 56 | 56 | 0 | 0 |
| exfalso | 1 | 1 | 0 | 0 |
  - added `unused-hyp`: `logRatio_hasDeriv` (PhysProof/Foundations/Pregeometry/MyrheimMeyerGammaRatio.lean:64, low)
  - added `unused-hyp`: `logSlope_le` (PhysProof/Foundations/Pregeometry/MyrheimMeyerGammaRatio.lean:77, low)
  - added `unused-hyp`: `ratio_eq_exp_logRatio` (PhysProof/Foundations/Pregeometry/MyrheimMeyerGammaRatio.lean:99, low)
  - added `unused-hyp`: `ratio_pos` (PhysProof/Foundations/Pregeometry/MyrheimMeyerGammaRatio.lean:91, low)
  - added `unused-hyp`: `fraction_small` (PhysProof/Foundations/Pregeometry/MyrheimMeyerPoisson.lean:166, low)
  - added `unused-hyp`: `relatedPairs_small` (PhysProof/Foundations/Pregeometry/MyrheimMeyerTwoDimensional.lean:442, low)

  All 6 added finding(s) are in files this batch adds, and every one is already reported by the same detectors on Codex's unported source (`5bbe7080f` against main): they belong to Codex's submitted content, and the port adds none. They are low-confidence unused-hypothesis hits unless marked high.

- **Statement preservation** (`preservation-receipt.json`, `tools/preserve-port.py`). The ported, Lake-built declarations are compared with (a) Codex's original source compiled on the same RC2 toolchain by the probe frontend `tools/ForceFrontend.lean.txt` (structural type hashes, and data-value hashes with proof subterms erased), (b) Codex's own Lean 4.30 build in Codex's task worktree (pretty-printed types), and (c) source text: declaration headers, `assert_pure_kernel`/`assert_no_sorry` lines byte-identical, `#print axioms` set, and no added sorry/admit/native_decide/axiom/opaque/implemented_by/maxHeartbeats tokens.

| Module | Decls (ported/RC2-orig/4.30) | Type hash changed | Data changed beyond proofs | pp type differs vs 4.30 | Headers identical | Guards identical | Preserved |
|---|---|---|---|---|---|---|---|
| MyrheimMeyerConcentration | 26/26/26 | 0 | 0 | 0 | yes | yes | yes |
| MyrheimMeyerDiamondTransport | 81/81/81 | 0 | 0 | 0 | yes | yes | yes |
| MyrheimMeyerDimensionConsistency | 21/21/21 | 0 | 0 | 0 | yes | yes | yes |
| MyrheimMeyerGammaRatio | 27/27/27 | 0 | 0 | 0 | yes | yes | yes |
| MyrheimMeyerPoisson | 52/52/52 | 1 | 0 | 1 | no (forced, see above) | yes | yes, after manual review (`manual-review.json`) |
| MyrheimMeyerPoissonConsistency | 20/20/20 | 0 | 0 | 0 | yes | yes | yes |
| MyrheimMeyerStrongLaw | 20/20/20 | 0 | 0 | 0 | yes | yes | yes |
| MyrheimMeyerTwoDimensional | 83/83/83 | 0 | 0 | 0 | yes | yes | yes |

MyrheimMeyerPoisson is marked for manual review only for `diamondLaw_noAtoms` (4.30 `MeasureTheory.NoAtoms D.law`, RC2 `MeasureTheory.NullSingletonClass D.law`); after review, preserved. The other seven modules pass mechanically.

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (myrheim-meyer-dimension-consistency-2026-10-27): The only sampling consistency result sits at d=2, the clipped edge of the estimator's range. There it is one-sided: any data with liminf(count/n^2) >= 1/4 'converge to dimension 2', including totally ordered (1D) data. The two-sided inverse argument is never applied to actual sampling.
- **minor** (myrheim-meyer-two-dimensional-2026-10-26): The report says the pair probabilities (plural) are transported to the spacetime product law. This file transports only the 1/2 comparability probability. The 1/4 directed-chronology probability on spacetime first appears in the successor DiamondTransport.law_chronological.

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- **minor**: The declaration header changed: `instance diamondLaw_noAtoms : NoAtoms D.law` became `: NullSingletonClass D.law`, and the matching `letI` line in the body changed too. The porter reported this (header_touched true). It is the same proposition under its RC2 name, and the change is needed.
- **minor**: Two anonymous instance bodies changed. The term `Measure.isProbabilityMeasure_map ...aemeasurable` became `by unfold diamondLaw; infer_instance`, and `by unfold law; infer_instance` in the second file. Both instances are Prop-valued and their header text before `:=` is unchanged, so proof irrelevance makes the change inert. The porter reported both.

## For the integrator

- Wire the batch's new leaf modules into the root import list `PhysProof.lean` (integrator-owned) so that the default build and root-keyed census and environment scans see them. `MyrheimMeyerPoisson` becomes reachable from the root once batch `sprinkling-2d-refinement` lands (Sprinkling imports it).
- None of this batch's new modules is imported by `PhysProof.lean`, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
