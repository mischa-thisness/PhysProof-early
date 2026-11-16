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
and is pinned with `assert_pure_kernel`, except `ym_conclusion_of_freeField` and the four
Yang–Mills anchors in the last row (five exceptions in the table). Those five, and the helper
`yangMillsFieldContent_nonempty` (not in the table), add only
`PhysProof.compact_simple_classification`, through `lieDim` in `yangMillsFieldContent`, exactly as
the originals do, and carry no pin. Of the 20 declarations whose axioms the file prints, 14 are
pure kernel and pinned, and these 6 name `compact_simple_classification`. The definitional
helpers `replicate_fieldMap`, `replicate_spinRep` (both `rfl`), `replicate_hasMassGap` and
`replicate_isNontrivial` are not printed separately; they are used by printed, pinned theorems.
The per-declaration list is the `axioms` map in `receipt.json`.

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
   iff `0 < Δ ≤ 2πm`. Take `m = Δ/(2π)`. In this normalisation `m` is only a parameter: the
   largest gap, and so the physical mass, is `2πm = Δ`.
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
  set is `(0, Δ/2]`). The gap conjunct rules witnesses out, so the mass choice does work. This
  negation, not the mutant below, is what establishes that.
- `zeroField_meets_gap_and_tie_not_nontriviality`: the witness with every field set to zero, on
  the same Hilbert space and spectral measure, still has gap `Δ` and meets the tie, and is not
  nontrivial. This shows that nontriviality is the only conjunct that reads `fieldMap`, and the
  free field's one-particle vector `φ(f)Ω` supplies it. It does not show the other two conjuncts
  are empty. The tie is met by `R = 0`. The gap reads only the copied spectral data, and that data
  must still put nonzero spectral mass at or above `Δ` and none in `(0, Δ)` (`BorelPVM.HasGap`,
  `BorelSpectralMeasure.lean`); here the free field's spectral measure supplies it.

Mutants that must fail (`controls/`, outputs in `checks/`):

- `MutantDropNonempty.lean`: the main proof verbatim without `[Nonempty FI]`. It fails with
  `failed to synthesize instance of type class Nonempty FI` (exit 1).
- `MutantLightMass.lean`: one gap-step script (`gap_step`) proves the gap as an inequality,
  rewriting `Δ ≤ 2π · (Δ / D)` to `Δ · D ≤ 2π · Δ` and closing it with `nlinarith`; it never uses
  `le_of_eq`. The same script runs at three mass parameters. `Δ/π` (gap set `(0, 2Δ]`, strict) and
  `Δ/(2π)` (the witness) elaborate pure kernel. `Δ/(4π)` fails with `linarith failed to find a
  contradiction` on the negated goal `2π·Δ < Δ·(4π)` (exit 1, one error, and `#print axioms` shows
  `sorryAx` only for the mutant). Because the heavy twin passes, the failure comes from the false
  gap and not from a script that only handles equality. (The first version of this mutant used
  `le_of_eq` and failed with `4 = 2`, which would also have failed at the heavier, gapped mass
  `Δ/π`. The session-1061 review caught this, and the mutant was rebuilt.)

## Review corrections (session 1061 repair round)

An independent review of the first submission found five wording or control defects. None
touched a theorem statement or proof.

1. The zero-field control had been described as showing that nontriviality is "the one conjunct
   with content" and that the gap is met by "the vacuum sector". Both were wrong; the gap needs
   spectral mass at or above `Δ` (above). Reworded in the module header, the control's docstring
   and this README.
2. This README said four declarations were exempt from the pure-kernel pins; the table has five
   (`ym_conclusion_of_freeField` plus four anchors). Corrected above.
3. The light-mass mutant could not tell a false gap from a script that only handles equality.
   Rebuilt with positive twins (above).
4. The first submission's report said 16 of 20 printed declarations are pure kernel. The log and
   `receipt.json` say 14 (all pinned), and 6 name `compact_simple_classification`.
5. An emitted `explain` event (already in the feed, outside this directory) said "a free particle
   of mass Δ/(2π)". In the in-tree normalisation `Δ/(2π)` is the mass parameter, and the
   physical mass is `2π · Δ/(2π) = Δ`. A correcting event was emitted in the repair round.

## Review corrections (session 1061, second round)

The second review found one wording defect, in two docstrings. No statement or proof changed,
and all three check logs came out byte-identical on re-run.

6. Two docstrings said the witness does not depend on inputs that it does depend on.
   `os_reconstruction_with_mass_gap_statement` said its `os`, `Δ` and `hgap` "play no role in
   the witness"; but `Δ` sets the mass parameter `Δ/(2π)` and `hgap.1` supplies `0 < Δ`. Only
   `os` and the rest of `hgap` are unused. `one_witness_for_every_input` said the axiom's theory
   "need not depend on its input at all"; that holds for the OS input `os`, not for `Δ`, since
   no single theory has gap `Δ` at every `Δ > 0` (countable additivity would leave no spectral
   mass in `(0, ∞)`; argued in the docstring, not kernel-checked). Both docstrings now say so.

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
  `PhysProof/Physics/QFT/FreeField/ScalarField.lean` (`assert_pure_kernel freeScalarField` at
  lines 1718 and 2156; its module docstring says the locality axiom was retired 2026-11-13).
  Note for the integrator, not changed here: the module docstring of
  `WightmanFreeRealization.lean` (lines 9–10) still says `freeScalarField`'s only project axiom is
  the private `freeScalarField_locality_axiom`. That is stale against `ScalarField.lean` and
  should get a separate in-tree fix. This directory's pure-kernel claims rest on the
  `#print axioms` output in `checks/`, not on either docstring.
- Axiom: `PhysProof/Physics/QFT/Axioms/Reconstruction.lean` (tie `OSReconstructionTwoPointTie`,
  property `OSReconstructionWithMassGapProperty`, axiom at the `axiom` line). Its docstring says
  "No sorry-free witness exists in Mathlib for *any* of the four steps". That remains true of the
  reconstruction steps, but the axiom's statement no longer needs any of them.
