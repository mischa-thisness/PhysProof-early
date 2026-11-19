# s1062: what crosses each of the 16 registered upward import edges

**Task:** `claude-w4-upward-edge-healing-census-2026-11-19` (session 1062, Claude Code worker
(Opus 5.5)). Base `2bba46ffd`. Toolchain `leanprover/lean4:v4.36.0-rc2`.
**Informs decision:** `s917-regioncapacity-import-edge` (open;
`JOURNAL/continuity/ae266b8a-2865-4b2f-961d-b10a6cd7068a.json`, wording corrected by
`6d97c8a0-a653-4551-8576-3e5cca1cc688.json`): accept the registered upward edge
`Foundations.QuantumDarwinism.RegionCapacity → Physics.Quantum.DirichletBox`, or heal it. The
same measurements are given for the 15 other edges of `.architecture-layers-baseline.json`.
**Kind:** META evidence. Not in the build, not a gate. No import, statement, baseline entry,
label or count changes. Root import: none. Every heal sized below is a Level-2 change and
Mischa's.

## The question

The layer gate (`scripts/check-architecture-layers.py`) registers 16 imports that go up the
layer order (L0 Util … L4 Targets) as debt. For each one: which declarations actually cross it,
is the import line needed at all, and how much would have to move, and where, for it to go?

## Premise checks

* The 16 edges are live at the base: recomputed from source text (a throwaway parser) and,
  in `UpwardEdgeCensus.lean`, from the `.olean` headers of every module (`import PhysProof`);
  both equal the baseline list exactly (enforced in Lean, both directions; a mutant baseline
  with one edge dropped is rejected).
* The scanner's layer table equals the gate script's `LAYERS` (enforced: read from the script).
* Main's build matches the base: `git diff 2bba46ffd HEAD -- PhysProof PhysProof.lean` is
  empty on main, and the root `.olean` was built after the base commit. The repair round
  re-ran `UpwardEdgeCensus.lean` against main at `dbdf44b2b` (the same diff is empty there);
  `census.out` came out byte-identical.

## Instruments

Defined in `EdgeScanner.lean` (MetaM code; its docstring defines every field).

1. **Kernel terms.** For edge `A → B`, the modules `A` loses if the line `import B` is deleted
   (closure of `B` minus closure of `A`'s other imports), and every constant `A`'s declarations
   name there, in statements and in proofs (`ConstantInfo.getUsedConstantsAsSet`).
2. **Source references.** `A`'s `.ilean` (written by Lean next to the `.olean`) lists every
   constant reference in the source, with its context: inside a declaration, an `example`, a
   `#check`, or a bare command such as an assertion. Instrument 1 cannot see commands;
   instrument 2 cannot see instances that elaboration inserted without a written name.
3. **Move set.** The dependency closure of the crossing constants above `A`'s layer, followed
   only through modules above `A`'s layer: what would have to move below the line for `A` to
   keep its content.
4. **Downstream.** Modules importing `A` that would lose modules with the edge, and what they
   name there (both instruments).
5. **Lift / sink blockers.** Direct importers of `A` below `B`'s layer (they would become upward
   edges if `A` moved up), and direct imports of `B` above `A`'s layer (they would become upward
   edges if `B` moved down).
6. **Deletion trials** (`heal-trial.py`, results `trials.json`, raw output `trials/`): compile a
   copy of `A` with the import line (and in T1b, T7b, T8b also named command lines) deleted.

## The 16 edges

`move` = declarations / declaration lines of the push-down move set. `lift` = blockers for
moving `A` up to `B`'s layer; `sink` = blockers for moving `B` down to `A`'s layer.

