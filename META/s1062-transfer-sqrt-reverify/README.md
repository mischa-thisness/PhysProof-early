# s1062: the transfer-matrix square-root witness, re-checked on Lean 4.36, and its consumer

**Task:** `claude-transfer-sqrt-witness-port-and-consumer-2026-11-16` (session 1062, Claude Code
worker (Opus 5.5)), base `d1e7780fc`, toolchain `leanprover/lean4:v4.36.0-rc2`.
**Informs decision:** `s919-degenerate-restatement-queue` (open;
`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`): item RQ-4
`s919-restate-transfer-sqrt` (`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`), and the
decision's open sub-question whether the s919 META witnesses should land in-tree as pinned
theorems.
**Kind:** META evidence. No in-tree statement, axiom, sorry, label or count changes. Root
import: none.

## The question

s919 showed that the axiom `PhysProof.Constructive.transferMatrix_spectral_square_root_exists`
is provable as typed: its conclusion asks only for a bare function `A` with `T ψ = A (A ψ)`.
The in-tree docstrings (`TransferMatrix.lean:416`, `:541`, `:587`, `:778`) and the register
`PhysProof/Axioms/DegenerateStatements.lean:75` cite the s919 file
`META/s919-scope/axiom-sweep/lattice-transfer/TransferSqrtProvable.lean` as the kernel-checked
witness. That file was last compiled on 2026-10-06, before the Lean 4.36.0-rc2 upgrade. This
package asks: does the witness still check, and does the theorem `.sorry-db` records as the
axiom's `genuine` consumer, `transferMatrix_positive_unconditional`, also hold without it?

## Findings

### 1. The s919 witness no longer compiles (verbatim re-run)

`s919-verbatim/` holds byte-identical copies (sha256 recorded in `receipt.json`) of the s919
file, its verifier copy `TransferSqrtRecheck.lean` and its mutant `MutantSqrtBroken.lean`.
Against main `d1e7780fc` all three exit 1. The two unmutated files fail at the same two
places:

* line 75 (`exists_pairing`): `rw [... Equiv.apply_symm_apply]` finds no instance of
  `?e ((Equiv.symm ?e) ?x)`, because the term `⟨a, rfl⟩` has type `{a_1 // ⟦a_1⟧ = ⟦a⟧}`
  where `Fib s ⟦a⟧` is expected; Lean's note says the target "is not type-correct under the
  `implicit` transparency level", and `Fib` is a `def`;
* line 250 (`orbit_infinite`): the same failure for `⟦x⟧ : Quotient (compSetoid f)` against
  `Comp f`.

The closures of `homogeneous_has_sqrt`, `transferMatrixSquareRootProperty_always` and
`transferMatrix_spectral_square_root_exists_proved` then contain `sorryAx`. The mathematics is
fine (finding 2); the cited artifact is stale. Outputs: `s919-verbatim/*.out`.

