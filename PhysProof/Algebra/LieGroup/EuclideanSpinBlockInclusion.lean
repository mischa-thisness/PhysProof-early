import PhysProof.Algebra.LieGroup.EuclideanSpinIsometricEmbedding

/-!
# The actual product of orthogonal Spin blocks

Odd vectors in the two orthogonal coordinate blocks anticommute. Even Spin
words consequently commute and give a continuous product homomorphism. Its
vector action is block diagonal, and its kernel consists exactly of matching
scalar signs. Dimension zero retains only the positive sign. No exceptional
SU identification or full Clifford tensor-product homomorphism is assumed.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open CliffordAlgebra

/-- The two coordinate blocks are orthogonal for the actual quadratic form. -/
theorem block_vectors_orthogonal {m n : ℕ} (v : Fin m → ℝ) (w : Fin n → ℝ) :
    (quadraticForm (m + n)).IsOrtho (Fin.append v 0) (Fin.append 0 w) := by
  simp [QuadraticMap.isOrtho_def, quadraticForm_apply, Fin.sum_univ_add]

/-- An even vector word commutes with a vector orthogonal to every letter. -/
theorem evenWord_commutes_iota {n : ℕ} (l : List (Fin n → ℝ)) (w : Fin n → ℝ)
    (he : Even l.length) (ho : ∀ v ∈ l, (quadraticForm n).IsOrtho v w) :
    Commute (vectorWord l) (ι (quadraticForm n) w) := by
  induction l using List.twoStepInduction with
  | nil => simp
  | singleton v =>
    obtain ⟨k, hk⟩ := he
    simp only [List.length_singleton] at hk
    omega
  | cons_cons a b l ih _ =>
    have ha := ι_mul_ι_comm_of_isOrtho (ho a (by simp))
    have hb := ι_mul_ι_comm_of_isOrtho (ho b (by simp))
    have hp : Commute (ι (quadraticForm n) a * ι (quadraticForm n) b)
        (ι (quadraticForm n) w) := by
      change (_ * _) * _ = _ * (_ * _)
      calc
        _ = -(ι (quadraticForm n) a * (ι (quadraticForm n) w *
            ι (quadraticForm n) b)) := by rw [mul_assoc, hb, mul_neg]
        _ = _ := by rw [← mul_assoc, ha, neg_mul, neg_neg, mul_assoc]
    have ht : Even l.length := by
      obtain ⟨k, hk⟩ := he
      refine ⟨k - 1, ?_⟩
      simp only [List.length_cons] at hk
      omega
    simpa only [vectorWord_cons, ← mul_assoc] using
      hp.mul_left (ih ht (fun v hv => ho v (by simp [hv])))

/-- Every left Spin value commutes with every vector of the right block. -/
theorem leftSpin_commutes_right_vector {m n : ℕ} (g : Spin m) (w : Fin n → ℝ) :
    Commute (leftSpinEmbedding m n g).val (ι (quadraticForm (m + n)) (Fin.append 0 w)) := by
  obtain ⟨l, _, he, hg⟩ := spin_even_unit_word g
  change Commute (CliffordAlgebra.map (leftQuadraticEmbedding m n) g.val) _
  rw [hg, cliffordMap_vectorWord]
  apply evenWord_commutes_iota
  · simpa only [List.length_map] using he
  · intro v hv
    obtain ⟨u, _, rfl⟩ := List.mem_map.mp hv
    exact block_vectors_orthogonal u w

/-- Every right Spin value commutes with every vector of the left block. -/
theorem rightSpin_commutes_left_vector {m n : ℕ} (h : Spin n) (v : Fin m → ℝ) :
    Commute (rightSpinEmbedding m n h).val (ι (quadraticForm (m + n)) (Fin.append v 0)) := by
  obtain ⟨l, _, he, hh⟩ := spin_even_unit_word h
  change Commute (CliffordAlgebra.map (rightQuadraticEmbedding m n) h.val) _
  rw [hh, cliffordMap_vectorWord]
  apply evenWord_commutes_iota
  · simpa only [List.length_map] using he
  · intro w hw
    obtain ⟨u, _, rfl⟩ := List.mem_map.mp hw
    exact (block_vectors_orthogonal v u).symm

