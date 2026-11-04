import PhysProof.Targets.GridThreeBoxClusterRegionClassification

/-!
# Perfect binary readout on every distinguishing region of the cluster pair

Every region containing F=(1,2), G=(1,1), and H=(0,1) or K=(0,0) supports
an actual binary POVM with opposite deterministic outcome laws on the fixed
cluster and its normalized orthogonal partner. The sparse signed coherence
matrix has four distinct restricted branch labels; explicit Gram matrices
and an unused-configuration diagonal earn positivity of both effects.

The existing exact region classification also proves necessity for perfect
readout. This is classical discrimination of this fixed pair, not coherent
recovery or a general error-correction criterion. Unused local configurations
have half-valued effects, so no projective-measurement claim is made.

The private Gram and Born-algebra proofs adapt the reviewed FGH construction
in GridThreeBoxClusterReadout, signed tip
86f1ed573749ea3f0a8ded5d323768211d0ae0c7, source SHA256
3c28580fcad58d9cfd945bd581113c3ca5978f489d1989942c99c2aca097a4fd.
That source is a proof template, not an imported logical dependency.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix RealInnerProductSpace
namespace PhysProof.GridAreaLaw
open GridQuantumState
open PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination
open PhysProof.QuantumDarwinism.FiniteQuantumPOVMInformation

private abbrev eligible (A : Finset (Vertex 3)) : Prop :=
  (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)
private abbrev d (A : Finset (Vertex 3)) := RegionConfiguration 2 A
private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private def r (A : Finset (Vertex 3)) (i : Fin 4) : d A := fun v => c i v.val
private abbrev e (A : Finset (Vertex 3)) (i : Fin 4) : d A → ℂ := Pi.single (r A i) 1
private def regionMatrix (A : Finset (Vertex 3)) : Matrix (d A) (d A) ℂ :=
  Matrix.single (r A 2) (r A 0) 1 + Matrix.single (r A 0) (r A 2) 1 -
    Matrix.single (r A 3) (r A 1) 1 - Matrix.single (r A 1) (r A 3) 1
private abbrev Q := regionMatrix

private theorem restriction_injective {A : Finset (Vertex 3)} (hA : eligible A) :
    Function.Injective (r A) := by
  rcases hA with ⟨hF, _, hH | hK⟩
  · have hi : Function.Injective (fun i : Fin 4 => (c i (1, 2), c i (0, 1))) := by decide
    intro i j hij
    exact hi (Prod.ext (congrFun hij ⟨(1, 2), hF⟩) (congrFun hij ⟨(0, 1), hH⟩))
  · have hi : Function.Injective (fun i : Fin 4 => (c i (1, 2), c i (0, 0))) := by decide
    intro i j hij
    exact hi (Prod.ext (congrFun hij ⟨(1, 2), hF⟩) (congrFun hij ⟨(0, 0), hK⟩))

private theorem Q_hermitian (A : Finset (Vertex 3)) : (Q A).IsHermitian := by
  change (Q A).conjTranspose = (Q A)
  simp only [Q, regionMatrix, Matrix.conjTranspose_add,
    Matrix.conjTranspose_sub, Matrix.conjTranspose_single, star_one]
  abel

private def remainder (A : Finset (Vertex 3)) : Matrix (d A) (d A) ℂ :=
  Matrix.diagonal (fun x => if x = (r A) 0 ∨ x = (r A) 1 ∨ x = (r A) 2 ∨ x = (r A) 3 then 0 else 1)

private theorem remainder_positive (A : Finset (Vertex 3)) : (remainder A).PosSemidef := by
  apply Matrix.posSemidef_diagonal_iff.mpr
  intro x
  split_ifs <;> norm_num

