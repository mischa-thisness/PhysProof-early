import PhysProof.Targets.GridThreeBoxClusterDecoder

/-!
# Mixed and reference recovery for the fixed cluster encoding

The actual coherent cluster pair supplies the two columns of a single-Kraus
encoding channel. A second actual channel erases the complement of FGH. The
previous pure-input decoder, combined with the proved spectral decomposition
of density matrices, earns equality of their composite with the identity
channel. The binary product-channel identity then recovers every joint state
with an arbitrary finite reference, including entangled inputs.

This is a fixed encoding and retained triple. No all-region classification,
nearest-neighbor depth, generic privacy-to-recovery principle, or admitted
`piProd`/general Kraus-existence construction is used.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState

private abbrev S : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 1)}
private def column (i : Fin 2) : State 3 2 :=
  if i = 0 then threeBoxClusterCoherentPlus else threeBoxClusterCoherentMinus
private def encodingMatrix : Matrix (Configuration 3 2) (Fin 2) ℂ :=
  fun x i => column i x

private theorem encoding_isometry : encodingMatrix.conjTranspose * encodingMatrix = 1 := by
  have hgram (i j : Fin 2) :
      (encodingMatrix.conjTranspose * encodingMatrix) i j = inner ℂ (column i) (column j) := by
    simp [encodingMatrix, Matrix.mul_apply, Matrix.conjTranspose_apply,
      EuclideanSpace.inner_eq_star_dotProduct, dotProduct, mul_comm]
  have hrev : inner ℂ threeBoxClusterCoherentMinus threeBoxClusterCoherentPlus = 0 := by
    rw [← inner_conj_symm, threeBoxClusterCoherent_norm_orthogonal.2.2]
    simp
  ext i j
  rw [hgram]
  fin_cases i <;> fin_cases j <;>
    simp [column, inner_self_eq_norm_sq_to_K,
      threeBoxClusterCoherent_norm_orthogonal.1,
      threeBoxClusterCoherent_norm_orthogonal.2.1,
      threeBoxClusterCoherent_norm_orthogonal.2.2, hrev]

/-- The actual coherent cluster encoding, as a trace-preserving single-Kraus channel. -/
def threeBoxClusterEncodingChannel : CPTPMap (Fin 2) (Configuration 3 2) :=
  CPTPMap.of_kraus_CPTPMap (fun _ : Unit => encodingMatrix)
    (by simpa using encoding_isometry)

/-- Actual erasure of all sites outside the fixed FGH triple. -/
def threeBoxClusterFGHErasure :
    CPTPMap (Configuration 3 2)
      (RegionConfiguration 2 ({(1, 2), (1, 1), (0, 1)} : Finset (Vertex 3))) :=
  CPTPMap.traceRight ∘ₘ CPTPMap.ofEquiv (configurationEquiv S).symm

private def logicalKet (ψ : Ket (Fin 2)) : Ket (Configuration 3 2) where
  vec := fun x => threeBoxClusterLogicalState ψ x
  normalized' := by
    rw [← EuclideanSpace.norm_sq_eq, threeBoxClusterLogicalState_norm]
    norm_num

private theorem encoding_mulVec (ψ : Ket (Fin 2)) :
    encodingMatrix *ᵥ ψ.vec = (logicalKet ψ).vec := by
  ext x
  simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two, encodingMatrix, column,
    logicalKet, threeBoxClusterLogicalState, mul_comm]

private theorem encoding_pure (ψ : Ket (Fin 2)) :
    threeBoxClusterEncodingChannel (MState.pure ψ) = MState.pure (logicalKet ψ) := by
  apply MState.ext_m
  change (MatrixMap.of_kraus (fun _ : Unit => encodingMatrix)
    (fun _ : Unit => encodingMatrix)) (MState.pure ψ).m = _
  simp only [MatrixMap.of_kraus, Fintype.sum_unique, LinearMap.coe_mk, AddHom.coe_mk]
  change encodingMatrix * Matrix.vecMulVec ψ.vec (star ψ.vec) * encodingMatrix.conjTranspose =
    Matrix.vecMulVec (logicalKet ψ).vec (star (logicalKet ψ).vec)
  rw [Matrix.mul_vecMulVec, Matrix.vecMulVec_mul, ← Matrix.star_mulVec, encoding_mulVec]

private theorem erasure_pure (ψ : Ket (Fin 2)) :
    threeBoxClusterFGHErasure (MState.pure (logicalKet ψ)) =
      reducedMState (threeBoxClusterLogicalState ψ) (threeBoxClusterLogicalState_norm ψ) S := by
  rw [reducedMState_eq_traceRight]
  change (CPTPMap.ofEquiv (configurationEquiv S).symm
    (MState.pure (logicalKet ψ))).traceRight = _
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

/-- The explicit encode, erase, decode composite is the identity on all density matrices. -/
theorem threeBoxClusterDecoder_channel_identity :
    threeBoxClusterDecoder ∘ₘ threeBoxClusterFGHErasure ∘ₘ threeBoxClusterEncodingChannel =
      CPTPMap.id := by
  apply channel_eq_id_of_pure
  intro ψ
  simp only [CPTPMap.compose_eq, encoding_pure, erasure_pure]
  exact threeBoxClusterDecoder_recovers ψ

