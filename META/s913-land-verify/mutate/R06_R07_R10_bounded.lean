/- M2 falsity controls: m06 (tie slots swapped), m07 (2 • offDiagOpB), m10 (stepSymbol n+1). -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory
namespace PhysProof
open BorelPVM UnboundedOperator

theorem idOp_mem (x : ℂ) : x ∈ (idOp (H := ℂ)).domain := Submodule.mem_top

/-- m06 (`⟪Tx, y⟫ → ⟪y, Tx⟫` in the tie of the iff) is FALSE: `idOp`/`δ_1` satisfies
`RepresentsBW` but not the swapped tie at `x = 1, y = i`. -/
theorem R06_swap_tie_FALSE :
    ¬ (∀ (T : UnboundedOperator ℂ) (hsa : T.IsSelfAdjoint) (E : BorelPVM ℂ),
        BoundedTransformLift.RepresentsBW T hsa E ↔
          ((∀ x : ℂ, x ∈ (T.domain : Set ℂ)
              ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x)) ∧
           ∀ (x y : T.domain),
             @inner ℂ ℂ _ (↑y : ℂ) (T.toFun x)
               = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : ℂ) (↑y : ℂ))) := by
  intro h
  have h1 := (h _ idOp_isSelfAdjoint (dirac 1)).mp
    BoundedTransformLift.representsBW_dirac_one_idOp
  have h2 := h1.2 ⟨1, idOp_mem 1⟩ ⟨Complex.I, idOp_mem _⟩
  rw [offDiagIntegralB_dirac] at h2
  have hval : (idOp (H := ℂ)).toFun ⟨1, idOp_mem 1⟩ = 1 := rfl
  rw [hval] at h2
  simp only [RCLike.inner_apply', Complex.conj_I, Complex.ofReal_one, one_mul, mul_one,
    map_one] at h2
  -- h2 : -I = I
  exact Complex.I_ne_zero (by linear_combination (-1/2 : ℂ) * h2)

/-- m07 (`2 • offDiagOpB` on the right) is FALSE: at `f ≡ 1` on `δ_1` the two sides send
`1` to `1` and `2`. -/
theorem R07_doubled_FALSE :
    ¬ (∀ (E : BorelPVM ℂ) (f : ℝ → ℂ) (C : ℝ) (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C),
        unbOperatorB E f hf
          = ofContinuousLinearMap ((2 : ℂ) • offDiagOpB E f hf hb)) := by
  intro h
  have hb : ∀ t : ℝ, ‖(fun _ : ℝ => (1 : ℂ)) t‖ ≤ 1 := fun _ => by simp
  have h1 := h (dirac 1) (fun _ => 1) 1 measurable_const hb
  rw [unbOperatorB_eq_ofContinuousLinearMap (dirac 1) (fun _ => 1) measurable_const hb,
    offDiagOpB_const] at h1
  have hg : ((1 : ℂ), ((1 : ℂ) • (1 : ℂ →L[ℂ] ℂ)) 1)
      ∈ (ofContinuousLinearMap ((1 : ℂ) • (1 : ℂ →L[ℂ] ℂ))).graph :=
    ⟨⟨1, Submodule.mem_top⟩, rfl⟩
  rw [h1] at hg
  obtain ⟨⟨z, _⟩, hz⟩ := hg
  have hz1 : z = 1 := congrArg Prod.fst hz
  have hv := congrArg Prod.snd hz
  simp only [hz1] at hv
  change ((2 : ℂ) • ((1 : ℂ) • (1 : ℂ →L[ℂ] ℂ))) 1 = ((1 : ℂ) • (1 : ℂ →L[ℂ] ℂ)) 1 at hv
  simp at hv

/-- The bounded Borel calculus of `δ_a` on `ℂ` is multiplication by `g a`. -/
theorem offDiagOpB_dirac_C (a : ℝ) (g : ℝ → ℂ) {C : ℝ} (hm : Measurable g)
    (hb : ∀ t, ‖g t‖ ≤ C) :
    offDiagOpB (dirac (H := ℂ) a) g hm hb = g a • (1 : ℂ →L[ℂ] ℂ) := by
  symm
  refine eq_offDiagOpB_of_inner _ _ hm hb _ (fun x y => ?_)
  rw [offDiagIntegralB_dirac]
  simp [inner_smul_right, mul_assoc]

open ProjectionValuedMeasure (simpleSymbol simpleSymbol_measurable simpleSymbol_norm_le
  stepSymbol) in
/-- m10 (`stepSymbol f n → stepSymbol f (n+1)`) is FALSE: at `n = 0` the sampling operator is
the empty sum `0`, while the level-1 step symbol of `f ≡ 1` reads `1` at `δ_0`. -/
theorem R10_step_succ_FALSE :
    ¬ (∀ (E : BorelPVM ℂ) (f : ℝ → ℂ) (n : ℕ),
        stepApprox E f n
          = offDiagOpB E (stepSymbol f (n + 1))
              (simpleSymbol_measurable _ _ _ (fun _ => measurableSet_Ico))
              (simpleSymbol_norm_le _ _ _)) := by
  intro h
  have h1 := h (dirac 0) (fun _ => 1) 0
  rw [offDiagOpB_dirac_C] at h1
  have hL : stepApprox (dirac (H := ℂ) 0) (fun _ => 1) 0 = 0 := by
    simp [stepApprox]
  have hS : stepSymbol (fun _ : ℝ => (1 : ℂ)) (0 + 1) 0 = 1 := by
    have h4 : 2 * (0 + 1) * 2 ^ (0 + 1) = 4 := by norm_num
    simp only [stepSymbol, simpleSymbol, h4, Finset.sum_range_succ, Finset.sum_range_zero,
      Set.indicator_apply, Set.mem_Ico]
    norm_num
  rw [hL, hS] at h1
  have := congrArg (fun L : ℂ →L[ℂ] ℂ => L 1) h1
  simp at this

end PhysProof

#print axioms PhysProof.R06_swap_tie_FALSE
#print axioms PhysProof.R07_doubled_FALSE
#print axioms PhysProof.R10_step_succ_FALSE
