import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import PhysProof.Analysis.UnboundedOperator.Closure
import Mathlib.Analysis.SpecialFunctions.Exponential

/-! s918 nelson-inventory feasibility probe A2: the analytic core.
G4 (uniform-radius k-shift), G5 (deficiency functional along an orbit is an
exponential), G6 (one isometric step along the imaginary axis keeps the radius),
G7 (iterate + blow-up => the deficiency vector is orthogonal to every analytic
vector). NOT a repo edit. -/

noncomputable section
namespace PhysProof
namespace UnboundedOperator

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ### G4: uniform-radius shifts -/

/-- Real-sequence one-step shift: summable at radius `r` gives the shifted
series summable at every `ρ < r`. -/
lemma summable_shift_of_summable {a : ℕ → ℝ} (ha : ∀ n, 0 ≤ a n) {r ρ : ℝ}
    (hr : 0 < r) (hρ0 : 0 ≤ ρ) (hρ : ρ < r)
    (hs : Summable (fun n : ℕ => a n * r ^ n / (Nat.factorial n : ℝ))) :
    Summable (fun n : ℕ => a (n + 1) * ρ ^ n / (Nat.factorial n : ℝ)) := by
  set S : ℝ := ∑' n : ℕ, a n * r ^ n / (Nat.factorial n : ℝ) with hS_def
  have hle : ∀ n : ℕ, a n * r ^ n / (Nat.factorial n : ℝ) ≤ S := fun n =>
    hs.le_tsum n (fun j _ => by have := ha j; positivity)
  have hS0 : 0 ≤ S := tsum_nonneg (fun j => by have := ha j; positivity)
  set q : ℝ := ρ / r with hq_def
  have hq0 : 0 ≤ q := div_nonneg hρ0 hr.le
  have hq1 : ‖q‖ < 1 := by
    rw [Real.norm_eq_abs, abs_of_nonneg hq0]; exact (div_lt_one hr).mpr hρ
  have h1 : Summable (fun n : ℕ => (n : ℝ) ^ 1 * q ^ n) :=
    summable_pow_mul_geometric_of_norm_lt_one 1 hq1
  have h2 : Summable (fun n : ℕ => q ^ n) := summable_geometric_of_norm_lt_one hq1
  have h3 : Summable (fun n : ℕ => (S / r) * (((n : ℝ) + 1) * q ^ n)) :=
    ((h1.add h2).congr (fun n => by ring)).mul_left _
  refine Summable.of_nonneg_of_le (fun n => by have := ha (n + 1); positivity) (fun n => ?_) h3
  have hSn := hle (n + 1)
  have hf : (Nat.factorial (n + 1) : ℝ) = ((n : ℝ) + 1) * (Nat.factorial n : ℝ) := by
    push_cast [Nat.factorial_succ]; ring
  have hfpos : 0 < (Nat.factorial n : ℝ) := by exact_mod_cast Nat.factorial_pos n
  have key : a (n + 1) * ρ ^ n / (Nat.factorial n : ℝ)
      = (a (n + 1) * r ^ (n + 1) / (Nat.factorial (n + 1) : ℝ)) * (((n : ℝ) + 1) * q ^ n / r) := by
    rw [hf, hq_def, div_pow]; field_simp; ring
  rw [key]
  have hnn : 0 ≤ ((n : ℝ) + 1) * q ^ n / r := by positivity
  calc _ ≤ S * (((n : ℝ) + 1) * q ^ n / r) := mul_le_mul_of_nonneg_right hSn hnn
    _ = (S / r) * (((n : ℝ) + 1) * q ^ n) := by ring

