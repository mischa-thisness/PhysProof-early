# s1062: the s919 degenerate and model witnesses, re-run on Lean 4.36-rc2

**Task:** `claude-s919-degenerate-witness-reverify-v436-2026-11-16` (session 1062, Claude Code
worker (Opus 5.5)).
**Informs decision:** `s919-degenerate-restatement-queue` (open;
`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`), whose falsifier reads "a
restated axiom is again provable as typed (re-run the scout probe) or false". The RQ-3 control
below bears on item RQ-3 (`s919-restate-typecheck-sound`) of
`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`.
**Kind:** META evidence. No in-tree statement, register entry, axiom, sorry or count changes.
Root import: none.

## The question

`PhysProof/Axioms/DegenerateStatements.lean` labels nine axioms `DEGENERATE STATEMENT (s919)`
and cites, for each, a kernel-checked witness under `META/s919-scope/axiom-sweep/`. The s919
digest also cites "consistent by construction" models there. Every receipt that names those
probes records toolchain `v4.30.0-rc1`; `lean-toolchain` has been `v4.36.0-rc2` since
`1e3df27e6`, and no lean436 package re-ran them. Do the witnesses still prove the exact current
types?

**Answer: yes, for every covered entry.** Nine of the eleven target probes compile byte for byte
unchanged on `v4.36.0-rc2` against main's build (`d1e7780fc`), with the axiom closures s919
recorded. The other two fail for toolchain and repair reasons, not mathematical ones, and compile
after minimal ports (diffs recorded). The six register entries this job covers are still axioms,
and each is inhabited by its s919 witness at its exact current type in both directions.

Excluded by assignment: `transferMatrix_spectral_square_root_exists` (`TransferSqrtProvable`, its
own job) and the two Haag-Kastler entries (`HKTrivialNet`, decision `s1060-hasmassgap-yes1-yes2`).

## Layout

| path | what |
|---|---|
| `verbatim/<group>/<File>.lean` | byte-identical copies (sha256 equal to the originals, see `receipt.json`) of the 11 target probes, plus the 6 `*-verify` siblings that in-tree docstrings cite for the same entries |
| `ported/<group>/<File>.lean`, `.diff` | the two minimal ports and their unified diffs against `verbatim/` |
| `ExactTypeBothWays.lean` | exact-type checks of 9 axiom/witness pairs, meta level and term level, both directions |
| `RQ3ClosedConstControl.lean` | the RQ-3 control (new theorems, pure kernel, guarded) |
| `controls/` | three mutants that must fail and their passing twins |
| `sigdiff.py` | read-only signature comparison between the s919 commit `e844da3bc` and the current tree |
| `receipt.json` | commands, exit codes, output tails, closures, hashes |

## Results, probe by probe

`rc` is `lean-check.sh`'s exit code on `v4.36.0-rc2`. "Same closures" means every
`#print axioms` line matches the AXIOMS line of `META/s919-scope/axiom-sweep/DIGEST.md`.

| probe (s919 path under `axiom-sweep/`) | entry it witnesses | verbatim rc | result |
|---|---|---|---|
| `lie-gut/ClassificationRecheck` | `compact_simple_classification` (DEGENERATE) | 0 | same closure, kernel three |
| `targets-meta/MetatheoryModels` | `typeCheck_sound` (DEGENERATE); `IsDefEq` family and adapter axioms (models) | 0 | same closures; `typeCheck_sound_free` is `[propext, IsDefEq]`, `IsDefEq` being the judgement its type mentions |
| `targets-meta/CPWEncodingModels` | `cubitt_perez_wolf_encoding` (+ computable) models | **1** | `open private` unparsed; ported (1 import line), then rc 0, same closures except one (finding 2) |
| `targets-meta/SheafFalsifiers` | the two falsifier schemas (models) | 0 | same: no axioms |
| `qft-axioms/ForwardTubeDegenerate` | `wightman_forward_tube_analyticity_axiom` (DEGENERATE) | 0 | same, kernel three |
| `qft-axioms/OSHamiltonianDegenerate` | `OSHamiltonian_axiom` (DEGENERATE) | 0 | same, kernel three |
| `qft-axioms/ThermoLimitCollapse` | both thermodynamic-limit axioms (DEGENERATE) | 0 | same, kernel three |
| `qft-axioms/CPTJostHypothesisFree` | `wightman_reconstruction_antiunitary_axiom` (hypothesis decorative) | 0 | same, kernel three |
| `gauge-positive/GaugeCarrierRepairs` | `gribov_no_global_gauge_axiom` (model), gauge carriers | **1** | `open private` unparsed and the Finding B counter-model is no longer a `PrincipalBundle`; ported, then rc 0, same closures |
| `gauge-positive/GaugePlaceholders` | the two smoothness placeholders (models) | 0 | same |
| `qd-pregeo/OpaquePropAxioms` | three opaque-Prop axioms (models) | 0 | same: `opaqueInfo` with value `default`, not unfolded |

