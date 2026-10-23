/- @dashboard
id: qd_biseparable_bridge
label: QD setting B — sharp all-cut biseparable ceiling
domain: quantum_info
phase: 3
difficulty: hard
blocks:
blockedBy: branching_state_cuts, qd_branching_b_bridge
witness_level: declared
desc: Computes a common fidelity ceiling for the actual six-qubit B target across all nontrivial physical cuts, with attainment by the previously constructed photon-5 product.
relevance: Completes the all-cut obligation while preserving the measured interval and separating a model-dependent witness from experimental reconstruction.
ref: Chen et al., Science Bulletin 64, 580–585 (2019), Eq.1 and §III; Bourennane et al., PRL 92, 087902 (2004), Appendix
url: https://doi.org/10.1016/j.scib.2019.03.032
-/

/- PLAIN
The system qubit makes one side of every physical split orthogonal.
The other side's branch overlap is a product of local cosines, bounded
by the photon-5 cosine. Thus every finite mixture of products, even
using different splits, has fidelity at most (5+sqrt(5))/8 with the
ideal B target. The photon-5 product attains that value.
confidence: 100
breaks: The result uses the source's ideal balanced six-qubit state and
rotations. It does not reconstruct the measured density matrix or turn
the stored uncertainty into a statistical confidence guarantee.
-/

import PhysProof.Physics.Quantum.BranchingStateCuts
import PhysProof.Validation.QuantumInfo.QDBranchingBBridge

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

open scoped BigOperators TensorProduct

namespace PhysProof.Validation.QDBiseparableBridge

open GHZBipartitionMap BranchingStateCuts QDBranchingBBridge

/-- The system bit and first three environmental bits have orthogonal branches;
the weak half-angles are the source's 36 and 50 degrees. -/
noncomputable def halfAngles (i : Fin 6) : ℝ :=
  if i = 4 then angle5 else if i = 5 then angle6 else Real.pi / 2

theorem system_overlap_zero : Real.cos (halfAngles 0) = 0 := by
  norm_num [halfAngles, Fin.ext_iff]

theorem local_overlap_bounds (i : Fin 6) :
    0 ≤ Real.cos (halfAngles i) ∧ Real.cos (halfAngles i) ≤ Real.cos angle5 := by
  have h5 := overlap5_domain
  have h6nonneg : 0 ≤ Real.cos angle6 := Real.cos_nonneg_of_mem_Icc (by
    unfold angle6
    constructor <;> linarith [Real.pi_pos])
  have h65 : Real.cos angle6 ≤ Real.cos angle5 := by
    apply Real.cos_le_cos_of_nonneg_of_le_pi
    · unfold angle5
      positivity
    · unfold angle6
      linarith [Real.pi_pos]
    · unfold angle5 angle6
      linarith [Real.pi_pos]
  fin_cases i <;> norm_num [halfAngles, Fin.ext_iff] <;> first | exact h5.1 | exact ⟨h6nonneg, h65⟩

/-- Exact identification of the general product branch with the four excited
basis amplitudes already used for the published source model. -/
theorem rotatedProduct_halfAngles : rotatedProduct halfAngles =
    ((Real.cos angle5 : ℂ) * (Real.cos angle6 : ℂ)) •
      EuclideanSpace.basisFun (Fin 6 → Bool) ℂ (excitedAssignment false false) +
    ((Real.cos angle5 : ℂ) * (Real.sin angle6 : ℂ)) •
      EuclideanSpace.basisFun (Fin 6 → Bool) ℂ (excitedAssignment false true) +
    ((Real.sin angle5 : ℂ) * (Real.cos angle6 : ℂ)) •
      EuclideanSpace.basisFun (Fin 6 → Bool) ℂ (excitedAssignment true false) +
    ((Real.sin angle5 : ℂ) * (Real.sin angle6 : ℂ)) •
      EuclideanSpace.basisFun (Fin 6 → Bool) ℂ (excitedAssignment true true) := by
  classical
  ext z : 1
  simp only [rotatedProduct, productVector, EuclideanSpace.basisFun_apply,
    PiLp.add_apply, PiLp.smul_apply, PiLp.single_apply, smul_eq_mul]
  simp only [Fin.prod_univ_succ]
  simp only [funext_iff, Fin.forall_fin_succ]
  norm_num [halfAngles, localRotation, excitedAssignment, Fin.ext_iff]
  simp only [show (2 : Fin 5).succ = 3 from rfl,
    show (2 : Fin 4).succ.succ = 4 from rfl,
    show (2 : Fin 3).succ.succ.succ = 5 from rfl]
  by_cases h0 : z 0 = true <;> simp [h0]
  by_cases h1 : z 1 = true <;> simp [h1]
  by_cases h2 : z 2 = true <;> simp [h2]
  by_cases h3 : z 3 = true <;> simp [h3]
  cases z 4 <;> cases z 5 <;> simp

theorem branchingVector_eq_targetB : branchingVector halfAngles = targetB := by
  rw [branchingVector, rotatedProduct_halfAngles]
  simp only [zeroVector, targetB]
  module