/-- k-fold shifted series is summable at every `ρ < radius`. -/
lemma AnalyticOrbit.summable_kshift {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (k : ℕ) : ∀ ρ : ℝ, 0 ≤ ρ → ρ < o.radius →
      Summable (fun n : ℕ => ‖o.seq (n + k)‖ * ρ ^ n / (Nat.factorial n : ℝ)) := by
  induction k with
  | zero =>
    intro ρ hρ0 hρ
    simpa using o.summable_at_smaller_radius hρ0 hρ.le
  | succ k ih =>
    intro ρ hρ0 hρ
    have hmid0 : 0 ≤ (ρ + o.radius) / 2 := by linarith [o.radius_pos]
    have hmid : (ρ + o.radius) / 2 < o.radius := by linarith
    have hr' : 0 < (ρ + o.radius) / 2 := by linarith [o.radius_pos]
    have := summable_shift_of_summable (a := fun n => ‖o.seq (n + k)‖) (fun _ => norm_nonneg _)
      hr' hρ0 (by linarith) (ih _ hmid0 hmid)
    refine this.congr (fun n => ?_)
    simp only
    rw [show n + 1 + k = n + (k + 1) by ring]

/-- The orbit of `o.seq k` at any radius `ρ < radius` (uniform in `k`). -/
def AnalyticOrbit.orbitAt {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (k : ℕ) (ρ : ℝ) (hρ0 : 0 < ρ) (hρ : ρ < o.radius) : AnalyticOrbit T (o.seq k) where
  seq n := o.seq (n + k)
  seq_zero := by simp
  seq_in_domain n := o.seq_in_domain (n + k)
  seq_step n := by
    have h := o.seq_step (n + k)
    rw [show n + 1 + k = n + k + 1 by ring]
    exact h
  radius := ρ
  radius_pos := hρ0
  series_summable := o.summable_kshift k ρ hρ0.le hρ

@[simp] lemma AnalyticOrbit.orbitAt_seq {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (k : ℕ) (ρ : ℝ) (hρ0 : 0 < ρ) (hρ : ρ < o.radius) (n : ℕ) :
    (o.orbitAt k ρ hρ0 hρ).seq n = o.seq (n + k) := rfl

/-! ### G5: a deficiency functional along an orbit -/

lemma AnalyticOrbit.inner_seq_of_eigen {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    {ψ : H} {c : ℂ}
    (hψ : ∀ z : T.domain, @inner ℂ H _ ψ (T.toFun z) = c * @inner ℂ H _ ψ (z : H)) (n : ℕ) :
    @inner ℂ H _ ψ (o.seq n) = c ^ n * @inner ℂ H _ ψ x := by
  induction n with
  | zero => simp [o.seq_zero]
  | succ k ih =>
    rw [← o.seq_step k, hψ]
    change c * @inner ℂ H _ ψ (o.seq k) = _
    rw [ih, pow_succ]; ring

lemma AnalyticOrbit.inner_expOrbit_of_eigen {T : UnboundedOperator H} {x : H}
    (o : AnalyticOrbit T x) {ψ : H} {c : ℂ}
    (hψ : ∀ z : T.domain, @inner ℂ H _ ψ (T.toFun z) = c * @inner ℂ H _ ψ (z : H))
    (t : ℂ) (ht : ‖t‖ < o.radius) :
    @inner ℂ H _ ψ (o.expOrbit t) = Complex.exp (t * c) * @inner ℂ H _ ψ x := by
  unfold AnalyticOrbit.expOrbit
  rw [AnalyticOrbit.inner_x_tsum (o.summable_complex_smul t ht)]
  have h : ∀ n : ℕ, @inner ℂ H _ ψ ((t ^ n / (Nat.factorial n : ℂ)) • o.seq n)
      = ((t * c) ^ n / (Nat.factorial n : ℂ)) * @inner ℂ H _ ψ x := by
    intro n
    rw [inner_smul_right, o.inner_seq_of_eigen hψ n, mul_pow]; ring
  rw [tsum_congr h, tsum_mul_right, Complex.exp_eq_exp_ℂ,
    (NormedSpace.expSeries_div_hasSum_exp (t * c)).tsum_eq]

/-! ### G6: one isometric step keeps the radius (closed symmetric `S`) -/

lemma graph_mem_domain {S : UnboundedOperator H} {v w : H}
    (h : (v, w) ∈ (S.graph : Set (H × H))) : v ∈ S.domain := by
  obtain ⟨z, hz⟩ := h
  have h1 : (z : H) = v := congrArg Prod.fst hz
  exact h1 ▸ z.2

lemma graph_apply {S : UnboundedOperator H} {v w : H}
    (h : (v, w) ∈ (S.graph : Set (H × H))) (hv : v ∈ S.domain) : S.toFun ⟨v, hv⟩ = w := by
  obtain ⟨z, hz⟩ := h
  have h1 : (z : H) = v := congrArg Prod.fst hz
  have h2 : S.toFun z = w := congrArg Prod.snd hz
  have h3 : (⟨v, hv⟩ : S.domain) = z := Subtype.ext h1.symm
  rw [h3, h2]

lemma AnalyticOrbit.expOrbit_congr_seq {T : UnboundedOperator H} {x y : H}
    (o₁ : AnalyticOrbit T x) (o₂ : AnalyticOrbit T y) (h : ∀ n, o₁.seq n = o₂.seq n) (t : ℂ) :
    o₁.expOrbit t = o₂.expOrbit t := by
  unfold AnalyticOrbit.expOrbit
  exact tsum_congr (fun n => by rw [h n])

lemma norm_I_mul_real (s : ℝ) : ‖Complex.I * (s : ℂ)‖ = |s| := by
  rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]

/-- The step: for closed symmetric `S`, `y = U(s)x` is again `S`-analytic with
the SAME radius (the isometry makes `‖Sⁿ y‖ = ‖Sⁿ x‖`). -/
def AnalyticOrbit.step {S : UnboundedOperator H} (hSc : S.IsClosed) (hsym : S.IsSymmetric)
    {x : H} (o : AnalyticOrbit S x) (s : ℝ) (hs : 4 * |s| < o.radius) :
    AnalyticOrbit S (o.expOrbit (Complex.I * (s : ℂ))) :=
  have hρ0 : 0 < o.radius / 2 := half_pos o.radius_pos
  have hρ : o.radius / 2 < o.radius := half_lt_self o.radius_pos
  have habs : 0 ≤ |s| := abs_nonneg s
  have ht1 : ‖Complex.I * (s : ℂ)‖ < o.radius / 2 := by rw [norm_I_mul_real]; linarith
  have ht2 : ∀ n, ‖Complex.I * (s : ℂ)‖ < ((o.orbitAt n _ hρ0 hρ).shift).radius := by
    intro n; rw [AnalyticOrbit.shift_radius, norm_I_mul_real]; change |s| < o.radius / 2 / 2
    linarith
  have hgraph : ∀ n, ((o.orbitAt n _ hρ0 hρ).expOrbit (Complex.I * (s : ℂ)),
      (o.orbitAt (n + 1) _ hρ0 hρ).expOrbit (Complex.I * (s : ℂ))) ∈ (S.graph : Set (H × H)) := by
    intro n
    have hm := (o.orbitAt n _ hρ0 hρ).expOrbit_mem_graph_shift hSc _ ht1 (ht2 n)
    rwa [AnalyticOrbit.expOrbit_congr_seq ((o.orbitAt n _ hρ0 hρ).shift)
      (o.orbitAt (n + 1) _ hρ0 hρ) (fun m => by
        simp only [AnalyticOrbit.shift_seq, AnalyticOrbit.orbitAt_seq]
        rw [show m + 1 + n = m + (n + 1) by ring])] at hm
  { seq := fun n => (o.orbitAt n _ hρ0 hρ).expOrbit (Complex.I * (s : ℂ))
    seq_zero := AnalyticOrbit.expOrbit_congr_seq _ o (fun m => by simp) _
    seq_in_domain := fun n => graph_mem_domain (hgraph n)
    seq_step := fun n => graph_apply (hgraph n) _
    radius := o.radius
    radius_pos := o.radius_pos
    series_summable := by
      refine o.series_summable.congr (fun n => ?_)
      have hn : ‖(o.orbitAt n _ hρ0 hρ).expOrbit (Complex.I * (s : ℂ))‖ = ‖o.seq n‖ :=
        (o.orbitAt n _ hρ0 hρ).norm_expOrbit_unitary hsym s (by change |s| < o.radius / 2; linarith)
      simp only [hn] }

@[simp] lemma AnalyticOrbit.step_radius {S : UnboundedOperator H} (hSc : S.IsClosed)
    (hsym : S.IsSymmetric) {x : H} (o : AnalyticOrbit S x) (s : ℝ) (hs : 4 * |s| < o.radius) :
    (o.step hSc hsym s hs).radius = o.radius := rfl

/-! ### G7: iterate and blow up -/

theorem AnalyticOrbit.inner_eq_zero_of_eigen {S : UnboundedOperator H} (hSc : S.IsClosed)
    (hsym : S.IsSymmetric) {c : ℂ} (hc : c.im ≠ 0) {ψ : H}
    (hψ : ∀ z : S.domain, @inner ℂ H _ ψ (S.toFun z) = c * @inner ℂ H _ ψ (z : H))
    {x : H} (o : AnalyticOrbit S x) : @inner ℂ H _ ψ x = 0 := by
  set r := o.radius with hr_def
  have hr := o.radius_pos
  -- choose s with -s * c.im > 0 and 4|s| < r
  obtain ⟨s, hs4, hspos⟩ : ∃ s : ℝ, 4 * |s| < r ∧ 0 < -(s * c.im) := by
    rcases lt_or_gt_of_ne hc with hneg | hpos
    · refine ⟨r / 8, ?_, ?_⟩
      · rw [abs_of_pos (by positivity)]; linarith
      · have : 0 < r / 8 := by positivity
        nlinarith
    · refine ⟨-(r / 8), ?_, ?_⟩
      · rw [abs_neg, abs_of_pos (by positivity)]; linarith
      · have : 0 < r / 8 := by positivity
        nlinarith
  set E : ℂ := Complex.exp (Complex.I * (s : ℂ) * c) with hE
  have hEre : (Complex.I * (s : ℂ) * c).re = -(s * c.im) := by
    simp [Complex.mul_re, Complex.mul_im]
  have hEn : 1 < ‖E‖ := by
    rw [hE, Complex.norm_exp, hEre]; exact Real.one_lt_exp_iff.mpr hspos
  have hts : ∀ {y : H} (oy : AnalyticOrbit S y), oy.radius = r → ‖Complex.I * (s : ℂ)‖ < oy.radius := by
    intro y oy hoy; rw [norm_I_mul_real, hoy]; linarith [abs_nonneg s]
  -- induction: y_k with an orbit of radius r, ‖y_k‖ = ‖x‖, ⟪ψ, y_k⟫ = E^k ⟪ψ, x⟫
  have hind : ∀ k : ℕ, ∃ (y : H) (oy : AnalyticOrbit S y), oy.radius = r ∧ ‖y‖ = ‖x‖ ∧
      @inner ℂ H _ ψ y = E ^ k * @inner ℂ H _ ψ x := by
    intro k
    induction k with
    | zero => exact ⟨x, o, rfl, rfl, by simp⟩
    | succ k ih =>
      obtain ⟨y, oy, hoy, hny, hiy⟩ := ih
      have hs' : 4 * |s| < oy.radius := by rw [hoy]; exact hs4
      refine ⟨oy.expOrbit (Complex.I * (s : ℂ)), oy.step hSc hsym s hs', by simp [hoy], ?_, ?_⟩
      · rw [oy.norm_expOrbit_unitary hsym s (by rw [hoy]; linarith [abs_nonneg s]), hny]
      · rw [oy.inner_expOrbit_of_eigen hψ _ (hts oy hoy), hiy, pow_succ]; ring
  -- blow-up
  by_contra hne
  have hpos : 0 < ‖@inner ℂ H _ ψ x‖ := norm_pos_iff.mpr hne
  have hbound : ∀ k : ℕ, ‖E‖ ^ k * ‖@inner ℂ H _ ψ x‖ ≤ ‖ψ‖ * ‖x‖ := by
    intro k
    obtain ⟨y, _, _, hny, hiy⟩ := hind k
    have := norm_inner_le_norm (𝕜 := ℂ) ψ y
    rw [hiy, norm_mul, norm_pow, hny] at this
    exact this
  have htend : Filter.Tendsto (fun k : ℕ => ‖E‖ ^ k * ‖@inner ℂ H _ ψ x‖) Filter.atTop Filter.atTop :=
    (tendsto_pow_atTop_atTop_of_one_lt hEn).atTop_mul_const hpos
  obtain ⟨k, hk⟩ := (htend.eventually_gt_atTop (‖ψ‖ * ‖x‖)).exists
  exact absurd (hbound k) (not_le.mpr hk)

/-- G7 + density: a deficiency vector of a closed symmetric operator with dense
analytic vectors vanishes. -/
theorem eq_zero_of_eigen_of_hasDense {S : UnboundedOperator H} (hSc : S.IsClosed)
    (hsym : S.IsSymmetric) (hd : HasDenseAnalyticVectors S) {c : ℂ} (hc : c.im ≠ 0) {ψ : H}
    (hψ : ∀ z : S.domain, @inner ℂ H _ ψ (S.toFun z) = c * @inner ℂ H _ ψ (z : H)) : ψ = 0 := by
  have h0 : ∀ x ∈ analyticVectorSet S, @inner ℂ H _ ψ x = 0 := by
    intro x hx
    obtain ⟨o⟩ := hx
    exact o.inner_eq_zero_of_eigen hSc hsym hc hψ
  have := hd.eq_of_inner_left (𝕜 := ℂ) (x := ψ) (y := 0) (fun v hv => by
    rw [h0 v hv, inner_zero_left])
  exact this

end UnboundedOperator
end PhysProof

#print axioms PhysProof.UnboundedOperator.AnalyticOrbit.summable_kshift
#print axioms PhysProof.UnboundedOperator.AnalyticOrbit.inner_expOrbit_of_eigen
#print axioms PhysProof.UnboundedOperator.AnalyticOrbit.step
#print axioms PhysProof.UnboundedOperator.AnalyticOrbit.inner_eq_zero_of_eigen
#print axioms PhysProof.UnboundedOperator.eq_zero_of_eigen_of_hasDense
