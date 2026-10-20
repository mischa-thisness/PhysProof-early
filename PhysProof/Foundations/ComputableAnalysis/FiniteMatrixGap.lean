import PhysProof.Foundations.ComputableAnalysis.EncodedGaussianMatrix
import PhysProof.Analysis.Hermitian.FiniteGapMesh
import Mathlib.Computability.Halting

/-!
# Effective strict bottom gap of a finite Gaussian matrix

The input is an explicit dimension and a finite row-major list of integer pairs.
Zero padding agrees with the existing matrix interpretation. All bounds and finite
searches use the actual integer encoding; the correctness bridge retains Hermiticity,
dimension at least two, and eigenvalue multiplicity.
-/

namespace PhysProof.FiniteMatrixGap

open EncodedIntegerRational EncodedGaussianMatrix

/-- A natural upper bound for the norm of one encoded Gaussian integer. -/
def codeBound (z : Code) : ℕ := z.1.natAbs + z.2.natAbs

/-- Summing all supplied coordinates also bounds every zero-padded matrix entry. -/
def entryBound (d : Data) : ℕ := (d.2.map codeBound).sum

theorem primrec_codeBound : Primrec codeBound :=
  Primrec.nat_add.comp (primrec_int_natAbs.comp Primrec.fst)
    (primrec_int_natAbs.comp Primrec.snd)

private theorem primrec_nat_sum : Primrec (List.sum : List ℕ → ℕ) := by
  exact (Primrec.list_foldr Primrec.id (Primrec.const 0)
    ((Primrec.nat_add.comp (Primrec.fst.comp Primrec.snd)
      (Primrec.snd.comp Primrec.snd)).to₂)).of_eq (fun _ => rfl)

theorem primrec_entryBound : Primrec entryBound :=
  primrec_nat_sum.comp (Primrec.list_map Primrec.snd (primrec_codeBound.comp Primrec.snd))

theorem codeBound_getD_le (l : List Code) (k : ℕ) :
    codeBound (l.getD k (0, 0)) ≤ (l.map codeBound).sum := by
  induction l generalizing k with
  | nil => simp [codeBound]
  | cons a l ih =>
    cases k with
    | zero => simp
    | succ k =>
      simpa only [List.getD_cons_succ, List.map_cons, List.sum_cons] using
        (ih k).trans (Nat.le_add_left _ _)

theorem norm_toGaussian_le (z : Code) :
    ‖GaussianInt.toComplex (toGaussian z)‖ ≤ (codeBound z : ℝ) := by
  have h := Complex.norm_le_abs_re_add_abs_im (GaussianInt.toComplex (toGaussian z))
  simpa [codeBound, GaussianInt.toComplex_def, toGaussian, Nat.cast_natAbs] using h

theorem norm_entry_le (d : Data) (i j : Fin d.1) :
    ‖GaussianInt.toComplex (toMatrix d i j)‖ ≤ (entryBound d : ℝ) := by
  exact (norm_toGaussian_le _).trans (by
    exact_mod_cast (codeBound_getD_le d.2 (i.val * d.1 + j.val)))

private theorem primrec_nat_pow : Primrec₂ ((· ^ ·) : ℕ → ℕ → ℕ) :=
  Primrec₂.unpaired'.1 Nat.Primrec.pow

theorem primrec_meshDenominator : Primrec₂ FiniteGapMesh.meshDenominator := by
  let hn : Primrec (fun p : ℕ × ℕ => p.1) := Primrec.fst
  let hB : Primrec (fun p : ℕ × ℕ => p.2) := Primrec.snd
  have hnn := Primrec.nat_mul.comp hn hn
  have hbound := primrec_nat_pow.comp
    (Primrec.nat_add.comp (Primrec.const 1)
      (Primrec.nat_mul.comp hnn (Primrec.nat_mul.comp (Primrec.const 2) hB))) hnn
  exact Primrec.nat_mul.comp
    (Primrec.nat_add.comp (Primrec.nat_mul.comp hn (Primrec.succ.comp hn))
      (Primrec.const 2)) (Primrec.succ.comp hbound)

theorem primrec_meshRadius : Primrec₂ FiniteGapMesh.meshRadius :=
  Primrec.nat_mul.comp primrec_meshDenominator
    (Primrec.succ.comp (Primrec.nat_mul.comp Primrec.fst Primrec.snd))

