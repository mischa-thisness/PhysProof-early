import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
/-! M4 falsity controls at the Dirac PVM on any nontrivial H. -/
namespace PhysProof
namespace BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem id_ne_zero_op [Nontrivial H] :
    (OrthogonalProjection.id : OrthogonalProjection H) ≠ OrthogonalProjection.zero := by
  intro h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have := congrArg (fun P : OrthogonalProjection H => P.toClm x) h
  simp [OrthogonalProjection.id, OrthogonalProjection.zero] at this
  exact hx0 this

theorem dirac_proj_of_notMem (a : ℝ) (S : Set ℝ) (hS : MeasurableSet S) (h : a ∉ S) :
    (dirac (H := H) a).proj S hS = OrthogonalProjection.zero := by
  simp [dirac, h]

theorem dirac_proj_of_mem (a : ℝ) (S : Set ℝ) (hS : MeasurableSet S) (h : a ∈ S) :
    (dirac (H := H) a).proj S hS = OrthogonalProjection.id := by
  simp [dirac, h]

/-- the atom is in the spectrum of ∫λ d(dirac a) (via the landed iff) -/
theorem dirac_atom_mem_spectrum [Nontrivial H] (a : ℝ) :
    ((a : ℝ) : ℂ) ∈ (unbOperatorB (dirac (H := H) a) idℂ idℂ_measurable).spectrum := by
  rw [mem_spectrum_unbOperatorB_idℂ_iff]
  intro ε hε
  rw [dirac_proj_of_mem a _ _ (by constructor <;> linarith)]
  exact id_ne_zero_op

/-- M4a refuted: a zero RIGHT half-band does not put l in the resolvent set -/
theorem m4a_refuted [Nontrivial H] :
    ¬ ∀ (E : BorelPVM H) (l ε : ℝ), 0 < ε →
      E.proj (Set.Ioo l (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero →
      ((l : ℝ) : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  intro hm
  have h := hm (dirac 0) 0 1 one_pos (dirac_proj_of_notMem 0 _ _ (by simp))
  exact dirac_atom_mem_spectrum (H := H) 0 h

/-- M4b refuted: a zero displaced band does not put l in the resolvent set -/
theorem m4b_refuted [Nontrivial H] :
    ¬ ∀ (E : BorelPVM H) (l ε : ℝ), 0 < ε →
      E.proj (Set.Ioo (l + ε) (l + 2 * ε)) measurableSet_Ioo = OrthogonalProjection.zero →
      ((l : ℝ) : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  intro hm
  have h := hm (dirac 0) 0 1 one_pos (dirac_proj_of_notMem 0 _ _ (by simp))
  exact dirac_atom_mem_spectrum (H := H) 0 h

/-- M4c refuted: the band's endpoint l+ε is not forced into the resolvent set -/
theorem m4c_refuted [Nontrivial H] :
    ¬ ∀ (E : BorelPVM H) (l ε : ℝ), 0 < ε →
      E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero →
      ((l + ε : ℝ) : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  intro hm
  have h := hm (dirac 1) 0 1 one_pos (dirac_proj_of_notMem 1 _ _ (by simp))
  have h' := dirac_atom_mem_spectrum (H := H) 1
  exact h' (by simpa using h)

#print axioms m4a_refuted
#print axioms m4b_refuted
#print axioms m4c_refuted
end BorelPVM
end PhysProof
