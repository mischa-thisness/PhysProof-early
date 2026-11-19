# s1062 wave 4: what landing the s919 degenerate witnesses would move (dry run)

**Task:** `claude-w4-degenerate-witness-landing-impact-2026-11-19` (session 1062, Claude Code
worker (Opus 5.5)), base `2bba46ffd`, toolchain `leanprover/lean4:v4.36.0-rc2`.
**Informs decision:** `s919-degenerate-restatement-queue` (open;
`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`). Its last clause asks the owner
"whether to land the nine META witnesses as in-tree pinned theorems (count-moving)".
**Kind:** META evidence, a dry run. No in-tree statement, register entry, axiom, sorry, record
or count changes. Root import: none.
**Which nine.** The decision's nine s919 witnesses are not the register's nine entries today.
Two of the s919 nine, the GUT inclusions `inclSU5_Spin10` and `inclPS_Spin10` (RQ-2), already
left the register on 2026-11-14 (D2), when they became concrete definitions
(`DegenerateStatements.lean:65-67`; `assert_axiom_retired` at `PhysProof.lean:1937-1938`). So
seven s919 witnesses remain open, and they are the seven studied here. The register's other two
entries, the Haag-Kastler bridge axioms, were registered on 2026-11-12 and were never s919
witnesses.
**Excluded by assignment:** those two Haag-Kastler entries, `borchers_wightman_hk_net` and
`borchers_wightman_hk_gap_transfer`, which belong to decision `s1060-hasmassgap-yes1-yes2`. The
other seven entries of `degenerateStatementItems` are called `L` below.
**Path note:** the work item suggested `META/s1064-degenerate-landing-impact/`; the assignment
owns `META/s1062-w4-degenerate-landing-impact/`, which is used.

## Two readings of "land"

* **A, additive.** Each witness lands as a new theorem beside its axiom, pinned with
  `assert_pure_kernel`. This is the draft in
  `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §1 (`compact_simple_classification_as_stated`,
  `typeCheck_sound_free`, ...). The axioms stay.
* **B, retirement.** Each axiom of `L` becomes a theorem with the same name and type (a `def`
  for the data axiom `OSHamiltonian_axiom`, whose type is not a proposition; the real twin
  here is a `def` too), proved by its witness. This is the repository's existing pattern for an
  axiom that became provable
  (`PhysProof.lean:1469-1471` and `:1673-1675`: `assert_axiom_retired`, `assert_no_sorry`,
  `assert_pure_kernel` on the kept name).

## Answer

**Reading A moves almost nothing.** No existing declaration's closure, no headline pin, axiom
count, stratifier level or `.sorry-db` evidence changes, because every axiom stays. What grows
is the number of declarations. Six of the seven witnesses are pure kernel. The
`typeCheck_sound` witness rests on `IsDefEq` (next bullet), so under A the census impure count
and `IsDefEq`'s carrier set each grow by at least one: by exactly one if only that witness
lands, since it needs no supporting declaration. Two corrections to the §1 draft:

* The `.sorry-db` done count does not grow. `scripts/sorry-scan.sh` creates entries only for
  declarations scanned with a `sorry` token (lines 444-494) and marks an entry done only when
  that sorry disappears. A theorem written sorry-free never enters `.sorry-db`, so the draft's
  "adds 9 or more genuine theorems to the done count" does not apply to that count. This comes
  from reading the script; it was not run.
* One drafted pin cannot pass. `typeCheck_sound`'s statement names `HasType`, which is built on
  the project axiom `PhysProof.Metatheory.IsDefEq`. So every proof of that type rests on
  `IsDefEq`: the s919 witness (`[propext, IsDefEq]`, cited) and the twin proved here
  (`RealTwins.typeCheckSoundLanded`, `#print axioms` in `census.out`) both do.
  `assert_pure_kernel` on it fails (control C4). The other six types can take the pin.

**Reading B moves the following.** Each number comes from `impact.json`, and the last column
says how it was obtained.