#check entryBound
#check norm_entry_le
#check primrec_meshDenominator

assert_pure_kernel primrec_entryBound
assert_pure_kernel norm_entry_le
assert_pure_kernel primrec_meshDenominator
assert_pure_kernel primrec_meshRadius

/-- The fixed mesh denominator and numerator radius for this input. -/
def denominator (d : Data) : ℕ := FiniteGapMesh.meshDenominator d.1 (entryBound d)
def radius (d : Data) : ℕ := FiniteGapMesh.meshRadius d.1 (entryBound d)
def numerator (d : Data) (k : ℕ) : ℤ := (k : ℤ) - (radius d : ℤ)

theorem primrec_denominator : Primrec denominator :=
  primrec_meshDenominator.comp Primrec.fst primrec_entryBound

theorem primrec_radius : Primrec radius :=
  primrec_meshRadius.comp Primrec.fst primrec_entryBound

theorem primrec_numerator : Primrec₂ numerator :=
  primrec_int_sub.comp (primrec_int_ofNat.comp Primrec.snd)
    (primrec_int_ofNat.comp (primrec_radius.comp Primrec.fst))

/-- An integer leading determinant at a rational mesh point after denominator clearing. -/
def minorCode (d : Data) (k j : ℕ) : ℤ :=
  (determinant (leadingShift d j (numerator d k) (denominator d))).1

theorem primrec_minorCode :
    Primrec (fun p : (Data × ℕ) × ℕ => minorCode p.1.1 p.1.2 p.2) := by
  have hargs : Primrec (fun p : (Data × ℕ) × ℕ =>
      (p.1.1, (p.2, (numerator p.1.1 p.1.2, (denominator p.1.1 : ℤ))))) := by
    exact (Primrec.fst.comp Primrec.fst).pair
      (Primrec.snd.pair ((primrec_numerator.comp (Primrec.fst.comp Primrec.fst)
        (Primrec.snd.comp Primrec.fst)).pair
        (primrec_int_ofNat.comp (primrec_denominator.comp (Primrec.fst.comp Primrec.fst)))))
  have hdet : Primrec (fun p : (Data × ℕ) × ℕ =>
      determinant (leadingShift p.1.1 p.2 (numerator p.1.1 p.1.2) (denominator p.1.1))) :=
    Primrec.comp
      (f := fun q : Data × (ℕ × (ℤ × ℤ)) =>
        determinant (leadingShift q.1 q.2.1 q.2.2.1 q.2.2.2))
      (g := fun p : (Data × ℕ) × ℕ =>
        (p.1.1, (p.2, (numerator p.1.1 p.1.2, (denominator p.1.1 : ℤ)))))
      primrec_shiftDeterminant hargs
  exact Primrec.comp (f := fun z : Code => z.1)
    (g := fun p : (Data × ℕ) × ℕ =>
      determinant (leadingShift p.1.1 p.2 (numerator p.1.1 p.1.2) (denominator p.1.1)))
    Primrec.fst hdet

/-- The exact number of adjacent opposite signs, computed in the integers. -/
def signChanges (d : Data) (k : ℕ) : ℕ :=
  ((List.range d.1).map fun j =>
    if minorCode d k j * minorCode d k (j + 1) < 0 then 1 else 0).sum

private theorem primrec_int_lt_zero : PrimrecPred (fun z : ℤ => z < 0) :=
  ((primrec_int_le.comp (Primrec.const 0) Primrec.id).not).of_eq (fun _ => not_le)

theorem primrec_signChanges : Primrec₂ signChanges := by
  apply primrec_nat_sum.comp
  apply Primrec.list_map (Primrec.list_range.comp (Primrec.fst.comp Primrec.fst))
  apply Primrec.ite
    (primrec_int_lt_zero.comp (primrec_int_mul.comp primrec_minorCode
      (primrec_minorCode.comp (Primrec.fst.pair (Primrec.succ.comp Primrec.snd)))))
    (Primrec.const 1) (Primrec.const 0)

private theorem primrec_bounded_forall {α : Type*} [Primcodable α]
    {P : α → ℕ → Prop} {f : α → ℕ}
    (hP : PrimrecRel P) (hf : Primrec f) :
    PrimrecPred (fun a => ∀ i < f a, P a i) := by
  have hs : PrimrecRel (fun i : ℕ => fun a : α => P a i) :=
    hP.comp Primrec.snd Primrec.fst
  exact (hs.forall_mem_list.comp (Primrec.list_range.comp hf) Primrec.id).of_eq
    (fun _ => by simp)

