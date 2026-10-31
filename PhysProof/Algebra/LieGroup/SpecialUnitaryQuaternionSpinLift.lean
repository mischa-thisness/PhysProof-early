import PhysProof.Algebra.LieGroup.SpecialUnitaryQuaternionSurjective
import PhysProof.Algebra.LieGroup.SpecialUnitarySpinLift

/-!
# The actual quaternion identification SU(2) × SU(2) ≃ Spin(4)

The quaternion action has a pointed continuous lift through the actual Spin
covering. Covering uniqueness proves its multiplication law. A separately
computed Clifford circle fixes the decisive sign: the diagonal negative pair
lifts to the actual scalar `minusOne`. Only after that calculation do the
proved action kernel and two-point Spin fibers yield a group equivalence and
a homeomorphism. All carriers, coordinate conventions and topologies are preserved.
-/

noncomputable section
namespace PhysProof.SpecialUnitaryQuaternionSpinLift

open SpecialUnitaryQuaternionAction SpecialUnitaryQuaternionSurjective
open SpecialUnitaryGroup.SU2 EuclideanSpin CliffordAlgebra
open WithLp (toLp ofLp)

abbrev QuaternionPair := SU2 × SU2

local instance sourceSimplyConnected : SimplyConnectedSpace QuaternionPair := by
  letI : SimplyConnectedSpace SU2 := SpecialUnitarySpinLift.native_simplyConnected 2
  exact TwoChartSimplyConnected.simplyConnected_prod

local instance sourceLocPathConnected : LocallyPathConnectedSpace QuaternionPair := by
  letI : LocallyPathConnectedSpace SU2 := SpecialUnitaryLocPathConnected.locPathConnected 2
  exact SpecialUnitaryLocPathConnected.locPathConnected_prod

/-- The actual quaternion action admits a unique continuous lift fixing identity. -/
theorem existsUnique_pointedLift :
    ∃! F : C(QuaternionPair, Spin 4),
      F 1 = 1 ∧ toSpecialOrthogonal 4 ∘ F = quaternionAction :=
  (toSpecialOrthogonal_isCoveringMap 4).existsUnique_continuousMap_lifts
    ⟨quaternionAction, continuous_quaternionAction⟩ 1 1 (by simp)

def pointedLift : C(QuaternionPair, Spin 4) := Classical.choose existsUnique_pointedLift

@[simp] theorem pointedLift_one : pointedLift 1 = 1 :=
  (Classical.choose_spec existsUnique_pointedLift).1.1

@[simp] theorem pointedLift_projection (p : QuaternionPair) :
    toSpecialOrthogonal 4 (pointedLift p) = quaternionAction p :=
  congrFun (Classical.choose_spec existsUnique_pointedLift).1.2 p

/-- Multiplication is earned by uniqueness of translates of the lift. -/
theorem pointedLift_mul (a b : QuaternionPair) :
    pointedLift (a * b) = pointedLift a * pointedLift b := by
  have he : (fun x => pointedLift (a * x)) =
      (fun x => pointedLift a * pointedLift x) :=
    (toSpecialOrthogonal_isCoveringMap 4).eq_of_comp_eq
      (pointedLift.continuous.comp (continuous_const.mul continuous_id))
      (continuous_const.mul pointedLift.continuous)
      (by funext x; simp only [Function.comp_apply, pointedLift_projection, map_mul])
      1 (by simp only [mul_one, pointedLift_one])
  exact congrFun he b

/-- The actual pointed quaternion lift, before any assertion of injectivity. -/
def quaternionSpinLift : QuaternionPair →* Spin 4 where
  toFun := pointedLift
  map_one' := pointedLift_one
  map_mul' := pointedLift_mul

#check quaternionSpinLift

@[simp] theorem quaternionSpinLift_projection (p : QuaternionPair) :
    toSpecialOrthogonal 4 (quaternionSpinLift p) = quaternionAction p :=
  pointedLift_projection p

theorem continuous_quaternionSpinLift : Continuous quaternionSpinLift :=
  pointedLift.continuous

/-- The actual diagonal unit-quaternion circle in the native SU(2) product. -/
def diagonalCircle (t : ℝ) : QuaternionPair :=
  (SpecialUnitaryGroup.nativeHomeomorph 2 (u1Subgroup t),
   SpecialUnitaryGroup.nativeHomeomorph 2 (u1Subgroup t))

