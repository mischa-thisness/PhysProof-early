# s1062 wave 4: OS acceptance audit and the Yukawa control's exact gap window

- Task: `claude-w4-os-acceptance-yukawa-gap-window-2026-11-19`
- Author: Claude Code worker (Opus 5.5), session 1062, base `2bba46ffd`
- Kind: META evidence. No in-tree statement, axiom, sorry or count changes. Root import: none.
- Informs: open decision `s920-ostheory-test-function-restatement` (repair project
  `os-test-functions`, `docs/STATEMENT-REPAIRS.md` section 2).
- This is evidence for the specification review that decision asks for. **It is not that
  review**, and it does not rule on whether `SchwartzOSMassGapHypotheses` is the right
  mass-gap specification.

## What is proved

`YukawaGapWindow.lean` (namespace `PhysProof.S1062YukawaGapWindow`), sorry-free, every
theorem `#print axioms` ⊆ {propext, Classical.choice, Quot.sound}, with
`assert_pure_kernel` guards:

| Theorem | Statement |
| --- | --- |
| `yukawa_massGapHypotheses_iff` | for `hM : 0 < M` and every real `m'`: `SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint M hM) m' ↔ 0 < m' ∧ m' ≤ M` |
| `positive_rate_alone_insufficient` | `∃ T Δ₀, 0 < Δ₀ ∧ SchwartzOSMassGapHypotheses T Δ₀ ∧ ∀ Δ, Δ₀ < Δ → ¬ SchwartzOSMassGapHypotheses T Δ` (witness: Yukawa at mass 1, `Δ₀ = 1`) |
| `yukawa_gapWindow_eq_freeWightman` | for `hm : 0 < m` and every real `Δ`: the bundle for the Yukawa input at mass `2πm` holds at rate `Δ` iff `(WightmanTie.freeWightman m hm).hasMassGap Δ` |

How the window theorem works:

- `←` (every rate `0 < m' ≤ M` is admitted). The in-tree bound at rate `M`
  (`yukawa_satisfies_massGapHypotheses`) weakens to a smaller rate because the connected
  variance `S₂ (θf) f − (S₁ f)²` is `≥ 0` on this input (`S₁ = 0` and the structure field
  `reflection_pos`). That sign is a property of this input, used as such.
- `→` (no rate above `M` is admitted). For `M < m'` take the level `M' = (M + m')/2`. The
  positive-time witness has strictly positive spectral weight on the spatial momenta with
  `ω_M(ξ) < M'` (`witness_setIntegral_pos`), so its heat matrix element is at least
  `c·e^{−M'τ}` with `c > 0` (`yukawaForm_heat_ge`). The bound `e^{−m'τ}·S` fails for large
  `τ`. This is the argument of the in-tree negative control
  `not_schwartzTwoPointTie_yukawa_of_lt` (`FreeScalarSchwartzTie.lean`), aimed at the
  hypothesis bundle instead of at the tie. No new analytic lemma was needed.

What the third theorem means, and its scope: both sides equal `0 < Δ ∧ Δ ≤ 2πm`. The
Wightman side is the in-tree `WightmanTie.freeWightman_hasMassGap_iff`. It is an equality
of two sets of rates for one model. `hasMassGap` reads only the stored energy spectral
measure, and the in-tree tie constrains the vacuum and the Hamiltonian, not the fields
(`zeroFieldTheory_schwartzTwoPointTie` compiles that blind spot). It is not a general
OS-to-Wightman theorem.

Relation to what was already in the tree:

- Satisfying examples already existed on two nonzero inputs
  (`massiveGaussian_satisfies_massGapHypotheses`, `yukawa_satisfies_massGapHypotheses`).
- Failing controls already existed on two degenerate inputs
  (`not_schwartzOSMassGapHypotheses_zero`, `not_schwartzOSMassGapHypotheses_integralProduct`).
  They fail at every rate because their connected variance is zero.
