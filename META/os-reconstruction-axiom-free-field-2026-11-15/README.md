# The OS-reconstruction axiom's statement holds for copies of the free scalar field

Session 1061 worker evidence. Task `claude-os-axiom-free-field-witness-2026-11-15`, branch
`claude/os-axiom-free-field-witness-2026-11-15`, base `b5e30e24c`. Author: Claude Code worker
(Opus 5.5). This directory is META evidence only. It changes no in-tree statement, retires no
axiom and relabels no `.sorry-db` item.

## Decisions this informs

- **`s919-degenerate-restatement-queue`** (open, Mischa). The record asks "whether to land the nine
  META witnesses as in-tree pinned theorems (count-moving)". s919 classed
  `os_reconstruction_with_mass_gap_and_nontriviality_axiom` as CONSISTENT_GENUINE with a decorative
  OS input. It was not then provable, because the residue needed a nontrivial gapped Wightman
  theory and `freeScalarField` still rested on private axioms (s919 NOTES §8 put the cost at
  3–6k LOC). That estimate is stale. `freeScalarField` and its twin `WightmanTie.freeWightman` are
  now pure kernel, and this directory proves the axiom's exact statement. The axiom therefore
  belongs with the provable-as-typed (degenerate) statements. Whether to land this, retire the
  axiom, and relabel its consumers is Mischa's call.
- **`s920-ostheory-test-function-restatement`** (open, Mischa) is the repair on the input side
  (Schwinger functions as tempered distributions). Under that repair `twoPointTie_zero` would stop
  holding, and the tie would carry content again. This file then serves as a regression check: a
  restated `OSTheory` should make `twoPointTie_zero` fail to elaborate.

## What is proved (Lean, `OSAxiomFreeFieldWitness.lean`)

Every theorem below elaborates with `#print axioms` ⊆ `[propext, Classical.choice, Quot.sound]`
and is pinned with `assert_pure_kernel`, except the four Yang–Mills anchors. Those add only
`PhysProof.compact_simple_classification`, through `lieDim` in `yangMillsFieldContent`, exactly as
the originals do.

| Declaration | Statement |
|---|---|
| `replicate qft FI` | `FI` copies of a `WightmanTheory Unit H`. Each component is the same field and `spinRep A α β = if α = β then qft.spinRep A () () else 0`. All other data are copied. |
| `replicate_hasMassGap_iff` | `(replicate qft FI).hasMassGap Δ ↔ qft.hasMassGap Δ` (`Iff.rfl`). |
| `replicate_isNontrivial_iff` | Given `[Nonempty FI]`: `(replicate qft FI).isNontrivial ↔ qft.isNontrivial`. |
| `twoPointTie_zero` | `OSReconstructionTwoPointTie os qft` for every `os` and every `qft`, with `R = 0`. No mass-gap hypothesis. |
| `freeWightman_hasMassGap_div` | `(freeWightman (Δ/(2π)) _).hasMassGap Δ` for `Δ > 0`. |
| `os_reconstruction_property_of_freeField` | `OSReconstructionWithMassGapProperty FI os Δ hΔ hos` for all `FI` (`Fintype`, `DecidableEq`, `Nonempty`), `os`, `Δ`, `hΔ`, `hos`. |
| `os_reconstruction_axiom_statement` | `type_of% @PhysProof.os_reconstruction_with_mass_gap_and_nontriviality_axiom`. This is the axiom's exact type, elaborated from the axiom itself. |
| `one_witness_for_every_input` | For fixed `FI`, `Δ`, one theory is nontrivial, has gap `Δ`, and meets the tie against **every** `OSTheory`. |
| `exists_pos_twoPoint_of_isNontrivial` | A nontrivial theory has some `φ_α(f)Ω` with `0 < re ⟨φ_α(f)Ω, φ_α(f)Ω⟩`. |
| `OS_massGap_implies_Wightman_massGap_statement` | The full type of `OS_massGap_implies_Wightman_massGap_unconditional` (pure kernel). |
| `ym_conclusion_of_freeField` | The shared conclusion of the Yang–Mills `_unconditional` theorems. The witness is `replicate (freeWightman 1 _) (yangMillsFieldContent G)`, with gap `2π`. |
| `lattice_to_wightman_statement`, `lattice_to_wightman_strong_statement`, `yang_mills_3d_mass_gap_statement`, `os_reconstruction_with_mass_gap_statement` | The full types of `lattice_to_wightman_unconditional`, `lattice_to_wightman_unconditional_strong`, `yang_mills_3d_mass_gap_unconditional` and `os_reconstruction_with_mass_gap_unconditional` (each `type_of% @… .{u}`). |

For comparison, the same file prints the in-tree closures. All five originals name
`os_reconstruction_with_mass_gap_and_nontriviality_axiom`, and the four Yang–Mills ones also name
`compact_simple_classification`. The anchors above drop the OS-reconstruction axiom and keep the
rest.

### The mechanism

