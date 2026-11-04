import PhysProof.Targets.GridThreeBoxClusterDecoder
import PhysProof.Targets.GridThreeBoxClusterRegionClassification
import PhysProof.Targets.GridThreeBoxClusterCoherentReadout
import PhysProof.Physics.Quantum.GridPureRegion

/-!
# Exactly which regions recover the fixed cluster encoding

One actual CPTP map per retained region recovers every normalized logical ket
exactly when the region contains F, G and at least one of H or K. Restriction
to a contained triple is an actual partial trace. Swapping H and K preserves
every encoded branch, so the existing FGH decoder also handles FGK after an
earned relabeling of the actual marginal. Its decoding Gram proof is reused.

Necessity uses the original cluster/partner as encoded logical plus/minus:
outside the criterion their reductions agree, but their logical outputs do
not. The channel is chosen before the unknown logical input. This concerns
this fixed pure-state encoding; no mixed/reference-input, circuit-depth or
general quantum-error-correction theorem is asserted.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState QuantumDarwinism.FiniteQuantumRecordDiscrimination

private abbrev SH : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 1)}
private abbrev SK : Finset (Vertex 3) := {(1, 2), (1, 1), (0, 0)}
private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private def r : ℂ := (Real.sqrt (1 / 2 : ℝ) : ℂ)

private def restrictChannel {L q : ℕ} {S A : Finset (Vertex L)} (hSA : S ⊆ A) :
    CPTPMap (RegionConfiguration q A) (RegionConfiguration q S) :=
  CPTPMap.traceRight ∘ₘ CPTPMap.ofEquiv
    (regionPartitionEquiv S (A \ S) A Finset.disjoint_sdiff
      (Finset.union_sdiff_of_subset hSA)).symm

private theorem restrictChannel_apply {L q : ℕ} {S A : Finset (Vertex L)}
    (hSA : S ⊆ A) (Ω : State L q) (hΩ : ‖Ω‖ = 1) :
    restrictChannel hSA (reducedMState Ω hΩ A) = reducedMState Ω hΩ S := by
  exact reducedMState_partition_traceRight Ω hΩ S (A \ S) A
    Finset.disjoint_sdiff (Finset.union_sdiff_of_subset hSA)

private def swapHK : Equiv.Perm (Vertex 3) := Equiv.swap (0, 1) (0, 0)

private theorem swapHK_twice (v : Vertex 3) : swapHK (swapHK v) = v := by
  simp [swapHK]

private theorem swapHK_mem (v : Vertex 3) : swapHK v ∈ SH ↔ v ∈ SK := by
  rcases v with ⟨i, j⟩
  fin_cases i <;> fin_cases j <;> decide

private def swapConfigs (A B : Finset (Vertex 3))
    (h : ∀ v, swapHK v ∈ A ↔ v ∈ B) :
    RegionConfiguration 2 A ≃ RegionConfiguration 2 B where
  toFun x v := x ⟨swapHK v.val, (h v.val).mpr v.property⟩
  invFun y v := y ⟨swapHK v.val, (h (swapHK v.val)).mp (by
    simpa only [swapHK_twice] using v.property)⟩
  left_inv x := by funext v; simp only [swapHK_twice]
  right_inv x := by funext v; simp only [swapHK_twice]

private def localSwap : RegionConfiguration 2 SH ≃ RegionConfiguration 2 SK :=
  swapConfigs SH SK swapHK_mem

private def exteriorSwap : RegionConfiguration 2 SHᶜ ≃ RegionConfiguration 2 SKᶜ :=
  swapConfigs SHᶜ SKᶜ (fun v => by simp only [Finset.mem_compl, swapHK_mem])

private theorem join_swap (x : RegionConfiguration 2 SH) (z : RegionConfiguration 2 SHᶜ) :
    joinConfigurations SK (localSwap x) (exteriorSwap z) =
      fun v => joinConfigurations SH x z (swapHK v) := by
  funext v
  by_cases hv : v ∈ SK
  · have hs := (swapHK_mem v).mpr hv
    simp [joinConfigurations, hv, hs, localSwap, swapConfigs]
  · have hs : swapHK v ∉ SH := fun hs => hv ((swapHK_mem v).mp hs)
    simp [joinConfigurations, hv, hs, exteriorSwap, swapConfigs]