private theorem diagonal_decomposition (A : Finset (Vertex 3)) (hA : eligible A) :
    Matrix.single ((r A) 0) ((r A) 0) (1 : ℂ) + Matrix.single ((r A) 1) ((r A) 1) 1 +
      Matrix.single ((r A) 2) ((r A) 2) 1 + Matrix.single ((r A) 3) ((r A) 3) 1 +
      remainder A = 1 := by
  have hv : (fun x : (d A) => Pi.single ((r A) 0) (1 : ℂ) x + Pi.single ((r A) 1) 1 x +
      Pi.single ((r A) 2) 1 x + Pi.single ((r A) 3) 1 x +
      (if x = (r A) 0 ∨ x = (r A) 1 ∨ x = (r A) 2 ∨ x = (r A) 3 then 0 else 1)) =
        fun _ : d A => (1 : ℂ) := by
    funext x
    by_cases h0 : x = (r A) 0
    · subst x
      norm_num [Pi.single_apply, (restriction_injective hA).eq_iff]
    by_cases h1 : x = (r A) 1
    · subst x
      norm_num [Pi.single_apply, (restriction_injective hA).eq_iff]
    by_cases h2 : x = (r A) 2
    · subst x
      norm_num [Pi.single_apply, (restriction_injective hA).eq_iff]
    by_cases h3 : x = (r A) 3
    · subst x
      norm_num [Pi.single_apply, (restriction_injective hA).eq_iff]
    simp [h0, h1, h2, h3]
  ext x y
  by_cases hxy : x = y
  · subst y
    simpa only [Matrix.add_apply, Matrix.single_apply, and_self, remainder,
      Matrix.diagonal_apply_eq, Matrix.one_apply_eq, Pi.single_apply, eq_comm]
      using congrFun hv x
  · have hs (i : Fin 4) : ¬ ((r A) i = x ∧ (r A) i = y) := by
      rintro ⟨hx, hy⟩
      exact hxy (hx.symm.trans hy)
    simp [hs, remainder, hxy]

private theorem star_e (A : Finset (Vertex 3)) (i : Fin 4) : star ((e A) i) = (e A) i := by
  funext x
  simp [e, Pi.single_apply]

private theorem positive_pair (A : Finset (Vertex 3)) (hA : eligible A) :
    (1 + Q A).PosSemidef ∧ (1 - Q A).PosSemidef := by
  have hp : 1 + (Q A) = Matrix.vecMulVec ((e A) 0 + (e A) 2) (star ((e A) 0 + (e A) 2)) +
      Matrix.vecMulVec ((e A) 1 - (e A) 3) (star ((e A) 1 - (e A) 3)) + (remainder A) := by
    simp only [star_add, star_sub, star_e, Matrix.add_vecMulVec, Matrix.sub_vecMulVec,
      Matrix.vecMulVec_add, Matrix.vecMulVec_sub]
    simp only [e, ← Matrix.single_eq_single_vecMulVec_single]
    rw [← diagonal_decomposition A hA]
    unfold Q regionMatrix
    abel
  have hm : 1 - (Q A) = Matrix.vecMulVec ((e A) 0 - (e A) 2) (star ((e A) 0 - (e A) 2)) +
      Matrix.vecMulVec ((e A) 1 + (e A) 3) (star ((e A) 1 + (e A) 3)) + (remainder A) := by
    simp only [star_add, star_sub, star_e, Matrix.add_vecMulVec, Matrix.sub_vecMulVec,
      Matrix.vecMulVec_add, Matrix.vecMulVec_sub]
    simp only [e, ← Matrix.single_eq_single_vecMulVec_single]
    rw [← diagonal_decomposition A hA]
    unfold Q regionMatrix
    abel
  constructor
  · rw [hp]
    exact ((Matrix.posSemidef_vecMulVec_self_star _).add
      (Matrix.posSemidef_vecMulVec_self_star _)).add (remainder_positive A)
  · rw [hm]
    exact ((Matrix.posSemidef_vecMulVec_self_star _).add
      (Matrix.posSemidef_vecMulVec_self_star _)).add (remainder_positive A)

private theorem half_nonneg : (0 : ℂ) ≤ 1 / 2 := by
  norm_num [Complex.nonneg_iff]

private def plusEffect (A : Finset (Vertex 3)) (hA : eligible A) : HermitianMat (d A) ℂ :=
  ⟨(1 / 2 : ℂ) • (1 + (Q A)), ((positive_pair A hA).1.smul half_nonneg).1⟩

