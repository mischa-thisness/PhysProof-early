/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: lattice_limit_statement_audit
label: latticeGap statement ladder — executed
phase: 4
difficulty: medium
blocks:
blockedBy: lattice_limit
desc: Executes the refused-escape registry's own never-run claims about latticeGapSurvivesContinuumLimit_unconditional, and measures exactly where the statement acquires content. Three rungs, all kernel-checked. (1) As written, with the gap function existentially quantified, the conclusion is EQUIVALENT to "there exists a positive real" — proved as an iff, so the compact-group binder and every instance on it are inert and the theorem certifies nothing about lattice gauge theory. (2) Pinning the gap to the LatticeMassGap formula but leaving the two eigenvalue functions existential does NOT remove the escape — the s573 witness exp(-a)/exp(-2a) gives gap identically 1, now exhibited rather than asserted. (3) With the eigenvalue pair DEFINED the statement finally has content, and the audit shows both arms: a defined pair for which it FAILS (ev1 = exp(-a^2), gap = a, no uniform positive floor) and the 2-D SU(N) transfer-matrix pair for which it HOLDS with gapBound = g^2 N / 2. Correction (2026-11-07, from s920): that 2-D pair is a closed-form exponential family written as a def, and at (g,N) = (1,2) its ratio is the s573 gaming witness; at a fixed coupling the rung-3 form is false over the defined 4-D pair. The section "Rung 3 revisited" lands these findings and the conditions an honest restatement needs.
relevance: latticeGapSurvivesContinuumLimit_unconditional is the tree's most neglected attackable target (counts as recorded at s855, not re-measured on 2026-11-07: 55 sessions since a real attempt, 22 real attempts). Every attempt was spent on a statement whose own NOTE, and whose refused-escape registry entry, already recorded two suspicions in prose. Neither had been executed. Executing them converts a self-authored bail reason into a corroborated statement finding, which is what the Effort Protocol requires before a target may leave the attackable pool. The remedy this file first named (restate over defined eigenvalue functions, as the 2-D export is stated) was superseded by s920: at a fixed coupling that form is false, and an honest restatement also needs a coupling map beta(a) fixed without the gap. The target itself is deliberately NOT closed by this file.
diffRationale: Medium. The three witnesses are short exp/log computations; the value is in identifying which of the three rungs is the honest one and proving both arms at that rung rather than only the flattering one.
ref: LatticeLimit.lean s468/s573/s579 NOTEs; TransferMatrix.lean s797 export; .refused-escapes.json entry (refused since s579)
url: https://link.springer.com/article/10.1007/BF01212448
links:
  - Balaban UV stability | https://doi.org/10.1007/BF01212448 | paper
  - Effort Protocol (bail must be earned) | https://physproof.thisness.us/ | docs
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-19
---
# The `latticeGap` statement ladder, executed

`LatticeLimit.lean`'s proof-body NOTE and `.refused-escapes.json` between them
record two claims about `latticeGapSurvivesContinuumLimit_unconditional`:

1. "Constant-witness escape (e.g. `latticeGap a := 1`) is REFUSED here" — the
   reason the `sorry` is preserved;
2. "s573 finding shows tying `latticeGap` to the `LatticeMassGap` formula does
   NOT remove the escape (`exp(-a)/exp(-2a)` game)" — the reason the obvious
   repair is not the repair.

Both are true. Neither had been run. This module runs them, and then asks the
question neither had asked: *at which rung does the statement start to have
content?*

## The ladder

| Rung | What is quantified | Verdict |
|------|--------------------|---------|
| 1 — as written | `∃ latticeGap : ℝ → ℝ` free | `↔ ∃ x : ℝ, 0 < x`. No content. |
| 2 — formula-pinned | `∃ ev₀ ev₁ : ℝ → ℝ` free | still gameable (gap ≡ 1). No content. |
| 3 — pair defined | `ev₀ ev₁` given | **falsifiable**; satisfied by the 2-D closed form. |

Rung 3 is where the statement first becomes falsifiable, and it is the rung
`latticeGapSurvives_2D_SUN_export` occupies for the exactly-solvable 2-D
subclass.

**Correction (2026-11-07, from s920).** The s855 text here named the remedy
"restate it at rung 3", the `transferEv`-parameterised form, with the 4-D
construction of that pair as what stays open. That remedy is withdrawn:

* the 2-D pair is a closed-form exponential family written as a `def`, and at
  `(g, N) = (1, 2)` its ratio is the s573 gaming witness (`ratio_2D_family`);
