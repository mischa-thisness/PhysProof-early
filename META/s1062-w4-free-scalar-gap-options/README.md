# The s919 free-scalar gap options as proved statements (session 1062, wave 4)

Task `claude-w4-free-scalar-gap-options-2026-11-19`. Author: Claude Code worker (Opus 5.5).
Base `2bba46ffd`. META evidence only: no in-tree statement, label, sorry count or axiom changes.

**Informs decision `s919-free-scalar-gap-normalisation`** (`JOURNAL/continuity/57ba0b3e-…json`,
status open). The record asks which of four statement changes to make for the free massive scalar
`freeScalarField m hm` (`m > 0`), because under Mathlib's `2π`-normalised Fourier kernel the
energy threshold is `2πm` while `freeScalarField_massGap` concludes `hasMassGap m`.

The predicate is `WightmanTheory.hasMassGap`: `BorelPVM.HasGap` of the stored spectral measure of
`energyMomentumOp 0` (no spectral mass in `(0, Δ)`, nonzero projection on `[Δ, ∞)`, `Δ > 0`).
It is not the Haag-Kastler `HKTheory.hasMassGap` of the separate `s1060-hasmassgap-yes1-yes2`
decision.

## What changed since the record was written

In s919 the threshold `2πm` was paper-level. It is now proved in-tree:
`WightmanTie.freeWightman_hasMassGap_iff` (`HKClustering/WightmanFreeRealization.lean`) states
`(freeWightman m hm).hasMassGap Δ ↔ 0 < Δ ∧ Δ ≤ 2πm`, and `WightmanTie.freeWightman_eq` gives
`freeWightman m hm = freeScalarField m hm` by `rfl`. So the record's falsifier ("the threshold is
not `2πm`") is not met: the kernel puts the sharp threshold of the full energy measure at exactly
`2πm` (that statement does not separate out the one-particle sector). What is left is which
statement to name.

## The four options, each proved

File: `FreeScalarGapOptions.lean` (namespace `PhysProof.S1062FreeScalarGapOptions`). Every theorem
below has `#print axioms` = `[propext, Classical.choice, Quot.sound]` and an `assert_pure_kernel`
guard. Hypotheses are written out; `m > 0` (`hm`) throughout unless stated.

| option (record) | theorem | exact statement | already in-tree? |
|---|---|---|---|
| (a) sharp companion `hasMassGap (2πm)` | `isGreatest_hasMassGap` | `IsGreatest {Δ \| (freeScalarField m hm).hasMassGap Δ} (2πm)` | first half yes: `WightmanTie.freeWightman_hasMassGap`, and on this name `FreeScalarCPTWightman.pvm_hasGap` |
| (b) sharpness clause `E((0,Δ)) ≠ 0` for `Δ > 2πm` | `proj_Ioo_eq_zero_iff` | for every real `Δ`: `E((0,Δ)) = 0 ↔ Δ ≤ 2πm` | no as stated; it is a few lines from `FreeScalarCPTWightman.window_proj_ne_zero` |
| (c) gap reads `m` | `isGreatest_hasMassGap_iff`, `rescaled_hasMassGap_iff` | for `μ > 0`, any real `m`: greatest gap of `freeScalarField μ hμ` is `m` ↔ `μ = m/(2π)`; and `(freeScalarField (m/(2π)) _).hasMassGap Δ ↔ 0 < Δ ∧ Δ ≤ m` | no |
| (d) leave as is | `massGap_hypotheses_hold` | both premises of `freeScalarField_massGap` hold at `m`; an `example` applies the conditional theorem to them | conclusion yes: `freeScalarField_massGap_unconditional` |

What each option would cost, read off the statements:

* (a) and (b) are true statements about the current definitions. Adding either to the tree is an
  addition, not a change. With the current proofs they must sit downstream of
  `WightmanFreeRealization` (which imports `ScalarField` transitively), not next to
  `freeScalarField_massGap` in `ScalarField.lean`.
