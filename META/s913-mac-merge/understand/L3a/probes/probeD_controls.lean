import PhysProof
-- L3a probe D: NEGATIVE CONTROLS. Every command below marked EXPECT-ERROR must error; if this file compiles clean the instruments are blind.

-- D1 (EXPECT-ERROR: already declared): a name OURS declares, re-declared -> clash detection works at root.
theorem PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet : True := trivial

-- D2 (EXPECT-ERROR): assert_pure_kernel on a sorry.
theorem l3a_ctrl_sorry : (1 : Nat) = 2 := sorry
assert_pure_kernel l3a_ctrl_sorry

-- D3 (EXPECT-ERROR): assert_axiom_retired on a name that IS an axiom here.
axiom PhysProof.l3a_ctrl_axiom : (1 : Nat) = 1
assert_axiom_retired "PhysProof.l3a_ctrl_axiom"

-- D4 (EXPECT-PASS): assert_axiom_retired on the two names retired by proof (theorems of the same name).
assert_axiom_retired "PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum"
assert_axiom_retired "PhysProof.stones_theorem_bijection_nontrivial_axiom"

-- D5 (EXPECT-PASS but VACUOUS): THEIRS' assert_not_axiom whose "axiom" argument is a THEOREM on both lines.
assert_not_axiom PhysProof.stones_theorem_unconditional uses
  PhysProof.stones_theorem_bijection_nontrivial_axiom
-- D5b: same shape on a pair where the "axiom" is a theorem the subject provably USES: still passes => the form cannot see theorems.
theorem l3a_ctrl_uses : ∀ {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : PhysProof.UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : PhysProof.SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (_h : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum),
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = PhysProof.OrthogonalProjection.zero :=
  fun T hsa E a b hab h => PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E a b hab h
assert_not_axiom l3a_ctrl_uses uses PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum

-- D6: duplicate import tolerance is tested separately (probeF).
#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms PhysProof.bit_implies_it_unconditional
#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
#print axioms PhysProof.stones_theorem_unconditional
