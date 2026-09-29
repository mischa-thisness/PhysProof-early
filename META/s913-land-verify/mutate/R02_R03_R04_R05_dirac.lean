/- M2 falsity controls on the Dirac Borel PVM on ℂ: m02 (δ/2), m03 (no resolvent hyp),
   m03b (whole line), m04 (Icc), m05 (no htie). -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory
namespace PhysProof
open BorelPVM UnboundedOperator

theorem id_ne_zero_C :
    (OrthogonalProjection.id : OrthogonalProjection ℂ) ≠ OrthogonalProjection.zero := by
  intro h
  have := congrArg (fun P : OrthogonalProjection ℂ => P.toClm 1) h
  simp [OrthogonalProjection.id, OrthogonalProjection.zero] at this

theorem mem_unbDomainB_dirac_idℂ (a : ℝ) (v : ℂ) : v ∈ unbDomainB (dirac a) idℂ := by
  rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
  exact (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top

/-- On `ℂ`, `∫ λ dδ_a` is multiplication by `a`. -/
theorem unbOpB_dirac_idℂ_C (a : ℝ) (x : ℂ) :
    unbOpB (dirac a) idℂ idℂ_measurable x = (a : ℂ) * x := by
  have h := inner_unbOpB (dirac a) idℂ idℂ_measurable
    (mem_unbDomainB_dirac_idℂ a x) (mem_unbDomainB_dirac_idℂ a 1)
  rw [offDiagIntegralB_dirac] at h
  simpa [idℂ, RCLike.inner_apply'] using h

/-- m02 (`δ → δ/2`) is FALSE: `δ_{3/4}`, `r = 0`, `δ = 1`, `w = 1`. -/
theorem R02_half_delta_FALSE :
    ¬ (∀ (E : BorelPVM ℂ) (r δ : ℝ), 0 < δ → ∀ w : ℂ,
      ‖unbOpB E idℂ idℂ_measurable ((E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w)
          - (r : ℂ) • (E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖
        ≤ δ / 2 * ‖(E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖) := by
  intro h
  have h1 := h (dirac (3/4 : ℝ)) 0 1 one_pos 1
  have hP : (dirac (H := ℂ) (3/4 : ℝ)).proj (Set.Ioo (0 - 1) (0 + 1)) measurableSet_Ioo
      = OrthogonalProjection.id := by
    norm_num [dirac, Set.mem_Ioo]
  rw [hP] at h1
  simp only [OrthogonalProjection.id, ContinuousLinearMap.id_apply] at h1
  rw [unbOpB_dirac_idℂ_C] at h1
  simp only [Complex.ofReal_zero, zero_smul, sub_zero, mul_one, Complex.norm_real,
    Real.norm_eq_abs, norm_one] at h1
  norm_num at h1

/-- m03 (resolvent hypothesis dropped) is FALSE: `δ_0` at `r = 0` has every band `= id`. -/
theorem R03_no_hyp_FALSE :
    ¬ (∀ (E : BorelPVM ℂ) (r : ℝ), ∃ δ : ℝ, 0 < δ ∧
        E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero) := by
  intro h
  obtain ⟨δ, hδ, hz⟩ := h (dirac 0) 0
  have : (dirac (H := ℂ) 0).proj (Set.Ioo (0 - δ) (0 + δ)) measurableSet_Ioo
      = OrthogonalProjection.id := by
    simp [dirac, Set.mem_Ioo, hδ]
  rw [this] at hz
  exact id_ne_zero_C hz

theorem idOp_mem (x : ℂ) : x ∈ (idOp (H := ℂ)).domain := Submodule.mem_top

theorem idOp_shift (z x : ℂ) (hx : x ∈ (idOp (H := ℂ)).domain) :
    (idOp (H := ℂ)).shiftByScalar z ⟨x, hx⟩ = (1 - z) * x := by
  show x - z • x = (1 - z) * x
  rw [smul_eq_mul]
  ring

theorem mem_resolventSet_idOp (z : ℂ) (hz : z ≠ 1) : z ∈ (idOp (H := ℂ)).resolventSet := by
  have h1z : (1 - z) ≠ 0 := sub_ne_zero.mpr (Ne.symm hz)
  refine ⟨⟨fun x y hxy => ?_, fun y => ?_⟩, (1 - z)⁻¹ • (1 : ℂ →L[ℂ] ℂ), fun y => ?_⟩
  · obtain ⟨x, hx⟩ := x
    obtain ⟨y, hy⟩ := y
    rw [idOp_shift, idOp_shift] at hxy
    exact Subtype.ext (mul_left_cancel₀ h1z hxy)
  · refine ⟨⟨(1 - z)⁻¹ * y, idOp_mem _⟩, ?_⟩
    rw [idOp_shift]
    field_simp
  · refine ⟨⟨(1 - z)⁻¹ * y, idOp_mem _⟩, ?_, ?_⟩
    · rw [idOp_shift]
      field_simp
    · simp

/-- m03b (band → whole line, resolvent hypothesis kept) is FALSE: `δ_1` with `0 ∈ ρ(idOp)`,
`E(ℝ) = id`. -/
theorem R03b_whole_line_FALSE :
    ¬ (∀ (E : BorelPVM ℂ) (r : ℝ),
        (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet →
        ∃ δ : ℝ, 0 < δ ∧ E.proj Set.univ MeasurableSet.univ = OrthogonalProjection.zero) := by
  intro h
  have hres : ((0 : ℝ) : ℂ) ∈ (unbOperatorB (dirac (H := ℂ) 1) idℂ idℂ_measurable).resolventSet := by
    rw [← idOp_eq_unbOperatorB_dirac_one]
    exact mem_resolventSet_idOp _ (by norm_num)
  obtain ⟨δ, -, hz⟩ := h (dirac 1) 0 hres
  rw [(dirac (H := ℂ) 1).proj_univ] at hz
  exact id_ne_zero_C hz

/-- m04 (`Ioo → Icc` in the conclusion of the cover lemma) is FALSE: `δ_0` on `(0,1)`: every
interior point has a zero band, but `E([0,1]) = id`. -/
theorem R04_Icc_FALSE :
    ¬ (∀ (E : BorelPVM ℂ) (a b : ℝ),
        (∀ r ∈ Set.Ioo a b, ∃ δ : ℝ, 0 < δ ∧
          E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero) →
        E.proj (Set.Icc a b) measurableSet_Icc = OrthogonalProjection.zero) := by
  intro h
  have hz := h (dirac 0) 0 1 (fun r hr => ⟨r, hr.1, by
    simp [dirac, Set.mem_Ioo]⟩)
  have : (dirac (H := ℂ) 0).proj (Set.Icc 0 1) measurableSet_Icc = OrthogonalProjection.id := by
    simp [dirac, Set.mem_Icc]
  rw [this] at hz
  exact id_ne_zero_C hz

/-- m05 (`htie` dropped) is FALSE: `T = ∫ λ dδ_{−1}` satisfies the domain clause of `δ_1`
(both sides are `True` on every vector) but `T ≠ ∫ λ dδ_1 = idOp`. -/
theorem R05_no_htie_FALSE :
    ¬ (∀ (T : UnboundedOperator ℂ) (E : BorelPVM ℂ),
        (∀ x : ℂ, x ∈ (T.domain : Set ℂ)
          ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x)) →
        T = unbOperatorB E idℂ idℂ_measurable) := by
  intro h
  have h1 := h (unbOperatorB (dirac (-1)) idℂ idℂ_measurable) (dirac 1) (fun x => by
    constructor
    · intro _
      rw [scalarPVMMeasureB_dirac]
      exact (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top
    · intro _
      exact mem_unbDomainB_dirac_idℂ (-1) x)
  rw [← idOp_eq_unbOperatorB_dirac_one] at h1
  exact idOp_ne_unbOperatorB_dirac_neg h1.symm

end PhysProof

#print axioms PhysProof.R02_half_delta_FALSE
#print axioms PhysProof.R03_no_hyp_FALSE
#print axioms PhysProof.R03b_whole_line_FALSE
#print axioms PhysProof.R04_Icc_FALSE
#print axioms PhysProof.R05_no_htie_FALSE
