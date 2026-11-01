import PhysProof.Analysis.CStarAlgebra.FourExponentialDecomposition
import PhysProof.Analysis.CStarAlgebra.StrongExponentialApproximation
import PhysProof.Physics.QFT.FreeField.FreeScalarCompactSmearingApproximation

/-!
# Norm-controlled finite-vector approximation in actual local algebras

The input algebra is the actual norm-closed algebra for an arbitrary region.
The final approximation controls finitely many vectors and their adjoint
images; no separability or common sequence for arbitrary operators is assumed.
-/

noncomputable section
open Set Filter NormedSpace
open scoped Topology ComplexStarModule

namespace PhysProof.FreeScalarNormControlledApproximation
open BoseFockSpace FreeScalarCompactSmearingApproximation StrongExponentialApproximation

abbrev Op (m : ℝ) (hm : 0 < m) := ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm

/-- Intermediate algebraic approximants carry an earned uniform bound, which may depend on
that polynomial. The final operator bound is earned later from exponential unitaries. -/
def PolynomialApproximation (m : ℝ) (hm : 0 < m) (O : Set PauliJordan.Position)
    (A : Op m hm) : Prop :=
  ∃ B : ℕ → Op m hm, ∃ C : ℝ, 0 ≤ C ∧
    (∀ n, B n ∈ FreeScalarLocalAlgebras.algebra m hm (boundedRegion O n)) ∧
    (∀ n, ‖B n‖ ≤ C) ∧
    (∀ v, Tendsto (fun n => B n v) atTop (𝓝 (A v))) ∧
    (∀ v, Tendsto (fun n => star (B n) v) atTop (𝓝 (star A v)))

set_option backward.isDefEq.respectTransparency false in
/-- Every actual algebraic star polynomial has bounded strong/star cutoff approximants. -/
theorem polynomial_approximation (m : ℝ) (hm : 0 < m) (O : Set PauliJordan.Position)
    (A : Op m hm)
    (hA : A ∈ StarAlgebra.adjoin ℂ
      (segalUnitaryGenerators (FreeScalarLocalAlgebras.localizedOneParticle m hm O))) :
    PolynomialApproximation m hm O A := by
  induction hA using StarAlgebra.adjoin_induction with
  | mem A hA =>
    rcases hA with ⟨v, ⟨f, hf, rfl⟩, t, rfl⟩
    exact ⟨fun n => generator m hm (SchwartzCutoffApproximation.cutoff n f) t,
      1, zero_le_one, generator_cutoff_mem m hm f hf t,
      fun n => (generator_norm m hm _ t).le,
      generator_tendsto_cutoff m hm f t, generator_star_tendsto_cutoff m hm f t⟩
  | algebraMap c =>
    exact ⟨fun _ => algebraMap ℂ (Op m hm) c, ‖algebraMap ℂ (Op m hm) c‖,
      norm_nonneg _, fun n => (FreeScalarLocalAlgebras.algebra m hm _).algebraMap_mem c,
      fun _ => le_rfl, fun _ => tendsto_const_nhds, fun _ => tendsto_const_nhds⟩
  | add A D hA hD ihA ihD =>
    obtain ⟨B, C, hC, hmem, hb, hs, hstar⟩ := ihA
    obtain ⟨E, K, hK, hemem, he, hes, hestar⟩ := ihD
    refine ⟨fun n => B n + E n, C + K, add_nonneg hC hK,
      fun n => (FreeScalarLocalAlgebras.algebra m hm _).add_mem (hmem n) (hemem n),
      fun n => (norm_add_le _ _).trans (add_le_add (hb n) (he n)), ?_, ?_⟩
    · intro v
      simpa only [ContinuousLinearMap.add_apply] using (hs v).add (hes v)
    · intro v
      simpa only [star_add, ContinuousLinearMap.add_apply] using (hstar v).add (hestar v)
  | mul A D hA hD ihA ihD =>
    obtain ⟨B, C, hC, hmem, hb, hs, hstar⟩ := ihA
    obtain ⟨E, K, hK, hemem, he, hes, hestar⟩ := ihD
    refine ⟨fun n => B n * E n, C * K, mul_nonneg hC hK,
      fun n => (FreeScalarLocalAlgebras.algebra m hm _).mul_mem (hmem n) (hemem n),
      fun n => (norm_mul_le _ _).trans (mul_le_mul (hb n) (he n) (norm_nonneg _) hC), ?_, ?_⟩
    · intro v
      exact tendsto_apply_of_bound B A hs hC hb (hes v)
    · intro v
      have ht := tendsto_apply_of_bound (fun n => star (E n)) (star D) hestar hK
        (fun n => by simpa only [norm_star] using he n) (hstar v)
      simpa only [star_mul, ContinuousLinearMap.mul_apply] using ht
  | star A hA ih =>
    obtain ⟨B, C, hC, hmem, hb, hs, hstar⟩ := ih
    refine ⟨fun n => star (B n), C, hC,
      fun n => star_mem (hmem n),
      fun n => by simpa only [norm_star] using hb n, hstar, ?_⟩
    simpa only [star_star] using hs

