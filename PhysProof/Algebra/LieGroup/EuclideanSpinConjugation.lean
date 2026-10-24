import PhysProof.Algebra.LieGroup.EuclideanSpin

/-!
# The actual vector action of Euclidean Clifford spin groups

Clifford conjugation preserves the embedded vector space. An explicit linear
projection through the exterior algebra extracts those vectors and gives a
continuous quadratic-form-preserving action. The scalar -1 acts trivially,
while concrete products of coordinate vectors do not commute. No full kernel,
surjectivity, covering, compactness or connectedness theorem is assumed here.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open CliffordAlgebra

local instance : Invertible (2 : ℝ) := invertibleOfNonzero (by norm_num)

/-- Extract the degree-one vector after the canonical exterior comparison. -/
def vectorProjection (n : ℕ) : Clifford n →ₗ[ℝ] (Fin n → ℝ) :=
  ExteriorAlgebra.ιInv.comp (equivExterior (quadraticForm n)).toLinearMap

@[simp] theorem vectorProjection_iota (n : ℕ) (v : Fin n → ℝ) :
    vectorProjection n (ι (quadraticForm n) v) = v := by
  change ExteriorAlgebra.ιInv (changeForm
    (changeForm.associated_neg_proof (Q := quadraticForm n)) (ι (quadraticForm n) v)) = v
  rw [changeForm_ι]
  exact ExteriorAlgebra.ι_leftInverse v

theorem iota_injective (n : ℕ) : Function.Injective (ι (quadraticForm n)) := by
  intro v w h
  simpa only [vectorProjection_iota] using congrArg (vectorProjection n) h

theorem iota_vectorProjection_of_mem (n : ℕ) (x : Clifford n)
    (hx : x ∈ LinearMap.range (ι (quadraticForm n))) :
    ι (quadraticForm n) (vectorProjection n x) = x := by
  obtain ⟨v, rfl⟩ := hx
  rw [vectorProjection_iota]

/-- Actual Clifford conjugation by a spin element, as a real linear map. -/
noncomputable def cliffordConjugation {n : ℕ} (g : Spin n) : Clifford n →ₗ[ℝ] Clifford n where
  toFun x := g.val * x * star g.val
  map_add' x y := by simp only [mul_add, add_mul]
  map_smul' r x := by simp

theorem cliffordConjugation_iota_mem {n : ℕ} (g : Spin n) (v : Fin n → ℝ) :
    cliffordConjugation g (ι (quadraticForm n) v) ∈
      LinearMap.range (ι (quadraticForm n)) := by
  have h := spinGroup.conjAct_smul_ι_mem_range_ι
    (x := spinGroup.toUnits g) g.property v
  simpa only [ConjAct.units_smul_def, ConjAct.ofConjAct_toConjAct] using h

/-- Restriction of actual conjugation to the embedded vector space. -/
def vectorActionLinear {n : ℕ} (g : Spin n) : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) :=
  (vectorProjection n).comp ((cliffordConjugation g).comp (ι (quadraticForm n)))

theorem iota_vectorActionLinear {n : ℕ} (g : Spin n) (v : Fin n → ℝ) :
    ι (quadraticForm n) (vectorActionLinear g v) =
      g.val * ι (quadraticForm n) v * star g.val :=
  iota_vectorProjection_of_mem n _ (cliffordConjugation_iota_mem g v)

@[simp] theorem vectorActionLinear_one {n : ℕ} (v : Fin n → ℝ) :
    vectorActionLinear (1 : Spin n) v = v := by
  apply iota_injective n
  rw [iota_vectorActionLinear]
  change 1 * ι (quadraticForm n) v * star (1 : Clifford n) = _
  simp

theorem vectorActionLinear_mul {n : ℕ} (g h : Spin n) (v : Fin n → ℝ) :
    vectorActionLinear (g * h) v = vectorActionLinear g (vectorActionLinear h v) := by
  apply iota_injective n
  rw [iota_vectorActionLinear, iota_vectorActionLinear, iota_vectorActionLinear]
  change (g.val * h.val) * ι (quadraticForm n) v * star (g.val * h.val) = _
  rw [star_mul]
  noncomm_ring

