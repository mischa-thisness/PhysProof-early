import Mathlib.MeasureTheory.Constructions.ProjectiveFamilyContent
import Mathlib.MeasureTheory.OuterMeasure.OfAddContent
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import Mathlib.MeasureTheory.Measure.Dirac
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Probability.Distributions.Gaussian.Multivariate
import Mathlib.Analysis.Normed.Lp.MeasurableSpace
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Topology.Algebra.Module.WeakDual
import Mathlib.Analysis.LocallyConvex.WithSeminorms
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
noncomputable section
namespace PhysProof.Cylindrical
open MeasureTheory Complex

/-! ## 1. Cylindrical families and cylindrical measures (Mathlib `IsProjectiveMeasureFamily` shape) -/
section Family
variable (E : Type*)

/-- A projective family of probability measures on the coordinate spaces `J → ℝ`, `J : Finset E`. -/
structure CylindricalFamily where
  family : ∀ J : Finset E, Measure (∀ _ : J, ℝ)
  isProjective : IsProjectiveMeasureFamily (α := fun _ : E => ℝ) family
  isProbability : ∀ J, IsProbabilityMeasure (family J)

variable {E}

/-- Characteristic functional of a raw coordinate family, read off the one-point marginal
(Mathlib `charFun` order `exp (x * I)`). -/
def cylCharFun (P : ∀ J : Finset E, Measure (∀ _ : J, ℝ)) (f : E) : ℂ :=
  ∫ x, exp ((x ⟨f, Finset.mem_singleton_self f⟩ : ℂ) * I) ∂(P {f})

abbrev CylindricalFamily.charFunctional (μ : CylindricalFamily E) : E → ℂ := cylCharFun μ.family

instance (μ : CylindricalFamily E) (J : Finset E) : IsProbabilityMeasure (μ.family J) :=
  μ.isProbability J

theorem CylindricalFamily.norm_charFunctional_le_one (μ : CylindricalFamily E) (f : E) :
    ‖μ.charFunctional f‖ ≤ 1 := by
  unfold CylindricalFamily.charFunctional cylCharFun
  calc ‖∫ x, exp ((x ⟨f, Finset.mem_singleton_self f⟩ : ℂ) * I) ∂(μ.family {f})‖
      ≤ ∫ x, ‖exp ((x ⟨f, Finset.mem_singleton_self f⟩ : ℂ) * I)‖ ∂(μ.family {f}) :=
        norm_integral_le_integral_norm _
    _ ≤ ∫ _x, (1 : ℝ) ∂(μ.family {f}) := by
        apply integral_mono_of_nonneg
        · exact Filter.Eventually.of_forall (fun _ => norm_nonneg _)
        · exact integrable_const _
        · refine Filter.Eventually.of_forall (fun x => ?_)
          dsimp only
          rw [Complex.norm_exp_ofReal_mul_I]
    _ = 1 := by simp

theorem CylindricalFamily.charFunctional_eq_charFun (μ : CylindricalFamily E) (f : E) :
    μ.charFunctional f =
      charFun ((μ.family {f}).map (fun x => x ⟨f, Finset.mem_singleton_self f⟩)) 1 := by
  unfold CylindricalFamily.charFunctional cylCharFun
  rw [charFun_apply_real, integral_map (measurable_pi_apply _).aemeasurable]
  · simp
  · exact (Measurable.stronglyMeasurable (by fun_prop)).aestronglyMeasurable

variable [AddCommGroup E] [Module ℝ E]

variable (E) in
/-- A cylindrical measure on the algebraic dual of `E`: a projective family whose joint laws respect
the linear structure of `E` (linear random process). Without `cf_linear` the Minlos statement below
is FALSE (the i.i.d. product family is projective but is the marginal family of no measure on `E'`). -/
structure CylindricalMeasure extends CylindricalFamily E where
  cf_linear : ∀ (J : Finset E) (c : J → ℝ),
    ∫ x, exp (((∑ j, c j * x j : ℝ) : ℂ) * I) ∂(family J) =
      cylCharFun family (∑ j, c j • (j : E))

