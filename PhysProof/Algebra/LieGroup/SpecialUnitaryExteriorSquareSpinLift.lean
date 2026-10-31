import PhysProof.Algebra.LieGroup.SpecialUnitaryExteriorSquareKernel
import PhysProof.Algebra.LieGroup.SpecialUnitarySpinLift

/-!
# The faithful exterior-square lift SU(4) → Spin(6)

The concrete six-dimensional exterior-square action has a unique continuous
pointed lift through the actual Spin covering. Covering uniqueness earns the
multiplication law. An explicit Clifford circle projects to the balanced SU(4)
circle with angle `-2t`, and its endpoint proves that negative identity lifts to
scalar minus-one. Only then does the proved two-point action kernel give
injectivity. This leaf does not assert surjectivity or a group equivalence.
-/

noncomputable section
namespace PhysProof.SpecialUnitaryExteriorSquareSpinLift

open SpecialUnitaryRealification SpecialUnitaryExteriorSquareAction
open SpecialUnitaryExteriorSquareKernel EuclideanSpin CliffordAlgebra
open Matrix
open WithLp (toLp ofLp)

local instance sourceSimplyConnected : SimplyConnectedSpace SU4 :=
  SpecialUnitarySpinLift.native_simplyConnected 4

local instance sourceLocPathConnected : LocallyPathConnectedSpace SU4 :=
  SpecialUnitaryLocPathConnected.locPathConnected 4

/-- The actual exterior-square action admits a unique continuous lift fixing identity. -/
theorem existsUnique_pointedLift :
    ∃! F : C(SU4, Spin 6), F 1 = 1 ∧ toSpecialOrthogonal 6 ∘ F = exteriorSquareAction :=
  (toSpecialOrthogonal_isCoveringMap 6).existsUnique_continuousMap_lifts
    ⟨exteriorSquareAction, continuous_exteriorSquareAction⟩ 1 1 (by simp)

/-- Select the earned continuous lift before deriving its algebraic properties. -/
def pointedLift : C(SU4, Spin 6) := Classical.choose existsUnique_pointedLift

@[simp] theorem pointedLift_one : pointedLift 1 = 1 :=
  (Classical.choose_spec existsUnique_pointedLift).1.1

@[simp] theorem pointedLift_projection (U : SU4) :
    toSpecialOrthogonal 6 (pointedLift U) = exteriorSquareAction U :=
  congrFun (Classical.choose_spec existsUnique_pointedLift).1.2 U

/-- Translates of the lift agree by uniqueness over connected native SU(4). -/
theorem pointedLift_mul (U V : SU4) : pointedLift (U * V) = pointedLift U * pointedLift V := by
  have he : (fun x => pointedLift (U * x)) = (fun x => pointedLift U * pointedLift x) :=
    (toSpecialOrthogonal_isCoveringMap 6).eq_of_comp_eq
      (pointedLift.continuous.comp (continuous_const.mul continuous_id))
      (continuous_const.mul pointedLift.continuous)
      (by funext x; simp only [Function.comp_apply, pointedLift_projection, map_mul])
      1 (by simp only [mul_one, pointedLift_one])
  exact congrFun he V

/-- The actual pointed lift into the six-dimensional Clifford Spin group. -/
def exteriorSpinLift : SU4 →* Spin 6 where
  toFun := pointedLift
  map_one' := pointedLift_one
  map_mul' := pointedLift_mul

#check exteriorSpinLift

@[simp] theorem exteriorSpinLift_projection (U : SU4) :
    toSpecialOrthogonal 6 (exteriorSpinLift U) = exteriorSquareAction U :=
  pointedLift_projection U

theorem continuous_exteriorSpinLift : Continuous exteriorSpinLift := pointedLift.continuous

/-- The prescribed vector projection determines this continuous homomorphism uniquely. -/
theorem exteriorSpinLift_unique (f : SU4 →* Spin 6) (hf : Continuous f)
    (hproj : (toSpecialOrthogonal 6).comp f = exteriorSquareAction) :
    f = exteriorSpinLift := by
  apply MonoidHom.ext
  have he : (f : SU4 → Spin 6) = exteriorSpinLift :=
    (toSpecialOrthogonal_isCoveringMap 6).eq_of_comp_eq hf continuous_exteriorSpinLift
      (by
        funext U
        exact (DFunLike.congr_fun hproj U).trans (exteriorSpinLift_projection U).symm)
      1 (by rw [map_one, map_one])
  exact congrFun he

