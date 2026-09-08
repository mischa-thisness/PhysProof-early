import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral
open PhysProof

def A3 : Matrix (Fin 3) (Fin 3) ℚ := !![-1, 0, -2; 0, -2, 0; -2, 0, 1]
def H3 : RatHermitian 3 := ⟨A3, by decide⟩

lemma minors_A3 (t : ℚ) :
    leadingMinorSeq (A3 - t • 1) =
      ![1, -1 - t, (1 + t) * (2 + t), -(2 + t) * (t ^ 2 - 5)] := by
  funext k
  rcases k with ⟨kv, hkv⟩
  interval_cases kv
  · simp [leadingMinorSeq]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_one]
    simp [A3, Matrix.submatrix, Fin.castLE, Matrix.one_apply]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_two]
    simp [A3, Matrix.submatrix, Fin.castLE, Matrix.one_apply]
    ring
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_three]
    simp [A3, Matrix.submatrix, Fin.castLE, Matrix.one_apply]
    ring

lemma count_A3_zero : countEigsBelow A3 0 = 2 := by
  unfold countEigsBelow; rw [minors_A3]; unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  simp [List.countP_cons] <;> norm_num

lemma count_A3_neg_two : countEigsBelow A3 (-2) = 0 := by
  unfold countEigsBelow; rw [minors_A3]; unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  simp [List.countP_cons] <;> norm_num

lemma count_A3_neg_one : countEigsBelow A3 (-1) = 1 := by
  unfold countEigsBelow; rw [minors_A3]; unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  simp [List.countP_cons]; norm_num

lemma count_A3_mid (t : ℚ) (h1 : -1 < t) (h2 : t < 0) : countEigsBelow A3 t = 2 := by
  unfold countEigsBelow; rw [minors_A3]; unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  have hp1 : 0 < (1 + t) * (2 + t) := mul_pos (by linarith) (by linarith)
  have hp2 : 0 < (-t + -2) * (t ^ 2 - 5) := mul_pos_of_neg_of_neg (by linarith) (by nlinarith)
  have hp2' : 0 < -(2 + t) * (t ^ 2 - 5) := mul_pos_of_neg_of_neg (by linarith) (by nlinarith)
  have hP : 0 < (1 + t) * (2 + t) * ((-t + -2) * (t ^ 2 - 5)) := mul_pos hp1 hp2
  have hb : (-1 - t) * ((1 + t) * (2 + t)) < 0 := mul_neg_of_neg_of_pos (by linarith) hp1
  have hb0 : (1 + t) * (2 + t) ≠ 0 := ne_of_gt hp1
  simp [List.countP_cons, hb0, hb]
  split_ifs <;> first | omega | (exfalso; linarith)

lemma bisect_A3_tail (s : ℕ) : ∀ hi : ℚ, -1 < hi → hi ≤ 0 →
    bisectInterval A3 1 (-1) hi s = (-1, -1 + (hi + 1) / 2 ^ s) := by
  induction s with
  | zero => intro hi _ _; simp [bisectInterval]
  | succ s ih =>
    intro hi h1 h2
    simp only [bisectInterval]
    have hmid1 : -1 < (-1 + hi) / 2 := by linarith
    have hmid2 : (-1 + hi) / 2 < 0 := by linarith
    rw [count_A3_mid _ hmid1 hmid2]
    simp only [show ¬ (2 ≤ 1) from by omega, if_false]
    rw [ih _ hmid1 hmid2.le]
    congr 1
    rw [pow_succ]; field_simp; ring

lemma bisect_A3_head (s : ℕ) :
    bisectInterval A3 1 (-4) 4 (s + 3) = (-1, -1 + 1 / 2 ^ s) := by
  simp only [bisectInterval]
  rw [show ((-4 : ℚ) + 4) / 2 = 0 from by norm_num, count_A3_zero]
  simp only [show ¬ (2 ≤ 1) from by omega, if_false]
  rw [show ((-4 : ℚ) + 0) / 2 = -2 from by norm_num, count_A3_neg_two]
  simp only [show (0 ≤ 1) from by omega, if_true]
  rw [show ((-2 : ℚ) + 0) / 2 = -1 from by norm_num, count_A3_neg_one]
  simp only [le_refl, if_true]
  rw [bisect_A3_tail s 0 (by norm_num) le_rfl]
  norm_num

