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
desc: Charter Layer 3, product-space step. Every cylindrical measure on a real vector space E (the consistent family of its finite-dimensional marginals, Cylindrical.lean) is the family of finite-dimensional marginals of a unique probability measure on the full algebraic product E → ℝ carrying the product σ-algebra. The Finset-indexed family built from the marginals is projective, and the in-house Kolmogorov extension (Kolmogorov.lean, an Apache-2.0 port of openai/math, NOT Mathlib, which lacks the theorem at this pin) produces the extension. This module also proves the joint characteristic-function and almost-everywhere linearity identities consumed by Minlos.lean; nuclear concentration and the continuous-dual projection are proved in separate modules.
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
Dirac model. Later sections prove joint characteristic-function identities
and almost-everywhere linearity for fixed finite or countable families.
Nuclear concentration and continuous-dual projection are supplied separately
by `MinlosConcentration` and `MinlosProjection`, then assembled in `Minlos`.
-/
/- PLAIN
The recipe book of a cylindrical measure lists, for every finite set of tastings, the exact joint distribution those tastings would have. This file cooks ONE dish from the book: a single probability law on the space of ALL ways to assign a number to every test vector, whose tastings reproduce every page of the book, and the only such law on the tasting σ-algebra. The dish lives on a huge, structureless pantry (every function on E, linear or not); this module proves fixed-family linearity identities, while the separate Minlos construction supplies a measurable projection to continuous linear functionals.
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

import Mathlib.NumberTheory.Real.Irrational
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.Measure.CylindricalBasic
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
* `CylindricalMeasure.ratProjection : ℝ → ℝ` — explicit indicator projection
  `t ↦ if t ∈ range (ℚ → ℝ) then t else 0`, used as a negative control showing
  that `ℚ`-additivity and `ℚ`-homogeneity at every rational do not imply
  `ℝ`-homogeneity at `√2` without continuity.
* `CylindricalMeasure.ratProjectionCharFn : ℝ → ℂ` — the exponential evaluation
  `t ↦ exp(i ratProjection(t))`, equal to `exp(i q)` on `ℚ` and `1` on
  irrationals.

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
* `CylindricalMeasure.isProjectiveLimit_of_extendsAlg`,
  `CylindricalMeasure.isProjectiveLimit_iff_extendsAlg`,
  `CylindricalMeasure.isProbabilityMeasure_of_extendsAlg`,
  `CylindricalMeasure.extendsAlg_unique`,
  `CylindricalMeasure.exists_unique_extendsAlg` — `ExtendsAlg ν μ` is equivalent
  to `IsProjectiveLimit ν μ.finsetMarginal`, forces `IsProbabilityMeasure ν`, and
  determines `ν : Measure (E → ℝ)` uniquely on the product σ-algebra.
* `CylindricalMeasure.charFn_eq_integral_of_extendsAlg`,
  `CylindricalMeasure.charFn_eq_of_ae_eval_eq`,
  `CylindricalMeasure.charFn_neg`, `CylindricalMeasure.charFn_sub_symm`,
  `CylindricalMeasure.norm_charFn_le_one`,
  `CylindricalMeasure.sum_charFn_sub_eq_integral_norm_sq_of_extendsAlg`,
  `CylindricalMeasure.re_sum_charFn_sub_nonneg`,
  `CylindricalMeasure.im_sum_charFn_sub_eq_zero` — for any algebraic
  extension `ExtendsAlg ν μ`, `μ.charFn f = ∫ ω, exp(i ω(f)) dν(ω)`; consequently,
  for every cylindrical measure `μ` on `E`, `μ.charFn` is Hermitian-symmetric
  (`μ.charFn (-f) = conj (μ.charFn f)`), uniformly bounded by `1`
  (`‖μ.charFn f‖ ≤ 1`), and positive-definite in the Bochner-Minlos sense
  (`0 ≤ (∑ i, ∑ j, z i * conj(z j) * μ.charFn (f i - f j)).re`).
* `CylindricalMeasure.norm_cexp_I_mul_ofReal_sub_one_eq`,
  `CylindricalMeasure.norm_cexp_I_mul_ofReal_sub_one_le_min`,
  `CylindricalMeasure.norm_cexp_I_mul_ofReal_sub_one_pi`,
  `CylindricalMeasure.norm_cexp_I_mul_ofReal_sub_one_two_pi`,
  `CylindricalMeasure.norm_cexp_I_mul_ofReal_sub_one_lt_abs_at_pi`,
  `CylindricalMeasure.norm_charFn_sub_charFn_le_integral_norm_of_extendsAlg`,
  `CylindricalMeasure.norm_charFn_sub_charFn_le_integral_min_of_extendsAlg`,
  `CylindricalMeasure.norm_charFn_sub_one_le_integral_min_of_extendsAlg`,
  `CylindricalMeasure.norm_charFn_sub_charFn_le_integral_abs_of_extendsAlg`,
  `CylindricalMeasure.norm_charFn_sub_charFn_le_two` — the chord-length identity
  `‖exp(i t) - 1‖ = 2 |sin(t / 2)| ≤ min 2 |t|` (attaining `2` at `t = π`,
  vanishing at `t = 2π`, and strictly sharper than `|t|` at `t = π`) yields the
  unconditional truncated-moment increment bound
  `‖μ.charFn f - μ.charFn g‖ ≤ ∫ ω, min 2 |ω(f - g)| dν(ω)` (valid without moment
  hypotheses) as well as the first-moment bound `≤ ∫ ω, |ω(f - g)| dν(ω)` under
  integrability.
* `CylindricalMeasure.map_linearCombination_sub_eq_dirac_zero`,
  `CylindricalMeasure.ae_eval_linearCombination`,
  `CylindricalMeasure.ae_eval_zero`, `CylindricalMeasure.ae_eval_smul`,
  `CylindricalMeasure.ae_eval_add`, `CylindricalMeasure.ae_eval_sub` — for every
  fixed finite family `f : Fin n → E` and scalars `c : Fin n → ℝ`, the linearity
  defect `ω (∑ i, c i • f i) - ∑ i, c i * ω (f i)` has law `δ₀` under `ν`, so
  `ω (∑ i, c i • f i) = ∑ i, c i * ω (f i)` holds `ν`-almost everywhere.
* `CylindricalMeasure.ae_eval_countable_linearCombination`,
  `CylindricalMeasure.ae_eval_countable_add`,
  `CylindricalMeasure.ae_eval_countable_sub`,
  `CylindricalMeasure.ae_eval_countable_rat_smul`,
  `CylindricalMeasure.ae_eval_countable_rat_linearCombination` — countable
  intersection (`ae_all_iff`) gives a single full-`ν`-measure set of `ω : E → ℝ`
  that is simultaneously `ℚ`-linear across all finite rational linear
  combinations of any countable family `x : ι → E` (`[Countable ι]`).
* `CylindricalMeasure.real_smul_of_rat_smul_of_continuous_ray`,
  `CylindricalMeasure.real_smul_of_rat_smul_of_continuous`,
  `CylindricalMeasure.real_linearCombination_of_rat_linearCombination_of_continuous`,
  `CylindricalMeasure.ae_eval_countable_real_smul_of_ae_continuous`,
  `CylindricalMeasure.ae_eval_countable_real_linearCombination_of_ae_continuous` —
  when `ω` is continuous along rays (or `Continuous ω` holds `ν`-almost
  everywhere), density of `ℚ` in `ℝ` (`Rat.denseRange_cast`) upgrades simultaneous
  `ℚ`-linearity on a countable family `x : ι → E` to simultaneous `ℝ`-linearity
  across all real scalars `c : Fin n → ℝ`.
* `WeakDual.measurable_coeFn`,
  `CylindricalMeasure.extendsAlg_map_coeFn_of_extends`,
  `CylindricalMeasure.map_coeFn_eq_of_extends_of_extendsAlg` — the canonical
  inclusion `WeakDual ℝ E → (E → ℝ)` is measurable from the cylinder σ-algebra
  to the product σ-algebra, and pushing forward any `WeakDual` extension
  (`Extends ν_dual μ`) recovers the unique Kolmogorov product extension on
  `E → ℝ`.
* `CylindricalMeasure.diracZero_charFn`,
  `CylindricalMeasure.gaussianLine_ne_diracZero`,
  `CylindricalMeasure.gaussianLine_charFn`,
  `CylindricalMeasure.continuous_gaussianLine_charFn`,
  `CylindricalMeasure.gaussianLine_charFn_ne_diracZero_charFn`,
  `CylindricalMeasure.gaussianLine_extension_law_one`,
  `CylindricalMeasure.gaussianLine_ae_eval_eq_mul_one`,
  `CylindricalMeasure.ratProjection_not_real_smul_at_sqrt_two`,
  `CylindricalMeasure.exists_ratLinear_not_realLinear_at_sqrt_two`,
  `CylindricalMeasure.not_continuous_ratProjectionCharFn` — the control
  is not the Dirac model, has continuous characteristic functional
  `t ↦ exp(-t² / 2)` distinct from `diracZero.charFn = 1`, any extension of it
  has one-point law `gaussianReal 0 1` at `1`, `ratProjection` shows that
  `ℚ`-additivity and `ℚ`-homogeneity at every rational do not imply
  `ℝ`-homogeneity at `√2` without continuity, and `ratProjectionCharFn` shows
  that the induced exponential evaluation `t ↦ exp(i ratProjection(t))` is
  discontinuous on `ℝ`.

## Why this matters

The docstring of `minlos_extension_axiom` (Cylindrical.lean) names three steps
in its construction: Kolmogorov extension of the marginals to the
algebraic dual `E → ℝ`, nuclear concentration, and a measurable projection to
`WeakDual ℝ E`. This file builds the first step and the algebraic/marginal bridge
to the second and third steps, in-house and kernel-pure, for an arbitrary real
vector space `E`.

## Where it breaks

This file does NOT prove Minlos's theorem and does NOT touch, weaken, discharge
or reference `minlos_extension_axiom` (Cylindrical.lean). Concretely, what is
**not** claimed:

* (a) The measure `ν` lives on the FULL algebraic product `E → ℝ` with the
  product σ-algebra, not on a dual space.
* (b) `ae_eval_linearCombination` proves `ν`-almost-everywhere linearity for
  each **fixed** finite family of vectors in `E` (where the null set may depend
  on the finite family), and `ae_eval_countable_rat_linearCombination` extends
  this to simultaneous `ℚ`-linearity over a countable family `x : ι → E`. Neither
  proves that `ν`-almost every `ω` is simultaneously `ℝ`-linear or continuous on
  `E`: passing from `ℚ` to `ℝ` requires a continuity/regularity hypothesis on
  `ω` (`ae_eval_countable_real_linearCombination_of_ae_continuous`), as
  `exists_ratLinear_not_realLinear_at_sqrt_two` demonstrates.
* (c) No concentration on `WeakDual ℝ E` and no `IsHilbertNuclear` tail bound is
  proved here (`extendsAlg_map_coeFn_of_extends` maps from `WeakDual ℝ E` into
  `E → ℝ`, which is the easy push-forward direction, not the nuclear
  concentration lift).
* (d) This module does not depend on `minlos_extension_axiom`. Stages B
  (nuclear concentration), C (measurable projection to the dual) and D
  (identification with `CylindricalMeasure.Extends`) live in the separate
  `MinlosConcentration`, `MinlosProjection`, and `Minlos` modules.
* (e) `ExtendsAlg` is deliberately not `Extends`; the two are different
  predicates on different spaces, linked via `extendsAlg_map_coeFn_of_extends`.
* (f) Even for `E = ℝ` the product `ℝ → ℝ` is all functions, not the
  one-dimensional dual: for each fixed `t : ℝ`, `ω t = t * ω 1` holds `ν`-a.e.,
  and simultaneously for all rational `q : ℚ`, `ω (q : ℝ) = q * ω 1` holds
  `ν`-a.e., but the uncountable intersection over all `t : ℝ` is outside the
  countable cylinder σ-algebra unless continuity/regularity of `ω` is supplied.

Degenerate-model check: `diracZero` also extends (to `dirac 0`), so the
Gaussian control is what shows the headline is attained by a measure that is
provably not the Dirac model.
-/

noncomputable section

open MeasureTheory
open scoped BigOperators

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
NOTHING about `ω` being simultaneously linear or continuous on `E`. -/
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

/-- **Converse: `ExtendsAlg` implies `IsProjectiveLimit`.** Any measure on `E → ℝ`
that reproduces the `Fin n → E` marginals of `μ` is a projective limit of
`μ.finsetMarginal`. -/
theorem isProjectiveLimit_of_extendsAlg (μ : CylindricalMeasure E) (ν : Measure (E → ℝ))
    (hν : ExtendsAlg ν μ) :
    IsProjectiveLimit (α := fun _ : E => ℝ) ν μ.finsetMarginal := by
  intro S
  unfold finsetMarginal
  rw [← hν S.card (fun i => ((S.equivFin.symm i : S) : E)),
    Measure.map_map (measurable_toFinsetCoords S)
      (measurable_evalFamily (fun i => ((S.equivFin.symm i : S) : E)))]
  congr 1
  funext ω x
  simp [Finset.restrict]

/-- **Equivalence of `IsProjectiveLimit` and `ExtendsAlg`.** Being a projective
limit of `μ.finsetMarginal` on `E → ℝ` is equivalent to reproducing every
`Fin n → E` marginal of `μ`. -/
theorem isProjectiveLimit_iff_extendsAlg (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) :
    IsProjectiveLimit (α := fun _ : E => ℝ) ν μ.finsetMarginal ↔ ExtendsAlg ν μ :=
  ⟨extendsAlg_of_isProjectiveLimit μ ν, isProjectiveLimit_of_extendsAlg μ ν⟩

/-- Any measure on `E → ℝ` satisfying `ExtendsAlg ν μ` is automatically a
probability measure. -/
theorem isProbabilityMeasure_of_extendsAlg (μ : CylindricalMeasure E) (ν : Measure (E → ℝ))
    (hν : ExtendsAlg ν μ) : IsProbabilityMeasure ν :=
  (isProjectiveLimit_of_extendsAlg μ ν hν).isProbabilityMeasure

/-- **Uniqueness of `ExtendsAlg`.** Two measures on `E → ℝ` (product σ-algebra)
that both extend `μ` in the `Fin n → E` sense are equal. -/
theorem extendsAlg_unique (μ : CylindricalMeasure E) {ν₁ ν₂ : Measure (E → ℝ)}
    (h₁ : ExtendsAlg ν₁ μ) (h₂ : ExtendsAlg ν₂ μ) : ν₁ = ν₂ :=
  (isProjectiveLimit_of_extendsAlg μ ν₁ h₁).unique (isProjectiveLimit_of_extendsAlg μ ν₂ h₂)

/-- **Every cylindrical measure extends to the algebraic product.** There is a
probability measure `ν` on `E → ℝ` (product σ-algebra) whose marginals are
exactly those of `μ`. Not claimed: simultaneous linearity or continuity of
`ν`-a.e. `ω`, concentration on `WeakDual ℝ E`, or nuclearity;
No Minlos theorem is used for this product-space construction. -/
theorem exists_extendsAlg (μ : CylindricalMeasure E) :
    ∃ ν : Measure (E → ℝ), IsProbabilityMeasure ν ∧ ExtendsAlg ν μ := by
  obtain ⟨ν, hν⟩ := exists_productExtension μ
  exact ⟨ν, inferInstance, extendsAlg_of_isProjectiveLimit μ ν hν⟩

/-- **Unique existence of `ExtendsAlg` on `E → ℝ`.** Every cylindrical measure on
`E` has a unique measure on `E → ℝ` (product σ-algebra) extending its finite
marginals. -/
theorem exists_unique_extendsAlg (μ : CylindricalMeasure E) :
    ∃! ν : Measure (E → ℝ), ExtendsAlg ν μ := by
  obtain ⟨ν, _, hν⟩ := exists_extendsAlg μ
  exact ⟨ν, hν, fun ν' hν' => extendsAlg_unique μ hν' hν⟩

/-! ### Characteristic functional and finite-family almost-everywhere linearity -/

/-- **Characteristic functional of an algebraic extension.** If `ExtendsAlg ν μ`,
then for every `f : E`, `μ.charFn f` equals the Bochner integral
`∫ ω, exp(i ω(f)) dν(ω)` on `E → ℝ`. -/
theorem charFn_eq_integral_of_extendsAlg (μ : CylindricalMeasure E) (ν : Measure (E → ℝ))
    (h : ExtendsAlg ν μ) (f : E) :
    μ.charFn f = ∫ ω : E → ℝ, Complex.exp (Complex.I * ((ω f : ℝ) : ℂ)) ∂ν := by
  unfold charFn
  rw [← h 1 (fun _ => f),
    integral_map (measurable_evalFamily (fun _ : Fin 1 => f)).aemeasurable]
  exact (Complex.continuous_exp.comp (continuous_const.mul
    (Complex.continuous_ofReal.comp (continuous_apply (0 : Fin 1))))).aestronglyMeasurable

omit [AddCommGroup E] [Module ℝ E] in
/-- For any `f : E`, the complex exponential evaluation `ω ↦ exp(i ω(f))` is
measurable on `E → ℝ` (product σ-algebra). -/
theorem measurable_cexp_eval (f : E) :
    Measurable (fun ω : E → ℝ => Complex.exp (Complex.I * ((ω f : ℝ) : ℂ))) :=
  (Complex.continuous_exp.comp (continuous_const.mul
    Complex.continuous_ofReal)).measurable.comp (measurable_pi_apply f)

omit [AddCommGroup E] [Module ℝ E] in
/-- For any `f : E`, the complex exponential evaluation `ω ↦ exp(i ω(f))` is
a.e. strongly measurable on `E → ℝ` (product σ-algebra). -/
theorem aestronglyMeasurable_cexp_eval (ν : Measure (E → ℝ)) (f : E) :
    AEStronglyMeasurable (fun ω : E → ℝ => Complex.exp (Complex.I * ((ω f : ℝ) : ℂ))) ν :=
  (measurable_cexp_eval f).aestronglyMeasurable

omit [AddCommGroup E] [Module ℝ E] in
/-- Pointwise unit-circle norm of the complex exponential evaluation:
`‖exp(i ω(f))‖ = 1`. -/
theorem norm_cexp_eval (ω : E → ℝ) (f : E) :
    ‖Complex.exp (Complex.I * ((ω f : ℝ) : ℂ))‖ = 1 := by
  rw [mul_comm, Complex.norm_exp_ofReal_mul_I]

omit [AddCommGroup E] [Module ℝ E] in
/-- Under any finite measure `ν` on `E → ℝ`, `ω ↦ exp(i ω(f))` is Bochner
integrable. -/
theorem integrable_cexp_eval (ν : Measure (E → ℝ)) [IsFiniteMeasure ν] (f : E) :
    Integrable (fun ω : E → ℝ => Complex.exp (Complex.I * ((ω f : ℝ) : ℂ))) ν :=
  Integrable.of_bound (aestronglyMeasurable_cexp_eval ν f) 1
    (Filter.Eventually.of_forall fun ω => by rw [norm_cexp_eval])

/-- If `ExtendsAlg ν μ` and `ω f = ω g` holds `ν`-almost everywhere, then
`μ.charFn f = μ.charFn g`. -/
theorem charFn_eq_of_ae_eval_eq (μ : CylindricalMeasure E) (ν : Measure (E → ℝ))
    (h : ExtendsAlg ν μ) {f g : E} (hfg : ∀ᵐ ω ∂ν, ω f = ω g) :
    μ.charFn f = μ.charFn g := by
  rw [charFn_eq_integral_of_extendsAlg μ ν h f, charFn_eq_integral_of_extendsAlg μ ν h g]
  refine integral_congr_ae ?_
  filter_upwards [hfg] with ω hω
  rw [hω]

omit [AddCommGroup E] [Module ℝ E] in
/-- For any fixed finite family `f : Fin n → E`, target vector `y : E`, and weights
`c : Fin n → ℝ`, the linearity defect `ω ↦ ω y - ∑ i, c i * ω (f i)` is
measurable for the product σ-algebra on `E → ℝ`. -/
theorem measurable_linearCombination_sub {n : ℕ} (f : Fin n → E) (y : E) (c : Fin n → ℝ) :
    Measurable (fun ω : E → ℝ => ω y - ∑ i, c i * ω (f i)) := by
  refine (measurable_pi_apply y).sub ?_
  refine Finset.measurable_sum Finset.univ fun i _ => ?_
  exact measurable_const.mul (measurable_pi_apply (f i))

/-- **Law of the finite-family linearity defect.** Under any measure `ν` on
`E → ℝ` satisfying `ExtendsAlg ν μ`, and for any fixed finite family
`f : Fin n → E` and scalars `c : Fin n → ℝ`, the push-forward of `ν` under
`ω ↦ ω (∑ i, c i • f i) - ∑ i, c i * ω (f i)` is `Measure.dirac 0`.

Proof: apply `μ.consistent` to `f` and the `1 × n` matrix with row `c` to compare
with the `(n + 1) × n` matrix `M` stacking the `n × n` identity above the row `c`;
composing with the linear functional `w ↦ w n - ∑ i < n, c i * w i` annihilates
`M.mulVec v` identically. -/
theorem map_linearCombination_sub_eq_dirac_zero (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) {n : ℕ} (f : Fin n → E) (c : Fin n → ℝ) :
    ν.map (fun ω : E → ℝ => ω (∑ i, c i • f i) - ∑ i, c i * ω (f i)) = Measure.dirac 0 := by
  classical
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  let g : Fin (n + 1) → E := Fin.snoc f (∑ i, c i • f i)
  let M : Matrix (Fin (n + 1)) (Fin n) ℝ :=
    Matrix.of (Fin.snoc (fun j i : Fin n => if j = i then (1 : ℝ) else 0) c)
  have hM : (fun j : Fin (n + 1) => ∑ i : Fin n, M j i • f i) = g := by
    funext j
    refine Fin.lastCases ?_ ?_ j
    · simp [g, M, Matrix.of_apply]
    · intro k
      simp [g, M, Matrix.of_apply, ite_smul, one_smul, zero_smul, Finset.sum_ite_eq,
        Finset.mem_univ]
  have hcons := μ.consistent f M
  rw [hM] at hcons
  let L : (Fin (n + 1) → ℝ) → ℝ :=
    fun w => w (Fin.last n) - ∑ i : Fin n, c i * w (Fin.castSucc i)
  have hL : Measurable L := by
    refine (measurable_pi_apply (Fin.last n)).sub ?_
    refine Finset.measurable_sum Finset.univ fun i _ => ?_
    exact measurable_const.mul (measurable_pi_apply (Fin.castSucc i))
  have hmap := congrArg (fun m : Measure (Fin (n + 1) → ℝ) => m.map L)
    ((h (n + 1) g).trans hcons)
  simp only at hmap
  rw [Measure.map_map hL (measurable_evalFamily g),
    Measure.map_map hL (measurable_mulVec M)] at hmap
  have hcomp1 : (L ∘ fun (ω : E → ℝ) (i : Fin (n + 1)) => ω (g i)) =
      fun ω : E → ℝ => ω (∑ i, c i • f i) - ∑ i, c i * ω (f i) := by
    funext ω
    simp [L, g]
  have hcomp2 : (L ∘ fun v : Fin n → ℝ => M.mulVec v) = fun _ : Fin n → ℝ => (0 : ℝ) := by
    funext v
    simp [L, M, Matrix.mulVec, dotProduct, Matrix.of_apply, ite_mul, one_mul, zero_mul,
      Finset.sum_ite_eq, Finset.mem_univ]
  rw [hcomp1, hcomp2, Measure.map_const, measure_univ, one_smul] at hmap
  exact hmap

/-- **Finite-family almost-everywhere linearity.** For any fixed finite family
`f : Fin n → E` and scalars `c : Fin n → ℝ`, if `ExtendsAlg ν μ`, then
`ω (∑ i, c i • f i) = ∑ i, c i * ω (f i)` for `ν`-almost every `ω : E → ℝ`.

Note on scope (non-claim (b)): the null set may depend on `(f, c)`. When `E` is
uncountable, this does NOT imply that `ν` concentrates on the subspace of linear
functions `E → ℝ`. -/
theorem ae_eval_linearCombination (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) {n : ℕ} (f : Fin n → E) (c : Fin n → ℝ) :
    ∀ᵐ ω ∂ν, ω (∑ i, c i • f i) = ∑ i, c i * ω (f i) := by
  let D : (E → ℝ) → ℝ := fun ω => ω (∑ i, c i • f i) - ∑ i, c i * ω (f i)
  have hD : Measurable D := measurable_linearCombination_sub f (∑ i, c i • f i) c
  have hmap : ν.map D = Measure.dirac 0 := map_linearCombination_sub_eq_dirac_zero μ ν h f c
  have hnull : ν (D ⁻¹' ({0}ᶜ : Set ℝ)) = 0 := by
    rw [← Measure.map_apply hD (measurableSet_singleton (0 : ℝ)).compl, hmap,
      Measure.dirac_apply' 0 (measurableSet_singleton (0 : ℝ)).compl]
    simp
  filter_upwards [ae_iff.mpr hnull] with ω hω
  exact sub_eq_zero.mp (by simpa [D] using hω)

/-- Under any algebraic extension `ExtendsAlg ν μ`, `ω 0 = 0` holds `ν`-almost
everywhere. -/
theorem ae_eval_zero (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) :
    ∀ᵐ ω ∂ν, ω 0 = 0 := by
  simpa using ae_eval_linearCombination μ ν h (Fin.elim0 : Fin 0 → E) (Fin.elim0 : Fin 0 → ℝ)

/-- Under any algebraic extension `ExtendsAlg ν μ` and for any fixed `a : ℝ` and
`x : E`, `ω (a • x) = a * ω x` holds `ν`-almost everywhere. -/
theorem ae_eval_smul (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (a : ℝ) (x : E) :
    ∀ᵐ ω ∂ν, ω (a • x) = a * ω x := by
  simpa using ae_eval_linearCombination μ ν h (fun _ : Fin 1 => x) (fun _ : Fin 1 => a)

/-- Under any algebraic extension `ExtendsAlg ν μ` and for any fixed `x y : E`,
`ω (x + y) = ω x + ω y` holds `ν`-almost everywhere. -/
theorem ae_eval_add (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (x y : E) :
    ∀ᵐ ω ∂ν, ω (x + y) = ω x + ω y := by
  have h2 := ae_eval_linearCombination μ ν h ![x, y] ![(1 : ℝ), 1]
  simpa [Fin.sum_univ_two] using h2

/-- Under any algebraic extension `ExtendsAlg ν μ` and for any fixed `x y : E`,
`ω (x - y) = ω x - ω y` holds `ν`-almost everywhere. -/
theorem ae_eval_sub (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (x y : E) :
    ∀ᵐ ω ∂ν, ω (x - y) = ω x - ω y := by
  filter_upwards [ae_eval_add μ ν h x (-y), ae_eval_smul μ ν h (-1 : ℝ) y] with ω hadd hneg
  rw [sub_eq_add_neg, hadd, ← neg_one_smul ℝ y, hneg]
  ring

/-- Under any algebraic extension `ExtendsAlg ν μ` and for any fixed `x : E`,
`ω (-x) = -ω x` holds `ν`-almost everywhere. -/
theorem ae_eval_neg (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (x : E) :
    ∀ᵐ ω ∂ν, ω (-x) = -ω x := by
  filter_upwards [ae_eval_smul μ ν h (-1 : ℝ) x] with ω hω
  rw [← neg_one_smul ℝ x, hω, neg_one_mul]

/-- Recovering `μ.charFn 0 = 1` directly from any algebraic extension `ExtendsAlg ν μ`
and `ae_eval_zero`. -/
theorem charFn_zero_of_extendsAlg (μ : CylindricalMeasure E) (ν : Measure (E → ℝ))
    (h : ExtendsAlg ν μ) :
    μ.charFn 0 = 1 := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [charFn_eq_integral_of_extendsAlg μ ν h 0]
  have hae : (fun ω : E → ℝ => Complex.exp (Complex.I * ((ω 0 : ℝ) : ℂ))) =ᵐ[ν]
      fun _ : E → ℝ => (1 : ℂ) := by
    filter_upwards [ae_eval_zero μ ν h] with ω hω
    simp [hω]
  rw [integral_congr_ae hae, integral_const, probReal_univ, one_smul]

/-- Under `ExtendsAlg ν μ`, `μ.charFn (a • f) = ∫ ω, exp(i a ω(f)) dν(ω)`. -/
theorem charFn_smul_eq_integral_of_extendsAlg (μ : CylindricalMeasure E) (ν : Measure (E → ℝ))
    (h : ExtendsAlg ν μ) (a : ℝ) (f : E) :
    μ.charFn (a • f) = ∫ ω : E → ℝ, Complex.exp (Complex.I * (((a * ω f : ℝ) : ℂ))) ∂ν := by
  rw [charFn_eq_integral_of_extendsAlg μ ν h (a • f)]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_smul μ ν h a f] with ω hω
  rw [hω]

/-- Under `ExtendsAlg ν μ`, `μ.charFn (f + g) = ∫ ω, exp(i (ω(f) + ω(g))) dν(ω)`. -/
theorem charFn_add_eq_integral_of_extendsAlg (μ : CylindricalMeasure E) (ν : Measure (E → ℝ))
    (h : ExtendsAlg ν μ) (f g : E) :
    μ.charFn (f + g) = ∫ ω : E → ℝ, Complex.exp (Complex.I * (((ω f + ω g : ℝ) : ℂ))) ∂ν := by
  rw [charFn_eq_integral_of_extendsAlg μ ν h (f + g)]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_add μ ν h f g] with ω hω
  rw [hω]

/-- Under `ExtendsAlg ν μ`, `μ.charFn (f - g) = ∫ ω, exp(i (ω(f) - ω(g))) dν(ω)`. -/
theorem charFn_sub_eq_integral_of_extendsAlg (μ : CylindricalMeasure E) (ν : Measure (E → ℝ))
    (h : ExtendsAlg ν μ) (f g : E) :
    μ.charFn (f - g) = ∫ ω : E → ℝ, Complex.exp (Complex.I * (((ω f - ω g : ℝ) : ℂ))) ∂ν := by
  rw [charFn_eq_integral_of_extendsAlg μ ν h (f - g)]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_sub μ ν h f g] with ω hω
  rw [hω]

/-- Under `ExtendsAlg ν μ`, `μ.charFn (∑ i, c i • f i)` equals the integral of
`exp(i ∑ i, c i * ω(f i))` over `E → ℝ`. -/
theorem charFn_linearCombination_eq_integral_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) {n : ℕ} (f : Fin n → E) (c : Fin n → ℝ) :
    μ.charFn (∑ i, c i • f i) =
      ∫ ω : E → ℝ, Complex.exp (Complex.I * (((∑ i, c i * ω (f i) : ℝ) : ℂ))) ∂ν := by
  rw [charFn_eq_integral_of_extendsAlg μ ν h (∑ i, c i • f i)]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_linearCombination μ ν h f c] with ω hω
  rw [hω]

/-- Pointwise conjugation identity for the unit-circle exponential:
`exp(i (-r)) = conj(exp(i r))` for every `r : ℝ`. -/
theorem cexp_I_mul_neg_ofReal (r : ℝ) :
    Complex.exp (Complex.I * ((-r : ℝ) : ℂ)) =
      starRingEnd ℂ (Complex.exp (Complex.I * (r : ℂ))) := by
  rw [← Complex.exp_conj]
  congr 1
  simp

/-- Pointwise difference-to-product identity on the unit circle:
`exp(i (r - s)) = exp(i r) * conj(exp(i s))` for all `r s : ℝ`. -/
theorem cexp_I_mul_sub_ofReal (r s : ℝ) :
    Complex.exp (Complex.I * (((r - s : ℝ) : ℂ))) =
      Complex.exp (Complex.I * (r : ℂ)) *
        starRingEnd ℂ (Complex.exp (Complex.I * (s : ℂ))) := by
  rw [← cexp_I_mul_neg_ofReal s, ← Complex.exp_add]
  congr 1
  push_cast
  ring

/-- Under `ExtendsAlg ν μ`, the difference kernel `μ.charFn (f - g)` factors as the
`L²(ν)` inner product `∫ ω, exp(i ω(f)) * conj(exp(i ω(g))) dν(ω)`. -/
theorem charFn_sub_eq_integral_mul_conj_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f g : E) :
    μ.charFn (f - g) =
      ∫ ω : E → ℝ,
        Complex.exp (Complex.I * ((ω f : ℝ) : ℂ)) *
          starRingEnd ℂ (Complex.exp (Complex.I * ((ω g : ℝ) : ℂ))) ∂ν := by
  rw [charFn_sub_eq_integral_of_extendsAlg μ ν h f g]
  congr 1
  funext ω
  exact cexp_I_mul_sub_ofReal (ω f) (ω g)

/-- **Hermitian symmetry of `charFn`.** For every cylindrical measure `μ` on `E`
and every `f : E`, `μ.charFn (-f) = conj (μ.charFn f)`. -/
theorem charFn_neg (μ : CylindricalMeasure E) (f : E) :
    μ.charFn (-f) = starRingEnd ℂ (μ.charFn f) := by
  obtain ⟨ν, _, hν⟩ := exists_extendsAlg μ
  rw [charFn_eq_integral_of_extendsAlg μ ν hν (-f),
    charFn_eq_integral_of_extendsAlg μ ν hν f]
  have hae : (fun ω : E → ℝ => Complex.exp (Complex.I * ((ω (-f) : ℝ) : ℂ))) =ᵐ[ν]
      fun ω : E → ℝ => starRingEnd ℂ (Complex.exp (Complex.I * ((ω f : ℝ) : ℂ))) := by
    filter_upwards [ae_eval_neg μ ν hν f] with ω hω
    rw [hω, cexp_I_mul_neg_ofReal]
  rw [integral_congr_ae hae]
  exact integral_conj

/-- **Hermitian symmetry of the difference kernel.** For every cylindrical
measure `μ` on `E` and all `f g : E`, `μ.charFn (f - g) = conj (μ.charFn (g - f))`. -/
theorem charFn_sub_symm (μ : CylindricalMeasure E) (f g : E) :
    μ.charFn (f - g) = starRingEnd ℂ (μ.charFn (g - f)) := by
  rw [← neg_sub g f, charFn_neg]

/-- **Uniform unit-disk bound on `charFn`.** For every cylindrical measure `μ`
on `E` and every `f : E`, `‖μ.charFn f‖ ≤ 1`. -/
theorem norm_charFn_le_one (μ : CylindricalMeasure E) (f : E) :
    ‖μ.charFn f‖ ≤ 1 := by
  obtain ⟨ν, hprob, hν⟩ := exists_extendsAlg μ
  rw [charFn_eq_integral_of_extendsAlg μ ν hν f]
  have hle : ‖∫ ω : E → ℝ, Complex.exp (Complex.I * ((ω f : ℝ) : ℂ)) ∂ν‖ ≤
      1 * ν.real Set.univ :=
    norm_integral_le_of_norm_le_const
      (Filter.Eventually.of_forall fun ω : E → ℝ => by rw [norm_cexp_eval])
  simpa [probReal_univ] using hle

/-- **Bochner-Minlos quadratic-form identity under `ExtendsAlg`.** For any finite
family `f : Fin n → E` and complex weights `z : Fin n → ℂ`,
`∑ i, ∑ j, z i * conj(z j) * μ.charFn (f i - f j)` equals the Bochner integral
`∫ ω, ‖∑ i, z i * exp(i ω(f i))‖² dν(ω)`. -/
theorem sum_charFn_sub_eq_integral_norm_sq_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) {n : ℕ} (f : Fin n → E) (z : Fin n → ℂ) :
    ∑ i : Fin n, ∑ j : Fin n, z i * starRingEnd ℂ (z j) * μ.charFn (f i - f j) =
      ∫ ω : E → ℝ,
        ((‖∑ i : Fin n, z i * Complex.exp (Complex.I * ((ω (f i) : ℝ) : ℂ))‖ ^ 2 : ℝ) : ℂ) ∂ν := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  let u : Fin n → (E → ℝ) → ℂ := fun i ω => Complex.exp (Complex.I * ((ω (f i) : ℝ) : ℂ))
  have hint_pair : ∀ i j : Fin n,
      Integrable (fun ω : E → ℝ => z i * starRingEnd ℂ (z j) * (u i ω * starRingEnd ℂ (u j ω))) ν := by
    intro i j
    refine Integrable.of_bound ?_ (‖z i * starRingEnd ℂ (z j)‖) ?_
    · exact ((aestronglyMeasurable_cexp_eval ν (f i)).mul
        (Complex.continuous_conj.comp_aestronglyMeasurable
          (aestronglyMeasurable_cexp_eval ν (f j)))).const_mul (z i * starRingEnd ℂ (z j))
    · refine Filter.Eventually.of_forall fun ω => ?_
      simp [u, norm_cexp_eval]
  have hterm : ∀ i j : Fin n,
      z i * starRingEnd ℂ (z j) * μ.charFn (f i - f j) =
        ∫ ω : E → ℝ, z i * starRingEnd ℂ (z j) * (u i ω * starRingEnd ℂ (u j ω)) ∂ν := by
    intro i j
    rw [charFn_sub_eq_integral_mul_conj_of_extendsAlg μ ν h (f i) (f j)]
    exact (integral_const_mul (z i * starRingEnd ℂ (z j))
      (fun ω : E → ℝ => u i ω * starRingEnd ℂ (u j ω))).symm
  simp_rw [hterm]
  have hsum_inner : ∀ i : Fin n,
      (∑ j : Fin n, ∫ ω : E → ℝ, z i * starRingEnd ℂ (z j) * (u i ω * starRingEnd ℂ (u j ω)) ∂ν) =
        ∫ ω : E → ℝ, ∑ j : Fin n, z i * starRingEnd ℂ (z j) * (u i ω * starRingEnd ℂ (u j ω)) ∂ν := by
    intro i
    exact (integral_finset_sum Finset.univ fun j _ => hint_pair i j).symm
  simp_rw [hsum_inner]
  rw [← integral_finset_sum Finset.univ (fun i _ =>
    integrable_finset_sum Finset.univ fun j _ => hint_pair i j)]
  congr 1
  funext ω
  let S : ℂ := ∑ i : Fin n, z i * u i ω
  have hS : (∑ i : Fin n, ∑ j : Fin n, z i * starRingEnd ℂ (z j) * (u i ω * starRingEnd ℂ (u j ω))) =
      S * starRingEnd ℂ S := by
    dsimp [S]
    rw [map_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [map_mul]
    ring
  rw [hS, Complex.mul_conj, Complex.normSq_eq_norm_sq]

/-- **Positive-definiteness of `charFn` (Bochner-Minlos positivity).** For every
cylindrical measure `μ` on `E`, every finite family `f : Fin n → E`, and all
complex weights `z : Fin n → ℂ`,
`0 ≤ (∑ i, ∑ j, z i * conj(z j) * μ.charFn (f i - f j)).re`. -/
theorem re_sum_charFn_sub_nonneg (μ : CylindricalMeasure E) {n : ℕ}
    (f : Fin n → E) (z : Fin n → ℂ) :
    0 ≤ (∑ i : Fin n, ∑ j : Fin n, z i * starRingEnd ℂ (z j) * μ.charFn (f i - f j)).re := by
  obtain ⟨ν, _, hν⟩ := exists_extendsAlg μ
  rw [sum_charFn_sub_eq_integral_norm_sq_of_extendsAlg μ ν hν f z,
    integral_complex_ofReal, Complex.ofReal_re]
  exact integral_nonneg fun ω => sq_nonneg _

/-- The Bochner-Minlos quadratic form `∑ i, ∑ j, z i * conj(z j) * μ.charFn (f i - f j)`
has zero imaginary part. -/
theorem im_sum_charFn_sub_eq_zero (μ : CylindricalMeasure E) {n : ℕ}
    (f : Fin n → E) (z : Fin n → ℂ) :
    (∑ i : Fin n, ∑ j : Fin n, z i * starRingEnd ℂ (z j) * μ.charFn (f i - f j)).im = 0 := by
  obtain ⟨ν, _, hν⟩ := exists_extendsAlg μ
  rw [sum_charFn_sub_eq_integral_norm_sq_of_extendsAlg μ ν hν f z,
    integral_complex_ofReal, Complex.ofReal_im]

/-! ### Trigonometric modulus bounds and characteristic-functional increments -/

/-- **Chord-length formula on the unit circle:** for every real `t`,
`‖exp(i t) - 1‖ = 2 * |sin(t / 2)|`. -/
theorem norm_cexp_I_mul_ofReal_sub_one_eq (t : ℝ) :
    ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ = 2 * |Real.sin (t / 2)| := by
  rw [Complex.norm_exp_I_mul_ofReal_sub_one, Real.norm_eq_abs, abs_mul,
    abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]

/-- **Linear upper bound on `‖exp(i t) - 1‖`:** for every real `t`,
`‖exp(i t) - 1‖ ≤ |t|`. -/
theorem norm_cexp_I_mul_ofReal_sub_one_le_abs (t : ℝ) :
    ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ ≤ |t| := by
  rw [norm_cexp_I_mul_ofReal_sub_one_eq]
  have hsin : |Real.sin (t / 2)| ≤ |t / 2| := Real.abs_sin_le_abs
  rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)] at hsin
  linarith

/-- **Uniform diameter bound on `‖exp(i t) - 1‖`:** for every real `t`,
`‖exp(i t) - 1‖ ≤ 2`. -/
theorem norm_cexp_I_mul_ofReal_sub_one_le_two (t : ℝ) :
    ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ ≤ 2 := by
  rw [norm_cexp_I_mul_ofReal_sub_one_eq]
  have hsin : |Real.sin (t / 2)| ≤ 1 := Real.abs_sin_le_one (t / 2)
  linarith

/-- **Truncated modulus bound on `‖exp(i t) - 1‖`:** for every real `t`,
`‖exp(i t) - 1‖ ≤ min 2 |t|`. This bounded envelope is integrable with respect
to every probability measure regardless of tail decay. -/
theorem norm_cexp_I_mul_ofReal_sub_one_le_min (t : ℝ) :
    ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ ≤ min 2 |t| :=
  le_min (norm_cexp_I_mul_ofReal_sub_one_le_two t) (norm_cexp_I_mul_ofReal_sub_one_le_abs t)

/-- **Translation invariance of the chord distance on the unit circle:** for all
`a b : ℝ`, `‖exp(i a) - exp(i b)‖ = ‖exp(i (a - b)) - 1‖`. -/
theorem norm_cexp_I_mul_ofReal_sub_eq (a b : ℝ) :
    ‖Complex.exp (Complex.I * (a : ℂ)) - Complex.exp (Complex.I * (b : ℂ))‖ =
      ‖Complex.exp (Complex.I * ((a - b : ℝ) : ℂ)) - 1‖ := by
  have hfac : Complex.exp (Complex.I * (a : ℂ)) - Complex.exp (Complex.I * (b : ℂ)) =
      Complex.exp (Complex.I * (b : ℂ)) *
        (Complex.exp (Complex.I * ((a - b : ℝ) : ℂ)) - 1) := by
    rw [mul_sub, mul_one, ← Complex.exp_add]
    congr 2
    push_cast
    ring
  rw [hfac, norm_mul, Complex.norm_exp_I_mul_ofReal, one_mul]

/-- For all `a b : ℝ`, `‖exp(i a) - exp(i b)‖ ≤ |a - b|`. -/
theorem norm_cexp_I_mul_ofReal_sub_le_abs (a b : ℝ) :
    ‖Complex.exp (Complex.I * (a : ℂ)) - Complex.exp (Complex.I * (b : ℂ))‖ ≤ |a - b| := by
  rw [norm_cexp_I_mul_ofReal_sub_eq]
  exact norm_cexp_I_mul_ofReal_sub_one_le_abs (a - b)

/-- For all `a b : ℝ`, `‖exp(i a) - exp(i b)‖ ≤ 2`. -/
theorem norm_cexp_I_mul_ofReal_sub_le_two (a b : ℝ) :
    ‖Complex.exp (Complex.I * (a : ℂ)) - Complex.exp (Complex.I * (b : ℂ))‖ ≤ 2 := by
  rw [norm_cexp_I_mul_ofReal_sub_eq]
  exact norm_cexp_I_mul_ofReal_sub_one_le_two (a - b)

/-- For all `a b : ℝ`, `‖exp(i a) - exp(i b)‖ ≤ min 2 |a - b|`. -/
theorem norm_cexp_I_mul_ofReal_sub_le_min (a b : ℝ) :
    ‖Complex.exp (Complex.I * (a : ℂ)) - Complex.exp (Complex.I * (b : ℂ))‖ ≤ min 2 |a - b| := by
  rw [norm_cexp_I_mul_ofReal_sub_eq]
  exact norm_cexp_I_mul_ofReal_sub_one_le_min (a - b)

/-- **Antipodal tightness control at `t = π` (HB 759):** `‖exp(i π) - 1‖ = 2`,
attaining the uniform diameter upper bound `norm_cexp_I_mul_ofReal_sub_one_le_two`. -/
theorem norm_cexp_I_mul_ofReal_sub_one_pi :
    ‖Complex.exp (Complex.I * (Real.pi : ℂ)) - 1‖ = 2 := by
  rw [norm_cexp_I_mul_ofReal_sub_one_eq, Real.sin_pi_div_two]
  norm_num

/-- **Periodicity control at `t = 2π` (HB 759):** `‖exp(i · 2π) - 1‖ = 0`,
demonstrating that the linear upper bound `|t|` is not an equality for large `|t|`. -/
theorem norm_cexp_I_mul_ofReal_sub_one_two_pi :
    ‖Complex.exp (Complex.I * ((2 * Real.pi : ℝ) : ℂ)) - 1‖ = 0 := by
  rw [norm_cexp_I_mul_ofReal_sub_one_eq]
  have hpi : (2 * Real.pi) / 2 = Real.pi := by ring
  rw [hpi, Real.sin_pi]
  norm_num

/-- **Strictness of the truncated bound at `t = π` (HB 759):**
`‖exp(i π) - 1‖ = 2 < |π|`, so the truncation `min 2 |t|` is strictly sharper
than the unclipped linear bound `|t|` outside `[-2, 2]`. -/
theorem norm_cexp_I_mul_ofReal_sub_one_lt_abs_at_pi :
    ‖Complex.exp (Complex.I * (Real.pi : ℂ)) - 1‖ < |Real.pi| := by
  rw [norm_cexp_I_mul_ofReal_sub_one_pi, abs_of_pos Real.pi_pos]
  have hlt : 1 < Real.pi / 2 := by
    simpa [Real.sin_pi_div_two] using Real.sin_lt Real.pi_div_two_pos
  linarith

/-- **Integral representation of characteristic-functional increments under `ExtendsAlg`:**
for any `f g : E`, `μ.charFn f - μ.charFn g = ∫ ω, (exp(i ω f) - exp(i ω g)) dν(ω)`. -/
theorem charFn_sub_charFn_eq_integral_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f g : E) :
    μ.charFn f - μ.charFn g =
      ∫ ω : E → ℝ,
        (Complex.exp (Complex.I * ((ω f : ℝ) : ℂ)) -
          Complex.exp (Complex.I * ((ω g : ℝ) : ℂ))) ∂ν := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [charFn_eq_integral_of_extendsAlg μ ν h f,
    charFn_eq_integral_of_extendsAlg μ ν h g,
    ← integral_sub (integrable_cexp_eval ν f) (integrable_cexp_eval ν g)]

/-- The chord-distance integrand `ω ↦ ‖exp(i ω f) - 1‖` is integrable under every
probability measure `ν` on `E → ℝ`. -/
theorem integrable_norm_cexp_eval_sub_one (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν] (f : E) :
    Integrable (fun ω : E → ℝ => ‖Complex.exp (Complex.I * ((ω f : ℝ) : ℂ)) - 1‖) ν :=
  ((integrable_cexp_eval ν f).sub (integrable_const 1)).norm

/-- **Exact chord-integral bound on `‖μ.charFn f - μ.charFn g‖` under `ExtendsAlg`:**
`‖μ.charFn f - μ.charFn g‖ ≤ ∫ ω, ‖exp(i ω(f - g)) - 1‖ dν(ω)`. -/
theorem norm_charFn_sub_charFn_le_integral_norm_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f g : E) :
    ‖μ.charFn f - μ.charFn g‖ ≤
      ∫ ω : E → ℝ, ‖Complex.exp (Complex.I * ((ω (f - g) : ℝ) : ℂ)) - 1‖ ∂ν := by
  rw [charFn_sub_charFn_eq_integral_of_extendsAlg μ ν h f g]
  refine (norm_integral_le_integral_norm _).trans (le_of_eq ?_)
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_sub μ ν h f g] with ω hω
  rw [norm_cexp_I_mul_ofReal_sub_eq, hω]

/-- The truncated absolute-value evaluation `ω ↦ min 2 |ω f|` is measurable on `E → ℝ`. -/
theorem measurable_min_two_abs_eval (f : E) :
    Measurable (fun ω : E → ℝ => min (2 : ℝ) |ω f|) :=
  measurable_const.min (continuous_abs.measurable.comp (measurable_pi_apply f))

/-- The truncated absolute-value evaluation `ω ↦ min 2 |ω f|` is integrable under
every probability measure `ν` on `E → ℝ`, with no moment assumptions on `ω f`. -/
theorem integrable_min_two_abs_eval (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν] (f : E) :
    Integrable (fun ω : E → ℝ => min (2 : ℝ) |ω f|) ν := by
  refine Integrable.of_bound (measurable_min_two_abs_eval f).aestronglyMeasurable 2 ?_
  refine Filter.Eventually.of_forall fun ω => ?_
  have hnonneg : 0 ≤ min (2 : ℝ) |ω f| := le_min (by norm_num) (abs_nonneg _)
  rw [Real.norm_eq_abs, abs_of_nonneg hnonneg]
  exact min_le_left 2 |ω f|

/-- **Unconditional truncated-moment increment bound for `charFn` under `ExtendsAlg`:**
for every `f g : E`, `‖μ.charFn f - μ.charFn g‖ ≤ ∫ ω, min 2 |ω(f - g)| dν(ω)`.
Valid for all cylindrical measures without first-moment hypotheses. -/
theorem norm_charFn_sub_charFn_le_integral_min_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f g : E) :
    ‖μ.charFn f - μ.charFn g‖ ≤ ∫ ω : E → ℝ, min (2 : ℝ) |ω (f - g)| ∂ν := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  refine (norm_charFn_sub_charFn_le_integral_norm_of_extendsAlg μ ν h f g).trans ?_
  exact integral_mono (integrable_norm_cexp_eval_sub_one ν (f - g))
    (integrable_min_two_abs_eval ν (f - g))
    (fun ω => norm_cexp_I_mul_ofReal_sub_one_le_min (ω (f - g)))

/-- **Unconditional truncated-moment bound at the origin:** for every `f : E`,
`‖μ.charFn f - 1‖ ≤ ∫ ω, min 2 |ω f| dν(ω)`. -/
theorem norm_charFn_sub_one_le_integral_min_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E) :
    ‖μ.charFn f - 1‖ ≤ ∫ ω : E → ℝ, min (2 : ℝ) |ω f| ∂ν := by
  have h0 : (1 : ℂ) = μ.charFn 0 := (μ.charFn_zero).symm
  rw [h0]
  simpa [sub_zero] using norm_charFn_sub_charFn_le_integral_min_of_extendsAlg μ ν h f 0

/-- **First-moment increment bound for `charFn` under `ExtendsAlg`:** whenever
`ω ↦ ω(f - g)` is `ν`-integrable, `‖μ.charFn f - μ.charFn g‖ ≤ ∫ ω, |ω(f - g)| dν(ω)`. -/
theorem norm_charFn_sub_charFn_le_integral_abs_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f g : E)
    (hint : Integrable (fun ω : E → ℝ => ω (f - g)) ν) :
    ‖μ.charFn f - μ.charFn g‖ ≤ ∫ ω : E → ℝ, |ω (f - g)| ∂ν := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  refine (norm_charFn_sub_charFn_le_integral_norm_of_extendsAlg μ ν h f g).trans ?_
  exact integral_mono (integrable_norm_cexp_eval_sub_one ν (f - g)) hint.abs
    (fun ω => norm_cexp_I_mul_ofReal_sub_one_le_abs (ω (f - g)))

/-- **First-moment bound at the origin:** whenever `ω ↦ ω f` is `ν`-integrable,
`‖μ.charFn f - 1‖ ≤ ∫ ω, |ω f| dν(ω)`. -/
theorem norm_charFn_sub_one_le_integral_abs_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E)
    (hint : Integrable (fun ω : E → ℝ => ω f) ν) :
    ‖μ.charFn f - 1‖ ≤ ∫ ω : E → ℝ, |ω f| ∂ν := by
  have h0 : (1 : ℂ) = μ.charFn 0 := (μ.charFn_zero).symm
  rw [h0]
  simpa [sub_zero] using norm_charFn_sub_charFn_le_integral_abs_of_extendsAlg μ ν h f 0
    (by simpa [sub_zero] using hint)

/-- **Uniform increment bound on `charFn`:** for every cylindrical measure `μ`
and all `f g : E`, `‖μ.charFn f - μ.charFn g‖ ≤ 2`. -/
theorem norm_charFn_sub_charFn_le_two (μ : CylindricalMeasure E) (f g : E) :
    ‖μ.charFn f - μ.charFn g‖ ≤ 2 := by
  calc
    ‖μ.charFn f - μ.charFn g‖ ≤ ‖μ.charFn f‖ + ‖μ.charFn g‖ := norm_sub_le _ _
    _ ≤ 1 + 1 := add_le_add (norm_charFn_le_one μ f) (norm_charFn_le_one μ g)
    _ = 2 := by norm_num

/-- For every cylindrical measure `μ` and every `f : E`, `‖μ.charFn f - 1‖ ≤ 2`. -/
theorem norm_charFn_sub_one_le_two (μ : CylindricalMeasure E) (f : E) :
    ‖μ.charFn f - 1‖ ≤ 2 := by
  have h0 : (1 : ℂ) = μ.charFn 0 := (μ.charFn_zero).symm
  rw [h0]
  exact norm_charFn_sub_charFn_le_two μ f 0

/-- The Dirac cylindrical measure at `0` has constant characteristic functional `1`. -/
theorem diracZero_charFn (f : E) : (diracZero : CylindricalMeasure E).charFn f = 1 := by
  unfold CylindricalMeasure.charFn CylindricalMeasure.diracZero
  simp only
  rw [integral_dirac]
  simp

/-! ### Sazonov real-part identities and quadratic characteristic-functional bounds -/

/-- The real part of `exp(i t)` on the unit circle is `cos t`. -/
theorem re_cexp_I_mul_ofReal (t : ℝ) :
    (Complex.exp (Complex.I * (t : ℂ))).re = Real.cos t := by
  rw [mul_comm, Complex.exp_ofReal_mul_I_re]

/-- The imaginary part of `exp(i t)` on the unit circle is `sin t`. -/
theorem im_cexp_I_mul_ofReal (t : ℝ) :
    (Complex.exp (Complex.I * (t : ℂ))).im = Real.sin t := by
  rw [mul_comm, Complex.exp_ofReal_mul_I_im]

/-- Squared chord length on the unit circle:
`‖exp(i t) - 1‖² = 4 * sin(t / 2)²`. -/
theorem norm_cexp_I_mul_ofReal_sub_one_sq (t : ℝ) :
    ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ ^ 2 = 4 * Real.sin (t / 2) ^ 2 := by
  rw [norm_cexp_I_mul_ofReal_sub_one_eq, mul_pow, sq_abs]
  ring

/-- Squared chord length in terms of `1 - cos t`:
`‖exp(i t) - 1‖² = 2 * (1 - cos t)`. -/
theorem norm_cexp_I_mul_ofReal_sub_one_sq_eq_two_mul_one_sub_cos (t : ℝ) :
    ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ ^ 2 = 2 * (1 - Real.cos t) := by
  rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
  simp only [Complex.sub_re, Complex.one_re, Complex.sub_im, Complex.one_im,
    re_cexp_I_mul_ofReal, im_cexp_I_mul_ofReal]
  have hcs := Real.cos_sq_add_sin_sq t
  have hid : (Real.cos t - 1) * (Real.cos t - 1) + Real.sin t * Real.sin t =
      (Real.cos t ^ 2 + Real.sin t ^ 2) + 1 - 2 * Real.cos t := by ring
  linarith

/-- Half-angle identity for `1 - cos t`: `1 - cos t = 2 * sin(t / 2)²`. -/
theorem one_sub_cos_eq_two_mul_sin_half_sq (t : ℝ) :
    1 - Real.cos t = 2 * Real.sin (t / 2) ^ 2 := by
  have h1 := norm_cexp_I_mul_ofReal_sub_one_sq t
  have h2 := norm_cexp_I_mul_ofReal_sub_one_sq_eq_two_mul_one_sub_cos t
  linarith

/-- Real-part sag on the unit circle: `1 - Re(exp(i t)) = 1 - cos t`. -/
theorem one_sub_re_cexp_I_mul_ofReal_eq_one_sub_cos (t : ℝ) :
    1 - (Complex.exp (Complex.I * (t : ℂ))).re = 1 - Real.cos t := by
  rw [re_cexp_I_mul_ofReal]

/-- Real-part sag in half-angle form: `1 - Re(exp(i t)) = 2 * sin(t / 2)²`. -/
theorem one_sub_re_cexp_I_mul_ofReal_eq_two_mul_sin_half_sq (t : ℝ) :
    1 - (Complex.exp (Complex.I * (t : ℂ))).re = 2 * Real.sin (t / 2) ^ 2 := by
  rw [re_cexp_I_mul_ofReal, one_sub_cos_eq_two_mul_sin_half_sq]

/-- Exact relation between real-part sag and squared chord length:
`1 - Re(exp(i t)) = ‖exp(i t) - 1‖² / 2`. -/
theorem one_sub_re_cexp_I_mul_ofReal_eq_half_norm_sub_one_sq (t : ℝ) :
    1 - (Complex.exp (Complex.I * (t : ℂ))).re =
      ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ ^ 2 / 2 := by
  rw [re_cexp_I_mul_ofReal, norm_cexp_I_mul_ofReal_sub_one_sq_eq_two_mul_one_sub_cos]
  ring

/-- Nonnegativity of the real-part sag: `0 ≤ 1 - Re(exp(i t))`. -/
theorem one_sub_re_cexp_I_mul_ofReal_nonneg (t : ℝ) :
    0 ≤ 1 - (Complex.exp (Complex.I * (t : ℂ))).re := by
  rw [one_sub_re_cexp_I_mul_ofReal_eq_two_mul_sin_half_sq]
  positivity

/-- Uniform diameter bound on the real-part sag: `1 - Re(exp(i t)) ≤ 2`. -/
theorem one_sub_re_cexp_I_mul_ofReal_le_two (t : ℝ) :
    1 - (Complex.exp (Complex.I * (t : ℂ))).re ≤ 2 := by
  rw [one_sub_re_cexp_I_mul_ofReal_eq_two_mul_sin_half_sq]
  linarith [Real.sin_sq_le_one (t / 2)]

/-- **Quadratic Sazonov bound on the real-part sag:** for every real `t`,
`1 - Re(exp(i t)) ≤ t² / 2`. -/
theorem one_sub_re_cexp_I_mul_ofReal_le_half_sq (t : ℝ) :
    1 - (Complex.exp (Complex.I * (t : ℂ))).re ≤ t ^ 2 / 2 := by
  rw [one_sub_re_cexp_I_mul_ofReal_eq_half_norm_sub_one_sq]
  have hle : ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ ≤ |t| :=
    norm_cexp_I_mul_ofReal_sub_one_le_abs t
  have hsq : ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ ^ 2 ≤ t ^ 2 := by
    have hmul := mul_self_le_mul_self (norm_nonneg _) hle
    nlinarith [sq_abs t]
  linarith

/-- **Truncated quadratic Sazonov bound on the real-part sag:** for every real `t`,
`1 - Re(exp(i t)) ≤ min 2 (t² / 2)`. -/
theorem one_sub_re_cexp_I_mul_ofReal_le_min (t : ℝ) :
    1 - (Complex.exp (Complex.I * (t : ℂ))).re ≤ min 2 (t ^ 2 / 2) :=
  le_min (one_sub_re_cexp_I_mul_ofReal_le_two t) (one_sub_re_cexp_I_mul_ofReal_le_half_sq t)

/-- Quadratic upper bound on `1 - cos t`: `1 - cos t ≤ t² / 2`. -/
theorem one_sub_cos_le_half_sq (t : ℝ) : 1 - Real.cos t ≤ t ^ 2 / 2 := by
  simpa [re_cexp_I_mul_ofReal] using one_sub_re_cexp_I_mul_ofReal_le_half_sq t

/-- Truncated quadratic upper bound on `1 - cos t`: `1 - cos t ≤ min 2 (t² / 2)`. -/
theorem one_sub_cos_le_min (t : ℝ) : 1 - Real.cos t ≤ min 2 (t ^ 2 / 2) := by
  simpa [re_cexp_I_mul_ofReal] using one_sub_re_cexp_I_mul_ofReal_le_min t

/-- At `t = 0`, `1 - Re(exp(i · 0)) = 0`. -/
theorem one_sub_re_cexp_I_mul_ofReal_zero :
    1 - (Complex.exp (Complex.I * ((0 : ℝ) : ℂ))).re = 0 := by
  rw [re_cexp_I_mul_ofReal, Real.cos_zero, sub_self]

/-- At `t = π`, `1 - Re(exp(i π)) = 2`, attaining the uniform upper bound `2`. -/
theorem one_sub_re_cexp_I_mul_ofReal_pi :
    1 - (Complex.exp (Complex.I * (Real.pi : ℂ))).re = 2 := by
  rw [re_cexp_I_mul_ofReal, Real.cos_pi]
  norm_num

/-- At `t = 2π`, `1 - Re(exp(i · 2π)) = 0`. -/
theorem one_sub_re_cexp_I_mul_ofReal_two_pi :
    1 - (Complex.exp (Complex.I * ((2 * Real.pi : ℝ) : ℂ))).re = 0 := by
  rw [re_cexp_I_mul_ofReal, Real.cos_two_pi, sub_self]

/-- **Quadratic overshoot control at `t = 2π` (HB 760):**
`1 - Re(exp(i · 2π)) = 0 < (2π)² / 2`, confirming that the unclipped quadratic
bound `t² / 2` strictly overshoots at large `|t|` while `min 2 (t² / 2)` remains
uniformly bounded by `2`. -/
theorem one_sub_re_cexp_I_mul_ofReal_lt_half_sq_at_two_pi :
    1 - (Complex.exp (Complex.I * ((2 * Real.pi : ℝ) : ℂ))).re < (2 * Real.pi) ^ 2 / 2 := by
  rw [one_sub_re_cexp_I_mul_ofReal_two_pi]
  have hpi : 0 < Real.pi := Real.pi_pos
  positivity

/-- The real-part evaluation `ω ↦ Re(exp(i ω f))` is integrable under every
probability measure `ν` on `E → ℝ`. -/
theorem integrable_re_cexp_eval (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν] (f : E) :
    Integrable (fun ω : E → ℝ => (Complex.exp (Complex.I * ((ω f : ℝ) : ℂ))).re) ν :=
  Complex.reCLM.integrable_comp (integrable_cexp_eval ν f)

/-- The real-part sag evaluation `ω ↦ 1 - Re(exp(i ω f))` is integrable under
every probability measure `ν` on `E → ℝ`. -/
theorem integrable_one_sub_re_cexp_eval (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν] (f : E) :
    Integrable (fun ω : E → ℝ => 1 - (Complex.exp (Complex.I * ((ω f : ℝ) : ℂ))).re) ν :=
  (integrable_const 1).sub (integrable_re_cexp_eval ν f)

/-- Under `ExtendsAlg ν μ`, `(μ.charFn f).re = ∫ ω, Re(exp(i ω f)) dν(ω)`. -/
theorem re_charFn_eq_integral_re_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E) :
    (μ.charFn f).re =
      ∫ ω : E → ℝ, (Complex.exp (Complex.I * ((ω f : ℝ) : ℂ))).re ∂ν := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [charFn_eq_integral_of_extendsAlg μ ν h f]
  exact (Complex.reCLM.integral_comp_comm (integrable_cexp_eval ν f)).symm

/-- **Cosine integral representation of `(μ.charFn f).re` under `ExtendsAlg`:**
`(μ.charFn f).re = ∫ ω, cos(ω f) dν(ω)`. -/
theorem re_charFn_eq_integral_cos_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E) :
    (μ.charFn f).re = ∫ ω : E → ℝ, Real.cos (ω f) ∂ν := by
  rw [re_charFn_eq_integral_re_of_extendsAlg μ ν h f]
  congr 1
  funext ω
  exact re_cexp_I_mul_ofReal (ω f)

/-- **Sine integral representation of `(μ.charFn f).im` under `ExtendsAlg`:**
`(μ.charFn f).im = ∫ ω, sin(ω f) dν(ω)`. -/
theorem im_charFn_eq_integral_sin_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E) :
    (μ.charFn f).im = ∫ ω : E → ℝ, Real.sin (ω f) ∂ν := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [charFn_eq_integral_of_extendsAlg μ ν h f]
  have him := (Complex.imCLM.integral_comp_comm (integrable_cexp_eval ν f)).symm
  refine him.trans ?_
  congr 1
  funext ω
  exact im_cexp_I_mul_ofReal (ω f)

/-- **Integral representation of the real-part sag `1 - (μ.charFn f).re` under `ExtendsAlg`:**
`1 - (μ.charFn f).re = ∫ ω, (1 - Re(exp(i ω f))) dν(ω)`. -/
theorem one_sub_re_charFn_eq_integral_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E) :
    1 - (μ.charFn f).re =
      ∫ ω : E → ℝ, (1 - (Complex.exp (Complex.I * ((ω f : ℝ) : ℂ))).re) ∂ν := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [integral_sub (integrable_const (1 : ℝ)) (integrable_re_cexp_eval ν f),
    integral_const, probReal_univ, smul_eq_mul, mul_one,
    re_charFn_eq_integral_re_of_extendsAlg μ ν h f]

/-- Under `ExtendsAlg ν μ`, `1 - (μ.charFn f).re = ∫ ω, (1 - cos(ω f)) dν(ω)`. -/
theorem one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E) :
    1 - (μ.charFn f).re = ∫ ω : E → ℝ, (1 - Real.cos (ω f)) ∂ν := by
  rw [one_sub_re_charFn_eq_integral_of_extendsAlg μ ν h f]
  congr 1
  funext ω
  exact one_sub_re_cexp_I_mul_ofReal_eq_one_sub_cos (ω f)

/-- Under `ExtendsAlg ν μ`, `1 - (μ.charFn f).re = ∫ ω, 2 * sin(ω f / 2)² dν(ω)`. -/
theorem one_sub_re_charFn_eq_integral_two_mul_sin_half_sq_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E) :
    1 - (μ.charFn f).re = ∫ ω : E → ℝ, (2 * Real.sin (ω f / 2) ^ 2) ∂ν := by
  rw [one_sub_re_charFn_eq_integral_of_extendsAlg μ ν h f]
  congr 1
  funext ω
  exact one_sub_re_cexp_I_mul_ofReal_eq_two_mul_sin_half_sq (ω f)

/-- Under `ExtendsAlg ν μ`,
`∫ ω, ‖exp(i ω f) - 1‖² dν(ω) = 2 * (1 - (μ.charFn f).re)`. -/
theorem integral_norm_cexp_eval_sub_one_sq_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E) :
    (∫ ω : E → ℝ, ‖Complex.exp (Complex.I * ((ω f : ℝ) : ℂ)) - 1‖ ^ 2 ∂ν) =
      2 * (1 - (μ.charFn f).re) := by
  rw [one_sub_re_charFn_eq_integral_of_extendsAlg μ ν h f, ← integral_const_mul]
  congr 1
  funext ω
  rw [one_sub_re_cexp_I_mul_ofReal_eq_half_norm_sub_one_sq]
  ring

/-- For every cylindrical measure `μ` on `E` and every `f : E`, `0 ≤ 1 - (μ.charFn f).re`. -/
theorem one_sub_re_charFn_nonneg (μ : CylindricalMeasure E) (f : E) :
    0 ≤ 1 - (μ.charFn f).re := by
  obtain ⟨ν, _, hν⟩ := exists_extendsAlg μ
  rw [one_sub_re_charFn_eq_integral_of_extendsAlg μ ν hν f]
  exact integral_nonneg fun ω => one_sub_re_cexp_I_mul_ofReal_nonneg (ω f)

/-- For every cylindrical measure `μ` on `E` and every `f : E`, `(μ.charFn f).re ≤ 1`. -/
theorem re_charFn_le_one (μ : CylindricalMeasure E) (f : E) :
    (μ.charFn f).re ≤ 1 := by
  linarith [one_sub_re_charFn_nonneg μ f]

/-- For every cylindrical measure `μ` on `E` and every `f : E`, `1 - (μ.charFn f).re ≤ 2`. -/
theorem one_sub_re_charFn_le_two (μ : CylindricalMeasure E) (f : E) :
    1 - (μ.charFn f).re ≤ 2 := by
  obtain ⟨ν, hprob, hν⟩ := exists_extendsAlg μ
  rw [one_sub_re_charFn_eq_integral_of_extendsAlg μ ν hν f]
  have hle := integral_mono (integrable_one_sub_re_cexp_eval ν f) (integrable_const (2 : ℝ))
    (fun ω => one_sub_re_cexp_I_mul_ofReal_le_two (ω f))
  simpa [integral_const, probReal_univ] using hle

/-- The truncated quadratic evaluation `ω ↦ min 2 ((ω f)² / 2)` is measurable on `E → ℝ`. -/
theorem measurable_min_two_half_sq_eval (f : E) :
    Measurable (fun ω : E → ℝ => min (2 : ℝ) ((ω f) ^ 2 / 2)) :=
  measurable_const.min (((measurable_pi_apply f).pow_const 2).div_const 2)

/-- The truncated quadratic evaluation `ω ↦ min 2 ((ω f)² / 2)` is integrable under
every probability measure `ν` on `E → ℝ`, with no second-moment assumption. -/
theorem integrable_min_two_half_sq_eval (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν] (f : E) :
    Integrable (fun ω : E → ℝ => min (2 : ℝ) ((ω f) ^ 2 / 2)) ν := by
  refine Integrable.of_bound (measurable_min_two_half_sq_eval f).aestronglyMeasurable 2 ?_
  refine Filter.Eventually.of_forall fun ω => ?_
  have hnonneg : 0 ≤ min (2 : ℝ) ((ω f) ^ 2 / 2) := le_min (by norm_num) (by positivity)
  rw [Real.norm_eq_abs, abs_of_nonneg hnonneg]
  exact min_le_left 2 ((ω f) ^ 2 / 2)

/-- **Unconditional truncated quadratic Sazonov bound under `ExtendsAlg`:**
for every `f : E`, `1 - (μ.charFn f).re ≤ ∫ ω, min 2 ((ω f)² / 2) dν(ω)`. -/
theorem one_sub_re_charFn_le_integral_min_sq_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E) :
    1 - (μ.charFn f).re ≤ ∫ ω : E → ℝ, min (2 : ℝ) ((ω f) ^ 2 / 2) ∂ν := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [one_sub_re_charFn_eq_integral_of_extendsAlg μ ν h f]
  exact integral_mono (integrable_one_sub_re_cexp_eval ν f)
    (integrable_min_two_half_sq_eval ν f)
    (fun ω => one_sub_re_cexp_I_mul_ofReal_le_min (ω f))

/-- **Second-moment Sazonov bound on `1 - (μ.charFn f).re` under `ExtendsAlg`:**
whenever `ω ↦ (ω f)²` is `ν`-integrable,
`1 - (μ.charFn f).re ≤ (∫ ω, (ω f)² dν(ω)) / 2`. -/
theorem one_sub_re_charFn_le_integral_half_sq_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E)
    (hint : Integrable (fun ω : E → ℝ => (ω f) ^ 2) ν) :
    1 - (μ.charFn f).re ≤ (∫ ω : E → ℝ, (ω f) ^ 2 ∂ν) / 2 := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [one_sub_re_charFn_eq_integral_of_extendsAlg μ ν h f, ← integral_div]
  exact integral_mono (integrable_one_sub_re_cexp_eval ν f) (hint.div_const 2)
    (fun ω => one_sub_re_cexp_I_mul_ofReal_le_half_sq (ω f))

/-- **Bochner / Lévy increment modulus-squared bound for `charFn`:** for every
cylindrical measure `μ` on `E` and all `f g : E`,
`‖μ.charFn f - μ.charFn g‖² ≤ 2 * (1 - (μ.charFn (f - g)).re)`.
Derived by combining `norm_charFn_sub_charFn_le_integral_norm_of_extendsAlg` with
the probability-measure variance inequality `(∫ X dν)² ≤ ∫ X² dν` applied to
`X(ω) = ‖exp(i ω(f - g)) - 1‖`. -/
theorem norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re (μ : CylindricalMeasure E)
    (f g : E) :
    ‖μ.charFn f - μ.charFn g‖ ^ 2 ≤ 2 * (1 - (μ.charFn (f - g)).re) := by
  obtain ⟨ν, hprob, hν⟩ := exists_extendsAlg μ
  let X : (E → ℝ) → ℝ := fun ω => ‖Complex.exp (Complex.I * ((ω (f - g) : ℝ) : ℂ)) - 1‖
  let m : ℝ := ∫ ω : E → ℝ, X ω ∂ν
  have hX_int : Integrable X ν := integrable_norm_cexp_eval_sub_one ν (f - g)
  have hX2_eq : (fun ω : E → ℝ => X ω ^ 2) =
      fun ω : E → ℝ => 2 * (1 - (Complex.exp (Complex.I * ((ω (f - g) : ℝ) : ℂ))).re) := by
    funext ω
    dsimp [X]
    rw [one_sub_re_cexp_I_mul_ofReal_eq_half_norm_sub_one_sq]
    ring
  have hX2_int : Integrable (fun ω : E → ℝ => X ω ^ 2) ν := by
    rw [hX2_eq]
    exact (integrable_one_sub_re_cexp_eval ν (f - g)).const_mul 2
  have hlin_int : Integrable (fun ω : E → ℝ => 2 * m * X ω - m ^ 2) ν :=
    (hX_int.const_mul (2 * m)).sub (integrable_const (m ^ 2))
  have hpt : ∀ ω : E → ℝ, 2 * m * X ω - m ^ 2 ≤ X ω ^ 2 := fun ω => by
    have hsq : 0 ≤ (X ω - m) ^ 2 := sq_nonneg (X ω - m)
    linarith [show (X ω - m) ^ 2 = X ω ^ 2 - (2 * m * X ω - m ^ 2) by ring]
  have hint_le : (∫ ω : E → ℝ, (2 * m * X ω - m ^ 2) ∂ν) ≤ ∫ ω : E → ℝ, X ω ^ 2 ∂ν :=
    integral_mono hlin_int hX2_int hpt
  have hint_lhs : (∫ ω : E → ℝ, (2 * m * X ω - m ^ 2) ∂ν) = m ^ 2 := by
    rw [integral_sub (hX_int.const_mul (2 * m)) (integrable_const (m ^ 2)),
      integral_const_mul, integral_const, probReal_univ, smul_eq_mul, one_mul]
    change 2 * m * m - m ^ 2 = m ^ 2
    ring
  have hm_sq : m ^ 2 ≤ 2 * (1 - (μ.charFn (f - g)).re) := by
    rw [← integral_norm_cexp_eval_sub_one_sq_of_extendsAlg μ ν hν (f - g), ← hint_lhs]
    exact hint_le
  have hnorm_le_m : ‖μ.charFn f - μ.charFn g‖ ≤ m :=
    norm_charFn_sub_charFn_le_integral_norm_of_extendsAlg μ ν hν f g
  have hnorm_sq_le_m_sq : ‖μ.charFn f - μ.charFn g‖ ^ 2 ≤ m ^ 2 := by
    have hmul := mul_self_le_mul_self (norm_nonneg _) hnorm_le_m
    linarith [show ‖μ.charFn f - μ.charFn g‖ * ‖μ.charFn f - μ.charFn g‖ =
        ‖μ.charFn f - μ.charFn g‖ ^ 2 by ring,
      show m * m = m ^ 2 by ring]
  exact hnorm_sq_le_m_sq.trans hm_sq

/-- At `g = 0`, `‖μ.charFn f - 1‖² ≤ 2 * (1 - (μ.charFn f).re)`. -/
theorem norm_charFn_sub_one_sq_le_two_mul_one_sub_re (μ : CylindricalMeasure E) (f : E) :
    ‖μ.charFn f - 1‖ ^ 2 ≤ 2 * (1 - (μ.charFn f).re) := by
  have h0 : (1 : ℂ) = μ.charFn 0 := (μ.charFn_zero).symm
  rw [h0]
  simpa [sub_zero] using norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re μ f 0

/-- **Unconditional truncated quadratic increment bound on `‖μ.charFn f - μ.charFn g‖²`:**
`‖μ.charFn f - μ.charFn g‖² ≤ 2 * ∫ ω, min 2 ((ω(f - g))² / 2) dν(ω)`. -/
theorem norm_charFn_sub_charFn_sq_le_integral_min_sq_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f g : E) :
    ‖μ.charFn f - μ.charFn g‖ ^ 2 ≤
      2 * ∫ ω : E → ℝ, min (2 : ℝ) ((ω (f - g)) ^ 2 / 2) ∂ν := by
  refine (norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re μ f g).trans ?_
  linarith [one_sub_re_charFn_le_integral_min_sq_of_extendsAlg μ ν h (f - g)]

/-- **Second-moment Sazonov increment bound on `‖μ.charFn f - μ.charFn g‖²`:**
whenever `ω ↦ (ω(f - g))²` is `ν`-integrable,
`‖μ.charFn f - μ.charFn g‖² ≤ ∫ ω, (ω(f - g))² dν(ω)`. -/
theorem norm_charFn_sub_charFn_sq_le_integral_sq_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f g : E)
    (hint : Integrable (fun ω : E → ℝ => (ω (f - g)) ^ 2) ν) :
    ‖μ.charFn f - μ.charFn g‖ ^ 2 ≤ ∫ ω : E → ℝ, (ω (f - g)) ^ 2 ∂ν := by
  refine (norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re μ f g).trans ?_
  linarith [one_sub_re_charFn_le_integral_half_sq_of_extendsAlg μ ν h (f - g) hint]

/-- **Second-moment Sazonov bound at the origin:** whenever `ω ↦ (ω f)²` is
`ν`-integrable, `‖μ.charFn f - 1‖² ≤ ∫ ω, (ω f)² dν(ω)`. -/
theorem norm_charFn_sub_one_sq_le_integral_sq_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f : E)
    (hint : Integrable (fun ω : E → ℝ => (ω f) ^ 2) ν) :
    ‖μ.charFn f - 1‖ ^ 2 ≤ ∫ ω : E → ℝ, (ω f) ^ 2 ∂ν := by
  have h0 : (1 : ℂ) = μ.charFn 0 := (μ.charFn_zero).symm
  rw [h0]
  simpa [sub_zero] using norm_charFn_sub_charFn_sq_le_integral_sq_of_extendsAlg μ ν h f 0
    (by simpa [sub_zero] using hint)

/-! ### Ray-scaled characteristic-functional identities, Sazonov ray bounds, and Bochner–Lévy subadditivity -/

/-- The real part of `μ.charFn` is even: `(μ.charFn (-f)).re = (μ.charFn f).re`. -/
theorem re_charFn_neg_eq (μ : CylindricalMeasure E) (f : E) :
    (μ.charFn (-f)).re = (μ.charFn f).re := by
  rw [charFn_neg, Complex.conj_re]

/-- The imaginary part of `μ.charFn` is odd: `(μ.charFn (-f)).im = -(μ.charFn f).im`. -/
theorem im_charFn_neg_eq (μ : CylindricalMeasure E) (f : E) :
    (μ.charFn (-f)).im = -(μ.charFn f).im := by
  rw [charFn_neg, Complex.conj_im]

/-- The real-part sag `1 - (μ.charFn f).re` is invariant under negation (`f ↦ -f`). -/
theorem one_sub_re_charFn_neg_eq (μ : CylindricalMeasure E) (f : E) :
    1 - (μ.charFn (-f)).re = 1 - (μ.charFn f).re := by
  rw [re_charFn_neg_eq]

/-- Symmetry of `(μ.charFn (f - g)).re` in `f` and `g`. -/
theorem re_charFn_sub_symm (μ : CylindricalMeasure E) (f g : E) :
    (μ.charFn (f - g)).re = (μ.charFn (g - f)).re := by
  rw [charFn_sub_symm, Complex.conj_re]

/-- Symmetry of `1 - (μ.charFn (f - g)).re` in `f` and `g`. -/
theorem one_sub_re_charFn_sub_symm (μ : CylindricalMeasure E) (f g : E) :
    1 - (μ.charFn (f - g)).re = 1 - (μ.charFn (g - f)).re := by
  rw [re_charFn_sub_symm]

/-- Under `ExtendsAlg ν μ`, `(μ.charFn (t • f)).re = ∫ ω, Re(exp(i (t * ω f))) dν(ω)`.
Uses `ae_eval_smul` because raw configurations `ω : E → ℝ` are only almost-everywhere
homogeneous (`exists_nonlinear_matching_zero_one`). -/
theorem re_charFn_smul_eq_integral_re_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    (μ.charFn (t • f)).re =
      ∫ ω : E → ℝ, (Complex.exp (Complex.I * (((t * ω f : ℝ) : ℂ)))).re ∂ν := by
  rw [re_charFn_eq_integral_re_of_extendsAlg μ ν h (t • f)]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_smul μ ν h t f] with ω hω
  rw [hω]

/-- **Ray-scaled cosine integral representation of `(μ.charFn (t • f)).re` under `ExtendsAlg`:**
`(μ.charFn (t • f)).re = ∫ ω, cos(t * ω f) dν(ω)`. -/
theorem re_charFn_smul_eq_integral_cos_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    (μ.charFn (t • f)).re = ∫ ω : E → ℝ, Real.cos (t * ω f) ∂ν := by
  rw [re_charFn_smul_eq_integral_re_of_extendsAlg μ ν h t f]
  congr 1
  funext ω
  exact re_cexp_I_mul_ofReal (t * ω f)

/-- **Ray-scaled sine integral representation of `(μ.charFn (t • f)).im` under `ExtendsAlg`:**
`(μ.charFn (t • f)).im = ∫ ω, sin(t * ω f) dν(ω)`. -/
theorem im_charFn_smul_eq_integral_sin_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    (μ.charFn (t • f)).im = ∫ ω : E → ℝ, Real.sin (t * ω f) ∂ν := by
  rw [im_charFn_eq_integral_sin_of_extendsAlg μ ν h (t • f)]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_smul μ ν h t f] with ω hω
  rw [hω]

/-- **Ray-scaled real-part sag integral representation under `ExtendsAlg`:**
`1 - (μ.charFn (t • f)).re = ∫ ω, (1 - Re(exp(i (t * ω f)))) dν(ω)`. -/
theorem one_sub_re_charFn_smul_eq_integral_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    1 - (μ.charFn (t • f)).re =
      ∫ ω : E → ℝ, (1 - (Complex.exp (Complex.I * (((t * ω f : ℝ) : ℂ)))).re) ∂ν := by
  rw [one_sub_re_charFn_eq_integral_of_extendsAlg μ ν h (t • f)]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_smul μ ν h t f] with ω hω
  rw [hω]

/-- **Ray-scaled cosine-sag integral representation under `ExtendsAlg` (HB 761):**
`1 - (μ.charFn (t • f)).re = ∫ ω, (1 - cos(t * ω f)) dν(ω)`. -/
theorem one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    1 - (μ.charFn (t • f)).re = ∫ ω : E → ℝ, (1 - Real.cos (t * ω f)) ∂ν := by
  rw [one_sub_re_charFn_smul_eq_integral_of_extendsAlg μ ν h t f]
  congr 1
  funext ω
  exact one_sub_re_cexp_I_mul_ofReal_eq_one_sub_cos (t * ω f)

/-- **Ray-scaled half-angle sine integral representation under `ExtendsAlg`:**
`1 - (μ.charFn (t • f)).re = ∫ ω, 2 * sin(t * ω f / 2)² dν(ω)`. -/
theorem one_sub_re_charFn_smul_eq_integral_two_mul_sin_half_sq_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    1 - (μ.charFn (t • f)).re = ∫ ω : E → ℝ, (2 * Real.sin (t * ω f / 2) ^ 2) ∂ν := by
  rw [one_sub_re_charFn_smul_eq_integral_of_extendsAlg μ ν h t f]
  congr 1
  funext ω
  exact one_sub_re_cexp_I_mul_ofReal_eq_two_mul_sin_half_sq (t * ω f)

/-- Under `ExtendsAlg ν μ`,
`∫ ω, ‖exp(i (t * ω f)) - 1‖² dν(ω) = 2 * (1 - (μ.charFn (t • f)).re)`. -/
theorem integral_norm_cexp_smul_eval_sub_one_sq_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    (∫ ω : E → ℝ, ‖Complex.exp (Complex.I * (((t * ω f : ℝ) : ℂ))) - 1‖ ^ 2 ∂ν) =
      2 * (1 - (μ.charFn (t • f)).re) := by
  rw [one_sub_re_charFn_smul_eq_integral_of_extendsAlg μ ν h t f, ← integral_const_mul]
  congr 1
  funext ω
  rw [one_sub_re_cexp_I_mul_ofReal_eq_half_norm_sub_one_sq]
  ring

/-- Evenness of `(μ.charFn (t • f)).re` in the ray scalar `t : ℝ`. -/
theorem re_charFn_neg_smul_eq (μ : CylindricalMeasure E) (t : ℝ) (f : E) :
    (μ.charFn ((-t) • f)).re = (μ.charFn (t • f)).re := by
  rw [neg_smul, re_charFn_neg_eq]

/-- Oddness of `(μ.charFn (t • f)).im` in the ray scalar `t : ℝ`. -/
theorem im_charFn_neg_smul_eq (μ : CylindricalMeasure E) (t : ℝ) (f : E) :
    (μ.charFn ((-t) • f)).im = -(μ.charFn (t • f)).im := by
  rw [neg_smul, im_charFn_neg_eq]

/-- Evenness of `1 - (μ.charFn (t • f)).re` in the ray scalar `t : ℝ`. -/
theorem one_sub_re_charFn_neg_smul_eq (μ : CylindricalMeasure E) (t : ℝ) (f : E) :
    1 - (μ.charFn ((-t) • f)).re = 1 - (μ.charFn (t • f)).re := by
  rw [re_charFn_neg_smul_eq]

/-- Under `ExtendsAlg ν μ`, if `ω ↦ ω f` is `ν`-integrable, then `ω ↦ ω (t • f)` is
`ν`-integrable (via `ae_eval_smul`). -/
theorem integrable_eval_smul_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E)
    (hint : Integrable (fun ω : E → ℝ => ω f) ν) :
    Integrable (fun ω : E → ℝ => ω (t • f)) ν := by
  refine (hint.const_mul t).congr ?_
  filter_upwards [ae_eval_smul μ ν h t f] with ω hω
  exact hω.symm

/-- Under `ExtendsAlg ν μ`, `∫ ω, |ω (t • f)| dν(ω) = |t| * ∫ ω, |ω f| dν(ω)`. -/
theorem integral_abs_eval_smul_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    (∫ ω : E → ℝ, |ω (t • f)| ∂ν) = |t| * ∫ ω : E → ℝ, |ω f| ∂ν := by
  rw [← integral_const_mul]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_smul μ ν h t f] with ω hω
  rw [hω, abs_mul]

/-- Under `ExtendsAlg ν μ`, if `ω ↦ (ω f)²` is `ν`-integrable, then `ω ↦ (ω (t • f))²`
is `ν`-integrable (via `ae_eval_smul`). -/
theorem integrable_sq_eval_smul_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E)
    (hint : Integrable (fun ω : E → ℝ => (ω f) ^ 2) ν) :
    Integrable (fun ω : E → ℝ => (ω (t • f)) ^ 2) ν := by
  refine (hint.const_mul (t ^ 2)).congr ?_
  filter_upwards [ae_eval_smul μ ν h t f] with ω hω
  change t ^ 2 * (ω f) ^ 2 = (ω (t • f)) ^ 2
  rw [hω]
  ring

/-- Under `ExtendsAlg ν μ`, `∫ ω, (ω (t • f))² dν(ω) = t² * ∫ ω, (ω f)² dν(ω)`. -/
theorem integral_sq_eval_smul_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    (∫ ω : E → ℝ, (ω (t • f)) ^ 2 ∂ν) = t ^ 2 * ∫ ω : E → ℝ, (ω f) ^ 2 ∂ν := by
  rw [← integral_const_mul]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_smul μ ν h t f] with ω hω
  change (ω (t • f)) ^ 2 = t ^ 2 * (ω f) ^ 2
  rw [hω]
  ring

/-- **First-moment ray bound at the origin:** whenever `ω ↦ ω f` is `ν`-integrable,
`‖μ.charFn (t • f) - 1‖ ≤ |t| * ∫ ω, |ω f| dν(ω)`. -/
theorem norm_charFn_smul_sub_one_le_integral_abs_of_extendsAlg (μ : CylindricalMeasure E)
    (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E)
    (hint : Integrable (fun ω : E → ℝ => ω f) ν) :
    ‖μ.charFn (t • f) - 1‖ ≤ |t| * ∫ ω : E → ℝ, |ω f| ∂ν := by
  rw [← integral_abs_eval_smul_of_extendsAlg μ ν h t f]
  exact norm_charFn_sub_one_le_integral_abs_of_extendsAlg μ ν h (t • f)
    (integrable_eval_smul_of_extendsAlg μ ν h t f hint)

/-- **First-moment ray increment bound:** whenever `ω ↦ ω f` is `ν`-integrable,
`‖μ.charFn (s • f) - μ.charFn (t • f)‖ ≤ |s - t| * ∫ ω, |ω f| dν(ω)`. -/
theorem norm_charFn_smul_sub_charFn_smul_le_abs_sub_mul_integral_abs_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (s t : ℝ) (f : E)
    (hint : Integrable (fun ω : E → ℝ => ω f) ν) :
    ‖μ.charFn (s • f) - μ.charFn (t • f)‖ ≤ |s - t| * ∫ ω : E → ℝ, |ω f| ∂ν := by
  have hsub : s • f - t • f = (s - t) • f := (sub_smul s t f).symm
  rw [← integral_abs_eval_smul_of_extendsAlg μ ν h (s - t) f, ← hsub]
  exact norm_charFn_sub_charFn_le_integral_abs_of_extendsAlg μ ν h (s • f) (t • f)
    (by rw [hsub]; exact integrable_eval_smul_of_extendsAlg μ ν h (s - t) f hint)

/-- **Second-moment Sazonov ray bound on `1 - (μ.charFn (t • f)).re` (HB 761):**
whenever `ω ↦ (ω f)²` is `ν`-integrable,
`1 - (μ.charFn (t • f)).re ≤ (t² / 2) * ∫ ω, (ω f)² dν(ω)`. -/
theorem one_sub_re_charFn_smul_le_half_sq_mul_integral_sq_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E)
    (hint : Integrable (fun ω : E → ℝ => (ω f) ^ 2) ν) :
    1 - (μ.charFn (t • f)).re ≤ (t ^ 2 / 2) * ∫ ω : E → ℝ, (ω f) ^ 2 ∂ν := by
  have hle := one_sub_re_charFn_le_integral_half_sq_of_extendsAlg μ ν h (t • f)
    (integrable_sq_eval_smul_of_extendsAlg μ ν h t f hint)
  rw [integral_sq_eval_smul_of_extendsAlg μ ν h t f] at hle
  linarith

/-- **Second-moment Sazonov ray bound on `‖μ.charFn (t • f) - 1‖²` (HB 761):**
whenever `ω ↦ (ω f)²` is `ν`-integrable,
`‖μ.charFn (t • f) - 1‖² ≤ t² * ∫ ω, (ω f)² dν(ω)`. -/
theorem norm_charFn_smul_sub_one_sq_le_sq_mul_integral_sq_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E)
    (hint : Integrable (fun ω : E → ℝ => (ω f) ^ 2) ν) :
    ‖μ.charFn (t • f) - 1‖ ^ 2 ≤ t ^ 2 * ∫ ω : E → ℝ, (ω f) ^ 2 ∂ν := by
  rw [← integral_sq_eval_smul_of_extendsAlg μ ν h t f]
  exact norm_charFn_sub_one_sq_le_integral_sq_of_extendsAlg μ ν h (t • f)
    (integrable_sq_eval_smul_of_extendsAlg μ ν h t f hint)

/-- **Ray increment modulus-squared bound for `charFn`:**
`‖μ.charFn (s • f) - μ.charFn (t • f)‖² ≤ 2 * (1 - (μ.charFn ((s - t) • f)).re)`. -/
theorem norm_charFn_smul_sub_charFn_smul_sq_le_two_mul_one_sub_re
    (μ : CylindricalMeasure E) (s t : ℝ) (f : E) :
    ‖μ.charFn (s • f) - μ.charFn (t • f)‖ ^ 2 ≤
      2 * (1 - (μ.charFn ((s - t) • f)).re) := by
  rw [sub_smul]
  exact norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re μ (s • f) (t • f)

/-- **Second-moment Sazonov ray increment bound:** whenever `ω ↦ (ω f)²` is
`ν`-integrable, `‖μ.charFn (s • f) - μ.charFn (t • f)‖² ≤ (s - t)² * ∫ ω, (ω f)² dν(ω)`. -/
theorem norm_charFn_smul_sub_charFn_smul_sq_le_sq_sub_mul_integral_sq_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (s t : ℝ) (f : E)
    (hint : Integrable (fun ω : E → ℝ => (ω f) ^ 2) ν) :
    ‖μ.charFn (s • f) - μ.charFn (t • f)‖ ^ 2 ≤
      (s - t) ^ 2 * ∫ ω : E → ℝ, (ω f) ^ 2 ∂ν := by
  have hsub : s • f - t • f = (s - t) • f := (sub_smul s t f).symm
  rw [← integral_sq_eval_smul_of_extendsAlg μ ν h (s - t) f, ← hsub]
  exact norm_charFn_sub_charFn_sq_le_integral_sq_of_extendsAlg μ ν h (s • f) (t • f)
    (by rw [hsub]; exact integrable_sq_eval_smul_of_extendsAlg μ ν h (s - t) f hint)

/-- Nonnegativity of `1 - cos t` for every `t : ℝ`. -/
theorem one_sub_cos_nonneg (t : ℝ) : 0 ≤ 1 - Real.cos t := by
  simpa [re_cexp_I_mul_ofReal] using one_sub_re_cexp_I_mul_ofReal_nonneg t

/-- **Exact cosine-sag parallelogram identity:** for all `a b : ℝ`,
`(1 - cos(a + b)) + (1 - cos(a - b)) = 2(1 - cos a) + 2(1 - cos b) - 2(1 - cos a)(1 - cos b)`. -/
theorem one_sub_cos_add_add_one_sub_cos_sub_eq (a b : ℝ) :
    (1 - Real.cos (a + b)) + (1 - Real.cos (a - b)) =
      2 * (1 - Real.cos a) + 2 * (1 - Real.cos b) -
        2 * (1 - Real.cos a) * (1 - Real.cos b) := by
  rw [Real.cos_add, Real.cos_sub]
  ring

/-- **Cosine-sag parallelogram inequality:** for all `a b : ℝ`,
`(1 - cos(a + b)) + (1 - cos(a - b)) ≤ 2 * (1 - cos a) + 2 * (1 - cos b)`. -/
theorem one_sub_cos_add_add_one_sub_cos_sub_le (a b : ℝ) :
    (1 - Real.cos (a + b)) + (1 - Real.cos (a - b)) ≤
      2 * (1 - Real.cos a) + 2 * (1 - Real.cos b) := by
  rw [one_sub_cos_add_add_one_sub_cos_sub_eq]
  have ha : 0 ≤ 1 - Real.cos a := one_sub_cos_nonneg a
  have hb : 0 ≤ 1 - Real.cos b := one_sub_cos_nonneg b
  nlinarith

/-- **Subadditivity (quasi-triangle inequality) of `1 - cos`:** for all `a b : ℝ`,
`1 - cos(a + b) ≤ 2 * (1 - cos a) + 2 * (1 - cos b)`. -/
theorem one_sub_cos_add_le (a b : ℝ) :
    1 - Real.cos (a + b) ≤ 2 * (1 - Real.cos a) + 2 * (1 - Real.cos b) := by
  have hle := one_sub_cos_add_add_one_sub_cos_sub_le a b
  have hsub : 0 ≤ 1 - Real.cos (a - b) := one_sub_cos_nonneg (a - b)
  linarith

/-- **Sub-difference inequality for `1 - cos`:** for all `a b : ℝ`,
`1 - cos(a - b) ≤ 2 * (1 - cos a) + 2 * (1 - cos b)`. -/
theorem one_sub_cos_sub_le (a b : ℝ) :
    1 - Real.cos (a - b) ≤ 2 * (1 - Real.cos a) + 2 * (1 - Real.cos b) := by
  have hle := one_sub_cos_add_add_one_sub_cos_sub_le a b
  have hadd : 0 ≤ 1 - Real.cos (a + b) := one_sub_cos_nonneg (a + b)
  linarith

/-- **Dyadic doubling inequality for `1 - cos`:** for every `t : ℝ`,
`1 - cos(2 * t) ≤ 4 * (1 - cos t)`. -/
theorem one_sub_cos_two_mul_le (t : ℝ) :
    1 - Real.cos (2 * t) ≤ 4 * (1 - Real.cos t) := by
  have h2 : 2 * t = t + t := by ring
  rw [h2]
  linarith [one_sub_cos_add_le t t]

/-- The cosine-sag evaluation `ω ↦ 1 - cos(ω f)` is integrable under every
probability measure `ν` on `E → ℝ`. -/
theorem integrable_one_sub_cos_eval (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν] (f : E) :
    Integrable (fun ω : E → ℝ => 1 - Real.cos (ω f)) ν := by
  have heq : (fun ω : E → ℝ => 1 - Real.cos (ω f)) =
      fun ω : E → ℝ => 1 - (Complex.exp (Complex.I * ((ω f : ℝ) : ℂ))).re := by
    funext ω
    exact (one_sub_re_cexp_I_mul_ofReal_eq_one_sub_cos (ω f)).symm
  rw [heq]
  exact integrable_one_sub_re_cexp_eval ν f

/-- Under `ExtendsAlg ν μ`, `1 - (μ.charFn (f + g)).re = ∫ ω, (1 - cos(ω f + ω g)) dν(ω)`. -/
theorem one_sub_re_charFn_add_eq_integral_one_sub_cos_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f g : E) :
    1 - (μ.charFn (f + g)).re = ∫ ω : E → ℝ, (1 - Real.cos (ω f + ω g)) ∂ν := by
  rw [one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg μ ν h (f + g)]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_add μ ν h f g] with ω hω
  rw [hω]

/-- Under `ExtendsAlg ν μ`, `1 - (μ.charFn (f - g)).re = ∫ ω, (1 - cos(ω f - ω g)) dν(ω)`. -/
theorem one_sub_re_charFn_sub_eq_integral_one_sub_cos_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (f g : E) :
    1 - (μ.charFn (f - g)).re = ∫ ω : E → ℝ, (1 - Real.cos (ω f - ω g)) ∂ν := by
  rw [one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg μ ν h (f - g)]
  refine integral_congr_ae ?_
  filter_upwards [ae_eval_sub μ ν h f g] with ω hω
  rw [hω]

/-- **Bochner–Lévy parallelogram inequality for `1 - Re(μ.charFn)`:** for every
cylindrical measure `μ` on `E` and all `f g : E`,
`(1 - (μ.charFn (f + g)).re) + (1 - (μ.charFn (f - g)).re) ≤ 2 * (1 - (μ.charFn f).re) + 2 * (1 - (μ.charFn g).re)`. -/
theorem one_sub_re_charFn_add_add_one_sub_re_charFn_sub_le
    (μ : CylindricalMeasure E) (f g : E) :
    (1 - (μ.charFn (f + g)).re) + (1 - (μ.charFn (f - g)).re) ≤
      2 * (1 - (μ.charFn f).re) + 2 * (1 - (μ.charFn g).re) := by
  obtain ⟨ν, hprob, hν⟩ := exists_extendsAlg μ
  rw [one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg μ ν hν (f + g),
    one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg μ ν hν (f - g),
    one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg μ ν hν f,
    one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg μ ν hν g,
    ← integral_add (integrable_one_sub_cos_eval ν (f + g)) (integrable_one_sub_cos_eval ν (f - g)),
    ← integral_const_mul, ← integral_const_mul,
    ← integral_add ((integrable_one_sub_cos_eval ν f).const_mul 2)
      ((integrable_one_sub_cos_eval ν g).const_mul 2)]
  refine integral_mono_ae
    ((integrable_one_sub_cos_eval ν (f + g)).add (integrable_one_sub_cos_eval ν (f - g)))
    (((integrable_one_sub_cos_eval ν f).const_mul 2).add
      ((integrable_one_sub_cos_eval ν g).const_mul 2))
    ?_
  filter_upwards [ae_eval_add μ ν hν f g, ae_eval_sub μ ν hν f g] with ω hadd hsub
  change (1 - Real.cos (ω (f + g))) + (1 - Real.cos (ω (f - g))) ≤
    2 * (1 - Real.cos (ω f)) + 2 * (1 - Real.cos (ω g))
  rw [hadd, hsub]
  exact one_sub_cos_add_add_one_sub_cos_sub_le (ω f) (ω g)

/-- **Bochner–Lévy subadditivity of `1 - Re(μ.charFn)`:** for every cylindrical
measure `μ` on `E` and all `f g : E`,
`1 - (μ.charFn (f + g)).re ≤ 2 * (1 - (μ.charFn f).re) + 2 * (1 - (μ.charFn g).re)`. -/
theorem one_sub_re_charFn_add_le (μ : CylindricalMeasure E) (f g : E) :
    1 - (μ.charFn (f + g)).re ≤
      2 * (1 - (μ.charFn f).re) + 2 * (1 - (μ.charFn g).re) := by
  have hle := one_sub_re_charFn_add_add_one_sub_re_charFn_sub_le μ f g
  have hsub : 0 ≤ 1 - (μ.charFn (f - g)).re := one_sub_re_charFn_nonneg μ (f - g)
  linarith

/-- **Bochner–Lévy sub-difference inequality for `1 - Re(μ.charFn)`:** for every
cylindrical measure `μ` on `E` and all `f g : E`,
`1 - (μ.charFn (f - g)).re ≤ 2 * (1 - (μ.charFn f).re) + 2 * (1 - (μ.charFn g).re)`. -/
theorem one_sub_re_charFn_sub_le (μ : CylindricalMeasure E) (f g : E) :
    1 - (μ.charFn (f - g)).re ≤
      2 * (1 - (μ.charFn f).re) + 2 * (1 - (μ.charFn g).re) := by
  have hle := one_sub_re_charFn_add_add_one_sub_re_charFn_sub_le μ f g
  have hadd : 0 ≤ 1 - (μ.charFn (f + g)).re := one_sub_re_charFn_nonneg μ (f + g)
  linarith

/-- **Unconditional Bochner–Lévy dyadic doubling inequality for `1 - Re(μ.charFn)`:**
for every cylindrical measure `μ` on `E` and every `f : E`,
`1 - (μ.charFn ((2 : ℝ) • f)).re ≤ 4 * (1 - (μ.charFn f).re)`. -/
theorem one_sub_re_charFn_two_smul_le (μ : CylindricalMeasure E) (f : E) :
    1 - (μ.charFn ((2 : ℝ) • f)).re ≤ 4 * (1 - (μ.charFn f).re) := by
  rw [two_smul]
  linarith [one_sub_re_charFn_add_le μ f f]

/-- **Unconditional two-point increment bound for `charFn` from real-part sags at the origin:**
for every cylindrical measure `μ` on `E` and all `f g : E`,
`‖μ.charFn f - μ.charFn g‖² ≤ 4 * (1 - (μ.charFn f).re) + 4 * (1 - (μ.charFn g).re)`. -/
theorem norm_charFn_sub_charFn_sq_le_four_mul_one_sub_re_add
    (μ : CylindricalMeasure E) (f g : E) :
    ‖μ.charFn f - μ.charFn g‖ ^ 2 ≤
      4 * (1 - (μ.charFn f).re) + 4 * (1 - (μ.charFn g).re) := by
  refine (norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re μ f g).trans ?_
  linarith [one_sub_re_charFn_sub_le μ f g]

/-- **Unconditional dyadic chord bound for `charFn`:** for every cylindrical
measure `μ` on `E` and every `f : E`,
`‖μ.charFn ((2 : ℝ) • f) - 1‖² ≤ 8 * (1 - (μ.charFn f).re)`. -/
theorem norm_charFn_two_smul_sub_one_sq_le_eight_mul_one_sub_re
    (μ : CylindricalMeasure E) (f : E) :
    ‖μ.charFn ((2 : ℝ) • f) - 1‖ ^ 2 ≤ 8 * (1 - (μ.charFn f).re) := by
  refine (norm_charFn_sub_one_sq_le_two_mul_one_sub_re μ ((2 : ℝ) • f)).trans ?_
  linarith [one_sub_re_charFn_two_smul_le μ f]

/-! ### Dyadic power scaling, integer-multiple subadditivity, and Chebyshev–Markov tail bounds (HB 762) -/

/-- **Subadditivity of `|sin|`:** for all `a b : ℝ`,
`|sin(a + b)| ≤ |sin a| + |sin b|`. -/
theorem abs_sin_add_le (a b : ℝ) :
    |Real.sin (a + b)| ≤ |Real.sin a| + |Real.sin b| := by
  rw [Real.sin_add]
  refine (abs_add_le _ _).trans ?_
  rw [abs_mul, abs_mul]
  have ha : |Real.cos a| ≤ 1 := Real.abs_cos_le_one a
  have hb : |Real.cos b| ≤ 1 := Real.abs_cos_le_one b
  nlinarith [abs_nonneg (Real.sin a), abs_nonneg (Real.sin b)]

/-- **Sub-difference inequality for `|sin|`:** for all `a b : ℝ`,
`|sin(a - b)| ≤ |sin a| + |sin b|`. -/
theorem abs_sin_sub_le (a b : ℝ) :
    |Real.sin (a - b)| ≤ |Real.sin a| + |Real.sin b| := by
  rw [sub_eq_add_neg]
  simpa [Real.sin_neg, abs_neg] using abs_sin_add_le a (-b)

/-- **Double-angle subadditivity for `|sin|`:** for every `t : ℝ`,
`|sin(2 * t)| ≤ 2 * |sin t|`. -/
theorem abs_sin_two_mul_le (t : ℝ) :
    |Real.sin (2 * t)| ≤ 2 * |Real.sin t| := by
  have h2 : 2 * t = t + t := by ring
  rw [h2]
  linarith [abs_sin_add_le t t]

/-- **Natural-number multiple subadditivity for `|sin|`:** for every `n : ℕ`
and `t : ℝ`, `|sin((n : ℝ) * t)| ≤ (n : ℝ) * |sin t|`. -/
theorem abs_sin_nat_mul_le (n : ℕ) (t : ℝ) :
    |Real.sin ((n : ℝ) * t)| ≤ (n : ℝ) * |Real.sin t| := by
  induction n with
  | zero =>
    simp
  | succ n ih =>
    push_cast
    rw [add_one_mul]
    refine (abs_sin_add_le ((n : ℝ) * t) t).trans ?_
    linarith

/-- **Squared sine natural-number multiple bound:** for every `n : ℕ` and `t : ℝ`,
`sin((n : ℝ) * t)² ≤ (n : ℝ)² * sin(t)²`. -/
theorem sin_sq_nat_mul_le (n : ℕ) (t : ℝ) :
    Real.sin ((n : ℝ) * t) ^ 2 ≤ (n : ℝ) ^ 2 * Real.sin t ^ 2 := by
  have hle := abs_sin_nat_mul_le n t
  have h0 : 0 ≤ |Real.sin ((n : ℝ) * t)| := abs_nonneg _
  have hsq := mul_self_le_mul_self h0 hle
  nlinarith [sq_abs (Real.sin ((n : ℝ) * t)), sq_abs (Real.sin t)]

/-- **Quadratic natural-number multiple bound for `1 - cos` (HB 762):**
for every `n : ℕ` and `t : ℝ`,
`1 - cos((n : ℝ) * t) ≤ (n : ℝ)² * (1 - cos t)`. -/
theorem one_sub_cos_nat_mul_le (n : ℕ) (t : ℝ) :
    1 - Real.cos ((n : ℝ) * t) ≤ (n : ℝ) ^ 2 * (1 - Real.cos t) := by
  rw [one_sub_cos_eq_two_mul_sin_half_sq, one_sub_cos_eq_two_mul_sin_half_sq]
  have hdiv : (n : ℝ) * t / 2 = (n : ℝ) * (t / 2) := by ring
  rw [hdiv]
  linarith [sin_sq_nat_mul_le n (t / 2)]

/-- **Quadratic integer-multiple bound for `1 - cos` (HB 762):**
for every `k : ℤ` and `t : ℝ`,
`1 - cos((k : ℝ) * t) ≤ (k : ℝ)² * (1 - cos t)`. -/
theorem one_sub_cos_int_mul_le (k : ℤ) (t : ℝ) :
    1 - Real.cos ((k : ℝ) * t) ≤ (k : ℝ) ^ 2 * (1 - Real.cos t) := by
  rcases Int.eq_nat_or_neg k with ⟨n, rfl | rfl⟩
  · simpa using one_sub_cos_nat_mul_le n t
  · push_cast
    rw [neg_mul, Real.cos_neg, neg_sq]
    exact one_sub_cos_nat_mul_le n t

/-- **Dyadic power scaling bound for `1 - cos` (HB 762):**
for every `n : ℕ` and `t : ℝ`,
`1 - cos((2 : ℝ)^n * t) ≤ (4 : ℝ)^n * (1 - cos t)`. -/
theorem one_sub_cos_two_pow_mul_le (n : ℕ) (t : ℝ) :
    1 - Real.cos ((2 : ℝ) ^ n * t) ≤ (4 : ℝ) ^ n * (1 - Real.cos t) := by
  induction n generalizing t with
  | zero =>
    simp
  | succ n ih =>
    rw [pow_succ, pow_succ, mul_assoc]
    refine (ih (2 * t)).trans ?_
    have h2 := one_sub_cos_two_mul_le t
    have h4 : (0 : ℝ) ≤ (4 : ℝ) ^ n := by positivity
    nlinarith

/-- **Exact quadratic polynomial recurrence for `1 - cos(2 * t)`:**
`1 - cos(2 * t) = 4 * (1 - cos t) - 2 * (1 - cos t)²`. -/
theorem one_sub_cos_two_mul_eq (t : ℝ) :
    1 - Real.cos (2 * t) = 4 * (1 - Real.cos t) - 2 * (1 - Real.cos t) ^ 2 := by
  rw [Real.cos_two_mul]
  ring

/-- **Pointwise natural-number chord subadditivity on the unit circle:**
for every `n : ℕ` and `t : ℝ`,
`‖exp(i ((n : ℝ) * t)) - 1‖ ≤ (n : ℝ) * ‖exp(i t) - 1‖`. -/
theorem norm_cexp_I_mul_ofReal_nat_mul_sub_one_le (n : ℕ) (t : ℝ) :
    ‖Complex.exp (Complex.I * (((n : ℝ) * t : ℝ) : ℂ)) - 1‖ ≤
      (n : ℝ) * ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ := by
  rw [norm_cexp_I_mul_ofReal_sub_one_eq, norm_cexp_I_mul_ofReal_sub_one_eq]
  have hdiv : (n : ℝ) * t / 2 = (n : ℝ) * (t / 2) := by ring
  rw [hdiv]
  linarith [abs_sin_nat_mul_le n (t / 2)]

/-- **Pointwise squared chord natural-number multiple bound:**
for every `n : ℕ` and `t : ℝ`,
`‖exp(i ((n : ℝ) * t)) - 1‖² ≤ (n : ℝ)² * ‖exp(i t) - 1‖²`. -/
theorem norm_cexp_I_mul_ofReal_nat_mul_sub_one_sq_le (n : ℕ) (t : ℝ) :
    ‖Complex.exp (Complex.I * (((n : ℝ) * t : ℝ) : ℂ)) - 1‖ ^ 2 ≤
      (n : ℝ) ^ 2 * ‖Complex.exp (Complex.I * (t : ℂ)) - 1‖ ^ 2 := by
  rw [norm_cexp_I_mul_ofReal_sub_one_sq_eq_two_mul_one_sub_cos,
    norm_cexp_I_mul_ofReal_sub_one_sq_eq_two_mul_one_sub_cos]
  linarith [one_sub_cos_nat_mul_le n t]

/-- The ray-scaled cosine-sag function `ω ↦ 1 - cos(t * ω f)` is measurable. -/
theorem measurable_one_sub_cos_smul_eval (t : ℝ) (f : E) :
    Measurable (fun ω : E → ℝ => 1 - Real.cos (t * ω f)) :=
  measurable_const.sub (Real.continuous_cos.measurable.comp
    (measurable_const.mul (measurable_pi_apply f)))

/-- The ray-scaled cosine-sag function `ω ↦ 1 - cos(t * ω f)` is integrable under
every probability measure `ν` on `E → ℝ`. -/
theorem integrable_one_sub_cos_smul_eval (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν]
    (t : ℝ) (f : E) :
    Integrable (fun ω : E → ℝ => 1 - Real.cos (t * ω f)) ν := by
  refine Integrable.of_bound (measurable_one_sub_cos_smul_eval t f).aestronglyMeasurable 2 ?_
  filter_upwards with ω
  rw [Real.norm_eq_abs, abs_of_nonneg (one_sub_cos_nonneg (t * ω f))]
  linarith [Real.neg_one_le_cos (t * ω f)]

/-- **Unconditional Bochner–Lévy dyadic power scaling for `1 - Re(μ.charFn)` (HB 762):**
for every cylindrical measure `μ` on `E`, every `n : ℕ`, and every `f : E`,
`1 - (μ.charFn (((2 : ℝ) ^ n) • f)).re ≤ (4 : ℝ) ^ n * (1 - (μ.charFn f).re)`. -/
theorem one_sub_re_charFn_two_pow_smul_le (μ : CylindricalMeasure E) (n : ℕ) (f : E) :
    1 - (μ.charFn (((2 : ℝ) ^ n) • f)).re ≤ (4 : ℝ) ^ n * (1 - (μ.charFn f).re) := by
  induction n generalizing f with
  | zero =>
    simp
  | succ n ih =>
    rw [pow_succ, pow_succ, mul_smul]
    refine (ih ((2 : ℝ) • f)).trans ?_
    have h2 := one_sub_re_charFn_two_smul_le μ f
    have h4 : (0 : ℝ) ≤ (4 : ℝ) ^ n := by positivity
    nlinarith

/-- **Unconditional Bochner–Lévy natural-number multiple scaling for `1 - Re(μ.charFn)` (HB 762):**
for every cylindrical measure `μ` on `E`, every `n : ℕ`, and every `f : E`,
`1 - (μ.charFn ((n : ℝ) • f)).re ≤ (n : ℝ) ^ 2 * (1 - (μ.charFn f).re)`. -/
theorem one_sub_re_charFn_nat_smul_le (μ : CylindricalMeasure E) (n : ℕ) (f : E) :
    1 - (μ.charFn ((n : ℝ) • f)).re ≤ (n : ℝ) ^ 2 * (1 - (μ.charFn f).re) := by
  obtain ⟨ν, hprob, hν⟩ := exists_extendsAlg μ
  rw [one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg μ ν hν (n : ℝ) f,
    one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg μ ν hν f,
    ← integral_const_mul]
  refine integral_mono (integrable_one_sub_cos_smul_eval ν (n : ℝ) f)
    ((integrable_one_sub_cos_eval ν f).const_mul ((n : ℝ) ^ 2)) ?_
  intro ω
  exact one_sub_cos_nat_mul_le n (ω f)

/-- `ℕ`-module scalar multiple version (`n • f`) of `one_sub_re_charFn_nat_smul_le`. -/
theorem one_sub_re_charFn_nsmul_le (μ : CylindricalMeasure E) (n : ℕ) (f : E) :
    1 - (μ.charFn (n • f)).re ≤ (n : ℝ) ^ 2 * (1 - (μ.charFn f).re) := by
  rw [← Nat.cast_smul_eq_nsmul ℝ n f]
  exact one_sub_re_charFn_nat_smul_le μ n f

/-- **Unconditional Bochner–Lévy integer-multiple scaling for `1 - Re(μ.charFn)` (HB 762):**
for every cylindrical measure `μ` on `E`, every `k : ℤ`, and every `f : E`,
`1 - (μ.charFn ((k : ℝ) • f)).re ≤ (k : ℝ) ^ 2 * (1 - (μ.charFn f).re)`. -/
theorem one_sub_re_charFn_int_smul_le (μ : CylindricalMeasure E) (k : ℤ) (f : E) :
    1 - (μ.charFn ((k : ℝ) • f)).re ≤ (k : ℝ) ^ 2 * (1 - (μ.charFn f).re) := by
  obtain ⟨ν, hprob, hν⟩ := exists_extendsAlg μ
  rw [one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg μ ν hν (k : ℝ) f,
    one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg μ ν hν f,
    ← integral_const_mul]
  refine integral_mono (integrable_one_sub_cos_smul_eval ν (k : ℝ) f)
    ((integrable_one_sub_cos_eval ν f).const_mul ((k : ℝ) ^ 2)) ?_
  intro ω
  exact one_sub_cos_int_mul_le k (ω f)

/-- `ℤ`-module scalar multiple version (`k • f`) of `one_sub_re_charFn_int_smul_le`. -/
theorem one_sub_re_charFn_zsmul_le (μ : CylindricalMeasure E) (k : ℤ) (f : E) :
    1 - (μ.charFn (k • f)).re ≤ (k : ℝ) ^ 2 * (1 - (μ.charFn f).re) := by
  rw [← Int.cast_smul_eq_zsmul ℝ k f]
  exact one_sub_re_charFn_int_smul_le μ k f

/-- **Unconditional dyadic-power chord-squared bound for `charFn` (HB 762):**
`‖μ.charFn (((2 : ℝ) ^ n) • f) - 1‖² ≤ 2 * (4 : ℝ) ^ n * (1 - (μ.charFn f).re)`. -/
theorem norm_charFn_two_pow_smul_sub_one_sq_le
    (μ : CylindricalMeasure E) (n : ℕ) (f : E) :
    ‖μ.charFn (((2 : ℝ) ^ n) • f) - 1‖ ^ 2 ≤
      2 * (4 : ℝ) ^ n * (1 - (μ.charFn f).re) := by
  refine (norm_charFn_sub_one_sq_le_two_mul_one_sub_re μ (((2 : ℝ) ^ n) • f)).trans ?_
  linarith [one_sub_re_charFn_two_pow_smul_le μ n f]

/-- **Unconditional natural-number multiple chord-squared bound for `charFn` (HB 762):**
`‖μ.charFn ((n : ℝ) • f) - 1‖² ≤ 2 * (n : ℝ) ^ 2 * (1 - (μ.charFn f).re)`. -/
theorem norm_charFn_nat_smul_sub_one_sq_le
    (μ : CylindricalMeasure E) (n : ℕ) (f : E) :
    ‖μ.charFn ((n : ℝ) • f) - 1‖ ^ 2 ≤
      2 * (n : ℝ) ^ 2 * (1 - (μ.charFn f).re) := by
  refine (norm_charFn_sub_one_sq_le_two_mul_one_sub_re μ ((n : ℝ) • f)).trans ?_
  linarith [one_sub_re_charFn_nat_smul_le μ n f]

/-- **Unconditional integer-multiple chord-squared bound for `charFn`:**
`‖μ.charFn ((k : ℝ) • f) - 1‖² ≤ 2 * (k : ℝ) ^ 2 * (1 - (μ.charFn f).re)`. -/
theorem norm_charFn_int_smul_sub_one_sq_le
    (μ : CylindricalMeasure E) (k : ℤ) (f : E) :
    ‖μ.charFn ((k : ℝ) • f) - 1‖ ^ 2 ≤
      2 * (k : ℝ) ^ 2 * (1 - (μ.charFn f).re) := by
  refine (norm_charFn_sub_one_sq_le_two_mul_one_sub_re μ ((k : ℝ) • f)).trans ?_
  linarith [one_sub_re_charFn_int_smul_le μ k f]

/-- The ray-scaled truncated quadratic Sazonov integrand `ω ↦ min 2 ((t * ω f)² / 2)`
is measurable on `E → ℝ`. -/
theorem measurable_min_two_half_sq_smul_eval (t : ℝ) (f : E) :
    Measurable (fun ω : E → ℝ => min (2 : ℝ) ((t * ω f) ^ 2 / 2)) :=
  measurable_const.min (((measurable_const.mul (measurable_pi_apply f)).pow_const 2).div_const 2)

/-- The ray-scaled truncated quadratic Sazonov integrand `ω ↦ min 2 ((t * ω f)² / 2)`
is integrable under every probability measure `ν` on `E → ℝ` without moment assumptions. -/
theorem integrable_min_two_half_sq_smul_eval (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν]
    (t : ℝ) (f : E) :
    Integrable (fun ω : E → ℝ => min (2 : ℝ) ((t * ω f) ^ 2 / 2)) ν := by
  refine Integrable.of_bound (measurable_min_two_half_sq_smul_eval t f).aestronglyMeasurable 2 ?_
  filter_upwards with ω
  have h0 : 0 ≤ min (2 : ℝ) ((t * ω f) ^ 2 / 2) :=
    le_min (by norm_num) (div_nonneg (sq_nonneg _) (by norm_num))
  rw [Real.norm_eq_abs, abs_of_nonneg h0]
  exact min_le_left 2 _

/-- **Unconditional ray-scaled truncated Sazonov bound on `1 - (μ.charFn (t • f)).re`:**
for every probability measure `ν` satisfying `ExtendsAlg ν μ`,
`1 - (μ.charFn (t • f)).re ≤ ∫ ω, min 2 ((t * ω f)² / 2) dν(ω)`. -/
theorem one_sub_re_charFn_smul_le_integral_min_sq_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    1 - (μ.charFn (t • f)).re ≤
      ∫ ω : E → ℝ, min (2 : ℝ) ((t * ω f) ^ 2 / 2) ∂ν := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg μ ν h t f]
  refine integral_mono (integrable_one_sub_cos_smul_eval ν t f)
    (integrable_min_two_half_sq_smul_eval ν t f) ?_
  intro ω
  exact one_sub_cos_le_min (t * ω f)

/-- **Unconditional ray-scaled truncated Sazonov bound on `‖μ.charFn (t • f) - 1‖²`:**
for every probability measure `ν` satisfying `ExtendsAlg ν μ`,
`‖μ.charFn (t • f) - 1‖² ≤ 2 * ∫ ω, min 2 ((t * ω f)² / 2) dν(ω)`. -/
theorem norm_charFn_smul_sub_one_sq_le_two_mul_integral_min_sq_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (t : ℝ) (f : E) :
    ‖μ.charFn (t • f) - 1‖ ^ 2 ≤
      2 * ∫ ω : E → ℝ, min (2 : ℝ) ((t * ω f) ^ 2 / 2) ∂ν := by
  refine (norm_charFn_sub_one_sq_le_two_mul_one_sub_re μ (t • f)).trans ?_
  linarith [one_sub_re_charFn_smul_le_integral_min_sq_of_extendsAlg μ ν h t f]

/-- Measurability of the cosine-sag superlevel tail event
`{ω : E → ℝ | c ≤ 1 - cos(t * ω f)}`. -/
theorem measurableSet_one_sub_cos_smul_eval_ge (t c : ℝ) (f : E) :
    MeasurableSet {ω : E → ℝ | c ≤ 1 - Real.cos (t * ω f)} :=
  measurableSet_le measurable_const (measurable_one_sub_cos_smul_eval t f)

/-- **Chebyshev–Markov cosine-sag tail inequality under `ExtendsAlg`:**
for every `t c : ℝ` and `f : E`, the real measure of the cosine-sag tail event
`{ω | c ≤ 1 - cos(t * ω f)}` satisfies
`c * ν.real {ω | c ≤ 1 - cos(t * ω f)} ≤ 1 - (μ.charFn (t • f)).re`. -/
theorem mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_smul_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (t c : ℝ) (f : E) :
    c * ν.real {ω : E → ℝ | c ≤ 1 - Real.cos (t * ω f)} ≤
      1 - (μ.charFn (t • f)).re := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg μ ν h t f]
  exact mul_meas_ge_le_integral_of_nonneg (μ := ν)
    (f := fun ω : E → ℝ => 1 - Real.cos (t * ω f))
    (Filter.Eventually.of_forall fun ω => one_sub_cos_nonneg (t * ω f))
    (integrable_one_sub_cos_smul_eval ν t f) c

/-- Unit-frequency Chebyshev–Markov cosine-sag tail inequality (`t = 1`):
`c * ν.real {ω | c ≤ 1 - cos(ω f)} ≤ 1 - (μ.charFn f).re`. -/
theorem mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (c : ℝ) (f : E) :
    c * ν.real {ω : E → ℝ | c ≤ 1 - Real.cos (ω f)} ≤
      1 - (μ.charFn f).re := by
  simpa using
    mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_smul_of_extendsAlg μ ν h 1 c f

/-- **Explicit cosine-sag tail probability bound (`0 < c`):**
whenever `0 < c`, `ν.real {ω | c ≤ 1 - cos(t * ω f)} ≤ (1 - (μ.charFn (t • f)).re) / c`. -/
theorem measureReal_one_sub_cos_ge_le_div_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (t : ℝ) {c : ℝ} (hc : 0 < c) (f : E) :
    ν.real {ω : E → ℝ | c ≤ 1 - Real.cos (t * ω f)} ≤
      (1 - (μ.charFn (t • f)).re) / c := by
  rw [le_div_iff₀ hc, mul_comm]
  exact mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_smul_of_extendsAlg μ ν h t c f

/-- **Combined Chebyshev–Sazonov second-moment tail bound for the cosine sag:**
whenever `ω ↦ (ω f)²` is `ν`-integrable,
`c * ν.real {ω | c ≤ 1 - cos(t * ω f)} ≤ (t² / 2) * ∫ ω, (ω f)² dν(ω)`. -/
theorem mul_measureReal_one_sub_cos_ge_le_half_sq_mul_integral_sq_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (t c : ℝ) (f : E) (hint : Integrable (fun ω : E → ℝ => (ω f) ^ 2) ν) :
    c * ν.real {ω : E → ℝ | c ≤ 1 - Real.cos (t * ω f)} ≤
      (t ^ 2 / 2) * ∫ ω : E → ℝ, (ω f) ^ 2 ∂ν :=
  (mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_smul_of_extendsAlg μ ν h t c f).trans
    (one_sub_re_charFn_smul_le_half_sq_mul_integral_sq_of_extendsAlg μ ν h t f hint)

/-! ### Falsifiers for linear cosine-sag subadditivity and single-frequency `2π` tail blindness -/

/-- Exact evaluation `1 - cos(π / 3) = 1 / 2`. -/
theorem one_sub_cos_pi_div_three : 1 - Real.cos (Real.pi / 3) = 1 / 2 := by
  rw [Real.cos_pi_div_three]
  norm_num

/-- Exact evaluation `1 - cos(2 * (π / 3)) = 3 / 2`. -/
theorem one_sub_cos_two_mul_pi_div_three :
    1 - Real.cos (2 * (Real.pi / 3)) = 3 / 2 := by
  rw [one_sub_cos_two_mul_eq, one_sub_cos_pi_div_three]
  norm_num

/-- **Quadratic-vs-linear subadditivity falsifier for `1 - cos`:**
at `t = π / 3`, `1 - cos(2 * t) = 3 / 2 > 1 = 2 * (1 - cos t)`, proving that the
quadratic `n²` factor (`2² = 4`) in `one_sub_cos_nat_mul_le` and
`one_sub_re_charFn_nat_smul_le` cannot be improved to a linear `n` factor. -/
theorem one_sub_cos_two_mul_gt_two_mul_at_pi_div_three :
    2 * (1 - Real.cos (Real.pi / 3)) < 1 - Real.cos (2 * (Real.pi / 3)) := by
  rw [one_sub_cos_pi_div_three, one_sub_cos_two_mul_pi_div_three]
  norm_num

/-- Existential witness that `1 - cos(2 * t) ≤ 2 * (1 - cos t)` fails on `ℝ`. -/
theorem exists_t_one_sub_cos_two_mul_gt_two_mul :
    ∃ t : ℝ, 2 * (1 - Real.cos t) < 1 - Real.cos (2 * t) :=
  ⟨Real.pi / 3, one_sub_cos_two_mul_gt_two_mul_at_pi_div_three⟩

/-- At `t = 2π`, the cosine sag vanishes (`1 - cos(2π) = 0`) even though `2π ≠ 0`. -/
theorem one_sub_cos_two_pi : 1 - Real.cos (2 * Real.pi) = 0 := by
  rw [Real.cos_two_pi, sub_self]

/-- At any integer period `2 * π * (k : ℝ)`, the cosine sag vanishes:
`1 - cos(2 * π * k) = 0`. -/
theorem one_sub_cos_two_pi_mul_int (k : ℤ) :
    1 - Real.cos (2 * Real.pi * (k : ℝ)) = 0 := by
  have hcos : Real.cos (2 * Real.pi * (k : ℝ)) = 1 := by
    have heq : 2 * Real.pi * (k : ℝ) = 0 + (k : ℝ) * (2 * Real.pi) := by ring
    rw [heq, Real.cos_add_int_mul_two_pi, Real.cos_zero]
  rw [hcos, sub_self]

/-- For any nonzero threshold `R ≠ 0`, evaluating the cosine sag at the resonant
frequency `t = 2 * π / R` and displacement `x = R` gives `1 - cos((2π / R) * R) = 0`. -/
theorem one_sub_cos_two_pi_div_mul_self {R : ℝ} (hR : R ≠ 0) :
    1 - Real.cos ((2 * Real.pi / R) * R) = 0 := by
  rw [div_mul_cancel₀ _ hR, one_sub_cos_two_pi]

/-- **Single-frequency `2π`-blindness falsifier for Markov tail bounds:**
for every positive threshold `R > 0`, at the single frequency `t = 2 * π / R`,
there exists a displacement `x : ℝ` in the tail `{x | R ≤ |x|}` whose cosine sag
`1 - cos(t * x)` is identically `0`. Consequently, a single-frequency Markov bound
on `1 - cos(t * ω f)` cannot bound `ν {|ω f| ≥ R}` without either restricting to the
small-angle window `|t * x| ≤ π` or integrating `1 - Re(μ.charFn(t • f))` over an
interval `[-T, T]` as in Lévy's truncation inequality. -/
theorem exists_tail_point_one_sub_cos_resonant_eq_zero {R : ℝ} (hR : 0 < R) :
    ∃ x : ℝ, R ≤ |x| ∧ 1 - Real.cos ((2 * Real.pi / R) * x) = 0 := by
  refine ⟨R, ?_, one_sub_cos_two_pi_div_mul_self (ne_of_gt hR)⟩
  rw [abs_of_pos hR]

/-! ### Lévy truncation kernel `1 - sin u / u` and multi-frequency tail bounds -/

/-- **Guarded pointwise Lévy truncation kernel (HB 764):**
`levyKernel u = if u = 0 then 0 else 1 - sin u / u`.
The guard at `u = 0` enforces the true analytic limit `lim_{u → 0} (1 - sin u / u) = 0`
(whereas Lean's totalized real division `0 / 0 = 0` makes the unguarded expression
`1 - sin 0 / 0` evaluate to `1`). Across the tail `{u | 2 ≤ |u|}`, `levyKernel u ≥ 1 / 2`
holds everywhere without `2π`-periodic blind spots. -/
noncomputable def levyKernel (u : ℝ) : ℝ :=
  if u = 0 then 0 else 1 - Real.sin u / u

/-- At `u = 0`, `levyKernel 0 = 0`. -/
@[simp]
theorem levyKernel_zero : levyKernel 0 = 0 := by
  simp [levyKernel]

/-- For every `u ≠ 0`, `levyKernel u = 1 - Real.sin u / u`. -/
theorem levyKernel_of_ne_zero {u : ℝ} (hu : u ≠ 0) :
    levyKernel u = 1 - Real.sin u / u := by
  simp [levyKernel, hu]

/-- Under Lean's totalized division `0 / 0 = 0`, the unguarded formula
`1 - Real.sin 0 / 0` evaluates to `1`. -/
theorem one_sub_sin_div_zero_eq_one :
    1 - Real.sin (0 : ℝ) / (0 : ℝ) = 1 := by
  simp

/-- **Removable-singularity division-by-zero falsifier for `1 - sin u / u` at `u = 0`:**
the unguarded expression `1 - sin 0 / 0 = 1` disagrees with `levyKernel 0 = 0` and with
every cosine sag `1 - cos(t * 0) = 0`. -/
theorem one_sub_sin_div_zero_ne_levyKernel_zero :
    1 - Real.sin (0 : ℝ) / (0 : ℝ) ≠ levyKernel 0 := by
  rw [one_sub_sin_div_zero_eq_one, levyKernel_zero]
  norm_num

/-- `levyKernel` is an even function on `ℝ`: `levyKernel (-u) = levyKernel u`. -/
theorem levyKernel_neg (u : ℝ) : levyKernel (-u) = levyKernel u := by
  by_cases hu : u = 0
  · subst hu
    simp
  · have hneg : -u ≠ 0 := neg_ne_zero.mpr hu
    rw [levyKernel_of_ne_zero hneg, levyKernel_of_ne_zero hu, Real.sin_neg, neg_div_neg_eq]

/-- `levyKernel |u| = levyKernel u` for every `u : ℝ`. -/
theorem levyKernel_abs (u : ℝ) : levyKernel |u| = levyKernel u := by
  rcases abs_choice u with h | h <;> rw [h]
  exact levyKernel_neg u

/-- Universal sinc magnitude bound: `|sin u / u| ≤ 1` for every `u : ℝ`. -/
theorem abs_sin_div_le_one (u : ℝ) : |Real.sin u / u| ≤ 1 := by
  by_cases hu : u = 0
  · subst hu
    simp
  · rw [abs_div]
    exact (div_le_one (abs_pos.mpr hu)).mpr Real.abs_sin_le_abs

/-- Universal sinc upper bound: `sin u / u ≤ 1` for every `u : ℝ`. -/
theorem sin_div_le_one (u : ℝ) : Real.sin u / u ≤ 1 :=
  (le_abs_self _).trans (abs_sin_div_le_one u)

/-- Universal sinc lower bound: `-1 ≤ sin u / u` for every `u : ℝ`. -/
theorem neg_one_le_sin_div (u : ℝ) : -1 ≤ Real.sin u / u :=
  neg_le_of_abs_le (abs_sin_div_le_one u)

/-- Nonnegativity of `levyKernel`: `0 ≤ levyKernel u` for every `u : ℝ`. -/
theorem levyKernel_nonneg (u : ℝ) : 0 ≤ levyKernel u := by
  by_cases hu : u = 0
  · subst hu
    simp
  · rw [levyKernel_of_ne_zero hu]
    linarith [sin_div_le_one u]

/-- Uniform upper bound on `levyKernel`: `levyKernel u ≤ 2` for every `u : ℝ`. -/
theorem levyKernel_le_two (u : ℝ) : levyKernel u ≤ 2 := by
  by_cases hu : u = 0
  · subst hu
    norm_num [levyKernel]
  · rw [levyKernel_of_ne_zero hu]
    linarith [neg_one_le_sin_div u]

/-- Pointwise inverse-modulus decay of the sinc ratio: `|sin u / u| ≤ |u|⁻¹` for all `u : ℝ`. -/
theorem abs_sin_div_le_inv_abs (u : ℝ) : |Real.sin u / u| ≤ |u|⁻¹ := by
  rw [abs_div, ← one_div]
  exact div_le_div_of_nonneg_right (Real.abs_sin_le_one u) (abs_nonneg u)

/-- Pointwise upper bound `sin u / u ≤ |u|⁻¹` for all `u : ℝ`. -/
theorem sin_div_le_inv_abs (u : ℝ) : Real.sin u / u ≤ |u|⁻¹ :=
  (le_abs_self _).trans (abs_sin_div_le_inv_abs u)

/-- **Pointwise Lévy lower bound for nonzero arguments (HB 764):**
whenever `u ≠ 0`, `1 - |u|⁻¹ ≤ levyKernel u`. -/
theorem one_sub_inv_abs_le_levyKernel_of_ne_zero {u : ℝ} (hu : u ≠ 0) :
    1 - |u|⁻¹ ≤ levyKernel u := by
  rw [levyKernel_of_ne_zero hu]
  linarith [sin_div_le_inv_abs u]

/-- **General threshold lower bound for `levyKernel`:**
whenever `0 < c` and `c ≤ |u|`, `1 - c⁻¹ ≤ levyKernel u`. -/
theorem one_sub_inv_le_levyKernel_of_le_abs {c u : ℝ} (hc : 0 < c) (hu : c ≤ |u|) :
    1 - c⁻¹ ≤ levyKernel u := by
  have hu_ne : u ≠ 0 := abs_pos.mp (lt_of_lt_of_le hc hu)
  have hinv : |u|⁻¹ ≤ c⁻¹ := inv_anti₀ hc hu
  linarith [one_sub_inv_abs_le_levyKernel_of_ne_zero hu_ne]

/-- **Canonical Lévy tail lower bound (`2 ≤ |u| → 1 / 2 ≤ levyKernel u`, HB 764):**
every `u : ℝ` with `2 ≤ |u|` satisfies `1 / 2 ≤ levyKernel u`, eliminating the
`2π`-periodic resonant zeroes of `1 - cos u`. -/
theorem half_le_levyKernel_of_two_le_abs {u : ℝ} (hu : 2 ≤ |u|) :
    (1 / 2 : ℝ) ≤ levyKernel u := by
  have h := one_sub_inv_le_levyKernel_of_le_abs (by norm_num : (0 : ℝ) < 2) hu
  linarith

/-- Scaled frequency-window form of the Lévy tail bound (`0 < T`, `2 ≤ T * |x|`):
`1 / 2 ≤ levyKernel (T * x)`. -/
theorem half_le_levyKernel_mul_of_two_le {T x : ℝ} (hT : 0 < T) (hx : 2 ≤ T * |x|) :
    (1 / 2 : ℝ) ≤ levyKernel (T * x) := by
  apply half_le_levyKernel_of_two_le_abs
  rw [abs_mul, abs_of_pos hT]
  exact hx

/-- Reciprocal-threshold form of the Lévy tail bound (`0 < R`, `R ≤ |x|`):
`1 / 2 ≤ levyKernel ((2 / R) * x)`. -/
theorem half_le_levyKernel_two_div_mul_of_le_abs {R x : ℝ} (hR : 0 < R) (hx : R ≤ |x|) :
    (1 / 2 : ℝ) ≤ levyKernel ((2 / R) * x) := by
  apply half_le_levyKernel_mul_of_two_le (div_pos (by norm_num) hR)
  have h1 : (2 : ℝ) = (2 / R) * R := by
    rw [div_mul_cancel₀ _ (ne_of_gt hR)]
  have hpos : 0 ≤ 2 / R := le_of_lt (div_pos (by norm_num) hR)
  nlinarith

/-- At every integer multiple of `2π`, `sin (2 * π * k) = 0`. -/
theorem sin_two_pi_mul_int (k : ℤ) :
    Real.sin (2 * Real.pi * (k : ℝ)) = 0 := by
  have heq : 2 * Real.pi * (k : ℝ) = 0 + (k : ℝ) * (2 * Real.pi) := by ring
  rw [heq, Real.sin_add_int_mul_two_pi, Real.sin_zero]

/-- **Resonance resolution at nonzero integer periods `2π k` (`k ≠ 0`, HB 764):**
whereas `1 - cos(2π k) = 0` (`one_sub_cos_two_pi_mul_int`), the Lévy kernel takes value
`levyKernel (2 * π * k) = 1` at every nonzero integer period `k ≠ 0`. -/
theorem levyKernel_two_pi_mul_int {k : ℤ} (hk : k ≠ 0) :
    levyKernel (2 * Real.pi * (k : ℝ)) = 1 := by
  have hne : 2 * Real.pi * (k : ℝ) ≠ 0 :=
    mul_ne_zero (mul_ne_zero two_ne_zero Real.pi_ne_zero) (Int.cast_ne_zero.mpr hk)
  rw [levyKernel_of_ne_zero hne, sin_two_pi_mul_int k, zero_div, sub_zero]

/-- At the fundamental period `2π`, `levyKernel (2 * π) = 1`. -/
theorem levyKernel_two_pi : levyKernel (2 * Real.pi) = 1 := by
  simpa using levyKernel_two_pi_mul_int (one_ne_zero : (1 : ℤ) ≠ 0)

/-- At the resonant frequency `t = 2 * π / R` and tail point `x = R` (`R ≠ 0`) where
`1 - cos((2π / R) * R) = 0`, the Lévy kernel equals `1`. -/
theorem levyKernel_two_pi_div_mul_self {R : ℝ} (hR : R ≠ 0) :
    levyKernel ((2 * Real.pi / R) * R) = 1 := by
  rw [div_mul_cancel₀ _ hR, levyKernel_two_pi]

/-- Strict separation at the resonant period `2π`:
`1 - cos(2π) = 0 < 1 = levyKernel (2π)`. -/
theorem one_sub_cos_lt_levyKernel_at_two_pi :
    1 - Real.cos (2 * Real.pi) < levyKernel (2 * Real.pi) := by
  rw [one_sub_cos_two_pi, levyKernel_two_pi]
  norm_num

/-- `levyKernel` is Borel-measurable on `ℝ`. -/
theorem measurable_levyKernel : Measurable levyKernel := by
  refine Measurable.piecewise (measurableSet_singleton 0) measurable_const ?_
  exact measurable_const.sub (Real.continuous_sin.measurable.div measurable_id)

/-- The scaled Lévy kernel evaluation `ω ↦ levyKernel (T * ω f)` is measurable on `E → ℝ`. -/
theorem measurable_levyKernel_smul_eval (T : ℝ) (f : E) :
    Measurable (fun ω : E → ℝ => levyKernel (T * ω f)) :=
  measurable_levyKernel.comp (measurable_const.mul (measurable_pi_apply f))

/-- The scaled Lévy kernel evaluation `ω ↦ levyKernel (T * ω f)` is integrable under
every probability measure `ν` on `E → ℝ` without moment assumptions. -/
theorem integrable_levyKernel_smul_eval (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν]
    (T : ℝ) (f : E) :
    Integrable (fun ω : E → ℝ => levyKernel (T * ω f)) ν := by
  refine Integrable.of_bound (measurable_levyKernel_smul_eval T f).aestronglyMeasurable 2 ?_
  filter_upwards with ω
  rw [Real.norm_eq_abs, abs_of_nonneg (levyKernel_nonneg (T * ω f))]
  exact levyKernel_le_two (T * ω f)

/-- Nonnegativity of the expected Lévy kernel under any measure `ν` on `E → ℝ`. -/
theorem integral_levyKernel_nonneg (ν : Measure (E → ℝ)) (T : ℝ) (f : E) :
    0 ≤ ∫ ω : E → ℝ, levyKernel (T * ω f) ∂ν :=
  integral_nonneg fun ω => levyKernel_nonneg (T * ω f)

/-- Uniform upper bound `∫ ω, levyKernel (T * ω f) dν(ω) ≤ 2` under any probability measure `ν`. -/
theorem integral_levyKernel_le_two (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν]
    (T : ℝ) (f : E) :
    ∫ ω : E → ℝ, levyKernel (T * ω f) ∂ν ≤ 2 := by
  have hle : ∫ ω : E → ℝ, levyKernel (T * ω f) ∂ν ≤ ∫ _ : E → ℝ, (2 : ℝ) ∂ν :=
    integral_mono (integrable_levyKernel_smul_eval ν T f) (integrable_const 2)
      (fun ω => levyKernel_le_two (T * ω f))
  simpa using hle

/-- Measurability of the coordinate tail event `{ω : E → ℝ | R ≤ |ω f|}`. -/
theorem measurableSet_abs_eval_ge (R : ℝ) (f : E) :
    MeasurableSet {ω : E → ℝ | R ≤ |ω f|} :=
  measurableSet_le measurable_const (continuous_abs.measurable.comp (measurable_pi_apply f))

/-- Chebyshev–Markov superlevel inequality for `levyKernel (T * ω f)` under any
probability measure `ν` on `E → ℝ`. -/
theorem mul_measureReal_levyKernel_ge_le_integral (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν]
    (T c : ℝ) (f : E) :
    c * ν.real {ω : E → ℝ | c ≤ levyKernel (T * ω f)} ≤
      ∫ ω : E → ℝ, levyKernel (T * ω f) ∂ν :=
  mul_meas_ge_le_integral_of_nonneg (μ := ν)
    (f := fun ω : E → ℝ => levyKernel (T * ω f))
    (Filter.Eventually.of_forall fun ω => levyKernel_nonneg (T * ω f))
    (integrable_levyKernel_smul_eval ν T f) c

/-- **Tail event inclusion into the Lévy superlevel set (HB 764):**
for every `R > 0`, `{ω | R ≤ |ω f|} ⊆ {ω | 1 / 2 ≤ levyKernel ((2 / R) * ω f)}`. -/
theorem abs_eval_ge_subset_levyKernel_ge_half {R : ℝ} (hR : 0 < R) (f : E) :
    {ω : E → ℝ | R ≤ |ω f|} ⊆
      {ω : E → ℝ | (1 / 2 : ℝ) ≤ levyKernel ((2 / R) * ω f)} :=
  fun _ hω => half_le_levyKernel_two_div_mul_of_le_abs hR hω

/-- **Half-weighted Lévy tail probability bound on `E → ℝ` (HB 764):**
for every probability measure `ν` on `E → ℝ` and every `R > 0`,
`(1 / 2) * ν.real {ω | R ≤ |ω f|} ≤ ∫ ω, levyKernel ((2 / R) * ω f) dν(ω)`. -/
theorem half_mul_measureReal_abs_eval_ge_le_integral_levyKernel
    (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν] {R : ℝ} (hR : 0 < R) (f : E) :
    (1 / 2 : ℝ) * ν.real {ω : E → ℝ | R ≤ |ω f|} ≤
      ∫ ω : E → ℝ, levyKernel ((2 / R) * ω f) ∂ν := by
  have hmono :
      ν.real {ω : E → ℝ | R ≤ |ω f|} ≤
        ν.real {ω : E → ℝ | (1 / 2 : ℝ) ≤ levyKernel ((2 / R) * ω f)} :=
    measureReal_mono (abs_eval_ge_subset_levyKernel_ge_half hR f)
  have hmarkov :=
    mul_measureReal_levyKernel_ge_le_integral ν (2 / R) (1 / 2) f
  linarith

/-- **Explicit Lévy tail probability bound (`0 < R`, HB 764):**
`ν.real {ω | R ≤ |ω f|} ≤ 2 * ∫ ω, levyKernel ((2 / R) * ω f) dν(ω)`. -/
theorem measureReal_abs_eval_ge_le_two_mul_integral_levyKernel
    (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν] {R : ℝ} (hR : 0 < R) (f : E) :
    ν.real {ω : E → ℝ | R ≤ |ω f|} ≤
      2 * ∫ ω : E → ℝ, levyKernel ((2 / R) * ω f) ∂ν := by
  linarith [half_mul_measureReal_abs_eval_ge_le_integral_levyKernel ν hR f]

/-- Frequency-cutoff parameterization of the Lévy tail bound (`0 < T`):
`ν.real {ω | 2 / T ≤ |ω f|} ≤ 2 * ∫ ω, levyKernel (T * ω f) dν(ω)`. -/
theorem measureReal_abs_eval_ge_two_div_le_two_mul_integral_levyKernel
    (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν] {T : ℝ} (hT : 0 < T) (f : E) :
    ν.real {ω : E → ℝ | 2 / T ≤ |ω f|} ≤
      2 * ∫ ω : E → ℝ, levyKernel (T * ω f) ∂ν := by
  have hR : 0 < 2 / T := div_pos (by norm_num) hT
  have hbound := measureReal_abs_eval_ge_le_two_mul_integral_levyKernel ν hR f
  have hdiv : 2 / (2 / T) = T := div_div_cancel₀ (by norm_num)
  simpa [hdiv] using hbound

/-- Double-angle identity `1 - cos(2 * u) = 2 * sin² u`. -/
theorem one_sub_cos_two_mul_eq_two_mul_sin_sq (u : ℝ) :
    1 - Real.cos (2 * u) = 2 * Real.sin u ^ 2 := by
  have h := one_sub_cos_eq_two_mul_sin_half_sq (2 * u)
  have hdiv : 2 * u / 2 = u := by ring
  rwa [hdiv] at h

/-- Factorization of `1 - cos(2 * u)` into `(1 - cos u) * (1 + cos u)`:
`1 - cos(2 * u) = 2 * (1 - cos u) * (1 + cos u)`. -/
theorem one_sub_cos_two_mul_eq_mul_one_add_cos (u : ℝ) :
    1 - Real.cos (2 * u) = 2 * (1 - Real.cos u) * (1 + Real.cos u) := by
  rw [one_sub_cos_two_mul_eq]
  ring

/-- At half of the fundamental period `2π / 2 = π`, the cosine sag achieves its
global maximum `1 - cos(2π / 2) = 2`. -/
theorem one_sub_cos_half_two_pi : 1 - Real.cos (2 * Real.pi / 2) = 2 := by
  have hdiv : 2 * Real.pi / 2 = Real.pi := by ring
  rw [hdiv, Real.cos_pi]
  norm_num

/-- **Two-frequency half-octave non-resonance at `2π`:**
while the full-frequency sag `1 - cos(2π)` vanishes, the two-frequency sum
`(1 - cos(2π)) + (1 - cos(2π / 2))` equals `2`. -/
theorem one_sub_cos_add_one_sub_cos_half_two_pi :
    (1 - Real.cos (2 * Real.pi)) + (1 - Real.cos (2 * Real.pi / 2)) = 2 := by
  rw [one_sub_cos_two_pi, one_sub_cos_half_two_pi, zero_add]

/-- Measurability of a finite multi-frequency cosine-sag sum
`ω ↦ ∑ k : Fin m, (1 - cos(t k * ω f))`. -/
theorem measurable_sum_one_sub_cos_smul_eval {m : ℕ} (t : Fin m → ℝ) (f : E) :
    Measurable (fun ω : E → ℝ => ∑ k : Fin m, (1 - Real.cos (t k * ω f))) :=
  Finset.measurable_sum Finset.univ fun k _ => measurable_one_sub_cos_smul_eval (t k) f

/-- Integrability of a finite multi-frequency cosine-sag sum
`ω ↦ ∑ k : Fin m, (1 - cos(t k * ω f))` under any probability measure `ν`. -/
theorem integrable_sum_one_sub_cos_smul_eval (ν : Measure (E → ℝ)) [IsProbabilityMeasure ν]
    {m : ℕ} (t : Fin m → ℝ) (f : E) :
    Integrable (fun ω : E → ℝ => ∑ k : Fin m, (1 - Real.cos (t k * ω f))) ν :=
  integrable_finset_sum Finset.univ fun k _ => integrable_one_sub_cos_smul_eval ν (t k) f

/-- **Multi-frequency cosine-sag integral representation under `ExtendsAlg`:**
for any finite frequency family `t : Fin m → ℝ`,
`∑ k : Fin m, (1 - (μ.charFn (t k • f)).re) = ∫ ω, (∑ k : Fin m, (1 - cos(t k * ω f))) dν(ω)`. -/
theorem sum_one_sub_re_charFn_smul_eq_integral_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    {m : ℕ} (t : Fin m → ℝ) (f : E) :
    ∑ k : Fin m, (1 - (μ.charFn (t k • f)).re) =
      ∫ ω : E → ℝ, (∑ k : Fin m, (1 - Real.cos (t k * ω f))) ∂ν := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [integral_finset_sum Finset.univ fun k _ => integrable_one_sub_cos_smul_eval ν (t k) f]
  refine Finset.sum_congr rfl fun k _ => ?_
  exact one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg μ ν h (t k) f

/-- **Multi-frequency Chebyshev–Markov tail inequality under `ExtendsAlg`:**
`c * ν.real {ω | c ≤ ∑ k : Fin m, (1 - cos(t k * ω f))} ≤`
`∑ k : Fin m, (1 - (μ.charFn (t k • f)).re)`. -/
theorem mul_measureReal_sum_one_sub_cos_ge_le_sum_one_sub_re_charFn_smul_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    {m : ℕ} (t : Fin m → ℝ) (c : ℝ) (f : E) :
    c * ν.real {ω : E → ℝ | c ≤ ∑ k : Fin m, (1 - Real.cos (t k * ω f))} ≤
      ∑ k : Fin m, (1 - (μ.charFn (t k • f)).re) := by
  haveI : IsProbabilityMeasure ν := isProbabilityMeasure_of_extendsAlg μ ν h
  rw [sum_one_sub_re_charFn_smul_eq_integral_of_extendsAlg μ ν h t f]
  exact mul_meas_ge_le_integral_of_nonneg (μ := ν)
    (f := fun ω : E → ℝ => ∑ k : Fin m, (1 - Real.cos (t k * ω f)))
    (Filter.Eventually.of_forall fun ω =>
      Finset.sum_nonneg fun k _ => one_sub_cos_nonneg (t k * ω f))
    (integrable_sum_one_sub_cos_smul_eval ν t f) c

/-- Explicit probability bound (`0 < c`) for the multi-frequency cosine-sag sum
under `ExtendsAlg`. -/
theorem measureReal_sum_one_sub_cos_ge_le_div_of_extendsAlg
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    {m : ℕ} (t : Fin m → ℝ) {c : ℝ} (hc : 0 < c) (f : E) :
    ν.real {ω : E → ℝ | c ≤ ∑ k : Fin m, (1 - Real.cos (t k * ω f))} ≤
      (∑ k : Fin m, (1 - (μ.charFn (t k • f)).re)) / c := by
  rw [le_div_iff₀ hc, mul_comm]
  exact mul_measureReal_sum_one_sub_cos_ge_le_sum_one_sub_re_charFn_smul_of_extendsAlg μ ν h t c f

/-- **Dyadic-ladder cumulative real-part sag bound:**
`∑ k ∈ Finset.range m, (1 - (μ.charFn (((2 : ℝ) ^ k) • f)).re) ≤`
`(∑ k ∈ Finset.range m, (4 : ℝ) ^ k) * (1 - (μ.charFn f).re)`. -/
theorem sum_one_sub_re_charFn_two_pow_smul_le
    (μ : CylindricalMeasure E) (m : ℕ) (f : E) :
    ∑ k ∈ Finset.range m, (1 - (μ.charFn (((2 : ℝ) ^ k) • f)).re) ≤
      (∑ k ∈ Finset.range m, (4 : ℝ) ^ k) * (1 - (μ.charFn f).re) := by
  rw [Finset.sum_mul]
  exact Finset.sum_le_sum fun k _ => one_sub_re_charFn_two_pow_smul_le μ k f

/-- **Harmonic-ladder cumulative real-part sag bound:**
`∑ k ∈ Finset.range m, (1 - (μ.charFn ((k : ℝ) • f)).re) ≤`
`(∑ k ∈ Finset.range m, (k : ℝ) ^ 2) * (1 - (μ.charFn f).re)`. -/
theorem sum_one_sub_re_charFn_nat_smul_le
    (μ : CylindricalMeasure E) (m : ℕ) (f : E) :
    ∑ k ∈ Finset.range m, (1 - (μ.charFn ((k : ℝ) • f)).re) ≤
      (∑ k ∈ Finset.range m, (k : ℝ) ^ 2) * (1 - (μ.charFn f).re) := by
  rw [Finset.sum_mul]
  exact Finset.sum_le_sum fun k _ => one_sub_re_charFn_nat_smul_le μ k f

/-! ### Countable-family simultaneous `ℚ`-linearity and continuity upgrade to `ℝ` -/

/-- **Countable-family simultaneous almost-everywhere linearity.** For any countable
index type `κ` (`[Countable κ]`) and any indexed collection of finite families
`f k : Fin (n k) → E` and scalars `c k : Fin (n k) → ℝ`, `ν`-almost every
`ω : E → ℝ` simultaneously satisfies `ω (∑ i, c k i • f k i) = ∑ i, c k i * ω (f k i)`
for all `k : κ`. -/
theorem ae_eval_countable_linearCombination {κ : Type*} [Countable κ]
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (n : κ → ℕ) (f : ∀ k, Fin (n k) → E) (c : ∀ k, Fin (n k) → ℝ) :
    ∀ᵐ ω ∂ν, ∀ k : κ, ω (∑ i, c k i • f k i) = ∑ i, c k i * ω (f k i) :=
  ae_all_iff.mpr fun k => ae_eval_linearCombination μ ν h (f k) (c k)

/-- For any countable family `x : ι → E` (`[Countable ι]`), `ν`-almost every
`ω : E → ℝ` is simultaneously additive on all pairs `(x i, x j)`. -/
theorem ae_eval_countable_add {ι : Type*} [Countable ι]
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (x : ι → E) :
    ∀ᵐ ω ∂ν, ∀ i j : ι, ω (x i + x j) = ω (x i) + ω (x j) := by
  rw [ae_all_iff]
  intro i
  rw [ae_all_iff]
  intro j
  exact ae_eval_add μ ν h (x i) (x j)

/-- For any countable family `x : ι → E` (`[Countable ι]`), `ν`-almost every
`ω : E → ℝ` simultaneously preserves differences on all pairs `(x i, x j)`. -/
theorem ae_eval_countable_sub {ι : Type*} [Countable ι]
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (x : ι → E) :
    ∀ᵐ ω ∂ν, ∀ i j : ι, ω (x i - x j) = ω (x i) - ω (x j) := by
  rw [ae_all_iff]
  intro i
  rw [ae_all_iff]
  intro j
  exact ae_eval_sub μ ν h (x i) (x j)

/-- **Simultaneous `ℚ`-homogeneity on a countable family.** Since `ℚ` and `ι` are
countable, `ν`-almost every `ω : E → ℝ` simultaneously satisfies
`ω ((q : ℝ) • x i) = (q : ℝ) * ω (x i)` for all `q : ℚ` and `i : ι`. -/
theorem ae_eval_countable_rat_smul {ι : Type*} [Countable ι]
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (x : ι → E) :
    ∀ᵐ ω ∂ν, ∀ (q : ℚ) (i : ι), ω ((q : ℝ) • x i) = (q : ℝ) * ω (x i) := by
  rw [ae_all_iff]
  intro q
  rw [ae_all_iff]
  intro i
  exact ae_eval_smul μ ν h (q : ℝ) (x i)

/-- **Simultaneous `ℚ`-linear-combination preservation over a countable family.**
For any countable family `x : ι → E` (`[Countable ι]`), `ν`-almost every
`ω : E → ℝ` simultaneously preserves every finite rational linear combination
`∑ k : Fin n, (q k : ℝ) • x (idx k)` across all `n : ℕ`, `idx : Fin n → ι`,
and `q : Fin n → ℚ`. -/
theorem ae_eval_countable_rat_linearCombination {ι : Type*} [Countable ι]
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ) (x : ι → E) :
    ∀ᵐ ω ∂ν, ∀ (n : ℕ) (idx : Fin n → ι) (q : Fin n → ℚ),
      ω (∑ k : Fin n, (q k : ℝ) • x (idx k)) = ∑ k : Fin n, (q k : ℝ) * ω (x (idx k)) := by
  rw [ae_all_iff]
  intro n
  rw [ae_all_iff]
  intro idx
  rw [ae_all_iff]
  intro q
  exact ae_eval_linearCombination μ ν h (fun k => x (idx k)) (fun k => (q k : ℝ))