theorem continuous_diagonalCircle : Continuous diagonalCircle :=
  ((SpecialUnitaryGroup.nativeHomeomorph 2).continuous.comp continuous_u1Subgroup).prodMk
    ((SpecialUnitaryGroup.nativeHomeomorph 2).continuous.comp continuous_u1Subgroup)

@[simp] theorem diagonalCircle_zero : diagonalCircle 0 = 1 := by
  rw [diagonalCircle, u1Subgroup_zero]
  rfl

@[simp] theorem diagonalCircle_pi :
    diagonalCircle Real.pi = (negativeIdentity, negativeIdentity) := by
  rw [diagonalCircle, u1Subgroup_pi]
  rfl

/-- The second unit normal rotates clockwise in the `j,k` plane. -/
def circleNormal (t : ℝ) : Fin 4 → ℝ := ![0, 0, Real.cos t, -Real.sin t]

theorem circleNormal_unit (t : ℝ) : quadraticForm 4 (circleNormal t) = 1 := by
  simp [quadraticForm_apply, Fin.sum_univ_four, circleNormal, Matrix.vecHead, Matrix.vecTail]
  nlinarith [Real.cos_sq_add_sin_sq t]

theorem continuous_circleNormal : Continuous circleNormal := by
  apply continuous_pi
  intro i
  fin_cases i <;> simp only [circleNormal] <;> fun_prop

/-- A concrete Clifford path with the same positive double-angle rotation. -/
def spinCircle (t : ℝ) : Spin 4 :=
  pair (axis 2) (circleNormal t) (quadraticForm_axis 2) (circleNormal_unit t)

theorem continuous_spinCircle : Continuous spinCircle := by
  have hc : Continuous (fun t => ι (quadraticForm 4) (circleNormal t)) :=
    (IsModuleTopology.continuous_of_linearMap (ι (quadraticForm 4))).comp
      continuous_circleNormal
  exact (continuous_const.mul hc).subtype_mk _

@[simp] theorem spinCircle_zero : spinCircle 0 = 1 := by
  have hn : circleNormal 0 = axis (2 : Fin 4) := by
    ext i
    fin_cases i <;> norm_num [circleNormal, axis, Pi.single_apply, Fin.ext_iff]
  apply Subtype.ext
  change ι (quadraticForm 4) (axis 2) * ι (quadraticForm 4) (circleNormal 0) = 1
  rw [hn, ι_sq_scalar, quadraticForm_axis, map_one]

/-- Its endpoint is the actual Clifford scalar -1, not a choice from an action fiber. -/
@[simp] theorem spinCircle_pi : spinCircle Real.pi = minusOne (0 : Fin 4) := by
  have hn : circleNormal Real.pi = -axis (2 : Fin 4) := by
    ext i
    fin_cases i <;> norm_num [circleNormal, axis, Pi.single_apply, Fin.ext_iff]
  apply Subtype.ext
  change ι (quadraticForm 4) (axis 2) * ι (quadraticForm 4) (circleNormal Real.pi) = -1
  rw [hn, map_neg, mul_neg, ι_sq_scalar, quadraticForm_axis, map_one]

/-- Polarization of the actual four-dimensional quadratic form in coordinates. -/
theorem polar_four (u v : Fin 4 → ℝ) :
    QuadraticMap.polar (quadraticForm 4) u v =
      2 * (u 0 * v 0 + u 1 * v 1 + u 2 * v 2 + u 3 * v 3) := by
  simp [QuadraticMap.polar, quadraticForm_apply, Fin.sum_univ_four,
    Matrix.vecHead, Matrix.vecTail]
  ring

/-- Direct Clifford conjugation verifies the sign and orientation of the full path. -/
theorem spinCircle_action (t : ℝ) (x : Fin 4 → ℝ) :
    vectorAction 4 (spinCircle t) x =
      ![x 0, x 1, Real.cos (2*t) * x 2 - Real.sin (2*t) * x 3,
        Real.sin (2*t) * x 2 + Real.cos (2*t) * x 3] := by
  rw [spinCircle, vectorAction_pair, polar_four, polar_four]
  ext i
  fin_cases i <;>
    simp [circleNormal, axis, Pi.single_apply, Fin.ext_iff,
      Matrix.vecHead, Matrix.vecTail, Real.cos_two_mul, Real.sin_two_mul]
  · ring
  · linear_combination -2 * x 3 * Real.cos_sq_add_sin_sq t

