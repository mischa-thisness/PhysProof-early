import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open scoped InnerProductSpace ComplexConjugate
open Filter Topology

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace StronglyContUnitaryGroup

/-- Two strongly continuous unitary groups with the same family `U` are equal. -/
theorem ext_of_U {G₁ G₂ : StronglyContUnitaryGroup H} (h : G₁.U = G₂.U) : G₁ = G₂ := by
  cases G₁; cases G₂; simp only at h; subst h; rfl

/-- The scalar identity behind the difference-quotient conversion:
`(h⁻¹ : ℂ) = I * (h * I)⁻¹`. -/
theorem coe_inv_eq_I_mul_inv (h : ℝ) :
    ((h⁻¹ : ℝ) : ℂ) = Complex.I * ((h : ℂ) * Complex.I)⁻¹ := by
  rw [Complex.ofReal_inv, mul_inv, Complex.inv_I]
  linear_combination (h : ℂ)⁻¹ * Complex.I_sq

/-- The real difference quotient of the orbit `s ↦ U(s)x` at `t` factors through
`U(t)` applied to the complex generator quotient at `0`. -/
theorem orbit_slope_eq (G : StronglyContUnitaryGroup H) (x : H) (t h : ℝ) :
    h⁻¹ • ((G.U (t + h)).toClm x - (G.U t).toClm x) =
      Complex.I • (G.U t).toClm (((h : ℂ) * Complex.I)⁻¹ • ((G.U h).toClm x - x)) := by
  rw [G.map_add t h, ContinuousLinearMap.comp_apply, ← map_sub, map_smul, smul_smul,
    RCLike.real_smul_eq_coe_smul (K := ℂ)]
  congr 1
  push_cast
  rw [mul_inv, Complex.inv_I]
  linear_combination (h : ℂ)⁻¹ * Complex.I_sq

/-- Variant closing via `Complex.coe_smul`. -/
theorem orbit_slope_eq' (G : StronglyContUnitaryGroup H) (x : H) (t h : ℝ) :
    h⁻¹ • ((G.U (t + h)).toClm x - (G.U t).toClm x) =
      Complex.I • (G.U t).toClm (((h : ℂ) * Complex.I)⁻¹ • ((G.U h).toClm x - x)) := by
  rw [G.map_add t h, ContinuousLinearMap.comp_apply, ← map_sub, map_smul, smul_smul,
    ← Complex.coe_smul, Complex.ofReal_inv, mul_inv, Complex.inv_I]
  congr 1
  linear_combination (h : ℂ)⁻¹ * Complex.I_sq

/-- The orbit `s ↦ U(s)x` of a vector `x ∈ D(A)` is differentiable at every `t`, with
derivative `i · U(t)(Ax)`. -/
theorem hasDerivAt_orbit (G : StronglyContUnitaryGroup H) (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • (G.U t).toClm (G.generator.toFun x)) t := by
  rw [hasDerivAt_iff_tendsto_slope_zero]
  have hx_spec := x.property.choose_spec
  have hlim : Tendsto
      (fun h : ℝ => Complex.I • (G.U t).toClm (((h : ℂ) * Complex.I)⁻¹ • ((G.U h).toClm x - x)))
      (𝓝[≠] 0) (𝓝 (Complex.I • (G.U t).toClm (G.generator.toFun x))) :=
    (((G.U t).toClm.continuous.tendsto _).comp hx_spec).const_smul Complex.I
  refine hlim.congr ?_
  intro h
  exact (G.orbit_slope_eq x t h).symm

end StronglyContUnitaryGroup

end PhysProof
