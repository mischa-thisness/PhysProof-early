import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

namespace PhysProof

-- stand-ins for the two module declarations this text reuses (:680 and :712)
private def sturmCounterexampleMatrix : Matrix (Fin 3) (Fin 3) ℚ :=
  !![-1, 0, -2; 0, -2, 0; -2, 0, 1]

private lemma leadingMinorSeq_sturm_neg_one :
    leadingMinorSeq (sturmCounterexampleMatrix - (-1 : ℚ) • 1) = ![1, 0, 0, 4] := by
  funext k
  rcases k with ⟨kv, hkv⟩
  interval_cases kv
  · simp [leadingMinorSeq]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_one]; simp [sturmCounterexampleMatrix]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_two]; simp [sturmCounterexampleMatrix]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_three]; simp [sturmCounterexampleMatrix]; norm_num

theorem countEigsBelow_sturm_neg_one :
    countEigsBelow sturmCounterexampleMatrix (-1) = 1 := by
  unfold countEigsBelow
  rw [leadingMinorSeq_sturm_neg_one]
  unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  simp

/-- The countermodel matrix as a `RatHermitian`. -/
private def sturmHermitian : RatHermitian 3 := ⟨sturmCounterexampleMatrix, by decide⟩

/-- The leading-minor sequence of the countermodel at an ARBITRARY threshold. -/
private lemma leadingMinorSeq_sturm_general (t : ℚ) :
    leadingMinorSeq (sturmCounterexampleMatrix - t • 1) =
      ![1, -1 - t, (1 + t) * (2 + t), -(2 + t) * (t ^ 2 - 5)] := by
  funext k
  rcases k with ⟨kv, hkv⟩
  interval_cases kv
  · simp [leadingMinorSeq]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_one]
    simp [sturmCounterexampleMatrix, Matrix.submatrix, Fin.castLE]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_two]
    simp [sturmCounterexampleMatrix, Matrix.submatrix, Fin.castLE]
    ring
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_three]
    simp [sturmCounterexampleMatrix, Matrix.submatrix, Fin.castLE]
    ring

-- (`countEigsBelow_sturm_neg_one` already exists at :712 — reused, not re-added.)

private lemma countEigsBelow_sturm_zero :
    countEigsBelow sturmCounterexampleMatrix 0 = 2 := by
  unfold countEigsBelow; rw [leadingMinorSeq_sturm_general]; unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  simp

private lemma countEigsBelow_sturm_neg_two :
    countEigsBelow sturmCounterexampleMatrix (-2) = 0 := by
  unfold countEigsBelow; rw [leadingMinorSeq_sturm_general]; unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  simp

private lemma countEigsBelow_sturm_open (t : ℚ) (h1 : -1 < t) (h2 : t < 0) :
    countEigsBelow sturmCounterexampleMatrix t = 2 := by
  unfold countEigsBelow; rw [leadingMinorSeq_sturm_general]; unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  have hp1 : 0 < (1 + t) * (2 + t) := mul_pos (by linarith) (by linarith)
  have hp2 : 0 < (-t + -2) * (t ^ 2 - 5) := mul_pos_of_neg_of_neg (by linarith) (by nlinarith)
  have hp2' : 0 < -(2 + t) * (t ^ 2 - 5) := mul_pos_of_neg_of_neg (by linarith) (by nlinarith)
  have hP : 0 < (1 + t) * (2 + t) * ((-t + -2) * (t ^ 2 - 5)) := mul_pos hp1 hp2
  have hb : (-1 - t) * ((1 + t) * (2 + t)) < 0 := mul_neg_of_neg_of_pos (by linarith) hp1
  have hb0 : (1 + t) * (2 + t) ≠ 0 := ne_of_gt hp1
  simp [List.countP_cons, hb0, hb]
  split_ifs <;> first | omega | (exfalso; linarith)

private lemma bisectInterval_sturm_tail (s : ℕ) : ∀ hi : ℚ, -1 < hi → hi ≤ 0 →
    bisectInterval sturmCounterexampleMatrix 1 (-1) hi s = (-1, -1 + (hi + 1) / 2 ^ s) := by
  induction s with
  | zero => intro hi _ _; simp [bisectInterval]
  | succ s ih =>
    intro hi h1 h2
    simp only [bisectInterval]
    have hmid1 : -1 < (-1 + hi) / 2 := by linarith
    have hmid2 : (-1 + hi) / 2 < 0 := by linarith
    rw [countEigsBelow_sturm_open _ hmid1 hmid2]
    simp only [show ¬ (2 ≤ 1) from by omega, if_false]
    rw [ih _ hmid1 hmid2.le]
    congr 1
    rw [pow_succ]; field_simp; ring