The six `*-verify` siblings cited by in-tree docstrings (`ClassificationAdversarial`,
`TypeCheckSoundIndependent`, `ForwardTubeVerify`, `OSHamiltonianDegenerateRecopy`,
`ThermoClusterRecheck`, `ThermoTemperednessVerify`) also compile verbatim (rc 0). Every
closure these six siblings print lies within `propext`, `Classical.choice`, `Quot.sound`,
except two whose statements mention a project axiom: `lieDim_G_independent` (its type uses
`lieDim`, defined from `compact_simple_classification`) and `typeCheck_sound_verbatim` (its type
mentions `IsDefEq`).

Across all files, 81 declarations print a closure (`receipt.json`, key `axioms`). The 22 that go
beyond the kernel three do so by design, each as s919 recorded: the opaque judgement
`IsDefEq` in `typeCheck_sound_free` and `typeCheck_sound_verbatim` (their types mention it);
`IsDefEq` and `IsDefEq.closedN'` in `isDefEq_TConst_yields_false` (the s919 refutation uses
that axiom on purpose); the three CPW axioms in `cpw_axiom_is_coHalting_reduction` (a
consequence of the axioms, not a model); each placeholder and opaque-Prop axiom printed for
itself (`GaugePlaceholders`, `OpaquePropAxioms`); the opaque smoothness placeholder
`LieAlgValued1FormIsSmooth.placeholder` (model `True`, per s919) in twelve declarations of the
ported `GaugeCarrierRepairs` file, two of which (Finding C) also use
`gribov_no_global_gauge_axiom`; and
`compact_simple_classification` in `lieDim_G_independent`. No witness for one of the six covered
DEGENERATE entries uses the axiom it witnesses.

Apart from the two failing verbatim copies above, every file compiles with no errors and these
warnings only: unused `module` tactic (ClassificationRecheck:70, ClassificationAdversarial:70),
two unused `simp` arguments (ported GaugeCarrierRepairs), deprecated `if_false`
(ForwardTubeVerify:109).

## The two ports

* **`ported/targets-meta/CPWEncodingModels.lean`** (3 lines added: the import and a two-line
  comment; none removed): adds `import Batteries.Tactic.OpenPrivate`. `open private … from …` is
  Batteries syntax, and the probe's import no longer reaches that module.
* **`ported/gauge-positive/GaugeCarrierRepairs.lean`** (40 lines added, 19 of them code and 21
  comments; 10 removed; each change marked `s1062 port`):
  1. the same import;
  2. `PrincipalBundle` gained the field `division_continuous` in the s919 repair of the refuted
     `gaugeElement_inv_continuous_axiom`. The Finding B counter-model fails that field (the tree
     proves it for its own copy, `GaugeInvRefutation.cexBundle_not_hasContinuousDivision`), so
     `PB`, `f`, `no_left_inverse` and `no_group_with_comp` are retargeted to the tree's frozen s918
     field set `GaugeInvRefutation.PrincipalBundleWithoutDivision` /
     `GaugeTransformationWithoutDivision`, which the tree states is the old structure verbatim
     (`principalBundleEquiv`). `not_admissible_concrete` moves to `probeUnitBundle` (the same
     discrete, non-abelian `Perm ℚ` acting on itself over a point);
  3. `show T from e` now elaborates to a `have`, which the `group` tactic cannot see through, so
     three `group` calls became explicit identities on `Equiv.Perm ℚ` (the tree's own copy does
     the same).