/-- Every nonempty proper physical split obeys the same exact ceiling. -/
theorem targetB_all_cut_product_bound (S : NontrivialCut 6)
    (x : LeftSpace S.val) (y : RightSpace S.val) (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    GHZFidelityWitness.pureFidelity targetB (cutProduct S.val x y) ≤ cutCeiling := by
  rw [← branchingVector_eq_targetB, ← cutCeiling_eq]
  exact all_cut_product_fidelity_le halfAngles 0 (Real.cos angle5) system_overlap_zero
    (fun i => (local_overlap_bounds i).1) (fun i => (local_overlap_bounds i).2)
    overlap5_domain.2 S x y hx hy

/-- The finite biseparable bound allows a distinct physical cut for each
component. The target and every cut map have been constructed, not supplied
as decomposition hypotheses. -/
theorem targetB_biseparable_bound {J : Type*} [Fintype J]
    (cuts : J → NontrivialCut 6) (weight : J → ℝ)
    (x : ∀ j, LeftSpace (cuts j).val) (y : ∀ j, RightSpace (cuts j).val)
    (hw : ∀ j, 0 ≤ weight j) (hsum : ∑ j, weight j = 1)
    (hx : ∀ j, ‖x j‖ = 1) (hy : ∀ j, ‖y j‖ = 1) :
    GHZFidelityWitness.ensembleFidelity targetB weight
      (fun j => cutProduct (cuts j).val (x j) (y j)) ≤ cutCeiling := by
  rw [← branchingVector_eq_targetB, ← cutCeiling_eq]
  exact all_cut_mixture_fidelity_le halfAngles 0 (Real.cos angle5) system_overlap_zero
    (fun i => (local_overlap_bounds i).1) (fun i => (local_overlap_bounds i).2)
    overlap5_domain.2 cuts weight x y hw hsum hx hy

/-- Sharpness across all cuts is witnessed by the actual photon-5 product. -/
theorem all_cut_ceiling_attained :
    ∃ (S : NontrivialCut 6) (x : LeftSpace S.val) (y : RightSpace S.val),
      ‖x‖ = 1 ∧ ‖y‖ = 1 ∧
      GHZFidelityWitness.pureFidelity targetB (cutProduct S.val x y) = cutCeiling := by
  exact ⟨⟨photon5Cut, photon5Cut_nontrivial⟩, productLeft, productRight 0,
    productLeft_norm, productRight_norm 0, attaining_product_fidelity⟩

/-- All-zero global product fidelity, derived from the orthogonal system factor. -/
theorem zero_product_fidelity :
    GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) = 1 / 2 := by
  have hz : inner ℂ (zeroVector (Fin 6)) (rotatedProduct halfAngles) = 0 := by
    rw [zero_rotated_inner]
    change (overlap halfAngles : ℂ) = 0
    rw [overlap_eq_zero halfAngles 0 system_overlap_zero]
    norm_num
  have hr : inner ℂ (rotatedProduct halfAngles) (zeroVector (Fin 6)) = 0 := by
    rw [← inner_conj_symm, hz]
    simp
  rw [← branchingVector_eq_targetB]
  simp only [GHZFidelityWitness.pureFidelity, branchingVector, inner_smul_left,
    inner_add_left, inner_self_eq_norm_sq_to_K, zeroVector_norm, hr]
  norm_num [norm_inv, norm_star, abs_of_nonneg (Real.sqrt_nonneg 2),
    inv_pow, Real.sq_sqrt]

/-- Two genuinely different nontrivial cuts: photon 5 and the system. -/
def mixedCuts : Fin 2 → NontrivialCut 6 :=
  ![⟨photon5Cut, photon5Cut_nontrivial⟩, ⟨{0}, by exact ⟨by simp, ⟨1, by decide⟩⟩⟩]

noncomputable def mixedLeft : (i : Fin 2) → LeftSpace (mixedCuts i).val :=
  Fin.cases productLeft (Fin.cases (zeroVector _) (fun i => Fin.elim0 i))

noncomputable def mixedRight : (i : Fin 2) → RightSpace (mixedCuts i).val :=
  Fin.cases (productRight 0) (Fin.cases (zeroVector _) (fun i => Fin.elim0 i))

noncomputable def mixedState (i : Fin 2) : Register 6 :=
  cutProduct (mixedCuts i).val (mixedLeft i) (mixedRight i)

theorem mixedCuts_distinct : (mixedCuts 0).val ≠ (mixedCuts 1).val := by decide

theorem mixed_factors_normalized (i : Fin 2) : ‖mixedLeft i‖ = 1 ∧ ‖mixedRight i‖ = 1 := by
  fin_cases i
  · exact ⟨productLeft_norm, productRight_norm 0⟩
  · exact ⟨zeroVector_norm, zeroVector_norm⟩

theorem mixedState_zero : mixedState 0 = productState 0 := rfl

theorem mixedState_one : mixedState 1 = zeroVector (Fin 6) := by
  change cutProduct ({0} : Finset (Fin 6)) (zeroVector _) (zeroVector _) = _
  exact cutProduct_branch _ 0

/-- Both positive-weight components use actual normalized products at different
cuts. Their fidelity lies inside the archived B interval, without asserting
that this constructed ensemble is the experimental density operator. -/
theorem heterogeneous_mixture_control :
    (mixedCuts 0).val ≠ (mixedCuts 1).val ∧
    (∀ i, ‖mixedLeft i‖ = 1 ∧ ‖mixedRight i‖ = 1) ∧
    (∀ _i : Fin 2, (0 : ℝ) < 1 / 2) ∧ (∑ _i : Fin 2, (1 : ℝ) / 2) = 1 ∧
    GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 : ℝ) / 2)
      mixedState = (9 + Real.sqrt 5) / 16 ∧
    (9 + Real.sqrt 5) / 16 ∈ qdPhotonicBranchingFidelityB.interval := by
  refine ⟨mixedCuts_distinct, mixed_factors_normalized, by norm_num, by norm_num, ?_, ?_⟩
  · unfold GHZFidelityWitness.ensembleFidelity
    rw [Fin.sum_univ_two, mixedState_zero, mixedState_one, attaining_product_fidelity,
      zero_product_fidelity]
    unfold cutCeiling
    ring
  · norm_num [Measurement.interval, qdPhotonicBranchingFidelityB]
    have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
    constructor <;> nlinarith [Real.sqrt_nonneg 5]

/-- The ideal target is not a product at any nontrivial physical cut. -/
theorem targetB_not_product (S : NontrivialCut 6) :
    ¬ ∃ (x : LeftSpace S.val) (y : RightSpace S.val),
      ‖x‖ = 1 ∧ ‖y‖ = 1 ∧ targetB = cutProduct S.val x y := by
  rintro ⟨x, y, hx, hy, heq⟩
  have hb := targetB_all_cut_product_bound S x y hx hy
  rw [← heq, ideal_target_above_cut_ceiling.1] at hb
  exact (not_le_of_gt ideal_target_above_cut_ceiling.2) hb