* a defined, axiom-free 4-D pair already exists (`Targets/MassGapFromLattice.lean`),
  and at a fixed coupling the rung-3 form over it is false for all spacings
  (`lattice_massGap_uniform_hbound_unsatisfiable`) and one-number positivity
  near the continuum (`targets_near_continuum_iff`);
* an honest restatement needs a coupling map `β(a)` fixed without the gap, a
  volume-uniform rate, and spacings near the continuum only
  (`existential_coupling_iff`, `gap_renormalised_trap`, `HonestShape`).

Do not restate the target over `transferEv0`/`transferEv1`. The section
"Rung 3 revisited" below carries the kernel lemmas;
`LatticeGapRung4Objects.lean` defines candidate objects and asserts the
rung-4 shape for no `N ≥ 2`; at `N ≤ 1` (a one-point gauge group) that shape
is a degenerate theorem there (`latticeGapRung4_zero`, `latticeGapRung4_one`).

## What is NOT done here

`latticeGapSurvivesContinuumLimit_unconditional` is **not closed**. Rung 1's
proof is one `exact` away from closing it, and that is precisely the escape
the s468 NOTE refuses and `.refused-escapes.json` has registered since s579.
Proving the escape exists is the finding; taking it would be the fraud.

## A blind spot this module walked into — and the correction (s855 → s856)

`targetConclusion_iff_exists_pos` closes an ∃-bearing goal with the constant
witness `fun _ => x`, and `detect-degenerate-witness.py` did not flag it.

**Session 855 recorded the wrong reason for that, and session 856 falsified
it.** The s855 note blamed an indirection: the constant lambda sits inside the
`mpr` branch of an `Iff`, so — the argument went — the scanner's proof-head
matching could not see one hop past it. Tested directly in s856, that is
false. The scanner is textual and does not care about hops: a witness of the
form `foo.mpr ⟨fun _ => 0, h⟩` **is** flagged. What actually blocked it was
much simpler and entirely local — `CONST_LAMBDA_RE` recognised only *literal*
constants (`fun _ => 0`, `trivial`, `default`, …) and `fun _ => x` returns a
bound *variable*, which discards its argument just as completely but did not
match the pattern.

The gap is now closed at the scanner (s856,
`constant-identifier-witness`), deliberately as a **separate and weaker**
class: a first run returned 21 raw hits, of which 10 were `fun _ => rfl` — a
proof term, not a witness — and among the remainder
`isAware_underdetermines` uses `fun _ => true` as its *intended* witness,
since the theorem's content is that two systems differing only in that
constant flag are both aware. Constant is sometimes exactly right. So the
check is rated `medium`, is named for the syntax it matches rather than for a
verdict, and says so in its own detail line.

The episode is left written down because it is the more useful half: a
mechanism asserted from a plausible story survived a commit, and only
execution killed it. Four probes, one of which was a false red from an
unrelated import error. -/

import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory
import PhysProof.Physics.QFT.Constructive.TransferMatrix
import PhysProof.Targets.MassGapFromLattice
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof.Constructive

namespace LatticeLimitStatementAudit

open Real

/-! ## Rung 1 — the statement as written -/

/-- The conclusion of `latticeGapSurvivesContinuumLimit_unconditional`,
transcribed verbatim with the compact-group binder dropped.

Dropping the binder is not a weakening: `_G`, `Group _G`, `TopologicalSpace _G`
and `CompactSpace _G` appear nowhere in the body, which is why the target's
binders are underscore-prefixed and honest — and also why the theorem
certifies nothing about any particular gauge group. -/
def TargetConclusion : Prop :=
  ∃ (gapBound : ℝ), 0 < gapBound ∧
    ∃ (latticeGap : ℝ → ℝ),
      (∀ (a : ℝ), 0 < a → gapBound ≤ latticeGap a) ∧
      (∀ (a : ℝ), 0 < a → 0 < latticeGap a)

/-- **Rung 1, exactly measured: the statement as written says "some positive
real exists", and nothing else.**

An `iff`, not merely a witness. The left-to-right direction shows the
statement implies no more than positivity of one number; right-to-left shows
positivity of one number implies the whole statement, via the constant
function. So the content of `latticeGapSurvivesContinuumLimit_unconditional`
as currently typed is `∃ x : ℝ, 0 < x` — a theorem of ordered fields, with no
lattice, no spacing, no transfer matrix and no gauge group in it.

