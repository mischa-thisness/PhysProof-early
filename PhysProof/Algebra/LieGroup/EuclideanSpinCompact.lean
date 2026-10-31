import PhysProof.Algebra.LieGroup.EuclideanSpinActionKernel

/-!
# Compactness of the actual Euclidean Spin group

Quantitative Cartan–Dieudonné factorization and the earned action kernel give
every actual Spin element an even unit-vector word of length at most `n + 2`.
The actual carrier is therefore a finite union of continuous images of compact
products of Euclidean unit spheres. All topology is the existing real module
topology on Clifford coefficients and its existing Spin subtype topology.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open CliffordAlgebra SpecialOrthogonalReflections
open WithLp (ofLp toLp)

/-- Retain the normalized Clifford word as well as the reflection action. -/
theorem exists_normalized_reflection_word {n : ℕ} (l : List (Vec n))
    (hl : ∀ v ∈ l, v ≠ 0) (he : Even l.length) :
    ∃ g : Spin n,
      g.val = vectorWord (l.map fun v => ofLp (unitNormal v)) ∧
      ∀ x : Fin n → ℝ, vectorAction n g x = (l.map reflectionMatrix).prod.mulVec x := by
  induction l using List.twoStepInduction with
  | nil => exact ⟨1, rfl, by intro x; simp⟩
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
    obtain ⟨g, hword, hg⟩ := ih ht ht_even
    refine ⟨reflectionPairLift v w hv hw * g, ?_, ?_⟩
    · change (ι (quadraticForm n) (ofLp (unitNormal v)) *
        ι (quadraticForm n) (ofLp (unitNormal w))) * g.val = _
      rw [hword]
      simp only [List.map_cons, vectorWord_cons, mul_assoc]
    · intro x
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

/-- Two opposite actual unit vectors represent scalar minus one. -/
theorem vectorWord_axis_opposite {n : ℕ} (i : Fin n) :
    vectorWord [axis i, -axis i] = (-1 : Clifford n) := by
  simp only [vectorWord_cons, vectorWord_nil, mul_one, map_neg, mul_neg,
    ι_sq_scalar, quadraticForm_axis, map_one]

/-- The quantitative reflection bound survives lifting, with two factors for the sign. -/
theorem spin_bounded_even_unit_word {n : ℕ} (g : Spin n) :
    ∃ l : List (Fin n → ℝ),
      (∀ v ∈ l, quadraticForm n v = 1) ∧ Even l.length ∧
      l.length ≤ n + 2 ∧ g.val = vectorWord l := by
  by_cases hn : n = 0
  · subst n
    refine ⟨[], by simp, by simp, by simp, ?_⟩
    simpa only [vectorWord_nil, Submonoid.coe_one] using congrArg Subtype.val (spin_zero_eq_one g)
  have hnpos : 0 < n := Nat.pos_of_ne_zero hn
  let i : Fin n := ⟨0, hnpos⟩
  obtain ⟨l, hl, hlen, he, hA⟩ :=
    exists_even_reflection_factorization (toSpecialOrthogonal n g)
  obtain ⟨h, hword, hh⟩ := exists_normalized_reflection_word l hl he
  let t := l.map fun v => ofLp (unitNormal v)
  have ht : ∀ v ∈ t, quadraticForm n v = 1 := by
    intro v hv
    obtain ⟨w, hw, rfl⟩ := List.mem_map.mp hv
    exact unitNormal_quadraticForm w (hl w hw)
  have hte : Even t.length := by simpa only [t, List.length_map] using he
  have htl : t.length ≤ n := by simpa only [t, List.length_map] using hlen
  have ha : vectorAction n g = vectorAction n h := by
    apply LinearEquiv.ext
    intro x
    rw [← toSpecialOrthogonal_mulVec, hA, hh x]
  have hk : g * h⁻¹ ∈ (vectorAction n).ker := by
    change vectorAction n (g * h⁻¹) = 1
    rw [map_mul, map_inv, ha, mul_inv_cancel]
  rcases (mem_vectorAction_kernel_iff i _).mp hk with hp | hm
  · have hg : g = h := by
      have hh' := congrArg (fun z : Spin n => z * h) hp
      simpa only [mul_assoc, inv_mul_cancel, mul_one, one_mul] using hh'
    exact ⟨t, ht, hte, by omega, (congrArg Subtype.val hg).trans hword⟩
  · have hg : g = minusOne i * h := by
      have hh' := congrArg (fun z : Spin n => z * h) hm
      simpa only [mul_assoc, inv_mul_cancel, mul_one] using hh'
    refine ⟨[axis i, -axis i] ++ t, ?_, ?_, ?_, ?_⟩
    · intro v hv
      rcases List.mem_append.mp hv with hv | hv
      · simp only [List.mem_cons, List.not_mem_nil, or_false] at hv
        rcases hv with rfl | rfl
        · exact quadraticForm_axis i
        · rw [QuadraticMap.map_neg, quadraticForm_axis]
      · exact ht v hv
    · simpa only [List.length_append, List.length_cons, List.length_nil] using
        (show Even (2 + t.length) from (by decide : Even 2).add hte)
    · simp only [List.length_append, List.length_cons, List.length_nil]
      omega
    · rw [hg, vectorWord_append, vectorWord_axis_opposite]
      change (-1 : Clifford n) * h.val = -1 * vectorWord t
      rw [hword]

