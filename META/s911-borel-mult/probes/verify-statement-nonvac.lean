import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
open PhysProof PhysProof.BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- N1: inhabitation with the in-tree Borel Dirac (not a toBorelPVM image by construction).
example : Nonempty (BorelPVM ℂ) := ⟨BorelPVM.dirac 0⟩

-- N2: the calculus at Dirac is evaluation: T_f = f(a) • 1, for EVERY bounded measurable f
-- (non-simple symbols included). Uses only pre-existing API + uniqueness.
theorem vs_offDiagOpB_dirac (a : ℝ) (f : ℝ → ℂ) {C : ℝ} (hm : Measurable f)
    (hb : ∀ t, ‖f t‖ ≤ C) :
    offDiagOpB (BorelPVM.dirac (H := H) a) f hm hb = f a • (1 : H →L[ℂ] H) := by
  symm
  refine eq_offDiagOpB_of_inner _ f hm hb _ (fun x y => ?_)
  rw [offDiagIntegralB_dirac]
  simp [inner_smul_right]

-- N3: the law at Dirac with NON-SIMPLE symbols f(t)=exp(i t), g(t)=exp(-i t)... reduces
-- to scalar multiplication g(a) f(a); here we instantiate the law and check it matches
-- the independent evaluation, i.e. the law's RHS is not a degenerate operator.
example (a : ℝ) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB (BorelPVM.dirac (H := H) a) f hmf hbf).comp
        (offDiagOpB (BorelPVM.dirac (H := H) a) g hmg hbg)
      = (g a * f a) • (1 : H →L[ℂ] H) := by
  rw [offDiagOpB_mul _ f g hmf hbf hmg hbg hmp hbp, vs_offDiagOpB_dirac]

-- N4: and independently (WITHOUT the law), the composition of the evaluations is the same:
example (a : ℝ) (f g : ℝ → ℂ) {Cf Cg : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg) :
    (offDiagOpB (BorelPVM.dirac (H := H) a) f hmf hbf).comp
        (offDiagOpB (BorelPVM.dirac (H := H) a) g hmg hbg)
      = (g a * f a) • (1 : H →L[ℂ] H) := by
  rw [vs_offDiagOpB_dirac, vs_offDiagOpB_dirac]
  ext x; simp [smul_smul, mul_comm]

-- N5: the law applies to the PVM that spectral_theoremB constructs (the unbounded lift,
-- a pushforward of the RMK construction), and to any E with RepresentsBW.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H]
    (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    ∀ E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E →
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp :=
  fun E _ => offDiagOpB_mul E f g hmf hbf hmg hbg hmp hbp

example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H]
    (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    let E := BoundedTransformLift.spectralBorelPVMUnbounded T hsa
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp :=
  offDiagOpB_mul _ f g hmf hbf hmg hbg hmp hbp

#print axioms vs_offDiagOpB_dirac
