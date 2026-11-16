import PhysProof.Physics.QFT.FreeField.FockPoincareStrongContinuity
import PhysProof.Physics.QFT.Axioms.CPTTheorem

/-!
# Concrete CPT witness for the constructed massive scalar field

The actual mass-shell/Fock conjugation supplies all four fields of CPTOperator.
Its vacuum, original finite-particle domain, real-test field and explicit
Poincaré properties are inherited from the preceding constructions. Strong
continuity belongs to that same explicit representation. Standard-only guards
check the complete witness and consequences despite importing the CPT vocabulary.

This is a concrete free-field witness, not generic Wightman reconstruction or
Jost reflection. This module does not itself identify ScalarField's private
Poincaré representation; that is proved downstream. `WightmanTie.freeWightman_rep_eq`
(`HKClustering/WightmanFreeRealization.lean`) shows
`(freeWightman m hm).poincareRep g = FockAntiunitary.poincare m hm g` for every `g`,
where `freeWightman m hm = freeScalarField m hm` by `rfl` (`WightmanTie.freeWightman_eq`).
`FreeScalarCPTWightman.poincareRep_eq` (`FreeField/FreeScalarCPTWightman.lean`) restates
it for `freeScalarField` and uses it to discharge `cpt_theorem`'s three hypotheses for
that one theory with this operator.
-/

noncomputable section

namespace PhysProof.FreeScalarCPT

open BoseFockSpace

/-- The actual completed Fock antiunitary, packaged in the existing CPT type. -/
def operator (m : ℝ) (hm : 0 < m) : CPTOperator (ScalarFockSpace m hm) where
  toFun := (FockAntiunitary.massShell m hm).toFun
  antilinear := (FockAntiunitary.massShell m hm).antilinear
  antiunitary := (FockAntiunitary.massShell m hm).antiunitary
  involution := (FockAntiunitary.massShell m hm).involution

#check @operator

theorem vacuum_fixed (m : ℝ) (hm : 0 < m) :
    (operator m hm).toFun (vacuum (OneParticleSpace m hm)) = vacuum (OneParticleSpace m hm) :=
  FockAntiunitary.massShell_vacuum m hm

/-- Both directions use the actual original finite-particle domain. -/
theorem domain_iff (m : ℝ) (hm : 0 < m) (x : ScalarFockSpace m hm) :
    (operator m hm).toFun x ∈ scalarFPDomain m hm ↔ x ∈ scalarFPDomain m hm :=
  FockAntiunitary.massShell_mem_scalarFPDomain_iff m hm x

