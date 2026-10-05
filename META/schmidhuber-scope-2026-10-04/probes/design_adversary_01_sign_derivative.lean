import Mathlib

/-! Scoping file (designer, lens "adversary", 2026-10-04). Not a tracked module.

Paper S3.3: beauty B(D | O, t) is "proportional to the number of bits required to encode D".
Paper S3.4 eq. (1): I(D | O, t) = dB(D | O, t)/dt, "requiring fewer and fewer bits".

A1. Sign: with B = k * bits and strict progress, I > 0 iff k < 0.
A2. Derivative: an integer-valued code length has derivative 0 wherever it has one. -/

namespace SchmidhuberScope.Adversary

/-! ## A1. The sign of the proportionality constant is forced -/

/-- If beauty is `k * L` (L = number of bits) and the compressor strictly improves at
    step `t`, the forward difference of beauty is positive exactly when `k < 0`. -/
theorem interestingness_pos_iff_neg_constant (k : ℝ) (L : ℕ → ℝ) (t : ℕ)
    (hprog : L (t + 1) < L t) :
    0 < k * L (t + 1) - k * L t ↔ k < 0 := by
  have hd : L (t + 1) - L t < 0 := by linarith
  have e : k * L (t + 1) - k * L t = k * (L (t + 1) - L t) := by ring
  rw [e]
  constructor
  · intro h
    by_contra hk
    have hk0 : 0 ≤ k := not_lt.mp hk
    have : k * (L (t + 1) - L t) ≤ 0 := mul_nonpos_of_nonneg_of_nonpos hk0 hd.le
    linarith
  · intro hk
    exact mul_pos_of_neg_of_neg hk hd

/-- Read literally ("proportional", positive constant; more generally any monotone
    function of the bit count), interestingness is non-positive whenever the compressor
    does not get worse. -/
theorem literal_reading_interestingness_nonpos (f : ℝ → ℝ) (hf : Monotone f)
    (L : ℕ → ℝ) (t : ℕ) (hlearn : L (t + 1) ≤ L t) :
    f (L (t + 1)) - f (L t) ≤ 0 := by
  have := hf hlearn
  linarith

/-- The corrected reading ("shortest description = most beautiful": beauty strictly
    decreasing in the bit count) gives positive interestingness exactly on strict progress. -/
theorem corrected_reading_interestingness_pos_iff (f : ℝ → ℝ) (hf : StrictAnti f)
    (L : ℕ → ℝ) (t : ℕ) :
    0 < f (L (t + 1)) - f (L t) ↔ L (t + 1) < L t := by
  rw [sub_pos]
  exact hf.lt_iff_gt

/-- The three sentences cannot all hold: positive constant, a step of strict progress,
    positive interestingness at that step. -/
theorem sign_trilemma :
    ¬ ∃ (k : ℝ) (L : ℕ → ℝ) (t : ℕ), 0 < k ∧ L (t + 1) < L t ∧ 0 < k * L (t + 1) - k * L t := by
  rintro ⟨k, L, t, hk, hprog, hI⟩
  have := (interestingness_pos_iff_neg_constant k L t hprog).mp hI
  linarith

/-- Non-vacuity of the corrected convention: B = -bits on a learner that saves one bit. -/
example : (0 : ℝ) < (-1) * ((fun t : ℕ => (10 : ℝ) - t) (0 + 1)) - (-1) * ((fun t : ℕ => (10 : ℝ) - t) 0) := by
  norm_num

/-! ## A2. Eq. (1) as a derivative of an integer number of bits -/

/-- An integer-valued function of real time has derivative zero at every point where it
    is differentiable. So eq. (1), read with "number of bits" an integer and `t` real,
    is identically zero wherever it is defined. -/
theorem hasDerivAt_intCast_eq_zero (f : ℝ → ℤ) (t d : ℝ)
    (h : HasDerivAt (fun s => (f s : ℝ)) d t) : d = 0 := by
  have hc : ContinuousAt (fun s => (f s : ℝ)) t := h.continuousAt
  have hev : ∀ᶠ s in nhds t, (fun s => (f s : ℝ)) s = (fun _ => (f t : ℝ)) s := by
    have hball := hc.eventually (Metric.ball_mem_nhds (f t : ℝ) one_pos)
    filter_upwards [hball] with s hs
    rw [Real.dist_eq] at hs
    have h1 : |f s - f t| < 1 := by exact_mod_cast hs
    have h2 : f s - f t = 0 := Int.abs_lt_one_iff.mp h1
    have h3 : f s = f t := by omega
    simp [h3]
  have h0 : HasDerivAt (fun s => (f s : ℝ)) 0 t :=
    (hasDerivAt_const t (f t : ℝ)).congr_of_eventuallyEq hev
  exact h.unique h0

/-- Same for a natural number of bits. -/
theorem hasDerivAt_natCast_eq_zero (f : ℝ → ℕ) (t d : ℝ)
    (h : HasDerivAt (fun s => (f s : ℝ)) d t) : d = 0 := by
  have h' : HasDerivAt (fun s => (((f s : ℕ) : ℤ) : ℝ)) d t := by simpa using h
  exact hasDerivAt_intCast_eq_zero (fun s => (f s : ℤ)) t d h'

/-- And at a time where the bit count actually changes arbitrarily close by, there is no
    derivative at all: differentiability forces local constancy. -/
theorem differentiableAt_intCast_locally_const (f : ℝ → ℤ) (t : ℝ)
    (h : DifferentiableAt ℝ (fun s => (f s : ℝ)) t) : ∀ᶠ s in nhds t, f s = f t := by
  have hc : ContinuousAt (fun s => (f s : ℝ)) t := h.continuousAt
  have hball := hc.eventually (Metric.ball_mem_nhds (f t : ℝ) one_pos)
  filter_upwards [hball] with s hs
  rw [Real.dist_eq] at hs
  have h1 : |f s - f t| < 1 := by exact_mod_cast hs
  have h2 : f s - f t = 0 := Int.abs_lt_one_iff.mp h1
  omega

end SchmidhuberScope.Adversary

#print axioms SchmidhuberScope.Adversary.interestingness_pos_iff_neg_constant
#print axioms SchmidhuberScope.Adversary.sign_trilemma
#print axioms SchmidhuberScope.Adversary.corrected_reading_interestingness_pos_iff
#print axioms SchmidhuberScope.Adversary.hasDerivAt_intCast_eq_zero
#print axioms SchmidhuberScope.Adversary.hasDerivAt_natCast_eq_zero
#print axioms SchmidhuberScope.Adversary.differentiableAt_intCast_locally_const
