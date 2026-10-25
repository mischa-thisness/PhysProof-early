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

assert_pure_kernel box_pair_upper
assert_pure_kernel subregion_distance_le
assert_pure_kernel center_bound_negative_control
assert_pure_kernel embed_inclusion
assert_pure_kernel norm_inclusion
assert_pure_kernel localCovariance
end PhysProof.FreeScalarSubregionClustering
