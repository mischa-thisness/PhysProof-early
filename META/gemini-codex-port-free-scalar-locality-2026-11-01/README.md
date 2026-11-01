# Codex RC2 port, batch `free-scalar-locality`

Evidence for registry task `claude-codex-port-free-scalar-locality-2026-11-01`. It carries Codex's 3 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` |
| Codex heads merged | `d0b9d7d88fc28ab558130d6efda26f6616be8e73` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `c2fb8be27acd8cb6cc3d194db3cf252a55be2f6e` |
| Patched tree | `ca234f0c07331211da2b4e9e4971764558bfcd21` (local candidate commit `2e2a0f1aa3a7e4dfad97c0af0720a89508ec4242`) |
| port.patch | sha256 `7beb6034514304cf0d27d54c00f9fb5b8fe61cc80826065e067c31ad640ed6ef`, files: `PhysProof/Analysis/ComplexAnalysis/RealCenteredBallGluing.lean`, `PhysProof/Analysis/ComplexAnalysis/UniformStripFourierExtension.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarLocalityAmbientExtension.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarLocalityDomainExtension.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarLocalityFourierExtension.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `free-scalar-locality-fourier-extension-2026-10-26` | `9b03a64ccf068c7ea678cc55c307642fc176bba1` | `codex/free-scalar-locality-fourier-extension-2026-10-26` | `META/free-scalar-locality-fourier-extension-2026-10-26`, `PhysProof/Analysis/ComplexAnalysis/UniformStripFourierExtension.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarLocalityFourierExtension.lean` | submitted |
| `free-scalar-locality-ambient-extension-2026-10-26` | `1ed9aa52a44878bc06a4d87be3be7c64da2f9e02` | `codex/free-scalar-locality-ambient-extension-2026-10-26` | `META/free-scalar-locality-ambient-extension-2026-10-26`, `PhysProof/Physics/QFT/FreeField/FreeScalarLocalityAmbientExtension.lean` | submitted |
| `free-scalar-locality-domain-extension-2026-10-26` | `d0b9d7d88fc28ab558130d6efda26f6616be8e73` | `codex/free-scalar-locality-domain-extension-2026-10-26` | `META/free-scalar-locality-domain-extension-2026-10-26`, `PhysProof/Analysis/ComplexAnalysis/RealCenteredBallGluing.lean`, `PhysProof/Physics/QFT/FreeField/FreeScalarLocalityDomainExtension.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:11Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> 6e341a1436d059a9c86ec545f910422becbad5ae
git merge --no-ff d0b9d7d88fc28ab558130d6efda26f6616be8e73
git apply --index META/claude-codex-port-2026-11-01/free-scalar-locality/port.patch
git write-tree   # expect ca234f0c07331211da2b4e9e4971764558bfcd21 when based on 6e341a1436d059a9c86ec545f910422becbad5ae
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| UniformStripFourierExtension | continuous_insertNth | succAbove branch: `simpa only [Fin.insertNth_apply_succAbove] using` -> `... using!` | RC2 `simpa ... using h` closes at reducible transparency, so `(fun p => p k) ∘ Prod.snd` no longer matches `fun a => a.2 k`; `using!` restores the default-transparency close (Lean src/lean/Lean/Elab/Tactic/Simpa.lean:54, Init/Tactics.lean:816) | no |
| UniformStripFourierExtension | convex_smallStrip | final `simpa only [smallStrip, Set.pi, mem_univ, true_imp_iff] using` -> `using!` | Reducible-transparency simpa close (Simpa.lean:54): the convex_pi term has `Pi.instSMul` and set `{f \| ∀ i, f i ∈ {z \| ..}}`, while the goal has `Function.hasSMul` and `{z \| ∀ i, \|(z i).im\| < σ/8}`. These are defeq only at default transparency | no |
| UniformStripFourierExtension | hasFDerivAt_extension | final `simpa only [Pi.smul_apply, smul_smul, smul_eq_mul, mul_assoc] using` -> `using!` | Reducible-transparency simpa close (Simpa.lean:54): `c • wave n` vs `fun y => c * wave n y` are equal only after unfolding Pi smul at default transparency | no |
| UniformStripFourierExtension | eqOn_smallStrip_of_real | `hH.comp hdiff.differentiableOn hmem` (and the same for hK) -> `hH.comp (s := {w : ℂ \| \|w.im\| < σ / 8}) hdiff.differentiableOn (fun w hw => hmem w hw)` | Mathlib now makes `Set` a one-field structure (`Set.ofPred`, Mathlib/Data/Set/Defs.lean:48-50), so the unifier can no longer solve the metavariable set `?s` in `MapsTo f ?s t` (Mathlib/Data/Set/Operations.lean:293) from `w ∈ ?s =?= \|w.im\| < σ/8`. The domain set is now passed explicitly | no |
| FreeScalarLocalityFourierExtension | continuous_chart | `apply continuous_finset_sum` -> `apply continuous_finsetSum` | Renamed with no deprecated alias. The to_additive name of `continuous_finsetProd` (Mathlib/Topology/Algebra/Monoid.lean:958-959) is now `continuous_finsetSum` | no |
| FreeScalarLocalityFourierExtension | hasFDerivAt_complexChart | `convert hh using 1` -> `convert! hh using 1` | RC2 `convert` solves side goals at reducible transparency. It left `complexChart a = fun .. => ∑ ..` (needs a delta of complexChart) and the Pi.addCommGroup vs Pi.normedAddCommGroup.toAddCommGroup instance goals open. `convert!` uses default transparency (Mathlib/Tactic/Convert.lean:91-101, 182) | no |
| FreeScalarLocalityAmbientExtension | zero_mem_target | `simpa using (chart_strictDerivative a ha).image_mem_toOpenPartialHomeomorph_target` -> `simpa using! ...` | Reducible-transparency simpa close (Simpa.lean:54): `localChart a ha` is a def that unfolds to `HasStrictFDerivAt.toOpenPartialHomeomorph (complexChart a) _` only at default transparency | no |
| FreeScalarLocalityAmbientExtension | ambientCorrelation_lower | `simpa only [imagPart_neg] using ht'` -> `using! ht'` | Reducible-transparency simpa close (Simpa.lean:54): `FutureTimelike y` unfolds to `‖spatialPart y‖ < y 0` only at default transparency | no |
| RealCenteredBallGluing | eqOn_overlap | `have hI : Complex.I ∈ U := by simpa [U, verticalLine_I] using hz` -> `using! hz` | Reducible-transparency simpa close (Simpa.lean:54): the goal reduces to `z ∈ S` with `S` a local `let` of the ball intersection, and `hz : dist .. < r ∧ dist .. < s` closes it only at default transparency | no |
| FreeScalarLocalityDomainExtension | eqOn_closedFutureTube_of_real | `hf.comp (continuous_slice x y).continuousOn (fun _ hw => slice_closed_future x hy hw)` (and the same for hg) -> `hf.comp (s := {w : ℂ \| 0 ≤ w.im}) (continuous_slice x y).continuousOn (...)` | `Set` is now a structure (Mathlib/Data/Set/Defs.lean:48-50), so `?s` in the `MapsTo` argument of ContinuousOn.comp (Mathlib/Topology/ContinuousOn.lean:505-506) cannot be solved from `x ∈ ?s =?= 0 ≤ x.im`. The set is now passed explicitly | no |

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Analysis.ComplexAnalysis.RealCenteredBallGluing PhysProof.Analysis.ComplexAnalysis.UniformStripFourierExtension PhysProof.Physics.QFT.FreeField.FreeScalarLocalityAmbientExtension PhysProof.Physics.QFT.FreeField.FreeScalarLocalityDomainExtension PhysProof.Physics.QFT.FreeField.FreeScalarLocalityFourierExtension` exited 0 after 4.5 s: Build completed successfully (20417 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
- **Honesty detectors** (`detector-diff.json`, run with `--root` on exported trees of the base and the candidate; keys exclude line numbers):

| Detector | Base | Candidate | Added | Removed |
|---|---|---|---|---|
| conditional-form | 28 | 28 | 0 | 0 |
| unused-hyp | 479 | 481 | 2 | 0 |
| axiom-discharge | 56 | 56 | 0 | 0 |
| exfalso | 1 | 1 | 0 | 0 |
  - added `unused-hyp`: `eqOn_smallStrip_of_real` (PhysProof/Analysis/ComplexAnalysis/UniformStripFourierExtension.lean:531, low)
  - added `unused-hyp`: `slice_mem_ambient_ball` (PhysProof/Physics/QFT/FreeField/FreeScalarLocalityAmbientExtension.lean:312, low)

  All 2 added finding(s) are in files this batch adds, and every one is already reported by the same detectors on Codex's unported source (`5bbe7080f` against main): they belong to Codex's submitted content, and the port adds none. They are low-confidence unused-hypothesis hits unless marked high.

- **Statement preservation** (`preservation-receipt.json`, `tools/preserve-port.py`). The ported, Lake-built declarations are compared with (a) Codex's original source compiled on the same RC2 toolchain by the probe frontend `tools/ForceFrontend.lean.txt` (structural type hashes, and data-value hashes with proof subterms erased), (b) Codex's own Lean 4.30 build in Codex's task worktree (pretty-printed types), and (c) source text: declaration headers, `assert_pure_kernel`/`assert_no_sorry` lines byte-identical, `#print axioms` set, and no added sorry/admit/native_decide/axiom/opaque/implemented_by/maxHeartbeats tokens.

