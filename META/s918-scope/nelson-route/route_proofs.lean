import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import PhysProof.Analysis.UnboundedOperator.Closure
import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.Analysis.SpecialFunctions.Exponential

/-! # s918 scope — nelson-route decomposition

Retirement route for `PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom`
by the deficiency (basic-criterion) argument, working with the closure `T̄ = closure T`:

* `T` symmetric ⇒ closable; `T̄` closed and symmetric; every `T`-analytic vector is
  `T̄`-analytic (same orbit), so `T̄` has dense analytic vectors.
* (Nelson core) for closed symmetric `S` with dense analytic vectors and `z = ±i`, a vector
  `u ⊥ Ran(S - z)` satisfies `⟪u, S y⟫ = z ⟪u, y⟫` on `D(S)`, hence `⟪u, Sⁿ x⟫ = zⁿ ⟪u, x⟫`
  along every orbit, hence `⟪u, e^{isS} x⟫ = e^{z i s} ⟪u, x⟫`. The unitary step
  `x ↦ e^{isS} x` (|s| < r/4) keeps the vector `S`-analytic with the SAME radius
  (isometry on each uniformly-shifted orbit) and preserves the norm, so it iterates:
  `|e^{z i s}|ᵏ |⟪u,x⟫| ≤ ‖u‖‖x‖` for all `k`, with `|e^{z i s}| > 1` for the right sign
  of `s`. Hence `⟪u, x⟫ = 0` on a dense set, so `u = 0`.
* closed + symmetric + trivial deficiency kernel ⇒ `Ran(S - z) = H` (closed range);
  symmetric + `Ran(S ∓ i) = H` ⇒ self-adjoint (the algebra of `stones_theorem_reverse`).
* `closure T` self-adjoint ⇒ `T` essentially self-adjoint (`Closure.lean`, proved).

route_proofs.lean (s918 scout): every lemma of route.lean now carries a genuine proof;
`#print axioms nelson_from_route` = [propext, Classical.choice, Quot.sound]. -/

noncomputable section

open PhysProof PhysProof.UnboundedOperator

namespace PhysProof.UnboundedOperator.NelsonRoute

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ## Group A — closure layer -/

/-- R1. Graph membership unpacked. -/
lemma mem_graph_iff' {S : UnboundedOperator H} {a b : H} :
    (a, b) ∈ (S.graph : Set (H × H)) ↔ ∃ h : a ∈ S.domain, S.toFun ⟨a, h⟩ = b := by
  constructor
  · rintro ⟨w, hw⟩
    have h1 : (w : H) = a := congrArg Prod.fst hw
    have h2 : S.toFun w = b := congrArg Prod.snd hw
    subst h1
    exact ⟨w.2, h2⟩
  · rintro ⟨h, hb⟩
    exact ⟨⟨a, h⟩, Prod.ext rfl hb⟩

/-- R2. A symmetric operator is closable. (The proof of `IsSelfAdjoint.isClosable`,
    Adjoint.lean:460, uses only symmetry; copy it.) -/
lemma isClosable_of_isSymmetric {T : UnboundedOperator H} (hsym : T.IsSymmetric) :
    T.IsClosable := by
  intro y hy
  have hS_closed : _root_.IsClosed (⋂ (x : T.domain), { p : H × H |
      inner ℂ p.1 (T.toFun x) = inner ℂ p.2 (↑x : H) }) :=
    isClosed_iInter fun x => isClosed_eq
      (continuous_fst.inner continuous_const) (continuous_snd.inner continuous_const)
  have hgraph_sub : (T.graph : Set (H × H)) ⊆ ⋂ (x : T.domain), { p : H × H |
      inner ℂ p.1 (T.toFun x) = inner ℂ p.2 (↑x : H) } := by
    intro p ⟨u, hu⟩
    simp only [Set.mem_iInter, Set.mem_setOf_eq]
    intro x
    have h1 : p.1 = ↑u := (congr_arg Prod.fst hu).symm
    have h2 : p.2 = T.toFun u := (congr_arg Prod.snd hu).symm
    rw [h1, h2]
    exact (hsym u x).symm
  have hmem := closure_minimal hgraph_sub hS_closed hy
  simp only [Set.mem_iInter, Set.mem_setOf_eq] at hmem
  apply T.domain_dense.eq_of_inner_left ℂ
  intro v hv
  rw [inner_zero_left]
  have h := hmem ⟨v, hv⟩
  rw [inner_zero_left] at h
  exact h.symm