private theorem branch_swap (i : Fin 4) (v : Vertex 3) : c i (swapHK v) = c i v := by
  rcases v with ⟨a, d⟩
  fin_cases a <;> fin_cases d <;> fin_cases i <;> decide

private theorem swapped_eq_branch (x : Configuration 3 2) (i : Fin 4) :
    (fun v => x (swapHK v)) = c i ↔ x = c i := by
  constructor
  · intro h
    funext v
    calc
      x v = x (swapHK (swapHK v)) := by rw [swapHK_twice]
      _ = c i (swapHK v) := congrFun h _
      _ = c i v := branch_swap i v
  · rintro rfl
    funext v
    exact branch_swap i v

private theorem basis_swap (x : Configuration 3 2) (i : Fin 4) :
    b i (fun v => x (swapHK v)) = b i x := by
  simp only [b, productGround, PiLp.single_apply, swapped_eq_branch]

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem logical_swap (ψ : Ket (Fin 2)) (x : Configuration 3 2) :
    threeBoxClusterLogicalState ψ (fun v => x (swapHK v)) =
      threeBoxClusterLogicalState ψ x := by
  have hp : threeBoxClusterState (fun v => x (swapHK v)) = threeBoxClusterState x := by
    rw [cluster_superposition]
    simp only [PiLp.smul_apply, PiLp.add_apply, PiLp.sub_apply, basis_swap]
  have hm : threeBoxClusterPartner (fun v => x (swapHK v)) = threeBoxClusterPartner x := by
    simp only [threeBoxClusterPartner, PiLp.smul_apply, PiLp.add_apply, PiLp.sub_apply,
      basis_swap]
  simp only [threeBoxClusterLogicalState, threeBoxClusterCoherentPlus,
    threeBoxClusterCoherentMinus, PiLp.smul_apply, PiLp.add_apply, PiLp.sub_apply, hp, hm]

private theorem coefficient_swap (ψ : Ket (Fin 2)) :
    (coefficientMatrix (threeBoxClusterLogicalState ψ) SK).submatrix localSwap exteriorSwap =
      coefficientMatrix (threeBoxClusterLogicalState ψ) SH := by
  ext x z
  change threeBoxClusterLogicalState ψ (joinConfigurations SK (localSwap x) (exteriorSwap z)) = _
  rw [join_swap, logical_swap]
  rfl

private theorem reduced_swap (ψ : Ket (Fin 2)) :
    CPTPMap.ofEquiv localSwap.symm
      (reducedMState (threeBoxClusterLogicalState ψ) (threeBoxClusterLogicalState_norm ψ) SK) =
    reducedMState (threeBoxClusterLogicalState ψ) (threeBoxClusterLogicalState_norm ψ) SH := by
  apply MState.ext_m
  change (reducedDensity (threeBoxClusterLogicalState ψ) SK).submatrix localSwap localSwap = _
  change (coefficientMatrix (threeBoxClusterLogicalState ψ) SK *
    (coefficientMatrix (threeBoxClusterLogicalState ψ) SK)ᴴ).submatrix localSwap localSwap =
    coefficientMatrix (threeBoxClusterLogicalState ψ) SH *
      (coefficientMatrix (threeBoxClusterLogicalState ψ) SH)ᴴ
  rw [← Matrix.submatrix_mul_equiv _ _ localSwap exteriorSwap localSwap,
    ← Matrix.conjTranspose_submatrix, coefficient_swap]

/-- One CPTP decoder per eligible region, chosen independently of the logical input. -/
def threeBoxClusterRegionDecoder (A : Finset (Vertex 3))
    (hA : (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A)) :
    CPTPMap (RegionConfiguration 2 A) (Fin 2) := by
  classical
  exact if hH : (0, 1) ∈ A then
    threeBoxClusterDecoder ∘ₘ restrictChannel (S := SH) (A := A) (by
      simpa only [SH, Finset.insert_subset_iff, Finset.singleton_subset_iff] using
        And.intro hA.1 (And.intro hA.2.1 hH))
  else
    threeBoxClusterDecoder ∘ₘ CPTPMap.ofEquiv localSwap.symm ∘ₘ
      restrictChannel (S := SK) (A := A) (by
        simpa only [SK, Finset.insert_subset_iff, Finset.singleton_subset_iff] using
          And.intro hA.1 (And.intro hA.2.1 (hA.2.2.resolve_left hH)))

