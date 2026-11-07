import DCCollar
import DCFreeNet

/-! Skeptic's controls for the double-cone collar review. Probe only.
Nothing here is imported from the colleague except through their published statements. -/

noncomputable section
open Set

namespace PhysProof.DCCollar
open FreeScalarLorentzFrameClustering FreeScalarVacuumAlgebraNet

/-! ## 0. Identity checks on what the file claims to use -/

/-- `theory` in the probe is the repo's free net, not a local shadow. -/
example (m : ℝ) (hm : 0 < m) : theory m hm = PhysProof.FreeScalarVacuumAlgebraNet.theory m hm := rfl

/-- The two probe copies of the collar predicate are the same predicate. -/
example : Lens3.HasCollarMassGap = Lens3F.HasCollarMassGap := rfl

/-- `truncated` is literally the expression in `HKTheory.hasMassGap`. -/
example (hk : HKTheory) {O V : Set MinkowskiSpace} (a : hk.net.algebra O) (b : hk.net.algebra V) :
    truncated hk a b = hk.vacuum (hk.net.embed O a * hk.net.embed V b)
      - hk.vacuum (hk.net.embed O a) * hk.vacuum (hk.net.embed V b) := rfl

/-! ## 1. Negated control for the headline: the no-go is false on the parallel class -/

/-- On parallel axes the very statement that `no_uniform_collar_constant` negates HOLDS, with `c = 1`.
So the headline is not true for a cheap reason such as an unsatisfiable collar. -/
theorem parallel_uniform_constant :
    ∃ c : ℝ, 0 < c ∧ ∀ (x₁ y₁ x₂ y₂ : MinkowskiSpace) (d : ℝ),
      ProperTips x₁ y₁ → ProperTips x₂ y₂ → ParallelTips x₁ y₁ x₂ y₂ → 0 < d →
      (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2) →
      ∃ u : MinkowskiSpace, lorentzInner u u = -1 ∧
        HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u (c * d) := by
  refine ⟨1, one_pos, fun x₁ y₁ x₂ y₂ d _ _ hp hd hpairs => ?_⟩
  obtain ⟨E, κ₁, κ₂, hE, hE0, hκ₁, hκ₂, hκ, hy₁, hy₂⟩ := hp
  obtain ⟨_, u, hu, hc⟩ := parallel_collar hE hE0 hκ₁ hκ₂ hκ hy₁ hy₂ hd hpairs
  exact ⟨u, hu, by simpa using hc⟩

/-! ## 2. Tilt alone does not break the ratio: in-plane displacement gives ratio exactly 1 -/

def tipsA (R c s : ℝ) : MinkowskiSpace × MinkowskiSpace :=
  (![-(R * c), -(R * s), 0, 0], ![R * c, R * s, 0, 0])
def tipsB (R c s L : ℝ) : MinkowskiSpace × MinkowskiSpace :=
  (![-(R * c), L + R * s, 0, 0], ![R * c, L - R * s, 0, 0])

section Inplane
variable {R c s r₀ : ℝ}

theorem ip_precA (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) :
    ProperTips (tipsA R c s).1 (tipsA R c s).2 := by
  have hc0 : 0 < c := by linarith
  have hT : 0 < R * c := by positivity
  refine ⟨by simp [tipsA]; linarith, ?_⟩
  rw [lorentzInner_apply]
  simp [tipsA]
  nlinarith [sq_pos_of_pos hR]

theorem ip_precB (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) (L : ℝ) :
    ProperTips (tipsB R c s L).1 (tipsB R c s L).2 := by
  have hc0 : 0 < c := by linarith
  have hT : 0 < R * c := by positivity
  refine ⟨by simp [tipsB]; linarith, ?_⟩
  rw [lorentzInner_apply]
  simp [tipsB]
  nlinarith [sq_pos_of_pos hR]