/-- The actual even Spin block images commute. -/
theorem spin_block_images_commute {m n : ℕ} (g : Spin m) (h : Spin n) :
    Commute (leftSpinEmbedding m n g) (rightSpinEmbedding m n h) := by
  apply Subtype.ext
  obtain ⟨l, _, _, hh⟩ := spin_even_unit_word h
  change Commute (leftSpinEmbedding m n g).val
    (CliffordAlgebra.map (rightQuadraticEmbedding m n) h.val)
  rw [hh, cliffordMap_vectorWord]
  apply Commute.list_prod_right
  intro x hx
  obtain ⟨w, hw, rfl⟩ := List.mem_map.mp hx
  obtain ⟨v, _, rfl⟩ := List.mem_map.mp hw
  exact leftSpin_commutes_right_vector g v

/-- Multiplying the two commuting images gives the genuine Spin block homomorphism. -/
noncomputable def blockSpin (m n : ℕ) : Spin m × Spin n →* Spin (m + n) where
  toFun p := leftSpinEmbedding m n p.1 * rightSpinEmbedding m n p.2
  map_one' := by simp
  map_mul' p q := by
    change leftSpinEmbedding m n (p.1 * q.1) * rightSpinEmbedding m n (p.2 * q.2) = _
    rw [map_mul, map_mul]
    have hc := (spin_block_images_commute q.1 p.2).eq
    calc
      _ = leftSpinEmbedding m n p.1 *
          (leftSpinEmbedding m n q.1 * rightSpinEmbedding m n p.2) *
          rightSpinEmbedding m n q.2 := by simp only [mul_assoc]
      _ = _ := by rw [hc]; simp only [mul_assoc]

#check blockSpin

@[simp] theorem blockSpin_apply {m n : ℕ} (g : Spin m) (h : Spin n) :
    blockSpin m n (g, h) = leftSpinEmbedding m n g * rightSpinEmbedding m n h := rfl

/-- Exact value in the existing Clifford algebra. -/
theorem blockSpin_val {m n : ℕ} (g : Spin m) (h : Spin n) :
    (blockSpin m n (g, h)).val =
      CliffordAlgebra.map (leftQuadraticEmbedding m n) g.val *
        CliffordAlgebra.map (rightQuadraticEmbedding m n) h.val := rfl

/-- Continuity in the existing product and Spin subtype topologies. -/
theorem continuous_blockSpin (m n : ℕ) : Continuous (blockSpin m n) :=
  ((continuous_leftSpinEmbedding m n).comp continuous_fst).mul
    ((continuous_rightSpinEmbedding m n).comp continuous_snd)

/-- Left-block Spin elements fix the entire complementary vector block. -/
theorem leftSpin_fixes_right {m n : ℕ} (g : Spin m) (w : Fin n → ℝ) :
    vectorAction (m + n) (leftSpinEmbedding m n g) (Fin.append 0 w) = Fin.append 0 w := by
  apply iota_injective (m + n)
  rw [vectorAction_spec, (leftSpin_commutes_right_vector g w).eq, mul_assoc,
    spinGroup.mul_star_self_of_mem (leftSpinEmbedding m n g).property, mul_one]

/-- Right-block Spin elements fix the entire complementary vector block. -/
theorem rightSpin_fixes_left {m n : ℕ} (h : Spin n) (v : Fin m → ℝ) :
    vectorAction (m + n) (rightSpinEmbedding m n h) (Fin.append v 0) = Fin.append v 0 := by
  apply iota_injective (m + n)
  rw [vectorAction_spec, (rightSpin_commutes_left_vector h v).eq, mul_assoc,
    spinGroup.mul_star_self_of_mem (rightSpinEmbedding m n h).property, mul_one]

