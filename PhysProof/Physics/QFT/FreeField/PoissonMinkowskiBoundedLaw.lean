/- @dashboard
id: poisson_minkowski_bounded_law
label: Bounded Minkowski Poisson Joint Laws
phase: 6
difficulty: hard
blocks:
blockedBy: poisson_minkowski_locally_finite
desc: Independent Poisson counts on bounded disjoint regions of the infinite-volume sample.
relevance: Establishes finite-dimensional distributions of the actual random measure.
diffRationale: Combines independent shell vectors with cutoff and geometric volume additivity.
ref: Mathlib characteristic functions of independent sums
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Probability/Independence/CharacteristicFunction.html
-/

import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiLocallyFinite

/-!
# Bounded joint laws of the constructed Minkowski Poisson measure

Every finite family of bounded measurable regions meets only finitely many radial
shells. The actual independent shell vectors have explicitly calculated Poisson
characteristic functions. Multiplying them and adding the disjoint shell volumes
proves the joint product law, including zero intensity and null regions. The same
law holds under the actual measure-valued pushforward. All count integrability is
established by finite sums before using expectations.

No assertion here covers unbounded regions, global Lorentz covariance, partition
independence or simplicity. Existing construction and opaque sprinkling interfaces
are preserved.
-/

/- PLAIN
A bounded collection of viewing windows receives points from only finitely many
bands. Their independent contributions add to Poisson counts with the exact
geometric volumes. Disjoint windows have mutually independent counts, even when
each window crosses band boundaries.
confidence: 95
breaks: The result concerns bounded measurable windows; invariance of the whole
random measure and absence of repeated points remain separate claims.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Set
open scoped NNReal ENNReal

namespace PhysProof.PoissonMinkowskiBoundedLaw
open PoissonMinkowskiLocallyFinite Pregeometry.PoissonSpatial

theorem bounded_count_measurable (A : Set Spacetime) (hA : MeasurableSet A) :
    Measurable (fun ω => (sampleMeasure ω).real A) :=
  ((Measure.measurable_coe hA).comp sampleMeasure_measurable).ennreal_toReal