1. `OSTheoryCollapse.OSTheory_schwinger_eq_zero` (s920) gives `S₂ ≡ 0` for every `OSTheory`. Both
   clauses of the s799 tie then read `0 = 0` at `R = 0`, via `inner_zero_left` and
   `BorelPVM.offDiagIntegralB_zero_left`.
2. `WightmanTie.freeWightman_hasMassGap_iff`: the free theory of mass parameter `m` is gapped at `Δ`
   iff `0 < Δ ≤ 2πm`. Take `m = Δ/(2π)`.
3. `WightmanTie.freeWightman_isNontrivial`: `φ(f)Ω` is a one-particle vector, not a multiple of `Ω`.
4. `hasMassGap` reads only `energyMomentumOp 0`, `momentum_selfAdjoint 0` and `spectralMeasureH`, so
   copying the theory `FI` times keeps the gap. Nontriviality survives when `FI` is nonempty.

## What is not proved, and the scope limits

- **No Osterwalder–Schrader reconstruction.** The Euclidean input is never read. `OSTheory` has
  one inhabitant (s920) and the tie is met by `R = 0`. Nothing here builds a Hilbert space from
  Schwinger functions, continues analytically, or transfers a decay rate.
- **The copies are identical.** All `FI` components are the same operator. `WightmanTheory` asks
  for no independence, irreducibility, hermiticity or tempered continuity of `f ↦ φ(f)`, so none is
  shown.
- **No Yang–Mills content.** The Yang–Mills anchors use a free scalar theory indexed by
  `yangMillsFieldContent G`: no gauge field, no interaction. `lieDim G` is group-independent (s647
  note in `CompactSimple.lean`).
- **`hos` is unused** in `os_reconstruction_property_of_freeField`. The axiom's signature binds it
  and `OSReconstructionWithMassGapProperty` ignores it (`_hos`). Matching the exact type forces
  the binder. The statement does not use it, and neither does the proof.
- **Nothing lands.** No root import. Retiring the axiom in-tree would change the status of the
  five consumers above. At `b5e30e24c`, `.sorry-db` lists four of them as `done` /
  `axiom_discharged`: `OS_massGap_implies_Wightman_massGap_unconditional`,
  `lattice_to_wightman_unconditional`, `os_reconstruction_with_mass_gap_unconditional` and
  `yang_mills_3d_mass_gap_unconditional`. It lists `lattice_to_wightman_unconditional_strong` as
  `genuine`, although its `#print axioms` names the OS-reconstruction axiom; I observed that label
  and did not change it. The relabel moves a public count, and this task's risk note reserves it
  for Mischa.

## Controls

Kernel-checked in the main file:

- `nonempty_needed`: the unfolded conclusion with `[Nonempty FI]` dropped is **false** (`FI = Empty`;
  `not_isNontrivial_of_isEmpty`).
- `light_free_field_misses_gap`: at mass parameter `Δ/(4π)` the copies have no gap `Δ` (their gap
  set is `(0, Δ/2]`), so the mass choice does work.
- `zeroField_meets_gap_and_tie_not_nontriviality`: zeroing every field keeps the gap and the tie
  and loses nontriviality. Nontriviality is the one conjunct with content, and the free field's
  one-particle vector supplies it.

Mutants that must fail (`controls/`, outputs in `checks/`):

- `MutantDropNonempty.lean`: the main proof verbatim without `[Nonempty FI]`. It fails with
  `failed to synthesize instance of type class Nonempty FI` (exit 1).
- `MutantLightMass.lean`: the main proof at mass parameter `Δ/(4π)`. It fails with unsolved goal
  `4 = 2` (exit 1).

## Re-running

From the worktree root, one file at a time (main first, with `--olean`, since the mutants import it):

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/os-reconstruction-axiom-free-field-2026-11-15/OSAxiomFreeFieldWitness.lean --olean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/os-reconstruction-axiom-free-field-2026-11-15/controls/MutantDropNonempty.lean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/os-reconstruction-axiom-free-field-2026-11-15/controls/MutantLightMass.lean
```

The checks ran against main's build at `b5e30e24c` (toolchain `leanprover/lean4:v4.36.0-rc2`).

## Provenance

- s919 reduction: `META/s919-scope/axiom-sweep/qft-axioms/OSInputDecorative.lean`
  (`os_reconstruction_axiom_iff_existence`) and `NOTES.md` §8.
- s920 collapse: `PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean`.
- Free field: `PhysProof/Physics/QFT/HKClustering/WightmanFreeRealization.lean`
  (`freeWightman`, `freeWightman_hasMassGap_iff`, `freeWightman_isNontrivial`) and
  `PhysProof/Physics/QFT/FreeField/ScalarField.lean` (`assert_pure_kernel freeScalarField`).
- Axiom: `PhysProof/Physics/QFT/Axioms/Reconstruction.lean` (tie `OSReconstructionTwoPointTie`,
  property `OSReconstructionWithMassGapProperty`, axiom at the `axiom` line). Its docstring says
  "No sorry-free witness exists in Mathlib for *any* of the four steps". That remains true of the
  reconstruction steps, but the axiom's statement no longer needs any of them.