/-- Restriction of the product action to the first block. -/
theorem blockSpin_action_left {m n : ℕ} (g : Spin m) (h : Spin n) (v : Fin m → ℝ) :
    vectorAction (m + n) (blockSpin m n (g, h)) (Fin.append v 0) =
      Fin.append (vectorAction m g v) 0 := by
  rw [blockSpin_apply, map_mul, LinearEquiv.mul_apply, rightSpin_fixes_left,
    leftSpinEmbedding_vectorAction]

/-- Restriction of the product action to the second block. -/
theorem blockSpin_action_right {m n : ℕ} (g : Spin m) (h : Spin n) (w : Fin n → ℝ) :
    vectorAction (m + n) (blockSpin m n (g, h)) (Fin.append 0 w) =
      Fin.append 0 (vectorAction n h w) := by
  rw [blockSpin_apply, map_mul, LinearEquiv.mul_apply, rightSpinEmbedding_vectorAction,
    leftSpin_fixes_right]

/-- The complete vector action is the expected block action. -/
theorem blockSpin_action {m n : ℕ} (g : Spin m) (h : Spin n)
    (v : Fin m → ℝ) (w : Fin n → ℝ) :
    vectorAction (m + n) (blockSpin m n (g, h)) (Fin.append v w) =
      Fin.append (vectorAction m g v) (vectorAction n h w) := by
  have split (a : Fin m → ℝ) (b : Fin n → ℝ) :
      Fin.append a b = Fin.append a 0 + Fin.append 0 b := by
    ext i
    exact Fin.addCases (fun j => by simp) (fun j => by simp) i
  rw [split v w, map_add, blockSpin_action_left, blockSpin_action_right, ← split]

/-- The identity fiber consists exactly of matching scalar signs, uniformly in both dimensions. -/
theorem blockSpin_eq_one_iff {m n : ℕ} (g : Spin m) (h : Spin n) :
    blockSpin m n (g, h) = 1 ↔ (g = 1 ∧ h = 1) ∨ (g.val = -1 ∧ h.val = -1) := by
  constructor
  · intro hp
    have hg : vectorAction m g = 1 := by
      apply LinearEquiv.ext
      intro v
      apply quadraticIsometry_injective (leftQuadraticEmbedding m n)
      have hv := blockSpin_action_left g h v
      rw [hp, map_one] at hv
      exact hv.symm
    have hh : vectorAction n h = 1 := by
      apply LinearEquiv.ext
      intro w
      apply quadraticIsometry_injective (rightQuadraticEmbedding m n)
      have hw := blockSpin_action_right g h w
      rw [hp, map_one] at hw
      exact hw.symm
    have hpv := congrArg Subtype.val hp
    have hn : (-1 : Clifford (m + n)) ≠ 1 := by
      intro he
      have hr : (-1 : ℝ) = 1 := (algebraMap ℝ (Clifford (m + n))).injective (by
        simpa only [map_neg, map_one] using he)
      norm_num at hr
    rcases (vectorAction_kernel_iff g).mp hg with hg | hg <;>
      rcases (vectorAction_kernel_iff h).mp hh with hh | hh
    · exact Or.inl ⟨Subtype.ext hg, Subtype.ext hh⟩
    · exact False.elim (hn (by simpa only [blockSpin_val, hg, hh, map_one, map_neg,
        one_mul, Submonoid.coe_one] using hpv))
    · exact False.elim (hn (by simpa only [blockSpin_val, hg, hh, map_one, map_neg,
        mul_one, Submonoid.coe_one] using hpv))
    · exact Or.inr ⟨hg, hh⟩
  · rintro (⟨rfl, rfl⟩ | ⟨hg, hh⟩)
    · exact map_one (blockSpin m n)
    · apply Subtype.ext
      change (blockSpin m n (g, h)).val = (1 : Clifford (m + n))
      simp only [blockSpin_val, hg, hh, map_neg, map_one, neg_mul, mul_neg, one_mul, neg_neg]