| count | today | after B | how measured |
|---|---|---|---|
| project axioms in the environment (`allLiveAxiomCount_eq`) | 91 | 84 | kernel census (`PROJECT_AXIOMS`, `LEDGER`) |
| project declarations whose closure contains a member of `L` | 43 | 0 | table-free walk, equal to `collectAxioms` |
| ... of which become pure kernel | | 29 | walk minus `L` (landing arithmetic) |
| ... of which keep another project axiom | | 14 | same |
| project constants pure / impure (79215 scanned) | 78592 / 623 | 78627 / 588, over today's 79215 constants (footnote 1) | same; +35 = 29 dependents + 6 retired axioms with an empty type closure |
| headline ledger: pure vs axiom-resting lines | 17 / 9 | 19 / 7 | `HEADLINE` rows vs the pins |
| distinct axioms under the 26 headlines | 6 | 3 | same |
| headline ledger lines that fail until edited | | 9 of 9 axiom-resting lines, 2 of 3 negative controls | footprint check order in `PhysProof/Util/HeadlineScope.lean:265-308` |
| `.sorry-db` `proof_evidence_status` pure-kernel-census / non-kernel-axioms | 536 / 168 | 552 / 152 | join on 28 rows; every row's cached evidence equals the walk |
| `.sorry-db` done (genuine + specified + axiom_discharged) | 650 | 650, or 651 if the stale `theorem compact_simple_classification` row (provenance `axiomatized`) is reclassified as genuine or specified | `sorry-scan.sh` provenance rule; prediction, not run |
| stratifier `by_level` | 2:20, 3:5, 4:65, 5:1 | 2:17, 3:1, 4:65, 5:1 | `scripts/axiom-stratification.py` functions with `L` removed |
| stratifier `avg_axiom_level` | 3.52 | 3.60 | same (rises: the removed axioms sit at levels 2 and 3) |
| node trust: average / at level ≤ 1 / at level ≥ 3 | 1.64 / 535 / 97 | 1.62 / 543 / 92 | same; 8 of 653 nodes change level |
| `degenerateStatementCount` | 9 | 2 if the seven leave the register on retirement, as its docstring says they do | register rule (`DegenerateStatements.lean:55-59`) |
| `unlistedLiveAxiomCount_eq` / category lengths (QFT, Lie-GUT, metatheory) | 20 / 3, 2, 11 | 15 / 0, 1, 10 | `LEDGER` rows |
| `activeMathlibDebtCount_eq` / `retiredMathlibDebtCount_eq` | 14 / 29 | 12 / 31 | `LEDGER` rows, retirement convention of `MathLibDebt.lean:2069` |

Footnote 1. The after-B census holds the constant set fixed at today's 79215 and only
recomputes their closures. A retirement also lands each witness's proof and any supporting
declarations it needs (one-liners for `typeCheck_sound` and `OSHamiltonian_axiom`; up to the 59
declarations of the transfer-matrix port, below). Those add further constants, so the pure count
after B is at least 78627, not exactly 78627. The added constants are not counted here. The
impure count stays 588 only if every added constant is pure. A supporting declaration that a
witness's proof uses has its closure inside the witness's closure, and the cited closures of the
six members of `L` other than `typeCheck_sound` use nothing beyond the standard three, so for
those the condition holds. A retired `typeCheck_sound` itself rests on `IsDefEq` and is one of
the 588; its proof needs no supporting declaration.

