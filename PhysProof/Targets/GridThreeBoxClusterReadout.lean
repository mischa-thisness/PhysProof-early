import PhysProof.Targets.GridThreeBoxClusterWitness

/-!
# A three-site binary POVM perfectly reads the cluster pair

On the actual FGH region the sparse Hermitian matrix Q exchanges branches 0,2
with positive sign and branches 1,3 with negative sign. Its lifted expectations
are +1 and -1 on the two fixed normalized orthogonal vectors. The effects
(I+Q)/2 and (I-Q)/2 are genuinely positive and sum to the identity: their
positivity follows from explicit rank-one Gram matrices and a nonnegative
unused-configuration diagonal.

The actual POVM therefore returns outcome zero on the cluster and outcome one
on its partner with probability one. Equal-prior binary success is one. This
is a finite local readout of these two states, not coherent recovery, a global
unitary or a projective-measurement claim. Unused local configurations have
both effect values one half; every at-most-two-site binary POVM still has equal laws
on the two states by their earned reduced-matrix equality.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix RealInnerProductSpace
namespace PhysProof.GridAreaLaw
open GridQuantumState
open PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination
open PhysProof.QuantumDarwinism.FiniteQuantumPOVMInformation

private abbrev S := threeBoxClusterWitnessRegion
private abbrev d := RegionConfiguration 2 S
private abbrev r := threeBoxClusterWitnessRestriction
private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private abbrev e (i : Fin 4) : d → ℂ := Pi.single (r i) 1

/-- The signed coherence matrix used by the actual FGH readout. -/
def threeBoxClusterReadoutMatrix : Matrix (RegionConfiguration 2 threeBoxClusterWitnessRegion)
    (RegionConfiguration 2 threeBoxClusterWitnessRegion) ℂ :=
  Matrix.single (r 2) (r 0) 1 + Matrix.single (r 0) (r 2) 1 -
    Matrix.single (r 3) (r 1) 1 - Matrix.single (r 1) (r 3) 1

private abbrev Q := threeBoxClusterReadoutMatrix

private theorem restriction_injective : Function.Injective r := by decide

private theorem Q_hermitian : Q.IsHermitian := by
  change Q.conjTranspose = Q
  simp only [Q, threeBoxClusterReadoutMatrix, Matrix.conjTranspose_add,
    Matrix.conjTranspose_sub, Matrix.conjTranspose_single, star_one]
  abel

private def remainder : Matrix d d ℂ :=
  Matrix.diagonal (fun x => if x = r 0 ∨ x = r 1 ∨ x = r 2 ∨ x = r 3 then 0 else 1)

private theorem remainder_positive : remainder.PosSemidef := by
  apply Matrix.posSemidef_diagonal_iff.mpr
  intro x
  split_ifs <;> norm_num

private theorem diagonal_decomposition :
    Matrix.single (r 0) (r 0) (1 : ℂ) + Matrix.single (r 1) (r 1) 1 +
      Matrix.single (r 2) (r 2) 1 + Matrix.single (r 3) (r 3) 1 + remainder = 1 := by
  have hv : (fun x : d => Pi.single (r 0) (1 : ℂ) x + Pi.single (r 1) 1 x +
      Pi.single (r 2) 1 x + Pi.single (r 3) 1 x +
      (if x = r 0 ∨ x = r 1 ∨ x = r 2 ∨ x = r 3 then 0 else 1)) = fun _ : d => (1 : ℂ) := by
    funext x
    by_cases h0 : x = r 0
    · subst x
      norm_num [Pi.single_apply, restriction_injective.eq_iff]
    by_cases h1 : x = r 1
    · subst x
      norm_num [Pi.single_apply, restriction_injective.eq_iff]
    by_cases h2 : x = r 2
    · subst x
      norm_num [Pi.single_apply, restriction_injective.eq_iff]
    by_cases h3 : x = r 3
    · subst x
      norm_num [Pi.single_apply, restriction_injective.eq_iff]
    simp [h0, h1, h2, h3]
  ext x y
  by_cases hxy : x = y
  · subst y
    simpa only [Matrix.add_apply, Matrix.single_apply, and_self, remainder,
      Matrix.diagonal_apply_eq, Matrix.one_apply_eq, Pi.single_apply, eq_comm]
      using congrFun hv x
  · have hs (i : Fin 4) : ¬ (r i = x ∧ r i = y) := by
      rintro ⟨hx, hy⟩
      exact hxy (hx.symm.trans hy)
    simp [hs, remainder, hxy]

