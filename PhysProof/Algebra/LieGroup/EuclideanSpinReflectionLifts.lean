import PhysProof.Algebra.LieGroup.EuclideanSpinConjugation
import PhysProof.Algebra.LieGroup.SpecialOrthogonalReflections

/-!
# Actual spin lifts of special orthogonal matrices

Normalize the nonzero normals in the existing even Cartan–Dieudonné
factorization. Each pair has an actual Clifford spin lift, and multiplication
lifts the full matrix. This establishes existence of lifts without assuming
that every spin action has determinant one or asserting a covering theorem.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open SpecialOrthogonalReflections
open WithLp (ofLp toLp)

/-- The Clifford quadratic form is the squared Euclidean norm. -/
theorem quadraticForm_euclidean {n : ℕ} (v : Vec n) :
    quadraticForm n (ofLp v) = ‖v‖ ^ 2 := by
  simpa only [quadraticForm_apply, pow_two] using
    (EuclideanSpace.real_norm_sq_eq v).symm

/-- Its polarization is twice the genuine Euclidean inner product. -/
theorem polar_quadraticForm_euclidean {n : ℕ} (v w : Vec n) :
    QuadraticMap.polar (quadraticForm n) (ofLp v) (ofLp w) =
      2 * inner ℝ v w := by
  change quadraticForm n (ofLp (v + w)) - quadraticForm n (ofLp v) -
    quadraticForm n (ofLp w) = _
  rw [quadraticForm_euclidean, quadraticForm_euclidean, quadraticForm_euclidean]
  nlinarith [norm_add_sq_real v w]

/-- A reflection normal normalized in the Euclidean norm. -/
def unitNormal {n : ℕ} (v : Vec n) : Vec n := ‖v‖⁻¹ • v

theorem unitNormal_norm {n : ℕ} (v : Vec n) (hv : v ≠ 0) :
    ‖unitNormal v‖ = 1 := norm_smul_inv_norm hv

theorem unitNormal_quadraticForm {n : ℕ} (v : Vec n) (hv : v ≠ 0) :
    quadraticForm n (ofLp (unitNormal v)) = 1 := by
  rw [quadraticForm_euclidean, unitNormal_norm v hv, one_pow]

theorem unitNormal_span {n : ℕ} (v : Vec n) (hv : v ≠ 0) :
    ℝ ∙ unitNormal v = ℝ ∙ v := by
  exact Submodule.span_singleton_smul_eq
    (isUnit_iff_ne_zero.mpr (inv_ne_zero (norm_ne_zero_iff.mpr hv))) v

/-- The normalized Clifford formula is exactly reflection in the original line. -/
theorem lineReflection_ofLp {n : ℕ} (v : Vec n) (hv : v ≠ 0) (x : Vec n) :
    ofLp ((ℝ ∙ v).reflection x) =
      QuadraticMap.polar (quadraticForm n) (ofLp (unitNormal v)) (ofLp x) •
        ofLp (unitNormal v) - ofLp x := by
  have h := Submodule.reflection_singleton_apply (𝕜 := ℝ) (unitNormal v) x
  simp only [unitNormal_span v hv, unitNormal_norm v hv, RCLike.ofReal_one,
    one_pow, div_one] at h
  rw [h, polar_quadraticForm_euclidean]
  ext i
  simp only [PiLp.sub_apply, PiLp.smul_apply, smul_eq_mul, nsmul_eq_mul,
    Nat.cast_ofNat, Pi.sub_apply, Pi.smul_apply]
  ring

/-- The reflection matrix acts as the hyperplane reflection used to define it. -/
theorem reflectionMatrix_mulVec {n : ℕ} (v x : Vec n) :
    (reflectionMatrix v).mulVec (ofLp x) = ofLp ((ℝ ∙ v)ᗮ.reflection x) := by
  have h := congrArg (fun T : Vec n →ₗ[ℝ] Vec n => ofLp (T x))
    (Matrix.toEuclideanLin.apply_symm_apply ((ℝ ∙ v)ᗮ.reflection.toLinearMap))
  exact h

