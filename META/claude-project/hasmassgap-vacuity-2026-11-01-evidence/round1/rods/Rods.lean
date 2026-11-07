import PhysProof.Physics.QFT.FreeField.FreeScalarLorentzFrameClustering

noncomputable section
open Set

namespace PhysProof.Rods
open FreeScalarLorentzFrameClustering

/-! ## Bilinearity of `lorentzInner` -/

theorem inner_add_left (x y z : MinkowskiSpace) :
    lorentzInner (x + y) z = lorentzInner x z + lorentzInner y z := by
  simp only [lorentzInner_apply, Pi.add_apply]; ring

theorem inner_sub_left (x y z : MinkowskiSpace) :
    lorentzInner (x - y) z = lorentzInner x z - lorentzInner y z := by
  simp only [lorentzInner_apply, Pi.sub_apply]; ring

theorem inner_smul_left (c : ℝ) (x z : MinkowskiSpace) :
    lorentzInner (c • x) z = c * lorentzInner x z := by
  simp only [lorentzInner_apply, Pi.smul_apply, smul_eq_mul]; ring

theorem inner_comm' (x z : MinkowskiSpace) : lorentzInner x z = lorentzInner z x := by
  simp only [lorentzInner_apply]; ring

theorem inner_neg_right (x z : MinkowskiSpace) : lorentzInner x (-z) = -lorentzInner x z := by
  simp only [lorentzInner_apply, Pi.neg_apply]; ring

theorem continuous_inner_left (v : MinkowskiSpace) :
    Continuous fun x : MinkowskiSpace => lorentzInner x v := by
  simp only [lorentzInner_apply]
  fun_prop

/-! ## Generic frame wedges -/

/-- An adapted orthonormal pair with the reverse inequality. -/
structure Frame (E N : MinkowskiSpace) : Prop where
  hEE : lorentzInner E E = -1
  hNN : lorentzInner N N = 1
  hEN : lorentzInner E N = 0
  hrev : ∀ q : MinkowskiSpace, (lorentzInner q N) ^ 2 - (lorentzInner q E) ^ 2 ≤ lorentzInner q q

theorem Frame.neg {E N : MinkowskiSpace} (h : Frame E N) : Frame E (-N) where
  hEE := h.hEE
  hNN := by
    have : lorentzInner (-N) (-N) = lorentzInner N N := by
      simp only [lorentzInner_apply, Pi.neg_apply]; ring
    rw [this, h.hNN]
  hEN := by rw [inner_neg_right, h.hEN]; simp
  hrev := fun q => by
    rw [inner_neg_right, neg_sq]
    exact h.hrev q

/-- Open right wedge of the frame `(E, N)`. -/
def wedge (E N : MinkowskiSpace) (a : ℝ) : Set MinkowskiSpace :=
  {x | |lorentzInner x E| < lorentzInner x N - a}

