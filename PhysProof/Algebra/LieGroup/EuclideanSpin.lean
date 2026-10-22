import Mathlib.LinearAlgebra.CliffordAlgebra.SpinGroup
import Mathlib.LinearAlgebra.ExteriorAlgebra.Basis
import Mathlib.Topology.Algebra.Module.ModuleTopology
import Mathlib.Topology.Algebra.Module.FiniteDimension
import PhysProof.Util.AssertPureKernel

/-!
# Euclidean Clifford spin groups

`Spin n` is Mathlib's actual spin group of the positive quadratic form
`x ↦ ∑ i, x i * x i` on `Fin n → ℝ`. Its ambient Clifford algebra has the
canonical real module topology, which is the usual finite-dimensional topology:
we exhibit a basis indexed by `Finset (Fin n)` and a homeomorphism to its real
coordinate space. The group topology is the induced subtype topology.

Mathlib's Clifford star is conjugation (it negates vectors), rather than
reversion. For a positive form, a unit vector therefore has star-norm `-1`;
a product of two unit vectors has star-norm `1` and lies in the even spin group.
The explicit pair construction below verifies this convention. This file does
not assert compactness, connectedness, simplicity, or the double-cover theorem.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open CliffordAlgebra

local instance : Invertible (2 : ℝ) := invertibleOfNonzero (by norm_num)

/-- Positive Euclidean quadratic form, with Clifford convention `ι(v)² = Q(v)`. -/
def quadraticForm (n : ℕ) : QuadraticForm ℝ (Fin n → ℝ) :=
  QuadraticMap.weightedSumSquares ℝ (fun _ : Fin n => (1 : ℝ))

@[simp] theorem quadraticForm_apply (n : ℕ) (v : Fin n → ℝ) :
    quadraticForm n v = ∑ i, v i * v i := by
  simp [quadraticForm]

/-- The real Clifford algebra of the positive Euclidean form. -/
abbrev Clifford (n : ℕ) := CliffordAlgebra (quadraticForm n)

/-- The exterior-algebra comparison supplies the usual `2^n` coordinates. -/
def cliffordBasis (n : ℕ) : Module.Basis (Finset (Fin n)) ℝ (Clifford n) :=
  (Pi.basisFun ℝ (Fin n)).ExteriorAlgebra.map (equivExterior (quadraticForm n)).symm

instance cliffordFiniteDimensional (n : ℕ) : FiniteDimensional ℝ (Clifford n) :=
  (cliffordBasis n).finiteDimensional_of_finite

@[simp] theorem clifford_finrank (n : ℕ) : Module.finrank ℝ (Clifford n) = 2 ^ n := by
  rw [Module.finrank_eq_card_basis (cliffordBasis n), Fintype.card_finset, Fintype.card_fin]

/-- The canonical real vector-space topology, not a discrete or indiscrete choice. -/
instance cliffordTopology (n : ℕ) : TopologicalSpace (Clifford n) :=
  moduleTopology ℝ (Clifford n)

instance cliffordIsModuleTopology (n : ℕ) : IsModuleTopology ℝ (Clifford n) := ⟨rfl⟩

instance cliffordTopologicalRing (n : ℕ) : IsTopologicalRing (Clifford n) :=
  IsModuleTopology.isTopologicalRing ℝ (Clifford n)

instance cliffordT2Space (n : ℕ) : T2Space (Clifford n) :=
  T2Space.of_injective_continuous (cliffordBasis n).equivFun.injective
    (IsModuleTopology.continuous_of_linearMap (cliffordBasis n).equivFun.toLinearMap)

/-- Coordinates identify this topology with ordinary finite-dimensional real space. -/
def cliffordCoordinates (n : ℕ) : Clifford n ≃ₜ (Finset (Fin n) → ℝ) :=
  (cliffordBasis n).equivFun.toContinuousLinearEquiv.toHomeomorph