/-- An actual spin element lifting the pair of hyperplane reflections. -/
def reflectionPairLift {n : ℕ} (v w : Vec n) (hv : v ≠ 0) (hw : w ≠ 0) : Spin n :=
  pair (ofLp (unitNormal v)) (ofLp (unitNormal w))
    (unitNormal_quadraticForm v hv) (unitNormal_quadraticForm w hw)

/-- Two line-reflection signs cancel, giving the exact specified SO matrix. -/
theorem reflectionPairLift_action {n : ℕ} (v w : Vec n)
    (hv : v ≠ 0) (hw : w ≠ 0) (x : Vec n) :
    vectorAction n (reflectionPairLift v w hv hw) (ofLp x) =
      (reflectionPair v w hv hw).val.mulVec (ofLp x) := by
  rw [reflectionPairLift, vectorAction_pair,
    ← lineReflection_ofLp w hw x,
    ← lineReflection_ofLp v hv ((ℝ ∙ w).reflection x)]
  change ofLp ((ℝ ∙ v).reflection ((ℝ ∙ w).reflection x)) =
    (reflectionMatrix v * reflectionMatrix w).mulVec (ofLp x)
  rw [← Matrix.mulVec_mulVec, reflectionMatrix_mulVec, reflectionMatrix_mulVec,
    Submodule.reflection_orthogonal_apply, Submodule.reflection_orthogonal_apply]
  simp only [WithLp.toLp_ofLp, map_neg, neg_neg]

/-- Every even product of genuine reflections has an actual spin lift. -/
theorem exists_spin_lift_even_reflections {n : ℕ} (l : List (Vec n))
    (hl : ∀ v ∈ l, v ≠ 0) (he : Even l.length) :
    ∃ g : Spin n, ∀ x : Fin n → ℝ,
      vectorAction n g x = (l.map reflectionMatrix).prod.mulVec x := by
  induction l using List.twoStepInduction with
  | nil =>
    refine ⟨1, ?_⟩
    intro x
    simp
  | singleton v =>
    obtain ⟨k, hk⟩ := he
    simp only [List.length_singleton] at hk
    omega
  | cons_cons v w l ih _ =>
    have hv : v ≠ 0 := hl v (by simp)
    have hw : w ≠ 0 := hl w (by simp)
    have ht : ∀ z ∈ l, z ≠ 0 := fun z hz => hl z (by simp [hz])
    have ht_even : Even l.length := by
      obtain ⟨k, hk⟩ := he
      refine ⟨k - 1, ?_⟩
      simp only [List.length_cons] at hk
      omega
    obtain ⟨g, hg⟩ := ih ht ht_even
    refine ⟨reflectionPairLift v w hv hw * g, ?_⟩
    intro x
    rw [map_mul]
    change vectorAction n (reflectionPairLift v w hv hw) (vectorAction n g x) = _
    rw [hg x]
    have hp := reflectionPairLift_action v w hv hw
      (toLp 2 ((l.map reflectionMatrix).prod.mulVec x))
    change vectorAction n (reflectionPairLift v w hv hw)
      ((l.map reflectionMatrix).prod.mulVec x) =
      (reflectionMatrix v * reflectionMatrix w).mulVec
        ((l.map reflectionMatrix).prod.mulVec x) at hp
    rw [hp, Matrix.mulVec_mulVec]
    simp only [List.map_cons, List.prod_cons, Matrix.mul_assoc]

/-- Every actual special orthogonal matrix admits a Clifford spin lift. -/
theorem exists_spin_lift_specialOrthogonal {n : ℕ} (A : SpecialOrthogonalGroup n) :
    ∃ g : Spin n, ∀ x : Fin n → ℝ, vectorAction n g x = A.val.mulVec x := by
  obtain ⟨l, hl, _, he, hA⟩ := exists_even_reflection_factorization A
  obtain ⟨g, hg⟩ := exists_spin_lift_even_reflections l hl he
  exact ⟨g, fun x => (hg x).trans (congrArg (fun M => M.mulVec x) hA.symm)⟩

/-- In dimension zero, the identity element already lifts every SO matrix. -/
theorem zero_dimensional_identity_lift (A : SpecialOrthogonalGroup 0) :
    ∀ x : Fin 0 → ℝ, vectorAction 0 (1 : Spin 0) x = A.val.mulVec x := by
  intro x
  ext i
  exact Fin.elim0 i

