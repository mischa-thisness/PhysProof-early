import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! R4c — FALSITY CONTROL for the R4b mutant: the mutated statements are kernel-REFUTED,
    (i) the pointwise band bound with δ/2, and (ii) the operator-level band lemma with δ/2
    (at the Dirac PVM δ_{3/4}, r = 0, δ = 1, on any nontrivial H). -/

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- (i) The planted pointwise statement is false. -/
theorem mutant_pointwise_band_false :
    ¬ (∀ (r δ : ℝ), 0 < δ → ∀ t ∈ Set.Ioo (r - δ) (r + δ), |t - r| ≤ δ / 2) := by
  intro h
  have := h 0 1 one_pos (3/4) (by norm_num [Set.mem_Ioo])
  rw [sub_zero, abs_of_pos (by norm_num)] at this
  norm_num at this

/-- (ii) The mutated band LEMMA (conclusion with δ/2) is false: at `E = δ_{3/4}`, `r = 0`,
`δ = 1`, the band projection is the identity and `∫ λ dE = (3/4)·id`, so the left side is
`(3/4)‖x‖ > (1/2)‖x‖` for any `x ≠ 0`. -/
theorem mutant_band_lemma_false [Nontrivial H] :
    ¬ (∀ (E : BorelPVM H) (r δ : ℝ), 0 < δ → ∀ w : H,
        ‖unbOpB E idℂ idℂ_measurable ((E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w)
            - (r : ℂ) • (E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖
          ≤ δ / 2 * ‖(E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖) := by
  intro hmut
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have h := hmut (dirac (3/4 : ℝ)) 0 1 one_pos x
  have hP : (dirac (H := H) (3/4 : ℝ)).proj (Set.Ioo ((0 : ℝ) - 1) (0 + 1)) measurableSet_Ioo
      = OrthogonalProjection.id := by
    simp [dirac, Set.mem_Ioo]
    norm_num
  rw [hP] at h
  simp only [OrthogonalProjection.id, ContinuousLinearMap.id_apply, Complex.ofReal_zero,
    zero_smul, sub_zero] at h
  have hD : ∀ v : H, v ∈ unbDomainB (dirac (3/4 : ℝ)) idℂ := by
    intro v
    rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
    exact (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top
  have hval : unbOpB (dirac (3/4 : ℝ)) idℂ idℂ_measurable x = ((3/4 : ℝ) : ℂ) • x := by
    apply ext_inner_left ℂ
    intro y
    rw [inner_unbOpB _ _ _ (hD x) (hD y), offDiagIntegralB_dirac, inner_smul_right]
    rfl
  have hxpos : 0 < ‖x‖ := norm_pos_iff.mpr hx0
  have h34 : ‖((3/4 : ℝ) : ℂ)‖ = 3/4 := by
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_pos (by norm_num)]
  rw [hval, norm_smul, h34] at h
  nlinarith

end BorelPVM
end PhysProof

#print axioms PhysProof.BorelPVM.mutant_pointwise_band_false
#print axioms PhysProof.BorelPVM.mutant_band_lemma_false