/-- Empty-side rotations collapse to the unique basis vector. -/
theorem empty_rotated_branch :
    rotatedProduct (fun i : {i : Fin 6 // i ∈ (∅ : Finset (Fin 6))} => halfAngles i) =
      zeroVector {i : Fin 6 // i ∈ (∅ : Finset (Fin 6))} := by
  classical
  ext z : 1
  have hz : z = fun _ => false := by
    funext i
    exact False.elim (Finset.notMem_empty i.val i.property)
  subst z
  simp [rotatedProduct, productVector, zeroVector, EuclideanSpace.basisFun_apply]

/-- The empty split admits the ideal target itself as a normalized product of
fidelity one. This falsifies the ceiling if the nontrivial-cut domain is dropped. -/
theorem empty_cut_control :
    ∃ (x : LeftSpace (∅ : Finset (Fin 6))) (y : RightSpace (∅ : Finset (Fin 6))),
      ‖x‖ = 1 ∧ ‖y‖ = 1 ∧ targetB = cutProduct ∅ x y ∧
      GHZFidelityWitness.pureFidelity targetB (cutProduct ∅ x y) = 1 := by
  let x := zeroVector {i : Fin 6 // i ∈ (∅ : Finset (Fin 6))}
  let y := (Real.sqrt 2 : ℂ)⁻¹ •
    (zeroVector {i : Fin 6 // i ∉ (∅ : Finset (Fin 6))} +
      rotatedProduct (fun i : {i : Fin 6 // i ∉ (∅ : Finset (Fin 6))} => halfAngles i))
  have hc : cutIsometry ∅ targetB = x ⊗ₜ[ℂ] y := by
    rw [← branchingVector_eq_targetB, cut_branchingVector, empty_rotated_branch]
    simp [BranchingStateFidelity.branchTarget, x, y, TensorProduct.tmul_add,
      TensorProduct.tmul_smul]
  have hx : ‖x‖ = 1 := zeroVector_norm
  have hy : ‖y‖ = 1 := by
    have hn : ‖x ⊗ₜ[ℂ] y‖ = 1 := by rw [← hc]; simpa using targetB_norm
    simpa [TensorProduct.norm_tmul, hx] using hn
  have heq : targetB = cutProduct ∅ x y := by
    apply (cutIsometry ∅).injective
    simpa [cutProduct] using hc
  exact ⟨x, y, hx, hy, heq, by rw [← heq]; exact ideal_target_above_cut_ceiling.1⟩

example : ¬ (∅ : Finset (Fin 6)).Nonempty := by simp
example : ‖targetB‖ = 1 := targetB_norm
example : (mixedCuts 0).val ≠ (mixedCuts 1).val := mixedCuts_distinct

/-- Every fidelity in the recorded setting-B interval lies strictly below the sharp all-cut
biseparable ceiling `(5 + √5) / 8`, which is attained by a normalized cut product. -/
theorem qd_all_cut_ceiling_and_interval_matches_derived (f : ℝ)
    (hf : f ∈ qdPhotonicBranchingFidelityB.interval) :
    f < cutCeiling ∧
    ∃ (S : NontrivialCut 6) (x : LeftSpace S.val) (y : RightSpace S.val),
      ‖x‖ = 1 ∧ ‖y‖ = 1 ∧
      GHZFidelityWitness.pureFidelity targetB (cutProduct S.val x y) = cutCeiling :=
  ⟨recorded_interval_below_product f hf, all_cut_ceiling_attained⟩

/-- The heterogeneous two-cut product mixture achieves exact fidelity `(9 + √5) / 16` inside
`qdPhotonicBranchingFidelityB.interval` and obeys the all-cut ceiling `cutCeiling`. -/
theorem qd_heterogeneous_cut_ensemble_matches_derived :
    GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 : ℝ) / 2) mixedState =
      (9 + Real.sqrt 5) / 16 ∧
    GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 : ℝ) / 2) mixedState ∈
      qdPhotonicBranchingFidelityB.interval ∧
    GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 : ℝ) / 2) mixedState <
      cutCeiling := by
  have hval := heterogeneous_mixture_control.2.2.2.2.1
  have hmem := heterogeneous_mixture_control.2.2.2.2.2
  refine ⟨hval, ?_, ?_⟩
  · rw [hval]
    exact hmem
  · rw [hval]
    exact recorded_interval_below_product _ hmem

/-- Connects the global branching-vector identity `branchingVector halfAngles = targetB`,
the system-qubit orthogonality `cos(halfAngles 0) = 0`, the uniform local cosine bounds
`0 ≤ cos(halfAngles i) ≤ cos angle5`, and the derived all-zero product fidelity `1/2` to
its placement at the lower edge of `QDPhotonicObjectivityTestB.theoreticalBound` and strictly
below every fidelity `f` in `qdPhotonicBranchingFidelityB.interval`. -/
theorem qd_bis_w7_branching_vector_and_zero_product_matches_derived :
    branchingVector halfAngles = targetB ∧
    Real.cos (halfAngles 0) = 0 ∧
    (∀ i : Fin 6, 0 ≤ Real.cos (halfAngles i) ∧ Real.cos (halfAngles i) ≤ Real.cos angle5) ∧
    GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) = 1 / 2 ∧
    GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) ∈
      TestablePrediction.theoreticalBound QDPhotonicObjectivityTestB ∧
    (∀ f ∈ qdPhotonicBranchingFidelityB.interval,
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) < f ∧
      f < cutCeiling) := by
  refine ⟨branchingVector_eq_targetB, system_overlap_zero, local_overlap_bounds,
    zero_product_fidelity, ?_, ?_⟩
  · rw [zero_product_fidelity]
    change (1 / 2 : ℝ) ∈ Set.Icc (1 / 2 : ℝ) 1
    rw [Set.mem_Icc]
    norm_num
  · intro f hf
    refine ⟨?_, recorded_interval_below_product f hf⟩
    rw [zero_product_fidelity]
    have hlo := hf.1
    norm_num [Measurement.interval, qdPhotonicBranchingFidelityB] at hlo
    linarith