This is the machine-checked form of the s468 NOTE's "constant-witness escape".
The escape is REFUSED at the target; here it is exhibited, in a module whose
name says what it is. -/
theorem targetConclusion_iff_exists_pos :
    TargetConclusion ↔ ∃ x : ℝ, 0 < x := by
  constructor
  · rintro ⟨gapBound, hpos, _⟩
    exact ⟨gapBound, hpos⟩
  · rintro ⟨x, hx⟩
    exact ⟨x, hx, fun _ => x, fun _ _ => le_rfl, fun _ _ => hx⟩

/-- The immediate corollary: the target's conclusion is a theorem. Stated so
that the finding cannot be read as conditional on anything. -/
theorem targetConclusion_holds : TargetConclusion :=
  targetConclusion_iff_exists_pos.mpr ⟨1, one_pos⟩

/-! ## Rung 2 — pinning the gap to the formula, eigenvalues still free -/

/-- The gap statement with the gap function pinned to the physical formula
`LatticeMassGap ev₀ ev₁ a = -log (ev₁ / ev₀) / a`, for a GIVEN eigenvalue
pair. This is the shape `latticeGapSurvives_2D_SUN_export` already proves for
the exactly-solvable 2-D subclass. -/
def PinnedGap (ev₀ ev₁ : ℝ → ℝ) : Prop :=
  ∃ (gapBound : ℝ), 0 < gapBound ∧
    ∀ (a : ℝ), 0 < a → gapBound ≤ LatticeMassGap (ev₀ a) (ev₁ a) a

/-- **Rung 2, executed: pinning the formula while leaving the eigenvalue
functions existential does not remove the escape.**

