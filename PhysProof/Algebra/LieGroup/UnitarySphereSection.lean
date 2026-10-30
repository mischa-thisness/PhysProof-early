import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Normed.Group.BallSphere
import Mathlib.Topology.Instances.Matrix
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Continuous special-unitary sections over punctured spheres

The first-column map from SU(m) to the complex unit sphere admits two explicit
continuous sections when m ≥ 2. These sections supply the matrix part of the
inductive proof of simple connectivity of the special-unitary groups.

The construction is a complex rank-one reflection followed by a determinant
correction on the second column. All algebraic and topological results below
are proved from Mathlib's matrix and Euclidean-space definitions.
-/

noncomputable section

open Matrix Complex
open scoped ComplexConjugate InnerProductSpace

namespace PhysProof.SpecialUnitarySphere

/-- Mathlib's special-unitary matrix group. -/
abbrev SU (n : ℕ) := ↥(Matrix.specialUnitaryGroup (Fin n) ℂ)

/-- Complex Euclidean coordinate space for matrix columns. -/
abbrev Vec (n : ℕ) := EuclideanSpace ℂ (Fin n)

/-- The complex unit sphere, with its Euclidean subspace topology. -/
abbrev Sphere (n : ℕ) := ↥(Metric.sphere (0 : Vec n) 1)

/-- The first standard unit vector, regarded as a point of the sphere. -/
def pole (n : ℕ) : Sphere (n + 1) :=
  ⟨EuclideanSpace.single 0 1, by simp⟩

@[simp] theorem pole_apply (n : ℕ) (i : Fin (n + 1)) :
    (pole n).1 i = if i = 0 then 1 else 0 := by
  simp [pole]

@[simp] theorem sphere_norm {n : ℕ} (v : Sphere n) : ‖v.1‖ = 1 :=
  mem_sphere_zero_iff_norm.mp v.2

/-- Unit length of every column of a unitary matrix. -/
theorem column_norm (n : ℕ) (U : SU n) (j : Fin n) :
    ‖(WithLp.toLp 2 (fun i => U.1 i j) : Vec n)‖ = 1 := by
  have hu := (Matrix.mem_specialUnitaryGroup_iff.mp U.2).1.1
  have h := congrFun (congrFun hu j) j
  have hi : ⟪(WithLp.toLp 2 (fun i => U.1 i j) : Vec n),
      WithLp.toLp 2 (fun i => U.1 i j)⟫_ℂ = 1 := by
    change (fun i => U.1 i j) ⬝ᵥ star (fun i => U.1 i j) = 1
    simpa only [Matrix.mul_apply, dotProduct, Matrix.star_eq_conjTranspose,
      Matrix.conjTranspose_apply, Matrix.one_apply_eq, Pi.star_apply, mul_comm] using h
  rw [inner_self_eq_norm_sq_to_K] at hi
  have hr : ‖(WithLp.toLp 2 (fun i => U.1 i j) : Vec n)‖ ^ 2 = 1 := by
    simpa only [← RCLike.ofReal_pow, RCLike.ofReal_re, RCLike.one_re] using
      congrArg RCLike.re hi
  nlinarith [norm_nonneg (WithLp.toLp 2 (fun i => U.1 i j) : Vec n)]

/-- The first-column projection from SU(n+1) to its unit sphere. -/
def firstColumn (n : ℕ) (U : SU (n + 1)) : Sphere (n + 1) :=
  ⟨WithLp.toLp 2 (fun i => U.1 i 0), by
    exact mem_sphere_zero_iff_norm.mpr (column_norm (n + 1) U 0)⟩

@[simp] theorem firstColumn_apply (n : ℕ) (U : SU (n + 1)) (i : Fin (n + 1)) :
    (firstColumn n U).1 i = U.1 i 0 := rfl

/-- The sphere projection is continuous in the ordinary matrix topology. -/
theorem continuous_firstColumn (n : ℕ) : Continuous (firstColumn n) := by
  apply Continuous.subtype_mk
  exact (PiLp.continuous_toLp 2 _).comp (continuous_pi fun i =>
    (continuous_apply 0).comp ((continuous_apply i).comp continuous_subtype_val))

/-- The sphere with the first standard vector removed. -/
def northBase (n : ℕ) : Set (Sphere (n + 1)) := {pole n}ᶜ

/-- The sphere with the negative first standard vector removed. -/
def southBase (n : ℕ) : Set (Sphere (n + 1)) := {-pole n}ᶜ