* (c) as proved here is a reparametrisation: the current construction at parameter `m/(2π)`.
  The record's literal (c), editing `massShellRestrictionFn` so the shell is rescaled, is not
  built here (see "Not proved").
* (d) keeps a true theorem whose premises are met, but `m` is not sharp:
  `mass_parameter_not_sharp` proves `m` is not the greatest gap.

## Controls

Kernel-checked, in the main file:

* `mass_parameter_not_sharp`: `¬ IsGreatest {Δ | (freeScalarField m hm).hasMassGap Δ} m`.
* `example`: the strict variant of (b), `∀ Δ, E((0,Δ)) = 0 ↔ Δ < 2πm`, is false (fails at
  `Δ = 2πm`).
* `example`: the inverted factor in (c), parameter `2πm`, does not give greatest gap `m`.
* Instances at `m = 1`: greatest gap `2π`; `E((0,7)) ≠ 0` (since `7 > 2π`); parameter `1/(2π)`
  has `hasMassGap 1`.

Mutants in `controls/`, each EXPECTED TO FAIL, each with a twin that differs only in the claim
and passes (outputs in `receipt.json`):

* `M1MassParameterSharp`: (d) read as sharp. Fails at `linarith` with `h : Δ ≤ 2πm`, `m < Δ`.
* `M2StrictSharpness`: (b) with `<`. Fails at the window width, `(Δ - 2πm)/2 ≤ 0`.
* `M3InvertedRescale`: (c) with `2πm` for `m/(2π)`. Leaves the goal `1 = 2^2 * π^2`.

## Not proved here

* **The literal option (c).** No model with a rescaled `massShellRestrictionFn` is defined. That
  rescaling all four shell coordinates by `1/(2π)` is unitarily equivalent to parameter `m/(2π)`
  (dilation `p ↦ p/(2π)` of `L²(dΩ)`) is paper-level.
* **Time-only rescaling.** In-tree every joint-spectrum coordinate carries the same `2π`
  (`ScalarJointSpectralConstruction.frequency m i = 2π · shell m p i`). Rescaling only the energy
  slot would put one-particle points at `(ω_p, 2πp)`, which leave the forward cone wherever
  `ω_p < 2π|p|`. Only the arithmetic is kernel-checked (`timeOnly_rescaled_shell_exits_cone`:
  for `m > 0` some `p > 0` has `√(p² + m²) < 2πp`). No such model is built or refuted.
* **Units reading.** That `m` is the mass in cycles-per-length units and `2πm` the mass in
  `ħ = c = 1` units is interpretation, not a theorem here.
* **Complete spectrum.** `{0} ∪ [2πm, ∞)` is not proved. In particular `E([Δ, ∞)) ≠ 0` for
  `Δ > 2πm` (spectrum unbounded above) is not proved; no option needs it.
* **Fields.** `hasMassGap` reads only the stored spectral measure. The in-tree
  `WightmanTie.free_net_realizes_zero_field` shows the same gap for the theory with every field
  zero, so none of these statements is about the field operators.

## Departure from the assignment's suggested route

The work item proposed (b) through a new lemma `freeScalarField_proj_Ici_ne_zero` built from
`FreeScalarSchwartzTie.scalarPVMMeasureB_oneParticle`. A grep found
`FreeScalarCPTWightman.window_proj_ne_zero` (`E([2πm, 2πm+ε]) ≠ 0` for every `ε > 0`), which gives
the record's clause by monotonicity, so that lemma was not written. The record's option (b) is
proved as stated; the suggested intermediate lemma is not.

## Declarations

7 theorems + 6 `example`s = 13 declarations, all in `FreeScalarGapOptions.lean`. No root import:
META only (`root_import: null`).

## Reproduce

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> \
  META/s1062-w4-free-scalar-gap-options/FreeScalarGapOptions.lean
```

and the same for each file in `controls/` (mutants exit 1, twins exit 0).