/-- Connects universal non-separability `targetB_not_product` and the all-nontrivial-cut
product bound `targetB_all_cut_product_bound` to the trivial empty-cut control `empty_cut_control`
(where `targetB` achieves unit product fidelity), the heterogeneous two-cut ensemble membership in
`QDPhotonicObjectivityTestB.theoreticalBound`, and `qdPhotonicObjectivityTestB_consistent`. -/
theorem qd_bis_w7_nontrivial_vs_empty_cut_separation_matches_derived :
    (∀ S : NontrivialCut 6,
      ¬ ∃ (x : LeftSpace S.val) (y : RightSpace S.val),
        ‖x‖ = 1 ∧ ‖y‖ = 1 ∧ targetB = cutProduct S.val x y) ∧
    (∀ (S : NontrivialCut 6) (x : LeftSpace S.val) (y : RightSpace S.val),
      ‖x‖ = 1 → ‖y‖ = 1 →
      GHZFidelityWitness.pureFidelity targetB (cutProduct S.val x y) ≤ cutCeiling) ∧
    (∃ (x : LeftSpace (∅ : Finset (Fin 6))) (y : RightSpace (∅ : Finset (Fin 6))),
      ‖x‖ = 1 ∧ ‖y‖ = 1 ∧ targetB = cutProduct ∅ x y ∧
      GHZFidelityWitness.pureFidelity targetB (cutProduct ∅ x y) = 1) ∧
    GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 : ℝ) / 2) mixedState ∈
      TestablePrediction.theoreticalBound QDPhotonicObjectivityTestB ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨targetB_not_product, targetB_all_cut_product_bound, empty_cut_control, ?_,
    qdPhotonicObjectivityTestB_consistent⟩
  exact qdPhotonicObjectivityTestB_consistent
    qd_heterogeneous_cut_ensemble_matches_derived.2.1

/-- Connects the vanishing global branch overlap `overlap halfAngles = 0`, the global branch pair
orthonormality `Orthonormal ℂ ![zeroVector (Fin 6), rotatedProduct halfAngles]`, the vanishing
local cosines on the system and first three environment qubits (`i ∈ {0, 1, 2, 3}`), and the
photon-5 half-angle identity `(1 + Real.cos (halfAngles 4)) / 2 = cutCeiling` to the exclusion
of `cutCeiling` from both `qdPhotonicBranchingFidelityB.interval` and
`qdPhotonicBranchingFidelityA.interval`. -/
theorem qd_bis_w4_global_branch_orthonormality_and_strong_angles_matches_derived :
    overlap halfAngles = 0 ∧
    Orthonormal ℂ ![zeroVector (Fin 6), rotatedProduct halfAngles] ∧
    Real.cos (halfAngles 0) = 0 ∧
    Real.cos (halfAngles 1) = 0 ∧
    Real.cos (halfAngles 2) = 0 ∧
    Real.cos (halfAngles 3) = 0 ∧
    (1 + Real.cos (halfAngles 4)) / 2 = cutCeiling ∧
    cutCeiling ∉ qdPhotonicBranchingFidelityB.interval ∧
    cutCeiling ∉ qdPhotonicBranchingFidelityA.interval := by
  have hov : overlap halfAngles = 0 := overlap_eq_zero halfAngles 0 system_overlap_zero
  refine ⟨hov, zero_rotated_orthonormal halfAngles hov, system_overlap_zero,
    by norm_num [halfAngles, Fin.ext_iff],
    by norm_num [halfAngles, Fin.ext_iff],
    by norm_num [halfAngles, Fin.ext_iff], ?_, ?_, ?_⟩
  · have h4 : halfAngles 4 = angle5 := by norm_num [halfAngles, Fin.ext_iff]
    rw [h4, cutCeiling_eq]
  · intro hmem
    exact (lt_irrefl cutCeiling) (recorded_interval_below_product cutCeiling hmem)
  · intro hmem
    have hhi := hmem.2
    norm_num [Measurement.interval, qdPhotonicBranchingFidelityA] at hhi
    unfold cutCeiling at hhi
    have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
    nlinarith [Real.sqrt_nonneg 5]

/-- Connects the distinct nontrivial cuts `(mixedCuts 0).val ≠ (mixedCuts 1).val`, the component
pure fidelities `GHZFidelityWitness.pureFidelity targetB (mixedState 0) = cutCeiling` and
`GHZFidelityWitness.pureFidelity targetB (mixedState 1) = 1 / 2`, and the midpoint identity
`ensembleFidelity targetB (fun _ => 1 / 2) mixedState = (cutCeiling + 1 / 2) / 2` to its placement
inside `qdPhotonicBranchingFidelityB.interval` and strict separation below setting A's 1σ floor. -/
theorem qd_bis_w4_mixed_cut_component_fidelities_and_midpoint_matches_derived :
    (mixedCuts 0).val ≠ (mixedCuts 1).val ∧
    GHZFidelityWitness.pureFidelity targetB (mixedState 0) = cutCeiling ∧
    GHZFidelityWitness.pureFidelity targetB (mixedState 1) = 1 / 2 ∧
    GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 : ℝ) / 2) mixedState =
      (cutCeiling + 1 / 2) / 2 ∧
    (cutCeiling + 1 / 2) / 2 ∈ qdPhotonicBranchingFidelityB.interval ∧
    (cutCeiling + 1 / 2) / 2 <
      (qdPhotonicBranchingFidelityA.value : ℝ) - qdPhotonicBranchingFidelityA.uncertainty := by
  have hmid : (cutCeiling + 1 / 2) / 2 = (9 + Real.sqrt 5) / 16 := by
    unfold cutCeiling
    ring
  refine ⟨mixedCuts_distinct, ?_, ?_, ?_, ?_, ?_⟩
  · rw [mixedState_zero]
    exact attaining_product_fidelity
  · rw [mixedState_one]
    exact zero_product_fidelity
  · rw [heterogeneous_mixture_control.2.2.2.2.1, hmid]
  · rw [hmid]
    exact heterogeneous_mixture_control.2.2.2.2.2
  · rw [hmid]
    have hhi := heterogeneous_mixture_control.2.2.2.2.2.2
    norm_num [Measurement.interval, qdPhotonicBranchingFidelityB] at hhi
    norm_num [qdPhotonicBranchingFidelityA]
    linarith

