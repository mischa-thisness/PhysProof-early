# s1062 RQ-7: `_hrep` alone pins the thermodynamic-limit family

**Task:** `claude-thermo-limit-hrep-pins-family-2026-11-16` (session 1062, Claude Code worker
(Opus 5.5)).
**Informs decision:** `s919-degenerate-restatement-queue` (open;
`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`), item **RQ-7**
`s919-restate-thermo-limit-hdec` in `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`
§5. Its proposal ancestor `prop-2026-08-10-001` expired on 2026-09-09.
**Depends on:** the open decision `s920-ostheory-test-function-restatement`.
**Kind:** META evidence. No in-tree statement, axiom, sorry, `.sorry-db` label or count changes.
Root import: none.

## The question

RQ-7 proposes to repair the two degenerate thermodynamic-limit axioms,
`mathlib_debt_limit_cluster_decomposition` and `mathlib_debt_limit_temperedness`
(`PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean`), by moving the constant of
`hdec` inside `∀ f` and weighting it by a norm of `f`:

    ∀ L n f, 0 < L → |S_L n f − S_(L+1) n f| ≤ C · ‖f‖ₛ · exp(−m L)

The s803 collapse that made both axioms provable used `hdec` with its constant outside `∀ f`
together with `_hrep`, which makes each `S_L` (`L ≥ 1`) homogeneous. FOLLOWUPS §5 already
warned that after the restatement one must "check that the restated hypotheses are not met
only by trivial families". This package answers that check: **they are met only by families
that are trivial from `L = 1` on**, for a reason independent of `hdec`.

