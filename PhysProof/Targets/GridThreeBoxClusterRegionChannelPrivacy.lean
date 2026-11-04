import PhysProof.Targets.GridThreeBoxClusterRegionDephasing
import PhysProof.Targets.GridThreeBoxClusterCoherentRegionReadout

/-!
# Replacement channels and classical readout of the fixed cluster encoding

The actual encoded regional channel is a replacement channel exactly on the
regions private for the entire coherent code. Its replacement state is the
actual coherent-plus marginal. On the intermediate regions, the constructed
coherent-label POVM recovers precisely the logical basis-dephased mixed input.

These are bundled channel equalities for all logical mixed states. The second
result does not recover an arbitrary logical qubit, and does not assert that
regional output matrices are diagonal in their computational coordinates.
No capacity or generic error-correction theorem is claimed. Private basis
calculations adapt RegionDephasing; the constant-ensemble calculation follows
FiniteQuantumPOVMDecoding.ensembleMean_const without importing that module.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState
open PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination
open PhysProof.QuantumDarwinism.FiniteQuantumRecordNondisturbance
open PhysProof.QuantumDarwinism.FiniteQuantumHolevoSaturation
open PhysProof.QuantumDarwinism.FiniteQuantumPOVMInformation

private def records (A : Finset (Vertex 3)) : Fin 2 → MState (RegionConfiguration 2 A) :=
  ![reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1 A,
    reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1 A]

private def basisState (i : Fin 2) : MState (Fin 2) :=
  MState.ofClassical (ProbDistribution.constant i)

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

private theorem classical_basis_measure (ρ : MState (Fin 2)) :
    MState.ofClassical (basisPOVM.measure ρ) = basisChannel ρ := by
  apply MState.ext_m
  ext i j
  rw [CPTPMap.mat_coe_eq_apply_mat, dephase_apply]
  change (if i = j then (basisPOVM.measure ρ i : ℂ) else 0) = _
  rw [basis_probability]
  by_cases h : i = j <;> simp [h]

private theorem noise_basis (A : Finset (Vertex 3))
    (hA : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)))
    (i : Fin 2) : threeBoxClusterRegionNoise A (basisState i) = records A i := by
  rw [threeBoxClusterRegionNoise_measure_prepare A hA]
  apply MState.ext_m
  ext x y
  rw [ensembleMean_apply]
  simp only [Fin.sum_univ_two, basis_probability]
  fin_cases i <;>
    simp [basisState, records, ← MState.mat_M, ProbDistribution.constant_eq,
      -HermitianMat.mat_apply]

private theorem mean_const {d : Type*} [Fintype d] [DecidableEq d]
    (p : ProbDistribution (Fin 2)) (σ : MState d) :
    ensembleMean p (fun _ => σ) = σ := by
  apply MState.ext_m
  ext x y
  rw [ensembleMean_apply, ← Finset.sum_mul, ← Complex.ofReal_sum, p.normalized,
    Complex.ofReal_one, one_mul]

private theorem records_eq_iff (A : Finset (Vertex 3)) :
    records A 0 = records A 1 ↔
      ¬ ((1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)) := by
  have h := threeBoxClusterCoherent_reducedDensity_ne_iff A
  constructor
  · intro he hC
    exact h.mpr hC (congrArg MState.m he)
  · intro hn
    apply MState.ext_m
    by_contra he
    exact hn (h.mp he)

/-- Exact all-mixed privacy, including the uniquely determined replacement output. -/
theorem threeBoxClusterRegionNoise_replacement_iff
    (A : Finset (Vertex 3)) (σ : MState (RegionConfiguration 2 A)) :
    threeBoxClusterRegionNoise A = CPTPMap.replacement σ ↔
      ¬ ((1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A)) ∧
        σ = reducedMState threeBoxClusterCoherentPlus
          threeBoxClusterCoherent_norm_orthogonal.1 A := by
  constructor
  · intro h
    have hd : threeBoxClusterRegionNoise A ∘ₘ basisChannel =
        threeBoxClusterRegionNoise A := by
      apply CPTPMap.funext
      intro ρ
      simp only [CPTPMap.compose_eq, h, CPTPMap.replacement_apply]
    have hn := (threeBoxClusterRegionNoise_dephasing_iff A).mp hd
    have h0 : records A 0 = σ := by
      rw [← noise_basis A hn 0, h, CPTPMap.replacement_apply]
    have h1 : records A 1 = σ := by
      rw [← noise_basis A hn 1, h, CPTPMap.replacement_apply]
    exact ⟨(records_eq_iff A).mp (h0.trans h1.symm), h0.symm⟩
  · rintro ⟨hn, rfl⟩
    have hE : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) := by
      tauto
    have hr := (records_eq_iff A).mpr hn
    apply CPTPMap.funext
    intro ρ
    rw [threeBoxClusterRegionNoise_measure_prepare A hE, CPTPMap.replacement_apply]
    change ensembleMean (basisPOVM.measure ρ) (records A) = records A 0
    have hc : records A = fun _ => records A 0 := by
      funext i
      fin_cases i
      · rfl
      · exact hr.symm
    rw [hc, mean_const]

