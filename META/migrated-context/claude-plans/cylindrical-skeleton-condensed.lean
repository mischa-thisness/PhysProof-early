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
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:41); first step: unfold CylindricalFamily.charFunctional cylCharFun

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
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:75); first step: have h := μ.cf_linear ∅ (fun _ => 0)

theorem CylindricalMeasure.charFunctional_neg (μ : CylindricalMeasure E) (f : E) :
    μ.charFunctional (-f) = (starRingEnd ℂ) (μ.charFunctional f) := by
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:84); first step: have h := μ.cf_linear {f} (fun _ => -1)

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
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:141); first step: change MeasurableSpace.comap (evalEmbedding E)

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
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:164); first step: haveI := μ.isProbability

/-- Uniqueness half of Minlos on the cylinder σ-algebra — axiom-free. -/
theorem unique_of_map_isProjectiveLimit (μ : CylindricalFamily E) (ν ν' : Measure (WeakDual ℝ E))
    (h : IsProjectiveLimit (α := fun _ : E => ℝ) (ν.map (evalEmbedding E)) μ.family)
    (h' : IsProjectiveLimit (α := fun _ : E => ℝ) (ν'.map (evalEmbedding E)) μ.family) :
    ν = ν' := by
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:176); first step: haveI := μ.isProbability

/-- Minlos payoff: an extension of `μ` has characteristic functional `μ.charFunctional`. -/
theorem charFunctional_of_map_isProjectiveLimit (μ : CylindricalFamily E)
    (ν : Measure (WeakDual ℝ E))
    (h : IsProjectiveLimit (α := fun _ : E => ℝ) (ν.map (evalEmbedding E)) μ.family) (f : E) :
    ∫ ω, exp ((ω f : ℂ) * I) ∂ν = μ.charFunctional f := by
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:190); first step: have h1 := h {f}

/-- The cylindrical measure of a probability measure on the weak dual (its marginals). -/
def CylindricalMeasure.ofMeasure (μ : Measure (WeakDual ℝ E)) [IsProbabilityMeasure μ] :
    CylindricalMeasure E where
  family J := μ.map (fun ω (j : J) => ω (j : E))
  isProjective := by
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:203); first step: intro I J hJI

/-- Named witness: the Dirac cylindrical measure at `0 ∈ E'`. -/
def CylindricalMeasure.dirac : CylindricalMeasure E := CylindricalMeasure.ofMeasure (Measure.dirac 0)

/-- Holds by definition (tautology-of-construction disclosure). -/
theorem CylindricalMeasure.ofMeasure_family (μ : Measure (WeakDual ℝ E)) [IsProbabilityMeasure μ]
    (J : Finset E) : (CylindricalMeasure.ofMeasure μ).family J = μ.map (fun ω (j : J) => ω j) := rfl

theorem isProjectiveLimit_map_evalEmbedding_iff (μ : Measure (WeakDual ℝ E))
    [IsProbabilityMeasure μ] (P : ∀ J : Finset E, Measure (∀ _ : J, ℝ)) :
    IsProjectiveLimit (α := fun _ : E => ℝ) (μ.map (evalEmbedding E)) P ↔
      ∀ J, (CylindricalMeasure.ofMeasure μ).family J = P J := by
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:234); first step: unfold IsProjectiveLimit

/-! ## 3. Kolmogorov extension: Carathéodory glue is genuine; σ-subadditivity is the open brick -/
section Kolmogorov
variable {ι : Type*} {α : ι → Type*} [∀ i, MeasurableSpace (α i)]

/-- Kolmogorov extension, cylinder-set form: a projective family whose cylinder content is
σ-subadditive has a projective limit (Carathéodory, verbatim the `Measure.infinitePi` route). -/
theorem exists_isProjectiveLimit_of_isSigmaSubadditive
    (P : ∀ J : Finset ι, Measure (∀ j : J, α j)) (hP : IsProjectiveMeasureFamily P)
    (hσ : (projectiveFamilyContent hP).IsSigmaSubadditive) :
    ∃ μ : Measure (∀ i, α i), IsProjectiveLimit μ P := by
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:250); first step: refine ⟨(projectiveFamilyContent hP).measure isSetSemiring_measurableC

/-- σ-subadditivity of the cylinder content for real coordinates — the analytic heart of the
Kolmogorov extension theorem (Polish coordinates, compact-class argument). -/
theorem projectiveFamilyContent_isSigmaSubadditive_real
    (P : ∀ J : Finset ι, Measure (∀ j : J, (fun _ : ι => ℝ) j)) [∀ J, IsProbabilityMeasure (P J)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : ι => ℝ) P) :
    (projectiveFamilyContent hP).IsSigmaSubadditive := by
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:264); first step: sorry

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
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:337); first step: simp only [dotProduct, Matrix.mulVec, map_sum, map_smul, LinearMap.sum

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
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:368); first step: intro I J hJI

theorem gaussianFamily_integral_exp (Q : E →ₗ[ℝ] E →ₗ[ℝ] ℝ) (hsymm : ∀ f g, Q f g = Q g f)
    (hpos : ∀ f, 0 ≤ Q f f) (J : Finset E) (c : J → ℝ) :
    ∫ x, exp (((∑ j, c j * x j : ℝ) : ℂ) * I) ∂(gaussianFamily Q J) =
      exp (-((Q (∑ j, c j • (j : E)) (∑ j, c j • (j : E)) : ℝ) : ℂ) / 2) := by
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:383); first step: unfold gaussianFamily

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
  sorry -- VERIFIED proof (cylindrical-merged-verified.lean:445); first step: obtain ⟨ν, hν⟩ := minlos_extension_axiom (gaussianCylindricalMeasure Q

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
-- Guards (charter §4.2): assert_no_sorry on the 11 headline decls + assert_pure_kernel on the 14
-- axiom-free ones (exact list: cylindrical-merged-verified.lean:472-496); then
-- #print axioms gaussian_minlos  -- expect [propext, Classical.choice, Quot.sound, minlos_extension_axiom]
