/- refute-mutate-MUT-05, probe 02: FALSITY CONTROL for the corrected fix.
   rm05_01 proved the one-sided strengthening
     RepresentsBW T hsa E ↔ (D(T) ⊆ D_E ∧ tie)
   using `hsa` exactly once (for D_E ⊆ D(T)). This file shows `hsa` is load-bearing there:
   with `hsa` dropped, `(D(T) ⊆ D_E ∧ tie) → T = ∫λ dE` is FALSE.
   Witness in ℓ²(ℕ): T = the zero operator on the finite-support core (`diagOp (fun _ => 0)`),
   E = δ₀. Then D(T) = finiteSupp ⊆ D_E = ⊤, the tie reads 0 = 0·⟪x,y⟫, but T ≠ ∫λ dδ₀ = 0 on ⊤,
   because yC = (2⁻ᵏ)ₖ ∈ D_E is not finitely supported. -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory Filter

namespace PhysProof

open UnboundedOperator BorelPVM BothSlotsControl

/-- Every vector lies in the domain of `∫ λ dδ_a` (mirror of `mem_unbDomainB_dirac_iIdℂ`). -/
theorem mem_unbDomainB_dirac_idℂ_RM05 (a : ℝ) (v : DiagH) :
    v ∈ unbDomainB (dirac a) idℂ := by
  rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
  exact (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top

/-- The zero diagonal operator on the core sends every domain vector to `0`. -/
theorem diagOp_zero_toFun_RM05 (x : (diagOp (fun _ : ℕ => (0 : ℝ))).domain) :
    (diagOp (fun _ : ℕ => (0 : ℝ))).toFun x = 0 := by
  apply lp.ext
  funext k
  rw [diagOp_toFun_apply, lp.coeFn_zero, Pi.zero_apply]
  simp

/-- `yC` is not finitely supported. -/
theorem yC_not_mem_finiteSupp_RM05 : yC ∉ finiteSupp := by
  intro hy
  have hfin : {i : ℕ | yC i ≠ 0}.Finite := hy
  have huniv : {i : ℕ | yC i ≠ 0} = Set.univ := by
    ext k
    simp [yC_apply]
  rw [huniv] at hfin
  exact Set.infinite_univ hfin

/-- The core-domain zero operator is NOT `∫ λ dδ₀` (domains differ at `yC`). -/
theorem diagOp_zero_ne_unbOperatorB_dirac_zero_RM05 :
    diagOp (fun _ : ℕ => (0 : ℝ)) ≠ unbOperatorB (dirac 0) idℂ idℂ_measurable := by
  intro h
  have hd := congrArg UnboundedOperator.domain h
  have hy : yC ∈ (diagOp (fun _ : ℕ => (0 : ℝ))).domain := by
    rw [hd]
    exact mem_unbDomainB_dirac_idℂ_RM05 0 yC
  exact yC_not_mem_finiteSupp_RM05 hy

/-- **FALSITY CONTROL**: the one-sided strengthening of rm05_01 with `hsa` dropped is FALSE.
So `hsa` is load-bearing in `eq_unbOperatorB_of_subset_tie_RM05`, and the corrected fix
cannot be pushed further in that direction either. -/
theorem subset_tie_no_hsa_FALSE_RM05 :
    ¬ (∀ (T : UnboundedOperator DiagH) (E : BorelPVM DiagH),
        (∀ x : DiagH, x ∈ (T.domain : Set DiagH)
          → Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x)) →
        (∀ (x y : T.domain),
          @inner ℂ DiagH _ (T.toFun x) (↑y : DiagH)
            = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : DiagH) (↑y : DiagH)) →
        T = unbOperatorB E idℂ idℂ_measurable) := by
  intro h
  refine diagOp_zero_ne_unbOperatorB_dirac_zero_RM05 (h _ (dirac 0) ?_ ?_)
  · intro x _
    have := mem_unbDomainB_dirac_idℂ_RM05 0 x
    rw [mem_unbDomainB] at this
    simpa only [norm_idℂ_sq] using this
  · intro x y
    rw [diagOp_zero_toFun_RM05, inner_zero_left, offDiagIntegralB_dirac]
    simp

#print axioms subset_tie_no_hsa_FALSE_RM05
#print axioms diagOp_zero_ne_unbOperatorB_dirac_zero_RM05

end PhysProof