/-- The same constructed channel recovers every normalized logical ket from its actual reduction. -/
theorem threeBoxClusterRegionDecoder_recovers (A : Finset (Vertex 3))
    (hA : (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A))
    (ψ : Ket (Fin 2)) :
    threeBoxClusterRegionDecoder A hA
      (reducedMState (threeBoxClusterLogicalState ψ) (threeBoxClusterLogicalState_norm ψ) A) =
      MState.pure ψ := by
  classical
  by_cases hH : (0, 1) ∈ A
  · simp only [threeBoxClusterRegionDecoder, dite_eq_left hH, CPTPMap.compose_eq,
      restrictChannel_apply, threeBoxClusterDecoder_recovers]
  · simp only [threeBoxClusterRegionDecoder, dite_eq_right hH, CPTPMap.compose_eq,
      restrictChannel_apply, reduced_swap, threeBoxClusterDecoder_recovers]

private def phaseKet (z : ℂ) (hz : ‖z‖ = 1) : Ket (Fin 2) where
  vec := ![r, r * z]
  normalized' := by
    have hr : ‖r‖ ^ 2 = (1 / 2 : ℝ) := by
      simp [r, Complex.norm_real, abs_of_nonneg (Real.sqrt_nonneg _), Real.sq_sqrt]
    norm_num [Fin.sum_univ_two, norm_mul, hz, hr]

private theorem r_sq : r * r = (1 / 2 : ℂ) := by
  rw [r, ← Complex.ofReal_mul, Real.mul_self_sqrt (by norm_num)]
  norm_num

private theorem original_encodings :
    threeBoxClusterLogicalState (phaseKet 1 (by simp)) = threeBoxClusterState ∧
      threeBoxClusterLogicalState (phaseKet (-1) (by simp)) = threeBoxClusterPartner := by
  constructor
  · simp only [threeBoxClusterLogicalState, phaseKet, Matrix.cons_val_zero,
      Matrix.cons_val_one, Matrix.cons_val_fin_one, mul_one]
    rw [threeBoxClusterCoherentPlus, threeBoxClusterCoherentMinus]
    change r • (r • (threeBoxClusterState + threeBoxClusterPartner)) +
      r • (r • (threeBoxClusterState - threeBoxClusterPartner)) = _
    simp only [smul_add, smul_sub, smul_smul, r_sq]
    module
  · simp only [threeBoxClusterLogicalState, phaseKet, Matrix.cons_val_zero,
      Matrix.cons_val_one, Matrix.cons_val_fin_one, mul_neg_one]
    rw [threeBoxClusterCoherentPlus, threeBoxClusterCoherentMinus]
    change r • (r • (threeBoxClusterState + threeBoxClusterPartner)) +
      (-r) • (r • (threeBoxClusterState - threeBoxClusterPartner)) = _
    simp only [smul_add, smul_sub, smul_smul, neg_mul, r_sq]
    module

private theorem logical_outputs_ne :
    MState.pure (phaseKet 1 (by simp)) ≠ MState.pure (phaseKet (-1) (by simp)) := by
  intro h
  have he := congrArg (fun ρ : MState (Fin 2) => ρ.m 0 1) h
  have hs : (starRingEnd ℂ) r = r := Complex.conj_ofReal _
  norm_num [MState.pure_apply, Ket.apply, phaseKet, hs, r_sq] at he

/-- One universal recovery channel exists exactly for the original pair's region criterion. -/
theorem threeBoxCluster_region_decoder_exists_iff (A : Finset (Vertex 3)) :
    (∃ D : CPTPMap (RegionConfiguration 2 A) (Fin 2), ∀ ψ : Ket (Fin 2),
      D (reducedMState (threeBoxClusterLogicalState ψ)
        (threeBoxClusterLogicalState_norm ψ) A) = MState.pure ψ) ↔
    (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A) := by
  constructor
  · rintro ⟨D, hD⟩
    apply (threeBoxCluster_reducedDensity_ne_iff A).mp
    intro heq
    have hred :
        reducedMState (threeBoxClusterLogicalState (phaseKet 1 (by simp)))
          (threeBoxClusterLogicalState_norm _) A =
        reducedMState (threeBoxClusterLogicalState (phaseKet (-1) (by simp)))
          (threeBoxClusterLogicalState_norm _) A := by
      apply MState.ext_m
      simpa only [reducedMState_matrix, original_encodings.1, original_encodings.2] using heq
    exact logical_outputs_ne ((hD _).symm.trans ((congrArg D hred).trans (hD _)))
  · intro hA
    exact ⟨threeBoxClusterRegionDecoder A hA, threeBoxClusterRegionDecoder_recovers A hA⟩

