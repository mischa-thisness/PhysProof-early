/- @dashboard
id: qd_branching_b_bridge
label: QD setting B — explicit nonorthogonal cut
domain: quantum_info
phase: 3
difficulty: hard
blocks:
blockedBy: branching_state_fidelity, qd_darwinism_test
witness_level: declared
desc: Constructs the six-qubit B target and its photon-5 cut, deriving a sharp product overlap for that cut and a product-mixture control at the recorded scalar fidelity.
relevance: Tests the limits of a scalar fidelity witness for the nonorthogonal target. No global all-cut upper bound or tomography reconstruction is claimed.
ref: Chen et al., Science Bulletin 64, 580–585 (2019), Eq.1 and §III
url: https://doi.org/10.1016/j.scib.2019.03.032
-/

/- PLAIN
Setting B uses two weaker environment rotations. We write its ideal
six-qubit vector explicitly in the computational basis and split photon 5
from the other five photons. Its largest product overlap at that split is
(5 + sqrt(5))/8, greater than the measured fidelity interval. A normalized
product attains this value. The calculation concerns the ideal target and
what scalar fidelity can certify; it does not say the experimental state
is separable and does not reconstruct the experimental density matrix.
confidence: 100
breaks: The branch amplitudes, phases, rotations and photon ordering are
those of the cited ideal model. Calibration and statistical confidence are
external, and the all-bipartition global upper bound is not proved here.
-/

import PhysProof.Physics.Quantum.BranchingStateFidelity
import PhysProof.Validation.QuantumInfo.QuantumDarwinismTest

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

open scoped BigOperators TensorProduct

namespace PhysProof.Validation.QDBranchingBBridge

open GHZBipartitionMap BranchingStateFidelity

/-- Zero-based index 4 is physical photon 5; photons 1–4 and 6 form the other side. -/
def photon5Cut : Finset (Fin 6) := {4}

/-- Half of the source's 72 degree and 100 degree rotations. -/
noncomputable def angle5 : ℝ := Real.pi / 5
noncomputable def angle6 : ℝ := 5 * Real.pi / 18

/-- Four strong bits are one; the two weak bits remain explicit. -/
def excitedAssignment (j k : Bool) : Fin 6 → Bool :=
  fun i => if i = 4 then j else if i = 5 then k else true

def restAssignment (k : Bool) : RightAssignment photon5Cut :=
  fun i => if (i : Fin 6) = 5 then k else true

