import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM

/-- m12's mutated statement (`μ_{x+y} ≤ μ_x + μ_y`, coefficient 1) is FALSE:
on `H = ℂ`, `E = dirac 0`, `x = y = 1` it reads `4 ≤ 2` on `univ`. -/
theorem m12_mutant_false :
    ¬ (∀ (E : BorelPVM ℂ) (x y : ℂ),
        scalarPVMMeasureB E (x + y)
          ≤ (1 : ENNReal) • (scalarPVMMeasureB E x + scalarPVMMeasureB E y)) := by
  intro h
  have h1 := Measure.le_iff'.mp (h (dirac 0) 1 1) Set.univ
  simp only [scalarPVMMeasureB_dirac, Measure.smul_apply, Measure.add_apply,
    Measure.dirac_apply_of_mem (Set.mem_univ (0 : ℝ)), smul_eq_mul, mul_one, one_mul,
    norm_one] at h1
  have h2 : ‖(1 + 1 : ℂ)‖ = 2 := by norm_num
  rw [h2] at h1
  norm_num at h1

#print axioms m12_mutant_false