The s919 mutant is a one-line change of its twin `TransferSqrtRecheck.lean` (line 326,
`mul_inv_cancel` → `inv_mul_cancel`). Both now exit 1, so the **exit code** no longer
separates them. The **error sets** still do: the twin errors at `75:56` and `250:8` only,
and the mutant errors at `75:56`, `250:8` and `326:10`, where the extra error is the
mutation's own (goal `f v = ↑(u (σ C) * (u (σ C))⁻¹) • f v`). So the mutation is still
detected, but only by comparing where the errors fall, and the mutant no longer passes the
plain "twin passes, mutant fails" form of the test. Control M1 below restores that clean
form on the port. (The first round of this README said the mutant "no longer discriminates
anything", and the `struggle` event and the first round's summary said its failure "tested
nothing". Both overstated the case.)

### 2. The port compiles, sorry-free, with standard axioms only

`TransferSqrtWitness.lean` (namespace `PhysProof.S1062TransferSqrt`): exit 0, no errors, no
warnings, 40 `#print axioms` lines all within `[propext, Classical.choice, Quot.sound]`
(`swap_isRight` uses none; `R_trans` and `compSetoid` use `propext` only), and 40
`assert_pure_kernel` guards (39 in the first round; the repair round added
`linearMap_has_setSqrt`). The file imports `PhysProof.Util.AssertPureKernel`, not
`AxiomCarriers` or `AssertNativeCount`.

Port changes (the mathematics is the s919 argument): `Fib` and `Comp` are `abbrev`s;
deprecated `dif_pos`/`dif_neg`/`if_pos`/`if_neg` became
`dite_eq_left`/`dite_eq_right`/`ite_eq_left`/`ite_eq_right`; `haveI` on `Prop` became `have`.

| Declaration | Statement |
|---|---|
| `homogeneous_has_sqrt` | Every ℂ-homogeneous self-map `f` of a ℂ-module (`f (c • v) = c • f v` for all `c`, `v`) has a bare-function square root `g`, `f v = g (g v)`. |
| `transferMatrix_homogeneous` | `transferMatrix G d L β μ S` is ℂ-homogeneous for every `d L β μ S` (`integral_const_mul` has no integrability hypothesis). |
| `transferMatrixSquareRootProperty_always` | `TransferMatrixSquareRootProperty d G L β μ S` for every input; no `0 < β`, `1 ≤ L`, `2 ≤ d`. |
| `transferMatrix_spectral_square_root_exists_proved` | `type_of% @Constructive.transferMatrix_spectral_square_root_exists`. |
| `transferMatrix_spectral_square_root_exists_verbatim` | The axiom's statement written out by hand with the property unfolded. |
| **`transferMatrix_positive_unconditional_proved`** | `type_of% @Constructive.transferMatrix_positive_unconditional`. |
| `transferMatrix_positive_unconditional_verbatim` | The consumer's statement written out by hand, binder by binder. |
| `s1061_action_squareRootProperty` | The property at the s1061 action `S(U,V) = [U = V]`, for every `G`, `d`, `L`, `β`, `μ`. |
| `swap01_not_homogeneous`, **`swap01_no_sqrt`**, `not_every_selfMap_has_sqrt` | The transposition of `0` and `1` on `ℂ` is not homogeneous and has no functional square root; so "every self-map has one" is false. |
| `nilShift_has_sqrt`, **`nilShift_no_linear_sqrt`** | The nilpotent shift `(x, y) ↦ (y, 0)` on `ℂ × ℂ` has a functional square root and no ℂ-linear one. |
| `linearMap_has_setSqrt` (added in the repair round) | Every ℂ-linear endomorphism `A : V →ₗ[ℂ] V` of a ℂ-module has a bare-function square root (`homogeneous_has_sqrt` at a linear map). Complex scalars only; nothing is claimed over other fields. |

Below the namespace, twelve `example`s check the `type_of%` identities in both directions
(ported witness and hand-written copies against the in-tree axiom and the in-tree theorem),
at a universe variable and at universes `0` and `1`. Three more instantiate the results: the
axiom's property at `d = 0`, `L = 0`, `β = -1`; the consumer's type at `G = Unit`, `d = 2`,
`L = 1` (one link, so the non-trivial branch of the in-tree proof, the one that calls the
axiom), `β = 1`, the Dirac measure and the zero action; and the property at the same `G`
with `β = -1` and a constant action. A fourth, added in the repair round, re-derives the
nilpotent shift's bare-function root from `linearMap_has_setSqrt`.

### 3. The consumer's exact type holds without the axiom

`transferMatrix_positive_unconditional_proved` has the in-tree theorem's elaborated type
(the kernel compares them in both directions) and its closure is the three standard axioms.
The in-tree proof calls the axiom in its `d ≥ 2 ∧ L ≥ 1` branch. The records at base
`d1e7780fc` show this in two places and are silent in a third:

* `.axiom-closure-census.json` (generated 2026-11-14) lists
  `PhysProof.Constructive.transferMatrix_spectral_square_root_exists` as the only
  non-standard axiom of `transferMatrix_positive_unconditional`, and lists the consumer
  among the axiom's dependents;
* `PhysProof/Validation/HeadlineScopeLedger.lean` lists that axiom for it, with the grade
  `toy_model "bare-function A with T=A∘A; no L2, adjoint or positivity"`;
* `.sorry-db` (generated 2026-11-15) records it as `proof_kind: genuine`,
  `proof_form_kind: genuine`, `proof_evidence_status: unverified`,
  `proof_evidence_extra_axioms: null`. That record does not name the axiom.

The values `proof_evidence_status: non-kernel-axioms` and
`proof_evidence_extra_axioms: [transferMatrix_spectral_square_root_exists]`, which the first
round of this package quoted, are not in the base record. They come from main's
regenerated, uncommitted `.sorry-db` (`git status` in the main checkout shows
` M .sorry-db`). The same values are on branch `claude/preserve-integrate-wt-2026-11-16` at
`f92b73188`, which is not an ancestor of `d1e7780fc`. The closure fact itself rests on the
census, not on `.sorry-db`.

These records describe the in-tree proof correctly. What this package adds: the statement
itself does not need the axiom, so retiring the axiom by the ported proof would make the
consumer pure-kernel without changing what it says. The `genuine` label is reported here,
not changed.

Two details of the elaborated types, from the `#check` output:

* the consumer carries an `[IsTopologicalGroup G]` binder that the axiom does not (the
  section variable is included in the theorem and not in the axiom); the proof does not use
  it;
* the consumer's `0 < β` is unused, like the axiom's three side conditions.

No earlier `type_of%` check of the consumer was found (grep of `META/` and `PhysProof/` on
2026-11-18). The docstring at `TransferMatrix.lean:776-778` already says in prose that the
consumer "holds for every input without the axiom", citing the s919 file; this is the
kernel check of that sentence on the current toolchain.

## Contrast with `META/s1061-rq4-psd-necessity`

s1061 works on the honest side of RQ-4: on `G = Multiplicative (ZMod 2)`, `d = 2`, `L = 1`,
`β = 1`, the uniform measure and the symmetric, nonnegative action `S(U,V) = [U = V]`, the
transfer matrix has no pairing-symmetric square root (`nonneg_action_no_symmetric_sqrt`),
although a ℂ-linear non-symmetric root exists. This package works on the degenerate side:

* the bare-function property holds at that same action for every `G`, `d`, `L`, `β`, `μ`
  (`s1061_action_squareRootProperty`; s1061 already proves it at its own instance, through
  its linear root, as `nonneg_action_transferMatrixSquareRootProperty`), and for every action
  (`transferMatrixSquareRootProperty_always`). The degenerate statement therefore cannot
  tell a kernel with a negative mode (no `T = e^{-H}`) from a positive one;
* `nilShift_no_linear_sqrt` shows that homogeneity alone does not even give a linear root in
  general. The transfer-matrix property is true because the root is a bare function, and
  s1061 shows that adding linearity alone would still not force positivity content. Both
  point the same way: the RQ-4 restatement must ask for `IsSelfAdjoint A` or `0 ≤ A` on L²,
  and must carry a positivity hypothesis on the kernel.

## Negative controls

In `controls/`. M1 and M2 each differ from a passing twin in one place.

| Control | Change | Kind | Expected | Observed |
|---|---|---|---|---|
| `s919-verbatim/MutantSqrtBroken.lean` | the s919 mutant, verbatim (one-line change of `TransferSqrtRecheck.lean`, line 326) | re-run as assigned | fail at its mutation | exit 1 with errors at `75:56`, `250:8` and `326:10`; the twin also exits 1, with errors at `75:56` and `250:8` only. The exit code no longer separates them; the extra error at `326:10` (the mutation's own goal) still does |
| `controls/M1PortMutantSqrtBroken.lean` | the port with the s919 mutation (`mul_inv_cancel` → `inv_mul_cancel`, line 403; it was line 400 before the repair round added header lines); twin `TransferSqrtWitness.lean` | instrument control (proof-level) | fail at line 403 only | exit 1; the only proof error is `403:10`, with goal `f v = ↑(u (σ C) * (u (σ C))⁻¹) • f v` (the s919 mutant's goal); the other nine errors are `assert_pure_kernel` guards reporting `sorryAx` in nine downstream declarations (eight in the first round, plus `linearMap_has_setSqrt`) |
| `controls/M2SwapRouteTwin.lean` | `homogeneous_has_sqrt` on `z ↦ 2 * z`, obligation by `simp only [smul_eq_mul]; ring` | positive twin | pass | exit 0, no output |
| `controls/M2SwapRoute.lean` | the same route on `swap01` | statement-level mutant | fail on the false obligation | exit 1; `unsolved goals ⊢ swap01 (c * v) = c * swap01 v`, an obligation the main file refutes (`swap01_not_homogeneous`) |
| `swap01_no_sqrt` (main file) | drop homogeneity | kernel-checked counterexample | proved | standard axioms |
| `nilShift_no_linear_sqrt` (main file) | ask for a linear root | kernel-checked counterexample | proved | standard axioms |

M1 is a check on the instrument, not on the claim: it shows that breaking one rewrite of
the proof is caught by the checker and by the guards, so the clean closure of the main file
is load-bearing. The statement-level controls are M2 and the two counterexample theorems.

## A published record this package contradicts (reported, not edited)

Added in the repair round. Two records, both as at `d1e7780fc`, carry the same sentence:

* `Papers/modules/PhysProof_Physics_QFT_Constructive_TransferMatrix.html:202` (the module
  page's open-problem box, paragraph "Difficulty and status");
* the `paper` text of the `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean` entry in
  `.papers-db`.

They say that a purely set-theoretic square root of an arbitrary linear endomorphism need
not exist, cite the nilpotent Jordan block `[[0, 1], [0, 0]]` as having none, and conclude
that the positivity and compactness structure cannot be bypassed by choice alone. Over ℂ,
the setting of that page, this package proves:

* `nilShift_has_sqrt`: the nilpotent block, as the map `(x, y) ↦ (y, 0)` on `ℂ × ℂ`, has a
  set-theoretic square root. This refutes the parenthetical as written.
* `linearMap_has_setSqrt`: every ℂ-linear endomorphism of a ℂ-module has one. This refutes
  the general sentence for complex scalars. Nothing is claimed over other fields.
* `transferMatrixSquareRootProperty_always`: the in-tree `TransferMatrixSquareRootProperty`
  holds for every input, with no positivity or compactness used. For the property as
  stated, choice alone does bypass that structure.
* `nilShift_no_linear_sqrt`: the nilpotent block has no ℂ-linear square root. This is the
  true reading of the page's example: the obstruction is to a *linear* root. An honest
  restatement has to ask for one, and RQ-4 asks for more (a positive or self-adjoint root
  on L²).

s919's `FOLLOWUPS.md` (line 365) lists line 190 of the same page for regeneration, not
line 202. Editing the page or `.papers-db` is outside this claim's owned paths.

## What is NOT proved

* Nothing about a linear, positive or self-adjoint square root of the transfer matrix on L²
  (the RQ-4 restatement). The root here is a choice-built bare function on raw functions
  `(Fin N → G) → ℂ`, not computable and with no physical content.
* Nothing about symmetry of the bare-function root at the s1061 action (s1061 shows no
  symmetric root exists there; this package does not re-prove that).
* No in-tree change. The stale citations of the s919 file in `TransferMatrix.lean` and
  `DegenerateStatements.lean`, the `.sorry-db` `genuine` label and the HeadlineScopeLedger
  `axioms` entry are reported, not edited (outside this claim's owned paths). Repointing the
  citations to this package, or landing the port in-tree (which would let the axiom be
  retired), is for the decision owner.
* The verbatim failure is measured on main `d1e7780fc` with
  `lean-check.sh` (lakefile options applied); it was not bisected to a specific Lean or
  Mathlib commit.

## Live-feed notes

* The `figure` event the dashboard generated after this package's `proved` emit
  (`ffc71367-87bb-4d82-9dd3-16ea7e16ce50`) carries the caption "this pushes the boundary of
  what has been rigorously proved". That is the template default (s1061 recorded the same),
  not a claim of this work, which re-checks an existing s919 proof on a new toolchain and
  adds a `type_of%` check of a statement already known to be degenerate.
* The first four events (`strategy`, `error`, `pattern`, `insight`) were sent with
  `--plg-conf 4`, read by `emit.sh` as 4 on a 0–100 scale; the intended rating was moderate.
  The six later authored events carry 55–70 with a `breaks` clause.
* The `error` and `pattern` events say the s919 `rw` steps fail at
  "instance transparency"; Lean's own wording is the `implicit` transparency level.
* The drift finding was first sent as type `error`, which the feed routes to the hidden
  lifecycle channel; it was re-sent as a `discovery` (`e3130585-3234-4a6c-9b9d-7eee9b24d351`).
* The `struggle` event (`6e126c0c-1824-4ee2-a4f2-59fa307a2503`) says the s919 mutant's
  failure "tested nothing", and the `error` event (`448d7798-bd47-4e05-b0db-1ad16b84d538`)
  says it fails at `:75` "before its own mutation at :326", which suggests the mutation is
  never reached. Both overstate the case: Lean elaborates past the `:75` error, and the
  mutant's error set adds `326:10`, which its twin lacks (finding 1). Commit `e9fc403e9`'s message has the same
  overstatement ("no longer discriminates").
* Commit `1db0ab4b7`'s message has the "instance transparency" slip too; Lean's wording is
  the `implicit` transparency level. The history is not rewritten.
* Commits `1db0ab4b7` and `e9fc403e9` say `.sorry-db` records the consumer with the axiom
  in its closure. The base `.sorry-db` does not (finding 3); the census does. The `insight`
  event (`0fa4c055-1650-4f85-9ef5-bfca29e510b3`) names only the `genuine` label, which the
  base record does carry.

## Repair round (2026-11-18/19)

Independent verifiers raised four minor issues, all about claims; none touched a theorem.

| Issue | Fix |
|---|---|
| The package attributed `proof_evidence_status: non-kernel-axioms` and the axiom as extra axiom to the base `.sorry-db`; the base record has `unverified` and `null` | Finding 3, the receipt's `sorry_db_observation` and the two Lean docstrings now quote the base record, say where the other values come from, and cite `.axiom-closure-census.json` at `d1e7780fc` for the closure |
| The README said the re-run s919 mutant "no longer discriminates anything" | Finding 1 and the controls table now say the exit code stopped separating mutant and twin, but the error set still does (`326:10`); the live-feed notes record the events and commit message that overstated it |
| The module page and `.papers-db` sentence on the nilpotent block was not reported | New section above, with `nilShift_has_sqrt`, `nilShift_no_linear_sqrt` and the new `linearMap_has_setSqrt` |
| Commit `1db0ab4b7` says "instance transparency" | Recorded in the live-feed notes; no history rewrite |

The repair round changes the Lean file only by the two docstring corrections, the new
corollary `linearMap_has_setSqrt` (a one-line application of `homogeneous_has_sqrt`), its
`#check`, `#print axioms`, guard and one instantiating `example`. No existing statement
changed. The main file, M1 (regenerated from the new main file with the same one-word
mutation), both M2 files and the three s919 verbatim files were all re-run. The s919
outputs are byte-identical to the first round's.

## Reproduce

From the worktree root (main's build must match `origin/main`):

```
lean-check.sh <worktree> META/s1062-transfer-sqrt-reverify/s919-verbatim/TransferSqrtProvable.lean   # exit 1
lean-check.sh <worktree> META/s1062-transfer-sqrt-reverify/s919-verbatim/TransferSqrtRecheck.lean    # exit 1
lean-check.sh <worktree> META/s1062-transfer-sqrt-reverify/s919-verbatim/MutantSqrtBroken.lean       # exit 1
lean-check.sh <worktree> META/s1062-transfer-sqrt-reverify/TransferSqrtWitness.lean --olean          # exit 0
lean-check.sh <worktree> META/s1062-transfer-sqrt-reverify/controls/M1PortMutantSqrtBroken.lean      # exit 1
lean-check.sh <worktree> META/s1062-transfer-sqrt-reverify/controls/M2SwapRouteTwin.lean             # exit 0
lean-check.sh <worktree> META/s1062-transfer-sqrt-reverify/controls/M2SwapRoute.lean                 # exit 1
```

`lean-check.sh` is `/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh`;
`--olean` writes the module into the worker overlay so the M2 files can import
`«META».«s1062-transfer-sqrt-reverify».TransferSqrtWitness`. Full outputs are in the `.out`
files next to each source; `receipt.json` records commands, exit codes, output tails, axioms
and hashes.