/-- Connects unit normalization and orthogonality of the two global branch vectors
`zeroVector (Fin 6)` and `rotatedProduct halfAngles` to the equal half-steps `(1 + √5) / 16`
separating `1 / 2`, the heterogeneous two-cut fidelity `(9 + √5) / 16`, and `cutCeiling`,
together with the tight rational enclosure `cutCeiling ∈ [904/1000, 905/1000]` and
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]`. -/
theorem qd_bis_w15_rotated_branch_norm_and_ceiling_midpoint_gap_matches_derived :
    ‖zeroVector (Fin 6)‖ = 1 ∧
    ‖rotatedProduct halfAngles‖ = 1 ∧
    inner ℂ (zeroVector (Fin 6)) (rotatedProduct halfAngles) = 0 ∧
    cutCeiling - (9 + Real.sqrt 5) / 16 = (1 + Real.sqrt 5) / 16 ∧
    (9 + Real.sqrt 5) / 16 - 1 / 2 = (1 + Real.sqrt 5) / 16 ∧
    cutCeiling ∈ Set.Icc (904 / 1000 : ℝ) (905 / 1000) ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) := by
  refine ⟨zeroVector_norm, rotatedProduct_norm halfAngles, ?_, ?_, ?_, ?_, ?_⟩
  · rw [zero_rotated_inner]
    change (overlap halfAngles : ℂ) = 0
    rw [overlap_eq_zero halfAngles 0 system_overlap_zero]
    norm_num
  · unfold cutCeiling
    ring
  · ring
  · rw [Set.mem_Icc]
    unfold cutCeiling
    have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
    constructor <;> nlinarith [Real.sqrt_nonneg 5]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Connects unit normalization of both heterogeneous cut-product components `mixedState 0` and
`mixedState 1`, their exact fidelity span `(1 + √5) / 8`, and the complement `1 - cutCeiling = (3 - √5) / 8`
to `qdPhotonicPointerCoherenceB` 1σ consistency `[14/1000, 26/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_bis_w15_mixed_states_unit_and_pointer_coherence_matches_derived :
    ‖mixedState 0‖ = 1 ∧
    ‖mixedState 1‖ = 1 ∧
    GHZFidelityWitness.pureFidelity targetB (mixedState 0) -
      GHZFidelityWitness.pureFidelity targetB (mixedState 1) =
        (1 + Real.sqrt 5) / 8 ∧
    1 - cutCeiling = (3 - Real.sqrt 5) / 8 ∧
    qdPhotonicPointerCoherenceB.consistentWith (Set.Icc (14 / 1000 : ℝ) (26 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [mixedState_zero]
    exact productState_norm 0
  · rw [mixedState_one]
    exact zeroVector_norm
  · rw [mixedState_zero, attaining_product_fidelity, mixedState_one, zero_product_fidelity]
    unfold cutCeiling
    ring
  · unfold cutCeiling
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicPointerCoherenceB]

/-- Brackets the heterogeneous two-cut ensemble fidelity `ensembleFidelity targetB (fun _ => 1/2) mixedState`
strictly inside `(7/10, qdPhotonicBranchingFidelityB.value)`, evaluates its exact offset
`(281 - 125 * √5) / 2000` below setting B's central fidelity and the component fidelity sum
`(9 + √5) / 8`, and pairs with `qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]`. -/
theorem qd_bis_w18_heterogeneous_ensemble_bounds_and_center_offset_matches_derived :
    (7 / 10 : ℝ) <
      GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 : ℝ) / 2) mixedState ∧
    GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 : ℝ) / 2) mixedState <
      (qdPhotonicBranchingFidelityB.value : ℝ) ∧
    (qdPhotonicBranchingFidelityB.value : ℝ) -
      GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 : ℝ) / 2) mixedState =
        (281 - 125 * Real.sqrt 5) / 2000 ∧
    GHZFidelityWitness.pureFidelity targetB (mixedState 0) +
      GHZFidelityWitness.pureFidelity targetB (mixedState 1) =
        (9 + Real.sqrt 5) / 8 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hval := heterogeneous_mixture_control.2.2.2.2.1
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  refine ⟨?_, ?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hval]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [hval]
    norm_num [qdPhotonicBranchingFidelityB]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [hval]
    norm_num [qdPhotonicBranchingFidelityB]
    ring
  · rw [mixedState_zero, attaining_product_fidelity, mixedState_one, zero_product_fidelity]
    unfold cutCeiling
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Lower-bounds the fidelity deficit `1 - ensembleFidelity ≥ (3 - √5) / 8` of any finite
nontrivial-cut product mixture below unit `targetB` self-fidelity and evaluates the exact radical
headroom `cutCeiling - qdPhotonicBranchingFidelityA.value = (125 * √5 - 234) / 1000 > 0`, paired
with `qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and `QDPhotonicObjectivityTestA`. -/
theorem qd_bis_w18_biseparable_ceiling_margin_and_setting_a_headroom_matches_derived
    {J : Type*} [Fintype J]
    (cuts : J → NontrivialCut 6) (weight : J → ℝ)
    (x : ∀ j, LeftSpace (cuts j).val)
    (y : ∀ j, RightSpace (cuts j).val)
    (hweight : ∀ j, 0 ≤ weight j) (hsum : ∑ j, weight j = 1)
    (hx : ∀ j, ‖x j‖ = 1) (hy : ∀ j, ‖y j‖ = 1) :
    GHZFidelityWitness.ensembleFidelity targetB weight
      (fun j => cutProduct (cuts j).val (x j) (y j)) ≤ cutCeiling ∧
    (3 - Real.sqrt 5) / 8 ≤
      1 - GHZFidelityWitness.ensembleFidelity targetB weight
        (fun j => cutProduct (cuts j).val (x j) (y j)) ∧
    cutCeiling - (qdPhotonicBranchingFidelityA.value : ℝ) =
      (125 * Real.sqrt 5 - 234) / 1000 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hle := targetB_biseparable_bound cuts weight x y hweight hsum hx hy
  refine ⟨hle, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · have hcomp : 1 - cutCeiling = (3 - Real.sqrt 5) / 8 := by
      unfold cutCeiling
      ring
    linarith [hle, hcomp]
  · unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityA]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Evaluates the exact fidelity span `(1 + √5) / 8` between the two heterogeneous cut-product
components `mixedState 0` and `mixedState 1`, proves that their equal-weight ensemble fidelity sits
at the exact midpoint `(1 + √5) / 16` above `mixedState 1` and `(1 + √5) / 16` below `cutCeiling`,
and pairs with `qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_bis_w22_mixed_state_fidelity_span_and_midpoint_identity_matches_derived :
    GHZFidelityWitness.pureFidelity targetB (mixedState 0) -
      GHZFidelityWitness.pureFidelity targetB (mixedState 1) =
      (1 + Real.sqrt 5) / 8 ∧
    GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 / 2 : ℝ)) mixedState -
      GHZFidelityWitness.pureFidelity targetB (mixedState 1) =
      (1 + Real.sqrt 5) / 16 ∧
    cutCeiling -
      GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 / 2 : ℝ)) mixedState =
      (1 + Real.sqrt 5) / 16 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hm0 := qd_bis_w4_mixed_cut_component_fidelities_and_midpoint_matches_derived.2.1
  have hm1 := qd_bis_w4_mixed_cut_component_fidelities_and_midpoint_matches_derived.2.2.1
  have hhet := qd_heterogeneous_cut_ensemble_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hm0, hm1]
    unfold cutCeiling
    ring
  · rw [hhet, hm1]
    ring
  · rw [hhet]
    unfold cutCeiling
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Bounds the fidelity excess of any normalized nontrivial-cut product state above the all-zero
product reference `|000000⟩` by `(1 + √5) / 8`, evaluates the exact recorded fidelity excesses
above `|000000⟩` in setting B (`203 / 1000`) and setting A (`359 / 1000`), and pairs with
`qdPhotonicPointerCoherenceB` 1σ consistency `[14/1000, 26/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_bis_w22_all_cut_product_gap_and_zero_product_excess_matches_derived
    (S : NontrivialCut 6) (x : LeftSpace S.val) (y : RightSpace S.val)
    (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    GHZFidelityWitness.pureFidelity targetB (cutProduct S.val x y) -
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) ≤
      (1 + Real.sqrt 5) / 8 ∧
    (qdPhotonicBranchingFidelityB.value : ℝ) -
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) =
      203 / 1000 ∧
    (qdPhotonicBranchingFidelityA.value : ℝ) -
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) =
      359 / 1000 ∧
    qdPhotonicPointerCoherenceB.consistentWith (Set.Icc (14 / 1000 : ℝ) (26 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hcut := targetB_all_cut_product_bound S x y hx hy
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [zero_product_fidelity]
    have hceil : cutCeiling - 1 / 2 = (1 + Real.sqrt 5) / 8 := by
      unfold cutCeiling
      ring
    linarith [hcut, hceil]
  · rw [zero_product_fidelity]
    norm_num [qdPhotonicBranchingFidelityB]
  · rw [zero_product_fidelity]
    norm_num [qdPhotonicBranchingFidelityA]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicPointerCoherenceB]

/-- Evaluates the exact unit-fidelity deficits of `mixedState 0` (`(3 - √5) / 8`), `mixedState 1`
(`1 / 2`), their sum (`(7 - √5) / 8`), and their equal-weight heterogeneous ensemble
(`(7 - √5) / 16`), paired with `qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]`
and `QDPhotonicObjectivityTestA`. -/
theorem qd_bis_w26_mixed_state_unit_deficits_and_sum_matches_derived :
    1 - GHZFidelityWitness.pureFidelity targetB (mixedState 0) =
      (3 - Real.sqrt 5) / 8 ∧
    1 - GHZFidelityWitness.pureFidelity targetB (mixedState 1) = 1 / 2 ∧
    (1 - GHZFidelityWitness.pureFidelity targetB (mixedState 0)) +
      (1 - GHZFidelityWitness.pureFidelity targetB (mixedState 1)) =
      (7 - Real.sqrt 5) / 8 ∧
    1 - GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 / 2 : ℝ)) mixedState =
      (7 - Real.sqrt 5) / 16 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hm0 := qd_bis_w4_mixed_cut_component_fidelities_and_midpoint_matches_derived.2.1
  have hm1 := qd_bis_w4_mixed_cut_component_fidelities_and_midpoint_matches_derived.2.2.1
  have hhet := qd_heterogeneous_cut_ensemble_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [hm0]
    unfold cutCeiling
    ring
  · rw [hm1]
    ring
  · rw [hm0, hm1]
    unfold cutCeiling
    ring
  · rw [hhet]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Bounds the fidelity excess of any finite nontrivial-cut product mixture above the all-zero
product reference `|000000⟩` by `(1 + √5) / 8`, evaluates the mean recorded fidelity excess
`281 / 1000` above `|000000⟩` and the inter-setting fidelity shift `156 / 1000`, and pairs with
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_bis_w26_biseparable_ensemble_zero_product_excess_and_setting_a_gap_matches_derived
    {J : Type*} [Fintype J]
    (cuts : J → NontrivialCut 6) (weight : J → ℝ)
    (x : ∀ j, LeftSpace (cuts j).val)
    (y : ∀ j, RightSpace (cuts j).val)
    (hweight : ∀ j, 0 ≤ weight j) (hsum : ∑ j, weight j = 1)
    (hx : ∀ j, ‖x j‖ = 1) (hy : ∀ j, ‖y j‖ = 1) :
    GHZFidelityWitness.ensembleFidelity targetB weight
      (fun j => cutProduct (cuts j).val (x j) (y j)) -
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) ≤
      (1 + Real.sqrt 5) / 8 ∧
    ((qdPhotonicBranchingFidelityA.value : ℝ) +
      (qdPhotonicBranchingFidelityB.value : ℝ)) / 2 -
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) =
      281 / 1000 ∧
    (qdPhotonicBranchingFidelityA.value : ℝ) -
      (qdPhotonicBranchingFidelityB.value : ℝ) =
      156 / 1000 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hle := targetB_biseparable_bound cuts weight x y hweight hsum hx hy
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [zero_product_fidelity]
    have hceil : cutCeiling - 1 / 2 = (1 + Real.sqrt 5) / 8 := by
      unfold cutCeiling
      ring
    linarith [hle, hceil]
  · rw [zero_product_fidelity]
    norm_num [qdPhotonicBranchingFidelityA, qdPhotonicBranchingFidelityB]
  · norm_num [qdPhotonicBranchingFidelityA, qdPhotonicBranchingFidelityB]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the exact radical excesses of setting A's central fidelity (`(593 - 125√5) / 2000`)
and the inter-setting midpoint fidelity (`(437 - 125√5) / 2000`) above the equal-weight
heterogeneous cut-product ensemble `(9 + √5) / 16`, evaluates the component fidelity sum
`(9 + √5) / 8` of `mixedState 0` and `mixedState 1`, and pairs with `qdPhotonicBranchingFidelityA`
1σ consistency `[857/1000, 861/1000]` and `QDPhotonicObjectivityTestA`. -/
theorem qd_bis_w30_heterogeneous_ensemble_vs_setting_a_and_midpoint_offsets_matches_derived :
    (qdPhotonicBranchingFidelityA.value : ℝ) -
      GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 / 2 : ℝ)) mixedState =
      (593 - 125 * Real.sqrt 5) / 2000 ∧
    ((qdPhotonicBranchingFidelityA.value : ℝ) +
      (qdPhotonicBranchingFidelityB.value : ℝ)) / 2 -
      GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 / 2 : ℝ)) mixedState =
      (437 - 125 * Real.sqrt 5) / 2000 ∧
    GHZFidelityWitness.pureFidelity targetB (mixedState 0) +
      GHZFidelityWitness.pureFidelity targetB (mixedState 1) =
      (9 + Real.sqrt 5) / 8 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hm0 := qd_bis_w4_mixed_cut_component_fidelities_and_midpoint_matches_derived.2.1
  have hm1 := qd_bis_w4_mixed_cut_component_fidelities_and_midpoint_matches_derived.2.2.1
  have hhet := qd_heterogeneous_cut_ensemble_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [hhet]
    norm_num [qdPhotonicBranchingFidelityA]
    ring
  · rw [hhet]
    norm_num [qdPhotonicBranchingFidelityA, qdPhotonicBranchingFidelityB]
    ring
  · rw [hm0, hm1]
    unfold cutCeiling
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Lower-bounds the unit-fidelity deficit `1 - pureFidelity ≥ (3 - √5) / 8` of any normalized
nontrivial-cut product state below unit `targetB` self-fidelity, evaluates the excesses of setting
B's (`199 / 1000`) and setting A's (`357 / 1000`) lower 1σ endpoints above `|000000⟩`, and pairs
with `qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_bis_w30_all_cut_product_unit_deficit_and_zero_product_endpoint_excesses_matches_derived
    (S : NontrivialCut 6) (x : LeftSpace S.val) (y : RightSpace S.val)
    (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    (3 - Real.sqrt 5) / 8 ≤
      1 - GHZFidelityWitness.pureFidelity targetB (cutProduct S.val x y) ∧
    ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) -
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) =
      199 / 1000 ∧
    ((qdPhotonicBranchingFidelityA.value : ℝ) - qdPhotonicBranchingFidelityA.uncertainty) -
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) =
      357 / 1000 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hcut := targetB_all_cut_product_bound S x y hx hy
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · have hcomp : 1 - cutCeiling = (3 - Real.sqrt 5) / 8 := by
      unfold cutCeiling
      ring
    linarith [hcut, hcomp]
  · rw [zero_product_fidelity]
    norm_num [qdPhotonicBranchingFidelityB]
  · rw [zero_product_fidelity]
    norm_num [qdPhotonicBranchingFidelityA]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the exact radical offsets of setting B's lower (`(273 - 125√5) / 2000`) and upper
