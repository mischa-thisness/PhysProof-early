import PhysProof.Analysis.Distribution.SchwartzCutoffApproximation
import PhysProof.Physics.QFT.FreeField.SegalSmearingStrongContinuity
import PhysProof.Physics.QFT.FreeField.FreeScalarCompactLocalMode

/-!
# Compact-smearing approximation inside actual free-scalar algebras

The original region may be unbounded. Compact cutoffs converge in Schwartz topology,
then in the actual mass-shell Hilbert space, and finally strongly for the actual
Stone groups. No operator-norm convergence or density of all local operators is assumed.
-/

noncomputable section
open Set Filter MeasureTheory
open scoped Topology

namespace PhysProof.FreeScalarCompactSmearingApproximation
open BoseFockSpace SchwartzCutoffApproximation

/-- The existing real-to-complex embedding is the continuous postcomposition map. -/
theorem toComplexSchwartz_eq (f : SchwartzSpace4) :
    toComplexSchwartz f = SchwartzMap.postcompCLM Complex.ofRealCLM f := by
  ext x
  rfl

/-- The actual Fourier restriction, before passing to its L² class, is continuous. -/
theorem continuous_shellSchwartz (m : ℝ) (hm : 0 < m) :
    Continuous (massShellRestrictionSchwartz m hm) := by
  have hc : Continuous toComplexSchwartz := by
    simpa only [toComplexSchwartz_eq] using
      (SchwartzMap.postcompCLM (E := PauliJordan.Position) Complex.ofRealCLM).continuous
  exact (SchwartzMap.compCLM ℂ (massShellEmbed_hasTemperateGrowth m hm)
    (massShellEmbed_polynomialBound m hm)).continuous.comp
      (FourierTransform.continuous_fourierInv.comp hc)