/-- Determinant one forces the one-dimensional matrix to be the identity. -/
theorem one_dimensional_specialOrthogonal_eq_one (A : SpecialOrthogonalGroup 1) :
    A = 1 := by
  apply Subtype.ext
  ext i j
  fin_cases i
  fin_cases j
  simpa only [Matrix.det_fin_one, Matrix.one_apply_eq] using A.property.2

/-- In dimension one the identity spin lift also suffices. -/
theorem one_dimensional_identity_lift (A : SpecialOrthogonalGroup 1) :
    ∀ x : Fin 1 → ℝ, vectorAction 1 (1 : Spin 1) x = A.val.mulVec x := by
  rw [one_dimensional_specialOrthogonal_eq_one A]
  intro x
  change vectorAction 1 (1 : Spin 1) x = (1 : Matrix (Fin 1) (Fin 1) ℝ).mulVec x
  simp

/-- The standard positive coordinate vectors, viewed in the Euclidean norm. -/
def euclideanAxis {n : ℕ} (i : Fin n) : Vec n := toLp 2 (axis i)

theorem euclideanAxis_ne_zero {n : ℕ} (i : Fin n) : euclideanAxis i ≠ 0 := by
  intro h
  have hq := quadraticForm_axis i
  have hz : axis i = 0 := congrArg ofLp h
  rw [hz] at hq
  simp at hq

theorem euclideanAxis_norm {n : ℕ} (i : Fin n) : ‖euclideanAxis i‖ = 1 := by
  have h : ‖euclideanAxis i‖ ^ 2 = 1 := by
    rw [← quadraticForm_euclidean]
    exact quadraticForm_axis i
  nlinarith [norm_nonneg (euclideanAxis i)]

theorem unitNormal_euclideanAxis {n : ℕ} (i : Fin n) :
    unitNormal (euclideanAxis i) = euclideanAxis i := by
  simp [unitNormal, euclideanAxis_norm]

/-- The actual coordinate-pair lift reverses its first axis. -/
theorem coordinate_halfTurn_lift_moves_axis :
    vectorAction 2 (reflectionPairLift (euclideanAxis 0) (euclideanAxis 1)
      (euclideanAxis_ne_zero 0) (euclideanAxis_ne_zero 1)) (axis 0) = -axis 0 := by
  simp only [reflectionPairLift, unitNormal_euclideanAxis]
  exact vectorAction_pair_axis_left 0 1 (by decide)

/-- This lift has a nonidentity image, so lift existence is not confined to the kernel. -/
theorem coordinate_halfTurn_lift_nontrivial :
    vectorAction 2 (reflectionPairLift (euclideanAxis 0) (euclideanAxis 1)
      (euclideanAxis_ne_zero 0) (euclideanAxis_ne_zero 1)) ≠ 1 := by
  intro h
  have hm := coordinate_halfTurn_lift_moves_axis
  rw [h] at hm
  have h0 := congrArg (fun x : Fin 2 → ℝ => x 0) hm
  norm_num [axis] at h0

#check reflectionPairLift
#check exists_spin_lift_specialOrthogonal

example (A : SpecialOrthogonalGroup 0) :
    ∃ g : Spin 0, ∀ x, vectorAction 0 g x = A.val.mulVec x :=
  ⟨1, zero_dimensional_identity_lift A⟩

example (A : SpecialOrthogonalGroup 1) :
    ∃ g : Spin 1, ∀ x, vectorAction 1 g x = A.val.mulVec x :=
  ⟨1, one_dimensional_identity_lift A⟩

assert_pure_kernel unitNormal_quadraticForm
assert_pure_kernel reflectionPairLift_action
assert_pure_kernel exists_spin_lift_even_reflections
assert_pure_kernel exists_spin_lift_specialOrthogonal
assert_pure_kernel zero_dimensional_identity_lift
assert_pure_kernel one_dimensional_identity_lift
assert_pure_kernel coordinate_halfTurn_lift_moves_axis
assert_pure_kernel coordinate_halfTurn_lift_nontrivial

#print axioms exists_spin_lift_specialOrthogonal
#print axioms coordinate_halfTurn_lift_nontrivial

end PhysProof.EuclideanSpin