Under B, the root build gate `assert_live_axiom_inventory_matches_env` (`PhysProof.lean:1943`,
defined at `PhysProof/Axioms/LiveAxiomInventory.lean:509`) fails until the inventory lists are
edited: it requires every name in `activeMathlibDebtItems` and `unlistedLiveAxiomItems` to be a
live axiom, and `allLiveAxiomItems` to have exactly as many entries as the environment has
project axioms. Seven in-tree count theorems would also have to change with the ledgers:
`allLiveAxiomCount_eq` (91 to 84), `unlistedLiveAxiomCount_eq` (20 to 15),
`unlistedLiveAxiomItems_category_lengths`, `degenerateStatementItems_stratum_counts` (9/4/0/5
to 2/2/0/0 if the seven leave the register; both HK entries are in `activeMathlibDebtItems`), in
`PhysProof/Axioms/LiveAxiomInventory.lean`, and `activeMathlibDebtCount_eq`,
`retiredMathlibDebtItems_length` and `retiredMathlibDebtCount_eq` in `MathLibDebt.lean`. So would
the examples `degenerateStatementCount = 9` (`DegenerateStatements.lean:103`) and
`"OSHamiltonian_axiom" ∈ unlistedLiveAxiomItems` (`LiveAxiomInventory.lean:349`). These are
read from the source; the build was not run on an edited tree.

The baseline numbers were checked as well. The recomputed `by_level`, trust statistics and axiom
count equal the cached `.axiom-stratification.json`. The census impure count, 623, equals the
cached `.axiom-closure-census.json` (generated 2026-11-16). That census's carriers for each axiom
of `L` equal the walk's dependents plus the axiom itself.

**What these moves do not mean.** None of them records new mathematics. A dependent becomes pure
kernel only because the axiom it used was provable as stated. The headline split moving from
17/9 to 19/7 would read as progress and is not.

The two headlines that become pure kernel are `yang_mills_existence_and_mass_gap` and
`Constructive.transferMatrix_positive_unconditional`, both graded `toy_model`. After B, the
build's footprint gate no longer stands in the way of a `whole` grade on either. For the
transfer-matrix line, which `.sorry-db` classes as `genuine`, the proof-kind gate C2 of
`scripts/headline-scope-check.py` would not object either. For the Yang-Mills line, C2 would
object (proof kind `specified`), but that script is report-only and nothing gates on it. Their
grades would rest on review alone.

## What the kernel checked (`LandingImpactCensus.lean`, one `run_cmd`)

* **Register.** `PhysProof.Axioms.degenerateStatementItems` is evaluated in the environment.
  It has 9 entries and `degenerateStatementCount = 9`, at `DegenerateStatements.lean:60`, `:99`
  and `:103`. Both HK names are among them. Each of the seven other names resolves to exactly
  one `axiom` declared in a `PhysProof` module, and no other project constant shares its last
  name component (no `HOMONYM` row). The file fails otherwise.
* **Walk.** The graph has 82966 nodes, 621816 edges and 126 seeds. The nodes are every constant
  outside the upstream libraries, including the 79215 project constants. The edges are those of
  `Lean.CollectAxioms.collect` (type, value, the constructors of an inductive), reversed. It is
  searched backwards from every safe non-standard axiom. It never reads the exported per-module
  axiom tables.
* **Cross-check.** On all 82966 nodes the walk equals `collectAxioms` minus the standard three:
  **0 mismatches**. For each axiom of `L`, the dependents found by the walk equal the dependents
  found by `collectAxioms` (`REACH` rows).
* **Planted control** (the file fails if any part fails).
  * The walk reaches every user of the planted axiom: through a value, through a constructor's
    type only (`PlantedCarrier`), and through the inductive alone (`plantedUse`). It does not
    reach `plantedFree`.
  * On this file's constants the walk equals `collectAxioms`.
  * The mutant walk without the inductive-to-constructor edge misses `PlantedCarrier`,
    `plantedUse` and `PlantedCarrier.ctorIdx` (`PLANTED` row).
  * The landed twin chain (`Landed.*`, the same chain over a proof) has exactly the closure that
    "walk minus the planted axiom" predicts.
* **Real twins.** `RealTwins.typeCheckSoundLanded` proves `type_of% @typeCheck_sound`, and its
  closure is `[IsDefEq]` beyond `propext`. `RealTwins.osHamiltonianLanded` inhabits
  `type_of% @OSHamiltonian_axiom` and needs nothing beyond the standard three. Both equal the
  landing arithmetic's prediction (`TWIN` rows). So the arithmetic is checked on two members of
  `L`: one whose type closure is empty, and the only one whose type closure is not.