private theorem primrec_bounded_exists {α : Type*} [Primcodable α]
    {P : α → ℕ → Prop} {f : α → ℕ}
    (hP : PrimrecRel P) (hf : Primrec f) :
    PrimrecPred (fun a => ∃ i < f a, P a i) := by
  have hs : PrimrecRel (fun i : ℕ => fun a : α => P a i) :=
    hP.comp Primrec.snd Primrec.fst
  exact (hs.exists_mem_list.comp (Primrec.list_range.comp hf) Primrec.id).of_eq
    (fun _ => by simp)

/-- No leading determinant vanishes, and the Jacobi count is exactly one. -/
def Good (d : Data) (k : ℕ) : Prop :=
  (∀ j < d.1 + 1, j ≠ 0 → minorCode d k j ≠ 0) ∧ signChanges d k = 1

instance (d : Data) (k : ℕ) : Decidable (Good d k) := inferInstanceAs
  (Decidable ((∀ j < d.1 + 1, j ≠ 0 → minorCode d k j ≠ 0) ∧ signChanges d k = 1))

theorem primrec_good : PrimrecRel Good := by
  apply PrimrecPred.and
  · apply primrec_bounded_forall (f := fun p : Data × ℕ => p.1.1 + 1) ?_
      (Primrec.succ.comp (Primrec.fst.comp Primrec.fst))
    exact ((Primrec.eq.comp Primrec.snd (Primrec.const 0)).or
      ((Primrec.eq.comp primrec_minorCode (Primrec.const 0)).not)).of_eq
        (fun _ => by tauto)
  · exact Primrec.eq.comp primrec_signChanges (Primrec.const 1)

/-- A completely finite arithmetic predicate on the actual encoded data. -/
def Test (d : Data) : Prop :=
  2 ≤ d.1 ∧ Hermitian d ∧ ∃ k < 2 * radius d + 1, Good d k

instance (d : Data) : Decidable (Test d) := inferInstanceAs
  (Decidable (2 ≤ d.1 ∧ Hermitian d ∧ ∃ k < 2 * radius d + 1, Good d k))

theorem primrec_test : PrimrecPred Test := by
  apply (Primrec.nat_le.comp (Primrec.const 2) Primrec.fst).and
  apply primrec_hermitian.and
  exact primrec_bounded_exists primrec_good
    (Primrec.succ.comp (Primrec.nat_mul.comp (Primrec.const 2) primrec_radius))

