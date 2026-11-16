/-
Copyright (c) 2026 PhysProof contributors. Released under CC0 1.0 as described in LICENSE.
Authors: Claude Code worker (Opus 5.5), session 1061 loop, 2026-11-15
-/
import PhysProof.Physics.QFT.HKClustering.WightmanFreeRealization
import PhysProof.Validation.TheoPhysEvalClaude.PiSeries
import PhysProof.Util.AssertPureKernel

/-!
# META evidence: the three "high" tautology-audit findings of the s1061 cold start

The 2026-11-15 cold start (`.loop-start.log`, wave 1) printed `(tautologies failed)`, because
`scripts/tautology-audit.py --summary` exits 1 on any high-severity finding. There were three:

* `hasGap_of_le` (private, `ScalarMassGapConstruction.lean:37`),
* `hasGap_of_le'` (`WightmanFreeRealization.lean:112`),
* `rising_eq_ascPochhammer` (`PiSeries.lean:52`).

The detector's verdict for each is "conclusion restates hypothesis". This file checks that verdict
against the elaborated declarations, outside the string matcher.

What this file proves or checks (kernel, standard axioms only, base `b5e30e24c`):
* `assert_no_restated_hypothesis` is an elaboration-time gate: it opens the declaration's
  `∀`-telescope and fails if any `Prop` hypothesis is definitionally equal (default transparency)
  to the conclusion. It passes on all three flagged declarations. It fails on the control
  `ctrl_restates`, and the failure is pinned by `#guard_msgs`.
* `hasGap_of_le` and `hasGap_of_le'` have the same statement (checked syntactically after level
  instantiation). The private lemma and its public copy are one result.
* On the free massive scalar field (`WightmanTie.freeWightman 1 one_pos`, project-axiom-free), the
  hypothesis `E.HasGap D` and the conclusion `E.HasGap d` are different propositions:
  `hasGap_hypothesis_ne_conclusion` (`D = 2π`, `d = 2π + 1`). Dropping `hle`, flipping it, or
  dropping `hd` gives a false statement on that PVM (`hasGap_of_le_without_hle_false`,
  `hasGap_of_le_flipped_false`, `hasGap_of_le_without_hd_false`). Each hypothesis does work.
* `rising_eq_ascPochhammer` has conclusion `rising x k = (ascPochhammer ℚ k).eval x`, an equation.
  Its only binders are data (`x : ℚ`, `k : ℕ`). The `ℚ` the detector compared came from the next
  declaration, `origTerm (lam : ℚ) (n : ℕ) : ℚ` (logged below). The identity carries content: it
  moves a computed value to Mathlib's polynomial (`ascPochhammer_half_three`), and two nearby
  variants are false (`rising_ne_descPochhammer`, `rising_ne_ascPochhammer_succ`).

What this file does NOT prove:
* Nothing about the 996 medium `definitional_rfl` findings. They do not affect the exit code.
* Nothing about theorems the string detector did not flag. The bounded semantic sweep is in
  `SemanticSweep.lean`.
* Defeq at default transparency is a stronger test than the string match, and a weaker one than
  "contributes mathematical content". A hypothesis can fail the defeq test and still make a lemma
  trivial in some other way. The mutants above are the separate evidence that each hypothesis is
  needed.
* The proposed detector patch is in `proposed/`, unapplied. This file does not change it.
-/

open Lean Meta Elab Command

namespace PhysProof.IntegrityWave1

/-- Names of the `Prop` hypotheses of `n` whose type is definitionally equal (default
transparency) to the conclusion, together with the pretty-printed conclusion. -/
def restatedHypotheses (n : Name) : MetaM (Array Name × Format) := do
  let some ci := (← getEnv).find? n | throwError "unknown constant {n}"
  forallTelescopeReducing ci.type fun xs concl => do
    let mut hits := #[]
    for x in xs do
      let t ← inferType x
      if ← isProp t then
        if ← isDefEq t concl then
          hits := hits.push (← x.fvarId!.getUserName)
    return (hits, ← ppExpr concl)

/-- `assert_no_restated_hypothesis @c` fails if some hypothesis of the constant `c` is
definitionally its conclusion. It takes a term so that `open private` names resolve. -/
elab "assert_no_restated_hypothesis " t:term : command => liftTermElabM do
  let e ← Term.elabTerm t none
  let .const name _ := e.getAppFn | throwError "not a constant: {e}"
  let (hits, c) ← restatedHypotheses name
  unless hits.isEmpty do
    throwError "{name}: hypotheses {hits} restate the conclusion {c}"
  logInfo m!"{name}: no hypothesis is definitionally its conclusion {c}"

