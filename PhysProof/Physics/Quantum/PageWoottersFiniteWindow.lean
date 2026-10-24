/- @dashboard
id: page_wootters_finite_window
label: Finite phase windows for a sequential clock instrument
domain: quantum_info
phase: 10
difficulty: hard
blocks: page_wootters_finite_window_bridge
blockedBy: page_wootters_two_time_instrument
desc: Derives raw and conditional finite-window errors from actual sequential Born masses.
relevance: Uniform finite windows need not reproduce the ideal complete-period clock law.
ref: Moreva et al., Time from quantum entanglement: an experimental illustration (2014)
url: https://arxiv.org/html/1310.4691v1
-/

/- PLAIN
A finite observation window can weight parts of an oscillation unequally.
We average actual joint counts over that window, then condition on the clock
event. Exact oscillatory boundary terms bound the difference from the ideal
full-period result. Long enough windows have a provably positive denominator.
confidence: 88
breaks: Uniform phase sampling and the ideal instrument are supplied, not apparatus calibration.
-/

import PhysProof.Physics.Quantum.PageWoottersTwoTimeInstrument

/-!
The initial selection retains its raw probability one half. Window averages
act on the actual sequential instrument masses, before conditioning. The
bound is uniform in starting phase and delay. Dimensionless length L>1 is a
sufficient positive-denominator condition, not a physical duration calibration.
The inherited Moreva v1 Eq.11 mismatch is preserved. No unbounded-time integral,
cosmological clock, constrained dynamics or empirical uncertainty is inferred.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.Quantum.PageWoottersFiniteWindow
open Set PageWoottersTwoTimeInstrument

/-- Uniform finite-window average of raw counts; positivity requires L>0. -/
def windowAverage (a L : ℝ) (f : ℝ → ℝ) : ℝ := (∫ φ in a..a+L, f φ)/L

lemma windowAverage_add (a L : ℝ) (f g : ℝ → ℝ) (hf : Continuous f)
    (hg : Continuous g) :
    windowAverage a L (fun φ => f φ+g φ) = windowAverage a L f+windowAverage a L g := by
  simp [windowAverage,intervalIntegral.integral_add
    (hf.intervalIntegrable _ _) (hg.intervalIntegrable _ _),add_div]

lemma windowAverage_mul (a L c : ℝ) (f : ℝ → ℝ) :
    windowAverage a L (fun φ => c*f φ) = c*windowAverage a L f := by
  simp [windowAverage,intervalIntegral.integral_const_mul,mul_div_assoc]

lemma windowAverage_const (a L c : ℝ) (hL : L ≠ 0) :
    windowAverage a L (fun _ => c) = c := by
  simp [windowAverage,intervalIntegral.integral_const,smul_eq_mul,hL]

/-- Exact boundary contribution of a cosine at frequency n. -/
def cosineWindow (a L n d : ℝ) : ℝ :=
  (Real.sin (n*(a+L)+d)-Real.sin (n*a+d))/(n*L)

lemma average_cosine (a L n d : ℝ) (hn : n ≠ 0) :
    windowAverage a L (fun φ => Real.cos (n*φ+d)) = cosineWindow a L n d := by
  have hd (s : ℝ) : HasDerivAt (fun φ => Real.sin (n*φ+d)/n)
      (Real.cos (n*s+d)) s := by
    convert ((((hasDerivAt_id s).const_mul n).add_const d).sin).div_const n using 1 <;>
      simp [id_def, hn]
  rw [windowAverage,intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun s _ => hd s)
    ((by fun_prop : Continuous (fun φ => Real.cos (n*φ+d))).intervalIntegrable _ _)]
  unfold cosineWindow
  ring

lemma cosineWindow_bound (a L n d : ℝ) (hL : 0 < L) (hn : 0 < n) :
    |cosineWindow a L n d| ≤ 2/(n*L) := by
  unfold cosineWindow
  rw [abs_div,abs_of_pos (mul_pos hn hL)]
  apply div_le_div_of_nonneg_right _ (mul_pos hn hL).le
  exact (abs_sub _ _).trans (by
    linarith [Real.abs_sin_le_one (n*(a+L)+d),Real.abs_sin_le_one (n*a+d)])

def clockSign (b : Fin 2) : ℝ := if b = 0 then 1 else -1
def systemSign (j : Fin 2) : ℝ := if j = 0 then -1 else 1
def center (δ : ℝ) (b j : Fin 2) : ℝ :=
  1/8+clockSign b*systemSign j*Real.cos (2*δ)/16

