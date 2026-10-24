import PhysProof.Algebra.LieGroup.EuclideanSpinUnitFactorization

/-!
# Coordinate contractions and the even Clifford centralizer

The joint kernel of the actual coordinate contractions in the Euclidean Clifford
algebra consists exactly of real scalars. Transport to the exterior algebra
reduces the proof to its Euler operator, which acts on each existing exterior
basis element by its cardinal degree. A proved graded commutator identity then
shows that an even Clifford element commuting with all coordinate vectors is
scalar. Evenness is essential: this is not a classification of the full center
in odd dimension. The vector-action kernel of Spin is left to a separate leaf.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open CliffordAlgebra

local instance : Invertible (2 : ℝ) := invertibleOfNonzero (by norm_num)

/-- Contraction by the actual coordinate functional. -/
def coordinateContract {n : ℕ} (i : Fin n) : Clifford n →ₗ[ℝ] Clifford n :=
  contractLeft (LinearMap.proj i)

abbrev ExteriorCoordinates (n : ℕ) := ExteriorAlgebra ℝ (Fin n → ℝ)

/-- The same coordinate contraction for the zero quadratic form. -/
def exteriorCoordinateContract {n : ℕ} (i : Fin n) :
    ExteriorCoordinates n →ₗ[ℝ] ExteriorCoordinates n :=
  contractLeft (Q := (0 : QuadraticForm ℝ (Fin n → ℝ))) (LinearMap.proj i)

/-- Exterior Euler operator, constructed from wedge multiplication and contraction. -/
def exteriorEuler (n : ℕ) : ExteriorCoordinates n →ₗ[ℝ] ExteriorCoordinates n :=
  ∑ i : Fin n,
    (LinearMap.mulLeft ℝ (ExteriorAlgebra.ι ℝ (axis i))).comp
      (exteriorCoordinateContract i)

#check coordinateContract
#check exteriorEuler

theorem exteriorEuler_apply {n : ℕ} (x : ExteriorCoordinates n) :
    exteriorEuler n x = ∑ i, ExteriorAlgebra.ι ℝ (axis i) *
      exteriorCoordinateContract i x := by
  simp only [exteriorEuler, LinearMap.sum_apply, LinearMap.comp_apply,
    LinearMap.mulLeft_apply]

theorem exteriorEuler_one (n : ℕ) : exteriorEuler n 1 = 0 := by
  simp [exteriorEuler_apply, exteriorCoordinateContract, contractLeft_one]