(`(289 - 125√5) / 2000`) 1σ endpoints from the equal-weight heterogeneous cut-product ensemble
`(9 + √5) / 16`, together with the excess `(1 + √5) / 16` of that heterogeneous ensemble above
`|000000⟩`, paired with `qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_bis_w34_het_b_gaps_matches_derived :
    ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) -
      GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 / 2 : ℝ)) mixedState =
      (273 - 125 * Real.sqrt 5) / 2000 ∧
    ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) -
      GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 / 2 : ℝ)) mixedState =
      (289 - 125 * Real.sqrt 5) / 2000 ∧
    GHZFidelityWitness.ensembleFidelity targetB (fun _ : Fin 2 => (1 / 2 : ℝ)) mixedState -
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) =
      (1 + Real.sqrt 5) / 16 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hhet := qd_heterogeneous_cut_ensemble_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hhet]
    norm_num [qdPhotonicBranchingFidelityB]
    ring
  · rw [hhet]
    norm_num [qdPhotonicBranchingFidelityB]
    ring
  · rw [hhet, zero_product_fidelity]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Lower-bounds the unit-fidelity deficit `1 - ensembleFidelity ≥ (3 - √5) / 8` of any normalized
biseparable cut-product ensemble below unit `targetB` self-fidelity, evaluates the excesses of
setting B's (`207 / 1000`) and setting A's (`361 / 1000`) upper 1σ endpoints above `|000000⟩`, and
pairs with `qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_bis_w34_zero_excess_matches_derived
    {J : Type*} [Fintype J]
    (cuts : J → NontrivialCut 6) (weight : J → ℝ)
    (x : ∀ j, LeftSpace (cuts j).val) (y : ∀ j, RightSpace (cuts j).val)
    (hweight : ∀ j, 0 ≤ weight j) (hsum : ∑ j, weight j = 1)
    (hx : ∀ j, ‖x j‖ = 1) (hy : ∀ j, ‖y j‖ = 1) :
    (3 - Real.sqrt 5) / 8 ≤
      1 - GHZFidelityWitness.ensembleFidelity targetB weight
        (fun j => cutProduct (cuts j).val (x j) (y j)) ∧
    ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) -
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) =
      207 / 1000 ∧
    ((qdPhotonicBranchingFidelityA.value : ℝ) + qdPhotonicBranchingFidelityA.uncertainty) -
      GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) =
      361 / 1000 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hle := targetB_biseparable_bound cuts weight x y hweight hsum hx hy
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · have hcomp : 1 - cutCeiling = (3 - Real.sqrt 5) / 8 := by
      unfold cutCeiling
      ring
    linarith [hle, hcomp]
  · rw [zero_product_fidelity]
    norm_num [qdPhotonicBranchingFidelityB]
  · rw [zero_product_fidelity]
    norm_num [qdPhotonicBranchingFidelityA]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

