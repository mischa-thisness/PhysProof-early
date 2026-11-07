import PhysProof.Physics.QFT.FreeField.FreeScalarLorentzFrameClustering

/-! # Collars between double cones

Probe, not part of the build. Everything here is geometry of `DoubleCone` from `HaagKastler.lean`
and `HasDirectionCollar` from `FreeScalarLorentzFrameClustering.lean`.

* `translate_subset_causalComplement_iff`: only the two tip differences decide spacelike separation
  of a translate of one double cone from another.
* `exists_collar`, `no_collar_above`: the exact best collar radius over all unit timelike directions.
* `collar_lower_bound`: `√(ρ² + d²) - ρ ≤ r`, where `ρ` is half the proper time of the hull's axis.
* `doubleCone_no_collar`, `no_uniform_collar_constant`: the universal `c` does not exist.
* `unit_radius_no_collar`: fixing the proper radii and letting the rapidity run also kills it.
* `parallel_collar`: for parallel axes the collar radius is exactly the invariant distance.
-/

noncomputable section
open Set

namespace PhysProof.DCCollar
open FreeScalarLorentzFrameClustering

/-! ## Bilinearity -/

theorem inner_add_left (x y z : MinkowskiSpace) :
    lorentzInner (x + y) z = lorentzInner x z + lorentzInner y z := by
  simp only [lorentzInner_apply, Pi.add_apply]; ring

theorem inner_smul_left (c : ℝ) (x z : MinkowskiSpace) :
    lorentzInner (c • x) z = c * lorentzInner x z := by
  simp only [lorentzInner_apply, Pi.smul_apply, smul_eq_mul]; ring

theorem inner_comm' (x z : MinkowskiSpace) : lorentzInner x z = lorentzInner z x := by
  simp only [lorentzInner_apply]; ring

theorem inner_neg_left (x z : MinkowskiSpace) : lorentzInner (-x) z = -lorentzInner x z := by
  simp only [lorentzInner_apply, Pi.neg_apply]; ring

theorem sq_add (x y : MinkowskiSpace) :
    lorentzInner (x + y) (x + y) =
      lorentzInner x x + 2 * lorentzInner x y + lorentzInner y y := by
  simp only [lorentzInner_apply, Pi.add_apply]; ring

/-! ## The tip criterion -/

theorem mem_doubleCone_iff {x y z : MinkowskiSpace} :
    z ∈ DoubleCone x y ↔ MinkowskiPrecedes x z ∧ MinkowskiPrecedes z y := by
  simp only [DoubleCone, mem_ofPred_eq, MinkowskiPrecedes]
  tauto

theorem left_mem {x y : MinkowskiSpace} (h : MinkowskiPrecedes x y) : x ∈ DoubleCone x y :=
  mem_doubleCone_iff.mpr ⟨minkowskiPrecedes_refl x, h⟩

theorem right_mem {x y : MinkowskiSpace} (h : MinkowskiPrecedes x y) : y ∈ DoubleCone x y :=
  mem_doubleCone_iff.mpr ⟨h, minkowskiPrecedes_refl y⟩

/-- **The hull theorem.** A translate of one double cone is spacelike to another exactly when the two
tip differences, translated, are spacelike. Nothing else about the two cones matters. -/
theorem translate_subset_causalComplement_iff {x₁ y₁ x₂ y₂ : MinkowskiSpace}
    (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂) (τ : MinkowskiSpace) :
    ((fun y => y + τ) '' DoubleCone x₂ y₂ ⊆ causalComplement (DoubleCone x₁ y₁)) ↔
      0 < lorentzInner (y₂ - x₁ + τ) (y₂ - x₁ + τ) ∧
      0 < lorentzInner (x₂ - y₁ + τ) (x₂ - y₁ + τ) := by
  constructor
  · intro h
    constructor
    · have := h (mem_image_of_mem _ (right_mem h₂)) x₁ (left_mem h₁)
      have he : y₂ + τ - x₁ = y₂ - x₁ + τ := by abel
      rwa [he] at this
    · have := h (mem_image_of_mem _ (left_mem h₂)) y₁ (right_mem h₁)
      have he : x₂ + τ - y₁ = x₂ - y₁ + τ := by abel
      rwa [he] at this
  · rintro ⟨hp, hm⟩ _ ⟨y, hy, rfl⟩ x hx
    obtain ⟨hx1, hx2⟩ := mem_doubleCone_iff.mp hx
    obtain ⟨hy1, hy2⟩ := mem_doubleCone_iff.mp hy
    by_contra hcon
    have hcon' : lorentzInner (y + τ - x) (y + τ - x) ≤ 0 := not_lt.mp hcon
    rcases le_total (x 0) ((y + τ) 0) with ht | ht
    · have hfirst : MinkowskiPrecedes x (y + τ) := ⟨ht, hcon'⟩
      have hlast := minkowskiPrecedes_translation_invariant τ hy2
      have hall := minkowskiPrecedes_trans (minkowskiPrecedes_trans hx1 hfirst) hlast
      have he : y₂ + τ - x₁ = y₂ - x₁ + τ := by abel
      have := hall.2
      rw [he] at this
      linarith
    · have hmid : MinkowskiPrecedes (y + τ) x :=
        ⟨ht, by rw [lorentzInner_sub_self_comm]; exact hcon'⟩
      have hfirst := minkowskiPrecedes_translation_invariant τ hy1
      have hall := minkowskiPrecedes_trans (minkowskiPrecedes_trans hfirst hmid) hx2
      have := hall.2
      rw [lorentzInner_sub_self_comm] at this
      have he : x₂ + τ - y₁ = x₂ - y₁ + τ := by abel
      rw [he] at this
      linarith

/-- The collar version of the tip criterion. -/
theorem hasDirectionCollar_iff {x₁ y₁ x₂ y₂ : MinkowskiSpace}
    (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂) (u : MinkowskiSpace) (r : ℝ) :
    HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u r ↔
      ∀ t : ℝ, |t| < r →
        0 < lorentzInner (y₂ - x₁ + t • u) (y₂ - x₁ + t • u) ∧
        0 < lorentzInner (x₂ - y₁ + t • u) (x₂ - y₁ + t • u) := by
  unfold HasDirectionCollar directionTranslate
  exact forall₂_congr fun t _ => translate_subset_causalComplement_iff h₁ h₂ (t • u)