### The seven axioms

| register entry | declared in | sort | type closure | dependents | witness (cited) | witness closure beyond the standard three |
|---|---|---|---|---|---|---|
| `compact_simple_classification` | `Algebra.LieGroup.CompactSimple` | prop | none | 33 | `PhysProof.S919LieGutCSC.compact_simple_classification_as_stated` | none |
| `Metatheory.typeCheck_sound` | `Foundations.Metatheory.Soundness` | prop | `Metatheory.IsDefEq` | 0 | `S919.TargetsMeta.typeCheck_sound_free` | `Metatheory.IsDefEq` |
| `Constructive.transferMatrix_spectral_square_root_exists` | `Physics.QFT.Constructive.TransferMatrix` | prop | none | 1 | `PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_proved` | none |
| `wightman_forward_tube_analyticity_axiom` | `Physics.QFT.Axioms.CPTTheorem` | prop | none | 3 | `S919QFT.wightman_forward_tube_analyticity_provable` | none |
| `ReflPos.OSHamiltonian_axiom` | `Analysis.FunctionalIntegral.ReflectionPositivity` | data | none | 2 | `S919QFT.osHamiltonian_model` | none |
| `Constructive.mathlib_debt_limit_cluster_decomposition` | `Physics.QFT.Constructive.ThermodynamicLimit` | prop | none | 4 | `S919QFT.cluster_decomposition_provable` | none |
| `Constructive.mathlib_debt_limit_temperedness` | `Physics.QFT.Constructive.ThermodynamicLimit` | prop | none | 4 | `S919QFT.temperedness_provable` | none |

(Names drop the leading `PhysProof.`. The thermodynamic-limit axioms share all four dependents.)

For `transferMatrix_spectral_square_root_exists` the witness column names the s1062 port, not
the s919 witness. The sibling receipt `META/s1062-transfer-sqrt-reverify/receipt.json` records
that the s919 file `META/s919-scope/axiom-sweep/lattice-transfer/TransferSqrtProvable.lean`,
which the register still cites, no longer compiles on Lean 4.36.0-rc2 (errors at its lines 75
and 250, so its closures contain `sorryAx`). A landing of this entry, under either reading,
therefore means landing the port `META/s1062-transfer-sqrt-reverify/TransferSqrtWitness.lean` (namespace
`PhysProof.S1062TransferSqrt`; 59 declarations by a text count, 16 of them examples), or the
part of it the witness uses. The other six witnesses are the s919 witnesses themselves: their
five s919 source files compile verbatim on Lean 4.36.0-rc2 in
`META/s1062-degenerate-witness-reverify/` (exit 0, per its receipt).

The witness closures are **cited**, from `META/s1062-degenerate-witness-reverify/receipt.json`
and `META/s1062-transfer-sqrt-reverify/receipt.json` (both at base `d1e7780fc`, same toolchain).
`join.py` checks that each cited closure lies inside the axiom's type closure as computed here.
This is the condition under which "walk minus `L`" is the exact post-landing closure.
`git diff d1e7780fc 2bba46ffd` is empty on the six declaring files and on the register. Between
those commits the only modified file under `PhysProof/` is `Validation/Omnibus.lean`; the other
55 changes are new files. So those runs concern the same statements.

### The 43 dependents

**Become pure kernel under B (29).** In namespace `PhysProof`:
`Constructive.constructInfiniteVolumeLimit`, `Constructive.thermodynamic_limit_exists_unconditional`,
`Constructive.thermodynamic_limit_preserves_OS_unconditional`,
`Constructive.thermodynamic_limit_preserves_gap_unconditional`,
`Constructive.transferMatrix_positive_unconditional`, `OS_Hamiltonian`, `ReflPos.OSHamiltonian`,
`constructive_yang_mills_existence_unbounded_action_yields_false`, `grand_unified_proof_spin10`,
`grand_unified_proof_su5`, `lattice_to_wightman`, `lieDim`, `lieDim_pos`, `mass_gap_universality`,
`os_reconstruction_with_mass_gap`, `yangMillsFieldContent`, `yangMillsFieldContent_decidableEq`,
`yangMillsFieldContent_fintype`, `yang_mills_3d_mass_gap`, `yang_mills_existence_and_mass_gap`,
`yang_mills_it_from_bit`, `yang_mills_it_from_bit_of_hasMassGap`, `ym_wightman_from_os`, plus six
compiler-generated `match_1_*` auxiliaries of the `_unconditional` GUT and universality theorems.

