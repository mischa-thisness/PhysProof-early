/- M2 for the three norm_le_of_mem_resolventSet mutants. -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory
namespace PhysProof
open UnboundedOperator

/-- m01 (swapped inequality) is a TRUE mutation: `C := 0` witnesses it. Bad mutant. -/
theorem R01_swap_is_TRUE {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (T : UnboundedOperator H) (z : ℂ) (_hz : z ∈ T.resolventSet) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, C * ‖T.shiftByScalar z x‖ ≤ ‖(x : H)‖ :=
  ⟨0, le_rfl, fun x => by simp⟩

theorem idOp_mem (x : ℂ) : x ∈ (idOp (H := ℂ)).domain := Submodule.mem_top

theorem idOp_shift (z x : ℂ) (hx : x ∈ (idOp (H := ℂ)).domain) :
    (idOp (H := ℂ)).shiftByScalar z ⟨x, hx⟩ = (1 - z) * x := by
  show x - z • x = (1 - z) * x
  rw [smul_eq_mul]
  ring

/-- m01b (resolvent hypothesis dropped) is FALSE: `idOp` at the eigenvalue `z = 1`. -/
theorem R01b_no_hz_FALSE :
    ¬ (∀ (T : UnboundedOperator ℂ) (z : ℂ), ∃ C : ℝ, 0 ≤ C ∧
        ∀ x : T.domain, ‖(x : ℂ)‖ ≤ C * ‖T.shiftByScalar z x‖) := by
  intro h
  obtain ⟨C, -, hC⟩ := h idOp 1
  have h1 := hC ⟨1, idOp_mem 1⟩
  rw [idOp_shift] at h1
  norm_num at h1

/-- `z ≠ 1` is in the resolvent set of `idOp`, with inverse `(1 − z)⁻¹`. -/
theorem mem_resolventSet_idOp (z : ℂ) (hz : z ≠ 1) : z ∈ (idOp (H := ℂ)).resolventSet := by
  have h1z : (1 - z) ≠ 0 := sub_ne_zero.mpr (Ne.symm hz)
  refine ⟨⟨fun x y hxy => ?_, fun y => ?_⟩, (1 - z)⁻¹ • (1 : ℂ →L[ℂ] ℂ), fun y => ?_⟩
  · obtain ⟨x, hx⟩ := x
    obtain ⟨y, hy⟩ := y
    rw [idOp_shift, idOp_shift] at hxy
    exact Subtype.ext (mul_left_cancel₀ h1z hxy)
  · refine ⟨⟨(1 - z)⁻¹ * y, idOp_mem _⟩, ?_⟩
    rw [idOp_shift]
    field_simp
  · refine ⟨⟨(1 - z)⁻¹ * y, idOp_mem _⟩, ?_, ?_⟩
    · rw [idOp_shift]
      field_simp
    · simp

/-- m01c (`C := 1`) is FALSE: `idOp` at `z = 1/2`, where `‖(T − z)x‖ = ‖x‖/2`. -/
theorem R01c_C_one_FALSE :
    ¬ (∀ (T : UnboundedOperator ℂ) (z : ℂ), z ∈ T.resolventSet → ∃ C : ℝ, 0 ≤ C ∧
        ∀ x : T.domain, ‖(x : ℂ)‖ ≤ ‖T.shiftByScalar z x‖) := by
  intro h
  obtain ⟨C, -, hC⟩ := h idOp (1/2) (mem_resolventSet_idOp _ (by norm_num))
  have h1 := hC ⟨1, idOp_mem 1⟩
  rw [idOp_shift] at h1
  have h2 : ‖((1 : ℂ) - 1/2) * 1‖ = 1/2 := by
    rw [show ((1 : ℂ) - 1/2) * 1 = ((1/2 : ℝ) : ℂ) by push_cast; ring, Complex.norm_real]
    norm_num
  rw [h2] at h1
  norm_num at h1

end PhysProof

#print axioms PhysProof.R01_swap_is_TRUE
#print axioms PhysProof.R01b_no_hz_FALSE
#print axioms PhysProof.R01c_C_one_FALSE
