/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumRecordDiscrimination

/- @dashboard
id: finite_quantum_perfect_records
label: Orthogonal quantum records and perfect readout
phase: 6
difficulty: hard
blocks:
blockedBy: finite_quantum_record_discrimination
desc: Actual finite records admit perfect readout exactly when their supports are orthogonal.
relevance: Earns operational record distinguishability without changing the opaque strong-QD axiom.
ref: Watrous, The Theory of Quantum Information, Chapter 3
links:
  - Watrous, The Theory of Quantum Information, Chapter 3 | https://cs.uwaterloo.ca/~watrous/TQI/TQI.3.pdf | book
integrity: 100
findings: 0
contagion: 0
---
# Actual perfect records

Support means the actual range of the density matrix. Perfect readout means
probability one for the actual labeled Born outcome of a normalized POVM.
Zero-weight labels, when present, carry no readout requirement. The original
opaque Quantum Darwinism specification and all existing interfaces are preserved.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder
open HermitianMat

namespace PhysProof.QuantumDarwinism.FiniteQuantumPerfectRecords
open FiniteQuantumRecordDiscrimination

variable {d : Type*} [Fintype d] [DecidableEq d]

/-- Matrix multiplication annihilates exactly the appropriate actual range. -/
theorem support_le_ker_iff (A B : HermitianMat d ℂ) :
    A.support ≤ B.ker ↔ B.mat * A.mat = 0 := by
  rw [HermitianMat.support, HermitianMat.ker, LinearMap.range_le_ker_iff]
  change ((Matrix.toEuclideanCLM (n := d) (𝕜 := ℂ)) B.mat *
    (Matrix.toEuclideanCLM (n := d) (𝕜 := ℂ)) A.mat).toLinearMap = 0 ↔ _
  rw [← map_mul]
  constructor
  · intro h
    apply (Matrix.toEuclideanCLM (n := d) (𝕜 := ℂ)).injective
    rw [map_zero]
    exact ContinuousLinearMap.coe_injective h
  · intro h
    simp [h]

omit [DecidableEq d] in
theorem mul_zero_swap (A B : HermitianMat d ℂ) :
    A.mat * B.mat = 0 ↔ B.mat * A.mat = 0 := by
  constructor <;> intro h <;>
    simpa only [Matrix.conjTranspose_mul, HermitianMat.conjTranspose_mat,
      Matrix.conjTranspose_zero] using congrArg Matrix.conjTranspose h

omit [DecidableEq d] in
/-- This uses the proved PSD zero-pairing theorem, not a trace-norm inequality. -/
theorem inner_zero_iff_mul_zero (A B : HermitianMat d ℂ) (hA : 0 ≤ A) (hB : 0 ≤ B) :
    ⟪A, B⟫ = 0 ↔ A.mat * B.mat = 0 := by
  classical
  rw [HermitianMat.inner_zero_iff hA hB, support_le_ker_iff, mul_zero_swap]

theorem mul_zero_iff_support_orthogonal (A B : HermitianMat d ℂ) :
    A.mat * B.mat = 0 ↔ A.support ≤ B.supportᗮ := by
  rw [support_orthogonal_eq_range, support_le_ker_iff, mul_zero_swap]

/-- The spectral support projector has precisely the original kernel. -/
theorem supportProjection_ker (A : HermitianMat d ℂ) : A.supportProj.ker = A.ker := by
  rw [supportProj_eq_cfc]
  apply ker_cfc_eq_ker
  intro x
  split_ifs <;> simp_all

theorem supportProjection_support (A : HermitianMat d ℂ) :
    A.supportProj.support = A.support := by
  rw [← ker_orthogonal_eq_support, supportProjection_ker, ker_orthogonal_eq_support]

theorem supportProjection_isStarProjection (A : HermitianMat d ℂ) :
    IsStarProjection A.supportProj.mat := by
  constructor
  · change A.supportProj.mat * A.supportProj.mat = A.supportProj.mat
    rw [supportProj_eq_cfc, ← mat_cfc_mul_apply]
    congr 2
    funext x
    split_ifs <;> simp
  · exact A.supportProj.H

