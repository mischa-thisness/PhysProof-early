
/-! ## SKEPTIC S2 / S3 — Dirac sign convention and non-degeneracy -/

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- S2: at the Dirac PVM `δ_a` the Stone operator is multiplication by `e^{ita}`. -/
theorem stoneOpB_dirac_apply (a t : ℝ) (x : H) :
    stoneOpB (dirac a) t x = expFun t a • x := by
  refine ext_inner_left ℂ fun y => ?_
  rw [stoneOpB, offDiagOpB_inner, offDiagIntegralB_dirac, inner_smul_right]

/-- The difference quotient of the Dirac group at `x` is `q_t(a) • x`, which tends to `a • x`. -/
theorem tendsto_diffQuot_dirac (a : ℝ) (x : H) :
    Filter.Tendsto
      (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB (dirac a)).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds ((a : ℂ) • x)) := by
  have h : ∀ t : ℝ, ((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB (dirac a)).U t).toClm x - x)
      = stoneQuotFun t a • x := by
    intro t
    rw [stoneGroupB_U_toClm, stoneOpB_dirac_apply]
    simp only [stoneQuotFun, ← smul_smul, sub_smul, one_smul]
  simp only [h]
  exact (stoneQuotFun_tendsto a).smul_const x

theorem mem_generator_domain_dirac (a : ℝ) (x : H) :
    x ∈ (stoneGroupB (dirac a)).generator.domain :=
  ⟨(a : ℂ) • x, tendsto_diffQuot_dirac a x⟩

/-- **S2 headline**: the generator of the Dirac Stone group `t ↦ e^{ita}` is `a · id`
(sign: `+a`, matching `U(t) = e^{itA}`). -/
theorem generator_stoneGroupB_dirac_apply (a : ℝ) (x : H) :
    (stoneGroupB (dirac a)).generator.toFun ⟨x, mem_generator_domain_dirac a x⟩ = (a : ℂ) • x :=
  tendsto_nhds_unique (mem_generator_domain_dirac a x).choose_spec (tendsto_diffQuot_dirac a x)

