/-
Gap conventions: PhysProof's `UniqueGround` and `FullSystemGap` give TNLean's
`Matrix.IsGappedGroundState` for a Hermitian Hamiltonian.
-/
import PhysProofMirror.GridState
import TNLean.Algebra.GappedGroundState

namespace AreaLawBridge

open PhysProof.GridQuantumState
open scoped ComplexOrder Matrix

variable {L q : ℕ}

/-- PhysProof's ground-state and full-system-gap hypotheses imply TNLean's
gapped-ground-state predicate. Only the norm, the eigen-equation and the gap
inequality are used. -/
theorem isGappedGroundState_of_uniqueGround {H : Operator L q} {Ω : State L q}
    {E₀ Δ : ℝ} (hH : H.IsHermitian) (hU : UniqueGround H Ω E₀)
    (hG : FullSystemGap H Ω E₀ Δ) :
    Matrix.IsGappedGroundState H E₀ Ω Δ := by
  refine ⟨hU.1, hU.2.1, ?_⟩
  set ω : Configuration L q → ℂ := fun x ↦ Ω x with hω
  refine Matrix.PosSemidef.of_dotProduct_mulVec_nonneg ?_ ?_
  · unfold Matrix.IsHermitian
    rw [Matrix.conjTranspose_sub, Matrix.conjTranspose_sub, Matrix.conjTranspose_smul,
      Matrix.conjTranspose_smul, Matrix.conjTranspose_sub, Matrix.conjTranspose_one,
      Matrix.conjTranspose_vecMulVec, star_star, hH.eq]
    simp
  · intro x
    set ψ : State L q := WithLp.toLp 2 x with hψ
    set z : ℂ := star ω ⬝ᵥ x with hz
    have hg := hG ψ
    have hinH : inner ℂ ψ (asMap H ψ) = star x ⬝ᵥ (H *ᵥ x) := by
      show (H *ᵥ x) ⬝ᵥ star x = _
      exact dotProduct_comm _ _
    have hQ : star x ⬝ᵥ (H *ᵥ x) = (((star x ⬝ᵥ (H *ᵥ x)).re : ℝ) : ℂ) := by
      apply Complex.ext
      · simp
      · simpa using hH.im_star_dotProduct_mulVec_self x
    have hn : star x ⬝ᵥ x = ((‖ψ‖ ^ 2 : ℝ) : ℂ) := by
      have h := inner_self_eq_norm_sq_to_K (𝕜 := ℂ) ψ
      have h2 : inner ℂ ψ ψ = star x ⬝ᵥ x := by
        show x ⬝ᵥ star x = _
        exact dotProduct_comm _ _
      rw [← h2, h]
      push_cast
      rfl
    have hinΩ : inner ℂ Ω ψ = z := by
      show x ⬝ᵥ star ω = _
      exact dotProduct_comm _ _
    have hzz : star x ⬝ᵥ ω * z = ((‖z‖ ^ 2 : ℝ) : ℂ) := by
      rw [Matrix.star_dotProduct, ← hz]
      push_cast
      exact Complex.conj_mul' z
    rw [hinH, hinΩ] at hg
    rw [Matrix.sub_mulVec, Matrix.sub_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec,
      Matrix.smul_mulVec, Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.vecMulVec_mulVec,
      dotProduct_sub, dotProduct_sub, dotProduct_smul,
      dotProduct_smul, dotProduct_sub, dotProduct_smul, op_smul_eq_mul,
      ← hz, hzz, hQ, hn]
    have key : (0 : ℝ) ≤ (star x ⬝ᵥ (H *ᵥ x)).re - E₀ * ‖ψ‖ ^ 2 -
        Δ * (‖ψ‖ ^ 2 - ‖z‖ ^ 2) := by linarith
    have := Complex.zero_le_real.mpr key
    convert this using 1
    simp only [smul_eq_mul]
    push_cast
    ring

end AreaLawBridge