theorem CylindricalMeasure.charFunctional_zero (μ : CylindricalMeasure E) :
    μ.charFunctional 0 = 1 := by
  have h := μ.cf_linear ∅ (fun _ => 0)
  haveI := μ.isProbability ∅
  simp only [Finset.univ_eq_empty, Finset.sum_empty] at h
  unfold CylindricalFamily.charFunctional
  rw [← h]
  simp

theorem CylindricalMeasure.charFunctional_neg (μ : CylindricalMeasure E) (f : E) :
    μ.charFunctional (-f) = (starRingEnd ℂ) (μ.charFunctional f) := by
  have h := μ.cf_linear {f} (fun _ => -1)
  simp only [Finset.univ_unique, Finset.sum_singleton, neg_one_mul, neg_one_smul] at h
  have hc := integral_conj (𝕜 := ℂ) (μ := μ.family {f})
    (f := fun x : ({f} : Finset E) → ℝ => exp ((x ⟨f, Finset.mem_singleton_self f⟩ : ℂ) * I))
  unfold CylindricalFamily.charFunctional cylCharFun
  refine Eq.trans ?_ hc
  refine Eq.trans h.symm ?_
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  show exp (((-x default : ℝ) : ℂ) * I) =
    (starRingEnd ℂ) (exp ((x ⟨f, Finset.mem_singleton_self f⟩ : ℂ) * I))
  rw [← Complex.exp_conj]
  congr 1
  simp only [map_mul, Complex.conj_ofReal, Complex.conj_I, Complex.ofReal_neg, neg_mul, mul_neg]
  rfl

/-- Bochner positive-definiteness, Finset-indexed (statement anchor; theorem for
`CylindricalMeasure.charFunctional` is a next-session ~60 LOC target, never a hypothesis). -/
def IsPositiveDefiniteOn (Φ : E → ℂ) : Prop :=
  (∀ f, Φ (-f) = (starRingEnd ℂ) (Φ f)) ∧
  ∀ (J : Finset E) (c : J → ℂ), 0 ≤ (∑ i, ∑ j, (starRingEnd ℂ) (c i) * c j * Φ ((i : E) - j)).re
end Family

/-! ## 2. Weak dual with the cylinder σ-algebra -/
section Dual
variable (E : Type*) [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]

/-- The evaluation embedding `E' ↪ ℝ^E`, `ω ↦ (f ↦ ω f)`. -/
def evalEmbedding : WeakDual ℝ E → (E → ℝ) := fun ω f => ω f

/-- Cylinder σ-algebra on the weak dual: the trace of the product σ-algebra of `ℝ^E`
(NOT the Borel σ-algebra of the weak-* topology; equal to it for separable nuclear `E`,
Bogachev 3.6.1). Mathlib has no measurable structure on `WeakDual`. -/
instance instMeasurableSpaceWeakDual : MeasurableSpace (WeakDual ℝ E) :=
  MeasurableSpace.comap (evalEmbedding E) MeasurableSpace.pi

theorem measurable_evalEmbedding : Measurable (evalEmbedding E) := comap_measurable _

theorem evalEmbedding_injective : Function.Injective (evalEmbedding E) := by
  intro ω₁ ω₂ h
  exact DFunLike.ext _ _ (fun f => congrFun h f)

variable {E}

theorem measurable_eval (f : E) : Measurable (fun ω : WeakDual ℝ E => ω f) :=
  (measurable_pi_apply f).comp (measurable_evalEmbedding E)

theorem measurable_evalFinset (J : Finset E) :
    Measurable (fun ω : WeakDual ℝ E => fun j : J => ω (j : E)) :=
  measurable_pi_lambda (fun ω : WeakDual ℝ E => fun j : J => ω (j : E))
    (fun j => measurable_eval (j : E))

variable (E)