private theorem minus_effect_matrix (A : Finset (Vertex 3)) (hA : eligible A) :
    (1 - (plusEffect A hA)).mat = (1 / 2 : ℂ) • (1 - (Q A)) := by
  change (1 : Matrix (d A) (d A) ℂ) - (1 / 2 : ℂ) • (1 + (Q A)) = _
  ext x y
  simp only [Matrix.sub_apply, Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
  ring

private theorem plusEffect_bounds (A : Finset (Vertex 3)) (hA : eligible A) :
    0 ≤ plusEffect A hA ∧ plusEffect A hA ≤ 1 := by
  constructor
  · exact HermitianMat.zero_le_iff.mpr ((positive_pair A hA).1.smul half_nonneg)
  · apply sub_nonneg.mp
    apply HermitianMat.zero_le_iff.mpr
    rw [minus_effect_matrix A hA]
    exact (positive_pair A hA).2.smul half_nonneg

/-- The actual normalized binary POVM; zero guesses the cluster and one its partner. -/
def threeBoxClusterRegionReadout (A : Finset (Vertex 3))
    (hA : (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) :
    POVM (Fin 2) (RegionConfiguration 2 A) :=
  effectPOVM (plusEffect A hA) (plusEffect_bounds A hA).1 (plusEffect_bounds A hA).2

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

private theorem Q_entry (A : Finset (Vertex 3)) (hA : eligible A) (i j : Fin 4) :
    liftLocal A (Q A) (c i) (c j) =
      (if i = 2 ∧ j = 0 then (1 : ℂ) else 0) + (if i = 0 ∧ j = 2 then 1 else 0) -
        (if i = 3 ∧ j = 1 then 1 else 0) - (if i = 1 ∧ j = 3 then 1 else 0) := by
  have h02 : ∀ v : Vertex 3, v ≠ (1, 2) → v ≠ (1, 1) → c 0 v = c 2 v := by decide
  have h13 : ∀ v : Vertex 3, v ≠ (1, 2) → v ≠ (1, 1) → c 1 v = c 3 v := by decide
  have hnot (v : Vertex 3) (hv : v ∉ A) : v ≠ (1, 2) ∧ v ≠ (1, 1) := by
    constructor <;> intro hh <;> subst v
    · exact hv hA.1
    · exact hv hA.2.1
  have he02 : ∀ v, v ∉ A → c 0 v = c 2 v := fun v hv =>
    h02 v (hnot v hv).1 (hnot v hv).2
  have he13 : ∀ v, v ∉ A → c 1 v = c 3 v := fun v hv =>
    h13 v (hnot v hv).1 (hnot v hv).2
  change (if ∀ v, v ∉ A → c i v = c j v then (Q A) (r A i) (r A j) else 0) = _
  fin_cases i <;> fin_cases j <;>
    norm_num [Q, regionMatrix, Matrix.single_apply, (restriction_injective hA).eq_iff,
      he02, he13, fun v hv => (he02 v hv).symm, fun v hv => (he13 v hv).symm]
  · exact fun a b => he02 (a, b)
  · exact fun a b => he13 (a, b)
  · exact fun a b hv => (he02 (a, b) hv).symm
  · exact fun a b hv => (he13 (a, b) hv).symm

/-- The sparse matrix is Hermitian and earns actual opposite lifted expectations. -/
private theorem matrix_expectations (A : Finset (Vertex 3)) (hA : eligible A) :
    (regionMatrix A).IsHermitian ∧
    inner ℂ threeBoxClusterState
      (asMap (liftLocal A (regionMatrix A))
        threeBoxClusterState) = 1 ∧
    inner ℂ threeBoxClusterPartner
      (asMap (liftLocal A (regionMatrix A))
        threeBoxClusterPartner) = -1 := by
  refine ⟨Q_hermitian A, ?_, ?_⟩
  · rw [cluster_superposition]
    simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
      inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy, Q_entry A hA]
    norm_num [map_ofNat]
  · rw [threeBoxClusterPartner]
    simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
      inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy, Q_entry A hA]
    norm_num [map_ofNat]

/-- The POVM has exactly the two advertised positive, complementary effects. -/
private theorem effects (A : Finset (Vertex 3)) (hA : eligible A) :
    ((threeBoxClusterRegionReadout A hA).mats 0).mat = (1 / 2 : ℂ) • (1 + (regionMatrix A)) ∧
    ((threeBoxClusterRegionReadout A hA).mats 1).mat = (1 / 2 : ℂ) • (1 - (regionMatrix A)) := by
  exact ⟨rfl, minus_effect_matrix A hA⟩