private theorem product_compose {a b c R : Type*}
    [Fintype a] [Fintype b] [Fintype c] [Fintype R]
    [DecidableEq a] [DecidableEq b] [DecidableEq R]
    (T : CPTPMap b c) (U : CPTPMap a b) :
    (T.prod (CPTPMap.id (dIn := R))) ∘ₘ (U.prod CPTPMap.id) =
      (T ∘ₘ U).prod CPTPMap.id := by
  classical
  apply CPTPMap.ext
  dsimp only [CPTPMap.compose, CPTPMap.prod, CPTPMap.id, HPMap.map]
  rw [← MatrixMap.kron_comp_distrib]
  rfl

/-- The three actual channels preserve every joint state with a finite reference. -/
theorem threeBoxClusterDecoder_reference_recovery {R : Type*} [Fintype R] [DecidableEq R]
    (ω : MState (Fin 2 × R)) :
    (threeBoxClusterDecoder.prod (CPTPMap.id (dIn := R)))
      ((threeBoxClusterFGHErasure.prod (CPTPMap.id (dIn := R)))
        ((threeBoxClusterEncodingChannel.prod (CPTPMap.id (dIn := R))) ω)) = ω := by
  change ((threeBoxClusterDecoder.prod (CPTPMap.id (dIn := R))) ∘ₘ
    (threeBoxClusterFGHErasure.prod (CPTPMap.id (dIn := R))) ∘ₘ
    (threeBoxClusterEncodingChannel.prod (CPTPMap.id (dIn := R)))) ω = ω
  rw [product_compose, product_compose, threeBoxClusterDecoder_channel_identity]
  have hid : (CPTPMap.id (dIn := Fin 2)).prod (CPTPMap.id (dIn := R)) = CPTPMap.id := by
    apply CPTPMap.ext
    exact MatrixMap.kron_id_id
  rw [hid, CPTPMap.id_MState]

-- A genuinely mixed logical density is recovered by the same three channels.
example : threeBoxClusterDecoder
    (threeBoxClusterFGHErasure
      (threeBoxClusterEncodingChannel (MState.uniform : MState (Fin 2)))) = MState.uniform := by
  exact congrArg (fun T : CPTPMap (Fin 2) (Fin 2) => T MState.uniform)
    threeBoxClusterDecoder_channel_identity

-- Both computational basis inputs use the actual encoding and erasure maps.
example (i : Fin 2) : threeBoxClusterDecoder
    (threeBoxClusterFGHErasure (threeBoxClusterEncodingChannel (MState.pure (Ket.basis i)))) =
      MState.pure (Ket.basis i) := by
  exact congrArg (fun T : CPTPMap (Fin 2) (Fin 2) => T (MState.pure (Ket.basis i)))
    threeBoxClusterDecoder_channel_identity

private def imaginaryKet : Ket (Fin 2) where
  vec := ![(Real.sqrt (1 / 2 : ℝ) : ℂ), (Real.sqrt (1 / 2 : ℝ) : ℂ) * Complex.I]
  normalized' := by
    norm_num [Fin.sum_univ_two, Complex.norm_real, Real.norm_eq_abs]

-- A nonreal off-diagonal is retained, beyond merely recovering basis populations.
example : threeBoxClusterDecoder
    (threeBoxClusterFGHErasure (threeBoxClusterEncodingChannel (MState.pure imaginaryKet))) =
      MState.pure imaginaryKet := by
  exact congrArg (fun T : CPTPMap (Fin 2) (Fin 2) => T (MState.pure imaginaryKet))
    threeBoxClusterDecoder_channel_identity

-- The reference theorem applies to an actually entangled joint input.
example : (Ket.MES (Fin 2)).IsEntangled ∧
    (threeBoxClusterDecoder.prod (CPTPMap.id (dIn := Fin 2)))
      ((threeBoxClusterFGHErasure.prod (CPTPMap.id (dIn := Fin 2)))
        ((threeBoxClusterEncodingChannel.prod (CPTPMap.id (dIn := Fin 2)))
          (MState.pure (Ket.MES (Fin 2))))) = MState.pure (Ket.MES (Fin 2)) :=
  ⟨Ket.MES_isEntangled, threeBoxClusterDecoder_reference_recovery _⟩

#check threeBoxClusterEncodingChannel
#check threeBoxClusterFGHErasure
#check threeBoxClusterDecoder_channel_identity
#check threeBoxClusterDecoder_reference_recovery
assert_pure_kernel threeBoxClusterEncodingChannel
assert_pure_kernel threeBoxClusterFGHErasure
assert_pure_kernel threeBoxClusterDecoder_channel_identity
assert_pure_kernel threeBoxClusterDecoder_reference_recovery
#print axioms threeBoxClusterEncodingChannel
#print axioms threeBoxClusterFGHErasure
#print axioms threeBoxClusterDecoder_channel_identity
#print axioms threeBoxClusterDecoder_reference_recovery
end PhysProof.GridAreaLaw
