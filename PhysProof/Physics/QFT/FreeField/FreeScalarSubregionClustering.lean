import PhysProof.Physics.QFT.FreeField.FreeScalarInvariantDistanceClustering

/-!
# Uniform clustering for nonempty subregions of the actual box family

Arbitrary nonempty subregions need not contain the box centers. Their points
still give `d ≤ L + 4`, and actual isotony transports their observables into the
proved parent algebras. The fixed constant is `exp (16 * pi * m)` for this family.
The original arbitrary-region HK predicate and all old sources remain unchanged.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FreeScalarSubregionClustering
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarCompactLocalMode
open FreeScalarLocalityBoundaryMatching FreeScalarSpatialExponentialClustering
open FreeScalarLorentzFrameClustering FreeScalarInvariantDistanceClustering

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

/-- An upper Lorentz-square bound for every parent-box pair; the time square only decreases it. -/
theorem box_pair_upper {L : ℝ} (hL : 0 ≤ L) {x y : MinkowskiSpace}
    (hx : x ∈ box) (hy : y ∈ translatedBox L) :
    lorentzInner (x - y) (x - y) ≤ (L + 2) ^ 2 + 8 := by
  rw [translatedBox_image] at hy
  obtain ⟨z, hz, rfl⟩ := hy
  have hx1 := abs_lt.mp (hx 1)
  have hz1 := abs_lt.mp (hz 1)
  have h1 : |x 1 - (z 1 + L)| < L + 2 := by rw [abs_lt]; constructor <;> linarith
  have h1sq : (x 1 - (z 1 + L)) ^ 2 < (L + 2) ^ 2 := by
    simpa only [sq_abs] using
      (sq_lt_sq₀ (abs_nonneg _) (by linarith : 0 ≤ L + 2)).mpr h1
  have hs (i : Fin 4) : (x i - z i) ^ 2 < (2 : ℝ) ^ 2 := by
    have hxi := abs_lt.mp (hx i)
    have hzi := abs_lt.mp (hz i)
    have ht : |x i - z i| < 2 := by rw [abs_lt]; constructor <;> linarith
    simpa only [sq_abs] using
      (sq_lt_sq₀ (abs_nonneg _) (by norm_num : (0 : ℝ) ≤ 2)).mpr ht
  rw [lorentz_square]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same,
    Pi.single_eq_of_ne (by decide : (0 : Fin 4) ≠ 1),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 1),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 1), add_zero]
  nlinarith [hs 2, hs 3, sq_nonneg (x 0 - z 0)]

theorem frame_pair_upper (g : PoincareCover) {L : ℝ} (hL : 0 ≤ L) :
    ∀ x ∈ poincareActOnRegion g box, ∀ y ∈ poincareActOnRegion g (translatedBox L),
      lorentzInner (x - y) (x - y) ≤ (L + 2) ^ 2 + 8 := by
  rw [region_eq_image, region_eq_image]
  rintro _ ⟨x, hx, rfl⟩ _ ⟨y, hy, rfl⟩
  rw [pointAction_square]
  exact box_pair_upper hL hx hy

/-- Any pair of points in the nonempty subregions bounds their distance parameter.
No membership of the parent centers is assumed. -/
theorem subregion_distance_le (g : PoincareCover) {L d : ℝ} (hL : 0 ≤ L)
    {O V : Set MinkowskiSpace} (hO : O ⊆ poincareActOnRegion g box)
    (hV : V ⊆ poincareActOnRegion g (translatedBox L))
    (hneO : O.Nonempty) (hneV : V.Nonempty) (hd : 0 < d)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y)) : d ≤ L + 4 := by
  obtain ⟨x, hx⟩ := hneO
  obtain ⟨y, hy⟩ := hneV
  have hu := frame_pair_upper g hL x (hO hx) y (hV hy)
  have hl := hsep x hx y hy
  nlinarith