lemma lo_A3 : eigLowerBound A3 (by omega) = -4 := by decide +kernel
lemma hi_A3 : eigUpperBound A3 (by omega) = 4 := by decide +kernel

lemma eigApprox_A3_1 (k : ℕ) :
    |eigApprox H3 (by omega) ⟨1, by omega⟩ k - (-1)| ≤ 1 / (2 * ((k : ℚ) + 1)) := by
  unfold eigApprox
  simp only
  change |bisectNth A3 1 (eigLowerBound A3 _) (eigUpperBound A3 _)
      (bisectStepsNeeded (eigUpperBound A3 _ - eigLowerBound A3 _) k) - (-1)| ≤ _
  rw [lo_A3, hi_A3]
  have hprec := bisectStepsNeeded_precision (4 - (-4)) (by norm_num) k
  generalize hst : bisectStepsNeeded (4 - (-4)) k = st at hprec ⊢
  have hst3 : 3 ≤ st := by
    by_contra hlt
    push Not at hlt
    have h2 : (2 : ℚ) ^ st ≤ 4 := by
      interval_cases st <;> norm_num
    have hk : (1 : ℚ) / (2 * ((k : ℚ) + 1)) ≤ 1 / 2 := by
      rw [div_le_div_iff₀ (by positivity) (by norm_num)]
      have : (0 : ℚ) ≤ k := by positivity
      nlinarith
    have hpos : (0 : ℚ) < 2 ^ st := by positivity
    have : (4 - (-4) : ℚ) / 2 ^ st ≥ 2 := by
      rw [ge_iff_le, le_div_iff₀ hpos]; linarith
    linarith
  obtain ⟨s, rfl⟩ : ∃ s, st = s + 3 := ⟨st - 3, by omega⟩
  rw [bisectNth_eq_midpoint, bisect_A3_head s]
  simp only
  have hpow : (0 : ℚ) < 2 ^ s := by positivity
  have hprec' : (8 : ℚ) / 2 ^ (s + 3) ≤ 1 / (2 * ((k : ℚ) + 1)) := by
    have : (4 - (-4) : ℚ) = 8 := by norm_num
    rw [this] at hprec; exact hprec
  have heq : (-1 + (-1 + 1 / 2 ^ s)) / 2 - (-1 : ℚ) = 8 / 2 ^ (s + 3) / 2 := by
    rw [pow_add]; field_simp; ring
  rw [heq, abs_of_nonneg (by positivity)]
  have h8 : (0 : ℚ) ≤ 8 / 2 ^ (s + 3) := by positivity
  linarith

lemma toReal_A3_1 : (H3.computableEigenvalues (by omega) ⟨1, by omega⟩).toReal = -1 := by
  set x := H3.computableEigenvalues (by omega) ⟨1, by omega⟩ with hx
  have hb : ∀ k : ℕ, |x.toReal - (-1)| ≤ 3 / (2 * ((k : ℝ) + 1)) := by
    intro k
    have h1 := x.error_bound k
    have h2 : |(x.approx k : ℝ) - (-1)| ≤ 1 / (2 * ((k : ℝ) + 1)) := by
      have := eigApprox_A3_1 k
      have hcast : ((|eigApprox H3 (by omega) ⟨1, by omega⟩ k - (-1)| : ℚ) : ℝ)
          ≤ ((1 / (2 * ((k : ℚ) + 1)) : ℚ) : ℝ) := by exact_mod_cast this
      push_cast at hcast
      exact hcast
    calc |x.toReal - (-1)| = |(x.toReal - (x.approx k : ℝ)) + ((x.approx k : ℝ) - (-1))| := by ring_nf
      _ ≤ |x.toReal - (x.approx k : ℝ)| + |(x.approx k : ℝ) - (-1)| := abs_add_le _ _
      _ ≤ 1 / ((k : ℝ) + 1) + 1 / (2 * ((k : ℝ) + 1)) := add_le_add h1 h2
      _ = 3 / (2 * ((k : ℝ) + 1)) := by field_simp; ring
  by_contra hne
  have hpos : 0 < |x.toReal - (-1)| := abs_pos.mpr (sub_ne_zero.mpr hne)
  obtain ⟨N, hN⟩ := exists_nat_gt (3 / (2 * |x.toReal - (-1)|))
  have := hb N
  have hN1 : (0 : ℝ) < (N : ℝ) + 1 := by positivity
  have : 3 / (2 * ((N : ℝ) + 1)) < |x.toReal - (-1)| := by
    rw [div_lt_iff₀ (by positivity)]
    have : 3 / (2 * |x.toReal - (-1)|) < (N : ℝ) + 1 := by linarith
    rw [div_lt_iff₀ (by positivity)] at this
    linarith
  linarith