/-- The genuine linear action of the entire Euclidean spin group on vectors. -/
def vectorAction (n : ℕ) : Spin n →* ((Fin n → ℝ) ≃ₗ[ℝ] (Fin n → ℝ)) where
  toFun g :=
    { vectorActionLinear g with
      invFun := vectorActionLinear g⁻¹
      left_inv := by
        intro v
        change vectorActionLinear g⁻¹ (vectorActionLinear g v) = v
        rw [← vectorActionLinear_mul, inv_mul_cancel, vectorActionLinear_one]
      right_inv := by
        intro v
        change vectorActionLinear g (vectorActionLinear g⁻¹ v) = v
        rw [← vectorActionLinear_mul, mul_inv_cancel, vectorActionLinear_one] }
  map_one' := by
    apply LinearEquiv.ext
    intro v
    exact vectorActionLinear_one v
  map_mul' g h := by
    apply LinearEquiv.ext
    intro v
    exact vectorActionLinear_mul g h v

theorem vectorAction_spec {n : ℕ} (g : Spin n) (v : Fin n → ℝ) :
    ι (quadraticForm n) (vectorAction n g v) =
      g.val * ι (quadraticForm n) v * star g.val :=
  iota_vectorActionLinear g v

/-- The conjugation action preserves the actual positive quadratic form. -/
theorem vectorAction_preserves_quadratic {n : ℕ} (g : Spin n) (v : Fin n → ℝ) :
    quadraticForm n (vectorAction n g v) = quadraticForm n v := by
  apply (algebraMap ℝ (Clifford n)).injective
  calc
    algebraMap ℝ (Clifford n) (quadraticForm n (vectorAction n g v)) =
        ι (quadraticForm n) (vectorAction n g v) *
          ι (quadraticForm n) (vectorAction n g v) := (ι_sq_scalar _ _).symm
    _ = (g.val * ι (quadraticForm n) v * star g.val) *
          (g.val * ι (quadraticForm n) v * star g.val) := by rw [vectorAction_spec]
    _ = g.val * ι (quadraticForm n) v * (star g.val * g.val) *
          ι (quadraticForm n) v * star g.val := by noncomm_ring
    _ = g.val * (ι (quadraticForm n) v * ι (quadraticForm n) v) * star g.val := by
      rw [spinGroup.star_mul_self_of_mem g.property]
      noncomm_ring
    _ = algebraMap ℝ (Clifford n) (quadraticForm n v) := by
      rw [ι_sq_scalar, ← Algebra.commutes, mul_assoc,
        spinGroup.mul_star_self_of_mem g.property, mul_one]

/-- Joint continuity uses the existing finite-dimensional Clifford topology. -/
theorem continuous_vectorAction (n : ℕ) :
    Continuous (fun z : Spin n × (Fin n → ℝ) => vectorAction n z.1 z.2) := by
  change Continuous (fun z : Spin n × (Fin n → ℝ) =>
    vectorProjection n (z.1.val * ι (quadraticForm n) z.2 * star z.1.val))
  apply (IsModuleTopology.continuous_of_linearMap (vectorProjection n)).comp
  exact ((continuous_subtype_val.comp continuous_fst).mul
    ((IsModuleTopology.continuous_of_linearMap (ι (quadraticForm n))).comp continuous_snd)).mul
      ((continuous_clifford_star n).comp (continuous_subtype_val.comp continuous_fst))

/-- A positive unit vector conjugates by the line reflection with its axis. -/
theorem iota_unit_conjugation {n : ℕ} (v : Fin n → ℝ)
    (hv : quadraticForm n v = 1) (x : Fin n → ℝ) :
    ι (quadraticForm n) v * ι (quadraticForm n) x * ι (quadraticForm n) v =
      ι (quadraticForm n) (QuadraticMap.polar (quadraticForm n) v x • v - x) := by
  simpa only [hv, one_smul] using ι_mul_ι_mul_ι (Q := quadraticForm n) v x

