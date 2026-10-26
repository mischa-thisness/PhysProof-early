import PhysProof.Physics.QFT.FreeField.FreeScalarTubeBoundaryGluing

/-!
# Actual locality neighborhoods and directional Cauchy data

All-pairs invariant separation `d ^ 2 ≤ η(x - y, x - y)` between `O` and `V`, together
with an explicit bound `‖y - x‖ ≤ M` in the existing supremum norm on Minkowski
coordinates, earns the explicit closed ball of radius
`neighborhoodRadius d M = min 1 (d ^ 2 / (16 * (M + 1)))` inside the actual
`localityDomain O V`. The signature is `(-,+,+,+)` and the key estimate is
`η(q + h, q + h) ≥ η(q, q) - 8 * M * ‖h‖ - 4 * ‖h‖ ^ 2`. Bounded regions supply `M`,
so the origin is interior. A hyperbola control shows that separation alone, without the
coordinate bound, does not make the origin interior; the predecessor's bounded two-point
obstruction gets radius `1/36` while still having no unit-timelike radius-one collar, so the
earned radius is a local neighborhood, not the invariant distance.

Four explicit real directions `(1,0,0,0)`, `(1,1/2,0,0)`, `(1,0,1/2,0)`, `(1,0,0,1/2)` are
linearly independent, span, are future timelike and have supremum norm one. From every real
center in the closed quarter ball, the actual `gluedSlice` of every local operator pair is
analytic on one fixed open set containing the closed disc of half the radius, in every one
of these directions, with the shared operator-norm bound and the all-order Cauchy estimate
of radius `neighborhoodRadius d M / 4` at every point of the closed disc of that radius.
The radius and the open set are fixed by the region geometry before any center, direction,
operator pair or derivative order. The earned bounded mode and its spatial translate are centered,
positive-variance, nonscalar instances; no separated cross covariance is asserted nonzero.

This is local directional data in one complex variable at a time: no joint
several-complex-variable extension and no multivariate power-series certificate is
constructed. The original geometry-independent HK quantifiers and prefactor, the old
interfaces, and the generic OS quotient pause are unchanged.
-/

noncomputable section
open Set Filter Metric
open scoped Topology

namespace PhysProof.FreeScalarLocalityNeighborhood
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarMassiveJointSupport
open FreeScalarFutureTubeCorrelation FreeScalarLocalityBoundaryMatching FreeScalarCompactLocalMode
open FreeScalarTubeBoundaryGluing

/-! ### The explicit neighborhood radius -/

/-- The radius earned from invariant separation `d` and coordinate bound `M`. -/
def neighborhoodRadius (d M : ℝ) : ℝ := min 1 (d ^ 2 / (16 * (M + 1)))

theorem neighborhoodRadius_pos {d M : ℝ} (hd : 0 < d) (hM : 0 ≤ M) :
    0 < neighborhoodRadius d M :=
  lt_min one_pos (div_pos (pow_pos hd 2) (by positivity))

theorem neighborhoodRadius_le_one (d M : ℝ) : neighborhoodRadius d M ≤ 1 := min_le_left _ _

theorem neighborhoodRadius_mul_le {d M : ℝ} (hM : 0 ≤ M) :
    neighborhoodRadius d M * (16 * (M + 1)) ≤ d ^ 2 :=
  (le_div_iff₀ (by positivity)).mp (min_le_right _ _)

/-! ### The quadratic-form estimate in the supremum norm -/

theorem abs_coord_mul_le (q h : MinkowskiSpace) (i : Fin 4) : |q i * h i| ≤ ‖q‖ * ‖h‖ := by
  rw [abs_mul]
  exact mul_le_mul (by simpa only [Real.norm_eq_abs] using norm_le_pi_norm q i)
    (by simpa only [Real.norm_eq_abs] using norm_le_pi_norm h i) (abs_nonneg _) (norm_nonneg _)

/-- The Lorentz form is bounded by four times the supremum norms. -/
theorem abs_lorentzInner_le (q h : MinkowskiSpace) : |lorentzInner q h| ≤ 4 * ‖q‖ * ‖h‖ := by
  rw [lorentzInner_apply]
  have h0 := abs_coord_mul_le q h 0
  have h1 := abs_coord_mul_le q h 1
  have h2 := abs_coord_mul_le q h 2
  have h3 := abs_coord_mul_le q h 3
  calc |-(q 0 * h 0) + q 1 * h 1 + q 2 * h 2 + q 3 * h 3|
      ≤ |-(q 0 * h 0) + q 1 * h 1 + q 2 * h 2| + |q 3 * h 3| := abs_add_le _ _
    _ ≤ |-(q 0 * h 0) + q 1 * h 1| + |q 2 * h 2| + |q 3 * h 3| := by
        gcongr; exact abs_add_le _ _
    _ ≤ |-(q 0 * h 0)| + |q 1 * h 1| + |q 2 * h 2| + |q 3 * h 3| := by
        gcongr; exact abs_add_le _ _
    _ ≤ 4 * ‖q‖ * ‖h‖ := by rw [abs_neg]; linarith

theorem lorentz_add_expand (q h : MinkowskiSpace) :
    lorentzInner (q + h) (q + h) =
      lorentzInner q q + 2 * lorentzInner q h + lorentzInner h h := by
  simp only [lorentzInner_apply, Pi.add_apply]
  ring