/-- R3. The closure of a symmetric operator is symmetric (closed-set / limit argument on
    `closure_graph`). -/
lemma closure_isSymmetric {T : UnboundedOperator H} (hsym : T.IsSymmetric) :
    (UnboundedOperator.closure T).IsSymmetric := by
  have hcl := isClosable_of_isSymmetric hsym
  intro a b
  let G : Set (H × H) := (T.graph : Set (H × H))
  let C : Set ((H × H) × (H × H)) := {p | inner ℂ p.1.2 p.2.1 = inner ℂ p.1.1 p.2.2}
  have hC : _root_.IsClosed C :=
    isClosed_eq ((continuous_snd.comp continuous_fst).inner (continuous_fst.comp continuous_snd))
      ((continuous_fst.comp continuous_fst).inner (continuous_snd.comp continuous_snd))
  have hGG : G ×ˢ G ⊆ C := by
    rintro ⟨p, q⟩ ⟨⟨u, rfl⟩, ⟨w, rfl⟩⟩
    exact hsym u w
  have ha : ((a : H), (UnboundedOperator.closure T).toFun a) ∈ _root_.closure G := by
    rw [← closure_graph hcl]; exact ⟨a, rfl⟩
  have hb : ((b : H), (UnboundedOperator.closure T).toFun b) ∈ _root_.closure G := by
    rw [← closure_graph hcl]; exact ⟨b, rfl⟩
  have hmem : (((a : H), (UnboundedOperator.closure T).toFun a),
      ((b : H), (UnboundedOperator.closure T).toFun b)) ∈ C :=
    closure_minimal hGG hC (by rw [closure_prod_eq]; exact Set.mk_mem_prod ha hb)
  exact hmem

/-! ## Group B — orbit transport and uniform shifts -/

/-- R4a. An extension's domain contains every orbit point of the extended operator. -/
lemma ofExtension_mem {T S : UnboundedOperator H} (hST : S.IsExtensionOf T) {x : H}
    (o : AnalyticOrbit T x) (n : ℕ) : o.seq n ∈ S.domain := by
  have h := (mem_graph_iff' (S := S)).mp
    (hST (show (o.seq n, o.seq (n + 1)) ∈ (T.graph : Set (H × H)) from
      ⟨⟨o.seq n, o.seq_in_domain n⟩, Prod.ext rfl (o.seq_step n)⟩))
  exact h.1

/-- R4b. ... and acts on it as `T` does. -/
lemma ofExtension_step {T S : UnboundedOperator H} (hST : S.IsExtensionOf T) {x : H}
    (o : AnalyticOrbit T x) (n : ℕ) :
    S.toFun ⟨o.seq n, ofExtension_mem hST o n⟩ = o.seq (n + 1) := by
  have h := (mem_graph_iff' (S := S)).mp
    (hST (show (o.seq n, o.seq (n + 1)) ∈ (T.graph : Set (H × H)) from
      ⟨⟨o.seq n, o.seq_in_domain n⟩, Prod.ext rfl (o.seq_step n)⟩))
  exact h.2

/-- R4. Orbits transport to extensions with the same sequence and radius (data is genuine;
    only the two Prop fields defer to R4a/R4b). -/
def ofExtension {T S : UnboundedOperator H} (hST : S.IsExtensionOf T) {x : H}
    (o : AnalyticOrbit T x) : AnalyticOrbit S x where
  seq := o.seq
  seq_zero := o.seq_zero
  seq_in_domain := ofExtension_mem hST o
  seq_step := ofExtension_step hST o
  radius := o.radius
  radius_pos := o.radius_pos
  series_summable := o.series_summable

/-- R5. Dense analytic vectors pass to extensions (no sorry: from R4). -/
lemma hasDenseAnalyticVectors_of_extension {T S : UnboundedOperator H}
    (hST : S.IsExtensionOf T) (hd : HasDenseAnalyticVectors T) : HasDenseAnalyticVectors S :=
  hd.mono (fun _ hx => ⟨ofExtension hST hx.some⟩)

/-- R6. Uniform-radius k-fold shift summability: every tail orbit `n ↦ seq (n+k)` converges
    at radius `r/2` (bound `‖seq m‖ ≤ S·m!/rᵐ`, `(n+k)!/n! = k!·C(n+k,k)`,
    `summable_choose_mul_geometric_of_norm_lt_one k (‖1/2‖ < 1)`). The in-house `shift`
    only gives `r/2ᵏ` after `k` steps, which is useless for iteration. -/
lemma summable_nshift {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (k : ℕ) :
    Summable (fun n : ℕ => ‖o.seq (n + k)‖ * (o.radius / 2) ^ n / (Nat.factorial n : ℝ)) := by
  have hr := o.radius_pos
  set S : ℝ := ∑' n, ‖o.seq n‖ * o.radius ^ n / (Nat.factorial n : ℝ) with hS
  have hle : ∀ m, ‖o.seq m‖ * o.radius ^ m / (Nat.factorial m : ℝ) ≤ S := fun m =>
    o.series_summable.le_tsum m (fun _ _ => by positivity)
  have hS0 : 0 ≤ S := le_trans (by positivity) (hle 0)
  have hgeom : Summable (fun n : ℕ => (((n + k).choose k : ℕ) : ℝ) * (1 / 2 : ℝ) ^ n) :=
    summable_choose_mul_geometric_of_norm_lt_one k (by rw [Real.norm_eq_abs]; norm_num)
  refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_)
    (hgeom.mul_left (S * (Nat.factorial k : ℝ) / o.radius ^ k))
  have h1 := hle (n + k)
  have hfac : ((Nat.factorial (n + k) : ℕ) : ℝ)
      = (((n + k).choose k : ℕ) : ℝ) * (Nat.factorial n : ℝ) * (Nat.factorial k : ℝ) := by
    exact_mod_cast (Nat.add_choose_mul_factorial_mul_factorial n k).symm
  have hnf : (0 : ℝ) < Nat.factorial n := by exact_mod_cast Nat.factorial_pos n
  have hkf : (0 : ℝ) < Nat.factorial k := by exact_mod_cast Nat.factorial_pos k
  have hnkf : (0 : ℝ) < Nat.factorial (n + k) := by exact_mod_cast Nat.factorial_pos (n + k)
  rw [div_le_iff₀ hnkf] at h1
  calc ‖o.seq (n + k)‖ * (o.radius / 2) ^ n / (Nat.factorial n : ℝ)
      = (‖o.seq (n + k)‖ * o.radius ^ (n + k)) / (o.radius ^ k * 2 ^ n * Nat.factorial n) := by
        rw [div_pow, pow_add]; field_simp
    _ ≤ (S * Nat.factorial (n + k)) / (o.radius ^ k * 2 ^ n * Nat.factorial n) := by
        apply div_le_div_of_nonneg_right h1; positivity
    _ = S * (Nat.factorial k : ℝ) / o.radius ^ k
          * ((((n + k).choose k : ℕ) : ℝ) * (1 / 2 : ℝ) ^ n) := by
        rw [hfac, one_div, inv_pow]; field_simp

/-- R6'. The uniform k-fold shift as an orbit of `o.seq k` with radius `o.radius / 2`. -/
def nshift {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (k : ℕ) :
    AnalyticOrbit T (o.seq k) where
  seq n := o.seq (n + k)
  seq_zero := by simp
  seq_in_domain n := o.seq_in_domain (n + k)
  seq_step n := by
    rw [o.seq_step (n + k)]; congr 1; omega
  radius := o.radius / 2
  radius_pos := half_pos o.radius_pos
  series_summable := summable_nshift o k

/-- R7. The unitary step: for closed symmetric `S` and `|s| < r/4`, the evolved vector
    `e^{isS}x = o.expOrbit (i s)` is again `S`-analytic with the SAME radius.
    Construction: `seq' n := (nshift o n).expOrbit (i s)`; domain + step from
    `expOrbit_mem_graph_shift` (needs `S` closed) and a `tsum_congr` reindexing;
    `‖seq' n‖ = ‖o.seq n‖` by `norm_expOrbit_unitary` (needs `S` symmetric), so the
    radius-`r` summability is literally `o.series_summable`. -/
lemma unitaryStep {S : UnboundedOperator H} (hc : S.IsClosed) (hsym : S.IsSymmetric) {x : H}
    (o : AnalyticOrbit S x) (s : ℝ) (hs : |s| < o.radius / 4) :
    ∃ o' : AnalyticOrbit S (o.expOrbit (Complex.I * (s : ℂ))), o'.radius = o.radius := by
  have hr := o.radius_pos
  have habs : ‖Complex.I * (s : ℂ)‖ = |s| := by
    rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]
  have hgraph : ∀ n, ((nshift o n).expOrbit (Complex.I * s),
      (nshift o (n + 1)).expOrbit (Complex.I * s)) ∈ (S.graph : Set (H × H)) := by
    intro n
    have h := AnalyticOrbit.expOrbit_mem_graph_shift hc (nshift o n) (Complex.I * s)
      (by rw [habs]; change |s| < o.radius / 2; linarith)
      (by rw [habs]; change |s| < o.radius / 2 / 2; linarith)
    have heq : (nshift o n).shift.expOrbit (Complex.I * s)
        = (nshift o (n + 1)).expOrbit (Complex.I * s) := by
      unfold AnalyticOrbit.expOrbit
      refine tsum_congr (fun m => ?_)
      change _ • o.seq (m + 1 + n) = _ • o.seq (m + (n + 1))
      rw [show m + 1 + n = m + (n + 1) by omega]
    rwa [heq] at h
  refine ⟨{ seq := fun n => (nshift o n).expOrbit (Complex.I * s),
            seq_zero := ?_,
            seq_in_domain := fun n => ((mem_graph_iff' (S := S)).mp (hgraph n)).1,
            seq_step := fun n => ((mem_graph_iff' (S := S)).mp (hgraph n)).2,
            radius := o.radius, radius_pos := hr,
            series_summable := ?_ }, rfl⟩
  · unfold AnalyticOrbit.expOrbit
    rfl
  · have hn : ∀ n, ‖(nshift o n).expOrbit (Complex.I * s)‖ = ‖o.seq n‖ := fun n =>
      AnalyticOrbit.norm_expOrbit_unitary hsym (nshift o n) s
        (by change |s| < o.radius / 2; linarith)
    change Summable (fun n : ℕ =>
      ‖(nshift o n).expOrbit (Complex.I * s)‖ * o.radius ^ n / (Nat.factorial n : ℝ))
    simp_rw [hn]
    exact o.series_summable

/-! ## Group C — the eigen-functional along orbits -/

/-- R8. An approximate eigen-functional `u` (`⟪u, S y⟫ = c ⟪u, y⟫` on `D(S)`) sees the orbit
    as a geometric sequence. -/
lemma inner_seq_of_eigen {S : UnboundedOperator H} {u : H} {c : ℂ}
    (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (o : AnalyticOrbit S x) (n : ℕ) :
    inner ℂ u (o.seq n) = c ^ n * inner ℂ u x := by
  induction n with
  | zero => rw [o.seq_zero, pow_zero, one_mul]
  | succ n ih =>
    rw [← o.seq_step n, hu ⟨o.seq n, o.seq_in_domain n⟩]
    change c * inner ℂ u (o.seq n) = _
    rw [ih, pow_succ]; ring

/-- R9. ... hence the evolved vector as an exponential: `⟪u, e^{tS}x⟫ = e^{ct} ⟪u, x⟫`
    inside the radius (`inner_x_tsum` + `summable_complex_smul` + the exp series). -/
lemma inner_expOrbit_of_eigen {S : UnboundedOperator H} {u : H} {c : ℂ}
    (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (o : AnalyticOrbit S x) (t : ℂ) (ht : ‖t‖ < o.radius) :
    inner ℂ u (o.expOrbit t) = Complex.exp (c * t) * inner ℂ u x := by
  have hsum := o.summable_complex_smul t ht
  unfold AnalyticOrbit.expOrbit
  rw [AnalyticOrbit.inner_x_tsum hsum]
  have hterm : ∀ n : ℕ, inner ℂ u ((t ^ n / (Nat.factorial n : ℂ)) • o.seq n)
      = ((c * t) ^ n / (Nat.factorial n : ℂ)) * inner ℂ u x := by
    intro n; rw [inner_smul_right, inner_seq_of_eigen hu o n]; ring
  rw [tsum_congr hterm, tsum_mul_right]
  congr 1
  rw [Complex.exp_eq_exp_ℂ]
  exact (NormedSpace.expSeries_div_hasSum_exp (c * t)).tsum_eq

/-- R10. Iterating the unitary step `k` times: same radius, same norm, and the eigen-functional
    multiplied by `e^{c i s}` each time (induction from R7, R9, `norm_expOrbit_unitary`). -/
lemma iterate_unitaryStep {S : UnboundedOperator H} (hc : S.IsClosed) (hsym : S.IsSymmetric)
    {u : H} {c : ℂ} (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (o : AnalyticOrbit S x) (s : ℝ) (hs : |s| < o.radius / 4) (k : ℕ) :
    ∃ (φ : H) (o' : AnalyticOrbit S φ), o'.radius = o.radius ∧ ‖φ‖ = ‖x‖ ∧
      inner ℂ u φ = Complex.exp (c * (Complex.I * (s : ℂ))) ^ k * inner ℂ u x := by
  induction k with
  | zero => exact ⟨x, o, rfl, rfl, by simp⟩
  | succ k ih =>
    obtain ⟨φ, o', hr, hn, hi⟩ := ih
    have hs' : |s| < o'.radius / 4 := by rw [hr]; exact hs
    obtain ⟨o'', hr''⟩ := unitaryStep hc hsym o' s hs'
    have hpos := o'.radius_pos
    refine ⟨_, o'', hr''.trans hr, ?_, ?_⟩
    · rw [AnalyticOrbit.norm_expOrbit_unitary hsym o' s (by linarith [abs_nonneg s]), hn]
    · have hts : ‖Complex.I * (s : ℂ)‖ < o'.radius := by
        rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]
        linarith [abs_nonneg s]
      rw [inner_expOrbit_of_eigen hu o' _ hts, hi, pow_succ]; ring

/-- R11. Growth contradiction: an eigen-functional with non-real eigenvalue annihilates every
    analytic vector (choose `s = ∓ r/8` so `Re(c i s) = -c.im·s > 0`, then
    `|e^{cis}|ᵏ |⟪u,x⟫| ≤ ‖u‖‖x‖` for all `k`; `pow_unbounded_of_one_lt`). -/
lemma inner_eq_zero_of_eigen {S : UnboundedOperator H} (hc : S.IsClosed) (hsym : S.IsSymmetric)
    {u : H} {c : ℂ} (hcim : c.im ≠ 0)
    (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (hx : AnalyticVector S x) : inner ℂ u x = 0 := by
  obtain ⟨o⟩ := hx
  have hr := o.radius_pos
  set a : ℝ := |c.im| with ha
  have ha_pos : 0 < a := abs_pos.mpr hcim
  set s : ℝ := -(c.im / a) * (o.radius / 8) with hs_def
  have hs_abs : |s| = o.radius / 8 := by
    rw [hs_def, abs_mul, abs_neg, abs_div, ha, abs_abs, div_self (abs_pos.mpr hcim).ne', one_mul,
      abs_of_pos (by positivity)]
  have hs : |s| < o.radius / 4 := by rw [hs_abs]; linarith
  have hre : (c * (Complex.I * (s : ℂ))).re = a * (o.radius / 8) := by
    have h1 : (c * (Complex.I * (s : ℂ))).re = -c.im * s := by simp [Complex.mul_re]
    have h2 : c.im * c.im = a * a := (abs_mul_abs_self c.im).symm
    rw [h1, hs_def]
    calc -c.im * (-(c.im / a) * (o.radius / 8)) = (c.im * c.im) / a * (o.radius / 8) := by ring
      _ = (a * a) / a * (o.radius / 8) := by rw [h2]
      _ = a * (o.radius / 8) := by rw [mul_self_div_self]
  have hL : 1 < ‖Complex.exp (c * (Complex.I * (s : ℂ)))‖ := by
    rw [Complex.norm_exp, hre]
    have := Real.add_one_le_exp (a * (o.radius / 8))
    have : 0 < a * (o.radius / 8) := by positivity
    linarith
  by_contra hne
  have hpos : 0 < ‖inner ℂ u x‖ := norm_pos_iff.mpr hne
  obtain ⟨k, hk⟩ := pow_unbounded_of_one_lt (‖u‖ * ‖x‖ / ‖inner ℂ u x‖) hL
  obtain ⟨φ, o', -, hφn, hφi⟩ := iterate_unitaryStep hc hsym hu o s hs k
  have hbound : ‖inner ℂ u φ‖ ≤ ‖u‖ * ‖x‖ := by rw [← hφn]; exact norm_inner_le_norm u φ
  rw [hφi, norm_mul, norm_pow] at hbound
  rw [div_lt_iff₀ hpos] at hk
  linarith

/-- R12. Nelson core: trivial deficiency kernel at any non-real `z`
    (`u ⊥ Ran(S - z)` ⇒ `⟪u, S y⟫ = z ⟪u, y⟫` by conjugation; R11 on a dense set;
    `Dense.eq_zero_of_inner_left`). -/
lemma ker_trivial_of_dense_analytic {S : UnboundedOperator H} (hc : S.IsClosed)
    (hsym : S.IsSymmetric) (hd : HasDenseAnalyticVectors S) {z : ℂ} (hz : z.im ≠ 0) :
    ∀ y : H, (∀ x : S.domain, inner ℂ (S.shiftByScalar z x) y = 0) → y = 0 := by
  intro y hy
  have hu : ∀ w : S.domain, inner ℂ y (S.toFun w) = z * inner ℂ y (w : H) := by
    intro w
    have h := hy w
    simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h
    rw [inner_sub_left, inner_smul_left, sub_eq_zero] at h
    have h1 := congrArg (starRingEnd ℂ) h
    simp only [map_mul, starRingEnd_self_apply, inner_conj_symm] at h1
    exact h1
  exact Dense.eq_zero_of_inner_left ℂ hd (fun v hv => inner_eq_zero_of_eigen hc hsym hz hu hv)

/-! ## Group D — the basic criterion -/

/-- R13. Closed symmetric `S`, non-real `z`, trivial kernel of `(S - z)*`:
    `Ran(S - z) = H` (Step 1-4 of `spectrum_real`, Spectrum.lean:593, which use only
    closedness + `norm_shiftByScalar_le`). -/
lemma surjective_shiftByScalar_of_closed_symmetric {S : UnboundedOperator H}
    (hc : S.IsClosed) (hsym : S.IsSymmetric) {z : ℂ} (hz : z.im ≠ 0)
    (hker : ∀ y : H, (∀ x : S.domain, inner ℂ (S.shiftByScalar z x) y = 0) → y = 0) :
    Function.Surjective (S.shiftByScalar z) := by
  have hest : ∀ x : S.domain, |z.im| * ‖(↑x : H)‖ ≤ ‖S.shiftByScalar z x‖ :=
    hsym.norm_shiftByScalar_le z
  have him_pos : (0 : ℝ) < |z.im| := abs_pos.mpr hz
  set K := LinearMap.range (S.shiftByScalar z) with hK_def
  have hK_closed : _root_.IsClosed (K : Set H) := IsSeqClosed.isClosed (fun u p hu hlim => by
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
      simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h
      exact sub_eq_iff_eq_add.mp h
    have hTx_conv : Filter.Tendsto (fun n => S.toFun (x n))
        Filter.atTop (nhds (p + z • x₀)) := by
      simp_rw [hTx_eq]
      exact hlim.add (hx₀.const_smul z)
    have hgraph_mem : (x₀, p + z • x₀) ∈ (S.graph : Set (H × H)) := by
      have hmem_closure : (x₀, p + z • x₀) ∈ _root_.closure (S.graph : Set (H × H)) :=
        mem_closure_of_tendsto (hx₀.prodMk_nhds hTx_conv)
          (by filter_upwards with n; exact ⟨x n, rfl⟩)
      rwa [hc.closure_eq] at hmem_closure
    obtain ⟨w, hw⟩ := hgraph_mem
    have hw1 : (↑w : H) = x₀ := congr_arg Prod.fst hw
    have hw2 : S.toFun w = p + z • x₀ := congr_arg Prod.snd hw
    exact LinearMap.mem_range.mpr ⟨w, by
      simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk]
      rw [hw2, hw1, add_sub_cancel_right]⟩)
  have hK_orth : Kᗮ = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro y hy
    apply hker y
    intro v
    have h := (K.mem_orthogonal y).mp hy (S.shiftByScalar z v)
      (LinearMap.mem_range.mpr ⟨v, rfl⟩)
    exact h
  have hK_top : K = ⊤ := by
    haveI : CompleteSpace K := hK_closed.completeSpace_coe
    exact Submodule.orthogonal_eq_bot_iff.mp hK_orth
  intro y
  have hy_mem : y ∈ K := hK_top.symm ▸ Submodule.mem_top
  exact LinearMap.mem_range.mp hy_mem

/-- R14. Symmetric + `Ran(S - i) = Ran(S + i) = H` ⇒ self-adjoint (the algebraic core of
    `stones_theorem_reverse`, StonesTheorem.lean:2709, generalised from the generator). -/
lemma isSelfAdjoint_of_isSymmetric_of_surjective {S : UnboundedOperator H}
    (hsym : S.IsSymmetric)
    (hI : Function.Surjective (S.shiftByScalar Complex.I))
    (hnI : Function.Surjective (S.shiftByScalar (-Complex.I))) : S.IsSelfAdjoint := by
  refine isSelfAdjoint_of_isSymmetric_of_adjointDomain_le hsym ?_
  intro z hz
  obtain ⟨z_star, hz_star⟩ := hz
  obtain ⟨x₀, hx₀⟩ := hnI (z_star + Complex.I • z)
  set v := z - (↑x₀ : H) with hv_def
  suffices hv_zero : v = 0 by
    rw [hv_def, sub_eq_zero] at hv_zero
    rw [SetLike.mem_coe, hv_zero]; exact x₀.property
  have hAx₀ : S.toFun x₀ = z_star + Complex.I • v := by
    have hshift_eq : S.shiftByScalar (-Complex.I) x₀ = z_star + Complex.I • z := hx₀
    simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hshift_eq
    have h1 : S.toFun x₀ = z_star + Complex.I • z - Complex.I • (↑x₀ : H) := by
      have : S.toFun x₀ = (z_star + Complex.I • z) + (-Complex.I) • (↑x₀ : H) := by
        rwa [sub_eq_iff_eq_add] at hshift_eq
      rw [this]; simp only [neg_smul]; abel
    rw [h1, hv_def]; simp only [smul_sub]; abel
  have hv_orth : ∀ w : S.domain, inner ℂ v (S.shiftByScalar Complex.I w) = 0 := by
    intro w
    have hshift : S.shiftByScalar Complex.I w = S.toFun w - Complex.I • (↑w : H) := rfl
    rw [hshift, inner_sub_right]
    have hv_inner_Aw : inner ℂ v (S.toFun w)
        = inner ℂ z (S.toFun w) - inner ℂ (↑x₀ : H) (S.toFun w) := by
      rw [hv_def, inner_sub_left]
    have hz_Aw := hz_star w
    have hx₀_Aw : inner ℂ (↑x₀ : H) (S.toFun w) = inner ℂ (S.toFun x₀) (↑w : H) :=
      (hsym x₀ w).symm
    rw [hv_inner_Aw, hz_Aw, hx₀_Aw, hAx₀, inner_add_left, inner_smul_left, inner_smul_right]
    simp only [Complex.conj_I]
    ring
  have hv_all : ∀ y : H, inner ℂ v y = 0 := fun y => by
    obtain ⟨w, hw⟩ := hI y; rw [← hw]; exact hv_orth w
  exact inner_self_eq_zero.mp (hv_all v)

/-! ## Assembly — no sorry of its own -/

/-- **Nelson's theorem from the route.** Exact statement of
    `nelson_analytic_vector_ess_self_adjoint_axiom`. -/
theorem nelson_from_route (T : UnboundedOperator H) (hsym : T.IsSymmetric)
    (hdense : HasDenseAnalyticVectors T) : T.IsEssSelfAdjoint := by
  have hcl : T.IsClosable := isClosable_of_isSymmetric hsym
  have hSc : (UnboundedOperator.closure T).IsClosed := closure_isClosed hcl
  have hSsym : (UnboundedOperator.closure T).IsSymmetric := closure_isSymmetric hsym
  have hSd : HasDenseAnalyticVectors (UnboundedOperator.closure T) :=
    hasDenseAnalyticVectors_of_extension (closure_isExtension hcl) hdense
  have hIim : (Complex.I).im ≠ 0 := by simp
  have hnIim : (-Complex.I).im ≠ 0 := by simp
  refine isEssSelfAdjoint_of_closure_isSelfAdjoint hcl ?_
  exact isSelfAdjoint_of_isSymmetric_of_surjective hSsym
    (surjective_shiftByScalar_of_closed_symmetric hSc hSsym hIim
      (ker_trivial_of_dense_analytic hSc hSsym hSd hIim))
    (surjective_shiftByScalar_of_closed_symmetric hSc hSsym hnIim
      (ker_trivial_of_dense_analytic hSc hSsym hSd hnIim))

/-- The route's conclusion type is literally the axiom's. -/
example : @nelson_from_route = @nelson_analytic_vector_ess_self_adjoint_axiom := rfl

#print axioms nelson_from_route

end PhysProof.UnboundedOperator.NelsonRoute

-- s918 scope: off-path verification of each component
#print axioms PhysProof.UnboundedOperator.NelsonRoute.isClosable_of_isSymmetric
#print axioms PhysProof.UnboundedOperator.NelsonRoute.closure_isSymmetric
#print axioms PhysProof.UnboundedOperator.NelsonRoute.summable_nshift
#print axioms PhysProof.UnboundedOperator.NelsonRoute.unitaryStep
#print axioms PhysProof.UnboundedOperator.NelsonRoute.inner_eq_zero_of_eigen
#print axioms PhysProof.UnboundedOperator.NelsonRoute.surjective_shiftByScalar_of_closed_symmetric
#print axioms PhysProof.UnboundedOperator.NelsonRoute.isSelfAdjoint_of_isSymmetric_of_surjective
#check (PhysProof.UnboundedOperator.NelsonRoute.nelson_from_route :
  ∀ {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : PhysProof.UnboundedOperator H), T.IsSymmetric →
      PhysProof.UnboundedOperator.HasDenseAnalyticVectors T → T.IsEssSelfAdjoint)
