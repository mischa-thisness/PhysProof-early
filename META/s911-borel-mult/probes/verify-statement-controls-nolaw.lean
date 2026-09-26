import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
open PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- C1 (file :1916) WITHOUT offDiagOpB_mul: T_i ∘ T_i = -1 from offDiagOpB_const alone.
example (E : BorelPVM ℂ) :
    (offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp)).comp
      (offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp)) = -1 := by
  rw [offDiagOpB_const]
  ext; simp [Complex.I_mul_I]

-- C5 (file :1973) WITHOUT offDiagOpB_mul: E(S)E(Sᶜ) = 0 from offDiagOpB_indicator + proj_inter.
example (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) :
    (offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
        (indicatorB_one_measurable hS) (indicatorB_one_bdd S)).comp
      (offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t)
        (indicatorB_one_measurable hS.compl) (indicatorB_one_bdd Sᶜ)) = 0 := by
  rw [offDiagOpB_indicator, offDiagOpB_indicator]
  ext v
  exact proj_mul_complB E hS v

-- Non-vacuity example (file :2014) WITHOUT offDiagOpB_mul: T_1 ∘ T_{1_S} = T_{1_S · 1}.
example (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) :
    (offDiagOpB E (fun _ => (1 : ℂ)) measurable_const
        (fun _ => by simp : ∀ _ : ℝ, ‖(1 : ℂ)‖ ≤ 1)).comp
        (offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
          (indicatorB_one_measurable hS) (indicatorB_one_bdd S))
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * 1)
          ((indicatorB_one_measurable hS).mul measurable_const)
          (C := 1) (fun t => by simpa using indicatorB_one_bdd S t) := by
  rw [offDiagOpB_one, offDiagOpB_congr E
      (funext fun t => mul_one (S.indicator (fun _ => (1 : ℂ)) t)) _ _
      (indicatorB_one_measurable hS) (indicatorB_one_bdd S)]
  ext v; simp