/-- Every pair of subregions inherits actual boundedness, spacelike separation
and a positive admissible distance when the parent translation is larger than four. -/
theorem subregion_geometry (g : PoincareCover) {L : ℝ} (hL : 4 < L)
    {O V : Set MinkowskiSpace} (hO : O ⊆ poincareActOnRegion g box)
    (hV : V ⊆ poincareActOnRegion g (translatedBox L)) :
    Bornology.IsBounded O ∧ Bornology.IsBounded V ∧
      V ⊆ causalComplement O ∧ 0 < L - 4 ∧
      ∀ x ∈ O, ∀ y ∈ V, (L - 4) ^ 2 ≤ lorentzInner (x - y) (x - y) := by
  obtain ⟨hbO, hbV, _, _, hsp⟩ := region_geometry g hL
  refine ⟨hbO.subset hO, hbV.subset hV, ?_, (positive_distance_control g hL).1, ?_⟩
  · intro y hy x hx
    exact hsp (hV hy) x (hO hx)
  · intro x hx y hy
    exact (positive_distance_control g hL).2 x (hO hx) y (hV hy)

/-- Small nonempty subregions need not obey the parent-center bound `d ≤ L`.
At `L=0`, the spatial points -3/4 and 3/4 have distance 3/2 inside the unit box. -/
theorem center_bound_negative_control :
    ∃ O V : Set MinkowskiSpace, O.Nonempty ∧ V.Nonempty ∧ O ⊆ box ∧
      V ⊆ translatedBox 0 ∧
      (∀ x ∈ O, ∀ y ∈ V, (3 / 2 : ℝ) ^ 2 ≤ lorentzInner (x - y) (x - y)) ∧
      ¬ (3 / 2 : ℝ) ≤ 0 := by
  let x : MinkowskiSpace := Pi.single 1 (-3 / 4)
  let y : MinkowskiSpace := Pi.single 1 (3 / 4)
  have hx : x ∈ box := by
    intro i
    by_cases hi : i = 1 <;> norm_num [x, Pi.single_apply, hi]
  have hy : y ∈ box := by
    intro i
    by_cases hi : i = 1 <;> norm_num [y, Pi.single_apply, hi]
  refine ⟨{x}, {y}, singleton_nonempty _, singleton_nonempty _, ?_, ?_, ?_, by norm_num⟩
  · simpa only [singleton_subset_iff] using hx
  · rw [translatedBox_image]
    simp only [Pi.single_zero, add_zero, singleton_subset_iff]
    exact ⟨y, hy, rfl⟩
  · intro a ha b hb
    rw [mem_singleton_iff] at ha hb
    subst a; subst b
    rw [lorentz_square]
    simp only [x, y, Pi.sub_apply, Pi.single_eq_same,
      Pi.single_eq_of_ne (by decide : (0 : Fin 4) ≠ 1),
      Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 1),
      Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 1)]
    norm_num

private theorem inclusion_comp_generic {B : Type*} [CStarAlgebra B]
    {S T U : StarSubalgebra ℂ B} (hST : S ≤ T) (hTU : T ≤ U) (hSU : S ≤ U) (A : S) :
    StarSubalgebra.inclusion hTU (StarSubalgebra.inclusion hST A) =
      StarSubalgebra.inclusion hSU A := rfl

private theorem inclusion_value_generic {B : Type*} [CStarAlgebra B]
    {S T : StarSubalgebra ℂ B} (hST : S ≤ T) (A : S) :
    (StarSubalgebra.inclusion hST A : B) = A := rfl

variable (m : ℝ) (hm : 0 < m)

/-- Definitional compatibility: both embeddings are the existing inclusion of the
same bounded operator. This identity supplies no decay assumption. -/
theorem embed_inclusion {O V : Set MinkowskiSpace} (hOV : O ⊆ V)
    (A : regionAlgebra m hm O) :
    embed m hm V (inclusion m hm hOV A) = embed m hm O A :=
  inclusion_comp_generic _ _ _ A