**Keep another project axiom (14).**

| declaration | closure today | closure after B |
|---|---|---|
| `constructive_yang_mills_existence_axiom` (an axiom outside `L`; its type mentions `yangMillsFieldContent G = Fin 4 × Fin (lieDim G)`) | `compact_simple_classification`, itself | itself |
| `yang_mills_existence_and_mass_gap_unconditional`, `grand_unified_proof_su5_unconditional`, `grand_unified_proof_spin10_unconditional`, `mass_gap_universality_unconditional`, `grand_unified_bootstrap_unconditional` | `compact_simple_classification`, `constructive_yang_mills_existence_axiom` | `constructive_yang_mills_existence_axiom` |
| `yang_mills_3d_mass_gap_unconditional`, `lattice_to_wightman_unconditional`, `lattice_to_wightman_unconditional_strong`, `os_reconstruction_with_mass_gap_unconditional` | `compact_simple_classification`, `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | `os_reconstruction_with_mass_gap_and_nontriviality_axiom` |
| `cpt_theorem_unconditional`, `cpt_implies_equal_masses_unconditional`, `jost_cpt_theorem` | `wightman_forward_tube_analyticity_axiom`, `wightman_reconstruction_antiunitary_axiom` | `wightman_reconstruction_antiunitary_axiom` |
| `grand_unified_bootstrap` | `compact_simple_classification`, `BekensteinVerificationBoundHolds.placeholder` | `BekensteinVerificationBoundHolds.placeholder` |

### Headline ledger lines that change under B

All nine axiom-resting lines name at least one member of `L`. Each pin equals both the walk and
`collectAxioms` today.

| line | pinned today | after B |
|---|---|---|
| `yang_mills_existence_and_mass_gap` | `compact_simple_classification` | none |
| `Constructive.transferMatrix_positive_unconditional` | `transferMatrix_spectral_square_root_exists` | none |
| `yang_mills_existence_and_mass_gap_unconditional`, `grand_unified_proof_su5_unconditional`, `grand_unified_proof_spin10_unconditional`, `mass_gap_universality_unconditional`, `grand_unified_bootstrap_unconditional` | `compact_simple_classification`, `constructive_yang_mills_existence_axiom` | `constructive_yang_mills_existence_axiom` |
| `yang_mills_3d_mass_gap_unconditional` | `compact_simple_classification`, `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | `os_reconstruction_with_mass_gap_and_nontriviality_axiom` |
| `cpt_theorem_unconditional` | `wightman_forward_tube_analyticity_axiom`, `wightman_reconstruction_antiunitary_axiom` | `wightman_reconstruction_antiunitary_axiom` |

Of the three `#guard_msgs` negative controls, the `cpt_theorem_unconditional` control and the
`whole`-grade control on `yang_mills_existence_and_mass_gap_unconditional` would print different
messages and need editing. In the second, the footprint check runs before the grade gate and
would now fire first. The `stones_theorem_unconditional` control would print the same message.
The ledger's prose counts (17/9, "six distinct axioms") would also need editing.

### `.sorry-db` rows (28 touched)