set_option backward.isDefEq.respectTransparency false in
/-- The symmetrized exponential remains in the same actual closed local algebra. -/
theorem expRealPart_mem (m : ℝ) (hm : 0 < m) (O : Set PauliJordan.Position)
    (A : Op m hm) (hA : A ∈ FreeScalarLocalAlgebras.algebra m hm O) :
    expRealPart A ∈ FreeScalarLocalAlgebras.algebra m hm O := by
  rw [expRealPart_eq, realPart_apply_coe]
  apply exp_mem (R := ℂ) (segalLocalAlgebra_closed _)
  apply (FreeScalarLocalAlgebras.algebra m hm O).smul_mem
  rw [← Complex.coe_smul]
  exact (FreeScalarLocalAlgebras.algebra m hm O).smul_mem
    ((FreeScalarLocalAlgebras.algebra m hm O).add_mem hA
      ((FreeScalarLocalAlgebras.algebra m hm O).star_mem' hA)) _

set_option backward.isDefEq.respectTransparency false in
/-- Norm closure is used only to select a polynomial for the given finite set of vectors.
Its cutoff sequence then supplies one genuinely bounded-region unitary. -/
theorem bounded_expRealPart_approximation (m : ℝ) (hm : 0 < m)
    (O : Set PauliJordan.Position) (A : Op m hm)
    (hA : A ∈ FreeScalarLocalAlgebras.algebra m hm O)
    (F : Finset (ScalarFockSpace m hm)) {ε : ℝ} (hε : 0 < ε) :
    ∃ V : Set PauliJordan.Position, Bornology.IsBounded V ∧ V ⊆ O ∧
      ∃ U : Op m hm, U ∈ FreeScalarLocalAlgebras.algebra m hm V ∧
        U ∈ unitary (Op m hm) ∧ ‖U‖ ≤ 1 ∧
        ∀ v ∈ F, ‖(U - expRealPart A) v‖ < ε ∧
          ‖(star U - star (expRealPart A)) v‖ < ε := by
  have hnear : ∀ᶠ P : Op m hm in 𝓝 A, ∀ v ∈ F,
      dist (expRealPart P v) (expRealPart A v) < ε / 2 ∧
      dist (star (expRealPart P) v) (star (expRealPart A) v) < ε / 2 := by
    apply F.eventually_all.mpr
    intro v hv
    have hc : Continuous (fun P : Op m hm => expRealPart P v) :=
      (ContinuousLinearMap.apply ℂ (ScalarFockSpace m hm) v).continuous.comp
        continuous_expRealPart
    have hcs : Continuous (fun P : Op m hm => star (expRealPart P) v) :=
      (ContinuousLinearMap.apply ℂ (ScalarFockSpace m hm) v).continuous.comp
        continuous_expRealPart.star
    exact (Metric.tendsto_nhds.mp (hc.tendsto A) _ (half_pos hε)).and
      (Metric.tendsto_nhds.mp (hcs.tendsto A) _ (half_pos hε))
  obtain ⟨P, hPnear, hP⟩ := mem_closure_iff_nhds.mp hA _ hnear
  obtain ⟨B, C, hC, hmem, hbound, hs, hstar⟩ := polynomial_approximation m hm O P hP
  have hevent : ∀ᶠ n in atTop, ∀ v ∈ F,
      dist (expRealPart (B n) v) (expRealPart P v) < ε / 2 ∧
      dist (star (expRealPart (B n)) v) (star (expRealPart P) v) < ε / 2 := by
    apply F.eventually_all.mpr
    intro v hv
    exact (Metric.tendsto_nhds.mp (tendsto_expRealPart_apply B P hs hstar hC hbound v)
      _ (half_pos hε)).and (Metric.tendsto_nhds.mp
        (tendsto_star_expRealPart_apply B P hs hstar hC hbound v) _ (half_pos hε))
  obtain ⟨n, hn⟩ := hevent.exists
  refine ⟨boundedRegion O n, boundedRegion_bounded O n, boundedRegion_subset O n,
    expRealPart (B n), expRealPart_mem m hm _ _ (hmem n),
    expRealPart_mem_unitary _, norm_expRealPart_le _, ?_⟩
  intro v hv
  constructor
  · rw [ContinuousLinearMap.sub_apply, ← dist_eq_norm]
    exact (dist_triangle _ (expRealPart P v) _).trans_lt
      ((add_lt_add (hn v hv).1 (hPnear v hv).1).trans_eq (add_halves ε))
  · rw [ContinuousLinearMap.sub_apply, ← dist_eq_norm]
    exact (dist_triangle _ (star (expRealPart P) v) _).trans_lt
      ((add_lt_add (hn v hv).2 (hPnear v hv).2).trans_eq (add_halves ε))

set_option backward.isDefEq.respectTransparency false in
/-- Every operator in the actual norm-closed local algebra has a bounded-region approximation
on any prescribed finite set of vectors, simultaneously for the operator and its adjoint.
The final norm bound is uniform in the region, vectors, and accuracy. -/
theorem bounded_operator_approximation (m : ℝ) (hm : 0 < m)
    (O : Set PauliJordan.Position) (A : Op m hm)
    (hA : A ∈ FreeScalarLocalAlgebras.algebra m hm O)
    (F : Finset (ScalarFockSpace m hm)) {ε : ℝ} (hε : 0 < ε) :
    ∃ V : Set PauliJordan.Position, Bornology.IsBounded V ∧ V ⊆ O ∧
      ∃ B : Op m hm, B ∈ FreeScalarLocalAlgebras.algebra m hm V ∧
        ‖B‖ ≤ 4 * ‖A‖ ∧ ∀ v ∈ F,
          ‖(B - A) v‖ < ε ∧ ‖(star B - star A) v‖ < ε := by
  classical
  let S := FreeScalarLocalAlgebras.algebra m hm O
  letI : IsClosed (S : Set (Op m hm)) := segalLocalAlgebra_closed _
  obtain ⟨c, h, hrep, hc⟩ :=
    FourExponentialDecomposition.exists_four_exponentials (⟨A, hA⟩ : S)
  let H : Fin 4 → Op m hm := fun i => ((h i : S) : Op m hm)
  have hH (i : Fin 4) : H i ∈ FreeScalarLocalAlgebras.algebra m hm O := (h i : S).property
  have heq : A = ∑ i, c i • expRealPart (H i) := by
    have he := congrArg S.subtype hrep
    simp only [map_sum, StarSubalgebra.subtype_apply, SetLike.val_smul] at he
    change A = _ at he
    refine he.trans (Finset.sum_congr rfl (fun i _ => ?_))
    exact congrArg (fun x : Op m hm => c i • x) (expUnitary_subtype S (h i))
  have hc' (i : Fin 4) : ‖c i‖ ≤ ‖A‖ := hc i
  let δ := ε / (4 * (‖A‖ + 1))
  have hδ : 0 < δ := by dsimp [δ]; positivity
  have happ (i : Fin 4) := bounded_expRealPart_approximation m hm O (H i) (hH i) F hδ
  choose V hVb hVO U hUm hUu hUn hUclose using happ
  let W := ⋃ i, V i
  have hWb : Bornology.IsBounded W := Bornology.isBounded_iUnion.mpr hVb
  have hWO : W ⊆ O := iUnion_subset hVO
  have hUW (i : Fin 4) : U i ∈ FreeScalarLocalAlgebras.algebra m hm W :=
    FreeScalarLocalAlgebras.isotony m hm (subset_iUnion V i) (hUm i)
  let B := ∑ i, c i • U i
  have hBm : B ∈ FreeScalarLocalAlgebras.algebra m hm W := by
    exact (FreeScalarLocalAlgebras.algebra m hm W).sum_mem
      (fun i _ => (FreeScalarLocalAlgebras.algebra m hm W).smul_mem (hUW i) (c i))
  have hBn : ‖B‖ ≤ 4 * ‖A‖ := by
    calc
      _ ≤ ∑ i, ‖c i • U i‖ := norm_sum_le _ _
      _ = ∑ i, ‖c i‖ * ‖U i‖ := by simp only [norm_smul]
      _ ≤ ∑ _ : Fin 4, ‖A‖ := Finset.sum_le_sum fun i _ => by
        simpa only [mul_one] using mul_le_mul (hc' i) (hUn i) (norm_nonneg _) (norm_nonneg A)
      _ = 4 * ‖A‖ := by simp
  have herror : 4 * (‖A‖ * δ) < ε := by
    have hh : 4 * ((‖A‖ + 1) * δ) = ε := by dsimp [δ]; field_simp
    nlinarith
  refine ⟨W, hWb, hWO, B, hBm, hBn, ?_⟩
  intro v hv
  have he (i : Fin 4) : ‖(U i - expRealPart (H i)) v‖ ≤ δ := (hUclose i v hv).1.le
  have hse (i : Fin 4) : ‖(star (U i) - star (expRealPart (H i))) v‖ ≤ δ :=
    (hUclose i v hv).2.le
  constructor
  · calc
      _ = ‖((∑ i, c i • U i) - ∑ i, c i • expRealPart (H i)) v‖ := by rw [← heq]
      _ ≤ ∑ i, ‖c i‖ * ‖(U i - expRealPart (H i)) v‖ :=
        norm_sum_smul_sub_apply_le c U (fun i => expRealPart (H i)) v
      _ ≤ ∑ _ : Fin 4, ‖A‖ * δ := Finset.sum_le_sum fun i _ =>
        mul_le_mul (hc' i) (he i) (norm_nonneg _) (norm_nonneg A)
      _ = 4 * (‖A‖ * δ) := by simp
      _ < ε := herror
  · calc
      _ = ‖((∑ i, star (c i) • star (U i)) -
          ∑ i, star (c i) • star (expRealPart (H i))) v‖ := by
        change ‖(star (∑ i, c i • U i) - star A) v‖ = _
        have hsa : star A = ∑ i, star (c i) • star (expRealPart (H i)) := by
          rw [heq, star_sum]
          simp only [star_smul]
        rw [hsa, star_sum]
        simp only [star_smul]
      _ ≤ ∑ i, ‖star (c i)‖ * ‖(star (U i) - star (expRealPart (H i))) v‖ :=
        norm_sum_smul_sub_apply_le (fun i => star (c i)) (fun i => star (U i))
          (fun i => star (expRealPart (H i))) v
      _ ≤ ∑ _ : Fin 4, ‖A‖ * δ := Finset.sum_le_sum fun i _ => by
        rw [norm_star]
        exact mul_le_mul (hc' i) (hse i) (norm_nonneg _) (norm_nonneg A)
      _ = 4 * (‖A‖ * δ) := by simp
      _ < ε := herror

/-- Zero needs no support enlargement, including when the input region is empty. -/
theorem zero_control (m : ℝ) (hm : 0 < m) (O : Set PauliJordan.Position)
    (F : Finset (ScalarFockSpace m hm)) {ε : ℝ} (hε : 0 < ε) :
    ∃ V : Set PauliJordan.Position, Bornology.IsBounded V ∧ V ⊆ O ∧
      (0 : Op m hm) ∈ FreeScalarLocalAlgebras.algebra m hm V ∧
      ‖(0 : Op m hm)‖ ≤ 4 * ‖(0 : Op m hm)‖ ∧
      ∀ v ∈ F, ‖((0 : Op m hm) - 0) v‖ < ε := by
  refine ⟨∅, Bornology.isBounded_empty, empty_subset O, ?_, ?_, ?_⟩
  · exact (FreeScalarLocalAlgebras.algebra m hm ∅).zero_mem
  · simp
  · simpa using fun _ _ => hε

/-- Even the empty region contains the actual nonzero identity of the unital local algebra. -/
theorem empty_region_identity_control (m : ℝ) (hm : 0 < m) :
    (1 : Op m hm) ∈ FreeScalarLocalAlgebras.algebra m hm ∅ ∧ ‖(1 : Op m hm)‖ = 1 := by
  letI : Nontrivial (ScalarFockSpace m hm) := segalFockNontrivial
  exact ⟨(FreeScalarLocalAlgebras.algebra m hm ∅).one_mem, norm_one⟩

set_option backward.isDefEq.respectTransparency false in
/-- The new approximation theorem acts nontrivially on the actual vacuum, even when applied
through the unbounded full-region algebra. Both zero and the identity are excluded
for its witness. -/
theorem actual_vacuum_control (m : ℝ) (hm : 0 < m) :
    ∃ A : Op m hm, A ∈ FreeScalarLocalAlgebras.algebra m hm Set.univ ∧ ‖A‖ = 1 ∧
      A (vacuum (OneParticleSpace m hm)) ≠ vacuum (OneParticleSpace m hm) ∧
      ∃ V : Set PauliJordan.Position, Bornology.IsBounded V ∧
        ∃ B : Op m hm, B ∈ FreeScalarLocalAlgebras.algebra m hm V ∧ ‖B‖ ≤ 4 ∧
          B (vacuum (OneParticleSpace m hm)) ≠ 0 ∧
          B (vacuum (OneParticleSpace m hm)) ≠ vacuum (OneParticleSpace m hm) := by
  classical
  obtain ⟨f, _, _, _, t, _, hmove, _⟩ := actual_mode_control m hm
  let A := generator m hm f t
  let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  have hA : A ∈ FreeScalarLocalAlgebras.algebra m hm Set.univ :=
    FreeScalarLocalAlgebras.generator_mem m hm Set.univ f (subset_univ _) t
  have hn : ‖A‖ = 1 := generator_norm m hm f t
  have hΩ : ‖A Ω‖ = 1 := (generator_norm_apply m hm f t Ω).trans (vacuum_norm _)
  have hd : 0 < dist (A Ω) Ω := dist_pos.mpr hmove
  let ε := min (1 / 2 : ℝ) (dist (A Ω) Ω / 2)
  have hε : 0 < ε := lt_min (by norm_num) (half_pos hd)
  obtain ⟨V, hV, _, B, hB, hBn, hclose⟩ :=
    bounded_operator_approximation m hm Set.univ A hA {Ω} hε
  have he : ‖(B - A) Ω‖ < ε := (hclose Ω (Finset.mem_singleton_self Ω)).1
  have he1 : ε ≤ 1 / 2 := min_le_left _ _
  have he2 : ε ≤ dist (A Ω) Ω / 2 := min_le_right _ _
  refine ⟨A, hA, hn, hmove, V, hV, B, hB, ?_, ?_, ?_⟩
  · simpa only [hn, mul_one] using hBn
  · intro hz
    rw [ContinuousLinearMap.sub_apply, hz, zero_sub, norm_neg, hΩ] at he
    linarith
  · intro hz
    rw [ContinuousLinearMap.sub_apply, hz, ← dist_eq_norm, dist_comm] at he
    linarith

#check @polynomial_approximation
#check @bounded_operator_approximation
#check @actual_vacuum_control
assert_pure_kernel Op
assert_pure_kernel PolynomialApproximation
assert_pure_kernel polynomial_approximation
assert_pure_kernel expRealPart_mem
assert_pure_kernel bounded_expRealPart_approximation
assert_pure_kernel bounded_operator_approximation
assert_pure_kernel zero_control
assert_pure_kernel empty_region_identity_control
assert_pure_kernel actual_vacuum_control
#print axioms polynomial_approximation
#print axioms bounded_expRealPart_approximation
#print axioms bounded_operator_approximation
#print axioms empty_region_identity_control
#print axioms actual_vacuum_control

end PhysProof.FreeScalarNormControlledApproximation
