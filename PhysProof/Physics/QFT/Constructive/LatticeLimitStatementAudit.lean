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
desc: Executes the refused-escape registry's own never-run claims about latticeGapSurvivesContinuumLimit_unconditional, and measures exactly where the statement acquires content. Three rungs, all kernel-checked. (1) As written, with the gap function existentially quantified, the conclusion is EQUIVALENT to "there exists a positive real" — proved as an iff, so the compact-group binder and every instance on it are inert and the theorem certifies nothing about lattice gauge theory. (2) Pinning the gap to the LatticeMassGap formula but leaving the two eigenvalue functions existential does NOT remove the escape — the s573 witness exp(-a)/exp(-2a) gives gap identically 1, now exhibited rather than asserted. (3) With the eigenvalue pair DEFINED the statement finally has content, and the audit shows both arms: a defined pair for which it FAILS (ev1 = exp(-a^2), gap = a, no uniform positive floor) and the 2-D SU(N) transfer-matrix pair for which it HOLDS with gapBound = g^2 N / 2.
relevance: latticeGapSurvivesContinuumLimit_unconditional is the tree's most neglected attackable target (55 sessions since a real attempt, 22 real attempts). Every attempt was spent on a statement whose own NOTE, and whose refused-escape registry entry, already recorded two suspicions in prose. Neither had been executed. Executing them converts a self-authored bail reason into a corroborated statement finding with a NAMED remedy — the target should be restated over defined eigenvalue functions, exactly as the 2-D export already is — which is what the Effort Protocol requires before a target may leave the attackable pool. The target itself is deliberately NOT closed by this file.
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
| 3 — pair defined | `ev₀ ev₁` given | **falsifiable**, and satisfied by the 2-D SU(N) pair. |

Rung 3 is where the statement becomes a claim about lattice gauge theory, and
it is the rung `latticeGapSurvives_2D_SUN_export` already occupies for the
exactly-solvable 2-D subclass. The named remedy for the open target is
therefore not "attack it harder" but "restate it at rung 3", which is the
`transferEv`-parameterised form; what stays open is the 4-D construction of
that pair, exactly as `TransferMatrix.lean`'s own docstring says.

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
finding needs: at rung 3 the predicate separates real inputs, so proving it
for the 4-D Wilson pair would be a genuine theorem about lattice gauge
theory. That, and not the current statement, is the honest target. -/
theorem definedPair_can_hold (g : ℝ) (N : ℕ) (hg : 0 < g) (hN : 0 < N) :
    PinnedGap (fun a => transferEv0 g a) (fun a => transferEv1 g N a) :=
  latticeGapSurvives_2D_SUN_export g N hg hN

/-- **The ladder in one statement.** Rung 1 is unfalsifiable, rung 3 is
falsifiable and satisfiable — so the difference between the target as written
and the target as intended is not a matter of difficulty but of whether the
sentence can be wrong at all. -/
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
end PhysProof.Constructive.LatticeLimitStatementAudit
-- ============================================================