/-- `DoubleCone x x` is the single point `{x}`: a causal vector with zero time part vanishes. -/
theorem doubleCone_self (x : MinkowskiSpace) : DoubleCone x x = {x} := by
  ext z
  constructor
  · intro hz
    obtain ⟨h1, h2⟩ := mem_doubleCone_iff.mp hz
    have ht : z 0 = x 0 := le_antisymm h2.1 h1.1
    have hc := h1.2
    rw [lorentzInner_apply] at hc
    simp only [Pi.sub_apply] at hc
    have ht' : z 0 - x 0 = 0 := by linarith
    rw [ht'] at hc
    have h₁ : z 1 - x 1 = 0 := by nlinarith [sq_nonneg (z 1 - x 1), sq_nonneg (z 2 - x 2), sq_nonneg (z 3 - x 3)]
    have h₂ : z 2 - x 2 = 0 := by nlinarith [sq_nonneg (z 1 - x 1), sq_nonneg (z 2 - x 2), sq_nonneg (z 3 - x 3)]
    have h₃ : z 3 - x 3 = 0 := by nlinarith [sq_nonneg (z 1 - x 1), sq_nonneg (z 2 - x 2), sq_nonneg (z 3 - x 3)]
    rw [mem_singleton_iff]
    funext i
    fin_cases i
    · exact ht
    · simpa using sub_eq_zero.mp h₁
    · simpa using sub_eq_zero.mp h₂
    · simpa using sub_eq_zero.mp h₃
  · rintro rfl
    exact mem_doubleCone_iff.mpr ⟨minkowskiPrecedes_refl _, minkowskiPrecedes_refl _⟩

/-- **Translation commutation sees only the hull.** The set of translations carrying `D₂` spacelike
to `D₁` is the same as the set carrying the hull double cone with tips `x₂ - y₁`, `y₂ - x₁` spacelike
to the single point `0`. So a pair with non-parallel axes has the same translation data as a pair
one of whose members is a point. -/
theorem translation_data_eq_hull {x₁ y₁ x₂ y₂ : MinkowskiSpace}
    (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂) (τ : MinkowskiSpace) :
    ((fun y => y + τ) '' DoubleCone x₂ y₂ ⊆ causalComplement (DoubleCone x₁ y₁)) ↔
    ((fun y => y + τ) '' DoubleCone (x₂ - y₁) (y₂ - x₁) ⊆ causalComplement {(0 : MinkowskiSpace)}) := by
  have hhull : MinkowskiPrecedes (x₂ - y₁) (y₂ - x₁) := by
    have a1 := minkowskiPrecedes_translation_invariant (-y₁) h₂
    have a2 := minkowskiPrecedes_translation_invariant (y₂) h₁
    have e1 : x₂ + -y₁ = x₂ - y₁ := by abel
    have e2 : y₂ + -y₁ = y₂ - y₁ := by abel
    rw [e1, e2] at a1
    have a3 : MinkowskiPrecedes (y₂ - y₁) (y₂ - x₁) := by
      constructor
      · have := h₁.1; simp only [Pi.sub_apply]; linarith
      · have he : y₂ - x₁ - (y₂ - y₁) = y₁ - x₁ := by abel
        rw [he]; exact h₁.2
    exact minkowskiPrecedes_trans a1 a3
  have hpt : (({0} : Set MinkowskiSpace)) = DoubleCone 0 0 := (doubleCone_self 0).symm
  rw [translate_subset_causalComplement_iff h₁ h₂, hpt,
    translate_subset_causalComplement_iff (minkowskiPrecedes_refl 0) hhull]
  simp only [sub_zero]

/-! ## Timelike-orthogonal vectors are spacelike, and the reversed Cauchy inequality -/

theorem sq_nonneg_of_orth {v E : MinkowskiSpace} (hE : lorentzInner E E = -1)
    (h : lorentzInner v E = 0) : 0 ≤ lorentzInner v v := by
  rw [lorentzInner_apply] at hE h ⊢
  have hE0 : 1 ≤ (E 0) ^ 2 := by
    nlinarith [sq_nonneg (E 1), sq_nonneg (E 2), sq_nonneg (E 3)]
  have hdot : v 0 * E 0 = v 1 * E 1 + v 2 * E 2 + v 3 * E 3 := by linarith
  have hcs : (v 0 * E 0) ^ 2 ≤
      ((v 1) ^ 2 + (v 2) ^ 2 + (v 3) ^ 2) * ((E 1) ^ 2 + (E 2) ^ 2 + (E 3) ^ 2) := by
    rw [hdot]
    nlinarith [sq_nonneg (v 1 * E 2 - v 2 * E 1), sq_nonneg (v 1 * E 3 - v 3 * E 1),
      sq_nonneg (v 2 * E 3 - v 3 * E 2)]
  have hE1 : (E 1) ^ 2 + (E 2) ^ 2 + (E 3) ^ 2 = (E 0) ^ 2 - 1 := by nlinarith
  rw [hE1] at hcs
  have hv : 0 ≤ (v 1) ^ 2 + (v 2) ^ 2 + (v 3) ^ 2 := by positivity
  have hstep : (v 0) ^ 2 * (E 0) ^ 2 ≤ ((v 1) ^ 2 + (v 2) ^ 2 + (v 3) ^ 2) * (E 0) ^ 2 := by
    nlinarith
  have hfin : (v 0) ^ 2 ≤ (v 1) ^ 2 + (v 2) ^ 2 + (v 3) ^ 2 :=
    le_of_mul_le_mul_right hstep (by linarith)
  nlinarith

/-- `(u·N)² - (u·E)² ≤ u²` for an orthonormal pair. -/
theorem reverse_cauchy {E N : MinkowskiSpace} (hE : lorentzInner E E = -1)
    (hN : lorentzInner N N = 1) (hEN : lorentzInner E N = 0) (u : MinkowskiSpace) :
    (lorentzInner u N) ^ 2 - (lorentzInner u E) ^ 2 ≤ lorentzInner u u := by
  set v : MinkowskiSpace := u + (lorentzInner u E) • E + (-(lorentzInner u N)) • N with hv
  have hNE : lorentzInner N E = 0 := by rw [inner_comm']; exact hEN
  have horth : lorentzInner v E = 0 := by
    rw [hv, inner_add_left, inner_add_left, inner_smul_left, inner_smul_left, hE, hNE]
    ring
  have hpos := sq_nonneg_of_orth hE horth
  have hvE : lorentzInner v E = 0 := horth
  have hvN : lorentzInner v N = 0 := by
    rw [hv, inner_add_left, inner_add_left, inner_smul_left, inner_smul_left, hEN, hN]
    ring
  have hexp : lorentzInner v v =
      lorentzInner u u + (lorentzInner u E) ^ 2 - (lorentzInner u N) ^ 2 := by
    have h1 : lorentzInner v v = lorentzInner u v + (lorentzInner u E) * lorentzInner E v +
        (-(lorentzInner u N)) * lorentzInner N v := by
      conv_lhs => rw [hv]
      rw [inner_add_left, inner_add_left, inner_smul_left, inner_smul_left]
    have hEv : lorentzInner E v = 0 := by rw [inner_comm']; exact hvE
    have hNv : lorentzInner N v = 0 := by rw [inner_comm']; exact hvN
    rw [h1, hEv, hNv, inner_comm' u v, hv, inner_add_left, inner_add_left, inner_smul_left,
      inner_smul_left, inner_comm' E u, inner_comm' N u]
    ring
  linarith

/-! ## Two spacelike vectors in a Lorentz plane -/

/-- The data of two tip differences in the plane of an orthonormal pair `E, N`:
`Q₊ = (C₀ + ρ) E + X N`, `Q₋ = (C₀ - ρ) E + X N`, with `a = X + C₀ - ρ`, `b = X - C₀ - ρ` positive. -/
structure PlaneData (Qp Qm E N : MinkowskiSpace) (ρ C₀ X : ℝ) : Prop where
  hE : lorentzInner E E = -1
  hN : lorentzInner N N = 1
  hEN : lorentzInner E N = 0
  hρ : 0 < ρ
  ha : 0 < X + C₀ - ρ
  hb : 0 < X - C₀ - ρ
  hQp : Qp = (C₀ + ρ) • E + X • N
  hQm : Qm = (C₀ - ρ) • E + X • N

theorem sq_comb {E N : MinkowskiSpace} (hE : lorentzInner E E = -1)
    (hN : lorentzInner N N = 1) (hEN : lorentzInner E N = 0) (α β : ℝ) :
    lorentzInner (α • E + β • N) (α • E + β • N) = β ^ 2 - α ^ 2 := by
  have hNE : lorentzInner N E = 0 := by rw [inner_comm']; exact hEN
  rw [inner_add_left, inner_smul_left, inner_smul_left, inner_comm' E, inner_comm' N,
    inner_add_left, inner_add_left, inner_smul_left, inner_smul_left, inner_smul_left,
    inner_smul_left, hE, hN, hEN, hNE]
  ring

theorem cross_comb {E N : MinkowskiSpace} (hE : lorentzInner E E = -1)
    (hN : lorentzInner N N = 1) (hEN : lorentzInner E N = 0) (α β γ δ : ℝ) :
    lorentzInner (α • E + β • N) (γ • E + δ • N) = β * δ - α * γ := by
  have hNE : lorentzInner N E = 0 := by rw [inner_comm']; exact hEN
  rw [inner_add_left, inner_smul_left, inner_smul_left, inner_comm' E, inner_comm' N,
    inner_add_left, inner_add_left, inner_smul_left, inner_smul_left, inner_smul_left,
    inner_smul_left, hE, hN, hEN, hNE]
  ring

theorem square_plane {E N u : MinkowskiSpace} (hE : lorentzInner E E = -1)
    (hN : lorentzInner N N = 1) (hEN : lorentzInner E N = 0) (τ X t : ℝ)
    (hu : lorentzInner u u = -1) :
    lorentzInner (τ • E + X • N + t • u) (τ • E + X • N + t • u) =
      X ^ 2 - τ ^ 2 + 2 * t * (X * lorentzInner u N + τ * lorentzInner u E) - t ^ 2 := by
  have hNE : lorentzInner N E = 0 := by rw [inner_comm']; exact hEN
  rw [square_add_direction]
  have h1 : lorentzInner (τ • E + X • N) (τ • E + X • N) = X ^ 2 - τ ^ 2 := sq_comb hE hN hEN τ X
  have h2 : lorentzInner (τ • E + X • N) u = τ * lorentzInner u E + X * lorentzInner u N := by
    rw [inner_add_left, inner_smul_left, inner_smul_left, inner_comm' E, inner_comm' N]
  rw [h1, h2, hu]
  ring

/-- The explicit best direction `u = ((a+b)/(2s)) E + ((a-b)/(2s)) N`. -/
def bestDirection (E N : MinkowskiSpace) (a b s : ℝ) : MinkowskiSpace :=
  ((a + b) / (2 * s)) • E + ((a - b) / (2 * s)) • N

section Plane
variable {Qp Qm E N : MinkowskiSpace} {ρ C₀ X : ℝ}

theorem bestDirection_unit (h : PlaneData Qp Qm E N ρ C₀ X) {a b s : ℝ} (hs : 0 < s)
    (hss : s ^ 2 = a * b) : lorentzInner (bestDirection E N a b s) (bestDirection E N a b s) = -1 := by
  rw [bestDirection, sq_comb h.hE h.hN h.hEN]
  field_simp
  nlinarith

/-- `(Q₊ + t u)²` and `(Q₋ + t u)²` factor along the best direction. -/
theorem exists_direction (h : PlaneData Qp Qm E N ρ C₀ X) :
    ∃ u : MinkowskiSpace, lorentzInner u u = -1 ∧
      ∀ t : ℝ, |t| < Real.sqrt ((X + C₀ - ρ) * (X - C₀ - ρ)) →
        0 < lorentzInner (Qp + t • u) (Qp + t • u) ∧
        0 < lorentzInner (Qm + t • u) (Qm + t • u) := by
  set a := X + C₀ - ρ with ha
  set b := X - C₀ - ρ with hb
  have ha0 : 0 < a := h.ha
  have hb0 : 0 < b := h.hb
  set s := Real.sqrt (a * b) with hs
  have hs0 : 0 < s := Real.sqrt_pos.mpr (mul_pos ha0 hb0)
  have hss : s ^ 2 = a * b := Real.sq_sqrt (mul_pos ha0 hb0).le
  have hρ := h.hρ
  refine ⟨bestDirection E N a b s, bestDirection_unit h hs0 hss, fun t ht => ?_⟩
  have hu := bestDirection_unit h hs0 hss
  have hNE : lorentzInner N E = 0 := by rw [inner_comm']; exact h.hEN
  have hne : (2 * s) ≠ 0 := by positivity
  have huN : lorentzInner (bestDirection E N a b s) N = (a - b) / (2 * s) := by
    rw [bestDirection, inner_add_left, inner_smul_left, inner_smul_left, h.hEN, h.hN]; ring
  have huE : lorentzInner (bestDirection E N a b s) E = -((a + b) / (2 * s)) := by
    rw [bestDirection, inner_add_left, inner_smul_left, inner_smul_left, h.hE, hNE]; ring
  obtain ⟨ht1, ht2⟩ := abs_lt.mp ht
  have hp : 0 < 1 - t / s := by rw [sub_pos, div_lt_one hs0]; exact ht2
  have hq : 0 < 1 + t / s := by
    have : -1 < t / s := by rw [lt_div_iff₀ hs0]; linarith
    linarith
  rw [h.hQp, h.hQm, square_plane h.hE h.hN h.hEN _ _ _ hu, square_plane h.hE h.hN h.hEN _ _ _ hu,
    huN, huE]
  have hX : X = (a + b) / 2 + ρ := by rw [ha, hb]; ring
  have hC : C₀ = (a - b) / 2 := by rw [ha, hb]; ring
  constructor
  · have hf : X ^ 2 - (C₀ + ρ) ^ 2 +
        2 * t * (X * ((a - b) / (2 * s)) + (C₀ + ρ) * -((a + b) / (2 * s))) - t ^ 2 =
        (b * (1 - t / s)) * (a * (1 + t / s) + 2 * ρ) := by
      rw [hX, hC]
      field_simp
      nlinarith [hss]
    rw [hf]
    positivity
  · have hf : X ^ 2 - (C₀ - ρ) ^ 2 +
        2 * t * (X * ((a - b) / (2 * s)) + (C₀ - ρ) * -((a + b) / (2 * s))) - t ^ 2 =
        (b * (1 - t / s) + 2 * ρ) * (a * (1 + t / s)) := by
      rw [hX, hC]
      field_simp
      nlinarith [hss]
    rw [hf]
    positivity

/-- Real-number core of the upper bound on the collar. -/
theorem bad_real {a b ρ s F G : ℝ} (ha : 0 < a) (hb : 0 < b) (hρ : 0 < ρ) (hs : 0 < s)
    (hss : s ^ 2 = a * b) (hF : 0 < F) (hG : 0 < G) (hFG : 1 ≤ F * G) :
    (a + 2 * ρ) * b + s * (F * b - G * (a + 2 * ρ)) - s ^ 2 ≤ 0 ∨
    a * (b + 2 * ρ) - s * (F * (b + 2 * ρ) - G * a) - s ^ 2 ≤ 0 := by
  rcases le_total (F * b) (G * a) with hcase | hcase
  · left
    have h1 : b ≤ G ^ 2 * a := by nlinarith [mul_le_mul_of_nonneg_left hcase hG.le, mul_nonneg hb.le (sub_nonneg.mpr hFG)]
    have h2 : b ^ 2 ≤ (G * s) ^ 2 := by
      rw [mul_pow, hss]
      nlinarith [mul_le_mul_of_nonneg_left h1 hb.le]
    have h3 : b ≤ G * s := abs_le_of_sq_le_sq' h2 (by positivity) |>.2
    have hp : 0 ≤ ρ * (G * s - b) := mul_nonneg hρ.le (sub_nonneg.mpr h3)
    nlinarith [mul_nonneg hs.le (sub_nonneg.mpr hcase)]
  · right
    have h1 : a ≤ F ^ 2 * b := by nlinarith [mul_le_mul_of_nonneg_left hcase hF.le, mul_nonneg ha.le (sub_nonneg.mpr hFG)]
    have h2 : a ^ 2 ≤ (F * s) ^ 2 := by
      rw [mul_pow, hss]
      nlinarith [mul_le_mul_of_nonneg_left h1 ha.le]
    have h3 : a ≤ F * s := abs_le_of_sq_le_sq' h2 (by positivity) |>.2
    have hp : 0 ≤ ρ * (F * s - a) := mul_nonneg hρ.le (sub_nonneg.mpr h3)
    nlinarith [mul_nonneg hs.le (sub_nonneg.mpr hcase)]

theorem exists_bad_time_pos (h : PlaneData Qp Qm E N ρ C₀ X) {u : MinkowskiSpace}
    (hu : lorentzInner u u = -1) (hα : 0 < -lorentzInner u E) :
    ∃ t : ℝ, |t| ≤ Real.sqrt ((X + C₀ - ρ) * (X - C₀ - ρ)) ∧
      (lorentzInner (Qp + t • u) (Qp + t • u) ≤ 0 ∨
       lorentzInner (Qm + t • u) (Qm + t • u) ≤ 0) := by
  set a := X + C₀ - ρ with ha
  set b := X - C₀ - ρ with hb
  have ha0 : 0 < a := h.ha
  have hb0 : 0 < b := h.hb
  have hρ := h.hρ
  set s := Real.sqrt (a * b) with hs
  have hs0 : 0 < s := Real.sqrt_pos.mpr (mul_pos ha0 hb0)
  have hss : s ^ 2 = a * b := Real.sq_sqrt (mul_pos ha0 hb0).le
  set α := -lorentzInner u E with hαd
  set β := lorentzInner u N with hβd
  have hrev := reverse_cauchy h.hE h.hN h.hEN u
  rw [hu] at hrev
  have huE : lorentzInner u E = -α := by rw [hαd]; ring
  rw [huE, ← hβd] at hrev
  have hrev' : 1 ≤ (α + β) * (α - β) := by nlinarith
  have hsum : 0 < (α + β) + (α - β) := by linarith
  have hF : 0 < α + β := by
    by_contra hneg
    have hF' : α + β ≤ 0 := not_lt.mp hneg
    have hG' : 0 < α - β := by linarith
    nlinarith
  have hG : 0 < α - β := by
    by_contra hneg
    have hG' : α - β ≤ 0 := not_lt.mp hneg
    nlinarith
  have hX : X = (a + b) / 2 + ρ := by rw [ha, hb]; ring
  have hC : C₀ = (a - b) / 2 := by rw [ha, hb]; ring
  rcases bad_real ha0 hb0 hρ hs0 hss hF hG hrev' with hbad | hbad
  · refine ⟨s, by rw [abs_of_pos hs0], Or.inl ?_⟩
    rw [h.hQp, square_plane h.hE h.hN h.hEN _ _ _ hu, ← hβd, huE]
    have : X ^ 2 - (C₀ + ρ) ^ 2 + 2 * s * (X * β + (C₀ + ρ) * -α) - s ^ 2 =
        (a + 2 * ρ) * b + s * ((α + β) * b - (α - β) * (a + 2 * ρ)) - s ^ 2 := by
      rw [hX, hC]; ring
    rw [this]; exact hbad
  · refine ⟨-s, by rw [abs_neg, abs_of_pos hs0], Or.inr ?_⟩
    rw [h.hQm, square_plane h.hE h.hN h.hEN _ _ _ hu, ← hβd, huE]
    have : X ^ 2 - (C₀ - ρ) ^ 2 + 2 * -s * (X * β + (C₀ - ρ) * -α) - (-s) ^ 2 =
        a * (b + 2 * ρ) - s * ((α + β) * (b + 2 * ρ) - (α - β) * a) - s ^ 2 := by
      rw [hX, hC]; ring
    rw [this]; exact hbad

/-- For every unit timelike direction one of the two tip differences goes causal by time
`√(ab)`. -/
theorem exists_bad_time (h : PlaneData Qp Qm E N ρ C₀ X) {u : MinkowskiSpace}
    (hu : lorentzInner u u = -1) :
    ∃ t : ℝ, |t| ≤ Real.sqrt ((X + C₀ - ρ) * (X - C₀ - ρ)) ∧
      (lorentzInner (Qp + t • u) (Qp + t • u) ≤ 0 ∨
       lorentzInner (Qm + t • u) (Qm + t • u) ≤ 0) := by
  have hrev := reverse_cauchy h.hE h.hN h.hEN u
  rw [hu] at hrev
  have hne : lorentzInner u E ≠ 0 := by
    intro h0
    rw [h0] at hrev
    nlinarith [sq_nonneg (lorentzInner u N)]
  rcases lt_or_gt_of_ne hne with hneg | hpos
  · exact exists_bad_time_pos h hu (by linarith)
  · have hu' : lorentzInner (-u) (-u) = -1 := by
      rw [← hu]; simp only [lorentzInner_apply, Pi.neg_apply]; ring
    have hα : 0 < -lorentzInner (-u) E := by rw [inner_neg_left]; linarith
    obtain ⟨t, ht, hbad⟩ := exists_bad_time_pos h hu' hα
    refine ⟨-t, by rwa [abs_neg], ?_⟩
    have he (Q : MinkowskiSpace) : Q + (-t) • u = Q + t • (-u) := by
      simp only [smul_neg, neg_smul]
    rw [he, he]
    exact hbad

/-- Real-number form of the lower bound. -/
theorem lower_real {a b ρ s D : ℝ} (ha : 0 < a) (hb : 0 < b) (hρ : 0 < ρ) (hs : 0 < s)
    (hss : s ^ 2 = a * b) (h1 : D ≤ (a + 2 * ρ) * b) (h2 : D ≤ a * (b + 2 * ρ)) :
    D ≤ s ^ 2 + 2 * ρ * s := by
  by_contra hcon
  have hcon' : s ^ 2 + 2 * ρ * s < D := not_le.mp hcon
  set E := D - s ^ 2 with hE
  have hEpos : 2 * ρ * s < E := by rw [hE]; linarith
  have h3 : E ≤ 2 * ρ * b := by rw [hE, hss]; nlinarith
  have h4 : E ≤ 2 * ρ * a := by rw [hE, hss]; nlinarith
  have hE0 : 0 < E := lt_trans (by positivity) hEpos
  have h5 : E ^ 2 ≤ (2 * ρ) ^ 2 * (a * b) := by
    have := mul_le_mul h3 h4 hE0.le (by positivity)
    nlinarith
  rw [← hss] at h5
  have h6 : (2 * ρ * s) ^ 2 < E ^ 2 := pow_lt_pow_left₀ hEpos (by positivity) (by norm_num)
  nlinarith

end Plane

/-! ## From tips to the plane -/

section Hull
variable (x₁ y₁ x₂ y₂ : MinkowskiSpace)

/-- Half of the sum of the two double-cone axes: the axis of the hull of `D₂ - D₁`. -/
def hullAxis : MinkowskiSpace := (1 / 2 : ℝ) • ((y₁ - x₁) + (y₂ - x₂))

/-- Half the proper time of the hull's axis. For radii `R₁, R₂` and relative rapidity `θ`,
`ρ² = R₁² + R₂² + 2 R₁ R₂ cosh θ`. -/
def hullHeight : ℝ := Real.sqrt (-lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂))

/-- Difference of the two centres. -/
def centreDiff : MinkowskiSpace := (1 / 2 : ℝ) • ((x₂ + y₂) - (x₁ + y₁))

/-- Time component of the centre difference in the hull's rest frame. -/
def centreTime : ℝ :=
  -lorentzInner (centreDiff x₁ y₁ x₂ y₂) ((1 / hullHeight x₁ y₁ x₂ y₂) • hullAxis x₁ y₁ x₂ y₂)

/-- Length of the spatial part of the centre difference in the hull's rest frame. -/
def centreSpace : ℝ :=
  Real.sqrt (lorentzInner (centreDiff x₁ y₁ x₂ y₂) (centreDiff x₁ y₁ x₂ y₂) +
    (centreTime x₁ y₁ x₂ y₂) ^ 2)

/-- The exact largest collar radius, `√((X - ρ)² - C₀²)`. -/
def collarMax : ℝ :=
  Real.sqrt ((centreSpace x₁ y₁ x₂ y₂ + centreTime x₁ y₁ x₂ y₂ - hullHeight x₁ y₁ x₂ y₂) *
    (centreSpace x₁ y₁ x₂ y₂ - centreTime x₁ y₁ x₂ y₂ - hullHeight x₁ y₁ x₂ y₂))

variable {x₁ y₁ x₂ y₂}

theorem hull_planeData (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0)
    (hp : 0 < lorentzInner (y₂ - x₁) (y₂ - x₁)) (hm : 0 < lorentzInner (x₂ - y₁) (x₂ - y₁)) :
    PlaneData (y₂ - x₁) (x₂ - y₁) ((1 / hullHeight x₁ y₁ x₂ y₂) • hullAxis x₁ y₁ x₂ y₂)
      ((1 / centreSpace x₁ y₁ x₂ y₂) • (centreDiff x₁ y₁ x₂ y₂ -
        centreTime x₁ y₁ x₂ y₂ • ((1 / hullHeight x₁ y₁ x₂ y₂) • hullAxis x₁ y₁ x₂ y₂)))
      (hullHeight x₁ y₁ x₂ y₂) (centreTime x₁ y₁ x₂ y₂) (centreSpace x₁ y₁ x₂ y₂) := by
  set W := hullAxis x₁ y₁ x₂ y₂ with hWd
  set ρ := hullHeight x₁ y₁ x₂ y₂ with hρd
  set C := centreDiff x₁ y₁ x₂ y₂ with hCd
  have hρ0 : 0 < ρ := Real.sqrt_pos.mpr (by linarith)
  have hρ2 : ρ ^ 2 = -lorentzInner W W := Real.sq_sqrt (by linarith)
  set E : MinkowskiSpace := (1 / ρ) • W with hEd
  have hE : lorentzInner E E = -1 := by
    rw [hEd, inner_smul_left, inner_comm' W, inner_smul_left, inner_comm' W W]
    have hWW : lorentzInner W W = -ρ ^ 2 := by linarith
    rw [hWW]; field_simp
  have hWE : W = ρ • E := by
    rw [hEd, smul_smul, mul_one_div_cancel hρ0.ne', one_smul]
  set C₀ := centreTime x₁ y₁ x₂ y₂ with hC₀d
  have hC₀ : C₀ = -lorentzInner C E := rfl
  set X := centreSpace x₁ y₁ x₂ y₂ with hXd
  have hQp : y₂ - x₁ = C + W := by
    rw [hCd, hWd, centreDiff, hullAxis]
    funext i
    simp only [Pi.add_apply, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
    ring
  have hQm : x₂ - y₁ = C - W := by
    rw [hCd, hWd, centreDiff, hullAxis]
    funext i
    simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    ring
  have hCW : lorentzInner C W = -ρ * C₀ := by
    rw [hWE, inner_comm', inner_smul_left, inner_comm', hC₀]; ring
  have hsqp : lorentzInner (y₂ - x₁) (y₂ - x₁) = lorentzInner C C - 2 * ρ * C₀ - ρ ^ 2 := by
    rw [hQp, sq_add, hCW, hρ2]; ring
  have hsqm : lorentzInner (x₂ - y₁) (x₂ - y₁) = lorentzInner C C + 2 * ρ * C₀ - ρ ^ 2 := by
    have : C - W = C + (-W) := by abel
    rw [hQm, this, sq_add]
    have hn : lorentzInner C (-W) = ρ * C₀ := by
      rw [inner_comm', inner_neg_left, inner_comm', hCW]; ring
    have hnn : lorentzInner (-W) (-W) = lorentzInner W W := by
      simp only [lorentzInner_apply, Pi.neg_apply]; ring
    rw [hn, hnn, show lorentzInner W W = -ρ ^ 2 by linarith]; ring
  have hCC : ρ ^ 2 < lorentzInner C C := by nlinarith
  have hX2pos : 0 < lorentzInner C C + C₀ ^ 2 := by nlinarith [sq_nonneg C₀, sq_pos_of_pos hρ0]
  have hX0 : 0 < X := Real.sqrt_pos.mpr hX2pos
  have hX2 : X ^ 2 = lorentzInner C C + C₀ ^ 2 := Real.sq_sqrt hX2pos.le
  have hpos1 : (C₀ + ρ) ^ 2 < X ^ 2 := by nlinarith
  have hpos2 : (C₀ - ρ) ^ 2 < X ^ 2 := by nlinarith
  have ha : 0 < X + C₀ - ρ := by
    by_contra hcon
    have h' : X ≤ ρ - C₀ := by linarith [not_lt.mp hcon]
    have : X ^ 2 ≤ (ρ - C₀) ^ 2 := pow_le_pow_left₀ hX0.le h' 2
    nlinarith
  have hb : 0 < X - C₀ - ρ := by
    by_contra hcon
    have h' : X ≤ C₀ + ρ := by linarith [not_lt.mp hcon]
    have : X ^ 2 ≤ (C₀ + ρ) ^ 2 := pow_le_pow_left₀ hX0.le h' 2
    nlinarith
  set V : MinkowskiSpace := C - C₀ • E with hVd
  have hC_decomp : C = C₀ • E + V := by rw [hVd]; abel
  have hVE : lorentzInner V E = 0 := by
    have : V = C + (-C₀) • E := by rw [hVd]; simp [sub_eq_add_neg]
    rw [this, inner_add_left, inner_smul_left, hE, hC₀]; ring
  have hVV : lorentzInner V V = X ^ 2 := by
    have h1 : lorentzInner C C = lorentzInner V V - C₀ ^ 2 := by
      rw [hC_decomp, sq_add, inner_smul_left, inner_comm' E, inner_smul_left, hE,
        inner_smul_left, inner_comm' E V, hVE]
      ring
    rw [hX2]; linarith
  refine ⟨hE, ?_, ?_, hρ0, ha, hb, ?_, ?_⟩
  · rw [inner_smul_left, inner_comm' V, inner_smul_left, hVV]
    field_simp
  · rw [inner_comm', inner_smul_left, hVE]; ring
  · have h1 : X • ((1 / X) • V) = V := by rw [smul_smul, mul_one_div_cancel hX0.ne', one_smul]
    rw [hQp, h1, add_smul, ← hWE]
    conv_lhs => rw [hC_decomp]
    abel
  · have h1 : X • ((1 / X) • V) = V := by rw [smul_smul, mul_one_div_cancel hX0.ne', one_smul]
    rw [hQm, h1, sub_smul, ← hWE]
    conv_lhs => rw [hC_decomp]
    abel

/-- **Exact collar, existence.** -/
theorem exists_collar (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂)
    (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0)
    (hp : 0 < lorentzInner (y₂ - x₁) (y₂ - x₁)) (hm : 0 < lorentzInner (x₂ - y₁) (x₂ - y₁)) :
    ∃ u : MinkowskiSpace, lorentzInner u u = -1 ∧
      HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u (collarMax x₁ y₁ x₂ y₂) := by
  obtain ⟨u, hu, hc⟩ := exists_direction (hull_planeData hW hp hm)
  exact ⟨u, hu, (hasDirectionCollar_iff h₁ h₂ u _).mpr hc⟩

/-- **Exact collar, sharpness.** No unit timelike direction has a collar above `collarMax`. -/
theorem no_collar_above (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂)
    (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0)
    (hp : 0 < lorentzInner (y₂ - x₁) (y₂ - x₁)) (hm : 0 < lorentzInner (x₂ - y₁) (x₂ - y₁))
    {u : MinkowskiSpace} (hu : lorentzInner u u = -1) {r : ℝ} (hr : collarMax x₁ y₁ x₂ y₂ < r) :
    ¬ HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u r := by
  intro hc
  obtain ⟨t, ht, hbad⟩ := exists_bad_time (hull_planeData hW hp hm) hu
  have hlt : |t| < r := lt_of_le_of_lt ht hr
  have := (hasDirectionCollar_iff h₁ h₂ u r).mp hc t hlt
  rcases hbad with hb | hb
  · linarith [this.1]
  · linarith [this.2]

theorem HasDirectionCollar_mono {O V : Set MinkowskiSpace} {u : MinkowskiSpace} {r r' : ℝ}
    (hr : r' ≤ r) (h : HasDirectionCollar O V u r) : HasDirectionCollar O V u r' :=
  fun t ht => h t (lt_of_lt_of_le ht hr)

/-- A collar is never longer than the invariant distance. -/
theorem sq_ge_of_collar {q u : MinkowskiSpace} (hu : lorentzInner u u = -1) {r : ℝ} (hr : 0 < r)
    (h : ∀ t : ℝ, |t| < r → 0 < lorentzInner (q + t • u) (q + t • u)) :
    r ^ 2 ≤ lorentzInner q q := by
  by_contra hlt
  push Not at hlt
  have hsq (t : ℝ) (ht : |t| < r) :
      0 < lorentzInner q q + 2 * t * lorentzInner q u - t ^ 2 := by
    have := h t ht
    rw [square_add_direction, hu] at this
    linarith
  set Q := lorentzInner q q
  set P := lorentzInner q u
  have hQ0 : 0 < Q := by simpa using hsq 0 (by simpa using hr)
  set s := Real.sqrt ((Q + r ^ 2) / 2) with hs
  have hs2 : s ^ 2 = (Q + r ^ 2) / 2 := Real.sq_sqrt (by positivity)
  have hs0 : 0 ≤ s := Real.sqrt_nonneg _
  have hsr : s < r := by
    apply lt_of_pow_lt_pow_left₀ 2 hr.le
    rw [hs2]; linarith
  have habs : |s| < r := by rwa [abs_of_nonneg hs0]
  have habs' : |-s| < r := by rwa [abs_neg]
  by_cases hP : 0 ≤ P
  · have := hsq (-s) habs'
    nlinarith
  · push Not at hP
    have := hsq s habs
    nlinarith

theorem pairs_of_collar {O V : Set MinkowskiSpace} {u : MinkowskiSpace}
    (hu : lorentzInner u u = -1) {r : ℝ} (hr : 0 < r) (hc : HasDirectionCollar O V u r) :
    ∀ x ∈ O, ∀ y ∈ V, lorentzInner (x - y) (x - y) ≥ r ^ 2 := by
  intro x hx y hy
  have := sq_ge_of_collar (q := y - x) hu hr (fun t ht => by
    have h1 := hc t ht (mem_image_of_mem _ hy) x hx
    have he : y + t • u - x = y - x + t • u := by abel
    rwa [he] at h1)
  rw [lorentzInner_sub_self_comm] at this
  exact this

/-- **Lower bound.** Any all-pairs distance `d` forces a collar of radius at least
`√(ρ² + d²) - ρ`. -/
theorem collar_lower_bound (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂)
    (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0) {d : ℝ} (hd : 0 < d)
    (hpairs : ∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂,
      lorentzInner (x - y) (x - y) ≥ d ^ 2) :
    Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) - hullHeight x₁ y₁ x₂ y₂ ≤
      collarMax x₁ y₁ x₂ y₂ := by
  have hp' := hpairs x₁ (left_mem h₁) y₂ (right_mem h₂)
  have hm' := hpairs y₁ (right_mem h₁) x₂ (left_mem h₂)
  rw [lorentzInner_sub_self_comm] at hp' hm'
  have hd2 : 0 < d ^ 2 := by positivity
  have hp : 0 < lorentzInner (y₂ - x₁) (y₂ - x₁) := by linarith
  have hm : 0 < lorentzInner (x₂ - y₁) (x₂ - y₁) := by linarith
  have hP := hull_planeData hW hp hm
  set ρ := hullHeight x₁ y₁ x₂ y₂ with hρd
  set C₀ := centreTime x₁ y₁ x₂ y₂ with hC₀d
  set X := centreSpace x₁ y₁ x₂ y₂ with hXd
  have ha := hP.ha
  have hb := hP.hb
  have hρ := hP.hρ
  have hs0 : 0 < collarMax x₁ y₁ x₂ y₂ := Real.sqrt_pos.mpr (mul_pos ha hb)
  have hss : (collarMax x₁ y₁ x₂ y₂) ^ 2 = (X + C₀ - ρ) * (X - C₀ - ρ) :=
    Real.sq_sqrt (mul_pos ha hb).le
  have hQp := hP.hQp
  have hQm := hP.hQm
  have hsp : lorentzInner (y₂ - x₁) (y₂ - x₁) = X ^ 2 - (C₀ + ρ) ^ 2 := by
    rw [hQp]; exact sq_comb hP.hE hP.hN hP.hEN _ _
  have hsm : lorentzInner (x₂ - y₁) (x₂ - y₁) = X ^ 2 - (C₀ - ρ) ^ 2 := by
    rw [hQm]; exact sq_comb hP.hE hP.hN hP.hEN _ _
  have hkey := lower_real ha hb hρ hs0 hss
    (D := d ^ 2) (by rw [hsp] at hp'; nlinarith) (by rw [hsm] at hm'; nlinarith)
  have : Real.sqrt (ρ ^ 2 + d ^ 2) ≤ collarMax x₁ y₁ x₂ y₂ + ρ := by
    apply Real.sqrt_le_iff.mpr
    exact ⟨by positivity, by nlinarith⟩
  linarith

/-- The usable form: a collar of radius `√(ρ² + d²) - ρ` exists. -/
theorem exists_collar_of_pairs (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂)
    (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0) {d : ℝ} (hd : 0 < d)
    (hpairs : ∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂,
      lorentzInner (x - y) (x - y) ≥ d ^ 2) :
    ∃ u : MinkowskiSpace, lorentzInner u u = -1 ∧
      HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u
        (Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) - hullHeight x₁ y₁ x₂ y₂) := by
  have hp' := hpairs x₁ (left_mem h₁) y₂ (right_mem h₂)
  have hm' := hpairs y₁ (right_mem h₁) x₂ (left_mem h₂)
  rw [lorentzInner_sub_self_comm] at hp' hm'
  have hd2 : 0 < d ^ 2 := by positivity
  obtain ⟨u, hu, hc⟩ := exists_collar h₁ h₂ hW (by linarith) (by linarith)
  exact ⟨u, hu, HasDirectionCollar_mono (collar_lower_bound h₁ h₂ hW hd hpairs) hc⟩

/-- The collar's lower bound in the form that gives a size-dependent prefactor. -/
theorem sub_le_sqrt_sub (ρ d : ℝ) (hρ : 0 ≤ ρ) (hd : 0 < d) :
    d - ρ ≤ Real.sqrt (ρ ^ 2 + d ^ 2) - ρ := by
  have : d ≤ Real.sqrt (ρ ^ 2 + d ^ 2) := Real.le_sqrt_of_sq_le (by nlinarith [sq_nonneg ρ])
  linarith

/-- The collar's lower bound in the form that gives a rate. If `ρ ≤ K d`, the collar is at least
`(√(K² + 1) - K) d`. -/
theorem ratio_le_sqrt_sub {ρ d K : ℝ} (hρ : 0 ≤ ρ) (hd : 0 < d) (hK : ρ ≤ K * d) :
    (Real.sqrt (K ^ 2 + 1) - K) * d ≤ Real.sqrt (ρ ^ 2 + d ^ 2) - ρ := by
  -- `t ↦ √(t² + d²) - t` is decreasing; write the bound with the difference of squares.
  have hK0 : 0 ≤ K := by
    by_contra hneg
    have : K * d < 0 := mul_neg_of_neg_of_pos (not_le.mp hneg) hd
    linarith
  set A := Real.sqrt (ρ ^ 2 + d ^ 2) with hA
  set B := Real.sqrt (K ^ 2 + 1) with hB
  have hA2 : A ^ 2 = ρ ^ 2 + d ^ 2 := Real.sq_sqrt (by positivity)
  have hB2 : B ^ 2 = K ^ 2 + 1 := Real.sq_sqrt (by positivity)
  have hA0 : 0 < A := Real.sqrt_pos.mpr (by positivity)
  have hB0 : 0 < B := Real.sqrt_pos.mpr (by positivity)
  have hAρ : ρ < A := by
    apply lt_of_pow_lt_pow_left₀ 2 hA0.le
    nlinarith [sq_pos_of_pos hd]
  have hBK : K < B := by
    apply lt_of_pow_lt_pow_left₀ 2 hB0.le
    nlinarith
  -- `A - ρ = d² / (A + ρ)`, `B - K = 1 / (B + K)`; so compare `A + ρ` with `(B + K) d`.
  have h1 : (A - ρ) * (A + ρ) = d ^ 2 := by nlinarith
  have h2 : (B - K) * (B + K) = 1 := by nlinarith
  have hsum : A + ρ ≤ (B + K) * d := by
    have hAle : A ≤ B * d := by
      apply Real.sqrt_le_iff.mpr
      refine ⟨by positivity, ?_⟩
      have : ρ ^ 2 ≤ (K * d) ^ 2 := pow_le_pow_left₀ hρ hK 2
      rw [mul_pow, hB2]
      nlinarith
    nlinarith
  have hAρ0 : 0 < A + ρ := by linarith
  have hBK0 : 0 < B + K := by linarith
  have h3 : A - ρ = d ^ 2 / (A + ρ) := by
    rw [eq_div_iff hAρ0.ne']; exact h1
  have h4 : B - K = 1 / (B + K) := by
    rw [eq_div_iff hBK0.ne']; exact h2
  rw [h3, h4]
  have : 1 / (B + K) * d = d ^ 2 / ((B + K) * d) := by
    field_simp
  rw [this]
  exact div_le_div_of_nonneg_left (by positivity) hAρ0 hsum

/-- The hull height is the invariant the formula uses: `ρ² = -W²`. -/
theorem hullHeight_sq (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0) :
    (hullHeight x₁ y₁ x₂ y₂) ^ 2 =
      -lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) :=
  Real.sq_sqrt (by linarith)

/-- Proper pairs have timelike hull axis. -/
theorem hullAxis_timelike (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂)
    (hprop : lorentzInner (y₁ - x₁) (y₁ - x₁) < 0) :
    lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0 := by
  have hc := lorentzInner_nonpos_of_futureCausal (futurePointingCausal_sub h₁)
    (futurePointingCausal_sub h₂)
  have h22 := h₂.2
  rw [hullAxis, inner_smul_left, inner_comm' (_ + _), inner_smul_left, sq_add]
  nlinarith

/-- **Parallel axes: the collar radius equals the invariant distance.** If the two axes are
positive multiples of one unit timelike `E`, a collar of radius exactly `d` exists. -/
theorem parallel_collar {E : MinkowskiSpace} (hE : lorentzInner E E = -1) (hE0 : 0 < E 0)
    {κ₁ κ₂ : ℝ} (hκ₁ : 0 ≤ κ₁) (hκ₂ : 0 ≤ κ₂) (hκ : 0 < κ₁ + κ₂)
    (hy₁ : y₁ = x₁ + κ₁ • E) (hy₂ : y₂ = x₂ + κ₂ • E) {d : ℝ} (hd : 0 < d)
    (hpairs : ∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂,
      lorentzInner (x - y) (x - y) ≥ d ^ 2) :
    d ≤ collarMax x₁ y₁ x₂ y₂ ∧
    ∃ u : MinkowskiSpace, lorentzInner u u = -1 ∧
      HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u d := by
  have hprec (a b : MinkowskiSpace) (κ : ℝ) (hκ0 : 0 ≤ κ) (hb : b = a + κ • E) :
      MinkowskiPrecedes a b := by
    subst hb
    constructor
    · simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
      nlinarith [mul_nonneg hκ0 hE0.le]
    · have : a + κ • E - a = κ • E := by abel
      rw [this, inner_smul_left, inner_comm' E, inner_smul_left, hE]
      nlinarith [sq_nonneg κ]
  have h₁ : MinkowskiPrecedes x₁ y₁ := hprec _ _ κ₁ hκ₁ hy₁
  have h₂ : MinkowskiPrecedes x₂ y₂ := hprec _ _ κ₂ hκ₂ hy₂
  have hWeq : hullAxis x₁ y₁ x₂ y₂ = ((κ₁ + κ₂) / 2) • E := by
    rw [hullAxis, hy₁, hy₂]
    funext i
    simp only [Pi.add_apply, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
    ring
  have hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0 := by
    rw [hWeq, inner_smul_left, inner_comm' E, inner_smul_left, hE]
    nlinarith [sq_pos_of_pos hκ]
  have hp' := hpairs x₁ (left_mem h₁) y₂ (right_mem h₂)
  have hm' := hpairs y₁ (right_mem h₁) x₂ (left_mem h₂)
  rw [lorentzInner_sub_self_comm] at hp' hm'
  have hd2 : 0 < d ^ 2 := by positivity
  have hp : 0 < lorentzInner (y₂ - x₁) (y₂ - x₁) := by linarith
  have hm : 0 < lorentzInner (x₂ - y₁) (x₂ - y₁) := by linarith
  have hP := hull_planeData hW hp hm
  set ρ := hullHeight x₁ y₁ x₂ y₂ with hρd
  set C₀ := centreTime x₁ y₁ x₂ y₂ with hC₀d
  set X := centreSpace x₁ y₁ x₂ y₂ with hXd
  have hρ := hP.hρ
  have hρ2 : ρ ^ 2 = ((κ₁ + κ₂) / 2) ^ 2 := by
    rw [hρd, hullHeight_sq hW, hWeq, inner_smul_left, inner_comm' E, inner_smul_left, hE]
    ring
  have hρv : ρ = (κ₁ + κ₂) / 2 := (sq_eq_sq₀ hρ.le (by positivity)).mp hρ2
  have hEeq : (1 / ρ) • hullAxis x₁ y₁ x₂ y₂ = E := by
    rw [hWeq, ← hρv, smul_smul, one_div_mul_cancel hρ.ne', one_smul]
  set N : MinkowskiSpace := (1 / X) • (centreDiff x₁ y₁ x₂ y₂ -
        C₀ • ((1 / ρ) • hullAxis x₁ y₁ x₂ y₂)) with hNd
  have hN := hP.hN
  have hEN : lorentzInner E N = 0 := by rw [← hEeq]; exact hP.hEN
  have hQp := hP.hQp
  rw [hEeq] at hQp
  have hnull (σ : ℝ) (hσ : σ ^ 2 = 1) : lorentzInner (E + σ • N) (E + σ • N) = 0 := by
    have := sq_comb hE hN hEN 1 σ
    rw [one_smul] at this
    rw [this, hσ]; ring
  have hNE : lorentzInner N E = 0 := by rw [inner_comm']; exact hEN
  have hfut (σ : ℝ) (hσ : σ ^ 2 = 1) : 0 ≤ (E + σ • N) 0 := by
    by_contra hneg
    have hneg' : (E + σ • N) 0 < 0 := not_le.mp hneg
    have h1 : FuturePointingCausal (-(E + σ • N)) := by
      refine ⟨by simp only [Pi.neg_apply]; linarith, ?_⟩
      have : lorentzInner (-(E + σ • N)) (-(E + σ • N)) = lorentzInner (E + σ • N) (E + σ • N) := by
        simp only [lorentzInner_apply, Pi.neg_apply]; ring
      rw [this, hnull σ hσ]
    have h2 : FuturePointingCausal E := ⟨hE0.le, by rw [hE]; norm_num⟩
    have h3 := lorentzInner_nonpos_of_futureCausal h1 h2
    rw [inner_neg_left, inner_add_left, inner_smul_left, hE, hNE] at h3
    linarith
  have hstep (a : MinkowskiSpace) (κ σ : ℝ) (hκ0 : 0 ≤ κ) (hσ : σ ^ 2 = 1) :
      MinkowskiPrecedes a (a + κ • (E + σ • N)) := by
    constructor
    · have := mul_nonneg hκ0 (hfut σ hσ)
      simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul] at this ⊢
      linarith
    · have : a + κ • (E + σ • N) - a = κ • (E + σ • N) := by abel
      rw [this, inner_smul_left, inner_comm' (E + σ • N), inner_smul_left, hnull σ hσ]
      norm_num
  have hone : (1 : ℝ) ^ 2 = 1 := by norm_num
  have hmone : (-1 : ℝ) ^ 2 = 1 := by norm_num
  set xs : MinkowskiSpace := x₁ + (κ₁ / 2) • (E + (1 : ℝ) • N) with hxs
  set ys : MinkowskiSpace := x₂ + (κ₂ / 2) • (E + (-1 : ℝ) • N) with hys
  have hxmem : xs ∈ DoubleCone x₁ y₁ := by
    refine mem_doubleCone_iff.mpr ⟨hstep _ _ _ (by positivity) hone, ?_⟩
    have : y₁ = xs + (κ₁ / 2) • (E + (-1 : ℝ) • N) := by
      rw [hy₁, hxs]
      funext i
      simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
      ring
    rw [this]
    exact hstep _ _ _ (by positivity) hmone
  have hymem : ys ∈ DoubleCone x₂ y₂ := by
    refine mem_doubleCone_iff.mpr ⟨hstep _ _ _ (by positivity) hmone, ?_⟩
    have : y₂ = ys + (κ₂ / 2) • (E + (1 : ℝ) • N) := by
      rw [hy₂, hys]
      funext i
      simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
      ring
    rw [this]
    exact hstep _ _ _ (by positivity) hone
  have hq : ys - xs = C₀ • E + (X - ρ) • N := by
    funext i
    have hi := congrFun hQp i
    rw [hy₂] at hi
    simp only [Pi.add_apply, Pi.sub_apply, Pi.smul_apply, smul_eq_mul] at hi ⊢
    rw [hxs, hys]
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    rw [hρv] at hi ⊢
    linear_combination hi
  have hsq : lorentzInner (ys - xs) (ys - xs) = (X - ρ) ^ 2 - C₀ ^ 2 := by
    rw [hq]; exact sq_comb hE hN hEN _ _
  have hge := hpairs xs hxmem ys hymem
  rw [lorentzInner_sub_self_comm, hsq] at hge
  have ha := hP.ha
  have hb := hP.hb
  have hss : (collarMax x₁ y₁ x₂ y₂) ^ 2 = (X + C₀ - ρ) * (X - C₀ - ρ) :=
    Real.sq_sqrt (mul_pos ha hb).le
  have hs0 : 0 ≤ collarMax x₁ y₁ x₂ y₂ := Real.sqrt_nonneg _
  have hdle : d ≤ collarMax x₁ y₁ x₂ y₂ := by
    have hsqle : d ^ 2 ≤ (collarMax x₁ y₁ x₂ y₂) ^ 2 := by rw [hss]; nlinarith
    exact (abs_le_of_sq_le_sq' hsqle hs0).2
  refine ⟨hdle, ?_⟩
  obtain ⟨u, hu, hc⟩ := exists_collar h₁ h₂ hW hp hm
  exact ⟨u, hu, HasDirectionCollar_mono hdle hc⟩

end Hull

/-! ## The opposite-tilted family -/

section Family

/-- Tips of a double cone centred at `(0,0,ℓ,0)`, with axis along `(T, S, 0, 0)`. -/
def coneX (T S ℓ : ℝ) : MinkowskiSpace := ![-T, -S + ℓ, 0, 0]
def coneY (T S ℓ : ℝ) : MinkowskiSpace := ![T, S + ℓ, 0, 0]

theorem cone_precedes {T S ℓ : ℝ} (hT : 0 < T) (hTS : S ^ 2 ≤ T ^ 2) :
    MinkowskiPrecedes (coneX T S ℓ) (coneY T S ℓ) := by
  constructor
  · simp [coneX, coneY]; linarith
  · rw [lorentzInner_apply]
    simp [coneX, coneY]
    nlinarith

theorem cone_square (T S ℓ : ℝ) :
    lorentzInner (coneY T S ℓ - coneX T S ℓ) (coneY T S ℓ - coneX T S ℓ) = -4 * (T ^ 2 - S ^ 2) := by
  rw [lorentzInner_apply]
  simp [coneX, coneY]
  ring

/-- The causal constraints of a point of the cone, in coordinates. -/
theorem cone_coords {T S ℓ : ℝ} {z : MinkowskiSpace} (hz : z ∈ DoubleCone (coneX T S ℓ) (coneY T S ℓ)) :
    0 ≤ z 0 + T ∧ 0 ≤ T - z 0 ∧
    (z 1 + S) ^ 2 + (z 2 - ℓ) ^ 2 + (z 3) ^ 2 ≤ (z 0 + T) ^ 2 ∧
    (S - z 1) ^ 2 + (z 2 - ℓ) ^ 2 + (z 3) ^ 2 ≤ (T - z 0) ^ 2 := by
  obtain ⟨h1, h2, h3, h4⟩ := hz
  simp only [coneX, coneY, lorentzInner_apply, Pi.sub_apply] at h1 h2 h3 h4
  simp at h1 h2 h3 h4
  refine ⟨by linarith, by linarith, by nlinarith, by nlinarith⟩

/-- `|z₂ - ℓ| + |z₀| ≤ T`, one sign at a time. -/
theorem cone_light {T S ℓ : ℝ} {z : MinkowskiSpace} (hz : z ∈ DoubleCone (coneX T S ℓ) (coneY T S ℓ)) :
    (z 2 - ℓ) - z 0 ≤ T ∧ (z 2 - ℓ) + z 0 ≤ T ∧ -(z 2 - ℓ) - z 0 ≤ T ∧ -(z 2 - ℓ) + z 0 ≤ T := by
  obtain ⟨h1, h2, h3, h4⟩ := cone_coords hz
  have h5 : (z 2 - ℓ) ^ 2 ≤ (z 0 + T) ^ 2 := by
    nlinarith [sq_nonneg (z 1 + S), sq_nonneg (z 3)]
  have h6 : (z 2 - ℓ) ^ 2 ≤ (T - z 0) ^ 2 := by
    nlinarith [sq_nonneg (S - z 1), sq_nonneg (z 3)]
  obtain ⟨h7, h8⟩ := abs_le_of_sq_le_sq' h5 h1
  obtain ⟨h9, h10⟩ := abs_le_of_sq_le_sq' h6 h2
  refine ⟨by linarith, by linarith, by linarith, by linarith⟩

/-- The extent of the cone along a transverse axis is the proper radius `R`, not the boosted `T`. -/
theorem cone_transverse {T S ℓ R : ℝ} (hT : 0 < T) (hR : 0 < R) (hTS : T ^ 2 - S ^ 2 = R ^ 2)
    {z : MinkowskiSpace} (hz : z ∈ DoubleCone (coneX T S ℓ) (coneY T S ℓ)) :
    (z 2 - ℓ) ^ 2 ≤ R ^ 2 := by
  obtain ⟨h1, h2, h3, h4⟩ := cone_coords hz
  set Z := (z 2 - ℓ) ^ 2 with hZ
  have hZ0 : 0 ≤ Z := sq_nonneg _
  -- light-cone variables
  set A₁ := z 0 - z 1 + (T - S) with hA₁
  set B₁ := z 0 + z 1 + (T + S) with hB₁
  set A₂ := (T - S) - (z 0 - z 1) with hA₂
  set B₂ := (T + S) - (z 0 + z 1) with hB₂
  have h13 : Z ≤ A₁ * B₁ := by
    rw [hA₁, hB₁]; nlinarith [sq_nonneg (z 3)]
  have h14 : Z ≤ A₂ * B₂ := by
    rw [hA₂, hB₂]; nlinarith [sq_nonneg (z 3)]
  have hsq1 : (z 1 + S) ^ 2 ≤ (z 0 + T) ^ 2 := by
    nlinarith [sq_nonneg (z 2 - ℓ), sq_nonneg (z 3)]
  have hsq2 : (S - z 1) ^ 2 ≤ (T - z 0) ^ 2 := by
    nlinarith [sq_nonneg (z 2 - ℓ), sq_nonneg (z 3)]
  obtain ⟨h15, h16⟩ := abs_le_of_sq_le_sq' hsq1 h1
  obtain ⟨h17, h18⟩ := abs_le_of_sq_le_sq' hsq2 h2
  have hA₁0 : 0 ≤ A₁ := by rw [hA₁]; linarith
  have hB₁0 : 0 ≤ B₁ := by rw [hB₁]; linarith
  have hA₂0 : 0 ≤ A₂ := by rw [hA₂]; linarith
  have hB₂0 : 0 ≤ B₂ := by rw [hB₂]; linarith
  have hP : 0 < T - S := by
    have h : S < T := by
      by_contra hc
      have hc' : T ≤ S := not_lt.mp hc
      have : T ^ 2 ≤ S ^ 2 := pow_le_pow_left₀ hT.le hc' 2
      nlinarith [sq_pos_of_pos hR]
    linarith
  have hsumA : A₁ + A₂ = 2 * (T - S) := by rw [hA₁, hA₂]; ring
  have hsumB : B₁ + B₂ = 2 * (T + S) := by rw [hB₁, hB₂]; ring
  have hmain : (A₁ + A₂) * Z ≤ A₁ * A₂ * (B₁ + B₂) := by
    have e1 := mul_le_mul_of_nonneg_left h14 hA₁0
    have e2 := mul_le_mul_of_nonneg_left h13 hA₂0
    nlinarith
  have hAA : A₁ * A₂ ≤ (T - S) ^ 2 := by
    rw [hA₁, hA₂]; nlinarith [sq_nonneg (z 0 - z 1)]
  have hQ : 0 ≤ T + S := by
    have : 0 ≤ B₁ + B₂ := add_nonneg hB₁0 hB₂0
    linarith
  have hfin : 2 * (T - S) * Z ≤ (T - S) ^ 2 * (2 * (T + S)) := by
    rw [hsumA, hsumB] at hmain
    have := mul_le_mul_of_nonneg_right hAA (by linarith : (0 : ℝ) ≤ 2 * (T + S))
    linarith
  have hfin2 : (T - S) * Z ≤ (T - S) * (T ^ 2 - S ^ 2) := by nlinarith
  have := le_of_mul_le_mul_left hfin2 hP
  rw [hTS] at this
  exact this

variable {R c s r₀ : ℝ}

/-- First member of the family: centre `0`, axis `(c, s, 0, 0)`, proper radius `R`. -/
def famO (R c s : ℝ) : Set MinkowskiSpace := DoubleCone (coneX (R * c) (R * s) 0) (coneY (R * c) (R * s) 0)
/-- Second member: centre `(0,0,L,0)`, axis `(c, -s, 0, 0)`, proper radius `R`, `L = 2 R c + r₀`. -/
def famV (R c s r₀ : ℝ) : Set MinkowskiSpace :=
  DoubleCone (coneX (R * c) (-(R * s)) (2 * R * c + r₀)) (coneY (R * c) (-(R * s)) (2 * R * c + r₀))

/-- **All-pairs lower bound for the family.** The true minimum is
`tanh²θ (L² - 4R²c²)` near touching; this simple bound is enough. -/
theorem fam_pairs (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) (hr₀ : 0 < r₀)
    {x y : MinkowskiSpace} (hx : x ∈ famO R c s) (hy : y ∈ famV R c s r₀) :
    lorentzInner (x - y) (x - y) ≥ r₀ * (4 * R * (c - 1) + r₀) := by
  have hc0 : 0 < c := by linarith
  have hT : 0 < R * c := by positivity
  obtain ⟨hx1, hx2, _, _⟩ := cone_light hx
  obtain ⟨hy1, hy2, _, _⟩ := cone_light hy
  have hTS : (R * c) ^ 2 - (R * s) ^ 2 = R ^ 2 := by nlinarith
  have hTS' : (R * c) ^ 2 - (-(R * s)) ^ 2 = R ^ 2 := by nlinarith
  have hxt := cone_transverse hT hR hTS hx
  have hyt := cone_transverse hT hR hTS' hy
  have hx3 : x 2 - 0 ≤ R := (abs_le_of_sq_le_sq' hxt hR.le).2
  have hy3 : -R ≤ y 2 - (2 * R * c + r₀) := (abs_le_of_sq_le_sq' hyt hR.le).1
  rw [lorentzInner_sub_self_comm, lorentzInner_apply]
  simp only [Pi.sub_apply]
  set q₀ := y 0 - x 0 with hq₀
  set q₂ := y 2 - x 2 with hq₂
  have hA : r₀ ≤ q₂ - q₀ := by rw [hq₂, hq₀]; linarith
  have hB : r₀ ≤ q₂ + q₀ := by rw [hq₂, hq₀]; linarith
  have hsum : 2 * (2 * R * c + r₀ - 2 * R) ≤ (q₂ - q₀) + (q₂ + q₀) := by
    rw [hq₂, hq₀]; linarith
  have hprod : 0 ≤ (q₂ - q₀ - r₀) * (q₂ + q₀ - r₀) :=
    mul_nonneg (by linarith) (by linarith)
  nlinarith [sq_nonneg (y 1 - x 1), sq_nonneg (y 3 - x 3)]

theorem fam_precedes₁ (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) :
    MinkowskiPrecedes (coneX (R * c) (R * s) 0) (coneY (R * c) (R * s) 0) := by
  have hc0 : 0 < c := by linarith
  exact cone_precedes (by positivity) (by nlinarith [sq_nonneg R])

theorem fam_precedes₂ (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) (L : ℝ) :
    MinkowskiPrecedes (coneX (R * c) (-(R * s)) L) (coneY (R * c) (-(R * s)) L) := by
  have hc0 : 0 < c := by linarith
  exact cone_precedes (by positivity) (by nlinarith [sq_nonneg R])

/-- **No collar above `r₀`, along any unit timelike direction.** -/
theorem fam_no_collar (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) (hr₀ : 0 < r₀)
    {u : MinkowskiSpace} (hu : lorentzInner u u = -1) {r : ℝ} (hr : r₀ < r) :
    ¬ HasDirectionCollar (famO R c s) (famV R c s r₀) u r := by
  intro hcol
  have hc0 : 0 < c := by linarith
  set A := 2 * R * c with hAd
  have hA : 0 < A := by positivity
  set L := A + r₀ with hL
  have h₁ := fam_precedes₁ hR hc hcs
  have h₂ := fam_precedes₂ hR hc hcs (2 * R * c + r₀)
  have hcrit := (hasDirectionCollar_iff h₁ h₂ u r).mp hcol
  have hr' : |r₀| < r := by rwa [abs_of_pos hr₀]
  have hr'' : |-r₀| < r := by rwa [abs_neg, abs_of_pos hr₀]
  have hp := hcrit r₀ hr'
  have hm := hcrit (-r₀) hr''
  have hval (t : ℝ) (v w : MinkowskiSpace) (hv : v = ![A, 0, L, 0]) (_ : w = v) :
      lorentzInner (v + t • u) (v + t • u) =
        L ^ 2 - A ^ 2 + 2 * t * (-(A * u 0) + L * u 2) - t ^ 2 := by
    rw [square_add_direction, hu, hv]
    simp [lorentzInner_apply]
    ring
  have hval' (t : ℝ) (v : MinkowskiSpace) (hv : v = ![-A, 0, L, 0]) :
      lorentzInner (v + t • u) (v + t • u) =
        L ^ 2 - A ^ 2 + 2 * t * (A * u 0 + L * u 2) - t ^ 2 := by
    rw [square_add_direction, hu, hv]
    simp [lorentzInner_apply]
    ring
  have hQp : coneY (R * c) (-(R * s)) (2 * R * c + r₀) - coneX (R * c) (R * s) 0 = ![A, 0, L, 0] := by
    funext i
    fin_cases i <;> simp [coneX, coneY, hL, hAd] <;> ring
  have hQm : coneX (R * c) (-(R * s)) (2 * R * c + r₀) - coneY (R * c) (R * s) 0 = ![-A, 0, L, 0] := by
    funext i
    fin_cases i <;> simp [coneX, coneY, hL, hAd] <;> ring
  rw [hQp, hQm] at hp hm
  have e1 := hval r₀ _ _ rfl rfl
  have e2 := hval (-r₀) _ _ rfl rfl
  have e3 := hval' r₀ _ rfl
  have e4 := hval' (-r₀) _ rfl
  have hp1 := hp.1
  have hp2 := hp.2
  have hm1 := hm.1
  have hm2 := hm.2
  rw [e1] at hp1
  rw [e3] at hp2
  rw [e2] at hm1
  rw [e4] at hm2
  have hLsq : L ^ 2 - A ^ 2 = r₀ * (2 * A + r₀) := by rw [hL]; ring
  rw [hLsq] at hp1 hp2 hm1 hm2
  have hu2 : 1 ≤ (u 0) ^ 2 := by
    rw [lorentzInner_apply] at hu
    nlinarith [sq_nonneg (u 1), sq_nonneg (u 2), sq_nonneg (u 3)]
  have hLpos : 0 < L := by rw [hL]; linarith
  have hu0cases : 1 ≤ u 0 ∨ u 0 ≤ -1 := by
    by_contra hcon
    push Not at hcon
    nlinarith [hcon.1, hcon.2]
  -- four sign cases
  rcases hu0cases with h0 | h0 <;> rcases le_total 0 (u 2) with h2 | h2
  · -- `u₀ ≥ 1`, `u₂ ≥ 0`: the lower tip pair at `t = -r₀`
    have : r₀ * (2 * A + r₀) + 2 * -r₀ * (A * u 0 + L * u 2) - (-r₀) ^ 2 ≤ 0 := by
      have h3 : 0 ≤ A * (u 0 - 1) := mul_nonneg hA.le (by linarith)
      have h4 : 0 ≤ L * u 2 := mul_nonneg hLpos.le h2
      nlinarith [mul_nonneg hr₀.le h3, mul_nonneg hr₀.le h4]
    linarith
  · -- `u₀ ≥ 1`, `u₂ ≤ 0`: the upper tip pair at `t = r₀`
    have : r₀ * (2 * A + r₀) + 2 * r₀ * (-(A * u 0) + L * u 2) - r₀ ^ 2 ≤ 0 := by
      have h3 : 0 ≤ A * (u 0 - 1) := mul_nonneg hA.le (by linarith)
      have h4 : 0 ≤ L * -u 2 := mul_nonneg hLpos.le (by linarith)
      nlinarith [mul_nonneg hr₀.le h3, mul_nonneg hr₀.le h4]
    linarith
  · -- `u₀ ≤ -1`, `u₂ ≥ 0`: the upper tip pair at `t = -r₀`
    have : r₀ * (2 * A + r₀) + 2 * -r₀ * (-(A * u 0) + L * u 2) - (-r₀) ^ 2 ≤ 0 := by
      have h3 : 0 ≤ A * (-u 0 - 1) := mul_nonneg hA.le (by linarith)
      have h4 : 0 ≤ L * u 2 := mul_nonneg hLpos.le h2
      nlinarith [mul_nonneg hr₀.le h3, mul_nonneg hr₀.le h4]
    linarith
  · -- `u₀ ≤ -1`, `u₂ ≤ 0`: the lower tip pair at `t = r₀`
    have : r₀ * (2 * A + r₀) + 2 * r₀ * (A * u 0 + L * u 2) - r₀ ^ 2 ≤ 0 := by
      have h3 : 0 ≤ A * (-u 0 - 1) := mul_nonneg hA.le (by linarith)
      have h4 : 0 ≤ L * -u 2 := mul_nonneg hLpos.le (by linarith)
      nlinarith [mul_nonneg hr₀.le h3, mul_nonneg hr₀.le h4]
    linarith

/-- Unit lab-time direction. -/
def labTime : MinkowskiSpace := ![1, 0, 0, 0]

theorem labTime_unit : lorentzInner labTime labTime = -1 := by
  simp [lorentzInner_apply, labTime]

/-- **Positive control.** The family has a collar of exactly `r₀` along lab time, so the failure above
`r₀` is not a degeneracy of the pair. -/
theorem fam_collar_control (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) (hr₀ : 0 < r₀) :
    HasDirectionCollar (famO R c s) (famV R c s r₀) labTime r₀ := by
  have hc0 : 0 < c := by linarith
  have h₁ := fam_precedes₁ hR hc hcs
  have h₂ := fam_precedes₂ hR hc hcs (2 * R * c + r₀)
  refine (hasDirectionCollar_iff h₁ h₂ labTime r₀).mpr fun t ht => ?_
  obtain ⟨ht1, ht2⟩ := abs_lt.mp ht
  have hA : 0 < 2 * R * c := by positivity
  have hQp : coneY (R * c) (-(R * s)) (2 * R * c + r₀) - coneX (R * c) (R * s) 0 + t • labTime =
      ![2 * R * c + t, 0, 2 * R * c + r₀, 0] := by
    funext i
    fin_cases i <;> simp [coneX, coneY, labTime] <;> ring
  have hQm : coneX (R * c) (-(R * s)) (2 * R * c + r₀) - coneY (R * c) (R * s) 0 + t • labTime =
      ![-(2 * R * c) + t, 0, 2 * R * c + r₀, 0] := by
    funext i
    fin_cases i <;> simp [coneX, coneY, labTime] <;> ring
  rw [hQp, hQm]
  constructor
  · simp [lorentzInner_apply]
    nlinarith [mul_pos (show 0 < r₀ - t by linarith) (show 0 < 4 * R * c + r₀ + t by linarith)]
  · simp [lorentzInner_apply]
    nlinarith [mul_pos (show 0 < r₀ + t by linarith) (show 0 < 4 * R * c + r₀ - t by linarith)]

/-- **Negated control for the tilt.** With no tilt (`c = 1`, `s = 0`), the same family has ratio
exactly `1`: all-pairs distance `r₀`, collar `r₀`. So the tilt is what breaks the ratio. -/
theorem fam_parallel_control (hR : 0 < R) (hr₀ : 0 < r₀) :
    (∀ x ∈ famO R 1 0, ∀ y ∈ famV R 1 0 r₀, lorentzInner (x - y) (x - y) ≥ r₀ ^ 2) ∧
    HasDirectionCollar (famO R 1 0) (famV R 1 0 r₀) labTime r₀ := by
  refine ⟨fun x hx y hy => ?_, fam_collar_control hR le_rfl (by norm_num) hr₀⟩
  have := fam_pairs hR le_rfl (by norm_num) hr₀ hx hy
  nlinarith

end Family

/-! ## The headlines -/

/-- A proper double cone: the tips are strictly timelike related, future directed. -/
structure ProperTips (x y : MinkowskiSpace) : Prop where
  time : x 0 < y 0
  timelike : lorentzInner (y - x) (y - x) < 0

theorem ProperTips.precedes {x y : MinkowskiSpace} (h : ProperTips x y) : MinkowskiPrecedes x y :=
  ⟨h.time.le, h.timelike.le⟩

theorem fam_proper₁ {R c s : ℝ} (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) :
    ProperTips (coneX (R * c) (R * s) 0) (coneY (R * c) (R * s) 0) := by
  have hc0 : 0 < c := by linarith
  refine ⟨?_, ?_⟩
  · have : 0 < R * c := by positivity
    simp [coneX, coneY]; linarith
  · rw [cone_square]
    nlinarith [sq_pos_of_pos hR]

theorem fam_proper₂ {R c s : ℝ} (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) (L : ℝ) :
    ProperTips (coneX (R * c) (-(R * s)) L) (coneY (R * c) (-(R * s)) L) := by
  have hc0 : 0 < c := by linarith
  refine ⟨?_, ?_⟩
  · have : 0 < R * c := by positivity
    simp [coneX, coneY]; linarith
  · rw [cone_square]
    nlinarith [sq_pos_of_pos hR]

/-- **The collar ratio has infimum zero on double cones, at fixed relative rapidity.** For every `d`
and every `r`, however small, take proper radius `R = 2 d² / r` and axes `(5,3,0,0)/4`, `(5,-3,0,0)/4`,
so `cosh θ = 17/8` for all members. The all-pairs interval is at least `d²`, and no unit timelike direction
has a collar of radius `r`. -/
theorem doubleCone_no_collar_fixed_axes {d r : ℝ} (hd : 0 < d) (hr : 0 < r) :
    ∃ R L : ℝ, 0 < R ∧
      lorentzInner (coneY (R * (5 / 4)) (R * (3 / 4)) 0 - coneX (R * (5 / 4)) (R * (3 / 4)) 0)
          (coneY (R * (5 / 4)) (-(R * (3 / 4))) L - coneX (R * (5 / 4)) (-(R * (3 / 4))) L) =
        -(17 / 8) * (2 * R) * (2 * R) ∧
      lorentzInner (coneY (R * (5 / 4)) (R * (3 / 4)) 0 - coneX (R * (5 / 4)) (R * (3 / 4)) 0)
          (coneY (R * (5 / 4)) (R * (3 / 4)) 0 - coneX (R * (5 / 4)) (R * (3 / 4)) 0) = -(2 * R) ^ 2 ∧
      lorentzInner (coneY (R * (5 / 4)) (-(R * (3 / 4))) L - coneX (R * (5 / 4)) (-(R * (3 / 4))) L)
          (coneY (R * (5 / 4)) (-(R * (3 / 4))) L - coneX (R * (5 / 4)) (-(R * (3 / 4))) L) = -(2 * R) ^ 2 ∧
      (∀ x ∈ DoubleCone (coneX (R * (5 / 4)) (R * (3 / 4)) 0) (coneY (R * (5 / 4)) (R * (3 / 4)) 0),
        ∀ y ∈ DoubleCone (coneX (R * (5 / 4)) (-(R * (3 / 4))) L) (coneY (R * (5 / 4)) (-(R * (3 / 4))) L),
          lorentzInner (x - y) (x - y) ≥ d ^ 2) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ HasDirectionCollar
          (DoubleCone (coneX (R * (5 / 4)) (R * (3 / 4)) 0) (coneY (R * (5 / 4)) (R * (3 / 4)) 0))
          (DoubleCone (coneX (R * (5 / 4)) (-(R * (3 / 4))) L) (coneY (R * (5 / 4)) (-(R * (3 / 4))) L)) u r := by
  set R := 2 * d ^ 2 / r with hRd
  have hR : 0 < R := by positivity
  have hc : (1 : ℝ) ≤ 5 / 4 := by norm_num
  have hcs : ((5 : ℝ) / 4) ^ 2 - (3 / 4) ^ 2 = 1 := by norm_num
  have hr₀ : 0 < r / 2 := by positivity
  have hpairs : ∀ x ∈ famO R (5 / 4) (3 / 4), ∀ y ∈ famV R (5 / 4) (3 / 4) (r / 2),
      lorentzInner (x - y) (x - y) ≥ d ^ 2 := by
    intro x hx y hy
    have h := fam_pairs hR hc hcs hr₀ hx hy
    have hval : r / 2 * (4 * R * (5 / 4 - 1)) = d ^ 2 := by
      rw [hRd]; field_simp; ring
    nlinarith [sq_pos_of_pos hr₀]
  refine ⟨R, 2 * R * (5 / 4) + r / 2, hR, ?_, ?_, ?_, hpairs,
    fun u hu => fam_no_collar hR hc hcs hr₀ hu (by linarith)⟩
  · rw [lorentzInner_apply]
    simp [coneX, coneY]
    ring
  · rw [cone_square]; ring
  · rw [cone_square]; ring

theorem doubleCone_no_collar {d r : ℝ} (hd : 0 < d) (hr : 0 < r) :
    ∃ x₁ y₁ x₂ y₂ : MinkowskiSpace,
      ProperTips x₁ y₁ ∧ ProperTips x₂ y₂ ∧
      DoubleCone x₂ y₂ ⊆ causalComplement (DoubleCone x₁ y₁) ∧
      (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u r := by
  obtain ⟨R, L, hR, _, _, _, hpairs, hno⟩ := doubleCone_no_collar_fixed_axes hd hr
  have hc : (1 : ℝ) ≤ 5 / 4 := by norm_num
  have hcs : ((5 : ℝ) / 4) ^ 2 - (3 / 4) ^ 2 = 1 := by norm_num
  refine ⟨_, _, _, _, fam_proper₁ hR hc hcs, fam_proper₂ hR hc hcs L, ?_, hpairs, hno⟩
  intro y hy x hx
  have := hpairs x hx y hy
  rw [lorentzInner_sub_self_comm] at this
  have hd2 : 0 < d ^ 2 := by positivity
  linarith

/-- **No universal constant.** The question as posed: the answer is no. -/
theorem no_uniform_collar_constant :
    ¬ ∃ c : ℝ, 0 < c ∧ ∀ (x₁ y₁ x₂ y₂ : MinkowskiSpace) (d : ℝ),
      ProperTips x₁ y₁ → ProperTips x₂ y₂ → 0 < d →
      (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2) →
      ∃ u : MinkowskiSpace, lorentzInner u u = -1 ∧
        HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u (c * d) := by
  rintro ⟨c, hc, h⟩
  obtain ⟨x₁, y₁, x₂, y₂, h₁, h₂, _, hpairs, hno⟩ := doubleCone_no_collar (d := 1) one_pos hc
  obtain ⟨u, hu, hcol⟩ := h x₁ y₁ x₂ y₂ 1 h₁ h₂ one_pos hpairs
  exact hno u hu (by simpa using hcol)

/-- **Fixing the proper radii does not help.** Both cones have proper radius exactly `1`
(`(y - x)² = -4`), the all-pairs interval is at least `D²` for any `D`, and no unit timelike direction
has a collar of radius `3`. Here the relative rapidity must grow. -/
theorem unit_radius_no_collar {D : ℝ} (hD : 0 < D) :
    ∃ x₁ y₁ x₂ y₂ : MinkowskiSpace,
      ProperTips x₁ y₁ ∧ ProperTips x₂ y₂ ∧
      lorentzInner (y₁ - x₁) (y₁ - x₁) = -4 ∧ lorentzInner (y₂ - x₂) (y₂ - x₂) = -4 ∧
      (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ D ^ 2) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u 3 := by
  set c := (D ^ 2 + 4) / 8 + 1 with hcd
  have hc : 1 ≤ c := by
    rw [hcd]; have : 0 ≤ D ^ 2 := sq_nonneg D; linarith
  set s := Real.sqrt (c ^ 2 - 1) with hsd
  have hs2 : s ^ 2 = c ^ 2 - 1 := Real.sq_sqrt (by nlinarith)
  have hcs : c ^ 2 - s ^ 2 = 1 := by rw [hs2]; ring
  have hR : (0 : ℝ) < 1 := one_pos
  have hr₀ : (0 : ℝ) < 2 := by norm_num
  refine ⟨_, _, _, _, fam_proper₁ hR hc hcs, fam_proper₂ hR hc hcs (2 * 1 * c + 2), ?_, ?_, ?_,
    fun u hu => fam_no_collar hR hc hcs hr₀ hu (by norm_num)⟩
  · rw [cone_square]; nlinarith
  · rw [cone_square]; nlinarith
  · intro x hx y hy
    have h := fam_pairs hR hc hcs hr₀ hx hy
    nlinarith

/-! ## What "double cone" means here -/

/-- A centred double cone in the repo's sense is the closed domain of dependence of the ball of radius
`R`: `|t| + |x⃗| ≤ R`. -/
theorem mem_centred_doubleCone {R : ℝ} (hR : 0 ≤ R) {z : MinkowskiSpace} :
    z ∈ DoubleCone ![-R, 0, 0, 0] ![R, 0, 0, 0] ↔
      |z 0| + Real.sqrt ((z 1) ^ 2 + (z 2) ^ 2 + (z 3) ^ 2) ≤ R := by
  set S := Real.sqrt ((z 1) ^ 2 + (z 2) ^ 2 + (z 3) ^ 2) with hS
  have hS0 : 0 ≤ S := Real.sqrt_nonneg _
  have hS2 : S ^ 2 = (z 1) ^ 2 + (z 2) ^ 2 + (z 3) ^ 2 := Real.sq_sqrt (by positivity)
  simp only [DoubleCone, mem_ofPred_eq, lorentzInner_apply, Pi.sub_apply]
  simp
  constructor
  · rintro ⟨h1, h2, h3, h4⟩
    have h5 : S ^ 2 ≤ (z 0 + R) ^ 2 := by nlinarith
    have h6 : S ^ 2 ≤ (R - z 0) ^ 2 := by nlinarith
    have h7 := (abs_le_of_sq_le_sq' h5 (by linarith)).2
    have h8 := (abs_le_of_sq_le_sq' h6 (by linarith)).2
    rcases abs_cases (z 0) with ⟨h, _⟩ | ⟨h, _⟩ <;> rw [h] <;> linarith
  · intro h
    have h0 := le_abs_self (z 0)
    have h1 := neg_abs_le (z 0)
    have h5 : S ≤ z 0 + R := by linarith
    have h6 : S ≤ R - z 0 := by linarith
    have h7 : S ^ 2 ≤ (z 0 + R) ^ 2 := pow_le_pow_left₀ hS0 h5 2
    have h8 : S ^ 2 ≤ (R - z 0) ^ 2 := pow_le_pow_left₀ hS0 h6 2
    refine ⟨by linarith, by nlinarith, by linarith, by nlinarith⟩

/-- The open form `(a + V₊) ∩ (b - V₊)`. -/
def OpenDoubleCone (x y : MinkowskiSpace) : Set MinkowskiSpace :=
  { z | x 0 < z 0 ∧ lorentzInner (z - x) (z - x) < 0 ∧ z 0 < y 0 ∧ lorentzInner (y - z) (y - z) < 0 }

theorem openDoubleCone_subset (x y : MinkowskiSpace) : OpenDoubleCone x y ⊆ DoubleCone x y :=
  fun _ ⟨h1, h2, h3, h4⟩ => ⟨h1.le, h2.le, h3.le, h4.le⟩

/-- Future timelike followed by future causal is future timelike. -/
theorem strict_of_proper_precedes {x x' z : MinkowskiSpace} (h : ProperTips x x')
    (h' : MinkowskiPrecedes x' z) : x 0 < z 0 ∧ lorentzInner (z - x) (z - x) < 0 := by
  refine ⟨lt_of_lt_of_le h.time h'.1, ?_⟩
  have hsum : z - x = (z - x') + (x' - x) := by abel
  have hc := lorentzInner_nonpos_of_futureCausal (futurePointingCausal_sub h')
    (futurePointingCausal_sub h.precedes)
  rw [hsum, sq_add]
  linarith [h'.2, h.timelike]

/-- Future causal followed by future timelike is future timelike. -/
theorem strict_of_precedes_proper {y y' z : MinkowskiSpace} (h : ProperTips y' y)
    (h' : MinkowskiPrecedes z y') : z 0 < y 0 ∧ lorentzInner (y - z) (y - z) < 0 := by
  refine ⟨lt_of_le_of_lt h'.1 h.time, ?_⟩
  have hsum : y - z = (y' - z) + (y - y') := by abel
  have hc := lorentzInner_nonpos_of_futureCausal (futurePointingCausal_sub h')
    (futurePointingCausal_sub h.precedes)
  rw [hsum, sq_add]
  linarith [h'.2, h.timelike]

theorem doubleCone_subset_open {x x' y y' : MinkowskiSpace} (hx : ProperTips x x')
    (hy : ProperTips y' y) : DoubleCone x' y' ⊆ OpenDoubleCone x y := by
  intro z hz
  obtain ⟨h1, h2⟩ := mem_doubleCone_iff.mp hz
  obtain ⟨h3, h4⟩ := strict_of_proper_precedes hx h1
  obtain ⟨h5, h6⟩ := strict_of_precedes_proper hy h2
  exact ⟨h3, h4, h5, h6⟩

theorem collar_antitone {O O' V V' : Set MinkowskiSpace} (hO : O' ⊆ O) (hV : V' ⊆ V)
    {u : MinkowskiSpace} {r : ℝ} (h : HasDirectionCollar O V u r) : HasDirectionCollar O' V' u r := by
  intro t ht _ hz x hx
  obtain ⟨y, hy, rfl⟩ := hz
  exact h t ht (mem_image_of_mem _ (hV hy)) x (hO hx)

/-- The same no-go for the open double cones `(a + V₊) ∩ (b - V₊)`. -/
theorem openDoubleCone_no_collar {d r : ℝ} (hd : 0 < d) (hr : 0 < r) :
    ∃ x₁ y₁ x₂ y₂ : MinkowskiSpace,
      ProperTips x₁ y₁ ∧ ProperTips x₂ y₂ ∧
      (∀ x ∈ OpenDoubleCone x₁ y₁, ∀ y ∈ OpenDoubleCone x₂ y₂,
        lorentzInner (x - y) (x - y) ≥ d ^ 2) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ HasDirectionCollar (OpenDoubleCone x₁ y₁) (OpenDoubleCone x₂ y₂) u r := by
  set R := 4 * d ^ 2 / r + r with hRd
  have hR : 0 < R := by positivity
  have hc : (1 : ℝ) ≤ 5 / 4 := by norm_num
  have hcs : ((5 : ℝ) / 4) ^ 2 - (3 / 4) ^ 2 = 1 := by norm_num
  have hr₀ : 0 < r / 4 := by positivity
  set R' := R - r / 5 with hR'd
  have hR'0 : 0 < R' := by
    have : 0 ≤ 4 * d ^ 2 / r := by positivity
    rw [hR'd, hRd]; linarith
  set L := 2 * R * (5 / 4) + r / 4 with hL
  have hL' : 2 * R' * (5 / 4) + 3 * r / 4 = L := by rw [hR'd, hL]; ring
  have hr'₀ : 0 < 3 * r / 4 := by positivity
  have hpx (σ : ℝ) (hσ : σ ^ 2 = 1) (ℓ : ℝ) :
      ProperTips (coneX (R * (5 / 4)) (σ * (R * (3 / 4))) ℓ)
        (coneX (R' * (5 / 4)) (σ * (R' * (3 / 4))) ℓ) := by
    have hδ : 0 < R - R' := by rw [hR'd]; linarith
    refine ⟨?_, ?_⟩
    · simp [coneX]; rw [hR'd]; linarith
    · rw [lorentzInner_apply]
      simp [coneX]
      nlinarith [sq_pos_of_pos hδ]
  have hpy (σ : ℝ) (hσ : σ ^ 2 = 1) (ℓ : ℝ) :
      ProperTips (coneY (R' * (5 / 4)) (σ * (R' * (3 / 4))) ℓ)
        (coneY (R * (5 / 4)) (σ * (R * (3 / 4))) ℓ) := by
    have hδ : 0 < R - R' := by rw [hR'd]; linarith
    refine ⟨?_, ?_⟩
    · simp [coneY]; rw [hR'd]; linarith
    · rw [lorentzInner_apply]
      simp [coneY]
      nlinarith [sq_pos_of_pos hδ]
  have hone : (1 : ℝ) ^ 2 = 1 := by norm_num
  have hmone : (-1 : ℝ) ^ 2 = 1 := by norm_num
  refine ⟨coneX (R * (5 / 4)) (R * (3 / 4)) 0, coneY (R * (5 / 4)) (R * (3 / 4)) 0,
    coneX (R * (5 / 4)) (-(R * (3 / 4))) L, coneY (R * (5 / 4)) (-(R * (3 / 4))) L,
    fam_proper₁ hR hc hcs, fam_proper₂ hR hc hcs L, ?_, fun u hu hcol => ?_⟩
  · intro x hx y hy
    have h := fam_pairs hR hc hcs hr₀ (openDoubleCone_subset _ _ hx) (openDoubleCone_subset _ _ hy)
    have hval : r / 4 * (4 * R * (5 / 4 - 1)) ≥ d ^ 2 := by
      have : r / 4 * (4 * R * (5 / 4 - 1)) = d ^ 2 + r ^ 2 / 4 := by
        rw [hRd]; field_simp; ring
      nlinarith [sq_pos_of_pos hr]
    nlinarith [sq_pos_of_pos hr₀]
  · refine fam_no_collar (R := R') (c := 5 / 4) (s := 3 / 4) (r₀ := 3 * r / 4) hR'0 hc hcs hr'₀ hu
      (by linarith) (collar_antitone ?_ ?_ hcol)
    · have h1 := hpx 1 hone 0
      have h2 := hpy 1 hone 0
      simp only [one_mul] at h1 h2
      exact doubleCone_subset_open h1 h2
    · have h1 := hpx (-1) hmone L
      have h2 := hpy (-1) hmone L
      simp only [neg_mul, one_mul] at h1 h2
      unfold famV
      rw [hL']
      exact doubleCone_subset_open h1 h2

/-- **The exact formula in tip form.** With `P = Q₊·Q₋`, `r_max² = P - √(P² - Q₊² Q₋²)`. Equivalently
`r_max = (|Q₊||Q₋|)^{1/2} e^{-ω/2}`, where `ω` is the hyperbolic angle between `Q₊` and `Q₋`. -/
theorem collarMax_sq_eq_tips {x₁ y₁ x₂ y₂ : MinkowskiSpace}
    (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0)
    (hp : 0 < lorentzInner (y₂ - x₁) (y₂ - x₁)) (hm : 0 < lorentzInner (x₂ - y₁) (x₂ - y₁)) :
    (collarMax x₁ y₁ x₂ y₂) ^ 2 =
      lorentzInner (y₂ - x₁) (x₂ - y₁) -
        Real.sqrt ((lorentzInner (y₂ - x₁) (x₂ - y₁)) ^ 2 -
          lorentzInner (y₂ - x₁) (y₂ - x₁) * lorentzInner (x₂ - y₁) (x₂ - y₁)) := by
  have hP := hull_planeData hW hp hm
  set ρ := hullHeight x₁ y₁ x₂ y₂ with hρd
  set C₀ := centreTime x₁ y₁ x₂ y₂ with hC₀d
  set X := centreSpace x₁ y₁ x₂ y₂ with hXd
  have ha := hP.ha
  have hb := hP.hb
  have hρ := hP.hρ
  have hss : (collarMax x₁ y₁ x₂ y₂) ^ 2 = (X + C₀ - ρ) * (X - C₀ - ρ) :=
    Real.sq_sqrt (mul_pos ha hb).le
  have hsp := sq_comb hP.hE hP.hN hP.hEN (C₀ + ρ) X
  have hsm := sq_comb hP.hE hP.hN hP.hEN (C₀ - ρ) X
  rw [← hP.hQp] at hsp
  rw [← hP.hQm] at hsm
  have hcross : lorentzInner (y₂ - x₁) (x₂ - y₁) = X ^ 2 - (C₀ + ρ) * (C₀ - ρ) := by
    rw [hP.hQp, hP.hQm, cross_comb hP.hE hP.hN hP.hEN]
    ring
  have hX0 : 0 ≤ X := by linarith
  have hroot : Real.sqrt ((lorentzInner (y₂ - x₁) (x₂ - y₁)) ^ 2 -
      lorentzInner (y₂ - x₁) (y₂ - x₁) * lorentzInner (x₂ - y₁) (x₂ - y₁)) = 2 * ρ * X := by
    rw [hcross, hsp, hsm]
    have : (X ^ 2 - (C₀ + ρ) * (C₀ - ρ)) ^ 2 - (X ^ 2 - (C₀ + ρ) ^ 2) * (X ^ 2 - (C₀ - ρ) ^ 2) =
        (2 * ρ * X) ^ 2 := by ring
    rw [this]
    exact Real.sqrt_sq (by positivity)
  rw [hss, hroot, hcross]
  ring

/-! ## The sharp constant on the class `ρ ≤ K d` -/

/-- `√(K² + 1) - K`. -/
def ratioFactor (K : ℝ) : ℝ := Real.sqrt (K ^ 2 + 1) - K

theorem ratioFactor_pos {K : ℝ} : 0 < ratioFactor K := by
  have h : K < Real.sqrt (K ^ 2 + 1) := by
    rcases lt_or_ge K 0 with hK | hK
    · exact lt_of_lt_of_le hK (Real.sqrt_nonneg _)
    · exact (Real.lt_sqrt hK).mpr (by linarith)
  rw [ratioFactor]; linarith

theorem one_sub_le_ratioFactor (K : ℝ) : 1 - K ≤ ratioFactor K := by
  have : 1 ≤ Real.sqrt (K ^ 2 + 1) := Real.le_sqrt_of_sq_le (by nlinarith [sq_nonneg K])
  rw [ratioFactor]; linarith

theorem fam_hull {R c s L : ℝ} (hR : 0 < R) (hc : 0 < c) :
    hullHeight (coneX (R * c) (R * s) 0) (coneY (R * c) (R * s) 0)
      (coneX (R * c) (-(R * s)) L) (coneY (R * c) (-(R * s)) L) = 2 * R * c := by
  have hW : hullAxis (coneX (R * c) (R * s) 0) (coneY (R * c) (R * s) 0)
      (coneX (R * c) (-(R * s)) L) (coneY (R * c) (-(R * s)) L) = ![2 * R * c, 0, 0, 0] := by
    funext i
    fin_cases i <;> simp [hullAxis, coneX, coneY] <;> ring
  rw [hullHeight, hW, lorentzInner_apply]
  have : -(-((![2 * R * c, 0, 0, 0] : MinkowskiSpace) 0 * (![2 * R * c, 0, 0, 0] : MinkowskiSpace) 0) +
      (![2 * R * c, 0, 0, 0] : MinkowskiSpace) 1 * (![2 * R * c, 0, 0, 0] : MinkowskiSpace) 1 +
      (![2 * R * c, 0, 0, 0] : MinkowskiSpace) 2 * (![2 * R * c, 0, 0, 0] : MinkowskiSpace) 2 +
      (![2 * R * c, 0, 0, 0] : MinkowskiSpace) 3 * (![2 * R * c, 0, 0, 0] : MinkowskiSpace) 3) =
      (2 * R * c) ^ 2 := by
    simp only [Matrix.cons_val]; ring
  rw [this]
  exact Real.sqrt_sq (by positivity)

/-- **`√(K² + 1) - K` is sharp.** For every `K > 0`, the class `ρ ≤ K d` contains pairs with no collar
above `(√(K² + 1) - K + ε) d`, along any direction. Here the rapidity is what grows. -/
theorem ratio_bound_sharp {K ε : ℝ} (hK : 0 < K) (hε : 0 < ε) :
    ∃ (x₁ y₁ x₂ y₂ : MinkowskiSpace) (d : ℝ), ProperTips x₁ y₁ ∧ ProperTips x₂ y₂ ∧ 0 < d ∧
      hullHeight x₁ y₁ x₂ y₂ ≤ K * d ∧
      (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u ((ratioFactor K + ε) * d) := by
  set c := K / ε + 1 with hcd
  have hdiv : 0 < K / ε := by positivity
  have hc1 : 1 ≤ c := by rw [hcd]; linarith
  have hc0 : 0 < c := by linarith
  set s := Real.sqrt (c ^ 2 - 1) with hsd
  have hs2 : s ^ 2 = c ^ 2 - 1 := Real.sq_sqrt (by nlinarith)
  have hcs : c ^ 2 - s ^ 2 = 1 := by rw [hs2]; ring
  set R := 1 / (2 * c) with hRd
  have hR : 0 < R := by positivity
  have hRc : R * c = 1 / 2 := by rw [hRd]; field_simp
  set γ := 1 - 1 / c with hγd
  have hinv : 0 < 1 / c := by positivity
  have hinv1 : 1 / c ≤ 1 := by rw [div_le_one hc0]; exact hc1
  have hγ0 : 0 ≤ γ := by rw [hγd]; linarith
  have hγ1 : γ ≤ 1 := by rw [hγd]; linarith
  set d := 1 / K with hdd
  have hd : 0 < d := by positivity
  set A := Real.sqrt (γ ^ 2 + d ^ 2) with hAd
  have hA2 : A ^ 2 = γ ^ 2 + d ^ 2 := Real.sq_sqrt (by positivity)
  have hA0 : 0 ≤ A := Real.sqrt_nonneg _
  set r₀ := A - γ with hr₀d
  have hr₀ : 0 < r₀ := by
    have : γ < A := (Real.lt_sqrt hγ0).mpr (by nlinarith [sq_pos_of_pos hd])
    rw [hr₀d]; linarith
  have hkey : r₀ * (4 * R * (c - 1) + r₀) = d ^ 2 := by
    have h4 : 4 * R * (c - 1) = 2 * γ := by
      rw [hγd, hRd]; field_simp; ring
    rw [h4, hr₀d]; nlinarith
  have hKd : K * d = 1 := by rw [hdd]; field_simp
  have hbig : r₀ < (ratioFactor K + ε) * d := by
    rw [hdd, mul_one_div, lt_div_iff₀ hK]
    have h1 : K * A ≤ Real.sqrt (K ^ 2 + 1) := by
      apply Real.le_sqrt_of_sq_le
      rw [mul_pow, hA2, mul_add, ← mul_pow K d, hKd]
      nlinarith [sq_nonneg γ, mul_nonneg (sq_nonneg K) (sub_nonneg.mpr (by nlinarith : γ ^ 2 ≤ 1))]
    have h2 : K * (1 / c) < ε := by
      rw [hcd]
      have : K * (1 / (K / ε + 1)) = K * ε / (K + ε) := by field_simp
      rw [this, div_lt_iff₀ (by positivity)]
      nlinarith [mul_pos hε hε]
    have h3 : K * γ = K - K * (1 / c) := by rw [hγd]; ring
    rw [ratioFactor, hr₀d]
    nlinarith
  refine ⟨_, _, _, _, d, fam_proper₁ hR hc1 hcs, fam_proper₂ hR hc1 hcs (2 * R * c + r₀), hd, ?_, ?_,
    fun u hu => fam_no_collar hR hc1 hcs hr₀ hu hbig⟩
  · rw [fam_hull hR hc0, hKd]
    nlinarith
  · intro x hx y hy
    have := fam_pairs hR hc1 hcs hr₀ hx hy
    rw [hkey] at this
    exact this

/-- The formula for the hull height in terms of the two axes. Writing `y_i - x_i = 2 R_i w_i` with
`w_i` unit, this says `ρ² = R₁² + R₂² - 2 R₁ R₂ w₁·w₂ = R₁² + R₂² + 2 R₁ R₂ cosh θ`. -/
theorem hullAxis_sq (x₁ y₁ x₂ y₂ : MinkowskiSpace) :
    -lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) =
      (-lorentzInner (y₁ - x₁) (y₁ - x₁) - lorentzInner (y₂ - x₂) (y₂ - x₂) -
        2 * lorentzInner (y₁ - x₁) (y₂ - x₂)) / 4 := by
  simp only [hullAxis, lorentzInner_apply, Pi.smul_apply, Pi.add_apply, Pi.sub_apply, smul_eq_mul]
  ring

/-! ## Controls on the definitions -/

/-- `ProperTips` can fail. -/
theorem not_properTips_self (x : MinkowskiSpace) : ¬ ProperTips x x := fun h => lt_irrefl _ h.time

/-- The formula for `collarMax` reproduces the family's hand value. -/
theorem collarMax_fam {R c s r₀ : ℝ} (hR : 0 < R) (hc : 1 ≤ c) (hcs : c ^ 2 - s ^ 2 = 1) (hr₀ : 0 < r₀) :
    collarMax (coneX (R * c) (R * s) 0) (coneY (R * c) (R * s) 0)
      (coneX (R * c) (-(R * s)) (2 * R * c + r₀)) (coneY (R * c) (-(R * s)) (2 * R * c + r₀)) = r₀ := by
  have hp₁ := fam_precedes₁ hR hc hcs
  have hp₂ := fam_precedes₂ hR hc hcs (2 * R * c + r₀)
  have hW := hullAxis_timelike (x₂ := coneX (R * c) (-(R * s)) (2 * R * c + r₀))
    (y₂ := coneY (R * c) (-(R * s)) (2 * R * c + r₀)) hp₁ hp₂ (fam_proper₁ hR hc hcs).timelike
  have hcol := fam_collar_control hR hc hcs hr₀
  have hd : 0 < r₀ * (4 * R * (c - 1) + r₀) := by
    have : 0 ≤ R * (c - 1) := mul_nonneg hR.le (by linarith)
    have h2 : 0 < 4 * R * (c - 1) + r₀ := by nlinarith
    positivity
  have hpairs := fun x hx y hy => fam_pairs hR hc hcs hr₀ (x := x) (y := y) hx hy
  have hp' := hpairs _ (left_mem hp₁) _ (right_mem hp₂)
  have hm' := hpairs _ (right_mem hp₁) _ (left_mem hp₂)
  rw [lorentzInner_sub_self_comm] at hp' hm'
  have hp : 0 < lorentzInner (coneY (R * c) (-(R * s)) (2 * R * c + r₀) - coneX (R * c) (R * s) 0)
      (coneY (R * c) (-(R * s)) (2 * R * c + r₀) - coneX (R * c) (R * s) 0) := by linarith
  have hm : 0 < lorentzInner (coneX (R * c) (-(R * s)) (2 * R * c + r₀) - coneY (R * c) (R * s) 0)
      (coneX (R * c) (-(R * s)) (2 * R * c + r₀) - coneY (R * c) (R * s) 0) := by linarith
  apply le_antisymm
  · by_contra hlt
    obtain ⟨u, hu, hc'⟩ := exists_collar hp₁ hp₂ hW hp hm
    exact fam_no_collar hR hc hcs hr₀ hu (not_le.mp hlt) hc'
  · by_contra hlt
    exact no_collar_above hp₁ hp₂ hW hp hm labTime_unit (not_le.mp hlt) hcol

/-- **The sequence with ratio tending to 0.** Fixed axes, proper radius `1`, gap parameter `ε`: all-pairs
distance² at least `ε (1 + ε)`, exact best collar `ε`, so the ratio is at most `√(ε / (1 + ε))`. -/
theorem fam_ratio {ε : ℝ} (hε : 0 < ε) :
    (∀ x ∈ famO 1 (5 / 4) (3 / 4), ∀ y ∈ famV 1 (5 / 4) (3 / 4) ε,
      lorentzInner (x - y) (x - y) ≥ ε * (1 + ε)) ∧
    HasDirectionCollar (famO 1 (5 / 4) (3 / 4)) (famV 1 (5 / 4) (3 / 4) ε) labTime ε ∧
    ∀ u : MinkowskiSpace, lorentzInner u u = -1 → ∀ r : ℝ, ε < r →
      ¬ HasDirectionCollar (famO 1 (5 / 4) (3 / 4)) (famV 1 (5 / 4) (3 / 4) ε) u r := by
  have hc : (1 : ℝ) ≤ 5 / 4 := by norm_num
  have hcs : ((5 : ℝ) / 4) ^ 2 - (3 / 4) ^ 2 = 1 := by norm_num
  refine ⟨fun x hx y hy => ?_, fam_collar_control one_pos hc hcs hε,
    fun u hu r hr => fam_no_collar one_pos hc hcs hε hu hr⟩
  have := fam_pairs one_pos hc hcs hε hx hy
  nlinarith

/-! ## A double cone is causally complete in the repo's sense -/

/-- A causal vector with nonpositive product with a future unit timelike vector is future directed. -/
theorem time_nonneg_of_causal {n E : MinkowskiSpace} (hE : lorentzInner E E = -1) (hE0 : 0 < E 0)
    (hn : lorentzInner n n ≤ 0) (hnE : lorentzInner n E ≤ 0) : 0 ≤ n 0 := by
  by_contra hneg
  have hn0 : n 0 < 0 := not_le.mp hneg
  rw [lorentzInner_apply] at hE hn hnE
  have h2 : n 0 * E 0 < 0 := mul_neg_of_neg_of_pos hn0 hE0
  have h1 : n 1 * E 1 + n 2 * E 2 + n 3 * E 3 ≤ n 0 * E 0 := by linarith
  have h3 : (n 0 * E 0) ^ 2 ≤ (n 1 * E 1 + n 2 * E 2 + n 3 * E 3) ^ 2 := by nlinarith
  have h4 : (n 1 * E 1 + n 2 * E 2 + n 3 * E 3) ^ 2 ≤
      ((n 1) ^ 2 + (n 2) ^ 2 + (n 3) ^ 2) * ((E 1) ^ 2 + (E 2) ^ 2 + (E 3) ^ 2) := by
    nlinarith [sq_nonneg (n 1 * E 2 - n 2 * E 1), sq_nonneg (n 1 * E 3 - n 3 * E 1),
      sq_nonneg (n 2 * E 3 - n 3 * E 2)]
  have h5 : (n 1) ^ 2 + (n 2) ^ 2 + (n 3) ^ 2 ≤ (n 0) ^ 2 := by nlinarith
  have h6 : (E 1) ^ 2 + (E 2) ^ 2 + (E 3) ^ 2 = (E 0) ^ 2 - 1 := by nlinarith
  have h7 : 0 ≤ (E 0) ^ 2 - 1 := by
    rw [← h6]; positivity
  have h8 : (n 0 * E 0) ^ 2 ≤ (n 0) ^ 2 * ((E 0) ^ 2 - 1) := by
    calc _ ≤ _ := h3
      _ ≤ _ := h4
      _ = ((n 1) ^ 2 + (n 2) ^ 2 + (n 3) ^ 2) * ((E 0) ^ 2 - 1) := by rw [h6]
      _ ≤ _ := mul_le_mul_of_nonneg_right h5 h7
  nlinarith [sq_pos_of_neg hn0]

theorem exists_unit_orth {E V : MinkowskiSpace} (hE : lorentzInner E E = -1)
    (hVE : lorentzInner V E = 0) :
    ∃ N : MinkowskiSpace, lorentzInner N N = 1 ∧ lorentzInner E N = 0 ∧
      lorentzInner V N = Real.sqrt (lorentzInner V V) := by
  have hV0 := sq_nonneg_of_orth hE hVE
  rcases hV0.eq_or_lt with hzero | hpos
  · -- `V` is null: use a Gram-Schmidt unit vector.
    set e : MinkowskiSpace := ![0, 1, 0, 0] with hed
    have hee : lorentzInner e e = 1 := by simp [lorentzInner_apply, hed]
    set β := lorentzInner e E with hβ
    set N₀ : MinkowskiSpace := e + β • E with hN₀
    have hN₀E : lorentzInner N₀ E = 0 := by
      rw [hN₀, inner_add_left, inner_smul_left, hE]; ring
    have hN₀N₀ : lorentzInner N₀ N₀ = 1 + β ^ 2 := by
      have h1 : lorentzInner N₀ N₀ = lorentzInner e N₀ + β * lorentzInner E N₀ := by
        conv_lhs => rw [hN₀]
        rw [inner_add_left, inner_smul_left]
      rw [h1, inner_comm' E, hN₀E, inner_comm' e, hN₀, inner_add_left, inner_smul_left, hee,
        inner_comm' E e, ← hβ]
      ring
    have hpos : 0 < 1 + β ^ 2 := by positivity
    set q := Real.sqrt (1 + β ^ 2) with hq
    have hq0 : 0 < q := Real.sqrt_pos.mpr hpos
    have hq2 : q ^ 2 = 1 + β ^ 2 := Real.sq_sqrt hpos.le
    refine ⟨(1 / q) • N₀, ?_, ?_, ?_⟩
    · rw [inner_smul_left, inner_comm' N₀, inner_smul_left, hN₀N₀, ← hq2]
      field_simp
    · rw [inner_comm', inner_smul_left, hN₀E]; ring
    · have hN₁ : lorentzInner ((1 / q) • N₀) ((1 / q) • N₀) = 1 := by
        rw [inner_smul_left, inner_comm' N₀, inner_smul_left, hN₀N₀, ← hq2]
        field_simp
      have hN₂ : lorentzInner E ((1 / q) • N₀) = 0 := by
        rw [inner_comm', inner_smul_left, hN₀E]; ring
      have hrev := reverse_cauchy hE hN₁ hN₂ V
      rw [hVE, ← hzero] at hrev
      have hsq : (lorentzInner V ((1 / q) • N₀)) ^ 2 ≤ 0 := by nlinarith
      have hzero' : lorentzInner V ((1 / q) • N₀) = 0 := by
        nlinarith [sq_nonneg (lorentzInner V ((1 / q) • N₀))]
      rw [hzero', ← hzero, Real.sqrt_zero]
  · set S := Real.sqrt (lorentzInner V V) with hS
    have hS0 : 0 < S := Real.sqrt_pos.mpr hpos
    have hS2 : S ^ 2 = lorentzInner V V := Real.sq_sqrt hpos.le
    refine ⟨(1 / S) • V, ?_, ?_, ?_⟩
    · rw [inner_smul_left, inner_comm' V, inner_smul_left, ← hS2]
      field_simp
    · rw [inner_comm', inner_smul_left, hVE]; ring
    · rw [inner_comm', inner_smul_left, ← hS2]
      field_simp

/-- **Closed proper double cones are causally complete**: `D'' ⊆ D`. So the double-cone predicate is
literally the restriction of `hasCausallyCompleteMassGap` to these regions. -/
theorem causalCompletion_doubleCone_subset {x y : MinkowskiSpace} (h : ProperTips x y) :
    causalCompletion (DoubleCone x y) ⊆ DoubleCone x y := by
  intro z hz
  by_contra hnot
  -- the frame
  set T := y - x with hT
  have hT2 : lorentzInner T T < 0 := h.timelike
  set R := Real.sqrt (-lorentzInner T T) / 2 with hRd
  have hR : 0 < R := by
    have : 0 < Real.sqrt (-lorentzInner T T) := Real.sqrt_pos.mpr (by linarith)
    rw [hRd]; linarith
  have hR2 : 4 * R ^ 2 = -lorentzInner T T := by
    have : (Real.sqrt (-lorentzInner T T)) ^ 2 = -lorentzInner T T := Real.sq_sqrt (by linarith)
    rw [hRd]; nlinarith
  set E : MinkowskiSpace := (1 / (2 * R)) • T with hEd
  have hE : lorentzInner E E = -1 := by
    rw [hEd, inner_smul_left, inner_comm' T, inner_smul_left]
    have : lorentzInner T T = -(4 * R ^ 2) := by linarith
    rw [this]; field_simp; ring
  have hE0 : 0 < E 0 := by
    have ht : 0 < T 0 := by rw [hT]; simpa using sub_pos.mpr h.time
    simp only [hEd, Pi.smul_apply, smul_eq_mul]
    positivity
  have hEfut : FuturePointingCausal E := ⟨hE0.le, by rw [hE]; norm_num⟩
  have hTE : T = (2 * R) • E := by
    rw [hEd, smul_smul, mul_one_div_cancel (by positivity), one_smul]
  set c : MinkowskiSpace := (1 / 2 : ℝ) • (x + y) with hcd
  have hx : x = c + (-R) • E := by
    have h1 : (2 * R) • E = y - x := hTE.symm
    funext i
    have hi := congrFun h1 i
    simp only [Pi.smul_apply, Pi.sub_apply, smul_eq_mul] at hi
    simp only [hcd, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    linarith
  have hy : y = c + R • E := by
    have h1 : (2 * R) • E = y - x := hTE.symm
    funext i
    have hi := congrFun h1 i
    simp only [Pi.smul_apply, Pi.sub_apply, smul_eq_mul] at hi
    simp only [hcd, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    linarith
  -- decomposition of any point
  have hdec (v : MinkowskiSpace) : ∃ (τ : ℝ) (V : MinkowskiSpace), lorentzInner V E = 0 ∧
      v = c + τ • E + V := by
    refine ⟨-lorentzInner (v - c) E, v - c - (-lorentzInner (v - c) E) • E, ?_, by abel⟩
    have : v - c - (-lorentzInner (v - c) E) • E = (v - c) + (lorentzInner (v - c) E) • E := by
      simp only [neg_smul, sub_neg_eq_add]
    rw [this, inner_add_left, inner_smul_left, hE]
    ring
  have hsqo (α : ℝ) {V : MinkowskiSpace} (hV : lorentzInner V E = 0) :
      lorentzInner (α • E + V) (α • E + V) = lorentzInner V V - α ^ 2 := by
    rw [sq_add, inner_smul_left, inner_comm' E, inner_smul_left, hE, inner_smul_left, inner_comm' E, hV]
    ring
  obtain ⟨τ, V, hVE, hzdec⟩ := hdec z
  set S := Real.sqrt (lorentzInner V V) with hS
  have hS0 : 0 ≤ S := Real.sqrt_nonneg _
  have hV0 := sq_nonneg_of_orth hE hVE
  have hS2 : S ^ 2 = lorentzInner V V := Real.sq_sqrt hV0
  -- `z ∉ D` gives `S + |τ| > R`
  have hout : R < S + |τ| := by
    by_contra hle
    have hle' : S + |τ| ≤ R := not_lt.mp hle
    have h1 := le_abs_self τ
    have h2 := neg_abs_le τ
    apply hnot
    refine mem_doubleCone_iff.mpr ⟨?_, ?_⟩
    · have hzx : z - x = (τ + R) • E + V := by
        rw [hzdec, hx]
        funext i
        simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
        ring
      have hsq : lorentzInner (z - x) (z - x) ≤ 0 := by
        rw [hzx, hsqo _ hVE, ← hS2]
        have : S ^ 2 ≤ (τ + R) ^ 2 := pow_le_pow_left₀ hS0 (by linarith) 2
        linarith
      refine ⟨?_, hsq⟩
      have hprod : lorentzInner (z - x) E ≤ 0 := by
        rw [hzx, inner_add_left, inner_smul_left, hE, hVE]
        nlinarith
      have := time_nonneg_of_causal hE hE0 hsq hprod
      simp only [Pi.sub_apply] at this
      linarith
    · have hyz : y - z = (R - τ) • E + (-V) := by
        rw [hzdec, hy]
        funext i
        simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, Pi.neg_apply, smul_eq_mul]
        ring
      have hVE' : lorentzInner (-V) E = 0 := by rw [inner_neg_left, hVE]; simp
      have hVV' : lorentzInner (-V) (-V) = lorentzInner V V := by
        simp only [lorentzInner_apply, Pi.neg_apply]; ring
      have hsq : lorentzInner (y - z) (y - z) ≤ 0 := by
        rw [hyz, hsqo _ hVE', hVV', ← hS2]
        have : S ^ 2 ≤ (R - τ) ^ 2 := pow_le_pow_left₀ hS0 (by linarith) 2
        linarith
      refine ⟨?_, hsq⟩
      have hprod : lorentzInner (y - z) E ≤ 0 := by
        rw [hyz, inner_add_left, inner_smul_left, hE, hVE']
        nlinarith
      have := time_nonneg_of_causal hE hE0 hsq hprod
      simp only [Pi.sub_apply] at this
      linarith
  -- the witness
  obtain ⟨N, hNN, hEN, hVN⟩ := exists_unit_orth hE hVE
  have hNE : lorentzInner N E = 0 := by rw [inner_comm']; exact hEN
  set a := S + |τ| with had
  have ha0 : 0 ≤ a := by positivity
  set w : MinkowskiSpace := c + a • N with hwd
  have hwmem : w ∈ causalComplement (DoubleCone x y) := by
    intro v hv
    obtain ⟨τ', V', hV'E, hvdec⟩ := hdec v
    obtain ⟨hv1, hv2⟩ := mem_doubleCone_iff.mp hv
    set S' := Real.sqrt (lorentzInner V' V') with hS'
    have hS'0 : 0 ≤ S' := Real.sqrt_nonneg _
    have hV'0 := sq_nonneg_of_orth hE hV'E
    have hS'2 : S' ^ 2 = lorentzInner V' V' := Real.sq_sqrt hV'0
    have hvx : v - x = (τ' + R) • E + V' := by
      rw [hvdec, hx]
      funext i
      simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
      ring
    have hyv : y - v = (R - τ') • E + (-V') := by
      rw [hvdec, hy]
      funext i
      simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, Pi.neg_apply, smul_eq_mul]
      ring
    have hVE'' : lorentzInner (-V') E = 0 := by rw [inner_neg_left, hV'E]; simp
    have hVV'' : lorentzInner (-V') (-V') = lorentzInner V' V' := by
      simp only [lorentzInner_apply, Pi.neg_apply]; ring
    have hp1 : 0 ≤ τ' + R := by
      have := lorentzInner_nonpos_of_futureCausal (futurePointingCausal_sub hv1) hEfut
      rw [hvx, inner_add_left, inner_smul_left, hE, hV'E] at this
      linarith
    have hp2 : 0 ≤ R - τ' := by
      have := lorentzInner_nonpos_of_futureCausal (futurePointingCausal_sub hv2) hEfut
      rw [hyv, inner_add_left, inner_smul_left, hE, hVE''] at this
      linarith
    have hs1 : S' ≤ τ' + R := by
      have h2 := hv1.2
      rw [hvx, hsqo _ hV'E, ← hS'2] at h2
      exact (abs_le_of_sq_le_sq' (by linarith) hp1).2
    have hs2 : S' ≤ R - τ' := by
      have h2 := hv2.2
      rw [hyv, hsqo _ hVE'', hVV'', ← hS'2] at h2
      exact (abs_le_of_sq_le_sq' (by linarith) hp2).2
    have hwv : w - v = (-τ') • E + (a • N + (-V')) := by
      rw [hvdec, hwd]
      funext i
      simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, Pi.neg_apply, smul_eq_mul]
      ring
    have hPE : lorentzInner (a • N + (-V')) E = 0 := by
      rw [inner_add_left, inner_smul_left, hNE, hVE'']; ring
    rw [hwv, hsqo _ hPE]
    have hrev := reverse_cauchy hE hNN hEN V'
    rw [hV'E, ← hS'2] at hrev
    have hV'N : lorentzInner V' N ≤ S' := (abs_le_of_sq_le_sq' (by nlinarith) hS'0).2
    have hexp : lorentzInner (a • N + (-V')) (a • N + (-V')) =
        a ^ 2 - 2 * a * lorentzInner V' N + S' ^ 2 := by
      rw [sq_add, hVV'', inner_smul_left, inner_comm' N, inner_smul_left, hNN, inner_smul_left,
        inner_comm' N, inner_neg_left, ← hS'2]
      ring
    rw [hexp]
    have hgap : |τ'| < a - S' := by
      rw [abs_lt]; constructor <;> linarith
    have hgap2 : τ' ^ 2 < (a - S') ^ 2 := by
      rw [← sq_abs τ']
      exact pow_lt_pow_left₀ hgap (abs_nonneg _) (by norm_num)
    nlinarith [mul_le_mul_of_nonneg_left hV'N ha0]
  have hbad := hz w hwmem
  have hzw : z - w = τ • E + (V + (-a) • N) := by
    rw [hzdec, hwd]
    funext i
    simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    ring
  have hPE : lorentzInner (V + (-a) • N) E = 0 := by
    rw [inner_add_left, inner_smul_left, hNE, hVE]; ring
  rw [hzw, hsqo _ hPE] at hbad
  have hexp : lorentzInner (V + (-a) • N) (V + (-a) • N) = S ^ 2 - 2 * a * S + a ^ 2 := by
    rw [sq_add, hS2, inner_comm' V ((-a) • N), inner_smul_left, inner_comm' N V, hVN, ← hS,
      inner_smul_left, inner_comm' N, inner_smul_left, hNN]
    ring
  rw [hexp] at hbad
  have hab : |τ| ^ 2 = τ ^ 2 := sq_abs τ
  have : a - S = |τ| := by rw [had]; ring
  nlinarith

#print axioms translate_subset_causalComplement_iff
#print axioms hasDirectionCollar_iff
#print axioms translation_data_eq_hull
#print axioms exists_collar
#print axioms no_collar_above
#print axioms collar_lower_bound
#print axioms exists_collar_of_pairs
#print axioms ratio_le_sqrt_sub
#print axioms parallel_collar
#print axioms pairs_of_collar
#print axioms fam_pairs
#print axioms fam_no_collar
#print axioms fam_collar_control
#print axioms fam_parallel_control
#print axioms doubleCone_no_collar_fixed_axes
#print axioms doubleCone_no_collar
#print axioms no_uniform_collar_constant
#print axioms unit_radius_no_collar
#print axioms mem_centred_doubleCone
#print axioms openDoubleCone_no_collar
#print axioms collarMax_sq_eq_tips
#print axioms ratio_bound_sharp
#print axioms collarMax_fam
#print axioms fam_ratio
#print axioms causalCompletion_doubleCone_subset

end PhysProof.DCCollar