theorem supportProjection_effect (A : HermitianMat d ℂ) :
    0 ≤ A.supportProj ∧ A.supportProj ≤ 1 := by
  have hp := supportProjection_isStarProjection A
  constructor
  · exact HermitianMat.zero_le_iff.mpr (Matrix.nonneg_iff_posSemidef.mp hp.nonneg)
  · exact Matrix.le_iff.mp hp.le_one

/-- Projection onto a state's actual range leaves the state unchanged. -/
theorem supportProjection_mul_self (A : HermitianMat d ℂ) :
    A.supportProj.mat * A.mat = A.mat := by
  rw [supportProj_eq_cfc]
  calc
    _ = (A.cfc (fun x => if x = 0 then 0 else 1)).mat * (A.cfc id).mat := by rw [cfc_id]
    _ = (A.cfc (fun x => (if x = 0 then 0 else 1) * x)).mat :=
      (mat_cfc_mul_apply _ _ _).symm
    _ = A.mat := by
      convert congrArg HermitianMat.mat (cfc_id A) using 1
      congr 2
      funext x
      split_ifs <;> simp_all

theorem supportProjection_mul_zero (A B : HermitianMat d ℂ) (h : A.mat * B.mat = 0) :
    A.supportProj.mat * B.mat = 0 := by
  rw [← support_le_ker_iff, supportProjection_ker, support_le_ker_iff]
  exact h

/-- Perfect binary readout is equivalent to the actual zero matrix product. -/
theorem binaryPerfect_iff_mul_zero (ρ σ : MState d) :
    (∃ Λ : POVM (Fin 2) d, (Λ.measure ρ 0 : ℝ) = 1 ∧ (Λ.measure σ 1 : ℝ) = 1) ↔
      ρ.m * σ.m = 0 := by
  constructor
  · rintro ⟨Λ, hρ, hσ⟩
    have hn := Λ.normalized
    simp only [Fin.sum_univ_two] at hn
    have hc : Λ.mats 1 = 1 - Λ.mats 0 := by rw [← hn]; abel
    have he0 := Λ.nonneg 0
    have he1 : 0 ≤ 1 - Λ.mats 0 := by rw [← hc]; exact Λ.nonneg 1
    have hρ0 : ⟪1 - Λ.mats 0, ρ.M⟫ = 0 := by
      change ⟪Λ.mats 0, ρ.M⟫ = 1 at hρ
      simp [HermitianMat.inner_sub_right, ρ.tr, hρ]
    have hσ0 : ⟪Λ.mats 0, σ.M⟫ = 0 := by
      change ⟪Λ.mats 1, σ.M⟫ = 1 at hσ
      rw [hc] at hσ
      simp only [HermitianMat.inner_sub_right, one_inner, σ.tr] at hσ
      linarith
    have hρm := (inner_zero_iff_mul_zero _ _ he1 ρ.nonneg).mp hρ0
    have hσm := (inner_zero_iff_mul_zero _ _ he0 σ.nonneg).mp hσ0
    change (Λ.mats 0).mat * σ.m = 0 at hσm
    have hρe : ρ.m * (Λ.mats 0).mat = ρ.m := by
      have ht := (mul_zero_swap _ _).mp hρm
      change ρ.m * (1 - (Λ.mats 0).mat) = 0 at ht
      rw [mul_sub, mul_one, sub_eq_zero] at ht
      exact ht.symm
    calc
      ρ.m * σ.m = (ρ.m * (Λ.mats 0).mat) * σ.m := by rw [hρe]
      _ = 0 := by rw [mul_assoc, hσm, mul_zero]
  · intro h
    let P := ρ.M.supportProj
    let Λ := effectPOVM P (supportProjection_effect ρ.M).1 (supportProjection_effect ρ.M).2
    have hPρ := supportProjection_mul_self ρ.M
    have hPσ := supportProjection_mul_zero ρ.M σ.M h
    change P.mat * σ.m = 0 at hPσ
    refine ⟨Λ, ?_, ?_⟩
    · change ⟪P, ρ.M⟫ = 1
      rw [inner_eq_re_trace, hPρ]
      exact (trace_eq_re_trace ρ.M).symm.trans ρ.tr
    · change ⟪1 - P, σ.M⟫ = 1
      rw [inner_eq_re_trace]
      change ((1 - P.mat) * σ.m).trace.re = 1
      rw [sub_mul, one_mul, hPσ, sub_zero]
      exact (trace_eq_re_trace σ.M).symm.trans σ.tr