private theorem born_pair (A : Finset (Vertex 3)) (hA : eligible A) (ρ : MState (d A)) :
    ((threeBoxClusterRegionReadout A hA).measure ρ 0 : ℝ) = (1 + ((Q A) * ρ.m).trace.re) / 2 ∧
    ((threeBoxClusterRegionReadout A hA).measure ρ 1 : ℝ) = (1 - ((Q A) * ρ.m).trace.re) / 2 := by
  have ht : ρ.m.trace.re = 1 := ρ.tr
  constructor
  · change ⟪(threeBoxClusterRegionReadout A hA).mats 0, ρ.M⟫ = _
    rw [HermitianMat.inner_eq_re_trace, (effects A hA).1]
    simp only [Matrix.smul_mul, Matrix.add_mul, one_mul, Matrix.trace_smul,
      Matrix.trace_add, smul_eq_mul]
    norm_num [Complex.mul_re, ht]
    ring
  · change ⟪(threeBoxClusterRegionReadout A hA).mats 1, ρ.M⟫ = _
    rw [HermitianMat.inner_eq_re_trace, (effects A hA).2]
    simp only [Matrix.smul_mul, Matrix.sub_mul, one_mul, Matrix.trace_smul,
      Matrix.trace_sub, smul_eq_mul]
    norm_num [Complex.mul_re, ht]
    ring

/-- Actual normalized Born laws perfectly distinguish the two fixed states. -/
theorem threeBoxClusterRegionReadout_perfect (A : Finset (Vertex 3))
    (hA : (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) :
    let ρ := reducedMState threeBoxClusterState threeBoxClusterState_norm
      A
    let σ := reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1
      A
    ((threeBoxClusterRegionReadout A hA).measure ρ 0 : ℝ) = 1 ∧
      ((threeBoxClusterRegionReadout A hA).measure ρ 1 : ℝ) = 0 ∧
      ((threeBoxClusterRegionReadout A hA).measure σ 0 : ℝ) = 0 ∧
      ((threeBoxClusterRegionReadout A hA).measure σ 1 : ℝ) = 1 ∧
      binarySuccess ρ σ (threeBoxClusterRegionReadout A hA) = 1 := by
  dsimp only
  have hp := born_pair A hA (reducedMState threeBoxClusterState threeBoxClusterState_norm A)
  have hm := born_pair A hA
    (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 A)
  simp only [reducedMState_matrix, ← inner_liftLocal_eq_trace_reducedDensity,
    (matrix_expectations A hA).2.1] at hp
  simp only [reducedMState_matrix, ← inner_liftLocal_eq_trace_reducedDensity,
    (matrix_expectations A hA).2.2] at hm
  norm_num at hp hm
  exact ⟨hp.1, hp.2, hm.1, hm.2, by simp [binarySuccess, hp.1, hm.2]⟩

/-- An actual perfect binary readout exists exactly on the classified regions. -/
theorem threeBoxCluster_perfect_region_readout_iff (A : Finset (Vertex 3)) :
    let ρ := reducedMState threeBoxClusterState threeBoxClusterState_norm A
    let σ := reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 A
    (∃ Λ : POVM (Fin 2) (RegionConfiguration 2 A),
      (Λ.measure ρ 0 : ℝ) = 1 ∧ (Λ.measure σ 1 : ℝ) = 1) ↔
      (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A) := by
  dsimp only
  constructor
  · rintro ⟨Λ, h0, h1⟩
    apply (threeBoxCluster_reducedDensity_ne_iff A).mp
    intro heq
    have hm : reducedMState threeBoxClusterState threeBoxClusterState_norm A =
        reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 A :=
      MState.ext_m heq
    have hs : binarySuccess
        (reducedMState threeBoxClusterState threeBoxClusterState_norm A)
        (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 A)
        Λ = 1 := by simp [binarySuccess, h0, h1]
    rw [← hm] at hs
    have hh := (identical_control
      (reducedMState threeBoxClusterState threeBoxClusterState_norm A)).2.2 Λ
    linarith
  · intro hA
    have hp := threeBoxClusterRegionReadout_perfect A hA
    exact ⟨threeBoxClusterRegionReadout A hA, hp.1, hp.2.2.2.1⟩

private abbrev FGH : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 1)}
private abbrev FGK : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 0)}
private abbrev seven : Finset (Vertex 3) := ({(0, 1), (0, 0)} : Finset (Vertex 3))ᶜ