/-- The in-plane tilted pair is genuinely not parallel. -/
theorem ip_not_parallel (hR : 0 < R) (hc : 0 < c) (hs : s ≠ 0) (L : ℝ) :
    ¬ ParallelTips (tipsA R c s).1 (tipsA R c s).2 (tipsB R c s L).1 (tipsB R c s L).2 := by
  rintro ⟨E, κ₁, κ₂, _, hE0, _, _, _, hy₁, hy₂⟩
  have h10 := congrFun hy₁ 0
  have h11 := congrFun hy₁ 1
  have h20 := congrFun hy₂ 0
  have h21 := congrFun hy₂ 1
  simp [tipsA, tipsB] at h10 h11 h20 h21
  have hk : κ₁ = κ₂ := by
    have : κ₁ * E 0 = κ₂ * E 0 := by linarith
    exact mul_right_cancel₀ hE0.ne' this
  rw [hk] at h11
  have : R * s = 0 := by linarith
  rcases mul_eq_zero.mp this with h | h
  · exact hR.ne' h
  · exact hs h

theorem ip_collar (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) (hr₀ : 0 < r₀) :
    HasDirectionCollar (DoubleCone (tipsA R c s).1 (tipsA R c s).2)
      (DoubleCone (tipsB R c s (2 * R * c + r₀)).1 (tipsB R c s (2 * R * c + r₀)).2) labTime r₀ := by
  have hc0 : 0 < c := by linarith
  refine (hasDirectionCollar_iff (ip_precA hR hc hcs).precedes (ip_precB hR hc hcs _).precedes
    labTime r₀).mpr fun t ht => ?_
  obtain ⟨ht1, ht2⟩ := abs_lt.mp ht
  have hA : 0 < 2 * R * c := by positivity
  have hQp : (tipsB R c s (2 * R * c + r₀)).2 - (tipsA R c s).1 + t • labTime =
      ![2 * R * c + t, 2 * R * c + r₀, 0, 0] := by
    funext i
    fin_cases i <;> simp [tipsA, tipsB, labTime] <;> ring
  have hQm : (tipsB R c s (2 * R * c + r₀)).1 - (tipsA R c s).2 + t • labTime =
      ![-(2 * R * c) + t, 2 * R * c + r₀, 0, 0] := by
    funext i
    fin_cases i <;> simp [tipsA, tipsB, labTime] <;> ring
  rw [hQp, hQm]
  constructor
  · simp [lorentzInner_apply]
    nlinarith [mul_pos (show 0 < r₀ - t by linarith) (show 0 < 4 * R * c + r₀ + t by linarith)]
  · simp [lorentzInner_apply]
    nlinarith [mul_pos (show 0 < r₀ + t by linarith) (show 0 < 4 * R * c + r₀ - t by linarith)]

/-- The right corner of the first cone and the left corner of the second are at interval `r₀²`. -/
theorem ip_corner (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) (hs : 0 ≤ s) (hr₀ : 0 < r₀) :
    ∃ x ∈ DoubleCone (tipsA R c s).1 (tipsA R c s).2,
      ∃ y ∈ DoubleCone (tipsB R c s (2 * R * c + r₀)).1 (tipsB R c s (2 * R * c + r₀)).2,
        lorentzInner (x - y) (x - y) = r₀ ^ 2 := by
  have hc0 : 0 < c := by linarith
  have hsc : s ≤ c := by nlinarith
  have hRs : 0 ≤ R * s := by positivity
  have hRcs : R * s ≤ R * c := mul_le_mul_of_nonneg_left hsc hR.le
  refine ⟨![R * s, R * c, 0, 0], ?_, ![R * s, 2 * R * c + r₀ - R * c, 0, 0], ?_, ?_⟩
  · refine ⟨?_, ?_, ?_, ?_⟩
    · simp [tipsA]; nlinarith
    · rw [lorentzInner_apply]; simp [tipsA] <;> (try ring_nf) <;> (try norm_num)
    · simp [tipsA]; nlinarith
    · rw [lorentzInner_apply]; simp [tipsA] <;> (try ring_nf) <;> (try norm_num)
  · refine ⟨?_, ?_, ?_, ?_⟩
    · simp [tipsB]; nlinarith
    · rw [lorentzInner_apply]; simp [tipsB] <;> (try ring_nf) <;> (try norm_num)
    · simp [tipsB]; nlinarith
    · rw [lorentzInner_apply]; simp [tipsB] <;> (try ring_nf) <;> (try norm_num)
  · rw [lorentzInner_apply]; simp; ring