private theorem star_e (i : Fin 4) : star (e i) = e i := by
  funext x
  simp [e, Pi.single_apply]

private theorem positive_pair : (1 + Q).PosSemidef ∧ (1 - Q).PosSemidef := by
  have hp : 1 + Q = Matrix.vecMulVec (e 0 + e 2) (star (e 0 + e 2)) +
      Matrix.vecMulVec (e 1 - e 3) (star (e 1 - e 3)) + remainder := by
    simp only [star_add, star_sub, star_e, Matrix.add_vecMulVec, Matrix.sub_vecMulVec,
      Matrix.vecMulVec_add, Matrix.vecMulVec_sub]
    simp only [e, ← Matrix.single_eq_single_vecMulVec_single]
    rw [← diagonal_decomposition]
    unfold Q threeBoxClusterReadoutMatrix
    abel
  have hm : 1 - Q = Matrix.vecMulVec (e 0 - e 2) (star (e 0 - e 2)) +
      Matrix.vecMulVec (e 1 + e 3) (star (e 1 + e 3)) + remainder := by
    simp only [star_add, star_sub, star_e, Matrix.add_vecMulVec, Matrix.sub_vecMulVec,
      Matrix.vecMulVec_add, Matrix.vecMulVec_sub]
    simp only [e, ← Matrix.single_eq_single_vecMulVec_single]
    rw [← diagonal_decomposition]
    unfold Q threeBoxClusterReadoutMatrix
    abel
  constructor
  · rw [hp]
    exact ((Matrix.posSemidef_vecMulVec_self_star _).add
      (Matrix.posSemidef_vecMulVec_self_star _)).add remainder_positive
  · rw [hm]
    exact ((Matrix.posSemidef_vecMulVec_self_star _).add
      (Matrix.posSemidef_vecMulVec_self_star _)).add remainder_positive

private theorem half_nonneg : (0 : ℂ) ≤ 1 / 2 := by
  norm_num [Complex.nonneg_iff]

private def plusEffect : HermitianMat d ℂ :=
  ⟨(1 / 2 : ℂ) • (1 + Q), (positive_pair.1.smul half_nonneg).1⟩