theorem traceDistance_one_iff_support_orthogonal (ρ σ : MState d) :
    TrDistance ρ σ = 1 ↔ ρ.M.support ≤ σ.M.supportᗮ := by
  rw [← perfect_readout_iff, binaryPerfect_iff_mul_zero]
  exact mul_zero_iff_support_orthogonal ρ.M σ.M

theorem supportProjection_mul_supportProjection_zero (A B : HermitianMat d ℂ)
    (h : A.mat * B.mat = 0) : A.supportProj.mat * B.supportProj.mat = 0 := by
  rw [← support_le_ker_iff, supportProjection_support, supportProjection_ker,
    support_le_ker_iff]
  exact h

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

omit [DecidableEq d] [Fintype ι] [DecidableEq ι] in
theorem sum_isStarProjection (P : ι → HermitianMat d ℂ)
    (hP : ∀ i, IsStarProjection (P i).mat)
    (hz : ∀ i j, i ≠ j → (P i).mat * (P j).mat = 0) (s : Finset ι) :
    IsStarProjection (∑ i ∈ s, (P i).mat) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert i s hi ih =>
    rw [Finset.sum_insert hi]
    apply (hP i).add ih
    rw [Finset.mul_sum]
    apply Finset.sum_eq_zero
    intro j hj
    exact hz i j (by intro h; subst j; exact hi hj)

/-- Only selected labels contribute support projections; unselected states stay unrestricted. -/
def selectedProjection (a : Finset ι) (ρ : ι → MState d) (i : ι) : HermitianMat d ℂ :=
  if i ∈ a then (ρ i).M.supportProj else 0

#check selectedProjection

omit [Fintype ι] in
theorem selectedProjection_isStarProjection (a : Finset ι) (ρ : ι → MState d) (i : ι) :
    IsStarProjection (selectedProjection a ρ i).mat := by
  classical
  unfold selectedProjection
  split_ifs
  · exact supportProjection_isStarProjection _
  · exact IsStarProjection.zero _

omit [Fintype ι] in
theorem selectedProjection_mul_zero (a : Finset ι) (ρ : ι → MState d)
    (horth : ∀ i ∈ a, ∀ j ∈ a, i ≠ j → (ρ i).m * (ρ j).m = 0)
    (i j : ι) (hij : i ≠ j) :
    (selectedProjection a ρ i).mat * (selectedProjection a ρ j).mat = 0 := by
  classical
  unfold selectedProjection
  split_ifs with hi hj hj
  · exact supportProjection_mul_supportProjection_zero _ _ (horth i hi j hj hij)
  all_goals simp

theorem selectedComplement_nonneg (a : Finset ι) (ρ : ι → MState d)
    (horth : ∀ i ∈ a, ∀ j ∈ a, i ≠ j → (ρ i).m * (ρ j).m = 0) :
    0 ≤ 1 - ∑ i, selectedProjection a ρ i := by
  have hp := sum_isStarProjection (selectedProjection a ρ)
    (selectedProjection_isStarProjection a ρ) (selectedProjection_mul_zero a ρ horth)
    Finset.univ
  apply HermitianMat.zero_le_iff.mpr
  apply Matrix.nonneg_iff_posSemidef.mp
  simpa only [mat_sub, mat_one, mat_finset_sum] using hp.one_sub_nonneg

