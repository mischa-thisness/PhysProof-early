import PhysProof.Targets.GridThreeBoxClusterRegionRecovery
import PhysProof.Targets.GridThreeBoxClusterPhaseLoss
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastPointerDephasing

/-!
# Actual regional dephasing of the coherent cluster encoding

Outside the exact recovery criterion, the encoded regional channel measures
only the logical computational label and prepares its actual regional state.
The channel factors through the existing basis dephaser exactly on those
regions. Its action on every joint input with a finite reference is separable,
including inputs that were entangled. Classical label information can remain.

The encoder and spectral calculations adapt the proved private helpers in
`GridThreeBoxClusterRegionRecovery`; no inaccessible private name is used.
The reference proof constructs an actual two-product convex decomposition,
including zero-probability blocks. It does not invoke an unimplemented
entanglement-breaking interface, a capacity theorem, or admitted `piProd`.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix Kronecker
namespace PhysProof.GridAreaLaw
open GridQuantumState
open PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination
open PhysProof.QuantumDarwinism.FiniteQuantumRecordNondisturbance
open PhysProof.QuantumDarwinism.FiniteQuantumHolevoSaturation
open PhysProof.QuantumDarwinism.FiniteQuantumPOVMInformation
open PhysProof.QuantumDarwinism.SpectrumBroadcastPointerDephasing

private def codeColumn (i : Fin 2) : State 3 2 :=
  if i = 0 then threeBoxClusterCoherentPlus else threeBoxClusterCoherentMinus
private def codeColumns : Matrix (Configuration 3 2) (Fin 2) ℂ :=
  fun x i => codeColumn i x
private def encodedKet (ψ : Ket (Fin 2)) : Ket (Configuration 3 2) where
  vec := fun x => threeBoxClusterLogicalState ψ x
  normalized' := by
    rw [← EuclideanSpace.norm_sq_eq, threeBoxClusterLogicalState_norm]
    norm_num

private theorem codeColumns_mulVec (ψ : Ket (Fin 2)) :
    codeColumns *ᵥ ψ.vec = (encodedKet ψ).vec := by
  ext x
  simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two, codeColumns, codeColumn,
    encodedKet, threeBoxClusterLogicalState, mul_comm]

private theorem encoder_pure (ψ : Ket (Fin 2)) :
    threeBoxClusterEncodingChannel (MState.pure ψ) = MState.pure (encodedKet ψ) := by
  apply MState.ext_m
  change (MatrixMap.of_kraus (fun _ : Unit => codeColumns)
    (fun _ : Unit => codeColumns)) (MState.pure ψ).m = _
  simp only [MatrixMap.of_kraus, Fintype.sum_unique, LinearMap.coe_mk, AddHom.coe_mk]
  change codeColumns * Matrix.vecMulVec ψ.vec (star ψ.vec) * codeColumns.conjTranspose =
    Matrix.vecMulVec (encodedKet ψ).vec (star (encodedKet ψ).vec)
  rw [Matrix.mul_vecMulVec, Matrix.vecMulVec_mul, ← Matrix.star_mulVec, codeColumns_mulVec]

private theorem erasure_pure (A : Finset (Vertex 3)) (ψ : Ket (Fin 2)) :
    threeBoxClusterRegionErasure A (MState.pure (encodedKet ψ)) =
      reducedMState (threeBoxClusterLogicalState ψ) (threeBoxClusterLogicalState_norm ψ) A := by
  rw [reducedMState_eq_traceRight]
  change (CPTPMap.ofEquiv (configurationEquiv A).symm
    (MState.pure (encodedKet ψ))).traceRight = _
  congr 1

/-- The actual logical encoding followed by erasure to the retained region. -/
def threeBoxClusterRegionNoise (A : Finset (Vertex 3)) :
    CPTPMap (Fin 2) (RegionConfiguration 2 A) :=
  threeBoxClusterRegionErasure A ∘ₘ threeBoxClusterEncodingChannel