private theorem minus_effect_matrix :
    (1 - plusEffect).mat = (1 / 2 : ℂ) • (1 - Q) := by
  change (1 : Matrix d d ℂ) - (1 / 2 : ℂ) • (1 + Q) = _
  ext x y
  simp only [Matrix.sub_apply, Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
  ring

private theorem plusEffect_bounds : 0 ≤ plusEffect ∧ plusEffect ≤ 1 := by
  constructor
  · exact HermitianMat.zero_le_iff.mpr (positive_pair.1.smul half_nonneg)
  · apply sub_nonneg.mp
    apply HermitianMat.zero_le_iff.mpr
    rw [minus_effect_matrix]
    exact positive_pair.2.smul half_nonneg

/-- The actual normalized binary POVM; zero guesses the cluster and one its partner. -/
def threeBoxClusterReadout : POVM (Fin 2) (RegionConfiguration 2 threeBoxClusterWitnessRegion) :=
  effectPOVM plusEffect plusEffect_bounds.1 plusEffect_bounds.2

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem basis_energy (T : Operator 3 2) (i j : Fin 4) :
    inner ℂ (b i) (asMap T (b j)) = T (c i) (c j) := by
  simp [b, productGround, EuclideanSpace.inner_single_left, asMap_apply, PiLp.single_apply]

private theorem Q_entry (i j : Fin 4) :
    liftLocal S Q (c i) (c j) =
      (if i = 2 ∧ j = 0 then (1 : ℂ) else 0) + (if i = 0 ∧ j = 2 then 1 else 0) -
        (if i = 3 ∧ j = 1 then 1 else 0) - (if i = 1 ∧ j = 3 then 1 else 0) := by
  change (if ∀ v, v ∉ S → c i v = c j v then Q (r i) (r j) else 0) = _
  fin_cases i <;> fin_cases j <;>
    norm_num [Q, threeBoxClusterReadoutMatrix, Matrix.single_apply,
      restriction_injective.eq_iff] <;> decide

/-- The sparse matrix is Hermitian and earns actual opposite lifted expectations. -/
theorem threeBoxClusterReadoutMatrix_expectations :
    threeBoxClusterReadoutMatrix.IsHermitian ∧
    inner ℂ threeBoxClusterState
      (asMap (liftLocal threeBoxClusterWitnessRegion threeBoxClusterReadoutMatrix)
        threeBoxClusterState) = 1 ∧
    inner ℂ threeBoxClusterPartner
      (asMap (liftLocal threeBoxClusterWitnessRegion threeBoxClusterReadoutMatrix)
        threeBoxClusterPartner) = -1 := by
  refine ⟨Q_hermitian, ?_, ?_⟩
  · rw [cluster_superposition]
    simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
      inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy, Q_entry]
    norm_num [map_ofNat]
  · rw [threeBoxClusterPartner]
    simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
      inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy, Q_entry]
    norm_num [map_ofNat]

/-- The POVM has exactly the two advertised positive, complementary effects. -/
theorem threeBoxClusterReadout_effects :
    (threeBoxClusterReadout.mats 0).mat = (1 / 2 : ℂ) • (1 + threeBoxClusterReadoutMatrix) ∧
    (threeBoxClusterReadout.mats 1).mat = (1 / 2 : ℂ) • (1 - threeBoxClusterReadoutMatrix) := by
  exact ⟨rfl, minus_effect_matrix⟩

private theorem born_pair (ρ : MState d) :
    (threeBoxClusterReadout.measure ρ 0 : ℝ) = (1 + (Q * ρ.m).trace.re) / 2 ∧
    (threeBoxClusterReadout.measure ρ 1 : ℝ) = (1 - (Q * ρ.m).trace.re) / 2 := by
  have ht : ρ.m.trace.re = 1 := ρ.tr
  constructor
  · change ⟪threeBoxClusterReadout.mats 0, ρ.M⟫ = _
    rw [HermitianMat.inner_eq_re_trace, threeBoxClusterReadout_effects.1]
    simp only [Matrix.smul_mul, Matrix.add_mul, one_mul, Matrix.trace_smul,
      Matrix.trace_add, smul_eq_mul]
    norm_num [Complex.mul_re, ht]
    ring
  · change ⟪threeBoxClusterReadout.mats 1, ρ.M⟫ = _
    rw [HermitianMat.inner_eq_re_trace, threeBoxClusterReadout_effects.2]
    simp only [Matrix.smul_mul, Matrix.sub_mul, one_mul, Matrix.trace_smul,
      Matrix.trace_sub, smul_eq_mul]
    norm_num [Complex.mul_re, ht]
    ring