/-- The inclusion retains the very same operator, hence its operator norm. -/
theorem norm_inclusion {O V : Set MinkowskiSpace} (hOV : O ⊆ V)
    (A : regionAlgebra m hm O) :
    ‖(inclusion m hm hOV A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  have he : (inclusion m hm hOV A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) =
      (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) :=
    inclusion_value_generic _ A
  exact congrArg norm he

/-- Actual connected vacuum covariance for arbitrary local regions and operators. -/
def localCovariance (O V : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) : ℂ :=
  vacuumState m hm (embed m hm O A * embed m hm V B) -
    vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B)

/-- The existing parent estimate covers every operator by actual transport surjectivity. -/
theorem parent_covariance_bound (g : PoincareCover) (L : ℝ)
    (A : regionAlgebra m hm (poincareActOnRegion g box))
    (B : regionAlgebra m hm (poincareActOnRegion g (translatedBox L))) :
    ‖actualCovariance m hm g L A B‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * L) := by
  obtain ⟨a, rfl⟩ := transform_surjective m hm g box A
  obtain ⟨b, rfl⟩ := transform_surjective m hm g (translatedBox L) B
  obtain ⟨b, rfl⟩ := translate_surjective m hm L b
  change ‖frameCovariance m hm g a b L‖ ≤ _
  calc
    _ ≤ ‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * L) :=
      frameCovariance_le_exp m hm g a b L
    _ = _ := by rw [norm_transform, norm_transform, norm_translate]

/-- Every actual local observable in any nonempty fixed-box subregion satisfies
the distance estimate; the constant does not depend on the subregion shapes. -/
theorem subregion_distance_bound (g : PoincareCover) {L d : ℝ} (hL : 0 ≤ L)
    {O V : Set MinkowskiSpace} (hO : O ⊆ poincareActOnRegion g box)
    (hV : V ⊆ poincareActOnRegion g (translatedBox L))
    (hneO : O.Nonempty) (hneV : V.Nonempty) (hd : 0 < d)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    ‖localCovariance m hm O V A B‖ ≤ Real.exp (16 * Real.pi * m) *
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * d) := by
  have hp := parent_covariance_bound m hm g L
    (inclusion m hm hO A) (inclusion m hm hV B)
  simp only [actualCovariance, embed_inclusion,
    norm_inclusion m hm hO A, norm_inclusion m hm hV B] at hp
  change ‖localCovariance m hm O V A B‖ ≤ _ at hp
  have hdist := subregion_distance_le g hL hO hV hneO hneV hd hsep
  have hexp : Real.exp (-(2 * Real.pi * m) * L) ≤
      Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * d) := by
    rw [← Real.exp_add]
    apply Real.exp_le_exp.mpr
    have hr : 0 < 2 * Real.pi * m := by positivity
    nlinarith
  have he : Real.exp ((2 * Real.pi * m) * 4) * Real.exp ((2 * Real.pi * m) * 4) =
      Real.exp (16 * Real.pi * m) := by
    rw [← Real.exp_add]
    congr 1
    ring
  calc
    _ ≤ _ := hp
    _ ≤ ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp ((2 * Real.pi * m) * 4) *
          (Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * d)) :=
      mul_le_mul_of_nonneg_left hexp (by positivity)
    _ = (Real.exp ((2 * Real.pi * m) * 4) * Real.exp ((2 * Real.pi * m) * 4)) *
        ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          Real.exp (-(2 * Real.pi * m) * d) := by ring
    _ = _ := by rw [he]

/-- One constant precedes all frames, parent separations, nonempty subregions,
operators and admissible positive distances. -/
theorem uniform_subregion_bound :
    ∃ C : ℝ, 0 < C ∧ C = Real.exp (16 * Real.pi * m) ∧
      ∀ (g : PoincareCover) (L : ℝ), 0 ≤ L →
      ∀ O V : Set MinkowskiSpace, O ⊆ poincareActOnRegion g box →
        V ⊆ poincareActOnRegion g (translatedBox L) → O.Nonempty → V.Nonempty →
      ∀ (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) (d : ℝ), 0 < d →
        (∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y)) →
        ‖localCovariance m hm O V A B‖ ≤ C *
          ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
            Real.exp (-(2 * Real.pi * m) * d) := by
  exact ⟨Real.exp (16 * Real.pi * m), Real.exp_pos _, rfl,
    fun g L hL O V hO hV hnO hnV A B d hd hs =>
      subregion_distance_bound m hm g hL hO hV hnO hnV hd hs A B⟩