/-- Both continuous paths project to exactly the same actual SO(4) matrix. -/
theorem spinCircle_projection (t : ℝ) :
    toSpecialOrthogonal 4 (spinCircle t) = quaternionAction (diagonalCircle t) := by
  apply Subtype.ext
  apply Matrix.ext_iff_mulVec.mpr
  intro x
  rw [toSpecialOrthogonal_mulVec, spinCircle_action]
  exact (diagonal_circle_action t (toLp 2 x)).symm

/-- Covering uniqueness on the connected real line identifies the whole lifted circle. -/
theorem quaternionSpinLift_diagonalCircle (t : ℝ) :
    quaternionSpinLift (diagonalCircle t) = spinCircle t := by
  have he : (fun t => quaternionSpinLift (diagonalCircle t)) = spinCircle :=
    (toSpecialOrthogonal_isCoveringMap 4).eq_of_comp_eq
      (continuous_quaternionSpinLift.comp continuous_diagonalCircle) continuous_spinCircle
      (by funext t; simp only [Function.comp_apply, quaternionSpinLift_projection,
        spinCircle_projection])
      0 (by rw [diagonalCircle_zero, map_one, spinCircle_zero])
  exact congrFun he t

/-- The decisive diagonal sign is earned by the explicit Clifford path endpoint. -/
theorem quaternionSpinLift_diagonal_negative :
    quaternionSpinLift (negativeIdentity, negativeIdentity) = minusOne (0 : Fin 4) := by
  simpa only [diagonalCircle_pi, spinCircle_pi] using quaternionSpinLift_diagonalCircle Real.pi

/-- The vector-action kernel's other point is excluded from the lift kernel by its computed sign. -/
theorem quaternionSpinLift_injective : Function.Injective quaternionSpinLift := by
  apply quaternionSpinLift.ker_eq_bot_iff.mp
  apply le_antisymm ?_ bot_le
  intro p hp
  change p = 1
  have hl : quaternionSpinLift p = 1 := MonoidHom.mem_ker.mp hp
  have hq : p ∈ quaternionAction.ker := by
    rw [MonoidHom.mem_ker, ← quaternionSpinLift_projection, hl, map_one]
  rcases (mem_kernel_iff p).mp hq with h | h
  · exact h
  · rw [h, quaternionSpinLift_diagonal_negative] at hl
    exact False.elim (minusOne_ne_one 0 hl)

/-- Surjectivity of the action and the computed sign reach both points of every Spin fiber. -/
theorem quaternionSpinLift_surjective : Function.Surjective quaternionSpinLift := by
  intro g
  obtain ⟨p, hp⟩ := quaternionAction_surjective (toSpecialOrthogonal 4 g)
  have hf : g ∈ (toSpecialOrthogonal 4) ⁻¹' {toSpecialOrthogonal 4 (quaternionSpinLift p)} := by
    change toSpecialOrthogonal 4 g = _
    rw [quaternionSpinLift_projection, hp]
  rw [toSpecialOrthogonal_fiber_set (0 : Fin 4)] at hf
  rcases hf with h | h
  · exact ⟨p, h.symm⟩
  · refine ⟨p * (negativeIdentity, negativeIdentity), ?_⟩
    rw [map_mul, quaternionSpinLift_diagonal_negative]
    exact h.symm

/-- The actual group identification, proved only after the Clifford sign calculation. -/
def quaternionSpinEquiv : QuaternionPair ≃* Spin 4 :=
  MulEquiv.ofBijective quaternionSpinLift
    ⟨quaternionSpinLift_injective, quaternionSpinLift_surjective⟩

@[simp] theorem quaternionSpinEquiv_apply (p : QuaternionPair) :
    quaternionSpinEquiv p = quaternionSpinLift p := rfl

/-- Compactness of the native source upgrades the same map to a homeomorphism. -/
def quaternionSpinHomeomorph : QuaternionPair ≃ₜ Spin 4 := by
  letI : CompactSpace SU2 := (SpecialUnitaryGroup.nativeHomeomorph 2).compactSpace
  exact Continuous.homeoOfEquivCompactToT2 (f := quaternionSpinEquiv.toEquiv)
    continuous_quaternionSpinLift

@[simp] theorem quaternionSpinHomeomorph_apply (p : QuaternionPair) :
    quaternionSpinHomeomorph p = quaternionSpinLift p := rfl