/-- Complete the selected support projections by assigning their positive complement
    to one explicit default outcome. The default need not be selected. -/
def selectedPOVM (i0 : ι) (a : Finset ι) (ρ : ι → MState d)
    (horth : ∀ i ∈ a, ∀ j ∈ a, i ≠ j → (ρ i).m * (ρ j).m = 0) : POVM ι d where
  mats i := selectedProjection a ρ i +
    if i = i0 then 1 - ∑ j, selectedProjection a ρ j else 0
  nonneg i := by
    apply add_nonneg
    · exact HermitianMat.zero_le_iff.mpr (Matrix.nonneg_iff_posSemidef.mp
        (selectedProjection_isStarProjection a ρ i).nonneg)
    · split_ifs
      · exact selectedComplement_nonneg a ρ horth
      · exact le_rfl
  normalized := by
    rw [Finset.sum_add_distrib]
    simp

#check selectedPOVM

omit [Fintype ι] in
theorem selectedProjection_mul_state (a : Finset ι) (ρ : ι → MState d)
    (horth : ∀ i ∈ a, ∀ j ∈ a, i ≠ j → (ρ i).m * (ρ j).m = 0)
    (i : ι) (hi : i ∈ a) (j : ι) :
    (selectedProjection a ρ j).mat * (ρ i).m = if j = i then (ρ i).m else 0 := by
  classical
  by_cases hji : j = i
  · subst j
    simp only [selectedProjection, hi, if_true]
    exact supportProjection_mul_self _
  · rw [if_neg hji]
    unfold selectedProjection
    split_ifs with hj
    · exact supportProjection_mul_zero _ _ (horth j hj i hi hji)
    · simp

/-- Every selected state's correct Born outcome has probability one. -/
theorem selectedPOVM_perfect (i0 : ι) (a : Finset ι) (ρ : ι → MState d)
    (horth : ∀ i ∈ a, ∀ j ∈ a, i ≠ j → (ρ i).m * (ρ j).m = 0)
    (i : ι) (hi : i ∈ a) : ( (selectedPOVM i0 a ρ horth).measure (ρ i) i : ℝ) = 1 := by
  have hsum : (∑ j, selectedProjection a ρ j).mat * (ρ i).m = (ρ i).m := by
    rw [mat_finset_sum, Finset.sum_mul]
    simp_rw [selectedProjection_mul_state a ρ horth i hi]
    simp
  have hc : (1 - ∑ j, selectedProjection a ρ j).mat * (ρ i).m = 0 := by
    rw [mat_sub, mat_one, sub_mul, one_mul, hsum, sub_self]
  change ⟪(selectedPOVM i0 a ρ horth).mats i, (ρ i).M⟫ = 1
  rw [inner_eq_re_trace]
  change ((selectedProjection a ρ i +
    if i = i0 then 1 - ∑ j, selectedProjection a ρ j else 0).mat * (ρ i).m).trace.re = 1
  rw [mat_add, add_mul, selectedProjection_mul_state a ρ horth i hi i, if_pos rfl]
  split_ifs
  · rw [hc, add_zero]
    exact (trace_eq_re_trace (ρ i).M).symm.trans (ρ i).tr
  · simp only [mat_zero, zero_mul, add_zero]
    exact (trace_eq_re_trace (ρ i).M).symm.trans (ρ i).tr

omit [DecidableEq ι] in
theorem povm_effect_le_one (Λ : POVM ι d) (i : ι) : Λ.mats i ≤ 1 := by
  classical
  rw [← Λ.normalized]
  exact Finset.single_le_sum (fun j _ => Λ.nonneg j) (Finset.mem_univ i)

