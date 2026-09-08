/- @dashboard
id: pvm_bridge
label: PVM Bridge
phase: 1
difficulty: very-hard
blocks: spectral_thm
blockedBy: spectral_measure
milestone: true
desc: Bridge between Mathlib CFC and projection-valued measures for the unbounded spectral theorem
relevance: Mathlib has CFC for C*-algebras but NOT projection-valued measures. This builds PVMs directly and shows CFC-compatible bounded operators admit a PVM, creating the base case for the unbounded spectral theorem via bounded transform.
diffRationale: Spectral-PVM existence carried by the in-house axiom spectralPVM_exists_axiom (Mathlib-debt; statement corrected s647 — the pre-647 scalarMeasure-univ form was inconsistent, asserting T = I for every bounded self-adjoint T). boundedTransform pipeline fully proved. Retiring the axiom means building the PVM-from-CFC construction (Riesz-Markov), 500-1500 lines estimated. PR #36520 (compact self-adjoint spectral theorem) opened March 2026 may help.
ref: Reed & Simon Vol. I, Ch. VII
url: https://en.wikipedia.org/wiki/Projection-valued_measure
links:
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Continuous functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Continuous_functional_calculus | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Mathlib PR #36520: Compact self-adjoint spectral theorem | https://github.com/leanprover-community/mathlib4/pull/36520 | mathlib
  - Mathlib: CFC | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/CStarAlgebra/ContinuousFunctionalCalculus/Basic.html | mathlib
  - Mathlib: ContinuousLinearMap.adjoint | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Adjoint.html | mathlib
  - Reed & Simon Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | book
  - Schmudgen, Unbounded Self-adjoint Operators | https://doi.org/10.1007/978-94-007-4753-1 | book
  - Goldbring 2024: A short nonstandard proof of the Spectral Theorem for unbounded self-adjoint operators | https://arxiv.org/abs/2407.16136 | paper
  - 2025: A nonstandard approach to the direct integral version of the spectral theorem | https://arxiv.org/abs/2511.18189 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# PVM Bridge: Connecting CFC to Projection-Valued Measures

This file bridges the gap between Mathlib's Continuous Functional Calculus
(CFC) for C*-algebras and the projection-valued measures (PVMs) needed
for the spectral theorem for unbounded self-adjoint operators.

## Main definitions

* `PhysProof.BoundedSelfAdjoint` -- bounded self-adjoint operators
* `PhysProof.spectralPVM` -- PVM for a bounded self-adjoint operator
* `PhysProof.bounded_spectral_theorem` -- DELETED s797 (prop-2026-08-02-004);
  superseded by the proved `RMKSpectral.boundedBorelPVM_tie` (s746). Tombstone below.
* `PhysProof.boundedTransform` -- B = T(I + T^2)^{-1/2}, reduces unbounded to bounded

## Connection to Yang-Mills

The spectral theorem is the mathematical foundation of the mass gap: the
Hamiltonian H of a QFT is a self-adjoint operator, and the mass gap is
the infimum of its positive spectrum. The PVM E gives H = integral lambda dE(lambda),
and the mass gap Delta > 0 means E((0, Delta)) = 0. This file provides
the bounded base case; the unbounded spectral theorem (SpectralTheorem.lean)
lifts it via the bounded transform to handle physical Hamiltonians.

## Strategy

The unbounded spectral theorem (in SpectralTheorem.lean) uses the
bounded transform: for self-adjoint T, define B = T(I + T^2)^{-1/2},
which is a bounded self-adjoint operator with norm(B) <= 1. Apply THIS
file's bounded spectral theorem to B, then lift back to T.
-/

/- PLAIN
Imagine a measuring tape (the operator) that can read off any length: this file shows you can equivalently replace it with a complete set of labeled bins, one for every possible reading, so that dropping an object into the **spectral** bins and adding up reconstructs exactly the original tape's measurement. It also proves the tape's readings can never fall outside a fixed range, and sets up a trick for shrinking an infinitely long tape down to a finite one so the same binning argument still works.
confidence: 77
breaks: the bins are non-commuting projection operators and a single quantum state spreads across many bins at once; the reconstruction is an operator-valued integral, not an arithmetic sum into one bin.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="14" x2="68" y2="14" stroke="var(--text2)"/>
  <line x1="24" y1="14" x2="24" y2="10" stroke="var(--text2)"/>
  <line x1="40" y1="14" x2="40" y2="9" stroke="var(--text2)"/>
  <line x1="56" y1="14" x2="56" y2="10" stroke="var(--text2)"/>
  <path d="M12 9 L8 9 L8 19 L12 19" stroke="var(--green)"/>
  <path d="M68 9 L72 9 L72 19 L68 19" stroke="var(--green)"/>
  <line x1="40" y1="20" x2="40" y2="35" stroke="var(--amber)"/>
  <polyline points="37,32 40,35 43,32" stroke="var(--amber)"/>
  <circle cx="40" cy="25" r="2" fill="var(--amber)" stroke="var(--amber)"/>
  <path d="M20 38 L20 50 L30 50 L30 38" stroke="var(--text2)"/>
  <path d="M35 38 L35 50 L45 50 L45 38" stroke="var(--text2)"/>
  <path d="M50 38 L50 50 L60 50 L60 38" stroke="var(--text2)"/>
  <line x1="10" y1="64" x2="42" y2="64" stroke="var(--green)"/>
  <polyline points="46,60 52,64 46,68" stroke="var(--green)"/>
  <line x1="56" y1="64" x2="70" y2="64" stroke="var(--green)" stroke-width="2.4"/>
</svg>
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Basic
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Instances
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Basic
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Isometric
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Commute
import Mathlib.Util.AssertNoSorry
import PhysProof.Linter

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1972
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Ch. VII: spectral theorem for bounded self-adjoint operators via PVMs; Thm VII.2"

TEXTBOOK: Schmudgen, Unbounded Self-adjoint Operators on Hilbert Space, Springer 2012
  url: https://doi.org/10.1007/978-94-007-4753-1
  doi: 10.1007/978-94-007-4753-1_8
  "Ch. 5: bounded transform B = T(I + T^2)^{-1/2} reducing unbounded to bounded spectral theory"

TEXTBOOK: Conway, A Course in Functional Analysis (2nd ed.), Springer 1990
  url: https://doi.org/10.1007/978-1-4757-4383-8
  doi: 10.2307/3618662
  "Ch. IX: spectral theorem via continuous functional calculus; PVM construction"

PAPER: von Neumann, Allgemeine Eigenwerttheorie Hermitescher Funktionaloperatoren, Math. Ann. 102 (1930) 49-131
  url: https://doi.org/10.1007/BF01782338
  doi: 10.1007/bf01782338
  cited_by: 368
  "Original spectral theorem for unbounded self-adjoint operators via PVMs"

TEXTBOOK: Kadison & Ringrose, Fundamentals of the Theory of Operator Algebras Vol. I, Academic Press 1983
  url: https://doi.org/10.1007/978-1-4612-2968-1
  doi: 10.1007/978-1-4612-2968-1
  cited_by: 11
  "Ch. 5: C*-algebras and continuous functional calculus; foundation for the CFC approach"