lemma sign_abs (b j : Fin 2) : |clockSign b| = 1 ∧ |systemSign j| = 1 := by
  fin_cases b <;> fin_cases j <;> norm_num [clockSign,systemSign]

/-- Fourier identity derived from the sequential Born mass, not an assumed response curve. -/
theorem joint_fourier (φ δ : ℝ) (b j : Fin 2) :
    joint φ δ (b,j) = center δ b j +
      (clockSign b/8)*Real.cos (2*φ+2*δ) +
      (systemSign j/8)*Real.cos (2*φ) +
      (clockSign b*systemSign j/16)*Real.cos (4*φ+2*δ) := by
  have hp : Real.cos (4*φ+2*δ)+Real.cos (2*δ) =
      2*Real.cos (2*(φ+δ))*Real.cos (2*φ) := by
    rw [show 4*φ+2*δ = 2*(φ+δ)+2*φ by ring,
      show 2*δ = 2*(φ+δ)-2*φ by ring,Real.cos_add,Real.cos_sub]
    ring
  have he : 2*φ+2*δ = 2*(φ+δ) := by ring
  have hs : Real.sin φ^2 = 1-Real.cos φ^2 := by
    nlinarith [Real.sin_sq_add_cos_sq φ]
  have hsd : Real.sin (φ+δ)^2 = 1-Real.cos (φ+δ)^2 := by
    nlinarith [Real.sin_sq_add_cos_sq (φ+δ)]
  simp only [Real.cos_two_mul] at hp
  fin_cases b <;> fin_cases j <;>
    norm_num [joint_formula,center,clockSign,systemSign,he,Real.cos_two_mul,hs,hsd]
  all_goals nlinarith [hp]

def windowJoint (a L δ : ℝ) (z : D) : ℝ :=
  windowAverage a L (fun φ => joint φ δ z)
def windowClock (a L δ : ℝ) (b : Fin 2) : ℝ := ∑ j, windowJoint a L δ (b,j)
def windowConditional (a L δ : ℝ) (b j : Fin 2) : ℝ :=
  windowJoint a L δ (b,j)/windowClock a L δ b

/-- Exact finite-window formula for every final joint outcome in the selected branch. -/
theorem windowJoint_formula (a L δ : ℝ) (b j : Fin 2) (hL : L ≠ 0) :
    windowJoint a L δ (b,j) = center δ b j +
      (clockSign b/8)*cosineWindow a L 2 (2*δ) +
      (systemSign j/8)*cosineWindow a L 2 0 +
      (clockSign b*systemSign j/16)*cosineWindow a L 4 (2*δ) := by
  unfold windowJoint
  simp_rw [joint_fourier]
  rw [windowAverage_add _ _ _ _ (by fun_prop) (by fun_prop),
    windowAverage_add _ _ _ _ (by fun_prop) (by fun_prop),
    windowAverage_add _ _ _ _ (by fun_prop) (by fun_prop)]
  simp only [windowAverage_mul,windowAverage_const a L _ hL]
  rw [average_cosine a L 2 (2*δ) (by norm_num),
    show windowAverage a L (fun φ => Real.cos (2*φ)) = cosineWindow a L 2 0 from
      by simpa using average_cosine a L 2 0 (by norm_num),
    average_cosine a L 4 (2*δ) (by norm_num)]

lemma cosineWindow_periods (a d : ℝ) (n N : ℕ) :
    cosineWindow a ((N:ℝ)*(2*Real.pi)) n d = 0 := by
  unfold cosineWindow
  rw [show (n:ℝ)*(a+N*(2*Real.pi))+d = (n*a+d)+(n*N:ℕ)*(2*Real.pi) by
    push_cast; ring,Real.sin_add_nat_mul_two_pi]
  simp

lemma center_eq_averagedJoint (δ : ℝ) (b j : Fin 2) :
    center δ b j = averagedJoint δ (b,j) := by
  have h := windowJoint_formula 0 (2*Real.pi) δ b j (by positivity)
  have h2 (d : ℝ) : cosineWindow 0 (2*Real.pi) 2 d = 0 := by
    simpa using cosineWindow_periods 0 d 2 1
  have h4 (d : ℝ) : cosineWindow 0 (2*Real.pi) 4 d = 0 := by
    simpa using cosineWindow_periods 0 d 4 1
  simpa [windowJoint,windowAverage,averagedJoint,phaseAverage,h2,h4] using h.symm