/-- The proposal's key estimate, with the stated constants. -/
theorem lorentz_add_lower (q h : MinkowskiSpace) {M : ℝ} (hq : ‖q‖ ≤ M) :
    lorentzInner q q - 8 * M * ‖h‖ - 4 * ‖h‖ ^ 2 ≤ lorentzInner (q + h) (q + h) := by
  rw [lorentz_add_expand]
  have hb := neg_le_of_abs_le (abs_lorentzInner_le q h)
  have hh := neg_le_of_abs_le (abs_lorentzInner_le h h)
  have hqM : 4 * ‖q‖ * ‖h‖ ≤ 4 * M * ‖h‖ := by gcongr
  nlinarith [norm_nonneg h]

theorem lorentz_sub_comm (x y : MinkowskiSpace) :
    lorentzInner (x - y) (x - y) = lorentzInner (y - x) (y - x) := by
  rw [← neg_sub, lorentz_neg]

/-! ### The actual locality domain contains the explicit ball -/

/-- Quantitative persistence: every translate in the closed ball keeps half the square. -/
theorem half_separation_of_mem_closedBall {O V : Set MinkowskiSpace} {d M : ℝ} (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    {h : MinkowskiSpace} (hh : h ∈ closedBall (0 : MinkowskiSpace) (neighborhoodRadius d M))
    {x y : MinkowskiSpace} (hx : x ∈ O) (hy : y ∈ V) :
    d ^ 2 / 2 ≤ lorentzInner (y + h - x) (y + h - x) := by
  have hn : ‖h‖ ≤ neighborhoodRadius d M := by simpa using hh
  have hρ1 := neighborhoodRadius_le_one d M
  have hρd := neighborhoodRadius_mul_le (d := d) hM
  have key := lorentz_add_lower (y - x) h (hbound x hx y hy)
  have hs : d ^ 2 ≤ lorentzInner (y - x) (y - x) := by
    rw [← lorentz_sub_comm]; exact hsep x hx y hy
  have e : y + h - x = (y - x) + h := by abel
  rw [e]
  have hh0 := norm_nonneg h
  have hsq : ‖h‖ ^ 2 ≤ ‖h‖ := by nlinarith
  have hlin : 8 * M * ‖h‖ ≤ 8 * M * neighborhoodRadius d M := by gcongr
  nlinarith

theorem closedBall_subset_localityDomain {O V : Set MinkowskiSpace} {d M : ℝ} (hd : 0 < d)
    (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M) :
    closedBall (0 : MinkowskiSpace) (neighborhoodRadius d M) ⊆ localityDomain O V := by
  intro h hh
  change poincareActOnRegion (translationElement h) V ⊆ causalComplement O
  rw [translationElement, translation_region]
  rintro _ ⟨y, hy, rfl⟩ x hx
  have := half_separation_of_mem_closedBall hM hsep hbound hh hx hy
  have hd2 : 0 < d ^ 2 / 2 := by positivity
  exact lt_of_lt_of_le hd2 this

/-- The proposal's open-ball form. -/
theorem ball_subset_localityDomain {O V : Set MinkowskiSpace} {d M : ℝ} (hd : 0 < d)
    (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M) :
    ball (0 : MinkowskiSpace) (neighborhoodRadius d M) ⊆ localityDomain O V :=
  ball_subset_closedBall.trans (closedBall_subset_localityDomain hd hM hsep hbound)

/-- Bounded regions supply a coordinate bound `M ≥ 0` on all differences `y - x`. -/
theorem exists_pair_bound {O V : Set MinkowskiSpace} (hO : Bornology.IsBounded O)
    (hV : Bornology.IsBounded V) : ∃ M : ℝ, 0 ≤ M ∧ ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M := by
  obtain ⟨C, hC⟩ := hO.exists_norm_le
  obtain ⟨C', hC'⟩ := hV.exists_norm_le
  refine ⟨|C| + |C'|, by positivity, fun x hx y hy => ?_⟩
  calc ‖y - x‖ ≤ ‖y‖ + ‖x‖ := norm_sub_le _ _
    _ ≤ C' + C := add_le_add (hC' y hy) (hC x hx)
    _ ≤ |C| + |C'| := by linarith [le_abs_self C, le_abs_self C']

/-- Bounded separated regions put the origin in the interior of the actual domain. -/
theorem zero_mem_interior_localityDomain {O V : Set MinkowskiSpace}
    (hO : Bornology.IsBounded O) (hV : Bornology.IsBounded V) {d : ℝ} (hd : 0 < d)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y)) :
    (0 : MinkowskiSpace) ∈ interior (localityDomain O V) := by
  obtain ⟨M, hM, hbound⟩ := exists_pair_bound hO hV
  exact mem_interior_iff_mem_nhds.mpr (Filter.mem_of_superset
    (ball_mem_nhds _ (neighborhoodRadius_pos hd hM))
    (ball_subset_localityDomain hd hM hsep hbound))

/-! ### Four spanning future-timelike directions -/