/-- By construction: the cylinder σ-algebra is generated by all evaluations `ω ↦ ω f`
(bochner's `⨆ f, comap (eval f) borel` instance — the port bridge). -/
theorem measurableSpace_weakDual_eq_iSup :
    (instMeasurableSpaceWeakDual E : MeasurableSpace (WeakDual ℝ E)) =
      ⨆ f : E, MeasurableSpace.comap (fun ω : WeakDual ℝ E => ω f) inferInstance := by
  change MeasurableSpace.comap (evalEmbedding E)
    (⨆ f : E, MeasurableSpace.comap (fun x : E → ℝ => x f) inferInstance) = _
  rw [MeasurableSpace.comap_iSup]
  simp only [MeasurableSpace.comap_comp]
  rfl

/-- Cylinder sets of the dual: preimages under `evalEmbedding` of measurable cylinders of `ℝ^E`. -/
def dualCylinders : Set (Set (WeakDual ℝ E)) :=
  (fun s => evalEmbedding E ⁻¹' s) '' measurableCylinders (fun _ : E => ℝ)

/-- By construction: the cylinder σ-algebra is generated by the cylinder sets. -/
theorem generateFrom_dualCylinders :
    MeasurableSpace.generateFrom (dualCylinders E) =
      (instMeasurableSpaceWeakDual E : MeasurableSpace (WeakDual ℝ E)) := by
  change _ = MeasurableSpace.comap (evalEmbedding E) MeasurableSpace.pi
  rw [← generateFrom_measurableCylinders, MeasurableSpace.comap_generateFrom]
  rfl

variable {E}

theorem isProbabilityMeasure_of_map_isProjectiveLimit (μ : CylindricalFamily E)
    (ν : Measure (WeakDual ℝ E))
    (h : IsProjectiveLimit (α := fun _ : E => ℝ) (ν.map (evalEmbedding E)) μ.family) :
    IsProbabilityMeasure ν := by
  haveI := μ.isProbability
  haveI : IsProbabilityMeasure (ν.map (evalEmbedding E)) := h.isProbabilityMeasure
  constructor
  rw [← Set.preimage_univ (f := evalEmbedding E),
    ← Measure.map_apply (measurable_evalEmbedding E) MeasurableSet.univ]
  exact measure_univ

/-- Uniqueness half of Minlos on the cylinder σ-algebra — axiom-free. -/
theorem unique_of_map_isProjectiveLimit (μ : CylindricalFamily E) (ν ν' : Measure (WeakDual ℝ E))
    (h : IsProjectiveLimit (α := fun _ : E => ℝ) (ν.map (evalEmbedding E)) μ.family)
    (h' : IsProjectiveLimit (α := fun _ : E => ℝ) (ν'.map (evalEmbedding E)) μ.family) :
    ν = ν' := by
  haveI := μ.isProbability
  have hmap : ν.map (evalEmbedding E) = ν'.map (evalEmbedding E) := h.unique h'
  apply Measure.ext
  intro s hs
  have hs' : MeasurableSet[MeasurableSpace.comap (evalEmbedding E) MeasurableSpace.pi] s := hs
  obtain ⟨t, ht, rfl⟩ := hs'
  rw [← Measure.map_apply (measurable_evalEmbedding E) ht,
    ← Measure.map_apply (measurable_evalEmbedding E) ht, hmap]

/-- Minlos payoff: an extension of `μ` has characteristic functional `μ.charFunctional`. -/
theorem charFunctional_of_map_isProjectiveLimit (μ : CylindricalFamily E)
    (ν : Measure (WeakDual ℝ E))
    (h : IsProjectiveLimit (α := fun _ : E => ℝ) (ν.map (evalEmbedding E)) μ.family) (f : E) :
    ∫ ω, exp ((ω f : ℂ) * I) ∂ν = μ.charFunctional f := by
  have h1 := h {f}
  unfold CylindricalFamily.charFunctional cylCharFun
  rw [← h1, integral_map (Finset.measurable_restrict (X := fun _ : E => ℝ) {f}).aemeasurable,
    integral_map (measurable_evalEmbedding E).aemeasurable]
  · rfl
  · exact (Measurable.stronglyMeasurable (by fun_prop)).aestronglyMeasurable
  · exact (Measurable.stronglyMeasurable (by fun_prop)).aestronglyMeasurable

/-- The cylindrical measure of a probability measure on the weak dual (its marginals). -/
def CylindricalMeasure.ofMeasure (μ : Measure (WeakDual ℝ E)) [IsProbabilityMeasure μ] :
    CylindricalMeasure E where
  family J := μ.map (fun ω (j : J) => ω (j : E))
  isProjective := by
    intro I J hJI
    show μ.map (fun ω (j : J) => ω (j : E)) =
      (μ.map (fun ω (i : I) => ω (i : E))).map (Finset.restrict₂ (π := fun _ : E => ℝ) hJI)
    rw [Measure.map_map (Finset.measurable_restrict₂ (X := fun _ : E => ℝ) hJI)
      (measurable_evalFinset I)]
    rfl
  isProbability J := Measure.isProbabilityMeasure_map (measurable_evalFinset J).aemeasurable
  cf_linear := by
    intro J c
    show ∫ x, exp (((∑ j, c j * x j : ℝ) : ℂ) * I) ∂(μ.map (fun ω (j : J) => ω (j : E))) =
      cylCharFun (fun J : Finset E => μ.map (fun ω (j : J) => ω (j : E))) (∑ j, c j • (j : E))
    unfold cylCharFun
    rw [integral_map (measurable_evalFinset J).aemeasurable
        ((Measurable.stronglyMeasurable (by fun_prop)).aestronglyMeasurable),
      integral_map (measurable_evalFinset _).aemeasurable
        ((Measurable.stronglyMeasurable (by fun_prop)).aestronglyMeasurable)]
    congr 1
    funext ω
    simp only [map_sum, map_smul, smul_eq_mul]

/-- Named witness: the Dirac cylindrical measure at `0 ∈ E'`. -/
def CylindricalMeasure.dirac : CylindricalMeasure E := CylindricalMeasure.ofMeasure (Measure.dirac 0)

/-- Holds by definition (tautology-of-construction disclosure). -/
theorem CylindricalMeasure.ofMeasure_family (μ : Measure (WeakDual ℝ E)) [IsProbabilityMeasure μ]
    (J : Finset E) : (CylindricalMeasure.ofMeasure μ).family J = μ.map (fun ω (j : J) => ω j) := rfl

theorem isProjectiveLimit_map_evalEmbedding_iff (μ : Measure (WeakDual ℝ E))
    [IsProbabilityMeasure μ] (P : ∀ J : Finset E, Measure (∀ _ : J, ℝ)) :
    IsProjectiveLimit (α := fun _ : E => ℝ) (μ.map (evalEmbedding E)) P ↔
      ∀ J, (CylindricalMeasure.ofMeasure μ).family J = P J := by
  unfold IsProjectiveLimit
  refine forall_congr' (fun J => ?_)
  rw [Measure.map_map (Finset.measurable_restrict J) (measurable_evalEmbedding E)]
  rfl
end Dual

/-! ## 3. Kolmogorov extension: Carathéodory glue is genuine; σ-subadditivity is the open brick -/
section Kolmogorov
variable {ι : Type*} {α : ι → Type*} [∀ i, MeasurableSpace (α i)]

/-- Kolmogorov extension, cylinder-set form: a projective family whose cylinder content is
σ-subadditive has a projective limit (Carathéodory, verbatim the `Measure.infinitePi` route). -/
theorem exists_isProjectiveLimit_of_isSigmaSubadditive
    (P : ∀ J : Finset ι, Measure (∀ j : J, α j)) (hP : IsProjectiveMeasureFamily P)
    (hσ : (projectiveFamilyContent hP).IsSigmaSubadditive) :
    ∃ μ : Measure (∀ i, α i), IsProjectiveLimit μ P := by
  refine ⟨(projectiveFamilyContent hP).measure isSetSemiring_measurableCylinders
    generateFrom_measurableCylinders.ge hσ, ?_⟩
  intro I
  ext s hs
  rw [Measure.map_apply (Finset.measurable_restrict I) hs, ← cylinder,
    AddContent.measure_eq _ _ generateFrom_measurableCylinders.symm _
      (cylinder_mem_measurableCylinders _ _ hs), projectiveFamilyContent_cylinder hP hs]

/-- σ-subadditivity of the cylinder content for real coordinates — the analytic heart of the
Kolmogorov extension theorem (Polish coordinates, compact-class argument). -/
theorem projectiveFamilyContent_isSigmaSubadditive_real
    (P : ∀ J : Finset ι, Measure (∀ j : J, (fun _ : ι => ℝ) j)) [∀ J, IsProbabilityMeasure (P J)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : ι => ℝ) P) :
    (projectiveFamilyContent hP).IsSigmaSubadditive := by
  sorry
  -- NOTE: charter Layer 3 build-queue brick (KE4 route). SORRY STATUS: open
  -- DIFFICULTY: hard  STRATEGY: closedCompactCylinders compact class + inner regularity of P J
  --   (innerRegular_isCompact_isClosed_measurableSet_of_finite) ⇒ content → 0 on antitone
  --   empty-intersection cylinders ⇒ addContent_iUnion_eq_sum_of_tendsto_zero ⇒
  --   isSigmaSubadditive_of_addContent_iUnion_eq_tsum.  ~350–630 LOC.
  -- REFERENCE: Kolmogorov 1933; Bogachev, Measure Theory Thm 7.7.1; RemyDegenne KE4.

theorem kolmogorov_extension_real
    (P : ∀ J : Finset ι, Measure (∀ j : J, (fun _ : ι => ℝ) j)) [∀ J, IsProbabilityMeasure (P J)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : ι => ℝ) P) :
    ∃ μ : Measure (ι → ℝ), IsProjectiveLimit (α := fun _ : ι => ℝ) μ P :=
  exists_isProjectiveLimit_of_isSigmaSubadditive (α := fun _ : ι => ℝ) P hP
    (projectiveFamilyContent_isSigmaSubadditive_real P hP)
