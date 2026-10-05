import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.UnboundedOperator.DyadicAveragedSampling

open PhysProof PhysProof.BorelPVM Filter

noncomputable section

/-- The hypotheses are inhabited on a concrete, nonzero Hilbert space and a
genuine PVM: the Dirac measure at zero, acting on the vector `i`. This control
is proved independently of the new convergence theorem. -/
theorem strongBoundedConvergence_dirac_control :
    Tendsto (fun _n : ℕ => offDiagOpB
      (ProjectionValuedMeasure.pointPVM 0).toBorelPVM (fun _ : ℝ => (1 : ℂ))
      measurable_const (C := 1) (fun _ => by simp) Complex.I) atTop
      (nhds Complex.I) := by
  simpa only [offDiagOpB_one, ContinuousLinearMap.one_apply] using
    (tendsto_const_nhds : Tendsto (fun _n : ℕ => Complex.I) atTop (nhds Complex.I))

/-- The same sequence cannot converge to the sign-flipped limit. This is the
counterexample that makes the paired mutation mathematically false. -/
theorem strongBoundedConvergence_negated_limit_false :
    ¬ Tendsto (fun _n : ℕ => offDiagOpB
      (ProjectionValuedMeasure.pointPVM 0).toBorelPVM (fun _ : ℝ => (1 : ℂ))
      measurable_const (C := 1) (fun _ => by simp) Complex.I) atTop
      (nhds (-Complex.I)) := by
  intro h
  have heq := tendsto_nhds_unique strongBoundedConvergence_dirac_control h
  have him := congrArg Complex.im heq
  norm_num at him

assert_pure_kernel strongBoundedConvergence_dirac_control
assert_pure_kernel strongBoundedConvergence_negated_limit_false

#print axioms strongBoundedConvergence_dirac_control
#print axioms strongBoundedConvergence_negated_limit_false