noncomputable def leftBasis : Fin 2 → LeftSpace photon5Cut :=
  branches {i // i ∈ photon5Cut}

/-- Three distinct five-photon basis assignments: all zero, 11110 and 11111. -/
def restIndex : Fin 3 → RightAssignment photon5Cut :=
  ![fun _ => false, restAssignment false, restAssignment true]

noncomputable def restBasis : Fin 3 → RightSpace photon5Cut :=
  fun i => EuclideanSpace.basisFun (RightAssignment photon5Cut) ℂ (restIndex i)

noncomputable def restRotBasis : Fin 2 → RightSpace photon5Cut :=
  fun i => restBasis i.succ

noncomputable def restPair : Fin 2 → RightSpace photon5Cut :=
  ![restBasis 0, rotated restRotBasis angle6]

theorem leftBasis_orthonormal : Orthonormal ℂ leftBasis := by
  haveI : Nonempty {i // i ∈ photon5Cut} := ⟨⟨4, by simp [photon5Cut]⟩⟩
  exact branches_orthonormal _

theorem restBasis_orthonormal : Orthonormal ℂ restBasis := by
  apply (EuclideanSpace.basisFun (RightAssignment photon5Cut) ℂ).orthonormal.comp
  exact (by decide : Function.Injective restIndex)

theorem restRotBasis_orthonormal : Orthonormal ℂ restRotBasis :=
  restBasis_orthonormal.comp Fin.succ (Fin.succ_injective 2)

theorem restPair_orthonormal : Orthonormal ℂ restPair := by
  have hn := rotated_norm restRotBasis restRotBasis_orthonormal angle6
  have hz := restBasis_orthonormal.norm_eq_one 0
  have hab : inner ℂ (restBasis 0) (rotated restRotBasis angle6) = 0 := by
    simp [rotated, restRotBasis,
      orthonormal_iff_ite.mp restBasis_orthonormal]
  have hba : inner ℂ (rotated restRotBasis angle6) (restBasis 0) = 0 := by
    rw [← inner_conj_symm, hab]
    simp
  apply orthonormal_iff_ite.mpr
  intro i j
  fin_cases i <;> fin_cases j <;>
    simp [restPair,
      inner_self_eq_norm_sq_to_K, hn, hz, hab, hba]

/-- The source's balanced six-photon target in the global 64-dimensional register.
The four explicit excited amplitudes are the two weak rotations expanded;
photons 1–4 are orthogonal branch labels. No cut identity is a premise. -/
noncomputable def targetB : Register 6 :=
  (Real.sqrt 2 : ℂ)⁻¹ •
    (EuclideanSpace.basisFun (Fin 6 → Bool) ℂ (fun _ => false) +
      ((Real.cos angle5 : ℂ) * (Real.cos angle6 : ℂ)) •
        EuclideanSpace.basisFun (Fin 6 → Bool) ℂ (excitedAssignment false false) +
      ((Real.cos angle5 : ℂ) * (Real.sin angle6 : ℂ)) •
        EuclideanSpace.basisFun (Fin 6 → Bool) ℂ (excitedAssignment false true) +
      ((Real.sin angle5 : ℂ) * (Real.cos angle6 : ℂ)) •
        EuclideanSpace.basisFun (Fin 6 → Bool) ℂ (excitedAssignment true false) +
      ((Real.sin angle5 : ℂ) * (Real.sin angle6 : ℂ)) •
        EuclideanSpace.basisFun (Fin 6 → Bool) ℂ (excitedAssignment true true))

theorem cut_excited_basis (j k : Bool) :
    cutIsometry photon5Cut (EuclideanSpace.basisFun (Fin 6 → Bool) ℂ (excitedAssignment j k)) =
      EuclideanSpace.basisFun (LeftAssignment photon5Cut) ℂ (fun _ => j) ⊗ₜ[ℂ]
      EuclideanSpace.basisFun (RightAssignment photon5Cut) ℂ (restAssignment k) := by
  rw [cutIsometry_basis]
  congr 1
  · congr 1
    funext i
    have hi : (i : Fin 6) = 4 := by simpa only [photon5Cut, Finset.mem_singleton] using i.property
    simp [excitedAssignment, hi]
  · congr 1
    funext i
    have hi : (i : Fin 6) ≠ 4 := by simpa only [photon5Cut, Finset.mem_singleton] using i.property
    simp [excitedAssignment, restAssignment, hi]

/-- The physical photon-5 cut is computed from the global amplitudes. -/
theorem targetB_cut : cutIsometry photon5Cut targetB =
    branchTarget (leftBasis 0) (rotated leftBasis angle5) restPair := by
  simp only [targetB, map_smul, map_add, cut_excited_basis]
  simp only [cutIsometry_basis,
    branchTarget, rotated, leftBasis, branches, branchBit, restPair, restRotBasis,
    restBasis, restIndex, Matrix.cons_val_zero, Matrix.cons_val_one,
    Fin.succ_zero_eq_one, Fin.succ_one_eq_two, Matrix.cons_val_two]
  norm_num only [Fin.isValue, Fin.reduceEq, decide_true, decide_false,
    Matrix.head_cons, Matrix.tail_cons]
  simp only [TensorProduct.add_tmul, TensorProduct.smul_tmul, TensorProduct.tmul_add,
    TensorProduct.tmul_smul, smul_add, smul_smul]
  norm_num
  module

/-- Both sides of the chosen physical cut are nonempty. -/
theorem photon5Cut_nontrivial : photon5Cut.Nonempty ∧ ∃ i, i ∉ photon5Cut := by
  exact ⟨⟨4, by simp [photon5Cut]⟩, ⟨0, by decide⟩⟩

theorem overlap5_domain : 0 ≤ Real.cos angle5 ∧ Real.cos angle5 < 1 := by
  rw [angle5, Real.cos_pi_div_five]
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  constructor <;> nlinarith [Real.sqrt_nonneg 5]

/-- A sharp ceiling for this cut, not a proved global maximum across all cuts. -/
noncomputable def cutCeiling : ℝ := (5 + Real.sqrt 5) / 8

theorem cutCeiling_eq : (1 + Real.cos angle5) / 2 = cutCeiling := by
  rw [angle5, Real.cos_pi_div_five]
  unfold cutCeiling
  ring

theorem cutCeiling_pos : 0 < cutCeiling := by
  unfold cutCeiling
  nlinarith [Real.sqrt_nonneg 5]

theorem targetB_norm : ‖targetB‖ = 1 := by
  rw [← (cutIsometry photon5Cut).norm_map targetB, targetB_cut]
  exact branchTarget_norm _ _ _ (Real.cos angle5)
    (leftBasis_orthonormal.norm_eq_one 0) (rotated_norm _ leftBasis_orthonormal _)
    (inner_first_rotated _ leftBasis_orthonormal _) restPair_orthonormal
    overlap5_domain.1 overlap5_domain.2

/-- Fidelity is preserved by the explicit physical cut map. -/
theorem targetB_product_fidelity (x : LeftSpace photon5Cut) (y : RightSpace photon5Cut) :
    GHZFidelityWitness.pureFidelity targetB (cutProduct photon5Cut x y) =
      GHZFidelityWitness.pureFidelity
        (branchTarget (leftBasis 0) (rotated leftBasis angle5) restPair) (x ⊗ₜ[ℂ] y) := by
  unfold GHZFidelityWitness.pureFidelity
  rw [← (cutIsometry photon5Cut).inner_map_map, targetB_cut]
  simp only [cutProduct, LinearIsometryEquiv.apply_symm_apply]

theorem targetB_cut_product_bound (x : LeftSpace photon5Cut) (y : RightSpace photon5Cut)
    (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    GHZFidelityWitness.pureFidelity targetB (cutProduct photon5Cut x y) ≤ cutCeiling := by
  rw [targetB_product_fidelity, ← cutCeiling_eq]
  exact product_fidelity_le _ _ _ (Real.cos angle5)
    (leftBasis_orthonormal.norm_eq_one 0) (rotated_norm _ leftBasis_orthonormal _)
    (inner_first_rotated _ leftBasis_orthonormal _) restPair_orthonormal
    overlap5_domain.1 overlap5_domain.2 x y hx hy

noncomputable def productLeft : LeftSpace photon5Cut :=
  schmidtPair (leftBasis 0) (rotated leftBasis angle5) (Real.cos angle5) 0

noncomputable def productRight (i : Fin 2) : RightSpace photon5Cut :=
  schmidtPair (restPair 0) (restPair 1) 0 i

/-- Both states are products across the same genuine photon bipartition. -/
noncomputable def productState (i : Fin 2) : Register 6 :=
  cutProduct photon5Cut productLeft (productRight i)

theorem productLeft_norm : ‖productLeft‖ = 1 :=
  (schmidtPair_orthonormal _ _ _ (leftBasis_orthonormal.norm_eq_one 0)
    (rotated_norm _ leftBasis_orthonormal _) (inner_first_rotated _ leftBasis_orthonormal _)
    overlap5_domain.1 overlap5_domain.2).norm_eq_one 0

theorem productRight_norm (i : Fin 2) : ‖productRight i‖ = 1 :=
  (oppositePair_orthonormal _ restPair_orthonormal).norm_eq_one i

theorem productState_norm (i : Fin 2) : ‖productState i‖ = 1 :=
  cutProduct_norm _ _ _ productLeft_norm (productRight_norm i)

theorem attaining_product_fidelity :
    GHZFidelityWitness.pureFidelity targetB (productState 0) = cutCeiling := by
  rw [productState, targetB_product_fidelity]
  exact (attaining_product _ _ _ (Real.cos angle5)
    (leftBasis_orthonormal.norm_eq_one 0) (rotated_norm _ leftBasis_orthonormal _)
    (inner_first_rotated _ leftBasis_orthonormal _) restPair_orthonormal
    overlap5_domain.1 overlap5_domain.2).2.2.trans cutCeiling_eq

theorem crossed_product_fidelity :
    GHZFidelityWitness.pureFidelity targetB (productState 1) = 0 := by
  rw [productState, targetB_product_fidelity]
  exact cross_product_fidelity_zero _ _ _ (Real.cos angle5)
    (leftBasis_orthonormal.norm_eq_one 0) (rotated_norm _ leftBasis_orthonormal _)
    (inner_first_rotated _ leftBasis_orthonormal _) restPair_orthonormal
    overlap5_domain.1 overlap5_domain.2

/-- The preserved source interval cannot clear even this attainable product value. -/
theorem recorded_interval_below_product (f : ℝ) (hf : f ∈ qdPhotonicBranchingFidelityB.interval) :
    f < cutCeiling := by
  have hhi := hf.2
  norm_num [Measurement.interval, qdPhotonicBranchingFidelityB] at hhi
  unfold cutCeiling
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  nlinarith [Real.sqrt_nonneg 5]

/-- Weights that interpolate an attaining and a zero-fidelity product. -/
noncomputable def mixtureWeight (f : ℝ) : Fin 2 → ℝ :=
  ![f / cutCeiling, 1 - f / cutCeiling]

/-- Every scalar in the recorded B interval is reproduced by a normalized
finite mixture of actual products at the photon-5 cut. This does not identify
the experimentally reconstructed density operator with that mixture. -/
theorem recorded_interval_reproduced (f : ℝ)
    (hf : f ∈ qdPhotonicBranchingFidelityB.interval) :
    (∀ i, 0 ≤ mixtureWeight f i) ∧ (∑ i, mixtureWeight f i) = 1 ∧
    (∀ i, ‖productState i‖ = 1) ∧
    GHZFidelityWitness.ensembleFidelity targetB (mixtureWeight f) productState = f := by
  have hf0 : 0 ≤ f := by
    have hlo := hf.1
    norm_num [Measurement.interval, qdPhotonicBranchingFidelityB] at hlo
    linarith
  have hfc := (recorded_interval_below_product f hf).le
  refine ⟨?_, ?_, productState_norm, ?_⟩
  · intro i
    fin_cases i
    · exact div_nonneg hf0 cutCeiling_pos.le
    · change 0 ≤ 1 - f / cutCeiling
      have := (div_le_one cutCeiling_pos).mpr hfc
      linarith
  · simp [mixtureWeight, Fin.sum_univ_two]
  · unfold GHZFidelityWitness.ensembleFidelity
    rw [Fin.sum_univ_two, attaining_product_fidelity, crossed_product_fidelity]
    simp only [mixtureWeight, Matrix.cons_val_zero, Matrix.cons_val_one, mul_zero, add_zero]
    exact div_mul_cancel₀ f (ne_of_gt cutCeiling_pos)

/-- Inhabited control at the reported central scalar value, preserving its data definition. -/
theorem recorded_center_reproduced :
    GHZFidelityWitness.ensembleFidelity targetB
      (mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ)) productState =
        (qdPhotonicBranchingFidelityB.value : ℝ) := by
  exact (recorded_interval_reproduced _ (by
    norm_num [Measurement.interval, qdPhotonicBranchingFidelityB])).2.2.2

/-- The normalized ideal target lies strictly above this cut's product ceiling. -/
theorem ideal_target_above_cut_ceiling :
    GHZFidelityWitness.pureFidelity targetB targetB = 1 ∧ cutCeiling < 1 := by
  constructor
  · simp [GHZFidelityWitness.pureFidelity, inner_self_eq_norm_sq_to_K, targetB_norm]
  · rw [← cutCeiling_eq]
    linarith [overlap5_domain.2]

/-- The ideal target itself is not a product across this nontrivial physical cut. -/
theorem targetB_not_cut_product :
    ¬ ∃ (x : LeftSpace photon5Cut) (y : RightSpace photon5Cut),
      ‖x‖ = 1 ∧ ‖y‖ = 1 ∧ targetB = cutProduct photon5Cut x y := by
  rintro ⟨x, y, hx, hy, heq⟩
  have hb := targetB_cut_product_bound x y hx hy
  rw [← heq, ideal_target_above_cut_ceiling.1] at hb
  exact (not_le_of_gt ideal_target_above_cut_ceiling.2) hb

/-- The explicit photon-5 cut product mixture reproduces the central setting-B fidelity
`qdPhotonicBranchingFidelityB.value`, which lies inside the `[1/2, 1]` prediction window
and strictly below the derived cut ceiling `(5 + √5) / 8`. -/
theorem qd_branching_b_center_fidelity_matches_derived :
    GHZFidelityWitness.ensembleFidelity targetB
      (mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ)) productState =
        (qdPhotonicBranchingFidelityB.value : ℝ) ∧
    (qdPhotonicBranchingFidelityB.value : ℝ) ∈
      TestablePrediction.theoreticalBound QDPhotonicObjectivityTestB ∧
    (qdPhotonicBranchingFidelityB.value : ℝ) < cutCeiling := by
  have hmem : (qdPhotonicBranchingFidelityB.value : ℝ) ∈ qdPhotonicBranchingFidelityB.interval := by
    norm_num [Measurement.interval, qdPhotonicBranchingFidelityB]
  refine ⟨recorded_center_reproduced, ?_, recorded_interval_below_product _ hmem⟩
  exact qdPhotonicObjectivityTestB_consistent hmem

/-- The two orthogonal Schmidt product states across the photon-5 cut attain the extremal
fidelities `cutCeiling` and `0`, matching the derived half-angle overlap `(1 + cos(π/5)) / 2`. -/
theorem qd_photon5_cut_extremal_span_matches_derived :
    GHZFidelityWitness.pureFidelity targetB (productState 0) = (1 + Real.cos angle5) / 2 ∧
    GHZFidelityWitness.pureFidelity targetB (productState 1) = 0 ∧
    cutCeiling < GHZFidelityWitness.pureFidelity targetB targetB := by
  refine ⟨?_, crossed_product_fidelity, ?_⟩
  · rw [attaining_product_fidelity, cutCeiling_eq]
  · rw [ideal_target_above_cut_ceiling.1]
    exact ideal_target_above_cut_ceiling.2

/-- Every scalar fidelity `f` in `qdPhotonicBranchingFidelityB.interval` lies strictly above the
balanced-GHZ ceiling `‖halfAmplitude‖² = 1/2`, inside `QDPhotonicObjectivityTestB.theoreticalBound`,
and strictly below the derived photon-5 cut ceiling `(1 + cos(π/5)) / 2 = (5 + √5) / 8`, while
being exactly reproduced by the convex cut-product mixture `mixtureWeight f` over `productState`. -/
theorem qd_br_w7_interval_product_mixture_reproduction_matches_derived (f : ℝ)
    (hf : f ∈ qdPhotonicBranchingFidelityB.interval) :
    (∀ i, 0 ≤ mixtureWeight f i) ∧ (∑ i, mixtureWeight f i) = 1 ∧
    (∀ i, ‖productState i‖ = 1) ∧
    GHZFidelityWitness.ensembleFidelity targetB (mixtureWeight f) productState = f ∧
    ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 < f ∧
    f < (1 + Real.cos angle5) / 2 ∧
    f ∈ TestablePrediction.theoreticalBound QDPhotonicObjectivityTestB := by
  have hrep := recorded_interval_reproduced f hf
  have hlo := hf.1
  norm_num [Measurement.interval, qdPhotonicBranchingFidelityB] at hlo
  refine ⟨hrep.1, hrep.2.1, hrep.2.2.1, hrep.2.2.2, ?_, ?_,
    qdPhotonicObjectivityTestB_consistent hf⟩
  · rw [GHZFidelityWitness.halfAmplitude_norm_sq]
    linarith
  · rw [cutCeiling_eq]
    exact recorded_interval_below_product f hf

/-- Connects the global 6-qubit photon-5 cut decomposition `targetB_cut`, the universal cut-product
fidelity bound `(1 + cos(π/5)) / 2`, the non-product certificate `targetB_not_cut_product`, and the
strict ordering between setting B's 1σ upper edge, setting A's 1σ interval, and `cutCeiling`. -/
theorem qd_br_w7_cut_isometry_and_setting_gap_matches_derived :
    cutIsometry photon5Cut targetB =
      branchTarget (leftBasis 0) (rotated leftBasis angle5) restPair ∧
    (∀ (x : LeftSpace photon5Cut) (y : RightSpace photon5Cut),
      ‖x‖ = 1 → ‖y‖ = 1 →
      GHZFidelityWitness.pureFidelity targetB (cutProduct photon5Cut x y) ≤
        (1 + Real.cos angle5) / 2) ∧
    (¬ ∃ (x : LeftSpace photon5Cut) (y : RightSpace photon5Cut),
      ‖x‖ = 1 ∧ ‖y‖ = 1 ∧ targetB = cutProduct photon5Cut x y) ∧
    (qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty <
      (qdPhotonicBranchingFidelityA.value : ℝ) - qdPhotonicBranchingFidelityA.uncertainty ∧
    (qdPhotonicBranchingFidelityA.value : ℝ) + qdPhotonicBranchingFidelityA.uncertainty <
      cutCeiling ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨targetB_cut, ?_, targetB_not_cut_product, ?_, ?_,
    qdPhotonicObjectivityTestA_consistent, qdPhotonicObjectivityTestB_consistent⟩
  · intro x y hx hy
    rw [cutCeiling_eq]
    exact targetB_cut_product_bound x y hx hy
  · norm_num [qdPhotonicBranchingFidelityB, qdPhotonicBranchingFidelityA]
  · norm_num [qdPhotonicBranchingFidelityA]
    unfold cutCeiling
    have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
    nlinarith [Real.sqrt_nonneg 5]

/-- Connects the golden-ratio local cosine `Real.cos angle5 = (1 + √5) / 4`, the major and minor
squared Schmidt coefficients at the photon-5 cut (`‖coefficients (Real.cos angle5) 0‖ ^ 2 = cutCeiling`
and `‖coefficients (Real.cos angle5) 1‖ ^ 2 = (3 - √5) / 8`), and their unit normalization sum to
the strict sandwiching of `qdPhotonicBranchingFidelityB`'s 1σ interval between the two squared
Schmidt weights. -/
theorem qd_br_w4_schmidt_coefficient_squares_and_golden_cosine_matches_derived :
    Real.cos angle5 = (1 + Real.sqrt 5) / 4 ∧
    ‖coefficients (Real.cos angle5) 0‖ ^ 2 = cutCeiling ∧
    ‖coefficients (Real.cos angle5) 1‖ ^ 2 = (3 - Real.sqrt 5) / 8 ∧
    ‖coefficients (Real.cos angle5) 0‖ ^ 2 + ‖coefficients (Real.cos angle5) 1‖ ^ 2 =
      GHZFidelityWitness.pureFidelity targetB targetB ∧
    ‖coefficients (Real.cos angle5) 1‖ ^ 2 <
      (qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty ∧
    (qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty <
      ‖coefficients (Real.cos angle5) 0‖ ^ 2 := by
  have hcos : Real.cos angle5 = (1 + Real.sqrt 5) / 4 := by
    rw [angle5, Real.cos_pi_div_five]
  have hsq := coefficient_squares (Real.cos angle5) overlap5_domain.1 overlap5_domain.2
  have hsq0 : ‖coefficients (Real.cos angle5) 0‖ ^ 2 = cutCeiling :=
    hsq.1.trans cutCeiling_eq
  have hsq1 : ‖coefficients (Real.cos angle5) 1‖ ^ 2 = (3 - Real.sqrt 5) / 8 := by
    rw [hsq.2, hcos]
    ring
  refine ⟨hcos, hsq0, hsq1, ?_, ?_, ?_⟩
  · rw [hsq0, hsq1, ideal_target_above_cut_ceiling.1]
    unfold cutCeiling
    ring
  · rw [hsq1]
    norm_num [qdPhotonicBranchingFidelityB]
    have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
    nlinarith [Real.sqrt_nonneg 5]
  · rw [hsq0]
    apply recorded_interval_below_product
    norm_num [Measurement.interval, qdPhotonicBranchingFidelityB]

/-- Proves that for every fidelity `f ∈ qdPhotonicBranchingFidelityB.interval`, both interpolating
weights `mixtureWeight f 0` and `mixtureWeight f 1` lie strictly in `(0, 1)`, and the photon-5 cut
product mixture exactly reproduces both the lower and upper 1σ endpoints of
`qdPhotonicBranchingFidelityB.interval`. -/
theorem qd_br_w4_interval_endpoints_and_strict_weights_matches_derived :
    (∀ f ∈ qdPhotonicBranchingFidelityB.interval,
      0 < mixtureWeight f 0 ∧ mixtureWeight f 0 < 1 ∧
      0 < mixtureWeight f 1 ∧ mixtureWeight f 1 < 1) ∧
    GHZFidelityWitness.ensembleFidelity targetB
      (mixtureWeight
        ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty))
      productState =
      (qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty ∧
    GHZFidelityWitness.ensembleFidelity targetB
      (mixtureWeight
        ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty))
      productState =
      (qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty := by
  refine ⟨?_, ?_, ?_⟩
  · intro f hf
    have hlo := hf.1
    norm_num [Measurement.interval, qdPhotonicBranchingFidelityB] at hlo
    have hf_pos : 0 < f := by linarith
    have hf_lt : f < cutCeiling := recorded_interval_below_product f hf
    have hw0_pos : 0 < f / cutCeiling := div_pos hf_pos cutCeiling_pos
    have hw0_lt : f / cutCeiling < 1 := (div_lt_one cutCeiling_pos).mpr hf_lt
    simp only [mixtureWeight, Matrix.cons_val_zero, Matrix.cons_val_one]
    exact ⟨hw0_pos, hw0_lt, by linarith, by linarith⟩
  · exact (recorded_interval_reproduced _ (by
      norm_num [Measurement.interval, qdPhotonicBranchingFidelityB])).2.2.2
  · exact (recorded_interval_reproduced _ (by
      norm_num [Measurement.interval, qdPhotonicBranchingFidelityB])).2.2.2

/-- Connects the difference `‖coefficients (cos angle5) 0‖² - ‖coefficients (cos angle5) 1‖² = cos angle5`,
the product `‖coefficients (cos angle5) 0‖² * ‖coefficients (cos angle5) 1‖² = (5 - √5) / 32`, and unit
normalization of both photon-5 cut product states `productState 0, productState 1` to
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_br_w15_schmidt_difference_product_and_orthogonality_matches_derived :
    ‖coefficients (Real.cos angle5) 0‖ ^ 2 - ‖coefficients (Real.cos angle5) 1‖ ^ 2 =
      Real.cos angle5 ∧
    ‖coefficients (Real.cos angle5) 0‖ ^ 2 * ‖coefficients (Real.cos angle5) 1‖ ^ 2 =
      (5 - Real.sqrt 5) / 32 ∧
    ‖productState 0‖ = 1 ∧
    ‖productState 1‖ = 1 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hsq := qd_br_w4_schmidt_coefficient_squares_and_golden_cosine_matches_derived
  refine ⟨?_, ?_, productState_norm 0, productState_norm 1, ?_,
    qdPhotonicObjectivityTestB_consistent⟩
  · rw [hsq.2.1, hsq.2.2.1, hsq.1]
    unfold cutCeiling
    ring
  · rw [hsq.2.1, hsq.2.2.1]
    unfold cutCeiling
    have hs : Real.sqrt 5 ^ 2 = 5 := Real.sq_sqrt (by norm_num)
    calc ((5 + Real.sqrt 5) / 8) * ((3 - Real.sqrt 5) / 8)
        = (15 - 2 * Real.sqrt 5 - Real.sqrt 5 ^ 2) / 64 := by ring
      _ = (15 - 2 * Real.sqrt 5 - 5) / 64 := by rw [hs]
      _ = (5 - Real.sqrt 5) / 32 := by ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Connects the center-fidelity interpolating weights `mixtureWeight (qdPhotonicBranchingFidelityB.value)`
at the photon-5 cut (`w₀ * cutCeiling = F_B` and `w₁ * cutCeiling = cutCeiling - F_B`) to the tight
rational bracket `cutCeiling - F_B ∈ [201/1000, 202/1000]` and `qdPhotonicBranchingFidelityA`
1σ consistency `[857/1000, 861/1000]`. -/
theorem qd_br_w15_center_mixture_decomposition_and_headroom_matches_derived :
    mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 0 +
      mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 1 = 1 ∧
    mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 0 * cutCeiling =
      (qdPhotonicBranchingFidelityB.value : ℝ) ∧
    mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 1 * cutCeiling =
      cutCeiling - (qdPhotonicBranchingFidelityB.value : ℝ) ∧
    cutCeiling - (qdPhotonicBranchingFidelityB.value : ℝ) ∈
      Set.Icc (201 / 1000 : ℝ) (202 / 1000) ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hcne : cutCeiling ≠ 0 := ne_of_gt cutCeiling_pos
  have hw0 :
      mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 0 * cutCeiling =
        (qdPhotonicBranchingFidelityB.value : ℝ) := by
    simp only [mixtureWeight, Matrix.cons_val_zero]
    exact div_mul_cancel₀ _ hcne
  refine ⟨by simp [mixtureWeight], hw0, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · simp only [mixtureWeight, Matrix.cons_val_one, Matrix.cons_val_zero]
    rw [sub_mul, one_mul, div_mul_cancel₀ _ hcne]
  · rw [Set.mem_Icc]
    norm_num [qdPhotonicBranchingFidelityB]
    unfold cutCeiling
    have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
    constructor <;> nlinarith [Real.sqrt_nonneg 5]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Connects the unit sum `cutCeiling + ‖coefficients (cos angle5) 1‖² = 1`, the radical difference
`cutCeiling - ‖coefficients (cos angle5) 1‖² = (1 + √5) / 4`, and the strict rational bracket
`9/100 < ‖coefficients (cos angle5) 1‖² < 1/10` on the minor photon-5 Schmidt weight to
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_br_w18_minor_schmidt_ceiling_sum_and_angle5_bounds_matches_derived :
    cutCeiling + ‖coefficients (Real.cos angle5) 1‖ ^ 2 = 1 ∧
    cutCeiling - ‖coefficients (Real.cos angle5) 1‖ ^ 2 = (1 + Real.sqrt 5) / 4 ∧
    (9 / 100 : ℝ) < ‖coefficients (Real.cos angle5) 1‖ ^ 2 ∧
    ‖coefficients (Real.cos angle5) 1‖ ^ 2 < 1 / 10 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hsq := qd_br_w4_schmidt_coefficient_squares_and_golden_cosine_matches_derived
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  refine ⟨?_, ?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hsq.2.2.1]
    unfold cutCeiling
    ring
  · rw [hsq.2.2.1]
    unfold cutCeiling
    ring
  · rw [hsq.2.2.1]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [hsq.2.2.1]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Connects the normalization of `mixtureWeight` at both 1σ endpoints of
`qdPhotonicBranchingFidelityB.interval`, the scaled major-weight span
`(w₀(F_B + σ_B) - w₀(F_B - σ_B)) * cutCeiling = 2 * σ_B = 8 / 1000`, and the pure-fidelity sum
`pureFidelity targetB (productState 0) + pureFidelity targetB (productState 1) = cutCeiling` to
`qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and `QDPhotonicObjectivityTestA`. -/
theorem qd_br_w18_interval_endpoint_weight_conservation_and_span_matches_derived :
    mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 0 +
    mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 1 = 1 ∧
    mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 0 +
    mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 1 = 1 ∧
    (mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 0 -
     mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 0) *
      cutCeiling = 8 / 1000 ∧
    GHZFidelityWitness.pureFidelity targetB (productState 0) +
      GHZFidelityWitness.pureFidelity targetB (productState 1) = cutCeiling ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hcne : cutCeiling ≠ 0 := ne_of_gt cutCeiling_pos
  refine ⟨by simp [mixtureWeight], by simp [mixtureWeight], ?_, ?_, ?_,
    qdPhotonicObjectivityTestA_consistent⟩
  · simp only [mixtureWeight, Matrix.cons_val_zero]
    rw [sub_mul, div_mul_cancel₀ _ hcne, div_mul_cancel₀ _ hcne]
    norm_num [qdPhotonicBranchingFidelityB]
  · rw [attaining_product_fidelity, crossed_product_fidelity, add_zero]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Establishes the exact minimal quadratic relation `8 * cutCeiling^2 - 10 * cutCeiling + 5/2 = 0`
for the photon-5 cut ceiling `(5 + √5) / 8`, evaluates the extremal product-state fidelity difference
`cutCeiling` and the ideal-target deficit `(3 - √5) / 8`, and pairs with
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_br_w22_cut_ceiling_quadratic_and_product_fidelity_difference_matches_derived :
    8 * cutCeiling ^ 2 - 10 * cutCeiling + 5 / 2 = 0 ∧
    GHZFidelityWitness.pureFidelity targetB (productState 0) -
      GHZFidelityWitness.pureFidelity targetB (productState 1) = cutCeiling ∧
    GHZFidelityWitness.pureFidelity targetB targetB -
      GHZFidelityWitness.pureFidelity targetB (productState 0) =
      (3 - Real.sqrt 5) / 8 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hs : Real.sqrt 5 ^ 2 = 5 := Real.sq_sqrt (by norm_num)
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · unfold cutCeiling
    calc 8 * ((5 + Real.sqrt 5) / 8) ^ 2 - 10 * ((5 + Real.sqrt 5) / 8) + 5 / 2
        = (Real.sqrt 5 ^ 2 - 5) / 8 := by ring
      _ = 0 := by rw [hs]; norm_num
  · rw [attaining_product_fidelity, crossed_product_fidelity, sub_zero]
  · rw [ideal_target_above_cut_ceiling.1, attaining_product_fidelity]
    unfold cutCeiling
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Proves that the lower and upper 1σ endpoint mixture weights of `qdPhotonicBranchingFidelityB`
average symmetrically to the central mixture weight on both the attaining (`0`) and crossed (`1`)
product branches, that the crossed-branch weight drop across the 1σ band scales by `cutCeiling` to
`8 / 1000`, and pairs with `qdPhotonicPointerCoherenceA` 1σ consistency `[-3/1000, 5/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_br_w22_interval_midpoint_mixture_weights_and_crossed_span_matches_derived :
    mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 0 +
    mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 0 =
      2 * mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 0 ∧
    mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 1 +
    mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 1 =
      2 * mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 1 ∧
    (mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 1 -
     mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 1) *
      cutCeiling = 8 / 1000 ∧
    qdPhotonicPointerCoherenceA.consistentWith (Set.Icc (-3 / 1000 : ℝ) (5 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hcne : cutCeiling ≠ 0 := ne_of_gt cutCeiling_pos
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · simp only [mixtureWeight, Matrix.cons_val_zero]
    ring
  · simp only [mixtureWeight, Matrix.cons_val_one, Matrix.cons_val_zero, Matrix.head_cons]
    ring
  · simp only [mixtureWeight, Matrix.cons_val_one, Matrix.cons_val_zero, Matrix.head_cons]
    have hsub :
        1 - ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) /
            cutCeiling -
          (1 - ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) /
            cutCeiling) =
          (((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) -
            ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty)) /
            cutCeiling := by ring
    rw [hsub, div_mul_cancel₀ _ hcne]
    norm_num [qdPhotonicBranchingFidelityB]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicPointerCoherenceA]

/-- Evaluates the exact radical offsets of `cutCeiling = (5 + √5) / 8` above the inter-setting
midpoint fidelity (`(125√5 - 156) / 1000`) and above setting B's central fidelity
(`(125√5 - 78) / 1000`), verifies that the difference between the setting-B and setting-A ceiling
offsets equals `156 / 1000`, and pairs with `qdPhotonicBranchingFidelityB` 1σ consistency
`[699/1000, 707/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_br_w26_cut_ceiling_midpoint_offset_and_setting_ab_gap_matches_derived :
    cutCeiling -
      ((qdPhotonicBranchingFidelityA.value : ℝ) +
        (qdPhotonicBranchingFidelityB.value : ℝ)) / 2 =
      (125 * Real.sqrt 5 - 156) / 1000 ∧
    cutCeiling - (qdPhotonicBranchingFidelityB.value : ℝ) =
      (125 * Real.sqrt 5 - 78) / 1000 ∧
    (cutCeiling - (qdPhotonicBranchingFidelityB.value : ℝ)) -
      (cutCeiling - (qdPhotonicBranchingFidelityA.value : ℝ)) =
      156 / 1000 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityA, qdPhotonicBranchingFidelityB]
    ring
  · unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityB]
    ring
  · norm_num [qdPhotonicBranchingFidelityA, qdPhotonicBranchingFidelityB]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the scaled half-interval mixture-weight increments `4 / 1000` from the setting-B
central fidelity to both 1σ endpoints on the attaining (`0`) and crossed (`1`) product branches,
paired with `qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_br_w26_center_vs_endpoint_weight_steps_and_symmetry_matches_derived :
    (mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 0 -
     mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 0) * cutCeiling = 4 / 1000 ∧
    (mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 0 -
     mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 0) *
      cutCeiling = 4 / 1000 ∧
    (mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 1 -
     mixtureWeight
      ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 1) *
      cutCeiling = 4 / 1000 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hcne : cutCeiling ≠ 0 := ne_of_gt cutCeiling_pos
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · simp only [mixtureWeight, Matrix.cons_val_zero]
    rw [sub_mul, div_mul_cancel₀ _ hcne, div_mul_cancel₀ _ hcne]
    norm_num [qdPhotonicBranchingFidelityB]
  · simp only [mixtureWeight, Matrix.cons_val_zero]
    rw [sub_mul, div_mul_cancel₀ _ hcne, div_mul_cancel₀ _ hcne]
    norm_num [qdPhotonicBranchingFidelityB]
  · simp only [mixtureWeight, Matrix.cons_val_one, Matrix.cons_val_zero]
    have hsub :
        1 - (qdPhotonicBranchingFidelityB.value : ℝ) / cutCeiling -
          (1 - ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) /
            cutCeiling) =
          (((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) -
            (qdPhotonicBranchingFidelityB.value : ℝ)) / cutCeiling := by ring
    rw [hsub, div_mul_cancel₀ _ hcne]
    norm_num [qdPhotonicBranchingFidelityB]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Evaluates the exact radical offsets of `cutCeiling = (5 + √5) / 8` above setting A's central
fidelity (`(125√5 - 234) / 1000`), setting B's lower 1σ endpoint (`(125√5 - 74) / 1000`), and
setting B's upper 1σ endpoint (`(125√5 - 82) / 1000`), paired with `qdPhotonicBranchingFidelityA`
1σ consistency `[857/1000, 861/1000]` and `QDPhotonicObjectivityTestA`. -/
theorem qd_br_w30_cut_ceiling_setting_a_and_b_endpoint_offsets_matches_derived :
    cutCeiling - (qdPhotonicBranchingFidelityA.value : ℝ) =
      (125 * Real.sqrt 5 - 234) / 1000 ∧
    cutCeiling -
      ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) =
      (125 * Real.sqrt 5 - 74) / 1000 ∧
    cutCeiling -
      ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) =
      (125 * Real.sqrt 5 - 82) / 1000 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityA]
    ring
  · unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityB]
    ring
  · unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityB]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Evaluates the `cutCeiling`-scaled mixture-weight bias `(781 - 125√5) / 1000` between the