private def records (A : Finset (Vertex 3)) : Fin 2 → MState (RegionConfiguration 2 A) :=
  ![reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A,
    reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 A]

private def prepareMap (A : Finset (Vertex 3)) :
    MatrixMap (Fin 2) (RegionConfiguration 2 A) ℂ where
  toFun X := X 0 0 • (records A 0).m + X 1 1 • (records A 1).m
  map_add' X Y := by simp only [Matrix.add_apply, add_smul]; abel
  map_smul' a X := by
    simp only [Matrix.smul_apply, smul_eq_mul, smul_add, smul_smul, RingHom.id_apply]

private theorem noise_pure (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)))
    (ψ : Ket (Fin 2)) :
    (threeBoxClusterRegionNoise A (MState.pure ψ)).m = prepareMap A (MState.pure ψ).m := by
  rw [threeBoxClusterRegionNoise, CPTPMap.compose_eq, encoder_pure, erasure_pure]
  change reducedDensity (ψ 0 • threeBoxClusterCoherentPlus +
    ψ 1 • threeBoxClusterCoherentMinus) A = _
  rw [threeBoxClusterCoherent_reducedDensity_dephased A hA]
  simp [prepareMap, records, MState.pure_apply, Complex.mul_conj,
    Complex.normSq_eq_norm_sq]

private theorem noise_matrix (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)))
    (ρ : MState (Fin 2)) : (threeBoxClusterRegionNoise A ρ).m = prepareMap A ρ.m := by
  obtain ⟨ψs, hρ⟩ := ρ.spectralDecomposition
  have hm : ρ.m = ∑ i, (ρ.spectrum i : ℝ) • (MState.pure (ψs i)).m := by
    simpa only [HermitianMat.mat_finset_sum, HermitianMat.mat_smul, MState.mat_M] using
      congrArg HermitianMat.mat hρ
  rw [CPTPMap.mat_coe_eq_apply_mat, hm, map_sum, map_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [LinearMap.map_smul_of_tower, LinearMap.map_smul_of_tower]
  exact congrArg (fun X => (ρ.spectrum i : ℝ) • X)
    (by simpa only [CPTPMap.mat_coe_eq_apply_mat] using noise_pure A hA (ψs i))

private theorem basis_probability (ρ : MState (Fin 2)) (i : Fin 2) :
    (basisPOVM.measure ρ i : ℂ) = ρ.m i i := by
  rw [measure_apply_trace]
  fin_cases i <;>
    simp [basisPOVM, effectPOVM, HermitianMat.diagonal_mat, HermitianMat.mat_one,
      HermitianMat.mat_sub, Matrix.trace, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.one_apply, -HermitianMat.mat_apply]

private theorem dephase_apply (X : Matrix (Fin 2) (Fin 2) ℂ) (i j : Fin 2) :
    basisChannel.map X i j = if i = j then X i j else 0 := by
  rw [basisChannel, ludersChannel_map]
  simp_rw [effectBranch_map]
  fin_cases i <;> fin_cases j <;>
    simp [basisPOVM, effectPOVM, HermitianMat.diagonal_mat, HermitianMat.mat_one,
      HermitianMat.mat_sub, Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply,
      -HermitianMat.mat_apply]

/-- Every mixed logical input has the actual Born-weighted measure-and-prepare output. -/
theorem threeBoxClusterRegionNoise_measure_prepare (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)))
    (ρ : MState (Fin 2)) :
    threeBoxClusterRegionNoise A ρ = ensembleMean (basisPOVM.measure ρ)
      ![reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A,
        reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1
          A] := by
  apply MState.ext_m
  rw [noise_matrix A hA, ensembleMean_matrix]
  simp only [Fin.sum_univ_two, basis_probability]
  rfl