## Exact types, both ways (`ExactTypeBothWays.lean`)

For each pair (axiom `A`, witness `W`) the file checks, and fails the build otherwise:
`A` is still an `axiom`; same universe arity; the stored types are definitionally equal
(`Meta.isDefEq`) and alpha-equivalent (`Expr ==`, binder names ignored), or alpha-equivalent
after clearing the `let`/`have` flag (reported separately); `example : type_of% @A := @W`; and
`example : type_of% @W := @A`.

| axiom | witness | result |
|---|---|---|
| `compact_simple_classification` (universe `u_1`) | `S919LieGutCSC.compact_simple_classification_as_stated` | alpha-equivalent, defeq, both directions |
| `Metatheory.typeCheck_sound` | `S919.TargetsMeta.typeCheck_sound_free` | same |
| `wightman_forward_tube_analyticity_axiom` (`u_1, u_2`) | `S919QFT.wightman_forward_tube_analyticity_provable` | same |
| `ReflPos.OSHamiltonian_axiom` (data) | `S919QFT.osHamiltonian_model` | same |
| `Constructive.mathlib_debt_limit_cluster_decomposition` | `S919QFT.cluster_decomposition_provable` | same |
| `Constructive.mathlib_debt_limit_temperedness` | `S919QFT.temperedness_provable` | defeq, both directions; alpha-equivalent **only up to the `let`/`have` flag** on the binders `e`, `x`, `y`, `y'` |
| `cubitt_perez_wolf_encoding` (data, model) | `S919.TargetsMeta.cpwEncodingModel` | alpha-equivalent, defeq, both directions |
| `correspondence_falsifier_specified_to_H1` (model) | `S919.TargetsMeta.falsifier1Model` | same |
| `correspondence_falsifier_axiom_discharged_to_H2` (model) | `S919.TargetsMeta.falsifier2Model` | same |