Every touched row joins to exactly one dependent, and its cached `proof_evidence_extra_axioms`
equals the walk. Sixteen rows would flip from `non-kernel-axioms` to pure: 11 `genuine`, 4
`specified` and the 1 `stale` row `theorem compact_simple_classification`. The other twelve keep
a smaller non-empty list. No `.axiom-discharge-report.json` finding names a member of `L`. One
high-severity `.conclusion-defeq-report.json` finding does: `jost_cpt_theorem`, which names the
forward-tube and antiunitary axioms. The antiunitary axiom stays, so its `axiom_discharged`
class is expected to stay, but the detector was not re-run. Sixteen dependents have no
`.sorry-db` row (`lieDim`, `yangMillsFieldContent*`, the `match_1_*` auxiliaries, and others; see
`impact.json`).

## Negative controls (`controls/`)

| file | kind | expected | observed |
|---|---|---|---|
| `C1MutantNoCtorEdge.lean` | mutant | fail: walk without the inductive-to-constructor edge claimed to reach `PlantedCarrier` | rc 1, `C1: the walk with ctorEdges := false does not reach ...Planted.PlantedCarrier` |
| `C1TwinWithCtorEdge.lean` | twin | pass, and the walk equals the imported per-module table on the planted constants | rc 0, `walk = exported-table collectAxioms on 19 planted constants` |
| `C2MutantHeadlinePostLanding.lean` | mutant | fail: the post-B pin (`[]`) for `yang_mills_existence_and_mass_gap`, written today | rc 1, footprint error naming `compact_simple_classification` |
| `C2TwinHeadlineToday.lean` | twin | pass: today's pin | rc 0 |
| `C3MutantNoSubtraction.lean` | mutant | fail: landing arithmetic without subtracting the landed axiom | rc 1, `C3: unsubtracted walk closure [...plantedAxiom] differs from landed twin []` |
| `C4MutantPureKernelTypeCheck.lean` | mutant | fail: `assert_pure_kernel` on a proof of `typeCheck_sound`'s type | rc 1, `depends on non-standard axiom(s) [PhysProof.Metatheory.IsDefEq]` |

C3's twin is the enforced check in the main file. C4's twin is the `assert_pure_kernel` line on
`RealTwins.osHamiltonianLanded` in the main file. Every mutant fails on its false claim, not on a
type or elaboration error.

## What is not established

* **No landing happens here.** Reading B is arithmetic on the kernel graph. It assumes each
  axiom is replaced by a theorem of the same name and type (a `def` for the data axiom
  `OSHamiltonian_axiom`), so every dependent re-elaborates unchanged. A restatement (RQ-1 to RQ-7 of the decision) changes the types, and none of these
  numbers then applies.
* **Five witness closures are cited, not re-derived.** `compact_simple_classification`,
  `transferMatrix_spectral_square_root_exists`, `wightman_forward_tube_analyticity_axiom` and the
  two thermodynamic-limit axioms rely on the sibling receipts. Only `typeCheck_sound` and
  `OSHamiltonian_axiom` are inhabited here. For the transfer-matrix entry the cited witness is
  the s1062 port, because the s919 file fails on Lean 4.36 (see the note under the table of the
  seven axioms).
* **Script-level predictions are not kernel facts.** These are the `.sorry-db` proof-kind and
  provenance effects, the done-count change, and reading A's done-count claim; they come from
  reading `sorry-scan.sh`, `classify-proof-kind.py` and `headline-scope-check.py`, not from
  running them. The stratifier and trust numbers come from running that script's own functions
  read-only, with the seven names deleted from its axiom list. That is what deleting the
  `axiom` keyword would do to its source scan.
* **Attribution.** A constant belongs to a module by `getModuleIdxFor?`. The repository census
  (`scripts/axiom-closure-census.py`) attributes by first declaring module. This file counts
  79215 project constants. The cached census (generated 2026-11-16T03:38Z, before the wave-2
  and wave-3 root imports `96d966e3c` and `ec9d45d7c`) scanned 74659. The impure counts and the
  carrier sets for `L` agree.
* **Upstream constants are not walked.** A project declaration that reached a non-standard axiom
  only through an upstream constant would show as a `MISMATCH`; there are none.