/-- Exactly the nonrecoverable regions factor through logical basis dephasing. -/
theorem threeBoxClusterRegionNoise_dephasing_iff (A : Finset (Vertex 3)) :
    threeBoxClusterRegionNoise A ∘ₘ basisChannel = threeBoxClusterRegionNoise A ↔
      ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) := by
  constructor
  · intro h hA
    have hd : threeBoxClusterRegionDecoder A hA ∘ₘ threeBoxClusterRegionNoise A =
        CPTPMap.id := threeBoxClusterRegionDecoder_channel_identity A hA
    have he := congrArg (fun T => threeBoxClusterRegionDecoder A hA ∘ₘ T) h
    rw [← CPTPMap.compose_assoc, hd, CPTPMap.id_compose] at he
    have hf := congrArg (fun T : CPTPMap (Fin 2) (Fin 2) =>
      T (PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination.xState
        ⟨1 / 2, by norm_num⟩)) he
    exact overlapping_active_control.2 (by simpa only [CPTPMap.id_MState] using hf)
  · intro hA
    apply CPTPMap.funext
    intro ρ
    apply MState.ext_m
    rw [CPTPMap.compose_eq, noise_matrix A hA, noise_matrix A hA]
    change (basisChannel ρ).m 0 0 • (records A 0).m +
      (basisChannel ρ).m 1 1 • (records A 1).m = _
    simp only [CPTPMap.mat_coe_eq_apply_mat, dephase_apply, ite_true]
    rfl

private theorem dephase_reference {R : Type*} [Fintype R] [DecidableEq R]
    (ω : MState (Fin 2 × R)) :
    (basisChannel.prod (CPTPMap.id (dIn := R))) ω = pointerDephase ω := by
  apply MState.ext_m
  ext ⟨i,x⟩ ⟨j,y⟩
  rw [CPTPMap.mat_coe_eq_apply_mat, pointerDephase_apply]
  change (basisChannel.map.kron (CPTPMap.id (dIn := R)).map) ω.m (i,x) (j,y) = _
  rw [MatrixMap.kron_def]
  simp only [dephase_apply, CPTPMap.id_map, LinearMap.id_coe, id_eq]
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.single, mul_ite, ite_mul, ite_and]

private theorem product_compose {a b c R : Type*}
    [Fintype a] [Fintype b] [Fintype c] [Fintype R]
    [DecidableEq a] [DecidableEq b] [DecidableEq R]
    (T : CPTPMap b c) (U : CPTPMap a b) :
    (T.prod (CPTPMap.id (dIn := R))) ∘ₘ (U.prod (CPTPMap.id (dIn := R))) =
      (T ∘ₘ U).prod (CPTPMap.id (dIn := R)) := by
  classical
  apply CPTPMap.ext
  dsimp only [CPTPMap.compose, CPTPMap.prod, CPTPMap.id, HPMap.map]
  rw [← MatrixMap.kron_comp_distrib]
  rfl