lemma neg_one_not_in_spectrum : (-1 : ℝ) ∉ spectrum ℝ (H3.toRealMatrix) := by
  rw [spectrum.mem_iff, not_not]
  rw [Matrix.isUnit_iff_isUnit_det, isUnit_iff_ne_zero]
  rw [Matrix.algebraMap_eq_diagonal]
  rw [Matrix.det_fin_three]
  simp [RatHermitian.toRealMatrix, H3, A3, Matrix.diagonal]
  norm_num

noncomputable def e3 : Fin 3 → ℝ := ![-Real.sqrt 5, -2, Real.sqrt 5]

lemma two_lt_sqrt5 : (2 : ℝ) < Real.sqrt 5 := by
  rw [show (2:ℝ) = Real.sqrt 4 by rw [show (4:ℝ) = 2^2 by norm_num, Real.sqrt_sq (by norm_num)]]
  exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)


lemma mem_spec_iff (l : ℝ) : l ∈ spectrum ℝ H3.toRealMatrix ↔ (l + 2) * (l ^ 2 - 5) = 0 := by
  rw [spectrum.mem_iff, Matrix.isUnit_iff_isUnit_det, isUnit_iff_ne_zero, not_not]
  rw [Matrix.algebraMap_eq_diagonal, Matrix.det_fin_three]
  simp [RatHermitian.toRealMatrix, H3, A3, Matrix.diagonal]
  constructor
  · intro h
    have h' : (l+2)*(l^2-5) = 0 := by linear_combination h
    rcases mul_eq_zero.mp h' with h1 | h1
    · exact Or.inl h1
    · exact Or.inr h1
  · intro h
    have h' : (l+2)*(l^2-5) = 0 := by rcases h with h1|h1 <;> simp [h1]
    linear_combination h'

lemma e3_spec : ∀ j, e3 j ∈ spectrum ℝ H3.toRealMatrix := by
  intro j
  rw [mem_spec_iff]
  fin_cases j <;> simp [e3] <;> nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 5 by norm_num)]

lemma e3_mono : Monotone e3 := by
  have h := two_lt_sqrt5
  rw [Fin.monotone_iff_le_succ]
  intro i
  fin_cases i <;> simp [e3] <;> linarith

lemma e3_count : ∀ j : Fin 3, Finset.card
      (Finset.univ.filter (fun k => e3 k ≤ e3 j)) = j.val + 1 := by
  have h := two_lt_sqrt5
  have h1 : ¬ (-2 : ℝ) ≤ -Real.sqrt 5 := by push Not; linarith
  have h2 : ¬ Real.sqrt 5 ≤ -Real.sqrt 5 := by push Not; linarith
  have h3 : ¬ Real.sqrt 5 ≤ -2 := by push Not; linarith
  have h4 : -Real.sqrt 5 ≤ -2 := by linarith
  have h5 : -Real.sqrt 5 ≤ Real.sqrt 5 := by linarith
  have h6 : (-2:ℝ) ≤ Real.sqrt 5 := by linarith
  intro j
  rw [Finset.card_filter, Fin.sum_univ_three]
  fin_cases j <;> simp [e3, h1, h2, h3, h4, h5, h6]


theorem bisectLimit_is_eigenvalue_refuted : False :=
  neg_one_not_in_spectrum (toReal_A3_1 ▸ bisectLimit_is_eigenvalue H3 (by omega) ⟨1, by omega⟩)

theorem bisectNth_converges_to_ith_refuted : False := by
  have h := bisectNth_converges_to_ith H3 (by omega) ⟨1, by omega⟩ e3 e3_mono e3_spec e3_count
  rw [toReal_A3_1] at h
  simp [e3] at h

#print axioms bisectLimit_is_eigenvalue_refuted
#print axioms bisectNth_converges_to_ith_refuted
#print axioms toReal_A3_1
#print axioms e3_spec