/-- With coordinates in both blocks, the kernel is exactly the diagonal pair of signs. -/
theorem blockSpin_kernel_set {m n : ℕ} (i : Fin m) (j : Fin n) :
    ((blockSpin m n).ker : Set (Spin m × Spin n)) = {(1, 1), (minusOne i, minusOne j)} := by
  ext p
  rcases p with ⟨g, h⟩
  change blockSpin m n (g, h) = 1 ↔ _
  rw [blockSpin_eq_one_iff]
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq]
  constructor
  · rintro (hp | ⟨hg, hh⟩)
    · exact Or.inl hp
    · exact Or.inr ⟨Subtype.ext hg, Subtype.ext hh⟩
  · rintro (hp | ⟨rfl, rfl⟩)
    · exact Or.inl hp
    · exact Or.inr ⟨rfl, rfl⟩

/-- A zero-dimensional first factor contributes only identity. -/
theorem blockSpin_zero_left {n : ℕ} (g : Spin 0) (h : Spin n) :
    blockSpin 0 n (g, h) = 1 ↔ h = 1 := by
  rw [spin_zero_eq_one g, blockSpin_apply, map_one, one_mul]
  exact ⟨(injective_iff_map_eq_one (rightSpinEmbedding 0 n)).mp
    (rightSpinEmbedding_injective 0 n) h, by rintro rfl; exact map_one _⟩

/-- A zero-dimensional second factor contributes only identity. -/
theorem blockSpin_zero_right {m : ℕ} (g : Spin m) (h : Spin 0) :
    blockSpin m 0 (g, h) = 1 ↔ g = 1 := by
  rw [spin_zero_eq_one h, blockSpin_apply, map_one, mul_one]
  exact ⟨(injective_iff_map_eq_one (leftSpinEmbedding m 0)).mp
    (leftSpinEmbedding_injective m 0) g, by rintro rfl; exact map_one _⟩

/-- The GUT block product kills the diagonal sign and retains each individual sign. -/
theorem gut_block_sign_controls :
    blockSpin 6 4 (minusOne (0 : Fin 6), minusOne (0 : Fin 4)) = 1 ∧
      blockSpin 6 4 (minusOne (0 : Fin 6), 1) ≠ 1 ∧
      blockSpin 6 4 (1, minusOne (0 : Fin 4)) ≠ 1 := by
  refine ⟨(blockSpin_eq_one_iff _ _).mpr (Or.inr ⟨rfl, rfl⟩), ?_, ?_⟩
  · simpa only [blockSpin_apply, map_one, mul_one, gut_block_minusOne_control.1] using
      minusOne_ne_one (0 : Fin 10)
  · simpa only [blockSpin_apply, map_one, one_mul, gut_block_minusOne_control.2.1] using
      minusOne_ne_one (0 : Fin 10)

/-- Both actual coordinate half-turns act on their own blocks in the product. -/
theorem gut_block_halfTurn_action :
    vectorAction 10 (blockSpin 6 4
      (pair (axis (0 : Fin 6)) (axis 1) (quadraticForm_axis 0) (quadraticForm_axis 1),
       pair (axis (0 : Fin 4)) (axis 1) (quadraticForm_axis 0) (quadraticForm_axis 1)))
      (Fin.append (axis (0 : Fin 6)) (axis (0 : Fin 4))) =
        Fin.append (-axis (0 : Fin 6)) (-axis (0 : Fin 4)) := by
  rw [blockSpin_action (m := 6) (n := 4), vectorAction_pair_axis_left _ _ (by decide),
    vectorAction_pair_axis_left _ _ (by decide)]

