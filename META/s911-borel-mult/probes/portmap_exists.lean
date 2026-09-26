import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration

open PhysProof PhysProof.BorelPVM MeasureTheory

-- EXISTS counterparts at B grade
#check @BorelPVM.offDiagOpB_inner
#check @BorelPVM.eq_offDiagOpB_of_inner
#check @BorelPVM.offDiagOpB_bound_irrel
#check @BorelPVM.offDiagOpB_add
#check @BorelPVM.offDiagOpB_const_smul
#check @BorelPVM.offDiagOpB_indicator
#check @BorelPVM.offDiagOpB_one
#check @BorelPVM.offDiagOpB_adjoint
#check @BorelPVM.offDiagOpB_isSelfAdjoint
#check @BorelPVM.indicatorB_one_measurable
#check @BorelPVM.indicatorB_one_bdd
#check @BorelPVM.tendsto_offDiagIntegralB_approxBounded
#check @BorelPVM.tendsto_integral_scalarPVMMeasureB_approxBounded
#check @BorelPVM.offDiagIntegralB_simpleFunc
#check @BorelPVM.scalarPVMMeasureB_proj          -- lives in BoundedBorelIntegration (sibling)
#check @BorelPVM.proj_compl
#check @BorelPVM.proj_congr
#check @BorelPVM.inner_proj_disjoint
#check @BorelPVM.proj_commute
#check @BorelPVM.integral_scalarPVMMeasureB_smul
#check @BorelPVM.scalarPVMMeasureB_smul_measure
#check @BorelPVM.scalarPVMMeasureB_integrable_of_bounded
#check @BorelPVM.offDiagIntegralB_add_of_bounded
#check @OrthogonalProjection.self_adjoint
#check @OrthogonalProjection.apply_apply
-- grade-agnostic public symbol lemma reusable from SpectralMeasure
#check @ProjectionValuedMeasure.indicator_mul_eq
-- Mathlib approximation API (approxBounded route and approxOn route)
#check @MeasureTheory.StronglyMeasurable.approxBounded
#check @MeasureTheory.StronglyMeasurable.norm_approxBounded_le
#check @MeasureTheory.StronglyMeasurable.tendsto_approxBounded_of_norm_le
#check @MeasureTheory.SimpleFunc.approxOn
#check @MeasureTheory.SimpleFunc.norm_approxOn_y₀_le
#check @MeasureTheory.SimpleFunc.tendsto_approxOn
#check @MeasureTheory.SimpleFunc.induction
#check @inner_map_self_eq_zero
#check @ContinuousLinearMap.adjoint_inner_left

-- approxBounded symbols are genuinely SimpleFunc ℝ ℂ, so mulThrough_all applies to them
example {g : ℝ → ℂ} (hmg : Measurable g) (C : ℝ) (n : ℕ) : Nonempty (SimpleFunc ℝ ℂ) := ⟨
  hmg.stronglyMeasurable.approxBounded C n⟩