open private hasGap_of_le from PhysProof.Physics.QFT.FreeField.ScalarMassGapConstruction

/-! ## The gate on the three flagged declarations -/

assert_no_restated_hypothesis @hasGap_of_le
assert_no_restated_hypothesis @WightmanTie.hasGap_of_le'
assert_no_restated_hypothesis @Validation.TheoPhysEvalClaude.PiSeries.rising_eq_ascPochhammer

/-- Instrument control: a genuine restatement. The gate must reject it. -/
theorem ctrl_restates (P : Prop) (h : P) : P := h

/-- error: PhysProof.IntegrityWave1.ctrl_restates: hypotheses [h] restate the conclusion P -/
#guard_msgs in
assert_no_restated_hypothesis @ctrl_restates

/-- Instrument control: the case-collision shape, the detector's own false positive. Binders
`d` and `D` differ only in case. The gate must accept it. -/
theorem ctrl_case_distinct (Gap : ℝ → Prop) (mono : ∀ {a b : ℝ}, a ≤ b → Gap b → Gap a)
    {d D : ℝ} (hle : d ≤ D) (hgap : Gap D) : Gap d := mono hle hgap

assert_no_restated_hypothesis @ctrl_case_distinct

/-! ## `hasGap_of_le` and `hasGap_of_le'` are one statement -/