/-- **Ratio exactly 1 on a tilted, non-parallel pair, for every rapidity.** So "the tilt is what breaks
the ratio" (`fam_parallel_control`'s docstring) is incomplete: the out-of-plane displacement is also
needed, and the family with its displacement moved in-plane satisfies the negated headline at `c = 1`. -/
theorem inplane_ratio_one (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) (hs : 0 < s) (hr₀ : 0 < r₀) :
    ¬ ParallelTips (tipsA R c s).1 (tipsA R c s).2
        (tipsB R c s (2 * R * c + r₀)).1 (tipsB R c s (2 * R * c + r₀)).2 ∧
    (∀ x ∈ DoubleCone (tipsA R c s).1 (tipsA R c s).2,
      ∀ y ∈ DoubleCone (tipsB R c s (2 * R * c + r₀)).1 (tipsB R c s (2 * R * c + r₀)).2,
        lorentzInner (x - y) (x - y) ≥ r₀ ^ 2) ∧
    (∃ x ∈ DoubleCone (tipsA R c s).1 (tipsA R c s).2,
      ∃ y ∈ DoubleCone (tipsB R c s (2 * R * c + r₀)).1 (tipsB R c s (2 * R * c + r₀)).2,
        lorentzInner (x - y) (x - y) = r₀ ^ 2) ∧
    HasDirectionCollar (DoubleCone (tipsA R c s).1 (tipsA R c s).2)
      (DoubleCone (tipsB R c s (2 * R * c + r₀)).1 (tipsB R c s (2 * R * c + r₀)).2) labTime r₀ :=
  ⟨ip_not_parallel hR (by linarith) hs.ne' _,
   pairs_of_collar labTime_unit hr₀ (ip_collar hR hc hcs hr₀),
   ip_corner hR hc hcs hs.le hr₀,
   ip_collar hR hc hcs hr₀⟩

end Inplane

/-! ## 3. The claim "r_max is the invariant distance from 0 to the hull", which the file does not state -/

theorem collarMax_hull_eq (x₁ y₁ x₂ y₂ : MinkowskiSpace) :
    collarMax 0 0 (x₂ - y₁) (y₂ - x₁) = collarMax x₁ y₁ x₂ y₂ := by
  have hA : hullAxis 0 0 (x₂ - y₁) (y₂ - x₁) = hullAxis x₁ y₁ x₂ y₂ := by
    funext i
    simp only [hullAxis, Pi.smul_apply, Pi.add_apply, Pi.sub_apply, Pi.zero_apply, smul_eq_mul]
    ring
  have hC : centreDiff 0 0 (x₂ - y₁) (y₂ - x₁) = centreDiff x₁ y₁ x₂ y₂ := by
    funext i
    simp only [centreDiff, Pi.smul_apply, Pi.add_apply, Pi.sub_apply, Pi.zero_apply, smul_eq_mul]
    ring
  simp only [collarMax, centreSpace, centreTime, hullHeight, hA, hC]