/-- The full interleaved coordinates, including the four axes fixed by the circle. -/
theorem realCoordinates_six (z : MixedSpace) :
    ofLp (realCoordinates 3 z) = ![(z 0).re, (z 0).im, (z 1).re, (z 1).im,
      (z 2).re, (z 2).im] := by
  ext i
  fin_cases i
  · exact realCoordinates_eval z 0 0
  · exact realCoordinates_eval z 0 1
  · exact realCoordinates_eval z 1 0
  · exact realCoordinates_eval z 1 1
  · exact realCoordinates_eval z 2 0
  · exact realCoordinates_eval z 2 1

/-- The balanced circle fixes four real axes and rotates the last plane through `-2t`. -/
theorem balancedCircle_action (t : ℝ) (z : MixedSpace) :
    (exteriorSquareAction (balancedCircle t)).val *ᵥ ofLp (realCoordinates 3 z) =
      ![(z 0).re, (z 0).im, (z 1).re, (z 1).im,
        Real.cos (2*t) * (z 2).re + Real.sin (2*t) * (z 2).im,
        -Real.sin (2*t) * (z 2).re + Real.cos (2*t) * (z 2).im] := by
  rw [exteriorSquareAction_coordinates, balancedCircle_mixed, balancedCircle_scalar,
    realCoordinates_six]
  ext i
  fin_cases i
  · rfl
  · rfl
  · rfl
  · rfl
  · change (((Real.cos (2*t) : ℂ) - (Real.sin (2*t) : ℂ) * Complex.I) * z 2).re =
      Real.cos (2*t) * (z 2).re + Real.sin (2*t) * (z 2).im
    simp only [Complex.mul_re, Complex.sub_re, Complex.sub_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im, Complex.mul_im]
    ring
  · change (((Real.cos (2*t) : ℂ) - (Real.sin (2*t) : ℂ) * Complex.I) * z 2).im =
      -Real.sin (2*t) * (z 2).re + Real.cos (2*t) * (z 2).im
    simp only [Complex.mul_re, Complex.sub_re, Complex.sub_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im, Complex.mul_im]
    ring

/-- A second unit normal turning counterclockwise in the final coordinate plane. -/
def circleNormal (t : ℝ) : Fin 6 → ℝ := ![0, 0, 0, 0, Real.cos t, Real.sin t]

theorem circleNormal_unit (t : ℝ) : quadraticForm 6 (circleNormal t) = 1 := by
  simp [quadraticForm_apply, Fin.sum_univ_succ, circleNormal]
  nlinarith [Real.cos_sq_add_sin_sq t]

theorem continuous_circleNormal : Continuous circleNormal := by
  apply continuous_pi
  intro i
  fin_cases i <;> simp only [circleNormal] <;> fun_prop

/-- Product of two actual Clifford unit vectors, with the required negative double angle. -/
def spinCircle (t : ℝ) : Spin 6 :=
  pair (axis 4) (circleNormal t) (quadraticForm_axis 4) (circleNormal_unit t)

theorem continuous_spinCircle : Continuous spinCircle := by
  have hc : Continuous (fun t => ι (quadraticForm 6) (circleNormal t)) :=
    (IsModuleTopology.continuous_of_linearMap (ι (quadraticForm 6))).comp continuous_circleNormal
  exact (continuous_const.mul hc).subtype_mk _

@[simp] theorem spinCircle_zero : spinCircle 0 = 1 := by
  have hn : circleNormal 0 = axis (4 : Fin 6) := by
    ext i
    fin_cases i <;> norm_num [circleNormal, axis, Pi.single_apply, Fin.ext_iff]
  apply Subtype.ext
  change ι (quadraticForm 6) (axis 4) * ι (quadraticForm 6) (circleNormal 0) = 1
  rw [hn, ι_sq_scalar, quadraticForm_axis, map_one]