/-- The constructed readout recovers exactly the logical basis-dephased mixed input. -/
theorem threeBoxClusterCoherentRegionReadout_channel
    (A : Finset (Vertex 3))
    (hC : (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A))
    (hnotE : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A))) :
    (threeBoxClusterCoherentRegionReadout A hC).measureDiscard ∘ₘ
      threeBoxClusterRegionNoise A = basisChannel := by
  apply CPTPMap.funext
  intro ρ
  rw [CPTPMap.compose_eq, POVM.measureDiscard_apply,
    threeBoxClusterRegionNoise_measure_prepare A hnotE, ← classical_basis_measure]
  congr 1
  apply ProbDistribution.ext
  intro i
  apply Subtype.ext
  rw [measure_mean_apply]
  have hp := threeBoxClusterCoherentRegionReadout_perfect A hC
  fin_cases i <;>
    simp [Fin.sum_univ_two, hp.1, hp.2.1, hp.2.2.1, hp.2.2.2.1]

-- Both maximal private six-site regions are actual replacement channels.
example :
    (threeBoxClusterRegionNoise ({(1, 2), (1, 1), (0, 1)}ᶜ : Finset (Vertex 3)) =
      CPTPMap.replacement (records ({(1, 2), (1, 1), (0, 1)}ᶜ) 0)) ∧
    (threeBoxClusterRegionNoise ({(1, 2), (1, 1), (0, 0)}ᶜ : Finset (Vertex 3)) =
      CPTPMap.replacement (records ({(1, 2), (1, 1), (0, 0)}ᶜ) 0)) := by
  constructor <;> exact (threeBoxClusterRegionNoise_replacement_iff _ _).mpr ⟨by decide, rfl⟩

-- F and HK retain the actual classical bit, and their two basis outputs differ.
example : ∀ A ∈ ({({(1, 2)} : Finset (Vertex 3)), {(0, 1), (0, 0)}} :
    Finset (Finset (Vertex 3))),
    ∃ hC : (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A),
      (threeBoxClusterCoherentRegionReadout A hC).measureDiscard ∘ₘ
        threeBoxClusterRegionNoise A = basisChannel ∧
      threeBoxClusterRegionNoise A (basisState 0) ≠
        threeBoxClusterRegionNoise A (basisState 1) := by
  intro A hA
  have hC : (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A) := by
    simp only [Finset.mem_insert, Finset.mem_singleton] at hA
    rcases hA with rfl | rfl <;> decide
  have hE : ¬ ((1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) := by
    simp only [Finset.mem_insert, Finset.mem_singleton] at hA
    rcases hA with rfl | rfl <;> decide
  refine ⟨hC, threeBoxClusterCoherentRegionReadout_channel A hC hE, ?_⟩
  rw [noise_basis A hE, noise_basis A hE]
  exact fun he => (records_eq_iff A).mp he hC

-- FGH recovers the whole mixed qubit and does not factor through basis dephasing.
example :
    threeBoxClusterRegionDecoder ({(1, 2), (1, 1), (0, 1)} : Finset (Vertex 3))
      (by decide) ∘ₘ threeBoxClusterRegionNoise {(1, 2), (1, 1), (0, 1)} = CPTPMap.id ∧
    threeBoxClusterRegionNoise ({(1, 2), (1, 1), (0, 1)} : Finset (Vertex 3)) ∘ₘ
      basisChannel ≠ threeBoxClusterRegionNoise {(1, 2), (1, 1), (0, 1)} := by
  constructor
  · simpa only [threeBoxClusterRegionNoise, CPTPMap.compose_assoc] using
      threeBoxClusterRegionDecoder_channel_identity
        ({(1, 2), (1, 1), (0, 1)} : Finset (Vertex 3)) (by decide)
  · intro he
    exact (threeBoxClusterRegionNoise_dephasing_iff _).mp he (by decide)

-- A nonreal full-rank mixed input loses its off-diagonal phase under the actual F readout.
example :
    let ρ := (xState ⟨1 / 2, by norm_num⟩).U_conj Qubit.S
    ρ.m 0 1 = -Complex.I / 4 ∧ ρ.m.det = (3 / 16 : ℂ) ∧
      (threeBoxClusterCoherentRegionReadout
        ({(1, 2)} : Finset (Vertex 3)) (by decide)).measureDiscard
        (threeBoxClusterRegionNoise {(1, 2)} ρ) = zState 0 := by
  dsimp only
  have hm : ((xState ⟨1 / 2, by norm_num⟩).U_conj Qubit.S).m =
      !![1 / 2, -Complex.I / 4; Complex.I / 4, 1 / 2] := by
    change Qubit.S.val * (xState _).m * Qubit.S.valᴴ = _
    rw [xState_matrix]
    matrix_expand [Qubit.S]
  refine ⟨by rw [hm]; rfl, ?_, ?_⟩
  · rw [hm]
    norm_num [Matrix.det_fin_two]
    ring_nf
    norm_num
  · have hc := congrArg (fun T : CPTPMap (Fin 2) (Fin 2) =>
      T ((xState ⟨1 / 2, by norm_num⟩).U_conj Qubit.S))
      (threeBoxClusterCoherentRegionReadout_channel ({(1, 2)} : Finset (Vertex 3))
        (by decide) (by decide))
    rw [CPTPMap.compose_eq] at hc
    rw [hc]
    apply MState.ext_m
    ext i j
    rw [CPTPMap.mat_coe_eq_apply_mat, dephase_apply, hm, zState_matrix]
    fin_cases i <;> fin_cases j <;> norm_num

#check threeBoxClusterRegionNoise_replacement_iff
#check threeBoxClusterCoherentRegionReadout_channel
assert_pure_kernel threeBoxClusterRegionNoise_replacement_iff
assert_pure_kernel threeBoxClusterCoherentRegionReadout_channel
#print axioms threeBoxClusterRegionNoise_replacement_iff
#print axioms threeBoxClusterCoherentRegionReadout_channel
end PhysProof.GridAreaLaw