/-- A unit vector whose first coordinate is one is the first standard vector. -/
theorem eq_pole_of_coordinate_one {n : ℕ} (v : Sphere (n + 1))
    (h : v.1 0 = 1) : v = pole n := by
  apply Subtype.ext
  apply sub_eq_zero.mp
  apply norm_eq_zero.mp
  have hd := norm_sub_sq (𝕜 := ℂ) v.1 (pole n).1
  simp [pole, EuclideanSpace.inner_single_right, h] at hd
  change ‖v.1 - EuclideanSpace.single 0 1‖ = 0
  nlinarith [norm_nonneg (v.1 - EuclideanSpace.single 0 1)]

/-- The complex denominator used by the rank-one section. -/
def denominator {n : ℕ} (v : Sphere (n + 1)) : ℂ := 1 - star (v.1 0)

/-- The denominator vanishes only at the excluded pole. -/
theorem denominator_ne_zero {n : ℕ} (v : northBase n) : denominator v.1 ≠ 0 := by
  intro hz
  have h : v.1.1 0 = 1 := by
    have hs := sub_eq_zero.mp hz
    simpa using congrArg star hs.symm
  exact v.2 (eq_pole_of_coordinate_one v.1 h)

/-- Displacement from a unit vector to the pole, in matrix coordinates. -/
def displacement {n : ℕ} (v : Sphere (n + 1)) : Fin (n + 1) → ℂ :=
  fun i => (pole n).1 i - v.1 i

/-- The rank-one Hermitian matrix formed from the displacement. -/
def rankOne {n : ℕ} (v : Sphere (n + 1)) : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ :=
  Matrix.vecMulVec (displacement v) (star (displacement v))

/-- The rank-one numerator is Hermitian. -/
theorem star_rankOne {n : ℕ} (v : Sphere (n + 1)) : star (rankOne v) = rankOne v := by
  ext i j
  simp [rankOne, Matrix.vecMulVec_apply, mul_comm]

/-- Squared displacement length in terms of the section denominator. -/
theorem displacement_dot {n : ℕ} (v : Sphere (n + 1)) :
    star (displacement v) ⬝ᵥ displacement v = denominator v + star (denominator v) := by
  have hv : ⟪v.1, v.1⟫_ℂ = 1 := inner_self_eq_one_of_norm_eq_one (sphere_norm v)
  have hp : ⟪(pole n).1, (pole n).1⟫_ℂ = 1 :=
    inner_self_eq_one_of_norm_eq_one (sphere_norm (pole n))
  have hh : star (displacement v) ⬝ᵥ displacement v =
      ⟪(pole n).1 - v.1, (pole n).1 - v.1⟫_ℂ := by
    change star (displacement v) ⬝ᵥ displacement v =
      displacement v ⬝ᵥ star (displacement v)
    exact dotProduct_comm _ _
  rw [hh, inner_sub_left, inner_sub_right, inner_sub_right, hp, hv]
  simp [denominator, pole, EuclideanSpace.inner_single_left,
    EuclideanSpace.inner_single_right]
  ring

/-- Rank-one multiplication is controlled by a single scalar. -/
theorem rankOne_sq {n : ℕ} (v : Sphere (n + 1)) :
    rankOne v * rankOne v = (denominator v + star (denominator v)) • rankOne v := by
  rw [rankOne, Matrix.vecMulVec_mul_vecMulVec, displacement_dot,
    Matrix.vecMulVec_smul]

/-- Complex rank-one reflection, defined away from the pole for later use. -/
def reflection {n : ℕ} (v : Sphere (n + 1)) : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ :=
  1 - (denominator v)⁻¹ • rankOne v