/-- The action of an actual unit-vector pair is the composition of its two
line reflections, hence also the corresponding two hyperplane reflections. -/
theorem vectorAction_pair {n : ℕ} (v w : Fin n → ℝ)
    (hv : quadraticForm n v = 1) (hw : quadraticForm n w = 1) (x : Fin n → ℝ) :
    vectorAction n (pair v w hv hw) x =
      QuadraticMap.polar (quadraticForm n) v
        (QuadraticMap.polar (quadraticForm n) w x • w - x) • v -
          (QuadraticMap.polar (quadraticForm n) w x • w - x) := by
  apply iota_injective n
  rw [vectorAction_spec]
  change (ι (quadraticForm n) v * ι (quadraticForm n) w) * ι (quadraticForm n) x *
    star (ι (quadraticForm n) v * ι (quadraticForm n) w) = _
  rw [star_mul, star_ι, star_ι, neg_mul_neg]
  calc
    _ = ι (quadraticForm n) v *
        (ι (quadraticForm n) w * ι (quadraticForm n) x * ι (quadraticForm n) w) *
          ι (quadraticForm n) v := by noncomm_ring
    _ = _ := by rw [iota_unit_conjugation w hw, iota_unit_conjugation v hv]

/-- A coordinate pair really moves vectors: it reverses its first axis. -/
theorem vectorAction_pair_axis_left {n : ℕ} (i j : Fin n) (hij : i ≠ j) :
    vectorAction n (pair (axis i) (axis j) (quadraticForm_axis i)
      (quadraticForm_axis j)) (axis i) = -axis i := by
  rw [vectorAction_pair, (axes_orthogonal j i hij.symm).polar_eq_zero,
    zero_smul, zero_sub, QuadraticMap.polar_neg_right, QuadraticMap.polar_self,
    quadraticForm_axis]
  ext l
  simp only [Pi.sub_apply, Pi.neg_apply, Pi.smul_apply, smul_eq_mul,
    nsmul_eq_mul, Nat.cast_ofNat]
  ring

/-- The nonidentity Clifford scalar -1 is killed by the actual vector action. -/
theorem vectorAction_minusOne {n : ℕ} (i : Fin n) :
    vectorAction n (minusOne i) = 1 := by
  apply LinearEquiv.ext
  intro v
  change vectorAction n (minusOne i) v = v
  apply iota_injective n
  rw [vectorAction_spec]
  change (-1 : Clifford n) * ι (quadraticForm n) v * star (-1 : Clifford n) = _
  simp

/-- Consecutive orthogonal coordinate pairs anticommute inside the Clifford group. -/
theorem axis_pairs_reverse {n : ℕ} (i j k : Fin n)
    (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k) :
    pair (axis j) (axis k) (quadraticForm_axis j) (quadraticForm_axis k) *
        pair (axis i) (axis j) (quadraticForm_axis i) (quadraticForm_axis j) =
      minusOne i * (pair (axis i) (axis j) (quadraticForm_axis i) (quadraticForm_axis j) *
        pair (axis j) (axis k) (quadraticForm_axis j) (quadraticForm_axis k)) := by
  apply Subtype.ext
  change (ι (quadraticForm n) (axis j) * ι (quadraticForm n) (axis k)) *
      (ι (quadraticForm n) (axis i) * ι (quadraticForm n) (axis j)) =
    -1 * ((ι (quadraticForm n) (axis i) * ι (quadraticForm n) (axis j)) *
      (ι (quadraticForm n) (axis j) * ι (quadraticForm n) (axis k)))
  rw [mul_ι_mul_ι_mul_comm_of_isOrtho (ι (quadraticForm n) (axis j))
      (axes_orthogonal k i hik.symm) (ι (quadraticForm n) (axis j)),
    ι_mul_ι_comm_of_isOrtho (axes_orthogonal j i hij.symm),
    ι_mul_ι_comm_of_isOrtho (axes_orthogonal k j hjk.symm), neg_mul_neg, neg_one_mul]