- The scope note of `SchwartzYukawaControl.lean` said the Yukawa bundle "holds for every
  rate `0 < m' ≤ m`, and nothing here shows that `m` is the gap". The window theorem proves
  the first half and settles the second for the bundle: `M` is the largest admissible rate.
  That alone does not make `M` a spectral gap; the only spectral link is the third theorem,
  at `M = 2πm`, through one model's energy measure. What is new here is a failing control
  on a nonzero input that passes at smaller rates.

## Acceptance table: `docs/STATEMENT-REPAIRS.md` section 2

Items 1-3 and the O(4) note are instantiated as `example`s at the end of
`YukawaGapWindow.lean`. Items 4 and 5 are not Lean items.

| Item | Status | Evidence |
| --- | --- | --- |
| 1. Nonzero continuous translation-invariant functional; why the coboundary proof cannot apply | Met in-tree (not new here) | `OSSchwartz.integral_ne_zero`, `integral_translate`, `unitBump_not_coboundary`, instantiated at every order `n` |
| 2. Inhabited model of the proposed full OS axioms with a nonzero correlation; satisfying and failing mass-gap controls; positive Δ alone must not suffice | **Partly met: two-point scope only** (no full OS specification exists to inhabit; the two-point scope is this work's choice, not one the decision record claims). The gap-control part is met on this input | Yukawa input at mass 1: `≠ zeroSchwartzTwoPoint`, `S₂(θw, w) > 0` for the positive-time witness `w`, passes at rates 1/2 and 1, fails at 2. In-kernel refutations of three naive variants: on the Yukawa input at mass 1, the legacy shape `↔ 0 < m'` and the strict window `m' < 1`; and, over all inputs, "a gapped input is gapped at every positive rate" |
| 3. Old pure-kernel collapse preserved over frozen legacy types | **Partly met in-tree (not new here)**: the collapse regression is present and guarded over the current (legacy) `OSTheory`; no frozen copy of the legacy types exists. Freezing is a migration-time step (`docs/STATEMENT-REPAIR-PROTOTYPES.md`: "Preserve the regression over frozen legacy definitions at migration"), not yet applicable | `OSTheoryCollapse.OSTheory_eq_trivial`, `hasMassGap_iff`, instantiated next to the repaired bundle's refusal of rate 2 |
| 4. Consumer inventory; joint signature review; each remaining axiom reviewed | **Not met** | A dated inventory exists (`docs/STATEMENT-REPAIR-PROTOTYPES.md`, "QFT consumer inventory"). It was not re-run here. The review it asks for is not done |
| 5. Regressions, full library, integrity; report what remains conditional | Not attempted (integrator's step) | This file was checked alone against main's build with `lean-check.sh` |
| O(4) note | Recorded | `SchwartzEuclideanTwoPoint` has no rotation-covariance field. The massive Gaussian control passes the bundle and breaks O(4) (`massiveGaussianSchwartzTwoPoint_not_O4_invariant`). The Yukawa control passes it and is O(4)-invariant by a separate theorem (`yukawaForm_o4_invariant`). Neither the structure nor the bundle enforces Euclidean rotation covariance |

## What is not met or not proved

- **The full OS axioms at the claimed scope.** Item 2 asks for "an inhabited model of the
  proposed full OS axioms". No full Schwartz-domain OS specification exists in the tree yet.
  The model here inhabits `SchwartzEuclideanTwoPoint` (`S₁`, `S₂`, continuity, symmetry,
  time-reflection symmetry, reflection positivity, translation invariance, clustering). It
  has no `n`-point Schwinger family, no rotation-covariance axiom in the structure, and no
  reconstruction. It is a free model, not an interacting one.
- **Arbitrary inputs.** Following DIRECTIVES 2026-10-17 item 1, nothing is stated for an
  arbitrary `T` or an arbitrary bilinear form `B`. No `OSPreHilbert` or `osTimeTranslate`
  lemma was added. The window is proved for the Yukawa family only. The existential
  `positive_rate_alone_insufficient` is witnessed at one point.
- **The specification choice.** The decay clause of `SchwartzOSMassGapHypotheses` compares
  `(θf, timeShift τ f)` with `(θf, f)` one test function at a time. This work does not
  argue for or against that clause, or against a spectral formulation.
- **The massive Gaussian control's window** is not computed here. Its in-tree decay is an
  exact semigroup law at rate `m` (`massiveGaussian_semigroup_law`), so a window `(0, m]`
  is expected by the same two-sided argument, but it is not proved here.
- **The freezing part of item 3.** The collapse proof runs over the live legacy `OSTheory`.
  No frozen legacy copy exists; that happens at migration.
- **Item 4 and item 5** above, and the specification review itself.

## Controls

Mutant and twin pairs in `controls/`, each importing the main module. Every mutant fails
at the false claim; its twin, with the same script on a true instance, passes.

| Pair | Mutant claim | Mutant fails at | Twin |
| --- | --- | --- | --- |
| M1 `M1TopRateRefused` | the Yukawa input at mass 1 is refused at rate 1 | `⊢ False` after rewriting by the window theorem (`¬ (0 < 1 ∧ 1 ≤ 1)`) | rate 2 is refused: passes |
| M2 `M2RateAboveMass` | rate 2 is admitted for mass 1 | the side condition `2 ≤ 1` (`⊢ False`) | rate 1/2 admitted: passes |
| M3 `M3LevelAtMass` | the witness has positive weight on `ω_1(ξ) < 1` | the hypothesis `1 < 1` of `witness_setIntegral_pos` (`⊢ False`); the set is empty since `ω_M ≥ M` (`le_yukawaDispersion`) | level 2: passes |
| M4 `M4MassParameterMatch` | the window at Yukawa mass 1 equals `freeWightman 1`'s gap window | `linarith` on `Δ ≤ 2π → Δ ≤ 1` | Yukawa mass `2π·1`: passes |

M3 shows where the refusal argument stops: it needs a level strictly above `M`, so it can
refuse only rates strictly above `M`. That the rate `M` itself is admitted is the separate
`←` direction of the window theorem.

## Review round (2026-11-19)

Independent verifiers raised five minor claims findings. No theorem statement or proof
changed; the fixes are in wording and status only.

1. Item 3 was marked "Met in-tree", but no frozen legacy copy exists. Now "Partly met".
2. Item 2 was marked "Met", while no full OS specification exists to inhabit, and the
   two-point scope was this work's choice. Now "Partly met: two-point scope only".
3. The docstring of the item-2 example could be read as "the zero input satisfies the
   bundle at every rate". It now says the zero input fails the bundle at every rate.
4. The module header said the file "closes that question for the Yukawa family". It now
   says this holds for the bundle, that `M` is the largest admissible rate, and that this
   does not by itself make `M` a spectral gap.
5. A live-feed event of the first round said M3 shows that "the window is closed at M".
   M3 shows only where the refusal argument stops. That `M` is admitted comes from the
   window theorem's `←` direction. A correction event was emitted, and the receipt records
   it.

## Reproduce

From the worktree root (no `.lake` needed; the script elaborates against main's build):

```sh
S=/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh
W=$(pwd)
$S $W META/s1062-w4-os-acceptance-yukawa-gap-window/YukawaGapWindow.lean --olean
for f in META/s1062-w4-os-acceptance-yukawa-gap-window/controls/*.lean; do $S $W $f; done
```

The controls import the main module, so the main file must be checked with `--olean`
first. Outputs and exit codes are in `receipt.json`.

## Files

- `YukawaGapWindow.lean`: 3 theorems and 6 `example`s (9 declarations).
- `controls/`: 4 mutants (expected to fail) and 4 twins (expected to pass), one `example`
  each. They are evidence files, not library code.
- `receipt.json`: hashes, check outputs, axioms, controls, limitations.