/- A normalized POVM cannot perfectly label two overlapping density supports. -/
omit [DecidableEq ι] in
theorem perfect_labels_mul_zero (Λ : POVM ι d) (ρ : ι → MState d)
    (i j : ι) (hij : i ≠ j) (hi : (Λ.measure (ρ i) i : ℝ) = 1)
    (hj : (Λ.measure (ρ j) j : ℝ) = 1) : (ρ i).m * (ρ j).m = 0 := by
  classical
  have hj' : Λ.measure (ρ j) j = 1 := Subtype.ext hj
  have hd := ProbDistribution.constant_of_exists_one hj'
  have hz : (Λ.measure (ρ j) i : ℝ) = 0 := by rw [hd]; simp [Ne.symm hij]
  apply (binaryPerfect_iff_mul_zero (ρ i) (ρ j)).mp
  refine ⟨effectPOVM (Λ.mats i) (Λ.nonneg i) (povm_effect_le_one Λ i), hi, ?_⟩
  change ⟪1 - Λ.mats i, (ρ j).M⟫ = 1
  change ⟪Λ.mats i, (ρ j).M⟫ = 0 at hz
  simp [HermitianMat.inner_sub_right, (ρ j).tr, hz]

/- The explicit default label excludes the impossible empty-outcome POVM case. -/
omit [DecidableEq ι] in
theorem finite_perfect_readout_iff (i0 : ι) (ρ : ι → MState d) :
    (∃ Λ : POVM ι d, ∀ i, (Λ.measure (ρ i) i : ℝ) = 1) ↔
      ∀ i j, i ≠ j → (ρ i).m * (ρ j).m = 0 := by
  classical
  constructor
  · rintro ⟨Λ, hΛ⟩ i j hij
    exact perfect_labels_mul_zero Λ ρ i j hij (hΛ i) (hΛ j)
  · intro horth
    have ha : ∀ i ∈ (Finset.univ : Finset ι), ∀ j ∈ Finset.univ,
        i ≠ j → (ρ i).m * (ρ j).m = 0 := fun i _ j _ hij => horth i j hij
    exact ⟨selectedPOVM i0 Finset.univ ρ ha,
      fun i => selectedPOVM_perfect i0 Finset.univ ρ ha i (Finset.mem_univ i)⟩

omit [DecidableEq ι] in
omit [DecidableEq ι] in
theorem finite_perfect_readout_iff_supports (i0 : ι) (ρ : ι → MState d) :
    (∃ Λ : POVM ι d, ∀ i, (Λ.measure (ρ i) i : ℝ) = 1) ↔
      ∀ i j, i ≠ j → (ρ i).M.support ≤ (ρ j).M.supportᗮ := by
  classical
  rw [finite_perfect_readout_iff i0 ρ]
  constructor
  · intro h i j hij
    exact (mul_zero_iff_support_orthogonal _ _).mp (h i j hij)
  · intro h i j hij
    exact (mul_zero_iff_support_orthogonal _ _).mpr (h i j hij)

/-- Success for a specified prior; zero weights impose no operational requirement. -/
def weightedSuccess (w : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM ι d) : ℝ :=
  ∑ i, (w i : ℝ) * (Λ.measure (ρ i) i : ℝ)

#check weightedSuccess

omit [DecidableEq ι] in
theorem weightedSuccess_eq_one_iff (w : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM ι d) : weightedSuccess w ρ Λ = 1 ↔
      ∀ i, w i ≠ 0 → (Λ.measure (ρ i) i : ℝ) = 1 := by
  classical
  have hnonneg : ∀ i, 0 ≤ (w i : ℝ) * (1 - (Λ.measure (ρ i) i : ℝ)) :=
    fun i => mul_nonneg (w i).2.1 (sub_nonneg.mpr (Λ.measure (ρ i) i).2.2)
  have hsum : ∑ i, (w i : ℝ) * (1 - (Λ.measure (ρ i) i : ℝ)) =
      1 - weightedSuccess w ρ Λ := by
    simp_rw [mul_sub, mul_one]
    rw [Finset.sum_sub_distrib, w.normalized]
    rfl
  constructor
  · intro h i hi
    have hz : ∑ j, (w j : ℝ) * (1 - (Λ.measure (ρ j) j : ℝ)) = 0 := by
      rw [hsum, h, sub_self]
    have he := (Finset.sum_eq_zero_iff_of_nonneg (fun j _ => hnonneg j)).mp hz i
      (Finset.mem_univ i)
    have hw : (w i : ℝ) ≠ 0 := fun hc => hi (Subtype.ext hc)
    exact sub_eq_zero.mp ((mul_eq_zero.mp he).resolve_left hw) |>.symm
  · intro h
    have hz : ∑ i, (w i : ℝ) * (1 - (Λ.measure (ρ i) i : ℝ)) = 0 := by
      apply Finset.sum_eq_zero
      intro i _
      by_cases hi : w i = 0
      · simp [hi]
      · rw [h i hi, sub_self, mul_zero]
    linarith