| Module | Decls (ported/RC2-orig/4.30) | Type hash changed | Data changed beyond proofs | pp type differs vs 4.30 | Headers identical | Guards identical | Preserved |
|---|---|---|---|---|---|---|---|
| RealCenteredBallGluing | 24/24/24 | 0 | 0 | 0 | yes | yes | yes |
| UniformStripFourierExtension | 71/71/71 | 0 | 0 | 0 | yes | yes | yes |
| FreeScalarLocalityAmbientExtension | 64/64/64 | 0 | 0 | 1 | yes | yes | yes |
| FreeScalarLocalityDomainExtension | 107/107/107 | 0 | 0 | 4 | yes | yes | yes |
| FreeScalarLocalityFourierExtension | 41/41/41 | 0 | 0 | 0 | yes | yes | yes |

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (free-scalar-locality-domain-extension-2026-10-26): The docstring ('The new function itself is nonzero at strictly interior tube points') and report.md ('a nonzero value of the new continuation itself') overstate this control. The witness point lies in futureTube, where `continuation` is by construction (glued_eq on Piece.upper) the predecessor's observableCorrelation. The control therefore exercises none of the new patch or gluing content.
- **minor** (all three tasks): Degenerate-model check: every conjunct about the extension in the three separated-pair controls (box, rightBox) also holds if the cross-correlation function is identically zero. The extension conjuncts are differentiability, the norm bound <= ||A||*||B||, and upper/lower tube matching. The positive-variance and nonscalar conjuncts concern A and B individually. The controls therefore show the hypotheses are satisfiable, but not that the constructed continuation is nonzero for any separated pair. All three reports disclose this ('No nonzero separated cross coefficient is asserted').
- **minor** (free-scalar-locality-fourier-extension-2026-10-26): Type pun: `jointCorrelation` is typed `ComplexSpacetime → ℂ`, but its argument is the torus sine-chart coordinate, not a spacetime point. `jointCorrelation_real` evaluates it at `ofRealSpace t` and returns the correlation at translation `chart a t` = sum_i a sin(2 pi t_i) direction_i, not at t. The function is 1-periodic in each coordinate. Someone reading the API could misread it as a continuation in spacetime coordinates. The report states the chart caveat correctly, and the Ambient leaf composes with the local inverse to fix the coordinates, so this is naming drift, not a false claim.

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