Since s920, `OSTheoryCollapse.OSTheory_eq_trivial` proves that every `OSTheory` is
`trivialOSTheory`. `_hrep` hands each volume `L ≥ 1` an `OSTheory` that reproduces `S_L`,
and that theory is `trivialOSTheory`. So `_hrep` alone forces `S_L = trivialSchwingerFunction`.
`OSTheoryCollapse.lean:31-37` already said this in prose ("Every declaration quantifying over
`OSTheory` speaks about one object ... the thermodynamic-limit families"). This package
kernel-checks it, including the candidate RQ-7 forms.

## What is proved

File: `ThermoLimitHrepCollapse.lean` (namespace `PhysProof.S1062ThermoHrep`), 74 declarations,
all sorry-free. Every one has a `#print axioms` line reporting `[propext, Classical.choice,
Quot.sound]` and an `assert_pure_kernel` guard. The file imports `PhysProof.Util.AssertPureKernel`,
not `AxiomCarriers` or `AssertNativeCount`. A baseline line prints the axioms of the in-tree
`constructInfiniteVolumeLimit` for contrast: it rests on both `mathlib_debt_limit_*` axioms.

| Declaration | Statement (informal) |
|---|---|
| `family_eq_trivial_of_hrep` (target 1) | Under `familyReproducedByOSTheory d family`: `schwingerAtVolume L n f = trivialOSTheory.schwingerFn n f` for every `L ≥ 1`, `n`, `f`. No decay hypothesis. |
| `familyReproduced_iff` | `_hrep` holds iff `schwingerAtVolume L = trivialSchwingerFunction` for every `L ≥ 1`. |
| `hdec_of_hrep` (target 2) | Under `_hrep`, the in-tree `hdec` holds for every real `m` and every `C ≥ 0`. |
| `HdecRQ7`, `hdecRQ7_of_hrep` | CANDIDATE: the RQ-7 hypothesis with an arbitrary weight `w n f` in place of `‖f‖ₛ`. Under `_hrep` it holds for every `m`, `C ≥ 0` and nonnegative `w`. The weight covers a Schwartz seminorm, the L¹ norm, and the Skolemised `C_n(f)` of "constant inside `∀ f`". |
| `schwinger_limit_eq_trivial_of_hrep` | For every proof of the in-tree `hdec`, `schwinger_limit … = trivialOSTheory.schwingerFn` (eventually constant sequence; `tendsto_const_nhds.congr'`, `Tendsto.limUnder_eq`). |
| `schwingerLimitRQ7`, `schwingerLimitRQ7_eq_schwinger_limit`, `schwingerLimitRQ7_eq_trivial_of_hrep` | CANDIDATE: `schwinger_limit` with an `HdecRQ7` argument. Same `limUnder` body, equal to the in-tree limit by `rfl`, trivial under `_hrep`. |
| `ClusterConclusion`, `TemperednessConclusion`, `cluster_axiom_type_eq`, `temperedness_axiom_type_eq` | The two axioms' conclusions with `schwinger_limit` abstracted to `S`. Both `*_type_eq` theorems check by `rfl` that the live axioms' types are `∀ d family m C hm hC hdec, _hrep → *Conclusion (schwinger_limit …)`. |
| `cluster_decomposition_exact_type`, `temperedness_exact_type` | The exact types of the two live axioms, proved from `_hrep`. `hdec` enters only as the argument of `schwinger_limit`; no property of it is used. (s919 proved these types from `hdec` and `_hrep` together, `META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean`.) |
| **`candidate_rq7_cluster_decomposition`, `candidate_rq7_temperedness`** (target 3) | CANDIDATE RQ-7 forms of both axioms (`HdecRQ7` for an arbitrary weight `w`, `schwingerLimitRQ7`), proved as typed. |
| `limitTheory_eq_trivial`, **`nonempty_limitData_iff`** | Every `InfiniteVolumeLimitData` has `limitTheory = trivialOSTheory`. `Nonempty (InfiniteVolumeLimitData d family Δ₀)` holds iff `0 < Δ₀` and the family converges pointwise to `trivialSchwingerFunction`. |
| `nonempty_limitData_of_hrep`, `hrep_of_huniform` | `_hrep` gives limit data at every `Δ₀ > 0`; `huniform` (at any `Δ₀'`) gives `_hrep`. |
| **`constructInfiniteVolumeLimit_exact_type`** and **`thermodynamic_limit_{exists,preserves_OS,preserves_gap}_unconditional_exact_type`** (target 4) | The exact in-tree types of the four consumers, proved pure kernel, without the two axioms. The proofs never read `hdecay`. |
| `candidate_rq7_constructInfiniteVolumeLimit` | CANDIDATE: the same with `hdecay` in RQ-7 form, for a fixed weight `w`. |
| `l1Weight`, `floorFamily`, `floorFamily_hrep`, `floorFamily_hypotheses` | Non-vacuity. `floorFamily d c` (constant `c` at `L = 0`, trivial from `L = 1`) meets `_hrep`, the in-tree `hdec` and `HdecRQ7` with the L¹ weight together. Three `example`s instantiate the results on it, including limit data at `Δ₀ = 1000`. |
| `linearFamily`, `evalSeminorm`, `linearFamily_hdecRQ7`, `linearFamily_not_hdec`, `linearFamily_not_const`, `linearFamily_not_hrep` (Part I) | `S_L f = (1 + e^{−L}) · f(p)` is linear in `f`, not constant in `L`, meets `HdecRQ7` with the seminorm `|f(p)|`, and fails the in-tree `hdec` for every `m`, `C`. So RQ-7 does remove the s803 homogeneity collapse. Under the candidate hypotheses this family is excluded by `_hrep` alone, through the s920 collapse. |

The controls are in the next section.

## Controls

Kernel-proved negations, in the main file (target 5):

| Declaration | What is false without the hypothesis | Witness |
|---|---|---|
| `cluster_type_without_hrep_false` | `mathlib_debt_limit_cluster_decomposition`'s type with `_hrep` removed | `constTwoFamily 4` (`S ≡ 2`), `m = C = 1`: meets `hdec`; at `n = 1`, `k = 0`, `|2 − 2·2| = 2` is not `< 1` |
| `candidate_cluster_without_hrep_false` | the candidate RQ-7 cluster form with `_hrep` removed, **for every nonnegative weight** | same family (`constTwoFamily_hdecRQ7`) |
| `temperedness_type_without_hrep_false` | `mathlib_debt_limit_temperedness`'s type with `_hrep` removed | `evalFamily 4` (point evaluation at `(0, e₀)`), `g ≡ 1`, `f = recipTime` (`1/y₀` on `y₀ > 0`): value `1/(1 − s)`, unbounded on `0 ≤ s < 1` |
| `candidate_temperedness_without_hrep_false` | the candidate temperedness form with `_hrep` removed, for every nonnegative weight | same |
| `construct_type_without_huniform_false` | `constructInfiniteVolumeLimit`'s type with `huniform` removed | `constTwoFamily 4`, `Δ₀ = 1`: any limit theory has `S₀(1) = 1`, the family is constantly `2` |
| `candidate_construct_without_huniform_false` | the candidate RQ-7 form with `huniform` removed, for every nonnegative weight | same |
| `hdec_of_hrep_needs_nonneg_C` | `hdec_of_hrep` at `C = −1` | `floorFamily 4 0`: `0 ≤ −e^{−1}` is false |
| `pin_needs_pos_volume` | the pin at `L = 0` | `floorFamily 4 2`: `S₀(1) = 2`, trivial value `1` |
| `constTwoFamily_not_hrep`, `evalFamily_not_hrep`, `linearFamily_not_hrep` | the counterexample families are not reproduced by OS theories, so they do not contradict Part A | |

Mutant/twin pairs in `controls/` (import the main module; each mutant fails at the goal
the dropped hypothesis supplied, or at the false arithmetic, and its twin passes):

| Mutant | Expected | Observed |
|---|---|---|
| `M1DropHrepCluster` | fail: in-tree cluster type minus `_hrep` | exit 1, `unsolved goals … ⊢ familyReproducedByOSTheory d family` |
| `M1DropHrepClusterTwin` | pass | exit 0 |
| `M2DropHrepTemperedness` | fail: candidate temperedness (L¹ weight) minus `_hrep` | exit 1, `unsolved goals … hdec : HdecRQ7 family m C l1Weight ⊢ familyReproducedByOSTheory d family` |
| `M2DropHrepTemperednessTwin` | pass | exit 0 |
| `M3DropHuniformConstruct` | fail: `constructInfiniteVolumeLimit` type minus `huniform` | exit 1, `unsolved goals … _hdecay : … ⊢ familyReproducedByOSTheory d family` |
| `M3DropHuniformConstructTwin` | pass | exit 0 |
| `M4NegativeC` | fail: `C = −1` | exit 1, `linarith failed … a✝ : -1 * Real.exp (-1 * ↑L) < 0 ⊢ False` |
| `M4NegativeCTwin` | pass (`C = 1`) | exit 0 |
| `M5PinAtZero` | fail: pin at `L = 0` | exit 1, `Tactic decide proved that the proposition 0 < 0 is false` |
| `M5PinAtZeroTwin` | pass (`L = 1`) | exit 0 |

M1 to M3 fail at the goal `familyReproducedByOSTheory d family` and not at a type error. The
kernel-proved negations above show that goal cannot be discharged in general.

## What it means for RQ-7

1. **RQ-7 is insufficient while s920 is open; that is different from wrong.** The candidate
   restatement does repair the defect it targets (Part I: a linear, volume-dependent family
   meets the candidate bound and fails the old one). But `_hrep` and `huniform` quantify
   over `OSTheory`, which has one inhabitant. Whatever form `hdec` takes, the hypotheses of
   both axioms and of the four consumers are met only by families equal to
   `trivialSchwingerFunction` from `L = 1` on. So restating `hdec` alone leaves both axioms
   provable as typed: their candidate RQ-7 forms are proved here.
2. **The load-bearing hypothesis is `_hrep` (or `huniform`), not `hdec`.** Drop `_hrep` and
   the axioms' conclusions are false, for the in-tree and for every candidate weight. No
   property of `hdec` is used anywhere: it enters the statements only as the argument of
   `schwinger_limit` (or `schwingerLimitRQ7`), and the consumers' proofs never read
   `hdecay`.
3. **The consumers' gap conclusion does not track any gap.** `nonempty_limitData_iff`: limit
   data exist iff `0 < Δ₀` and the family tends to the trivial values. Once `huniform` holds
   at some `Δ₀'`, the "mass gap survives the thermodynamic limit" conclusion holds at every
   `Δ₀ > 0`.
4. **Order of repairs.** A meaningful re-test of RQ-7 needs an `OSTheory` restatement under
   which `OSTheoryCollapse.OSTheory_eq_trivial` fails (the s920 decision's regression check).
   Until then, re-running this package's `candidate_rq7_*` theorems against a restated
   `hdec` will keep succeeding.

## What is NOT proved

* Nothing about the situation after an `OSTheory` restatement. Part A rests on
  `OSTheory_eq_trivial`; once that fails, this package does not apply and RQ-7 must be
  re-tested as FOLLOWUPS §5 says (Glimm–Jaffe 18.4 cluster estimates, Reed–Simon V.3
  temperedness).
* The candidate forms are this package's transcription of FOLLOWUPS §5, with the norm left
  as an arbitrary weight `w`. They are not in-tree statements, and a restatement that also
  changes the shape of `_hrep`, `huniform`, `InfiniteVolumeLimitData` or the limit's
  definition is not covered. `schwingerLimitRQ7` keeps the in-tree `limUnder` body.
* No physics is formalised. The results concern the in-tree types as typed. The two axioms
  remain axioms in the tree; this package shows only that their types, and their candidate
  RQ-7 forms, are provable. It does not propose retiring or relabelling them: that is
  Mischa's decision.
* `.sorry-db` is unchanged. It records the three `_unconditional` theorems as `done`
  (proof kind `genuine`); `constructInfiniteVolumeLimit` has no record. This package reports
  this and does not relabel anything.
* The `L¹` weight is the Bochner integral of `|f|`, which is `0` on non-integrable `f`. It is
  used only as a nonnegative example weight; no result depends on it being a norm.

## Re-check

    /home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-thermo-limit-hrep-collapse/ThermoLimitHrepCollapse.lean --olean
    /home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-thermo-limit-hrep-collapse/controls/<M…>.lean

The first must exit 0 with 74 pure-kernel `#print axioms` lines and one baseline line for
`constructInfiniteVolumeLimit` naming the two `mathlib_debt_limit_*` axioms. Each `M<k>…`
mutant must exit 1 with the error in the table above, and each twin must exit 0. The
controls import the main module, so it has to be checked with `--olean` first.

## Provenance

* s803: `schwingerAtVolume_const_of_uniform_bound` (in-tree): `hdec` plus homogeneity
  collapses the family. `prop-2026-08-10-001` proposed the `C_n(f)` restatement (expired).
* s919: `META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean` proved both axioms'
  exact types from `hdec` and `_hrep`; RQ-7 was filed in FOLLOWUPS §5.
* s920: `PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean` proved `OSTheory_eq_trivial`
  (line 219); its header (lines 31-37) names the thermodynamic-limit families as affected.
* This package (s1062): the pin from `_hrep` alone, the candidate RQ-7 forms, the four
  consumers without the axioms, Part I, and the controls.