/-- Integrability follows from the genuine finite shell decomposition. -/
theorem bounded_count_integrable (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    Integrable (fun ω => (sampleMeasure ω).real A) (samplingLaw ρ) := by
  obtain ⟨N, hN⟩ := bounded_cutoff A hb
  have he := funext (fun ω => sampleMeasure_real_bounded ω A hA N hN)
  rw [he]
  exact integrable_finset_sum _ (fun n _ => shell_count_integrable ρ n A hA)

theorem bounded_volume_partition (A : Set Spacetime) (hA : MeasurableSet A)
    (hb : Bornology.IsBounded A) (N : ℕ) (hN : ∀ x ∈ A, ‖x‖ < N) :
    volume.real A = ∑ n ∈ Finset.range N, volume.real (A ∩ shell n) := by
  conv_lhs => rw [bounded_partition A N hN]
  apply measureReal_biUnion_finset
  · intro n _ m _ hnm
    exact (shell_disjoint hnm).mono Set.inter_subset_right Set.inter_subset_right
  · exact fun n _ => hA.inter (shell_measurable n)
  · exact fun n _ => ne_top_of_le_ne_top hb.measure_lt_top.ne
      (measure_mono Set.inter_subset_left)

/-- The conditional placement normalization cancels the finite shell volume. -/
theorem shell_regional_rate (ρ : ℝ≥0) (n : ℕ) (A : Set Spacetime) :
    ((ρ * ((shellVolume n) Set.univ).toNNReal : ℝ≥0) : ℝ) *
      ((((shellVolume n) Set.univ)⁻¹ • shellVolume n).real (Subtype.val ⁻¹' A)) =
        (ρ : ℝ) * volume.real (A ∩ shell n) := by
  simp only [NNReal.coe_mul, measureReal_ennreal_smul_apply, ENNReal.toReal_inv]
  change (ρ : ℝ) * (shellVolume n).real Set.univ *
    (((shellVolume n).real Set.univ)⁻¹ * (shellVolume n).real (Subtype.val ⁻¹' A)) = _
  rw [mul_assoc, ← mul_assoc ((shellVolume n).real Set.univ),
    mul_inv_cancel₀ (measureReal_univ_ne_zero), one_mul]
  rw [measureReal_def, shellVolume_region]
  rfl

section Family
variable {ι : Type*} [Fintype ι]

omit [Fintype ι] in
/-- A shell's full count vector is measurable. -/
theorem shell_vector_measurable (n : ℕ) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) :
    Measurable (fun s : ShellSample n => fun i => countIn (Subtype.val ⁻¹' A i) s) :=
  measurable_pi_lambda _ (fun i => countIn_measurable _ (measurable_subtype_coe (hA i)))

theorem shell_vector_charFun [DecidableEq ι] (ρ : ℝ≥0) (n : ℕ)
    (A : ι → Set Spacetime) (hA : ∀ i, MeasurableSet (A i))
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) (L : StrongDual ℝ (ι → ℝ)) :
    charFunDual ((shellLaw ρ n).map
      (fun s => fun i => countIn (Subtype.val ⁻¹' A i) s)) L =
      Complex.exp (∑ i, (ρ : ℂ) * (volume.real (A i ∩ shell n) : ℂ) *
        (Complex.exp ((L (Pi.single i 1) : ℂ) * Complex.I) - 1)) := by
  rw [shellLaw, finiteVolumeLaw, charFunDual_countIn_family _ _ _
    (fun i => measurable_subtype_coe (hA i)) (fun i j hij => (hd hij).preimage _)]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  rw [← Complex.ofReal_mul, shell_regional_rate, Complex.ofReal_mul]

/-- True independence of the shell vectors, followed by finite convolution. -/
theorem bounded_family_charFun [DecidableEq ι] (ρ : ℝ≥0)
    (A : ι → Set Spacetime) (hA : ∀ i, MeasurableSet (A i))
    (hb : ∀ i, Bornology.IsBounded (A i))
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) (L : StrongDual ℝ (ι → ℝ)) :
    charFunDual ((samplingLaw ρ).map (fun ω i => (sampleMeasure ω).real (A i))) L =
      Complex.exp (∑ i, (ρ : ℂ) * (volume.real (A i) : ℂ) *
        (Complex.exp ((L (Pi.single i 1) : ℂ) * Complex.I) - 1)) := by
  obtain ⟨N, hN⟩ := bounded_cutoff (⋃ i, A i) (Bornology.isBounded_iUnion.mpr hb)
  have hcut (i : ι) (x : Spacetime) (hx : x ∈ A i) : ‖x‖ < N :=
    hN x (Set.mem_iUnion.mpr ⟨i, hx⟩)
  let V := fun n (s : ShellSample n) => fun i => countIn (Subtype.val ⁻¹' A i) s
  have hm (n : ℕ) : Measurable (V n) := shell_vector_measurable n A hA
  have hi : iIndepFun (fun n (ω : Sample) => V n (ω n)) (samplingLaw ρ) :=
    iIndepFun_infinitePi hm
  have he : (fun ω i => (sampleMeasure ω).real (A i)) =
      fun ω => ∑ n ∈ Finset.range N, V n (ω n) := by
    funext ω i
    simpa only [Finset.sum_apply] using sampleMeasure_real_bounded ω (A i) (hA i) N (hcut i)
  have hsum := (hi.restrict (Finset.range N)).charFunDual_map_fun_finset_sum_eq_prod
    (fun n _ => ((hm n).comp (measurable_pi_apply n)).aemeasurable)
  simp only [Function.comp_def] at hsum
  rw [he, hsum]
  simp only [Finset.prod_apply]
  have hcoord (n : ℕ) :
      (samplingLaw ρ).map (fun ω => V n (ω n)) = (shellLaw ρ n).map (V n) := by
    rw [← Function.comp_def, ← Measure.map_map (hm n) (measurable_pi_apply n)]
    rw [samplingLaw, Measure.infinitePi_map_eval]
  simp_rw [hcoord]
  dsimp only [V]
  simp_rw [shell_vector_charFun ρ _ A hA hd L]
  rw [← Complex.exp_sum]
  congr 1
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  rw [← Finset.sum_mul, ← Finset.mul_sum, ← Complex.ofReal_sum,
    ← bounded_volume_partition (A i) (hA i) (hb i) N (hcut i)]

/-- The actual bounded joint law is a product of geometric-intensity Poisson laws. -/
theorem bounded_count_family_law (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hb : ∀ i, Bornology.IsBounded (A i))
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) :
    (samplingLaw ρ).map (fun ω i => (sampleMeasure ω).real (A i)) =
      Measure.pi (fun i => (poissonMeasure (ρ * (volume (A i)).toNNReal)).map
        (fun n : ℕ => (n : ℝ))) := by
  classical
  haveI : IsProbabilityMeasure ((samplingLaw ρ).map
      (fun ω i => (sampleMeasure ω).real (A i))) :=
    Measure.isProbabilityMeasure_map
      (measurable_pi_lambda _ (fun i => bounded_count_measurable _ (hA i))).aemeasurable
  apply Measure.ext_of_charFunDual
  funext L
  rw [bounded_family_charFun ρ A hA hb hd L, Complex.exp_sum, charFunDual_pi]
  apply Finset.prod_congr rfl
  intro i _
  rw [charFunDual_real_eq_charFun, charFun_poisson_count]
  simp only [NNReal.coe_mul, Complex.ofReal_mul, measureReal_def]
  rfl

omit [Fintype ι] in
theorem bounded_count_marginal [Finite ι] (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hb : ∀ i, Bornology.IsBounded (A i))
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) (i : ι) :
    (samplingLaw ρ).map (fun ω => (sampleMeasure ω).real (A i)) =
      (poissonMeasure (ρ * (volume (A i)).toNNReal)).map (fun n : ℕ => (n : ℝ)) := by
  classical
  letI := Fintype.ofFinite ι
  haveI : ∀ i : ι, IsProbabilityMeasure ((poissonMeasure
      (ρ * (volume (A i)).toNNReal)).map (fun n : ℕ => (n : ℝ))) :=
    fun _ => Measure.isProbabilityMeasure_map (measurable_of_countable _).aemeasurable
  have h := congrArg (Measure.map (Function.eval i)) (bounded_count_family_law ρ A hA hb hd)
  rw [Measure.map_map (measurable_pi_apply i)
    (measurable_pi_lambda _ (fun i => bounded_count_measurable _ (hA i))),
    (measurePreserving_eval _ i).map_eq] at h
  exact h

omit [Fintype ι] in
/-- Mutual independence is obtained from the calculated joint law. -/
theorem bounded_counts_iIndepFun [Finite ι] (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hb : ∀ i, Bornology.IsBounded (A i))
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) :
    iIndepFun (fun i ω => (sampleMeasure ω).real (A i)) (samplingLaw ρ) := by
  classical
  letI := Fintype.ofFinite ι
  apply (iIndepFun_iff_map_fun_eq_pi_map
    (fun i => (bounded_count_measurable _ (hA i)).aemeasurable)).2
  simp_rw [bounded_count_marginal ρ A hA hb hd]
  exact bounded_count_family_law ρ A hA hb hd

/-- The same finite-dimensional distribution under the actual Giry pushforward. -/
theorem countingMeasureLaw_bounded_family (ρ : ℝ≥0) (A : ι → Set Spacetime)
    (hA : ∀ i, MeasurableSet (A i)) (hb : ∀ i, Bornology.IsBounded (A i))
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) :
    (PoissonMinkowskiLocallyFinite.countingMeasureLaw ρ).map
        (fun ν : Measure Spacetime => fun i => ν.real (A i)) =
      Measure.pi (fun i => (poissonMeasure (ρ * (volume (A i)).toNNReal)).map
        (fun n : ℕ => (n : ℝ))) := by
  have hm : Measurable (fun ν : Measure Spacetime => fun i => ν.real (A i)) :=
    measurable_pi_lambda _ (fun i => (Measure.measurable_coe (hA i)).ennreal_toReal)
  rw [PoissonMinkowskiLocallyFinite.countingMeasureLaw,
    Measure.map_map hm sampleMeasure_measurable]
  exact bounded_count_family_law ρ A hA hb hd

end Family

/-- A single arbitrary bounded measurable region has the stated Poisson law. -/
theorem bounded_count_law (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    (samplingLaw ρ).map (fun ω => (sampleMeasure ω).real A) =
      (poissonMeasure (ρ * (volume A).toNNReal)).map (fun n : ℕ => (n : ℝ)) :=
  bounded_count_marginal ρ (fun _ : Unit => A) (fun _ => hA) (fun _ => hb)
    (fun i j hij => (hij (Subsingleton.elim i j)).elim) ()

/-- The finite cutoff also earns the expectation for noncompact bounded regions. -/
theorem expected_bounded_count (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    (∫ ω, (sampleMeasure ω).real A ∂samplingLaw ρ) = (ρ : ℝ) * volume.real A := by
  obtain ⟨N, hN⟩ := bounded_cutoff A hb
  rw [funext (fun ω => sampleMeasure_real_bounded ω A hA N hN),
    integral_finset_sum _ (fun n _ => shell_count_integrable ρ n A hA)]
  simp_rw [expected_shell_count ρ _ A hA]
  rw [← Finset.mul_sum, ← bounded_volume_partition A hA hb N hN]

theorem countingMeasureLaw_bounded_integrable (ρ : ℝ≥0) (A : Set Spacetime)
    (hA : MeasurableSet A) (hb : Bornology.IsBounded A) :
    Integrable (fun ν : Measure Spacetime => ν.real A)
      (PoissonMinkowskiLocallyFinite.countingMeasureLaw ρ) := by
  have hm : Measurable (fun ν : Measure Spacetime => ν.real A) :=
    (Measure.measurable_coe hA).ennreal_toReal
  exact (integrable_map_measure hm.aestronglyMeasurable
    sampleMeasure_measurable.aemeasurable).2 (bounded_count_integrable ρ A hA hb)

/-- Three separated viewing windows, each straddling an integer shell boundary. -/
def annulus (i : Fin 3) : Set Spacetime :=
  {x | 2 * (i : ℝ) + 1 / 2 < ‖x‖ ∧ ‖x‖ < 2 * (i : ℝ) + 3 / 2}

#check annulus

theorem annulus_open (i : Fin 3) : IsOpen (annulus i) :=
  (isOpen_lt continuous_const continuous_norm).inter
    (isOpen_lt continuous_norm continuous_const)

theorem annulus_bounded (i : Fin 3) : Bornology.IsBounded (annulus i) :=
  isBounded_iff_forall_norm_le.2 ⟨2 * (i : ℝ) + 3 / 2, fun _ hx => hx.2.le⟩

theorem annuli_disjoint : Pairwise (fun i j => Disjoint (annulus i) (annulus j)) := by
  intro i j hij
  apply Set.disjoint_left.2
  intro x hx hy
  rcases lt_or_gt_of_ne (show i.val ≠ j.val from fun h => hij (Fin.ext h)) with h | h
  · have : (i : ℝ) + 1 ≤ j := by exact_mod_cast h
    linarith [hx.2, hy.1]
  · have : (j : ℝ) + 1 ≤ i := by exact_mod_cast h
    linarith [hy.2, hx.1]

/-- An explicit open radial interval has positive actual four-volume. -/
theorem radial_interval_volume_pos (a b : ℝ) (ha : 0 ≤ a) (hab : a < b) :
    0 < volume {x : Spacetime | a < ‖x‖ ∧ ‖x‖ < b} := by
  have ho : IsOpen {x : Spacetime | a < ‖x‖ ∧ ‖x‖ < b} :=
    (isOpen_lt continuous_const continuous_norm).inter
      (isOpen_lt continuous_norm continuous_const)
  obtain ⟨x, hx⟩ := exists_norm_eq Spacetime (show 0 ≤ (a + b) / 2 by linarith only [ha, hab])
  apply ho.measure_pos volume
  exact ⟨x, by
    change a < ‖x‖ ∧ ‖x‖ < b
    rw [hx]
    constructor <;> linarith only [hab]⟩

theorem annulus_volume_pos (i : Fin 3) : 0 < volume (annulus i) :=
  radial_interval_volume_pos _ _ (by positivity) (by linarith)

/-- Each control window has positive volume in its lower shell. -/
theorem annulus_lower_shell_pos (i : Fin 3) :
    0 < volume (annulus i ∩ shell (2 * i.val)) := by
  have hp := radial_interval_volume_pos (2 * (i : ℝ) + 1 / 2)
    (2 * (i : ℝ) + 1) (by positivity) (by linarith)
  apply lt_of_lt_of_le hp (measure_mono ?_)
  intro x hx
  change _ < ‖x‖ ∧ ‖x‖ < _ at hx
  change (_ < ‖x‖ ∧ ‖x‖ < _) ∧ ((2 * i.val : ℕ) : ℝ) ≤ ‖x‖ ∧ ‖x‖ < _
  push_cast
  constructor <;> constructor <;> linarith

/-- Each control window has positive volume in its upper shell as well. -/
theorem annulus_upper_shell_pos (i : Fin 3) :
    0 < volume (annulus i ∩ shell (2 * i.val + 1)) := by
  have hp := radial_interval_volume_pos (2 * (i : ℝ) + 1)
    (2 * (i : ℝ) + 3 / 2) (by positivity) (by linarith)
  apply lt_of_lt_of_le hp (measure_mono ?_)
  intro x hx
  change _ < ‖x‖ ∧ ‖x‖ < _ at hx
  change (_ < ‖x‖ ∧ ‖x‖ < _) ∧ ((2 * i.val + 1 : ℕ) : ℝ) ≤ ‖x‖ ∧ ‖x‖ < _
  push_cast
  constructor <;> constructor <;> linarith

/-- A nontrivial three-region event has positive probability at every positive density. -/
theorem three_annuli_one_pos (ρ : ℝ≥0) (hρ : 0 < ρ) :
    0 < ((samplingLaw ρ).map
      (fun ω => fun i : Fin 3 => (sampleMeasure ω).real (annulus i))).real
        {fun _ : Fin 3 => (1 : ℝ)} := by
  rw [bounded_count_family_law ρ annulus (fun i => (annulus_open i).measurableSet)
    annulus_bounded annuli_disjoint, measureReal_def, Measure.pi_singleton,
    ENNReal.toReal_prod]
  apply Finset.prod_pos
  intro i _
  rw [Measure.map_apply (measurable_of_countable _) (measurableSet_singleton (1 : ℝ))]
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' {1} = {1} := by ext n; simp
  rw [he]
  exact poissonMeasure_real_singleton_pos 1 (mul_pos hρ
    (ENNReal.toNNReal_pos (annulus_volume_pos i).ne' (annulus_bounded i).measure_lt_top.ne))

/-- Zero density is included: all three genuinely positive-volume windows are empty. -/
theorem zero_density_three_annuli :
    ((samplingLaw 0).map
      (fun ω => fun i : Fin 3 => (sampleMeasure ω).real (annulus i))).real
        {fun _ : Fin 3 => (0 : ℝ)} = 1 := by
  rw [bounded_count_family_law 0 annulus (fun i => (annulus_open i).measurableSet)
    annulus_bounded annuli_disjoint, measureReal_def, Measure.pi_singleton,
    ENNReal.toReal_prod]
  apply Finset.prod_eq_one
  intro i _
  rw [Measure.map_apply (measurable_of_countable _) (measurableSet_singleton (0 : ℝ))]
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' {0} = {0} := by ext n; simp
  rw [he, zero_mul]
  exact (poissonMeasure_real_singleton 0 0).trans (by norm_num)

/-- The nonempty null window consisting of the origin has zero count almost surely. -/
theorem origin_zero_count (ρ : ℝ≥0) :
    ((samplingLaw ρ).map (fun ω => (sampleMeasure ω).real {0})).real {0} = 1 := by
  rw [bounded_count_law ρ {0} (measurableSet_singleton _) (Bornology.isBounded_singleton),
    measureReal_def, Measure.map_apply (measurable_of_countable _)
      (measurableSet_singleton (0 : ℝ))]
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' {0} = {0} := by ext n; simp
  rw [he]
  simp only [measure_singleton, ENNReal.toNNReal_zero, mul_zero]
  exact (poissonMeasure_real_singleton 0 0).trans (by norm_num)

assert_pure_kernel bounded_count_integrable
assert_pure_kernel bounded_volume_partition
assert_pure_kernel shell_regional_rate
assert_pure_kernel bounded_family_charFun
assert_pure_kernel bounded_count_family_law
assert_pure_kernel bounded_counts_iIndepFun
assert_pure_kernel countingMeasureLaw_bounded_family
assert_pure_kernel expected_bounded_count
assert_pure_kernel countingMeasureLaw_bounded_integrable
assert_pure_kernel annulus_lower_shell_pos
assert_pure_kernel annulus_upper_shell_pos
assert_pure_kernel three_annuli_one_pos
assert_pure_kernel zero_density_three_annuli
assert_pure_kernel origin_zero_count

#print axioms bounded_count_family_law
#print axioms bounded_counts_iIndepFun
#print axioms countingMeasureLaw_bounded_family
#print axioms three_annuli_one_pos
#print axioms origin_zero_count

end PhysProof.PoissonMinkowskiBoundedLaw