private theorem binary_mixture_separable {d R : Type*}
    [Fintype d] [DecidableEq d] [Fintype R] [DecidableEq R]
    (σ : Fin 2 → MState d) (τ : Fin 2 → MState R) (w : ProbDistribution (Fin 2))
    (ρ : MState (d × R))
    (hρ : ρ.M = ∑ i, (w i : ℝ) • ((σ i).prod (τ i)).M) : ρ.IsSeparable := by
  classical
  let z : Fin 2 → MState d × MState R := fun i => (σ i, τ i)
  by_cases hz : z 0 = z 1
  · have hs : σ 0 = σ 1 := congrArg Prod.fst hz
    have ht : τ 0 = τ 1 := congrArg Prod.snd hz
    have hw : (w 0 : ℝ) + (w 1 : ℝ) = 1 := by
      simpa only [Fin.sum_univ_two] using w.normalized
    have he : ρ = (σ 1).prod (τ 1) := by
      apply MState.ext
      rw [hρ, Fin.sum_univ_two, hs, ht, ← add_smul, hw, one_smul]
    rw [he]
    exact MState.IsSeparable_prod _ _
  · let S : Finset (MState d × MState R) := {z 0, z 1}
    let f : Fin 2 → S := fun i => ⟨z i, by fin_cases i <;> simp [S]⟩
    have hf : Function.Bijective f := by
      constructor
      · intro i j hij
        have he : z i = z j := congrArg Subtype.val hij
        fin_cases i <;> fin_cases j <;> simp_all
      · intro x
        have hx := x.property
        simp only [S, Finset.mem_insert, Finset.mem_singleton] at hx
        rcases hx with hx | hx
        · exact ⟨0, Subtype.ext hx.symm⟩
        · exact ⟨1, Subtype.ext hx.symm⟩
    let e : Fin 2 ≃ S := Equiv.ofBijective f hf
    refine ⟨S, w.relabel e.symm, ?_⟩
    rw [← e.sum_comp]
    rw [hρ]
    apply Finset.sum_congr rfl
    intro i _
    change (w i : ℝ) • ((σ i).prod (τ i)).M =
      (w (e.symm (e i)) : ℝ) • ((σ i).prod (τ i)).M
    rw [e.symm_apply_apply]

private theorem reference_mixture {R : Type*} [Fintype R] [DecidableEq R]
    (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)))
    (ω : MState (Fin 2 × R)) :
    (((threeBoxClusterRegionNoise A).prod (CPTPMap.id (dIn := R))) ω).M =
      ∑ i, (pointerPrior ω i : ℝ) •
        ((threeBoxClusterRegionNoise A (MState.ofClassical (ProbDistribution.constant i))).prod
          (pointerConditional ω i)).M := by
  have hf := (threeBoxClusterRegionNoise_dephasing_iff A).mpr hA
  have hω : ((threeBoxClusterRegionNoise A).prod (CPTPMap.id (dIn := R))) ω =
      ((threeBoxClusterRegionNoise A).prod (CPTPMap.id (dIn := R))) (pointerDephase ω) := by
    rw [← dephase_reference, ← CPTPMap.compose_eq, product_compose, hf]
  rw [hω, pointerDephase_eq_cq]
  apply HermitianMat.ext
  change ((threeBoxClusterRegionNoise A).prod (CPTPMap.id (dIn := R))).map
    (∑ i, (pointerPrior ω i : ℝ) •
      ((MState.ofClassical (ProbDistribution.constant i)).prod (pointerConditional ω i)).M).mat = _
  rw [HermitianMat.mat_finset_sum, map_sum, HermitianMat.mat_finset_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [HermitianMat.mat_smul, LinearMap.map_smul_of_tower, HermitianMat.mat_smul]
  congr 1
  change ((threeBoxClusterRegionNoise A).map.kron (CPTPMap.id (dIn := R)).map)
    ((MState.ofClassical (ProbDistribution.constant i)).m ⊗ₖ (pointerConditional ω i).m) = _
  rw [MatrixMap.kron_map_of_kron_state]
  rfl

/-- Every joint input loses entanglement with its reference outside the recovery criterion. -/
theorem threeBoxClusterRegionNoise_reference_separable (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)))
    {R : Type*} [Fintype R] [DecidableEq R] (ω : MState (Fin 2 × R)) :
    (((threeBoxClusterRegionNoise A).prod (CPTPMap.id (dIn := R))) ω).IsSeparable :=
  binary_mixture_separable
    (fun i => threeBoxClusterRegionNoise A (MState.ofClassical (ProbDistribution.constant i)))
    (pointerConditional ω) (pointerPrior ω) _ (reference_mixture A hA ω)

