import PhysProof.Linter
/-
Route A probe 5 — the record energy is COMPUTED, not written down:
E_k = Re Tr(ρ_k H_k) with ρ_k = diag(p) the fragment marginal of the
Shannon-pinned broadcast and H_k = diag(0, ω_k) the occupation Hamiltonian
of mode k (vacuum-subtracted). Result: Re Tr(ρ_k H_k) = p₁·ω_k, so
Σ_k Re Tr(ρ_k H_k) = recordEnergy p₁ ω.
-/
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy

set_option autoImplicit false

namespace PhysProof
namespace QuantumDarwinism

open scoped BigOperators
open InformationTheory

noncomputable def recordEnergy {N : ℕ} (q : ℝ) (ω : Fin N → ℝ) : ℝ :=
  q * ∑ k, ω k

variable {n : ℕ}

/-- Real-diagonal operator (a Hamiltonian diagonal in the occupation basis). -/
noncomputable def diagRealOp (h : Fin n → ℝ) :
    EuclideanSpace ℂ (Fin n) →ₗ[ℂ] EuclideanSpace ℂ (Fin n) where
  toFun x := WithLp.toLp 2 fun i => (h i : ℂ) * x i
  map_add' x y := by ext i; simp [mul_add]
  map_smul' c x := by ext i; simp; ring

@[simp] lemma diagRealOp_apply (h : Fin n → ℝ) (x : EuclideanSpace ℂ (Fin n)) (i : Fin n) :
    diagRealOp h x i = (h i : ℂ) * x i := rfl

lemma toMatrix_diagRealOp (h : Fin n → ℝ) :
    LinearMap.toMatrix (EuclideanSpace.basisFun (Fin n) ℂ).toBasis
      (EuclideanSpace.basisFun (Fin n) ℂ).toBasis (diagRealOp h)
      = Matrix.diagonal fun i => ((h i : ℝ) : ℂ) := by
  ext i j
  simp only [LinearMap.toMatrix_apply, OrthonormalBasis.coe_toBasis,
    OrthonormalBasis.coe_toBasis_repr_apply, EuclideanSpace.basisFun_repr,
    diagRealOp_apply, EuclideanSpace.basisFun_apply,
    PiLp.single_apply, Matrix.diagonal_apply]
  split <;> simp

/-- **Expectation of a diagonal Hamiltonian in a diagonal state**:
Re Tr(diag(p)·diag(h)) = Σ pᵢ hᵢ. -/
theorem trace_diagonal_energy (p : FinDist (Fin n)) (h : Fin n → ℝ) :
    (LinearMap.trace ℂ _ ((diagonalDensityOperator p).op ∘ₗ diagRealOp h)).re =
      ∑ i, p.prob i * h i := by
  rw [LinearMap.trace_eq_matrix_trace ℂ (EuclideanSpace.basisFun (Fin n) ℂ).toBasis,
    LinearMap.toMatrix_comp _ (EuclideanSpace.basisFun (Fin n) ℂ).toBasis,
    diagonalDensityOperator_op, toMatrix_diagonalOp, toMatrix_diagRealOp,
    Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal, Complex.re_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Complex.ofReal_mul, Complex.ofReal_re]

/-- Occupation Hamiltonian of a two-level truncated mode: diag(0, ω). -/
noncomputable def occupationHamiltonian (ω : ℝ) :
    EuclideanSpace ℂ (Fin 2) →ₗ[ℂ] EuclideanSpace ℂ (Fin 2) :=
  diagRealOp ![0, ω]

theorem fragment_energy_eq (p : FinDist (Fin 2)) (ω : ℝ) :
    (LinearMap.trace ℂ _ ((diagonalDensityOperator p).op ∘ₗ occupationHamiltonian ω)).re =
      p.prob 1 * ω := by
  rw [occupationHamiltonian, trace_diagonal_energy, Fin.sum_univ_two]
  simp

/-- **The record energy is the sum of fragment expectation values.** -/
theorem recordEnergy_eq_sum_trace {N : ℕ} (p : FinDist (Fin 2)) (ω : Fin N → ℝ) :
    recordEnergy (p.prob 1) ω =
      ∑ k, (LinearMap.trace ℂ _
        ((diagonalDensityOperator p).op ∘ₗ occupationHamiltonian (ω k))).re := by
  unfold recordEnergy
  simp_rw [fragment_energy_eq]
  rw [Finset.mul_sum]

#print axioms recordEnergy_eq_sum_trace

end QuantumDarwinism
end PhysProof

#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs
