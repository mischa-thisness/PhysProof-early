import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import PhysProof.Analysis.UnboundedOperator.Closure
import PhysProof.Analysis.UnboundedOperator.Spectrum
import PhysProof.Analysis.UnboundedOperator.DiagonalOperator
import Mathlib.Analysis.SpecialFunctions.Exponential

/-! s918 nelson-inventory feasibility probe (full): A1 + A2 + A3 concatenated —
the exact statement of `nelson_analytic_vector_ess_self_adjoint_axiom` proved
as a theorem in scratch, without the axiom. NOT a repo edit. -/

noncomputable section
namespace PhysProof
namespace UnboundedOperator

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]


/-- G1: a symmetric operator is closable. -/
theorem IsSymmetric.isClosable {T : UnboundedOperator H} (hsym : T.IsSymmetric) :
    T.IsClosable := by
  intro y hy
  have hS_closed : _root_.IsClosed (⋂ (x : T.domain), { p : H × H |
      @inner ℂ H _ p.2 (↑x) = @inner ℂ H _ p.1 (T.toFun x) }) :=
    isClosed_iInter fun x => isClosed_eq
      (continuous_snd.inner continuous_const) (continuous_fst.inner continuous_const)
  have hgraph_sub : (T.graph : Set (H × H)) ⊆ ⋂ (x : T.domain), { p : H × H |
      @inner ℂ H _ p.2 (↑x) = @inner ℂ H _ p.1 (T.toFun x) } := by
    rintro p ⟨u, rfl⟩
    simp only [Set.mem_iInter, Set.mem_setOf_eq]
    intro x
    exact hsym u x
  have hmem := closure_minimal hgraph_sub hS_closed hy
  simp only [Set.mem_iInter, Set.mem_setOf_eq, inner_zero_left] at hmem
  apply T.domain_dense.eq_of_inner_left ℂ
  intro v hv
  rw [inner_zero_left]
  exact hmem ⟨v, hv⟩

/-- G2: the closure of a symmetric operator is symmetric. -/
theorem IsSymmetric.closure_isSymmetric {T : UnboundedOperator H} (hsym : T.IsSymmetric) :
    (closure T).IsSymmetric := by
  have hcl := hsym.isClosable
  have hG := closure_graph hcl
  -- stage 1: every closure-graph point is symmetric against every T-graph point
  have stage1 : ∀ p ∈ _root_.closure (T.graph : Set (H × H)), ∀ u : T.domain,
      @inner ℂ H _ p.2 (↑u) = @inner ℂ H _ p.1 (T.toFun u) := by
    intro p hp
    have hS_closed : _root_.IsClosed (⋂ (u : T.domain), { p : H × H |
        @inner ℂ H _ p.2 (↑u) = @inner ℂ H _ p.1 (T.toFun u) }) :=
      isClosed_iInter fun u => isClosed_eq
        (continuous_snd.inner continuous_const) (continuous_fst.inner continuous_const)
    have hsub : (T.graph : Set (H × H)) ⊆ ⋂ (u : T.domain), { p : H × H |
        @inner ℂ H _ p.2 (↑u) = @inner ℂ H _ p.1 (T.toFun u) } := by
      rintro q ⟨w, rfl⟩
      simp only [Set.mem_iInter, Set.mem_setOf_eq]
      intro u; exact hsym w u
    have := closure_minimal hsub hS_closed hp
    simpa only [Set.mem_iInter, Set.mem_setOf_eq] using this
  -- stage 2: fix a closure-graph point p, close in the second slot
  intro a b
  have ha : ((a : H), (closure T).toFun a) ∈ _root_.closure (T.graph : Set (H × H)) := by
    rw [← hG]; exact ⟨a, rfl⟩
  have hb : ((b : H), (closure T).toFun b) ∈ _root_.closure (T.graph : Set (H × H)) := by
    rw [← hG]; exact ⟨b, rfl⟩
  set p : H × H := ((a : H), (closure T).toFun a)
  have hS2 : _root_.IsClosed { q : H × H | @inner ℂ H _ p.2 q.1 = @inner ℂ H _ p.1 q.2 } :=
    isClosed_eq (continuous_const.inner continuous_fst) (continuous_const.inner continuous_snd)
  have hsub2 : (T.graph : Set (H × H)) ⊆ { q : H × H | @inner ℂ H _ p.2 q.1 = @inner ℂ H _ p.1 q.2 } := by
    rintro q ⟨u, rfl⟩
    exact stage1 p ha u
  exact closure_minimal hsub2 hS2 hb

/-- G3: an analytic orbit of `T` is an analytic orbit of any extension `S ⊇ T`. -/
def AnalyticOrbit.ofExtension {T S : UnboundedOperator H} (hext : S.IsExtensionOf T)
    {x : H} (o : AnalyticOrbit T x) : AnalyticOrbit S x where
  seq := o.seq
  seq_zero := o.seq_zero
  seq_in_domain n := by
    obtain ⟨w, hw⟩ := hext ⟨⟨o.seq n, o.seq_in_domain n⟩, rfl⟩
    have h1 : (w : H) = o.seq n := congrArg Prod.fst hw
    exact h1 ▸ w.2
  seq_step n := by
    obtain ⟨w, hw⟩ := hext ⟨⟨o.seq n, o.seq_in_domain n⟩, rfl⟩
    have h1 : (w : H) = o.seq n := congrArg Prod.fst hw
    have h2 : S.toFun w = T.toFun ⟨o.seq n, o.seq_in_domain n⟩ := congrArg Prod.snd hw
    have h3 : ∀ h : o.seq n ∈ S.domain, S.toFun ⟨o.seq n, h⟩ = S.toFun w :=
      fun h => congrArg S.toFun (Subtype.ext h1.symm)
    rw [h3, h2, o.seq_step n]
  radius := o.radius
  radius_pos := o.radius_pos
  series_summable := o.series_summable

theorem HasDenseAnalyticVectors.of_extension {T S : UnboundedOperator H}
    (hext : S.IsExtensionOf T) (hd : HasDenseAnalyticVectors T) :
    HasDenseAnalyticVectors S :=
  hd.mono fun _ hx => by
    obtain ⟨o⟩ := hx
    exact ⟨o.ofExtension hext⟩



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


/-! ### G8: closed range of `S - z` for closed symmetric `S` (extracted from
`spectrum_real` Step 1, with `hsa.isClosed` replaced by `hSc`) -/

theorem IsSymmetric.isClosed_range_shiftByScalar {S : UnboundedOperator H}
    (hsym : S.IsSymmetric) (hSc : S.IsClosed) {z : ℂ} (hz : z.im ≠ 0) :
    _root_.IsClosed (LinearMap.range (S.shiftByScalar z) : Set H) := by
  have hest : ∀ x : S.domain, |z.im| * ‖(↑x : H)‖ ≤ ‖S.shiftByScalar z x‖ :=
    hsym.norm_shiftByScalar_le z
  have him_pos : (0 : ℝ) < |z.im| := abs_pos.mpr hz
  refine IsSeqClosed.isClosed (fun u p hu hlim => ?_)
  choose x hx using fun n => LinearMap.mem_range.mp (hu n)
  have hcauchy : CauchySeq (fun n => (↑(x n) : H)) := by
    rw [Metric.cauchySeq_iff']
    intro ε hε
    obtain ⟨N, hN⟩ := Metric.cauchySeq_iff'.mp hlim.cauchySeq
      (|z.im| * ε) (mul_pos him_pos hε)
    exact ⟨N, fun m hm => by
      have hNm := hN m hm
      rw [dist_eq_norm] at hNm ⊢
      rw [norm_sub_rev] at hNm
      have est := hest (x N - x m)
      rw [map_sub, hx N, hx m, Submodule.coe_sub] at est
      rw [norm_sub_rev (↑(x m) : H) (↑(x N) : H)]
      nlinarith [lt_of_le_of_lt est hNm]⟩
  obtain ⟨x₀, hx₀⟩ := cauchySeq_tendsto_of_complete hcauchy
  have hTx_eq : ∀ n, S.toFun (x n) = u n + z • (↑(x n) : H) := fun n => by
    have h := hx n
    simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h
    exact sub_eq_iff_eq_add.mp h
  have hTx_conv : Filter.Tendsto (fun n => S.toFun (x n))
      Filter.atTop (nhds (p + z • x₀)) := by
    simp_rw [hTx_eq]
    exact hlim.add (hx₀.const_smul z)
  have hgraph_mem : (x₀, p + z • x₀) ∈ (S.graph : Set (H × H)) := by
    have hmem_closure : (x₀, p + z • x₀) ∈ _root_.closure (S.graph : Set (H × H)) :=
      mem_closure_of_tendsto (hx₀.prodMk_nhds hTx_conv)
        (by filter_upwards with n; exact ⟨x n, rfl⟩)
    rwa [hSc.closure_eq] at hmem_closure
  obtain ⟨w, hw⟩ := hgraph_mem
  have hw1 : (↑w : H) = x₀ := congr_arg Prod.fst hw
  have hw2 : S.toFun w = p + z • x₀ := congr_arg Prod.snd hw
  exact LinearMap.mem_range.mpr ⟨w, by
    simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk]
    rw [hw2, hw1, add_sub_cancel_right]⟩

/-- Orthogonality to `Ran(S - z)` is the eigen-relation `⟪y, S x⟫ = z ⟪y, x⟫`. -/
lemma eigen_of_orth_range_shiftByScalar {S : UnboundedOperator H} {z : ℂ} {y : H}
    (hy : ∀ x : S.domain, @inner ℂ H _ (S.shiftByScalar z x) y = 0) :
    ∀ x : S.domain, @inner ℂ H _ y (S.toFun x) = z * @inner ℂ H _ y (↑x : H) := by
  intro x
  have h0 := hy x
  simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h0
  rw [inner_sub_left, inner_smul_left, sub_eq_zero] at h0
  have h1 := congr_arg (starRingEnd ℂ) h0
  simp only [map_mul, starRingEnd_self_apply, inner_conj_symm] at h1
  exact h1

/-- Dense analytic vectors + closed symmetric => `S - z` is onto for `Im z ≠ 0`. -/
theorem surjective_shiftByScalar_of_hasDense {S : UnboundedOperator H} (hSc : S.IsClosed)
    (hsym : S.IsSymmetric) (hd : HasDenseAnalyticVectors S) {z : ℂ} (hz : z.im ≠ 0) :
    Function.Surjective (S.shiftByScalar z) := by
  set K := LinearMap.range (S.shiftByScalar z) with hK_def
  have hK_closed : _root_.IsClosed (K : Set H) := hsym.isClosed_range_shiftByScalar hSc hz
  have hK_orth : Kᗮ = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro y hy
    refine eq_zero_of_eigen_of_hasDense hSc hsym hd hz (eigen_of_orth_range_shiftByScalar ?_)
    intro v
    exact (K.mem_orthogonal y).mp hy (S.shiftByScalar z v) (LinearMap.mem_range.mpr ⟨v, rfl⟩)
  have hK_top : K = ⊤ := by
    haveI : CompleteSpace K := hK_closed.completeSpace_coe
    exact Submodule.orthogonal_eq_bot_iff.mp hK_orth
  intro y
  have hy_mem : y ∈ K := hK_top.symm ▸ Submodule.mem_top
  exact LinearMap.mem_range.mp hy_mem

/-! ### G9: symmetric + Ran(A ± i) = H => D(A*) ⊆ D(A) (extracted from
`stones_theorem_reverse`, generalised from `G.generator` to any symmetric `A`) -/

theorem adjointDomain_subset_of_surjective {A : UnboundedOperator H} (hsym : A.IsSymmetric)
    (hplus_surj : Function.Surjective (A.shiftByScalar (-Complex.I)))
    (hminus_surj : Function.Surjective (A.shiftByScalar Complex.I)) :
    (A.adjointDomain : Set H) ⊆ (A.domain : Set H) := by
  intro z hz
  rw [SetLike.mem_coe] at hz ⊢
  obtain ⟨z_star, hz_star⟩ := hz
  obtain ⟨x₀, hx₀⟩ := hplus_surj (z_star + Complex.I • z)
  set v := z - (↑x₀ : H) with hv_def
  suffices hv_zero : v = 0 by
    rw [hv_def, sub_eq_zero] at hv_zero
    rw [hv_zero]
    exact x₀.property
  have hv_orth : ∀ w : A.domain, @inner ℂ H _ v (A.shiftByScalar Complex.I w) = 0 := by
    intro w
    have hshift : A.shiftByScalar Complex.I w = A.toFun w - Complex.I • (↑w : H) := rfl
    rw [hshift, inner_sub_right]
    have hv_inner_Aw : @inner ℂ H _ v (A.toFun w) =
        @inner ℂ H _ z (A.toFun w) - @inner ℂ H _ (↑x₀ : H) (A.toFun w) := by
      rw [hv_def, inner_sub_left]
    have hz_Aw := hz_star w
    have hx₀_Aw : @inner ℂ H _ (↑x₀ : H) (A.toFun w) =
        @inner ℂ H _ (A.toFun x₀) (↑w : H) := (hsym x₀ w).symm
    have hAx₀ : A.toFun x₀ = z_star + Complex.I • v := by
      have hshift_eq : A.shiftByScalar (-Complex.I) x₀ = z_star + Complex.I • z := hx₀
      simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hshift_eq
      have h1 : A.toFun x₀ = z_star + Complex.I • z - Complex.I • (↑x₀ : H) := by
        have : A.toFun x₀ = (z_star + Complex.I • z) + (-Complex.I) • (↑x₀ : H) := by
          rwa [sub_eq_iff_eq_add] at hshift_eq
        rw [this]; simp only [neg_smul]; abel
      rw [h1, hv_def]; simp only [smul_sub]; abel
    rw [hv_inner_Aw, hz_Aw, hx₀_Aw, hAx₀]
    rw [inner_add_left, inner_smul_left, inner_smul_right]
    simp only [Complex.conj_I]
    ring
  have hv_orth_all : ∀ y : H, @inner ℂ H _ v y = 0 := by
    intro y
    obtain ⟨w, hw⟩ := hminus_surj y
    rw [← hw, hv_orth w]
  exact inner_self_eq_zero.mp (hv_orth_all v)

/-! ### G10: assembly — the axiom's exact statement as a theorem -/

theorem nelson_analytic_vector_ess_self_adjoint' (T : UnboundedOperator H)
    (hdense : HasDenseAnalyticVectors T) : T.IsEssSelfAdjoint := by
  have hsym : T.IsSymmetric := by assumption
  have hcl := hsym.isClosable
  have hSc := closure_isClosed hcl
  have hSsym := hsym.closure_isSymmetric
  have hSd := hdense.of_extension (closure_isExtension hcl)
  have hI : (Complex.I).im ≠ 0 := by simp
  have hnI : (-Complex.I).im ≠ 0 := by simp
  exact isEssSelfAdjoint_of_closure_isSelfAdjoint hcl
    (isSelfAdjoint_of_isSymmetric_of_adjointDomain_le hSsym
      (adjointDomain_subset_of_surjective hSsym
        (surjective_shiftByScalar_of_hasDense hSc hSsym hSd hnI)
        (surjective_shiftByScalar_of_hasDense hSc hSsym hSd hI)))

/-- Consumer re-check: `diagOp` essential self-adjointness without the axiom. -/
theorem diagOp_isEssSelfAdjoint' (lam : ℕ → ℝ) : (diagOp lam).IsEssSelfAdjoint :=
  nelson_analytic_vector_ess_self_adjoint' (diagOp lam)
    (diagOp_isSymmetric lam) (diagOp_hasDenseAnalyticVectors lam)

end UnboundedOperator
end PhysProof

#print axioms PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint'
#print axioms PhysProof.UnboundedOperator.diagOp_isEssSelfAdjoint'
#check @PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint'