/-- The endpoint is computed as the actual scalar -1 in the Clifford algebra. -/
@[simp] theorem spinCircle_pi : spinCircle Real.pi = minusOne (0 : Fin 6) := by
  have hn : circleNormal Real.pi = -axis (4 : Fin 6) := by
    ext i
    fin_cases i <;> norm_num [circleNormal, axis, Pi.single_apply, Fin.ext_iff]
  apply Subtype.ext
  change ι (quadraticForm 6) (axis 4) * ι (quadraticForm 6) (circleNormal Real.pi) = -1
  rw [hn, map_neg, mul_neg, ι_sq_scalar, quadraticForm_axis, map_one]

/-- Polarization of the actual six-dimensional Euclidean quadratic form. -/
theorem polar_six (u v : Fin 6 → ℝ) :
    QuadraticMap.polar (quadraticForm 6) u v = 2 *
      (u 0 * v 0 + u 1 * v 1 + u 2 * v 2 + u 3 * v 3 + u 4 * v 4 + u 5 * v 5) := by
  simp [QuadraticMap.polar, quadraticForm_apply, Fin.sum_univ_succ]
  ring

/-- Direct Clifford conjugation fixes every sign and every coordinate of the rotation. -/
theorem spinCircle_action (t : ℝ) (x : Fin 6 → ℝ) :
    vectorAction 6 (spinCircle t) x =
      ![x 0, x 1, x 2, x 3, Real.cos (2*t) * x 4 + Real.sin (2*t) * x 5,
        -Real.sin (2*t) * x 4 + Real.cos (2*t) * x 5] := by
  rw [spinCircle, vectorAction_pair, polar_six, polar_six]
  ext i
  fin_cases i <;>
    simp [circleNormal, axis, Fin.ext_iff,
      Matrix.vecHead, Matrix.vecTail, Real.cos_two_mul, Real.sin_two_mul]
  · ring
  · linear_combination -2 * x 5 * Real.cos_sq_add_sin_sq t

/-- The two concrete circles project to the same entire SO(6) matrix. -/
theorem spinCircle_projection (t : ℝ) :
    toSpecialOrthogonal 6 (spinCircle t) = exteriorSquareAction (balancedCircle t) := by
  apply Subtype.ext
  apply Matrix.ext_iff_mulVec.mpr
  intro x
  let z := (realCoordinates 3).symm (toLp 2 x)
  have hx : ofLp (realCoordinates 3 z) = x :=
    congrArg ofLp ((realCoordinates 3).apply_symm_apply (toLp 2 x))
  rw [← hx, toSpecialOrthogonal_mulVec, spinCircle_action, balancedCircle_action,
    realCoordinates_six]
  rfl

/-- Covering uniqueness over the real line identifies the actual lifted balanced circle. -/
theorem exteriorSpinLift_balancedCircle (t : ℝ) :
    exteriorSpinLift (balancedCircle t) = spinCircle t := by
  have he : (fun t => exteriorSpinLift (balancedCircle t)) = spinCircle :=
    (toSpecialOrthogonal_isCoveringMap 6).eq_of_comp_eq
      (continuous_exteriorSpinLift.comp continuous_balancedCircle) continuous_spinCircle
      (by funext t; simp only [Function.comp_apply, exteriorSpinLift_projection,
        spinCircle_projection])
      0 (by rw [balancedCircle_zero, map_one, spinCircle_zero])
  exact congrFun he t

/-- Negative identity is the nontrivial Clifford scalar, earned by the circle endpoint. -/
theorem exteriorSpinLift_negativeIdentity :
    exteriorSpinLift negativeIdentity = minusOne (0 : Fin 6) := by
  simpa only [balancedCircle_pi, spinCircle_pi] using exteriorSpinLift_balancedCircle Real.pi

