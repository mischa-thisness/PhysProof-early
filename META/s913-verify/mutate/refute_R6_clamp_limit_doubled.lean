import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.DyadicAveragedSampling
open MeasureTheory Filter PhysProof PhysProof.ProjectionValuedMeasure

/-- The all-sets Dirac PVM at `1` on `H = ℂ` has scalar spectral measure `δ₁` at the
state `1`. -/
theorem scalarPVMMeasure_pointPVM_one :
    scalarPVMMeasure (pointPVM 1) (1 : ℂ) = Measure.dirac 1 := by
  refine Measure.ext (fun S hS => ?_)
  rw [scalarPVMMeasure_apply _ _ S hS, Measure.dirac_apply' _ hS]
  by_cases h1 : (1 : ℝ) ∈ S
  · rw [pointPVM_proj_mem h1, Set.indicator_of_mem h1]; simp
  · rw [pointPVM_proj_not_mem h1, Set.indicator_of_notMem h1]; simp

/-- m6's mutated statement (clamps converge to `2 • pvmUnbOp E idℂ x`) is FALSE: together
with the landed limit it would force `pvmUnbOp E idℂ x = 0` on the domain, but at
`E = pointPVM 1`, `x = 1` the Born identity gives `⟪1, pvmUnbOp 1⟫ = ∫ λ dδ₁ = 1`. -/
theorem m6_mutant_false :
    ¬ (∀ (E : ProjectionValuedMeasure ℂ) (x : ℂ), x ∈ pvmUnbDomain E idℂ →
        Tendsto (fun N : ℕ => clampIntegral E N x) atTop
          (nhds ((2 : ℂ) • pvmUnbOp E idℂ idℂ_measurable x))) := by
  intro h
  have hD : (1 : ℂ) ∈ pvmUnbDomain (pointPVM 1) idℂ := by
    rw [mem_pvmUnbDomain, scalarPVMMeasure_pointPVM_one]
    exact integrable_dirac (by simp)
  have heq := tendsto_nhds_unique (tendsto_clampIntegral_pvmUnbOp (pointPVM 1) hD)
    (h (pointPVM 1) 1 hD)
  have hzero : pvmUnbOp (pointPVM 1) idℂ idℂ_measurable 1 = 0 := by
    rw [smul_eq_mul] at heq
    linear_combination -heq
  have hinner := inner_pvmUnbOp_self (pointPVM 1) idℂ idℂ_measurable hD
  rw [hzero, inner_zero_right, scalarPVMMeasure_pointPVM_one, integral_dirac] at hinner
  simp [idℂ] at hinner

#print axioms scalarPVMMeasure_pointPVM_one
#print axioms m6_mutant_false