`.refused-escapes.json` has carried this as prose since s579 ("s573 finding
shows tying `latticeGap` to the `LatticeMassGap` formula does NOT remove the
escape — `exp(-a)/exp(-2a)` game"). Here is the witness, with its value
pinned: for `ev₀ a = exp(-a)` and `ev₁ a = exp(-2a)` the mass gap is
identically `1` at every spacing, so an existentially-quantified pair
satisfies the pinned statement with no physics in it either.

The moral is not that the formula is wrong; it is that a formula whose inputs
are existentially quantified transmits no more constraint than the free
function did. -/
theorem formulaPinned_existential_is_gameable :
    ∃ (ev₀ ev₁ : ℝ → ℝ),
      PinnedGap ev₀ ev₁ ∧ ∀ a : ℝ, 0 < a → LatticeMassGap (ev₀ a) (ev₁ a) a = 1 := by
  refine ⟨fun a => Real.exp (-a), fun a => Real.exp (-(2 * a)), ?_, ?_⟩
  · refine ⟨1, one_pos, fun a ha => ?_⟩
    have h : LatticeMassGap (Real.exp (-a)) (Real.exp (-(2 * a))) a = 1 := by
      have ha' : a ≠ 0 := ne_of_gt ha
      rw [LatticeMassGap, ← Real.exp_sub, Real.log_exp]
      field_simp
      norm_num
    exact le_of_eq h.symm
  · intro a ha
    have ha' : a ≠ 0 := ne_of_gt ha
    rw [LatticeMassGap, ← Real.exp_sub, Real.log_exp]
    field_simp
    norm_num

/-! ## Rung 3 — the eigenvalue pair defined: both arms -/

/-- **Rung 3, negative arm: with the pair DEFINED the statement can fail.**

Take `ev₀ ≡ 1` and `ev₁ a = exp(-a²)`. Then
`LatticeMassGap 1 (exp(-a²)) a = a`, which has no positive uniform lower
bound as the spacing shrinks — halving any candidate bound refutes it.

This is what "the statement has content" means: at this rung there exist
inputs that make it false. Rungs 1 and 2 admit no such inputs, which is
exactly why they certify nothing. -/
theorem definedPair_can_fail :
    ¬ PinnedGap (fun _ => 1) (fun a => Real.exp (-(a ^ 2))) := by
  rintro ⟨c, hc, h⟩
  have key : ∀ a : ℝ, 0 < a →
      LatticeMassGap 1 (Real.exp (-(a ^ 2))) a = a := by
    intro a ha
    have ha' : a ≠ 0 := ne_of_gt ha
    rw [LatticeMassGap, div_one, Real.log_exp, neg_neg]
    field_simp
  have hhalf : (0 : ℝ) < c / 2 := by linarith
  have := h (c / 2) hhalf
  rw [key (c / 2) hhalf] at this
  linarith

/-- **Rung 3, positive arm: the physically defined pair satisfies it.**

The 2-D SU(N) transfer-matrix eigenvalues — `transferEv0`/`transferEv1`,
DEFINED functions, not existential witnesses — satisfy the pinned statement
with `gapBound = g²N/2`, achieved with equality at every spacing. Delegates to
`latticeGapSurvives_2D_SUN_export` (s797).

Together with `definedPair_can_fail` this is the two-sided control the
finding needs: at rung 3 the predicate separates inputs.

Correction (2026-11-07, from s920). The pair here is a closed-form
exponential family, `exp (-(g² N / 2) a)` over `1` (`ratio_2D_family`), not
the spectrum of an in-tree operator, so this arm certifies a property of a
formula. The s855 text went on to call the rung-3 form over the 4-D Wilson
pair "the honest target". At a fixed coupling it is false over any
spacing-independent pair (`fixed_all_spacings_false`,
`lattice_massGap_uniform_hbound_unsatisfiable`); the honest shape needs a
gap-independent coupling map as well (`HonestShape`, section "Rung 3
revisited"). -/
theorem definedPair_can_hold (g : ℝ) (N : ℕ) (hg : 0 < g) (hN : 0 < N) :
    PinnedGap (fun a => transferEv0 g a) (fun a => transferEv1 g N a) :=
  latticeGapSurvives_2D_SUN_export g N hg hN

/-- **The ladder in one statement.** Rung 1 is unfalsifiable, rung 3 is
falsifiable and satisfiable — so the difference between the target as written
and the target as intended is not a matter of difficulty but of whether the
sentence can be wrong at all.

The satisfying conjunct is the `(g, N) = (1, 2)` instance of the 2-D closed
form, whose ratio `ev₁ / ev₀` equals the s573 rung-2 gaming witness at every
spacing (`ratio_2D_family` and the `example` after it). So "satisfiable" is
shown by a formula, not by a transfer operator (correction 2026-11-07,
from s920). -/
theorem statement_ladder_summary :
    TargetConclusion ∧
    (¬ PinnedGap (fun _ => 1) (fun a => Real.exp (-(a ^ 2)))) ∧
    PinnedGap (fun a => transferEv0 1 a) (fun a => transferEv1 1 2 a) :=
  ⟨targetConclusion_holds, definedPair_can_fail,
    definedPair_can_hold 1 2 one_pos (by norm_num)⟩

-- Type-check verification (Core Principle 6)
#check @targetConclusion_iff_exists_pos
#check @formulaPinned_existential_is_gameable
#check @definedPair_can_fail
#check @definedPair_can_hold
#check @statement_ladder_summary

-- Inline probe (Core Principle 6): the rung-3 failure is not an artefact of
-- the particular exponent — the gap for this pair IS the spacing, so it goes
-- to zero along any sequence of spacings that does.
example : LatticeMassGap 1 (Real.exp (-((1 : ℝ) / 4) ^ 2)) (1 / 4) = 1 / 4 := by
  rw [LatticeMassGap, div_one, Real.log_exp, neg_neg]
  norm_num

/-! ## Rung 3 revisited (s920): the positive arm is a closed form, and what a
restatement needs

The ladder above stops at rung 3 with a positive arm, `definedPair_can_hold`,
over the 2-D pair `transferEv0`/`transferEv1`. The s920 re-verification
(`META/s920-wall-reverify/VERDICTS.md`, lattice-gap section; probes P2-P4 in
`META/s920-wall-reverify/latticeGapSurvivesContinuumLimit_unconditional/`)
found that this arm is weaker than it reads and that rung 3 is not where an
honest restatement lives. This section lands those findings in the kernel.

* The 2-D pair is a closed-form exponential family written as a `def`
  (`ratio_2D_family`). At `(g, N) = (1, 2)`, the instance
  `statement_ladder_summary` uses, its ratio is the s573 gaming witness
  `exp (-2a) / exp (-a)`. That no in-tree declaration links the pair to an
  operator spectrum is a dated source-grep finding, not a theorem: on
  2026-11-07, `git grep -w` over `PhysProof/` finds `transferEv0`,
  `transferEv1` and `transferEigenvalue2D` only in `TransferMatrix.lean`,
  `LatticeLimit.lean` and this file.
* Over the defined, axiom-free 4-D `sSup` pair of
  `Targets/MassGapFromLattice.lean` at one fixed coupling, the all-spacings form
  is false (`lattice_massGap_uniform_hbound_unsatisfiable`) and the
  near-continuum form is positivity of one lattice number
  (`targets_near_continuum_iff`). That pair's spectral facts (nonemptiness,
  boundedness, simplicity of the top eigenvalue) are unproved, so it is not
  "the 4-D spectrum".
* For any spacing-free lattice-units rate `m`: at fixed coupling the
  all-spacings form is false and the near-continuum form is one-number
  positivity (`fixed_all_spacings_false`, `fixed_bounded_spacings_iff`). With
  an existential coupling map the form holds exactly when `m` is unbounded
  (`existential_coupling_iff`), so a strong-coupling-shaped rate games it
  (`existential_coupling_gamed`). A map defined from the gap itself makes the
  bound true by construction (`gap_renormalised_trap`).
* Only when the rate and the coupling map are both defined does the shape
  separate inputs (`HonestShape`, `honest_shape_holds`, `honest_shape_fails`).
  `LatticeGapRung4Objects.lean` defines a gap-free one-loop map and a
  volume-uniform cluster rate for this shape, and asserts the result for no
  `N ≥ 2` (at `N ≤ 1` it is a degenerate theorem, `latticeGapRung4_one`).

None of this touches `latticeGapSurvivesContinuumLimit_unconditional`, which
keeps its `sorry`. -/

/-- `transferEv1` is its closed form by `rfl`: the 2-D first-excited
"eigenvalue" is the expression `exp (-(g²) N a / 2)` written as a `def`. -/
theorem transferEv1_closed_form (g : ℝ) (N : ℕ) (a : ℝ) :
    transferEv1 g N a = Real.exp (-(g ^ 2) * (N : ℝ) * a / 2) := rfl

/-- **The rung-3 positive arm is one exponential family.** For every coupling
`g`, every `N` and every spacing `a`,
`transferEv1 g N a / transferEv0 g a = exp (-(g² N / 2) · a)`.

So the 2-D "defined pair" is a closed-form exponential family. Its gap is the
constant `g² N / 2` (`latticeMassGap_transferEv_eq`), and at `(g, N) = (1, 2)`
its ratio equals the s573 rung-2 gaming witness `exp (-2a) / exp (-a)` (the
`example` below). What this does NOT say: it does not say the 2-D formula is
wrong physics (it is the Migdal heat-kernel spectrum), and it does not say
anything about operators; it is an identity between real expressions. That no
in-tree declaration derives the pair from an operator is a separate, dated
source-grep finding (section docstring above), and together the two mean
`definedPair_can_hold` certifies a property of a formula, not of a transfer
operator. -/
theorem ratio_2D_family (g : ℝ) (N : ℕ) (a : ℝ) :
    transferEv1 g N a / transferEv0 g a = Real.exp (-(g ^ 2 * (N : ℝ) / 2) * a) := by
  rw [transferEv0_eq_one, div_one, transferEv1_closed_form]
  congr 1
  ring

-- The instance `statement_ladder_summary` uses, (g, N) = (1, 2), is the s573 ratio ...
example (a : ℝ) :
    transferEv1 1 2 a / transferEv0 1 a = Real.exp (-(2 * a)) / Real.exp (-a) := by
  rw [ratio_2D_family, ← Real.exp_sub]
  congr 1
  push_cast
  ring

-- ... and so it has the s573 witness's `LatticeMassGap` at every spacing.
example (a : ℝ) :
    LatticeMassGap (transferEv0 1 a) (transferEv1 1 2 a) a =
      LatticeMassGap (Real.exp (-a)) (Real.exp (-(2 * a))) a := by
  have h : transferEv1 1 2 a / transferEv0 1 a = Real.exp (-(2 * a)) / Real.exp (-a) := by
    rw [ratio_2D_family, ← Real.exp_sub]
    congr 1
    push_cast
    ring
  unfold LatticeMassGap
  rw [h]

/-- **The defined 4-D pair at a fixed coupling, near the continuum, is one
number's positivity (s920 P3).** Over the axiom-free `sSup` pair of
`Targets/MassGapFromLattice.lean`, the near-continuum form
`∃ c > 0, ∀ a ∈ (0, a₀], c ≤ latticeMassGap β a` holds iff
`0 < -log (λ₁ / λ₀)` at the one coupling `β`. The spacing binder is inert,
because that transfer matrix takes no spacing and `latticeMassGap = C / a`.

Together with `lattice_massGap_uniform_hbound_unsatisfiable` (the all-spacings
form is false), this shows that restating the target over this pair at fixed
`β`, "exactly as 2-D is stated", is either false or a finite-lattice
statement. What this does NOT prove: anything about the sign of
`-log (λ₁ / λ₀)`; the pair's spectral facts are unproved, and an empty or
unbounded eigenvalue set makes the `sSup` a junk value. -/
theorem targets_near_continuum_iff {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [PhysProof.CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    (N : ℕ) (β : ℝ) (trace : G → ℝ) (n : ℕ) (htrace : Continuous trace)
    (a₀ : ℝ) (ha₀ : 0 < a₀) :
    (∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → a ≤ a₀ →
        c ≤ PhysProof.latticeMassGap (G := G) (N := N) β a trace n htrace) ↔
      0 < -Real.log
        (PhysProof.transferMatrix_secondEigenvalue (G := G) (N := N) β trace n htrace /
          PhysProof.transferMatrix_largestEigenvalue (G := G) (N := N) β trace n htrace) := by
  set C : ℝ := -Real.log
    (PhysProof.transferMatrix_secondEigenvalue (G := G) (N := N) β trace n htrace /
      PhysProof.transferMatrix_largestEigenvalue (G := G) (N := N) β trace n htrace)
    with hC
  have hgap : ∀ a : ℝ,
      PhysProof.latticeMassGap (G := G) (N := N) β a trace n htrace = C / a := by
    intro a; simp only [PhysProof.latticeMassGap, hC]; ring
  simp only [hgap]
  constructor
  · rintro ⟨c, hc, h⟩
    have h1 := h a₀ ha₀ le_rfl
    rw [le_div_iff₀ ha₀] at h1
    nlinarith
  · intro hCpos
    refine ⟨C / a₀, div_pos hCpos ha₀, fun a ha hle => ?_⟩
    exact div_le_div_of_nonneg_left hCpos.le ha hle

/-- **Any spacing-free rate at fixed coupling: the all-spacings form is false
(s920 P2 B).** A lattice-units rate at one coupling is one number `C`, and the
physical gap at spacing `a` is `C / a`; no positive floor holds for all
`a > 0`. This generalises `lattice_massGap_uniform_hbound_unsatisfiable` from
the Targets pair to every spacing-free rate. -/
theorem fixed_all_spacings_false (C : ℝ) :
    ¬ ∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → c ≤ C / a := by
  rintro ⟨c, hc, h⟩
  have hpos : 0 < |C| + 1 := by positivity
  have ha : 0 < (|C| + 1) / c := by positivity
  have h1 := h _ ha
  rw [div_div_eq_mul_div, le_div_iff₀ hpos] at h1
  nlinarith [le_abs_self C]

/-- **Any spacing-free rate at fixed coupling, near the continuum: one-number
positivity (s920 P2 B').** -/
theorem fixed_bounded_spacings_iff (C a₀ : ℝ) (ha₀ : 0 < a₀) :
    (∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → a ≤ a₀ → c ≤ C / a) ↔ 0 < C := by
  constructor
  · rintro ⟨c, hc, h⟩
    have h1 := h a₀ ha₀ le_rfl
    rw [le_div_iff₀ ha₀] at h1
    nlinarith
  · intro hC
    refine ⟨C / a₀, div_pos hC ha₀, fun a ha hle => ?_⟩
    exact div_le_div_of_nonneg_left hC.le ha hle

/-- **An existential coupling map is gameable exactly when the rate is
unbounded (s920 P2 C).** For a lattice-units rate `m`, "some coupling map
`β(a)` gives the physical gap `m (β a) / a` a positive floor at every
spacing" is equivalent to `m` being unbounded above. It is a property of the
range of `m`, not of the continuum limit. -/
theorem existential_coupling_iff (m : ℝ → ℝ) :
    (∃ β : ℝ → ℝ, ∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → c ≤ m (β a) / a) ↔
      ¬ BddAbove (Set.range m) := by
  constructor
  · rintro ⟨β, c, hc, h⟩ ⟨M, hM⟩
    have hpos : 0 < |M| + 1 := by positivity
    have ha : 0 < (|M| + 1) / c := by positivity
    have h1 := h _ ha
    rw [le_div_iff₀ ha] at h1
    have h2 : m (β ((|M| + 1) / c)) ≤ M := hM ⟨_, rfl⟩
    have h3 : c * ((|M| + 1) / c) = |M| + 1 := by field_simp
    rw [h3] at h1
    linarith [le_abs_self M]
  · intro hnb
    rw [not_bddAbove_iff] at hnb
    have hex : ∀ a : ℝ, ∃ b : ℝ, a < m b := by
      intro a
      obtain ⟨y, ⟨b, rfl⟩, hy⟩ := hnb a
      exact ⟨b, hy⟩
    choose β hβ using hex
    refine ⟨β, 1, one_pos, fun a ha => ?_⟩
    rw [le_div_iff₀ ha, one_mul]
    exact (hβ a).le

/-- A strong-coupling-shaped rate, `-log b` (unbounded as `b → 0⁺`), is
unbounded above. -/
theorem neg_log_unbounded : ¬ BddAbove (Set.range (fun b : ℝ => -Real.log b)) := by
  rw [not_bddAbove_iff]
  intro M
  refine ⟨M + 1, ⟨Real.exp (-(M + 1)), ?_⟩, by linarith⟩
  simp [Real.log_exp]

/-- **The existential-coupling form is gamed by a strong-coupling rate.** With
`m = -log`, some coupling map satisfies the all-spacings bound; it does so by
driving the coupling towards strong coupling, the opposite of asymptotic
freedom. So the coupling map must be defined, never existential. -/
theorem existential_coupling_gamed :
    ∃ β : ℝ → ℝ, ∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → c ≤ -Real.log (β a) / a :=
  (existential_coupling_iff (fun b : ℝ => -Real.log b)).mpr neg_log_unbounded

/-- Negative arm of the existential-coupling form: a bounded rate (here `0`)
cannot satisfy it. -/
theorem existential_coupling_bounded_fails :
    ¬ ∃ β : ℝ → ℝ, ∃ c : ℝ, 0 < c ∧
      ∀ a : ℝ, 0 < a → c ≤ (fun _ : ℝ => (0 : ℝ)) (β a) / a := by
  intro h
  exact ((existential_coupling_iff (fun _ : ℝ => (0 : ℝ))).mp h)
    ⟨0, by rintro _ ⟨_, rfl⟩; exact le_rfl⟩

/-- **The honest shape (s920 P2 D):** a DEFINED coupling-versus-spacing map `β`
and a DEFINED lattice-units rate `m`, with the physical gap `m (β a) / a`
bounded below for spacings `a ∈ (0, a₀)` only. -/
def HonestShape (m β : ℝ → ℝ) (a₀ : ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → a < a₀ → c ≤ m (β a) / a

/-- Positive arm: the rate `exp (-b)` along the map `log a⁻¹` has physical gap
`1` at every spacing. -/
theorem honest_shape_holds :
    HonestShape (fun b => Real.exp (-b)) (fun a => Real.log a⁻¹) 1 := by
  refine ⟨1, one_pos, fun a ha _ => ?_⟩
  change 1 ≤ Real.exp (-Real.log a⁻¹) / a
  rw [Real.log_inv, neg_neg, Real.exp_log ha, div_self ha.ne']

/-- Negative arm: the rate `exp (-2b)` along the same map has physical gap `a`,
with no positive floor near the continuum. With `honest_shape_holds`, the
shape separates inputs once both objects are defined. -/
theorem honest_shape_fails :
    ¬ HonestShape (fun b => Real.exp (-(2 * b))) (fun a => Real.log a⁻¹) 1 := by
  rintro ⟨c, hc, h⟩
  have key : ∀ a : ℝ, 0 < a → Real.exp (-(2 * Real.log a⁻¹)) / a = a := by
    intro a ha
    rw [Real.log_inv, mul_neg, neg_neg, two_mul, Real.exp_add, Real.exp_log ha]
    field_simp
  set a : ℝ := min (c / 2) (1 / 2) with ha_def
  have ha : 0 < a := lt_min (by linarith) (by norm_num)
  have ha1 : a < 1 := lt_of_le_of_lt (min_le_right _ _) (by norm_num)
  have hac : a ≤ c / 2 := min_le_left _ _
  have h1 := h a ha ha1
  simp only at h1
  rw [key a ha] at h1
  linarith

/-- **The gap-renormalised trap (s920 P4).** If the coupling map is DEFINED by
the renormalisation condition "the lattice gap at `β(a)` equals `M · a`", the
honest shape holds for every `M > 0` by construction. A restatement must fix
`β(a)` by an independent prescription (perturbative asymptotic scaling, or a
different observable such as the string tension). -/
theorem gap_renormalised_trap (m β : ℝ → ℝ) (M a₀ : ℝ) (hM : 0 < M)
    (hren : ∀ a : ℝ, 0 < a → m (β a) = M * a) : HonestShape m β a₀ := by
  refine ⟨M, hM, fun a ha _ => ?_⟩
  rw [hren a ha, mul_div_assoc, div_self ha.ne', mul_one]

-- The trap is inhabited: `m = id`, `β a = 2a` renormalises the gap to `2a`.
example : HonestShape id (fun a => 2 * a) 1 :=
  gap_renormalised_trap id (fun a => 2 * a) 2 1 (by norm_num) (fun _ _ => rfl)

#check @ratio_2D_family
#check @targets_near_continuum_iff
#check @existential_coupling_iff
#check @existential_coupling_gamed
#check @honest_shape_holds
#check @honest_shape_fails
#check @gap_renormalised_trap

end LatticeLimitStatementAudit

end PhysProof.Constructive

-- ============================================================
-- Sorry regression guards
namespace PhysProof.Constructive
assert_no_sorry LatticeLimitStatementAudit.targetConclusion_iff_exists_pos
assert_no_sorry LatticeLimitStatementAudit.targetConclusion_holds
assert_no_sorry LatticeLimitStatementAudit.formulaPinned_existential_is_gameable
assert_no_sorry LatticeLimitStatementAudit.definedPair_can_fail
assert_no_sorry LatticeLimitStatementAudit.definedPair_can_hold
assert_no_sorry LatticeLimitStatementAudit.statement_ladder_summary
-- s920 rung-3-revisited section (2026-11-07)
assert_no_sorry LatticeLimitStatementAudit.transferEv1_closed_form
assert_no_sorry LatticeLimitStatementAudit.ratio_2D_family
assert_no_sorry LatticeLimitStatementAudit.targets_near_continuum_iff
assert_no_sorry LatticeLimitStatementAudit.fixed_all_spacings_false
assert_no_sorry LatticeLimitStatementAudit.fixed_bounded_spacings_iff
assert_no_sorry LatticeLimitStatementAudit.existential_coupling_iff
assert_no_sorry LatticeLimitStatementAudit.neg_log_unbounded
assert_no_sorry LatticeLimitStatementAudit.existential_coupling_gamed
assert_no_sorry LatticeLimitStatementAudit.existential_coupling_bounded_fails
assert_no_sorry LatticeLimitStatementAudit.honest_shape_holds
assert_no_sorry LatticeLimitStatementAudit.honest_shape_fails
assert_no_sorry LatticeLimitStatementAudit.gap_renormalised_trap
end PhysProof.Constructive
-- ============================================================

-- ============================================================
-- Pure-kernel guards: the whole ladder rides Mathlib exp/log plus the
-- s797 2-D export — no project axiom, no sorry, no native_decide.
namespace PhysProof.Constructive.LatticeLimitStatementAudit
assert_pure_kernel targetConclusion_iff_exists_pos
assert_pure_kernel targetConclusion_holds
assert_pure_kernel formulaPinned_existential_is_gameable
assert_pure_kernel definedPair_can_fail
assert_pure_kernel statement_ladder_summary
-- hardening added 2026-11-07 (review): base declarations that had no guard.
assert_pure_kernel TargetConclusion
assert_pure_kernel PinnedGap
assert_pure_kernel definedPair_can_hold
-- s920 rung-3-revisited section (2026-11-07): the new audit lemmas, and the
-- defined 4-D Targets pair the corrected LatticeLimit.lean NOTE cites as axiom-free.
assert_pure_kernel transferEv1_closed_form
assert_pure_kernel ratio_2D_family
assert_pure_kernel targets_near_continuum_iff
assert_pure_kernel fixed_all_spacings_false
assert_pure_kernel fixed_bounded_spacings_iff
assert_pure_kernel existential_coupling_iff
assert_pure_kernel neg_log_unbounded
assert_pure_kernel existential_coupling_gamed
assert_pure_kernel existential_coupling_bounded_fails
assert_pure_kernel honest_shape_holds
assert_pure_kernel honest_shape_fails
assert_pure_kernel gap_renormalised_trap
assert_pure_kernel HonestShape
assert_pure_kernel PhysProof.transferMatrix_largestEigenvalue
assert_pure_kernel PhysProof.transferMatrix_secondEigenvalue
assert_pure_kernel PhysProof.latticeMassGap
assert_pure_kernel PhysProof.lattice_massGap_uniform_hbound_unsatisfiable
end PhysProof.Constructive.LatticeLimitStatementAudit
-- ============================================================
