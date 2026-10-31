import PhysProof.Algebra.LieGroup.EuclideanCliffordContractionKernel

/-!
# The actual Spin action kernel and surjection to SO

The earned even Clifford centralizer theorem and genuine Spin unitarity identify
the vector-action kernel with scalar values one and minus one. In positive
dimension both values have distinct actual Spin representatives. In dimension
zero only one belongs to Spin. The existing quadratic-preserving action and
reflection lifts also give a bundled surjective homomorphism to the concrete SO
matrix group. No covering, compactness, connectedness or simplicity is asserted.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open CliffordAlgebra SpecialOrthogonalReflections
open WithLp (ofLp toLp)

local instance : Invertible (2 : ℝ) := invertibleOfNonzero (by norm_num)

/-- Uniform value-level kernel classification, including dimension zero. -/
theorem vectorAction_kernel_iff {n : ℕ} (g : Spin n) :
    vectorAction n g = 1 ↔ g.val = 1 ∨ g.val = -1 := by
  constructor
  · intro hg
    obtain ⟨r, hr⟩ := even_axis_centralizer_scalar g.val
      (spinGroup.mem_even g.property) (by
        intro i
        have h := vectorAction_spec g (axis i)
        rw [hg] at h
        change ι (quadraticForm n) (axis i) =
          g.val * ι (quadraticForm n) (axis i) * star g.val at h
        have hm := congrArg (fun a : Clifford n => a * g.val) h
        change g.val * ι (quadraticForm n) (axis i) =
          ι (quadraticForm n) (axis i) * g.val
        simpa only [mul_assoc,
          spinGroup.star_mul_self_of_mem g.property, mul_one] using hm.symm)
    have hs : algebraMap ℝ (Clifford n) (r * r) = algebraMap ℝ (Clifford n) 1 := by
      rw [map_mul, map_one]
      simpa only [hr, star_algebraMap] using spinGroup.star_mul_self_of_mem g.property
    have hr2 : r * r = 1 := (algebraMap ℝ (Clifford n)).injective hs
    rcases mul_self_eq_one_iff.mp hr2 with h | h
    · left
      simpa only [h, map_one] using hr
    · right
      simpa only [h, map_neg, map_one] using hr
  · rintro (h | h) <;> apply LinearEquiv.ext <;> intro v <;>
      apply iota_injective n <;> rw [vectorAction_spec, h] <;> simp

/-- With a coordinate available, both kernel values are actual group elements. -/
theorem mem_vectorAction_kernel_iff {n : ℕ} (i : Fin n) (g : Spin n) :
    g ∈ (vectorAction n).ker ↔ g = 1 ∨ g = minusOne i := by
  change vectorAction n g = 1 ↔ _
  rw [vectorAction_kernel_iff]
  constructor
  · rintro (h | h)
    · exact Or.inl (Subtype.ext h)
    · exact Or.inr (Subtype.ext h)
  · rintro (rfl | rfl)
    · exact Or.inl rfl
    · exact Or.inr rfl

/-- The positive-dimensional kernel has exactly the two displayed elements. -/
theorem vectorAction_kernel_set {n : ℕ} (i : Fin n) :
    ((vectorAction n).ker : Set (Spin n)) = {1, minusOne i} := by
  ext g
  simpa only [SetLike.mem_coe, Set.mem_insert_iff, Set.mem_singleton_iff] using
    mem_vectorAction_kernel_iff i g

/-- The kernel is nontrivial whenever a coordinate exists. -/
theorem positive_dimensional_kernel_distinct {n : ℕ} (i : Fin n) :
    minusOne i ∈ (vectorAction n).ker ∧ minusOne i ≠ 1 := by
  exact ⟨(mem_vectorAction_kernel_iff i _).mpr (Or.inr rfl), minusOne_ne_one i⟩