/-- Any positive integer number of complete periods recovers the old raw joint law. -/
theorem full_periods_exact (a δ : ℝ) (N : ℕ) (hN : 0 < N) (b j : Fin 2) :
    windowJoint a ((N:ℝ)*(2*Real.pi)) δ (b,j) = averagedJoint δ (b,j) := by
  rw [windowJoint_formula _ _ _ _ _ (by positivity)]
  have h2 (d : ℝ) : cosineWindow a ((N:ℝ)*(2*Real.pi)) 2 d = 0 := by
    simpa using cosineWindow_periods a d 2 N
  have h4 (d : ℝ) : cosineWindow a ((N:ℝ)*(2*Real.pi)) 4 d = 0 := by
    simpa using cosineWindow_periods a d 4 N
  simp only [h2,h4,mul_zero,add_zero,center_eq_averagedJoint]

/-- Explicit uniform raw-mass error; the constant is a conservative triangle bound. -/
theorem windowJoint_error (a L δ : ℝ) (b j : Fin 2) (hL : 0 < L) :
    |windowJoint a L δ (b,j)-averagedJoint δ (b,j)| ≤ 9/(32*L) := by
  rw [windowJoint_formula _ _ _ _ _ (ne_of_gt hL),← center_eq_averagedJoint]
  have hs := sign_abs b j
  have h2 := cosineWindow_bound a L 2 (2*δ) hL (by norm_num)
  have hz := cosineWindow_bound a L 2 0 hL (by norm_num)
  have h4 := cosineWindow_bound a L 4 (2*δ) hL (by norm_num)
  have he : center δ b j + clockSign b/8*cosineWindow a L 2 (2*δ) +
      systemSign j/8*cosineWindow a L 2 0 +
      clockSign b*systemSign j/16*cosineWindow a L 4 (2*δ)-center δ b j =
      clockSign b/8*cosineWindow a L 2 (2*δ)+systemSign j/8*cosineWindow a L 2 0+
      clockSign b*systemSign j/16*cosineWindow a L 4 (2*δ) := by ring
  rw [he]
  calc
    _ ≤ |clockSign b/8*cosineWindow a L 2 (2*δ)|+
        |systemSign j/8*cosineWindow a L 2 0|+
        |clockSign b*systemSign j/16*cosineWindow a L 4 (2*δ)| :=
      (abs_add_le _ _).trans (add_le_add (abs_add_le _ _) le_rfl)
    _ = |cosineWindow a L 2 (2*δ)|/8 + |cosineWindow a L 2 0|/8 +
        |cosineWindow a L 4 (2*δ)|/16 := by
      simp [abs_mul,abs_div,hs.1,hs.2]; ring
    _ ≤ (2/(2*L))/8+(2/(2*L))/8+(2/(4*L))/16 := by gcongr
    _ = 9/(32*L) := by ring

theorem windowClock_formula (a L δ : ℝ) (b : Fin 2) (hL : L ≠ 0) :
    windowClock a L δ b = 1/4+clockSign b*cosineWindow a L 2 (2*δ)/4 := by
  unfold windowClock
  rw [Fin.sum_univ_two,windowJoint_formula _ _ _ _ _ hL,
    windowJoint_formula _ _ _ _ _ hL]
  fin_cases b <;> norm_num [center,clockSign,systemSign] <;> ring

/-- Raw window probabilities retain the initial selection mass one half. -/
theorem windowJoint_total (a L δ : ℝ) (hL : L ≠ 0) :
    (∑ z : D, windowJoint a L δ z) = 1/2 := by
  rw [Fintype.sum_prod_type]
  change (∑ b, windowClock a L δ b) = 1/2
  rw [Fin.sum_univ_two,windowClock_formula _ _ _ _ hL,
    windowClock_formula _ _ _ _ hL]
  norm_num [clockSign]
  ring

theorem windowJoint_nonneg (a L δ : ℝ) (z : D) (hL : 0 < L) :
    0 ≤ windowJoint a L δ z := by
  apply div_nonneg
  · exact intervalIntegral.integral_nonneg_of_forall (by linarith)
      (fun φ => Complex.normSq_nonneg _)
  · exact hL.le

theorem windowClock_error (a L δ : ℝ) (b : Fin 2) (hL : 0 < L) :
    |windowClock a L δ b-1/4| ≤ 1/(4*L) := by
  rw [windowClock_formula _ _ _ _ (ne_of_gt hL)]
  have he : 1/4+clockSign b*cosineWindow a L 2 (2*δ)/4-1/4 =
      clockSign b*cosineWindow a L 2 (2*δ)/4 := by ring
  rw [he,abs_div,abs_mul,(sign_abs b 0).1]
  norm_num
  have h := cosineWindow_bound a L 2 (2*δ) hL (by norm_num)
  calc
    _ ≤ (2/(2*L))/4 := div_le_div_of_nonneg_right h (by norm_num)
    _ = _ := by ring

