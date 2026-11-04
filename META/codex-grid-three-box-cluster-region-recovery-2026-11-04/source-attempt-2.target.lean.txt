import PhysProof.Targets.GridThreeBoxClusterRegionDecoder
import PhysProof.Targets.GridThreeBoxClusterMixedRecovery
import PhysProof.Targets.GridThreeBoxClusterCodePrivacy

/-!
# Regional recovery and complementary privacy for the actual cluster code

Every region containing F, G, and at least one of H or K has one constructed
channel that recovers all logical density matrices, including their joint
states with an arbitrary finite reference. The erasure channel below is the
actual configuration reindexing and partial trace, and the encoder is the
existing single-Kraus map with the coherent cluster vectors as its columns.

For this fixed code, existence of a correction channel is equivalent to the
exact scaled marginal identity on the complementary region for every complex
code vector. This is an earned finite-code equivalence, not a general
privacy-to-recovery principle, circuit-depth bound, or approximate statement.

The private encoder, spectral, and product-channel calculations adapt the
proved helpers in `GridThreeBoxClusterMixedRecovery`. They are restated with
local names because the predecessor helpers are private; no private name is
accessed and no assumed pure-state encoding identity is introduced.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState
open PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination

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

/-- Actual erasure of the complement of any retained region. -/
def threeBoxClusterRegionErasure (A : Finset (Vertex 3)) :
    CPTPMap (Configuration 3 2) (RegionConfiguration 2 A) :=
  CPTPMap.traceRight ∘ₘ CPTPMap.ofEquiv (configurationEquiv A).symm

private theorem region_erasure_pure (A : Finset (Vertex 3)) (ψ : Ket (Fin 2)) :
    threeBoxClusterRegionErasure A (MState.pure (encodedKet ψ)) =
      reducedMState (threeBoxClusterLogicalState ψ) (threeBoxClusterLogicalState_norm ψ) A := by
  rw [reducedMState_eq_traceRight]
  change (CPTPMap.ofEquiv (configurationEquiv A).symm
    (MState.pure (encodedKet ψ))).traceRight = _
  congr 1

private theorem channel_eq_id_of_pure (T : CPTPMap (Fin 2) (Fin 2))
    (hT : ∀ ψ : Ket (Fin 2), T (MState.pure ψ) = MState.pure ψ) : T = CPTPMap.id := by
  apply CPTPMap.funext
  intro ρ
  rw [CPTPMap.id_MState]
  apply MState.ext
  change T.toHPMap ρ.M = ρ.M
  obtain ⟨ψs, hρ⟩ := ρ.spectralDecomposition
  calc
    T.toHPMap ρ.M = T.toHPMap (∑ i, (ρ.spectrum i : ℝ) • (MState.pure (ψs i)).M) :=
      congrArg T.toHPMap hρ
    _ = ∑ i, (ρ.spectrum i : ℝ) • T.toHPMap (MState.pure (ψs i)).M := by
      simp only [map_sum, map_smul]
    _ = ∑ i, (ρ.spectrum i : ℝ) • (MState.pure (ψs i)).M := by
      apply Finset.sum_congr rfl
      intro i _
      exact congrArg (fun M : HermitianMat (Fin 2) ℂ => (ρ.spectrum i : ℝ) • M)
        (congrArg MState.M (hT (ψs i)))
    _ = ρ.M := hρ.symm

/-- One constructed regional decoder corrects the actual erasure channel on every density. -/
theorem threeBoxClusterRegionDecoder_channel_identity (A : Finset (Vertex 3))
    (hA : (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) :
    threeBoxClusterRegionDecoder A hA ∘ₘ threeBoxClusterRegionErasure A ∘ₘ
      threeBoxClusterEncodingChannel = CPTPMap.id := by
  apply channel_eq_id_of_pure
  intro ψ
  simp only [CPTPMap.compose_eq, encoder_pure, region_erasure_pure]
  exact threeBoxClusterRegionDecoder_recovers A hA ψ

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

/-- The same regional decoder preserves every joint input with any finite reference. -/
theorem threeBoxClusterRegionDecoder_reference_recovery (A : Finset (Vertex 3))
    (hA : (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A))
    {R : Type*} [Fintype R] [DecidableEq R] (ω : MState (Fin 2 × R)) :
    ((threeBoxClusterRegionDecoder A hA).prod (CPTPMap.id (dIn := R)))
      (((threeBoxClusterRegionErasure A).prod (CPTPMap.id (dIn := R)))
        ((threeBoxClusterEncodingChannel.prod (CPTPMap.id (dIn := R))) ω)) = ω := by
  change (((threeBoxClusterRegionDecoder A hA).prod (CPTPMap.id (dIn := R))) ∘ₘ
    ((threeBoxClusterRegionErasure A).prod (CPTPMap.id (dIn := R))) ∘ₘ
    (threeBoxClusterEncodingChannel.prod (CPTPMap.id (dIn := R)))) ω = ω
  rw [product_compose, product_compose, threeBoxClusterRegionDecoder_channel_identity]
  have hid : (CPTPMap.id (dIn := Fin 2)).prod (CPTPMap.id (dIn := R)) = CPTPMap.id := by
    apply CPTPMap.ext
    exact MatrixMap.kron_id_id
  rw [hid, CPTPMap.id_MState]

private theorem correction_iff_eligible (A : Finset (Vertex 3)) :
    (∃ D : CPTPMap (RegionConfiguration 2 A) (Fin 2),
      D ∘ₘ threeBoxClusterRegionErasure A ∘ₘ threeBoxClusterEncodingChannel = CPTPMap.id) ↔
      (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A) := by
  constructor
  · rintro ⟨D, hD⟩
    apply (threeBoxCluster_region_decoder_exists_iff A).mp
    refine ⟨D, ?_⟩
    intro ψ
    have hp := congrArg (fun T : CPTPMap (Fin 2) (Fin 2) => T (MState.pure ψ)) hD
    simpa only [CPTPMap.compose_eq, encoder_pure, region_erasure_pure,
      CPTPMap.id_MState] using hp
  · intro hA
    exact ⟨threeBoxClusterRegionDecoder A hA,
      threeBoxClusterRegionDecoder_channel_identity A hA⟩

/-- For this actual code, correction on A is equivalent to scaled privacy on its complement. -/
theorem threeBoxCluster_region_correction_iff_complement_private (A : Finset (Vertex 3)) :
    (∃ D : CPTPMap (RegionConfiguration 2 A) (Fin 2),
      D ∘ₘ threeBoxClusterRegionErasure A ∘ₘ threeBoxClusterEncodingChannel = CPTPMap.id) ↔
    (∀ α β : ℂ,
      reducedDensity (α • threeBoxClusterCoherentPlus + β • threeBoxClusterCoherentMinus) Aᶜ =
        ((‖α‖ ^ 2 + ‖β‖ ^ 2 : ℝ) : ℂ) • reducedDensity threeBoxClusterCoherentPlus Aᶜ) := by
  rw [correction_iff_eligible, threeBoxClusterCoherent_code_private_iff]
  simp only [Finset.mem_compl]
  tauto

private abbrev FGH : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 1)}
private abbrev FGK : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 0)}