private lemma bisectInterval_sturm_head (s : ℕ) :
    bisectInterval sturmCounterexampleMatrix 1 (-4) 4 (s + 3) = (-1, -1 + 1 / 2 ^ s) := by
  simp only [bisectInterval]
  rw [show ((-4 : ℚ) + 4) / 2 = 0 from by norm_num, countEigsBelow_sturm_zero]
  simp only [show ¬ (2 ≤ 1) from by omega, if_false]
  rw [show ((-4 : ℚ) + 0) / 2 = -2 from by norm_num, countEigsBelow_sturm_neg_two]
  simp only [show (0 ≤ 1) from by omega, if_true]
  rw [show ((-2 : ℚ) + 0) / 2 = -1 from by norm_num, countEigsBelow_sturm_neg_one]
  simp only [le_refl, if_true]
  rw [bisectInterval_sturm_tail s 0 (by norm_num) le_rfl]
  norm_num

private lemma eigLowerBound_sturm : eigLowerBound sturmCounterexampleMatrix (by omega) = -4 := by
  decide +kernel

private lemma eigUpperBound_sturm : eigUpperBound sturmCounterexampleMatrix (by omega) = 4 := by
  decide +kernel

private lemma eigApprox_sturm_one (k : ℕ) :
    |eigApprox sturmHermitian (by omega) ⟨1, by omega⟩ k - (-1)| ≤ 1 / (2 * ((k : ℚ) + 1)) := by
  unfold eigApprox
  simp only
  change |bisectNth sturmCounterexampleMatrix 1
      (eigLowerBound sturmCounterexampleMatrix _) (eigUpperBound sturmCounterexampleMatrix _)
      (bisectStepsNeeded (eigUpperBound sturmCounterexampleMatrix _
        - eigLowerBound sturmCounterexampleMatrix _) k) - (-1)| ≤ _
  rw [eigLowerBound_sturm, eigUpperBound_sturm]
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
  rw [bisectNth_eq_midpoint, bisectInterval_sturm_head s]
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

/-- **The bisection limit at index 1 is exactly `-1`.** -/
private lemma computableEigenvalues_sturm_one :
    (sturmHermitian.computableEigenvalues (by omega) ⟨1, by omega⟩).toReal = -1 := by
  set x := sturmHermitian.computableEigenvalues (by omega) ⟨1, by omega⟩ with hx
  have hb : ∀ k : ℕ, |x.toReal - (-1)| ≤ 3 / (2 * ((k : ℝ) + 1)) := by
    intro k
    have h1 := x.error_bound k
    have h2 : |(x.approx k : ℝ) - (-1)| ≤ 1 / (2 * ((k : ℝ) + 1)) := by
      have := eigApprox_sturm_one k
      have hcast : ((|eigApprox sturmHermitian (by omega) ⟨1, by omega⟩ k - (-1)| : ℚ) : ℝ)
          ≤ ((1 / (2 * ((k : ℚ) + 1)) : ℚ) : ℝ) := by exact_mod_cast this
      push_cast at hcast
      exact hcast
    calc |x.toReal - (-1)| = |(x.toReal - (x.approx k : ℝ)) + ((x.approx k : ℝ) - (-1))| := by
          ring_nf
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

/-- The real spectrum of the countermodel is the root set of `(l+2)(l²-5)`. -/
private lemma mem_spectrum_sturm_iff (l : ℝ) :
    l ∈ spectrum ℝ sturmHermitian.toRealMatrix ↔ (l + 2) * (l ^ 2 - 5) = 0 := by
  rw [spectrum.mem_iff, Matrix.isUnit_iff_isUnit_det, isUnit_iff_ne_zero, not_not]
  rw [Matrix.algebraMap_eq_diagonal, Matrix.det_fin_three]
  simp [RatHermitian.toRealMatrix, sturmHermitian, sturmCounterexampleMatrix, Matrix.diagonal]
  constructor
  · intro h
    have h' : (l + 2) * (l ^ 2 - 5) = 0 := by linear_combination h
    rcases mul_eq_zero.mp h' with h1 | h1
    · exact Or.inl h1
    · exact Or.inr h1
  · intro h
    have h' : (l + 2) * (l ^ 2 - 5) = 0 := by rcases h with h1 | h1 <;> simp [h1]
    linear_combination h'

