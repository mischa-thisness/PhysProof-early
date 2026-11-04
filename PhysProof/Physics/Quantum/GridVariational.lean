import PhysProof.Physics.Quantum.GridState
import Mathlib.LinearAlgebra.Matrix.PosDef
import PhysProof.Util.AssertPureKernel

/-!
# Variational eigenvectors and orthogonal ground-state obstructions

A vector attaining a genuine global Rayleigh lower bound is an eigenvector of
that Hermitian matrix. No normalization of the minimizing vector is required.
Consequently a normalized orthogonal vector with the same real energy rules out
a unique ground ray. The ground-state predicate supplies the reference vector's
normalization, eigen equation and global energy lower bound.

The positive-semidefinite proof is extracted from the proved private helper in
`GridThreeBoxClusterGapObstruction`, without importing that target module.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridQuantumState

/-- Attainment of a global Hermitian Rayleigh lower bound earns the eigen equation. -/
theorem minimizing_vector_eigen {L q : ℕ} (H : Operator L q) (E : ℝ)
    (hH : H.IsHermitian)
    (hlower : ∀ ψ : State L q, E * ‖ψ‖ ^ 2 ≤ (inner ℂ ψ (asMap H ψ)).re)
    (ψ : State L q) (heq : (inner ℂ ψ (asMap H ψ)).re = E * ‖ψ‖ ^ 2) :
    asMap H ψ = (E : ℂ) • ψ := by
  classical
  let K : Operator L q := H - (E : ℂ) • 1
  have hk : K.IsHermitian := hH.sub (Matrix.isHermitian_one.smul (by simp [IsSelfAdjoint]))
  have hsym : (asMap K).toLinearMap.IsSymmetric := by
    simpa only [asMap, Matrix.coe_toEuclideanCLM_eq_toEuclideanLin] using
      (Matrix.isSymmetric_toEuclideanLin_iff.mpr hk)
  have happ (v : State L q) : asMap K v = asMap H v - (E : ℂ) • v := by
    apply WithLp.ofLp_injective
    change K *ᵥ v.ofLp = H *ᵥ v.ofLp - (E : ℂ) • v.ofLp
    simp [K, Matrix.sub_mulVec, Matrix.smul_mulVec]
  have henergy (v : State L q) :
      (inner ℂ v (asMap K v)).re = (inner ℂ v (asMap H v)).re - E * ‖v‖ ^ 2 := by
    rw [happ, inner_sub_right, inner_smul_right, inner_self_eq_norm_sq_to_K]
    change (inner ℂ v (asMap H v)).re - ((E : ℂ) * (‖v‖ : ℂ) ^ 2).re = _
    norm_cast
  have hmatrix (x : Configuration L q → ℂ) :
      star x ⬝ᵥ (K *ᵥ x) = inner ℂ (WithLp.toLp 2 x) (asMap K (WithLp.toLp 2 x)) := by
    rw [EuclideanSpace.inner_eq_star_dotProduct, asMap, Matrix.ofLp_toEuclideanCLM]
    exact dotProduct_comm _ _
  have hpos : K.PosSemidef := by
    apply Matrix.PosSemidef.of_dotProduct_mulVec_nonneg hk
    intro x
    rw [hmatrix, Complex.nonneg_iff]
    refine ⟨?_, (hsym.im_inner_self_apply _).symm⟩
    rw [henergy]
    exact sub_nonneg.mpr (hlower _)
  have hz : inner ℂ ψ (asMap K ψ) = 0 := by
    apply Complex.ext
    · simp [henergy, heq]
    · exact hsym.im_inner_self_apply ψ
  have hz' : K *ᵥ ψ.ofLp = 0 := hpos.dotProduct_mulVec_zero_iff.mp (by
    rw [hmatrix]
    simpa using hz)
  have hzmap : asMap K ψ = 0 := by
    apply WithLp.ofLp_injective
    simpa only [asMap, Matrix.ofLp_toEuclideanCLM, WithLp.ofLp_zero] using hz'
  exact sub_eq_zero.mp ((happ ψ).symm.trans hzmap)

/-- A normalized orthogonal equal-energy partner excludes a unique ground ray.
Only the total matrix must be Hermitian; no gap assumption is needed. -/
theorem not_uniqueGround_of_orthogonal_equal_energy {L q : ℕ}
    (H : Operator L q) (E : ℝ) (Ω Ξ : State L q)
    (hH : H.IsHermitian) (hΞ : ‖Ξ‖ = 1) (horth : inner ℂ Ω Ξ = 0)
    (henergy : (inner ℂ Ξ (asMap H Ξ)).re = (inner ℂ Ω (asMap H Ω)).re) :
    ¬ UniqueGround H Ω E := by
  intro hg
  have henergyΩ : (inner ℂ Ω (asMap H Ω)).re = E := by
    rw [hg.2.1, inner_smul_right, inner_self_eq_norm_sq_to_K, hg.1]
    simp
  have hp := minimizing_vector_eigen H E hH hg.2.2.1 Ξ (by
    rw [henergy, henergyΩ, hΞ]
    simp)
  obtain ⟨θ, hθ⟩ := hg.2.2.2 _ hΞ hp
  have ho := horth
  rw [hθ, inner_smul_right, inner_self_eq_norm_sq_to_K, hg.1] at ho
  have hz : phase θ = 0 := by simpa using ho
  have hn := hΞ
  rw [hθ, hz, zero_smul, norm_zero] at hn
  norm_num at hn

-- The variational implication also applies to unnormalized vectors.
example {L q : ℕ} (ψ : State L q) :
    asMap (0 : Operator L q) ψ = (0 : ℂ) • ψ := by
  exact minimizing_vector_eigen 0 0 (by simp)
    (by intro v; simp [asMap]) ψ (by simp [asMap])

-- Distinct actual one-qubit basis vectors exclude uniqueness for the zero operator.
example : ¬ UniqueGround (0 : Operator 1 2)
    (PiLp.single 2 (fun _ : Vertex 1 => (0 : Fin 2)) (1 : ℂ)) 0 := by
  let c₀ : Configuration 1 2 := fun _ => 0
  let c₁ : Configuration 1 2 := fun _ => 1
  have hc : c₀ ≠ c₁ := by
    intro h
    have hv := congrFun h (0, 0)
    norm_num [c₀, c₁] at hv
  apply not_uniqueGround_of_orthogonal_equal_energy 0 0 _
    (PiLp.single 2 c₁ (1 : ℂ)) (by simp)
  · simp [PiLp.norm_single]
  · change inner ℂ (PiLp.single 2 c₀ (1 : ℂ) : State 1 2)
      (PiLp.single 2 c₁ (1 : ℂ) : State 1 2) = 0
    simp [EuclideanSpace.inner_single_left, hc]
  · simp [asMap]

#check minimizing_vector_eigen
#check not_uniqueGround_of_orthogonal_equal_energy
assert_pure_kernel minimizing_vector_eigen
assert_pure_kernel not_uniqueGround_of_orthogonal_equal_energy
#print axioms minimizing_vector_eigen
#print axioms not_uniqueGround_of_orthogonal_equal_energy
end PhysProof.GridQuantumState
