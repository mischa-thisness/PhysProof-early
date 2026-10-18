/-
Copyright (c) 2026 Mischa. Apache 2.0.

Authors: Mischa / PhysProof contributors.
-/

/- @dashboard
id: cylindrical_extension
label: Product-space (Kolmogorov) extension of cylindrical marginals (CylindricalExtension)
phase: 1
difficulty: medium
blocks:
blockedBy:
desc: Charter Layer 3, product-space step. Every cylindrical measure on a real vector space E (the consistent family of its finite-dimensional marginals, Cylindrical.lean) is the family of finite-dimensional marginals of a unique probability measure on the full algebraic product E → ℝ carrying the product σ-algebra. The Finset-indexed family built from the marginals is projective, and the in-house Kolmogorov extension (Kolmogorov.lean, an Apache-2.0 port of openai/math, NOT Mathlib, which lacks the theorem at this pin) produces the extension. minlos_extension_axiom is untouched; nothing about linearity, continuity, nuclearity, WeakDual or charFn is claimed.
relevance: The first of the three steps the Minlos axiom docstring names (product-space extension, nuclear concentration, measurable projection to the dual). It turns a cylindrical measure from a book of marginals into one genuine probability measure on a (very large) function space, which is what every later concentration argument acts on. Layer 3 is build-queue item #7 in docs/YANG-MILLS-CONSTRUCTION.md §3.
ref: docs/YANG-MILLS-CONSTRUCTION.md §1 Layer 3; PhysProof/Analysis/Measure/Cylindrical.lean; PhysProof/Analysis/Measure/Kolmogorov.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Mathlib: MeasureTheory.Constructions.Projective | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Constructions/Projective.html | mathlib
  - openai/math, StrongRayleigh/CantorProjective (source of the in-house extension theorem) | https://github.com/openai/math/tree/adc7f1241b42e322a6451854ab7e4b4c146bf78a/lean/OAI/Probability/StrongRayleigh | code
  - Gel'fand & Vilenkin, Generalized Functions Vol. 4 | https://doi.org/10.1016/C2013-0-12224-6 | book
  - Bogachev, Gaussian Measures (AMS) | https://bookstore.ams.org/surv-62 | book
  - Minlos 1959, Generalized random processes and their extension to a measure | https://www.mathnet.ru/eng/tm1188 | paper
---
# Product-space (Kolmogorov) extension of cylindrical marginals

A `CylindricalMeasure E` (Cylindrical.lean) is a consistent family of
finite-dimensional marginals, one probability measure on `ℝⁿ` for each finite
family `f : Fin n → E` of test vectors. This file shows that the family is the
family of marginals of ONE probability measure on the algebraic product
`E → ℝ` (all functions, product σ-algebra), and that this measure is unique
on that σ-algebra. The route is plumbing on top of two existing pieces: the
single linear-consistency law of a cylindrical measure specialised to 0/1
matrices (`marginal_comp`, arbitrary reindexing of a family), which makes the
`Finset E`-indexed family projective in Mathlib's sense
(`finsetMarginal_isProjective`); and the in-house Kolmogorov extension
`PhysProof.MeasureExtension.Kolmogorov` (Apache-2.0 port of openai/math,
Cantor-encoding route, pure-kernel), which Mathlib does not have at this pin.
The output is stated both as a projective limit and in the native
`Fin n → E` language (`ExtendsAlg`). A non-degenerate control (the standard
Gaussian line on `E = ℝ`) shows the headline is not satisfied only by the
Dirac model. NOT claimed: linearity or continuity of the random functional,
nuclearity, anything about `WeakDual ℝ E` or `charFn`; `minlos_extension_axiom`
is untouched.
-/
/- PLAIN
The recipe book of a cylindrical measure lists, for every finite set of tastings, the exact joint distribution those tastings would have. This file cooks ONE dish from the book: a single probability law on the space of ALL ways to assign a number to every test vector, whose tastings reproduce every page of the book, and the only such law on the tasting σ-algebra. The dish lives on a huge, structureless pantry (every function on E, linear or not); nothing here says the random assignment is linear, continuous, or lives on the dual space — those are the later, harder courses that the Minlos axiom still stands in for.
confidence: 82
breaks: "cooks one dish" hides that the pantry is the full product `E → ℝ`, a space so large that the set of linear functionals need not even be measurable in it; "the only such law" is uniqueness on the product σ-algebra only; and "reproduce every page" is the exact content of `ExtendsAlg`, which is an equality of push-forward measures, not of densities or characteristic functions.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="8" width="64" height="64" rx="6" stroke="var(--text3)" stroke-dasharray="3 3"/>
  <circle cx="22" cy="58" r="3" fill="var(--green)" stroke="none"/>
  <circle cx="40" cy="36" r="3" fill="var(--green)" stroke="none"/>
  <circle cx="58" cy="22" r="3" fill="var(--green)" stroke="none"/>
  <path d="M22 58 L40 36 L58 22" stroke="var(--green)"/>
  <path d="M14 66 C 30 40, 50 30, 66 14" stroke="var(--amber)" stroke-dasharray="2 2"/>
  <text x="12" y="20" font-size="7" fill="var(--text3)" stroke="none">E → ℝ</text>
  <text x="44" y="70" font-size="7" fill="var(--green)" stroke="none">marginals</text>
  <text x="48" y="46" font-size="7" fill="var(--amber)" stroke="none">one ν</text>
</svg>
-/

import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.Measure.Cylindrical
import PhysProof.Analysis.Measure.Kolmogorov
import PhysProof.Util.AssertPureKernel
import PhysProof.Linter

/-!
# Product-space (Kolmogorov) extension of cylindrical marginals (charter Layer 3)

**Charter Layer 3, product-space step** (`docs/YANG-MILLS-CONSTRUCTION.md` §1,
Layer 3; stream `minlos-stage-a`). A `CylindricalMeasure E`
(`PhysProof/Analysis/Measure/Cylindrical.lean`) is the consistent family of
finite-dimensional marginals `μ.marginal n f : Measure (Fin n → ℝ)` of a
would-be measure. This file produces that measure on the **algebraic product**
`E → ℝ` with the **product σ-algebra**, and proves it unique there.

The existence/uniqueness step is `PhysProof.MeasureExtension.Kolmogorov`
(`PhysProof/Analysis/Measure/Kolmogorov.lean`, Apache-2.0 port of openai/math
`adc7f12`, Cantor-encoding route, `assert_pure_kernel`-guarded), **not
Mathlib**: at this pin (v4.30.0-rc1) Mathlib has `IsProjectiveMeasureFamily`
and `projectiveFamilyContent` but states in
`Mathlib/MeasureTheory/Constructions/ProjectiveFamilyContent.lean` that the
Kolmogorov extension theorem is not yet in Mathlib.

## Main definitions

* `CylindricalMeasure.finsetMarginal μ S : Measure (S → ℝ)` — the marginal of
  `μ` on a finite set `S : Finset E` of test vectors, obtained from
  `μ.marginal S.card` through the enumeration `S.equivFin`.
* `CylindricalMeasure.ExtendsAlg ν μ` — `ν : Measure (E → ℝ)` has `μ` as its
  family of marginals: `ν.map (ω ↦ (ω (f i))ᵢ) = μ.marginal n f` for every
  finite family `f : Fin n → E`. Deliberately a different name from
  `CylindricalMeasure.Extends` (which lives on `WeakDual ℝ E`) so no grep
  conflates the two.
* `CylindricalMeasure.gaussianLine : CylindricalMeasure ℝ` — the control: the
  cylindrical measure on `E = ℝ` whose marginal of `f : Fin n → ℝ` is the law
  of `(f i · X)ᵢ` for a standard Gaussian `X`.

## Main results

* `CylindricalMeasure.marginal_comp` — arbitrary reindexing: for every
  `σ : Fin m → Fin n` (not necessarily injective),
  `μ.marginal m (f ∘ σ) = (μ.marginal n f).map (v ↦ v ∘ σ)`. This is the
  consistency law with the 0/1 matrix `M j i = [σ j = i]`; it is the reusable
  asset of this file (restriction, permutation and diagonal marginals all
  follow from it).
* `CylindricalMeasure.finsetMarginal_isProjective` — the `Finset E`-indexed
  family is a projective family in Mathlib's sense.
* `CylindricalMeasure.exists_productExtension`,
  `CylindricalMeasure.exists_unique_productExtension` — a unique probability
  measure on `E → ℝ` is the projective limit of that family.
* `CylindricalMeasure.extendsAlg_of_isProjectiveLimit`,
  `CylindricalMeasure.exists_extendsAlg` — the projective limit reproduces
  every marginal in the native `Fin n → E` language; hence every cylindrical
  measure has a probability measure on `E → ℝ` extending it.
* `CylindricalMeasure.gaussianLine_ne_diracZero`,
  `CylindricalMeasure.gaussianLine_extension_law_one` — the control is not the
  Dirac model, and any extension of it has one-point law `gaussianReal 0 1`
  at the test vector `1`.

## Why this matters

The docstring of `minlos_extension_axiom` (Cylindrical.lean) names three steps
on its retirement route: Kolmogorov extension of the marginals to the
algebraic dual `E → ℝ`, nuclear concentration, and a measurable projection to
`WeakDual ℝ E`. This file is the first step, in-house and kernel-pure, for an
arbitrary real vector space `E` with no topology.

## Where it breaks

This file does NOT prove Minlos's theorem and does NOT touch, weaken, discharge
or reference `minlos_extension_axiom` (Cylindrical.lean). Concretely, what is
**not** claimed:

* (a) The measure `ν` lives on the FULL algebraic product `E → ℝ` with the
  product σ-algebra, not on a dual space.
* (b) Nothing says `ν`-a.e. `ω` is linear. The set of linear maps `E → ℝ` is
  not even shown to be measurable for the product σ-algebra when `E` is
  uncountable.
* (c) No concentration on `WeakDual ℝ E`, no continuity, no topology on `E`
  is used or asserted.
* (d) Continuity of `charFn` and `IsHilbertNuclear` are neither hypotheses nor
  used; nothing about `charFn` is proved here.
* (e) `minlos_extension_axiom` is untouched and not weakened. Stages B (nuclear
  concentration / linearity), C (measurable projection to the dual) and D
  (identification with `CylindricalMeasure.Extends`) remain.
* (f) `ExtendsAlg` is deliberately not `Extends`; the two are different
  predicates on different spaces.
* (g) Even for `E = ℝ` the product `ℝ → ℝ` is all functions, not the
  one-dimensional dual: the control `ν.map (ω ↦ ω 1) = gaussianReal 0 1` says
  nothing about `ω` being multiplication by a scalar.
* Uniqueness (`exists_unique_productExtension`) is uniqueness among
  `ProbabilityMeasure (E → ℝ)` on the product σ-algebra, via
  `IsProjectiveLimit.unique`; it is not uniqueness of a measure on a dual.

Degenerate-model check: `diracZero` also extends (to `dirac 0`), so the
Gaussian control is what shows the headline is attained by a measure that is
provably not the Dirac model.
-/

noncomputable section

open MeasureTheory

namespace PhysProof.CylindricalMeasure

variable {E : Type*} [AddCommGroup E] [Module ℝ E]

/-! ### Reindexing: the consistency law at a 0/1 matrix -/

/-- **Arbitrary reindexing of a finite family.** For every `σ : Fin m → Fin n`
(injective or not), the marginal of `f ∘ σ` is the push-forward of the marginal
of `f` under `v ↦ v ∘ σ`. This is `CylindricalMeasure.consistent` at the 0/1
matrix `M j i = [σ j = i]`: `∑ᵢ M j i • f i = f (σ j)` and
`(M.mulVec v) j = v (σ j)`. For constant `σ` it says the marginal of
`(e, …, e)` is the diagonal push-forward — a theorem of `consistent`, not an
added assumption. -/
theorem marginal_comp (μ : CylindricalMeasure E) {n m : ℕ} (f : Fin n → E)
    (σ : Fin m → Fin n) :
    μ.marginal m (f ∘ σ) = (μ.marginal n f).map (fun v => v ∘ σ) := by
  classical
  let M : Matrix (Fin m) (Fin n) ℝ := Matrix.of fun j i => if σ j = i then 1 else 0
  have h := μ.consistent f M
  have h1 : (fun j => ∑ i, M j i • f i) = f ∘ σ := by
    funext j
    simp [M, Matrix.of_apply, ite_smul, one_smul, zero_smul, Finset.sum_ite_eq, Finset.mem_univ]
  have h2 : (fun v : Fin n → ℝ => M.mulVec v) = fun v => v ∘ σ := by
    funext v j
    simp [M, Matrix.mulVec, dotProduct, Matrix.of_apply, ite_mul, one_mul, zero_mul,
      Finset.sum_ite_eq, Finset.mem_univ]
  rw [h1, h2] at h
  exact h

/-! ### The `Finset E`-indexed family -/

omit [AddCommGroup E] [Module ℝ E] in
/-- The coordinate change `(Fin S.card → ℝ) → (S → ℝ)` along `S.equivFin` is
measurable for the product σ-algebras. -/
theorem measurable_toFinsetCoords (S : Finset E) :
    Measurable (fun v : Fin S.card → ℝ => fun x : S => v (S.equivFin x)) :=
  measurable_pi_lambda _ fun _ => measurable_pi_apply _

/-- **Marginal on a finite set of test vectors.** `finsetMarginal μ S` is the
marginal of `μ` for the family enumerated by `S.equivFin.symm : Fin S.card → S`,
transported to `S → ℝ` along the same enumeration. This is the shape Mathlib's
`IsProjectiveMeasureFamily` consumes. -/
def finsetMarginal (μ : CylindricalMeasure E) (S : Finset E) : Measure (S → ℝ) :=
  (μ.marginal S.card (fun i => ((S.equivFin.symm i : S) : E))).map
    (fun v (x : S) => v (S.equivFin x))

instance (μ : CylindricalMeasure E) (S : Finset E) :
    IsProbabilityMeasure (μ.finsetMarginal S) :=
  Measure.isProbabilityMeasure_map (measurable_toFinsetCoords S).aemeasurable

/-- **Projectivity.** Restricting the marginal on `S` to `T ⊆ S` gives the
marginal on `T`: this is `marginal_comp` at the reindexing
`Fin T.card → Fin S.card` induced by the inclusion. -/
theorem finsetMarginal_isProjective (μ : CylindricalMeasure E) :
    IsProjectiveMeasureFamily (α := fun _ : E => ℝ) μ.finsetMarginal := by
  intro S T hTS
  let σ : Fin T.card → Fin S.card :=
    fun j => S.equivFin ⟨(T.equivFin.symm j : E), hTS (T.equivFin.symm j).2⟩
  have hf : (fun j => ((T.equivFin.symm j : T) : E)) =
      (fun i => ((S.equivFin.symm i : S) : E)) ∘ σ := by
    funext j
    simp [σ]
  have hσ : Measurable (fun v : Fin S.card → ℝ => v ∘ σ) :=
    measurable_pi_lambda _ fun _ => measurable_pi_apply _
  simp only [finsetMarginal]
  rw [Measure.map_map (Finset.measurable_restrict₂ (X := fun _ : E => ℝ) hTS)
      (measurable_toFinsetCoords S),
    hf, marginal_comp, Measure.map_map (measurable_toFinsetCoords T) hσ]
  congr 1
  funext v x
  simp [σ, Finset.restrict₂]

/-! ### Existence and uniqueness on the algebraic product -/

/-- **Existence of the product-space extension.** Every cylindrical measure is
the family of marginals of a probability measure on the algebraic product
`E → ℝ` (product σ-algebra). The extension theorem is the in-house
`PhysProof.MeasureExtension.Kolmogorov.CantorProjective.real_projective_exists`
(Apache-2.0 port of openai/math), not Mathlib. Nothing about linearity,
continuity or the dual is claimed. -/
theorem exists_productExtension (μ : CylindricalMeasure E) :
    ∃ ν : ProbabilityMeasure (E → ℝ),
      IsProjectiveLimit (α := fun _ : E => ℝ) (ν : Measure (E → ℝ)) μ.finsetMarginal :=
  MeasureExtension.Kolmogorov.CantorProjective.real_projective_exists μ.finsetMarginal
    μ.finsetMarginal_isProjective

/-- **Uniqueness of the product-space extension** among probability measures on
`E → ℝ` with the product σ-algebra (`IsProjectiveLimit.unique`). This is not
uniqueness of a measure on any dual space. -/
theorem exists_unique_productExtension (μ : CylindricalMeasure E) :
    ∃! ν : ProbabilityMeasure (E → ℝ),
      IsProjectiveLimit (α := fun _ : E => ℝ) (ν : Measure (E → ℝ)) μ.finsetMarginal :=
  MeasureExtension.Kolmogorov.real_projective_exists_unique μ.finsetMarginal
    μ.finsetMarginal_isProjective

/-! ### The extension in the `Fin n → E` language -/

/-- **`ν` extends `μ` on the algebraic product.** `ν : Measure (E → ℝ)` has `μ`
as its family of marginals: for every finite family `f : Fin n → E`, the
push-forward of `ν` under `ω ↦ (ω (f i))ᵢ` is `μ.marginal n f`. This is the
shape of `CylindricalMeasure.Extends` with `WeakDual ℝ E` replaced by the
algebraic product `E → ℝ`; it is deliberately a different name. It asserts
NOTHING about `ω` being linear or continuous. -/
def ExtendsAlg (ν : Measure (E → ℝ)) (μ : CylindricalMeasure E) : Prop :=
  ∀ (n : ℕ) (f : Fin n → E), ν.map (fun ω i => ω (f i)) = μ.marginal n f

omit [AddCommGroup E] [Module ℝ E] in
/-- The finite evaluation map `ω ↦ (ω (f i))ᵢ` on the algebraic product is
measurable for the product σ-algebras. -/
theorem measurable_evalFamily {n : ℕ} (f : Fin n → E) :
    Measurable (fun ω : E → ℝ => fun i => ω (f i)) :=
  measurable_pi_lambda _ fun _ => measurable_pi_apply _

/-- A projective limit of the `Finset E`-indexed family reproduces every
marginal in the `Fin n → E` language. The family `f` need not be injective: the
finite set `S = image f univ` and `marginal_comp` at the induced reindexing
`Fin n → Fin S.card` handle repetitions. -/
theorem extendsAlg_of_isProjectiveLimit (μ : CylindricalMeasure E) (ν : Measure (E → ℝ))
    (hν : IsProjectiveLimit (α := fun _ : E => ℝ) ν μ.finsetMarginal) :
    ExtendsAlg ν μ := by
  intro n f
  classical
  let S : Finset E := Finset.univ.image f
  have hS : ∀ i, f i ∈ S := fun i => Finset.mem_image_of_mem f (Finset.mem_univ i)
  let σ : Fin n → Fin S.card := fun i => S.equivFin ⟨f i, hS i⟩
  have hf : f = (fun i => ((S.equivFin.symm i : S) : E)) ∘ σ := by
    funext i
    simp [σ]
  have hcomp := marginal_comp μ (fun i => ((S.equivFin.symm i : S) : E)) σ
  rw [← hf] at hcomp
  have h1 : ν.map (fun ω i => ω (f i)) =
      (ν.map (S.restrict (π := fun _ : E => ℝ))).map (fun w (i : Fin n) => w ⟨f i, hS i⟩) := by
    rw [Measure.map_map (measurable_pi_lambda _ fun _ => measurable_pi_apply _)
      (Finset.measurable_restrict (X := fun _ : E => ℝ) S)]
    rfl
  rw [h1, hν S, hcomp]
  simp only [finsetMarginal]
  rw [Measure.map_map (measurable_pi_lambda _ fun _ => measurable_pi_apply _)
    (measurable_toFinsetCoords S)]
  rfl

/-- **Every cylindrical measure extends to the algebraic product.** There is a
probability measure `ν` on `E → ℝ` (product σ-algebra) whose marginals are
exactly those of `μ`. Not claimed: linearity or continuity of `ν`-a.e. `ω`,
concentration on `WeakDual ℝ E`, anything about `charFn` or nuclearity;
`minlos_extension_axiom` is untouched. -/
theorem exists_extendsAlg (μ : CylindricalMeasure E) :
    ∃ ν : Measure (E → ℝ), IsProbabilityMeasure ν ∧ ExtendsAlg ν μ := by
  obtain ⟨ν, hν⟩ := exists_productExtension μ
  exact ⟨ν, inferInstance, extendsAlg_of_isProjectiveLimit μ ν hν⟩

/-! ### Control: the Gaussian line on `E = ℝ` is extended and is not Dirac -/

/-- The scaling map `x ↦ (f i · x)ᵢ` is measurable. -/
theorem measurable_gaussianLineCoords {n : ℕ} (f : Fin n → ℝ) :
    Measurable (fun x : ℝ => fun i => f i * x) := by
  fun_prop

/-- **The Gaussian line.** The cylindrical measure on `E = ℝ` whose marginal of
`f : Fin n → ℝ` is the law of `(f i · X)ᵢ` for `X ∼ gaussianReal 0 1`. It is the
cylindrical trace of the law of the random linear functional `t ↦ t · X`; here
it serves as the non-degenerate control for the extension theorem. -/
def gaussianLine : CylindricalMeasure ℝ where
  marginal _ f := (ProbabilityTheory.gaussianReal 0 1).map (fun x i => f i * x)
  isProbabilityMeasure _ f :=
    Measure.isProbabilityMeasure_map (measurable_gaussianLineCoords f).aemeasurable
  consistent f M := by
    rw [Measure.map_map (measurable_mulVec M) (measurable_gaussianLineCoords f)]
    congr 1
    funext x j
    simp [Matrix.mulVec, dotProduct, Finset.sum_mul, mul_assoc]

/-- The control is not the Dirac model: its one-dimensional marginal at the
test vector `1` gives the singleton `{0}` mass `0`, while `diracZero` gives it
mass `1`. -/
theorem gaussianLine_ne_diracZero : gaussianLine ≠ (diracZero : CylindricalMeasure ℝ) := by
  intro h
  have h1 := congrArg (fun μ : CylindricalMeasure ℝ => μ.marginal 1 (fun _ => (1 : ℝ)) {0}) h
  change (ProbabilityTheory.gaussianReal 0 1).map (fun x (_ : Fin 1) => (1 : ℝ) * x) {0}
    = Measure.dirac (0 : Fin 1 → ℝ) {0} at h1
  rw [Measure.map_apply (measurable_gaussianLineCoords (fun _ : Fin 1 => (1 : ℝ)))
      (measurableSet_singleton _),
    Measure.dirac_apply_of_mem (Set.mem_singleton _)] at h1
  have hpre : (fun x : ℝ => fun _ : Fin 1 => (1 : ℝ) * x) ⁻¹' {0} = {0} := by
    ext x
    simp [funext_iff]
  rw [hpre] at h1
  haveI := ProbabilityTheory.noAtoms_gaussianReal (μ := 0) (v := 1) one_ne_zero
  rw [measure_singleton] at h1
  exact zero_ne_one h1

