import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit
set_option autoImplicit false

/-!
# s920 SKEPTIC 1, probe S2: is the verdict's "(1,2) = s573 witness" a coincidence of the instance?

P2(A) proved the ratio identity only at (g,N) = (1,2). Here: at EVERY (g,N) the 2-D pair is
literally `(1, exp(-(g²N/2)·a))`, i.e. a member of the s573 hand-chosen exponential family, and
`PinnedGap` holds for EVERY member of that family with positive rate. So `definedPair_can_hold`
is an instance of a generic closed-form fact; it is not evidence about any operator.
Control: the family lemma is not vacuous in the other direction — a NON-positive rate fails.
-/

namespace S920Skeptic1S2

open Real PhysProof.Constructive PhysProof.Constructive.LatticeLimitStatementAudit

theorem pair_is_exp_family (g : ℝ) (N : ℕ) :
    (fun a => transferEv0 g a) = (fun _ => (1 : ℝ)) ∧
    (fun a => transferEv1 g N a) = (fun a => Real.exp (-((g ^ 2 * (N : ℝ) / 2) * a))) := by
  refine ⟨funext fun a => transferEv0_eq_one g a, funext fun a => ?_⟩
  show Real.exp (-(g ^ 2) * (N : ℝ) * a / 2) = _
  congr 1; ring

/-- any positive-rate exponential family satisfies the pinned (rung-3) shape. -/
theorem exp_family_pinned (m : ℝ) (hm : 0 < m) :
    PinnedGap (fun _ => (1 : ℝ)) (fun a => Real.exp (-(m * a))) := by
  refine ⟨m, hm, fun a ha => le_of_eq ?_⟩
  rw [LatticeMassGap, div_one, Real.log_exp]
  field_simp

/-- control: a zero rate fails (so the family lemma has content in `m`). -/
theorem exp_family_zero_fails :
    ¬ PinnedGap (fun _ => (1 : ℝ)) (fun a => Real.exp (-((0 : ℝ) * a))) := by
  rintro ⟨c, hc, h⟩
  have := h 1 one_pos
  simp [LatticeMassGap] at this
  linarith

/-- `definedPair_can_hold` re-derived from the generic family lemma, no 2-D physics used. -/
theorem definedPair_from_family (g : ℝ) (N : ℕ) (hg : 0 < g) (hN : 0 < N) :
    PinnedGap (fun a => transferEv0 g a) (fun a => transferEv1 g N a) := by
  obtain ⟨h0, h1⟩ := pair_is_exp_family g N
  rw [h0, h1]
  apply exp_family_pinned
  have : (0 : ℝ) < N := by exact_mod_cast hN
  positivity

end S920Skeptic1S2

#print axioms S920Skeptic1S2.pair_is_exp_family
#print axioms S920Skeptic1S2.exp_family_pinned
#print axioms S920Skeptic1S2.exp_family_zero_fails
#print axioms S920Skeptic1S2.definedPair_from_family
