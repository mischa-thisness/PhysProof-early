/- M2 falsity controls for the diagonal identifications, for EVERY Hilbert basis b:
   m08 (lam → −lam on the right) and m09 (conj ∘ f on the left). -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.DiagonalEigenstatesOnHilbertBasis

open MeasureTheory
namespace PhysProof
open UnboundedOperator ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {ι : Type*} [Nonempty ι]

theorem basis_ne_zero (b : HilbertBasis ι ℂ H) (i : ι) : b i ≠ 0 := by
  intro h
  have := b.orthonormal.1 i
  rw [h, norm_zero] at this
  exact zero_ne_one this

/-- m09 is FALSE for every `b`, `lam`: at `f ≡ i` the left side is `−i`, the right side `i`. -/
theorem R09_conj_FALSE (b : HilbertBasis ι ℂ H) (lam : ι → ℝ) :
    ¬ (diagOnBasis b (fun i => (starRingEnd ℂ) ((fun _ : ℝ => Complex.I) (lam i))) (1 : ℝ)
          (fun _ => by simp)
        = BorelPVM.offDiagOpB (diagPVM b lam).toBorelPVM (fun _ : ℝ => Complex.I)
            continuous_const.measurable (C := (1 : ℝ)) (fun _ => by simp)) := by
  intro h
  obtain ⟨i⟩ := ‹Nonempty ι›
  have h1 := congrArg (fun L : H →L[ℂ] H => L (b i)) h
  simp only at h1
  rw [diagOnBasis_apply_basis, BorelPVM.offDiagOpB_const] at h1
  simp only [Complex.conj_I, ContinuousLinearMap.smul_apply, ContinuousLinearMap.one_apply] at h1
  -- h1 : -I • b i = I • b i
  have h2 : ((2 : ℂ) * Complex.I) • b i = 0 := by
    have := sub_eq_zero.mpr h1.symm
    rw [← sub_smul] at this
    convert this using 2
    ring
  rcases smul_eq_zero.mp h2 with h3 | h3
  · exact Complex.I_ne_zero ((mul_eq_zero.mp h3).resolve_left two_ne_zero)
  · exact basis_ne_zero b i h3

theorem nontrivial_of_basis (b : HilbertBasis ι ℂ H) : Nontrivial H :=
  ⟨⟨b (Classical.arbitrary ι), 0, basis_ne_zero b _⟩⟩

/-- m08 is FALSE for every `b` at `lam ≡ 1`: the two Borel calculi are of `δ`-type PVMs at
`+1` and `−1`, which differ on `{1}`; the landed identification plus injectivity of
`E ↦ ∫ λ dE` (`spectral_correspondenceB`) would force them equal. -/
theorem R08_neg_lam_FALSE (b : HilbertBasis ι ℂ H) :
    ¬ (diagGapOperator b (fun _ => (1 : ℝ)) (1 : ℝ) (fun _ => by simp)
        = BorelPVM.unbOperatorB (diagPVM b (fun i => -(fun _ : ι => (1 : ℝ)) i)).toBorelPVM
            idℂ idℂ_measurable) := by
  intro h
  haveI : Nontrivial H := nontrivial_of_basis b
  obtain ⟨i⟩ := ‹Nonempty ι›
  have hland := diagGapOperator_eq_unbOperatorB b (fun _ => (1 : ℝ)) (1 : ℝ) (fun _ => by simp)
  rw [hland] at h
  have hinj := (BorelPVM.spectral_correspondenceB (H := H)).1
  have hE : (diagPVM b (fun _ => (1 : ℝ))).toBorelPVM
      = (diagPVM b (fun i => -(fun _ : ι => (1 : ℝ)) i)).toBorelPVM :=
    hinj (Subtype.ext h)
  have hproj := congrArg (fun E : BorelPVM H => (E.proj {1} (measurableSet_singleton 1)).toClm (b i)) hE
  simp only [ProjectionValuedMeasure.toBorelPVM_proj] at hproj
  change (diagProj b (fun _ => (1 : ℝ)) {1}).toClm (b i)
      = (diagProj b (fun i => -(fun _ : ι => (1 : ℝ)) i) {1}).toClm (b i) at hproj
  change diagOnBasis b (indSymbol (fun _ => (1 : ℝ)) {1}) 1 _ (b i)
      = diagOnBasis b (indSymbol (fun i => -(fun _ : ι => (1 : ℝ)) i) {1}) 1 _ (b i) at hproj
  rw [diagOnBasis_apply_basis, diagOnBasis_apply_basis,
    indSymbol_apply_mem (Set.mem_singleton _),
    indSymbol_apply_notMem (lam := fun i => -(fun _ : ι => (1 : ℝ)) i) (S := {1}) (i := i)
      (by norm_num)] at hproj
  simp only [one_smul, zero_smul] at hproj
  exact basis_ne_zero b i hproj

end PhysProof

#print axioms PhysProof.R09_conj_FALSE
#print axioms PhysProof.R08_neg_lam_FALSE
