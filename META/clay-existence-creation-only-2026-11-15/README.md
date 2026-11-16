# A creation-only field inhabits the type of the Clay axiom (2026-11-15, session 1061)

Task `claude-clay-existence-creation-only-witness-2026-11-15`, Claude Code worker (Opus 5.5),
branch `claude/clay-existence-creation-only-witness-2026-11-15`, base `b5e30e24c`.

META evidence. It changes no in-tree statement, retires and relabels nothing, and moves no count.
There is no root import: `CreationOnlyClayWitness.lean` is checked as a standalone file against
main's build.

## Decision this informs

**`s919-degenerate-restatement-queue`** (open). That decision covers the axioms s919 found
provable or degenerate as typed, and whether their META witnesses should land in the tree as
pinned theorems. `constructive_yang_mills_existence_axiom` is not one of its nine axioms. s919
graded it `CONSISTENT_GENUINE` and argued, without compiling, that a creation-only free field is a
witness (`META/s919-scope/axiom-sweep/qft-axioms/NOTES.md` §9, `DIGEST.md:660`). The 2026-11-12
headline-scope review repeated that argument and recorded that no one had compiled it
(`META/claude-headline-scope-2026-11-12/review-pass2.json`, group `ym-targets`).

This folder compiles the witness. Under s919's own vocabulary the axiom's grade moves from
`CONSISTENT_GENUINE` to `DEGENERATE_TRUE` relative to `compact_simple_classification`, which is
already on the register. Whether to register or relabel the axiom, and whether to land any of this
in the tree, is Mischa's decision. Nothing here acts on it.

## What is proved

Everything is in `CreationOnlyClayWitness.lean`, namespace `ClayCreationOnly`.

| declaration | statement | closure |
|---|---|---|
| `creationOnlyField FI m hm` | a `WightmanTheory FI (ScalarFockSpace m hm)`: every non-field datum is `freeWightman`'s; `φ_α(f) = a†(massShellRestriction m hm f)` on the finite-particle domain; `spinRep` = Kronecker delta | kernel three |
| `creationOnlyField_isNontrivial` `[Nonempty FI]` | `isNontrivial` | kernel three |
| `creationOnlyField_hasMassGap_iff`, `_hasMassGap` | `hasMassGap Δ ↔ 0 < Δ ≤ 2πm`; gap at `2πm` | kernel three |
| `creationOnlyField_vacuum_inner_field` | `⟨Ω, φ_α(f) x⟩ = 0` for every domain vector `x` | kernel three |
| `creationOnlyField_twoPoint_zero` | `⟨Ω, φ_α(f) φ_β(g) Ω⟩ = 0` | kernel three |
| `creationOnlyField_smearedWightmanFunction_cons` | every Wightman function with at least one field is `0` | kernel three |
| `clay_of_vanishing_twoPoint` | s919's reduction, re-checked against the current `hasClassicalLimit` (WightmanAxioms.lean:1054) and `schwingerDysonCondition` (:961) | kernel three + `compact_simple_classification` |
| `existsVanishingTwoPointTheory G` | s919's hypothesis, discharged by `creationOnlyField (yangMillsFieldContent G) 1 one_pos` | same |
| `constructive_yang_mills_existence_axiom_type_inhabited` | `type_of% @PhysProof.constructive_yang_mills_existence_axiom.{u}` | same; `assert_not_axiom … uses constructive_yang_mills_existence_axiom` passes |
| `example` | the same term proves `type_of% @yang_mills_existence_and_mass_gap_unconditional.{u}` | same |
| `clay_conclusion_SO5_quadAction` | the axiom's conclusion at `G = SO(5)`, `S(ψ) = 1 + ½∫ψ²`, `D = id` | same |

`compact_simple_classification` enters through `lieDim` in the statement's own field-index type
`Fin 4 × Fin (lieDim G)`. The axiom's type names it too, so no proof of that exact type can avoid it.
It is used once in a proof, by `lieDim_pos`, to make the index type nonempty.

**The hermiticity hole carries the result.** `FieldsSymmetric qft` is defined in this file only. It
says `⟨φ_α(f)x, y⟩ = ⟨x, φ_α(f)y⟩` on the domain. It is not a field of `WightmanTheory`, and this
folder does not propose adding one. All of the following are kernel three:

- `freeWightman_fieldsSymmetric`: the real free (Segal) field is symmetric. This is the positive control.
- `creationOnlyField_not_fieldsSymmetric`: the creation-only field is not symmetric.
- `exists_twoPoint_ne_zero`: in a symmetric nontrivial theory some `⟨Ω, φ(f)φ(f)Ω⟩ = ‖φ(f)Ω‖²` is nonzero.
- `not_schwingerDyson_id_of_symmetric`: so such a theory violates `schwingerDysonCondition` for `D = id`.
- `isEulerLagrangeOpOf_quadAction` with `quadAction_boundedBelow`, `_minimizer` and `_nontrivial`:
  `S(ψ) = 1 + ½∫ψ²` meets all four of the axiom's hypotheses with `D = id`.
- `no_symmetric_theory_hasClassicalLimit_quadAction`: on any index type, no symmetric theory meets the
  conclusion at that input.
- `freeWightman_not_hasClassicalLimit_quadAction`: the real free field fails exactly where the
  creation-only field passes.
- `hermitian_clay_type_false` (closure also names `compact_simple_classification`): the axiom's type
  with a `FieldsSymmetric qft` conjunct is false, at universe 0 with `G = SO(5)`.

This is the compiled form of s919's forward warning. s919 used `S = ½∫ψ²`; the `1 +` shift here
makes `hNontrivial` hold at `ψ = 0`.

## What is not proved or claimed

- Nothing about Yang–Mills. The witness is a free, non-hermitian scalar field on an index type that
  does not depend on the group (`lieDim` is group-independent; s918/s919).
- `spinRep` is the Kronecker delta for every index type. The type does not require it to be a
  representation of `SL(2,ℂ)` on the gauge-field indices, so this passes the type.
- `WightmanTheory` has no field for linearity or tempered continuity of `f ↦ φ(f)`, for cyclicity
  of `Ω`, or for hermiticity. Nothing here checks or adds any of them.
- The hermitian refutation is at one admissible input and at universe 0. It shows that a
  hermiticity requirement would make the axiom false. It does not say what the right restatement is.
- The axiom is not retired, relabelled or touched. `PhysProof.lean`, `.sorry-db` and the census are
  unchanged.

## Controls

Kernel-checked negative controls, in the file:

- `creationOnlyField_not_isNontrivial_of_isEmpty`: with no index there is nothing to be nontrivial.
- The `¬ hasMassGap (3π)` example: the copied gap is sharp, so the spectral data are not vacuous.
- `freeWightman_twoPoint_not_identically_zero`: the real free field does not satisfy s919's
  vanishing hypothesis, so the creation-only field is needed.
- `creationOnlyField_not_fieldsSymmetric` and `freeWightman_not_hasClassicalLimit_quadAction`.
- `assert_uses_axiom_matching` on the in-tree headline. Its proof does use the axiom, so the
  `assert_not_axiom` pins in this file are not vacuous.

Mutants, each the main file with one edit. Each must fail, and each does. The diffs and outputs
are in `controls/`.

| mutant | edit | observed |
|---|---|---|
| M1 | drop `[Nonempty FI]` from `creationOnlyField_isNontrivial` | `failed to synthesize instance … Nonempty FI` |
| M2 | `spinRep := fun _ _ _ => 0` | covariance proof fails (the right side collapses to `0`) |
| M3 | take `Df := f` instead of `hEL.2 f` in the reduction | `rfl` cannot pin `f x = D(f)(x)`; downstream `contains sorry` |
| M4 | claim `FieldsSymmetric (creationOnlyField …)` from `creation_adjoint_of_finite` | type mismatch: it gives `⟨x, a y⟩`, not `⟨x, a† y⟩` |
| M5 | claim the gap at `2πm + 1` | type mismatch against `freeWightman_hasMassGap` |
| M6 | drop the `1 +` from `quadAction` | `quadAction_ge_one` and `quadAction_nontrivial` fail. This records why the shift is there; it refutes nothing. |

## Re-check

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> \
  META/clay-existence-creation-only-2026-11-15/CreationOnlyClayWitness.lean
```

Exit 0, no warnings or errors, about 3 s against main's build at `b5e30e24c`. The output is
`check.out`. The script runs `lean` with the lakefile options; it does not run `lake`.

## Files

- `CreationOnlyClayWitness.lean`: the construction, the theorems, the guards and `#print axioms`.
- `check.out`: the output of the check.
- `controls/M*.diff`, `controls/M*.out`: the mutant edits and their failing outputs.
- `receipt.json`: hashes, checks, axioms, controls and limitations.