/-- There is no scalar minus-one Spin element in dimension zero. -/
theorem minus_one_not_spin_zero : (-1 : Clifford 0) ∉ spinGroup (quadraticForm 0) := by
  intro h
  have he : (-1 : Clifford 0) = 1 :=
    congrArg Subtype.val (spin_zero_eq_one ⟨-1, h⟩)
  have hr : (-1 : ℝ) = 1 := (algebraMap ℝ (Clifford 0)).injective (by
    simpa only [map_neg, map_one] using he)
  norm_num at hr

theorem vectorAction_zero_kernel : (vectorAction 0).ker = ⊥ := by
  apply (Subgroup.eq_bot_iff_forall _).mpr
  intro g _
  exact spin_zero_eq_one g

/-- The actual vector action transported to the Euclidean norm. -/
def vectorEuclideanIsometry {n : ℕ} (g : Spin n) : Vec n ≃ₗᵢ[ℝ] Vec n :=
  { (vectorAction n g).withLpCongr 2 with
    norm_map' := by
      intro x
      have h := vectorAction_preserves_quadratic g (ofLp x)
      change quadraticForm n (ofLp ((vectorAction n g).withLpCongr 2 x)) =
        quadraticForm n (ofLp x) at h
      rw [quadraticForm_euclidean, quadraticForm_euclidean] at h
      nlinarith [norm_nonneg ((vectorAction n g).withLpCongr 2 x), norm_nonneg x] }

/-- Its Euclidean matrix is also the standard matrix of the original vector action. -/
theorem matrix_vectorEuclideanIsometry {n : ℕ} (g : Spin n) :
    matrixHom n (vectorEuclideanIsometry g) =
      LinearMap.toMatrix' (vectorAction n g).toLinearMap := by
  ext i j
  rfl

/-- The concrete matrix action of Spin, without a prior image-membership assumption. -/
def actionMatrix (n : ℕ) : Spin n →* Matrix (Fin n) (Fin n) ℝ where
  toFun g := LinearMap.toMatrix' (vectorAction n g).toLinearMap
  map_one' := by
    rw [map_one]
    exact LinearMap.toMatrix'_id
  map_mul' g h := by
    rw [map_mul]
    exact LinearMap.toMatrix'_comp _ _

theorem actionMatrix_mulVec {n : ℕ} (g : Spin n) (x : Fin n → ℝ) :
    (actionMatrix n g).mulVec x = vectorAction n g x :=
  LinearMap.toMatrix'_mulVec _ _

theorem actionMatrix_orthogonal {n : ℕ} (g : Spin n) :
    actionMatrix n g * (actionMatrix n g).transpose = 1 := by
  change LinearMap.toMatrix' (vectorAction n g).toLinearMap * _ = _
  rw [← matrix_vectorEuclideanIsometry]
  exact matrixHom_orthogonal _

