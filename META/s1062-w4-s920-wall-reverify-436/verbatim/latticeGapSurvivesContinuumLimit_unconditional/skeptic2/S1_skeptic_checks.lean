import PhysProof.Physics.QFT.Constructive.LatticeLimit
import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit
import PhysProof.Physics.QFT.Constructive.TransferMatrix
import Mathlib.Analysis.Complex.Circle
set_option autoImplicit false

/-!
# s920 skeptic-2 probe on `latticeGapSurvivesContinuumLimit_unconditional`

Independent checks (not copies of skeptic-1's probes):

(a) The live type (read from the olean via `type_of%`) is `rfl`-equal to the SOURCE
    TEXT of LatticeLimit.lean:198-203, transcribed by hand here. So the olean the
    probes read has not drifted from the source.
(b) The live statement is closed by an EXISTING in-tree theorem
    (`LatticeLimitStatementAudit.targetConclusion_holds`, s855), with no new
    mathematics at all.
(c) Non-vacuity of the group binder at a NON-trivial compact group (`Circle` = U(1)),
    not just `PUnit`: the hypotheses are satisfiable, so the iff is not vacuous.
(d) Precision of skeptic-1's (A): at (g,N) = (1,2) the 2-D pair is NOT pointwise the
    s573 pair (ev₀ differs: 1 vs exp(-a)); only the RATIO, hence the gap, coincide.
(e) A bounded-spacing near-continuum rung-3 form over the 2-D closed-form pair also
    holds (sanity: P2(B') shape applied to the existing defined pair).
-/

namespace S920Sk2

universe u

/-- (a) olean type = hand-transcribed source text. -/
theorem live_type_is_source_text :
    (type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u}) =
    (∀ (_G : Type u) [Group _G] [TopologicalSpace _G] [CompactSpace _G],
      ∃ (gapBound : ℝ), 0 < gapBound ∧
        ∃ (latticeGap : ℝ → ℝ),
          (∀ (a : ℝ), 0 < a → gapBound ≤ latticeGap a) ∧
          (∀ (a : ℝ), 0 < a → 0 < latticeGap a)) := rfl

/-- (b) The live statement, closed by the in-tree s855 theorem. -/
theorem live_from_in_tree :
    type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u} :=
  fun _ _ _ _ => PhysProof.Constructive.LatticeLimitStatementAudit.targetConclusion_holds

/-- (c) Non-vacuity at a nontrivial compact group: instantiating the live statement at
    `Circle` (U(1)) typechecks, i.e. all three instance binders are satisfied. -/
theorem live_at_circle :
    ∃ (gapBound : ℝ), 0 < gapBound ∧
      ∃ (latticeGap : ℝ → ℝ),
        (∀ (a : ℝ), 0 < a → gapBound ≤ latticeGap a) ∧
        (∀ (a : ℝ), 0 < a → 0 < latticeGap a) :=
  live_from_in_tree.{0} Circle

/-- (c') Circle is a nontrivial group (so the binder test is not at a one-point type). -/
theorem circle_nontrivial : ∃ z : Circle, z ≠ 1 := by
  refine ⟨Circle.exp Real.pi, fun h => ?_⟩
  have h2 := congrArg (fun z : Circle => (z : ℂ)) h
  simp only [Circle.coe_exp, Circle.coe_one] at h2
  rw [Complex.exp_pi_mul_I] at h2
  norm_num at h2

/-- (d) The 2-D pair at (1,2) differs pointwise from the s573 pair in ev₀. -/
theorem ev0_ne_s573 : PhysProof.Constructive.transferEv0 1 1 ≠ Real.exp (-1) := by
  rw [PhysProof.Constructive.transferEv0_eq_one]
  intro h
  have h2 : Real.exp (-1) < Real.exp 0 := Real.exp_lt_exp.mpr (by norm_num)
  rw [Real.exp_zero] at h2
  linarith

/-- (d') ...but their ratio is the same (restating skeptic-1's `ratio_2D_eq_s573` at a=1
    independently, through `latticeMassGap_transferEv_eq`). -/
theorem gap_2D_at_12_is_one (a : ℝ) (ha : 0 < a) :
    PhysProof.Constructive.LatticeMassGap (PhysProof.Constructive.transferEv0 1 a)
      (PhysProof.Constructive.transferEv1 1 2 a) a = 1 := by
  rw [PhysProof.Constructive.latticeMassGap_transferEv_eq 1 2 a ha]
  norm_num

/-- (e) the s573 pair's gap is also identically 1 (in-tree, s855). -/
theorem s573_gap_is_one :
    ∃ (ev₀ ev₁ : ℝ → ℝ),
      PhysProof.Constructive.LatticeLimitStatementAudit.PinnedGap ev₀ ev₁ ∧
      ∀ a : ℝ, 0 < a → PhysProof.Constructive.LatticeMassGap (ev₀ a) (ev₁ a) a = 1 :=
  PhysProof.Constructive.LatticeLimitStatementAudit.formulaPinned_existential_is_gameable

end S920Sk2

-- What `LatticeMassGap` is (so (d') is read correctly)
#print PhysProof.Constructive.LatticeMassGap

-- Every constant the live PROOF TERM could ever need from LatticeLimit's own namespace:
-- confirm no non-comment Lean consumer in the import closure of this probe.
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let tgt := `PhysProof.latticeGapSurvivesContinuumLimit_unconditional
  let mut users : Array Name := #[]
  for (n, ci) in env.constants.toList do
    if n == tgt then continue
    let inType := ci.type.getUsedConstants.contains tgt
    let inVal := match ci.value? with
      | some v => v.getUsedConstants.contains tgt
      | none => false
    if inType || inVal then users := users.push n
  logInfo m!"decls (in this import closure) whose type or value uses the live theorem: {users}"

#print axioms S920Sk2.live_type_is_source_text
#print axioms S920Sk2.live_from_in_tree
#print axioms S920Sk2.live_at_circle
#print axioms S920Sk2.circle_nontrivial
#print axioms S920Sk2.ev0_ne_s573
#print axioms S920Sk2.gap_2D_at_12_is_one
#print axioms S920Sk2.s573_gap_is_one
#print axioms PhysProof.Constructive.LatticeLimitStatementAudit.targetConclusion_holds