/-- `u0 = (1,0,0,0)`, `u1 = (1,1/2,0,0)`, `u2 = (1,0,1/2,0)`, `u3 = (1,0,0,1/2)`. -/
def direction : Fin 4 → MinkowskiSpace :=
  ![![1, 0, 0, 0], ![1, 1 / 2, 0, 0], ![1, 0, 1 / 2, 0], ![1, 0, 0, 1 / 2]]

theorem direction_zero : direction 0 = timeDirection := by
  ext j
  fin_cases j <;> simp [direction, timeDirection]

theorem linearIndependent_direction : LinearIndependent ℝ direction := by
  rw [Fintype.linearIndependent_iff]
  intro g hg
  have e0 := congrFun hg 0
  have e1 := congrFun hg 1
  have e2 := congrFun hg 2
  have e3 := congrFun hg 3
  simp [Fin.sum_univ_four, direction] at e0 e1 e2 e3
  intro i
  fin_cases i <;> simp <;> linarith

/-- The four directions span all of Minkowski space. -/
theorem span_direction : Submodule.span ℝ (range direction) = ⊤ :=
  linearIndependent_direction.span_eq_top_of_card_eq_finrank (by simp)

theorem direction_time (i : Fin 4) : direction i 0 = 1 := by
  fin_cases i <;> rfl

theorem norm_spatial_direction_sq (i : Fin 4) : ‖spatialPart (direction i)‖ ^ 2 ≤ 1 / 4 := by
  rw [EuclideanSpace.real_norm_sq_eq]
  fin_cases i <;> norm_num [spatialPart, direction, Fin.sum_univ_succ]

/-- Each direction is strictly future timelike: spatial Euclidean norm at most `1/2`,
time component one. -/
theorem direction_future (i : Fin 4) : FutureTimelike (direction i) := by
  change ‖spatialPart (direction i)‖ < direction i 0
  rw [direction_time]
  nlinarith [norm_spatial_direction_sq i, norm_nonneg (spatialPart (direction i))]

/-- Each direction has supremum norm exactly one. -/
theorem norm_direction (i : Fin 4) : ‖direction i‖ = 1 := by
  apply le_antisymm
  · refine (pi_norm_le_iff_of_nonneg zero_le_one).mpr (fun j => ?_)
    rw [Real.norm_eq_abs]
    fin_cases i <;> fin_cases j <;> norm_num [direction]
  · simpa [direction_time] using norm_le_pi_norm (direction i) 0

/-! ### Collars and discs -/