/-- These concrete spin elements fail to commute, although their vector actions
are commuting coordinate half-turns. -/
theorem axis_pairs_not_commute {n : ℕ} (i j k : Fin n)
    (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k) :
    pair (axis i) (axis j) (quadraticForm_axis i) (quadraticForm_axis j) *
        pair (axis j) (axis k) (quadraticForm_axis j) (quadraticForm_axis k) ≠
      pair (axis j) (axis k) (quadraticForm_axis j) (quadraticForm_axis k) *
        pair (axis i) (axis j) (quadraticForm_axis i) (quadraticForm_axis j) := by
  intro he
  have h := he.trans (axis_pairs_reverse i j k hij hjk hik)
  have h' : (1 : Spin n) *
      (pair (axis i) (axis j) (quadraticForm_axis i) (quadraticForm_axis j) *
        pair (axis j) (axis k) (quadraticForm_axis j) (quadraticForm_axis k)) =
      minusOne i *
      (pair (axis i) (axis j) (quadraticForm_axis i) (quadraticForm_axis j) *
        pair (axis j) (axis k) (quadraticForm_axis j) (quadraticForm_axis k)) := by
    simpa only [one_mul] using h
  exact minusOne_ne_one i (mul_right_cancel h').symm

/-- The noncommutativity has a concrete value: the commutator is scalar -1. -/
theorem axis_pairs_commutator {n : ℕ} (i j k : Fin n)
    (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k) :
    let a := pair (axis i) (axis j) (quadraticForm_axis i) (quadraticForm_axis j)
    let b := pair (axis j) (axis k) (quadraticForm_axis j) (quadraticForm_axis k)
    a * b * a⁻¹ * b⁻¹ = minusOne i := by
  intro a b
  have hrev : b * a = minusOne i * (a * b) := axis_pairs_reverse i j k hij hjk hik
  have hfwd : a * b = minusOne i * (b * a) := by
    apply Subtype.ext
    have h := congrArg Subtype.val hrev
    change ((b * a : Spin n) : Clifford n) = -1 * ((a * b : Spin n) : Clifford n) at h
    change ((a * b : Spin n) : Clifford n) = -1 * ((b * a : Spin n) : Clifford n)
    rw [h]
    simp
  rw [hfwd]
  group

/-- An earned nonabelian field for the actual Spin(10) carrier. -/
theorem spin10_not_commutative : ¬ ∀ g h : Spin 10, g * h = h * g := by
  intro h
  exact axis_pairs_not_commute (0 : Fin 10) 1 2 (by decide) (by decide) (by decide) (h _ _)

#check vectorAction
#check vectorAction_preserves_quadratic
#check continuous_vectorAction
#check spin10_not_commutative

example : ∃ g : Spin 10, g ≠ 1 ∧ vectorAction 10 g = 1 :=
  ⟨minusOne 0, minusOne_ne_one _, vectorAction_minusOne _⟩

example : vectorAction 10 (pair (axis 0) (axis 1) (quadraticForm_axis 0)
    (quadraticForm_axis 1)) ≠ 1 := by
  intro h
  have he := congrArg (fun f : (Fin 10 → ℝ) ≃ₗ[ℝ] (Fin 10 → ℝ) => f (axis 0)) h
  change vectorAction 10 (pair (axis 0) (axis 1) (quadraticForm_axis 0)
    (quadraticForm_axis 1)) (axis 0) = axis 0 at he
  rw [vectorAction_pair_axis_left (0 : Fin 10) 1 (by decide)] at he
  have hz := congrArg (fun v : Fin 10 → ℝ => v 0) he
  norm_num [axis] at hz

assert_pure_kernel vectorAction
assert_pure_kernel vectorAction_spec
assert_pure_kernel vectorAction_preserves_quadratic
assert_pure_kernel continuous_vectorAction
assert_pure_kernel vectorAction_pair
assert_pure_kernel vectorAction_pair_axis_left
assert_pure_kernel vectorAction_minusOne
assert_pure_kernel axis_pairs_not_commute
assert_pure_kernel axis_pairs_commutator
assert_pure_kernel spin10_not_commutative
#print axioms vectorAction_preserves_quadratic
#print axioms continuous_vectorAction
#print axioms spin10_not_commutative

end PhysProof.EuclideanSpin
