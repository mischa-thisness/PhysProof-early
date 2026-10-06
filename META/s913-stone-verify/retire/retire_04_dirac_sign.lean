import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! retire lens, probe 04: R4 sign convention and content at `E = dirac a`, and non-constancy of
`stonesEquivB`. -/

namespace RetireLens
open PhysProof PhysProof.BorelPVM PhysProof.UnboundedOperator

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **(R4a)** At `E = δ_a` the Borel Stone group acts as multiplication by `e^{ita}`, on every `H`. -/
theorem stoneGroupB_dirac_apply (a t : ℝ) (x : H) :
    ((stoneGroupB (dirac a)).U t).toClm x = Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) • x := by
  apply ext_inner_left ℂ
  intro y
  rw [stoneGroupB_U_toClm, stoneOpB_def, offDiagOpB_inner, offDiagIntegralB_dirac,
    inner_smul_right]
  rfl

/-- **(R4b, domain)** The generator of the `δ_a` group is everywhere defined. -/
theorem generator_stoneGroupB_dirac_domain (a : ℝ) (x : H) :
    x ∈ (stoneGroupB (dirac a)).generator.domain := by
  apply mem_generator_domain_of_mem_unbDomainB
  rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
  exact (MeasureTheory.integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top

/-- **(R4b, value)** The generator of the `δ_a` group is `a · id`: sign convention
`(U(t)x − x)/(it) → a x` for `U(t) = e^{ita}`. -/
theorem generator_stoneGroupB_dirac_apply (a : ℝ) (x : H) :
    (stoneGroupB (dirac a)).generator.toFun ⟨x, generator_stoneGroupB_dirac_domain a x⟩
      = (a : ℂ) • x := by
  have hD : ∀ v : H, v ∈ unbDomainB (dirac a) idℂ := by
    intro v
    rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
    exact (MeasureTheory.integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top
  rw [generator_stoneGroupB_apply (dirac a) _ (hD x)]
  apply ext_inner_left ℂ
  intro y
  rw [inner_unbOpB _ _ _ (hD x) (hD y), offDiagIntegralB_dirac, inner_smul_right]
  rfl

/-- **(R4c)** Through the top-level bijection: `stonesEquivB ⟨idOp⟩` IS the `δ_1` group
(generators agree: `idOp = ∫ λ dδ_1`), hence acts as `e^{it}`. -/
theorem stonesEquivB_idOp_eq [Nontrivial H] :
    stonesEquivB ⟨idOp (H := H), idOp_isSelfAdjoint⟩ = stoneGroupB (dirac 1) := by
  apply StronglyContUnitaryGroup.eq_of_generator_eq
  rw [stonesEquivB_generator, generator_stoneGroupB]
  exact idOp_eq_unbOperatorB_dirac_one

theorem stonesEquivB_idOp_apply [Nontrivial H] (t : ℝ) (x : H) :
    ((stonesEquivB ⟨idOp (H := H), idOp_isSelfAdjoint⟩).U t).toClm x
      = Complex.exp (Complex.I * (t : ℂ) * (1 : ℂ)) • x := by
  rw [stonesEquivB_idOp_eq]
  exact_mod_cast stoneGroupB_dirac_apply 1 t x

/-- **(R4d)** `stonesEquivB` is not constant on `ℂ`: two self-adjoint operators with distinct
groups (the generators of the phase and trivial groups). -/
theorem stonesEquivB_not_constant :
    ∃ A B : { A : UnboundedOperator ℂ // A.IsSelfAdjoint }, stonesEquivB A ≠ stonesEquivB B := by
  refine ⟨stonesEquivB.symm StronglyContUnitaryGroup.phaseGroup,
    stonesEquivB.symm StronglyContUnitaryGroup.trivialGroup, ?_⟩
  rw [Equiv.apply_symm_apply, Equiv.apply_symm_apply]
  exact StronglyContUnitaryGroup.phaseGroup_ne_trivialGroup

/-- And the operators themselves differ (the operator side has ≥ 2 inhabitants). -/
theorem two_distinct_selfadjoint_on_C :
    (stonesEquivB.symm StronglyContUnitaryGroup.phaseGroup : { A : UnboundedOperator ℂ // A.IsSelfAdjoint })
      ≠ stonesEquivB.symm StronglyContUnitaryGroup.trivialGroup := by
  intro h
  exact StronglyContUnitaryGroup.phaseGroup_ne_trivialGroup (stonesEquivB.symm.injective h)

#print axioms RetireLens.stoneGroupB_dirac_apply
#print axioms RetireLens.generator_stoneGroupB_dirac_apply
#print axioms RetireLens.stonesEquivB_idOp_eq
#print axioms RetireLens.stonesEquivB_idOp_apply
#print axioms RetireLens.stonesEquivB_not_constant
#print axioms RetireLens.two_distinct_selfadjoint_on_C

end RetireLens