/-- Parameters use the genuine Euclidean unit sphere. -/
abbrev UnitVector (n : ℕ) := Metric.sphere (0 : Vec n) 1

/-- The ordered Clifford word associated with a fixed finite tuple of unit vectors. -/
def unitVectorWord {n k : ℕ} (u : Fin k → UnitVector n) : Clifford n :=
  vectorWord (List.ofFn fun j => ofLp (u j).val)

theorem unitVector_quadraticForm {n : ℕ} (u : UnitVector n) :
    quadraticForm n (ofLp u.val) = 1 := by
  have hu : ‖u.val‖ = 1 := by simpa only [Metric.mem_sphere, dist_zero_right] using u.property
  rw [quadraticForm_euclidean, hu, one_pow]

/-- Fixed-length words vary continuously in the existing coefficient topology. -/
theorem continuous_unitVectorWord (n k : ℕ) :
    Continuous (unitVectorWord : (Fin k → UnitVector n) → Clifford n) := by
  have hc (j : Fin k) : Continuous (fun u : Fin k → UnitVector n =>
      ι (quadraticForm n) (ofLp (u j).val)) :=
    (IsModuleTopology.continuous_of_linearMap (ι (quadraticForm n))).comp
      ((PiLp.continuous_ofLp 2 (fun _ : Fin n => ℝ)).comp
        (continuous_subtype_val.comp (continuous_apply j)))
  have hp := continuous_list_prod (List.ofFn fun j : Fin k => j) (fun j _ => hc j)
  change Continuous (fun u : Fin k → UnitVector n =>
    (List.map (ι (quadraticForm n)) (List.ofFn fun j => ofLp (u j).val)).prod)
  simpa only [List.map_ofFn, Function.comp_def] using hp

theorem unitVectorWord_mem_spin {n k : ℕ} (u : Fin k → UnitVector n) (hk : Even k) :
    unitVectorWord u ∈ spinGroup (quadraticForm n) := by
  apply vectorWord_mem_spin
  · rw [List.forall_mem_ofFn_iff]
    intro j
    exact unitVector_quadraticForm (u j)
  · simpa only [List.length_ofFn] using hk

