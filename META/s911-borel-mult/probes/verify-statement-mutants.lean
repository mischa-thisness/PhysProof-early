import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
open PhysProof PhysProof.BorelPVM
-- Mutation experiment: replace the law by a CONJUGATED mutant axiom and re-run the
-- file's complex-symbol control proof verbatim. It must FAIL if the control is load-bearing.
axiom mutConj {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => (starRingEnd ℂ) (g t) * f t))
    (hbp : ∀ t, ‖(starRingEnd ℂ) (g t) * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => (starRingEnd ℂ) (g t) * f t) hmp hbp

-- M1: the file's control `T_i ∘ T_i = -1` with offDiagOpB_mul replaced by mutConj.
example (E : BorelPVM ℂ) :
    (offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp)).comp
      (offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp)) = -1 := by
  rw [mutConj E _ _ _ _ _ _ measurable_const (Cp := 1) (fun _ => by simp),
    offDiagOpB_congr E (funext fun _ => Complex.I_mul_I) measurable_const
      (fun _ => by simp) measurable_const (C₂ := 1) (fun _ => by simp),
    offDiagOpB_const, neg_one_smul]

-- M2: the mutant axiom is INCONSISTENT with the file (it proves False at a concrete E),
-- showing the file's T_i∘T_i = -1 + law discriminate the conjugation slip.
example (E : BorelPVM ℂ) : False := by
  have h := mutConj E (fun _ : ℝ => Complex.I) (fun _ : ℝ => Complex.I)
    measurable_const (Cf := 1) (fun _ => by simp) measurable_const (Cg := 1) (fun _ => by simp)
    measurable_const (Cp := 1) (fun _ => by simp)
  rw [offDiagOpB_mul E _ _ _ _ _ _ measurable_const (Cp := 1) (fun _ => by simp),
    offDiagOpB_const, offDiagOpB_const] at h
  have h1 := congrArg (fun T : ℂ →L[ℂ] ℂ => T 1) h
  simp [Complex.conj_I, Complex.I_mul_I] at h1
  norm_num at h1