/-- The actual image of the already constructed compact cosine test's nonzero support. -/
def modeRegion : Set MinkowskiSpace :=
  WithLp.ofLp '' Function.support (test (massShellEmbed m hm 0))

theorem modeRegion_subset_box : modeRegion m hm ⊆ box := by
  rintro _ ⟨x, hx, rfl⟩
  exact test_support _ hx

theorem modeRegion_nonempty : (modeRegion m hm).Nonempty := by
  refine ⟨WithLp.ofLp (0 : PauliJordan.Position), 0, ?_, rfl⟩
  simp only [Function.mem_support, test_zero, ne_eq, one_ne_zero, not_false_eq_true]

theorem modeRegion_bounded : Bornology.IsBounded (modeRegion m hm) :=
  box_bounded.subset (modeRegion_subset_box m hm)

/-- Definitional support-image inclusion, used to localize the genuine existing test. -/
theorem mode_test_support : Function.support (test (massShellEmbed m hm 0)) ⊆
    WithLp.ofLp ⁻¹' modeRegion m hm := by
  intro x hx
  exact mem_image_of_mem _ hx

/-- The same genuine nonzero shell mode yields a positive-variance local observable
in its own support region. -/
theorem mode_observable_control :
    ∃ A : regionAlgebra m hm (modeRegion m hm),
      vacuumState m hm (embed m hm (modeRegion m hm) A) = 0 ∧
      0 < (vacuumState m hm
        (star (embed m hm (modeRegion m hm) A) * embed m hm (modeRegion m hm) A)).re ∧
      ∀ c : ℂ, (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm) := by
  let f := test (massShellEmbed m hm 0)
  let v := massShellRestriction m hm f
  let Ω := vacuum (OneParticleSpace m hm)
  obtain ⟨t, _, _, ht⟩ := segalUnitaryGroup_offDiagonal_control v (massShell_test_ne_zero m hm)
  let U : regionAlgebra m hm (modeRegion m hm) :=
    ⟨((segalUnitaryGroup v).U t).toClm,
      FreeScalarLocalAlgebras.generator_mem m hm _ f (mode_test_support m hm) t⟩
  let c := vacuumState m hm (embed m hm (modeRegion m hm) U)
  let A : regionAlgebra m hm (modeRegion m hm) := U - c • 1
  have hemb : embed m hm (modeRegion m hm) A = embed m hm (modeRegion m hm) U - c • 1 := by
    apply Subtype.ext; rfl
  have hA : vacuumState m hm (embed m hm (modeRegion m hm) A) = 0 := by
    rw [hemb, map_sub, (vacuumState m hm).map_smul, vacuumState_one,
      smul_eq_mul, mul_one, sub_self]
  have h0 : inner ℂ (segalField v Ω) Ω = 0 := segalField_vacuum_inner_zero v
  have hoff : inner ℂ (segalField v Ω)
      ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω) ≠ 0 := by
    have he : (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω =
        ((segalUnitaryGroup v).U t).toClm Ω - c • Ω := rfl
    rw [he, inner_sub_right, inner_smul_right, h0, mul_zero, sub_zero]
    exact ht
  have hne : (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω ≠ 0 := by
    intro h
    exact hoff (by rw [h]; exact inner_zero_right _)
  refine ⟨A, hA, ?_, ?_⟩
  · rw [vacuumState_star_mul, Complex.ofReal_re, embed_coe]
    exact sq_pos_of_pos (norm_pos_iff.mpr hne)
  · intro d hd
    apply hoff
    rw [hd, ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply]
    exact (inner_smul_right _ _ _).trans (by rw [h0, mul_zero])

/-- The support region is genuinely smaller than the box: the point `(0,3/4,3/4,0)`
is in the box but outside the Euclidean unit ball supporting the test. -/
theorem modeRegion_ssubset_box : modeRegion m hm ⊂ box := by
  apply Set.ssubset_iff_subset_ne.mpr
  refine ⟨modeRegion_subset_box m hm, ?_⟩
  let v : MinkowskiSpace := ![0, 3 / 4, 3 / 4, 0]
  let y : PauliJordan.Position := WithLp.toLp 2 v
  have hv : v ∈ box := by
    intro i
    fin_cases i <;> norm_num [v]
  have hn : ‖y‖ ^ 2 = (9 / 8 : ℝ) := by
    rw [EuclideanSpace.real_norm_sq_eq]
    norm_num [y, v, Fin.sum_univ_succ]
  intro heq
  have hv' : v ∈ modeRegion m hm := heq.symm ▸ hv
  obtain ⟨x, hx, hxy⟩ := hv'
  have hxy' : x = y := by
    have hh := congrArg (WithLp.toLp 2) hxy
    simpa only [WithLp.toLp_ofLp] using hh
  subst x
  have hb : y ∈ Function.support bump := (mul_ne_zero_iff.mp hx).1
  rw [bump.support_eq] at hb
  have hlt : ‖y‖ < 1 := by
    simpa [bump, Metric.mem_ball, dist_zero_right] using hb
  nlinarith [norm_nonneg y]

/-- The actual spatially translated support region. -/
def translatedMode (L : ℝ) : Set MinkowskiSpace :=
  poincareActOnRegion (spatialElement L) (modeRegion m hm)

theorem translatedMode_subset (L : ℝ) : translatedMode m hm L ⊆ translatedBox L :=
  image_mono (modeRegion_subset_box m hm)

theorem translatedMode_nonempty (L : ℝ) : (translatedMode m hm L).Nonempty :=
  (modeRegion_nonempty m hm).image _

/-- The actual star correlation of the support-localized observable under the public action. -/
def modeCorrelation (g : PoincareCover)
    (C : regionAlgebra m hm (modeRegion m hm)) (L : ℝ) : ℂ :=
  vacuumState m hm (star (action m hm g (embed m hm (modeRegion m hm) C)) *
    action m hm g (action m hm (spatialElement L) (embed m hm (modeRegion m hm) C)))

/-- Embedding compatibility identifies the actual coefficient with the box coefficient. -/
theorem modeCorrelation_eq (g : PoincareCover)
    (C : regionAlgebra m hm (modeRegion m hm)) (L : ℝ) :
    modeCorrelation m hm g C L = frameStarCorrelation m hm g
      (inclusion m hm (modeRegion_subset_box m hm) C) L := by
  simp only [modeCorrelation, frameStarCorrelation, embed_inclusion]

theorem modeCorrelation_zero (g : PoincareCover)
    (C : regionAlgebra m hm (modeRegion m hm)) :
    modeCorrelation m hm g C 0 = vacuumState m hm
      (star (embed m hm (modeRegion m hm) C) * embed m hm (modeRegion m hm) C) := by
  rw [modeCorrelation_eq, frameStarCorrelation_eq, starCorrelation_zero, embed_inclusion]

/-- The distance estimate applies to actual support regions and translated operators. -/
theorem modeCorrelation_distance_bound (g : PoincareCover)
    (C : regionAlgebra m hm (modeRegion m hm))
    (hC : vacuumState m hm (embed m hm (modeRegion m hm) C) = 0)
    {L d : ℝ} (hL : 0 ≤ L) (hd : 0 < d)
    (hsep : ∀ x ∈ poincareActOnRegion g (modeRegion m hm),
      ∀ y ∈ poincareActOnRegion g (translatedMode m hm L),
        d ^ 2 ≤ lorentzInner (x - y) (x - y)) :
    ‖modeCorrelation m hm g C L‖ ≤ Real.exp (16 * Real.pi * m) *
      ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ^ 2 *
        Real.exp (-(2 * Real.pi * m) * d) := by
  have hO : poincareActOnRegion g (modeRegion m hm) ⊆ poincareActOnRegion g box :=
    image_mono (modeRegion_subset_box m hm)
  have hV : poincareActOnRegion g (translatedMode m hm L) ⊆
      poincareActOnRegion g (translatedBox L) := image_mono (translatedMode_subset m hm L)
  let A := transform m hm g (modeRegion m hm) (star C)
  let B := transform m hm g (translatedMode m hm L)
    (transform m hm (spatialElement L) (modeRegion m hm) C)
  have hb := subregion_distance_bound m hm g hL hO hV
    ((modeRegion_nonempty m hm).image _) ((translatedMode_nonempty m hm L).image _) hd hsep A B
  have hEA : embed m hm _ A =
      star (action m hm g (embed m hm (modeRegion m hm) C)) := by
    dsimp only [A]
    rw [embed_transform, map_star, map_star]
  have hET : embed m hm (translatedMode m hm L)
      (transform m hm (spatialElement L) (modeRegion m hm) C) =
      action m hm (spatialElement L) (embed m hm (modeRegion m hm) C) :=
    embed_transform m hm (spatialElement L) (modeRegion m hm) C
  have hEB : embed m hm _ B = action m hm g
      (action m hm (spatialElement L) (embed m hm (modeRegion m hm) C)) :=
    (embed_transform m hm g (translatedMode m hm L)
      (transform m hm (spatialElement L) (modeRegion m hm) C)).trans
        (congrArg (action m hm g) hET)
  have he : localCovariance m hm _ _ A B = modeCorrelation m hm g C L := by
    simp only [localCovariance, modeCorrelation, hEA, hEB, vacuumState_invariant,
      hC, mul_zero, sub_zero]
  rw [he] at hb
  dsimp only [A, B] at hb
  rw [norm_transform m hm g (modeRegion m hm) (star C),
    norm_transform m hm g (translatedMode m hm L)
      (transform m hm (spatialElement L) (modeRegion m hm) C),
    norm_transform m hm (spatialElement L) (modeRegion m hm) C] at hb
  have hstar : ‖((star C : regionAlgebra m hm (modeRegion m hm)) :
      ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
    change ‖star (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ = _
    exact norm_star _
  rw [hstar] at hb
  simpa only [pow_two, mul_assoc] using hb

theorem modeCorrelation_tendsto_zero (g : PoincareCover)
    (C : regionAlgebra m hm (modeRegion m hm))
    (hC : vacuumState m hm (embed m hm (modeRegion m hm) C) = 0) :
    Tendsto (modeCorrelation m hm g C) atTop (𝓝 0) := by
  let D := inclusion m hm (modeRegion_subset_box m hm) C
  have hD : vacuumState m hm (embed m hm box D) = 0 := by
    dsimp only [D]
    rw [embed_inclusion, hC]
  apply (covariance_tendsto_zero m hm (star D) D).congr
  intro L
  rw [covariance_star_eq m hm D hD, ← frameStarCorrelation_eq m hm g D]
  exact (modeCorrelation_eq m hm g C L).symm

/-- The support-region family is nonempty and has positive admissible distance at every `L > 4`. -/
theorem mode_family_geometry (g : PoincareCover) {L : ℝ} (hL : 4 < L) :
    (poincareActOnRegion g (modeRegion m hm)).Nonempty ∧
      (poincareActOnRegion g (translatedMode m hm L)).Nonempty ∧
      Bornology.IsBounded (poincareActOnRegion g (modeRegion m hm)) ∧
      Bornology.IsBounded (poincareActOnRegion g (translatedMode m hm L)) ∧
      poincareActOnRegion g (translatedMode m hm L) ⊆
        causalComplement (poincareActOnRegion g (modeRegion m hm)) ∧
      0 < L - 4 ∧
      ∀ x ∈ poincareActOnRegion g (modeRegion m hm),
      ∀ y ∈ poincareActOnRegion g (translatedMode m hm L),
        (L - 4) ^ 2 ≤ lorentzInner (x - y) (x - y) := by
  exact ⟨(modeRegion_nonempty m hm).image _, (translatedMode_nonempty m hm L).image _,
    subregion_geometry g hL (image_mono (modeRegion_subset_box m hm))
      (image_mono (translatedMode_subset m hm L))⟩

/-- A genuine nonscalar support-localized observable has nonzero correlation at zero
and tends to zero at infinity, with the new distance bound for its actual region pair. -/
theorem nontrivial_subregion_control :
    ∃ C : regionAlgebra m hm (modeRegion m hm),
      vacuumState m hm (embed m hm (modeRegion m hm) C) = 0 ∧
      (∀ c : ℂ, (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      ∀ g : PoincareCover,
        0 < (modeCorrelation m hm g C 0).re ∧ modeCorrelation m hm g C 0 ≠ 0 ∧
        (∀ L d : ℝ, 0 ≤ L → 0 < d →
          (∀ x ∈ poincareActOnRegion g (modeRegion m hm),
            ∀ y ∈ poincareActOnRegion g (translatedMode m hm L),
              d ^ 2 ≤ lorentzInner (x - y) (x - y)) →
          ‖modeCorrelation m hm g C L‖ ≤ Real.exp (16 * Real.pi * m) *
            ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ^ 2 *
              Real.exp (-(2 * Real.pi * m) * d)) ∧
        Tendsto (modeCorrelation m hm g C) atTop (𝓝 0) := by
  obtain ⟨C, hC, hp, hn⟩ := mode_observable_control m hm
  refine ⟨C, hC, hn, fun g => ⟨?_, ?_, ?_, modeCorrelation_tendsto_zero m hm g C hC⟩⟩
  · simpa only [modeCorrelation_zero] using hp
  · intro hz
    have hpos : 0 < (modeCorrelation m hm g C 0).re := by
      simpa only [modeCorrelation_zero] using hp
    rw [hz, Complex.zero_re] at hpos
    exact (lt_irrefl 0) hpos
  · intro L d hL hd hs
    exact modeCorrelation_distance_bound m hm g C hC hL hd hs

example (g : PoincareCover) :
    (poincareActOnRegion g (modeRegion m hm)).Nonempty ∧
      (poincareActOnRegion g (translatedMode m hm 5)).Nonempty := by
  have h := mode_family_geometry m hm g (by norm_num : (4 : ℝ) < 5)
  exact ⟨h.1, h.2.1⟩

#check modeRegion_ssubset_box
#check nontrivial_subregion_control
#check subregion_distance_le
#check center_bound_negative_control
#check uniform_subregion_bound
#check mode_observable_control
assert_pure_kernel inclusion_comp_generic
assert_pure_kernel inclusion_value_generic
assert_pure_kernel box_pair_upper
assert_pure_kernel frame_pair_upper
assert_pure_kernel subregion_distance_le
assert_pure_kernel subregion_geometry
assert_pure_kernel center_bound_negative_control
assert_pure_kernel embed_inclusion
assert_pure_kernel norm_inclusion
assert_pure_kernel localCovariance
assert_pure_kernel parent_covariance_bound
assert_pure_kernel subregion_distance_bound
assert_pure_kernel uniform_subregion_bound
assert_pure_kernel modeRegion
assert_pure_kernel modeRegion_subset_box
assert_pure_kernel modeRegion_nonempty
assert_pure_kernel modeRegion_bounded
assert_pure_kernel mode_test_support
assert_pure_kernel mode_observable_control
assert_pure_kernel modeRegion_ssubset_box
assert_pure_kernel translatedMode
assert_pure_kernel translatedMode_subset
assert_pure_kernel translatedMode_nonempty
assert_pure_kernel modeCorrelation
assert_pure_kernel modeCorrelation_eq
assert_pure_kernel modeCorrelation_zero
assert_pure_kernel modeCorrelation_distance_bound
assert_pure_kernel modeCorrelation_tendsto_zero
assert_pure_kernel mode_family_geometry
assert_pure_kernel nontrivial_subregion_control
#print axioms subregion_distance_le
#print axioms center_bound_negative_control
#print axioms subregion_distance_bound
#print axioms uniform_subregion_bound
#print axioms mode_observable_control

#print axioms modeRegion_ssubset_box
#print axioms mode_family_geometry
#print axioms nontrivial_subregion_control

end PhysProof.FreeScalarSubregionClustering