/-- A finite union of actual word images covers precisely the Spin carrier. -/
theorem spinCarrier_eq_boundedWordRanges (n : ℕ) :
    (spinGroup (quadraticForm n) : Set (Clifford n)) =
      ⋃ k : {k : Fin (n + 3) // Even k.val},
        Set.range (unitVectorWord : (Fin k.val.val → UnitVector n) → Clifford n) := by
  ext a
  constructor
  · intro ha
    obtain ⟨l, hl, he, hlen, hword⟩ := spin_bounded_even_unit_word (⟨a, ha⟩ : Spin n)
    let k : Fin (n + 3) := ⟨l.length, by omega⟩
    refine Set.mem_iUnion.mpr ⟨⟨k, he⟩, ?_⟩
    let u : Fin l.length → UnitVector n := fun j =>
      ⟨toLp 2 (l.get j), by
        simpa only [Metric.mem_sphere, dist_zero_right] using
          unit_vector_euclidean_norm (l.get j) (hl _ (List.get_mem l j))⟩
    refine ⟨u, ?_⟩
    change vectorWord (List.ofFn (List.get l)) = a
    rw [List.ofFn_get]
    exact hword.symm
  · intro ha
    obtain ⟨k, u, rfl⟩ := Set.mem_iUnion.mp ha
    exact unitVectorWord_mem_spin u k.property

/-- Compactness of the actual subset of the finite-dimensional Clifford algebra. -/
theorem isCompact_spinCarrier (n : ℕ) :
    IsCompact (spinGroup (quadraticForm n) : Set (Clifford n)) := by
  rw [spinCarrier_eq_boundedWordRanges]
  exact isCompact_iUnion fun k => isCompact_range (continuous_unitVectorWord n k.val.val)

/-- The existing Spin subtype topology is compact. -/
instance spinCompactSpace (n : ℕ) : CompactSpace (Spin n) :=
  isCompact_iff_compactSpace.mp (isCompact_spinCarrier n)

/-- Dimension zero is represented by the empty word even though its unit sphere is empty. -/
theorem spin_zero_compact_control :
    unitVectorWord (n := 0) (k := 0) (fun j => Fin.elim0 j) = 1 ∧
      ∀ g : Spin 0, g = 1 := by
  exact ⟨by simp [unitVectorWord], spin_zero_eq_one⟩

/-- The two distinct Spin(1) elements survive the compact parameterization. -/
theorem spin_one_compact_control :
    (minusOne (0 : Fin 1)).val = vectorWord [axis 0, -axis 0] ∧
      minusOne (0 : Fin 1) ≠ 1 ∧
      (∀ g : Spin 1, g = 1 ∨ g = minusOne (0 : Fin 1)) := by
  exact ⟨spin_one_minusOne_word.1, spin_one_two_elements.2, spin_one_two_elements.1⟩

/-- A bounded word represents a motion with nonidentity SO image. -/
theorem bounded_word_halfTurn_control :
    ∃ g : Spin 2, toSpecialOrthogonal 2 g ≠ 1 ∧
      ∃ l : List (Fin 2 → ℝ), (∀ v ∈ l, quadraticForm 2 v = 1) ∧
        Even l.length ∧ l.length ≤ 4 ∧ g.val = vectorWord l := by
  obtain ⟨g, hg, _⟩ := halfTurn_specialOrthogonal_control
  exact ⟨g, hg, spin_bounded_even_unit_word g⟩

/-- A genuine odd unit word stays outside the entire finite compact cover. -/
theorem odd_axis_not_boundedWordRanges :
    ι (quadraticForm 1) (axis 0) ∉
      ⋃ k : {k : Fin 4 // Even k.val},
        Set.range (unitVectorWord : (Fin k.val.val → UnitVector 1) → Clifford 1) := by
  rw [← spinCarrier_eq_boundedWordRanges]
  have h := odd_unit_word_not_spin [axis (0 : Fin 1)]
    (by intro v hv; obtain rfl := List.mem_singleton.mp hv; exact quadraticForm_axis 0)
    (by decide)
  simpa only [SetLike.mem_coe, vectorWord_cons, vectorWord_nil, mul_one] using h

#check spin_bounded_even_unit_word
#check continuous_unitVectorWord
#check isCompact_spinCarrier
example : CompactSpace (Spin 0) := inferInstance
example : CompactSpace (Spin 1) := inferInstance
example : CompactSpace (Spin 10) := inferInstance

assert_pure_kernel exists_normalized_reflection_word
assert_pure_kernel vectorWord_axis_opposite
assert_pure_kernel spin_bounded_even_unit_word
assert_pure_kernel continuous_unitVectorWord
assert_pure_kernel spinCarrier_eq_boundedWordRanges
assert_pure_kernel isCompact_spinCarrier
assert_pure_kernel spinCompactSpace
assert_pure_kernel spin_zero_compact_control
assert_pure_kernel spin_one_compact_control
assert_pure_kernel bounded_word_halfTurn_control
assert_pure_kernel odd_axis_not_boundedWordRanges

#print axioms spin_bounded_even_unit_word
#print axioms isCompact_spinCarrier
#print axioms spinCompactSpace

end PhysProof.EuclideanSpin