run_elab do
  let e ← Term.elabTerm (← `(@hasGap_of_le)) none
  let .const n₁ _ := e.getAppFn | throwError "not a constant: {e}"
  let some c₁ := (← getEnv).find? n₁ | throwError "unknown {n₁}"
  let some c₂ := (← getEnv).find? ``WightmanTie.hasGap_of_le' | throwError "unknown hasGap_of_le'"
  unless c₁.levelParams.length == c₂.levelParams.length do
    throwError "level arity differs: {c₁.levelParams} vs {c₂.levelParams}"
  let ls := c₁.levelParams.map fun _ => Level.one
  unless c₁.instantiateTypeLevelParams ls == c₂.instantiateTypeLevelParams ls do
    throwError "{n₁} and hasGap_of_le' have different statements"
  logInfo m!"{n₁} and {``WightmanTie.hasGap_of_le'} have syntactically equal statements"

/-! ## Each hypothesis of `hasGap_of_le'` does work on the free scalar field -/

open WightmanTie

/-- On the free massive scalar field at `m = 1`, the energy PVM has a gap at `D = 2π` and none
at `d = 2π + 1 > 0`. So `E.HasGap D` and `E.HasGap d` are different propositions. The string
detector read them as one after case folding. -/
theorem hasGap_hypothesis_ne_conclusion :
    ∃ D d : ℝ, 0 < d ∧ (freeWightman 1 one_pos).spectralMeasureH.pvm.HasGap D ∧
      ¬ (freeWightman 1 one_pos).spectralMeasureH.pvm.HasGap d := by
  have key := fun Δ => freeWightman_hasMassGap_iff 1 one_pos (Δ := Δ)
  refine ⟨2 * Real.pi * 1, 2 * Real.pi * 1 + 1, by positivity, ?_, ?_⟩
  · exact (key _).mpr ⟨by positivity, le_rfl⟩
  · intro h
    have := ((key _).mp h).2
    linarith

/-- Mutant 1 (drop `hle : d ≤ D`). The resulting monotonicity claim is false on the free
field's energy PVM. -/
theorem hasGap_of_le_without_hle_false :
    ¬ ∀ (E : BorelPVM (ScalarFockSpace 1 one_pos)) (d D : ℝ),
      0 < d → E.HasGap D → E.HasGap d := by
  intro h
  obtain ⟨D, d, hd, hD, hnd⟩ := hasGap_hypothesis_ne_conclusion
  exact hnd (h _ d D hd hD)

/-- Mutant 2 (flip `hle` to `D ≤ d`). False on the free field's energy PVM: a gap at `2π`
does not move up to `2π + 1`. -/
theorem hasGap_of_le_flipped_false :
    ¬ ∀ (E : BorelPVM (ScalarFockSpace 1 one_pos)) (d D : ℝ),
      0 < d → D ≤ d → E.HasGap D → E.HasGap d := by
  intro h
  have key := fun Δ => freeWightman_hasMassGap_iff 1 one_pos (Δ := Δ)
  have hD : (freeWightman 1 one_pos).spectralMeasureH.pvm.HasGap (2 * Real.pi * 1) :=
    (key _).mpr ⟨by positivity, le_rfl⟩
  have := ((key _).mp (h _ (2 * Real.pi * 1 + 1) _ (by positivity) (by linarith) hD)).2
  linarith

/-- Mutant 3 (drop `hd : 0 < d`). False: `HasGap 0` fails, because its first conjunct is
`0 < 0`. -/
theorem hasGap_of_le_without_hd_false :
    ¬ ∀ (E : BorelPVM (ScalarFockSpace 1 one_pos)) (d D : ℝ),
      d ≤ D → E.HasGap D → E.HasGap d := by
  intro h
  have key := fun Δ => freeWightman_hasMassGap_iff 1 one_pos (Δ := Δ)
  have hD : (freeWightman 1 one_pos).spectralMeasureH.pvm.HasGap (2 * Real.pi * 1) :=
    (key _).mpr ⟨by positivity, le_rfl⟩
  exact lt_irrefl _ (h _ 0 _ (by positivity) hD).1

-- Positive instances: both copies of the lemma move the free gap from `2π` down to `1`.
example : (freeWightman 1 one_pos).spectralMeasureH.pvm.HasGap 1 :=
  hasGap_of_le' _ one_pos (by nlinarith [Real.pi_gt_three])
    ((freeWightman_hasMassGap_iff 1 one_pos).mpr ⟨by positivity, le_rfl⟩)

example : (freeWightman 1 one_pos).spectralMeasureH.pvm.HasGap 1 :=
  hasGap_of_le _ one_pos (by nlinarith [Real.pi_gt_three])
    ((freeWightman_hasMassGap_iff 1 one_pos).mpr ⟨by positivity, le_rfl⟩)

/-! ## `rising_eq_ascPochhammer`: an identity, not a restated binder -/

open Validation.TheoPhysEvalClaude.PiSeries Polynomial

/-- Concrete value of the computable rising factorial: `(1/2)(3/2)(5/2) = 15/8`. -/
theorem rising_half_three : rising (1 / 2) 3 = 15 / 8 := by norm_num [rising]

/-- The identity moves that value to Mathlib's Pochhammer polynomial. -/
theorem ascPochhammer_half_three : (ascPochhammer ℚ 3).eval (1 / 2 : ℚ) = 15 / 8 := by
  rw [← rising_eq_ascPochhammer]; exact rising_half_three

/-- Mutant 1: the falling Pochhammer symbol does not satisfy the identity (`x = 1`, `k = 2`:
`1·2 = 2` against `1·0 = 0`). -/
theorem rising_ne_descPochhammer :
    ¬ ∀ (x : ℚ) (k : ℕ), rising x k = (descPochhammer ℚ k).eval x := by
  intro h
  have h12 := h 1 2
  norm_num [rising, descPochhammer_succ_eval] at h12

/-- Mutant 2: an off-by-one index fails (`x = 2`, `k = 0`: `1` against `2`). -/
theorem rising_ne_ascPochhammer_succ :
    ¬ ∀ (x : ℚ) (k : ℕ), rising x k = (ascPochhammer ℚ (k + 1)).eval x := by
  intro h
  have h20 := h 2 0
  norm_num [rising] at h20

-- Where the detector's `ℚ` came from: the NEXT declaration's codomain and first binder.
run_meta do
  let some ci := (← getEnv).find? ``Validation.TheoPhysEvalClaude.PiSeries.origTerm
    | throwError "unknown origTerm"
  forallTelescope ci.type fun xs body => do
    let bs ← xs.mapM fun x => do return m!"({← x.fvarId!.getUserName} : {← inferType x})"
    logInfo m!"origTerm binders {bs.toList}; codomain {body}"

#check @rising_eq_ascPochhammer
#check @origTerm

/-! ## Kernel evidence -/

#print axioms hasGap_hypothesis_ne_conclusion
#print axioms hasGap_of_le_without_hle_false
#print axioms hasGap_of_le_flipped_false
#print axioms hasGap_of_le_without_hd_false
#print axioms rising_half_three
#print axioms ascPochhammer_half_three
#print axioms rising_ne_descPochhammer
#print axioms rising_ne_ascPochhammer_succ

assert_pure_kernel hasGap_hypothesis_ne_conclusion
assert_pure_kernel hasGap_of_le_without_hle_false
assert_pure_kernel hasGap_of_le_flipped_false
assert_pure_kernel hasGap_of_le_without_hd_false
assert_pure_kernel rising_half_three
assert_pure_kernel ascPochhammer_half_three
assert_pure_kernel rising_ne_descPochhammer
assert_pure_kernel rising_ne_ascPochhammer_succ
assert_pure_kernel ctrl_restates
assert_pure_kernel ctrl_case_distinct

end PhysProof.IntegrityWave1