#check branchingVector_eq_targetB
#check targetB_biseparable_bound
#check qd_all_cut_ceiling_and_interval_matches_derived
#check qd_heterogeneous_cut_ensemble_matches_derived
#check qd_bis_w7_branching_vector_and_zero_product_matches_derived
#check qd_bis_w7_nontrivial_vs_empty_cut_separation_matches_derived
#check qd_bis_w4_global_branch_orthonormality_and_strong_angles_matches_derived
#check qd_bis_w4_mixed_cut_component_fidelities_and_midpoint_matches_derived
#check qd_bis_w15_rotated_branch_norm_and_ceiling_midpoint_gap_matches_derived
#check qd_bis_w15_mixed_states_unit_and_pointer_coherence_matches_derived
#check qd_bis_w18_heterogeneous_ensemble_bounds_and_center_offset_matches_derived
#check qd_bis_w18_biseparable_ceiling_margin_and_setting_a_headroom_matches_derived
#check qd_bis_w22_mixed_state_fidelity_span_and_midpoint_identity_matches_derived
#check qd_bis_w22_all_cut_product_gap_and_zero_product_excess_matches_derived
#check qd_bis_w26_mixed_state_unit_deficits_and_sum_matches_derived
#check qd_bis_w26_biseparable_ensemble_zero_product_excess_and_setting_a_gap_matches_derived
#check qd_bis_w30_heterogeneous_ensemble_vs_setting_a_and_midpoint_offsets_matches_derived
#check qd_bis_w30_all_cut_product_unit_deficit_and_zero_product_endpoint_excesses_matches_derived
#check qd_bis_w34_het_b_gaps_matches_derived
#check qd_bis_w34_zero_excess_matches_derived
example :
    GHZFidelityWitness.pureFidelity targetB (zeroVector (Fin 6)) ∈
      TestablePrediction.theoreticalBound QDPhotonicObjectivityTestB :=
  qd_bis_w7_branching_vector_and_zero_product_matches_derived.2.2.2.2.1