/-- Compiled here, not in the colleague's file: `collarMax` is exactly the invariant distance from `0` to
the hull double cone, both directions. -/
theorem collarMax_is_hull_distance {x₁ y₁ x₂ y₂ : MinkowskiSpace}
    (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂)
    (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0)
    (hp : 0 < lorentzInner (y₂ - x₁) (y₂ - x₁)) (hm : 0 < lorentzInner (x₂ - y₁) (x₂ - y₁))
    (hr : 0 < collarMax x₁ y₁ x₂ y₂) :
    (∀ z ∈ DoubleCone (x₂ - y₁) (y₂ - x₁), (collarMax x₁ y₁ x₂ y₂) ^ 2 ≤ lorentzInner z z) ∧
    (∀ d : ℝ, 0 < d → (∀ z ∈ DoubleCone (x₂ - y₁) (y₂ - x₁), d ^ 2 ≤ lorentzInner z z) →
      d ≤ collarMax x₁ y₁ x₂ y₂) := by
  constructor
  · intro z hz
    obtain ⟨u, hu, hc⟩ := exists_collar h₁ h₂ hW hp hm
    have hc' : HasDirectionCollar {(0 : MinkowskiSpace)} (DoubleCone (x₂ - y₁) (y₂ - x₁)) u
        (collarMax x₁ y₁ x₂ y₂) := fun t ht =>
      (translation_data_eq_hull h₁ h₂ (t • u)).mp (hc t ht)
    have := pairs_of_collar hu hr hc' 0 (mem_singleton _) z hz
    rw [zero_sub] at this
    have he : lorentzInner (-z) (-z) = lorentzInner z z := by
      simp only [lorentzInner_apply, Pi.neg_apply]; ring
    rw [he] at this
    exact this
  · intro d hd hall
    set W := hullAxis x₁ y₁ x₂ y₂ with hWd
    set ρ := hullHeight x₁ y₁ x₂ y₂ with hρd
    have hρ0 : 0 < ρ := Real.sqrt_pos.mpr (by linarith)
    have hρ2 : ρ ^ 2 = -lorentzInner W W := hullHeight_sq hW
    set E : MinkowskiSpace := (1 / ρ) • W with hEd
    have hE : lorentzInner E E = -1 := by
      rw [hEd, inner_smul_left, inner_comm' W, inner_smul_left, inner_comm' W W]
      have hWW : lorentzInner W W = -ρ ^ 2 := by linarith
      rw [hWW]; field_simp
    have hW0 : 0 ≤ W 0 := by
      have := h₁.1
      have := h₂.1
      simp only [hWd, hullAxis, Pi.smul_apply, Pi.add_apply, Pi.sub_apply, smul_eq_mul]
      linarith
    have hW0' : W 0 ≠ 0 := by
      intro h0
      rw [lorentzInner_apply, h0] at hW
      nlinarith [sq_nonneg (W 1), sq_nonneg (W 2), sq_nonneg (W 3)]
    have hE0 : 0 < E 0 := by
      simp only [hEd, Pi.smul_apply, smul_eq_mul]
      have : 0 < W 0 := lt_of_le_of_ne hW0 (Ne.symm hW0')
      positivity
    have hy₂ : y₂ - x₁ = (x₂ - y₁) + (2 * ρ) • E := by
      have : (2 * ρ) • E = (2 : ℝ) • W := by
        rw [hEd, smul_smul]
        congr 1
        field_simp
      rw [this, hWd]
      funext i
      simp only [hullAxis, Pi.smul_apply, Pi.add_apply, Pi.sub_apply, smul_eq_mul]
      ring
    have hy₁ : (0 : MinkowskiSpace) = 0 + (0 : ℝ) • E := by simp
    have hpairs : ∀ x ∈ DoubleCone (0 : MinkowskiSpace) 0, ∀ y ∈ DoubleCone (x₂ - y₁) (y₂ - x₁),
        lorentzInner (x - y) (x - y) ≥ d ^ 2 := by
      intro x hx y hy
      rw [doubleCone_self, mem_singleton_iff] at hx
      subst hx
      rw [zero_sub]
      have he : lorentzInner (-y) (-y) = lorentzInner y y := by
        simp only [lorentzInner_apply, Pi.neg_apply]; ring
      rw [he]
      exact hall y hy
    have := (parallel_collar hE hE0 le_rfl (by positivity : (0 : ℝ) ≤ 2 * ρ)
      (by positivity : (0 : ℝ) < 0 + 2 * ρ) hy₁ hy₂ hd hpairs).1
    rwa [collarMax_hull_eq] at this

/-! ## 4. Mutants of the geometry, stated and refuted in the kernel -/

/-- Mutant of `fam_no_collar`: replacing `r₀ < r` by `r₀ ≤ r` makes it FALSE (`fam_collar_control`).
The strict inequality is load-bearing, so the collar value is exact. -/
theorem mutant_fam_no_collar_le_false :
    ¬ ∀ (R c s r₀ r : ℝ) (u : MinkowskiSpace), 0 < R → 1 ≤ c → c ^ 2 - s ^ 2 = 1 → 0 < r₀ →
      lorentzInner u u = -1 → r₀ ≤ r → ¬ HasDirectionCollar (famO R c s) (famV R c s r₀) u r := by
  intro h
  exact h 1 1 0 1 1 labTime one_pos le_rfl (by norm_num) one_pos labTime_unit le_rfl
    (fam_collar_control one_pos le_rfl (by norm_num) one_pos)

/-- Mutant of `fam_pairs`: `c` in place of `c - 1` is FALSE, by an explicit pair of equator points.
So the transverse-extent argument cannot be replaced by the boosted extent. -/
theorem mutant_fam_pairs_false :
    ¬ ∀ x ∈ famO 1 (5 / 4) (3 / 4), ∀ y ∈ famV 1 (5 / 4) (3 / 4) 1,
      lorentzInner (x - y) (x - y) ≥ 1 * (4 * 1 * (5 / 4) + 1) := by
  intro h
  have hx : (![0, 0, 1, 0] : MinkowskiSpace) ∈ famO 1 (5 / 4) (3 / 4) := by
    refine ⟨?_, ?_, ?_, ?_⟩
    · norm_num [coneX]
    · rw [lorentzInner_apply]; norm_num [coneX]
    · norm_num [coneY]
    · rw [lorentzInner_apply]; norm_num [coneY]
  have hy : (![0, 0, 5 / 2, 0] : MinkowskiSpace) ∈ famV 1 (5 / 4) (3 / 4) 1 := by
    refine ⟨?_, ?_, ?_, ?_⟩
    · norm_num [coneX]
    · rw [lorentzInner_apply]; norm_num [coneX]
    · norm_num [coneY]
    · rw [lorentzInner_apply]; norm_num [coneY]
  have := h _ hx _ hy
  rw [lorentzInner_apply] at this
  norm_num at this

/-! ## 5. No-go at every positive rapidity (the file compiles only `cosh θ = 17/8`) -/

theorem doubleCone_no_collar_any_rapidity {c s d r : ℝ} (hc : 1 < c) (hcs : c ^ 2 - s ^ 2 = 1)
    (hd : 0 < d) (hr : 0 < r) :
    ∃ R L : ℝ, 0 < R ∧
      (∀ x ∈ DoubleCone (coneX (R * c) (R * s) 0) (coneY (R * c) (R * s) 0),
        ∀ y ∈ DoubleCone (coneX (R * c) (-(R * s)) L) (coneY (R * c) (-(R * s)) L),
          lorentzInner (x - y) (x - y) ≥ d ^ 2) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ HasDirectionCollar
          (DoubleCone (coneX (R * c) (R * s) 0) (coneY (R * c) (R * s) 0))
          (DoubleCone (coneX (R * c) (-(R * s)) L) (coneY (R * c) (-(R * s)) L)) u r := by
  have hc1 : 0 < c - 1 := by linarith
  set R := d ^ 2 / (2 * r * (c - 1)) with hRd
  have hR : 0 < R := by positivity
  have hr₀ : 0 < r / 2 := by positivity
  refine ⟨R, 2 * R * c + r / 2, hR, fun x hx y hy => ?_,
    fun u hu => fam_no_collar hR hc.le hcs hr₀ hu (by linarith)⟩
  have h := fam_pairs hR hc.le hcs hr₀ hx hy
  have hval : r / 2 * (4 * R * (c - 1)) = d ^ 2 := by
    rw [hRd]; field_simp; ring
  nlinarith [sq_pos_of_pos hr₀]

/-! ## 5b. The form the route actually needs -/

/-- `no_uniform_collar_constant` excludes `r ≥ c d`. A distance form with an arbitrary constant `C` needs only
`r ≥ c d - b`, since `e^{-Δ' r} ≤ e^{Δ' b} e^{-Δ' c d}`. That affine form is ALSO excluded, from
`doubleCone_no_collar`. This is the statement the notes' "the route cannot give the distance form" requires;
it is not the named headline, though it is a two-line corollary of a compiled theorem. -/
theorem no_affine_collar_bound :
    ¬ ∃ c b : ℝ, 0 < c ∧ ∀ (x₁ y₁ x₂ y₂ : MinkowskiSpace) (d : ℝ),
      ProperTips x₁ y₁ → ProperTips x₂ y₂ → 0 < d →
      (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2) →
      ∃ u : MinkowskiSpace, lorentzInner u u = -1 ∧
        HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u (c * d - b) := by
  rintro ⟨c, b, hc, h⟩
  set d : ℝ := (|b| + 2) / c with hdd
  have hd : 0 < d := by positivity
  have hcd : c * d = |b| + 2 := by rw [hdd]; field_simp
  obtain ⟨x₁, y₁, x₂, y₂, h₁, h₂, _, hpairs, hno⟩ := doubleCone_no_collar (d := d) (r := 1) hd one_pos
  obtain ⟨u, hu, hcol⟩ := h x₁ y₁ x₂ y₂ d h₁ h₂ hd hpairs
  have hle : (1 : ℝ) ≤ c * d - b := by
    rw [hcd]; have := le_abs_self b; linarith
  exact hno u hu (HasDirectionCollar_mono hle hcol)

/-! ## 6. Mutants and vacuous corners of the class predicates -/

theorem hullHeight_pos {x₁ y₁ x₂ y₂ : MinkowskiSpace} (h₁ : ProperTips x₁ y₁) (h₂ : ProperTips x₂ y₂) :
    0 < hullHeight x₁ y₁ x₂ y₂ := by
  have hW := hullAxis_timelike (x₂ := x₂) (y₂ := y₂) h₁.precedes h₂.precedes h₁.timelike
  exact Real.sqrt_pos.mpr (by linarith)

/-- For `K ≤ 0` the class `ρ ≤ K d` contains no proper pair, so the predicate holds at EVERY positive rate
in EVERY theory. `hK` in `ratio_gap_rate_cap` is load-bearing; "fails above 2πm on each class" needs it. -/
theorem ratioClass_vacuous {K Δ : ℝ} (hK : K ≤ 0) (hΔ : 0 < Δ) (hk : HKTheory) :
    HasClassGap (ratioClass K) hk Δ := by
  refine ⟨hΔ, 1, one_pos, fun x₁ y₁ x₂ y₂ d h₁ h₂ hd hp => ?_⟩
  exfalso
  have hpos := hullHeight_pos h₁ h₂
  have hle : hullHeight x₁ y₁ x₂ y₂ ≤ K * d := hp
  nlinarith

/-- For `ρ₀ ≤ 0` likewise. So `hullBounded_gap_iff` needs its `∀ ρ₀ > 0`, and "exactly the same gap set" is
not a statement about each fixed bound: it is false at `ρ₀ ≤ 0`, and for `0 < ρ₀ < 6` the cap is not compiled. -/
theorem hullClass_vacuous {ρ₀ Δ : ℝ} (hρ₀ : ρ₀ ≤ 0) (hΔ : 0 < Δ) (hk : HKTheory) :
    HasClassGap (hullClass ρ₀) hk Δ := by
  refine ⟨hΔ, 1, one_pos, fun x₁ y₁ x₂ y₂ d h₁ h₂ hd hp => ?_⟩
  exfalso
  have hpos := hullHeight_pos h₁ h₂
  have hle : hullHeight x₁ y₁ x₂ y₂ ≤ ρ₀ := hp
  linarith

section Free
variable (m : ℝ) (hm : 0 < m)

/-- Mutant of `ratioFactor` (`+K` for `-K`): the mutated `ratio_gap` conclusion is FALSE for every `K > 0`. -/
theorem mutant_ratioFactor_false {K : ℝ} (hK : 0 < K) :
    ¬ HasClassGap (ratioClass K) (theory m hm) ((Real.sqrt (K ^ 2 + 1) + K) * (2 * Real.pi * m)) := by
  intro h
  have hcap := ratio_gap_rate_cap m hm hK h
  have hmass : 0 < 2 * Real.pi * m := by have := Real.pi_pos; positivity
  have h1 : 1 ≤ Real.sqrt (K ^ 2 + 1) := Real.le_sqrt_of_sq_le (by nlinarith [sq_nonneg K])
  nlinarith

/-- Mutant of the rate: `3πm` in place of `2πm` is FALSE on the parallel class. -/
theorem mutant_rate_false : ¬ HasClassGap parallelClass (theory m hm) (3 * Real.pi * m) := by
  intro h
  have := ((parallel_gap_iff m hm).mp h).2
  have hmass : 0 < Real.pi * m := by have := Real.pi_pos; positivity
  nlinarith

/-- Non-vacuity of the rate cap's teeth at the top: the parallel class IS satisfied at exactly `2πm`. -/
theorem parallel_full_rate : HasClassGap parallelClass (theory m hm) (2 * Real.pi * m) :=
  (parallel_gap_iff m hm).mpr ⟨by have := Real.pi_pos; positivity, le_rfl⟩

/-- `ratio_gap` has no `0 < K` premise, so at `K = -1` it literally returns a rate above `2πm`,
through an empty class. Harmless, but `ratio_gap` read alone looks like it beats the cap. -/
theorem ratio_gap_above_cap_at_negative_K :
    HasClassGap (ratioClass (-1)) (theory m hm) (ratioFactor (-1) * (2 * Real.pi * m)) ∧
      2 * Real.pi * m < ratioFactor (-1) * (2 * Real.pi * m) := by
  have hmass : 0 < 2 * Real.pi * m := by have := Real.pi_pos; positivity
  refine ⟨ratio_gap m hm (mul_pos ratioFactor_pos hmass) le_rfl, ?_⟩
  have h1 : 1 ≤ Real.sqrt ((-1 : ℝ) ^ 2 + 1) := Real.le_sqrt_of_sq_le (by norm_num)
  rw [ratioFactor]
  nlinarith

end Free

#print axioms not_properTips_self
#print axioms hullAxis_sq
#print axioms parallel_uniform_constant
#print axioms inplane_ratio_one
#print axioms no_affine_collar_bound
#print axioms collarMax_is_hull_distance
#print axioms mutant_fam_no_collar_le_false
#print axioms mutant_fam_pairs_false
#print axioms doubleCone_no_collar_any_rapidity
#print axioms ratioClass_vacuous
#print axioms hullClass_vacuous
#print axioms mutant_ratioFactor_false
#print axioms mutant_rate_false
#print axioms parallel_full_rate
#print axioms ratio_gap_above_cap_at_negative_K

end PhysProof.DCCollar