* **The table defect was not reproduced.** C1's twin found this module's own exported table
  correct on the planted inductive. The leanprover/lean4#15226 table defect depends on the
  export order and did not fire there.
* **Reading A's declaration count is not measured.** The source files that hold the witnesses
  contain, by a text count, 12 (`ClassificationRecheck`), 20 (`MetatheoryModels`), 4
  (`ForwardTubeDegenerate`), 2 (`OSHamiltonianDegenerate`), 7 (`ThermoLimitCollapse`) and 59
  (`TransferSqrtWitness`) declarations. That is more than a landing needs, so the atlas would
  grow by some subset of these.
* **The HK entries are not covered,** by assignment.

## Errata (repair round, 2026-11-19)

An independent review of the first submission found these, now corrected above:

* The reading-A paragraph said every landed witness is pure kernel. The `typeCheck_sound`
  witness is not: it rests on `IsDefEq`, as this README's own next bullet and control C4 show.
* The first round quoted the decision's "nine META witnesses" next to the register's nine
  entries as if they were the same nine. They are not (see "Which nine" in the header).
* The witness table did not say that the transfer-matrix entry's witness is the s1062 port, the
  s919 file no longer compiling.
* The after-B census row did not say it holds the constant set fixed (footnote 1).
* The Files table called `plantedFree` a user of the planted axiom; reading B did not say that
  the data axiom becomes a `def`; and the root inventory gate was not named.
* The live-feed `connection` event of 2026-11-19 07:38 UTC overstated two things. Its first
  claim, read as "every axiom-resting Yang-Mills and GUT headline passes through
  `compact_simple_classification`", is false for two yang-mills-pillar lines:
  `Constructive.transferMatrix_positive_unconditional` passes through the transfer-matrix
  square-root axiom and `cpt_theorem_unconditional` through the forward-tube axiom. Each
  axiom-resting Yang-Mills or GUT headline passes through some member of `L`, and the seven
  `yang_mills_*`, GUT and universality lines among them pass through
  `compact_simple_classification`. Its second claim, that after a landing each such headline
  rests only on the axiom that carries the real claim, holds only under reading B, and there
  only for seven of the nine, which then rest only on axioms outside `L`
  (`constructive_yang_mills_existence_axiom`, `os_reconstruction_with_mass_gap_and_nontriviality_axiom`,
  `wightman_reconstruction_antiunitary_axiom`). Under B, `yang_mills_existence_and_mass_gap`
  and `transferMatrix_positive_unconditional` rest on no project axiom at all; under reading A
  no headline footprint moves. A corrective `discovery` event was emitted in the repair round.
* Found while re-running: `join.py` looped once over the Python set `L`, so the order of six
  check entries in `impact.json` depended on the hash seed. The loop now runs over `sorted(L)`;
  `impact.json` is byte-identical across seeds and its content is unchanged.

The repair round changed no measured number: the re-run `census.out` is byte-identical, and the
six controls give the same exit codes and messages.

## Files

| file | what |
|---|---|
| `LandingImpactCensus.lean` | the instrument, the planted control, the landed twins (run with `lean-check.sh`); 21 declarations: the planted META axiom, its 4 users and 1 non-user control (`plantedFree`), 5 landed-twin declarations, 2 real twins, 6 instrument definitions (each guarded by `assert_pure_kernel`) and 2 examples |
| `census.out` | its full output (tagged rows), the input to `join.py` |
| `join.py` | the join; reads the repository's records, writes `impact.json`, exits 1 on any failed check |
| `impact.json` | every number above, with 181 named checks (all pass) and sha256 of each input |
| `controls/*.lean` | the six control files above |
| `receipt.json` | commands, exit codes, output tails, closures, hashes |

Reproduce from the worktree root:

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh "$PWD" META/s1062-w4-degenerate-landing-impact/LandingImpactCensus.lean > META/s1062-w4-degenerate-landing-impact/census.out 2>&1
python3 META/s1062-w4-degenerate-landing-impact/join.py
```

The controls importing the census module need it compiled first with `--olean` as a third
argument.