/-- Exterior multiplication raises the Euler degree by one. -/
theorem exteriorEuler_vector_mul {n : ℕ} (v : Fin n → ℝ)
    (x : ExteriorCoordinates n) :
    exteriorEuler n (ExteriorAlgebra.ι ℝ v * x) =
      ExteriorAlgebra.ι ℝ v * x + ExteriorAlgebra.ι ℝ v * exteriorEuler n x := by
  have hcoord : ∑ i : Fin n, v i • axis i = v := by
    simpa only [Pi.basisFun_repr, Pi.basisFun_apply, axis] using
      (Pi.basisFun ℝ (Fin n)).sum_repr v
  have hterm (i : Fin n) :
      ExteriorAlgebra.ι ℝ (axis i) *
        exteriorCoordinateContract i (ExteriorAlgebra.ι ℝ v * x) =
      (v i • ExteriorAlgebra.ι ℝ (axis i)) * x +
        ExteriorAlgebra.ι ℝ v *
          (ExteriorAlgebra.ι ℝ (axis i) * exteriorCoordinateContract i x) := by
    have hc := ExteriorAlgebra.ι_add_mul_swap (R := ℝ) (axis i) v
    have hc' : ExteriorAlgebra.ι ℝ (axis i) * ExteriorAlgebra.ι ℝ v =
        -(ExteriorAlgebra.ι ℝ v * ExteriorAlgebra.ι ℝ (axis i)) :=
      eq_neg_of_add_eq_zero_left hc
    dsimp only [exteriorCoordinateContract]
    rw [contractLeft_ι_mul, LinearMap.proj_apply, mul_sub, mul_smul_comm]
    simp only [← mul_assoc, hc', neg_mul, sub_neg_eq_add, smul_mul_assoc]
  simp only [exteriorEuler_apply]
  rw [Finset.sum_congr rfl (fun i _ => hterm i), Finset.sum_add_distrib,
    ← Finset.sum_mul, ← Finset.mul_sum]
  congr 1
  simpa only [map_sum, map_smul] using
    congrArg (fun w => ExteriorAlgebra.ι ℝ w * x) hcoord

/-- The actual Euler operator measures the degree of every exterior word. -/
theorem exteriorEuler_multi {n k : ℕ} (v : Fin k → (Fin n → ℝ)) :
    exteriorEuler n (ExteriorAlgebra.ιMulti ℝ k v) =
      (k : ℝ) • ExteriorAlgebra.ιMulti ℝ k v := by
  induction k with
  | zero => simp [ExteriorAlgebra.ιMulti_zero_apply, exteriorEuler_one]
  | succ k ih =>
    rw [ExteriorAlgebra.ιMulti_succ_apply, exteriorEuler_vector_mul, ih]
    simp only [Nat.cast_add, Nat.cast_one, add_smul, one_smul, mul_smul_comm]
    exact add_comm _ _

theorem exteriorEuler_basis {n : ℕ} (s : Finset (Fin n)) :
    exteriorEuler n ((Pi.basisFun ℝ (Fin n)).ExteriorAlgebra s) =
      (s.card : ℝ) • (Pi.basisFun ℝ (Fin n)).ExteriorAlgebra s := by
  rw [ExteriorAlgebra.basis_apply]
  exact exteriorEuler_multi _

theorem exteriorBasis_empty (n : ℕ) :
    (Pi.basisFun ℝ (Fin n)).ExteriorAlgebra (∅ : Finset (Fin n)) = 1 := by
  simpa [ExteriorAlgebra.ιMulti_family] using
    (ExteriorAlgebra.basis_apply_ofCard (b := Pi.basisFun ℝ (Fin n))
      (s := (∅ : Finset (Fin n))) (by simp : (∅ : Finset (Fin n)).card = 0))

/-- Positive exterior degrees cannot lie in the joint contraction kernel. -/
theorem exterior_joint_contraction_scalar {n : ℕ} (x : ExteriorCoordinates n)
    (hx : ∀ i : Fin n, exteriorCoordinateContract i x = 0) :
    ∃ r : ℝ, x = algebraMap ℝ (ExteriorCoordinates n) r := by
  let b := (Pi.basisFun ℝ (Fin n)).ExteriorAlgebra
  have hzero : exteriorEuler n x = 0 := by simp [exteriorEuler_apply, hx]
  have hdiag : exteriorEuler n x = ∑ s : Finset (Fin n),
      ((s.card : ℝ) * b.repr x s) • b s := by
    calc
      exteriorEuler n x = exteriorEuler n (∑ s, b.repr x s • b s) := by
        rw [b.sum_repr]
      _ = _ := by
        simp only [map_sum, map_smul, b, exteriorEuler_basis, smul_smul, mul_comm]
  have hrepr : (fun s => b.repr (exteriorEuler n x) s) =
      fun s => (s.card : ℝ) * b.repr x s := by
    rw [hdiag]
    exact b.repr_sum_self _
  have hcoeff (s : Finset (Fin n)) (hs : s ≠ ∅) : b.repr x s = 0 := by
    have hc : (s.card : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr
      (Finset.card_ne_zero.mpr (Finset.nonempty_iff_ne_empty.mpr hs))
    have hz : (s.card : ℝ) * b.repr x s = 0 := by
      simpa [hzero] using (congrFun hrepr s).symm
    exact (mul_eq_zero.mp hz).resolve_left hc
  refine ⟨b.repr x ∅, ?_⟩
  calc
    x = ∑ s, b.repr x s • b s := (b.sum_repr x).symm
    _ = b.repr x ∅ • b ∅ := by
      refine Finset.sum_eq_single ∅ ?_ ?_
      · intro s _ hs
        rw [hcoeff s hs, zero_smul]
      · simp
    _ = algebraMap ℝ (ExteriorCoordinates n) (b.repr x ∅) := by
      rw [show b ∅ = 1 from exteriorBasis_empty n, Algebra.algebraMap_eq_smul_one]

/-- The Clifford-to-exterior comparison transports the actual contractions. -/
theorem equivExterior_coordinateContract {n : ℕ} (i : Fin n) (a : Clifford n) :
    equivExterior (quadraticForm n) (coordinateContract i a) =
      exteriorCoordinateContract i (equivExterior (quadraticForm n) a) := by
  exact changeForm_contractLeft (changeForm.associated_neg_proof (Q := quadraticForm n))
    (LinearMap.proj i) a

/-- The simultaneous coordinate-contraction kernel is exactly the real scalars. -/
theorem joint_coordinate_contraction_kernel {n : ℕ} (a : Clifford n) :
    (∀ i : Fin n, coordinateContract i a = 0) ↔
      ∃ r : ℝ, a = algebraMap ℝ (Clifford n) r := by
  constructor
  · intro ha
    obtain ⟨r, hr⟩ := exterior_joint_contraction_scalar
      (equivExterior (quadraticForm n) a) (fun i => by
        rw [← equivExterior_coordinateContract, ha i, map_zero])
    refine ⟨r, (equivExterior (quadraticForm n)).injective ?_⟩
    exact hr.trans (changeForm_algebraMap
      (changeForm.associated_neg_proof (Q := quadraticForm n)) r).symm
  · rintro ⟨r, rfl⟩ i
    exact contractLeft_algebraMap _ _ _

/-- The Euclidean polarization at a coordinate vector is twice that coordinate. -/
theorem polar_axis_coordinate {n : ℕ} (i : Fin n) (v : Fin n → ℝ) :
    QuadraticMap.polar (quadraticForm n) (axis i) v = 2 * v i := by
  rw [QuadraticMap.polar_comm]
  simp [quadraticForm, QuadraticMap.polar, axis, Finset.sum_add_distrib,
    add_mul, mul_add, Pi.single_apply, mul_ite, ite_mul]
  ring

/-- The graded commutator is twice the coordinate contraction, in every degree. -/
theorem coordinateContract_graded_commutator {n : ℕ} (i : Fin n) (a : Clifford n) :
    (2 : ℝ) • coordinateContract i a =
      ι (quadraticForm n) (axis i) * a - involute a * ι (quadraticForm n) (axis i) := by
  induction a using CliffordAlgebra.left_induction with
  | algebraMap r =>
    simp only [coordinateContract, contractLeft_algebraMap, smul_zero,
      AlgHom.commutes, Algebra.commutes, sub_self]
  | add a b ha hb =>
    simp only [map_add, smul_add, mul_add, add_mul]
    rw [ha, hb]
    abel
  | ι_mul a v ha =>
    have hswap := ι_mul_ι_add_swap (Q := quadraticForm n) (axis i) v
    rw [polar_axis_coordinate] at hswap
    have hs : ι (quadraticForm n) (axis i) * ι (quadraticForm n) v =
        algebraMap ℝ (Clifford n) (2 * v i) -
          ι (quadraticForm n) v * ι (quadraticForm n) (axis i) :=
      eq_sub_of_add_eq hswap
    dsimp only [coordinateContract] at ha ⊢
    rw [contractLeft_ι_mul, LinearMap.proj_apply, smul_sub, smul_smul,
      ← mul_smul_comm, ha]
    rw [map_mul, involute_ι, neg_mul, ← mul_assoc, hs]
    simp only [Algebra.algebraMap_eq_smul_one, smul_mul_assoc, one_mul,
      mul_sub, sub_mul, neg_mul, mul_assoc, sub_neg_eq_add]
    abel

/-- An actual even Clifford element commuting with every coordinate vector is scalar. -/
theorem even_axis_centralizer_scalar {n : ℕ} (a : Clifford n)
    (ha : a ∈ CliffordAlgebra.even (quadraticForm n))
    (hc : ∀ i : Fin n, Commute a (ι (quadraticForm n) (axis i))) :
    ∃ r : ℝ, a = algebraMap ℝ (Clifford n) r := by
  apply (joint_coordinate_contraction_kernel a).mp
  intro i
  have h := coordinateContract_graded_commutator i a
  rw [involute_eq_of_mem_even ha, ← (hc i).eq, sub_self] at h
  exact (smul_eq_zero.mp h).resolve_left (by norm_num)

/-- In dimension zero the joint-kernel conclusion classifies the entire algebra. -/
theorem clifford_zero_scalar (a : Clifford 0) :
    ∃ r : ℝ, a = algebraMap ℝ (Clifford 0) r := by
  apply (joint_coordinate_contraction_kernel a).mp
  intro i
  exact Fin.elim0 i

/-- The kernel contains genuine nonzero elements in every dimension. -/
theorem coordinate_kernel_nonzero_scalar (n : ℕ) :
    ∃ a : Clifford n, a ≠ 0 ∧ ∀ i : Fin n, coordinateContract i a = 0 := by
  refine ⟨algebraMap ℝ (Clifford n) 2, ?_, ?_⟩
  · norm_num
  · exact (joint_coordinate_contraction_kernel _).mpr ⟨2, rfl⟩

/-- A coordinate vector is detected by its own contraction. -/
theorem coordinateContract_axis {n : ℕ} (i : Fin n) :
    coordinateContract i (ι (quadraticForm n) (axis i)) = 1 := by
  simp [coordinateContract, axis]

theorem axis_not_joint_coordinate_kernel {n : ℕ} (i : Fin n) :
    ¬ ∀ j : Fin n, coordinateContract j (ι (quadraticForm n) (axis i)) = 0 := by
  intro h
  have := h i
  rw [coordinateContract_axis] at this
  exact one_ne_zero this

/-- Three successive coordinate contractions detect the concrete odd volume word. -/
theorem three_axis_volume_contraction :
    coordinateContract (2 : Fin 3) (coordinateContract (1 : Fin 3)
      (coordinateContract (0 : Fin 3)
        (vectorWord [axis (0 : Fin 3), axis 1, axis 2]))) = 1 := by
  simp [vectorWord, coordinateContract, contractLeft_ι_mul, axis]

/-- The odd volume caveat is not a hidden element of the contraction kernel or of Spin. -/
theorem three_axis_volume_contraction_control :
    coordinateContract (0 : Fin 3)
        (vectorWord [axis (0 : Fin 3), axis 1, axis 2]) ≠ 0 ∧
      vectorWord [axis (0 : Fin 3), axis 1, axis 2] ∉ spinGroup (quadraticForm 3) := by
  refine ⟨?_, three_axis_volume_not_spin⟩
  intro h
  have hc := three_axis_volume_contraction
  rw [h, map_zero, map_zero] at hc
  exact zero_ne_one hc

assert_pure_kernel exteriorEuler_multi
assert_pure_kernel exterior_joint_contraction_scalar
assert_pure_kernel joint_coordinate_contraction_kernel
assert_pure_kernel coordinateContract_graded_commutator
assert_pure_kernel even_axis_centralizer_scalar
assert_pure_kernel clifford_zero_scalar
assert_pure_kernel coordinate_kernel_nonzero_scalar
assert_pure_kernel axis_not_joint_coordinate_kernel
assert_pure_kernel three_axis_volume_contraction_control

#print axioms joint_coordinate_contraction_kernel
#print axioms even_axis_centralizer_scalar

end PhysProof.EuclideanSpin
