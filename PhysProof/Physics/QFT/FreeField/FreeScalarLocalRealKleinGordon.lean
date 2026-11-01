import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeGeometry
import PhysProof.Physics.QFT.FreeField.PauliJordanWaveEquation
import Mathlib.Analysis.InnerProductSpace.Projection.Submodule

/-!
# Actual real local one-particle annihilators

The public mass-shell restriction defines continuous real Schwartz functionals
which solve the existing Klein–Gordon equation. Real Hilbert orthogonality gives
an exact local closure criterion, and actual compact cutoffs identify its test
class. This does not prove unique continuation between the finite tubes and the
remote box, or a uniform operator approximation. These real functionals are not
identified with Mathlib's complex-test `TemperedDistribution` alias.
-/

noncomputable section
open Set Filter MeasureTheory
open scoped Topology

namespace PhysProof.FreeScalarLocalRealKleinGordon
open FreeScalarCompactSmearingApproximation SchwartzCutoffApproximation

/-- The existing complex Hilbert space is realified without changing its norm. -/
abbrev realInner (m : ℝ) (hm : 0 < m) : InnerProductSpace ℝ (OneParticleSpace m hm) :=
  InnerProductSpace.rclikeToReal ℂ (OneParticleSpace m hm)

attribute [local instance] realInner

/-- This explicitly fixes the real inner product used by every orthogonal below. -/
theorem real_inner_eq (m : ℝ) (hm : 0 < m) (v w : OneParticleSpace m hm) :
    inner ℝ v w = (inner ℂ v w).re := rfl

/-- Bundle the actual Fourier restriction, with its already proved continuity. -/
def restrictionRealCLM (m : ℝ) (hm : 0 < m) :
    SchwartzSpace4 →L[ℝ] OneParticleSpace m hm where
  toFun := massShellRestriction m hm
  map_add' := massShellRestriction_add m hm
  map_smul' r f := by
    exact massShellRestriction_smul m hm r f
  cont := continuous_massShellRestriction m hm

@[simp] theorem restrictionRealCLM_apply (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    restrictionRealCLM m hm f = massShellRestriction m hm f := rfl

/-- A continuous real Schwartz functional of the actual mass-shell Hilbert vector. -/
def realFunctional (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm) :
    SchwartzSpace4 →L[ℝ] ℝ :=
  (innerSL ℝ v).comp (restrictionRealCLM m hm)

@[simp] theorem realFunctional_apply (m : ℝ) (hm : 0 < m)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) :
    realFunctional m hm v f = (inner ℂ v (massShellRestriction m hm f)).re := rfl

/-- Upgrade the existing pointwise shell equation to the actual L² class. -/
theorem restriction_kleinGordon (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    massShellRestriction m hm (PauliJordan.kleinGordon m f) = 0 := by
  rw [← massShellRestriction_zero m hm]
  apply MemLp.toLp_congr
  exact EventuallyEq.of_eq ((PauliJordan.restriction_kleinGordon m hm f).trans
    (massShellRestrictionFn_zero m hm).symm)

/-- The real functional solves the earned equation with the original 2π normalization. -/
theorem realFunctional_kleinGordon (m : ℝ) (hm : 0 < m)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) :
    realFunctional m hm v (PauliJordan.kleinGordon m f) = 0 := by
  have h0 : inner ℂ v (0 : OneParticleSpace m hm) = 0 := inner_zero_right v
  simp only [realFunctional_apply, restriction_kleinGordon, h0, Complex.zero_re]