assert_pure_kernel system_overlap_zero
assert_pure_kernel local_overlap_bounds
assert_pure_kernel rotatedProduct_halfAngles
assert_pure_kernel branchingVector_eq_targetB
assert_pure_kernel targetB_all_cut_product_bound
assert_pure_kernel targetB_biseparable_bound
assert_pure_kernel all_cut_ceiling_attained
assert_pure_kernel zero_product_fidelity
assert_pure_kernel mixed_factors_normalized
assert_pure_kernel mixedState_one
assert_pure_kernel heterogeneous_mixture_control
assert_pure_kernel targetB_not_product
assert_pure_kernel empty_rotated_branch
assert_pure_kernel empty_cut_control
assert_pure_kernel qd_all_cut_ceiling_and_interval_matches_derived
assert_pure_kernel qd_heterogeneous_cut_ensemble_matches_derived
assert_pure_kernel qd_bis_w7_branching_vector_and_zero_product_matches_derived
assert_pure_kernel qd_bis_w7_nontrivial_vs_empty_cut_separation_matches_derived
assert_pure_kernel qd_bis_w4_global_branch_orthonormality_and_strong_angles_matches_derived
assert_pure_kernel qd_bis_w4_mixed_cut_component_fidelities_and_midpoint_matches_derived
assert_pure_kernel qd_bis_w15_rotated_branch_norm_and_ceiling_midpoint_gap_matches_derived
assert_pure_kernel qd_bis_w15_mixed_states_unit_and_pointer_coherence_matches_derived
assert_pure_kernel qd_bis_w18_heterogeneous_ensemble_bounds_and_center_offset_matches_derived
assert_pure_kernel qd_bis_w18_biseparable_ceiling_margin_and_setting_a_headroom_matches_derived
assert_pure_kernel qd_bis_w22_mixed_state_fidelity_span_and_midpoint_identity_matches_derived
assert_pure_kernel qd_bis_w22_all_cut_product_gap_and_zero_product_excess_matches_derived
assert_pure_kernel qd_bis_w26_mixed_state_unit_deficits_and_sum_matches_derived
assert_pure_kernel qd_bis_w26_biseparable_ensemble_zero_product_excess_and_setting_a_gap_matches_derived
assert_pure_kernel qd_bis_w30_heterogeneous_ensemble_vs_setting_a_and_midpoint_offsets_matches_derived
assert_pure_kernel qd_bis_w30_all_cut_product_unit_deficit_and_zero_product_endpoint_excesses_matches_derived
assert_pure_kernel qd_bis_w34_het_b_gaps_matches_derived
assert_pure_kernel qd_bis_w34_zero_excess_matches_derived

end PhysProof.Validation.QDBiseparableBridge
