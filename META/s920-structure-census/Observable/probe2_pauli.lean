import PhysProof.Physics.Quantum.HilbertSpaceQM
set_option autoImplicit false

/-! s920 structure census — `Observable`, concrete spin-1/2 probe on ℂ² = EuclideanSpace ℂ (Fin 2).
(E) Pauli X, Y, Z are Observables (via Mathlib's star-algebra equivalence `toEuclideanCLM`).
(F) σ_z is NOT a scalar observable: its expectation value is state-dependent (+1 at e₀, −1 at e₁).
(G) `isCompatible` is non-trivial on inhabitants: ¬ isCompatible σ_x σ_z.
(H) the library's `uncertainty_principle` has content on inhabitants: for σ_x, σ_y at e₀ its
    right-hand side is exactly 1 (> 0), so it yields ΔX·ΔY ≥ 1. -/

namespace PhysProof.ObservableCensus2
open PhysProof

abbrev Q := EuclideanSpace ℂ (Fin 2)

noncomputable abbrev toE : Matrix (Fin 2) (Fin 2) ℂ ≃⋆ₐ[ℂ] (Q →L[ℂ] Q) :=
  Matrix.toEuclideanCLM

def σx : Matrix (Fin 2) (Fin 2) ℂ := !![0, 1; 1, 0]
def σy : Matrix (Fin 2) (Fin 2) ℂ := !![0, -Complex.I; Complex.I, 0]
def σz : Matrix (Fin 2) (Fin 2) ℂ := !![1, 0; 0, -1]

theorem σx_sa : IsSelfAdjoint σx := by
  show star σx = σx
  ext i j; fin_cases i <;> fin_cases j <;> simp [σx, Matrix.star_apply]

theorem σy_sa : IsSelfAdjoint σy := by
  show star σy = σy
  ext i j; fin_cases i <;> fin_cases j <;> simp [σy, Matrix.star_apply, Complex.star_def]

theorem σz_sa : IsSelfAdjoint σz := by
  show star σz = σz
  ext i j; fin_cases i <;> fin_cases j <;> simp [σz, Matrix.star_apply]

noncomputable def obsX : Observable Q := ⟨toE σx, σx_sa.map toE⟩
noncomputable def obsY : Observable Q := ⟨toE σy, σy_sa.map toE⟩
noncomputable def obsZ : Observable Q := ⟨toE σz, σz_sa.map toE⟩

/-- matrix elements in the standard basis -/
theorem inner_single_toE (M : Matrix (Fin 2) (Fin 2) ℂ) (i j : Fin 2) :
    inner (𝕜 := ℂ) (EuclideanSpace.single i (1 : ℂ)) (toE M (EuclideanSpace.single j 1)) =
      M i j := by
  rw [EuclideanSpace.inner_single_left]
  simp [toE, Matrix.mulVec_single_one]

noncomputable def e (i : Fin 2) : QuantumState Q :=
  ⟨EuclideanSpace.single i 1, by simp⟩

theorem e_val (i : Fin 2) : (e i).1 = EuclideanSpace.single i 1 := rfl

theorem obsZ_exp0 : expectationValue obsZ (e 0) = 1 := by
  unfold expectationValue
  rw [e_val]
  show (inner (𝕜 := ℂ) (EuclideanSpace.single 0 (1 : ℂ)) (toE σz (EuclideanSpace.single 0 1))).re = 1
  rw [inner_single_toE]; simp [σz]

theorem obsZ_exp1 : expectationValue obsZ (e 1) = -1 := by
  unfold expectationValue
  rw [e_val]
  show (inner (𝕜 := ℂ) (EuclideanSpace.single 1 (1 : ℂ)) (toE σz (EuclideanSpace.single 1 1))).re = -1
  rw [inner_single_toE]; simp [σz]

/-- (F) σ_z is not any real multiple of the identity. -/
theorem obsZ_not_scalar (r : ℝ) : obsZ.op ≠ (r : ℂ) • (1 : Q →L[ℂ] Q) := by
  intro h
  have h0 := obsZ_exp0
  have h1 := obsZ_exp1
  unfold expectationValue at h0 h1
  rw [h] at h0 h1
  simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.one_apply,
    inner_smul_right] at h0 h1
  rw [inner_self_eq_norm_sq_to_K, (e 0).2] at h0
  rw [inner_self_eq_norm_sq_to_K, (e 1).2] at h1
  simp at h0 h1
  linarith

/-- (G) σ_x and σ_z do not commute: `isCompatible` separates inhabitants. -/
theorem not_compatible_XZ : ¬ isCompatible obsX obsZ := by
  intro h
  unfold isCompatible commutator at h
  simp only [obsX, obsZ] at h
  rw [← map_mul, ← map_mul, ← map_sub] at h
  have h' : σx * σz - σz * σx = 0 := by
    have := congrArg (toE.symm) h
    simpa using this
  have := congrFun (congrFun h' 0) 1
  simp [σx, σz, Matrix.mul_apply, Fin.sum_univ_two] at this
  norm_num at this

theorem comm_XY : commutator obsX.op obsY.op = toE ((2 * Complex.I) • σz) := by
  simp only [commutator, obsX, obsY]
  rw [← map_mul, ← map_mul, ← map_sub]
  congr 1
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [σx, σy, σz, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

/-- (H) The library's uncertainty principle is non-degenerate on inhabitants: its RHS at
(σ_x, σ_y, e₀) is exactly 1. -/
theorem uncertainty_rhs_XY :
    (1 / 2 : ℝ) * ‖(inner (𝕜 := ℂ) (e 0).1 (commutator obsX.op obsY.op (e 0).1) : ℂ)‖ = 1 := by
  rw [comm_XY, e_val, inner_single_toE]
  simp [σz]

theorem uncertainty_XY_nondegenerate : stdDev obsX (e 0) * stdDev obsY (e 0) ≥ 1 := by
  have h := uncertainty_principle obsX obsY (e 0)
  rw [uncertainty_rhs_XY] at h
  exact h

end PhysProof.ObservableCensus2

open PhysProof.ObservableCensus2
#print axioms σx_sa
#print axioms σy_sa
#print axioms σz_sa
#print axioms inner_single_toE
#print axioms obsZ_exp0
#print axioms obsZ_exp1
#print axioms obsZ_not_scalar
#print axioms not_compatible_XZ
#print axioms comm_XY
#print axioms uncertainty_rhs_XY
#print axioms uncertainty_XY_nondegenerate