/-- Real Schwartz smearing is reflected on the earned unbounded-field domain. -/
theorem field_reflection (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    {x : ScalarFockSpace m hm} (hx : x ∈ scalarFPDomain m hm) :
    (operator m hm).toFun (segalFieldFn m hm f x) =
      segalFieldFn m hm (PauliJordan.reflect f) ((operator m hm).toFun x) :=
  FockAntiunitary.massShell_segalFieldFn m hm f hx

/-- All completed Fock vectors satisfy the actual Poincaré reversal law. -/
theorem poincare_reversal (m : ℝ) (hm : 0 < m) (g : PoincareCover)
    (x : ScalarFockSpace m hm) :
    (operator m hm).toFun (FockAntiunitary.poincare m hm g x) =
      FockAntiunitary.poincare m hm (-g.1, g.2) ((operator m hm).toFun x) :=
  FockAntiunitary.massShell_poincare m hm g x

/-- This is the same explicit strongly continuous family as in the reversal law. -/
theorem strong_continuity (m : ℝ) (hm : 0 < m) (x : ScalarFockSpace m hm) :
    Continuous (fun g : PoincareCover => FockAntiunitary.poincare m hm g x) :=
  FockAntiunitary.continuous_poincare m hm x

/-- A constructed witness with operational properties, without any reconstruction,
symmetry, domain-preservation or continuity premise. -/
theorem exists_operational_witness (m : ℝ) (hm : 0 < m) :
    ∃ Θ : CPTOperator (ScalarFockSpace m hm),
      Θ = operator m hm ∧
      Θ.toFun (vacuum (OneParticleSpace m hm)) = vacuum (OneParticleSpace m hm) ∧
      (∀ x, Θ.toFun x ∈ scalarFPDomain m hm ↔ x ∈ scalarFPDomain m hm) ∧
      (∀ f : SchwartzSpace4, ∀ x ∈ scalarFPDomain m hm,
        Θ.toFun (segalFieldFn m hm f x) =
          segalFieldFn m hm (PauliJordan.reflect f) (Θ.toFun x)) ∧
      (∀ g : PoincareCover, ∀ x, Θ.toFun (FockAntiunitary.poincare m hm g x) =
        FockAntiunitary.poincare m hm (-g.1, g.2) (Θ.toFun x)) ∧
      (∀ x, Continuous (fun g : PoincareCover => FockAntiunitary.poincare m hm g x)) :=
  ⟨operator m hm, rfl, vacuum_fixed m hm, domain_iff m hm,
    fun f _ hx => field_reflection m hm f hx, poincare_reversal m hm, strong_continuity m hm⟩

/-- The actual witness is not the identity: it negates the nonzero imaginary vacuum. -/
theorem imaginary_vacuum_control (m : ℝ) (hm : 0 < m) :
    Complex.I • vacuum (OneParticleSpace m hm) ≠ 0 ∧
      (operator m hm).toFun (Complex.I • vacuum (OneParticleSpace m hm)) =
        -(Complex.I • vacuum (OneParticleSpace m hm)) ∧
      (operator m hm).toFun (Complex.I • vacuum (OneParticleSpace m hm)) ≠
        Complex.I • vacuum (OneParticleSpace m hm) :=
  FockAntiunitary.massShell_imaginary_vacuum_control m hm

/-- A nonzero compact-bump Fock vector has a continuous orbit moved by the
explicit boost, and this actual CPT operator commutes with that boost on it. -/
theorem moved_boost_control :
    ∃ h : SchwartzMap PauliJordan.Momentum ℂ,
      HasCompactSupport (h : PauliJordan.Momentum → ℂ) ∧ h 0 = 1 ∧
      let hm : (0 : ℝ) < 8 := by norm_num
      let u : OneParticleSpace 8 hm := (h.memLp 2 (massShellMeasure 8 hm)).toLp h
      let x := oneParticleEmbedding (OneParticleSpace 8 hm) u
      let A : SL2C := ⟨!![(2 : ℂ), 0; 0, 1 / 2], by norm_num [Matrix.det_fin_two]⟩
      u ≠ 0 ∧ x ≠ 0 ∧ ‖x‖ = ‖u‖ ∧ x ∈ scalarFPDomain 8 hm ∧
        Continuous (fun g : PoincareCover => FockAntiunitary.poincare 8 hm g x) ∧
        FockAntiunitary.poincare 8 hm (0, A) x ≠ x ∧
        (operator 8 hm).toFun (FockAntiunitary.poincare 8 hm (0, A) x) =
          FockAntiunitary.poincare 8 hm (0, A) ((operator 8 hm).toFun x) := by
  obtain ⟨h, hs, h0, hu, hx, hn, hd, hc, hmove⟩ :=
    FockAntiunitary.continuous_moved_vector_control
  refine ⟨h, hs, h0, hu, hx, hn, hd, hc, hmove, ?_⟩
  simpa only [neg_zero] using poincare_reversal 8 (by norm_num)
    (0, (⟨!![(2 : ℂ), 0; 0, 1 / 2], by norm_num [Matrix.det_fin_two]⟩ : SL2C))
    (oneParticleEmbedding (OneParticleSpace 8 (by norm_num))
      ((h.memLp 2 (massShellMeasure 8 (by norm_num))).toLp h))

example : ‖vacuum (OneParticleSpace 1 (by norm_num))‖ = 1 := vacuum_norm _

example (x : ScalarFockSpace 1 (by norm_num)) :
    (operator 1 (by norm_num)).toFun ((operator 1 (by norm_num)).toFun x) = x :=
  (operator 1 (by norm_num)).involution x

assert_pure_kernel operator
assert_pure_kernel vacuum_fixed
assert_pure_kernel domain_iff
assert_pure_kernel field_reflection
assert_pure_kernel poincare_reversal
assert_pure_kernel strong_continuity
assert_pure_kernel exists_operational_witness
assert_pure_kernel imaginary_vacuum_control
assert_pure_kernel moved_boost_control

#check @exists_operational_witness
#print axioms operator
#print axioms exists_operational_witness
#print axioms moved_boost_control

end PhysProof.FreeScalarCPT