PAPER: [Reed & Simon Vol. I, Thm VII.3](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: [Reed & Simon, Methods of Modern Mathematical Physics Vol. I: Functional Analysis](https://scholar.google.com/scholar?q=Reed%20%26%20Simon%2C%20Methods%20of%20Modern%20Mathematical%20Physics%20Vol.%20I%3A%20Functional%20Analysis)
  url: https://scholar.google.com/scholar?q=Reed%20%26%20Simon%2C%20Methods%20of%20Modern%20Mathematical%20Physics%20Vol.%20I%3A%20Functional%20Analysis
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 349

PAPER: [Reed & Simon Vol. I, Thm VII.2](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Schmüdgen, Unbounded Self-adjoint Operators, Prop. 10.2
  url: https://doi.org/10.1007/978-94-007-4753-1_10
  doi: 10.1007/978-94-007-4753-1_10

PAPER: Schmüdgen, Prop. 10.2
  url: https://doi.org/10.4324/9781003244240-1
  doi: 10.4324/9781003244240-1

PAPER: [Schmüdgen, Unbounded Self-adjoint Operators, Prop. 10.3](https://scholar.google.com/scholar?q=Schm%C3%BCdgen%2C%20Unbounded%20Self-adjoint%20Operators%2C%20Prop.%2010.3)
  url: https://scholar.google.com/scholar?q=Schm%C3%BCdgen%2C%20Unbounded%20Self-adjoint%20Operators%2C%20Prop.%2010.3
  doi: 10.1007/978-94-007-4753-1_10
-/

/- NARRATIVE
This file formalizes the spectral theorem for bounded self-adjoint operators and the
bounded transform that reduces unbounded operators to bounded ones -- together, the
mathematical backbone for decomposing any quantum observable into its measurable
outcomes. The proof strategy follows two textbook paths in parallel: Reed and Simon's
construction of projection-valued measures (PVMs) from the continuous functional calculus
for the bounded case, and Schmudgen's bounded transform B = T(I + T^2)^{-1/2} for lifting
to unbounded operators via von Neumann's resolvent method. The bounded transform
pipeline, fully proved across seven steps and over 1400 lines, constructs the Gram
resolvent S = R(-i)R(i), takes its square root via Mathlib's CFC, proves this square root
maps the full Hilbert space into the operator's domain, establishes the norm bound ||B||
<= 1 through an energy identity and closed-graph argument, and finally proves B is
self-adjoint using a density argument threading through commutativity of the square root
with T on its domain. In quantum field theory, this machinery is what lets physicists
write the Hamiltonian as H = integral of lambda dE(lambda) and define the mass gap as the
infimum of positive spectrum -- the central object in the Yang-Mills Millennium Prize
problem. Of the file's declarations with regression guards, all but the spectral-PVM
existence cluster are fully proved (sorry-free and compiler-verified). The existence of
the spectral PVM and the integration identity T = integral lambda dE(lambda) are carried
by a single in-house axiom (spectralPVM_exists_axiom, Mathlib-debt) whose statement was
corrected in session 647: the session 239-646 form (scalarMeasure of univ) collapsed via
E(R) = I to the false claim T = I, making the axiom logically inconsistent (session 646
source audit, critical finding). The corrected axiom states the genuine representation --
the dyadic spectral Riemann sums of the identity converge strongly to T. Discharging it
requires bridging Mathlib's CFC to Borel measures via Riesz-Markov-Kakutani, a very
hard but self-contained gap that does not block the downstream bounded transform pipeline.
-/

noncomputable section

namespace PhysProof

open MeasureTheory

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Bounded operators on a Hilbert space form a C*-algebra.

The C*-algebra structure on B(H) = H →L[ℂ] H is fundamental to spectral
theory: the Continuous Functional Calculus (CFC) in Mathlib is built for
C*-algebras, and this instance allows us to apply CFC results to concrete
bounded operators on Hilbert space.

The C*-norm is the operator norm ‖T‖ = sup{‖Tx‖/‖x‖}, the involution is
the Hilbert space adjoint T*, and the C*-identity ‖T*T‖ = ‖T‖² holds.
All component instances exist in Mathlib; this bundles them. -/
noncomputable instance : CStarAlgebra (H →L[ℂ] H) := {}

/-- A bounded self-adjoint operator on a Hilbert space.

A bounded operator T : H → H is self-adjoint if ⟨Tx, y⟩ = ⟨x, Ty⟩ for all
x, y ∈ H. Self-adjoint operators are the mathematical model for quantum
observables: every physical measurement (energy, position, momentum, spin)
corresponds to a self-adjoint operator whose spectrum gives the possible
measurement outcomes.

For bounded self-adjoint operators, the spectral theorem is considerably
simpler than the unbounded case: the spectrum is a compact subset of ℝ
contained in [-‖T‖, ‖T‖], and the PVM is supported on this compact set.
This file uses bounded self-adjoint operators as the base case for the
spectral theorem; the unbounded case is handled via the bounded transform
B = T(I + T²)^{-1/2}.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.1--VII.3. -/
structure BoundedSelfAdjoint (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The underlying continuous linear map T : H → H. -/
  toClm : H →L[ℂ] H
  /-- Self-adjointness: ⟨Tx, y⟩ = ⟨x, Ty⟩ for all x, y ∈ H. -/
  self_adjoint : ∀ x y : H, @inner ℂ H _ (toClm x) y = @inner ℂ H _ x (toClm y)

namespace BoundedSelfAdjoint

variable (T : BoundedSelfAdjoint H)

/-- A `BoundedSelfAdjoint` operator satisfies Mathlib's `IsSelfAdjoint` predicate.

This bridges the gap between our concrete inner-product characterization
(⟨Tx, y⟩ = ⟨x, Ty⟩) and Mathlib's abstract star-algebra characterization
(star T = T, i.e., T† = T). This allows applying all Mathlib CFC results
to `BoundedSelfAdjoint` operators.

The proof shows: for bounded operators on a Hilbert space, the adjoint T†
is uniquely determined by ⟨T†y, x⟩ = ⟨y, Tx⟩. Since our self_adjoint
condition gives ⟨Tx, y⟩ = ⟨x, Ty⟩, we get T† = T. -/
theorem isSelfAdjoint_toClm : IsSelfAdjoint T.toClm := by
  change star T.toClm = T.toClm
  ext x
  apply @ext_inner_right ℂ H
  intro y
  simp only [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_left]
  exact (T.self_adjoint x y).symm

/-- The spectrum of a bounded self-adjoint operator is real.

For a self-adjoint operator T (T* = T), every spectral value λ ∈ σ(T)
satisfies Im(λ) = 0. This is because (T - λ)x = 0 with ⟨Tx, x⟩ = ⟨x, Tx⟩
forces Im(λ)‖x‖² = 0.

In quantum mechanics, this ensures that measurement outcomes for observables
are always real numbers. The proof reduces to Mathlib's result that elements
of a C*-algebra satisfying a* = a have real spectrum.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.1(a). -/
theorem spectrum_real : ∀ z ∈ spectrum ℂ T.toClm, z.im = 0 := by
  intro z hz
  exact T.isSelfAdjoint_toClm.im_eq_zero_of_mem_spectrum hz

/-- The spectrum of a bounded self-adjoint operator is contained in
the interval [-‖T‖, ‖T‖].

Combined with `spectrum_real`, this shows σ(T) ⊆ [-‖T‖, ‖T‖] ⊂ ℝ,
so the spectrum is a compact subset of the real line. The spectral PVM
is supported on this compact set, which makes the bounded spectral theorem
considerably simpler than the unbounded case (no need for improper integrals).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.1(b). -/
theorem spectrum_bounded [Nontrivial H] : ∀ z ∈ spectrum ℂ T.toClm,
    ‖z‖ ≤ ‖T.toClm‖ := by
  intro z hz
  exact spectrum.norm_le_norm_of_mem hz

/-- Apply the continuous functional calculus to a bounded self-adjoint operator.

For a continuous function f : ℝ → ℝ and bounded self-adjoint T, f(T) is
a well-defined bounded operator via Mathlib's CFC. Moreover, f(T) is
again self-adjoint (by `IsSelfAdjoint.cfc`).

This wraps `cfc (R := ℝ) f T.toClm` into our `BoundedSelfAdjoint` bundle.
It is the main tool for constructing new bounded self-adjoint operators
from existing ones, and is used in the spectral theorem and bounded transform.

Properties (from CFC):
- `id(T) = T` (cfc_id)
- `(f · g)(T) = f(T) · g(T)` (cfc_mul)
- `(f + g)(T) = f(T) + g(T)` (cfc_add)
- `σ(f(T)) = f(σ(T))` (spectral mapping theorem)

Reference: Reed & Simon Vol. I, Sec. VII.1 (functional calculus). -/
noncomputable def cfcApply (f : ℝ → ℝ) : BoundedSelfAdjoint H :=
  { toClm := cfc (R := ℝ) f T.toClm
    self_adjoint := by
      intro x y
      have hsa_fT : IsSelfAdjoint (cfc (R := ℝ) f T.toClm) := IsSelfAdjoint.cfc
      have h_star : star (cfc (R := ℝ) f T.toClm) = cfc (R := ℝ) f T.toClm := hsa_fT
      calc @inner ℂ H _ (cfc (R := ℝ) f T.toClm x) y
          = @inner ℂ H _ x (star (cfc (R := ℝ) f T.toClm) y) := by
            rw [ContinuousLinearMap.star_eq_adjoint,
                ContinuousLinearMap.adjoint_inner_right]
        _ = @inner ℂ H _ x (cfc (R := ℝ) f T.toClm y) := by
            rw [h_star] }

/-- The underlying CLM of `cfcApply T f` is `cfc f T.toClm`. -/
@[simp]
theorem cfcApply_toClm (f : ℝ → ℝ) :
    (T.cfcApply f).toClm = cfc (R := ℝ) f T.toClm := rfl

/-- Applying the identity function via CFC recovers the original operator:
    `id(T) = T`. This is the fundamental consistency check for the CFC. -/
theorem cfcApply_id : (T.cfcApply id).toClm = T.toClm := by
  simp only [cfcApply_toClm]
  exact cfc_id ℝ T.toClm T.isSelfAdjoint_toClm

/-- Applying a constant function via CFC gives a scalar multiple of the identity:
    `(const r)(T) = r · I`. -/
theorem cfcApply_const (r : ℝ) :
    (T.cfcApply (fun _ => r)).toClm = algebraMap ℝ (H →L[ℂ] H) r := by
  simp only [cfcApply_toClm]
  exact cfc_const r T.toClm T.isSelfAdjoint_toClm

/-- The CFC respects multiplication: `(f · g)(T) = f(T) · g(T)`.

This is the homomorphism property of the functional calculus.
In physics, this ensures that functions of observables combine correctly:
if H is the Hamiltonian, then `e^{-iHt} = cos(Ht) - i sin(Ht)` and
similar identities hold at the operator level.

Note: this requires both f and g to be continuous on σ(T). -/
theorem cfcApply_mul (f g : ℝ → ℝ)
    (hf : ContinuousOn f (spectrum ℝ T.toClm))
    (hg : ContinuousOn g (spectrum ℝ T.toClm)) :
    (T.cfcApply (fun x => f x * g x)).toClm =
      (T.cfcApply f).toClm * (T.cfcApply g).toClm := by
  simp only [cfcApply_toClm]
  exact cfc_mul f g T.toClm hf hg

/-- The CFC respects addition: `(f + g)(T) = f(T) + g(T)`. -/
theorem cfcApply_add (f g : ℝ → ℝ)
    (hf : ContinuousOn f (spectrum ℝ T.toClm))
    (hg : ContinuousOn g (spectrum ℝ T.toClm)) :
    (T.cfcApply (fun x => f x + g x)).toClm =
      (T.cfcApply f).toClm + (T.cfcApply g).toClm := by
  simp only [cfcApply_toClm]
  exact cfc_add T.toClm f g hf hg

/-- The CFC respects subtraction: `(f − g)(T) = f(T) − g(T)`.

Same wrapper rationale as `cfcApply_smul` below — the raw `cfc_sub` needs the
`ContinuousFunctionalCalculus ℝ (H →L[ℂ] H) IsSelfAdjoint` instance resolved
in this file's context, so downstream files route through here. Added s761,
when the Cauchy step of the Stage-2 converse needed the difference of two
truncation symbols and the wrapper family had `add`, `mul`, `smul`, `congr`,
`zero` and `one` but no `sub`. -/
theorem cfcApply_sub (f g : ℝ → ℝ)
    (hf : ContinuousOn f (spectrum ℝ T.toClm))
    (hg : ContinuousOn g (spectrum ℝ T.toClm)) :
    (T.cfcApply (fun x => f x - g x)).toClm =
      (T.cfcApply f).toClm - (T.cfcApply g).toClm := by
  simp only [cfcApply_toClm]
  exact cfc_sub f g T.toClm hf hg

/-- The CFC respects negation: `(−f)(T) = −f(T)`. Wrapper, same rationale. -/
theorem cfcApply_neg (f : ℝ → ℝ)
    (hf : ContinuousOn f (spectrum ℝ T.toClm)) :
    (T.cfcApply (fun x => -f x)).toClm = -(T.cfcApply f).toClm := by
  simp only [cfcApply_toClm]
  exact cfc_neg (R := ℝ) (f := f) (a := T.toClm)

/-- The CFC respects powers: `(f^n)(T) = f(T)^n`. Wrapper, same rationale. -/
theorem cfcApply_pow (f : ℝ → ℝ) (n : ℕ)
    (hf : ContinuousOn f (spectrum ℝ T.toClm)) :
    (T.cfcApply (fun x => f x ^ n)).toClm = (T.cfcApply f).toClm ^ n := by
  simp only [cfcApply_toClm]
  exact cfc_pow f n T.toClm hf T.isSelfAdjoint_toClm

/-! ### The wrapper family, and why it is incomplete

`cfcApply_*` exists because the raw Mathlib `cfc_*` lemmas need the
`ContinuousFunctionalCalculus ℝ (H →L[ℂ] H) IsSelfAdjoint` instance resolved in
*this* file, where the `CStarAlgebra` instance is declared. Downstream files
route through these wrappers; reaching for a raw `cfc_*` lemma from
`SpectralTheory/` or below fails with an instance-synthesis error that names
the class rather than the cause.

**Present (s762):** `add`, `congr`, `const`, `id`, `mul`, `neg`, `one`, `pow`,
`smul`, `spectrum`, `sub`, `toClm`, `zero`.

**Absent, and each will be discovered the same expensive way:** `sum`, `star`,
`inv`, `nonneg`, `nonpos`, `mono`, `le_one`, `le_algebraMap`, `comp` and its
variants (`comp_pow`, `comp_smul`, `comp_neg`, `comp_const_mul`),
`polynomial`, `map_div`.

Adding one is two lines — `simp only [cfcApply_toClm]` then `exact cfc_foo …`.
The audit that produced this list is s762 (`pexp-762-01`); `sub` (s761), `neg`
and `pow` (s762) were added when a consumer appeared. **Add the wrapper here
rather than working around the instance downstream.** -/


/-- The CFC respects real scalar multiplication: `(r • f)(T) = r • f(T)`.
Bundle lemma over `cfc_smul` — the raw lemma needs the `ContinuousFunctionalCalculus ℝ (H →L[ℂ] H) IsSelfAdjoint`
instance resolved in this file's context (where the `CStarAlgebra`
instance is declared), so downstream files route through this wrapper. -/
theorem cfcApply_smul (r : ℝ) (f : ℝ → ℝ)
    (hf : ContinuousOn f (spectrum ℝ T.toClm)) :
    (T.cfcApply (fun x => r • f x)).toClm = r • (T.cfcApply f).toClm := by
  simp only [cfcApply_toClm]
  exact cfc_smul r f T.toClm hf

/-- The CFC depends only on the symbol's values on the spectrum:
if `f = g` on `σ(T)` then `f(T) = g(T)`. -/
theorem cfcApply_congr {f g : ℝ → ℝ}
    (h : Set.EqOn f g (spectrum ℝ T.toClm)) :
    (T.cfcApply f).toClm = (T.cfcApply g).toClm := by
  simp only [cfcApply_toClm]
  exact cfc_congr h

/-- The zero symbol maps to the zero operator: `0(T) = 0`. -/
theorem cfcApply_zero : (T.cfcApply (fun _ => (0 : ℝ))).toClm = 0 := by
  simp only [cfcApply_toClm]
  exact cfc_const_zero ℝ T.toClm

/-- The constant-one symbol maps to the identity: `1(T) = I`. -/
theorem cfcApply_one : (T.cfcApply (fun _ => (1 : ℝ))).toClm = 1 := by
  simp only [cfcApply_toClm]
  exact cfc_one ℝ T.toClm T.isSelfAdjoint_toClm

/-- **Spectral mapping theorem**: σ(f(T)) = f(σ(T)).

The spectrum of f(T) is exactly the image of σ(T) under f.
This is fundamental to spectral theory: it tells us that applying
a function to an operator transforms its spectrum in the expected way.

For the mass gap, if σ(H) = {0} ∪ [Δ, ∞), then σ(e^{-βH}) = {1} ∪ (0, e^{-βΔ}],
which is how the mass gap manifests in the partition function. -/
theorem cfcApply_spectrum [Nontrivial H]
    (f : ℝ → ℝ)
    (hf : ContinuousOn f (spectrum ℝ T.toClm)) :
    spectrum ℝ (T.cfcApply f).toClm = f '' (spectrum ℝ T.toClm) := by
  simp only [cfcApply_toClm]
  exact @cfc_map_spectrum ℝ (H →L[ℂ] H) IsSelfAdjoint _ _ _ _ _ _ _ _ _ _
    f T.toClm T.isSelfAdjoint_toClm hf

end BoundedSelfAdjoint

/-- **Mathlib debt axiom (session 239; statement corrected session 647):**
    Spectral PVM existence for bounded self-adjoint operators.

    **Mathematical content.** For every bounded self-adjoint operator `T` on
    a complex Hilbert space, there exists a projection-valued measure `E`
    on ℝ representing `T` as the spectral integral `T = ∫ λ dE(λ)`: the
    dyadic Riemann-Stieltjes sums
    `(E.stepApprox (fun t => (t : ℂ)) n) x = Σ_k λ_k • E([λ_k, λ_k + 2⁻ⁿ)) x`
    converge to `T x` for every `x ∈ H`. This is the existence half of the
    bounded spectral theorem (Reed-Simon Vol I, Thm VII.7-VII.8,
    projection-valued-measure form), stated in the strong Riemann-sum
    form on which the file family's integral notion is built
    (`stepApprox` in SpectralMeasure.lean, `integralBounded` in
    PVMIntegration.lean).

    **Statement history (honesty-critical).** From session 239 to session
    646 this axiom was stated as `⟨x, T y⟩ = E.scalarMeasure x y Set.univ`.
    Since every PVM satisfies `proj_univ : E(univ) = I`, that right-hand
    side equals `⟨x, y⟩` for ANY `E`, so the old statement asserted
    `T = I` for every bounded self-adjoint `T` — false for `T ≠ I`, and
    instantiating `H := ℂ`, `T := 0` made `False` derivable. The session
    646 source audit flagged the axiom as logically inconsistent; session
    647 restated it as the genuine spectral representation above. The
    intended content (`T = ∫ λ dE(λ)`) was always what the docstring
    claimed; only the formal statement was wrong.

    **Witness uniqueness (remark, not formalized).** The convergence
    property pins `E` down: each partial sum is a finite combination of
    `E`-projections (which pairwise commute by `proj_inter`), so the
    strong limit `T` commutes with every `E(S)`; on the exhausting
    reducing subspaces `ran E([-m, m))` the sums converge to the
    compactly supported spectral integral, whose moments are the powers
    of the restricted `T`, and Stone-Weierstrass uniqueness applies.
    Hence `spectralPVM` (the `Exists.choose` witness below) denotes
    *the* spectral measure of `T` — which is what the downstream
    consumer `constructSpectralPVM` (SpectralTheorem.lean) relies on.

    **Mathlib gap.** Mathlib v4.30 has the continuous functional calculus
    for self-adjoint elements of C*-algebras
    (`Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus`) and
    the spectral theorem for compact self-adjoint operators on a Hilbert
    space, but does *not* have the PVM form of the spectral theorem for
    arbitrary bounded self-adjoint operators. Constructing the PVM
    either via Riesz-Markov (dualising `f ↦ ⟨x, f(T)y⟩` for continuous
    f) or directly via spectral projections is a 500+ line formalization
    effort — charter build-queue work per
    docs/YANG-MILLS-CONSTRUCTION.md.

    **Independence finding (recorded session 736; recon session 733 —
    NOT the textbook statement).** As quantified, this axiom is *not
    provable in ZFC* and is *false under CH* at continuous-spectrum
    instances. `ProjectionValuedMeasure` (SpectralMeasure.lean, s736
    anchor: `structure ProjectionValuedMeasure`) requires
    `proj : Set ℝ → OrthogonalProjection H` with `proj_inter` and
    `proj_iUnion_disjoint` quantified over **arbitrary** sets — no
    measurability hypothesis. Take `T` = multiplication by the
    coordinate on L²[0,1] (bounded, self-adjoint). Any all-sets PVM
    representing `T` restricts on Borel sets to the standard spectral
    measure (bounded moment uniqueness — the witness-uniqueness remark
    above); `proj_inter` over arbitrary sets forces each `E(V)` into
    the commutant of L^∞[0,1] (maximal abelian), so `E(V)` is
    multiplication by an indicator `1_{W(V)}`, and
    `proj_iUnion_disjoint` over arbitrary disjoint families then makes
    `S ↦ Leb(W(S))` a σ-additive, total-mass-1, singleton-vanishing
    extension of Lebesgue measure to ALL subsets of [0,1]. Under CH no
    such extension exists (Banach–Kuratowski 1929); in ZFC its
    existence carries real-valued-measurable-cardinal strength
    (Ulam 1930). The metatheoretic argument is textbook-level and NOT
    formalized. The diagonal family (`diagPVM`) is untouched — atomic
    PVMs extend to all sets canonically by summing over atoms, which is
    exactly why the diagonal program never hit this.

    **Program consequence.** This axiom is *superseded, not
    discharged*: the Borel-grade replacement (`BorelPVM`, `proj`
    restricted to measurable sets — where Reed–Simon VII.7-8 actually
    lives) is built by the spectral general-case program
    (`META/spectral-general-case-program-2026-07-23.md`, Stage 1). The
    axiom remains for its existing consumers and is headed for
    deprecated-with-zero-consumers; deletion is a level-2 proposal.
    **s797 execution note (prop-2026-08-02-004).** The approved Stage-5
    deletion pass removed the paired front theorems
    (`spectral_theorem_axiom` + `spectral_theorem`,
    SpectralTheorem.lean; `bounded_spectral_theorem`, tombstone below)
    but KEPT this axiom: the mandated fresh consumer grep found it
    still live-consumed via `spectralPVM_exists` → `spectralPVM` →
    `constructSpectralPVM` (SpectralTheorem.lean) → the statement of
    `constructSpectralPVM_domain_scalarMeasure_axiom`. Its deletion
    waits on the spectralPVM-consumer migration (~500-800 LOC, priced
    in Axioms/MathLibDebt.lean).

    **The last link of that chain changed 2026-09-07.** The terminal
    axiom was deleted for being FALSE (universal refutation:
    `SpectralTheorem.domain_secondMoment_characterisation_yields_false`,
    pure kernel). `constructSpectralPVM` now appears in exactly one
    statement — the HYPOTHESIS of
    `constructSpectralPVM_domain_scalarMeasure_axiom_yields_false`,
    the conditional form of that refutation, which names the false
    characterisation without asserting it. So this axiom's surviving
    consumer chain terminates in a refutation artifact rather than in a
    claim the library makes. That is a weaker warrant for keeping it
    than the s797 grep recorded, and re-pricing the migration against
    it is open work, not a settled reason. Do not read the sentence
    above as still current on its own.

    **References.**
    * Reed & Simon Vol. I, Thm VII.7-VII.8 (spectral theorem, PVM form).
    * Birman & Solomyak, *Spectral Theory of Self-Adjoint Operators*,
      Ch. 5.
    * Kato, *Perturbation Theory for Linear Operators*, V.3.
    * Banach & Kuratowski, *Sur une généralisation du problème de la
      mesure*, Fund. Math. 14 (1929) — no total σ-additive
      singleton-vanishing extension of Lebesgue measure under CH.
    * Ulam, *Zur Masstheorie in der allgemeinen Mengenlehre*,
      Fund. Math. 16 (1930) — real-valued measurable cardinals. -/
private axiom spectralPVM_exists_axiom (T : BoundedSelfAdjoint H) :
    ∃ (E : ProjectionValuedMeasure H),
      ∀ (x : H), Filter.Tendsto
        (fun n : ℕ => (E.stepApprox (fun t : ℝ => (t : ℂ)) n) x)
        Filter.atTop (nhds (T.toClm x))

/-- Existence of the spectral PVM for a bounded self-adjoint operator.

    Given a bounded self-adjoint T, there exists a PVM E on ℝ whose
    dyadic spectral Riemann sums of the identity function converge
    strongly to T — i.e. `T = ∫ λ dE(λ)`.

    Carried by `spectralPVM_exists_axiom` (Mathlib-debt; see that axiom
    for the construction outline, the session 647 statement correction,
    and the Mathlib-gap analysis). -/
private theorem spectralPVM_exists (T : BoundedSelfAdjoint H) :
    ∃ (E : ProjectionValuedMeasure H),
      ∀ (x : H), Filter.Tendsto
        (fun n : ℕ => (E.stepApprox (fun t : ℝ => (t : ℂ)) n) x)
        Filter.atTop (nhds (T.toClm x)) :=
  spectralPVM_exists_axiom T

/-- The spectral PVM for a bounded self-adjoint operator.
    Defined via `Exists.choose` from `spectralPVM_exists`.
    The existence content lives in the Prop-valued, axiom-backed
    existence theorem, not in the definition body — the placement
    originally chosen to keep the then-open sorry contagion-free. -/
noncomputable def spectralPVM (T : BoundedSelfAdjoint H) :
    ProjectionValuedMeasure H :=
  (spectralPVM_exists T).choose

/- ══════════════════════════════════════════════════════════════════════
TOMBSTONE — deleted s797, prop-2026-08-02-004 (approved by Mischa
2026-08-06: "DELETE with tombstone comments preserving the
ZFC-independence finding; fresh consumer grep before deletion per
bank §8 step 3").

`theorem bounded_spectral_theorem` stood here: for bounded self-adjoint
T, the dyadic Riemann–Stieltjes sums of `spectralPVM T` converge
strongly to T at every vector — the axiom-backed front form of
`T = ∫ λ dE(λ)` over the all-sets `ProjectionValuedMeasure` (statement
corrected s647; the s239-646 form was inconsistent, asserting T = I).
Its body was `(spectralPVM_exists T).choose_spec`.

WHY DELETED. Superseded by the PROVED Borel-grade tie
`RMKSpectral.boundedBorelPVM_tie` (s746, RMKSpectralConstruction.lean)
— the same statement shape one honest grade down (`BorelPVM`, proj
restricted to measurable sets), constructed via Riesz–Markov with no
spectral axiom. Zero term-mode consumers at deletion time (fresh grep
at execution, s797: only audit pins and comments referenced the name).

ZFC-INDEPENDENCE FINDING (PRESERVED per the approval): the all-sets
existence this theorem repackaged is *not provable in ZFC* and is
*false under CH* at continuous-spectrum instances — for multiplication
by the coordinate on L²[0,1], an all-sets representing PVM would induce
a σ-additive, total-mass-1, singleton-vanishing extension of Lebesgue
measure to ALL subsets of [0,1]: impossible under CH
(Banach–Kuratowski 1929), of real-valued-measurable-cardinal strength
in ZFC (Ulam 1930). The full argument lives in the
`spectralPVM_exists_axiom` docstring above. That axiom SURVIVES this
deletion pass: the s797 fresh consumer grep found it still
live-consumed via `spectralPVM_exists` → `spectralPVM` →
`constructSpectralPVM` (SpectralTheorem.lean) → the statement of
`constructSpectralPVM_domain_scalarMeasure_axiom`; its deletion waits
on the spectralPVM-consumer migration (~500-800 LOC, priced in
Axioms/MathLibDebt.lean). **Superseded 2026-09-07:** that terminal axiom
was deleted as FALSE, so the chain now ends in the hypothesis of the
conditional refutation rather than in a live claim — see the expanded
note on the `spectralPVM_exists_axiom` docstring above.
══════════════════════════════════════════════════════════════════════ -/

/-- For a self-adjoint unbounded operator T, the imaginary unit i is in the
resolvent set: i ∈ ρ(T).

This is because σ(T) ⊆ ℝ for self-adjoint T (by `spectrum_real`), and
i has nonzero imaginary part. The resolvent R(i) = (T - iI)^{-1} is
therefore a well-defined bounded operator.

This is a key step toward the bounded transform: the resolvent at i
is used to construct (I + T²)^{-1} via R(i)†R(i) = (T+i)^{-1}(T-i)^{-1}
= (T² + I)^{-1}.

Reference: Reed & Simon Vol. I, Thm VIII.3 (spectrum of self-adjoint operators). -/
theorem selfAdjoint_imagUnit_in_resolventSet {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : Complex.I ∈ T.resolventSet := by
  -- Complex.I ∉ T.spectrum because T.spectrum ⊆ {z | z.im = 0}
  -- and Complex.I.im = 1 ≠ 0
  by_contra h_not_res
  -- h_not_res : Complex.I ∉ T.resolventSet, i.e., Complex.I ∈ T.spectrum
  have h_spec : Complex.I ∈ T.spectrum := h_not_res
  have h_real := UnboundedOperator.spectrum_real hsa h_spec
  -- h_real : Complex.I.im = 0
  simp [Complex.I_im] at h_real

/-- The resolvent of a self-adjoint operator at i: R(i) = (T - iI)^{-1}.

This bounded operator exists because i ∈ ρ(T) (self-adjoint operators
have real spectrum). It has operator norm ‖R(i)‖ ≤ 1 (from the lower
bound ‖(T-iI)x‖ ≥ ‖x‖ for symmetric T).

The resolvent at i is a building block for the bounded transform:
- R(i)† = R(-i) = (T + iI)^{-1}
- R(i)†R(i) = (I + T²)^{-1}
- B = T · (I + T²)^{-1/2} is defined using CFC.sqrt of R(i)†R(i)

Reference: Reed & Simon Vol. I, Sec. VIII.3. -/
noncomputable def resolventAtI (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : H →L[ℂ] H :=
  T.resolvent Complex.I (selfAdjoint_imagUnit_in_resolventSet hsa)

/-- For a self-adjoint unbounded operator T, any z with nonzero imaginary
part is in the resolvent set. This generalizes `selfAdjoint_imagUnit_in_resolventSet`
to arbitrary non-real complex numbers.

Reference: Reed & Simon Vol. I, Thm VIII.3. -/
theorem selfAdjoint_nonreal_in_resolventSet {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) {z : ℂ} (hz : z.im ≠ 0) : z ∈ T.resolventSet := by
  by_contra h_not_res
  have h_spec : z ∈ T.spectrum := h_not_res
  exact hz (UnboundedOperator.spectrum_real hsa h_spec)

/-- The resolvent of a self-adjoint operator at -i: R(-i) = (T + iI)^{-1}. -/
noncomputable def resolventAtNegI (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : H →L[ℂ] H :=
  T.resolvent (-Complex.I) (selfAdjoint_nonreal_in_resolventSet hsa (by simp [Complex.neg_im]))

/-- The resolvent at i has operator norm at most 1: ‖R(i)‖ ≤ 1.

This follows from the lower bound ‖(T - iI)x‖ ≥ |Im(i)| · ‖x‖ = ‖x‖
for symmetric operators. Since R(i)y = x where (T-iI)x = y, we get
‖R(i)y‖ = ‖x‖ ≤ ‖(T-iI)x‖ = ‖y‖.

This norm bound is critical for the bounded transform: it ensures that
R(i)†R(i) = (T²+I)^{-1} has norm at most 1, so CFC.sqrt can be applied
to give an operator of norm at most 1.

Reference: Reed & Simon Vol. I, proof of Thm VIII.3 (resolvent bound). -/
theorem resolventAtI_norm_le_one {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : ‖resolventAtI T hsa‖ ≤ 1 := by
  apply ContinuousLinearMap.opNorm_le_bound _ zero_le_one
  intro y
  simp only [one_mul]
  -- resolventAtI T hsa = T.resolvent Complex.I ...
  set R := resolventAtI T hsa with hR_def
  set hz := selfAdjoint_imagUnit_in_resolventSet hsa
  -- Get the defining property of the resolvent
  have hspec := hz.2.choose_spec y
  obtain ⟨x, hx_shift, hx_eq⟩ := hspec
  -- R y = ↑x, so ‖R y‖ = ‖↑x‖
  rw [hR_def, resolventAtI, UnboundedOperator.resolvent]
  rw [show (hz.2.choose : H →L[ℂ] H) y = (↑x : H) from hx_eq]
  -- ‖x‖ ≤ ‖(T-iI)x‖ = ‖y‖
  have hest := hsa.isSymmetric.norm_shiftByScalar_le Complex.I x
  rw [Complex.I_im, abs_one, one_mul] at hest
  calc ‖(↑x : H)‖ ≤ ‖T.shiftByScalar Complex.I x‖ := hest
    _ = ‖y‖ := by rw [hx_shift]

/-- The Gram operator S = R(i)† R(i) = (I + T²)⁻¹ for self-adjoint T.

This is the composition of the resolvent at i with its adjoint. For
self-adjoint T, we have R(i) = (T - iI)⁻¹ and R(i)† = R(-i) = (T + iI)⁻¹,
so S = R(-i) R(i) = (T + iI)⁻¹(T - iI)⁻¹.

Formally, S = (I + T²)⁻¹: for x ∈ D(T²),
  (T + iI)(T - iI)x = (T² + I)x,
so (T + iI)⁻¹(T - iI)⁻¹ = ((T - iI)(T + iI))⁻¹ = (T² + I)⁻¹.

Key properties:
- S is bounded: ‖S‖ ≤ ‖R(i)†‖ · ‖R(i)‖ ≤ 1
- S is self-adjoint: S = (star R_i * R_i), and star(star A * A) = star A * A
- S is nonneg: ⟨x, Sx⟩ = ⟨R_i x, R_i x⟩ = ‖R_i x‖² ≥ 0

Reference: Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
Sec. 10.1 (preparation for bounded transform). -/
noncomputable def gramResolvent (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : H →L[ℂ] H :=
  (star (resolventAtI T hsa)) * (resolventAtI T hsa)

/-- The Gram operator is self-adjoint: star(R†R) = R†R.

This is a general fact for operators of the form A†A: star(A†A) = A†A†† = A†A. -/
theorem gramResolvent_isSelfAdjoint {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    IsSelfAdjoint (gramResolvent T hsa) := by
  unfold gramResolvent
  exact IsSelfAdjoint.star_mul_self (resolventAtI T hsa)

/-- The Gram operator as a BoundedSelfAdjoint. -/
noncomputable def gramResolventSA (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : BoundedSelfAdjoint H where
  toClm := gramResolvent T hsa
  self_adjoint := by
    intro x y
    have hsa_gram := gramResolvent_isSelfAdjoint hsa
    have h_star : star (gramResolvent T hsa) = gramResolvent T hsa := hsa_gram
    calc @inner ℂ H _ (gramResolvent T hsa x) y
        = @inner ℂ H _ x (star (gramResolvent T hsa) y) := by
          rw [ContinuousLinearMap.star_eq_adjoint,
              ContinuousLinearMap.adjoint_inner_right]
      _ = @inner ℂ H _ x (gramResolvent T hsa y) := by rw [h_star]

/-- The Gram operator has norm at most 1: ‖R†R‖ ≤ 1. -/
theorem gramResolvent_norm_le_one {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : ‖gramResolvent T hsa‖ ≤ 1 := by
  unfold gramResolvent
  calc ‖star (resolventAtI T hsa) * resolventAtI T hsa‖
      = ‖resolventAtI T hsa‖ * ‖resolventAtI T hsa‖ :=
        CStarRing.norm_star_mul_self
    _ ≤ 1 * 1 := by
        apply mul_le_mul (resolventAtI_norm_le_one hsa) (resolventAtI_norm_le_one hsa)
          (norm_nonneg _) zero_le_one
    _ = 1 := one_mul 1

/-- The Gram operator is nonneg: ⟨x, Sx⟩ = ‖R(i)x‖² ≥ 0.

This is the key positivity property: the Gram operator R†R is always
nonneg because ⟨x, R†Rx⟩ = ⟨Rx, Rx⟩ = ‖Rx‖² ≥ 0. -/
theorem gramResolvent_inner_nonneg {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : H) :
    0 ≤ RCLike.re (@inner ℂ H _ x (gramResolvent T hsa x)) := by
  unfold gramResolvent
  simp only [ContinuousLinearMap.mul_apply]
  rw [ContinuousLinearMap.star_eq_adjoint,
      ContinuousLinearMap.adjoint_inner_right]
  rw [inner_self_eq_norm_mul_norm]
  positivity

/-- Local instances for the spectral order on B(H) = H →L[ℂ] H.

The spectral order on a C*-algebra is not a global instance in Mathlib
because it could conflict with other orderings. We instantiate it here
for B(H) since it's needed for CFC.sqrt and positivity. -/
noncomputable instance instPartialOrderCLM :
    PartialOrder (H →L[ℂ] H) := CStarAlgebra.spectralOrder (H →L[ℂ] H)

noncomputable instance instStarOrderedRingCLM :
    StarOrderedRing (H →L[ℂ] H) := CStarAlgebra.spectralOrderedRing (H →L[ℂ] H)

/-- The Gram operator is nonneg in the C*-algebra partial order: 0 ≤ S.

For the C*-algebra `H →L[ℂ] H`, an element a is nonneg (0 ≤ a) iff
a is self-adjoint and has nonneg spectrum. Since S = R†R = star(R) * R,
it is nonneg by the general C*-algebra fact that star(a) * a ≥ 0.

This is needed to apply CFC.sqrt to S. -/
theorem gramResolvent_nonneg {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : 0 ≤ gramResolvent T hsa :=
  star_mul_self_nonneg (resolventAtI T hsa)

/-- The resolvent R(i) maps H into D(T): for every y ∈ H, R(i)y ∈ D(T).

This is immediate from the definition: R(i) = (T-iI)^{-1}, so R(i)y
is the unique x ∈ D(T) such that (T-iI)x = y. -/
theorem resolventAtI_maps_to_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (y : H) :
    resolventAtI T hsa y ∈ (T.domain : Set H) := by
  set hz := selfAdjoint_imagUnit_in_resolventSet hsa
  obtain ⟨x, _, hx_eq⟩ := hz.2.choose_spec y
  rw [resolventAtI, UnboundedOperator.resolvent, hx_eq]
  exact x.2

/-- The action of T on resolvent values: T(R(i)y) = y + i · R(i)y.

Since R(i) = (T - iI)^{-1}, we have (T - iI)(R(i)y) = y, i.e.,
T(R(i)y) - i·R(i)y = y, so T(R(i)y) = y + i·R(i)y.

This shows that T ∘ R(i) = Id + i · R(i) as an operator on H,
which is manifestly bounded. -/
theorem T_resolventAtI_eq {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (y : H) :
    T.toFun ⟨resolventAtI T hsa y, resolventAtI_maps_to_domain hsa y⟩ =
      y + Complex.I • resolventAtI T hsa y := by
  set hz := selfAdjoint_imagUnit_in_resolventSet hsa
  obtain ⟨x, hx_shift, hx_eq⟩ := hz.2.choose_spec y
  -- hx_eq : (hz.2.choose) y = ↑x, i.e., resolventAtI T hsa y = ↑x
  -- hx_shift : T.shiftByScalar I x = y
  -- Extract the shift equation: T(x) - I·x = y, i.e., T(x) = y + I·x
  have hT_eq : T.toFun x = y + Complex.I • (↑x : H) := by
    have := hx_shift
    simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at this
    -- this : T.toFun x - Complex.I • ↑x = y
    rw [sub_eq_iff_eq_add] at this
    exact this
  -- The subtype elements are equal because their coercions match
  have hcoe_eq : (⟨resolventAtI T hsa y, resolventAtI_maps_to_domain hsa y⟩ : T.domain) = x := by
    apply Subtype.ext
    change resolventAtI T hsa y = ↑x
    exact hx_eq
  rw [hcoe_eq, hT_eq]
  congr 1
  -- Need: I • ↑x = I • resolventAtI T hsa y, i.e., ↑x = resolventAtI T hsa y
  change Complex.I • (↑x : H) = Complex.I • resolventAtI T hsa y
  congr 1
  -- hx_eq : hz.2.choose y = ↑x, and resolventAtI T hsa y = hz.2.choose y
  exact hx_eq.symm

/-- The square root of the Gram operator: √S = √(R†R) = (I + T²)^{-1/2}.

This is defined via `CFC.sqrt` from Mathlib's continuous functional calculus
for nonneg operators. Since S = R†R ≥ 0 and 0 ≤ S ≤ I, the square root
satisfies 0 ≤ √S ≤ I and (√S)² = S.

In the bounded transform construction, √S = (I + T²)^{-1/2} and then
B = T ∘ √S is the bounded transform (provided √S maps H into D(T)). -/
noncomputable def gramSqrt (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : H →L[ℂ] H :=
  CFC.sqrt (gramResolvent T hsa)

/-- The square root of the Gram operator is nonneg: 0 ≤ √S. -/
theorem gramSqrt_nonneg {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : 0 ≤ gramSqrt T hsa :=
  CFC.sqrt_nonneg (gramResolvent T hsa)

/-- The square root of the Gram operator is self-adjoint. -/
theorem gramSqrt_isSelfAdjoint {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : IsSelfAdjoint (gramSqrt T hsa) :=
  (gramSqrt_nonneg hsa).isSelfAdjoint

/-- The square of the square root recovers the Gram operator: (√S)² = S. -/
theorem gramSqrt_mul_self {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    gramSqrt T hsa * gramSqrt T hsa = gramResolvent T hsa :=
  CFC.sqrt_mul_sqrt_self (gramResolvent T hsa) (gramResolvent_nonneg hsa)

/-- The resolvent R(-i) = (T + iI)^{-1} maps H into D(T).

This is the analogue of `resolventAtI_maps_to_domain` for the resolvent
at -i. Since -i has nonzero imaginary part, it lies in the resolvent set
of any self-adjoint operator, and R(-i)y is the unique x ∈ D(T) such
that (T + iI)x = y. -/
theorem resolventAtNegI_maps_to_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (y : H) :
    resolventAtNegI T hsa y ∈ (T.domain : Set H) := by
  set hz := selfAdjoint_nonreal_in_resolventSet hsa (z := -Complex.I) (by simp [Complex.neg_im])
  obtain ⟨x, _, hx_eq⟩ := hz.2.choose_spec y
  rw [resolventAtNegI, UnboundedOperator.resolvent, hx_eq]
  exact x.2

/-- The CLM adjoint of R(i) equals R(-i) for self-adjoint T.

For self-adjoint T, the resolvent at i and at -i are related by the
CLM adjoint: star(R(i)) = R(-i). This is because for u = R(-i)x ∈ D(T)
and v = R(i)y ∈ D(T):

  ⟨R(-i) x, y⟩ = ⟨u, Tv - iv⟩ = ⟨u, Tv⟩ - i·⟨u, v⟩
                = ⟨Tu, v⟩ - i·⟨u, v⟩       (T self-adjoint on D(T))
                = ⟨x - iu, v⟩ - i·⟨u, v⟩   (Tu = x - iu from resolvent)
                = ⟨x, v⟩ - (-i)·⟨u,v⟩ - i·⟨u,v⟩  (conjugate-linear in 1st arg)
                = ⟨x, v⟩ = ⟨x, R(i)y⟩ -/
theorem star_resolventAtI_eq_resolventAtNegI {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    star (resolventAtI T hsa) = resolventAtNegI T hsa := by
  -- Suffices to show ⟨(star R_i) x, y⟩ = ⟨R(-i) x, y⟩ for all x, y
  -- LHS = ⟨x, R_i y⟩ by adjoint
  -- RHS = ⟨R(-i) x, y⟩ computed via self-adjointness
  -- Suffices: ∀ x y, ⟨star(R_i) x, y⟩ = ⟨R(-i) x, y⟩
  -- Since star(R_i) x = R_i† x, we have ⟨R_i† x, y⟩ = ⟨x, R_i y⟩.
  -- So we need ⟨x, R_i y⟩ = ⟨R(-i) x, y⟩.
  -- Equivalently, inner(R(-i) x, y) = inner(x, R_i y) for all x, y.
  rw [ContinuousLinearMap.star_eq_adjoint]
  ext x
  apply @ext_inner_left ℂ H
  intro y
  rw [ContinuousLinearMap.adjoint_inner_right]
  -- Goal: ⟨y, R_i x⟩ = ⟨y, R(-i) x⟩
  -- Wait, adjoint_inner_right says ⟨x, A† y⟩ = ⟨A x, y⟩
  -- Actually: adjoint_inner_right (A : E →L[𝕜] F) (x : E) (y : F) : ⟨x, A† y⟩ = ⟨A x, y⟩
  -- So: ⟨y, (R_i†) x⟩ = ⟨R_i y, x⟩
  -- After rw, goal should be: ⟨R_i y, x⟩ = ⟨y, R(-i) x⟩
  -- i.e., ⟨↑u, x⟩ = ⟨y, ↑v⟩ where u = R_i y, v = R(-i) x
  set u := (⟨resolventAtI T hsa y, resolventAtI_maps_to_domain hsa y⟩ : T.domain)
  set v := (⟨resolventAtNegI T hsa x, resolventAtNegI_maps_to_domain hsa x⟩ : T.domain)
  have hTu := T_resolventAtI_eq hsa y
  -- hTu : T.toFun u = y + I • ↑u
  have hTv : T.toFun v = x - Complex.I • (↑v : H) := by
    set hz_neg := selfAdjoint_nonreal_in_resolventSet hsa
      (z := -Complex.I) (by simp [Complex.neg_im])
    obtain ⟨x', hx'_shift, hx'_eq⟩ := hz_neg.2.choose_spec x
    have hcoe_eq : v = x' := by
      apply Subtype.ext
      exact hx'_eq
    rw [hcoe_eq]
    simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hx'_shift
    rw [neg_smul, sub_neg_eq_add] at hx'_shift
    rw [eq_sub_iff_add_eq]
    exact hx'_shift
  -- Goal: ⟨R_i y, x⟩ = ⟨y, R(-i) x⟩
  -- i.e., ⟨↑u, x⟩ = ⟨y, ↑v⟩
  -- Rewrite x = Tv + I·↑v on the LHS
  have hx_eq : x = T.toFun v + Complex.I • (↑v : H) := by
    rw [hTv]; abel
  conv_lhs => rw [hx_eq]
  rw [@inner_add_right ℂ H, @inner_smul_right ℂ H]
  -- Goal: ⟨↑u, T.toFun v⟩ + I * ⟨↑u, ↑v⟩ = ⟨y, ↑v⟩
  -- Use self-adjointness: ⟨↑u, T.toFun v⟩ = ⟨T.toFun u, ↑v⟩
  rw [← hsa.isSymmetric u v, hTu]
  rw [@inner_add_left ℂ H, @inner_smul_left ℂ H]
  -- Goal: ⟨y, ↑v⟩ + (starRingEnd ℂ I) * ⟨↑u, ↑v⟩ + I * ⟨↑u, ↑v⟩ = ⟨y, ↑v⟩
  -- starRingEnd ℂ I = conj(I) = -I, so (-I) * x + I * x = 0
  simp [Complex.conj_I]
  ring

/-- The Gram operator S = R†R maps H into D(T).

Since star(R(i)) = R(-i) (by `star_resolventAtI_eq_resolventAtNegI`),
we have S y = R(-i)(R(i)y). Both R(i) and R(-i) map H into D(T),
so S maps H into D(T). -/
theorem gramResolvent_maps_to_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (y : H) :
    gramResolvent T hsa y ∈ (T.domain : Set H) := by
  -- S y = star(R_i)(R_i y) = R(-i)(R_i y)
  unfold gramResolvent
  simp only [ContinuousLinearMap.mul_apply]
  rw [star_resolventAtI_eq_resolventAtNegI hsa]
  exact resolventAtNegI_maps_to_domain hsa (resolventAtI T hsa y)

/-- The action of T on the Gram operator: T(Sy) = R(i)y - i · Sy.

This is the key identity showing T ∘ S is a bounded operator.
Since S = R(-i) ∘ R(i) and T(R(-i)w) = w - i · R(-i)w for any w,
we get T(Sy) = T(R(-i)(R(i)y)) = R(i)y - i · R(-i)(R(i)y) = R(i)y - i · Sy. -/
theorem T_gramResolvent_eq {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (y : H) :
    T.toFun ⟨gramResolvent T hsa y, gramResolvent_maps_to_domain hsa y⟩ =
      resolventAtI T hsa y - Complex.I • gramResolvent T hsa y := by
  -- S y = R(-i)(R_i y) and T(R(-i)w) = w - i·R(-i)w
  -- So T(Sy) = T(R(-i)(R_i y)) = R_i y - i · R(-i)(R_i y) = R_i y - i · Sy
  --
  -- The key subtlety: gramResolvent_maps_to_domain uses star_resolventAtI_eq_resolventAtNegI
  -- to show S y = R(-i)(R_i y) ∈ D(T). We need to match the subtype element
  -- ⟨S y, gramResolvent_maps_to_domain hsa y⟩ with the one obtained from resolventAtNegI.

  -- First, show S y = R(-i)(R_i y) as elements of H
  have hSy_eq : gramResolvent T hsa y = resolventAtNegI T hsa (resolventAtI T hsa y) := by
    unfold gramResolvent
    simp only [ContinuousLinearMap.mul_apply]
    rw [star_resolventAtI_eq_resolventAtNegI hsa]

  -- The domain elements match
  have hdom_eq : (⟨gramResolvent T hsa y, gramResolvent_maps_to_domain hsa y⟩ : T.domain) =
      ⟨resolventAtNegI T hsa (resolventAtI T hsa y),
       resolventAtNegI_maps_to_domain hsa (resolventAtI T hsa y)⟩ := by
    apply Subtype.ext
    exact hSy_eq

  rw [hdom_eq]

  -- Now need: T(R(-i)(R_i y)) = R_i y - i · R(-i)(R_i y)
  -- Use the resolvent identity for R(-i) at w = R_i y:
  -- (T - (-i)I)(R(-i) w) = w means T(R(-i)w) = w + (-i) · R(-i)w = w - i · R(-i)w
  set w := resolventAtI T hsa y
  set hz_neg := selfAdjoint_nonreal_in_resolventSet hsa
    (z := -Complex.I) (by simp [Complex.neg_im])
  obtain ⟨x', hx'_shift, hx'_eq⟩ := hz_neg.2.choose_spec w
  -- x' ∈ D(T), (T - (-i)I)x' = w, R(-i)w = ↑x'
  have hcoe_eq :
    (⟨resolventAtNegI T hsa w,
      resolventAtNegI_maps_to_domain hsa w⟩ : T.domain) = x' := by
    apply Subtype.ext
    exact hx'_eq

  rw [hcoe_eq]
  simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hx'_shift
  -- hx'_shift : T.toFun x' - (-I) • ↑x' = w
  rw [neg_smul, sub_neg_eq_add] at hx'_shift
  -- hx'_shift : T.toFun x' + I • ↑x' = w
  -- Need: T.toFun x' = w - I • R(-i)(R_i y) = w - I • ↑x'
  have hTx' : T.toFun x' = w - Complex.I • (↑x' : H) := by
    rw [eq_sub_iff_add_eq]; exact hx'_shift
  rw [hTx', hSy_eq]
  -- Need: w - I • ↑x' = w - I • R(-i) w
  congr 1
  congr 1
  -- ↑x' = R(-i) w = resolventAtNegI T hsa w
  exact hx'_eq.symm

/-- S^n maps H into D(T) for all n ≥ 1.

This is proved by induction: S maps H → D(T) (by `gramResolvent_maps_to_domain`),
and for the inductive step, S^{n+1} y = S(S^n y) where S^n y ∈ H and S maps H → D(T). -/
theorem gramResolvent_pow_maps_to_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (n : ℕ) (hn : 0 < n) (y : H) :
    ((gramResolvent T hsa) ^ n) y ∈ (T.domain : Set H) := by
  induction n with
  | zero => omega
  | succ m ih =>
    rw [pow_succ']
    simp only [ContinuousLinearMap.mul_apply]
    -- (gramResolvent)^(m+1) y = gramResolvent ((gramResolvent)^m y)
    -- gramResolvent maps H → D(T)
    exact gramResolvent_maps_to_domain hsa _

/-- The composition T ∘ S as a bounded operator on all of H.

Since T(Sy) = R(i)y - i · Sy for all y ∈ H (by `T_gramResolvent_eq`),
the composition T ∘ S is the bounded operator R(i) - i · S. -/
noncomputable def T_comp_gramResolvent_clm (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : H →L[ℂ] H :=
  resolventAtI T hsa - Complex.I • gramResolvent T hsa

/-- T ∘ S equals the explicit bounded CLM R(i) - i·S. -/
theorem T_comp_gramResolvent_eq {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (y : H) :
    T.toFun ⟨gramResolvent T hsa y, gramResolvent_maps_to_domain hsa y⟩ =
      T_comp_gramResolvent_clm T hsa y := by
  rw [T_comp_gramResolvent_clm, ContinuousLinearMap.sub_apply, ContinuousLinearMap.smul_apply]
  exact T_gramResolvent_eq hsa y

/-- T(S^n y) can be expressed via the bounded operator B_S = T∘S and S^{n-1}.

Specifically, T(S^n y) = B_S(S^{n-1} y) where B_S = R(i) - iS. This shows that
T ∘ S^n is bounded for all n ≥ 1, with ‖T(S^n y)‖ ≤ ‖B_S‖ · ‖S‖^{n-1} · ‖y‖. -/
theorem T_gramResolvent_pow_eq {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (n : ℕ) (hn : 0 < n) (y : H) :
    T.toFun ⟨((gramResolvent T hsa) ^ n) y,
      gramResolvent_pow_maps_to_domain hsa n hn y⟩ =
    T_comp_gramResolvent_clm T hsa (((gramResolvent T hsa) ^ (n - 1)) y) := by
  induction n with
  | zero => omega
  | succ m _ =>
    simp only [Nat.succ_sub_one, pow_succ']
    simp only [ContinuousLinearMap.mul_apply]
    -- Goal: T(S(S^m y)) = B_S(S^m y)
    -- This is exactly T_comp_gramResolvent_eq applied to S^m y
    -- The goal already has the right form: T(S(S^m y)) = B_S(S^m y)
    exact T_comp_gramResolvent_eq hsa _

/-- The energy identity for self-adjoint operators: ‖Tx‖² + ‖x‖² = ‖(T-iI)x‖².

For x ∈ D(T) of a self-adjoint T, the cross terms in ‖(T-i)x‖² cancel
because ⟨Tx, x⟩ is real (T is symmetric). This gives:
  ‖Tx‖² + ‖x‖² = ‖Tx - ix‖² = ‖(T-iI)x‖²

Proof: ‖Tx - ix‖² = ‖Tx‖² + ‖x‖² - 2 Re⟨Tx, ix⟩.
⟨Tx, ix⟩ = conj(i) · ⟨Tx, x⟩ = -i · ⟨Tx, x⟩.
For self-adjoint T: ⟨Tx, x⟩ = ⟨x, Tx⟩ = conj(⟨Tx, x⟩), so ⟨Tx, x⟩ ∈ ℝ.
Hence Re(-i · ⟨Tx, x⟩) = 0, and the cross term vanishes. -/
theorem energy_identity {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    ‖T.toFun x‖ * ‖T.toFun x‖ + ‖(↑x : H)‖ * ‖(↑x : H)‖ =
      ‖T.shiftByScalar Complex.I x‖ * ‖T.shiftByScalar Complex.I x‖ := by
  simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk]
  -- Goal: ‖Tx‖·‖Tx‖ + ‖x‖·‖x‖ = ‖Tx - ix‖·‖Tx - ix‖
  -- Expand using norm_sub_sq: ‖a - b‖² = ‖a‖² - 2 Re⟨a,b⟩ + ‖b‖²
  rw [@norm_sub_mul_self ℂ H]
  -- Goal: ‖Tx‖·‖Tx‖ + ‖x‖·‖x‖ =
  --   ‖Tx‖·‖Tx‖ + ‖I•x‖·‖I•x‖ - 2 · re ⟨Tx, I•x⟩
  -- Simplify ‖I•x‖ = ‖x‖ and show the cross term is zero
  have hnorm_Ix : ‖Complex.I • (↑x : H)‖ = ‖(↑x : H)‖ := by
    rw [norm_smul, Complex.norm_I, one_mul]
  rw [hnorm_Ix]
  -- Now need: ‖Tx‖·‖Tx‖ + ‖x‖·‖x‖ = ‖Tx‖·‖Tx‖ + ‖x‖·‖x‖ - 2·re(⟨Tx, I•x⟩)
  -- So need: 2 · re(⟨Tx, I•x⟩) = 0
  suffices h : RCLike.re (@inner ℂ H _ (T.toFun x) (Complex.I • (↑x : H))) = 0 by linarith
  -- ⟨Tx, I•x⟩ = I · ⟨Tx, x⟩ (inner product is linear in 2nd argument)
  rw [@inner_smul_right ℂ H]
  -- Goal: re(I * ⟨Tx, x⟩) = 0
  -- For self-adjoint T, ⟨Tx, x⟩ is real (⟨Tx, x⟩ = conj(⟨Tx, x⟩))
  have hsym := hsa.isSymmetric x x
  -- hsym : ⟨Tx, x⟩ = ⟨x, Tx⟩
  have hconj : @inner ℂ H _ (T.toFun x) (↑x) =
      starRingEnd ℂ (@inner ℂ H _ (↑x) (T.toFun x)) := (inner_conj_symm _ _).symm
  -- hconj : ⟨Tx, x⟩ = conj(⟨x, Tx⟩)
  -- Combined: ⟨x, Tx⟩ = ⟨Tx, x⟩ = conj(⟨x, Tx⟩)
  rw [hsym] at hconj
  -- hconj : ⟨x, Tx⟩ = conj(⟨x, Tx⟩), so im(⟨x, Tx⟩) = 0
  -- Since ⟨Tx, x⟩ = ⟨x, Tx⟩ (by hsym), also im(⟨Tx, x⟩) = 0
  have hreal_xTx : (@inner ℂ H _ (↑x) (T.toFun x)).im = 0 := by
    have h := hconj
    -- h : inner = conj(inner), so inner is real, hence im = 0
    rw [starRingEnd_apply] at h
    have him : (@inner ℂ H _ (↑x) (T.toFun x)).im =
      (star (@inner ℂ H _ (↑x) (T.toFun x))).im := congr_arg Complex.im h
    rw [Complex.star_def, Complex.conj_im] at him
    -- him : im = -im
    linarith
  have hreal : (@inner ℂ H _ (T.toFun x) (↑x)).im = 0 := by
    rw [hsym]; exact hreal_xTx
  -- re(I * z) = -im(z) = 0
  -- Complex.I = RCLike.I for ℂ
  change RCLike.re ((RCLike.I : ℂ) * @inner ℂ H _ (T.toFun x) (↑x)) = 0
  rw [RCLike.I_mul_re]
  -- Goal: -im(⟨Tx, x⟩) = 0
  rw [neg_eq_zero]
  exact_mod_cast hreal

/-- The Gram operator S commutes with the resolvent R(i).

Since S = R(-i)R(i) and R(z)R(w) = R(w)R(z) (resolvents commute), we have
S · R(i) = R(-i)R(i)R(i) = R(-i)R(i)R(i) and R(i)S = R(i)R(-i)R(i).
By commutativity of R(i) and R(-i), these are equal.

This is crucial for showing √S commutes with T (via CFC of S). -/
theorem gramResolvent_comm_resolventAtI {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    gramResolvent T hsa * resolventAtI T hsa =
      resolventAtI T hsa * gramResolvent T hsa := by
  -- S * R_i = (R†R) * R = R† * R² and R_i * S = R * R†R = RR† * R
  -- These are equal iff R† and R commute, which holds for resolvents of self-adjoint T.
  -- Reduce to showing R(-i) and R(i) commute.
  -- It suffices to show R(-i) * R(i) = R(i) * R(-i) (resolvent commutativity)
  -- then S * R(i) = R(-i) * R(i)² = R(i) * R(-i) * R(i) = R(i) * S.
  -- First, prove R(-i) * R(i) = R(i) * R(-i):
  -- Both w₁ = R(-i)(R(i)y) and w₂ = R(i)(R(-i)y) satisfy (T²+I)w = y on D(T²),
  -- and T²+I is injective, so w₁ = w₂.
  have hcomm : resolventAtNegI T hsa * resolventAtI T hsa =
      resolventAtI T hsa * resolventAtNegI T hsa := by
    -- R(-i) and R(i) commute by the first resolvent identity.
    -- R(z)-R(w) = (z-w)•R(z)∘R(w) applied with z=-i,w=i and z=i,w=-i gives
    -- R(z)∘R(w) = (z-w)⁻¹(R(w)-R(z)) which is symmetric in z,w.
    ext y
    simp only [ContinuousLinearMap.mul_apply]
    -- Unfold to expose T.resolvent for the resolvent identity
    unfold resolventAtI resolventAtNegI
    set hz_i := selfAdjoint_imagUnit_in_resolventSet hsa
    set hz_ni := selfAdjoint_nonreal_in_resolventSet hsa
      (z := -Complex.I) (by simp [Complex.neg_im])
    -- Apply resolvent identity pointwise in both directions
    have hri_y : T.resolvent (-Complex.I) hz_ni y -
        T.resolvent Complex.I hz_i y =
        (-Complex.I - Complex.I) •
        T.resolvent (-Complex.I) hz_ni
          (T.resolvent Complex.I hz_i y) := by
      have := congr_fun (congr_arg DFunLike.coe
        (UnboundedOperator.resolvent_identity hz_ni hz_i)) y
      simpa [ContinuousLinearMap.sub_apply,
        ContinuousLinearMap.smul_apply,
        ContinuousLinearMap.comp_apply] using this
    have hri'_y : T.resolvent Complex.I hz_i y -
        T.resolvent (-Complex.I) hz_ni y =
        (Complex.I - (-Complex.I)) •
        T.resolvent Complex.I hz_i
          (T.resolvent (-Complex.I) hz_ni y) := by
      have := congr_fun (congr_arg DFunLike.coe
        (UnboundedOperator.resolvent_identity hz_i hz_ni)) y
      simpa [ContinuousLinearMap.sub_apply,
        ContinuousLinearMap.smul_apply,
        ContinuousLinearMap.comp_apply] using this
    have h2i_ne : (Complex.I - (-Complex.I) : ℂ) ≠ 0 := by
      simp [Complex.ext_iff, Complex.I_re, Complex.I_im]
    -- Rewrite (-i-i) = -(i+i) in hri_y
    rw [show (-Complex.I - Complex.I : ℂ) =
      -(Complex.I - (-Complex.I)) from by ring] at hri_y
    -- Negate both sides: a - b = -(b - a)
    rw [show T.resolvent (-Complex.I) hz_ni y -
      T.resolvent Complex.I hz_i y =
      -(T.resolvent Complex.I hz_i y -
        T.resolvent (-Complex.I) hz_ni y) from by
      simp [neg_sub]] at hri_y
    -- Substitute hri'_y into hri_y, then cancel -(2i)
    rw [hri'_y, neg_smul] at hri_y
    exact (smul_right_injective H h2i_ne
      (neg_inj.mp hri_y)).symm
  unfold gramResolvent
  rw [star_resolventAtI_eq_resolventAtNegI hsa]
  -- Goal: R(-i) * R(i) * R(i) = R(i) * (R(-i) * R(i))
  set R := resolventAtI T hsa
  set Rn := resolventAtNegI T hsa
  change Rn * R * R = R * (Rn * R)
  calc Rn * R * R = (Rn * R) * R := by rfl
    _ = (R * Rn) * R := by rw [hcomm]
    _ = R * (Rn * R) := by rw [mul_assoc]

/-- The square root of the Gram operator commutes with the resolvent R(i).

Since √S = CFC.sqrt(S) is a CFC function of S, and R(i) commutes with S
(by `gramResolvent_comm_resolventAtI`), the CFC commutation theorem
(`Commute.cfcₙ_nnreal`) gives √S commutes with R(i).

This is a key building block for showing √S maps H into D(T) and
for the self-adjointness of the bounded transform. -/
theorem gramSqrt_comm_resolventAtI {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    gramSqrt T hsa * resolventAtI T hsa =
      resolventAtI T hsa * gramSqrt T hsa := by
  -- gramResolvent_comm_resolventAtI gives S * R(i) = R(i) * S
  -- Convert to Commute (SemiconjBy a b b, i.e., a * b = b * a)
  have hcomm : Commute (gramResolvent T hsa) (resolventAtI T hsa) := by
    exact gramResolvent_comm_resolventAtI hsa
  -- CFC.sqrt(S) = cfcₙ NNReal.sqrt S, and by Commute.cfcₙ_nnreal,
  -- Commute S R(i) implies Commute (cfcₙ f S) R(i) for any f
  unfold gramSqrt
  exact hcomm.cfcₙ_nnreal NNReal.sqrt

/-- The square root of the Gram operator commutes with the Gram operator.

This is immediate from CFC: both √S and S are CFC functions of S. -/
theorem gramSqrt_comm_gramResolvent {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    gramSqrt T hsa * gramResolvent T hsa =
      gramResolvent T hsa * gramSqrt T hsa := by
  -- Both are CFC functions of gramResolvent, so they commute
  -- Commute.refl gives Commute S S, cfcₙ_nnreal lifts to Commute (√S) S
  unfold gramSqrt
  exact Commute.cfcₙ_nnreal (Commute.refl (gramResolvent T hsa))
    NNReal.sqrt

/-- √S maps H into range(S) composed with √S⁻¹ — an approximation
result used in the polynomial approximation for gramSqrt_maps_to_domain.

For any y ∈ H: √S(S y) = S(√S y), since √S and S commute. This shows
√S(Sy) ∈ D(T) (since S maps H → D(T)). -/
theorem gramSqrt_gramResolvent_maps_to_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (y : H) :
    gramSqrt T hsa (gramResolvent T hsa y) ∈
      (T.domain : Set H) := by
  -- √S(Sy) = S(√Sy) by commutativity, and S maps H → D(T)
  have hcomm := gramSqrt_comm_gramResolvent hsa
  -- √S ∘ S = S ∘ √S as CLMs
  have h_eq : gramSqrt T hsa (gramResolvent T hsa y) =
      gramResolvent T hsa (gramSqrt T hsa y) := by
    have := congr_fun (congr_arg DFunLike.coe hcomm) y
    simpa [ContinuousLinearMap.mul_apply] using this
  rw [h_eq]
  exact gramResolvent_maps_to_domain hsa (gramSqrt T hsa y)

/-- The action of T on the resolvent at -i: T(R(-i)y) = y - i · R(-i)y.

This is the analogue of `T_resolventAtI_eq` for R(-i) = (T+iI)^{-1}.
Since (T+iI)(R(-i)y) = y, we get T(R(-i)y) + i·R(-i)y = y,
hence T(R(-i)y) = y - i·R(-i)y.

This identity, combined with T_resolventAtI_eq, is used to compute
inner products involving S = R(-i)R(i) = (T²+I)^{-1}. -/
theorem T_resolventAtNegI_eq {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (y : H) :
    T.toFun ⟨resolventAtNegI T hsa y, resolventAtNegI_maps_to_domain hsa y⟩ =
      y - Complex.I • resolventAtNegI T hsa y := by
  set hz_neg := selfAdjoint_nonreal_in_resolventSet hsa
    (z := -Complex.I) (by simp [Complex.neg_im])
  obtain ⟨x', hx'_shift, hx'_eq⟩ := hz_neg.2.choose_spec y
  have hcoe_eq :
    (⟨resolventAtNegI T hsa y,
      resolventAtNegI_maps_to_domain hsa y⟩ : T.domain) = x' := by
    apply Subtype.ext
    exact hx'_eq
  rw [hcoe_eq]
  simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hx'_shift
  rw [neg_smul, sub_neg_eq_add] at hx'_shift
  -- hx'_shift : T.toFun x' + I • ↑x' = y
  have hTx' : T.toFun x' = y - Complex.I • (↑x' : H) := by
    rw [eq_sub_iff_add_eq]; exact hx'_shift
  rw [hTx']
  congr 1; congr 1
  exact hx'_eq.symm

/-- The resolvent left inverse for R(-i): R(-i)((T+iI)x) = ↑x for x ∈ D(T).

This is the analogue of `resolventAtI_left_inverse` for the resolvent at -i. -/
theorem resolventAtNegI_left_inverse {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    resolventAtNegI T hsa (T.shiftByScalar (-Complex.I) x) = (↑x : H) := by
  set hz_neg := selfAdjoint_nonreal_in_resolventSet hsa
    (z := -Complex.I) (by simp [Complex.neg_im])
  set y := T.shiftByScalar (-Complex.I) x with hy_def
  obtain ⟨x', hx'_shift, hx'_eq⟩ := hz_neg.2.choose_spec y
  have hinj := hz_neg.1.1
  have hx_eq : x' = x := by
    apply hinj
    rw [hx'_shift]
  rw [resolventAtNegI, UnboundedOperator.resolvent, hx'_eq, hx_eq]

/-- The resolvent at i is a left inverse of (T-iI) on D(T):
R(i)((T-iI)x) = ↑x for x ∈ D(T).

This follows from the bijectivity of (T-iI) in the resolvent set definition:
since (T-iI) is injective and R(i)(y) gives THE unique preimage, applying
R(i) to (T-iI)(x) recovers x. -/
theorem resolventAtI_left_inverse {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    resolventAtI T hsa (T.shiftByScalar Complex.I x) = (↑x : H) := by
  set hz := selfAdjoint_imagUnit_in_resolventSet hsa
  set y := T.shiftByScalar Complex.I x with hy_def
  obtain ⟨x', hx'_shift, hx'_eq⟩ := hz.2.choose_spec y
  have hinj := hz.1.1
  have hx_eq : x' = x := by
    apply hinj
    rw [hx'_shift]
  rw [resolventAtI, UnboundedOperator.resolvent, hx'_eq, hx_eq]

-- ============================================================
-- Helper lemmas for gramSqrt_maps_to_domain
-- These are proved WITHOUT depending on gramSqrt_maps_to_domain.
-- They use only gramSqrt_maps_domain_to_domain (the weaker D(T)→D(T) version).
-- ============================================================

/-- √S maps elements of D(T) into D(T), without using gramSqrt_maps_to_domain.

For x ∈ D(T), write x = R(i)w where w = (T-iI)x. Then
√S(x) = √S(R(i)w) = R(i)(√Sw) ∈ D(T) (by resolventAtI_maps_to_domain).

This is weaker than gramSqrt_maps_to_domain (which says √S maps ALL of H into
D(T)) but it's proved WITHOUT any circular dependency. It's the key bootstrap
for proving gramSqrt_maps_to_domain itself. -/
theorem gramSqrt_maps_domain_to_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    gramSqrt T hsa (↑x : H) ∈ (T.domain : Set H) := by
  -- x = R(i)((T-iI)x) by resolventAtI_left_inverse
  set w := T.shiftByScalar Complex.I x
  have hx_eq : (↑x : H) = resolventAtI T hsa w := by
    exact (resolventAtI_left_inverse hsa x).symm
  rw [hx_eq]
  -- √S(R(i)w) = R(i)(√Sw) by commutativity
  have hcomm_apply :
      gramSqrt T hsa (resolventAtI T hsa w) =
        resolventAtI T hsa (gramSqrt T hsa w) := by
    have h := gramSqrt_comm_resolventAtI hsa
    have := congr_fun (congr_arg DFunLike.coe h) w
    simpa [ContinuousLinearMap.mul_apply] using this
  rw [hcomm_apply]
  exact resolventAtI_maps_to_domain hsa (gramSqrt T hsa w)

/-- For x ∈ D(T), T(√S x) = √S(T x) using only gramSqrt_maps_domain_to_domain.

This is the same identity as gramSqrt_comm_T_on_domain but proved without
gramSqrt_maps_to_domain, using the weaker gramSqrt_maps_domain_to_domain. -/
theorem gramSqrt_comm_T_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    T.toFun ⟨gramSqrt T hsa (↑x : H),
      gramSqrt_maps_domain_to_domain hsa x⟩ =
      gramSqrt T hsa (T.toFun x) := by
  -- Same proof as gramSqrt_comm_T_on_domain, with different domain proof
  have hcomm_apply : ∀ z : H,
      gramSqrt T hsa (resolventAtI T hsa z) =
        resolventAtI T hsa (gramSqrt T hsa z) := by
    intro z
    have h := gramSqrt_comm_resolventAtI hsa
    have := congr_fun (congr_arg DFunLike.coe h) z
    simpa [ContinuousLinearMap.mul_apply] using this
  have hRi_inv := resolventAtI_left_inverse hsa x
  set w := T.shiftByScalar Complex.I x with hw_def
  have h_sqrtx_eq : gramSqrt T hsa (↑x : H) =
      resolventAtI T hsa (gramSqrt T hsa w) := by
    rw [← hcomm_apply w, hRi_inv]
  have h_T_eq := T_resolventAtI_eq hsa (gramSqrt T hsa w)
  have hdom_eq :
    (⟨gramSqrt T hsa (↑x : H),
      gramSqrt_maps_domain_to_domain hsa x⟩ : T.domain) =
    ⟨resolventAtI T hsa (gramSqrt T hsa w),
      resolventAtI_maps_to_domain hsa (gramSqrt T hsa w)⟩ := by
    apply Subtype.ext; exact h_sqrtx_eq
  rw [hdom_eq, h_T_eq]
  have h_Ri_sqrtw : resolventAtI T hsa (gramSqrt T hsa w) =
      gramSqrt T hsa (↑x : H) := h_sqrtx_eq.symm
  rw [h_Ri_sqrtw]
  have h_w_expand : w = T.toFun x - Complex.I • (↑x : H) := by
    simp only [hw_def, UnboundedOperator.shiftByScalar,
      LinearMap.coe_mk, AddHom.coe_mk]
  rw [h_w_expand, map_sub, map_smul]
  abel

/-- For x ∈ D(T), (T-iI)(√Sx) = √S((T-iI)x).
Version without gramSqrt_maps_to_domain dependency. -/
theorem shift_gramSqrt_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    T.shiftByScalar Complex.I
      ⟨gramSqrt T hsa (↑x : H),
        gramSqrt_maps_domain_to_domain hsa x⟩ =
    gramSqrt T hsa (T.shiftByScalar Complex.I x) := by
  simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk,
    AddHom.coe_mk]
  rw [map_sub, map_smul, ← gramSqrt_comm_T_domain hsa x]

/-- Gram operator applied to the shift: S((T-iI)y) = R(-i)(↑y) for y ∈ D(T).

This follows from S = R(-i)∘R(i) and the resolvent left inverse
R(i)((T-iI)y) = ↑y. -/
theorem gramResolvent_shift_eq {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    gramResolvent T hsa (T.shiftByScalar Complex.I x) =
      resolventAtNegI T hsa (↑x : H) := by
  unfold gramResolvent
  simp only [ContinuousLinearMap.mul_apply]
  rw [star_resolventAtI_eq_resolventAtNegI hsa]
  congr 1
  exact resolventAtI_left_inverse hsa x

/-- Inner product identity: ⟨(T-iI)y, R(-i)(↑y)⟩ = ‖y‖² for y ∈ D(T).

This is the core computation for the energy norm identity on D(T).
Uses self-adjointness to compute:
⟨T(y)-i·y, R(-i)(y)⟩ = ⟨y, T(R(-i)y)⟩ + i·⟨y, R(-i)y⟩
  = ⟨y, y-i·R(-i)y⟩ + i·⟨y, R(-i)y⟩ = ‖y‖² -/
theorem inner_shift_resolventAtNegI {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    @inner ℂ H _ (T.shiftByScalar Complex.I x)
      (resolventAtNegI T hsa (↑x : H)) =
      ((‖(↑x : H)‖ : ℝ) * (‖(↑x : H)‖ : ℝ) : ℝ) := by
  simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk,
    AddHom.coe_mk]
  set v : T.domain := ⟨resolventAtNegI T hsa (↑x : H),
    resolventAtNegI_maps_to_domain hsa (↑x : H)⟩
  have hTv := T_resolventAtNegI_eq hsa (↑x : H)
  rw [@inner_sub_left ℂ H, @inner_smul_left ℂ H]
  rw [hsa.isSymmetric x v]
  rw [hTv]
  rw [@inner_sub_right ℂ H, @inner_smul_right ℂ H]
  simp [Complex.conj_I, sq]

/-- Inner product of √Sw with itself equals ⟨w, Sw⟩.

Uses √S self-adjoint and (√S)²=S:
⟨√Sw, √Sw⟩ = ⟨w, (√S)†(√S)w⟩ = ⟨w, (√S)²w⟩ = ⟨w, Sw⟩. -/
theorem inner_gramSqrt_self {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (w : H) :
    @inner ℂ H _ (gramSqrt T hsa w) (gramSqrt T hsa w) =
      @inner ℂ H _ w (gramResolvent T hsa w) := by
  -- ⟨√Sw, √Sw⟩ = ⟨w, S w⟩ using star_mul_self_apply and (√S)²=S
  have hsa_sqrt := gramSqrt_isSelfAdjoint hsa
  -- Replace the first √Sw by (star √S)w
  conv_lhs =>
    rw [show @inner ℂ H _ (gramSqrt T hsa w)
        (gramSqrt T hsa w) =
      @inner ℂ H _ ((star (gramSqrt T hsa)) w)
        (gramSqrt T hsa w) from by
      rw [hsa_sqrt.star_eq]]
  rw [ContinuousLinearMap.star_eq_adjoint,
    ContinuousLinearMap.adjoint_inner_left]
  -- Goal: ⟨w, √S(√S w)⟩ = ⟨w, S w⟩
  congr 1
  -- Goal: √S(√S w) = S w
  have := congr_fun (congr_arg DFunLike.coe
    (gramSqrt_mul_self hsa)) w
  simpa [ContinuousLinearMap.mul_apply] using this

/-- Energy norm identity on D(T): ‖T(√Sv)‖² + ‖√Sv‖² = ‖v‖².

The key quantitative identity for the bounded transform. -/
theorem norm_sq_energy_on_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (v : T.domain) :
    ‖T.toFun ⟨gramSqrt T hsa (↑v : H),
      gramSqrt_maps_domain_to_domain hsa v⟩‖ *
    ‖T.toFun ⟨gramSqrt T hsa (↑v : H),
      gramSqrt_maps_domain_to_domain hsa v⟩‖ +
    ‖gramSqrt T hsa (↑v : H)‖ *
      ‖gramSqrt T hsa (↑v : H)‖ =
    ‖(↑v : H)‖ * ‖(↑v : H)‖ := by
  set sqrtSv : T.domain := ⟨gramSqrt T hsa (↑v : H),
    gramSqrt_maps_domain_to_domain hsa v⟩
  have h_energy := energy_identity hsa sqrtSv
  rw [h_energy]
  have h_shift := shift_gramSqrt_domain hsa v
  rw [h_shift]
  set w := T.shiftByScalar Complex.I v
  -- ‖√Sw‖² = re⟨√Sw, √Sw⟩ = re⟨w, Sw⟩
  rw [show ‖gramSqrt T hsa w‖ * ‖gramSqrt T hsa w‖ =
    RCLike.re (@inner ℂ H _ (gramSqrt T hsa w)
      (gramSqrt T hsa w)) from
    (inner_self_eq_norm_mul_norm (𝕜 := ℂ) _).symm]
  rw [inner_gramSqrt_self hsa w]
  rw [gramResolvent_shift_eq hsa v]
  rw [inner_shift_resolventAtNegI hsa v]
  simp

/-- Norm bound on D(T): ‖T(√Sv)‖ ≤ ‖v‖ for v ∈ D(T).

From ‖T(√Sv)‖² + ‖√Sv‖² = ‖v‖² and ‖√Sv‖² ≥ 0. -/
theorem norm_T_gramSqrt_le_on_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (v : T.domain) :
    ‖T.toFun ⟨gramSqrt T hsa (↑v : H),
      gramSqrt_maps_domain_to_domain hsa v⟩‖ ≤
      ‖(↑v : H)‖ := by
  have h_id := norm_sq_energy_on_domain hsa v
  apply nonneg_le_nonneg_of_sq_le_sq (norm_nonneg _)
  -- Goal: a * a ≤ b * b where a = ‖T(√Sv)‖, b = ‖v‖
  linarith [mul_self_nonneg (‖gramSqrt T hsa (↑v : H)‖)]

-- ============================================================
-- End of helper lemmas
-- ============================================================

/-- The square root of the Gram operator maps H into D(T):
for every y ∈ H, √S · y ∈ D(T).

This is the hardest analytical step in the bounded transform construction.

## Proof strategy

The proof uses polynomial approximation + closedness of T:

1. S maps H → D(T) (by `gramResolvent_maps_to_domain`)
2. S^n maps H → D(T) for all n ≥ 1 (by induction, since S maps D(T) → D(T))
3. Any polynomial p with p(0) = 0 gives p(S) mapping H → D(T)
4. √S = CFC.sqrt(S) is the operator-norm limit of such polynomials
   (Stone-Weierstrass: √t can be uniformly approximated by polynomials
   vanishing at 0 on [0, ‖S‖] ⊂ [0, 1], since √0 = 0)
5. For each y, the sequence p_n(S)y → √S · y in H
6. T(p_n(S)y) converges because T ∘ S is bounded: each p_n(S)y ∈ D(T)
   and T(p_n(S)y) can be expressed using the bounded operator T ∘ S
7. Since T is closed (self-adjoint ⟹ closed), and p_n(S)y → √S · y
   with T(p_n(S)y) convergent, closedness gives √S · y ∈ D(T)

Reference: Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
Prop. 10.2. -/
theorem gramSqrt_maps_to_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (y : H) :
    gramSqrt T hsa y ∈ (T.domain : Set H) := by
  -- Step 1: y is in the closure of D(T) since D(T) is dense
  have hy_mem : y ∈ closure (T.domain : Set H) := by
    rw [T.domain_dense.closure_eq]; exact Set.mem_univ y
  -- Step 2: In a first-countable (hence Fréchet-Urysohn) space, get approximating sequence
  rw [mem_closure_iff_seq_limit] at hy_mem
  obtain ⟨v, hv_mem, hv_lim⟩ := hy_mem
  -- v : ℕ → H, hv_mem : ∀ n, v n ∈ D(T), hv_lim : v → y
  -- Step 3: Lift v n to domain elements
  set v_dom : ℕ → T.domain := fun n => ⟨v n, hv_mem n⟩
  -- Step 4: √S(v n) → √S(y) since √S is a CLM (hence continuous)
  have h_sqrt_lim : Filter.Tendsto (fun n => gramSqrt T hsa (v n))
      Filter.atTop (nhds (gramSqrt T hsa y)) :=
    (gramSqrt T hsa).continuous.continuousAt.tendsto.comp hv_lim
  -- Step 5: √S(v n) ∈ D(T) for each n
  have h_sqrt_dom : ∀ n, gramSqrt T hsa (v n) ∈ (T.domain : Set H) :=
    fun n => gramSqrt_maps_domain_to_domain hsa (v_dom n)
  -- Step 6: T(√S(v n)) is Cauchy
  -- The key bound: ‖T(√S(v_n)) - T(√S(v_m))‖ ≤ ‖v_n - v_m‖
  -- This uses norm_T_gramSqrt_le_on_domain and linearity
  have h_T_cauchy : CauchySeq (fun n => T.toFun
      ⟨gramSqrt T hsa (v n), h_sqrt_dom n⟩) := by
    rw [Metric.cauchySeq_iff]
    intro ε hε
    -- Since v n → y, v is Cauchy
    have hv_cauchy := hv_lim.cauchySeq
    rw [Metric.cauchySeq_iff] at hv_cauchy
    obtain ⟨N, hN⟩ := hv_cauchy ε hε
    refine ⟨N, fun m hm n hn => ?_⟩
    -- ‖T(√S(v m)) - T(√S(v n))‖ = ‖T(√S(v m - v n))‖ ≤ ‖v m - v n‖ < ε
    -- First show T(√S(v m)) - T(√S(v n)) = T(√S(v m - v n))
    -- by linearity: √S(v m - v n) = √S(v m) - √S(v n) and T is linear on D(T)
    have h_lin : T.toFun ⟨gramSqrt T hsa (v m), h_sqrt_dom m⟩ -
        T.toFun ⟨gramSqrt T hsa (v n), h_sqrt_dom n⟩ =
        T.toFun ⟨gramSqrt T hsa (v m - v n),
          gramSqrt_maps_domain_to_domain hsa
            (⟨v m, hv_mem m⟩ - ⟨v n, hv_mem n⟩)⟩ := by
      -- √S(v m - v n) = √S(v m) - √S(v n)
      have h_sqrt_sub : gramSqrt T hsa (v m - v n) =
          gramSqrt T hsa (v m) - gramSqrt T hsa (v n) :=
        map_sub (gramSqrt T hsa) (v m) (v n)
      -- The domain elements satisfy the right relation
      have h_dom_sub :
        (⟨gramSqrt T hsa (v m - v n),
          gramSqrt_maps_domain_to_domain hsa
            (⟨v m, hv_mem m⟩ - ⟨v n, hv_mem n⟩)⟩ : T.domain) =
        ⟨gramSqrt T hsa (v m), h_sqrt_dom m⟩ -
          ⟨gramSqrt T hsa (v n), h_sqrt_dom n⟩ := by
        apply Subtype.ext
        simp [h_sqrt_sub]
      rw [h_dom_sub, map_sub]
    -- Now use the norm bound
    have h_bound := norm_T_gramSqrt_le_on_domain hsa
      (⟨v m, hv_mem m⟩ - ⟨v n, hv_mem n⟩)
    simp only [Submodule.coe_sub] at h_bound
    calc dist (T.toFun ⟨gramSqrt T hsa (v m), h_sqrt_dom m⟩)
            (T.toFun ⟨gramSqrt T hsa (v n), h_sqrt_dom n⟩)
        = ‖T.toFun ⟨gramSqrt T hsa (v m), h_sqrt_dom m⟩ -
            T.toFun ⟨gramSqrt T hsa (v n), h_sqrt_dom n⟩‖ := by
          rw [dist_eq_norm]
      _ = ‖T.toFun ⟨gramSqrt T hsa (v m - v n),
            gramSqrt_maps_domain_to_domain hsa
              (⟨v m, hv_mem m⟩ - ⟨v n, hv_mem n⟩)⟩‖ := by
          rw [h_lin]
      _ ≤ ‖v m - v n‖ := h_bound
      _ = dist (v m) (v n) := by rw [dist_eq_norm]
      _ < ε := hN m hm n hn
  -- Step 7: Since H is complete, T(√S(v n)) converges
  obtain ⟨z, hz_lim⟩ := cauchySeq_tendsto_of_complete h_T_cauchy
  -- Step 8: The pair (√S(v n), T(√S(v n))) is in the graph of T and converges
  -- to (√S(y), z). Since T is closed, the graph is closed, so (√S(y), z) ∈ graph(T),
  -- which means √S(y) ∈ D(T).
  have hT_closed := hsa.isClosed
  -- The graph is a closed set
  have hgraph_closed : _root_.IsClosed (T.graph : Set (H × H)) := hT_closed
  -- The sequence of pairs converges to (√S(y), z)
  have h_pair_lim : Filter.Tendsto
      (fun n => (gramSqrt T hsa (v n),
        T.toFun ⟨gramSqrt T hsa (v n), h_sqrt_dom n⟩))
      Filter.atTop (nhds (gramSqrt T hsa y, z)) := by
    rw [nhds_prod_eq, Filter.tendsto_prod_iff']
    exact ⟨h_sqrt_lim, hz_lim⟩
  -- Each pair is in the graph
  have h_in_graph : ∀ n, (gramSqrt T hsa (v n),
      T.toFun ⟨gramSqrt T hsa (v n), h_sqrt_dom n⟩) ∈
      (T.graph : Set (H × H)) :=
    fun n => ⟨⟨gramSqrt T hsa (v n), h_sqrt_dom n⟩, rfl⟩
  -- By closedness, the limit is in the graph
  have h_limit_in_graph : (gramSqrt T hsa y, z) ∈ (T.graph : Set (H × H)) :=
    hgraph_closed.mem_of_tendsto h_pair_lim (Filter.Eventually.of_forall h_in_graph)
  -- Extract √S(y) ∈ D(T) from graph membership
  obtain ⟨w, hw⟩ := h_limit_in_graph
  -- hw : (↑w, T.toFun w) = (√S(y), z)
  have h_val : (↑w : H) = gramSqrt T hsa y := (Prod.ext_iff.mp hw).1
  rw [← h_val]
  exact w.property

/-- The bounded transform as a continuous linear map.

Given self-adjoint T, the map y ↦ T(√S · y) is a well-defined
bounded linear map H → H. Well-definedness uses `gramSqrt_maps_to_domain`,
and boundedness follows from the norm estimate ‖T(√S y)‖ ≤ ‖y‖.

The norm bound ‖T(√S y)‖² ≤ ‖y‖² - ‖√S y‖² ≤ ‖y‖² follows from the
energy identity: for x ∈ D(T),
  ‖Tx‖² + ‖x‖² = ‖(I+T²)^{1/2} x‖²
applied with x = √S y, giving ‖T(√S y)‖² + ‖√S y‖² = ‖y‖². -/
noncomputable def boundedTransformClm (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : H →L[ℂ] H :=
  LinearMap.mkContinuous
    { toFun := fun y => T.toFun ⟨gramSqrt T hsa y, gramSqrt_maps_to_domain hsa y⟩
      map_add' := by
        -- Additivity: T(√S(y₁ + y₂)) = T(√S y₁) + T(√S y₂)
        intro y₁ y₂
        have h1 : gramSqrt T hsa (y₁ + y₂) = gramSqrt T hsa y₁ + gramSqrt T hsa y₂ :=
          map_add (gramSqrt T hsa) y₁ y₂
        have h2 : (⟨gramSqrt T hsa (y₁ + y₂), gramSqrt_maps_to_domain hsa (y₁ + y₂)⟩ : T.domain) =
                  ⟨gramSqrt T hsa y₁, gramSqrt_maps_to_domain hsa y₁⟩ +
                  ⟨gramSqrt T hsa y₂, gramSqrt_maps_to_domain hsa y₂⟩ := by
          apply Subtype.ext
          simp [h1]
        rw [h2, map_add]
      map_smul' := by
        -- Scalar multiplication: T(√S(c • y)) = c • T(√S y)
        intro c y
        have h1 : gramSqrt T hsa (c • y) = c • gramSqrt T hsa y :=
          map_smul (gramSqrt T hsa) c y
        have h2 : (⟨gramSqrt T hsa (c • y), gramSqrt_maps_to_domain hsa (c • y)⟩ : T.domain) =
                  c • ⟨gramSqrt T hsa y, gramSqrt_maps_to_domain hsa y⟩ := by
          apply Subtype.ext
          simp [h1]
        rw [h2, map_smul]; rfl } 1 (by
    -- Boundedness: ‖T(√S y)‖ ≤ 1 · ‖y‖
    -- Strategy: approximate y by v_n ∈ D(T), use norm bound on D(T),
    -- pass to the limit.
    intro y
    simp only [one_mul, LinearMap.coe_mk, AddHom.coe_mk]
    -- Approximate y by v_n ∈ D(T)
    have hy_mem : y ∈ closure (T.domain : Set H) := by
      rw [T.domain_dense.closure_eq]; exact Set.mem_univ y
    rw [mem_closure_iff_seq_limit] at hy_mem
    obtain ⟨u, hu_mem, hu_lim⟩ := hy_mem
    -- For each u n ∈ D(T), the two domain elements for √S(u n) are equal
    have h_eq_dom : ∀ n,
        (⟨gramSqrt T hsa (u n),
          gramSqrt_maps_to_domain hsa (u n)⟩ : T.domain) =
        ⟨gramSqrt T hsa (u n),
          gramSqrt_maps_domain_to_domain hsa ⟨u n, hu_mem n⟩⟩ := by
      intro n; apply Subtype.ext; rfl
    -- The bound holds for each u n
    have h_bound_n : ∀ n,
        ‖T.toFun ⟨gramSqrt T hsa (u n),
          gramSqrt_maps_to_domain hsa (u n)⟩‖ ≤ ‖u n‖ := by
      intro n
      rw [show T.toFun ⟨gramSqrt T hsa (u n),
          gramSqrt_maps_to_domain hsa (u n)⟩ =
        T.toFun ⟨gramSqrt T hsa (u n),
          gramSqrt_maps_domain_to_domain hsa ⟨u n, hu_mem n⟩⟩ from
        congr_arg T.toFun (h_eq_dom n)]
      exact norm_T_gramSqrt_le_on_domain hsa ⟨u n, hu_mem n⟩
    -- T(√S(u n)) → T(√S y) by continuity of √S and the graph closedness
    -- argument from gramSqrt_maps_to_domain
    -- Actually, we need a more direct argument.
    -- Use: ‖f(x)‖ ≤ C * ‖x‖ if it holds on a dense set and f is continuous.
    -- But our f might not be continuous a priori (we're proving it).
    -- Instead, use the closed graph theorem argument:
    -- We know the graph of T∘√S is closed (as T is closed and √S is CLM).
    -- From gramSqrt_maps_to_domain, T∘√S is defined everywhere.
    -- Alternative: use norm_sq_energy_on_domain and transfer.
    --
    -- Direct approach: ‖T(√Sy)‖ is the limit of ‖T(√S(u n))‖.
    -- T(√S(u n)) → T(√S y): This is the same Cauchy sequence argument
    -- as in gramSqrt_maps_to_domain. The sequence T(√S(u n)) converges
    -- to T(√S y) because (√S(u n), T(√S(u n))) → (√S y, T(√S y))
    -- in the closed graph.
    --
    -- But this requires knowing T(√S y) already. Let's be more direct.
    -- The graph closure argument from gramSqrt_maps_to_domain gave us
    -- √S y ∈ D(T). Let's re-derive T(√S y) as the limit.
    --
    -- We use a cleaner approach: pass through the Cauchy completion.
    -- T(√S(u n)) is Cauchy and converges to some z.
    -- The graph closedness shows z = T(√S y).
    -- Then ‖T(√S y)‖ = ‖z‖ = lim ‖T(√S(u n))‖ ≤ lim ‖u n‖ = ‖y‖.
    -- Show T(√S(u n)) → T.toFun ⟨√S y, ...⟩
    have h_sqrt_lim : Filter.Tendsto (fun n => gramSqrt T hsa (u n))
        Filter.atTop (nhds (gramSqrt T hsa y)) :=
      (gramSqrt T hsa).continuous.continuousAt.tendsto.comp hu_lim
    have h_T_cauchy : CauchySeq (fun n => T.toFun
        ⟨gramSqrt T hsa (u n), gramSqrt_maps_to_domain hsa (u n)⟩) := by
      rw [Metric.cauchySeq_iff]
      intro ε hε
      have hv_cauchy := hu_lim.cauchySeq
      rw [Metric.cauchySeq_iff] at hv_cauchy
      obtain ⟨N, hN⟩ := hv_cauchy ε hε
      refine ⟨N, fun m hm n hn => ?_⟩
      have h_lin : T.toFun ⟨gramSqrt T hsa (u m),
            gramSqrt_maps_to_domain hsa (u m)⟩ -
          T.toFun ⟨gramSqrt T hsa (u n),
            gramSqrt_maps_to_domain hsa (u n)⟩ =
          T.toFun ⟨gramSqrt T hsa (u m - u n),
            gramSqrt_maps_to_domain hsa (u m - u n)⟩ := by
        have h_sub : gramSqrt T hsa (u m - u n) =
            gramSqrt T hsa (u m) - gramSqrt T hsa (u n) :=
          map_sub (gramSqrt T hsa) (u m) (u n)
        have h_dom :
          (⟨gramSqrt T hsa (u m - u n),
            gramSqrt_maps_to_domain hsa (u m - u n)⟩ : T.domain) =
          ⟨gramSqrt T hsa (u m), gramSqrt_maps_to_domain hsa (u m)⟩ -
            ⟨gramSqrt T hsa (u n),
              gramSqrt_maps_to_domain hsa (u n)⟩ := by
          apply Subtype.ext; simp [h_sub]
        rw [h_dom, map_sub]
      -- u m - u n ∈ D(T) since D(T) is a submodule
      have h_sub_mem : u m - u n ∈ (T.domain : Set H) :=
        T.domain.sub_mem (hu_mem m) (hu_mem n)
      have h_bound : ‖T.toFun ⟨gramSqrt T hsa (u m - u n),
            gramSqrt_maps_to_domain hsa (u m - u n)⟩‖ ≤
          ‖u m - u n‖ := by
        rw [show T.toFun ⟨gramSqrt T hsa (u m - u n),
              gramSqrt_maps_to_domain hsa (u m - u n)⟩ =
            T.toFun ⟨gramSqrt T hsa (u m - u n),
              gramSqrt_maps_domain_to_domain hsa
                ⟨u m - u n, h_sub_mem⟩⟩ from
          congr_arg T.toFun (Subtype.ext rfl)]
        exact norm_T_gramSqrt_le_on_domain hsa ⟨u m - u n, h_sub_mem⟩
      calc dist (T.toFun ⟨gramSqrt T hsa (u m),
              gramSqrt_maps_to_domain hsa (u m)⟩)
              (T.toFun ⟨gramSqrt T hsa (u n),
                gramSqrt_maps_to_domain hsa (u n)⟩)
          = ‖T.toFun ⟨gramSqrt T hsa (u m),
                gramSqrt_maps_to_domain hsa (u m)⟩ -
              T.toFun ⟨gramSqrt T hsa (u n),
                gramSqrt_maps_to_domain hsa (u n)⟩‖ := by
            rw [dist_eq_norm]
        _ = ‖T.toFun ⟨gramSqrt T hsa (u m - u n),
              gramSqrt_maps_to_domain hsa (u m - u n)⟩‖ := by
            rw [h_lin]
        _ ≤ ‖u m - u n‖ := h_bound
        _ = dist (u m) (u n) := by rw [dist_eq_norm]
        _ < ε := hN m hm n hn
    obtain ⟨z, hz_lim⟩ := cauchySeq_tendsto_of_complete h_T_cauchy
    -- Graph closedness: z = T(√S y)
    have hgraph_closed := hsa.isClosed
    have h_pair_lim : Filter.Tendsto
        (fun n => (gramSqrt T hsa (u n),
          T.toFun ⟨gramSqrt T hsa (u n),
            gramSqrt_maps_to_domain hsa (u n)⟩))
        Filter.atTop (nhds (gramSqrt T hsa y, z)) := by
      rw [nhds_prod_eq, Filter.tendsto_prod_iff']
      exact ⟨h_sqrt_lim, hz_lim⟩
    have h_in_graph : ∀ n, (gramSqrt T hsa (u n),
        T.toFun ⟨gramSqrt T hsa (u n),
          gramSqrt_maps_to_domain hsa (u n)⟩) ∈
        (T.graph : Set (H × H)) :=
      fun n => ⟨⟨gramSqrt T hsa (u n),
        gramSqrt_maps_to_domain hsa (u n)⟩, rfl⟩
    have h_limit_in_graph := hgraph_closed.mem_of_tendsto h_pair_lim
      (Filter.Eventually.of_forall h_in_graph)
    -- h_limit_in_graph : (√S y, z) ∈ graph(T)
    -- So z = T(√S y)
    obtain ⟨w, hw⟩ := h_limit_in_graph
    have h_w_val : (↑w : H) = gramSqrt T hsa y := (Prod.ext_iff.mp hw).1
    have h_w_Tval : T.toFun w = z := (Prod.ext_iff.mp hw).2
    -- T.toFun ⟨√S y, ...⟩ = T.toFun w = z
    have h_Ty_eq_z :
        T.toFun ⟨gramSqrt T hsa y,
          gramSqrt_maps_to_domain hsa y⟩ = z := by
      rw [← h_w_Tval]
      congr 1
      exact Subtype.ext h_w_val.symm
    rw [h_Ty_eq_z]
    -- ‖z‖ = lim ‖T(√S(u n))‖ ≤ lim ‖u n‖ = ‖y‖
    -- Use: ‖z‖ ≤ ‖y‖ from the limit of ‖T(√S(u n))‖ ≤ ‖u n‖
    exact le_of_tendsto_of_tendsto
      (hz_lim.norm) (hu_lim.norm)
      (Filter.Eventually.of_forall h_bound_n)
    )

/-- √S commutes with T on D(T): for x ∈ D(T), T(√S x) = √S(T x).

This is the key algebraic identity for proving the bounded transform is
self-adjoint. The proof uses the commutativity of √S with R(i):

1. For x ∈ D(T), let w = (T-iI)x ∈ H. Then x = R(i)w.
2. √S(x) = √S(R(i)w) = R(i)(√S w) by gramSqrt_comm_resolventAtI.
3. Since R(i)(√S w) ∈ D(T), we have (T-iI)(√S x) = (T-iI)(R(i)(√S w)) = √S w.
4. But √S w = √S((T-iI)x) = √S(Tx) - i·√S x.
5. So (T-iI)(√S x) = √S(Tx) - i·√S x.
6. Expanding: T(√S x) - i·√S x = √S(Tx) - i·√S x.
7. Cancel -i·√S x: T(√S x) = √S(Tx). -/
theorem gramSqrt_comm_T_on_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    T.toFun ⟨gramSqrt T hsa (↑x : H),
      gramSqrt_maps_to_domain hsa (↑x)⟩ =
      gramSqrt T hsa (T.toFun x) := by
  -- √S commutes with R(i): √S(R(i)z) = R(i)(√S z) for all z
  have hcomm_apply : ∀ z : H,
      gramSqrt T hsa (resolventAtI T hsa z) =
        resolventAtI T hsa (gramSqrt T hsa z) := by
    intro z
    have h := gramSqrt_comm_resolventAtI hsa
    have := congr_fun (congr_arg DFunLike.coe h) z
    simpa [ContinuousLinearMap.mul_apply] using this
  -- Key: R(i)((T-iI)x) = ↑x (resolvent left inverse)
  have hRi_inv := resolventAtI_left_inverse hsa x
  -- √S(↑x) = √S(R(i)((T-iI)x)) = R(i)(√S((T-iI)x))
  set w := T.shiftByScalar Complex.I x with hw_def
  have h_sqrtx_eq : gramSqrt T hsa (↑x : H) =
      resolventAtI T hsa (gramSqrt T hsa w) := by
    rw [← hcomm_apply w, hRi_inv]
  -- So √S(↑x) ∈ D(T) as R(i)(something), and
  -- (T-iI)(√S(↑x)) = (T-iI)(R(i)(√S(w))) = √S(w)
  -- Use T_resolventAtI_eq: T(R(i)(z)) = z + i·R(i)(z)
  -- to get T(√S(↑x)) = √S(w) + i·√S(↑x)
  -- Then √S(w) = √S((T-iI)(x)) = √S(Tx - ix) = √S(Tx) - i·√S(↑x)
  -- So T(√S(↑x)) = √S(Tx) - i·√S(↑x) + i·√S(↑x) = √S(Tx)
  -- Compute T(R(i)(√S w)) using T_resolventAtI_eq
  have h_T_eq := T_resolventAtI_eq hsa (gramSqrt T hsa w)
  -- h_T_eq : T(R(i)(√S w)) = √S w + i · R(i)(√S w)
  -- The domain element for √S(↑x) matches R(i)(√S w)
  have hdom_eq :
    (⟨gramSqrt T hsa (↑x : H),
      gramSqrt_maps_to_domain hsa (↑x)⟩ : T.domain) =
    ⟨resolventAtI T hsa (gramSqrt T hsa w),
      resolventAtI_maps_to_domain hsa (gramSqrt T hsa w)⟩ := by
    apply Subtype.ext; exact h_sqrtx_eq
  rw [hdom_eq, h_T_eq]
  -- Goal: √S(w) + i · R(i)(√S w) = √S(T x)
  -- where w = (T-iI)(x) = T(x) - i·↑x
  -- √S(w) = √S(T(x) - i·↑x) = √S(T(x)) - i · √S(↑x)
  -- And R(i)(√S w) = √S(↑x) by h_sqrtx_eq
  -- So LHS = √S(T(x)) - i·√S(↑x) + i·√S(↑x) = √S(T(x))
  -- w = (T-iI)(x) = T(x) - i·↑x
  have h_w_expand : w = T.toFun x - Complex.I • (↑x : H) := by
    simp only [hw_def, UnboundedOperator.shiftByScalar,
      LinearMap.coe_mk, AddHom.coe_mk]
  -- R(i)(√S w) = √S(↑x) (from h_sqrtx_eq)
  have h_Ri_sqrtw : resolventAtI T hsa (gramSqrt T hsa w) =
      gramSqrt T hsa (↑x : H) := h_sqrtx_eq.symm
  -- The goal after h_T_eq and hdom_eq is:
  -- √S(w) + i · R(i)(√S w) = √S(T x)
  -- Rewrite R(i)(√S w) = √S(↑x)
  rw [h_Ri_sqrtw]
  -- Goal: √S(w) + i · √S(↑x) = √S(T x)
  -- Rewrite √S(w) = √S(T(x) - i·↑x) = √S(Tx) - i·√S(↑x)
  rw [h_w_expand, map_sub, map_smul]
  -- Goal: √S(Tx) - i·√S(↑x) + i·√S(↑x) = √S(Tx)
  abel

/-- Key identity: for y ∈ D(T), (T-iI)(√Sy) = √S((T-iI)y).

This follows from √S commuting with T on D(T) (gramSqrt_comm_T_on_domain):
  (T-iI)(√Sy) = T(√Sy) - i·√Sy = √S(Ty) - i·√S(↑y) = √S(Ty - i·↑y) = √S((T-iI)y)

This identity is the key to showing ‖(T-iI)∘√S‖ ≤ 1 on D(T). -/
theorem shift_gramSqrt_on_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    T.shiftByScalar Complex.I
      ⟨gramSqrt T hsa (↑x : H),
        gramSqrt_maps_to_domain hsa (↑x)⟩ =
    gramSqrt T hsa (T.shiftByScalar Complex.I x) := by
  simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk,
    AddHom.coe_mk]
  rw [map_sub, map_smul, ← gramSqrt_comm_T_on_domain hsa x]

/-- The bounded transform CLM is self-adjoint: star(B) = B.

The proof uses:
1. `gramSqrt_comm_T_on_domain`: T(√S x) = √S(Tx) for x ∈ D(T)
2. T's self-adjointness: ⟨Tu, v⟩ = ⟨u, Tv⟩ for u, v ∈ D(T)
3. √S's self-adjointness as a bounded operator: ⟨√S u, v⟩ = ⟨u, √S v⟩
4. Density of D(T) to extend from D(T) to all of H -/
theorem boundedTransformClm_isSelfAdjoint {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    IsSelfAdjoint (boundedTransformClm T hsa) := by
  -- IsSelfAdjoint means star(B) = B, i.e. B† = B
  change star (boundedTransformClm T hsa) = boundedTransformClm T hsa
  set B := boundedTransformClm T hsa with hB_def
  -- Show (star B) = B by extensionality + density of D(T)
  ext x
  -- For each x, show (star B) x = B x
  -- Equivalently, (star B) x - B x = 0
  -- Use density: ⟨v, (star B) x - B x⟩ = 0 for all v in D(T) (dense)
  -- implies (star B) x - B x = 0
  have hsub : (star B) x - B x = 0 := by
    apply T.domain_dense.eq_zero_of_inner_right ℂ
    intro v hv
    -- v ∈ D(T). Get domain element.
    set v_dom : T.domain := ⟨v, hv⟩
    set sqrtSx : T.domain := ⟨gramSqrt T hsa x,
      gramSqrt_maps_to_domain hsa x⟩
    -- ⟨v, (star B)x - Bx⟩ = ⟨v, (star B)x⟩ - ⟨v, Bx⟩
    rw [@inner_sub_right ℂ H]
    -- ⟨v, (star B)x⟩ = ⟨v, B†x⟩ = ⟨Bv, x⟩
    have h_star_inner : @inner ℂ H _ v ((star B) x) =
        @inner ℂ H _ (B v) x := by
      rw [ContinuousLinearMap.star_eq_adjoint,
        ContinuousLinearMap.adjoint_inner_right]
    rw [h_star_inner]
    -- Goal: ⟨Bv, x⟩ - ⟨v, Bx⟩ = 0
    -- Chain: ⟨v, Bx⟩ = ⟨Tv, √Sx⟩ = ⟨√S(Tv), x⟩ = ⟨T(√Sv), x⟩ = ⟨Bv, x⟩
    -- Step 1: ⟨v, Bx⟩ = ⟨v, T(√Sx)⟩ (def of B)
    -- Step 2: = ⟨Tv, √Sx⟩ (T self-adjoint, both v and √Sx in D(T))
    have h_sa : @inner ℂ H _ v (B x) =
        @inner ℂ H _ (T.toFun v_dom)
          (gramSqrt T hsa x) := by
      show @inner ℂ H _ v
        (T.toFun sqrtSx) =
        @inner ℂ H _ (T.toFun v_dom)
          (↑sqrtSx)
      exact (hsa.isSymmetric v_dom sqrtSx).symm
    -- Step 3: ⟨Tv, √Sx⟩ = ⟨√S(Tv), x⟩ (√S bounded SA)
    have hsa_sqrt := gramSqrt_isSelfAdjoint hsa
    have h_sqrt_sa :
        @inner ℂ H _ (T.toFun v_dom) (gramSqrt T hsa x) =
        @inner ℂ H _
          (gramSqrt T hsa (T.toFun v_dom)) x := by
      conv_lhs =>
        rw [show gramSqrt T hsa x =
          (star (gramSqrt T hsa)) x from by
          rw [hsa_sqrt.star_eq]]
      rw [ContinuousLinearMap.star_eq_adjoint,
        ContinuousLinearMap.adjoint_inner_right]
    -- Step 4: ⟨√S(Tv), x⟩ = ⟨T(√Sv), x⟩ = ⟨Bv, x⟩ (commutativity)
    have h_comm :
        @inner ℂ H _
          (gramSqrt T hsa (T.toFun v_dom)) x =
        @inner ℂ H _ (B v) x := by
      congr 1
      exact (gramSqrt_comm_T_on_domain hsa v_dom).symm
    -- Combine: ⟨Bv, x⟩ - ⟨v, Bx⟩ = ⟨Bv, x⟩ - ⟨Bv, x⟩ = 0
    rw [← h_comm, ← h_sqrt_sa, ← h_sa, sub_self]
  -- (star B) x - B x = 0 implies (star B) x = B x
  exact sub_eq_zero.mp hsub

/-- The bounded transform: for self-adjoint T, the operator
B = T(I + T²)^{-1/2} is a bounded self-adjoint operator
with ‖B‖ ≤ 1.

This is the key tool for reducing the unbounded spectral theorem
to the bounded case. The bounded transform B encodes the same
spectral information as T: the spectrum of B is the image of σ(T)
under the map t ↦ t/√(1+t²), which is a homeomorphism from ℝ to (-1,1).

## Construction

Step 1: `i ∈ ρ(T)` (proved: `selfAdjoint_imagUnit_in_resolventSet`)
Step 2: Define `R_i := resolventAtI T hsa = (T - iI)^{-1}` (proved)
Step 3: `S = R_i† ∘ R_i = (I + T²)^{-1}` bounded, self-adjoint, nonneg,
        ‖S‖ ≤ 1 (proved: `gramResolventSA`, etc.)
Step 4: `√S := CFC.sqrt(S) = (I + T²)^{-1/2}` (proved: `gramSqrt`)
Step 5: `√S` maps H into D(T) (proved: `gramSqrt_maps_to_domain`)
Step 6: `B x := T(√S x)` is bounded with ‖B‖ ≤ 1 (proved: `boundedTransformClm`)
Step 7: B is self-adjoint (proved: `boundedTransformClm_isSelfAdjoint`)

Reference: Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
Prop. 10.2 (bounded transform via von Neumann's theorem). -/
noncomputable def boundedTransform (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : BoundedSelfAdjoint H where
  toClm := boundedTransformClm T hsa
  self_adjoint := by
    intro x y
    have hsa_B := boundedTransformClm_isSelfAdjoint hsa
    have h_star : star (boundedTransformClm T hsa) = boundedTransformClm T hsa := hsa_B
    calc @inner ℂ H _ (boundedTransformClm T hsa x) y
        = @inner ℂ H _ x (star (boundedTransformClm T hsa) y) := by
          rw [ContinuousLinearMap.star_eq_adjoint,
              ContinuousLinearMap.adjoint_inner_right]
      _ = @inner ℂ H _ x (boundedTransformClm T hsa y) := by rw [h_star]

/-! ## §11 — What `I − B²` is, and what `±1` is and is not (s751)

Stage 2 of the spectral general-case program needs the junk-set hygiene
`E_B({t : 1 ≤ |t|}) = 0`, and five consecutive session journals named the
brick that would deliver it as "`±1 ∉ σ(B)`, i.e. injectivity of `I − B²`".

**Those are two different statements, and only the second is true.**

`σ(B) ⊆ [−1,1]` because `‖B‖ ≤ 1`, but the endpoints are generally *in* the
spectrum. Take `T` = multiplication by `x` on `L²(ℝ)`: then `B` is
multiplication by `x/√(1+x²)`, whose essential range is the *closure* of
`(−1,1)`, so `σ(B) = [−1,1]` and `1 ∈ σ(B)`. What fails there is only
membership of the *point* spectrum: `x/√(1+x²) = 1` has no solution, so `1`
is not an eigenvalue.

The distinction is not an accident of that example. `one_sub_boundedTransformClm_sq`
below identifies `I − B²` with the Gram operator `S = (I+T²)⁻¹`, which is
injective (`gramResolvent_injective`) but is boundedly invertible only when
`T` is everywhere defined — `domain_eq_top_of_notMem_spectrum` makes that
exact. So for every genuinely unbounded `T`, at least one of `±1` *is* in
`σ(B)`; the correct hypothesis is `ker(I − B²) = 0`, which is also the
condition Schmüdgen uses to characterise the range of the bounded transform
(*Unbounded Self-adjoint Operators on Hilbert Space*, Prop. 10.2 and the
discussion following it), and never the spectral one.

The chain here is: global energy identity → the operator identity `I − B² = S`
→ injectivity → `±1` are not eigenvalues → (in `BoundedTransformLift.lean`)
the junk set carries no spectral mass. -/

/-- The bounded transform, applied. Definitional; stated so downstream files
never have to reproduce the domain-membership proof term. -/
theorem boundedTransformClm_apply {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (y : H) :
    boundedTransformClm T hsa y =
      T.toFun ⟨gramSqrt T hsa y, gramSqrt_maps_to_domain hsa y⟩ := rfl

/-- **The energy identity, globally on `H`**: `‖By‖² + ‖√S y‖² = ‖y‖²`.

`norm_sq_energy_on_domain` proves this for `y ∈ D(T)`. All three terms are
continuous in `y` and `D(T)` is dense, so the identity holds everywhere. The
inequality half of this was already used inside `boundedTransformClm` to get
`‖B‖ ≤ 1`; the equality is what pins `I − B²`. -/
theorem norm_sq_energy {T : UnboundedOperator H} (hsa : T.IsSelfAdjoint)
    (y : H) :
    ‖boundedTransformClm T hsa y‖ * ‖boundedTransformClm T hsa y‖
      + ‖gramSqrt T hsa y‖ * ‖gramSqrt T hsa y‖ = ‖y‖ * ‖y‖ := by
  have hcont1 : Continuous (fun z : H =>
      ‖boundedTransformClm T hsa z‖ * ‖boundedTransformClm T hsa z‖
        + ‖gramSqrt T hsa z‖ * ‖gramSqrt T hsa z‖) := by fun_prop
  have hcont2 : Continuous (fun z : H => ‖z‖ * ‖z‖) := by fun_prop
  have heq : Set.EqOn
      (fun z : H => ‖boundedTransformClm T hsa z‖ * ‖boundedTransformClm T hsa z‖
        + ‖gramSqrt T hsa z‖ * ‖gramSqrt T hsa z‖)
      (fun z : H => ‖z‖ * ‖z‖) (T.domain : Set H) := by
    intro z hz
    have h := norm_sq_energy_on_domain hsa ⟨z, hz⟩
    have hB : boundedTransformClm T hsa z
        = T.toFun ⟨gramSqrt T hsa z,
            gramSqrt_maps_domain_to_domain hsa ⟨z, hz⟩⟩ :=
      congr_arg T.toFun (Subtype.ext rfl)
    simpa [hB] using h
  exact congrFun (Continuous.ext_on T.domain_dense hcont1 hcont2 heq) y

/-- `‖B‖ ≤ 1`, read off the energy identity rather than off the
`mkContinuous` bound the definition carries. -/
theorem boundedTransformClm_norm_le_one {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : ‖boundedTransformClm T hsa‖ ≤ 1 := by
  refine ContinuousLinearMap.opNorm_le_bound _ zero_le_one (fun y => ?_)
  rw [one_mul]
  refine nonneg_le_nonneg_of_sq_le_sq (norm_nonneg _) ?_
  have h := norm_sq_energy hsa y
  nlinarith [mul_self_nonneg ‖gramSqrt T hsa y‖]

/-- **`σ(B) ⊆ [−1,1]`.** The junk set `{t : 1 ≤ |t|}` therefore meets the
spectrum in at most the two points `±1`, which §10.17 then clears. -/
theorem abs_le_one_of_mem_spectrum_boundedTransform [Nontrivial H]
    {T : UnboundedOperator H} (hsa : T.IsSelfAdjoint) {t : ℝ}
    (ht : t ∈ spectrum ℝ (boundedTransformClm T hsa)) : |t| ≤ 1 := by
  calc |t| = ‖t‖ := rfl
    _ ≤ ‖boundedTransformClm T hsa‖ := spectrum.norm_le_norm_of_mem ht
    _ ≤ 1 := boundedTransformClm_norm_le_one hsa

/-- **The Gram operator is injective**: `(I+T²)⁻¹ y = 0 → y = 0`.

`⟨y, Sy⟩ = ‖R(i)y‖²`, so `Sy = 0` forces `R(i)y = 0`; and `T(R(i)y) = y + i·R(i)y`
then reads `0 = y` because `T` kills `0`. Note this uses only that `R(i)` is a
genuine resolvent — no functional calculus. -/
theorem gramResolvent_injective {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) {y : H} (hy : gramResolvent T hsa y = 0) :
    y = 0 := by
  have hinner : @inner ℂ H _ y (gramResolvent T hsa y)
      = @inner ℂ H _ (resolventAtI T hsa y) (resolventAtI T hsa y) := by
    unfold gramResolvent
    simp only [ContinuousLinearMap.mul_apply]
    rw [ContinuousLinearMap.star_eq_adjoint,
      ContinuousLinearMap.adjoint_inner_right]
  rw [hy, inner_zero_right] at hinner
  have hR : resolventAtI T hsa y = 0 := inner_self_eq_zero.mp hinner.symm
  have h := T_resolventAtI_eq hsa y
  have hzero :
      (⟨resolventAtI T hsa y, resolventAtI_maps_to_domain hsa y⟩ : T.domain)
        = 0 := by
    apply Subtype.ext; simpa using hR
  rw [hzero, map_zero, hR] at h
  simpa using h.symm

/-- **The operator identity** `I − B² = (I + T²)⁻¹`.

The two sides have the same quadratic form: `⟨(I − B²)y, y⟩ = ‖y‖² − ‖By‖²`
by self-adjointness of `B`, and `⟨Sy, y⟩ = ‖√S y‖²` by
`inner_gramSqrt_self`; the global energy identity says those agree. Over `ℂ`
equal quadratic forms means equal operators (polarisation,
`ext_inner_map`) — no self-adjointness needed for that step.

This is the identity every textbook writes as `B² = T²(I+T²)⁻¹` and proves by
commuting `T` past `(I+T²)^{-1/2}`. Going through the quadratic form avoids
the commutation entirely, which matters here because `T` is unbounded and the
commutation lemmas available (`gramSqrt_comm_T_on_domain`) hold only on
`D(T)`. -/
theorem one_sub_boundedTransformClm_sq {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    1 - boundedTransformClm T hsa * boundedTransformClm T hsa
      = gramResolvent T hsa := by
  have key : ∀ y : H, @inner ℂ H _
      ((1 - boundedTransformClm T hsa * boundedTransformClm T hsa) y) y
      = @inner ℂ H _ (gramResolvent T hsa y) y := by
    intro y
    have hBsa : IsSelfAdjoint (boundedTransformClm T hsa) :=
      boundedTransformClm_isSelfAdjoint hsa
    have hL : @inner ℂ H _
        ((1 - boundedTransformClm T hsa * boundedTransformClm T hsa) y) y
        = @inner ℂ H _ y y
          - @inner ℂ H _ (boundedTransformClm T hsa y)
              (boundedTransformClm T hsa y) := by
      simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply,
        ContinuousLinearMap.mul_apply, inner_sub_left]
      congr 1
      conv_lhs => rw [show boundedTransformClm T hsa
          (boundedTransformClm T hsa y)
          = (star (boundedTransformClm T hsa))
              (boundedTransformClm T hsa y) from by rw [hBsa.star_eq]]
      rw [ContinuousLinearMap.star_eq_adjoint,
        ContinuousLinearMap.adjoint_inner_left]
    have hR : @inner ℂ H _ (gramResolvent T hsa y) y
        = @inner ℂ H _ (gramSqrt T hsa y) (gramSqrt T hsa y) := by
      rw [inner_gramSqrt_self hsa y]
      have hSsa : IsSelfAdjoint (gramResolvent T hsa) :=
        gramResolvent_isSelfAdjoint hsa
      conv_lhs => rw [show gramResolvent T hsa y
          = (star (gramResolvent T hsa)) y from by rw [hSsa.star_eq]]
      rw [ContinuousLinearMap.star_eq_adjoint,
        ContinuousLinearMap.adjoint_inner_left]
    have he : ‖boundedTransformClm T hsa y‖ ^ 2
        + ‖gramSqrt T hsa y‖ ^ 2 = ‖y‖ ^ 2 := by
      rw [sq, sq, sq]; exact norm_sq_energy hsa y
    rw [hL, hR]
    simp only [inner_self_eq_norm_sq_to_K (𝕜 := ℂ)]
    norm_cast
    linarith [he]
  have h := (ext_inner_map
    ((1 - boundedTransformClm T hsa * boundedTransformClm T hsa : H →L[ℂ] H)
      : H →ₗ[ℂ] H)
    ((gramResolvent T hsa : H →L[ℂ] H) : H →ₗ[ℂ] H)).mp key
  exact ContinuousLinearMap.coe_injective h

/-- **`ker(I − B²) = 0`** — the statement Stage 2 actually needs, and the
condition Schmüdgen uses to characterise which contractions arise as bounded
transforms. Immediate from the operator identity and injectivity of `S`. -/
theorem one_sub_boundedTransformClm_sq_injective {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) {y : H}
    (hy : (1 - boundedTransformClm T hsa * boundedTransformClm T hsa) y = 0) :
    y = 0 := by
  rw [one_sub_boundedTransformClm_sq hsa] at hy
  exact gramResolvent_injective hsa hy

/-- **`1` is not an eigenvalue of `B`.** Its being in `σ(B)` is another matter
entirely — see `domain_eq_top_of_notMem_spectrum`. -/
theorem boundedTransformClm_eq_self_imp_zero {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) {y : H} (hy : boundedTransformClm T hsa y = y) :
    y = 0 := by
  refine one_sub_boundedTransformClm_sq_injective hsa (y := y) ?_
  simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply,
    ContinuousLinearMap.mul_apply, hy, sub_self]

/-- **`−1` is not an eigenvalue of `B`.** -/
theorem boundedTransformClm_eq_neg_self_imp_zero {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) {y : H} (hy : boundedTransformClm T hsa y = -y) :
    y = 0 := by
  refine one_sub_boundedTransformClm_sq_injective hsa (y := y) ?_
  simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply,
    ContinuousLinearMap.mul_apply, hy, map_neg, neg_neg, sub_self]

/-- **Why `±1 ∉ σ(B)` is the wrong hypothesis**: if both endpoints missed the
spectrum, `T` would be everywhere defined.

`1 ∉ σ(B)` and `−1 ∉ σ(B)` make `I − B` and `I + B` units, hence
`I − B² = (I−B)(I+B)` a unit, hence — by the operator identity — the Gram
operator `S` a unit. But `S` maps `H` into `D(T)`
(`gramResolvent_maps_to_domain`), so surjectivity of `S` forces `D(T) = H`.

Contrapositive: for every self-adjoint `T` whose domain is a proper subspace,
at least one of `±1` lies in `σ(B)`. That is the sharp form of the s751
statement finding — the endpoints are not removable, only the *point*
spectrum at them is empty. -/
theorem domain_eq_top_of_notMem_spectrum {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint)
    (h1 : (1 : ℝ) ∉ spectrum ℝ (boundedTransformClm T hsa))
    (h2 : (-1 : ℝ) ∉ spectrum ℝ (boundedTransformClm T hsa)) :
    T.domain = ⊤ := by
  set B := boundedTransformClm T hsa with hB
  have hu1 : IsUnit ((1 : H →L[ℂ] H) - B) := by
    have := (not_iff_not.mpr (spectrum.mem_iff (R := ℝ) (a := B) (r := 1))).mp h1
    simpa using this
  have hu2 : IsUnit ((1 : H →L[ℂ] H) + B) := by
    have := (not_iff_not.mpr
      (spectrum.mem_iff (R := ℝ) (a := B) (r := -1))).mp h2
    simp only [not_not, map_neg, map_one] at this
    have hneg : -(1 : H →L[ℂ] H) - B = -((1 : H →L[ℂ] H) + B) := by abel
    rw [hneg] at this
    exact (IsUnit.neg_iff _).mp this
  have hprod : ((1 : H →L[ℂ] H) - B) * ((1 : H →L[ℂ] H) + B)
      = 1 - B * B := by noncomm_ring
  have hu : IsUnit (gramResolvent T hsa) := by
    rw [← one_sub_boundedTransformClm_sq hsa, ← hprod]
    exact hu1.mul hu2
  ext y
  simp only [Submodule.mem_top, iff_true]
  obtain ⟨u, hu_eq⟩ := hu
  have hy : gramResolvent T hsa ((↑u⁻¹ : H →L[ℂ] H) y) = y := by
    have hone : (gramResolvent T hsa) * (↑u⁻¹ : H →L[ℂ] H) = 1 := by
      rw [← hu_eq]; exact u.mul_inv
    calc gramResolvent T hsa ((↑u⁻¹ : H →L[ℂ] H) y)
        = ((gramResolvent T hsa) * (↑u⁻¹ : H →L[ℂ] H)) y := rfl
      _ = y := by rw [hone]; rfl
  have hmem := gramResolvent_maps_to_domain hsa ((↑u⁻¹ : H →L[ℂ] H) y)
  rwa [hy] at hmem

/-- **`√S` is a bounded continuous function of `B`**: `(I+T²)^{-1/2} =
√(I − B²)`, the square root taken in the CFC of the *bounded* operator `B`.

Immediate from the operator identity, and worth stating because it corrects a
natural mis-pricing (recorded s752). Kaufman's inversion `T = B(I − B²)^{-1/2}`
reads as though it needed a functional calculus for an unbounded inverse. It
does not: `I − B²` is bounded, its square root is `gramSqrt`, and the object
that is unbounded is the *quotient*, not either factor. -/
theorem gramSqrt_eq_sqrt_one_sub_boundedTransform_sq {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    gramSqrt T hsa
      = CFC.sqrt (1 - boundedTransformClm T hsa * boundedTransformClm T hsa) := by
  rw [one_sub_boundedTransformClm_sq hsa]
  rfl

/-- **`√S` is `B`'s continuous functional calculus at the symbol `√(1 − t²)`**
— `(I+T²)^{-1/2} = √(I − B²)` read as a *symbol* rather than as an operator.

This is what puts `gramSqrt` inside reach of the measure-transformation law
`μ_{f(B)x} = f²·μ_x` (`RMKSpectral.diagMeasure_integral_cfc`), which is stated
for symbols of `B` and not for operators built some other way. The chain is
four adapters over Mathlib: `0 ≤ I − B²` from `gramResolvent_nonneg`,
`CFC.sqrt_eq_real_sqrt` to leave the `NNReal` square root, `cfcₙ_eq_cfc` to
land in the unital calculus (legal because `√0 = 0`), and `cfc_comp` to split
the square root off the polynomial. -/
theorem gramSqrt_eq_cfc_sqrt_one_sub_sq {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    gramSqrt T hsa
      = cfc (R := ℝ) (fun t => Real.sqrt (1 - t * t))
          (boundedTransformClm T hsa) := by
  have hB : IsSelfAdjoint (boundedTransformClm T hsa) :=
    boundedTransformClm_isSelfAdjoint hsa
  have hnn : 0 ≤ 1 - boundedTransformClm T hsa * boundedTransformClm T hsa := by
    rw [one_sub_boundedTransformClm_sq hsa]; exact gramResolvent_nonneg hsa
  have hpoly : 1 - boundedTransformClm T hsa * boundedTransformClm T hsa
      = cfc (R := ℝ) (fun t => 1 - t * t) (boundedTransformClm T hsa) := by
    rw [cfc_sub (R := ℝ) _ _ (boundedTransformClm T hsa)
        (continuousOn_const) (by fun_prop),
      cfc_const (R := ℝ) (1 : ℝ) (boundedTransformClm T hsa),
      cfc_mul (R := ℝ) _ _ (boundedTransformClm T hsa) (by fun_prop) (by fun_prop),
      cfc_id' ℝ (boundedTransformClm T hsa)]
    simp
  rw [gramSqrt_eq_sqrt_one_sub_boundedTransform_sq hsa,
    CFC.sqrt_eq_real_sqrt _ hnn,
    cfcₙ_eq_cfc (R := ℝ) (by fun_prop) Real.sqrt_zero,
    hpoly,
    ← cfc_comp (R := ℝ) Real.sqrt (fun t => 1 - t * t)
      (boundedTransformClm T hsa) hB (by fun_prop) (by fun_prop)]
  rfl

/-- The same, packaged as a `BoundedSelfAdjoint` calculus value — the form
`diagMeasure_integral_cfc` consumes. -/
theorem gramSqrt_eq_cfcApply {T : UnboundedOperator H} (hsa : T.IsSelfAdjoint) :
    ((boundedTransform T hsa).cfcApply
        (fun t => Real.sqrt (1 - t * t))).toClm = gramSqrt T hsa :=
  (gramSqrt_eq_cfc_sqrt_one_sub_sq hsa).symm

/-! ### §12 — `range √S = D(T)` (s755)

Schmüdgen §5.2's `D(T) = ran((I+T²)^{-1/2})`. The `⊇` half is
`gramSqrt_maps_to_domain` and has been here for a long time. The `⊆` half is
below, and it reads as though it should need an unbounded functional calculus
— `y = (I+T²)^{1/2} x` is the obvious witness and that operator does not exist
here.

It does not need one. `R(i)` is *onto* `D(T)` (`resolventAtI_left_inverse`),
and `R(i)` **factors through bounded operators**: `B(√S w)` is, by unfolding,
`T(S w)`, which `T_gramResolvent_eq` evaluates as `R(i)w − i·S w`. So
`R(i) = B∘√S + i·S`, three bounded operators all already present. `√S`
commutes with `B` for free (s753: `√S` is a symbol of `B`), so that
factorisation rearranges into `√S` applied to a single bounded vector, and the
witness is `B w + i·√S w` with `w = (T − i)x`. -/

/-- `B(√S w) = T(S w)` — definition-chasing: `B` applied to `√S w` is `T` of
`√S(√S w)`, and `√S² = S`. -/
theorem boundedTransformClm_gramSqrt {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (w : H) :
    boundedTransformClm T hsa (gramSqrt T hsa w)
      = T.toFun ⟨gramResolvent T hsa w, gramResolvent_maps_to_domain hsa w⟩ := by
  rw [boundedTransformClm_apply hsa (gramSqrt T hsa w)]
  congr 1
  apply Subtype.ext
  have := congr_fun (congr_arg DFunLike.coe (gramSqrt_mul_self hsa)) w
  simpa [ContinuousLinearMap.mul_apply] using this

/-- **The resolvent factors through bounded operators**: `R(i) = B∘√S + i·S`.

Every operator on the right is bounded and already constructed. This is what
removes the need for `(I+T²)^{1/2}`. -/
theorem resolventAtI_eq_boundedTransform_gramSqrt {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (w : H) :
    resolventAtI T hsa w
      = boundedTransformClm T hsa (gramSqrt T hsa w)
        + Complex.I • gramResolvent T hsa w := by
  rw [boundedTransformClm_gramSqrt hsa w, T_gramResolvent_eq hsa w]
  abel

/-- `√S` commutes with `B`, free from `gramSqrt_eq_cfc_sqrt_one_sub_sq`: a
continuous functional calculus of `B` commutes with `B`. -/
theorem commute_gramSqrt_boundedTransformClm {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    gramSqrt T hsa * boundedTransformClm T hsa
      = boundedTransformClm T hsa * gramSqrt T hsa := by
  rw [gramSqrt_eq_cfc_sqrt_one_sub_sq hsa]
  exact (Commute.cfc_real (Commute.refl _) _).eq

/-- **`D(T) ⊆ range √S`** — the half that closes Schmüdgen §5.2 here.
Witness: `B w + i·√S w` with `w = (T − i)x`. -/
theorem mem_range_gramSqrt_of_mem_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (x : T.domain) :
    ∃ y : H, gramSqrt T hsa y = (↑x : H) := by
  set w : H := T.shiftByScalar Complex.I x with hw
  refine ⟨boundedTransformClm T hsa w + Complex.I • gramSqrt T hsa w, ?_⟩
  have hres : resolventAtI T hsa w = (↑x : H) := resolventAtI_left_inverse hsa x
  have hcomm : gramSqrt T hsa (boundedTransformClm T hsa w)
      = boundedTransformClm T hsa (gramSqrt T hsa w) := by
    have := congr_fun (congr_arg DFunLike.coe
      (commute_gramSqrt_boundedTransformClm hsa)) w
    simpa [ContinuousLinearMap.mul_apply] using this
  have hsq : gramSqrt T hsa (gramSqrt T hsa w) = gramResolvent T hsa w := by
    have := congr_fun (congr_arg DFunLike.coe (gramSqrt_mul_self hsa)) w
    simpa [ContinuousLinearMap.mul_apply] using this
  rw [map_add, map_smul, hcomm, hsq,
    ← resolventAtI_eq_boundedTransform_gramSqrt hsa w, hres]

/-- **`range √S = D(T)` exactly.** Both inclusions: `⊇` is
`gramSqrt_maps_to_domain`, `⊆` is `mem_range_gramSqrt_of_mem_domain`. -/
theorem range_gramSqrt_eq_domain {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) :
    Set.range (gramSqrt T hsa) = (T.domain : Set H) := by
  ext x
  constructor
  · rintro ⟨y, rfl⟩
    exact gramSqrt_maps_to_domain hsa y
  · intro hx
    exact mem_range_gramSqrt_of_mem_domain hsa ⟨x, hx⟩

/-- The contrapositive, stated for the reader who wants it in the direction
the counterexample runs: a proper domain puts an endpoint in the spectrum. -/
theorem one_or_neg_one_mem_spectrum_of_domain_ne_top {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) (hdom : T.domain ≠ ⊤) :
    (1 : ℝ) ∈ spectrum ℝ (boundedTransformClm T hsa) ∨
      (-1 : ℝ) ∈ spectrum ℝ (boundedTransformClm T hsa) := by
  by_contra hcon
  exact hdom (domain_eq_top_of_notMem_spectrum hsa
    (fun h => hcon (Or.inl h)) (fun h => hcon (Or.inr h)))

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry BoundedSelfAdjoint.spectrum_bounded
assert_no_sorry BoundedSelfAdjoint.spectrum_real
assert_no_sorry BoundedSelfAdjoint.isSelfAdjoint_toClm
assert_no_sorry BoundedSelfAdjoint.cfcApply
assert_no_sorry BoundedSelfAdjoint.cfcApply_toClm
assert_no_sorry BoundedSelfAdjoint.cfcApply_id
assert_no_sorry BoundedSelfAdjoint.cfcApply_const
assert_no_sorry BoundedSelfAdjoint.cfcApply_mul
assert_no_sorry BoundedSelfAdjoint.cfcApply_add
assert_no_sorry BoundedSelfAdjoint.cfcApply_sub
assert_no_sorry BoundedSelfAdjoint.cfcApply_neg
assert_no_sorry BoundedSelfAdjoint.cfcApply_pow
assert_no_sorry BoundedSelfAdjoint.cfcApply_spectrum
assert_no_sorry selfAdjoint_imagUnit_in_resolventSet
assert_no_sorry selfAdjoint_nonreal_in_resolventSet
assert_no_sorry resolventAtI
assert_no_sorry resolventAtNegI
assert_no_sorry resolventAtI_norm_le_one
assert_no_sorry gramResolvent
assert_no_sorry gramResolvent_isSelfAdjoint
assert_no_sorry gramResolventSA
assert_no_sorry gramResolvent_norm_le_one
assert_no_sorry gramResolvent_inner_nonneg
assert_no_sorry gramResolvent_nonneg
assert_no_sorry gramSqrt
assert_no_sorry gramSqrt_nonneg
assert_no_sorry gramSqrt_isSelfAdjoint
assert_no_sorry gramSqrt_mul_self
assert_no_sorry resolventAtI_maps_to_domain
assert_no_sorry T_resolventAtI_eq
assert_no_sorry resolventAtNegI_maps_to_domain
assert_no_sorry star_resolventAtI_eq_resolventAtNegI
assert_no_sorry gramResolvent_maps_to_domain
assert_no_sorry T_gramResolvent_eq
assert_no_sorry gramResolvent_pow_maps_to_domain
assert_no_sorry T_gramResolvent_pow_eq
assert_no_sorry energy_identity
assert_no_sorry gramResolvent_comm_resolventAtI
assert_no_sorry gramSqrt_comm_resolventAtI
assert_no_sorry gramSqrt_comm_gramResolvent
assert_no_sorry gramSqrt_gramResolvent_maps_to_domain
assert_no_sorry resolventAtI_left_inverse
assert_no_sorry gramSqrt_maps_to_domain
assert_no_sorry gramSqrt_maps_domain_to_domain
assert_no_sorry gramSqrt_comm_T_domain
assert_no_sorry shift_gramSqrt_domain
assert_no_sorry gramResolvent_shift_eq
assert_no_sorry inner_shift_resolventAtNegI
assert_no_sorry inner_gramSqrt_self
assert_no_sorry norm_sq_energy_on_domain
assert_no_sorry norm_T_gramSqrt_le_on_domain
assert_no_sorry boundedTransformClm
assert_no_sorry gramSqrt_comm_T_on_domain
assert_no_sorry shift_gramSqrt_on_domain
assert_no_sorry boundedTransformClm_isSelfAdjoint
assert_no_sorry boundedTransform
assert_no_sorry resolventAtNegI_left_inverse
assert_no_sorry T_resolventAtNegI_eq
assert_no_sorry boundedTransformClm_apply
assert_no_sorry norm_sq_energy
assert_no_sorry boundedTransformClm_norm_le_one
assert_no_sorry abs_le_one_of_mem_spectrum_boundedTransform
assert_no_sorry gramResolvent_injective
assert_no_sorry one_sub_boundedTransformClm_sq
assert_no_sorry one_sub_boundedTransformClm_sq_injective
assert_no_sorry boundedTransformClm_eq_self_imp_zero
assert_no_sorry boundedTransformClm_eq_neg_self_imp_zero
assert_no_sorry domain_eq_top_of_notMem_spectrum
assert_no_sorry gramSqrt_eq_sqrt_one_sub_boundedTransform_sq
assert_no_sorry gramSqrt_eq_cfc_sqrt_one_sub_sq
assert_no_sorry gramSqrt_eq_cfcApply
assert_no_sorry boundedTransformClm_gramSqrt
assert_no_sorry resolventAtI_eq_boundedTransform_gramSqrt
assert_no_sorry commute_gramSqrt_boundedTransformClm
assert_no_sorry mem_range_gramSqrt_of_mem_domain
assert_no_sorry range_gramSqrt_eq_domain
assert_no_sorry one_or_neg_one_mem_spectrum_of_domain_ne_top
-- s647: guard enabled — the front theorem has been axiom-backed (not
-- sorry-backed) since s239; the old "transitive sorry" skip reason was stale.
-- s797 (prop-2026-08-02-004): `assert_no_sorry bounded_spectral_theorem`
-- removed with the declaration (tombstone above); the surviving choose
-- chain stays guarded below.
assert_no_sorry spectralPVM_exists
-- (s799: a transcript-replay landing in a77ce72a4 briefly resurrected
-- `assert_no_sorry bounded_spectral_theorem` here, two lines below the
-- comment recording its s797 removal — deleted again with the cause named.)
end PhysProof
-- ============================================================
