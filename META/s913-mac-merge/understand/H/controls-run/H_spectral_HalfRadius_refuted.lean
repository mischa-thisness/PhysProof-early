-- UNIT H: kernel refutation of the half-radius mutant used by THEIRS' spectral-support control
-- (run-controls.py replaces `≤ ε * ‖y‖` by `≤ (ε / 2) * ‖y‖` in local_band_shift_bound).
-- Counterexample: H = ℂ, E = δ_1, r = 0, ε = 3/2, x = 1: LHS = 1, RHS = 3/4.
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM

theorem HUnit_inner_unbOpB_dirac (a : ℝ) (x y : ℂ) :
    @inner ℂ ℂ _ y (unbOpB (dirac a : BorelPVM ℂ) idℂ idℂ_measurable x)
      = (a : ℂ) * @inner ℂ ℂ _ y x := by
  have hD : ∀ v : ℂ, v ∈ unbDomainB (dirac a : BorelPVM ℂ) idℂ := by
    intro v
    rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
    exact (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top
  rw [inner_unbOpB _ _ _ (hD x) (hD y), offDiagIntegralB_dirac]
  rfl

theorem HUnit_unbOpB_dirac_one (x : ℂ) :
    unbOpB (dirac 1 : BorelPVM ℂ) idℂ idℂ_measurable x = x := by
  apply ext_inner_left ℂ
  intro y
  rw [HUnit_inner_unbOpB_dirac]
  simp

/-- The half-radius strengthening of `local_band_shift_bound` is FALSE. -/
theorem HUnit_half_radius_false :
    ¬ (∀ (E : BorelPVM ℂ) (r ε : ℝ), 0 < ε → ∀ x : ℂ,
      ‖unbOpB E idℂ idℂ_measurable
            ((E.proj (Set.Ioo (r - ε) (r + ε)) measurableSet_Ioo).toClm x)
          - (r : ℂ) • ((E.proj (Set.Ioo (r - ε) (r + ε)) measurableSet_Ioo).toClm x)‖
        ≤ (ε / 2) * ‖(E.proj (Set.Ioo (r - ε) (r + ε)) measurableSet_Ioo).toClm x‖) := by
  intro h
  have h1 := h (dirac 1) 0 (3/2) (by norm_num) 1
  have hmem : (1 : ℝ) ∈ Set.Ioo ((0 : ℝ) - 3/2) (0 + 3/2) := by constructor <;> norm_num
  have hp : ((dirac 1 : BorelPVM ℂ).proj (Set.Ioo ((0 : ℝ) - 3/2) (0 + 3/2))
      measurableSet_Ioo).toClm (1 : ℂ) = 1 := by
    have h2 : (-(3 / 2 : ℝ) < 1 ∧ (1 : ℝ) < 3 / 2) := by constructor <;> norm_num
    simp [dirac, h2, OrthogonalProjection.id]
  rw [hp, HUnit_unbOpB_dirac_one] at h1
  norm_num at h1

#print axioms HUnit_half_radius_false
assert_pure_kernel HUnit_half_radius_false
