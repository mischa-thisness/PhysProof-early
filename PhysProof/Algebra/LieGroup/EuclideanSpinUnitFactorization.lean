import PhysProof.Algebra.LieGroup.EuclideanSpinReflectionLifts

/-!
# Normalized even words in the actual Euclidean spin group

The algebraic Lipschitz closure supplies a positive scalar times a normalized
vector word. The actual grade involution forces even length, and spin unitarity
removes the positive scalar. No kernel, covering or compactness result is assumed.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open CliffordAlgebra SpecialOrthogonalReflections
open WithLp (ofLp toLp)

/-- The actual Clifford product of an ordered list of vectors. -/
def vectorWord {n : ℕ} (l : List (Fin n → ℝ)) : Clifford n :=
  (l.map (ι (quadraticForm n))).prod

@[simp] theorem vectorWord_nil (n : ℕ) : vectorWord ([] : List (Fin n → ℝ)) = 1 := rfl

@[simp] theorem vectorWord_cons {n : ℕ} (v : Fin n → ℝ) (l : List (Fin n → ℝ)) :
    vectorWord (v :: l) = ι (quadraticForm n) v * vectorWord l := rfl

@[simp] theorem vectorWord_append {n : ℕ} (l k : List (Fin n → ℝ)) :
    vectorWord (l ++ k) = vectorWord l * vectorWord k := by
  simp only [vectorWord, List.map_append, List.prod_append]

/-- An invertible embedded vector is a positive multiple of a genuine unit vector. -/
theorem embedded_unit_normalization {n : ℕ} (u : (Clifford n)ˣ)
    (hu : ∃ v, ι (quadraticForm n) v = (u : Clifford n)) :
    ∃ r : ℝ, 0 < r ∧ ∃ v : Fin n → ℝ,
      quadraticForm n v = 1 ∧ (u : Clifford n) = r • ι (quadraticForm n) v := by
  obtain ⟨v, hv⟩ := hu
  let x : Vec n := toLp 2 v
  have hx : x ≠ 0 := by
    intro h
    have hz : v = 0 := congrArg ofLp h
    have hu0 : (u : Clifford n) = 0 := by rw [← hv, hz, map_zero]
    exact u.ne_zero hu0
  refine ⟨‖x‖, norm_pos_iff.mpr hx, ofLp (unitNormal x),
    unitNormal_quadraticForm x hx, ?_⟩
  rw [← hv, ← map_smul]
  congr 1
  change v = ‖x‖ • (‖x‖⁻¹ • v)
  rw [smul_smul, mul_inv_cancel₀ (norm_ne_zero_iff.mpr hx), one_smul]