-- The original minimal region is an actual instance of the parameterized POVM.
example : FGH.card = 3 ∧ binarySuccess
    (reducedMState threeBoxClusterState threeBoxClusterState_norm FGH)
    (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 FGH)
    (threeBoxClusterRegionReadout FGH (by decide)) = 1 :=
  ⟨by decide, (threeBoxClusterRegionReadout_perfect FGH (by decide)).2.2.2.2⟩

-- The other minimal region also has actual success one, not merely unequal matrices.
example : FGK.card = 3 ∧ binarySuccess
    (reducedMState threeBoxClusterState threeBoxClusterState_norm FGK)
    (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 FGK)
    (threeBoxClusterRegionReadout FGK (by decide)) = 1 :=
  ⟨by decide, (threeBoxClusterRegionReadout_perfect FGK (by decide)).2.2.2.2⟩

-- All spectator sites may be included without spoiling the actual readout.
example : binarySuccess
    (reducedMState threeBoxClusterState threeBoxClusterState_norm Finset.univ)
    (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 Finset.univ)
    (threeBoxClusterRegionReadout Finset.univ (by simp)) = 1 :=
  (threeBoxClusterRegionReadout_perfect Finset.univ (by simp)).2.2.2.2

-- Even with F/G and all spectators present, losing both H/K gives success one half.
example (Λ : POVM (Fin 2) (RegionConfiguration 2 seven)) : seven.card = 7 ∧
    binarySuccess (reducedMState threeBoxClusterState threeBoxClusterState_norm seven)
      (reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 seven)
      Λ = 1 / 2 := by
  have heq : reducedDensity threeBoxClusterState seven =
      reducedDensity threeBoxClusterPartner seven := by
    by_contra hn
    exact (by decide : ¬ eligible seven) ((threeBoxCluster_reducedDensity_ne_iff seven).mp hn)
  have hm : reducedMState threeBoxClusterState threeBoxClusterState_norm seven =
      reducedMState threeBoxClusterPartner threeBoxClusterPartner_norm_orthogonal.1 seven :=
    MState.ext_m heq
  refine ⟨by decide, ?_⟩
  rw [← hm]
  exact (identical_control
    (reducedMState threeBoxClusterState threeBoxClusterState_norm seven)).2.2 Λ

private def unused : d FGK := fun v => if v.val = (1, 1) then 1 else 0

-- On the unused FGK pattern 010, both effects give probability one half.
example :
    ((threeBoxClusterRegionReadout FGK (by decide)).measure
      (MState.pure (Ket.basis unused)) 0 : ℝ) = 1 / 2 ∧
    ((threeBoxClusterRegionReadout FGK (by decide)).measure
      (MState.pure (Ket.basis unused)) 1 : ℝ) = 1 / 2 := by
  have hu (i : Fin 4) : unused ≠ r FGK i := by fin_cases i <;> decide
  have hρ : (MState.pure (Ket.basis unused)).m = Matrix.single unused unused (1 : ℂ) := by
    ext x y
    rw [MState.pure_apply]
    simp only [Ket.apply, Ket.basis]
    by_cases hx : unused = x <;> by_cases hy : unused = y <;>
      simp [Matrix.single_apply, hx, hy]
  have hp := born_pair FGK (by decide) (MState.pure (Ket.basis unused))
  rw [hρ, Matrix.trace_mul_single] at hp
  simpa [Q, regionMatrix, Matrix.single_apply, hu, eq_comm] using hp

#check threeBoxClusterRegionReadout
#check threeBoxClusterRegionReadout_perfect
#check threeBoxCluster_perfect_region_readout_iff
assert_pure_kernel threeBoxClusterRegionReadout
assert_pure_kernel threeBoxClusterRegionReadout_perfect
assert_pure_kernel threeBoxCluster_perfect_region_readout_iff
#print axioms threeBoxClusterRegionReadout
#print axioms threeBoxClusterRegionReadout_perfect
#print axioms threeBoxCluster_perfect_region_readout_iff
end PhysProof.GridAreaLaw