/-- A sufficient window length gives a quantitative positive conditioning mass. -/
theorem windowClock_lower (a L δ : ℝ) (b : Fin 2) (hL : 1 < L) :
    0 < (L-1)/(4*L) ∧ (L-1)/(4*L) ≤ windowClock a L δ b := by
  have hLp : 0 < L := by linarith
  have h := (abs_le.mp (windowClock_error a L δ b hLp)).1
  have he : (L-1)/(4*L) = 1/4-1/(4*L) := by field_simp
  refine ⟨div_pos (sub_pos.mpr hL) (mul_pos (by norm_num) hLp),?_⟩
  rw [he]
  linarith

theorem windowConditional_distribution (a L δ : ℝ) (b : Fin 2) (hL : 1 < L) :
    (∀ j, 0 ≤ windowConditional a L δ b j) ∧
      (∑ j, windowConditional a L δ b j) = 1 := by
  have hc := windowClock_lower a L δ b hL
  have hd : 0 < windowClock a L δ b := hc.1.trans_le hc.2
  constructor
  · intro j
    exact div_nonneg (windowJoint_nonneg a L δ (b,j) (by linarith)) hd.le
  · simp only [windowConditional,← Finset.sum_div]
    change windowClock a L δ b / windowClock a L δ b = 1
    exact div_self (ne_of_gt hd)

lemma conditional_abs_le_one (δ : ℝ) (b j : Fin 2) : |conditional δ b j| ≤ 1 := by
  have h := conditional_distribution δ b
  rw [abs_of_nonneg (h.1 j)]
  calc
    _ ≤ ∑ j, conditional δ b j := Finset.single_le_sum (fun i _ => h.1 i) (Finset.mem_univ j)
    _ = 1 := h.2

/-- Ratio stability with a derived denominator bound; 17 is conservative, not optimal. -/
theorem windowConditional_error (a L δ : ℝ) (b j : Fin 2) (hL : 1 < L) :
    |windowConditional a L δ b j-conditional δ b j| ≤ 17/(8*(L-1)) := by
  have hLp : 0 < L := by linarith
  have hc := windowClock_lower a L δ b hL
  have hd : 0 < windowClock a L δ b := hc.1.trans_le hc.2
  have hj := windowJoint_error a L δ b j hLp
  have hm := windowClock_error a L δ b hLp
  have hp := conditional_abs_le_one δ b j
  have hbase : conditional δ b j / 4 = averagedJoint δ (b,j) := by
    rw [conditional,averagedClock_eq]
    ring
  have hid : windowConditional a L δ b j-conditional δ b j =
      (windowJoint a L δ (b,j)-averagedJoint δ (b,j)-
        conditional δ b j*(windowClock a L δ b-1/4))/windowClock a L δ b := by
    rw [← hbase,windowConditional]
    field_simp [ne_of_gt hd]
    ring
  have hn : |windowJoint a L δ (b,j)-averagedJoint δ (b,j)-
      conditional δ b j*(windowClock a L δ b-1/4)| ≤ 17/(32*L) := by
    calc
      _ ≤ |windowJoint a L δ (b,j)-averagedJoint δ (b,j)|+
          |conditional δ b j*(windowClock a L δ b-1/4)| := abs_sub _ _
      _ ≤ 9/(32*L)+1*(1/(4*L)) := by rw [abs_mul]; gcongr
      _ = _ := by ring
  rw [hid,abs_div,abs_of_pos hd]
  calc
    _ ≤ (17/(32*L))/windowClock a L δ b := div_le_div_of_nonneg_right hn hd.le
    _ ≤ (17/(32*L))/((L-1)/(4*L)) := div_le_div_of_nonneg_left
      (by positivity) hc.1 hc.2
    _ = 17/(8*(L-1)) := by field_simp; ring

#check windowJoint_formula
#check windowConditional_error
assert_pure_kernel joint_fourier
assert_pure_kernel windowJoint_formula
assert_pure_kernel full_periods_exact
assert_pure_kernel windowJoint_error
assert_pure_kernel windowJoint_total
assert_pure_kernel windowJoint_nonneg
assert_pure_kernel windowClock_lower
assert_pure_kernel windowConditional_distribution
assert_pure_kernel windowConditional_error

end PhysProof.Quantum.PageWoottersFiniteWindow
