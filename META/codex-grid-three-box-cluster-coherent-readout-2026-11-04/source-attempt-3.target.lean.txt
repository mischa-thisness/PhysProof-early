import PhysProof.Targets.GridThreeBoxClusterCoherentPair
import PhysProof.Physics.Quantum.GridLocalExpectations

/-!
# One-site Born readout of the coherent cluster combinations

The computational-basis measurement at F=(1,2) distinguishes the actual
normalized coherent plus/minus combinations perfectly. The very same
measurement gives both outcomes with probability one half on each original
cluster/partner vector. Positivity and normalization of the local POVM are
proved, and the actual Born probabilities follow from the earned onsite phase
expectations through the local trace identity.

This is a concrete measurement contrast between two choices of orthogonal
pair. It is not a general quantum error-correction, recovery, or all-region
classification statement, and it does not assert that a known phase operation
is uncorrectable.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix RealInnerProductSpace
namespace PhysProof.GridAreaLaw
open GridQuantumState
open PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination

private abbrev F : Finset (Vertex 3) := {(1, 2)}
private abbrev d := RegionConfiguration 2 F
private def indicator (x : d) : ℝ :=
  if x ⟨(1, 2), Finset.mem_singleton_self _⟩ = 0 then 1 else 0
private def E : HermitianMat d ℂ := HermitianMat.diagonal ℂ indicator
private abbrev Z : Matrix d d ℂ := threeBoxClusterPhaseGate.unitary.val

private theorem Z_matrix :
    Z = Matrix.diagonal (fun x : d =>
      if x ⟨(1, 2), Finset.mem_singleton_self _⟩ = 0 then (1 : ℂ) else -1) := rfl

private theorem effect_bounds : 0 ≤ E ∧ E ≤ 1 := by
  constructor
  · apply HermitianMat.zero_le_iff.mpr
    change (Matrix.diagonal (fun x : d => (indicator x : ℂ))).PosSemidef
    apply Matrix.posSemidef_diagonal_iff.mpr
    intro x
    simp only [indicator]
    split_ifs <;> norm_num
  · apply sub_nonneg.mp
    change 0 ≤ (1 : HermitianMat d ℂ) - HermitianMat.diagonal ℂ indicator
    rw [← HermitianMat.diagonal_one, ← HermitianMat.diagonal_sub]
    apply HermitianMat.zero_le_iff.mpr
    change (Matrix.diagonal (fun x : d => ((1 - indicator x : ℝ) : ℂ))).PosSemidef
    apply Matrix.posSemidef_diagonal_iff.mpr
    intro x
    simp only [indicator]
    split_ifs <;> norm_num

/-- The actual normalized binary POVM at F, with zero reading the coherent plus state. -/
def threeBoxClusterCoherentReadout :
    POVM (Fin 2) (RegionConfiguration 2 ({(1, 2)} : Finset (Vertex 3))) :=
  effectPOVM E effect_bounds.1 effect_bounds.2

private theorem effects :
    (threeBoxClusterCoherentReadout.mats 0).mat = (1 / 2 : ℂ) • (1 + Z) ∧
      (threeBoxClusterCoherentReadout.mats 1).mat = (1 / 2 : ℂ) • (1 - Z) := by
  change E.mat = _ ∧ (1 - E).mat = _
  simp only [HermitianMat.mat_sub, HermitianMat.mat_one, E, HermitianMat.diagonal_mat]
  constructor <;> ext x y <;> by_cases hxy : x = y
  · subst y
    by_cases hx : x ⟨(1, 2), Finset.mem_singleton_self _⟩ = 0 <;>
      norm_num [indicator, Z_matrix, hx]
  · simp [Z_matrix, hxy]
  · subst y
    by_cases hx : x ⟨(1, 2), Finset.mem_singleton_self _⟩ = 0 <;>
      norm_num [indicator, Z_matrix, hx]
  · simp [Z_matrix, hxy]

private theorem born_pair (ρ : MState d) :
    (threeBoxClusterCoherentReadout.measure ρ 0 : ℝ) =
        (1 + (Z * ρ.m).trace.re) / 2 ∧
      (threeBoxClusterCoherentReadout.measure ρ 1 : ℝ) =
        (1 - (Z * ρ.m).trace.re) / 2 := by
  have ht : ρ.m.trace.re = 1 := ρ.tr
  constructor
  · change ⟪threeBoxClusterCoherentReadout.mats 0, ρ.M⟫ = _
    rw [HermitianMat.inner_eq_re_trace, effects.1]
    simp only [Matrix.smul_mul, Matrix.add_mul, one_mul, Matrix.trace_smul,
      Matrix.trace_add, smul_eq_mul]
    norm_num [Complex.mul_re, ht]
    ring
  · change ⟪threeBoxClusterCoherentReadout.mats 1, ρ.M⟫ = _
    rw [HermitianMat.inner_eq_re_trace, effects.2]
    simp only [Matrix.smul_mul, Matrix.sub_mul, one_mul, Matrix.trace_smul,
      Matrix.trace_sub, smul_eq_mul]
    norm_num [Complex.mul_re, ht]
    ring

private theorem born_vector (ψ : State 3 2) (hψ : ‖ψ‖ = 1) :
    (threeBoxClusterCoherentReadout.measure (reducedMState ψ hψ F) 0 : ℝ) =
        (1 + (inner ℂ ψ (threeBoxClusterPhaseGate.apply ψ)).re) / 2 ∧
      (threeBoxClusterCoherentReadout.measure (reducedMState ψ hψ F) 1 : ℝ) =
        (1 - (inner ℂ ψ (threeBoxClusterPhaseGate.apply ψ)).re) / 2 := by
  have h := born_pair (reducedMState ψ hψ F)
  rw [reducedMState_matrix, ← inner_liftLocal_eq_trace_reducedDensity] at h
  exact h