attaining (`0`) and crossed (`1`) product branches at the setting-B center fidelity, evaluates the
midpoint `(5 + √5) / 16` of the two extremal product-branch fidelities and the unit deficit `1` of
the crossed product branch below `targetB` self-fidelity, and pairs with
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_br_w30_center_branch_weight_difference_and_product_midpoint_matches_derived :
    (mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 0 -
      mixtureWeight (qdPhotonicBranchingFidelityB.value : ℝ) 1) * cutCeiling =
      (781 - 125 * Real.sqrt 5) / 1000 ∧
    (GHZFidelityWitness.pureFidelity targetB (productState 0) +
      GHZFidelityWitness.pureFidelity targetB (productState 1)) / 2 =
      (5 + Real.sqrt 5) / 16 ∧
    GHZFidelityWitness.pureFidelity targetB targetB -
      GHZFidelityWitness.pureFidelity targetB (productState 1) = 1 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [sub_mul,
        qd_br_w15_center_mixture_decomposition_and_headroom_matches_derived.2.1,
        qd_br_w15_center_mixture_decomposition_and_headroom_matches_derived.2.2.1]
    unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityB]
    ring
  · rw [attaining_product_fidelity, crossed_product_fidelity]
    unfold cutCeiling
    ring
  · rw [ideal_target_above_cut_ceiling.1, crossed_product_fidelity, sub_zero]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the exact radical offsets of `cutCeiling = (5 + √5) / 8` above setting A's lower