/-- Actual real tests supported in the original Minkowski region. -/
def testsIn (O : Set MinkowskiSpace) : Submodule ℝ SchwartzSpace4 where
  carrier := {f | Function.support f ⊆ WithLp.ofLp ⁻¹' O}
  zero_mem' := by simp
  add_mem' := by
    intro f g hf hg x hx
    by_contra hn
    have hf0 : f x = 0 := by
      by_contra h; exact hn (hf h)
    have hg0 : g x = 0 := by
      by_contra h; exact hn (hg h)
    exact hx (by simp [hf0, hg0])
  smul_mem' := by
    intro r f hf x hx
    apply hf
    intro h
    exact hx (by simp [h])

@[simp] theorem mem_testsIn (O : Set MinkowskiSpace) (f : SchwartzSpace4) :
    f ∈ testsIn O ↔ Function.support f ⊆ WithLp.ofLp ⁻¹' O := Iff.rfl

/-- The real image, with actual single-test witnesses; no complex span is taken. -/
def localReal (m : ℝ) (hm : 0 < m) (O : Set MinkowskiSpace) :
    Submodule ℝ (OneParticleSpace m hm) :=
  (testsIn O).map (restrictionRealCLM m hm).toLinearMap

@[simp] theorem mem_localReal (m : ℝ) (hm : 0 < m) (O : Set MinkowskiSpace)
    (v : OneParticleSpace m hm) :
    v ∈ localReal m hm O ↔ ∃ f : SchwartzSpace4,
      Function.support f ⊆ WithLp.ofLp ⁻¹' O ∧ massShellRestriction m hm f = v := Iff.rfl

/-- Real orthogonality is exactly vanishing of the actual real functional on local tests. -/
theorem mem_orthogonal_iff (m : ℝ) (hm : 0 < m) (O : Set MinkowskiSpace)
    (v : OneParticleSpace m hm) :
    v ∈ (localReal m hm O)ᗮ ↔ ∀ f : SchwartzSpace4,
      Function.support f ⊆ WithLp.ofLp ⁻¹' O → realFunctional m hm v f = 0 := by
  rw [Submodule.mem_orthogonal']
  constructor
  · intro h f hf
    exact h _ ((mem_localReal m hm O _).mpr ⟨f, hf, rfl⟩)
  · intro h w hw
    obtain ⟨f, hf, rfl⟩ := (mem_localReal m hm O w).mp hw
    exact h f hf

/-- Compact cutoffs give the same annihilator, even for arbitrary unbounded regions. -/
theorem annihilates_iff_compact (m : ℝ) (hm : 0 < m) (O : Set MinkowskiSpace)
    (v : OneParticleSpace m hm) :
    (∀ f : SchwartzSpace4, Function.support f ⊆ WithLp.ofLp ⁻¹' O →
      realFunctional m hm v f = 0) ↔
    (∀ f : SchwartzSpace4, HasCompactSupport (f : PauliJordan.Position → ℝ) →
      Function.support f ⊆ WithLp.ofLp ⁻¹' O → realFunctional m hm v f = 0) := by
  constructor
  · intro h f _ hf; exact h f hf
  · intro h f hf
    have hz (n : ℕ) : realFunctional m hm v (cutoff n f) = 0 :=
      h _ (cutoff_compact n f) (fun x hx => hf (cutoff_support n f hx).1)
    have ht := (realFunctional m hm v).continuous.continuousAt.tendsto.comp (tendsto_cutoff f)
    exact tendsto_nhds_unique ht (by simpa only [Function.comp_def, hz] using
      (tendsto_const_nhds : Tendsto (fun _ : ℕ => (0 : ℝ)) atTop (𝓝 0)))

/-- The exact real duality criterion, without assuming any region-to-region density. -/
theorem closure_le_iff_annihilators (m : ℝ) (hm : 0 < m) (U V : Set MinkowskiSpace) :
    (localReal m hm V).topologicalClosure ≤ (localReal m hm U).topologicalClosure ↔
    ∀ v : OneParticleSpace m hm,
      (∀ f : SchwartzSpace4, Function.support f ⊆ WithLp.ofLp ⁻¹' U →
        realFunctional m hm v f = 0) →
      (∀ f : SchwartzSpace4, Function.support f ⊆ WithLp.ofLp ⁻¹' V →
        realFunctional m hm v f = 0) := by
  have he : (localReal m hm V).topologicalClosure ≤
      (localReal m hm U).topologicalClosure ↔
      (localReal m hm U)ᗮ ≤ (localReal m hm V)ᗮ := by
    constructor
    · intro h
      simpa only [Submodule.orthogonal_closure] using Submodule.orthogonal_le h
    · intro h
      simpa only [Submodule.orthogonal_orthogonal_eq_closure] using Submodule.orthogonal_le h
  rw [he]
  simp only [SetLike.le_def, mem_orthogonal_iff]

/-- A compact-test formulation suited to an eventual distributional uniqueness proof. -/
theorem closure_le_iff_compact_annihilators (m : ℝ) (hm : 0 < m)
    (U V : Set MinkowskiSpace) :
    (localReal m hm V).topologicalClosure ≤ (localReal m hm U).topologicalClosure ↔
    ∀ v : OneParticleSpace m hm,
      (∀ f : SchwartzSpace4, HasCompactSupport (f : PauliJordan.Position → ℝ) →
        Function.support f ⊆ WithLp.ofLp ⁻¹' U → realFunctional m hm v f = 0) →
      (∀ f : SchwartzSpace4, HasCompactSupport (f : PauliJordan.Position → ℝ) →
        Function.support f ⊆ WithLp.ofLp ⁻¹' V → realFunctional m hm v f = 0) := by
  simp only [closure_le_iff_annihilators, ← annihilates_iff_compact]

/-- This equivalence identifies the remaining tube unique-continuation obligation.
Neither side of the equivalence is asserted here. -/
theorem finite_tube_closure_criterion (m : ℝ) (hm : 0 < m) (n : ℕ) :
    (localReal m hm FreeScalarSeparatedCovarianceNonzero.separatedBox).topologicalClosure ≤
      (localReal m hm (FreeScalarFiniteTubeGeometry.tubeSequence n)).topologicalClosure ↔
    ∀ v : OneParticleSpace m hm,
      (∀ f : SchwartzSpace4, HasCompactSupport (f : PauliJordan.Position → ℝ) →
        Function.support f ⊆ WithLp.ofLp ⁻¹' FreeScalarFiniteTubeGeometry.tubeSequence n →
        realFunctional m hm v f = 0) →
      (∀ f : SchwartzSpace4, HasCompactSupport (f : PauliJordan.Position → ℝ) →
        Function.support f ⊆ WithLp.ofLp ⁻¹'
          FreeScalarSeparatedCovarianceNonzero.separatedBox → realFunctional m hm v f = 0) :=
  closure_le_iff_compact_annihilators m hm _ _

/-- A fixed actual compact test with nonzero restriction. -/
def modeTest (m : ℝ) (hm : 0 < m) : SchwartzSpace4 :=
  FreeScalarCompactLocalMode.test (massShellEmbed m hm 0)

def modeVector (m : ℝ) (hm : 0 < m) : OneParticleSpace m hm :=
  massShellRestriction m hm (modeTest m hm)

theorem modeVector_ne_zero (m : ℝ) (hm : 0 < m) : modeVector m hm ≠ 0 :=
  FreeScalarCompactLocalMode.massShell_test_ne_zero m hm

/-- This local KG-annihilating functional is genuinely nonzero. -/
theorem mode_positive_control (m : ℝ) (hm : 0 < m) :
    HasCompactSupport (modeTest m hm : PauliJordan.Position → ℝ) ∧
    modeTest m hm ∈ testsIn FreeScalarCompactLocalMode.box ∧
    modeVector m hm ∈ localReal m hm FreeScalarCompactLocalMode.box ∧
    realFunctional m hm (modeVector m hm) (modeTest m hm) = ‖modeVector m hm‖ ^ 2 ∧
    0 < realFunctional m hm (modeVector m hm) (modeTest m hm) := by
  have hs := FreeScalarCompactLocalMode.test_support (massShellEmbed m hm 0)
  have he : realFunctional m hm (modeVector m hm) (modeTest m hm) =
      ‖modeVector m hm‖ ^ 2 := by
    change (inner ℂ (modeVector m hm) (modeVector m hm)).re = _
    exact inner_self_eq_norm_sq (𝕜 := ℂ) _
  exact ⟨FreeScalarCompactLocalMode.test_compact _, hs,
    (mem_localReal m hm _ _).mpr ⟨modeTest m hm, hs, rfl⟩, he,
    he.symm ▸ sq_pos_of_pos (norm_pos_iff.mpr (modeVector_ne_zero m hm))⟩

/-- Real orthogonality does not imply complex orthogonality, on an actual nonzero mode. -/
theorem real_complex_control (m : ℝ) (hm : 0 < m) :
    inner ℝ (modeVector m hm) (Complex.I • modeVector m hm) = 0 ∧
    inner ℂ (modeVector m hm) (Complex.I • modeVector m hm) ≠ 0 := by
  constructor
  · exact real_inner_I_smul_self ℂ _
  · rw [show inner ℂ (modeVector m hm) (Complex.I • modeVector m hm) =
        Complex.I * inner ℂ (modeVector m hm) (modeVector m hm) from inner_smul_right _ _ _]
    exact mul_ne_zero Complex.I_ne_zero (inner_self_ne_zero.mpr (modeVector_ne_zero m hm))

/-- Empty-region tests and their actual real image are zero. -/
theorem empty_control (m : ℝ) (hm : 0 < m) :
    testsIn ∅ = ⊥ ∧ localReal m hm ∅ = ⊥ := by
  have he : testsIn ∅ = ⊥ := by
    ext f
    simp only [mem_testsIn, preimage_empty, subset_empty_iff, Submodule.mem_bot]
    constructor
    · intro h
      ext x
      exact congrFun (Function.support_eq_empty_iff.mp h) x
    · rintro rfl; simp
  exact ⟨he, by simp only [localReal, he, Submodule.map_bot]⟩

theorem zero_functional_control (m : ℝ) (hm : 0 < m) : realFunctional m hm 0 = 0 := by
  ext f
  simp

#check restrictionRealCLM
#check realFunctional
#check localReal
example (m : ℝ) (hm : 0 < m) : modeVector m hm ≠ 0 := modeVector_ne_zero m hm

assert_pure_kernel realInner
assert_pure_kernel real_inner_eq
assert_pure_kernel restrictionRealCLM
assert_pure_kernel restrictionRealCLM_apply
assert_pure_kernel realFunctional
assert_pure_kernel realFunctional_apply
assert_pure_kernel restriction_kleinGordon
assert_pure_kernel realFunctional_kleinGordon
assert_pure_kernel testsIn
assert_pure_kernel mem_testsIn
assert_pure_kernel localReal
assert_pure_kernel mem_localReal
assert_pure_kernel mem_orthogonal_iff
assert_pure_kernel annihilates_iff_compact
assert_pure_kernel closure_le_iff_annihilators
assert_pure_kernel closure_le_iff_compact_annihilators
assert_pure_kernel finite_tube_closure_criterion
assert_pure_kernel modeTest
assert_pure_kernel modeVector
assert_pure_kernel modeVector_ne_zero
assert_pure_kernel mode_positive_control
assert_pure_kernel real_complex_control
assert_pure_kernel empty_control
assert_pure_kernel zero_functional_control
#print axioms restrictionRealCLM
#print axioms realFunctional_kleinGordon
#print axioms mem_orthogonal_iff
#print axioms annihilates_iff_compact
#print axioms finite_tube_closure_criterion
#print axioms mode_positive_control
#print axioms real_complex_control
#print axioms empty_control
#print axioms zero_functional_control
end PhysProof.FreeScalarLocalRealKleinGordon