/-- Actual normalized Born laws perfectly distinguish the two fixed states. -/
theorem threeBoxClusterReadout_perfect :
    let ρ := reducedMState threeBoxClusterState threeBoxClusterState_norm
      threeBoxClusterWitnessRegion
    let σ := reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1
      threeBoxClusterWitnessRegion
    (threeBoxClusterReadout.measure ρ 0 : ℝ) = 1 ∧
      (threeBoxClusterReadout.measure ρ 1 : ℝ) = 0 ∧
      (threeBoxClusterReadout.measure σ 0 : ℝ) = 0 ∧
      (threeBoxClusterReadout.measure σ 1 : ℝ) = 1 ∧
      binarySuccess ρ σ threeBoxClusterReadout = 1 := by
  dsimp only
  have hp := born_pair (reducedMState threeBoxClusterState threeBoxClusterState_norm S)
  have hm := born_pair
    (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 S)
  simp only [reducedMState_matrix, ← inner_liftLocal_eq_trace_reducedDensity,
    threeBoxClusterReadoutMatrix_expectations.2.1] at hp
  simp only [reducedMState_matrix, ← inner_liftLocal_eq_trace_reducedDensity,
    threeBoxClusterReadoutMatrix_expectations.2.2] at hm
  norm_num at hp hm
  exact ⟨hp.1, hp.2, hm.1, hm.2, by simp [binarySuccess, hp.1, hm.2]⟩

private def unused : d := fun v => if v.val = (1, 1) then 1 else 0

-- The unused pattern 010 is an actual local pure state with two half probabilities.
example :
    (threeBoxClusterReadout.measure (MState.pure (Ket.basis unused)) 0 : ℝ) = 1 / 2 ∧
    (threeBoxClusterReadout.measure (MState.pure (Ket.basis unused)) 1 : ℝ) = 1 / 2 := by
  have hu (i : Fin 4) : unused ≠ r i := by fin_cases i <;> decide
  have hρ : (MState.pure (Ket.basis unused)).m = Matrix.single unused unused (1 : ℂ) := by
    ext x y
    rw [MState.pure_apply]
    simp only [Ket.apply, Ket.basis]
    by_cases hx : unused = x <;> by_cases hy : unused = y <;>
      simp [Matrix.single_apply, hx, hy]
  have hp := born_pair (MState.pure (Ket.basis unused))
  rw [hρ, Matrix.trace_mul_single] at hp
  simpa [Q, threeBoxClusterReadoutMatrix, Matrix.single_apply, hu, eq_comm] using hp

-- Every binary measurement on at most two sites still has identical actual outcome laws.
example (A : Finset (Vertex 3)) (hA : A.card ≤ 2)
    (Λ : POVM (Fin 2) (RegionConfiguration 2 A)) :
    Λ.measure (reducedMState threeBoxClusterState threeBoxClusterState_norm A) =
      Λ.measure
        (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 A) := by
  congr 1
  apply MState.ext_m
  exact threeBoxCluster_reducedDensity_eq_partner A hA

-- Both effect matrices are positive and the actual POVM normalization is identity.
example : (threeBoxClusterReadout.mats 0).mat.PosSemidef ∧
    (threeBoxClusterReadout.mats 1).mat.PosSemidef ∧
    ∑ i, threeBoxClusterReadout.mats i = 1 :=
  ⟨HermitianMat.zero_le_iff.mp (threeBoxClusterReadout.nonneg 0),
    HermitianMat.zero_le_iff.mp (threeBoxClusterReadout.nonneg 1),
    threeBoxClusterReadout.normalized⟩

#check threeBoxClusterReadoutMatrix
#check threeBoxClusterReadout
#check threeBoxClusterReadoutMatrix_expectations
#check threeBoxClusterReadout_effects
#check threeBoxClusterReadout_perfect
assert_pure_kernel threeBoxClusterReadoutMatrix
assert_pure_kernel threeBoxClusterReadout
assert_pure_kernel threeBoxClusterReadoutMatrix_expectations
assert_pure_kernel threeBoxClusterReadout_effects
assert_pure_kernel threeBoxClusterReadout_perfect
#print axioms threeBoxClusterReadoutMatrix_expectations
#print axioms threeBoxClusterReadout_effects
#print axioms threeBoxClusterReadout_perfect
end PhysProof.GridAreaLaw