/-- Denominator clearing multiplies the j-th minor by the positive scalar b^j. -/
theorem shiftedDeterminant_re (d : Data) (j : Fin (d.1 + 1)) (a b : ℤ)
    (hb : 0 < b) :
    ((determinant (leadingShift d j a b)).1 : ℝ) =
      (b : ℝ) ^ j.val * ComplexJacobiCount.minor
        ((toMatrix d).map GaussianInt.toComplex) ((a : ℝ) / b) j := by
  rw [determinant_re, toComplexMatrix_leadingShift]
  have hj : j.val ≤ d.1 := by omega
  have hbC : (b : ℂ) ≠ 0 := by exact_mod_cast ne_of_gt hb
  have hfrac : (b : ℂ) * (((a : ℝ) / (b : ℝ) : ℝ) : ℂ) = (a : ℂ) := by
    push_cast
    field_simp
  have heq : (b : ℂ) • ComplexJacobiCount.lead
      ((toMatrix d).map GaussianInt.toComplex) j hj - (a : ℂ) • 1 =
      (b : ℂ) • (ComplexJacobiCount.lead
        ((toMatrix d).map GaussianInt.toComplex) j hj -
        (((a : ℝ) / b : ℝ) : ℂ) • 1) := by
    rw [smul_sub, smul_smul, hfrac]
  let e : Fin j.val ≃ Fin (min j.val d.1) :=
    (Fin.castOrderIso (min_eq_left hj).symm).toEquiv
  have hreindex : ((b : ℂ) • ((toMatrix d).map GaussianInt.toComplex).submatrix
      (Fin.castLE (min_le_right j.val d.1)) (Fin.castLE (min_le_right j.val d.1)) -
      (a : ℂ) • 1).submatrix e e =
      (b : ℂ) • ComplexJacobiCount.lead
        ((toMatrix d).map GaussianInt.toComplex) j hj - (a : ℂ) • 1 := by
    ext u v
    simp only [Matrix.submatrix_apply, Matrix.sub_apply, Matrix.smul_apply,
      smul_eq_mul, Matrix.one_apply, e.injective.eq_iff]
    rfl
  have hdet := Matrix.det_submatrix_equiv_self e
    ((b : ℂ) • ((toMatrix d).map GaussianInt.toComplex).submatrix
      (Fin.castLE (min_le_right j.val d.1)) (Fin.castLE (min_le_right j.val d.1)) -
      (a : ℂ) • 1)
  rw [hreindex] at hdet
  calc
    _ = (((b : ℂ) • ComplexJacobiCount.lead
        ((toMatrix d).map GaussianInt.toComplex) j hj - (a : ℂ) • 1).det).re := by
      exact congrArg Complex.re hdet.symm
    _ = _ := by
      rw [heq, Matrix.det_smul, Fintype.card_fin]
      have hp : (b : ℂ) ^ j.val = (((b : ℝ) ^ j.val : ℝ) : ℂ) := by norm_cast
      rw [hp, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
      rfl

assert_pure_kernel primrec_test
assert_pure_kernel shiftedDeterminant_re

/-- The computed determinant has exactly the positive scaling prescribed by the mesh. -/
theorem minorCode_cast (d : Data) (k : ℕ) (j : Fin (d.1 + 1)) :
    (minorCode d k j : ℝ) = (denominator d : ℝ) ^ j.val *
      ComplexJacobiCount.minor ((toMatrix d).map GaussianInt.toComplex)
        (FiniteGapMesh.meshPoint d.1 (entryBound d) k) j := by
  have hq : 0 < (denominator d : ℤ) := by
    exact_mod_cast FiniteGapMesh.meshDenominator_pos d.1 (entryBound d)
  simpa only [minorCode, numerator, Int.cast_sub, Int.cast_natCast,
    FiniteGapMesh.meshPoint_cast, denominator, radius] using
    shiftedDeterminant_re d j (numerator d k) (denominator d) hq

theorem minorCode_ne_zero_iff (d : Data) (k : ℕ) (j : Fin (d.1 + 1)) :
    minorCode d k j ≠ 0 ↔ ComplexJacobiCount.minor
      ((toMatrix d).map GaussianInt.toComplex)
      (FiniteGapMesh.meshPoint d.1 (entryBound d) k) j ≠ 0 := by
  have hq : 0 < (denominator d : ℝ) := by
    exact_mod_cast FiniteGapMesh.meshDenominator_pos d.1 (entryBound d)
  have hc : minorCode d k j ≠ 0 ↔ (minorCode d k j : ℝ) ≠ 0 := by norm_cast
  rw [hc, minorCode_cast]
  exact mul_ne_zero_iff_left (ne_of_gt (pow_pos hq j.val))

theorem minorCode_product_neg_iff (d : Data) (k : ℕ) (j : Fin d.1) :
    minorCode d k j * minorCode d k (j.val + 1) < 0 ↔
      ComplexJacobiCount.minor ((toMatrix d).map GaussianInt.toComplex)
        (FiniteGapMesh.meshPoint d.1 (entryBound d) k) ⟨j.val, by omega⟩ *
      ComplexJacobiCount.minor ((toMatrix d).map GaussianInt.toComplex)
        (FiniteGapMesh.meshPoint d.1 (entryBound d) k) ⟨j.val + 1, by omega⟩ < 0 := by
  have hq : 0 < (denominator d : ℝ) := by
    exact_mod_cast FiniteGapMesh.meshDenominator_pos d.1 (entryBound d)
  have hc : minorCode d k j * minorCode d k (j.val + 1) < 0 ↔
      (minorCode d k j : ℝ) * (minorCode d k (j.val + 1) : ℝ) < 0 := by norm_cast
  rw [hc, minorCode_cast d k ⟨j.val, by omega⟩,
    minorCode_cast d k ⟨j.val + 1, by omega⟩]
  rw [mul_mul_mul_comm]
  exact smul_neg_iff_of_pos_left (mul_pos (pow_pos hq _) (pow_pos hq _))

private theorem sum_range_eq_fin {n : ℕ} (f : ℕ → ℕ) :
    ((List.range n).map f).sum = ∑ i : Fin n, f i.val := by
  rw [← List.sum_toFinset f List.nodup_range, List.toFinset_range]
  exact Finset.sum_range f

/-- The executable integer sum agrees with the full Jacobi count, including multiplicity. -/
theorem signChanges_eq (d : Data) (k : ℕ) :
    signChanges d k = ComplexJacobiCount.prefixChanges
      (ComplexJacobiCount.minor ((toMatrix d).map GaussianInt.toComplex)
        (FiniteGapMesh.meshPoint d.1 (entryBound d) k)) d.1 le_rfl := by
  classical
  rw [signChanges, sum_range_eq_fin]
  unfold ComplexJacobiCount.prefixChanges
  apply Finset.sum_congr rfl
  intro j _
  simp only [minorCode_product_neg_iff]

/-- Arithmetic certificates are exactly the guarded real minor certificates. -/
theorem good_iff (d : Data) (k : ℕ) :
    Good d k ↔
      (∀ j : Fin (d.1 + 1), j.val ≠ 0 →
        ComplexJacobiCount.minor ((toMatrix d).map GaussianInt.toComplex)
          (FiniteGapMesh.meshPoint d.1 (entryBound d) k) j ≠ 0) ∧
      ComplexJacobiCount.prefixChanges
        (ComplexJacobiCount.minor ((toMatrix d).map GaussianInt.toComplex)
          (FiniteGapMesh.meshPoint d.1 (entryBound d) k)) d.1 le_rfl = 1 := by
  rw [Good, signChanges_eq]
  constructor
  · rintro ⟨h, hc⟩
    refine ⟨?_, hc⟩
    intro j hj
    exact (minorCode_ne_zero_iff d k j).mp (h j j.isLt hj)
  · rintro ⟨h, hc⟩
    refine ⟨?_, hc⟩
    intro j hj hne
    exact (minorCode_ne_zero_iff d k ⟨j, hj⟩).mpr (h ⟨j, hj⟩ hne)

/-- The encoded Hermitian check is also exact after mapping into the complex numbers. -/
theorem hermitian_complex_iff (d : Data) :
    Hermitian d ↔ ((toMatrix d).map GaussianInt.toComplex).IsHermitian := by
  rw [hermitian_iff]
  symm
  exact Matrix.isHermitian_map_iff (fun z => GaussianInt.toComplex_star z)
    GaussianInt.toComplex_injective

/-- The actual spectral predicate. Low dimensions and non-Hermitian data are rejected. -/
def HasBottomGap (d : Data) : Prop :=
  ∃ hn : 2 ≤ d.1, ∃ hA : ((toMatrix d).map GaussianInt.toComplex).IsHermitian,
    hA.eigenvalues₀ ⟨d.1 - 1, by simp; omega⟩ <
      hA.eigenvalues₀ ⟨d.1 - 2, by simp; omega⟩

/-- For a supplied genuine Hermitian matrix, this is the usual strict bottom gap. -/
theorem hasBottomGap_iff (d : Data) (hn : 2 ≤ d.1)
    (hA : ((toMatrix d).map GaussianInt.toComplex).IsHermitian) :
    HasBottomGap d ↔
      hA.eigenvalues₀ ⟨d.1 - 1, by simp; omega⟩ <
        hA.eigenvalues₀ ⟨d.1 - 2, by simp; omega⟩ := by
  constructor
  · rintro ⟨_, _, h⟩
    exact h
  · intro h
    exact ⟨hn, hA, h⟩

/-- The finite search decides exactly the original strict gap of the interpreted matrix. -/
theorem test_iff_hasBottomGap (d : Data) : Test d ↔ HasBottomGap d := by
  constructor
  · rintro ⟨hn, hh, k, hk, hg⟩
    have hA := (hermitian_complex_iff d).mp hh
    refine ⟨hn, hA, ?_⟩
    have he := (FiniteGapMesh.bottom_gap_iff_exists_good_mesh hn (toMatrix d) hA
      (entryBound d) (norm_entry_le d)).mpr
      ⟨k, hk, (good_iff d k).mp hg⟩
    exact he
  · rintro ⟨hn, hA, hg⟩
    refine ⟨hn, (hermitian_complex_iff d).mpr hA, ?_⟩
    obtain ⟨k, hk, hminor, hcount⟩ :=
      (FiniteGapMesh.bottom_gap_iff_exists_good_mesh hn (toMatrix d) hA
        (entryBound d) (norm_entry_le d)).mp hg
    exact ⟨k, hk, (good_iff d k).mpr ⟨hminor, hcount⟩⟩

/-- The exact spectral predicate is primitive recursive for the existing data encoding. -/
theorem primrec_hasBottomGap : PrimrecPred HasBottomGap :=
  primrec_test.of_eq test_iff_hasBottomGap

theorem computable_hasBottomGap : ComputablePred HasBottomGap :=
  primrec_hasBottomGap.computablePred

assert_pure_kernel minorCode_cast
assert_pure_kernel minorCode_ne_zero_iff
assert_pure_kernel minorCode_product_neg_iff
assert_pure_kernel signChanges_eq
assert_pure_kernel good_iff
assert_pure_kernel hermitian_complex_iff
assert_pure_kernel hasBottomGap_iff
assert_pure_kernel test_iff_hasBottomGap
assert_pure_kernel primrec_hasBottomGap
assert_pure_kernel computable_hasBottomGap

/-- A genuine complex Hermitian matrix, with eigenvalues -1 and 1. -/
def gapControl : Data := (2, [(0, 0), (0, 1), (0, -1), (0, 0)])

/-- The selected mesh point is exactly one half, not a guessed floating approximation. -/
theorem gapControl_meshPoint :
    FiniteGapMesh.meshPoint gapControl.1 (entryBound gapControl) 3674968 = 1 / 2 := by
  norm_num [gapControl, entryBound, codeBound, FiniteGapMesh.meshPoint,
    FiniteGapMesh.meshRadius, FiniteGapMesh.meshDenominator,
    Hermitian.spectralDifferenceCoeffBound]

theorem gapControl_good : Good gapControl 3674968 := by decide

theorem gapControl_test : Test gapControl := by
  exact ⟨by decide, by decide, 3674968, by decide, gapControl_good⟩

theorem gapControl_hasBottomGap : HasBottomGap gapControl :=
  (test_iff_hasBottomGap gapControl).mp gapControl_test

/-- The zero threshold is rejected because its first leading minor vanishes. -/
theorem gapControl_zero_threshold_rejected : ¬Good gapControl 3340880 := by decide

/-- A repeated bottom eigenvalue does not pass the exact count-one test. -/
theorem zero_matrix_not_test : ¬Test (2, []) := by
  rintro ⟨_, _, k, _, hg⟩
  have h := (good_iff (2, []) k).mp hg
  have hz : ((toMatrix (2, [])).map GaussianInt.toComplex) =
      (0 : Matrix (Fin 2) (Fin 2) ℂ) := by
    ext i j
    simp [toMatrix, entry, toGaussian, GaussianInt.toComplex_def]
  rw [hz] at h
  exact (FiniteGapMesh.zero_matrix_no_good_threshold _ h.1) h.2

theorem zero_matrix_has_no_bottom_gap : ¬HasBottomGap (2, []) :=
  fun h => zero_matrix_not_test ((test_iff_hasBottomGap (2, [])).mpr h)

theorem dimension_one_rejected : ¬HasBottomGap (1, [(7, 0)]) := by
  rintro ⟨hn, _⟩
  omega

theorem dimension_zero_rejected : ¬HasBottomGap (0, []) := by
  rintro ⟨hn, _⟩
  omega

theorem nonHermitian_rejected :
    ¬HasBottomGap (2, [(0, 0), (1, 0), (0, 0), (0, 0)]) := by
  intro h
  exact nonHermitian_control
    ((test_iff_hasBottomGap (2, [(0, 0), (1, 0), (0, 0), (0, 0)])).mpr h).2.1

#check hasBottomGap_iff
#check computable_hasBottomGap
#print axioms computable_hasBottomGap

assert_pure_kernel gapControl_meshPoint
assert_pure_kernel gapControl_good
assert_pure_kernel gapControl_test
assert_pure_kernel gapControl_hasBottomGap
assert_pure_kernel gapControl_zero_threshold_rejected
assert_pure_kernel zero_matrix_not_test
assert_pure_kernel zero_matrix_has_no_bottom_gap
assert_pure_kernel dimension_one_rejected
assert_pure_kernel dimension_zero_rejected
assert_pure_kernel nonHermitian_rejected

end PhysProof.FiniteMatrixGap