-- Both minimal triples recover the same genuinely complex superposition.
example :
    threeBoxClusterRegionDecoder SH (by decide)
      (reducedMState (threeBoxClusterLogicalState (phaseKet Complex.I (by simp)))
        (threeBoxClusterLogicalState_norm _) SH) = MState.pure (phaseKet Complex.I (by simp)) ∧
    threeBoxClusterRegionDecoder SK (by decide)
      (reducedMState (threeBoxClusterLogicalState (phaseKet Complex.I (by simp)))
        (threeBoxClusterLogicalState_norm _) SK) = MState.pure (phaseKet Complex.I (by simp)) :=
  ⟨threeBoxClusterRegionDecoder_recovers _ _ _, threeBoxClusterRegionDecoder_recovers _ _ _⟩

-- A proper larger region with an additional spectator also has one universal decoder.
example : ∃ D : CPTPMap
    (RegionConfiguration 2 ({(1, 2), (1, 1), (0, 0), (2, 2)} : Finset (Vertex 3))) (Fin 2),
    ∀ ψ : Ket (Fin 2), D (reducedMState (threeBoxClusterLogicalState ψ)
      (threeBoxClusterLogicalState_norm ψ) {(1, 2), (1, 1), (0, 0), (2, 2)}) = MState.pure ψ :=
  (threeBoxCluster_region_decoder_exists_iff _).mpr (by decide)

-- A perfect classical readout on F does not recover arbitrary unknown logical states.
example :
    binarySuccess
      (reducedMState threeBoxClusterCoherentPlus threeBoxClusterCoherent_norm_orthogonal.1
        ({(1, 2)} : Finset (Vertex 3)))
      (reducedMState threeBoxClusterCoherentMinus threeBoxClusterCoherent_norm_orthogonal.2.1
        ({(1, 2)} : Finset (Vertex 3))) threeBoxClusterCoherentReadout = 1 ∧
    ¬ ∃ D : CPTPMap (RegionConfiguration 2 ({(1, 2)} : Finset (Vertex 3))) (Fin 2),
      ∀ ψ : Ket (Fin 2), D (reducedMState (threeBoxClusterLogicalState ψ)
        (threeBoxClusterLogicalState_norm ψ) {(1, 2)}) = MState.pure ψ := by
  refine ⟨threeBoxClusterCoherentReadout_perfect.2.2.2.2, ?_⟩
  rw [threeBoxCluster_region_decoder_exists_iff]
  decide

-- Empty and full retained regions exercise both endpoint cases of the exact criterion.
example :
    (¬ ∃ D : CPTPMap (RegionConfiguration 2 (∅ : Finset (Vertex 3))) (Fin 2),
      ∀ ψ : Ket (Fin 2), D (reducedMState (threeBoxClusterLogicalState ψ)
        (threeBoxClusterLogicalState_norm ψ) ∅) = MState.pure ψ) ∧
    (∃ D : CPTPMap (RegionConfiguration 2 (Finset.univ : Finset (Vertex 3))) (Fin 2),
      ∀ ψ : Ket (Fin 2), D (reducedMState (threeBoxClusterLogicalState ψ)
        (threeBoxClusterLogicalState_norm ψ) Finset.univ) = MState.pure ψ) := by
  simp only [threeBoxCluster_region_decoder_exists_iff]
  decide

#check threeBoxClusterRegionDecoder
#check threeBoxClusterRegionDecoder_recovers
#check threeBoxCluster_region_decoder_exists_iff
assert_pure_kernel threeBoxClusterRegionDecoder
assert_pure_kernel threeBoxClusterRegionDecoder_recovers
assert_pure_kernel threeBoxCluster_region_decoder_exists_iff
#print axioms threeBoxClusterRegionDecoder
#print axioms threeBoxClusterRegionDecoder_recovers
#print axioms threeBoxCluster_region_decoder_exists_iff
end PhysProof.GridAreaLaw