/-- **Deterministic upgrade from `ℚ`-homogeneity to `ℝ`-homogeneity along a ray.**
If `r ↦ ω (r • x)` is continuous on `ℝ` and agrees with `r ↦ r * ω x` at every
rational `q : ℚ`, then `ω (r • x) = r * ω x` for all `r : ℝ` by density of `ℚ`
in `ℝ` (`Rat.denseRange_cast.equalizer`). -/
theorem real_smul_of_rat_smul_of_continuous_ray {ω : E → ℝ} {x : E}
    (hcont : Continuous (fun r : ℝ => ω (r • x)))
    (hq : ∀ q : ℚ, ω ((q : ℝ) • x) = (q : ℝ) * ω x) (r : ℝ) :
    ω (r • x) = r * ω x := by
  have heq : (fun t : ℝ => ω (t • x)) = (fun t : ℝ => t * ω x) :=
    Rat.denseRange_cast.equalizer hcont (continuous_id.mul continuous_const) (funext hq)
  exact congrFun heq r

section TopologicalUpgrade

variable [TopologicalSpace E] [ContinuousSMul ℝ E]

/-- If `ω : E → ℝ` is continuous and `ℚ`-homogeneous along `x : E`, then `ω` is
`ℝ`-homogeneous along `x`. -/
theorem real_smul_of_rat_smul_of_continuous {ω : E → ℝ} {x : E}
    (hω : Continuous ω) (hq : ∀ q : ℚ, ω ((q : ℝ) • x) = (q : ℝ) * ω x) (r : ℝ) :
    ω (r • x) = r * ω x :=
  real_smul_of_rat_smul_of_continuous_ray
    (hω.comp (continuous_id.smul continuous_const)) hq r

/-- **Countable-family simultaneous `ℝ`-homogeneity under almost-everywhere continuity.**
If `ExtendsAlg ν μ` and `ν`-almost every `ω` is continuous on `E`, then for any
countable family `x : ι → E` (`[Countable ι]`), `ν`-almost every `ω` simultaneously
satisfies `ω (r • x i) = r * ω (x i)` for all `r : ℝ` and all `i : ι`. -/
theorem ae_eval_countable_real_smul_of_ae_continuous {ι : Type*} [Countable ι]
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (hcont : ∀ᵐ ω ∂ν, Continuous ω) (x : ι → E) :
    ∀ᵐ ω ∂ν, ∀ (r : ℝ) (i : ι), ω (r • x i) = r * ω (x i) := by
  filter_upwards [hcont, ae_eval_countable_rat_smul μ ν h x] with ω hω hq r i
  exact real_smul_of_rat_smul_of_continuous hω (fun q => hq q i) r

variable [ContinuousAdd E]

/-- If `ω : E → ℝ` is continuous and preserves every rational linear combination
of a finite family `f : Fin n → E`, then `ω` preserves every real linear
combination of `f` (by `DenseRange.piMap` for `(↑) : ℚ → ℝ`). -/
theorem real_linearCombination_of_rat_linearCombination_of_continuous
    {n : ℕ} {ω : E → ℝ} {f : Fin n → E} (hω : Continuous ω)
    (hq : ∀ q : Fin n → ℚ, ω (∑ i, (q i : ℝ) • f i) = ∑ i, (q i : ℝ) * ω (f i))
    (c : Fin n → ℝ) :
    ω (∑ i, c i • f i) = ∑ i, c i * ω (f i) := by
  have hd : DenseRange (Pi.map (fun _ : Fin n => ((↑) : ℚ → ℝ))) :=
    DenseRange.piMap (fun _ => Rat.denseRange_cast)
  have hF : Continuous (fun v : Fin n → ℝ => ω (∑ i, v i • f i)) :=
    hω.comp (continuous_finset_sum Finset.univ fun i _ =>
      (continuous_apply i).smul continuous_const)
  have hG : Continuous (fun v : Fin n → ℝ => ∑ i, v i * ω (f i)) :=
    continuous_finset_sum Finset.univ fun i _ =>
      (continuous_apply i).mul continuous_const
  have heq := hd.equalizer hF hG (funext hq)
  exact congrFun heq c

/-- **Simultaneous `ℝ`-linear-combination preservation over a countable family
under almost-everywhere continuity.** If `ExtendsAlg ν μ` and `ν`-almost every
`ω : E → ℝ` is continuous, then for any countable family `x : ι → E` (`[Countable ι]`),
`ν`-almost every `ω` simultaneously preserves all finite real linear combinations
`∑ k : Fin n, c k • x (idx k)` across all `n : ℕ`, `idx : Fin n → ι`, and
`c : Fin n → ℝ`. -/
theorem ae_eval_countable_real_linearCombination_of_ae_continuous {ι : Type*} [Countable ι]
    (μ : CylindricalMeasure E) (ν : Measure (E → ℝ)) (h : ExtendsAlg ν μ)
    (hcont : ∀ᵐ ω ∂ν, Continuous ω) (x : ι → E) :
    ∀ᵐ ω ∂ν, ∀ (n : ℕ) (idx : Fin n → ι) (c : Fin n → ℝ),
      ω (∑ k : Fin n, c k • x (idx k)) = ∑ k : Fin n, c k * ω (x (idx k)) := by
  filter_upwards [hcont, ae_eval_countable_rat_linearCombination μ ν h x] with ω hω hq n idx c
  exact real_linearCombination_of_rat_linearCombination_of_continuous hω (hq n idx) c

end TopologicalUpgrade

/-! ### Bridge from `WeakDual ℝ E` to the algebraic product `E → ℝ` -/

section WeakDualBridge

variable [TopologicalSpace E]

/-- The canonical function coercion `WeakDual ℝ E → (E → ℝ)` is measurable from
`WeakDual.cylinderMeasurableSpace` to the product σ-algebra `MeasurableSpace.pi`. -/
theorem _root_.PhysProof.WeakDual.measurable_coeFn :
    Measurable (fun ω : WeakDual ℝ E => (ω : E → ℝ)) :=
  measurable_pi_lambda _ fun f => WeakDual.measurable_eval f

/-- Pushing forward a measure `ν_dual` on `WeakDual ℝ E` that satisfies
`CylindricalMeasure.Extends ν_dual μ` along the coercion `WeakDual ℝ E → (E → ℝ)`
yields an algebraic product extension `ExtendsAlg _ μ`. -/
theorem extendsAlg_map_coeFn_of_extends (μ : CylindricalMeasure E)
    (ν_dual : Measure (WeakDual ℝ E)) (h : CylindricalMeasure.Extends ν_dual μ) :
    ExtendsAlg (ν_dual.map (fun ω : WeakDual ℝ E => (ω : E → ℝ))) μ := by
  intro n f
  rw [Measure.map_map (measurable_evalFamily f) WeakDual.measurable_coeFn]
  exact h n f

/-- Whenever `ν_dual` on `WeakDual ℝ E` satisfies `Extends ν_dual μ` and `ν_alg` on
`E → ℝ` satisfies `ExtendsAlg ν_alg μ`, the push-forward of `ν_dual` to `E → ℝ`
equals `ν_alg` (by `extendsAlg_unique`). -/
theorem map_coeFn_eq_of_extends_of_extendsAlg (μ : CylindricalMeasure E)
    (ν_dual : Measure (WeakDual ℝ E)) (ν_alg : Measure (E → ℝ))
    (h_dual : CylindricalMeasure.Extends ν_dual μ) (h_alg : ExtendsAlg ν_alg μ) :
    ν_dual.map (fun ω : WeakDual ℝ E => (ω : E → ℝ)) = ν_alg :=
  extendsAlg_unique μ (extendsAlg_map_coeFn_of_extends μ ν_dual h_dual) h_alg

end WeakDualBridge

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

/-- **Explicit characteristic functional of `gaussianLine`:** for every `t : ℝ`,
`gaussianLine.charFn t = exp(-t² / 2)`. Derived from `ProbabilityTheory.charFun_gaussianReal`
without invoking `minlos_extension_axiom`. -/
theorem gaussianLine_charFn (t : ℝ) :
    gaussianLine.charFn t = Complex.exp (-((t : ℂ) ^ 2) / 2) := by
  unfold CylindricalMeasure.charFn gaussianLine
  simp only
  rw [integral_map (measurable_gaussianLineCoords (fun _ : Fin 1 => t)).aemeasurable]
  · have h_eq : (fun x : ℝ => Complex.exp (Complex.I * ((t * x : ℝ) : ℂ))) =
        fun x : ℝ => Complex.exp ((t : ℂ) * (x : ℂ) * Complex.I) := by
      funext x
      push_cast
      ring_nf
    rw [h_eq, ← MeasureTheory.charFun_apply_real, ProbabilityTheory.charFun_gaussianReal]
    congr 1
    push_cast
    ring
  · exact (Complex.continuous_exp.comp (continuous_const.mul
      (Complex.continuous_ofReal.comp (continuous_apply (0 : Fin 1))))).aestronglyMeasurable

/-- `gaussianLine.charFn t` equals the real Gaussian characteristic function
`Real.exp (-(t ^ 2) / 2)` coerced to `ℂ`. -/
theorem gaussianLine_charFn_eq_ofReal (t : ℝ) :
    gaussianLine.charFn t = ((Real.exp (-(t ^ 2) / 2) : ℝ) : ℂ) := by
  rw [gaussianLine_charFn, Complex.ofReal_exp]
  congr 1
  push_cast
  ring

/-- `gaussianLine.charFn 0 = 1`. -/
theorem gaussianLine_charFn_zero : gaussianLine.charFn 0 = 1 := by
  simpa using gaussianLine.charFn_zero

/-- At `t = 1`, `gaussianLine.charFn 1 = exp(-1 / 2)`. -/
theorem gaussianLine_charFn_one : gaussianLine.charFn 1 = Complex.exp (-1 / 2) := by
  rw [gaussianLine_charFn]
  congr 1
  norm_num

/-- `gaussianLine.charFn` is an even function on `ℝ`: `gaussianLine.charFn (-t) = gaussianLine.charFn t`. -/
theorem gaussianLine_charFn_neg (t : ℝ) :
    gaussianLine.charFn (-t) = gaussianLine.charFn t := by
  rw [gaussianLine_charFn, gaussianLine_charFn]
  congr 1
  push_cast
  ring

/-- **Continuity of `gaussianLine.charFn`:** the characteristic functional of the
Gaussian line `t ↦ exp(-t² / 2)` is continuous on `ℝ`, verifying the continuity
hypothesis of `minlos_extension_axiom` on the non-Dirac control. -/
theorem continuous_gaussianLine_charFn : Continuous gaussianLine.charFn := by
  have heq : gaussianLine.charFn = fun t : ℝ => Complex.exp (-((t : ℂ) ^ 2) / 2) :=
    funext gaussianLine_charFn
  rw [heq]
  fun_prop

/-- The real part of `gaussianLine.charFn t` is `Real.exp (-(t ^ 2) / 2)`. -/
theorem re_gaussianLine_charFn (t : ℝ) :
    (gaussianLine.charFn t).re = Real.exp (-(t ^ 2) / 2) := by
  rw [gaussianLine_charFn_eq_ofReal, Complex.ofReal_re]

/-- The real part of `gaussianLine.charFn t` is strictly positive (`re = exp(-t² / 2) > 0`). -/
theorem re_gaussianLine_charFn_pos (t : ℝ) : 0 < (gaussianLine.charFn t).re := by
  rw [re_gaussianLine_charFn]
  exact Real.exp_pos _

/-- The imaginary part of `gaussianLine.charFn t` is identically zero. -/
theorem im_gaussianLine_charFn (t : ℝ) : (gaussianLine.charFn t).im = 0 := by
  rw [gaussianLine_charFn_eq_ofReal, Complex.ofReal_im]

/-- Exact real-part sag of the Gaussian line:
`1 - (gaussianLine.charFn t).re = 1 - Real.exp (-(t ^ 2) / 2)`. -/
theorem one_sub_re_gaussianLine_charFn (t : ℝ) :
    1 - (gaussianLine.charFn t).re = 1 - Real.exp (-(t ^ 2) / 2) := by
  rw [re_gaussianLine_charFn]

/-- **Explicit Sazonov quadratic bound for `gaussianLine`:** for every `t : ℝ`,
`1 - (gaussianLine.charFn t).re ≤ t ^ 2 / 2`, witnessing the second-moment
Sazonov bound with unit variance `σ² = 1`. -/
theorem one_sub_re_gaussianLine_charFn_le_half_sq (t : ℝ) :
    1 - (gaussianLine.charFn t).re ≤ t ^ 2 / 2 := by
  rw [one_sub_re_gaussianLine_charFn]
  have hexp := Real.add_one_le_exp (-(t ^ 2) / 2)
  linarith

/-- **Quadratic increment bound for `gaussianLine.charFn`:** for all `s t : ℝ`,
`‖gaussianLine.charFn s - gaussianLine.charFn t‖² ≤ (s - t)²`. -/
theorem norm_gaussianLine_charFn_sub_charFn_sq_le_sq_sub (s t : ℝ) :
    ‖gaussianLine.charFn s - gaussianLine.charFn t‖ ^ 2 ≤ (s - t) ^ 2 := by
  refine (norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re gaussianLine s t).trans ?_
  linarith [one_sub_re_gaussianLine_charFn_le_half_sq (s - t)]

/-- At the origin, `‖gaussianLine.charFn t - 1‖² ≤ t²` for every `t : ℝ`. -/
theorem norm_gaussianLine_charFn_sub_one_sq_le_sq (t : ℝ) :
    ‖gaussianLine.charFn t - 1‖ ^ 2 ≤ t ^ 2 := by
  refine (norm_charFn_sub_one_sq_le_two_mul_one_sub_re gaussianLine t).trans ?_
  linarith [one_sub_re_gaussianLine_charFn_le_half_sq t]

/-- At `t = 1`, `gaussianLine.charFn 1 ≠ 1` (`exp(-1/2) < 1`), distinguishing the
Gaussian characteristic functional from `diracZero_charFn`. -/
theorem gaussianLine_charFn_one_ne_one : gaussianLine.charFn 1 ≠ 1 := by
  intro h
  have hre := congrArg Complex.re h
  rw [gaussianLine_charFn_eq_ofReal, Complex.ofReal_re, Complex.one_re] at hre
  have hlt : Real.exp (-(1 ^ 2 : ℝ) / 2) < 1 :=
    Real.exp_lt_one_iff.mpr (by norm_num)
  linarith

/-- The characteristic functional of `gaussianLine` is not equal to that of `diracZero`. -/
theorem gaussianLine_charFn_ne_diracZero_charFn :
    gaussianLine.charFn ≠ (diracZero : CylindricalMeasure ℝ).charFn := by
  intro h
  have h1 := congrFun h 1
  rw [diracZero_charFn] at h1
  exact gaussianLine_charFn_one_ne_one h1

/-- Any measure on `ℝ → ℝ` extending the Gaussian line has one-point law
`gaussianReal 0 1` at the test vector `1`. Non-claim (f): this says nothing
about `ω` being multiplication by a scalar simultaneously for all `t : ℝ`. -/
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

/-- Positive control for `ae_eval_smul`: for any measure `ν` on `ℝ → ℝ`
extending `gaussianLine` and any fixed `t : ℝ`, `ω t = t * ω 1` holds `ν`-almost
everywhere. -/
theorem gaussianLine_ae_eval_eq_mul_one (ν : Measure (ℝ → ℝ)) (h : ExtendsAlg ν gaussianLine)
    (t : ℝ) :
    ∀ᵐ ω ∂ν, ω t = t * ω 1 := by
  simpa [smul_eq_mul, mul_one] using ae_eval_smul gaussianLine ν h t (1 : ℝ)

/-- Positive control for `ae_eval_countable_rat_smul`: for any measure `ν` on
`ℝ → ℝ` extending `gaussianLine`, `ν`-almost every `ω` simultaneously satisfies
`ω (q : ℝ) = (q : ℝ) * ω 1` for all `q : ℚ`. -/
theorem gaussianLine_ae_eval_rat_eq_mul_one (ν : Measure (ℝ → ℝ)) (h : ExtendsAlg ν gaussianLine) :
    ∀ᵐ ω ∂ν, ∀ q : ℚ, ω (q : ℝ) = (q : ℝ) * ω 1 := by
  filter_upwards [ae_eval_countable_rat_smul gaussianLine ν h (fun _ : Unit => (1 : ℝ))] with ω hω q
  simpa [smul_eq_mul, mul_one] using hω q ()

/-- Scope / negative control: the ambient space `ℝ → ℝ` contains non-linear
functions (such as `ω x = x ^ 2`) that agree with a linear map at `0` and `1`
(`ω 0 = 0`, `ω 1 = 1`) yet violate `ω 2 = 2 * ω 1`. The almost-everywhere
relation `gaussianLine_ae_eval_eq_mul_one` at `t = 2` therefore uses the
two-point marginal consistency of `gaussianLine` at `(1, 2)`, not merely its
one-point marginals at `0` and `1`. -/
theorem exists_nonlinear_matching_zero_one :
    ∃ ω : ℝ → ℝ, ω 0 = 0 ∧ ω 1 = 1 ∧ ω 2 ≠ 2 * ω 1 :=
  ⟨fun x => x ^ 2, by norm_num, by norm_num, by norm_num⟩

/-- **Indicator projection onto `ℚ ⊆ ℝ`.** Returns `t` when `t` lies in the
range of `(↑) : ℚ → ℝ` and `0` on irrationals. Used as the explicit negative
control showing that `ℚ`-additivity and `ℚ`-homogeneity at every rational do not
imply `ℝ`-homogeneity at `√2` without continuity. -/
def ratProjection (t : ℝ) : ℝ :=
  by classical exact if t ∈ Set.range ((↑) : ℚ → ℝ) then t else 0

/-- `ratProjection` is the identity on every rational number `(q : ℝ)`. -/
theorem ratProjection_ratCast (q : ℚ) : ratProjection (q : ℝ) = (q : ℝ) := by
  simp [ratProjection]

/-- `ratProjection 1 = 1`. -/
theorem ratProjection_one : ratProjection 1 = 1 := by
  simpa using ratProjection_ratCast 1

/-- `ratProjection` is additive on all pairs of rational inputs `(a : ℝ)` and `(b : ℝ)`. -/
theorem ratProjection_rat_add (a b : ℚ) :
    ratProjection ((a : ℝ) + (b : ℝ)) = ratProjection (a : ℝ) + ratProjection (b : ℝ) := by
  rw [← Rat.cast_add, ratProjection_ratCast, ratProjection_ratCast, ratProjection_ratCast,
    Rat.cast_add]

/-- `ratProjection` is `ℚ`-homogeneous on all rational inputs: for every `q x : ℚ`,
`ratProjection ((q : ℝ) * (x : ℝ)) = (q : ℝ) * ratProjection (x : ℝ)`. -/
theorem ratProjection_rat_smul (q x : ℚ) :
    ratProjection ((q : ℝ) * (x : ℝ)) = (q : ℝ) * ratProjection (x : ℝ) := by
  rw [← Rat.cast_mul, ratProjection_ratCast, ratProjection_ratCast, Rat.cast_mul]

/-- `ratProjection (√2) = 0` because `√2` is irrational (`irrational_sqrt_two`). -/
theorem ratProjection_sqrt_two : ratProjection (Real.sqrt 2) = 0 := by
  have hirr : Real.sqrt 2 ∉ Set.range ((↑) : ℚ → ℝ) := irrational_sqrt_two
  simp [ratProjection, hirr]