/-- The nonidentity point of the action kernel has a nonidentity lift, so this lift is faithful. -/
theorem exteriorSpinLift_injective : Function.Injective exteriorSpinLift := by
  apply exteriorSpinLift.ker_eq_bot_iff.mp
  apply le_antisymm ?_ bot_le
  intro U hU
  change U = 1
  have hl : exteriorSpinLift U = 1 := MonoidHom.mem_ker.mp hU
  have ha : U ∈ exteriorSquareAction.ker := by
    rw [MonoidHom.mem_ker, ← exteriorSpinLift_projection, hl, map_one]
  rcases (mem_kernel_iff U).mp ha with h | h
  · exact h
  · rw [h, exteriorSpinLift_negativeIdentity] at hl
    exact False.elim (minusOne_ne_one 0 hl)

/-- The vector representation of this lift is the constructed real exterior action. -/
theorem exteriorSpinLift_vectorAction (U : SU4) (z : MixedSpace) :
    vectorAction 6 (exteriorSpinLift U) (ofLp (realCoordinates 3 z)) =
      ofLp (realCoordinates 3 (mixedAction U z)) := by
  rw [← toSpecialOrthogonal_mulVec, exteriorSpinLift_projection]
  exact exteriorSquareAction_coordinates U z

/-- The two native SU(4) signs are distinguished in Spin despite identical vector action. -/
theorem negative_sign_control :
    toSpecialOrthogonal 6 (exteriorSpinLift negativeIdentity) = 1 ∧
      exteriorSpinLift negativeIdentity = minusOne (0 : Fin 6) ∧
      exteriorSpinLift negativeIdentity ≠ 1 := by
  rw [exteriorSpinLift_negativeIdentity]
  exact ⟨toSpecialOrthogonal_minusOne 0, rfl, minusOne_ne_one 0⟩

/-- The actual central quarter-turn still acts as minus identity on all six vectors. -/
theorem quarterIdentity_control :
    (toSpecialOrthogonal 6 (exteriorSpinLift quarterIdentity)).val = -1 ∧
      exteriorSpinLift quarterIdentity ≠ 1 := by
  refine ⟨?_, ?_⟩
  · rw [exteriorSpinLift_projection]
    exact central_action_controls.2.1
  · intro h
    apply quarterIdentity_not_mem_kernel
    rw [MonoidHom.mem_ker, ← exteriorSpinLift_projection, h, map_one]

/-- The midpoint of the concrete lifted circle has a genuinely nonidentity vector action. -/
theorem halfTurn_control : exteriorSpinLift (balancedCircle (Real.pi / 2)) ≠ 1 := by
  intro h
  apply SpecialUnitaryExteriorSquareAction.halfTurn_control.2
  rw [← exteriorSpinLift_projection, h, map_one]

example : exteriorSpinLift 1 = 1 := exteriorSpinLift.map_one
example : exteriorSpinLift negativeIdentity ≠ 1 := negative_sign_control.2.2
example : exteriorSpinLift quarterIdentity ≠ 1 := quarterIdentity_control.2

assert_pure_kernel existsUnique_pointedLift
assert_pure_kernel pointedLift_mul
assert_pure_kernel exteriorSpinLift
assert_pure_kernel exteriorSpinLift_projection
assert_pure_kernel continuous_exteriorSpinLift
assert_pure_kernel exteriorSpinLift_unique
assert_pure_kernel realCoordinates_six
assert_pure_kernel balancedCircle_action
assert_pure_kernel circleNormal_unit
assert_pure_kernel continuous_spinCircle
assert_pure_kernel spinCircle_zero
assert_pure_kernel spinCircle_pi
assert_pure_kernel polar_six
assert_pure_kernel spinCircle_action
assert_pure_kernel spinCircle_projection
assert_pure_kernel exteriorSpinLift_balancedCircle
assert_pure_kernel exteriorSpinLift_negativeIdentity
assert_pure_kernel exteriorSpinLift_injective
assert_pure_kernel exteriorSpinLift_vectorAction
assert_pure_kernel negative_sign_control
assert_pure_kernel quarterIdentity_control
assert_pure_kernel halfTurn_control

#print axioms exteriorSpinLift_unique
#print axioms exteriorSpinLift_balancedCircle
#print axioms exteriorSpinLift_negativeIdentity
#print axioms exteriorSpinLift_injective
#print axioms exteriorSpinLift_vectorAction
#print axioms quarterIdentity_control

end PhysProof.SpecialUnitaryExteriorSquareSpinLift
