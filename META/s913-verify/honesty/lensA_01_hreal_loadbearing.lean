/-
Honesty lens, s913 verify. Task item 5: `hreal` is load-bearing in
`unbOperatorB_isSelfAdjoint`. Symbol `f t = I * t` (measurable, NOT real), PVM = `dirac 1`
on any nontrivial `H`. The calculus is `I • id` on the whole space; its adjoint is
`-I • id`, so `D(T) = D(T*)` (domain clause HOLDS) but the value clause FAILS.
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory PhysProof PhysProof.BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The non-real symbol `t ↦ i t`. -/
noncomputable def fI : ℝ → ℂ := fun t => Complex.I * (t : ℂ)

theorem fI_measurable : Measurable fI :=
  measurable_const.mul Complex.continuous_ofReal.measurable

/-- It is not real: the `hreal` hypothesis of `unbOperatorB_isSelfAdjoint` fails at `t = 1`. -/
theorem fI_not_real : ¬ ∀ t, (starRingEnd ℂ) (fI t) = fI t := by
  intro h
  have h1 := h 1
  simp [fI] at h1
  -- h1 : -I = I  (after simp) or similar
  have : (Complex.I : ℂ) = 0 := by
    have h2 : (-Complex.I : ℂ) = Complex.I := by simpa using h1
    linear_combination (-1/2 : ℂ) * h2
  exact Complex.I_ne_zero this

/-- Every state is in the domain at the Dirac PVM (point-mass measure). -/
theorem mem_unbDomainB_dirac_fI (a : ℝ) (v : H) : v ∈ unbDomainB (dirac a) fI := by
  rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
  exact (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top

/-- The calculus of `fI` at `dirac 1` acts as `I • id` in matrix elements. -/
theorem inner_unbOpB_dirac_fI (v w : H) :
    @inner ℂ H _ w (unbOpB (dirac 1) fI fI_measurable v) = Complex.I * @inner ℂ H _ w v := by
  rw [inner_unbOpB _ _ _ (mem_unbDomainB_dirac_fI 1 v) (mem_unbDomainB_dirac_fI 1 w),
    offDiagIntegralB_dirac]
  simp [fI]

/-- **`hreal` is load-bearing**: with a non-real symbol the Borel calculus is NOT
self-adjoint (on any nontrivial `H`). -/
theorem unbOperatorB_dirac_fI_not_selfAdjoint [Nontrivial H] :
    ¬ (unbOperatorB (dirac (H := H) 1) fI fI_measurable).IsSelfAdjoint := by
  intro hsa
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  set T := unbOperatorB (dirac (H := H) 1) fI fI_measurable with hT
  have hxdom : x ∈ T.domain := mem_unbDomainB_dirac_fI 1 x
  have hmem : x ∈ T.adjointDomain := by
    have h := hsa.1
    rw [← SetLike.mem_coe, ← h]
    exact hxdom
  have hval := hsa.2 ⟨x, hxdom⟩ hmem
  have hspec := (⟨x, hmem⟩ : T.adjointDomain).property.choose_spec ⟨x, hxdom⟩
  rw [hval] at hspec
  -- hspec : ⟪x, T x⟫ = ⟪T x, x⟫
  have hTx : T.toFun ⟨x, hxdom⟩ = unbOpB (dirac 1) fI fI_measurable x := rfl
  rw [hTx] at hspec
  have h1 : @inner ℂ H _ x (unbOpB (dirac 1) fI fI_measurable x)
      = Complex.I * @inner ℂ H _ x x := inner_unbOpB_dirac_fI x x
  have h2 : @inner ℂ H _ (unbOpB (dirac 1) fI fI_measurable x) x
      = -Complex.I * @inner ℂ H _ x x := by
    rw [← inner_conj_symm, h1, map_mul, Complex.conj_I, inner_conj_symm]
  rw [h1, h2] at hspec
  have h0 : @inner ℂ H _ x x = 0 := by
    have : (2 * Complex.I) * @inner ℂ H _ x x = 0 := by linear_combination hspec
    rcases mul_eq_zero.mp this with h | h
    · exfalso
      have : (Complex.I : ℂ) = 0 := by linear_combination h / 2
      exact Complex.I_ne_zero this
    · exact h
  exact hx0 (inner_self_eq_zero.mp h0)

/-- Sharper: the DOMAIN clause of self-adjointness does hold for this symbol (`D(T*) = H`),
so the failure above is precisely the value clause `T* = -T ≠ T`. -/
theorem adjointDomain_dirac_fI_eq_top :
    ((unbOperatorB (dirac (H := H) 1) fI fI_measurable).adjointDomain : Set H) = Set.univ := by
  ext y
  refine ⟨fun _ => trivial, fun _ => ?_⟩
  refine ⟨(-Complex.I) • y, fun v => ?_⟩
  show @inner ℂ H _ y (unbOpB (dirac 1) fI fI_measurable (v : H)) = _
  rw [inner_unbOpB_dirac_fI, inner_smul_left, map_neg, Complex.conj_I]
  ring

#print axioms fI_not_real
#print axioms unbOperatorB_dirac_fI_not_selfAdjoint
#print axioms adjointDomain_dirac_fI_eq_top