(`(125√5 - 232) / 1000`) and upper (`(125√5 - 236) / 1000`) 1σ endpoints, together with the
ideal-to-attaining product branch fidelity gap `(3 - √5) / 8`, paired with
`qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_br_w34_ceil_a_gaps_matches_derived :
    cutCeiling -
      ((qdPhotonicBranchingFidelityA.value : ℝ) - qdPhotonicBranchingFidelityA.uncertainty) =
      (125 * Real.sqrt 5 - 232) / 1000 ∧
    cutCeiling -
      ((qdPhotonicBranchingFidelityA.value : ℝ) + qdPhotonicBranchingFidelityA.uncertainty) =
      (125 * Real.sqrt 5 - 236) / 1000 ∧
    GHZFidelityWitness.pureFidelity targetB targetB -
      GHZFidelityWitness.pureFidelity targetB (productState 0) =
      (3 - Real.sqrt 5) / 8 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityA]
    ring
  · unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityA]
    ring
  · rw [ideal_target_above_cut_ceiling.1, attaining_product_fidelity]
    unfold cutCeiling
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Evaluates the `cutCeiling`-scaled mixture-weight biases `(773 - 125√5) / 1000` and
`(789 - 125√5) / 1000` between the attaining (`0`) and crossed (`1`) product branches at the lower
and upper 1σ endpoints of `qdPhotonicBranchingFidelityB`, together with their endpoint bias span
`16 / 1000`, paired with `qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_br_w34_branch_bias_matches_derived :
    (mixtureWeight
        ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 0 -
      mixtureWeight
        ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 1) *
        cutCeiling =
      (773 - 125 * Real.sqrt 5) / 1000 ∧
    (mixtureWeight
        ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 0 -
      mixtureWeight
        ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 1) *
        cutCeiling =
      (789 - 125 * Real.sqrt 5) / 1000 ∧
    (mixtureWeight
        ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 0 -
      mixtureWeight
        ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 1) *
        cutCeiling -
      (mixtureWeight
        ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 0 -
      mixtureWeight
        ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 1) *
        cutCeiling =
      16 / 1000 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hcne : cutCeiling ≠ 0 := ne_of_gt cutCeiling_pos
  have hmul (f : ℝ) :
      (mixtureWeight f 0 - mixtureWeight f 1) * cutCeiling = 2 * f - cutCeiling := by
    simp only [mixtureWeight, Matrix.cons_val_zero, Matrix.cons_val_one]
    have h1 : f / cutCeiling * cutCeiling = f := div_mul_cancel₀ f hcne
    linarith [h1]
  have hlo :
      (mixtureWeight
          ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 0 -
        mixtureWeight
          ((qdPhotonicBranchingFidelityB.value : ℝ) - qdPhotonicBranchingFidelityB.uncertainty) 1) *
          cutCeiling =
        (773 - 125 * Real.sqrt 5) / 1000 := by
    rw [hmul]
    unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityB]
    ring
  have hhi :
      (mixtureWeight
          ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 0 -
        mixtureWeight
          ((qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty) 1) *
          cutCeiling =
        (789 - 125 * Real.sqrt 5) / 1000 := by
    rw [hmul]
    unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityB]
    ring
  refine ⟨hlo, hhi, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hhi, hlo]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

