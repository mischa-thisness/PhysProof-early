import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! retire lens, probe 05: R5 FALSITY CONTROLS — the two mutated statements are kernel-refuted.

Mutant M1 (of `eq_of_generator_eq`): weaken the hypothesis from equal generators to equal
generator DOMAINS. Mutant M1' (cruder): agreement at `t = 0`. Mutant M2 (of
`generator_stoneGroupB`): conclude `generator = ∫ (−λ) dE` instead of `∫ λ dE`. -/

namespace RetireLens
open PhysProof PhysProof.BorelPVM PhysProof.UnboundedOperator PhysProof.StronglyContUnitaryGroup

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem stoneGroupB_dirac_apply (a t : ℝ) (x : H) :
    ((stoneGroupB (dirac a)).U t).toClm x = Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) • x := by
  apply ext_inner_left ℂ
  intro y
  rw [stoneGroupB_U_toClm, stoneOpB_def, offDiagOpB_inner, offDiagIntegralB_dirac,
    inner_smul_right]
  rfl

theorem generator_stoneGroupB_dirac_domain (a : ℝ) (x : H) :
    x ∈ (stoneGroupB (dirac a)).generator.domain := by
  apply mem_generator_domain_of_mem_unbDomainB
  rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
  exact (MeasureTheory.integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top

/-- On `ℂ` the phase group IS the `δ_1` Borel Stone group. -/
theorem phaseGroup_eq_stoneGroupB_dirac_one : phaseGroup = stoneGroupB (dirac 1) := by
  apply ext_of_U; funext t; apply UnitaryOp.ext'; ext
  rw [stoneGroupB_dirac_apply]
  simp only [phaseGroup, phaseUnitary, ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply]
  congr 2; push_cast; ring

/-- On `ℂ` the trivial group IS the `δ_0` Borel Stone group. -/
theorem trivialGroup_eq_stoneGroupB_dirac_zero : trivialGroup = stoneGroupB (dirac 0) := by
  apply ext_of_U; funext t; apply UnitaryOp.ext'; ext
  rw [stoneGroupB_dirac_apply]
  simp [trivialGroup, UnitaryOp.one]

/-- **M1 refuted**: a strongly continuous unitary group is NOT determined by its generator's
domain (phase and trivial groups on `ℂ` both have domain `⊤`, and differ). -/
theorem mutant_M1_domain_refuted :
    ¬ (∀ (G₁ G₂ : StronglyContUnitaryGroup ℂ),
        G₁.generator.domain = G₂.generator.domain → G₁ = G₂) := by
  intro hmut
  apply phaseGroup_ne_trivialGroup
  apply hmut
  rw [phaseGroup_eq_stoneGroupB_dirac_one, trivialGroup_eq_stoneGroupB_dirac_zero]
  ext x
  exact ⟨fun _ => generator_stoneGroupB_dirac_domain 0 x,
    fun _ => generator_stoneGroupB_dirac_domain 1 x⟩

/-- **M1' refuted**: agreement at `t = 0` does not determine the group. -/
theorem mutant_M1'_U0_refuted :
    ¬ (∀ (G₁ G₂ : StronglyContUnitaryGroup ℂ), G₁.U 0 = G₂.U 0 → G₁ = G₂) := by
  intro hmut
  exact phaseGroup_ne_trivialGroup (hmut _ _ (by rw [phaseGroup.map_zero, trivialGroup.map_zero]))

theorem negIdℂ_measurable : Measurable (fun t : ℝ => -(t : ℂ)) :=
  Complex.continuous_ofReal.neg.measurable

/-- **M2 refuted**: the generator of `stoneGroupB E` is NOT `∫ (−λ) dE` for every `E` (fails at
`E = δ_1` on any nontrivial `H`; here `H := ℂ`). Mirrors `idOp_ne_unbOperatorB_dirac_neg`. -/
theorem mutant_M2_neg_refuted :
    ¬ (∀ (E : BorelPVM ℂ),
        (stoneGroupB E).generator = unbOperatorB E (fun t : ℝ => -(t : ℂ)) negIdℂ_measurable) := by
  intro hmut
  have hmut1 := hmut (dirac 1)
  rw [generator_stoneGroupB] at hmut1
  -- now: ∫ λ dδ₁ = ∫ (−λ) dδ₁ as unbounded operators
  have hD : ∀ v : ℂ, v ∈ unbDomainB (dirac (H := ℂ) 1) idℂ := by
    intro v
    rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
    exact (MeasureTheory.integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top
  set x : ℂ := 1 with hx_def
  have hx0 : x ≠ 0 := one_ne_zero
  -- value of the left side at x is x (from the δ₁ model): graph membership
  have hval_left : unbOpB (dirac (H := ℂ) 1) idℂ idℂ_measurable x = x := by
    apply ext_inner_left ℂ
    intro y
    rw [inner_unbOpB _ _ _ (hD x) (hD y), offDiagIntegralB_dirac]
    simp [idℂ]
  have hg : ((x, x) : ℂ × ℂ) ∈ (unbOperatorB (dirac (H := ℂ) 1) idℂ idℂ_measurable).graph :=
    ⟨⟨x, hD x⟩, by
      show (x, unbOpB (dirac (H := ℂ) 1) idℂ idℂ_measurable x) = (x, x)
      rw [hval_left]⟩
  rw [hmut1] at hg
  obtain ⟨⟨z, hz⟩, hzx⟩ := hg
  have hz1 : z = x := congrArg Prod.fst hzx
  have hval : unbOpB (dirac 1) (fun t : ℝ => -(t : ℂ)) negIdℂ_measurable z = x :=
    congrArg Prod.snd hzx
  have hin := inner_unbOpB (dirac 1) (fun t : ℝ => -(t : ℂ)) negIdℂ_measurable hz hz
  rw [hval, offDiagIntegralB_dirac, hz1] at hin
  have h0 : @inner ℂ ℂ _ x x = 0 := by
    simp only [Complex.ofReal_one, neg_mul, one_mul] at hin
    linear_combination hin / 2
  exact hx0 (inner_self_eq_zero.mp h0)

#print axioms RetireLens.mutant_M1_domain_refuted
#print axioms RetireLens.mutant_M1'_U0_refuted
#print axioms RetireLens.mutant_M2_neg_refuted

end RetireLens