/-- From a center in the closed quarter ball, every direction of supremum norm at most one
has a locality collar of three quarters of the radius: each translate `x + t • u` with
`|t| < 3ρ/4` lies in the open earned ball, hence in the actual locality domain. -/
theorem slice_mem_localityDomain {O V : Set MinkowskiSpace} {d M : ℝ} (hd : 0 < d)
    (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    {x : MinkowskiSpace} (hx : x ∈ closedBall (0 : MinkowskiSpace) (neighborhoodRadius d M / 4))
    {u : MinkowskiSpace} (hu : ‖u‖ ≤ 1) :
    ∀ t : ℝ, |t| < 3 * neighborhoodRadius d M / 4 → x + t • u ∈ localityDomain O V := by
  intro t ht
  apply ball_subset_localityDomain hd hM hsep hbound
  rw [mem_ball_zero_iff]
  have hx' : ‖x‖ ≤ neighborhoodRadius d M / 4 := by simpa using hx
  have htu : |t| * ‖u‖ ≤ |t| := mul_le_of_le_one_right (abs_nonneg t) hu
  calc ‖x + t • u‖ ≤ ‖x‖ + ‖t • u‖ := norm_add_le _ _
    _ = ‖x‖ + |t| * ‖u‖ := by rw [norm_smul, Real.norm_eq_abs]
    _ < neighborhoodRadius d M := by linarith

theorem ball_subset_collarDomain (r : ℝ) :
    ball (0 : ℂ) r ⊆ RealAxisGluing.collarDomain r := by
  intro z hz
  right
  exact lt_of_le_of_lt (Complex.abs_re_le_norm z) (by simpa using hz)

/-- Every closed Cauchy disc of radius `ρ/4` centered in the closed quarter disc sits in the
open collar domain of three quarters of the radius. -/
theorem closedBall_subset_collarDomain {ρ : ℝ} (hρ : 0 < ρ) {c : ℂ}
    (hc : c ∈ closedBall (0 : ℂ) (ρ / 4)) :
    closedBall c (ρ / 4) ⊆ RealAxisGluing.collarDomain (3 * ρ / 4) := by
  intro z hz
  apply ball_subset_collarDomain
  have hc' : ‖c‖ ≤ ρ / 4 := by simpa using hc
  have hz' : ‖z - c‖ ≤ ρ / 4 := by simpa [dist_eq_norm] using hz
  rw [mem_ball_zero_iff]
  calc ‖z‖ = ‖(z - c) + c‖ := by rw [sub_add_cancel]
    _ ≤ ‖z - c‖ + ‖c‖ := norm_add_le _ _
    _ < 3 * ρ / 4 := by linarith

/-! ### Actual directional analytic data -/

variable (m : ℝ) (hm : 0 < m)

/-- The earned two-tube gluing on the explicit collar of three quarters of the radius. -/
theorem analyticOnNhd_neighborhood_slice {O V : Set MinkowskiSpace} {d M : ℝ} (hd : 0 < d)
    (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    {x : MinkowskiSpace} (hx : x ∈ closedBall (0 : MinkowskiSpace) (neighborhoodRadius d M / 4))
    (i : Fin 4) (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    AnalyticOnNhd ℂ (gluedSlice m hm (embed m hm O A) (embed m hm V B) x (direction i))
      (RealAxisGluing.collarDomain (3 * neighborhoodRadius d M / 4)) :=
  analyticOnNhd_gluedSlice m hm O V A B x (direction_future i) _
    (slice_mem_localityDomain hd hM hsep hbound hx (norm_direction i).le)

/-- The shared operator-norm bound, uniform in the center, direction and slice parameter. -/
theorem norm_local_gluedSlice_le (O V : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) (x : MinkowskiSpace)
    {u : MinkowskiSpace} (hu : FutureTimelike u) (w : ℂ) :
    ‖gluedSlice m hm (embed m hm O A) (embed m hm V B) x u w‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  have h := norm_gluedSlice_le m hm (embed m hm O A) (embed m hm V B) x hu w
  rw [FreeScalarLocalityDecay.norm_embed, FreeScalarLocalityDecay.norm_embed] at h
  have hg := sliceGap_pos m hm hu
  have he : Real.exp (-sliceGap m u * |w.im|) ≤ 1 :=
    Real.exp_le_one_iff.mpr (by nlinarith [abs_nonneg w.im])
  calc _ ≤ _ := h
    _ ≤ ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ * 1 := by
          gcongr
    _ = _ := mul_one _

/-- The all-order Cauchy estimate of radius `neighborhoodRadius d M / 4`, at every point `c`
of the closed disc of that radius, through Mathlib's circle-integral estimate. -/
theorem norm_iteratedDeriv_neighborhood_slice_le {O V : Set MinkowskiSpace} {d M : ℝ}
    (hd : 0 < d) (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    {x : MinkowskiSpace} (hx : x ∈ closedBall (0 : MinkowskiSpace) (neighborhoodRadius d M / 4))
    (i : Fin 4) (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) (n : ℕ)
    {c : ℂ} (hc : c ∈ closedBall (0 : ℂ) (neighborhoodRadius d M / 4)) :
    ‖iteratedDeriv n (gluedSlice m hm (embed m hm O A) (embed m hm V B) x (direction i)) c‖ ≤
      n.factorial * ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ /
          (neighborhoodRadius d M / 4) ^ n := by
  have hρ := neighborhoodRadius_pos hd hM
  have hR : 0 < neighborhoodRadius d M / 4 := by positivity
  have hdc := (analyticOnNhd_neighborhood_slice m hm hd hM hsep hbound hx i A B).differentiableOn
    |>.diffContOnCl_ball (closedBall_subset_collarDomain hρ hc)
  have h := Complex.norm_iteratedDeriv_le_of_forall_mem_sphere_norm_le n hR hdc
    (fun z _ => norm_local_gluedSlice_le m hm O V A B x (direction_future i) z)
  rw [mul_assoc]
  exact h

/-- One complex variable at a time: the directional Taylor series at zero converges to the
actual glued slice on the open disc of three quarters of the radius. -/
theorem hasSum_directional_taylor {O V : Set MinkowskiSpace} {d M : ℝ}
    (hd : 0 < d) (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    {x : MinkowskiSpace} (hx : x ∈ closedBall (0 : MinkowskiSpace) (neighborhoodRadius d M / 4))
    (i : Fin 4) (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {w : ℂ} (hw : w ∈ ball (0 : ℂ) (3 * neighborhoodRadius d M / 4)) :
    HasSum (fun n : ℕ => (n.factorial : ℂ)⁻¹ • w ^ n •
      iteratedDeriv n (gluedSlice m hm (embed m hm O A) (embed m hm V B) x (direction i)) 0)
      (gluedSlice m hm (embed m hm O A) (embed m hm V B) x (direction i) w) := by
  have hdiff := (analyticOnNhd_neighborhood_slice m hm hd hM hsep hbound hx i A B).differentiableOn
    |>.mono (ball_subset_collarDomain _)
  simpa only [sub_zero] using Complex.hasSum_taylorSeries_on_ball hdiff hw

/-- **Headline.** The region geometry `(d, M)` fixes the radius before any center,
direction, operator pair or derivative order is chosen. On the real axis the slice is the
vacuum-subtracted correlation `ω(A · α_{x + t u}(B)) - ω(A) ω(B)`. -/
theorem locality_neighborhood_directional_data {O V : Set MinkowskiSpace} {d M : ℝ}
    (hd : 0 < d) (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M) :
    0 < neighborhoodRadius d M ∧
    closedBall (0 : MinkowskiSpace) (neighborhoodRadius d M) ⊆ localityDomain O V ∧
    LinearIndependent ℝ direction ∧ Submodule.span ℝ (range direction) = ⊤ ∧
    (∀ i : Fin 4, FutureTimelike (direction i) ∧ ‖direction i‖ = 1) ∧
    IsOpen (RealAxisGluing.collarDomain (3 * neighborhoodRadius d M / 4)) ∧
    closedBall (0 : ℂ) (neighborhoodRadius d M / 2) ⊆
      RealAxisGluing.collarDomain (3 * neighborhoodRadius d M / 4) ∧
    ∀ x ∈ closedBall (0 : MinkowskiSpace) (neighborhoodRadius d M / 4), ∀ i : Fin 4,
      ∀ (A : regionAlgebra m hm O) (B : regionAlgebra m hm V),
        (∀ t : ℝ, gluedSlice m hm (embed m hm O A) (embed m hm V B) x (direction i) t =
          vacuumState m hm (embed m hm O A *
            action m hm (translationElement (x + t • direction i)) (embed m hm V B)) -
          vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B)) ∧
        AnalyticOnNhd ℂ (gluedSlice m hm (embed m hm O A) (embed m hm V B) x (direction i))
          (RealAxisGluing.collarDomain (3 * neighborhoodRadius d M / 4)) ∧
        (∀ w : ℂ, ‖gluedSlice m hm (embed m hm O A) (embed m hm V B) x (direction i) w‖ ≤
          ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖) ∧
        ∀ n : ℕ, ∀ c ∈ closedBall (0 : ℂ) (neighborhoodRadius d M / 4),
          ‖iteratedDeriv n
              (gluedSlice m hm (embed m hm O A) (embed m hm V B) x (direction i)) c‖ ≤
            n.factorial * ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
              ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ /
                (neighborhoodRadius d M / 4) ^ n := by
  have hρ := neighborhoodRadius_pos hd hM
  refine ⟨hρ, closedBall_subset_localityDomain hd hM hsep hbound, linearIndependent_direction,
    span_direction, fun i => ⟨direction_future i, norm_direction i⟩,
    RealAxisGluing.isOpen_collarDomain _, ?_, ?_⟩
  · intro z hz
    apply ball_subset_collarDomain
    have hz' : ‖z‖ ≤ neighborhoodRadius d M / 2 := by simpa using hz
    rw [mem_ball_zero_iff]
    linarith
  · intro x hx i A B
    exact ⟨gluedSlice_real m hm _ _ x (direction i),
      analyticOnNhd_neighborhood_slice m hm hd hM hsep hbound hx i A B,
      norm_local_gluedSlice_le m hm O V A B x (direction_future i),
      fun n c hc => norm_iteratedDeriv_neighborhood_slice_le m hm hd hM hsep hbound hx i A B n hc⟩

/-! ### Negative geometry control -/

/-- The point `((s⁻¹ - s) / 2, (s⁻¹ + s) / 2, 0, 0)`. For `s ≠ 0` it lies on the unit
spacelike hyperbola `η(y, y) = 1` (`hyperbola_square`); at `s = 0` Lean's `0⁻¹ = 0` makes it
the origin. Its coordinates are unbounded as `s → 0⁺`; `hyperbola_control` proves that
the region of these points is unbounded. -/
def hyperbolaPoint (s : ℝ) : MinkowskiSpace := ![(s⁻¹ - s) / 2, (s⁻¹ + s) / 2, 0, 0]

/-- The whole branch `{hyperbolaPoint s : s > 0}`: an unbounded region every point of which
has invariant square one from the origin. -/
def hyperbolaRegion : Set MinkowskiSpace := hyperbolaPoint '' Ioi 0

/-- Every hyperbola point with `s ≠ 0` has invariant square exactly one. -/
theorem hyperbola_square {s : ℝ} (hs : s ≠ 0) :
    lorentzInner (hyperbolaPoint s) (hyperbolaPoint s) = 1 := by
  rw [lorentzInner_apply]
  norm_num [hyperbolaPoint, Matrix.cons_val_two, Matrix.cons_val_three]
  field_simp
  ring

/-- Adding `s * e0` makes the same hyperbola point null. -/
theorem hyperbola_shift_null (s : ℝ) :
    lorentzInner (hyperbolaPoint s + s • timeDirection)
      (hyperbolaPoint s + s • timeDirection) = 0 := by
  rw [lorentzInner_apply]
  norm_num [hyperbolaPoint, timeDirection, Pi.single_apply, Matrix.cons_val_two,
    Matrix.cons_val_three, show (1 : Fin 4) ≠ 0 by decide, show (2 : Fin 4) ≠ 0 by decide,
    show (3 : Fin 4) ≠ 0 by decide]
  ring

theorem norm_timeDirection : ‖timeDirection‖ = 1 := by
  rw [← direction_zero]
  exact norm_direction 0

/-- For every `s > 0` the time shift `s • e0` is not in the actual locality domain. -/
theorem hyperbola_shift_not_mem {s : ℝ} (hs : 0 < s) :
    s • timeDirection ∉ localityDomain {0} hyperbolaRegion := by
  intro h
  change poincareActOnRegion (translationElement (s • timeDirection)) hyperbolaRegion ⊆
    causalComplement {0} at h
  rw [translationElement, translation_region] at h
  have hmem := h (mem_image_of_mem _ (mem_image_of_mem hyperbolaPoint (mem_Ioi.mpr hs)))
    0 (mem_singleton 0)
  rw [sub_zero, hyperbola_shift_null] at hmem
  exact lt_irrefl _ hmem

/-- Negative geometry control for `O = {0}` and the hyperbola branch `V`. Every invariant
square is exactly one (so the all-pairs separation hypothesis holds with `d = 1`) and the
origin lies in the actual domain, yet for every `s > 0` the time shift `s • e0` of
supremum norm `s` makes the point `hyperbolaPoint s` null, so that shift leaves the domain
and the origin is not interior to it. The coordinate bound is exactly what fails, and
`V` is unbounded. This limits inferring an open matching neighborhood from arbitrary-set
separation; it is not a counterexample to the actual correlations or to the original HK
assertion. -/
theorem hyperbola_control :
    (∀ y ∈ hyperbolaRegion, lorentzInner y y = 1) ∧
    (∀ x ∈ ({0} : Set MinkowskiSpace), ∀ y ∈ hyperbolaRegion,
        (1 : ℝ) ^ 2 ≤ lorentzInner (x - y) (x - y)) ∧
      (0 : MinkowskiSpace) ∈ localityDomain {0} hyperbolaRegion ∧
      (∀ s : ℝ, 0 < s → hyperbolaPoint s ∈ hyperbolaRegion ∧ ‖s • timeDirection‖ = s ∧
        lorentzInner (hyperbolaPoint s + s • timeDirection)
          (hyperbolaPoint s + s • timeDirection) = 0 ∧
        s • timeDirection ∉ localityDomain {0} hyperbolaRegion) ∧
      (0 : MinkowskiSpace) ∉ interior (localityDomain {0} hyperbolaRegion) ∧
      (¬ ∃ M : ℝ, ∀ x ∈ ({0} : Set MinkowskiSpace), ∀ y ∈ hyperbolaRegion, ‖y - x‖ ≤ M) ∧
      ¬ Bornology.IsBounded hyperbolaRegion := by
  have hsep : ∀ x ∈ ({0} : Set MinkowskiSpace), ∀ y ∈ hyperbolaRegion,
      (1 : ℝ) ^ 2 ≤ lorentzInner (x - y) (x - y) := by
    rintro x hx _ ⟨s, hs, rfl⟩
    rw [mem_singleton_iff.mp hx, zero_sub, lorentz_neg, hyperbola_square (ne_of_gt hs)]
    norm_num
  have hnot : (0 : MinkowskiSpace) ∉ interior (localityDomain {0} hyperbolaRegion) := by
    intro h0
    obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp (mem_interior_iff_mem_nhds.mp h0)
    apply hyperbola_shift_not_mem (half_pos hε)
    apply hball
    rw [mem_ball_zero_iff, norm_smul, norm_timeDirection, mul_one, Real.norm_eq_abs,
      abs_of_pos (half_pos hε)]
    linarith
  refine ⟨?_, hsep, ?_, fun s hs => ⟨mem_image_of_mem _ (mem_Ioi.mpr hs), ?_,
    hyperbola_shift_null s, hyperbola_shift_not_mem hs⟩, hnot, ?_, ?_⟩
  · rintro _ ⟨s, hs, rfl⟩
    exact hyperbola_square (ne_of_gt hs)
  · change poincareActOnRegion (translationElement 0) hyperbolaRegion ⊆ causalComplement {0}
    rw [translationElement, translation_region]
    rintro _ ⟨_, ⟨s, hs, rfl⟩, rfl⟩ x hx
    simp only [mem_singleton_iff.mp hx, add_zero, sub_zero]
    rw [hyperbola_square (ne_of_gt hs)]
    norm_num
  · rw [norm_smul, norm_timeDirection, mul_one, Real.norm_eq_abs, abs_of_pos hs]
  · rintro ⟨M, hM⟩
    apply hnot
    have hM' : ∀ x ∈ ({0} : Set MinkowskiSpace), ∀ y ∈ hyperbolaRegion, ‖y - x‖ ≤ max M 0 :=
      fun x hx y hy => (hM x hx y hy).trans (le_max_left _ _)
    exact mem_interior_iff_mem_nhds.mpr (Filter.mem_of_superset
      (ball_mem_nhds _ (neighborhoodRadius_pos one_pos (le_max_right M 0)))
      (ball_subset_localityDomain one_pos (le_max_right M 0) hsep hM'))
  · intro hb
    exact hnot (zero_mem_interior_localityDomain Bornology.isBounded_singleton hb one_pos hsep)

open FreeScalarLorentzFrameClustering in
/-- The predecessor's two obstruction points lie within supremum distance `5/4` of the
origin. -/
theorem obstruction_pair_bound : ∀ x ∈ ({0} : Set MinkowskiSpace), ∀ y ∈ obstructionRegion,
    ‖y - x‖ ≤ 5 / 4 := by
  rintro x hx y hy
  rw [mem_singleton_iff.mp hx, sub_zero]
  refine (pi_norm_le_iff_of_nonneg (by norm_num)).mpr (fun j => ?_)
  rw [Real.norm_eq_abs]
  rcases mem_insert_iff.mp hy with rfl | hy
  · fin_cases j <;> norm_num [obstructionPlus]
  · rw [mem_singleton_iff.mp hy]
    fin_cases j <;> norm_num [obstructionMinus]

open FreeScalarLorentzFrameClustering in
/-- The predecessor's bounded two-point geometry gets the explicit radius `1/36`, while it
still has no unit-timelike radius-one collar: the earned radius is local, not the invariant
distance. -/
theorem obstruction_neighborhood_control :
    neighborhoodRadius 1 (5 / 4) = 1 / 36 ∧
      closedBall (0 : MinkowskiSpace) (1 / 36) ⊆ localityDomain {0} obstructionRegion ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ (∀ t : ℝ, |t| < 1 → (0 : MinkowskiSpace) + t • u ∈
          localityDomain {0} obstructionRegion) := by
  have hr : neighborhoodRadius 1 (5 / 4) = 1 / 36 := by norm_num [neighborhoodRadius]
  refine ⟨hr, ?_, no_distance_to_collar_control.2.2⟩
  rw [← hr]
  exact closedBall_subset_localityDomain one_pos (by norm_num)
    no_distance_to_collar_control.2.1 obstruction_pair_bound

/-! ### Positive controls with genuine local observables -/

/-- The unit box and its spatial translate by eight units have all-pairs invariant
separation at least `5 ^ 2`. -/
theorem boxes_separation : ∀ x ∈ box, ∀ y ∈ rightBox,
    (5 : ℝ) ^ 2 ≤ lorentzInner (x - y) (x - y) := by
  rw [rightBox_image]
  rintro x hx _ ⟨z, hz, rfl⟩
  have hx0 := abs_lt.mp (hx 0)
  have hx1 := abs_lt.mp (hx 1)
  have hz0 := abs_lt.mp (hz 0)
  have hz1 := abs_lt.mp (hz 1)
  have htime2 : (x 0 - z 0) ^ 2 < 4 := by nlinarith
  have hspace : x 1 - (z 1 + 8) < -6 := by linarith
  have hspace2 : 36 < (x 1 - (z 1 + 8)) ^ 2 := by nlinarith
  rw [lorentz_square]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same, Pi.single_eq_of_ne (by decide :
    (0 : Fin 4) ≠ 1), Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 1),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 1), add_zero]
  nlinarith [sq_nonneg (x 2 - z 2), sq_nonneg (x 3 - z 3)]

/-- The same two boxes satisfy the coordinate bound with `M = 10`. -/
theorem boxes_pair_bound : ∀ x ∈ box, ∀ y ∈ rightBox, ‖y - x‖ ≤ 10 := by
  rw [rightBox_image]
  rintro x hx _ ⟨z, hz, rfl⟩
  refine (pi_norm_le_iff_of_nonneg (by norm_num)).mpr (fun j => ?_)
  have hs : |(Pi.single 1 8 : MinkowskiSpace) j| ≤ 8 := by
    rw [Pi.single_apply]
    split_ifs <;> norm_num
  have hs' := abs_le.mp hs
  have hxj := abs_lt.mp (hx j)
  have hzj := abs_lt.mp (hz j)
  rw [Real.norm_eq_abs, abs_le]
  change -10 ≤ z j + (Pi.single 1 8 : MinkowskiSpace) j - x j ∧
    z j + (Pi.single 1 8 : MinkowskiSpace) j - x j ≤ 10
  constructor <;> linarith [hs'.1, hs'.2, hxj.1, hxj.2, hzj.1, hzj.2]

/-- The explicit radius for the boxes: `min 1 (25 / 176) = 25 / 176`. -/
theorem neighborhoodRadius_boxes : neighborhoodRadius 5 10 = 25 / 176 := by
  norm_num [neighborhoodRadius]

/-- The earned bounded mode and its spatial translate: centered, positive variance and
nonscalar, in bounded separated regions satisfying the headline hypotheses. Their glued
slices in all four directions are analytic with the stated Cauchy data. No separated
cross covariance is asserted nonzero. -/
theorem local_pair_neighborhood_control :
    ∃ (A : regionAlgebra m hm box) (B : regionAlgebra m hm rightBox),
      vacuumState m hm (embed m hm box A) = 0 ∧
      vacuumState m hm (embed m hm rightBox B) = 0 ∧
      0 < (vacuumState m hm (star (embed m hm box A) * embed m hm box A)).re ∧
      0 < (vacuumState m hm (star (embed m hm rightBox B) * embed m hm rightBox B)).re ∧
      (∀ c : ℂ, (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      (∀ c : ℂ, (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      action m hm spaceElement (embed m hm box A) = embed m hm rightBox B ∧
      closedBall (0 : MinkowskiSpace) (25 / 176) ⊆ localityDomain box rightBox ∧
      (0 : MinkowskiSpace) ∈ interior (localityDomain box rightBox) ∧
      ∀ i : Fin 4,
        AnalyticOnNhd ℂ
          (gluedSlice m hm (embed m hm box A) (embed m hm rightBox B) 0 (direction i))
          (RealAxisGluing.collarDomain (3 * (25 / 176) / 4)) ∧
        ∀ n : ℕ, ‖iteratedDeriv n
            (gluedSlice m hm (embed m hm box A) (embed m hm rightBox B) 0 (direction i)) 0‖ ≤
          n.factorial * ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
            ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ / (25 / 176 / 4) ^ n := by
  obtain ⟨A, B, hA0, hB0, hAp, hBp, hAn, hBn, htr, _⟩ :=
    FreeScalarLocalityBoundaryMatching.local_pair_control m hm
  obtain ⟨_, hball, _, _, _, _, _, hdata⟩ := locality_neighborhood_directional_data m hm
    (by norm_num : (0 : ℝ) < 5) (by norm_num : (0 : ℝ) ≤ 10) boxes_separation boxes_pair_bound
  rw [neighborhoodRadius_boxes] at hball hdata
  have h0 : (0 : MinkowskiSpace) ∈ closedBall (0 : MinkowskiSpace) (25 / 176 / 4) :=
    mem_closedBall_self (by norm_num)
  have hc0 : (0 : ℂ) ∈ closedBall (0 : ℂ) (25 / 176 / 4) := mem_closedBall_self (by norm_num)
  refine ⟨A, B, hA0, hB0, hAp, hBp, hAn, hBn, htr, hball,
    zero_mem_interior_localityDomain box_bounded rightBox_bounded (by norm_num : (0 : ℝ) < 5)
      boxes_separation, fun i => ?_⟩
  obtain ⟨_, han, _, hcauchy⟩ := hdata 0 h0 i A B
  exact ⟨han, fun n => hcauchy n 0 hc0⟩

#check locality_neighborhood_directional_data
#check zero_mem_interior_localityDomain
#check hyperbola_control
#check local_pair_neighborhood_control
example : neighborhoodRadius 5 10 = 25 / 176 := neighborhoodRadius_boxes
example : neighborhoodRadius 1 0 = 1 / 16 := by norm_num [neighborhoodRadius]
example : FutureTimelike (direction 3) ∧ ‖direction 3‖ = 1 :=
  ⟨direction_future 3, norm_direction 3⟩
example : lorentzInner (hyperbolaPoint 2) (hyperbolaPoint 2) = 1 := hyperbola_square two_ne_zero
example : (1 / 2 : ℝ) • timeDirection ∉ localityDomain {0} hyperbolaRegion :=
  hyperbola_shift_not_mem (by norm_num)
example : lorentzInner (direction 1) (direction 1) = -3 / 4 := by
  norm_num [lorentzInner_apply, direction, Matrix.cons_val_two, Matrix.cons_val_three]
example : lorentzInner (direction 0) (direction 0) = -1 := by
  norm_num [lorentzInner_apply, direction, Matrix.cons_val_two, Matrix.cons_val_three]
example : neighborhoodRadius 1 (5 / 4) = 1 / 36 := obstruction_neighborhood_control.1

assert_pure_kernel neighborhoodRadius
assert_pure_kernel neighborhoodRadius_pos
assert_pure_kernel neighborhoodRadius_le_one
assert_pure_kernel neighborhoodRadius_mul_le
assert_pure_kernel abs_coord_mul_le
assert_pure_kernel abs_lorentzInner_le
assert_pure_kernel lorentz_add_expand
assert_pure_kernel lorentz_add_lower
assert_pure_kernel lorentz_sub_comm
assert_pure_kernel half_separation_of_mem_closedBall
assert_pure_kernel closedBall_subset_localityDomain
assert_pure_kernel ball_subset_localityDomain
assert_pure_kernel exists_pair_bound
assert_pure_kernel zero_mem_interior_localityDomain
assert_pure_kernel direction
assert_pure_kernel direction_zero
assert_pure_kernel linearIndependent_direction
assert_pure_kernel span_direction
assert_pure_kernel direction_time
assert_pure_kernel norm_spatial_direction_sq
assert_pure_kernel direction_future
assert_pure_kernel norm_direction
assert_pure_kernel slice_mem_localityDomain
assert_pure_kernel ball_subset_collarDomain
assert_pure_kernel closedBall_subset_collarDomain
assert_pure_kernel analyticOnNhd_neighborhood_slice
assert_pure_kernel norm_local_gluedSlice_le
assert_pure_kernel norm_iteratedDeriv_neighborhood_slice_le
assert_pure_kernel hasSum_directional_taylor
assert_pure_kernel locality_neighborhood_directional_data
assert_pure_kernel hyperbolaPoint
assert_pure_kernel hyperbolaRegion
assert_pure_kernel hyperbola_square
assert_pure_kernel hyperbola_shift_null
assert_pure_kernel norm_timeDirection
assert_pure_kernel hyperbola_shift_not_mem
assert_pure_kernel hyperbola_control
assert_pure_kernel obstruction_pair_bound
assert_pure_kernel obstruction_neighborhood_control
assert_pure_kernel boxes_separation
assert_pure_kernel boxes_pair_bound
assert_pure_kernel neighborhoodRadius_boxes
assert_pure_kernel local_pair_neighborhood_control
#print axioms locality_neighborhood_directional_data
#print axioms closedBall_subset_localityDomain
#print axioms zero_mem_interior_localityDomain
#print axioms lorentz_add_lower
#print axioms linearIndependent_direction
#print axioms norm_iteratedDeriv_neighborhood_slice_le
#print axioms hasSum_directional_taylor
#print axioms hyperbola_control
#print axioms obstruction_neighborhood_control
#print axioms local_pair_neighborhood_control

end PhysProof.FreeScalarLocalityNeighborhood