omit [DecidableEq ι] in
theorem weighted_perfect_readout_iff (w : ProbDistribution ι) (ρ : ι → MState d) :
    (∃ Λ : POVM ι d, weightedSuccess w ρ Λ = 1) ↔
      ∀ i j, i ≠ j → w i ≠ 0 → w j ≠ 0 → (ρ i).m * (ρ j).m = 0 := by
  classical
  constructor
  · rintro ⟨Λ, hΛ⟩ i j hij hi hj
    have h := (weightedSuccess_eq_one_iff w ρ Λ).mp hΛ
    exact perfect_labels_mul_zero Λ ρ i j hij (h i hi) (h j hj)
  · intro horth
    let a : Finset ι := Finset.univ.filter fun i => w i ≠ 0
    have ha : ∀ i ∈ a, ∀ j ∈ a, i ≠ j → (ρ i).m * (ρ j).m = 0 := by
      intro i hi j hj hij
      exact horth i j hij (Finset.mem_filter.mp hi).2 (Finset.mem_filter.mp hj).2
    let i0 : ι := Classical.choice w.nonempty
    refine ⟨selectedPOVM i0 a ρ ha, (weightedSuccess_eq_one_iff w ρ _).mpr ?_⟩
    intro i hi
    exact selectedPOVM_perfect i0 a ρ ha i (Finset.mem_filter.mpr ⟨Finset.mem_univ i, hi⟩)

omit [DecidableEq ι] in
omit [DecidableEq ι] in
theorem weighted_perfect_readout_iff_supports (w : ProbDistribution ι) (ρ : ι → MState d) :
    (∃ Λ : POVM ι d, weightedSuccess w ρ Λ = 1) ↔
      ∀ i j, i ≠ j → w i ≠ 0 → w j ≠ 0 →
        (ρ i).M.support ≤ (ρ j).M.supportᗮ := by
  classical
  rw [weighted_perfect_readout_iff w ρ]
  constructor
  · intro h i j hij hi hj
    exact (mul_zero_iff_support_orthogonal _ _).mp (h i j hij hi hj)
  · intro h i j hij hi hj
    exact (mul_zero_iff_support_orthogonal _ _).mpr (h i j hij hi hj)

/-- Three genuinely mixed records, each uniform on its own two-dimensional block. -/
def blockRecord (i : Fin 3) : MState (Fin 3 × Fin 2) :=
  MState.ofClassical (ProbDistribution.mk'
    (fun j => if j.1 = i then 1 / 2 else 0)
    (by intro j; split_ifs <;> norm_num)
    (by norm_num [Fintype.sum_prod_type, Fin.sum_univ_two, Finset.sum_add_distrib]))

#check blockRecord

