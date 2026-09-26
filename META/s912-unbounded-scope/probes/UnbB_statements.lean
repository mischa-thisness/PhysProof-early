import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem

/-! s912 scout: STATEMENTS ONLY (sorry bodies) for the unbounded calculus at BorelPVM grade.
Grade-free symbol helpers (`symTrunc`, `symBddSet`, ...) are reused from the all-sets
namespace `ProjectionValuedMeasure` -- they never mention the PVM. -/

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le)

/-- (1) the domain `D_f := {x | ∫ ‖f‖² dμ_x < ∞}` is a submodule. -/
noncomputable def unbDomainB (E : BorelPVM H) (f : ℝ → ℂ) : Submodule ℂ H where
  carrier := {x : H | Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x)}
  zero_mem' := sorry
  add_mem' := sorry
  smul_mem' := sorry

/-- (2) truncations are Cauchy on the domain. -/
theorem cauchySeq_offDiagOpB_symTrunc (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : H)
    (hint : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x)) :
    CauchySeq (fun n : ℕ => (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
      (symTrunc_norm_le f n)) x) := sorry

/-- the operator: limit of truncations (junk off the domain). -/
noncomputable def unbOpB (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) (x : H) : H :=
  limUnder atTop (fun n : ℕ => (offDiagOpB E (symTrunc f n)
    (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x)

/-- (3) the defining property on `D_f × D_f`: `⟪y, T_f x⟫ = ∫ f dμ_{y,x}`.
Both slots in the domain: the polarisation form of `offDiagIntegralB` integrates `f`
against `μ_{y±x}`, `μ_{y±ix}`, which needs `y ± x, y ± ix ∈ D_f` (L¹ of `f` from L² and
finiteness). With `y` arbitrary the Bochner junk convention makes the RHS wrong. -/
theorem inner_unbOpB (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :
    @inner ℂ H _ y (unbOpB E f hf x) = offDiagIntegralB E f y x := sorry

/-- dense domain (needed to package an `UnboundedOperator`). -/
theorem unbDomainB_dense (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) :
    Dense ((unbDomainB E f : Submodule ℂ H) : Set H) := sorry

theorem unbOpB_add (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :
    unbOpB E f hf (x + y) = unbOpB E f hf x + unbOpB E f hf y := sorry

theorem unbOpB_smul (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (c : ℂ) {x : H} (hx : x ∈ unbDomainB E f) :
    unbOpB E f hf (c • x) = c • unbOpB E f hf x := sorry

noncomputable def unbOperatorB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) : UnboundedOperator H where
  domain := unbDomainB E f
  domain_dense := unbDomainB_dense E f hf
  toFun :=
    { toFun := fun x => unbOpB E f hf (x : H)
      map_add' := fun x y => unbOpB_add E f hf x.2 y.2
      map_smul' := fun c x => unbOpB_smul E f hf c x.2 }

/-- (4) identification: the Borel PVM that `spectral_theoremB` supplies turns `T`
into `∫ λ dE(λ)` -- equality of unbounded operators (same graph). -/
theorem eq_unbOperatorB_of_representsBW (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (hE : BoundedTransformLift.RepresentsBW T hsa E) :
    T = unbOperatorB E idℂ idℂ_measurable := sorry

/-- (4') the spectral theorem in operator form. -/
theorem spectral_theoremB_operator (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    ∃! E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E ∧
      T = unbOperatorB E idℂ idℂ_measurable := sorry

end BorelPVM
end PhysProof