The temperedness witness is declared as `theorem … : type_of% @A`, so its type's source is the
axiom's type. The difference arises while Lean 4.36 elaborates and adds that theorem: its stored
type has `have`-style (non-dependent) `let` binders where the axiom's stored type has ordinary
`let` (the type printed in `M3WrongWitnessPair`'s error shows the `have`s).
The term-level checks pass in both directions, and the kernel treats the two as definitionally
equal. A checker self-test feeds the swapped pair (cluster axiom, temperedness witness) and must
see "different" at all three levels; it does. The file also checks the reverse direction of
s919's abstraction fidelity: each conjunct of `IsDefEqTheory IsDefEq` and of
`AdapterTheory AgreesWithLean4Lean WFEnv OnCtx` inhabits the corresponding live axiom's type.

**No statement drift since s919.** `sigdiff.py e844da3bc` (the s919 relabel commit) reports the
source text of every covered axiom's signature unchanged, together with `HasDynkinType`,
`WightmanForwardTubeProperty`, `ConnectionForm`, the `IsDefEq` family, the CPW and falsifier
axioms, and `gribov_no_global_gauge_axiom`. The work item feared ConnectionForm drift (it named
s927). `git diff e844da3bc d1e7780fc -- PhysProof/Geometry/FiberBundle/Connection.lean`
changes only imports, citations and comments; the s927-era commits that mention
`ConnectionForm` add new modules beside it and leave the structure unchanged. Accordingly
`connectionForm_subsingleton` still has a kernel-three closure.

## RQ-3 control (`RQ3ClosedConstControl.lean`, namespace `PhysProof.S1062Reverify.RQ3`)

s919's `isDefEq_TConst_yields_false` shows that `IsDefEq.closedN'` plus Lean4Lean's T-CONST rule
derive `False` over PhysProof's unrestricted `VEnv`, because `openConstEnv`
(`MetatheoryModels.lean:110`) declares a constant of type `bvar 0`. That refutation is RQ-3's
reason for adding well-formedness hypotheses before `IsDefEq` becomes an inductive. The control
shows, in the s919 model, that restricting T-CONST to constants whose declared type is closed
removes the contradiction (a joint model exists), and that dropping the restriction restores it
for every relation satisfying the abstraction.
"T-CONST" is the s919 restriction: zero universe parameters, empty level list.

| declaration | statement | closure |
|---|---|---|
| `closedRel_TConstClosedTypes` | `closedRel` (`MetatheoryModels.lean:81`) satisfies T-CONST for every constant whose type is `Closed 0` | none |
| `closedRel_TConst_of_constTypesClosed` | the same for every constant of any environment whose constant types are all closed (`ConstTypesClosed env`) | none |
| `wf_TConst_joint_model` | `IsDefEqTheory closedRel ∧ TConstClosedTypes closedRel` | kernel three |
| `openConstEnv_not_constTypesClosed` | `openConstEnv` is not `ConstTypesClosed` | `propext` |
| `closedRel_not_TConstUnrestricted` | `closedRel` violates unrestricted T-CONST (at `openConstEnv`) | `propext` |
| `TConstUnrestricted_incompatible` | no `R` with `IsDefEqTheory R` satisfies unrestricted T-CONST (s919's refutation, restated) | `propext` |
| `closedConstEnv_constTypesClosed` | the environment in which every name is a constant of type `sort 0` (the shape of `openConstEnv`, with a closed type) is `ConstTypesClosed` | `propext` |
| `empty_not_TConstClosedTypes` | s919's empty model fails the restricted rule, so the rule has content | none |

Plus four definitions (`TConstUnrestricted`, `TConstClosedTypes`, `ConstTypesClosed`,
`closedConstEnv`), each with no axioms. Every declaration carries `#print axioms` and
`assert_pure_kernel`.

## Negative controls (`controls/`)

| mutant (must fail) | change | observed | twin (must pass) |
|---|---|---|---|
| `M1DropClosedHyp` | `closedRel_TConstClosedTypes` without its `Closed 0` hypothesis; the main file proves this statement false | rc 1, `unsolved goals … ⊢ ci.type.Closed (List.length ctx)` | `M1DropClosedHypTwin`, rc 0 |
| `M2EmptyJointModel` | the joint model with s919's empty relation in place of `closedRel`; the main file proves the second conjunct false | rc 1, `unsolved goals … ⊢ False` | `M2EmptyJointModelTwin`, rc 0 |
| `M3WrongWitnessPair` | temperedness witness offered for the cluster axiom (same hypotheses, different conclusion) | rc 1, `Type mismatch` | `M3WrongWitnessPairTwin`, rc 0 |

M1 and M2 fail at the goal their false claim leaves open, not on a type error. M3 is a type error
because a type mismatch is exactly what it tests.

## Findings for Mischa (records only; nothing was edited)

1. **The six covered DEGENERATE labels are current on 4.36.** Each axiom is still an axiom with
   its s919 signature text, and its s919 witness proves its exact current type without it. No
   restatement has happened, so the decision's falsifier ("a restated axiom is again provable")
   has nothing to re-test yet. The decision also asks whether to land the META witnesses as
   in-tree pinned theorems (count-moving, so Mischa's call). For the six covered entries the
   witnesses compile unchanged on the current toolchain, so toolchain drift does not stand in
   the way of that option; this package lands nothing.
2. **`finite_lattice_gap_decidable_axiom` is no longer an axiom.** It is now a private theorem
   (`SpectralGapUndecidability.lean:1704`), and `finite_lattice_gap_decidable`'s closure is the
   kernel three; s919 recorded the private axiom in it. The DIGEST's CONSISTENT_GENUINE entry
   for it is out of date (superseded by a proof).
3. **GaugeCarrierRepairs is partly superseded in-tree.** Its Finding B (the counter-model has no
   gauge group) now concerns only the frozen s918 field set; the tree carries the successor
   (`division_hypothesis_is_necessary`), and the orbit-carrier half is moot since
   `gaugeElement_inv_continuous_axiom` was retired. Finding C (the Gribov axiom pins the opaque
   admissibility predicate to `False` at every non-abelian `G`) is unchanged, with the same
   closure.
4. **Stale prose in the register.** `DegenerateStatements.lean`'s module header says "Eleven
   axioms", while its list, its NARRATIVE and `degenerateStatementCount = 9` (by `rfl`) say nine.
5. **Toolchain traps for anyone re-running old probes.** `open private` needs
   `import Batteries.Tactic.OpenPrivate`; `show T from e` is now a `have`, which defeats `group`;
   theorem types are stored with `have`-style `let` binders, so a structural (`==`) exact-type
   check against an axiom can report a spurious difference that `isDefEq` does not.
6. **A docstring imprecision in the s919 probe (META, not in-tree).** `openConstEnv`'s docstring
   (`MetatheoryModels.lean:108`) says "an environment with one constant", but its definition maps
   every name to a constant of type `bvar 0`. The refutation only uses the name `` `x ``, so the
   result is unaffected. This package's closed counterpart is named `closedConstEnv` and
   documented as "every name a constant".

## What is NOT proved

* Nothing about the excluded entries (`transferMatrix_spectral_square_root_exists`,
  `borchers_wightman_hk_net`, `borchers_wightman_hk_gap_transfer`).
* A data model (`osHamiltonian_model`, `cpwEncodingModel`, the falsifier models) shows only that
  the axiom's type is inhabited. It says nothing about which inhabitant the axiom names.
* The RQ-3 control is about the stated axiom shapes and one typing rule, at zero universe
  parameters and the empty level list. `closedRel` is not a model of Lean4Lean's typing judgement.
  Lean4Lean's environment well-formedness asks more than closed constant types. The other typing
  rules are not checked against `closedRel`.
* "Same closures" is checked against the DIGEST's AXIOMS lines, which do not list every
  declaration. For `GaugeCarrierRepairs` the comparison uses the DIGEST and `gauge-positive/NOTES.md`.
* The checks run against main's build at `d1e7780fc` through `lean-check.sh`. They are sound only
  while main's oleans match that commit (the script's own caveat). They were first run on
  2026-11-15 and re-run in full, from the committed files, on 2026-11-18 with main still at
  `d1e7780fc`; `receipt.json` carries the outputs of the 2026-11-18 run.

## Reproduce

From the worktree root, with `LC=/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh`:

```
$LC <worktree> META/s1062-degenerate-witness-reverify/verbatim/<group>/<File>.lean [--olean]
$LC <worktree> META/s1062-degenerate-witness-reverify/ported/<group>/<File>.lean [--olean]
$LC <worktree> META/s1062-degenerate-witness-reverify/RQ3ClosedConstControl.lean --olean
$LC <worktree> META/s1062-degenerate-witness-reverify/ExactTypeBothWays.lean
$LC <worktree> META/s1062-degenerate-witness-reverify/controls/<file>.lean
(cd <checkout> && python3 META/s1062-degenerate-witness-reverify/sigdiff.py e844da3bc)
```

`ExactTypeBothWays.lean` imports seven verbatim/ported modules, and the controls import
`RQ3ClosedConstControl` or `ThermoLimitCollapse`. Check each imported module with `--olean`
first. `receipt.json` lists the exact order used.

## Live feed note

The `figure` event auto-attached to this job's `proved` event
(`4f42c488-2f5f-46e1-997d-5fbe664d3181`) carries the caption "this pushes the boundary of what has
been rigorously proved". That is the template default, not a claim of this work: this job
re-verifies existing witnesses on a new toolchain and adds one narrow control. A follow-up
`discovery` event records the correction. That `proved` event (2026-11-15) preceded the
2026-11-18 re-run and the prose fixes recorded in `receipt.json` (`revision_note`); the
re-run changed no result.