-- The mirror branch on FGK preserves a genuinely entangled reference input.
example : (Ket.MES (Fin 2)).IsEntangled ∧
    ((threeBoxClusterRegionDecoder FGK (by decide)).prod (CPTPMap.id (dIn := Fin 2)))
      (((threeBoxClusterRegionErasure FGK).prod (CPTPMap.id (dIn := Fin 2)))
        ((threeBoxClusterEncodingChannel.prod (CPTPMap.id (dIn := Fin 2)))
          (MState.pure (Ket.MES (Fin 2))))) = MState.pure (Ket.MES (Fin 2)) :=
  ⟨Ket.MES_isEntangled,
    threeBoxClusterRegionDecoder_reference_recovery FGK (by decide) (R := Fin 2) _⟩

-- The retained region recovers a mixed state but is not itself private: the complement matters.
example :
    threeBoxClusterRegionDecoder FGH (by decide)
      (threeBoxClusterRegionErasure FGH
        (threeBoxClusterEncodingChannel (MState.uniform : MState (Fin 2)))) = MState.uniform ∧
    ¬ (∀ α β : ℂ,
      reducedDensity (α • threeBoxClusterCoherentPlus + β • threeBoxClusterCoherentMinus) FGH =
        ((‖α‖ ^ 2 + ‖β‖ ^ 2 : ℝ) : ℂ) • reducedDensity threeBoxClusterCoherentPlus FGH) := by
  constructor
  · exact congrArg (fun T : CPTPMap (Fin 2) (Fin 2) => T MState.uniform)
      (threeBoxClusterRegionDecoder_channel_identity FGH (by decide))
  · rw [threeBoxClusterCoherent_code_private_iff]
    decide

-- Perfect classical discrimination of the coherent pair on F is not universal correction.
example :
    binarySuccess
      (reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1
        ({(1, 2)} : Finset (Vertex 3)))
      (reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1
        ({(1, 2)} : Finset (Vertex 3))) threeBoxClusterCoherentReadout = 1 ∧
    ¬ ∃ D : CPTPMap (RegionConfiguration 2 ({(1, 2)} : Finset (Vertex 3))) (Fin 2),
      D ∘ₘ threeBoxClusterRegionErasure {(1, 2)} ∘ₘ threeBoxClusterEncodingChannel =
        CPTPMap.id := by
  refine ⟨threeBoxClusterCoherentReadout_perfect.2.2.2.2, ?_⟩
  rw [correction_iff_eligible]
  decide

-- Empty and full retained regions exercise the two correction endpoints.
example :
    (¬ ∃ D : CPTPMap (RegionConfiguration 2 (∅ : Finset (Vertex 3))) (Fin 2),
      D ∘ₘ threeBoxClusterRegionErasure ∅ ∘ₘ threeBoxClusterEncodingChannel = CPTPMap.id) ∧
    (∃ D : CPTPMap (RegionConfiguration 2 (Finset.univ : Finset (Vertex 3))) (Fin 2),
      D ∘ₘ threeBoxClusterRegionErasure Finset.univ ∘ₘ threeBoxClusterEncodingChannel =
        CPTPMap.id) := by
  simp only [correction_iff_eligible]
  decide

#check threeBoxClusterRegionErasure
#check threeBoxClusterRegionDecoder_channel_identity
#check threeBoxClusterRegionDecoder_reference_recovery
#check threeBoxCluster_region_correction_iff_complement_private
assert_pure_kernel threeBoxClusterRegionErasure
assert_pure_kernel threeBoxClusterRegionDecoder_channel_identity
assert_pure_kernel threeBoxClusterRegionDecoder_reference_recovery
assert_pure_kernel threeBoxCluster_region_correction_iff_complement_private
#print axioms threeBoxClusterRegionErasure
#print axioms threeBoxClusterRegionDecoder_channel_identity
#print axioms threeBoxClusterRegionDecoder_reference_recovery
#print axioms threeBoxCluster_region_correction_iff_complement_private
end PhysProof.GridAreaLaw