/-- The hard direction of causal completeness for a frame wedge: the witness is
`w = z + ⟨z,E⟩ E - |⟨z,E⟩| N`, in the closed opposite wedge and null-related to `z`. -/
theorem completion_wedge_subset {E N : MinkowskiSpace} (h : Frame E N) (a : ℝ) :
    causalCompletion (wedge E N a) ⊆ wedge E N a := by
  intro z hz
  by_contra hnot
  have hle : lorentzInner z N - a ≤ |lorentzInner z E| := not_lt.mp hnot
  set τ := lorentzInner z E with hτ
  obtain ⟨w, hwdef⟩ : ∃ w : MinkowskiSpace, w = z + τ • E - |τ| • N := ⟨_, rfl⟩
  have hNE : lorentzInner N E = 0 := by rw [inner_comm']; exact h.hEN
  have hwE : lorentzInner w E = 0 := by
    simp only [hwdef, inner_sub_left, inner_add_left, inner_smul_left, h.hEE, hNE, ← hτ]
    ring
  have hwN : lorentzInner w N = lorentzInner z N - |τ| := by
    simp only [hwdef, inner_sub_left, inner_add_left, inner_smul_left, h.hEN, h.hNN]
    ring
  have hw : w ∈ causalComplement (wedge E N a) := by
    intro v hv
    have hv' : |lorentzInner v E| < lorentzInner v N - a := hv
    have hrv := h.hrev (v - w)
    have e1 : lorentzInner (v - w) N = lorentzInner v N - (lorentzInner z N - |τ|) := by
      rw [inner_sub_left, hwN]
    have e2 : lorentzInner (v - w) E = lorentzInner v E := by
      rw [inner_sub_left, hwE, sub_zero]
    rw [e1, e2] at hrv
    rw [gt_iff_lt, lorentzInner_sub_self_comm]
    have hgap : |lorentzInner v E| < lorentzInner v N - (lorentzInner z N - |τ|) := by linarith
    have hsq : (lorentzInner v E) ^ 2 <
        (lorentzInner v N - (lorentzInner z N - |τ|)) ^ 2 := by
      rw [← sq_abs (lorentzInner v E)]
      exact pow_lt_pow_left₀ hgap (abs_nonneg _) (by norm_num)
    linarith
  have hpos := hz w hw
  have hnull : lorentzInner (z - w) (z - w) = 0 := by
    have hzw : z - w = |τ| • N - τ • E := by
      rw [hwdef]; abel
    rw [hzw]
    simp only [lorentzInner_apply, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
    have hEE := h.hEE
    have hNN := h.hNN
    have hEN := h.hEN
    rw [lorentzInner_apply] at hEE hNN hEN
    have habs : |τ| ^ 2 = τ ^ 2 := sq_abs τ
    linear_combination (|τ| ^ 2) * hNN + (τ ^ 2) * hEE - (2 * |τ| * τ) * hEN + habs
  rw [hnull] at hpos
  exact lt_irrefl _ hpos

/-- Two-sided strip: `|⟨x,N⟩ - c| + |⟨x,E⟩| < b`. -/
def strip (E N : MinkowskiSpace) (c b : ℝ) : Set MinkowskiSpace :=
  {x | |lorentzInner x N - c| + |lorentzInner x E| < b}

theorem strip_eq (E N : MinkowskiSpace) (c b : ℝ) :
    strip E N c b = wedge E N (c - b) ∩ wedge E (-N) (-c - b) := by
  ext x
  simp only [strip, wedge, mem_ofPred_eq, mem_inter_iff, inner_neg_right]
  constructor
  · intro hx
    have h1 := neg_abs_le (lorentzInner x N - c)
    have h2 := le_abs_self (lorentzInner x N - c)
    constructor <;> linarith
  · rintro ⟨h1, h2⟩
    rcases abs_cases (lorentzInner x N - c) with ⟨h, _⟩ | ⟨h, _⟩ <;> rw [h] <;> linarith

theorem completion_strip_subset {E N : MinkowskiSpace} (h : Frame E N) (c b : ℝ) :
    causalCompletion (strip E N c b) ⊆ strip E N c b := by
  rw [strip_eq]
  intro z hz
  exact ⟨completion_wedge_subset h _ (causalCompletion_mono inter_subset_left hz),
    completion_wedge_subset h.neg _ (causalCompletion_mono inter_subset_right hz)⟩

theorem isOpen_strip (E N : MinkowskiSpace) (c b : ℝ) : IsOpen (strip E N c b) := by
  apply isOpen_lt _ continuous_const
  have h1 := continuous_inner_left N
  have h2 := continuous_inner_left E
  exact ((h1.sub continuous_const).abs).add h2.abs

/-! ## Explicit boosted frames -/

def EE (s : ℝ) : MinkowskiSpace := ![5 / 4, 0, s, 0]
def NN (s : ℝ) : MinkowskiSpace := ![s, 0, 5 / 4, 0]
def e0 : MinkowskiSpace := ![1, 0, 0, 0]
def e1 : MinkowskiSpace := ![0, 1, 0, 0]
def e3 : MinkowskiSpace := ![0, 0, 0, 1]

theorem inner_EE (x : MinkowskiSpace) (s : ℝ) :
    lorentzInner x (EE s) = -(5 / 4 * x 0 - s * x 2) := by
  simp [lorentzInner_apply, EE]; ring

theorem inner_NN (x : MinkowskiSpace) (s : ℝ) :
    lorentzInner x (NN s) = 5 / 4 * x 2 - s * x 0 := by
  simp [lorentzInner_apply, NN]; ring

theorem inner_e1 (x : MinkowskiSpace) : lorentzInner x e1 = x 1 := by
  simp [lorentzInner_apply, e1]

theorem inner_e3 (x : MinkowskiSpace) : lorentzInner x e3 = x 3 := by
  simp [lorentzInner_apply, e3]

theorem frame_EE_NN {s : ℝ} (hs : s ^ 2 = 9 / 16) : Frame (EE s) (NN s) where
  hEE := by
    rw [inner_EE]; simp [EE]; linear_combination hs
  hNN := by
    rw [inner_NN]; simp [NN]; linear_combination -hs
  hEN := by
    rw [inner_NN]; simp [EE]; ring
  hrev := fun q => by
    rw [inner_EE, inner_NN, lorentzInner_apply]
    have : (5 / 4 * q 2 - s * q 0) ^ 2 - (-(5 / 4 * q 0 - s * q 2)) ^ 2 + (q 1 ^ 2 + q 3 ^ 2) =
        -(q 0 * q 0) + q 1 * q 1 + q 2 * q 2 + q 3 * q 3 := by
      linear_combination (q 0 ^ 2 - q 2 ^ 2) * hs
    nlinarith [sq_nonneg (q 1), sq_nonneg (q 3)]

theorem frame_EE_e1 {s : ℝ} (hs : s ^ 2 = 9 / 16) : Frame (EE s) e1 where
  hEE := (frame_EE_NN hs).hEE
  hNN := by rw [inner_e1]; simp [e1]
  hEN := by rw [inner_e1]; simp [EE]
  hrev := fun q => by
    rw [inner_EE, inner_e1, lorentzInner_apply]
    have : q 1 ^ 2 - (-(5 / 4 * q 0 - s * q 2)) ^ 2 + ((5 / 4 * q 2 - s * q 0) ^ 2 + q 3 ^ 2) =
        -(q 0 * q 0) + q 1 * q 1 + q 2 * q 2 + q 3 * q 3 := by
      linear_combination (q 0 ^ 2 - q 2 ^ 2) * hs
    nlinarith [sq_nonneg (5 / 4 * q 2 - s * q 0), sq_nonneg (q 3)]

theorem frame_EE_e3 {s : ℝ} (hs : s ^ 2 = 9 / 16) : Frame (EE s) e3 where
  hEE := (frame_EE_NN hs).hEE
  hNN := by rw [inner_e3]; simp [e3]
  hEN := by rw [inner_e3]; simp [EE]
  hrev := fun q => by
    rw [inner_EE, inner_e3, lorentzInner_apply]
    have : q 3 ^ 2 - (-(5 / 4 * q 0 - s * q 2)) ^ 2 + ((5 / 4 * q 2 - s * q 0) ^ 2 + q 1 ^ 2) =
        -(q 0 * q 0) + q 1 * q 1 + q 2 * q 2 + q 3 * q 3 := by
      linear_combination (q 0 ^ 2 - q 2 ^ 2) * hs
    nlinarith [sq_nonneg (5 / 4 * q 2 - s * q 0), sq_nonneg (q 1)]

/-! ## The rods -/

/-- A rod of half-length `W` and transverse half-width `ε`, resting in the frame with boost
parameter `s`, with its `x1` centre at `c`. -/
def rod (s W ε c : ℝ) : Set MinkowskiSpace :=
  strip (EE s) e1 c ε ∩ strip (EE s) e3 0 ε ∩ strip (EE s) (NN s) 0 W

theorem mem_rod {s W ε c : ℝ} {x : MinkowskiSpace} :
    x ∈ rod s W ε c ↔
      |x 1 - c| + |5 / 4 * x 0 - s * x 2| < ε ∧
      |x 3| + |5 / 4 * x 0 - s * x 2| < ε ∧
      |5 / 4 * x 2 - s * x 0| + |5 / 4 * x 0 - s * x 2| < W := by
  simp only [rod, strip, mem_inter_iff, mem_ofPred_eq, inner_EE, inner_NN, inner_e1, inner_e3,
    abs_neg, sub_zero, and_assoc]

theorem completion_rod {s : ℝ} (hs : s ^ 2 = 9 / 16) (W ε c : ℝ) :
    causalCompletion (rod s W ε c) = rod s W ε c := by
  apply Subset.antisymm _ (subset_causalCompletion _)
  intro z hz
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · exact completion_strip_subset (frame_EE_e1 hs) _ _
      (causalCompletion_mono (inter_subset_left.trans inter_subset_left) hz)
  · exact completion_strip_subset (frame_EE_e3 hs) _ _
      (causalCompletion_mono (inter_subset_left.trans inter_subset_right) hz)
  · exact completion_strip_subset (frame_EE_NN hs) _ _
      (causalCompletion_mono inter_subset_right hz)

theorem isOpen_rod (s W ε c : ℝ) : IsOpen (rod s W ε c) :=
  ((isOpen_strip _ _ _ _).inter (isOpen_strip _ _ _ _)).inter (isOpen_strip _ _ _ _)

theorem rod_nonempty {s W ε : ℝ} (hW : 0 < W) (hε : 0 < ε) (c : ℝ) :
    (rod s W ε c).Nonempty := by
  refine ⟨![0, c, 0, 0], ?_⟩
  rw [mem_rod]
  simp [hW, hε]

/-- Coordinate bounds on a rod. -/
theorem rod_coord {s W ε c : ℝ} (hs : s = 3 / 4 ∨ s = -(3 / 4)) {x : MinkowskiSpace}
    (hx : x ∈ rod s W ε c) :
    |x 0| ≤ 5 / 4 * ε + 3 / 4 * W ∧ |x 1| ≤ |c| + ε ∧ |x 2| ≤ 5 / 4 * W + 3 / 4 * ε ∧ |x 3| ≤ ε := by
  rw [mem_rod] at hx
  obtain ⟨h1, h3, h2⟩ := hx
  have ha := abs_nonneg (x 1 - c)
  have hb := abs_nonneg (x 3)
  have hc := abs_nonneg (5 / 4 * x 2 - s * x 0)
  have hd := abs_nonneg (5 / 4 * x 0 - s * x 2)
  have ht : |5 / 4 * x 0 - s * x 2| < ε := by linarith
  have hy : |5 / 4 * x 2 - s * x 0| < W := by linarith
  have hx1 : |x 1 - c| < ε := by linarith
  have hx3 : |x 3| < ε := by linarith
  rw [abs_lt] at ht hy hx1
  refine ⟨?_, ?_, ?_, hx3.le⟩
  · rw [abs_le]
    rcases hs with rfl | rfl <;> constructor <;> linarith [ht.1, ht.2, hy.1, hy.2]
  · have := abs_le.mp (le_refl |c|)
    rw [abs_le]
    constructor <;> linarith [hx1.1, hx1.2, this.1, this.2]
  · rw [abs_le]
    rcases hs with rfl | rfl <;> constructor <;> linarith [ht.1, ht.2, hy.1, hy.2]

theorem rod_bounded {s W ε c : ℝ} (hs : s = 3 / 4 ∨ s = -(3 / 4)) (hW : 0 < W) (hε : 0 < ε) :
    Bornology.IsBounded (rod s W ε c) := by
  rw [isBounded_iff_forall_norm_le]
  refine ⟨|c| + 2 * W + 2 * ε, fun x hx => ?_⟩
  obtain ⟨h0, h1, h2, h3⟩ := rod_coord hs hx
  have hc := abs_nonneg c
  rw [pi_norm_le_iff_of_nonneg (by positivity)]
  intro i
  rw [Real.norm_eq_abs]
  fin_cases i
  · change |x 0| ≤ _; linarith
  · change |x 1| ≤ _; linarith
  · change |x 2| ≤ _; linarith
  · change |x 3| ≤ _; linarith

/-! ## The opposite-tilted pair -/

def rodO (W l : ℝ) : Set MinkowskiSpace := rod (3 / 4) W (l / 9) 0
def rodV (W l : ℝ) : Set MinkowskiSpace := rod (-(3 / 4)) W (l / 9) (-(3 / 2 * W + l))

theorem hs_plus : ((3 / 4 : ℝ)) ^ 2 = 9 / 16 := by norm_num
theorem hs_minus : (-(3 / 4 : ℝ)) ^ 2 = 9 / 16 := by norm_num

/-- The two linear gaps between the rods: time difference and `x1` difference. -/
theorem rods_gap {W l : ℝ} {x y : MinkowskiSpace} (hx : x ∈ rodO W l) (hy : y ∈ rodV W l) :
    |x 0 - y 0| < 3 / 2 * W + 5 / 2 * (l / 9) ∧ 3 / 2 * W + l - 2 * (l / 9) < x 1 - y 1 := by
  rw [rodO, mem_rod] at hx
  rw [rodV, mem_rod] at hy
  obtain ⟨hx1, hx3, hx2⟩ := hx
  obtain ⟨hy1, hy3, hy2⟩ := hy
  have a1 := abs_nonneg (x 1 - 0)
  have a2 := abs_nonneg (x 3)
  have a3 := abs_nonneg (5 / 4 * x 2 - (3 / 4) * x 0)
  have a4 := abs_nonneg (5 / 4 * x 0 - (3 / 4) * x 2)
  have b1 := abs_nonneg (y 1 - -(3 / 2 * W + l))
  have b2 := abs_nonneg (y 3)
  have b3 := abs_nonneg (5 / 4 * y 2 - (-(3 / 4)) * y 0)
  have b4 := abs_nonneg (5 / 4 * y 0 - (-(3 / 4)) * y 2)
  have t1 : |5 / 4 * x 0 - (3 / 4) * x 2| < l / 9 := by linarith
  have e1 : |5 / 4 * x 2 - (3 / 4) * x 0| < W := by linarith
  have c1 : |x 1 - 0| < l / 9 := by linarith
  have t2 : |5 / 4 * y 0 - (-(3 / 4)) * y 2| < l / 9 := by linarith
  have e2 : |5 / 4 * y 2 - (-(3 / 4)) * y 0| < W := by linarith
  have c2 : |y 1 - -(3 / 2 * W + l)| < l / 9 := by linarith
  rw [abs_lt] at t1 e1 c1 t2 e2 c2
  constructor
  · rw [abs_lt]
    constructor <;> linarith [t1.1, t1.2, e1.1, e1.2, t2.1, t2.2, e2.1, e2.2]
  · linarith [c1.1, c1.2, c2.1, c2.2]

theorem square_ge (q : MinkowskiSpace) : (q 1) ^ 2 - (q 0) ^ 2 ≤ lorentzInner q q := by
  rw [lorentzInner_apply]
  nlinarith [sq_nonneg (q 2), sq_nonneg (q 3)]

/-- If `|q0| ≤ B < A ≤ q1`, then `q` is spacelike with square at least `A² - B²`. -/
theorem square_of_gap {q : MinkowskiSpace} {A B : ℝ} (hB : |q 0| ≤ B) (hAB : B ≤ A) (hA : A ≤ q 1) :
    A ^ 2 - B ^ 2 ≤ lorentzInner q q := by
  have h0 := abs_nonneg (q 0)
  have h1 : (q 0) ^ 2 ≤ B ^ 2 := by
    rw [← sq_abs (q 0)]
    exact pow_le_pow_left₀ h0 hB 2
  have h2 : A ^ 2 ≤ (q 1) ^ 2 := pow_le_pow_left₀ (by linarith) hA 2
  have := square_ge q
  linarith

/-- The pair lower bound: `(3/2) ℓ W ≤ q²`. -/
theorem rods_square_lower {W l : ℝ} (hW : 0 < W) (hl : 0 < l) {x y : MinkowskiSpace}
    (hx : x ∈ rodO W l) (hy : y ∈ rodV W l) :
    3 / 2 * (l * W) ≤ lorentzInner (x - y) (x - y) := by
  obtain ⟨h0, h1⟩ := rods_gap hx hy
  have key := square_of_gap (q := x - y) (A := 3 / 2 * W + l - 2 * (l / 9))
    (B := 3 / 2 * W + 5 / 2 * (l / 9)) (by simpa using h0.le) (by linarith) (by simpa using h1.le)
  have hlW := mul_pos hl hW
  nlinarith [mul_pos hl hl]

/-- Sanity control: a collar of radius `ℓ / 2` does exist along the time axis. -/
theorem rods_control {W l : ℝ} (hW : 0 < W) (hl : 0 < l) :
    lorentzInner e0 e0 = -1 ∧ HasDirectionCollar (rodO W l) (rodV W l) e0 (l / 2) := by
  constructor
  · simp [lorentzInner_apply, e0]
  · rintro t ht _ ⟨y, hy, rfl⟩ x hx
    obtain ⟨h0, h1⟩ := rods_gap hx hy
    rw [gt_iff_lt, lorentzInner_sub_self_comm]
    have ht' := abs_lt.mp ht
    have hc : (x - (y + t • e0)) 0 = x 0 - y 0 - t := by
      have : e0 0 = 1 := rfl
      simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul, this]; ring
    have hd : (x - (y + t • e0)) 1 = x 1 - y 1 := by
      have : e0 1 = 0 := rfl
      simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul, this]; ring
    have h0' := abs_lt.mp h0
    have key := square_of_gap (q := x - (y + t • e0)) (A := 3 / 2 * W + l - 2 * (l / 9))
      (B := 3 / 2 * W + 5 / 2 * (l / 9) + |t|)
      (by
        rw [hc, abs_le]
        have := le_abs_self t
        have := neg_abs_le t
        constructor <;> linarith [h0'.1, h0'.2])
      (by linarith [abs_lt.mpr ht'])
      (by rw [hd]; linarith)
    have hpos : 0 < (3 / 2 * W + l - 2 * (l / 9)) ^ 2 - (3 / 2 * W + 5 / 2 * (l / 9) + |t|) ^ 2 := by
      have hA : 3 / 2 * W + 5 / 2 * (l / 9) + |t| < 3 / 2 * W + l - 2 * (l / 9) := by linarith
      have hB : 0 ≤ 3 / 2 * W + 5 / 2 * (l / 9) + |t| := by have := hW; positivity
      nlinarith
    linarith

/-! ## No collar -/

/-- One bad pair kills the collar: with `q = y - x`, `q² ≤ Q`, `(3/2) η ≤ |⟨q,u⟩|`, and a
shift `t₀ < r` with `Q ≤ 3 η t₀`, the translate by `∓ t₀ u` is causally connected to `x`. -/
theorem no_collar_of_pair {O V : Set MinkowskiSpace} {u x y : MinkowskiSpace} {r η Q t₀ : ℝ}
    (hu : lorentzInner u u = -1) (hx : x ∈ O) (hy : y ∈ V)
    (hQ : lorentzInner (y - x) (y - x) ≤ Q)
    (hlarge : 3 / 2 * η ≤ |lorentzInner (y - x) u|)
    (ht₀ : 0 < t₀) (ht₀r : t₀ < r) (hbudget : Q ≤ 3 * η * t₀) :
    ¬ HasDirectionCollar O V u r := by
  intro hc
  -- the sign of `t` opposes `⟨q,u⟩`
  obtain ⟨t, ht, hineq⟩ : ∃ t : ℝ, |t| = t₀ ∧
      t * lorentzInner (y - x) u = -(t₀ * |lorentzInner (y - x) u|) := by
    by_cases h : 0 ≤ lorentzInner (y - x) u
    · refine ⟨-t₀, by rw [abs_neg, abs_of_pos ht₀], ?_⟩
      rw [abs_of_nonneg h]; ring
    · refine ⟨t₀, abs_of_pos ht₀, ?_⟩
      rw [abs_of_neg (lt_of_not_ge h)]; ring
  have hmem : y + t • u ∈ directionTranslate u t V := mem_image_of_mem _ hy
  have hpos := hc t (by rw [ht]; exact ht₀r) hmem x hx
  have hrew : y + t • u - x = (y - x) + t • u := by abel
  rw [hrew, square_add_direction, hu] at hpos
  have ht2 : t ^ 2 = t₀ ^ 2 := by rw [← sq_abs t, ht]
  rw [ht2] at hpos
  have h3 : 2 * t * lorentzInner (y - x) u = -(2 * (t₀ * |lorentzInner (y - x) u|)) := by
    rw [mul_assoc, hineq]; ring
  rw [h3] at hpos
  have hprod : t₀ * (3 / 2 * η) ≤ t₀ * |lorentzInner (y - x) u| :=
    mul_le_mul_of_nonneg_left hlarge ht₀.le
  nlinarith [sq_pos_of_pos ht₀]

/-- A unit timelike vector has `|u 0| ≥ 1`. -/
theorem one_le_abs_time {u : MinkowskiSpace} (hu : lorentzInner u u = -1) : 1 ≤ |u 0| := by
  rw [lorentzInner_apply] at hu
  by_contra hn
  have hlt : |u 0| < 1 := not_le.mp hn
  have h2 : (u 0) ^ 2 < 1 := by
    rw [← sq_abs (u 0)]
    nlinarith [abs_nonneg (u 0)]
  nlinarith [sq_nonneg (u 1), sq_nonneg (u 2), sq_nonneg (u 3)]

theorem rods_no_collar {W l r : ℝ} (hl : 0 < l) (hlW : l ≤ W / 2) (hr : 5 * l < r)
    (u : MinkowskiSpace) (hu : lorentzInner u u = -1) :
    ¬ HasDirectionCollar (rodO W l) (rodV W l) u r := by
  have hW : 0 < W := by linarith
  obtain ⟨η, hη⟩ : ∃ η : ℝ, η = W - l := ⟨_, rfl⟩
  obtain ⟨L, hL⟩ : ∃ L : ℝ, L = 3 / 2 * W + l := ⟨_, rfl⟩
  have hηpos : 0 < η := by linarith
  have hηW : η < W := by linarith
  have hε : 0 < l / 9 := by positivity
  let xA : MinkowskiSpace := ![3 / 4 * η, 0, 5 / 4 * η, 0]
  let xB : MinkowskiSpace := ![-(3 / 4 * η), 0, -(5 / 4 * η), 0]
  let yA : MinkowskiSpace := ![-(3 / 4 * η), -L, 5 / 4 * η, 0]
  let yB : MinkowskiSpace := ![3 / 4 * η, -L, -(5 / 4 * η), 0]
  have hxA : xA ∈ rodO W l := by
    rw [rodO, mem_rod]
    have e0 : xA 0 = 3 / 4 * η := rfl
    have e1 : xA 1 = 0 := rfl
    have e2 : xA 2 = 5 / 4 * η := rfl
    have e3 : xA 3 = 0 := rfl
    rw [e0, e1, e2, e3]
    have a1 : 5 / 4 * (3 / 4 * η) - 3 / 4 * (5 / 4 * η) = 0 := by ring
    have a2 : 5 / 4 * (5 / 4 * η) - 3 / 4 * (3 / 4 * η) = η := by ring
    rw [a1, a2, abs_of_pos hηpos]
    simp [hε, hηW]
  have hxB : xB ∈ rodO W l := by
    rw [rodO, mem_rod]
    have e0 : xB 0 = -(3 / 4 * η) := rfl
    have e1 : xB 1 = 0 := rfl
    have e2 : xB 2 = -(5 / 4 * η) := rfl
    have e3 : xB 3 = 0 := rfl
    rw [e0, e1, e2, e3]
    have a1 : 5 / 4 * (-(3 / 4 * η)) - 3 / 4 * (-(5 / 4 * η)) = 0 := by ring
    have a2 : 5 / 4 * (-(5 / 4 * η)) - 3 / 4 * (-(3 / 4 * η)) = -η := by ring
    rw [a1, a2, abs_neg, abs_of_pos hηpos]
    simp [hε, hηW]
  have hyA : yA ∈ rodV W l := by
    rw [rodV, mem_rod, ← hL]
    have e0 : yA 0 = -(3 / 4 * η) := rfl
    have e1 : yA 1 = -L := rfl
    have e2 : yA 2 = 5 / 4 * η := rfl
    have e3 : yA 3 = 0 := rfl
    rw [e0, e1, e2, e3]
    have a1 : 5 / 4 * (-(3 / 4 * η)) - -(3 / 4) * (5 / 4 * η) = 0 := by ring
    have a2 : 5 / 4 * (5 / 4 * η) - -(3 / 4) * (-(3 / 4 * η)) = η := by ring
    rw [a1, a2, abs_of_pos hηpos]
    simp [hε, hηW]
  have hyB : yB ∈ rodV W l := by
    rw [rodV, mem_rod, ← hL]
    have e0 : yB 0 = 3 / 4 * η := rfl
    have e1 : yB 1 = -L := rfl
    have e2 : yB 2 = -(5 / 4 * η) := rfl
    have e3 : yB 3 = 0 := rfl
    rw [e0, e1, e2, e3]
    have a1 : 5 / 4 * (3 / 4 * η) - -(3 / 4) * (-(5 / 4 * η)) = 0 := by ring
    have a2 : 5 / 4 * (-(5 / 4 * η)) - -(3 / 4) * (3 / 4 * η) = -η := by ring
    rw [a1, a2, abs_neg, abs_of_pos hηpos]
    simp [hε, hηW]
  -- the common square of the two separations
  have hqA : lorentzInner (yA - xA) (yA - xA) = L ^ 2 - 9 / 4 * η ^ 2 := by
    rw [lorentzInner_apply]
    have e0 : (yA - xA) 0 = -(3 / 2 * η) := by
      change -(3 / 4 * η) - 3 / 4 * η = _; ring
    have e1 : (yA - xA) 1 = -L := by
      change -L - 0 = _; ring
    have e2 : (yA - xA) 2 = 0 := by
      change 5 / 4 * η - 5 / 4 * η = _; ring
    have e3 : (yA - xA) 3 = 0 := by
      change (0 : ℝ) - 0 = _; ring
    rw [e0, e1, e2, e3]; ring
  have hqB : lorentzInner (yB - xB) (yB - xB) = L ^ 2 - 9 / 4 * η ^ 2 := by
    rw [lorentzInner_apply]
    have e0 : (yB - xB) 0 = 3 / 2 * η := by
      change 3 / 4 * η - -(3 / 4 * η) = _; ring
    have e1 : (yB - xB) 1 = -L := by
      change -L - 0 = _; ring
    have e2 : (yB - xB) 2 = 0 := by
      change -(5 / 4 * η) - -(5 / 4 * η) = _; ring
    have e3 : (yB - xB) 3 = 0 := by
      change (0 : ℝ) - 0 = _; ring
    rw [e0, e1, e2, e3]; ring
  have hdiff : lorentzInner (yA - xA) u - lorentzInner (yB - xB) u = 3 * η * u 0 := by
    rw [lorentzInner_apply, lorentzInner_apply]
    have e0 : (yA - xA) 0 = -(3 / 2 * η) := by
      change -(3 / 4 * η) - 3 / 4 * η = _; ring
    have e1 : (yA - xA) 1 = -L := by
      change -L - 0 = _; ring
    have e2 : (yA - xA) 2 = 0 := by
      change 5 / 4 * η - 5 / 4 * η = _; ring
    have e3 : (yA - xA) 3 = 0 := by
      change (0 : ℝ) - 0 = _; ring
    have f0 : (yB - xB) 0 = 3 / 2 * η := by
      change 3 / 4 * η - -(3 / 4 * η) = _; ring
    have f1 : (yB - xB) 1 = -L := by
      change -L - 0 = _; ring
    have f2 : (yB - xB) 2 = 0 := by
      change -(5 / 4 * η) - -(5 / 4 * η) = _; ring
    have f3 : (yB - xB) 3 = 0 := by
      change (0 : ℝ) - 0 = _; ring
    rw [e0, e1, e2, e3, f0, f1, f2, f3]; ring
  have hu0 := one_le_abs_time hu
  -- budget: `q² ≤ 3 η t₀` with `t₀ = 5 ℓ`
  have hbudget : L ^ 2 - 9 / 4 * η ^ 2 ≤ 3 * η * (5 * l) := by
    subst hL hη
    nlinarith [mul_pos hl hW, mul_pos hl hl]
  have ht₀ : 0 < 5 * l := by positivity
  -- one of the two pairings is large
  have hcases : 3 / 2 * η ≤ |lorentzInner (yA - xA) u| ∨ 3 / 2 * η ≤ |lorentzInner (yB - xB) u| := by
    by_contra hn
    push Not at hn
    obtain ⟨h1, h2⟩ := hn
    have h3 : |lorentzInner (yA - xA) u - lorentzInner (yB - xB) u| ≤
        |lorentzInner (yA - xA) u| + |lorentzInner (yB - xB) u| := abs_sub _ _
    rw [hdiff, abs_mul, abs_mul, abs_of_pos hηpos] at h3
    norm_num at h3
    nlinarith
  rcases hcases with h | h
  · exact no_collar_of_pair hu hxA hyA hqA.le h ht₀ hr hbudget
  · exact no_collar_of_pair hu hxB hyB hqB.le h ht₀ hr hbudget

/-! ## The target -/

theorem completed_separation_without_collar_with_control (d r : ℝ) (hd : 0 < d) (hr : 0 < r) :
    ∃ O V : Set MinkowskiSpace, IsOpen O ∧ IsOpen V ∧ Bornology.IsBounded O ∧ Bornology.IsBounded V ∧
      O.Nonempty ∧ V.Nonempty ∧ causalCompletion O = O ∧ causalCompletion V = V ∧
      V ⊆ causalComplement O ∧
      (∀ x ∈ causalCompletion O, ∀ y ∈ causalCompletion V, d ^ 2 ≤ lorentzInner (x - y) (x - y)) ∧
      (∀ u : MinkowskiSpace, lorentzInner u u = -1 → ¬ HasDirectionCollar O V u r) ∧
      (∃ ρ : ℝ, 0 < ρ ∧ ρ < r ∧ lorentzInner e0 e0 = -1 ∧ HasDirectionCollar O V e0 ρ) := by
  obtain ⟨W, hWdef⟩ : ∃ W : ℝ, W = 2 * d + 6 * d ^ 2 / r := ⟨_, rfl⟩
  have hd2 : 0 < d ^ 2 := by positivity
  have hW6 : 0 < 6 * d ^ 2 / r := by positivity
  have hW : 0 < W := by rw [hWdef]; positivity
  have hW2d : 2 * d ≤ W := by rw [hWdef]; linarith
  obtain ⟨l, hldef⟩ : ∃ l : ℝ, l = d ^ 2 / W := ⟨_, rfl⟩
  have hl : 0 < l := by rw [hldef]; positivity
  have hlW : l * W = d ^ 2 := by rw [hldef]; field_simp
  have hlW2 : l ≤ W / 2 := by
    rw [hldef, div_le_iff₀ hW]
    nlinarith
  have hrW : 6 * d ^ 2 < r * W + 1 * d ^ 2 := by
    have : r * (6 * d ^ 2 / r) = 6 * d ^ 2 := by field_simp
    rw [hWdef]
    nlinarith [mul_pos hr hd]
  have h5l : 5 * l < r := by
    rw [hldef]
    have : 5 * (d ^ 2 / W) = 5 * d ^ 2 / W := by ring
    rw [this, div_lt_iff₀ hW]
    nlinarith
  have hε : 0 < l / 9 := by positivity
  have hO : causalCompletion (rodO W l) = rodO W l := completion_rod hs_plus _ _ _
  have hV : causalCompletion (rodV W l) = rodV W l := completion_rod hs_minus _ _ _
  have hsep : ∀ x ∈ rodO W l, ∀ y ∈ rodV W l, d ^ 2 ≤ lorentzInner (x - y) (x - y) := by
    intro x hx y hy
    have := rods_square_lower hW hl hx hy
    rw [hlW] at this
    linarith
  refine ⟨rodO W l, rodV W l, isOpen_rod _ _ _ _, isOpen_rod _ _ _ _,
    rod_bounded (Or.inl rfl) hW hε, rod_bounded (Or.inr rfl) hW hε,
    rod_nonempty hW hε _, rod_nonempty hW hε _, hO, hV, ?_, ?_, ?_, ?_⟩
  · intro y hy x hx
    rw [gt_iff_lt, lorentzInner_sub_self_comm]
    have := hsep x hx y hy
    linarith
  · rw [hO, hV]
    exact hsep
  · exact fun u hu => rods_no_collar hl hlW2 h5l u hu
  · obtain ⟨he, hc⟩ := rods_control hW hl
    exact ⟨l / 2, by positivity, by linarith, he, hc⟩

/-- The target, exactly as stated in the task. -/
theorem completed_separation_without_collar (d r : ℝ) (hd : 0 < d) (hr : 0 < r) :
    ∃ O V : Set MinkowskiSpace, IsOpen O ∧ IsOpen V ∧ Bornology.IsBounded O ∧ Bornology.IsBounded V ∧
      O.Nonempty ∧ V.Nonempty ∧ causalCompletion O = O ∧ causalCompletion V = V ∧
      V ⊆ causalComplement O ∧
      (∀ x ∈ causalCompletion O, ∀ y ∈ causalCompletion V, d ^ 2 ≤ lorentzInner (x - y) (x - y)) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 → ¬ HasDirectionCollar O V u r := by
  obtain ⟨O, V, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, -⟩ :=
    completed_separation_without_collar_with_control d r hd hr
  exact ⟨O, V, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11⟩

/-! ## Controls -/

/-- Control 1: the generic wedge at `(e0, e1)` is the repository's own `rightWedge`. -/
theorem wedge_e0_e1 (a : ℝ) : wedge e0 e1 a = rightWedge a := by
  ext x
  have h0 : lorentzInner x e0 = -x 0 := by simp [lorentzInner_apply, e0]
  simp only [wedge, rightWedge, mem_ofPred_eq, inner_e1, h0, abs_neg]

theorem frame_e0_e1 : Frame e0 e1 where
  hEE := by simp [lorentzInner_apply, e0]
  hNN := by simp [lorentzInner_apply, e1]
  hEN := by simp [lorentzInner_apply, e0, e1]
  hrev := fun q => by
    have h0 : lorentzInner q e0 = -q 0 := by simp [lorentzInner_apply, e0]
    rw [h0, inner_e1, neg_sq]
    exact square_ge q

/-- Control 1 continued: the generic hard direction reproduces the repository's theorem. -/
theorem generic_agrees_with_rightWedge (a : ℝ) :
    causalCompletion (rightWedge a) ⊆ rightWedge a := by
  rw [← wedge_e0_e1]
  exact completion_wedge_subset frame_e0_e1 a

/-- Control 2: causal completeness is a real constraint. A time slab has empty causal
complement, so its completion is everything. -/
def slab : Set MinkowskiSpace := {x | |x 0| < 1}

theorem slab_not_complete : causalCompletion slab ≠ slab := by
  intro h
  have hmem : (![2, 0, 0, 0] : MinkowskiSpace) ∈ causalCompletion slab := by
    intro w hw
    exfalso
    have hb : (![0, w 1, w 2, w 3] : MinkowskiSpace) ∈ slab := by
      change |(0 : ℝ)| < 1
      simp
    have hpos := hw _ hb
    rw [lorentzInner_apply] at hpos
    have e0 : (w - ![0, w 1, w 2, w 3]) 0 = w 0 := by
      change w 0 - 0 = _; ring
    have e1 : (w - ![0, w 1, w 2, w 3]) 1 = 0 := by
      change w 1 - w 1 = _; ring
    have e2 : (w - ![0, w 1, w 2, w 3]) 2 = 0 := by
      change w 2 - w 2 = _; ring
    have e3 : (w - ![0, w 1, w 2, w 3]) 3 = 0 := by
      change w 3 - w 3 = _; ring
    rw [e0, e1, e2, e3] at hpos
    nlinarith [mul_self_nonneg (w 0)]
  rw [h] at hmem
  have : |(2 : ℝ)| < 1 := hmem
  rw [abs_of_pos (by norm_num)] at this
  norm_num at this

/-- Control 3 (estimate): for parallel rods, translating along the rods' own time axis costs
only `|t|`, independent of the length `W`. -/
theorem parallel_estimate {W ε L t : ℝ} {x y : MinkowskiSpace}
    (hx : x ∈ rod (3 / 4) W ε 0) (hy : y ∈ rod (3 / 4) W ε (-L)) (ht : |t| ≤ L - 4 * ε) :
    (L - 2 * ε) ^ 2 - (2 * ε + |t|) ^ 2 ≤ lorentzInner (y + t • EE (3 / 4) - x) (y + t • EE (3 / 4) - x) := by
  have hrev := (frame_EE_e1 hs_plus).hrev (y + t • EE (3 / 4) - x)
  rw [mem_rod] at hx hy
  obtain ⟨hx1, hx3, hx2⟩ := hx
  obtain ⟨hy1, hy3, hy2⟩ := hy
  have a1 := abs_nonneg (x 1 - 0)
  have a2 := abs_nonneg (5 / 4 * x 0 - (3 / 4) * x 2)
  have b1 := abs_nonneg (y 1 - -L)
  have b2 := abs_nonneg (5 / 4 * y 0 - (3 / 4) * y 2)
  have tx : |5 / 4 * x 0 - (3 / 4) * x 2| < ε := by linarith
  have ty : |5 / 4 * y 0 - (3 / 4) * y 2| < ε := by linarith
  have cx : |x 1 - 0| < ε := by linarith
  have cy : |y 1 - -L| < ε := by linarith
  rw [abs_lt] at tx ty cx cy
  have hq1 : lorentzInner (y + t • EE (3 / 4) - x) e1 = y 1 - x 1 := by
    rw [inner_e1]
    have : EE (3 / 4) 1 = 0 := rfl
    simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul, this]; ring
  have hqE : lorentzInner (y + t • EE (3 / 4) - x) (EE (3 / 4)) =
      -(5 / 4 * y 0 - (3 / 4) * y 2) + (5 / 4 * x 0 - (3 / 4) * x 2) - t := by
    rw [inner_sub_left, inner_add_left, inner_smul_left, (frame_EE_e1 hs_plus).hEE, inner_EE, inner_EE]
    ring
  rw [hq1, hqE] at hrev
  have htn := abs_nonneg t
  have hc1 := le_abs_self t
  have hc2 := neg_abs_le t
  set T := -(5 / 4 * y 0 - (3 / 4) * y 2) + (5 / 4 * x 0 - (3 / 4) * x 2) - t with hT
  have hT1 : |T| ≤ 2 * ε + |t| := by
    rw [abs_le]
    constructor <;> rw [hT] <;> linarith [tx.1, tx.2, ty.1, ty.2]
  have hT2 : T ^ 2 ≤ (2 * ε + |t|) ^ 2 := by
    rw [← sq_abs T]
    exact pow_le_pow_left₀ (abs_nonneg _) hT1 2
  have hy1' : L - 2 * ε ≤ x 1 - y 1 := by linarith [cx.1, cx.2, cy.1, cy.2]
  have hε : 0 < ε := by linarith [cx.1, cx.2]
  have hLpos : 0 ≤ L - 2 * ε := by linarith
  have hsq : (L - 2 * ε) ^ 2 ≤ (y 1 - x 1) ^ 2 := by
    have : (y 1 - x 1) ^ 2 = (x 1 - y 1) ^ 2 := by ring
    rw [this]
    exact pow_le_pow_left₀ hLpos hy1' 2
  linarith

/-- Control 3: same tilt on both rods. The collar radius along the rods' own time axis is
`L - 4 ε`, with no dependence on `W`. The vanishing collar above comes from the opposite tilt. -/
theorem parallel_rods_collar {W ε L : ℝ} :
    lorentzInner (EE (3 / 4)) (EE (3 / 4)) = -1 ∧
      HasDirectionCollar (rod (3 / 4) W ε 0) (rod (3 / 4) W ε (-L)) (EE (3 / 4)) (L - 4 * ε) := by
  refine ⟨(frame_EE_e1 hs_plus).hEE, ?_⟩
  rintro t ht _ ⟨y, hy, rfl⟩ x hx
  have key := parallel_estimate hx hy ht.le
  have hA : 0 ≤ 2 * ε + |t| := by
    rw [mem_rod] at hx
    have := abs_nonneg (x 1 - 0)
    have := abs_nonneg (5 / 4 * x 0 - (3 / 4) * x 2)
    have := abs_nonneg t
    linarith [hx.1]
  have hpos : 0 < (L - 2 * ε) ^ 2 - (2 * ε + |t|) ^ 2 := by
    have : 2 * ε + |t| < L - 2 * ε := by linarith
    nlinarith
  linarith

/-- Control 3 continued: the parallel pair has invariant separation `L (L - 4 ε)`. -/
theorem parallel_rods_square {W ε L : ℝ} {x y : MinkowskiSpace} (hL : 4 * ε ≤ L)
    (hx : x ∈ rod (3 / 4) W ε 0) (hy : y ∈ rod (3 / 4) W ε (-L)) :
    L * (L - 4 * ε) ≤ lorentzInner (x - y) (x - y) := by
  have key := parallel_estimate (t := 0) hx hy (by simpa using hL)
  rw [lorentzInner_sub_self_comm]
  have h0 : y + (0 : ℝ) • EE (3 / 4) - x = y - x := by simp
  rw [h0] at key
  rw [abs_zero] at key
  nlinarith

end PhysProof.Rods

/-- Statement check: the target with every name fully qualified, outside the probe namespace. -/
example (d r : ℝ) (hd : 0 < d) (hr : 0 < r) :
    ∃ O V : Set PhysProof.MinkowskiSpace, IsOpen O ∧ IsOpen V ∧
      Bornology.IsBounded O ∧ Bornology.IsBounded V ∧
      O.Nonempty ∧ V.Nonempty ∧
      PhysProof.causalCompletion O = O ∧ PhysProof.causalCompletion V = V ∧
      V ⊆ PhysProof.causalComplement O ∧
      (∀ x ∈ PhysProof.causalCompletion O, ∀ y ∈ PhysProof.causalCompletion V,
        d ^ 2 ≤ PhysProof.lorentzInner (x - y) (x - y)) ∧
      ∀ u : PhysProof.MinkowskiSpace, PhysProof.lorentzInner u u = -1 →
        ¬ PhysProof.FreeScalarLorentzFrameClustering.HasDirectionCollar O V u r :=
  PhysProof.Rods.completed_separation_without_collar d r hd hr

set_option pp.fullNames true in
#check @PhysProof.Rods.completed_separation_without_collar
#print PhysProof.FreeScalarLorentzFrameClustering.HasDirectionCollar
#print PhysProof.FreeScalarLorentzFrameClustering.directionTranslate
#print PhysProof.causalComplement
#print PhysProof.causalCompletion

#print axioms PhysProof.Rods.completed_separation_without_collar
#print axioms PhysProof.Rods.completed_separation_without_collar_with_control
#print axioms PhysProof.Rods.rods_control
#print axioms PhysProof.Rods.rods_no_collar
#print axioms PhysProof.Rods.rods_square_lower
#print axioms PhysProof.Rods.completion_rod
#print axioms PhysProof.Rods.generic_agrees_with_rightWedge
#print axioms PhysProof.Rods.slab_not_complete
#print axioms PhysProof.Rods.parallel_rods_collar
#print axioms PhysProof.Rods.parallel_rods_square