end Kolmogorov

/-! ## 4. Nuclearity (countably-Hilbert form; Mathlib has no nuclear spaces) -/
section Nuclear
variable {E : Type*} [AddCommGroup E] [Module ℝ E]

def IsHilbertianSeminorm (p : Seminorm ℝ E) : Prop :=
  ∀ x y : E, p (x + y) ^ 2 + p (x - y) ^ 2 = 2 * (p x ^ 2 + p y ^ 2)
def seminormInner (p : Seminorm ℝ E) (x y : E) : ℝ := (p (x + y) ^ 2 - p (x - y) ^ 2) / 4
def IsOrthonormalSeq (p : Seminorm ℝ E) {n : ℕ} (e : Fin n → E) : Prop :=
  ∀ i j, seminormInner p (e i) (e j) = if i = j then 1 else 0
def IsHilbertSchmidtEmbedding (p q : Seminorm ℝ E) : Prop :=
  q ≤ p ∧ ∃ C : ℝ, ∀ (n : ℕ) (e : Fin n → E), IsOrthonormalSeq p e → ∑ i, q (e i) ^ 2 ≤ C
end Nuclear

/-- Countably-Hilbert nuclear space (Gel'fand–Vilenkin IV; Trèves Ch. 50; bochner's exact shape). -/
class IsHilbertNuclear (E : Type*) [AddCommGroup E] [Module ℝ E] [TopologicalSpace E] : Prop where
  nuclear_hilbert_embeddings : ∃ p : ℕ → Seminorm ℝ E,
    (∀ n, IsHilbertianSeminorm (p n)) ∧ WithSeminorms p ∧
    ∀ n, IsHilbertSchmidtEmbedding (p (n + 1)) (p n)

