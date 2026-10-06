import PhysProof.Analysis.UnboundedOperator.StonesTheorem
/-! M2 falsity controls at E = dirac 1 on any nontrivial H: each mutated statement is
kernel-REFUTED. -/
namespace PhysProof
namespace BorelPVM
open MeasureTheory
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

def negIdℂ : ℝ → ℂ := fun t => -(idℂ t)
theorem negIdℂ_measurable : Measurable negIdℂ := idℂ_measurable.neg
def twoIdℂ : ℝ → ℂ := fun t => 2 * idℂ t
theorem twoIdℂ_measurable : Measurable twoIdℂ := measurable_const.mul idℂ_measurable

/-- every vector is in the Dirac domain of every symbol -/
theorem mem_unbDomainB_dirac (a : ℝ) (f : ℝ → ℂ) (v : H) : v ∈ unbDomainB (dirac a) f := by
  rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
  exact (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top

/-- if two Dirac calculi agree as unbounded operators, the symbols agree at the atom
(against every state) -/
theorem symbol_eq_of_unbOperatorB_dirac_eq (a : ℝ) (f g : ℝ → ℂ) (hf : Measurable f)
    (hg : Measurable g) (h : unbOperatorB (dirac (H := H) a) f hf = unbOperatorB (dirac (H := H) a) g hg)
    (x : H) : f a * @inner ℂ H _ x x = g a * @inner ℂ H _ x x := by
  have hgr : ((x, unbOpB (dirac a) f hf x) : H × H) ∈ (unbOperatorB (dirac a) f hf).graph :=
    ⟨⟨x, mem_unbDomainB_dirac a f x⟩, rfl⟩
  rw [h] at hgr
  obtain ⟨⟨z, hz⟩, hzx⟩ := hgr
  have hz1 : z = x := congrArg Prod.fst hzx
  have hval : unbOpB (dirac a) g hg z = unbOpB (dirac a) f hf x := congrArg Prod.snd hzx
  have h1 := inner_unbOpB (dirac a) f hf (mem_unbDomainB_dirac a f x) (mem_unbDomainB_dirac a f x)
  have h2 := inner_unbOpB (dirac a) g hg (mem_unbDomainB_dirac a g z) (mem_unbDomainB_dirac a g z)
  rw [hval, hz1] at h2
  rw [offDiagIntegralB_dirac] at h1 h2
  rw [← h1, ← h2]

/-- M2a refuted: at E = dirac 1 the mutant forces  -⟪x,x⟫ = ⟪x,x⟫ -/
theorem m2a_refuted [Nontrivial H] :
    ¬ ∀ E : BorelPVM H, (stoneGroupB E).generator = unbOperatorB E negIdℂ negIdℂ_measurable := by
  intro hm
  have h := hm (dirac 1)
  rw [generator_stoneGroupB] at h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have := symbol_eq_of_unbOperatorB_dirac_eq 1 idℂ negIdℂ idℂ_measurable negIdℂ_measurable h x
  simp only [idℂ, negIdℂ, Complex.ofReal_one, one_mul, neg_mul] at this
  have h0 : @inner ℂ H _ x x = 0 := by linear_combination this / 2
  exact hx0 (inner_self_eq_zero.mp h0)

/-- M2b refuted: at E = dirac 1 the mutant forces  2⟪x,x⟫ = ⟪x,x⟫ -/
theorem m2b_refuted [Nontrivial H] :
    ¬ ∀ E : BorelPVM H, (stoneGroupB E).generator = unbOperatorB E twoIdℂ twoIdℂ_measurable := by
  intro hm
  have h := hm (dirac 1)
  rw [generator_stoneGroupB] at h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have := symbol_eq_of_unbOperatorB_dirac_eq 1 idℂ twoIdℂ idℂ_measurable twoIdℂ_measurable h x
  simp only [idℂ, twoIdℂ, Complex.ofReal_one, one_mul, mul_one] at this
  have h0 : @inner ℂ H _ x x = 0 := by linear_combination -this
  exact hx0 (inner_self_eq_zero.mp h0)

/-- M2c refuted: the mirror group's generator is not ∫λ d(dirac 1) -/
theorem m2c_refuted [Nontrivial H] :
    ¬ ∀ E : BorelPVM H, (stoneGroupB (dirac (-1))).generator = unbOperatorB E idℂ idℂ_measurable := by
  intro hm
  have h := hm (dirac 1)
  rw [generator_stoneGroupB, ← idOp_eq_unbOperatorB_dirac_one] at h
  exact idOp_ne_unbOperatorB_dirac_neg h.symm

#print axioms m2a_refuted
#print axioms m2b_refuted
#print axioms m2c_refuted
end BorelPVM
end PhysProof