/-- Any measure on `ℝ → ℝ` extending the Gaussian line has one-point law
`gaussianReal 0 1` at the test vector `1`. Non-claim (g): this says nothing
about `ω` being multiplication by a scalar. -/
theorem gaussianLine_extension_law_one (ν : Measure (ℝ → ℝ)) (h : ExtendsAlg ν gaussianLine) :
    ν.map (fun ω => ω 1) = ProbabilityTheory.gaussianReal 0 1 := by
  have h1 := h 1 (fun _ => (1 : ℝ))
  change ν.map (fun ω (_ : Fin 1) => ω 1)
    = (ProbabilityTheory.gaussianReal 0 1).map (fun x (_ : Fin 1) => (1 : ℝ) * x) at h1
  have h2 := congrArg (fun m : Measure (Fin 1 → ℝ) => m.map (fun v => v 0)) h1
  simp only at h2
  rw [Measure.map_map (measurable_pi_apply 0) (measurable_evalFamily (fun _ : Fin 1 => (1 : ℝ))),
    Measure.map_map (measurable_pi_apply 0)
      (measurable_gaussianLineCoords (fun _ : Fin 1 => (1 : ℝ)))] at h2
  have e1 : ((fun v : Fin 1 → ℝ => v 0) ∘ fun (ω : ℝ → ℝ) (_ : Fin 1) => ω 1) =
      fun ω => ω 1 := rfl
  have e2 : ((fun v : Fin 1 → ℝ => v 0) ∘ fun (x : ℝ) (_ : Fin 1) => (1 : ℝ) * x) =
      fun x => x := by
    funext x
    simp
  rw [e1, e2, Measure.map_id'] at h2
  exact h2

/-! ### Inline checks -/

section Checks

#check @marginal_comp
#check @finsetMarginal_isProjective
#check @exists_unique_productExtension
#check @exists_extendsAlg

/-- The control is a genuine instance of the headline. -/
example : ∃ ν : Measure (ℝ → ℝ), IsProbabilityMeasure ν ∧ ExtendsAlg ν gaussianLine :=
  exists_extendsAlg _

/-- The headline is attained by a non-Dirac measure: some probability measure
on `ℝ → ℝ` has standard Gaussian one-point law at `1`. -/
example : ∃ ν : Measure (ℝ → ℝ),
    IsProbabilityMeasure ν ∧ ν.map (fun ω => ω 1) = ProbabilityTheory.gaussianReal 0 1 := by
  obtain ⟨ν, hν, h⟩ := exists_extendsAlg gaussianLine
  exact ⟨ν, hν, gaussianLine_extension_law_one ν h⟩

/-- The Dirac model also extends — the degenerate witness the Gaussian control
rules out as the only one. -/
example : ∃ ν : Measure (E → ℝ), IsProbabilityMeasure ν ∧ ExtendsAlg ν diracZero :=
  exists_extendsAlg _

end Checks

end PhysProof.CylindricalMeasure

/-! ### Guards -/

namespace PhysProof.CylindricalMeasure

assert_no_sorry finsetMarginal
assert_no_sorry finsetMarginal_isProjective
assert_no_sorry exists_extendsAlg
assert_no_sorry gaussianLine

-- Nothing here depends on `minlos_extension_axiom` or any other non-standard axiom.
assert_pure_kernel marginal_comp
assert_pure_kernel measurable_toFinsetCoords
assert_pure_kernel finsetMarginal_isProjective
assert_pure_kernel exists_productExtension
assert_pure_kernel exists_unique_productExtension
assert_pure_kernel measurable_evalFamily
assert_pure_kernel measurable_gaussianLineCoords
assert_pure_kernel extendsAlg_of_isProjectiveLimit
assert_pure_kernel exists_extendsAlg
assert_pure_kernel gaussianLine_ne_diracZero
assert_pure_kernel gaussianLine_extension_law_one

end PhysProof.CylindricalMeasure

/-! Explicit axiom-closure evidence for the receipt (the `assert_pure_kernel`
pins above are the gate; these lines only print the closure into the build log). -/
#print axioms PhysProof.CylindricalMeasure.exists_productExtension
#print axioms PhysProof.CylindricalMeasure.exists_unique_productExtension
#print axioms PhysProof.CylindricalMeasure.exists_extendsAlg
#print axioms PhysProof.CylindricalMeasure.gaussianLine_ne_diracZero
#print axioms PhysProof.CylindricalMeasure.gaussianLine_extension_law_one