/-! ## 5. Minlos (the ONE axiom) -/
section Minlos
variable {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]

/-- Charter Layer 3 — see docs/YANG-MILLS-CONSTRUCTION.md §1. Layer 3.
Retirement target: `PhysProof/Analysis/Measure/Minlos.lean:~3500`. -/
axiom minlos_extension_axiom [IsTopologicalAddGroup E] [ContinuousSMul ℝ E]
    [IsHilbertNuclear E] [TopologicalSpace.SeparableSpace E]
    (μ : CylindricalMeasure E) (hcont : Continuous μ.charFunctional) :
    ∃ ν : Measure (WeakDual ℝ E),
      IsProjectiveLimit (α := fun _ : E => ℝ) (ν.map (evalEmbedding E)) μ.family

theorem minlos_extension_ofMeasure [IsTopologicalAddGroup E] [ContinuousSMul ℝ E]
    [IsHilbertNuclear E] [TopologicalSpace.SeparableSpace E]
    (μ : CylindricalMeasure E) (hcont : Continuous μ.charFunctional) :
    ∃ ν : Measure (WeakDual ℝ E), ∃ _ : IsProbabilityMeasure ν,
      ∀ J, (CylindricalMeasure.ofMeasure ν).family J = μ.family J := by
  obtain ⟨ν, h⟩ := minlos_extension_axiom μ hcont
  haveI := isProbabilityMeasure_of_map_isProjectiveLimit μ.toCylindricalFamily ν h
  exact ⟨ν, inferInstance, (isProjectiveLimit_map_evalEmbedding_iff ν μ.family).1 h⟩
