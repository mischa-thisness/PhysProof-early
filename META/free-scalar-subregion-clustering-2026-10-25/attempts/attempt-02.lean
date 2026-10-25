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
    norm_num [lorentzInner_apply, x, y, Pi.single_apply, Fin.ext_iff]

variable (m : ℝ) (hm : 0 < m)

/-- Definitional compatibility: both embeddings are the existing inclusion of the
same bounded operator. This identity supplies no decay assumption. -/
theorem embed_inclusion {O V : Set MinkowskiSpace} (hOV : O ⊆ V)
    (A : regionAlgebra m hm O) :
    embed m hm V (inclusion m hm hOV A) = embed m hm O A := by
  apply Subtype.ext
  rfl

/-- The inclusion retains the very same operator, hence its operator norm. -/
theorem norm_inclusion {O V : Set MinkowskiSpace} (hOV : O ⊆ V)
    (A : regionAlgebra m hm O) :
    ‖(inclusion m hm hOV A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := rfl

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
  rw [norm_transform, norm_transform, norm_translate]
  exact frameCovariance_le_exp m hm g a b L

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
  simp only [actualCovariance, embed_inclusion, norm_inclusion] at hp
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
  have hA : vacuumState m hm (embed m hm (modeRegion m hm) A) = 0 := by
    simp [A, c, map_sub, map_smul]
  have hoff : inner ℂ (segalField v Ω)
      ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω) ≠ 0 := by
    have he : (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω =
        ((segalUnitaryGroup v).U t).toClm Ω - c • Ω := rfl
    rw [he, inner_sub_right, inner_smul_right, segalField_vacuum_inner_zero, mul_zero, sub_zero]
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
    exact (inner_smul_right _ _ _).trans (by rw [segalField_vacuum_inner_zero, mul_zero])

#check subregion_distance_le
#check center_bound_negative_control
#check uniform_subregion_bound
#check mode_observable_control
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
#print axioms subregion_distance_le
#print axioms center_bound_negative_control
#print axioms subregion_distance_bound
#print axioms uniform_subregion_bound
#print axioms mode_observable_control

end PhysProof.FreeScalarSubregionClustering