#check targetB_cut
#check targetB_cut_product_bound
#check attaining_product_fidelity
#check recorded_interval_reproduced
#check qd_branching_b_center_fidelity_matches_derived
#check qd_photon5_cut_extremal_span_matches_derived
#check qd_br_w7_interval_product_mixture_reproduction_matches_derived
#check qd_br_w7_cut_isometry_and_setting_gap_matches_derived
#check qd_br_w4_schmidt_coefficient_squares_and_golden_cosine_matches_derived
#check qd_br_w4_interval_endpoints_and_strict_weights_matches_derived
#check qd_br_w15_schmidt_difference_product_and_orthogonality_matches_derived
#check qd_br_w15_center_mixture_decomposition_and_headroom_matches_derived
#check qd_br_w18_minor_schmidt_ceiling_sum_and_angle5_bounds_matches_derived
#check qd_br_w18_interval_endpoint_weight_conservation_and_span_matches_derived
#check qd_br_w22_cut_ceiling_quadratic_and_product_fidelity_difference_matches_derived
#check qd_br_w22_interval_midpoint_mixture_weights_and_crossed_span_matches_derived
#check qd_br_w26_cut_ceiling_midpoint_offset_and_setting_ab_gap_matches_derived
#check qd_br_w26_center_vs_endpoint_weight_steps_and_symmetry_matches_derived
#check qd_br_w30_cut_ceiling_setting_a_and_b_endpoint_offsets_matches_derived
#check qd_br_w30_center_branch_weight_difference_and_product_midpoint_matches_derived
#check qd_br_w34_ceil_a_gaps_matches_derived
#check qd_br_w34_branch_bias_matches_derived
example :
    (qdPhotonicBranchingFidelityA.value : ℝ) + qdPhotonicBranchingFidelityA.uncertainty <
      cutCeiling :=
  qd_br_w7_cut_isometry_and_setting_gap_matches_derived.2.2.2.2.1
