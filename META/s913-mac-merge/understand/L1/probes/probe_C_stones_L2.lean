-- L1 probe C: `offDiagOpB_tendsto_unbOpB_of_L2` on top of OURS' StonesTheorem.lean, exactly the
-- text of StonesTheorem.insert.offDiagOpB_tendsto_unbOpB_of_L2.lean, in the scope of OURS'
-- `section StonePortB` / `namespace BorelPVM` (StonesTheorem.lean 178-185, 2922-2929).
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

noncomputable section

open scoped InnerProductSpace ComplexConjugate
open MeasureTheory intervalIntegral

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

section StonePortB

open Filter Topology

namespace BorelPVM

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_tendsto
  norm_symTrunc_le)

-- ===== BEGIN StonesTheorem.insert.offDiagOpB_tendsto_unbOpB_of_L2.lean =====
/-- **Scalar `L²` convergence gives strong convergence.** If bounded measurable symbols
`g i` converge to a possibly unbounded measurable `f` in `L²(μ_x)` along any filter, then
`(∫ g i dE) x → (∫ f dE) x` in norm, for every `x` in the domain of `∫ f dE`. One rewrite
with `norm_offDiagOpB_sub_unbOpB_sq`. Ported from the Mac seat (s913m), which stated it in
its `BorelGradeUnbounded.lean` and called the norm identity in the argument order `g f`;
main's identity takes `f g`, and the statement here is the Mac line's verbatim. -/
theorem offDiagOpB_tendsto_unbOpB_of_L2 (E : BorelPVM H)
    {ι : Type*} {l : Filter ι} (g : ι → ℝ → ℂ) (C : ι → ℝ)
    (hg : ∀ i, Measurable (g i)) (hgb : ∀ i t, ‖g i t‖ ≤ C i)
    (f : ℝ → ℂ) (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f)
    (hL2 : Tendsto (fun i => ∫ t, ‖g i t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x))
      l (nhds 0)) :
    Tendsto (fun i => offDiagOpB E (g i) (hg i) (hgb i) x) l
      (nhds (unbOpB E f hf x)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have h := (Real.continuous_sqrt.tendsto 0).comp hL2
  simp only [Real.sqrt_zero] at h
  convert h using 1
  funext i
  dsimp only [Function.comp_apply]
  rw [← norm_offDiagOpB_sub_unbOpB_sq E f (g i) hf (hg i) (hgb i) hx,
    Real.sqrt_sq (norm_nonneg _)]

-- ===== END =====

-- MUTANT: THEIRS' call verbatim (argument order `g f`) must FAIL against main's identity
theorem L1probe_mutant_theirs_arg_order (E : BorelPVM H)
    {ι : Type*} (g : ι → ℝ → ℂ) (C : ι → ℝ)
    (hg : ∀ i, Measurable (g i)) (hgb : ∀ i t, ‖g i t‖ ≤ C i)
    (f : ℝ → ℂ) (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f) (i : ι) :
    ‖offDiagOpB E (g i) (hg i) (hgb i) x - unbOpB E f hf x‖ ^ 2
      = ∫ t, ‖g i t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x) :=
  norm_offDiagOpB_sub_unbOpB_sq E (g i) f (hg i) (hgb i) hf hx

end BorelPVM

end StonePortB

end PhysProof

#check @PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2
#print axioms PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2