/-- The rank-one reflection is unitary away from its excluded pole. -/
theorem reflection_mem_unitary {n : ℕ} (v : northBase n) :
    reflection v.1 ∈ Matrix.unitaryGroup (Fin (n + 1)) ℂ := by
  apply Matrix.mem_unitaryGroup_iff.mpr
  have ha := denominator_ne_zero v
  have hb : star (denominator v.1) ≠ 0 := by simpa using ha
  have hc : -(denominator v.1)⁻¹ - (star (denominator v.1))⁻¹ +
      (denominator v.1)⁻¹ * (star (denominator v.1))⁻¹ *
        (denominator v.1 + star (denominator v.1)) = 0 := by
    field_simp
    ring
  rw [reflection, star_sub, star_one, star_smul, star_inv₀, star_rankOne,
    sub_mul, mul_sub, mul_sub, one_mul, one_mul, mul_one,
    Matrix.smul_mul, Matrix.mul_smul, smul_smul, rankOne_sq, smul_smul]
  have hcollect :
      1 - (star (denominator v.1))⁻¹ • rankOne v.1 -
        ((denominator v.1)⁻¹ • rankOne v.1 -
          ((denominator v.1)⁻¹ * (star (denominator v.1))⁻¹ *
            (denominator v.1 + star (denominator v.1))) • rankOne v.1) =
      1 + (-(denominator v.1)⁻¹ - (star (denominator v.1))⁻¹ +
        (denominator v.1)⁻¹ * (star (denominator v.1))⁻¹ *
          (denominator v.1 + star (denominator v.1))) • rankOne v.1 := by
    module
  rw [hcollect, hc, zero_smul, add_zero]

/-- The rank-one reflection sends the first standard vector to its parameter. -/
theorem reflection_column {n : ℕ} (v : northBase n) (i : Fin (n + 1)) :
    reflection v.1 i 0 = v.1.1 i := by
  have ha := denominator_ne_zero v
  simp only [reflection, Matrix.sub_apply, Matrix.one_apply, Matrix.smul_apply,
    smul_eq_mul, rankOne, Matrix.vecMulVec_apply, Pi.star_apply,
    displacement, pole_apply, ite_true, star_sub, star_one]
  change (if i = 0 then 1 else 0) -
    (denominator v.1)⁻¹ * (((if i = 0 then 1 else 0) - v.1.1 i) *
      denominator v.1) = v.1.1 i
  field_simp
  ring

/-- Evaluation of a sphere coordinate is continuous. -/
theorem continuous_coordinate (n : ℕ) (i : Fin n) :
    Continuous (fun v : Sphere n => v.1 i) :=
  (continuous_apply i).comp ((PiLp.continuous_ofLp 2 _).comp continuous_subtype_val)

/-- The matrix reflection is continuous on its punctured sphere. -/
theorem continuous_reflection (n : ℕ) :
    Continuous (fun v : northBase n => reflection v.1) := by
  have hv (i : Fin (n + 1)) : Continuous (fun v : northBase n => v.1.1 i) :=
    (continuous_coordinate _ i).comp continuous_subtype_val
  have ha : Continuous (fun v : northBase n => denominator v.1) :=
    continuous_const.sub (hv 0).star
  have hn : Continuous (fun v : northBase n => rankOne v.1) := by
    apply continuous_pi; intro i
    apply continuous_pi; intro j
    exact (continuous_const.sub (hv i)).mul (continuous_const.sub (hv j)).star
  exact continuous_const.sub ((ha.inv₀ (fun v => denominator_ne_zero v)).smul hn)

/-- Diagonal determinant correction, acting only on the second coordinate. -/
def correction (n : ℕ) (z : ℂ) : Matrix (Fin (n + 2)) (Fin (n + 2)) ℂ :=
  Matrix.diagonal (fun i => if i = 1 then star z else 1)

/-- The correction leaves the first coordinate fixed. -/
theorem correction_column (n : ℕ) (z : ℂ) (i : Fin (n + 2)) :
    correction n z i 0 = if i = 0 then 1 else 0 := by
  by_cases h : i = 0
  · subst i; simp [correction]
  · simp [correction, h]

/-- The determinant correction has the conjugate determinant. -/
theorem det_correction (n : ℕ) (z : ℂ) : (correction n z).det = star z := by
  simp [correction, Matrix.det_diagonal]