/-- Four actual deterministic Born laws and success one for the coherent pair. -/
theorem threeBoxClusterCoherentReadout_perfect :
    let ρ := reducedMState threeBoxClusterCoherentPlus
      threeBoxClusterCoherent_norm_orthogonal.1 ({(1, 2)} : Finset (Vertex 3))
    let σ := reducedMState threeBoxClusterCoherentMinus
      threeBoxClusterCoherent_norm_orthogonal.2.1 ({(1, 2)} : Finset (Vertex 3))
    (threeBoxClusterCoherentReadout.measure ρ 0 : ℝ) = 1 ∧
      (threeBoxClusterCoherentReadout.measure ρ 1 : ℝ) = 0 ∧
      (threeBoxClusterCoherentReadout.measure σ 0 : ℝ) = 0 ∧
      (threeBoxClusterCoherentReadout.measure σ 1 : ℝ) = 1 ∧
      binarySuccess ρ σ threeBoxClusterCoherentReadout = 1 := by
  dsimp only
  have hp := born_vector threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1
  have hm := born_vector threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1
  rw [threeBoxClusterCoherent_phase_eigen_expectation.2.2.1] at hp
  rw [threeBoxClusterCoherent_phase_eigen_expectation.2.2.2] at hm
  norm_num at hp hm
  exact ⟨hp.1, hp.2, hm.1, hm.2, by simp [binarySuccess, hp.1, hm.2]⟩

/-- The same local measurement gives four half-probabilities on the original pair. -/
theorem threeBoxClusterCoherentReadout_original_half :
    let ρ := reducedMState threeBoxClusterState threeBoxClusterState_norm
      ({(1, 2)} : Finset (Vertex 3))
    let σ := reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1
      ({(1, 2)} : Finset (Vertex 3))
    (threeBoxClusterCoherentReadout.measure ρ 0 : ℝ) = 1 / 2 ∧
      (threeBoxClusterCoherentReadout.measure ρ 1 : ℝ) = 1 / 2 ∧
      (threeBoxClusterCoherentReadout.measure σ 0 : ℝ) = 1 / 2 ∧
      (threeBoxClusterCoherentReadout.measure σ 1 : ℝ) = 1 / 2 ∧
      binarySuccess ρ σ threeBoxClusterCoherentReadout = 1 / 2 := by
  dsimp only
  have hp := born_vector threeBoxClusterState threeBoxClusterState_norm
  have hm := born_vector threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1
  rw [threeBoxClusterPhaseGate_matrix_elements.1] at hp
  rw [threeBoxClusterPhaseGate_matrix_elements.2.1] at hm
  norm_num at hp hm
  exact ⟨hp.1, hp.2, hm.1, hm.2, by simp [binarySuccess, hp.1, hm.2]⟩

-- The genuine singleton marginal already separates the coherent pair.
example : F.card = 1 ∧
    reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 F ≠
      reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 F := by
  refine ⟨by decide, ?_⟩
  intro h
  have hp := threeBoxClusterCoherentReadout_perfect.1
  have hm := threeBoxClusterCoherentReadout_perfect.2.2.1
  rw [h] at hp
  linarith

-- Both complementary effects are actual projections.
example : (threeBoxClusterCoherentReadout.mats 0).mat ^ 2 =
      (threeBoxClusterCoherentReadout.mats 0).mat ∧
    (threeBoxClusterCoherentReadout.mats 1).mat ^ 2 =
      (threeBoxClusterCoherentReadout.mats 1).mat := by
  change E.mat ^ 2 = E.mat ∧ (1 - E).mat ^ 2 = (1 - E).mat
  have he : E.mat * E.mat = E.mat := by
    rw [E, HermitianMat.diagonal_mat, Matrix.diagonal_mul_diagonal]
    congr 1
    funext x
    simp only [indicator]
    split_ifs <;> norm_num
  constructor
  · simpa only [pow_two] using he
  · simp only [HermitianMat.mat_sub, HermitianMat.mat_one, pow_two]
    noncomm_ring [he]

-- Changing the orthogonal pair, while keeping the actual measurement fixed, changes success.
example :
    binarySuccess
      (reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 F)
      (reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 F)
      threeBoxClusterCoherentReadout -
    binarySuccess (reducedMState threeBoxClusterState threeBoxClusterState_norm F)
      (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 F)
      threeBoxClusterCoherentReadout = 1 / 2 := by
  rw [threeBoxClusterCoherentReadout_perfect.2.2.2.2,
    threeBoxClusterCoherentReadout_original_half.2.2.2.2]
  norm_num

#check threeBoxClusterCoherentReadout
#check threeBoxClusterCoherentReadout_perfect
#check threeBoxClusterCoherentReadout_original_half
assert_pure_kernel threeBoxClusterCoherentReadout
assert_pure_kernel threeBoxClusterCoherentReadout_perfect
assert_pure_kernel threeBoxClusterCoherentReadout_original_half
#print axioms threeBoxClusterCoherentReadout
#print axioms threeBoxClusterCoherentReadout_perfect
#print axioms threeBoxClusterCoherentReadout_original_half
end PhysProof.GridAreaLaw