/-- `-1` is NOT an eigenvalue of the countermodel. -/
private lemma neg_one_notMem_spectrum_sturm :
    (-1 : ℝ) ∉ spectrum ℝ sturmHermitian.toRealMatrix := by
  rw [mem_spectrum_sturm_iff]
  norm_num

/-- The true spectrum of the countermodel, in increasing order. -/
private noncomputable def sturmSpectrumSorted : Fin 3 → ℝ :=
  ![-Real.sqrt 5, -2, Real.sqrt 5]

private lemma two_lt_sqrt_five : (2 : ℝ) < Real.sqrt 5 := by
  rw [show (2 : ℝ) = Real.sqrt 4 by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
  exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)

private lemma sturmSpectrumSorted_mem :
    ∀ j, sturmSpectrumSorted j ∈ spectrum ℝ sturmHermitian.toRealMatrix := by
  intro j
  rw [mem_spectrum_sturm_iff]
  fin_cases j <;> simp [sturmSpectrumSorted]

private lemma sturmSpectrumSorted_monotone : Monotone sturmSpectrumSorted := by
  have h := two_lt_sqrt_five
  rw [Fin.monotone_iff_le_succ]
  intro i
  fin_cases i <;> simp [sturmSpectrumSorted] <;> linarith

private lemma sturmSpectrumSorted_count :
    ∀ j : Fin 3, Finset.card
      (Finset.univ.filter (fun k => sturmSpectrumSorted k ≤ sturmSpectrumSorted j)) = j.val + 1 := by
  have h := two_lt_sqrt_five
  have h1 : ¬ (-2 : ℝ) ≤ -Real.sqrt 5 := by push Not; linarith
  have h2 : ¬ Real.sqrt 5 ≤ -Real.sqrt 5 := by push Not; linarith
  have h3 : ¬ Real.sqrt 5 ≤ -2 := by push Not; linarith
  have h4 : -Real.sqrt 5 ≤ -2 := by linarith
  have h5 : -Real.sqrt 5 ≤ Real.sqrt 5 := by linarith
  have h6 : (-2 : ℝ) ≤ Real.sqrt 5 := by linarith
  intro j
  rw [Finset.card_filter, Fin.sum_univ_three]
  fin_cases j <;> simp [sturmSpectrumSorted, h1, h2, h3, h4, h5, h6]

/-! ### The two hypothesis-form refutations -/

theorem bisectLimit_is_eigenvalue_hypothesis_yields_false
    (h : ∀ {n : ℕ} (H : RatHermitian n) (hn : 0 < n) (i : Fin n),
      (H.computableEigenvalues hn i).toReal ∈ spectrum ℝ (H.toRealMatrix)) :
    False :=
  neg_one_notMem_spectrum_sturm
    (computableEigenvalues_sturm_one ▸ h sturmHermitian (by omega) ⟨1, by omega⟩)

theorem bisectNth_converges_to_ith_hypothesis_yields_false
    (h : ∀ {n : ℕ} (H : RatHermitian n) (hn : 0 < n) (i : Fin n)
      (eigenvalues_sorted : Fin n → ℝ),
      Monotone eigenvalues_sorted →
      (∀ j, eigenvalues_sorted j ∈ spectrum ℝ (H.toRealMatrix)) →
      (∀ j, Finset.card
        (Finset.univ.filter (fun k => eigenvalues_sorted k ≤
            eigenvalues_sorted j)) = j.val + 1) →
      (H.computableEigenvalues hn i).toReal = eigenvalues_sorted i) :
    False := by
  have hh := h sturmHermitian (by omega) ⟨1, by omega⟩ sturmSpectrumSorted
    sturmSpectrumSorted_monotone sturmSpectrumSorted_mem sturmSpectrumSorted_count
  rw [computableEigenvalues_sturm_one] at hh
  simp [sturmSpectrumSorted] at hh

assert_no_sorry bisectLimit_is_eigenvalue_hypothesis_yields_false
assert_no_sorry bisectNth_converges_to_ith_hypothesis_yields_false
assert_pure_kernel bisectLimit_is_eigenvalue_hypothesis_yields_false
assert_pure_kernel bisectNth_converges_to_ith_hypothesis_yields_false
assert_pure_kernel computableEigenvalues_sturm_one
assert_pure_kernel neg_one_notMem_spectrum_sturm
assert_pure_kernel sturmSpectrumSorted_mem
assert_pure_kernel sturmSpectrumSorted_count

end PhysProof