/-- The displayed product of two GUT half-turns is not the identity. -/
theorem gut_block_halfTurn_ne_one :
    blockSpin 6 4
      (pair (axis (0 : Fin 6)) (axis 1) (quadraticForm_axis 0) (quadraticForm_axis 1),
       pair (axis (0 : Fin 4)) (axis 1) (quadraticForm_axis 0) (quadraticForm_axis 1)) ≠ 1 := by
  intro h
  have hv := gut_block_halfTurn_action
  rw [h, map_one] at hv
  change Fin.append (axis (0 : Fin 6)) (axis (0 : Fin 4)) =
    Fin.append (-axis (0 : Fin 6)) (-axis (0 : Fin 4)) at hv
  have he := congrFun hv (Fin.castAdd 4 (0 : Fin 6))
  rw [Fin.append_left, Fin.append_left] at he
  norm_num [axis] at he

/-- The exact two-element kernel for the actual six-plus-four-dimensional product. -/
theorem gut_block_kernel_control :
    ((blockSpin 6 4).ker : Set (Spin 6 × Spin 4)) =
      {(1, 1), (minusOne (0 : Fin 6), minusOne (0 : Fin 4))} :=
  blockSpin_kernel_set 0 0

/-- Odd unit vectors in distinct blocks do not commute, despite the even-image theorem. -/
theorem block_odd_axes_not_commute {m n : ℕ} (i : Fin m) (j : Fin n) :
    ¬ Commute (ι (quadraticForm (m + n)) (Fin.append (axis i) 0))
      (ι (quadraticForm (m + n)) (Fin.append 0 (axis j))) := by
  intro hc
  have ha := ι_mul_ι_comm_of_isOrtho (block_vectors_orthogonal (axis i) (axis j))
  have hz : ι (quadraticForm (m + n)) (Fin.append (axis i) 0) *
      ι (quadraticForm (m + n)) (Fin.append 0 (axis j)) = 0 := by
    have hs : (2 : ℝ) • (ι (quadraticForm (m + n)) (Fin.append (axis i) 0) *
        ι (quadraticForm (m + n)) (Fin.append 0 (axis j))) = 0 := by
      rw [two_smul]
      exact add_eq_zero_iff_eq_neg.mpr (ha.trans (congrArg Neg.neg hc.eq.symm))
    exact (smul_eq_zero.mp hs).resolve_left (by norm_num)
  have hl : quadraticForm (m + n) (Fin.append (axis i) 0) = 1 :=
    ((leftQuadraticEmbedding m n).map_app _).trans (quadraticForm_axis i)
  have hr : quadraticForm (m + n) (Fin.append 0 (axis j)) = 1 :=
    ((rightQuadraticEmbedding m n).map_app _).trans (quadraticForm_axis j)
  exact (spinGroup.toUnits (pair _ _ hl hr)).ne_zero hz

#check blockSpin_eq_one_iff
#check blockSpin_kernel_set

assert_pure_kernel block_vectors_orthogonal
assert_pure_kernel evenWord_commutes_iota
assert_pure_kernel leftSpin_commutes_right_vector
assert_pure_kernel rightSpin_commutes_left_vector
assert_pure_kernel spin_block_images_commute
assert_pure_kernel blockSpin
assert_pure_kernel blockSpin_val
assert_pure_kernel continuous_blockSpin
assert_pure_kernel leftSpin_fixes_right
assert_pure_kernel rightSpin_fixes_left
assert_pure_kernel blockSpin_action_left
assert_pure_kernel blockSpin_action_right
assert_pure_kernel blockSpin_action
assert_pure_kernel blockSpin_eq_one_iff
assert_pure_kernel blockSpin_kernel_set
assert_pure_kernel blockSpin_zero_left
assert_pure_kernel blockSpin_zero_right
assert_pure_kernel gut_block_sign_controls
assert_pure_kernel gut_block_halfTurn_action
assert_pure_kernel gut_block_halfTurn_ne_one
assert_pure_kernel gut_block_kernel_control
assert_pure_kernel block_odd_axes_not_commute

#print axioms blockSpin
#print axioms blockSpin_action
#print axioms blockSpin_eq_one_iff
#print axioms block_odd_axes_not_commute

end PhysProof.EuclideanSpin