theorem actionMatrix_det {n : ℕ} (g : Spin n) : (actionMatrix n g).det = 1 := by
  change (LinearMap.toMatrix' (vectorAction n g).toLinearMap).det = 1
  rw [LinearMap.det_toMatrix', vectorAction_det_eq_one]

/-- The actual Spin-to-SO homomorphism, using earned orthogonality and determinant one. -/
def toSpecialOrthogonal (n : ℕ) : Spin n →* SpecialOrthogonalGroup n where
  toFun g := ⟨actionMatrix n g, actionMatrix_orthogonal g, actionMatrix_det g⟩
  map_one' := Subtype.ext (map_one (actionMatrix n))
  map_mul' g h := Subtype.ext (map_mul (actionMatrix n) g h)

theorem toSpecialOrthogonal_mulVec {n : ℕ} (g : Spin n) (x : Fin n → ℝ) :
    (toSpecialOrthogonal n g).val.mulVec x = vectorAction n g x :=
  actionMatrix_mulVec g x

/-- Every actual SO matrix has the already constructed reflection-word Spin lift. -/
theorem toSpecialOrthogonal_surjective (n : ℕ) :
    Function.Surjective (toSpecialOrthogonal n) := by
  intro A
  obtain ⟨g, hg⟩ := exists_spin_lift_specialOrthogonal A
  refine ⟨g, Subtype.ext ?_⟩
  apply Matrix.toLin'.injective
  apply LinearMap.ext
  intro x
  change (actionMatrix n g).mulVec x = A.val.mulVec x
  rw [actionMatrix_mulVec, hg]

theorem toSpecialOrthogonal_eq_one_iff {n : ℕ} (g : Spin n) :
    toSpecialOrthogonal n g = 1 ↔ vectorAction n g = 1 := by
  constructor
  · intro h
    apply LinearEquiv.ext
    intro x
    rw [← toSpecialOrthogonal_mulVec, h]
    exact Matrix.one_mulVec x
  · intro h
    apply Subtype.ext
    change LinearMap.toMatrix' (vectorAction n g).toLinearMap = 1
    rw [h]
    exact LinearMap.toMatrix'_id

theorem toSpecialOrthogonal_kernel (n : ℕ) :
    (toSpecialOrthogonal n).ker = (vectorAction n).ker := by
  ext g
  exact toSpecialOrthogonal_eq_one_iff g

/-- The bundled homomorphism has the same two distinct positive-dimensional kernel elements. -/
theorem toSpecialOrthogonal_kernel_set {n : ℕ} (i : Fin n) :
    ((toSpecialOrthogonal n).ker : Set (Spin n)) = {1, minusOne i} := by
  rw [toSpecialOrthogonal_kernel, vectorAction_kernel_set i]

/-- The entire genuine Spin(1) acts trivially, as its SO(1) image must. -/
theorem spin_one_action_identity (g : Spin 1) : vectorAction 1 g = 1 := by
  apply (toSpecialOrthogonal_eq_one_iff g).mp
  exact one_dimensional_specialOrthogonal_eq_one _

/-- Spin(1) consists of two actual distinct elements, rather than a subsingleton. -/
theorem spin_one_two_elements :
    (∀ g : Spin 1, g = 1 ∨ g = minusOne (0 : Fin 1)) ∧
      minusOne (0 : Fin 1) ≠ 1 := by
  refine ⟨fun g => ?_, minusOne_ne_one 0⟩
  exact (mem_vectorAction_kernel_iff 0 g).mp (spin_one_action_identity g)

/-- A concrete half-turn has nonidentity SO image, outside the classified kernel. -/
theorem halfTurn_specialOrthogonal_control :
    ∃ g : Spin 2, toSpecialOrthogonal 2 g ≠ 1 ∧
      (toSpecialOrthogonal 2 g).val.mulVec (axis 0) = -axis 0 := by
  let g := reflectionPairLift (euclideanAxis (0 : Fin 2)) (euclideanAxis 1)
    (euclideanAxis_ne_zero 0) (euclideanAxis_ne_zero 1)
  refine ⟨g, ?_, ?_⟩
  · intro h
    exact coordinate_halfTurn_lift_nontrivial ((toSpecialOrthogonal_eq_one_iff g).mp h)
  · rw [toSpecialOrthogonal_mulVec]
    exact coordinate_halfTurn_lift_moves_axis

#check vectorAction_kernel_iff
#check toSpecialOrthogonal
#check toSpecialOrthogonal_surjective

assert_pure_kernel vectorAction_kernel_iff
assert_pure_kernel vectorAction_kernel_set
assert_pure_kernel positive_dimensional_kernel_distinct
assert_pure_kernel minus_one_not_spin_zero
assert_pure_kernel vectorAction_zero_kernel
assert_pure_kernel actionMatrix_orthogonal
assert_pure_kernel actionMatrix_det
assert_pure_kernel toSpecialOrthogonal_surjective
assert_pure_kernel toSpecialOrthogonal_kernel_set
assert_pure_kernel spin_one_two_elements
assert_pure_kernel halfTurn_specialOrthogonal_control

#print axioms vectorAction_kernel_iff
#print axioms toSpecialOrthogonal_surjective
#print axioms spin_one_two_elements

end PhysProof.EuclideanSpin