/-- `ratProjection` violates `ℝ`-homogeneity at `√2`:
`ratProjection (√2) = 0 ≠ √2 * ratProjection 1`. -/
theorem ratProjection_not_real_smul_at_sqrt_two :
    ratProjection (Real.sqrt 2) ≠ Real.sqrt 2 * ratProjection 1 := by
  rw [ratProjection_sqrt_two, ratProjection_one, mul_one]
  exact Ne.symm (Real.sqrt_ne_zero'.mpr (by norm_num))

/-- `ratProjection` is not continuous on `ℝ` (otherwise `real_smul_of_rat_smul_of_continuous`
would force `ratProjection (√2) = √2 * ratProjection 1`). -/
theorem not_continuous_ratProjection : ¬ Continuous ratProjection := by
  intro hcont
  have h1 : ∀ q : ℚ, ratProjection ((q : ℝ) • (1 : ℝ)) = (q : ℝ) * ratProjection 1 := by
    intro q
    simp [smul_eq_mul, ratProjection_ratCast, ratProjection_one]
  have hsqrt := real_smul_of_rat_smul_of_continuous hcont h1 (Real.sqrt 2)
  rw [smul_eq_mul, mul_one] at hsqrt
  exact ratProjection_not_real_smul_at_sqrt_two hsqrt

/-- **Falsifier / negative control for countable `ℚ`-linearity vs `ℝ`-linearity:**
there exists a function `ω : ℝ → ℝ` with `ω 1 = 1` that satisfies `ω (q : ℝ) = q * ω 1`
for every `q : ℚ` and `ω (a + b) = ω a + ω b` for all `a b : ℚ`, yet violates
`ω (√2) = √2 * ω 1`. Consequently, countable-family `ℚ`-linearity (`ae_eval_countable_rat_smul`)
cannot be upgraded to uncountable `ℝ`-linearity on `E → ℝ` without a regularity /
continuity hypothesis on `ω` (`real_smul_of_rat_smul_of_continuous`). -/
theorem exists_ratLinear_not_realLinear_at_sqrt_two :
    ∃ ω : ℝ → ℝ,
      ω 1 = 1 ∧
      (∀ q : ℚ, ω (q : ℝ) = (q : ℝ) * ω 1) ∧
      (∀ a b : ℚ, ω ((a : ℝ) + (b : ℝ)) = ω (a : ℝ) + ω (b : ℝ)) ∧
      ω (Real.sqrt 2) ≠ Real.sqrt 2 * ω 1 :=
  ⟨ratProjection, ratProjection_one,
    fun q => by rw [ratProjection_ratCast, ratProjection_one, mul_one],
    ratProjection_rat_add,
    ratProjection_not_real_smul_at_sqrt_two⟩

/-- Every rational shift `(q : ℝ) + √2` is irrational (`irrational_sqrt_two.ratCast_add q`),
so `ratProjection ((q : ℝ) + √2) = 0`. -/
theorem ratProjection_add_sqrt_two (q : ℚ) :
    ratProjection ((q : ℝ) + Real.sqrt 2) = 0 := by
  have hirr : (q : ℝ) + Real.sqrt 2 ∉ Set.range ((↑) : ℚ → ℝ) :=
    irrational_sqrt_two.ratCast_add q
  simp [ratProjection, hirr]

/-- **Characteristic function of the Dirac evaluation at `ratProjection`.**
Evaluates `t ↦ exp(i ratProjection(t))`. Equal to `exp(i q)` on `ℚ` and `1` on
all irrational inputs; used as the explicit falsifier showing that a
`ℚ`-homogeneous functional on `E → ℝ` need not have a continuous characteristic
function `t ↦ exp(i ω(t))`. -/
def ratProjectionCharFn (t : ℝ) : ℂ :=
  Complex.exp (Complex.I * ((ratProjection t : ℝ) : ℂ))

/-- On every rational `(q : ℝ)`, `ratProjectionCharFn (q : ℝ) = exp(i q)`. -/
theorem ratProjectionCharFn_ratCast (q : ℚ) :
    ratProjectionCharFn (q : ℝ) = Complex.exp (Complex.I * ((q : ℝ) : ℂ)) := by
  simp [ratProjectionCharFn, ratProjection_ratCast]

/-- `ratProjectionCharFn 0 = 1`. -/
theorem ratProjectionCharFn_zero : ratProjectionCharFn 0 = 1 := by
  simpa using ratProjectionCharFn_ratCast 0

/-- `ratProjectionCharFn (√2) = 1` because `ratProjection (√2) = 0`. -/
theorem ratProjectionCharFn_sqrt_two : ratProjectionCharFn (Real.sqrt 2) = 1 := by
  simp [ratProjectionCharFn, ratProjection_sqrt_two]

/-- For every rational `q : ℚ`, `ratProjectionCharFn ((q : ℝ) + √2) = 1`. -/
theorem ratProjectionCharFn_add_sqrt_two (q : ℚ) :
    ratProjectionCharFn ((q : ℝ) + Real.sqrt 2) = 1 := by
  simp [ratProjectionCharFn, ratProjection_add_sqrt_two]

/-- **Discontinuity of `ratProjectionCharFn` (HB 758 falsifier).**
Even though `ratProjection` is `ℚ`-additive and `ℚ`-homogeneous on `ℚ`, the
induced exponential evaluation `t ↦ exp(i ratProjection(t))` is not continuous
on `ℝ`: continuity on the dense irrational translate `ℚ + √2` would force
`ratProjectionCharFn` to be identically `1` on `ℝ`, hence `exp(i q) = 1` for
all `q : ℚ`, hence `exp(i π) = 1` by density of `ℚ` in `ℝ`, contradicting
Euler's identity `exp(i π) = -1`. -/
theorem not_continuous_ratProjectionCharFn : ¬ Continuous ratProjectionCharFn := by
  intro hcont
  have hshift_eq : (fun t : ℝ => ratProjectionCharFn (t + Real.sqrt 2)) = fun _ : ℝ => (1 : ℂ) :=
    Rat.denseRange_cast.equalizer
      (hcont.comp (continuous_id.add continuous_const))
      continuous_const
      (funext ratProjectionCharFn_add_sqrt_two)
  have hconst_one : ∀ t : ℝ, ratProjectionCharFn t = 1 := by
    intro t
    have ht := congrFun hshift_eq (t - Real.sqrt 2)
    simpa [sub_add_cancel] using ht
  have hrat_exp : ∀ q : ℚ, Complex.exp (Complex.I * ((q : ℝ) : ℂ)) = 1 := by
    intro q
    rw [← ratProjectionCharFn_ratCast, hconst_one]
  have hexp_eq : (fun t : ℝ => Complex.exp (Complex.I * (t : ℂ))) = fun _ : ℝ => (1 : ℂ) :=
    Rat.denseRange_cast.equalizer
      (Complex.continuous_exp.comp (continuous_const.mul Complex.continuous_ofReal))
      continuous_const
      (funext hrat_exp)
  have hpi : Complex.exp (Complex.I * (Real.pi : ℂ)) = 1 := congrFun hexp_eq Real.pi
  rw [mul_comm, Complex.exp_pi_mul_I] at hpi
  norm_num at hpi

/-- Ray-scaled characteristic functional of `gaussianLine`:
`gaussianLine.charFn (s • t) = exp(-((s * t)²) / 2)`. -/
theorem gaussianLine_charFn_smul (s t : ℝ) :
    gaussianLine.charFn (s • t) = Complex.exp (-((s * t : ℂ) ^ 2) / 2) := by
  rw [smul_eq_mul, gaussianLine_charFn]
  push_cast
  rfl

/-- Ray-scaled quadratic Sazonov bound for `gaussianLine`:
`1 - (gaussianLine.charFn (s • t)).re ≤ (s² / 2) * t²`. -/
theorem one_sub_re_gaussianLine_charFn_smul_le (s t : ℝ) :
    1 - (gaussianLine.charFn (s • t)).re ≤ (s ^ 2 / 2) * t ^ 2 := by
  rw [smul_eq_mul]
  have hle := one_sub_re_gaussianLine_charFn_le_half_sq (s * t)
  linarith [show (s * t) ^ 2 / 2 = (s ^ 2 / 2) * t ^ 2 by ring]

/-- Ray-scaled squared chord bound for `gaussianLine`:
`‖gaussianLine.charFn (s • t) - 1‖² ≤ s² * t²`. -/
theorem norm_gaussianLine_charFn_smul_sub_one_sq_le (s t : ℝ) :
    ‖gaussianLine.charFn (s • t) - 1‖ ^ 2 ≤ s ^ 2 * t ^ 2 := by
  rw [smul_eq_mul]
  have hle := norm_gaussianLine_charFn_sub_one_sq_le_sq (s * t)
  linarith [show (s * t) ^ 2 = s ^ 2 * t ^ 2 by ring]

/-- **Explicit nonlinear configuration witness at `x = 2` (HB 761 falsifier):**
vanishes at `0` and `1` (`ω 0 = 0`, `ω 1 = 0`) and takes value `π` at `2`.
Demonstrates that `1 - cos(ω(t • f))` cannot be rewritten pointwise to
`1 - cos(t * ω(f))` on `E → ℝ`, confirming that `one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg`
essentially requires `ae_eval_smul`. -/
noncomputable def nonlinearPiAtTwo (x : ℝ) : ℝ :=
  if x = 2 then Real.pi else 0

/-- `nonlinearPiAtTwo 0 = 0`. -/
theorem nonlinearPiAtTwo_zero : nonlinearPiAtTwo 0 = 0 := by
  simp [nonlinearPiAtTwo]

/-- `nonlinearPiAtTwo 1 = 0`. -/
theorem nonlinearPiAtTwo_one : nonlinearPiAtTwo 1 = 0 := by
  simp [nonlinearPiAtTwo]

/-- `nonlinearPiAtTwo 2 = π`. -/
theorem nonlinearPiAtTwo_two : nonlinearPiAtTwo 2 = Real.pi := by
  simp [nonlinearPiAtTwo]

/-- **Pointwise cosine-sag ray-scaling falsifier (HB 761):**
for `ω = nonlinearPiAtTwo`, `1 - cos(ω(2 • 1)) = 2 ≠ 0 = 1 - cos(2 * ω(1))`. -/
theorem one_sub_cos_nonlinearPiAtTwo_smul_two_ne :
    1 - Real.cos (nonlinearPiAtTwo ((2 : ℝ) • (1 : ℝ))) ≠
      1 - Real.cos (2 * nonlinearPiAtTwo 1) := by
  rw [smul_eq_mul, mul_one, nonlinearPiAtTwo_two, nonlinearPiAtTwo_one,
    mul_zero, Real.cos_pi, Real.cos_zero]
  norm_num

/-- **Existential falsifier for pointwise cosine-sag ray scaling on `E → ℝ` (HB 761):**
there exists `ω : ℝ → ℝ` with `ω 0 = 0` and `ω 1 = 0` such that
`1 - cos(ω(2 • 1)) ≠ 1 - cos(2 * ω 1)`. -/
theorem exists_omega_one_sub_cos_smul_ne :
    ∃ ω : ℝ → ℝ,
      ω 0 = 0 ∧
      ω 1 = 0 ∧
      1 - Real.cos (ω ((2 : ℝ) • (1 : ℝ))) ≠ 1 - Real.cos (2 * ω 1) :=
  ⟨nonlinearPiAtTwo, nonlinearPiAtTwo_zero, nonlinearPiAtTwo_one,
    one_sub_cos_nonlinearPiAtTwo_smul_two_ne⟩

/-- Dyadic-power characteristic functional of `gaussianLine` (HB 762 control):
`gaussianLine.charFn (((2 : ℝ) ^ n) • t) = exp(-((4 : ℂ) ^ n * t²) / 2)`. -/
theorem gaussianLine_charFn_two_pow_smul (n : ℕ) (t : ℝ) :
    gaussianLine.charFn (((2 : ℝ) ^ n) • t) =
      Complex.exp (-(((4 : ℂ) ^ n * (t : ℂ) ^ 2)) / 2) := by
  rw [gaussianLine_charFn_smul]
  congr 1
  have h4 : (4 : ℂ) = (2 : ℂ) ^ 2 := by norm_num
  rw [h4, ← pow_mul, mul_comm 2 n, pow_mul]
  push_cast
  ring

/-- Natural-number multiple characteristic functional of `gaussianLine`:
`gaussianLine.charFn ((n : ℝ) • t) = exp(-((n : ℂ)² * t²) / 2)`. -/
theorem gaussianLine_charFn_nat_smul (n : ℕ) (t : ℝ) :
    gaussianLine.charFn ((n : ℝ) • t) =
      Complex.exp (-(((n : ℂ) ^ 2 * (t : ℂ) ^ 2)) / 2) := by
  rw [gaussianLine_charFn_smul]
  congr 1
  push_cast
  ring

/-- Dyadic-power real-part sag bound for `gaussianLine` (HB 762 control):
`1 - (gaussianLine.charFn (((2 : ℝ) ^ n) • t)).re ≤`
`(4 : ℝ) ^ n * (1 - (gaussianLine.charFn t).re)`. -/
theorem one_sub_re_gaussianLine_charFn_two_pow_smul_le (n : ℕ) (t : ℝ) :
    1 - (gaussianLine.charFn (((2 : ℝ) ^ n) • t)).re ≤
      (4 : ℝ) ^ n * (1 - (gaussianLine.charFn t).re) :=
  one_sub_re_charFn_two_pow_smul_le gaussianLine n t

/-- Natural-number multiple real-part sag bound for `gaussianLine` (HB 762 control):
`1 - (gaussianLine.charFn ((n : ℝ) • t)).re ≤ (n : ℝ) ^ 2 * (1 - (gaussianLine.charFn t).re)`. -/
theorem one_sub_re_gaussianLine_charFn_nat_smul_le (n : ℕ) (t : ℝ) :
    1 - (gaussianLine.charFn ((n : ℝ) • t)).re ≤
      (n : ℝ) ^ 2 * (1 - (gaussianLine.charFn t).re) :=
  one_sub_re_charFn_nat_smul_le gaussianLine n t

/-- Integer-multiple real-part sag bound for `gaussianLine` (HB 762 control):
`1 - (gaussianLine.charFn ((k : ℝ) • t)).re ≤ (k : ℝ) ^ 2 * (1 - (gaussianLine.charFn t).re)`. -/
theorem one_sub_re_gaussianLine_charFn_int_smul_le (k : ℤ) (t : ℝ) :
    1 - (gaussianLine.charFn ((k : ℝ) • t)).re ≤
      (k : ℝ) ^ 2 * (1 - (gaussianLine.charFn t).re) :=
  one_sub_re_charFn_int_smul_le gaussianLine k t

/-- Dyadic-power quadratic Sazonov bound for `gaussianLine`:
`1 - (gaussianLine.charFn (((2 : ℝ) ^ n) • t)).re ≤ ((4 : ℝ) ^ n / 2) * t²`. -/
theorem one_sub_re_gaussianLine_charFn_two_pow_smul_le_half_sq (n : ℕ) (t : ℝ) :
    1 - (gaussianLine.charFn (((2 : ℝ) ^ n) • t)).re ≤
      ((4 : ℝ) ^ n / 2) * t ^ 2 := by
  refine (one_sub_re_gaussianLine_charFn_smul_le ((2 : ℝ) ^ n) t).trans ?_
  have h4 : ((2 : ℝ) ^ n) ^ 2 = (4 : ℝ) ^ n := by
    have h : (4 : ℝ) = (2 : ℝ) ^ 2 := by norm_num
    rw [h, ← pow_mul, mul_comm n 2, pow_mul]
  rw [h4]

/-- Natural-number multiple quadratic Sazonov bound for `gaussianLine`:
`1 - (gaussianLine.charFn ((n : ℝ) • t)).re ≤ ((n : ℝ)² / 2) * t²`. -/
theorem one_sub_re_gaussianLine_charFn_nat_smul_le_half_sq (n : ℕ) (t : ℝ) :
    1 - (gaussianLine.charFn ((n : ℝ) • t)).re ≤
      ((n : ℝ) ^ 2 / 2) * t ^ 2 :=
  one_sub_re_gaussianLine_charFn_smul_le (n : ℝ) t

/-- Dyadic-power squared chord bound for `gaussianLine`:
`‖gaussianLine.charFn (((2 : ℝ) ^ n) • t) - 1‖² ≤ (4 : ℝ) ^ n * t²`. -/
theorem norm_gaussianLine_charFn_two_pow_smul_sub_one_sq_le (n : ℕ) (t : ℝ) :
    ‖gaussianLine.charFn (((2 : ℝ) ^ n) • t) - 1‖ ^ 2 ≤ (4 : ℝ) ^ n * t ^ 2 := by
  refine (norm_gaussianLine_charFn_smul_sub_one_sq_le ((2 : ℝ) ^ n) t).trans ?_
  have h4 : ((2 : ℝ) ^ n) ^ 2 = (4 : ℝ) ^ n := by
    have h : (4 : ℝ) = (2 : ℝ) ^ 2 := by norm_num
    rw [h, ← pow_mul, mul_comm n 2, pow_mul]
  rw [h4]

/-- Natural-number multiple squared chord bound for `gaussianLine`:
`‖gaussianLine.charFn ((n : ℝ) • t) - 1‖² ≤ (n : ℝ)² * t²`. -/
theorem norm_gaussianLine_charFn_nat_smul_sub_one_sq_le (n : ℕ) (t : ℝ) :
    ‖gaussianLine.charFn ((n : ℝ) • t) - 1‖ ^ 2 ≤ (n : ℝ) ^ 2 * t ^ 2 :=
  norm_gaussianLine_charFn_smul_sub_one_sq_le (n : ℝ) t

/-- Chebyshev–Markov cosine-sag tail bound for `gaussianLine` under any extending
measure `ν` (`ExtendsAlg ν gaussianLine`):
`c * ν.real {ω | c ≤ 1 - cos(s * ω t)} ≤ (s² / 2) * t²`. -/
theorem mul_measureReal_one_sub_cos_ge_le_gaussianLine
    (ν : Measure (ℝ → ℝ)) (h : ExtendsAlg ν gaussianLine) (s c t : ℝ) :
    c * ν.real {ω : ℝ → ℝ | c ≤ 1 - Real.cos (s * ω t)} ≤
      (s ^ 2 / 2) * t ^ 2 :=
  (mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_smul_of_extendsAlg
    gaussianLine ν h s c t).trans (one_sub_re_gaussianLine_charFn_smul_le s t)

/-- Explicit cosine-sag tail probability bound for `gaussianLine` (`0 < c`):
`ν.real {ω | c ≤ 1 - cos(s * ω t)} ≤ ((s² / 2) * t²) / c`. -/
theorem measureReal_one_sub_cos_ge_le_div_gaussianLine
    (ν : Measure (ℝ → ℝ)) (h : ExtendsAlg ν gaussianLine) (s : ℝ) {c : ℝ}
    (hc : 0 < c) (t : ℝ) :
    ν.real {ω : ℝ → ℝ | c ≤ 1 - Real.cos (s * ω t)} ≤
      ((s ^ 2 / 2) * t ^ 2) / c := by
  rw [le_div_iff₀ hc, mul_comm]
  exact mul_measureReal_one_sub_cos_ge_le_gaussianLine ν h s c t

/-- **Strict concavity / strict sub-quadrativity of `1 - Re(gaussianLine.charFn)`
under frequency doubling at `t = 1`:**
`1 - (gaussianLine.charFn ((2 : ℝ) • 1)).re < 4 * (1 - (gaussianLine.charFn 1).re)`.
Demonstrates that the Bochner–Lévy doubling constant `4` in `one_sub_re_charFn_two_smul_le`
is a strict inequality for non-degenerate Gaussian rays (`(1 - e^{-1/2})² > 0`). -/
theorem one_sub_re_gaussianLine_charFn_two_smul_one_lt_four_mul :
    1 - (gaussianLine.charFn ((2 : ℝ) • (1 : ℝ))).re <
      4 * (1 - (gaussianLine.charFn 1).re) := by
  rw [smul_eq_mul, mul_one, one_sub_re_gaussianLine_charFn, one_sub_re_gaussianLine_charFn]
  have h1 : -((2 : ℝ) ^ 2) / 2 = (4 : ℕ) * (-((1 : ℝ) ^ 2) / 2) := by norm_num
  rw [h1, Real.exp_nat_mul]
  set u := Real.exp (-((1 : ℝ) ^ 2) / 2)
  have hlt : u < 1 := Real.exp_lt_one_iff.mpr (by norm_num)
  have hpos : 0 < u := Real.exp_pos _
  have hsub : 0 < 1 - u := sub_pos.mpr hlt
  have hfac : 4 * (1 - u) - (1 - u ^ 4) = (1 - u) ^ 2 * (3 + 2 * u + u ^ 2) := by ring
  have hprod : 0 < (1 - u) ^ 2 * (3 + 2 * u + u ^ 2) := by positivity
  linarith

/-- Multi-frequency quadratic Sazonov bound for `gaussianLine`:
`∑ k : Fin m, (1 - (gaussianLine.charFn (s k • t)).re) ≤ (∑ k : Fin m, s k ^ 2 / 2) * t ^ 2`. -/
theorem sum_one_sub_re_gaussianLine_charFn_smul_le {m : ℕ} (s : Fin m → ℝ) (t : ℝ) :
    ∑ k : Fin m, (1 - (gaussianLine.charFn (s k • t)).re) ≤
      (∑ k : Fin m, (s k ^ 2 / 2)) * t ^ 2 := by
  rw [Finset.sum_mul]
  exact Finset.sum_le_sum fun k _ => one_sub_re_gaussianLine_charFn_smul_le (s k) t

/-- Multi-frequency Chebyshev–Markov cosine-sag tail bound for `gaussianLine` under any
extending measure `ν` (`ExtendsAlg ν gaussianLine`):
`c * ν.real {ω | c ≤ ∑ k : Fin m, (1 - cos(s k * ω t))} ≤ (∑ k : Fin m, s k ^ 2 / 2) * t ^ 2`. -/
theorem mul_measureReal_sum_one_sub_cos_ge_le_gaussianLine
    (ν : Measure (ℝ → ℝ)) (h : ExtendsAlg ν gaussianLine)
    {m : ℕ} (s : Fin m → ℝ) (c t : ℝ) :
    c * ν.real {ω : ℝ → ℝ | c ≤ ∑ k : Fin m, (1 - Real.cos (s k * ω t))} ≤
      (∑ k : Fin m, (s k ^ 2 / 2)) * t ^ 2 :=
  (mul_measureReal_sum_one_sub_cos_ge_le_sum_one_sub_re_charFn_smul_of_extendsAlg
    gaussianLine ν h s c t).trans (sum_one_sub_re_gaussianLine_charFn_smul_le s t)

/-- Evaluating the guarded Lévy kernel `levyKernel (T * ω f)` at the zero sample
path `ω = 0 : E → ℝ` yields `0` for every bandwidth `T` and probe `f`. -/
@[simp]
theorem levyKernel_smul_eval_zero (T : ℝ) (f : E) :
    levyKernel (T * (0 : E → ℝ) f) = 0 := by
  simp

/-- Under the real Dirac measure `Measure.dirac (0 : ℝ)`, the expected guarded
Lévy kernel `∫ x, levyKernel (T * x) d(dirac 0)` vanishes identically. -/
theorem integral_levyKernel_dirac_zero_real (T : ℝ) :
    ∫ x : ℝ, levyKernel (T * x) ∂(Measure.dirac (0 : ℝ)) = 0 := by
  rw [integral_dirac]
  simp

/-! ### Inline checks -/

section Checks

#check @marginal_comp
#check @finsetMarginal_isProjective
#check @exists_unique_productExtension
#check @isProjectiveLimit_iff_extendsAlg
#check @extendsAlg_unique
#check @exists_extendsAlg
#check @exists_unique_extendsAlg
#check @charFn_eq_integral_of_extendsAlg
#check @charFn_eq_of_ae_eval_eq
#check @charFn_neg
#check @charFn_sub_symm
#check @norm_charFn_le_one
#check @sum_charFn_sub_eq_integral_norm_sq_of_extendsAlg
#check @re_sum_charFn_sub_nonneg
#check @im_sum_charFn_sub_eq_zero
#check @norm_cexp_I_mul_ofReal_sub_one_eq
#check @norm_cexp_I_mul_ofReal_sub_one_le_min
#check @norm_cexp_I_mul_ofReal_sub_one_pi
#check @norm_cexp_I_mul_ofReal_sub_one_two_pi
#check @norm_cexp_I_mul_ofReal_sub_one_lt_abs_at_pi
#check @norm_charFn_sub_charFn_le_integral_min_of_extendsAlg
#check @norm_charFn_sub_one_le_integral_min_of_extendsAlg
#check @norm_charFn_sub_charFn_le_integral_abs_of_extendsAlg
#check @norm_charFn_sub_charFn_le_two
#check @diracZero_charFn
#check @one_sub_re_cexp_I_mul_ofReal_eq_half_norm_sub_one_sq
#check @one_sub_re_cexp_I_mul_ofReal_le_min
#check @one_sub_re_cexp_I_mul_ofReal_lt_half_sq_at_two_pi
#check @re_charFn_eq_integral_cos_of_extendsAlg
#check @im_charFn_eq_integral_sin_of_extendsAlg
#check @one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg
#check @one_sub_re_charFn_le_integral_min_sq_of_extendsAlg
#check @one_sub_re_charFn_le_integral_half_sq_of_extendsAlg
#check @norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re
#check @norm_charFn_sub_charFn_sq_le_integral_sq_of_extendsAlg
#check @re_charFn_smul_eq_integral_cos_of_extendsAlg
#check @im_charFn_smul_eq_integral_sin_of_extendsAlg
#check @one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg
#check @one_sub_re_charFn_smul_le_half_sq_mul_integral_sq_of_extendsAlg
#check @norm_charFn_smul_sub_one_sq_le_sq_mul_integral_sq_of_extendsAlg
#check @norm_charFn_smul_sub_charFn_smul_sq_le_sq_sub_mul_integral_sq_of_extendsAlg
#check @one_sub_cos_add_add_one_sub_cos_sub_eq
#check @one_sub_re_charFn_add_add_one_sub_re_charFn_sub_le
#check @one_sub_re_charFn_add_le
#check @one_sub_re_charFn_sub_le
#check @one_sub_re_charFn_two_smul_le
#check @norm_charFn_sub_charFn_sq_le_four_mul_one_sub_re_add
#check @norm_charFn_two_smul_sub_one_sq_le_eight_mul_one_sub_re
#check @abs_sin_nat_mul_le
#check @one_sub_cos_nat_mul_le
#check @one_sub_cos_int_mul_le
#check @one_sub_cos_two_pow_mul_le
#check @one_sub_cos_two_mul_eq
#check @one_sub_re_charFn_two_pow_smul_le
#check @one_sub_re_charFn_nat_smul_le
#check @one_sub_re_charFn_int_smul_le
#check @norm_charFn_two_pow_smul_sub_one_sq_le
#check @norm_charFn_nat_smul_sub_one_sq_le
#check @one_sub_re_charFn_smul_le_integral_min_sq_of_extendsAlg
#check @mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_smul_of_extendsAlg
#check @measureReal_one_sub_cos_ge_le_div_of_extendsAlg
#check @mul_measureReal_one_sub_cos_ge_le_half_sq_mul_integral_sq_of_extendsAlg
#check @one_sub_cos_two_mul_gt_two_mul_at_pi_div_three
#check @exists_t_one_sub_cos_two_mul_gt_two_mul
#check @exists_tail_point_one_sub_cos_resonant_eq_zero
#check @levyKernel
#check @one_sub_sin_div_zero_ne_levyKernel_zero
#check @half_le_levyKernel_of_two_le_abs
#check @half_le_levyKernel_two_div_mul_of_le_abs
#check @levyKernel_two_pi_mul_int
#check @one_sub_cos_lt_levyKernel_at_two_pi
#check @measureReal_abs_eval_ge_le_two_mul_integral_levyKernel
#check @measureReal_abs_eval_ge_two_div_le_two_mul_integral_levyKernel
#check @one_sub_cos_add_one_sub_cos_half_two_pi
#check @sum_one_sub_re_charFn_smul_eq_integral_of_extendsAlg
#check @mul_measureReal_sum_one_sub_cos_ge_le_sum_one_sub_re_charFn_smul_of_extendsAlg
#check @sum_one_sub_re_charFn_two_pow_smul_le
#check @sum_one_sub_re_charFn_nat_smul_le
#check @gaussianLine_charFn
#check @continuous_gaussianLine_charFn
#check @one_sub_re_gaussianLine_charFn_le_half_sq
#check @norm_gaussianLine_charFn_sub_charFn_sq_le_sq_sub
#check @gaussianLine_charFn_ne_diracZero_charFn
#check @one_sub_re_gaussianLine_charFn_smul_le
#check @one_sub_cos_nonlinearPiAtTwo_smul_two_ne
#check @exists_omega_one_sub_cos_smul_ne
#check @gaussianLine_charFn_two_pow_smul
#check @one_sub_re_gaussianLine_charFn_two_pow_smul_le
#check @one_sub_re_gaussianLine_charFn_nat_smul_le
#check @mul_measureReal_one_sub_cos_ge_le_gaussianLine
#check @one_sub_re_gaussianLine_charFn_two_smul_one_lt_four_mul
#check @sum_one_sub_re_gaussianLine_charFn_smul_le
#check @mul_measureReal_sum_one_sub_cos_ge_le_gaussianLine
#check @levyKernel_smul_eval_zero
#check @integral_levyKernel_dirac_zero_real
#check @map_linearCombination_sub_eq_dirac_zero
#check @ae_eval_linearCombination
#check @ae_eval_countable_linearCombination
#check @ae_eval_countable_rat_smul
#check @ae_eval_countable_rat_linearCombination
#check @ae_eval_countable_real_smul_of_ae_continuous
#check @ae_eval_countable_real_linearCombination_of_ae_continuous
#check @extendsAlg_map_coeFn_of_extends
#check @map_coeFn_eq_of_extends_of_extendsAlg
#check @exists_ratLinear_not_realLinear_at_sqrt_two
#check @not_continuous_ratProjectionCharFn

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
assert_no_sorry isProjectiveLimit_of_extendsAlg
assert_no_sorry isProjectiveLimit_iff_extendsAlg
assert_no_sorry extendsAlg_unique
assert_no_sorry exists_extendsAlg
assert_no_sorry exists_unique_extendsAlg
assert_no_sorry charFn_eq_integral_of_extendsAlg
assert_no_sorry measurable_cexp_eval
assert_no_sorry aestronglyMeasurable_cexp_eval
assert_no_sorry norm_cexp_eval
assert_no_sorry integrable_cexp_eval
assert_no_sorry charFn_eq_of_ae_eval_eq
assert_no_sorry map_linearCombination_sub_eq_dirac_zero
assert_no_sorry ae_eval_linearCombination
assert_no_sorry ae_eval_zero
assert_no_sorry ae_eval_smul
assert_no_sorry ae_eval_add
assert_no_sorry ae_eval_sub
assert_no_sorry ae_eval_neg
assert_no_sorry charFn_zero_of_extendsAlg
assert_no_sorry charFn_smul_eq_integral_of_extendsAlg
assert_no_sorry charFn_add_eq_integral_of_extendsAlg
assert_no_sorry charFn_sub_eq_integral_of_extendsAlg
assert_no_sorry charFn_linearCombination_eq_integral_of_extendsAlg
assert_no_sorry cexp_I_mul_neg_ofReal
assert_no_sorry cexp_I_mul_sub_ofReal
assert_no_sorry charFn_sub_eq_integral_mul_conj_of_extendsAlg
assert_no_sorry charFn_neg
assert_no_sorry charFn_sub_symm
assert_no_sorry norm_charFn_le_one
assert_no_sorry sum_charFn_sub_eq_integral_norm_sq_of_extendsAlg
assert_no_sorry re_sum_charFn_sub_nonneg
assert_no_sorry im_sum_charFn_sub_eq_zero
assert_no_sorry norm_cexp_I_mul_ofReal_sub_one_eq
assert_no_sorry norm_cexp_I_mul_ofReal_sub_one_le_abs
assert_no_sorry norm_cexp_I_mul_ofReal_sub_one_le_two
assert_no_sorry norm_cexp_I_mul_ofReal_sub_one_le_min
assert_no_sorry norm_cexp_I_mul_ofReal_sub_eq
assert_no_sorry norm_cexp_I_mul_ofReal_sub_le_abs
assert_no_sorry norm_cexp_I_mul_ofReal_sub_le_two
assert_no_sorry norm_cexp_I_mul_ofReal_sub_le_min
assert_no_sorry norm_cexp_I_mul_ofReal_sub_one_pi
assert_no_sorry norm_cexp_I_mul_ofReal_sub_one_two_pi
assert_no_sorry norm_cexp_I_mul_ofReal_sub_one_lt_abs_at_pi
assert_no_sorry charFn_sub_charFn_eq_integral_of_extendsAlg
assert_no_sorry integrable_norm_cexp_eval_sub_one
assert_no_sorry norm_charFn_sub_charFn_le_integral_norm_of_extendsAlg
assert_no_sorry measurable_min_two_abs_eval
assert_no_sorry integrable_min_two_abs_eval
assert_no_sorry norm_charFn_sub_charFn_le_integral_min_of_extendsAlg
assert_no_sorry norm_charFn_sub_one_le_integral_min_of_extendsAlg
assert_no_sorry norm_charFn_sub_charFn_le_integral_abs_of_extendsAlg
assert_no_sorry norm_charFn_sub_one_le_integral_abs_of_extendsAlg
assert_no_sorry norm_charFn_sub_charFn_le_two
assert_no_sorry norm_charFn_sub_one_le_two
assert_no_sorry diracZero_charFn
assert_no_sorry re_cexp_I_mul_ofReal
assert_no_sorry im_cexp_I_mul_ofReal
assert_no_sorry norm_cexp_I_mul_ofReal_sub_one_sq
assert_no_sorry norm_cexp_I_mul_ofReal_sub_one_sq_eq_two_mul_one_sub_cos
assert_no_sorry one_sub_cos_eq_two_mul_sin_half_sq
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_eq_one_sub_cos
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_eq_two_mul_sin_half_sq
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_eq_half_norm_sub_one_sq
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_nonneg
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_le_two
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_le_half_sq
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_le_min
assert_no_sorry one_sub_cos_le_half_sq
assert_no_sorry one_sub_cos_le_min
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_zero
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_pi
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_two_pi
assert_no_sorry one_sub_re_cexp_I_mul_ofReal_lt_half_sq_at_two_pi
assert_no_sorry integrable_re_cexp_eval
assert_no_sorry integrable_one_sub_re_cexp_eval
assert_no_sorry re_charFn_eq_integral_re_of_extendsAlg
assert_no_sorry re_charFn_eq_integral_cos_of_extendsAlg
assert_no_sorry im_charFn_eq_integral_sin_of_extendsAlg
assert_no_sorry one_sub_re_charFn_eq_integral_of_extendsAlg
assert_no_sorry one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg
assert_no_sorry one_sub_re_charFn_eq_integral_two_mul_sin_half_sq_of_extendsAlg
assert_no_sorry integral_norm_cexp_eval_sub_one_sq_of_extendsAlg
assert_no_sorry one_sub_re_charFn_nonneg
assert_no_sorry re_charFn_le_one
assert_no_sorry one_sub_re_charFn_le_two
assert_no_sorry measurable_min_two_half_sq_eval
assert_no_sorry integrable_min_two_half_sq_eval
assert_no_sorry one_sub_re_charFn_le_integral_min_sq_of_extendsAlg
assert_no_sorry one_sub_re_charFn_le_integral_half_sq_of_extendsAlg
assert_no_sorry norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re
assert_no_sorry norm_charFn_sub_one_sq_le_two_mul_one_sub_re
assert_no_sorry norm_charFn_sub_charFn_sq_le_integral_min_sq_of_extendsAlg
assert_no_sorry norm_charFn_sub_charFn_sq_le_integral_sq_of_extendsAlg
assert_no_sorry norm_charFn_sub_one_sq_le_integral_sq_of_extendsAlg
assert_no_sorry re_charFn_neg_eq
assert_no_sorry im_charFn_neg_eq
assert_no_sorry one_sub_re_charFn_neg_eq
assert_no_sorry re_charFn_sub_symm
assert_no_sorry one_sub_re_charFn_sub_symm
assert_no_sorry re_charFn_smul_eq_integral_re_of_extendsAlg
assert_no_sorry re_charFn_smul_eq_integral_cos_of_extendsAlg
assert_no_sorry im_charFn_smul_eq_integral_sin_of_extendsAlg
assert_no_sorry one_sub_re_charFn_smul_eq_integral_of_extendsAlg
assert_no_sorry one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg
assert_no_sorry one_sub_re_charFn_smul_eq_integral_two_mul_sin_half_sq_of_extendsAlg
assert_no_sorry integral_norm_cexp_smul_eval_sub_one_sq_of_extendsAlg
assert_no_sorry re_charFn_neg_smul_eq
assert_no_sorry im_charFn_neg_smul_eq
assert_no_sorry one_sub_re_charFn_neg_smul_eq
assert_no_sorry integrable_eval_smul_of_extendsAlg
assert_no_sorry integral_abs_eval_smul_of_extendsAlg
assert_no_sorry integrable_sq_eval_smul_of_extendsAlg
assert_no_sorry integral_sq_eval_smul_of_extendsAlg
assert_no_sorry norm_charFn_smul_sub_one_le_integral_abs_of_extendsAlg
assert_no_sorry norm_charFn_smul_sub_charFn_smul_le_abs_sub_mul_integral_abs_of_extendsAlg
assert_no_sorry one_sub_re_charFn_smul_le_half_sq_mul_integral_sq_of_extendsAlg
assert_no_sorry norm_charFn_smul_sub_one_sq_le_sq_mul_integral_sq_of_extendsAlg
assert_no_sorry norm_charFn_smul_sub_charFn_smul_sq_le_two_mul_one_sub_re
assert_no_sorry norm_charFn_smul_sub_charFn_smul_sq_le_sq_sub_mul_integral_sq_of_extendsAlg
assert_no_sorry one_sub_cos_nonneg
assert_no_sorry one_sub_cos_add_add_one_sub_cos_sub_eq
assert_no_sorry one_sub_cos_add_add_one_sub_cos_sub_le
assert_no_sorry one_sub_cos_add_le
assert_no_sorry one_sub_cos_sub_le
assert_no_sorry one_sub_cos_two_mul_le
assert_no_sorry integrable_one_sub_cos_eval
assert_no_sorry one_sub_re_charFn_add_eq_integral_one_sub_cos_of_extendsAlg
assert_no_sorry one_sub_re_charFn_sub_eq_integral_one_sub_cos_of_extendsAlg
assert_no_sorry one_sub_re_charFn_add_add_one_sub_re_charFn_sub_le
assert_no_sorry one_sub_re_charFn_add_le
assert_no_sorry one_sub_re_charFn_sub_le
assert_no_sorry one_sub_re_charFn_two_smul_le
assert_no_sorry norm_charFn_sub_charFn_sq_le_four_mul_one_sub_re_add
assert_no_sorry norm_charFn_two_smul_sub_one_sq_le_eight_mul_one_sub_re
assert_no_sorry abs_sin_add_le
assert_no_sorry abs_sin_sub_le
assert_no_sorry abs_sin_two_mul_le
assert_no_sorry abs_sin_nat_mul_le
assert_no_sorry sin_sq_nat_mul_le
assert_no_sorry one_sub_cos_nat_mul_le
assert_no_sorry one_sub_cos_int_mul_le
assert_no_sorry one_sub_cos_two_pow_mul_le
assert_no_sorry one_sub_cos_two_mul_eq
assert_no_sorry norm_cexp_I_mul_ofReal_nat_mul_sub_one_le
assert_no_sorry norm_cexp_I_mul_ofReal_nat_mul_sub_one_sq_le
assert_no_sorry measurable_one_sub_cos_smul_eval
assert_no_sorry integrable_one_sub_cos_smul_eval
assert_no_sorry one_sub_re_charFn_two_pow_smul_le
assert_no_sorry one_sub_re_charFn_nat_smul_le
assert_no_sorry one_sub_re_charFn_nsmul_le
assert_no_sorry one_sub_re_charFn_int_smul_le
assert_no_sorry one_sub_re_charFn_zsmul_le
assert_no_sorry norm_charFn_two_pow_smul_sub_one_sq_le
assert_no_sorry norm_charFn_nat_smul_sub_one_sq_le
assert_no_sorry norm_charFn_int_smul_sub_one_sq_le
assert_no_sorry measurable_min_two_half_sq_smul_eval
assert_no_sorry integrable_min_two_half_sq_smul_eval
assert_no_sorry one_sub_re_charFn_smul_le_integral_min_sq_of_extendsAlg
assert_no_sorry norm_charFn_smul_sub_one_sq_le_two_mul_integral_min_sq_of_extendsAlg
assert_no_sorry measurableSet_one_sub_cos_smul_eval_ge
assert_no_sorry mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_smul_of_extendsAlg
assert_no_sorry mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_of_extendsAlg
assert_no_sorry measureReal_one_sub_cos_ge_le_div_of_extendsAlg
assert_no_sorry mul_measureReal_one_sub_cos_ge_le_half_sq_mul_integral_sq_of_extendsAlg
assert_no_sorry one_sub_cos_pi_div_three
assert_no_sorry one_sub_cos_two_mul_pi_div_three
assert_no_sorry one_sub_cos_two_mul_gt_two_mul_at_pi_div_three
assert_no_sorry exists_t_one_sub_cos_two_mul_gt_two_mul
assert_no_sorry one_sub_cos_two_pi
assert_no_sorry one_sub_cos_two_pi_mul_int
assert_no_sorry one_sub_cos_two_pi_div_mul_self
assert_no_sorry exists_tail_point_one_sub_cos_resonant_eq_zero
assert_no_sorry levyKernel
assert_no_sorry levyKernel_zero
assert_no_sorry levyKernel_of_ne_zero
assert_no_sorry one_sub_sin_div_zero_eq_one
assert_no_sorry one_sub_sin_div_zero_ne_levyKernel_zero
assert_no_sorry levyKernel_neg
assert_no_sorry levyKernel_abs
assert_no_sorry abs_sin_div_le_one
assert_no_sorry sin_div_le_one
assert_no_sorry neg_one_le_sin_div
assert_no_sorry levyKernel_nonneg
assert_no_sorry levyKernel_le_two
assert_no_sorry abs_sin_div_le_inv_abs
assert_no_sorry sin_div_le_inv_abs
assert_no_sorry one_sub_inv_abs_le_levyKernel_of_ne_zero
assert_no_sorry one_sub_inv_le_levyKernel_of_le_abs
assert_no_sorry half_le_levyKernel_of_two_le_abs
assert_no_sorry half_le_levyKernel_mul_of_two_le
assert_no_sorry half_le_levyKernel_two_div_mul_of_le_abs
assert_no_sorry sin_two_pi_mul_int
assert_no_sorry levyKernel_two_pi_mul_int
assert_no_sorry levyKernel_two_pi
assert_no_sorry levyKernel_two_pi_div_mul_self
assert_no_sorry one_sub_cos_lt_levyKernel_at_two_pi
assert_no_sorry measurable_levyKernel
assert_no_sorry measurable_levyKernel_smul_eval
assert_no_sorry integrable_levyKernel_smul_eval
assert_no_sorry integral_levyKernel_nonneg
assert_no_sorry integral_levyKernel_le_two
assert_no_sorry measurableSet_abs_eval_ge
assert_no_sorry mul_measureReal_levyKernel_ge_le_integral
assert_no_sorry abs_eval_ge_subset_levyKernel_ge_half
assert_no_sorry half_mul_measureReal_abs_eval_ge_le_integral_levyKernel
assert_no_sorry measureReal_abs_eval_ge_le_two_mul_integral_levyKernel
assert_no_sorry measureReal_abs_eval_ge_two_div_le_two_mul_integral_levyKernel
assert_no_sorry one_sub_cos_two_mul_eq_two_mul_sin_sq
assert_no_sorry one_sub_cos_two_mul_eq_mul_one_add_cos
assert_no_sorry one_sub_cos_half_two_pi
assert_no_sorry one_sub_cos_add_one_sub_cos_half_two_pi
assert_no_sorry measurable_sum_one_sub_cos_smul_eval
assert_no_sorry integrable_sum_one_sub_cos_smul_eval
assert_no_sorry sum_one_sub_re_charFn_smul_eq_integral_of_extendsAlg
assert_no_sorry mul_measureReal_sum_one_sub_cos_ge_le_sum_one_sub_re_charFn_smul_of_extendsAlg
assert_no_sorry measureReal_sum_one_sub_cos_ge_le_div_of_extendsAlg
assert_no_sorry sum_one_sub_re_charFn_two_pow_smul_le
assert_no_sorry sum_one_sub_re_charFn_nat_smul_le
assert_no_sorry ae_eval_countable_linearCombination
assert_no_sorry ae_eval_countable_add
assert_no_sorry ae_eval_countable_sub
assert_no_sorry ae_eval_countable_rat_smul
assert_no_sorry ae_eval_countable_rat_linearCombination
assert_no_sorry real_smul_of_rat_smul_of_continuous_ray
assert_no_sorry real_smul_of_rat_smul_of_continuous
assert_no_sorry ae_eval_countable_real_smul_of_ae_continuous
assert_no_sorry real_linearCombination_of_rat_linearCombination_of_continuous
assert_no_sorry ae_eval_countable_real_linearCombination_of_ae_continuous
assert_no_sorry extendsAlg_map_coeFn_of_extends
assert_no_sorry map_coeFn_eq_of_extends_of_extendsAlg
assert_no_sorry gaussianLine
assert_no_sorry gaussianLine_charFn
assert_no_sorry gaussianLine_charFn_eq_ofReal
assert_no_sorry gaussianLine_charFn_zero
assert_no_sorry gaussianLine_charFn_one
assert_no_sorry gaussianLine_charFn_neg
assert_no_sorry continuous_gaussianLine_charFn
assert_no_sorry re_gaussianLine_charFn
assert_no_sorry re_gaussianLine_charFn_pos
assert_no_sorry im_gaussianLine_charFn
assert_no_sorry one_sub_re_gaussianLine_charFn
assert_no_sorry one_sub_re_gaussianLine_charFn_le_half_sq
assert_no_sorry norm_gaussianLine_charFn_sub_charFn_sq_le_sq_sub
assert_no_sorry norm_gaussianLine_charFn_sub_one_sq_le_sq
assert_no_sorry gaussianLine_charFn_one_ne_one
assert_no_sorry gaussianLine_charFn_ne_diracZero_charFn
assert_no_sorry gaussianLine_ae_eval_eq_mul_one
assert_no_sorry gaussianLine_ae_eval_rat_eq_mul_one
assert_no_sorry exists_nonlinear_matching_zero_one
assert_no_sorry ratProjection
assert_no_sorry ratProjection_ratCast
assert_no_sorry ratProjection_one
assert_no_sorry ratProjection_rat_add
assert_no_sorry ratProjection_rat_smul
assert_no_sorry ratProjection_sqrt_two
assert_no_sorry ratProjection_not_real_smul_at_sqrt_two
assert_no_sorry not_continuous_ratProjection
assert_no_sorry exists_ratLinear_not_realLinear_at_sqrt_two
assert_no_sorry ratProjection_add_sqrt_two
assert_no_sorry ratProjectionCharFn
assert_no_sorry ratProjectionCharFn_ratCast
assert_no_sorry ratProjectionCharFn_zero
assert_no_sorry ratProjectionCharFn_sqrt_two
assert_no_sorry ratProjectionCharFn_add_sqrt_two
assert_no_sorry not_continuous_ratProjectionCharFn
assert_no_sorry gaussianLine_charFn_smul
assert_no_sorry one_sub_re_gaussianLine_charFn_smul_le
assert_no_sorry norm_gaussianLine_charFn_smul_sub_one_sq_le
assert_no_sorry nonlinearPiAtTwo
assert_no_sorry nonlinearPiAtTwo_zero
assert_no_sorry nonlinearPiAtTwo_one
assert_no_sorry nonlinearPiAtTwo_two
assert_no_sorry one_sub_cos_nonlinearPiAtTwo_smul_two_ne
assert_no_sorry exists_omega_one_sub_cos_smul_ne
assert_no_sorry gaussianLine_charFn_two_pow_smul
assert_no_sorry gaussianLine_charFn_nat_smul
assert_no_sorry one_sub_re_gaussianLine_charFn_two_pow_smul_le
assert_no_sorry one_sub_re_gaussianLine_charFn_nat_smul_le
assert_no_sorry one_sub_re_gaussianLine_charFn_int_smul_le
assert_no_sorry one_sub_re_gaussianLine_charFn_two_pow_smul_le_half_sq
assert_no_sorry one_sub_re_gaussianLine_charFn_nat_smul_le_half_sq
assert_no_sorry norm_gaussianLine_charFn_two_pow_smul_sub_one_sq_le
assert_no_sorry norm_gaussianLine_charFn_nat_smul_sub_one_sq_le
assert_no_sorry mul_measureReal_one_sub_cos_ge_le_gaussianLine
assert_no_sorry measureReal_one_sub_cos_ge_le_div_gaussianLine
assert_no_sorry one_sub_re_gaussianLine_charFn_two_smul_one_lt_four_mul
assert_no_sorry sum_one_sub_re_gaussianLine_charFn_smul_le
assert_no_sorry mul_measureReal_sum_one_sub_cos_ge_le_gaussianLine
assert_no_sorry levyKernel_smul_eval_zero
assert_no_sorry integral_levyKernel_dirac_zero_real

-- Nothing here depends on `minlos_extension_axiom` or any other non-standard axiom.
assert_pure_kernel marginal_comp
assert_pure_kernel measurable_toFinsetCoords
assert_pure_kernel finsetMarginal_isProjective
assert_pure_kernel exists_productExtension
assert_pure_kernel exists_unique_productExtension
assert_pure_kernel measurable_evalFamily
assert_pure_kernel measurable_gaussianLineCoords
assert_pure_kernel extendsAlg_of_isProjectiveLimit
assert_pure_kernel isProjectiveLimit_of_extendsAlg
assert_pure_kernel isProjectiveLimit_iff_extendsAlg
assert_pure_kernel isProbabilityMeasure_of_extendsAlg
assert_pure_kernel extendsAlg_unique
assert_pure_kernel exists_extendsAlg
assert_pure_kernel exists_unique_extendsAlg
assert_pure_kernel charFn_eq_integral_of_extendsAlg
assert_pure_kernel measurable_cexp_eval
assert_pure_kernel aestronglyMeasurable_cexp_eval
assert_pure_kernel norm_cexp_eval
assert_pure_kernel integrable_cexp_eval
assert_pure_kernel charFn_eq_of_ae_eval_eq
assert_pure_kernel measurable_linearCombination_sub
assert_pure_kernel map_linearCombination_sub_eq_dirac_zero
assert_pure_kernel ae_eval_linearCombination
assert_pure_kernel ae_eval_zero
assert_pure_kernel ae_eval_smul
assert_pure_kernel ae_eval_add
assert_pure_kernel ae_eval_sub
assert_pure_kernel ae_eval_neg
assert_pure_kernel charFn_zero_of_extendsAlg
assert_pure_kernel charFn_smul_eq_integral_of_extendsAlg
assert_pure_kernel charFn_add_eq_integral_of_extendsAlg
assert_pure_kernel charFn_sub_eq_integral_of_extendsAlg
assert_pure_kernel charFn_linearCombination_eq_integral_of_extendsAlg
assert_pure_kernel cexp_I_mul_neg_ofReal
assert_pure_kernel cexp_I_mul_sub_ofReal
assert_pure_kernel charFn_sub_eq_integral_mul_conj_of_extendsAlg
assert_pure_kernel charFn_neg
assert_pure_kernel charFn_sub_symm
assert_pure_kernel norm_charFn_le_one
assert_pure_kernel sum_charFn_sub_eq_integral_norm_sq_of_extendsAlg
assert_pure_kernel re_sum_charFn_sub_nonneg
assert_pure_kernel im_sum_charFn_sub_eq_zero
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_one_eq
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_one_le_abs
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_one_le_two
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_one_le_min
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_eq
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_le_abs
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_le_two
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_le_min
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_one_pi
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_one_two_pi
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_one_lt_abs_at_pi
assert_pure_kernel charFn_sub_charFn_eq_integral_of_extendsAlg
assert_pure_kernel integrable_norm_cexp_eval_sub_one
assert_pure_kernel norm_charFn_sub_charFn_le_integral_norm_of_extendsAlg
assert_pure_kernel measurable_min_two_abs_eval
assert_pure_kernel integrable_min_two_abs_eval
assert_pure_kernel norm_charFn_sub_charFn_le_integral_min_of_extendsAlg
assert_pure_kernel norm_charFn_sub_one_le_integral_min_of_extendsAlg
assert_pure_kernel norm_charFn_sub_charFn_le_integral_abs_of_extendsAlg
assert_pure_kernel norm_charFn_sub_one_le_integral_abs_of_extendsAlg
assert_pure_kernel norm_charFn_sub_charFn_le_two
assert_pure_kernel norm_charFn_sub_one_le_two
assert_pure_kernel diracZero_charFn
assert_pure_kernel re_cexp_I_mul_ofReal
assert_pure_kernel im_cexp_I_mul_ofReal
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_one_sq
assert_pure_kernel norm_cexp_I_mul_ofReal_sub_one_sq_eq_two_mul_one_sub_cos
assert_pure_kernel one_sub_cos_eq_two_mul_sin_half_sq
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_eq_one_sub_cos
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_eq_two_mul_sin_half_sq
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_eq_half_norm_sub_one_sq
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_nonneg
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_le_two
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_le_half_sq
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_le_min
assert_pure_kernel one_sub_cos_le_half_sq
assert_pure_kernel one_sub_cos_le_min
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_zero
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_pi
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_two_pi
assert_pure_kernel one_sub_re_cexp_I_mul_ofReal_lt_half_sq_at_two_pi
assert_pure_kernel integrable_re_cexp_eval
assert_pure_kernel integrable_one_sub_re_cexp_eval
assert_pure_kernel re_charFn_eq_integral_re_of_extendsAlg
assert_pure_kernel re_charFn_eq_integral_cos_of_extendsAlg
assert_pure_kernel im_charFn_eq_integral_sin_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_eq_integral_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_eq_integral_one_sub_cos_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_eq_integral_two_mul_sin_half_sq_of_extendsAlg
assert_pure_kernel integral_norm_cexp_eval_sub_one_sq_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_nonneg
assert_pure_kernel re_charFn_le_one
assert_pure_kernel one_sub_re_charFn_le_two
assert_pure_kernel measurable_min_two_half_sq_eval
assert_pure_kernel integrable_min_two_half_sq_eval
assert_pure_kernel one_sub_re_charFn_le_integral_min_sq_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_le_integral_half_sq_of_extendsAlg
assert_pure_kernel norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re
assert_pure_kernel norm_charFn_sub_one_sq_le_two_mul_one_sub_re
assert_pure_kernel norm_charFn_sub_charFn_sq_le_integral_min_sq_of_extendsAlg
assert_pure_kernel norm_charFn_sub_charFn_sq_le_integral_sq_of_extendsAlg
assert_pure_kernel norm_charFn_sub_one_sq_le_integral_sq_of_extendsAlg
assert_pure_kernel re_charFn_neg_eq
assert_pure_kernel im_charFn_neg_eq
assert_pure_kernel one_sub_re_charFn_neg_eq
assert_pure_kernel re_charFn_sub_symm
assert_pure_kernel one_sub_re_charFn_sub_symm
assert_pure_kernel re_charFn_smul_eq_integral_re_of_extendsAlg
assert_pure_kernel re_charFn_smul_eq_integral_cos_of_extendsAlg
assert_pure_kernel im_charFn_smul_eq_integral_sin_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_smul_eq_integral_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_smul_eq_integral_two_mul_sin_half_sq_of_extendsAlg
assert_pure_kernel integral_norm_cexp_smul_eval_sub_one_sq_of_extendsAlg
assert_pure_kernel re_charFn_neg_smul_eq
assert_pure_kernel im_charFn_neg_smul_eq
assert_pure_kernel one_sub_re_charFn_neg_smul_eq
assert_pure_kernel integrable_eval_smul_of_extendsAlg
assert_pure_kernel integral_abs_eval_smul_of_extendsAlg
assert_pure_kernel integrable_sq_eval_smul_of_extendsAlg
assert_pure_kernel integral_sq_eval_smul_of_extendsAlg
assert_pure_kernel norm_charFn_smul_sub_one_le_integral_abs_of_extendsAlg
assert_pure_kernel norm_charFn_smul_sub_charFn_smul_le_abs_sub_mul_integral_abs_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_smul_le_half_sq_mul_integral_sq_of_extendsAlg
assert_pure_kernel norm_charFn_smul_sub_one_sq_le_sq_mul_integral_sq_of_extendsAlg
assert_pure_kernel norm_charFn_smul_sub_charFn_smul_sq_le_two_mul_one_sub_re
assert_pure_kernel norm_charFn_smul_sub_charFn_smul_sq_le_sq_sub_mul_integral_sq_of_extendsAlg
assert_pure_kernel one_sub_cos_nonneg
assert_pure_kernel one_sub_cos_add_add_one_sub_cos_sub_eq
assert_pure_kernel one_sub_cos_add_add_one_sub_cos_sub_le
assert_pure_kernel one_sub_cos_add_le
assert_pure_kernel one_sub_cos_sub_le
assert_pure_kernel one_sub_cos_two_mul_le
assert_pure_kernel integrable_one_sub_cos_eval
assert_pure_kernel one_sub_re_charFn_add_eq_integral_one_sub_cos_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_sub_eq_integral_one_sub_cos_of_extendsAlg
assert_pure_kernel one_sub_re_charFn_add_add_one_sub_re_charFn_sub_le
assert_pure_kernel one_sub_re_charFn_add_le
assert_pure_kernel one_sub_re_charFn_sub_le
assert_pure_kernel one_sub_re_charFn_two_smul_le
assert_pure_kernel norm_charFn_sub_charFn_sq_le_four_mul_one_sub_re_add
assert_pure_kernel norm_charFn_two_smul_sub_one_sq_le_eight_mul_one_sub_re
assert_pure_kernel abs_sin_add_le
assert_pure_kernel abs_sin_sub_le
assert_pure_kernel abs_sin_two_mul_le
assert_pure_kernel abs_sin_nat_mul_le
assert_pure_kernel sin_sq_nat_mul_le
assert_pure_kernel one_sub_cos_nat_mul_le
assert_pure_kernel one_sub_cos_int_mul_le
assert_pure_kernel one_sub_cos_two_pow_mul_le
assert_pure_kernel one_sub_cos_two_mul_eq
assert_pure_kernel norm_cexp_I_mul_ofReal_nat_mul_sub_one_le
assert_pure_kernel norm_cexp_I_mul_ofReal_nat_mul_sub_one_sq_le
assert_pure_kernel measurable_one_sub_cos_smul_eval
assert_pure_kernel integrable_one_sub_cos_smul_eval
assert_pure_kernel one_sub_re_charFn_two_pow_smul_le
assert_pure_kernel one_sub_re_charFn_nat_smul_le
assert_pure_kernel one_sub_re_charFn_nsmul_le
assert_pure_kernel one_sub_re_charFn_int_smul_le
assert_pure_kernel one_sub_re_charFn_zsmul_le
assert_pure_kernel norm_charFn_two_pow_smul_sub_one_sq_le
assert_pure_kernel norm_charFn_nat_smul_sub_one_sq_le
assert_pure_kernel norm_charFn_int_smul_sub_one_sq_le
assert_pure_kernel measurable_min_two_half_sq_smul_eval
assert_pure_kernel integrable_min_two_half_sq_smul_eval
assert_pure_kernel one_sub_re_charFn_smul_le_integral_min_sq_of_extendsAlg
assert_pure_kernel norm_charFn_smul_sub_one_sq_le_two_mul_integral_min_sq_of_extendsAlg
assert_no_sorry measurableSet_one_sub_cos_smul_eval_ge
assert_pure_kernel measurableSet_one_sub_cos_smul_eval_ge
assert_pure_kernel mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_smul_of_extendsAlg
assert_pure_kernel mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_of_extendsAlg
assert_pure_kernel measureReal_one_sub_cos_ge_le_div_of_extendsAlg
assert_pure_kernel mul_measureReal_one_sub_cos_ge_le_half_sq_mul_integral_sq_of_extendsAlg
assert_pure_kernel one_sub_cos_pi_div_three
assert_pure_kernel one_sub_cos_two_mul_pi_div_three
assert_pure_kernel one_sub_cos_two_mul_gt_two_mul_at_pi_div_three
assert_pure_kernel exists_t_one_sub_cos_two_mul_gt_two_mul
assert_pure_kernel one_sub_cos_two_pi
assert_pure_kernel one_sub_cos_two_pi_mul_int
assert_pure_kernel one_sub_cos_two_pi_div_mul_self
assert_pure_kernel exists_tail_point_one_sub_cos_resonant_eq_zero
assert_pure_kernel levyKernel
assert_pure_kernel levyKernel_zero
assert_pure_kernel levyKernel_of_ne_zero
assert_pure_kernel one_sub_sin_div_zero_eq_one
assert_pure_kernel one_sub_sin_div_zero_ne_levyKernel_zero
assert_pure_kernel levyKernel_neg
assert_pure_kernel levyKernel_abs
assert_pure_kernel abs_sin_div_le_one
assert_pure_kernel sin_div_le_one
assert_pure_kernel neg_one_le_sin_div
assert_pure_kernel levyKernel_nonneg
assert_pure_kernel levyKernel_le_two
assert_pure_kernel abs_sin_div_le_inv_abs
assert_pure_kernel sin_div_le_inv_abs
assert_pure_kernel one_sub_inv_abs_le_levyKernel_of_ne_zero
assert_pure_kernel one_sub_inv_le_levyKernel_of_le_abs
assert_pure_kernel half_le_levyKernel_of_two_le_abs
assert_pure_kernel half_le_levyKernel_mul_of_two_le
assert_pure_kernel half_le_levyKernel_two_div_mul_of_le_abs
assert_pure_kernel sin_two_pi_mul_int
assert_pure_kernel levyKernel_two_pi_mul_int
assert_pure_kernel levyKernel_two_pi
assert_pure_kernel levyKernel_two_pi_div_mul_self
assert_pure_kernel one_sub_cos_lt_levyKernel_at_two_pi
assert_pure_kernel measurable_levyKernel
assert_pure_kernel measurable_levyKernel_smul_eval
assert_pure_kernel integrable_levyKernel_smul_eval
assert_pure_kernel integral_levyKernel_nonneg
assert_pure_kernel integral_levyKernel_le_two
assert_pure_kernel measurableSet_abs_eval_ge
assert_pure_kernel mul_measureReal_levyKernel_ge_le_integral
assert_pure_kernel abs_eval_ge_subset_levyKernel_ge_half
assert_pure_kernel half_mul_measureReal_abs_eval_ge_le_integral_levyKernel
assert_pure_kernel measureReal_abs_eval_ge_le_two_mul_integral_levyKernel
assert_pure_kernel measureReal_abs_eval_ge_two_div_le_two_mul_integral_levyKernel
assert_pure_kernel one_sub_cos_two_mul_eq_two_mul_sin_sq
assert_pure_kernel one_sub_cos_two_mul_eq_mul_one_add_cos
assert_pure_kernel one_sub_cos_half_two_pi
assert_pure_kernel one_sub_cos_add_one_sub_cos_half_two_pi
assert_pure_kernel measurable_sum_one_sub_cos_smul_eval
assert_pure_kernel integrable_sum_one_sub_cos_smul_eval
assert_pure_kernel sum_one_sub_re_charFn_smul_eq_integral_of_extendsAlg
assert_pure_kernel mul_measureReal_sum_one_sub_cos_ge_le_sum_one_sub_re_charFn_smul_of_extendsAlg
assert_pure_kernel measureReal_sum_one_sub_cos_ge_le_div_of_extendsAlg
assert_pure_kernel sum_one_sub_re_charFn_two_pow_smul_le
assert_pure_kernel sum_one_sub_re_charFn_nat_smul_le
assert_pure_kernel ae_eval_countable_linearCombination
assert_pure_kernel ae_eval_countable_add
assert_pure_kernel ae_eval_countable_sub
assert_pure_kernel ae_eval_countable_rat_smul
assert_pure_kernel ae_eval_countable_rat_linearCombination
assert_pure_kernel real_smul_of_rat_smul_of_continuous_ray
assert_pure_kernel real_smul_of_rat_smul_of_continuous
assert_pure_kernel ae_eval_countable_real_smul_of_ae_continuous
assert_pure_kernel real_linearCombination_of_rat_linearCombination_of_continuous
assert_pure_kernel ae_eval_countable_real_linearCombination_of_ae_continuous
assert_pure_kernel _root_.PhysProof.WeakDual.measurable_coeFn
assert_pure_kernel extendsAlg_map_coeFn_of_extends
assert_pure_kernel map_coeFn_eq_of_extends_of_extendsAlg
assert_pure_kernel gaussianLine_ne_diracZero
assert_pure_kernel gaussianLine_charFn
assert_pure_kernel gaussianLine_charFn_eq_ofReal
assert_pure_kernel gaussianLine_charFn_zero
assert_pure_kernel gaussianLine_charFn_one
assert_pure_kernel gaussianLine_charFn_neg
assert_pure_kernel continuous_gaussianLine_charFn
assert_pure_kernel re_gaussianLine_charFn
assert_pure_kernel re_gaussianLine_charFn_pos
assert_pure_kernel im_gaussianLine_charFn
assert_pure_kernel one_sub_re_gaussianLine_charFn
assert_pure_kernel one_sub_re_gaussianLine_charFn_le_half_sq
assert_pure_kernel norm_gaussianLine_charFn_sub_charFn_sq_le_sq_sub
assert_pure_kernel norm_gaussianLine_charFn_sub_one_sq_le_sq
assert_pure_kernel gaussianLine_charFn_one_ne_one
assert_pure_kernel gaussianLine_charFn_ne_diracZero_charFn
assert_pure_kernel gaussianLine_extension_law_one
assert_pure_kernel gaussianLine_ae_eval_eq_mul_one
assert_pure_kernel gaussianLine_ae_eval_rat_eq_mul_one
assert_pure_kernel exists_nonlinear_matching_zero_one
assert_pure_kernel ratProjection
assert_pure_kernel ratProjection_ratCast
assert_pure_kernel ratProjection_one
assert_pure_kernel ratProjection_rat_add
assert_pure_kernel ratProjection_rat_smul
assert_pure_kernel ratProjection_sqrt_two
assert_pure_kernel ratProjection_not_real_smul_at_sqrt_two
assert_pure_kernel not_continuous_ratProjection
assert_pure_kernel exists_ratLinear_not_realLinear_at_sqrt_two
assert_pure_kernel ratProjection_add_sqrt_two
assert_pure_kernel ratProjectionCharFn
assert_pure_kernel ratProjectionCharFn_ratCast
assert_pure_kernel ratProjectionCharFn_zero
assert_pure_kernel ratProjectionCharFn_sqrt_two
assert_pure_kernel ratProjectionCharFn_add_sqrt_two
assert_pure_kernel not_continuous_ratProjectionCharFn
assert_pure_kernel gaussianLine_charFn_smul
assert_pure_kernel one_sub_re_gaussianLine_charFn_smul_le
assert_pure_kernel norm_gaussianLine_charFn_smul_sub_one_sq_le
assert_pure_kernel nonlinearPiAtTwo
assert_pure_kernel nonlinearPiAtTwo_zero
assert_pure_kernel nonlinearPiAtTwo_one
assert_pure_kernel nonlinearPiAtTwo_two
assert_pure_kernel one_sub_cos_nonlinearPiAtTwo_smul_two_ne
assert_pure_kernel exists_omega_one_sub_cos_smul_ne
assert_pure_kernel gaussianLine_charFn_two_pow_smul
assert_pure_kernel gaussianLine_charFn_nat_smul
assert_pure_kernel one_sub_re_gaussianLine_charFn_two_pow_smul_le
assert_pure_kernel one_sub_re_gaussianLine_charFn_nat_smul_le
assert_pure_kernel one_sub_re_gaussianLine_charFn_int_smul_le
assert_pure_kernel one_sub_re_gaussianLine_charFn_two_pow_smul_le_half_sq
assert_pure_kernel one_sub_re_gaussianLine_charFn_nat_smul_le_half_sq
assert_pure_kernel norm_gaussianLine_charFn_two_pow_smul_sub_one_sq_le
assert_pure_kernel norm_gaussianLine_charFn_nat_smul_sub_one_sq_le
assert_pure_kernel mul_measureReal_one_sub_cos_ge_le_gaussianLine
assert_pure_kernel measureReal_one_sub_cos_ge_le_div_gaussianLine
assert_pure_kernel one_sub_re_gaussianLine_charFn_two_smul_one_lt_four_mul
assert_pure_kernel sum_one_sub_re_gaussianLine_charFn_smul_le
assert_pure_kernel mul_measureReal_sum_one_sub_cos_ge_le_gaussianLine
assert_pure_kernel levyKernel_smul_eval_zero
assert_pure_kernel integral_levyKernel_dirac_zero_real

end PhysProof.CylindricalMeasure

/-! Explicit axiom-closure evidence for the receipt (the `assert_pure_kernel`
pins above are the gate; these lines only print the closure into the build log). -/
#print axioms PhysProof.CylindricalMeasure.exists_productExtension
#print axioms PhysProof.CylindricalMeasure.exists_unique_productExtension
#print axioms PhysProof.CylindricalMeasure.isProjectiveLimit_iff_extendsAlg
#print axioms PhysProof.CylindricalMeasure.extendsAlg_unique
#print axioms PhysProof.CylindricalMeasure.exists_extendsAlg
#print axioms PhysProof.CylindricalMeasure.exists_unique_extendsAlg
#print axioms PhysProof.CylindricalMeasure.charFn_eq_integral_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.charFn_neg
#print axioms PhysProof.CylindricalMeasure.norm_charFn_le_one
#print axioms PhysProof.CylindricalMeasure.sum_charFn_sub_eq_integral_norm_sq_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.re_sum_charFn_sub_nonneg
#print axioms PhysProof.CylindricalMeasure.im_sum_charFn_sub_eq_zero
#print axioms PhysProof.CylindricalMeasure.norm_cexp_I_mul_ofReal_sub_one_le_min
#print axioms PhysProof.CylindricalMeasure.norm_charFn_sub_charFn_le_integral_min_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.norm_charFn_sub_charFn_le_integral_abs_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.one_sub_re_cexp_I_mul_ofReal_le_min
#print axioms PhysProof.CylindricalMeasure.one_sub_re_cexp_I_mul_ofReal_lt_half_sq_at_two_pi
#print axioms PhysProof.CylindricalMeasure.one_sub_re_charFn_le_integral_min_sq_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.one_sub_re_charFn_le_integral_half_sq_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.norm_charFn_sub_charFn_sq_le_two_mul_one_sub_re
#print axioms PhysProof.CylindricalMeasure.norm_charFn_sub_charFn_sq_le_integral_sq_of_extendsAlg
#print axioms
  PhysProof.CylindricalMeasure.one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg
#print axioms
  PhysProof.CylindricalMeasure.one_sub_re_charFn_smul_le_half_sq_mul_integral_sq_of_extendsAlg
#print axioms
  PhysProof.CylindricalMeasure.norm_charFn_smul_sub_one_sq_le_sq_mul_integral_sq_of_extendsAlg
open PhysProof.CylindricalMeasure in
#print axioms norm_charFn_smul_sub_charFn_smul_sq_le_sq_sub_mul_integral_sq_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.one_sub_re_charFn_add_add_one_sub_re_charFn_sub_le
#print axioms PhysProof.CylindricalMeasure.one_sub_re_charFn_add_le
#print axioms PhysProof.CylindricalMeasure.one_sub_re_charFn_sub_le
#print axioms PhysProof.CylindricalMeasure.one_sub_re_charFn_two_smul_le
#print axioms PhysProof.CylindricalMeasure.norm_charFn_sub_charFn_sq_le_four_mul_one_sub_re_add
#print axioms PhysProof.CylindricalMeasure.norm_charFn_two_smul_sub_one_sq_le_eight_mul_one_sub_re
#print axioms PhysProof.CylindricalMeasure.exists_omega_one_sub_cos_smul_ne
#print axioms PhysProof.CylindricalMeasure.one_sub_cos_nat_mul_le
#print axioms PhysProof.CylindricalMeasure.one_sub_cos_two_pow_mul_le
#print axioms PhysProof.CylindricalMeasure.one_sub_re_charFn_two_pow_smul_le
#print axioms PhysProof.CylindricalMeasure.one_sub_re_charFn_nat_smul_le
#print axioms PhysProof.CylindricalMeasure.one_sub_re_charFn_int_smul_le
#print axioms PhysProof.CylindricalMeasure.norm_charFn_two_pow_smul_sub_one_sq_le
#print axioms PhysProof.CylindricalMeasure.norm_charFn_nat_smul_sub_one_sq_le
#print axioms PhysProof.CylindricalMeasure.one_sub_re_charFn_smul_le_integral_min_sq_of_extendsAlg
open PhysProof.CylindricalMeasure in
#print axioms mul_measureReal_one_sub_cos_ge_le_one_sub_re_charFn_smul_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.measureReal_one_sub_cos_ge_le_div_of_extendsAlg
open PhysProof.CylindricalMeasure in
#print axioms mul_measureReal_one_sub_cos_ge_le_half_sq_mul_integral_sq_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.exists_t_one_sub_cos_two_mul_gt_two_mul
#print axioms PhysProof.CylindricalMeasure.exists_tail_point_one_sub_cos_resonant_eq_zero
#print axioms PhysProof.CylindricalMeasure.one_sub_sin_div_zero_ne_levyKernel_zero
#print axioms PhysProof.CylindricalMeasure.half_le_levyKernel_of_two_le_abs
#print axioms PhysProof.CylindricalMeasure.levyKernel_two_pi_mul_int
#print axioms PhysProof.CylindricalMeasure.measureReal_abs_eval_ge_le_two_mul_integral_levyKernel
open PhysProof.CylindricalMeasure in
#print axioms measureReal_abs_eval_ge_two_div_le_two_mul_integral_levyKernel
#print axioms PhysProof.CylindricalMeasure.sum_one_sub_re_charFn_smul_eq_integral_of_extendsAlg
open PhysProof.CylindricalMeasure in
#print axioms mul_measureReal_sum_one_sub_cos_ge_le_sum_one_sub_re_charFn_smul_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.sum_one_sub_re_charFn_two_pow_smul_le
#print axioms PhysProof.CylindricalMeasure.sum_one_sub_re_charFn_nat_smul_le
#print axioms PhysProof.CylindricalMeasure.one_sub_re_gaussianLine_charFn_two_smul_one_lt_four_mul
#print axioms PhysProof.CylindricalMeasure.gaussianLine_charFn
#print axioms PhysProof.CylindricalMeasure.continuous_gaussianLine_charFn
#print axioms PhysProof.CylindricalMeasure.one_sub_re_gaussianLine_charFn_le_half_sq
#print axioms PhysProof.CylindricalMeasure.norm_gaussianLine_charFn_sub_charFn_sq_le_sq_sub
#print axioms PhysProof.CylindricalMeasure.gaussianLine_charFn_ne_diracZero_charFn
#print axioms PhysProof.CylindricalMeasure.map_linearCombination_sub_eq_dirac_zero
#print axioms PhysProof.CylindricalMeasure.ae_eval_linearCombination
#print axioms PhysProof.CylindricalMeasure.ae_eval_countable_rat_linearCombination
#print axioms PhysProof.CylindricalMeasure.ae_eval_countable_real_linearCombination_of_ae_continuous
#print axioms PhysProof.CylindricalMeasure.extendsAlg_map_coeFn_of_extends
#print axioms PhysProof.CylindricalMeasure.map_coeFn_eq_of_extends_of_extendsAlg
#print axioms PhysProof.CylindricalMeasure.gaussianLine_ne_diracZero
#print axioms PhysProof.CylindricalMeasure.gaussianLine_extension_law_one
#print axioms PhysProof.CylindricalMeasure.gaussianLine_ae_eval_eq_mul_one
#print axioms PhysProof.CylindricalMeasure.exists_ratLinear_not_realLinear_at_sqrt_two
#print axioms PhysProof.CylindricalMeasure.not_continuous_ratProjectionCharFn