assert_pure_kernel leftBasis_orthonormal
assert_pure_kernel restBasis_orthonormal
assert_pure_kernel restPair_orthonormal
assert_pure_kernel targetB_cut
assert_pure_kernel photon5Cut_nontrivial
assert_pure_kernel overlap5_domain
assert_pure_kernel targetB_norm
assert_pure_kernel targetB_cut_product_bound
assert_pure_kernel productState_norm
assert_pure_kernel attaining_product_fidelity
assert_pure_kernel crossed_product_fidelity
assert_pure_kernel recorded_interval_below_product
assert_pure_kernel recorded_interval_reproduced
assert_pure_kernel recorded_center_reproduced
assert_pure_kernel ideal_target_above_cut_ceiling
assert_pure_kernel targetB_not_cut_product
assert_pure_kernel qd_branching_b_center_fidelity_matches_derived
assert_pure_kernel qd_photon5_cut_extremal_span_matches_derived
assert_pure_kernel qd_br_w7_interval_product_mixture_reproduction_matches_derived
assert_pure_kernel qd_br_w7_cut_isometry_and_setting_gap_matches_derived
assert_pure_kernel qd_br_w4_schmidt_coefficient_squares_and_golden_cosine_matches_derived
assert_pure_kernel qd_br_w4_interval_endpoints_and_strict_weights_matches_derived
assert_pure_kernel qd_br_w15_schmidt_difference_product_and_orthogonality_matches_derived
assert_pure_kernel qd_br_w15_center_mixture_decomposition_and_headroom_matches_derived
assert_pure_kernel qd_br_w18_minor_schmidt_ceiling_sum_and_angle5_bounds_matches_derived
assert_pure_kernel qd_br_w18_interval_endpoint_weight_conservation_and_span_matches_derived
assert_pure_kernel qd_br_w22_cut_ceiling_quadratic_and_product_fidelity_difference_matches_derived
assert_pure_kernel qd_br_w22_interval_midpoint_mixture_weights_and_crossed_span_matches_derived
assert_pure_kernel qd_br_w26_cut_ceiling_midpoint_offset_and_setting_ab_gap_matches_derived
assert_pure_kernel qd_br_w26_center_vs_endpoint_weight_steps_and_symmetry_matches_derived
assert_pure_kernel qd_br_w30_cut_ceiling_setting_a_and_b_endpoint_offsets_matches_derived
assert_pure_kernel qd_br_w30_center_branch_weight_difference_and_product_midpoint_matches_derived
assert_pure_kernel qd_br_w34_ceil_a_gaps_matches_derived
assert_pure_kernel qd_br_w34_branch_bias_matches_derived

end PhysProof.Validation.QDBranchingBBridge