/-- Clifford conjugation is real linear, hence continuous in the module topology. -/
theorem continuous_clifford_star (n : ℕ) : Continuous (star : Clifford n → Clifford n) := by
  let s : Clifford n →ₗ[ℝ] Clifford n :=
    { toFun := star
      map_add' := star_add
      map_smul' := CliffordAlgebra.star_smul }
  exact IsModuleTopology.continuous_of_linearMap s

/-- The actual even Clifford spin group of positive Euclidean space. -/
abbrev Spin (n : ℕ) : Type := ↥(spinGroup (quadraticForm n))

instance spinTopology (n : ℕ) : TopologicalSpace (Spin n) :=
  inferInstanceAs (TopologicalSpace {x : Clifford n // x ∈ spinGroup (quadraticForm n)})

instance spinTopologicalGroup (n : ℕ) : IsTopologicalGroup (Spin n) where
  continuous_mul := (continuous_mul.comp (continuous_subtype_val.prodMap
    continuous_subtype_val)).subtype_mk _
  continuous_inv := ((continuous_clifford_star n).comp continuous_subtype_val).subtype_mk _

instance spinT2Space (n : ℕ) : T2Space (Spin n) := inferInstance

/-- A unit vector is a Clifford unit; in positive signature its inverse is itself. -/
def vectorUnit {n : ℕ} (v : Fin n → ℝ) (hv : quadraticForm n v = 1) : (Clifford n)ˣ where
  val := ι (quadraticForm n) v
  inv := ι (quadraticForm n) v
  val_inv := by rw [ι_sq_scalar, hv, map_one]
  inv_val := by rw [ι_sq_scalar, hv, map_one]

theorem vectorUnit_mem_lipschitz {n : ℕ} (v : Fin n → ℝ) (hv : quadraticForm n v = 1) :
    vectorUnit v hv ∈ lipschitzGroup (quadraticForm n) :=
  Subgroup.subset_closure ⟨v, rfl⟩

/-- The negative star-norm prevents a positive unit vector from being a pin element
under Mathlib's Clifford-conjugation convention. -/
theorem unit_vector_star_mul {n : ℕ} (v : Fin n → ℝ) (hv : quadraticForm n v = 1) :
    star (ι (quadraticForm n) v) * ι (quadraticForm n) v = (-1 : Clifford n) := by
  rw [star_ι, neg_mul, ι_sq_scalar, hv, map_one]

/-- Products of two positive unit vectors lie in the even Clifford spin group. -/
theorem pair_mem_spin {n : ℕ} (v w : Fin n → ℝ)
    (hv : quadraticForm n v = 1) (hw : quadraticForm n w = 1) :
    ι (quadraticForm n) v * ι (quadraticForm n) w ∈ spinGroup (quadraticForm n) := by
  refine ⟨⟨?_, ?_⟩, ι_mul_ι_mem_evenOdd_zero _ _ _⟩
  · exact ⟨vectorUnit v hv * vectorUnit w hw,
      (lipschitzGroup (quadraticForm n)).mul_mem
        (vectorUnit_mem_lipschitz v hv) (vectorUnit_mem_lipschitz w hw), rfl⟩
  · constructor <;> simp only [star_mul, star_ι, neg_mul_neg]
    · calc
        (ι (quadraticForm n) w * ι (quadraticForm n) v) *
            (ι (quadraticForm n) v * ι (quadraticForm n) w) =
            ι (quadraticForm n) w * (ι (quadraticForm n) v * ι (quadraticForm n) v) *
              ι (quadraticForm n) w := by noncomm_ring
        _ = 1 := by rw [ι_sq_scalar, hv, map_one, mul_one, ι_sq_scalar, hw, map_one]
    · calc
        (ι (quadraticForm n) v * ι (quadraticForm n) w) *
            (ι (quadraticForm n) w * ι (quadraticForm n) v) =
            ι (quadraticForm n) v * (ι (quadraticForm n) w * ι (quadraticForm n) w) *
              ι (quadraticForm n) v := by noncomm_ring
        _ = 1 := by rw [ι_sq_scalar, hw, map_one, mul_one, ι_sq_scalar, hv, map_one]

/-- The spin element represented by an ordered pair of positive unit vectors. -/
def pair {n : ℕ} (v w : Fin n → ℝ)
    (hv : quadraticForm n v = 1) (hw : quadraticForm n w = 1) : Spin n :=
  ⟨ι (quadraticForm n) v * ι (quadraticForm n) w, pair_mem_spin v w hv hw⟩

/-- A coordinate unit vector, used for concrete spin elements. -/
def axis {n : ℕ} (i : Fin n) : Fin n → ℝ := Pi.single i 1

@[simp] theorem quadraticForm_axis {n : ℕ} (i : Fin n) :
    quadraticForm n (axis i) = 1 := by
  classical
  simp [quadraticForm_apply, axis, Pi.single_apply]

/-- Distinct coordinate axes are orthogonal for the actual quadratic form. -/
theorem axes_orthogonal {n : ℕ} (i j : Fin n) (hij : i ≠ j) :
    (quadraticForm n).IsOrtho (axis i) (axis j) := by
  classical
  simp only [QuadraticMap.isOrtho_def, quadraticForm_apply, Pi.add_apply,
    ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro k _
  by_cases hki : k = i <;> by_cases hkj : k = j <;>
    simp_all [axis, Pi.single_apply]

/-- A pair of orthogonal positive unit vectors squares to the Clifford scalar `-1`. -/
theorem pair_sq_of_orthogonal {n : ℕ} (v w : Fin n → ℝ)
    (hv : quadraticForm n v = 1) (hw : quadraticForm n w = 1)
    (horth : (quadraticForm n).IsOrtho v w) :
    ((pair v w hv hw : Spin n) : Clifford n) ^ 2 = -1 := by
  change (ι (quadraticForm n) v * ι (quadraticForm n) w) ^ 2 = -1
  have hcomm := ι_mul_ι_comm_of_isOrtho horth
  calc
    (ι (quadraticForm n) v * ι (quadraticForm n) w) ^ 2 =
        (ι (quadraticForm n) v * ι (quadraticForm n) w) *
          (ι (quadraticForm n) v * ι (quadraticForm n) w) := pow_two _
    _ = -(ι (quadraticForm n) w * (ι (quadraticForm n) v * ι (quadraticForm n) v) *
          ι (quadraticForm n) w) := by nth_rw 1 [hcomm]; noncomm_ring
    _ = -1 := by rw [ι_sq_scalar, hv, map_one, mul_one, ι_sq_scalar, hw, map_one]

/-- Opposite unit vectors yield the nontrivial central scalar `-1`. -/
theorem neg_one_mem_spin {n : ℕ} (i : Fin n) : (-1 : Clifford n) ∈ spinGroup (quadraticForm n) := by
  have hneg : quadraticForm n (-axis i) = 1 := by
    rw [QuadraticMap.map_neg, quadraticForm_axis]
  have hp := pair_mem_spin (axis i) (-axis i) (quadraticForm_axis i) hneg
  simpa only [map_neg, mul_neg, ι_sq_scalar, quadraticForm_axis, map_one] using hp

/-- A concrete element whose Clifford value is `-1`. -/
def minusOne {n : ℕ} (i : Fin n) : Spin n := ⟨-1, neg_one_mem_spin i⟩

@[simp] theorem minusOne_val {n : ℕ} (i : Fin n) :
    (minusOne i : Clifford n) = -1 := rfl

/-- The constructed spin carrier is genuinely nontrivial whenever `n > 0`. -/
theorem minusOne_ne_one {n : ℕ} (i : Fin n) : minusOne i ≠ 1 := by
  intro h
  have he : (-1 : Clifford n) = 1 := congrArg Subtype.val h
  have hz : algebraMap ℝ (Clifford n) (2 : ℝ) = 0 := by
    simpa only [map_ofNat, neg_eq_iff_add_eq_zero, one_add_one_eq_two] using he
  have hinj := (algebraMap ℝ (Clifford n)).injective
  have : (2 : ℝ) = 0 := hinj (hz.trans (map_zero _).symm)
  norm_num at this

example : ((pair (axis (0 : Fin 10)) (axis 1) (quadraticForm_axis 0)
    (quadraticForm_axis 1) : Spin 10) : Clifford 10) ^ 2 = -1 :=
  pair_sq_of_orthogonal _ _ _ _ (axes_orthogonal 0 1 (by decide))

example : minusOne (0 : Fin 10) ≠ 1 := minusOne_ne_one _
example : (minusOne (0 : Fin 10) : Clifford 10) = -1 := rfl

#check Spin
#check cliffordCoordinates
#check pair
example : Module.finrank ℝ (Clifford 10) = 1024 := by simp
example : IsTopologicalGroup (Spin 10) := inferInstance
example : T2Space (Spin 10) := inferInstance

assert_pure_kernel clifford_finrank
assert_pure_kernel cliffordCoordinates
assert_pure_kernel spinTopologicalGroup
assert_pure_kernel unit_vector_star_mul
assert_pure_kernel pair_mem_spin
assert_pure_kernel minusOne_ne_one
assert_pure_kernel axes_orthogonal
assert_pure_kernel pair_sq_of_orthogonal

end PhysProof.EuclideanSpin