-- The input is genuinely entangled; even retaining eight sites yields separable output here.
example : ¬ (MState.pure (Ket.MES (Fin 2))).IsSeparable ∧
    (((threeBoxClusterRegionNoise ({(1, 2)}ᶜ : Finset (Vertex 3))).prod
      (CPTPMap.id (dIn := Fin 2))) (MState.pure (Ket.MES (Fin 2)))).IsSeparable := by
  refine ⟨?_, threeBoxClusterRegionNoise_reference_separable _ (by decide) _⟩
  rw [MState.pure_separable_iff_IsProd]
  exact Ket.MES_isEntangled

-- Losing phase does not erase the distinguishable coherent computational labels on F.
example :
    threeBoxClusterRegionNoise {(1, 2)} ∘ₘ basisChannel =
      threeBoxClusterRegionNoise {(1, 2)} ∧
    reducedDensity threeBoxClusterCoherentPlus {(1, 2)} ≠
      reducedDensity threeBoxClusterCoherentMinus {(1, 2)} :=
  ⟨(threeBoxClusterRegionNoise_dephasing_iff _).mpr (by decide),
    (threeBoxClusterCoherent_reducedDensity_ne_iff _).mpr (by decide)⟩

-- Empty and recoverable FGH regions exercise opposite factorization endpoints.
example :
    threeBoxClusterRegionNoise ∅ ∘ₘ basisChannel = threeBoxClusterRegionNoise ∅ ∧
    threeBoxClusterRegionNoise {(1, 2), (1, 1), (0, 1)} ∘ₘ basisChannel ≠
      threeBoxClusterRegionNoise {(1, 2), (1, 1), (0, 1)} := by
  constructor
  · exact (threeBoxClusterRegionNoise_dephasing_iff _).mpr (by decide)
  · intro h
    exact ((threeBoxClusterRegionNoise_dephasing_iff _).mp h) (by decide)

-- A genuine zero-weight block is included; its arbitrary reference remains a product output.
example {R : Type*} [Fintype R] [DecidableEq R] (τ : MState R) :
    (pointerPrior
      ((MState.ofClassical (ProbDistribution.constant (0 : Fin 2))).prod τ) 1 : ℝ) = 0 ∧
    (((threeBoxClusterRegionNoise {(1, 2)}).prod (CPTPMap.id (dIn := R)))
      ((MState.ofClassical (ProbDistribution.constant (0 : Fin 2))).prod τ)) =
    (threeBoxClusterRegionNoise {(1, 2)}
      (MState.ofClassical (ProbDistribution.constant (0 : Fin 2)))).prod τ := by
  constructor
  · rw [← principalBlock_trace]
    change (∑ x : R, (MState.ofClassical (ProbDistribution.constant (0 : Fin 2))).m 1 1 *
      τ.m x x).re = 0
    norm_num [MState.m, MState.ofClassical, ProbDistribution.constant,
      HermitianMat.diagonal, Matrix.diagonal]
  · apply MState.ext_m
    rw [CPTPMap.mat_coe_eq_apply_mat]
    change ((threeBoxClusterRegionNoise {(1, 2)}).map.kron
      (CPTPMap.id (dIn := R)).map) (_ ⊗ₖ _) = _
    rw [MatrixMap.kron_map_of_kron_state]
    rfl

#check threeBoxClusterRegionNoise
#check threeBoxClusterRegionNoise_measure_prepare
#check threeBoxClusterRegionNoise_dephasing_iff
#check threeBoxClusterRegionNoise_reference_separable
assert_pure_kernel threeBoxClusterRegionNoise
assert_pure_kernel threeBoxClusterRegionNoise_measure_prepare
assert_pure_kernel threeBoxClusterRegionNoise_dephasing_iff
assert_pure_kernel threeBoxClusterRegionNoise_reference_separable
#print axioms threeBoxClusterRegionNoise
#print axioms threeBoxClusterRegionNoise_measure_prepare
#print axioms threeBoxClusterRegionNoise_dephasing_iff
#print axioms threeBoxClusterRegionNoise_reference_separable
end PhysProof.GridAreaLaw