@[simp] private theorem mk'_coe {X : Type*} [Fintype X] (f : X → ℝ) (h1 h2) (x : X) :
    ((ProbDistribution.mk' f h1 h2) x : ℝ) = f x := rfl

theorem blockRecord_matrix (i : Fin 3) :
    (blockRecord i).m = Matrix.diagonal
      (fun j : Fin 3 × Fin 2 => if j.1 = i then (1 / 2 : ℂ) else 0) := by
  unfold blockRecord
  rw [← MState.mat_M, MState.coe_ofClassical, HermitianMat.diagonal_mat]
  ext j k
  simp only [Matrix.diagonal_apply, mk'_coe]
  split_ifs <;> norm_num

theorem blockRecord_orthogonal (i j : Fin 3) (hij : i ≠ j) :
    (blockRecord i).m * (blockRecord j).m = 0 := by
  rw [blockRecord_matrix, blockRecord_matrix, Matrix.diagonal_mul_diagonal]
  have he : (fun k : Fin 3 × Fin 2 =>
      (if k.1 = i then (1 / 2 : ℂ) else 0) *
      (if k.1 = j then (1 / 2 : ℂ) else 0)) = fun _ => 0 := by
    funext k
    split_ifs <;> simp_all
  rw [he, Matrix.diagonal_zero]

theorem blockRecord_mixed (i : Fin 3) :
    (blockRecord i).m * (blockRecord i).m ≠ (blockRecord i).m := by
  intro h
  have he := congrArg (fun A : Matrix (Fin 3 × Fin 2) (Fin 3 × Fin 2) ℂ =>
    (A (i, 0) (i, 0)).re) h
  rw [blockRecord_matrix, Matrix.diagonal_mul_diagonal] at he
  norm_num [Matrix.diagonal_apply] at he

/-- Nondegenerate three-label perfect readout, with every record mixed. -/
theorem three_mixed_records_control :
    (∃ Λ : POVM (Fin 3) (Fin 3 × Fin 2),
      ∀ i, (Λ.measure (blockRecord i) i : ℝ) = 1) ∧
    (∀ i, (blockRecord i).m * (blockRecord i).m ≠ (blockRecord i).m) := by
  exact ⟨(finite_perfect_readout_iff 0 blockRecord).mpr blockRecord_orthogonal,
    blockRecord_mixed⟩

/-- A concrete three-label ensemble containing the earlier noncommuting mixed pair. -/
def nonorthogonalRecords : Fin 3 → MState (Fin 2) :=
  ![zState ⟨1 / 2, by norm_num⟩, xState ⟨1 / 2, by norm_num⟩, basisZero]

theorem nonorthogonal_records_obstruction :
    ¬ ∃ Λ : POVM (Fin 3) (Fin 2),
      ∀ i, (Λ.measure (nonorthogonalRecords i) i : ℝ) = 1 := by
  intro h
  have hp := (finite_perfect_readout_iff 0 nonorthogonalRecords).mp h
  have h01 := hp 0 1 (by decide)
  have h10 := hp 1 0 (by decide)
  have hn := states_noncommute (⟨1 / 2, by norm_num⟩ : Prob) (by norm_num)
  apply hn
  exact h01.trans h10.symm

/-- The inactive third label duplicates the first actual state. -/
def inactiveRecords : Fin 3 → MState (Fin 2) := ![basisZero, basisOne, basisZero]

def inactivePrior : ProbDistribution (Fin 3) := ProbDistribution.mk' ![1 / 2, 1 / 2, 0]
  (by intro i; fin_cases i <;> norm_num) (by norm_num [Fin.sum_univ_succ])

#check inactiveRecords
#check inactivePrior

theorem basisZero_mul_self_ne_zero : basisZero.m * basisZero.m ≠ 0 := by
  intro h
  have he := congrArg (fun A : Matrix (Fin 2) (Fin 2) ℂ => (A 0 0).re) h
  norm_num [basisZero, MState.m, MState.ofClassical, HermitianMat.diagonal,
    ProbDistribution.coin, ProbDistribution.funlike_apply, Matrix.mul_apply,
    Fin.sum_univ_two, -HermitianMat.mat_apply] at he

/-- Weighted success permits an inactive overlapping record; unweighted success does not. -/
theorem inactive_nonorthogonal_control :
    inactivePrior 2 = 0 ∧
    (inactiveRecords 0).m * (inactiveRecords 2).m ≠ 0 ∧
    (∃ Λ : POVM (Fin 3) (Fin 2), weightedSuccess inactivePrior inactiveRecords Λ = 1) ∧
    ¬ (∃ Λ : POVM (Fin 3) (Fin 2),
      ∀ i, (Λ.measure (inactiveRecords i) i : ℝ) = 1) := by
  have h01 : basisZero.m * basisOne.m = 0 :=
    (binaryPerfect_iff_mul_zero _ _).mp ⟨basisPOVM, orthogonal_control.1,
      orthogonal_control.2.1⟩
  have h10 : basisOne.m * basisZero.m = 0 := (mul_zero_swap _ _).mp h01
  refine ⟨?_, basisZero_mul_self_ne_zero, ?_, ?_⟩
  · rfl
  · apply (weighted_perfect_readout_iff inactivePrior inactiveRecords).mpr
    intro i j hij hi hj
    have hi2 : i ≠ 2 := by rintro rfl; exact hi rfl
    have hj2 : j ≠ 2 := by rintro rfl; exact hj rfl
    fin_cases i <;> fin_cases j <;>
      simp_all [inactivePrior, inactiveRecords, ProbDistribution.mk',
        ProbDistribution.funlike_apply]
  · intro h
    have hz := (finite_perfect_readout_iff 0 inactiveRecords).mp h 0 2 (by decide)
    exact basisZero_mul_self_ne_zero hz

assert_pure_kernel HermitianMat.inner_zero_iff
assert_pure_kernel HermitianMat.ker_cfc_eq_ker
assert_pure_kernel HermitianMat.supportProj_eq_cfc
assert_pure_kernel support_le_ker_iff
assert_pure_kernel mul_zero_swap
assert_pure_kernel inner_zero_iff_mul_zero
assert_pure_kernel mul_zero_iff_support_orthogonal
assert_pure_kernel supportProjection_ker
assert_pure_kernel supportProjection_support
assert_pure_kernel supportProjection_isStarProjection
assert_pure_kernel supportProjection_effect
assert_pure_kernel supportProjection_mul_self
assert_pure_kernel supportProjection_mul_zero
assert_pure_kernel binaryPerfect_iff_mul_zero
assert_pure_kernel traceDistance_one_iff_support_orthogonal
assert_pure_kernel supportProjection_mul_supportProjection_zero
assert_pure_kernel sum_isStarProjection
assert_pure_kernel selectedComplement_nonneg
assert_pure_kernel selectedPOVM
assert_pure_kernel selectedPOVM_perfect
assert_pure_kernel perfect_labels_mul_zero
assert_pure_kernel finite_perfect_readout_iff
assert_pure_kernel finite_perfect_readout_iff_supports
assert_pure_kernel weightedSuccess_eq_one_iff
assert_pure_kernel weighted_perfect_readout_iff
assert_pure_kernel weighted_perfect_readout_iff_supports
assert_pure_kernel blockRecord
assert_pure_kernel blockRecord_orthogonal
assert_pure_kernel blockRecord_mixed
assert_pure_kernel three_mixed_records_control
assert_pure_kernel nonorthogonal_records_obstruction
assert_pure_kernel inactivePrior
assert_pure_kernel basisZero_mul_self_ne_zero
assert_pure_kernel inactive_nonorthogonal_control

#print axioms inner_zero_iff_mul_zero
#print axioms mul_zero_iff_support_orthogonal
#print axioms binaryPerfect_iff_mul_zero
#print axioms traceDistance_one_iff_support_orthogonal
#print axioms selectedComplement_nonneg
#print axioms selectedPOVM
#print axioms selectedPOVM_perfect
#print axioms finite_perfect_readout_iff
#print axioms finite_perfect_readout_iff_supports
#print axioms weightedSuccess_eq_one_iff
#print axioms weighted_perfect_readout_iff
#print axioms weighted_perfect_readout_iff_supports
#print axioms three_mixed_records_control
#print axioms nonorthogonal_records_obstruction
#print axioms inactive_nonorthogonal_control

end PhysProof.QuantumDarwinism.FiniteQuantumPerfectRecords