end Minlos

/-! ## 6. Gaussian cylindrical measures from a covariance form (no Bochner theorem needed) -/
section Gaussian
open ProbabilityTheory Matrix
variable {E : Type*} [AddCommGroup E] [Module ℝ E]

def gramMatrix (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (J : Finset E) : Matrix J J ℝ := fun i j => Q i j

/-- Holds by definition (tautology-of-construction disclosure). -/
theorem gramMatrix_submatrix (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) {I J : Finset E} (hJI : J ⊆ I) :
    (gramMatrix Q I).submatrix (fun i : J => ⟨i.1, hJI i.2⟩) (fun i : J => ⟨i.1, hJI i.2⟩) =
      gramMatrix Q J := rfl

theorem gramMatrix_quadForm (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (hsymm : ∀ f g, Q f g = Q g f)
    (J : Finset E) (x : J → ℝ) :
    x ⬝ᵥ (gramMatrix Q J *ᵥ x) = Q (∑ i, x i • (i : E)) (∑ j, x j • (j : E)) := by
  simp only [dotProduct, Matrix.mulVec, map_sum, map_smul, LinearMap.sum_apply,
    LinearMap.smul_apply, smul_eq_mul, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  simp only [gramMatrix]
  rw [hsymm]
  ring

theorem gramMatrix_isHermitian (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (hsymm : ∀ f g, Q f g = Q g f)
    (J : Finset E) : (gramMatrix Q J).IsHermitian :=
  Matrix.IsHermitian.ext fun i j => by
    show star (Q (j : E) (i : E)) = Q (i : E) (j : E)
    rw [star_trivial]; exact hsymm _ _

theorem gramMatrix_posSemidef (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (hsymm : ∀ f g, Q f g = Q g f)
    (hpos : ∀ f, 0 ≤ Q f f) (J : Finset E) : (gramMatrix Q J).PosSemidef := by
  refine Matrix.PosSemidef.of_dotProduct_mulVec_nonneg (gramMatrix_isHermitian Q hsymm J) ?_
  intro x
  rw [star_trivial, gramMatrix_quadForm Q hsymm]
  exact hpos _

variable [DecidableEq E]

def gaussianFamily (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (J : Finset E) : Measure (∀ _ : J, ℝ) :=
  (multivariateGaussian (0 : EuclideanSpace ℝ J) (gramMatrix Q J)).map WithLp.ofLp

instance (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (J : Finset E) : IsProbabilityMeasure (gaussianFamily Q J) :=
  Measure.isProbabilityMeasure_map (WithLp.measurable_ofLp _ _).aemeasurable

theorem gaussianFamily_isProjective (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ)
    (hQ : ∀ J : Finset E, (gramMatrix Q J).PosSemidef) :
    IsProjectiveMeasureFamily (α := fun _ : E => ℝ) (gaussianFamily Q) := by
  intro I J hJI
  unfold gaussianFamily
  have h1 := (measurePreserving_restrict₂_multivariateGaussian
    (μ := (0 : EuclideanSpace ℝ I)) (hQ I) hJI).map_eq
  rw [map_zero, gramMatrix_submatrix] at h1
  have hm : Measurable (EuclideanSpace.restrict₂ (𝕜 := ℝ) hJI) :=
    (EuclideanSpace.restrict₂ hJI).continuous.measurable
  rw [← h1, Measure.map_map (WithLp.measurable_ofLp _ _) hm,
    Measure.map_map (Finset.measurable_restrict₂ (X := fun _ : E => ℝ) hJI)
      (WithLp.measurable_ofLp _ _)]
  rfl

theorem gaussianFamily_integral_exp (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (hsymm : ∀ f g, Q f g = Q g f)
    (hpos : ∀ f, 0 ≤ Q f f) (J : Finset E) (c : J → ℝ) :
    ∫ x, exp (((∑ j, c j * x j : ℝ) : ℂ) * I) ∂(gaussianFamily Q J) =
      exp (-((Q (∑ j, c j • (j : E)) (∑ j, c j • (j : E)) : ℝ) : ℂ) / 2) := by
  unfold gaussianFamily
  rw [integral_map (WithLp.measurable_ofLp _ _).aemeasurable]
  · have h := charFun_multivariateGaussian (μ := (0 : EuclideanSpace ℝ J))
      (gramMatrix_posSemidef Q hsymm hpos J) (WithLp.toLp 2 c)
    rw [charFun_apply] at h
    simp only [inner_zero_right, Complex.ofReal_zero, zero_mul, zero_sub] at h
    have hint : ∀ y : EuclideanSpace ℝ J,
        (∑ j, c j * (WithLp.ofLp y) j : ℝ) = inner ℝ y (WithLp.toLp 2 c) := by
      intro y; simp only [PiLp.inner_apply]; rfl
    simp only [hint]
    rw [h, ← gramMatrix_quadForm Q hsymm, neg_div]
  · exact (Measurable.stronglyMeasurable (by fun_prop)).aestronglyMeasurable

theorem gaussianFamily_cylCharFun (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (hsymm : ∀ f g, Q f g = Q g f)
    (hpos : ∀ f, 0 ≤ Q f f) (g : E) :
    cylCharFun (gaussianFamily Q) g = exp (-((Q g g : ℝ) : ℂ) / 2) := by
  have h := gaussianFamily_integral_exp Q hsymm hpos {g} (fun _ => 1)
  simp only [one_mul, Finset.univ_unique, Finset.sum_singleton, one_smul] at h
  unfold cylCharFun
  convert h using 2

theorem gaussianFamily_cf_linear (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (hsymm : ∀ f g, Q f g = Q g f)
    (hpos : ∀ f, 0 ≤ Q f f) (J : Finset E) (c : J → ℝ) :
    ∫ x, exp (((∑ j, c j * x j : ℝ) : ℂ) * I) ∂(gaussianFamily Q J) =
      cylCharFun (gaussianFamily Q) (∑ j, c j • (j : E)) := by
  rw [gaussianFamily_integral_exp Q hsymm hpos, gaussianFamily_cylCharFun Q hsymm hpos]

/-- The Gaussian cylindrical measure with covariance form `Q` (named witness, pure kernel). -/
def gaussianCylindricalMeasure (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (hsymm : ∀ f g, Q f g = Q g f)
    (hpos : ∀ f, 0 ≤ Q f f) : CylindricalMeasure E where
  family := gaussianFamily Q
  isProjective := gaussianFamily_isProjective Q (gramMatrix_posSemidef Q hsymm hpos)
  isProbability := fun _ => inferInstance
  cf_linear := gaussianFamily_cf_linear Q hsymm hpos

/-- Same witness from a Mathlib-bundled positive-semidefinite bilinear form. -/
def gaussianCylindricalMeasure' (Q : LinearMap.BilinForm ℝ E) (hQ : Q.IsPosSemidef) :
    CylindricalMeasure E :=
  gaussianCylindricalMeasure Q hQ.isSymm.eq hQ.isNonneg.nonneg

theorem gaussianCylindricalMeasure_charFunctional (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ)
    (hsymm : ∀ f g, Q f g = Q g f) (hpos : ∀ f, 0 ≤ Q f f) :
    (gaussianCylindricalMeasure Q hsymm hpos).charFunctional =
      fun g => exp (-((Q g g : ℝ) : ℂ) / 2) := by
  funext g
  exact gaussianFamily_cylCharFun Q hsymm hpos g

variable [TopologicalSpace E]

theorem gaussianCylindricalMeasure_charFunctional_continuous (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ)
    (hsymm : ∀ f g, Q f g = Q g f) (hpos : ∀ f, 0 ≤ Q f f)
    (hcont : Continuous fun f => Q f f) :
    Continuous (gaussianCylindricalMeasure Q hsymm hpos).charFunctional := by
  rw [gaussianCylindricalMeasure_charFunctional]
  exact Complex.continuous_exp.comp ((Complex.continuous_ofReal.comp hcont).neg.div_const 2)

/-- Gaussian Minlos (OSforGFF `gaussian_measure_characteristic_functional` shape); carries only
`minlos_extension_axiom`. Layer 4 instantiates `E := SchwartzSpace 4`, `Q := (-Δ+m²)⁻¹` form. -/
theorem gaussian_minlos [IsTopologicalAddGroup E] [ContinuousSMul ℝ E]
    [IsHilbertNuclear E] [TopologicalSpace.SeparableSpace E]
    (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (hsymm : ∀ f g, Q f g = Q g f) (hpos : ∀ f, 0 ≤ Q f f)
    (hcont : Continuous fun f => Q f f) :
    ∃ ν : Measure (WeakDual ℝ E), IsProbabilityMeasure ν ∧
      ∀ f, ∫ ω, exp ((ω f : ℂ) * I) ∂ν = exp (-((Q f f : ℝ) : ℂ) / 2) := by
  obtain ⟨ν, hν⟩ := minlos_extension_axiom (gaussianCylindricalMeasure Q hsymm hpos)
    (gaussianCylindricalMeasure_charFunctional_continuous Q hsymm hpos hcont)
  refine ⟨ν, isProbabilityMeasure_of_map_isProjectiveLimit _ ν hν, fun f => ?_⟩
  rw [charFunctional_of_map_isProjectiveLimit _ ν hν f]
  exact gaussianFamily_cylCharFun Q hsymm hpos f
end Gaussian

/-! ## 7. Inline checks (core principle 6) -/
#check @minlos_extension_axiom
#check @gaussian_minlos
#check @kolmogorov_extension_real
example : IsProbabilityMeasure ((CylindricalMeasure.dirac (E := ℝ)).family ∅) := inferInstance
example (Q : ℝ →ₗ[ℝ] ℝ →ₗ[ℝ] ℝ) (hs : ∀ f g, Q f g = Q g f) (hp : ∀ f, 0 ≤ Q f f) :
    (gaussianCylindricalMeasure Q hs hp).charFunctional 0 = 1 :=
  CylindricalMeasure.charFunctional_zero _

end PhysProof.Cylindrical

-- ============================================================
-- Guards (charter §4.2)
namespace PhysProof.Cylindrical
assert_no_sorry CylindricalFamily.norm_charFunctional_le_one
assert_no_sorry CylindricalMeasure.charFunctional_zero
assert_no_sorry CylindricalMeasure.charFunctional_neg
assert_no_sorry unique_of_map_isProjectiveLimit
assert_no_sorry charFunctional_of_map_isProjectiveLimit
assert_no_sorry CylindricalMeasure.ofMeasure
assert_no_sorry generateFrom_dualCylinders
assert_no_sorry exists_isProjectiveLimit_of_isSigmaSubadditive
assert_no_sorry gaussianCylindricalMeasure
assert_no_sorry gaussian_minlos
assert_no_sorry minlos_extension_ofMeasure
assert_pure_kernel CylindricalFamily.norm_charFunctional_le_one
assert_pure_kernel CylindricalMeasure.charFunctional_zero
assert_pure_kernel CylindricalMeasure.charFunctional_neg
assert_pure_kernel measurableSpace_weakDual_eq_iSup
assert_pure_kernel generateFrom_dualCylinders
assert_pure_kernel unique_of_map_isProjectiveLimit
assert_pure_kernel charFunctional_of_map_isProjectiveLimit
assert_pure_kernel CylindricalMeasure.ofMeasure
assert_pure_kernel CylindricalMeasure.dirac
assert_pure_kernel isProjectiveLimit_map_evalEmbedding_iff
assert_pure_kernel exists_isProjectiveLimit_of_isSigmaSubadditive
assert_pure_kernel gaussianFamily_isProjective
assert_pure_kernel gaussianCylindricalMeasure
assert_pure_kernel gaussianCylindricalMeasure_charFunctional_continuous
end PhysProof.Cylindrical
#print axioms PhysProof.Cylindrical.gaussian_minlos
#print axioms PhysProof.Cylindrical.kolmogorov_extension_real