/-- Every element of the algebraic Lipschitz group has a positive normalized-word scale. -/
theorem lipschitz_normalized_word {n : ℕ} (u : (Clifford n)ˣ)
    (hu : u ∈ lipschitzGroup (quadraticForm n)) :
    ∃ r : ℝ, 0 < r ∧ ∃ l : List (Fin n → ℝ),
      (∀ v ∈ l, quadraticForm n v = 1) ∧ (u : Clifford n) = r • vectorWord l := by
  unfold lipschitzGroup at hu
  induction hu using Subgroup.closure_induction'' with
  | mem u hu =>
    obtain ⟨r, hr, v, hv, he⟩ := embedded_unit_normalization u hu
    refine ⟨r, hr, [v], ?_, ?_⟩
    · simpa using hv
    · simpa using he
  | inv_mem u hu =>
    obtain ⟨r, hr, v, hv, he⟩ := embedded_unit_normalization u hu
    refine ⟨r⁻¹, inv_pos.mpr hr, [v], ?_, ?_⟩
    · simpa using hv
    · simp only [vectorWord_cons, vectorWord_nil, mul_one]
      apply (Units.mul_right_inj u).mp
      rw [Units.mul_inv, he, smul_mul_smul, ι_sq_scalar, hv, map_one,
        mul_inv_cancel₀ hr.ne', one_smul]
  | one => exact ⟨1, zero_lt_one, [], by simp, by simp⟩
  | mul u v _ _ ihu ihv =>
    obtain ⟨r, hr, l, hl, he⟩ := ihu
    obtain ⟨s, hs, k, hk, hf⟩ := ihv
    refine ⟨r * s, mul_pos hr hs, l ++ k, ?_, ?_⟩
    · intro w hw
      rcases List.mem_append.mp hw with hw | hw
      · exact hl w hw
      · exact hk w hw
    · rw [Units.val_mul, he, hf, vectorWord_append, smul_mul_smul]

/-- The Clifford star-norm of a unit-vector word records exactly its length parity. -/
theorem star_vectorWord_mul {n : ℕ} (l : List (Fin n → ℝ))
    (hl : ∀ v ∈ l, quadraticForm n v = 1) :
    star (vectorWord l) * vectorWord l = ((-1 : ℝ) ^ l.length) • (1 : Clifford n) := by
  induction l with
  | nil => simp
  | cons v l ih =>
    have hv := hl v (by simp)
    have ht : ∀ w ∈ l, quadraticForm n w = 1 := fun w hw => hl w (by simp [hw])
    rw [vectorWord_cons, star_mul]
    calc
      star (vectorWord l) * star (ι (quadraticForm n) v) *
          (ι (quadraticForm n) v * vectorWord l) =
        star (vectorWord l) * (star (ι (quadraticForm n) v) *
          ι (quadraticForm n) v) * vectorWord l := by noncomm_ring
      _ = _ := by
        rw [unit_vector_star_mul v hv, mul_neg_one, neg_mul, ih ht]
        simp only [List.length_cons, pow_succ, mul_neg_one, neg_smul]

/-- The genuine grade involution fixes a spin element, forcing its normalized word to be even. -/
theorem spin_even_unit_word {n : ℕ} (g : Spin n) :
    ∃ l : List (Fin n → ℝ), (∀ v ∈ l, quadraticForm n v = 1) ∧
      Even l.length ∧ g.val = vectorWord l := by
  obtain ⟨r, hr, l, hl, hg⟩ := lipschitz_normalized_word (spinGroup.toUnits g)
    (spinGroup.units_mem_lipschitzGroup g.property)
  change g.val = r • vectorWord l at hg
  have hinv : involute (vectorWord l) = ((-1 : ℝ) ^ l.length) • vectorWord l :=
    involute_prod_map_ι l
  have heq : ((-1 : ℝ) ^ l.length) • g.val = g.val := by
    calc
      _ = r • (((-1 : ℝ) ^ l.length) • vectorWord l) := by rw [hg, smul_comm]
      _ = involute g.val := by rw [hg, map_smul, hinv]
      _ = g.val := spinGroup.involute_eq g.property
  have hne : g.val ≠ 0 := (spinGroup.toUnits g).ne_zero
  have hp : (-1 : ℝ) ^ l.length = 1 :=
    (smul_left_injective ℝ hne) (heq.trans (one_smul ℝ g.val).symm)
  have he : Even l.length := (neg_one_pow_eq_one_iff_even (by norm_num : (-1 : ℝ) ≠ 1)).mp hp
  have hu := spinGroup.star_mul_self_of_mem g.property
  rw [hg, CliffordAlgebra.star_smul, smul_mul_smul, star_vectorWord_mul l hl,
    hp, one_smul] at hu
  have hrr : r * r = 1 := (smul_left_injective ℝ (one_ne_zero : (1 : Clifford n) ≠ 0))
    (hu.trans (one_smul ℝ (1 : Clifford n)).symm)
  have hr1 : r = 1 := by nlinarith
  exact ⟨l, hl, he, by simpa only [hr1, one_smul] using hg⟩

/-- Conversely, every even word of actual unit vectors is in the existing spin group. -/
theorem vectorWord_mem_spin {n : ℕ} (l : List (Fin n → ℝ))
    (hl : ∀ v ∈ l, quadraticForm n v = 1) (he : Even l.length) :
    vectorWord l ∈ spinGroup (quadraticForm n) := by
  induction l using List.twoStepInduction with
  | nil => exact (spinGroup (quadraticForm n)).one_mem
  | singleton v =>
    obtain ⟨k, hk⟩ := he
    simp only [List.length_singleton] at hk
    omega
  | cons_cons v w l ih _ =>
    have hv := hl v (by simp)
    have hw := hl w (by simp)
    have ht : ∀ z ∈ l, quadraticForm n z = 1 := fun z hz => hl z (by simp [hz])
    have he' : Even l.length := by
      obtain ⟨k, hk⟩ := he
      refine ⟨k - 1, ?_⟩
      simp only [List.length_cons] at hk
      omega
    rw [vectorWord_cons, vectorWord_cons, ← mul_assoc]
    exact (spinGroup (quadraticForm n)).mul_mem (pair_mem_spin v w hv hw) (ih ht he')

/-- A complete finite-word characterization of the actual positive Euclidean spin group. -/
theorem mem_spin_iff_even_unit_word {n : ℕ} (a : Clifford n) :
    a ∈ spinGroup (quadraticForm n) ↔ ∃ l : List (Fin n → ℝ),
      (∀ v ∈ l, quadraticForm n v = 1) ∧ Even l.length ∧ a = vectorWord l := by
  constructor
  · intro ha
    exact spin_even_unit_word ⟨a, ha⟩
  · rintro ⟨l, hl, he, rfl⟩
    exact vectorWord_mem_spin l hl he

/-- Odd unit words, including odd-dimensional volume words, are excluded from Spin. -/
theorem odd_unit_word_not_spin {n : ℕ} (l : List (Fin n → ℝ))
    (hl : ∀ v ∈ l, quadraticForm n v = 1) (ho : Odd l.length) :
    vectorWord l ∉ spinGroup (quadraticForm n) := by
  intro h
  have hu := spinGroup.star_mul_self_of_mem h
  rw [star_vectorWord_mul l hl] at hu
  have hp : (-1 : ℝ) ^ l.length = 1 :=
    (smul_left_injective ℝ (one_ne_zero : (1 : Clifford n) ≠ 0))
      (hu.trans (one_smul ℝ (1 : Clifford n)).symm)
  obtain ⟨k, hk⟩ := (neg_one_pow_eq_one_iff_even (by norm_num : (-1 : ℝ) ≠ 1)).mp hp
  obtain ⟨j, hj⟩ := ho
  omega

/-- There are no unit vectors in dimension zero, so the actual spin group is trivial there. -/
theorem spin_zero_eq_one (g : Spin 0) : g = 1 := by
  obtain ⟨l, hl, _, hg⟩ := spin_even_unit_word g
  have he : l = [] := by
    cases l with
    | nil => rfl
    | cons v l =>
      have hv := hl v (by simp)
      simp [quadraticForm_apply] at hv
  apply Subtype.ext
  rw [he, vectorWord_nil] at hg
  exact hg

/-- Dimension one still contains the genuine nonidentity scalar minus one, as a two-vector word. -/
theorem spin_one_minusOne_word :
    (minusOne (0 : Fin 1)).val = vectorWord [axis 0, -axis 0] ∧
      minusOne (0 : Fin 1) ≠ 1 := by
  constructor
  · simp only [minusOne_val, vectorWord_cons, vectorWord_nil, mul_one,
      map_neg, mul_neg, ι_sq_scalar, quadraticForm_axis, map_one]
  · exact minusOne_ne_one 0

/-- Quadratic unit vectors have Euclidean norm one. -/
theorem unit_vector_euclidean_norm {n : ℕ} (v : Fin n → ℝ)
    (hv : quadraticForm n v = 1) : ‖(toLp 2 v : Vec n)‖ = 1 := by
  have h := quadraticForm_euclidean (toLp 2 v : Vec n)
  change quadraticForm n v = ‖(toLp 2 v : Vec n)‖ ^ 2 at h
  rw [hv] at h
  nlinarith [norm_nonneg (toLp 2 v : Vec n)]

/-- An actual unit-vector pair acts with determinant one through its exact reflection matrix. -/
theorem vectorAction_pair_det {n : ℕ} (v w : Fin n → ℝ)
    (hv : quadraticForm n v = 1) (hw : quadraticForm n w = 1) :
    LinearMap.det (vectorAction n (pair v w hv hw)).toLinearMap = 1 := by
  let x : Vec n := toLp 2 v
  let y : Vec n := toLp 2 w
  have hxn : ‖x‖ = 1 := unit_vector_euclidean_norm v hv
  have hyn : ‖y‖ = 1 := unit_vector_euclidean_norm w hw
  have hx : x ≠ 0 := norm_ne_zero_iff.mp (hxn ▸ one_ne_zero)
  have hy : y ≠ 0 := norm_ne_zero_iff.mp (hyn ▸ one_ne_zero)
  have hux : unitNormal x = x := by simp [unitNormal, hxn]
  have huy : unitNormal y = y := by simp [unitNormal, hyn]
  have hm : (vectorAction n (pair v w hv hw)).toLinearMap =
      Matrix.toLin' (reflectionPair x y hx hy).val := by
    apply LinearMap.ext
    intro z
    have ha := reflectionPairLift_action x y hx hy (toLp 2 z)
    simp only [reflectionPairLift, hux, huy] at ha
    exact ha
  rw [hm, LinearMap.det_toLin']
  exact (reflectionPair x y hx hy).property.2

/-- Determinant one is preserved along every even normalized word. -/
theorem vectorWord_action_det {n : ℕ} (l : List (Fin n → ℝ))
    (hl : ∀ v ∈ l, quadraticForm n v = 1) (he : Even l.length) :
    LinearMap.det (vectorAction n
      ⟨vectorWord l, vectorWord_mem_spin l hl he⟩).toLinearMap = 1 := by
  induction l using List.twoStepInduction with
  | nil =>
    change LinearMap.det (vectorAction n (1 : Spin n)).toLinearMap = 1
    simp
  | singleton v =>
    obtain ⟨k, hk⟩ := he
    simp only [List.length_singleton] at hk
    omega
  | cons_cons v w l ih _ =>
    have hv := hl v (by simp)
    have hw := hl w (by simp)
    have ht : ∀ z ∈ l, quadraticForm n z = 1 := fun z hz => hl z (by simp [hz])
    have he' : Even l.length := by
      obtain ⟨k, hk⟩ := he
      refine ⟨k - 1, ?_⟩
      simp only [List.length_cons] at hk
      omega
    let g : Spin n := ⟨vectorWord l, vectorWord_mem_spin l ht he'⟩
    have hg : (⟨vectorWord (v :: w :: l), vectorWord_mem_spin _ hl he⟩ : Spin n) =
        pair v w hv hw * g := by
      apply Subtype.ext
      change ι (quadraticForm n) v * (ι (quadraticForm n) w * vectorWord l) =
        (ι (quadraticForm n) v * ι (quadraticForm n) w) * vectorWord l
      exact (mul_assoc _ _ _).symm
    rw [hg, map_mul]
    change LinearMap.det ((vectorAction n (pair v w hv hw)).toLinearMap.comp
      (vectorAction n g).toLinearMap) = 1
    rw [LinearMap.det_comp, vectorAction_pair_det, ih ht he', mul_one]

/-- Every element of the actual Euclidean spin group acts with determinant one. -/
theorem vectorAction_det_eq_one {n : ℕ} (g : Spin n) :
    LinearMap.det (vectorAction n g).toLinearMap = 1 := by
  obtain ⟨l, hl, he, hg⟩ := spin_even_unit_word g
  have h : g = ⟨vectorWord l, vectorWord_mem_spin l hl he⟩ := Subtype.ext hg
  rw [h]
  exact vectorWord_action_det l hl he

/-- The odd-dimensional volume word is excluded even though centrality in the full algebra
would not by itself exclude it from the conjugation kernel. -/
theorem three_axis_volume_not_spin :
    vectorWord [axis (0 : Fin 3), axis 1, axis 2] ∉ spinGroup (quadraticForm 3) := by
  apply odd_unit_word_not_spin
  · intro v hv
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hv
    rcases hv with rfl | rfl | rfl <;> exact quadraticForm_axis _
  · decide

/-- Determinant one coexists with a genuinely nonidentity coordinate half-turn action. -/
theorem halfTurn_determinant_control :
    ∃ g : Spin 2, LinearMap.det (vectorAction 2 g).toLinearMap = 1 ∧
      vectorAction 2 g (axis 0) = -axis 0 ∧ vectorAction 2 g ≠ 1 := by
  refine ⟨reflectionPairLift (euclideanAxis 0) (euclideanAxis 1)
    (euclideanAxis_ne_zero 0) (euclideanAxis_ne_zero 1), vectorAction_det_eq_one _,
    coordinate_halfTurn_lift_moves_axis, coordinate_halfTurn_lift_nontrivial⟩

#check mem_spin_iff_even_unit_word
assert_pure_kernel lipschitz_normalized_word
assert_pure_kernel spin_even_unit_word
assert_pure_kernel mem_spin_iff_even_unit_word
assert_pure_kernel odd_unit_word_not_spin
assert_pure_kernel spin_zero_eq_one
assert_pure_kernel spin_one_minusOne_word
assert_pure_kernel vectorAction_pair_det
assert_pure_kernel vectorAction_det_eq_one
assert_pure_kernel three_axis_volume_not_spin
assert_pure_kernel halfTurn_determinant_control
#print axioms mem_spin_iff_even_unit_word
#print axioms vectorAction_det_eq_one

end PhysProof.EuclideanSpin