| # | Edge (A → B) | What crosses | Trial | Move | Lift | Sink |
|---|---|---|---|---|---|---|
| E01 | Analysis…PVMIntegrationAxiomAudit (L1) → Targets.RiemannHypothesis (L4) | no declaration (A declares none); 3 assertion lines name `RiemannHypothesis.diagonalBKSpectralMeasure_representsC` | T1 fails on exactly those; T1b (lines 283-284, 308-310 deleted) compiles | 0 | 0 | 0 |
| E02 | CategoryTheory.CechSetCohomology (L1) → Foundations.Awareness.Core (L2) | `ProofKind` and its derived `DecidableEq` instance, named by 13 of 83 declarations | T10 fails (plus `open PhysProof.Awareness`) | 2 / 14 | 0 | 0 (Core has 24 importers) |
| E03 | Foundations…CybenkoLemma1 (L2) → Targets.NeuralVerification (L4) | `relu`, `relu_continuous` (and one Mathlib instance) | T11 fails | 2 / 17 | 0 | 1 |
| E04 | Foundations…NeuralApproximation (L2) → Targets.NeuralVerification (L4) | `relu`, `reluMLP`, 3 relu lemmas, `universal_approximation_scalar_unconditional` (206 lines), 3 Mathlib constants | T12 fails | 22 / 484 (26 / 610 with `NeuralGapDetection`'s needs) | 2 | 1 |
| E05 | Foundations…PredictionEquivalence (L2) → Physics.Quantum.BekensteinBound (L3) | `bekensteinBound`, `bekensteinMaxStates` and their positivity lemmas | T13 fails | 4 / 45 | 0 | 1 |
| E06 | Foundations…PredictionEquivalence (L2) → Targets.DigitalPhysicsBootstrap (L4) | redundant: the target is reachable through `BekensteinBound`; but A's terms do name `landauerBound`, `landauerBound_pos` from it | T2 compiles | 0 | 0 | 1 |
| E07 | Foundations…PredictionEquivalence (L2) → Targets.ItFromBitBridge (L4) | nothing (9 declarations scanned, no source reference) | T3 compiles; T4 (E06 and E07 together) compiles | 0 | 0 | 0 |
| E08 | Foundations.Probability.BornRuleFromBits (L2) → Physics.Quantum.HilbertSpaceQM (L3) | no project declaration; terms of 7 of 11 declarations name Mathlib C*-module constants reached only through this import | T5c compiles with no replacement import; T5 (with them) compiles too | 0 | 0 | 0 |
| E09 | Foundations.QuantumDarwinism.DensityOperator (L2) → Physics.Quantum.HilbertSpaceQM (L3) | nothing (42 declarations; 26 downstream modules lose the module, none names it) | T6 compiles | 0 | 5 | 0 |
| E10 | Foundations.QuantumDarwinism.EmergenceChain (L2) → Physics.Quantum.JacobsonDerivation (L3) | 7 Jacobson declarations (`JacobsonData`, `ClausiusOnAllHorizons`, `jacobson_einstein_from_thermodynamics`, …) | T14 fails | 18 / 432 | 0 | 1 |
| E11 | Foundations.QuantumDarwinism.NonlocalRealism (L2) → Physics.Quantum.BellTheorem (L3) | `LocalHiddenVariableModel` (+ `.correlation`), `bells_theorem`, `quantumCorrelation_singlet` | T15 fails | 9 / 203 | 0 | 0 (Bell has 9 importers) |
| E12 | Foundations.QuantumDarwinism.ObjectivityBound (L2) → Physics.Quantum.BekensteinBound (L3) | `bekensteinBound`, `bekensteinMaxStates`; `ObjectivitySharpness` and `RegionCapacity` name `bekensteinBound` through this edge | T16 fails | 2 / 25 | 5 | 1 |
| E13 | **Foundations.QuantumDarwinism.RegionCapacity (L2) → Physics.Quantum.DirichletBox (L3)** | `DirichletEigenmode`, `DirichletEigenmode.freq_ge`, `sinMode`, `sinMode_abs_k` | T9 fails | 8 / 203 (of DirichletBox's 9 / 207) | 0 | 0 |
| E14 | Physics.CondensedMatter.BandGap (L3) → Targets.ItFromBitBridge (L4) | no declaration; one forwarding `example` (lines 1187-1202) names 5 constants reached only through this import (3 in Targets.ItFromBitBridge, 2 in Foundations.ItFromBit: `FiniteSpectrum`, `FiniteSpectrumHasGap`) | T7 fails on exactly those 5; T7b (example deleted) compiles | 0 | 0 | 0 |
| E15 | Physics.GUT.Spin10Model (L3) → Targets.YangMillsMassGap (L4) | no declaration; one `#check @yang_mills_existence_and_mass_gap Spin10` (line 399) | T8 fails on exactly that; T8b compiles | 0 | 0 | 1 |
| E16 | Physics.Quantum.BekensteinBound (L3) → Targets.DigitalPhysicsBootstrap (L4) | `landauerBound`, `landauerBound_pos` | T17 fails | 2 / 20 | 3 | 0 |

The rows are pinned in `UpwardEdgeCensus.lean` §3 (`#guard_msgs`); the full data is the
`EDGE-CENSUS` lines of `census.out`.

**Grouped.**

* **Source module compiles without the import line** (trial): E07, E08, E09, and E06 (but
  see below). Importers are not recompiled; both scans find no importer that names anything the
  deletion removes (E09: 26 modules lose `HilbertSpaceQM`, none names it; E08: 2 Validation
  modules, none names it; E07: none loses anything). For E08 the kernel scan predicted a
  failure (the C*-module constants) and the trial contradicted it: elaboration finds other
  instances. The prediction was wrong; the trial is the evidence.
* **Carries commands only** (trial with those lines deleted compiles): E01 (3 assertion lines),
  E14 (one `example`), E15 (one `#check`). Deleting the commands is not a heal by itself: the
  assertions guard a Targets theorem and would have to live in a module at L4; where they go is
  not measured here.
* **Carries declarations:** the 9 others. Move sets range from 2 declarations / 14 lines (E02)
  to 22 / 484 (E04).
* **E06 is a bookkeeping heal only.** Deleting the line removes a registered entry, but
  `PredictionEquivalence` keeps depending on `DigitalPhysicsBootstrap` through `BekensteinBound`
  (E05, then E16) and names two of its declarations.

## Per source module (`MODULE-CENSUS`)

What each source module names from above its own layer through any import, and the move set
that would make it free of upward dependencies altogether:

| Module | Named above its layer | Move |
|---|---|---|
| PVMIntegrationAxiomAudit (L1) | none in declarations; 1 Targets constant in commands | 0 |
| CechSetCohomology (L1) | `ProofKind` + instance | 2 / 14 |
| CybenkoLemma1 (L2) | `relu`, `relu_continuous` | 2 / 17 |
| NeuralApproximation (L2) | 6 NeuralVerification declarations | 22 / 484 |
| PredictionEquivalence (L2) | 4 BekensteinBound + 2 DigitalPhysicsBootstrap declarations | 6 / 65 |
| BornRuleFromBits (L2) | none | 0 |
| DensityOperator (L2) | none | 0 |
| EmergenceChain (L2) | 7 JacobsonDerivation declarations | 18 / 432 |
| NonlocalRealism (L2) | 4 BellTheorem declarations | 9 / 203 |
| ObjectivityBound (L2) | `bekensteinBound`, `bekensteinMaxStates` | 2 / 25 |
| RegionCapacity (L2) | 4 DirichletBox declarations + `bekensteinBound` | 9 / 219 |
| BandGap (L3) | none in declarations; Targets constants in one example | 0 |
| Spin10Model (L3) | none in declarations; one Targets constant in a `#check` | 0 |
| BekensteinBound (L3) | `landauerBound`, `landauerBound_pos` | 2 / 20 |

## The s917 edge in detail (pinned in `UpwardEdgeCensus.lean` §4)

* Deleting `import PhysProof.Physics.Quantum.DirichletBox` removes exactly one module from
  `RegionCapacity`'s environment, `DirichletBox` itself: its Mathlib imports are reachable
  otherwise.
* `RegionCapacity`'s kernel terms name 4 DirichletBox declarations: `DirichletEigenmode`
  (12 declarations of RegionCapacity name it), `DirichletEigenmode.freq_ge` (3), `sinMode` (7),
  `sinMode_abs_k` (4). The source references are the same plus the projection
  `DirichletEigenmode.k`. Trial T9 fails with unknown names that are exactly these declarations
  or cascades of RegionCapacity's own declarations (13 crossing, 28 cascade; no other class).
* Move set: 8 of DirichletBox's 9 declarations, 203 of its 207 declaration lines
  (`DirichletEigenmode`, `.freq_ge`, `const_of_hasDerivAt_zero`, `dirichlet_mode_quantized`,
  `dirichlet_mode_wavenumber_ge`, `sinMode`, `sinMode_abs_k`, `sin_deriv2`). Only
  `DirichletEigenmode.quantized` would stay behind. Extracting "the reusable resonator
  mathematics" is, as measured, moving the module.
* Three heals, each with zero blockers under the gate's layer model:
  * **sink DirichletBox** below Foundations: its imports are Mathlib and
    `PhysProof.Util.AssertPureKernel` only, so no new upward edge; its importers are the root
    `PhysProof.lean` and `RegionCapacity` (2 import lines to rewrite); no declaration name
    changes;
  * **lift RegionCapacity** to Physics: its only importer is the root;
  * **push down** the 8 declarations into a new lower module (the sink, minus one theorem).
* What remains after each heal (pinned in `UpwardEdgeCensus.lean` §4b, by re-running the module
  census and the edge set with the layer each heal assigns). `RegionCapacity` also names
  `bekensteinBound` (`Physics.Quantum.BekensteinBound`, L3), which it reaches through
  `ObjectivityBound`'s own registered edge (E12). Whether that use stays upward depends on the
  heal:
  * **sink** and **push-down**: `RegionCapacity` stays in Foundations (L2), so this one use stays
    upward. The residual is 1 declaration / 16 lines (`bekensteinBound`). The module table's
    9 / 219 is the total before any heal (the 8 DirichletBox declarations plus this one).
  * **lift**: `RegionCapacity` sits at L3 beside `BekensteinBound`, the use is lateral, and
    `RegionCapacity` names nothing above its layer (move set 0).
  * Under the sink and the lift the gate's upward-edge count goes from 16 to 15 (E13 removed, no
    edge added), and E12 stays registered under both. The push-down is not modelled (it creates
    a module); its residual for `RegionCapacity` is the sink's, because the 8 declarations it
    moves contain the 4 that `RegionCapacity` names.
* Not measured: references to the module path outside Lean (dashboard ids, docs, the atlas),
  and whether a resonator ODE belongs in `Analysis` or `Foundations` for reasons other than the
  gate.

## Controls

* **Synthetic pair** (`ControlPair.lean`, `controls/`): a three-module chain read as layers
  2 → 3 → 4, with uses in a statement, only in a proof, through a module two levels up, and in an
  `example` and a `#check`. The instrument's answer equals the one read off the files (pinned).
  Three mutant instruments are pinned to their wrong answers: types only misses `upFact` and
  `topConst`; target-module only misses `topConst`; no closure misses `upHelper`.
* **Mutant pins** (run in scratch, recorded in the receipt): replacing the control's pinned
  kernel crossing by the types-only answer, and the census's pinned RegionCapacity move set by
  the naive "only the 4 named declarations" (49 lines), each fails `#guard_msgs` on exactly that
  line. A third (repair round) replaces §4b's lift result by the earlier unqualified claim
  (`bekensteinBound` still above `RegionCapacity`'s layer, move 1/16): it fails on exactly those
  two lines (`none` and `move set 0/0` generated).
* **Mutant baseline:** dropping one edge from the baseline list makes the edge comparison throw
  (pinned error).
* **Trial harness:** T0a (unmodified copy of RegionCapacity) compiles; T0b (a false `example`
  appended to a copy of DensityOperator) fails at the appended line, so elaboration reaches the
  end of a copy.
* **Trials against the census** (§5, enforced): over the 12 failed trials, every unknown name is
  `crossing` (a census crossing declaration), `command-level` (E01, E14, E15), `cascade` (a
  declaration of the source module that failed in turn) or `namespace` (one `open`); none is
  `crossing-not-in-terms` or `unresolved`.

## What is checked, and by what

* **Elaborator and kernel:** that each trial copy compiles or fails (one file each, at the base
  sources against main's build).
* **`#guard_msgs` / `throwError` (enforced):** the layer table, the edge set, the per-edge
  summary, the RegionCapacity detail and its residual under each heal's layer assignment (§4b),
  the synthetic control and its mutants, and the trial classification.
* **This META code as written (trust base, not the kernel):** the closures, move sets, roots,
  line counts and the trial classifier.
* **Axioms:** the only theorems are the three toy `rfl` theorems of the controls (`upFact`,
  `lowA`, `lowB`); `#print axioms` reports none for each (pinned) and `assert_pure_kernel`
  guards them.

## Limitations

* Kernel terms and `.ilean` references do not see `open` of a namespace only the target
  provides (T10 shows one), notation or macros that expand to nothing from the target, options
  or attributes. Trials cover the source module, not its importers: downstream reliance is
  measured by the two scans only (E09: 26 modules, none names `HilbertSpaceQM`).
* A move set is a dependency closure, not a refactor: it does not check that the moved code
  compiles in its new place, and it counts declaration source ranges (docstrings included), not
  files.
* `rootDecl` groups auxiliary constants by name prefix and declaration ranges; auxiliary
  lemmas Lean generated inside the source module for a target declaration (for example
  `PhysProof.sinMode.congr_simp`) count as users.
* The trials' body-line deletions (T1b, T7b, T8b) are tied to base line numbers; the script
  refuses to run if those lines changed.
* Layering conventions beyond the gate (docs/ARCHITECTURE.md, dashboard paths) are not measured.
* §4b models a heal by reassigning one module's layer on the unchanged import graph; it does not
  rename modules or rewrite imports, and it does not model the push-down (a new module).

## Corrections to the live feed and the first commit message

Live-feed events and pushed commit messages are not rewritten; this list and the receipt's
`uncertainty` field correct them. The README and the pinned Lean output above were already right
except where the E14 row and the "what remains after each heal" bullet now say otherwise.

* Event `7a3fbf15` (first-pass discovery) said 6 edges carry real upward constants. The
  first-pass output had 9 (`upward-constants-cross`), so its categories summed to 13, not 16:
  9 + 1 redundant + 1 Mathlib-only + 5 with no crossing constant.
* Event `9b3054b3` (surprise) double-counted a PredictionEquivalence edge; event `f00883f1`
  corrected it.
* Event `13b2345d` (insight) said the `.ilean` instrument "predicted" the three commands-only
  edges. It was added after T7 and T8 had run and failed (T1's failure was predicted from reading
  the source), so this was a classification after the fact (scratch-file times, UTC-7: trial log
  00:21, first census with `.ilean` references 00:32). Its "9 failed trials" were the 9 failed
  trials that are not commands-only (T9-T17); the classifier covered all 12. And one unknown name
  of those 9 is outside the crossing set: T10's `open PhysProof.Awareness` (class `namespace`).
* Event `990c5561` (explain) said DirichletBox imports only Mathlib. It imports Mathlib and
  `PhysProof.Util.AssertPureKernel` (L0); the conclusion (no import above L2) stands.
* Event `d3241c44` (pattern) called E08's crossing constants "C*-module instances": they are two
  classes (`CStarModule`, `CommCStarAlgebra`) and two instances.
* Event `bd40cbf2` (calibration) listed `bekensteinBound` as remaining after the three heals
  without saying that under the lift the use is lateral (see §4b above).
* Commit `0ab23d655` said four of the 16 lines "carry nothing (one redundant, three whose deletion
  compiles)". E08's line does carry 4 Mathlib constants into the kernel terms; elaboration finds
  substitutes without it (T5c). The E08 row above states it precisely.

## Side observation (not acted on)

`BornRuleFromBits`' module docstring says the file "depends on HilbertSpaceQM.lean for the
quantum mechanics infrastructure". No HilbertSpaceQM declaration crosses the edge and the file
compiles without the import (T5c). Its "Bridge 2" theorem already carries an honesty note that
it is `rfl` and not the projection statement.

## Reproduce (from the worktree root)

```
C=/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh
D=META/s1062-w4-upward-edge-census
$C $PWD $D/EdgeScanner.lean --olean
for f in CtrlTop CtrlUpper CtrlLower; do $C $PWD $D/controls/$f.lean --olean; done
$C $PWD $D/ControlPair.lean
python3 $D/heal-trial.py          # rewrites trials.json and trials/*.out
$C $PWD $D/UpwardEdgeCensus.lean > $D/census.out
```