theorem quaternionSpinHomeomorph_mul (p q : QuaternionPair) :
    quaternionSpinHomeomorph (p * q) =
      quaternionSpinHomeomorph p * quaternionSpinHomeomorph q := quaternionSpinLift.map_mul p q

/-- The diagonal sign is invisible to vectors but nonidentity in the actual Spin group. -/
theorem diagonal_sign_control :
    toSpecialOrthogonal 4 (quaternionSpinLift (negativeIdentity, negativeIdentity)) = 1 ∧
      quaternionSpinLift (negativeIdentity, negativeIdentity) = minusOne (0 : Fin 4) ∧
      quaternionSpinLift (negativeIdentity, negativeIdentity) ≠ 1 := by
  rw [quaternionSpinLift_diagonal_negative]
  exact ⟨toSpecialOrthogonal_minusOne 0, rfl, minusOne_ne_one 0⟩

/-- Neither individual negative factor is collapsed by the lift. -/
theorem individual_sign_controls :
    quaternionSpinLift (negativeIdentity, 1) ≠ 1 ∧
      quaternionSpinLift (1, negativeIdentity) ≠ 1 := by
  constructor
  · intro h
    apply SpecialUnitaryQuaternionAction.individual_sign_controls.2.1
    rw [← quaternionSpinLift_projection, h, map_one]
  · intro h
    apply SpecialUnitaryQuaternionAction.individual_sign_controls.2.2
    rw [← quaternionSpinLift_projection, h, map_one]

/-- The Pauli lift moves the real axis to the first imaginary quaternion axis. -/
theorem pauli_vector_control :
    vectorAction 4 (quaternionSpinLift
      (SpecialUnitaryGroup.nativeHomeomorph 2 pauliI, 1)) (ofLp quatOne) = ![0, 1, 0, 0] := by
  rw [← toSpecialOrthogonal_mulVec, quaternionSpinLift_projection]
  exact pauli_controls.1

/-- The explicitly nonidentity SO half-turn is reached by an actual Spin lift. -/
theorem halfTurn_control :
    ∃ g : Spin 4, toSpecialOrthogonal 4 g = coordinateHalfTurn ∧ g ≠ 1 := by
  obtain ⟨p, hp⟩ := quaternionAction_surjective coordinateHalfTurn
  refine ⟨quaternionSpinLift p, (quaternionSpinLift_projection p).trans hp, ?_⟩
  intro h
  apply coordinateHalfTurn_ne_one
  rw [← hp, ← quaternionSpinLift_projection, h, map_one]

example : Function.Bijective quaternionSpinLift :=
  ⟨quaternionSpinLift_injective, quaternionSpinLift_surjective⟩
example : quaternionSpinLift (negativeIdentity, negativeIdentity) ≠ 1 := diagonal_sign_control.2.2

assert_pure_kernel existsUnique_pointedLift
assert_pure_kernel pointedLift_mul
assert_pure_kernel quaternionSpinLift
assert_pure_kernel quaternionSpinLift_projection
assert_pure_kernel continuous_quaternionSpinLift
assert_pure_kernel circleNormal_unit
assert_pure_kernel continuous_spinCircle
assert_pure_kernel spinCircle_zero
assert_pure_kernel spinCircle_pi
assert_pure_kernel polar_four
assert_pure_kernel spinCircle_action
assert_pure_kernel spinCircle_projection
assert_pure_kernel quaternionSpinLift_diagonalCircle
assert_pure_kernel quaternionSpinLift_diagonal_negative
assert_pure_kernel quaternionSpinLift_injective
assert_pure_kernel quaternionSpinLift_surjective
assert_pure_kernel quaternionSpinEquiv
assert_pure_kernel quaternionSpinHomeomorph
assert_pure_kernel quaternionSpinHomeomorph_mul
assert_pure_kernel diagonal_sign_control
assert_pure_kernel individual_sign_controls
assert_pure_kernel pauli_vector_control
assert_pure_kernel halfTurn_control

#print axioms quaternionSpinLift_diagonalCircle
#print axioms quaternionSpinLift_diagonal_negative
#print axioms quaternionSpinLift_injective
#print axioms quaternionSpinLift_surjective
#print axioms quaternionSpinHomeomorph
#print axioms pauli_vector_control

end PhysProof.SpecialUnitaryQuaternionSpinLift
