-- ===== s919 margolus-levitin-check: appended probes =====
namespace PhysProof.S919MLCheck
open PhysProof.Axioms PhysProof.InformationThermodynamics

/-- `h / 4` with the SI-exact Planck constant. -/
noncomputable def hQuarter : ℝ := (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4

/-- The old (pre-s919) constant. -/
noncomputable def oldConst : ℝ := (16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ)

/-- The ML axiom's statement with threshold `c` and premise predicate `P`. -/
def MLFor (c : ℝ) (P : ℝ → ℝ → Prop) : Prop :=
  ∀ E τ : ℝ, 0 < E → 0 < τ → P E τ → E * τ ≥ c

-- h/4 decimal value and the over-rounding gap claimed in the docstrings
example : hQuarter = (16565175375 / 10000000000) * (10 : ℝ) ^ (-34 : ℤ) := by
  unfold hQuarter; norm_num
example : oldConst - hQuarter = (824625 / 100000) * (10 : ℝ) ^ (-39 : ℤ) := by
  unfold oldConst hQuarter; norm_num
example : hQuarter < oldConst := by unfold oldConst hQuarter; norm_num
-- "ℏ = 1.0545e-34, π/2 ≈ 1.5708 give 1.6564…, not 1.6566"
example : (10545 / 10000 : ℝ) * (15708 / 10000) < 16565 / 10000 := by norm_num
example : (16564 / 10000 : ℝ) < (10545 / 10000) * (15708 / 10000) := by norm_num

-- joint-model characterisation in the ArisesFrom docstring
example (c : ℝ) (P : ℝ → ℝ → Prop) :
    MLFor c P ↔ ¬ ∃ E τ, 0 < E ∧ 0 < τ ∧ P E τ ∧ E * τ < c := by
  constructor
  · rintro h ⟨E, τ, hE, hτ, hP, hlt⟩
    exact absurd (h E τ hE hτ hP) (not_le.mpr hlt)
  · intro h E τ hE hτ hP
    by_contra hc
    exact h ⟨E, τ, hE, hτ, hP, lt_of_not_ge hc⟩
-- `True` reading is not a joint model (with whatever the current constant is)
example : ¬ MLFor piHbarHalfJouleSeconds (fun _ _ => True) := fun h =>
  margolus_levitin_bare_positivity_yields_false (fun E τ hE hτ => h E τ hE hτ trivial)
-- threshold and False readings are joint models
example : MLFor piHbarHalfJouleSeconds (fun E τ => piHbarHalfJouleSeconds ≤ E * τ) :=
  fun _ _ _ _ h => h
example : MLFor piHbarHalfJouleSeconds (fun _ _ => False) := fun _ _ _ _ h => h.elim
-- the "true ML" reading (positive pairs at or above h/4) fails with the OLD constant
example : ¬ MLFor oldConst (fun E τ => hQuarter ≤ E * τ) := by
  intro h
  have hq : (0 : ℝ) < hQuarter := by unfold hQuarter; positivity
  have := h 1 hQuarter one_pos hq (by simp)
  unfold oldConst hQuarter at this
  norm_num at this
end PhysProof.S919MLCheck

#print axioms PhysProof.Axioms.OrthogonalizingEvolution
#print axioms PhysProof.Axioms.OrthogonalizingEvolution.mk
#print axioms PhysProof.Axioms.piHbarHalfJouleSeconds
#print axioms PhysProof.Axioms.margolus_levitin_bare_positivity_yields_false
#print axioms PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom
#print axioms PhysProof.InformationThermodynamics.margolus_levitin_action_lower_bound
#print axioms PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_pos
#print axioms PhysProof.InformationThermodynamics.orthogonalizingEvolution_action_pos
#print axioms PhysProof.InformationThermodynamics.orthogonalizingEvolution_action_pos_threshold
#print axioms PhysProof.InformationThermodynamics.margolus_levitin_threshold_above_one
#print axioms PhysProof.InformationThermodynamics.lloyd_ceiling_from_margolus_levitin_rational
#print axioms PhysProof.ml_axiom_predicts_action_datum_in_Ici
#print axioms PhysProof.ml_falsified_by_sub_threshold_datum
#print axioms PhysProof.Wheeler.wheeler_finite_energy_bounds_orthogonalization_time
#print axioms PhysProof.Wheeler.wheeler_orthogonalization_time_pos
#print PhysProof.Axioms.piHbarHalfJouleSeconds
-- patched-only: the two new guards, their statements, closures, and the pure-kernel pin
#check @PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
#check @PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four
#print axioms PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
#print axioms PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four
example : PhysProof.Axioms.piHbarHalfJouleSeconds = PhysProof.S919MLCheck.hQuarter :=
  PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
-- the "true ML" reading IS a joint model with the patched constant
example : PhysProof.S919MLCheck.MLFor PhysProof.Axioms.piHbarHalfJouleSeconds
    (fun E τ => PhysProof.S919MLCheck.hQuarter ≤ E * τ) := by
  intro E τ _ _ h
  rw [PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four]
  exact h
-- decimal reading in the docstring: 1.6565175375e-34
example : PhysProof.Axioms.piHbarHalfJouleSeconds = 1.6565175375e-34 := by
  unfold PhysProof.Axioms.piHbarHalfJouleSeconds; norm_num