/-- Cross-check between the two calculi: the Borel unbounded calculus at `idℂ` on `δ_a`
is `a · id` too (through the deliverable's identification). -/
theorem unbOpB_dirac_idℂ_apply (a : ℝ) (x : H) :
    unbOpB (dirac a) idℂ idℂ_measurable x = (a : ℂ) • x := by
  have hx : x ∈ unbDomainB (dirac a) idℂ :=
    mem_unbDomainB_idℂ_of_mem_generator_domain _ (mem_generator_domain_dirac a x)
  rw [← generator_stoneGroupB_apply (dirac a) (mem_generator_domain_dirac a x) hx,
    generator_stoneGroupB_dirac_apply]

/-- Concrete instance on `H = ℂ`, `a = 1`, `x = 1`: the group is `e^{it}` and the generator
sends `1 ↦ 1` (NOT `-1`). -/
example (t : ℝ) : stoneOpB (dirac 1 : BorelPVM ℂ) t 1 = Complex.exp (Complex.I * t) := by
  rw [stoneOpB_dirac_apply]; simp [expFun]

example : (stoneGroupB (dirac 1 : BorelPVM ℂ)).generator.toFun ⟨1, mem_generator_domain_dirac 1 1⟩
    = 1 := by
  rw [generator_stoneGroupB_dirac_apply]; simp

/-- Sign discrimination, kernel-checked: the generator value at `a = 1` is not `-1`. -/
theorem generator_dirac_one_ne_neg :
    (stoneGroupB (dirac 1 : BorelPVM ℂ)).generator.toFun ⟨1, mem_generator_domain_dirac 1 1⟩
      ≠ -1 := by
  rw [generator_stoneGroupB_dirac_apply]; norm_num

/-- S3: the Dirac Stone groups at `1` and `2` differ on `ℂ`: at `t = π` they send `1` to
`-1` and to `1`. -/
theorem stoneGroupB_dirac_one_ne_two :
    stoneGroupB (dirac 1 : BorelPVM ℂ) ≠ stoneGroupB (dirac 2) := by
  intro h
  have hπ := congrArg (fun G : StronglyContUnitaryGroup ℂ => (G.U Real.pi).toClm 1) h
  simp only [stoneGroupB_U_toClm, stoneOpB_dirac_apply, expFun] at hπ
  have h1 : Complex.exp (Complex.I * (Real.pi : ℂ) * ((1 : ℝ) : ℂ)) = -1 := by
    rw [Complex.ofReal_one, mul_one, mul_comm, Complex.exp_pi_mul_I]
  have h2 : Complex.exp (Complex.I * (Real.pi : ℂ) * ((2 : ℝ) : ℂ)) = 1 := by
    rw [show Complex.I * (Real.pi : ℂ) * ((2 : ℝ) : ℂ) = 2 * Real.pi * Complex.I by
      push_cast; ring, Complex.exp_two_pi_mul_I]
  rw [h1, h2] at hπ
  norm_num at hπ

/-- The self-adjoint operator `∫ λ dδ_a(λ)` (`= a · id`), as an element of the domain of `Φ`. -/
noncomputable def diracOpB (a : ℝ) : { A : UnboundedOperator H // A.IsSelfAdjoint } :=
  ⟨unbOperatorB (dirac a) idℂ idℂ_measurable, unbOperatorB_isSelfAdjoint _ _ _ idℂ_real⟩

/-- `Φ (∫ λ dδ_a) = (t ↦ e^{ita})`: the forward map at a Dirac operator is the Dirac Stone
group, by group-from-generator uniqueness. -/
theorem stonesEquivB_diracOpB [Nontrivial H] (a : ℝ) :
    stonesEquivB (diracOpB (H := H) a) = stoneGroupB (dirac a) :=
  StronglyContUnitaryGroup.eq_of_generator_eq _ _ (by
    rw [stonesEquivB_generator, generator_stoneGroupB]; rfl)

/-- **S3 headline**: `Φ` is not constant on `ℂ` — the Dirac operators at `1` and `2` (i.e.
`id` and `2·id`) have different groups. -/
theorem stonesEquivB_diracOpB_one_ne_two :
    stonesEquivB (diracOpB (H := ℂ) 1) ≠ stonesEquivB (diracOpB 2) := by
  rw [stonesEquivB_diracOpB, stonesEquivB_diracOpB]
  exact stoneGroupB_dirac_one_ne_two

theorem diracOpB_one_ne_two : diracOpB (H := ℂ) 1 ≠ diracOpB 2 :=
  fun h => stonesEquivB_diracOpB_one_ne_two (congrArg _ h)

/-- `diracOpB 1` is the identity operator (tree lemma), so the pair really is `id` vs `2·id`. -/
example : (diracOpB (H := H) 1).val = UnboundedOperator.idOp :=
  idOp_eq_unbOperatorB_dirac_one.symm

theorem stonesEquivB_not_constant :
    ∃ A B : { A : UnboundedOperator ℂ // A.IsSelfAdjoint }, stonesEquivB A ≠ stonesEquivB B :=
  ⟨_, _, stonesEquivB_diracOpB_one_ne_two⟩

/-- Any `Φ` satisfying the property's third clause is THE Stone map (uniqueness of `Φ`). -/
theorem stone_map_unique (Φ Φ' : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
      StronglyContUnitaryGroup H)
    (h : ∀ A, (Φ A).generator = A.val) (h' : ∀ A, (Φ' A).generator = A.val) : Φ = Φ' :=
  Equiv.ext fun A => StronglyContUnitaryGroup.generator_injective (by rw [h, h'])

end BorelPVM
end PhysProof

#print axioms PhysProof.BorelPVM.stoneOpB_dirac_apply
#print axioms PhysProof.BorelPVM.generator_stoneGroupB_dirac_apply
#print axioms PhysProof.BorelPVM.unbOpB_dirac_idℂ_apply
#print axioms PhysProof.BorelPVM.generator_dirac_one_ne_neg
#print axioms PhysProof.BorelPVM.stoneGroupB_dirac_one_ne_two
#print axioms PhysProof.BorelPVM.stonesEquivB_diracOpB
#print axioms PhysProof.BorelPVM.stonesEquivB_diracOpB_one_ne_two
#print axioms PhysProof.BorelPVM.stonesEquivB_not_constant
#print axioms PhysProof.BorelPVM.stone_map_unique