/-- A unit complex scalar gives a unitary diagonal correction. -/
theorem correction_mem_unitary (n : ℕ) (z : ℂ) (hz : z ∈ unitary ℂ) :
    correction n z ∈ Matrix.unitaryGroup (Fin (n + 2)) ℂ := by
  apply Matrix.mem_unitaryGroup_iff.mpr
  rw [correction, Matrix.star_eq_conjTranspose, Matrix.diagonal_conjTranspose,
    Matrix.diagonal_mul_diagonal]
  have hz' : (starRingEnd ℂ) z * z = 1 := hz.1
  ext i j
  by_cases h : i = 1
  · simp [Matrix.diagonal_apply, Matrix.one_apply, h, hz']
  · simp [Matrix.diagonal_apply, Matrix.one_apply, h]

/-- Determinant-corrected reflection over the punctured sphere. -/
def northSectionFun (n : ℕ) (v : northBase (n + 1)) : SU (n + 2) :=
  ⟨reflection v.1 * correction n (reflection v.1).det, by
    refine Matrix.mem_specialUnitaryGroup_iff.mpr ⟨?_, ?_⟩
    · exact (Matrix.unitaryGroup _ ℂ).mul_mem (reflection_mem_unitary v)
        (correction_mem_unitary n _ (Matrix.det_of_mem_unitary (reflection_mem_unitary v)))
    · rw [Matrix.det_mul, det_correction]
      exact (Matrix.det_of_mem_unitary (reflection_mem_unitary v)).2⟩

/-- The corrected reflection has the prescribed first column. -/
theorem northSectionFun_column (n : ℕ) (v : northBase (n + 1)) (i : Fin (n + 2)) :
    (northSectionFun n v).1 i 0 = v.1.1 i := by
  change (reflection v.1 * correction n (reflection v.1).det) i 0 = _
  simp only [Matrix.mul_apply, correction_column, mul_ite, mul_one, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, if_true]
  exact reflection_column v i

/-- Continuity of the determinant-corrected reflection. -/
theorem continuous_northSectionFun (n : ℕ) : Continuous (northSectionFun n) := by
  apply Continuous.subtype_mk
  apply (continuous_reflection (n + 1)).matrix_mul
  apply Continuous.matrix_diagonal
  apply continuous_pi; intro i
  by_cases hi : i = (1 : Fin (n + 2))
  · simpa only [correction, hi, ite_true] using
      (continuous_reflection (n + 1)).matrix_det.fun_star
  · simpa [correction, hi] using
      (continuous_const : Continuous (fun _ : northBase (n + 1) => (1 : ℂ)))

/-- A continuous section of the first-column projection away from the pole. -/
def northSection (n : ℕ) : C(northBase (n + 1), SU (n + 2)) :=
  ⟨northSectionFun n, continuous_northSectionFun n⟩

/-- Right-inverse equation for the north section. -/
@[simp] theorem firstColumn_northSection (n : ℕ) (v : northBase (n + 1)) :
    firstColumn (n + 1) (northSection n v) = v.1 := by
  apply Subtype.ext
  ext i
  exact northSectionFun_column n v i

/-- The two poles of a positive-dimensional complex unit sphere are distinct. -/
theorem neg_pole_ne_pole (n : ℕ) : -pole n ≠ pole n := by
  intro h
  have hh := congrArg (fun v : Sphere (n + 1) => v.1 0) h
  simp at hh
  norm_num at hh

/-- The antipodal map exchanges the two punctured spheres. -/
def antipodalToNorth (n : ℕ) (v : southBase n) : northBase n :=
  ⟨-v.1, by
    intro h
    apply v.2
    simpa using congrArg Neg.neg h⟩

/-- The punctured-sphere antipodal map is continuous. -/
theorem continuous_antipodalToNorth (n : ℕ) : Continuous (antipodalToNorth n) :=
  Continuous.subtype_mk continuous_subtype_val.neg _

/-- A fixed special-unitary matrix reversing the first standard vector. -/
def poleFlip (n : ℕ) : SU (n + 2) :=
  northSection n ⟨-pole (n + 1), neg_pole_ne_pole (n + 1)⟩

/-- The first column of the fixed pole reversal. -/
theorem poleFlip_column (n : ℕ) (i : Fin (n + 2)) :
    (poleFlip n).1 i 0 = if i = 0 then -1 else 0 := by
  change (northSectionFun n ⟨-pole (n + 1), _⟩).1 i 0 = _
  rw [northSectionFun_column]
  by_cases hi : i = 0 <;> simp [hi]

/-- The section on the sphere with the negative pole removed. -/
def southSectionFun (n : ℕ) (v : southBase (n + 1)) : SU (n + 2) :=
  northSection n (antipodalToNorth (n + 1) v) * poleFlip n

/-- The second section has the prescribed first column. -/
theorem southSectionFun_column (n : ℕ) (v : southBase (n + 1)) (i : Fin (n + 2)) :
    (southSectionFun n v).1 i 0 = v.1.1 i := by
  change ((northSectionFun n (antipodalToNorth (n + 1) v)).1 * (poleFlip n).1) i 0 = _
  simp only [Matrix.mul_apply, poleFlip_column, mul_ite, mul_neg, mul_one, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, if_true, northSectionFun_column]
  simp [antipodalToNorth]

/-- Continuity of the second section, proved directly in matrix coordinates. -/
theorem continuous_southSectionFun (n : ℕ) : Continuous (southSectionFun n) := by
  apply Continuous.subtype_mk
  exact (continuous_subtype_val.comp
    ((northSection n).continuous.comp (continuous_antipodalToNorth (n + 1)))).matrix_mul
      continuous_const

/-- A continuous section of the first-column projection away from the negative pole. -/
def southSection (n : ℕ) : C(southBase (n + 1), SU (n + 2)) :=
  ⟨southSectionFun n, continuous_southSectionFun n⟩

/-- Right-inverse equation for the south section. -/
@[simp] theorem firstColumn_southSection (n : ℕ) (v : southBase (n + 1)) :
    firstColumn (n + 1) (southSection n v) = v.1 := by
  apply Subtype.ext
  ext i
  exact southSectionFun_column n v i

/-- The north chart domain is open. -/
theorem isOpen_northBase (n : ℕ) : IsOpen (northBase n) :=
  isClosed_singleton.isOpen_compl

/-- The south chart domain is open. -/
theorem isOpen_southBase (n : ℕ) : IsOpen (southBase n) :=
  isClosed_singleton.isOpen_compl

/-- Opposite punctured spheres cover the entire unit sphere. -/
theorem northBase_union_southBase (n : ℕ) : northBase n ∪ southBase n = Set.univ := by
  apply Set.eq_univ_of_forall
  intro v
  by_cases h : v = pole n
  · right
    subst v
    exact (neg_pole_ne_pole n).symm
  · exact Or.inl h

/-- Every complex unit vector in dimension at least two is an SU first column. -/
theorem firstColumn_surjective (n : ℕ) : Function.Surjective (firstColumn (n + 1)) := by
  intro v
  by_cases h : v ∈ northBase (n + 1)
  · exact ⟨northSection n ⟨v, h⟩, firstColumn_northSection n ⟨v, h⟩⟩
  · have hs : v ∈ southBase (n + 1) := by
      have hc : v ∈ northBase (n + 1) ∪ southBase (n + 1) := by
        rw [northBase_union_southBase]; trivial
      exact hc.resolve_left h
    exact ⟨southSection n ⟨v, hs⟩, firstColumn_southSection n ⟨v, hs⟩⟩

/-- The second standard vector is a concrete point in the north chart for SU(2). -/
def quarterTurnPoint : northBase 1 :=
  ⟨⟨EuclideanSpace.single 1 1, by simp⟩, by
    intro h
    have hh := congrArg (fun v : Sphere 2 => v.1 0) h
    norm_num [pole] at hh⟩

/-- The section gives the usual real quarter-turn matrix at the second unit vector. -/
theorem northSection_quarterTurn :
    (northSection 0 quarterTurnPoint).1 = !![0, -1; 1, 0] := by
  have hr : reflection quarterTurnPoint.1 = !![0, 1; 1, 0] := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      norm_num [reflection, denominator, rankOne, displacement, quarterTurnPoint,
        pole, Matrix.vecMulVec_apply, Matrix.one_apply]
  change reflection quarterTurnPoint.1 * correction 0 (reflection quarterTurnPoint.1).det = _
  rw [hr]
  have hd : (!![0, 1; 1, 0] : Matrix (Fin 2) (Fin 2) ℂ).det = -1 := by
    norm_num [Matrix.det_fin_two]
  rw [hd]
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [correction, Matrix.det_fin_two, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.diagonal_apply]

example : firstColumn 1 (northSection 0 quarterTurnPoint) = quarterTurnPoint.1 := by
  exact firstColumn_northSection 0 quarterTurnPoint

example : (northSection 0 quarterTurnPoint).1 0 1 = -1 := by
  rw [northSection_quarterTurn]
  rfl

#check northSection
#check southSection
#check firstColumn_surjective

assert_pure_kernel column_norm
assert_pure_kernel continuous_firstColumn
assert_pure_kernel denominator_ne_zero
assert_pure_kernel reflection_mem_unitary
assert_pure_kernel northSection
assert_pure_kernel southSection
assert_pure_kernel firstColumn_northSection
assert_pure_kernel firstColumn_southSection
assert_pure_kernel firstColumn_surjective
assert_pure_kernel northSection_quarterTurn

end PhysProof.SpecialUnitarySphere