/-- Equality is with the public L² restriction, including its actual measure. -/
theorem massShellRestriction_eq_toLp (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    massShellRestriction m hm f =
      (massShellRestrictionSchwartz m hm f).toLp 2 (massShellMeasure m hm) := by
  apply MemLp.toLp_congr
  exact EventuallyEq.of_eq (funext (massShellRestrictionSchwartz_eq m hm f)).symm

/-- The public mass-shell restriction is continuous in the Schwartz topology. -/
theorem continuous_massShellRestriction (m : ℝ) (hm : 0 < m) :
    Continuous (massShellRestriction m hm) := by
  simpa only [massShellRestriction_eq_toLp] using
    SchwartzMap.continuous_toLp.comp (continuous_shellSchwartz m hm)

/-- Compact cutoffs converge in the actual one-particle Hilbert norm. -/
theorem massShellRestriction_tendsto_cutoff (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    Tendsto (fun n => massShellRestriction m hm (cutoff n f)) atTop
      (𝓝 (massShellRestriction m hm f)) :=
  (continuous_massShellRestriction m hm).continuousAt.tendsto.comp (tendsto_cutoff f)

/-- The operator is exactly the existing Segal generator of the actual local algebra. -/
def generator (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ) :
    ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm :=
  ((segalUnitaryGroup (massShellRestriction m hm f)).U t).toClm

/-- The region bound is fixed by the cutoff index, independently of the operator. -/
def boundedRegion (O : Set PauliJordan.Position) (n : ℕ) : Set PauliJordan.Position :=
  O ∩ Metric.closedBall 0 (2 * radius n)

theorem boundedRegion_bounded (O : Set PauliJordan.Position) (n : ℕ) :
    Bornology.IsBounded (boundedRegion O n) :=
  Metric.isBounded_closedBall.subset inter_subset_right

theorem boundedRegion_subset (O : Set PauliJordan.Position) (n : ℕ) :
    boundedRegion O n ⊆ O := inter_subset_left

theorem generator_cutoff_mem (m : ℝ) (hm : 0 < m) {O : Set PauliJordan.Position}
    (f : SchwartzSpace4) (hf : Function.support f ⊆ O) (t : ℝ) (n : ℕ) :
    generator m hm (cutoff n f) t ∈ FreeScalarLocalAlgebras.algebra m hm (boundedRegion O n) :=
  FreeScalarLocalAlgebras.generator_mem m hm _ _ (cutoff_support_region n f hf) t

theorem generator_norm_apply (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ)
    (Ψ : ScalarFockSpace m hm) : ‖generator m hm f t Ψ‖ = ‖Ψ‖ :=
  segalUnitaryGroup_norm _ _ _

theorem generator_norm (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ) :
    ‖generator m hm f t‖ = 1 := by
  apply le_antisymm
  · apply (generator m hm f t).opNorm_le_bound (by norm_num)
    intro Ψ
    simp only [generator_norm_apply, one_mul, le_refl]
  · have hv : ‖(vacuum (OneParticleSpace m hm) : ScalarFockSpace m hm)‖ = 1 :=
      vacuum_norm _
    have he := (generator m hm f t).le_opNorm (vacuum (OneParticleSpace m hm))
    simpa only [generator_norm_apply, hv, mul_one] using he

/-- Strong continuity is earned for all real times and all completed Fock vectors. -/
theorem continuous_generator (m : ℝ) (hm : 0 < m) (t : ℝ)
    (Ψ : ScalarFockSpace m hm) : Continuous (fun f => generator m hm f t Ψ) :=
  (SegalSmearingStrongContinuity.continuous_smearing t Ψ).comp
    (continuous_massShellRestriction m hm)

theorem generator_tendsto_cutoff (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ)
    (Ψ : ScalarFockSpace m hm) :
    Tendsto (fun n => generator m hm (cutoff n f) t Ψ) atTop (𝓝 (generator m hm f t Ψ)) :=
  (continuous_generator m hm t Ψ).continuousAt.tendsto.comp (tendsto_cutoff f)

theorem generator_star (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ) :
    star (generator m hm f t) = generator m hm f (-t) := segalUnitaryGroup_star _ _

theorem generator_star_tendsto_cutoff (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ)
    (Ψ : ScalarFockSpace m hm) :
    Tendsto (fun n => star (generator m hm (cutoff n f) t) Ψ) atTop
      (𝓝 (star (generator m hm f t) Ψ)) := by
  simpa only [generator_star] using generator_tendsto_cutoff m hm f (-t) Ψ

/-- A finite ordered product of the public generators. The empty word is the identity. -/
def word (m : ℝ) (hm : 0 < m) : List (SchwartzSpace4 × ℝ) →
    (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
  | [] => 1
  | (f, t) :: fs => generator m hm f t * word m hm fs

/-- All letters use the same cutoff index, hence the same bounded subregion. -/
def cutoffLetters (n : ℕ) (fs : List (SchwartzSpace4 × ℝ)) : List (SchwartzSpace4 × ℝ) :=
  fs.map (fun p => (cutoff n p.1, p.2))

theorem word_norm_apply (m : ℝ) (hm : 0 < m) (fs : List (SchwartzSpace4 × ℝ))
    (Ψ : ScalarFockSpace m hm) : ‖word m hm fs Ψ‖ = ‖Ψ‖ := by
  induction fs with
  | nil => rfl
  | cons p fs ih =>
    change ‖generator m hm p.1 p.2 (word m hm fs Ψ)‖ = _
    rw [generator_norm_apply, ih]

theorem word_star_norm_apply (m : ℝ) (hm : 0 < m) (fs : List (SchwartzSpace4 × ℝ))
    (Ψ : ScalarFockSpace m hm) : ‖star (word m hm fs) Ψ‖ = ‖Ψ‖ := by
  induction fs generalizing Ψ with
  | nil => simp only [word, star_one, ContinuousLinearMap.one_apply]
  | cons p fs ih =>
    rw [word, star_mul, generator_star]
    change ‖star (word m hm fs) (generator m hm p.1 (-p.2) Ψ)‖ = _
    rw [ih, generator_norm_apply]

theorem word_norm (m : ℝ) (hm : 0 < m) (fs : List (SchwartzSpace4 × ℝ)) :
    ‖word m hm fs‖ = 1 := by
  apply le_antisymm
  · apply (word m hm fs).opNorm_le_bound (by norm_num)
    intro Ψ
    simp only [word_norm_apply, one_mul, le_refl]
  · have hv : ‖(vacuum (OneParticleSpace m hm) : ScalarFockSpace m hm)‖ = 1 :=
      vacuum_norm _
    have he := (word m hm fs).le_opNorm (vacuum (OneParticleSpace m hm))
    simpa only [word_norm_apply, hv, mul_one] using he

theorem word_cutoff_mem (m : ℝ) (hm : 0 < m) {O : Set PauliJordan.Position}
    (fs : List (SchwartzSpace4 × ℝ))
    (hf : ∀ p ∈ fs, Function.support p.1 ⊆ O) (n : ℕ) :
    word m hm (cutoffLetters n fs) ∈ FreeScalarLocalAlgebras.algebra m hm (boundedRegion O n) := by
  induction fs with
  | nil => exact (FreeScalarLocalAlgebras.algebra m hm _).one_mem
  | cons p fs ih =>
    apply (FreeScalarLocalAlgebras.algebra m hm _).mul_mem
    · exact generator_cutoff_mem m hm p.1 (hf p (by simp)) p.2 n
    · exact ih (fun q hq => hf q (by simp [hq]))

/-- Strong limits of isometries can be applied to a convergent sequence of vectors. -/
theorem tendsto_apply_isometries {H : Type*} [NormedAddCommGroup H] [NormedSpace ℂ H]
    {α : Type*} {l : Filter α} (U : α → H →L[ℂ] H) (U₀ : H →L[ℂ] H)
    (hU : ∀ Ψ, Tendsto (fun a => U a Ψ) l (𝓝 (U₀ Ψ)))
    (hN : ∀ a Ψ, ‖U a Ψ‖ = ‖Ψ‖) {v : α → H} {v₀ : H}
    (hv : Tendsto v l (𝓝 v₀)) : Tendsto (fun a => U a (v a)) l (𝓝 (U₀ v₀)) := by
  apply Metric.tendsto_nhds.mpr
  intro ε hε
  filter_upwards [Metric.tendsto_nhds.mp hv (ε / 2) (by positivity),
    Metric.tendsto_nhds.mp (hU v₀) (ε / 2) (by positivity)] with a ha hb
  have ht := dist_triangle (U a (v a)) (U a v₀) (U₀ v₀)
  have he : dist (U a (v a)) (U a v₀) = dist (v a) v₀ := by
    rw [dist_eq_norm, ← map_sub, hN, dist_eq_norm]
  rw [he] at ht
  linarith

/-- Both strong limits are proved together; taking adjoints reverses every product. -/
theorem word_tendsto_cutoff_pair (m : ℝ) (hm : 0 < m) (fs : List (SchwartzSpace4 × ℝ)) :
    (∀ Ψ, Tendsto (fun n => word m hm (cutoffLetters n fs) Ψ) atTop (𝓝 (word m hm fs Ψ))) ∧
    (∀ Ψ, Tendsto (fun n => star (word m hm (cutoffLetters n fs)) Ψ) atTop
      (𝓝 (star (word m hm fs) Ψ))) := by
  induction fs with
  | nil => exact ⟨fun _ => tendsto_const_nhds, fun _ => tendsto_const_nhds⟩
  | cons p fs ih =>
    constructor
    · intro Ψ
      exact tendsto_apply_isometries
        (fun n => generator m hm (cutoff n p.1) p.2) (generator m hm p.1 p.2)
        (generator_tendsto_cutoff m hm p.1 p.2)
        (fun n v => generator_norm_apply m hm _ _ v) (ih.1 Ψ)
    · intro Ψ
      simp only [cutoffLetters, List.map_cons, word, star_mul,
        ContinuousLinearMap.mul_apply, generator_star]
      exact tendsto_apply_isometries
        (fun n => star (word m hm (cutoffLetters n fs))) (star (word m hm fs))
        ih.2 (fun n v => word_star_norm_apply m hm _ v)
        (generator_tendsto_cutoff m hm p.1 (-p.2) Ψ)

theorem word_tendsto_cutoff (m : ℝ) (hm : 0 < m) (fs : List (SchwartzSpace4 × ℝ))
    (Ψ : ScalarFockSpace m hm) :
    Tendsto (fun n => word m hm (cutoffLetters n fs) Ψ) atTop (𝓝 (word m hm fs Ψ)) :=
  (word_tendsto_cutoff_pair m hm fs).1 Ψ

theorem word_star_tendsto_cutoff (m : ℝ) (hm : 0 < m) (fs : List (SchwartzSpace4 × ℝ))
    (Ψ : ScalarFockSpace m hm) :
    Tendsto (fun n => star (word m hm (cutoffLetters n fs)) Ψ) atTop
      (𝓝 (star (word m hm fs) Ψ)) := (word_tendsto_cutoff_pair m hm fs).2 Ψ

/-- Actual vacuum and arbitrary vector coefficients converge, without norm convergence. -/
theorem word_coefficient_tendsto (m : ℝ) (hm : 0 < m) (fs : List (SchwartzSpace4 × ℝ))
    (Φ Ψ : ScalarFockSpace m hm) :
    Tendsto (fun n => inner ℂ Φ (word m hm (cutoffLetters n fs) Ψ)) atTop
      (𝓝 (inner ℂ Φ (word m hm fs Ψ))) :=
  tendsto_const_nhds.inner (word_tendsto_cutoff m hm fs Ψ)

/-- The bounded-region, norm-one approximation statement for every finite actual word. -/
theorem bounded_word_approximation (m : ℝ) (hm : 0 < m) {O : Set PauliJordan.Position}
    (fs : List (SchwartzSpace4 × ℝ)) (hf : ∀ p ∈ fs, Function.support p.1 ⊆ O) :
    ∃ V : ℕ → Set PauliJordan.Position,
      ∃ A : ℕ → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm),
        (∀ n, Bornology.IsBounded (V n) ∧ V n ⊆ O ∧
          A n ∈ FreeScalarLocalAlgebras.algebra m hm (V n) ∧ ‖A n‖ = 1) ∧
        (∀ Ψ, Tendsto (fun n => A n Ψ) atTop (𝓝 (word m hm fs Ψ))) ∧
        (∀ Ψ, Tendsto (fun n => star (A n) Ψ) atTop (𝓝 (star (word m hm fs) Ψ))) := by
  refine ⟨boundedRegion O, fun n => word m hm (cutoffLetters n fs), ?_,
    word_tendsto_cutoff m hm fs, word_star_tendsto_cutoff m hm fs⟩
  intro n
  exact ⟨boundedRegion_bounded O n, boundedRegion_subset O n,
    word_cutoff_mem m hm fs hf n, word_norm m hm _⟩

assert_pure_kernel toComplexSchwartz_eq
assert_pure_kernel continuous_shellSchwartz
assert_pure_kernel massShellRestriction_eq_toLp
assert_pure_kernel continuous_massShellRestriction
assert_pure_kernel massShellRestriction_tendsto_cutoff
assert_pure_kernel generator
assert_pure_kernel boundedRegion
assert_pure_kernel boundedRegion_bounded
assert_pure_kernel boundedRegion_subset
assert_pure_kernel generator_cutoff_mem
assert_pure_kernel generator_norm_apply
assert_pure_kernel generator_norm
assert_pure_kernel continuous_generator
assert_pure_kernel generator_tendsto_cutoff
assert_pure_kernel generator_star
assert_pure_kernel generator_star_tendsto_cutoff
assert_pure_kernel word
assert_pure_kernel cutoffLetters
assert_pure_kernel word_norm_apply
assert_pure_kernel word_star_norm_apply
assert_pure_kernel word_norm
assert_pure_kernel word_cutoff_mem
assert_pure_kernel tendsto_apply_isometries
assert_pure_kernel word_tendsto_cutoff_pair
assert_pure_kernel word_tendsto_cutoff
assert_pure_kernel word_star_tendsto_cutoff
assert_pure_kernel word_coefficient_tendsto
assert_pure_kernel bounded_word_approximation
#print axioms bounded_word_approximation
#print axioms word_coefficient_tendsto
#print axioms continuous_massShellRestriction
#print axioms generator_tendsto_cutoff
#print axioms generator_star_tendsto_cutoff

end PhysProof.FreeScalarCompactSmearingApproximation
