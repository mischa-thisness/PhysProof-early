/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: off_diag_operator
label: Spectral integral operator off the diagonal (OffDiagOperator)
phase: 1
difficulty: hard
blocks:
blockedBy: spectral_measure
desc: The Reed-Simon construction of the bounded spectral integral operator (the bounded Borel calculus; its multiplicativity landed later, as offDiagOp_mul in CalculusIdentification.lean, s906, and at BorelPVM grade as offDiagOpB_mul, s911) from the polarised off-diagonal spectral integral, total on bounded measurable symbols with no sampling rule and no convergence hypothesis. For every bounded measurable f the form B_f(x,y) = ∫ f dμ_{x,y} is proved sesquilinear with Reed-Simon's constant, ‖B_f(x,y)‖ ≤ C ‖x‖ ‖y‖ for any pointwise bound C (simple-function fibre sums + Cauchy-Schwarz over the fibres + dominated convergence), packaged as a continuous sesquilinear map offDiagForm, and represented by Riesz as the bounded operator offDiagOp with ⟪x, offDiagOp f y⟫ = ∫ f dμ_{x,y}, unique with that property (eq_offDiagOp_of_inner), ‖offDiagOp f‖ ≤ C, offDiagOp 1_S = E(S), adjoint = offDiagOp (conj f). Stated at the all-sets ProjectionValuedMeasure grade, the grade integralBounded lives at; the BorelPVM companion is a later unit. Zero sorry, pure kernel.
relevance: This is a candidate honest replacement, on the road-001 U3a charter road, for the sampling-rule framing of the bounded functional calculus; whether the road retires that framing is a road-record decision, not this module's claim. PVMIntegration's integralBounded binds its body to a step-function convergence axiom whose left-endpoint sampling rule was refuted in s900-s901 (WeightedStepFunRefutation). The Reed-Simon construction needs no sampling rule at all: bounded measurable symbols are uniform limits of simple functions under a fixed ceiling, and everything the operator needs is bookkeeping on the simple functions plus dominated convergence. This module does NOT yet migrate integralBounded's consumers; the bridge theorems and API restatements are the next units.
diffRationale: The general-f lift of sesquilinearity was the named next brick of the offDiagIntegral docstring. The route that lands the SHARP constant (Reed-Simon's ‖f‖∞ rather than 2‖f‖∞ from the scaling argument on the quadratic bound) goes through an explicit fibre-sum formula for simple functions, a finite Cauchy-Schwarz over the spectral fibres with the total-mass identity Σ ‖E(A_c)x‖² = μ_x(⋃ A_c) ≤ ‖x‖², and Mathlib's StronglyMeasurable.approxBounded with dominated convergence; the instance diamond on the real scalar action of ℂ (s665) had to be routed around at the measure level.
ref: PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean, PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean, PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-15
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VII.2 / VII.3 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Rudin, Functional Analysis, Thm 12.21 (bounded Borel calculus from a resolution of the identity) | https://archive.org/details/functionalanalys00rudi | source
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Ch. 4 | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Mathlib: InnerProductSpace.continuousLinearMapOfBilin (Riesz for sesquilinear forms) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Dual.html | mathlib
  - Mathlib: MeasureTheory.tendsto_integral_of_dominated_convergence | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Integral/DominatedConvergence.html | mathlib
  - Mathlib: MeasureTheory.StronglyMeasurable.approxBounded | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Function/StronglyMeasurable/Basic.html | mathlib
---
# The bounded spectral integral operator, off the diagonal (Reed–Simon Thm VII.2, minus multiplicativity)

`SpectralMeasure.lean` ends with the polarised off-diagonal spectral integral
`offDiagIntegral E f x y = ∫ f dμ_{x,y}` (four Bochner integrals against the
diagonal measures of `x ± y`, `x ± i y`), proved to integrate against the
complex measure `μ_{x,y}` on indicators and to be sesquilinear in `(x, y)` at
the indicator level. Its docstring names "the general-f lift" of that
sesquilinearity as the next brick. This file is that brick, and the two that
follow it in Reed & Simon's proof of Theorem VII.2: the sharp bound
`‖∫ f dμ_{x,y}‖ ≤ ‖f‖∞ ‖x‖ ‖y‖`, and the Riesz representation of the resulting
bounded sesquilinear form by a bounded operator `T_f` with
`⟪x, T_f y⟫ = ∫ f dμ_{x,y}`.

The construction is TOTAL on (bounded, measurable) symbols. There is no
sampling rule, no dyadic grid, no convergence hypothesis. That is the point:
`PVMIntegration.integralBounded` binds its body to the axiom
`weighted_stepFun_L2_convergence`, whose left-endpoint sampling rule was
refuted at s900-s901 (section `WeightedStepFunRefutation`). The Reed-Simon
route never samples: a bounded measurable `f` is the pointwise limit of simple
functions `sₙ` under a uniform ceiling `‖sₙ‖ ≤ ‖f‖∞` (Mathlib's
`StronglyMeasurable.approxBounded`), every identity is bookkeeping on the
simple functions, and dominated convergence carries it to `f`.

## What this file does NOT do

It does not yet replace `integralBounded`'s consumers. It is stated at the
all-sets `ProjectionValuedMeasure` grade — the grade `integralBounded` lives
at, and the one whose existence at continuous spectrum is CH-sensitive
(`BorelPVM.lean` header) — so the `BorelPVM` companion is a later unit; every
projection this file evaluates is on a measurable set, so that transfer is
expected to be routine. It does not prove multiplicativity, so it is the
bounded *spectral integral* of Rudin 12.21, not yet the *-homomorphism of
Reed & Simon VII.2(a). And it does not retire the sampling-rule framing of
road-001 U3a by itself: the scalar cell-average theorem
(`DyadicFiltration.lean`) and the kill theorems (`DyadicAveragedSampling.lean`,
both same session) answer which sampling rule survives one-point sampling,
while this file shows that *existence* needs no sampling at all; whether the
road records the sampling route as retired is a `.roads.json` decision. The
bridge theorems `integralBounded = offDiagOp` for continuous symbols (through
`integralBoundedContinuous`), the restatement of the downstream API on
`offDiagOp`, and the multiplicativity `offDiagOp (f g) = offDiagOp f ∘ offDiagOp g`
are the next units. Charter Layer 1 (in-house spectral theory).
-/

/- NARRATIVE
The off-diagonal spectral integral of SpectralMeasure.lean knows how to integrate a symbol f against the complex measure mu_{x,y} = <x, E(.) y>, but only proved the resulting form sesquilinear on indicator symbols. This module lifts that to every bounded measurable symbol and turns the form into an operator. The route is the one Reed and Simon use for Theorem VII.2, made kernel-checkable. For a simple function s the four diagonal Bochner integrals are finite sums over the fibres s^{-1}{c} (SimpleFunc.integral_eq_sum), and polarising fibre by fibre gives offDiagIntegral_simpleFunc: the off-diagonal integral of s is sum_c c <x, E(s^{-1}{c}) y>. Sesquilinearity in (x, y) is then a finite sum of sesquilinear terms, and the sharp bound follows from Cauchy-Schwarz over the fibres once one knows sum_c |E(A_c) x|^2 = mu_x(union A_c) <= |x|^2, which is measure additivity plus the total-mass identity mu_x(R) = |x|^2. For a general bounded measurable f, Mathlib's StronglyMeasurable.approxBounded provides simple functions bounded by the same constant and converging pointwise, dominated convergence carries each of the four integrals to the limit, and uniqueness of limits transfers every identity and every inequality. The form is packaged as a continuous sesquilinear map through LinearMap.mk₂'ₛₗ and mkContinuous₂, the operator through Mathlib's Riesz representation continuousLinearMapOfBilin, applied to the conjugate symbol so that the characterisation reads exactly as the textbook states it: <x, T_f y> = int f dmu_{x,y}. Sanity theorems make the object load-bearing: T of an indicator is the spectral projection, the operator norm is bounded by the symbol's sup bound, the adjoint of T_f is T of the conjugate symbol, and real symbols give self-adjoint operators. Formalization status: zero sorry, zero axiom; every public declaration passes assert_pure_kernel. The migration of integralBounded's consumers onto this operator is deliberately left to later units.
-/

/- PLAIN
Suppose you want to build a machine that applies an arbitrary bounded rule f to a measurement apparatus E, but the only thing you can compute directly is how E responds to on-off switches (indicator functions of energy bands). The trick is to approximate f by a **staircase with finitely many steps**, each step being a switch times a constant, and note that on a staircase every property you want -- linearity in the two inputs, and a hard ceiling on the output -- is just bookkeeping over the steps. Then make the staircases finer while keeping every one of them **under the same ceiling as f**; a dominated-convergence theorem promises the outputs settle, and whatever holds on every staircase survives in the limit. The resulting machine is the operator T_f, and its output ceiling is exactly the height of f.
confidence: 74
breaks: the "ceiling" is an operator-norm bound on a Hilbert space and the "settling" is dominated convergence of four Bochner integrals whose polarisation must be tracked term by term; the sharp constant comes from a Cauchy-Schwarz inequality over spectral fibres that has no staircase analogue.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="66" x2="74" y2="66" stroke="var(--text3)"/>
  <line x1="6" y1="14" x2="74" y2="14" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <path d="M8 48 C 18 30, 26 30, 34 44 S 50 60, 58 40 S 68 22, 72 30" stroke="var(--text2)"/>
  <path d="M8 50 h10 v-14 h10 v8 h10 v12 h10 v-10 h10 v-18 h10 v6 h4" stroke="var(--green)" stroke-width="2"/>
  <text x="8" y="11" font-size="7" fill="var(--amber)" stroke="none">ceiling C = sup|f|</text>
  <text x="8" y="76" font-size="7" fill="var(--text3)" stroke="none">staircases under C, then take the limit</text>
</svg>
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1972
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Thm VII.2 / VII.3: the bounded Borel functional calculus from the spectral measures via bounded sesquilinear forms and Riesz representation"

TEXTBOOK: Rudin, Functional Analysis, 2nd ed., McGraw-Hill 1991
  url: https://archive.org/details/functionalanalys00rudi
  "Thm 12.21: integration of bounded Borel functions against a resolution of the identity; the bound ‖∫ f dE‖ ≤ ‖f‖∞"

TEXTBOOK: Schmudgen, Unbounded Self-adjoint Operators on Hilbert Space, Springer 2012
  url: https://doi.org/10.1007/978-94-007-4753-1
  doi: 10.1007/978-94-007-4753-1_4
  "Ch. 4: spectral integrals of bounded measurable functions, sesquilinear-form construction"
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Util.AssertPureKernel
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Util.AssertNoSorry

/-! # PhysProof.Analysis.UnboundedOperator.OffDiagOperator
One-line answer: for every bounded measurable symbol `f`, the polarised
off-diagonal spectral integral `(x, y) ↦ ∫ f dμ_{x,y}` is a bounded
sesquilinear form with Reed & Simon's constant, `C ‖x‖ ‖y‖` for any pointwise
bound `C`, hence (Riesz) there is a bounded operator `T_f` with
`⟪x, T_f y⟫ = ∫ f dμ_{x,y}` and `‖T_f‖ ≤ C`; the construction is total on bounded
measurable symbols, at the all-sets PVM grade, and uses no sampling rule and no
convergence hypothesis.
## Main definitions  `offDiagSesqAlg`, `offDiagForm`, `offDiagOp`
## Main results      `offDiagIntegral_simpleFunc` — the fibre-sum formula for simple symbols;
`offDiagIntegral_add_right`, `offDiagIntegral_smul_right`, `offDiagIntegral_add_left`,
`offDiagIntegral_smul_left` — sesquilinearity for bounded measurable symbols;
`offDiagIntegral_conj_symm` — Hermitian symmetry (with the conjugate symbol);
`norm_offDiagIntegral_le_sharp` — the sharp bound `C ‖x‖ ‖y‖`;
`norm_offDiagIntegral_le_quadratic` — the direct bound `C (‖x‖² + ‖y‖²)`;
`offDiagOp_inner` — `⟪x, T_f y⟫ = ∫ f dμ_{x,y}`; `norm_offDiagOp_le` — `‖T_f‖ ≤ C`;
`offDiagOp_indicator` — `T_{1_S} = E(S)`; `offDiagOp_one` — `T_1 = 1`;
`offDiagOp_adjoint` — `T_f† = T_{conj f}`; `offDiagOp_isSelfAdjoint` — real symbols.
## Why this matters  This is the Reed-Simon construction of the bounded spectral
integral operator — the bounded Borel calculus minus multiplicativity — the layer of
charter Layer 1 that `PVMIntegration.integralBounded` was meant to provide; that
definition bound a refuted sampling-rule axiom and was deleted in s906; this one binds nothing.
## Where it breaks   Nothing here is open. `CalculusIdentification.lean` identifies this
operator with `pvmBorelOp` and carries its multiplicativity (`offDiagOp_mul`, s906);
restating the remaining downstream API on `offDiagOp` is a later unit.
Provenance: s905, road-001 U3a, charter Layer 1 -/

noncomputable section

namespace PhysProof

open MeasureTheory Set Function Filter

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace ProjectionValuedMeasure

/-! ### Simple symbols: the fibre-sum formula

For a simple function `s : ℝ →ₛ ℂ`, each diagonal Bochner integral `∫ s dμ_v` is the
finite sum `∑_{c ∈ range s} μ_v(s⁻¹{c}) · c` (`SimpleFunc.integral_eq_sum`), and
polarising fibre by fibre turns the off-diagonal integral into a finite sum of the
off-diagonal projection form. Everything the operator needs is then bookkeeping. -/

/-- **Diagonal integral of a simple symbol as a fibre sum.**
`∫ s dμ_v = ∑_{c ∈ range s} μ_v(s⁻¹{c}) · c`. Each `scalarPVMMeasure E v` is finite, so
every simple function is integrable against it (`SimpleFunc.integrable_of_isFiniteMeasure`),
and `SimpleFunc.integral_eq_sum` gives the sum; the real scalar action on `ℂ` is
unfolded by `Complex.real_smul` (up to the s665 instance diamond, which `exact` sees
through and `rw` does not). Charter Layer 1 (in-house spectral theory). -/
theorem integral_scalarPVMMeasure_simpleFunc (E : ProjectionValuedMeasure H) (v : H)
    (s : SimpleFunc ℝ ℂ) :
    ∫ t, s t ∂(scalarPVMMeasure E v) =
      ∑ c ∈ s.range, ((scalarPVMMeasure E v (s ⁻¹' {c})).toReal : ℂ) * c := by
  rw [SimpleFunc.integral_eq_sum s (SimpleFunc.integrable_of_isFiniteMeasure s)]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [MeasureTheory.measureReal_def]
  exact Complex.real_smul

/-- **Fibre-sum formula for the off-diagonal integral of a simple symbol.**
  `∫ s dμ_{x,y} = ∑_{c ∈ range s} c · ⟪x, E(s⁻¹{c}) y⟫`.
The four diagonal integrals are fibre sums (`integral_scalarPVMMeasure_simpleFunc`), and
on each fibre the polarised combination of the four diagonal measures is exactly the
off-diagonal projection form (`scalarPVMMeasure_polarization`). This is the identity
that makes sesquilinearity and the sharp bound finite-dimensional bookkeeping.
Charter Layer 1 (in-house spectral theory). -/
theorem offDiagIntegral_simpleFunc (E : ProjectionValuedMeasure H) (s : SimpleFunc ℝ ℂ)
    (x y : H) :
    offDiagIntegral E s x y =
      ∑ c ∈ s.range, c * @inner ℂ H _ x ((E.proj (s ⁻¹' {c})).toClm y) := by
  simp only [offDiagIntegral, integral_scalarPVMMeasure_simpleFunc]
  have h : ∀ c ∈ s.range, c * @inner ℂ H _ x ((E.proj (s ⁻¹' {c})).toClm y) =
      c * ((((scalarPVMMeasure E (x + y) (s ⁻¹' {c})).toReal : ℂ) -
        ((scalarPVMMeasure E (x - y) (s ⁻¹' {c})).toReal : ℂ) +
      (((scalarPVMMeasure E (x - Complex.I • y) (s ⁻¹' {c})).toReal : ℂ) -
        ((scalarPVMMeasure E (x + Complex.I • y) (s ⁻¹' {c})).toReal : ℂ)) * Complex.I) / 4) := by
    intro c _
    rw [scalarPVMMeasure_polarization E x y _ (s.measurableSet_fiber c)]
  rw [Finset.sum_congr rfl h]
  rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib, Finset.sum_mul,
    ← Finset.sum_add_distrib, Finset.sum_div]
  refine Finset.sum_congr rfl fun c _ => ?_
  ring

/-- Additivity in the right (linear) state for a simple symbol. -/
theorem offDiagIntegral_simpleFunc_add_right (E : ProjectionValuedMeasure H)
    (s : SimpleFunc ℝ ℂ) (x y₁ y₂ : H) :
    offDiagIntegral E s x (y₁ + y₂) =
      offDiagIntegral E s x y₁ + offDiagIntegral E s x y₂ := by
  simp only [offDiagIntegral_simpleFunc, map_add, inner_add_right, mul_add,
    Finset.sum_add_distrib]

/-- ℂ-homogeneity in the right (linear) state for a simple symbol. -/
theorem offDiagIntegral_simpleFunc_smul_right (E : ProjectionValuedMeasure H) (c : ℂ)
    (s : SimpleFunc ℝ ℂ) (x y : H) :
    offDiagIntegral E s x (c • y) = c • offDiagIntegral E s x y := by
  simp only [offDiagIntegral_simpleFunc, map_smul, inner_smul_right, smul_eq_mul,
    Finset.mul_sum]
  refine Finset.sum_congr rfl fun d _ => ?_
  ring

/-- Additivity in the left (antilinear) state for a simple symbol. -/
theorem offDiagIntegral_simpleFunc_add_left (E : ProjectionValuedMeasure H)
    (s : SimpleFunc ℝ ℂ) (x₁ x₂ y : H) :
    offDiagIntegral E s (x₁ + x₂) y =
      offDiagIntegral E s x₁ y + offDiagIntegral E s x₂ y := by
  simp only [offDiagIntegral_simpleFunc, inner_add_left, mul_add, Finset.sum_add_distrib]

/-- Conjugate-homogeneity in the left (antilinear) state for a simple symbol. -/
theorem offDiagIntegral_simpleFunc_smul_left (E : ProjectionValuedMeasure H) (c : ℂ)
    (s : SimpleFunc ℝ ℂ) (x y : H) :
    offDiagIntegral E s (c • x) y = (starRingEnd ℂ) c • offDiagIntegral E s x y := by
  simp only [offDiagIntegral_simpleFunc, inner_smul_left, smul_eq_mul, Finset.mul_sum]
  refine Finset.sum_congr rfl fun d _ => ?_
  ring

/-- **Bessel-type inequality over the fibres of a simple symbol.**
  `∑_{c ∈ range s} ‖E(s⁻¹{c}) x‖² ≤ ‖x‖²`.
The fibres are pairwise disjoint measurable sets, so the left side is
`μ_x(⋃_c s⁻¹{c})` by finite additivity of the scalar spectral measure
(`measure_biUnion_finset`), which is at most `μ_x(ℝ) = ‖x‖²` (`scalarPVMMeasure_univ`).
No projection algebra is needed: the diagonal measure carries it. This is the input the
Cauchy-Schwarz step of the sharp bound consumes. Charter Layer 1. -/
theorem sum_norm_sq_proj_fiber_le (E : ProjectionValuedMeasure H) (s : SimpleFunc ℝ ℂ)
    (x : H) :
    ∑ c ∈ s.range, ‖(E.proj (s ⁻¹' {c})).toClm x‖ ^ 2 ≤ ‖x‖ ^ 2 := by
  have hμ : ∀ c, ‖(E.proj (s ⁻¹' {c})).toClm x‖ ^ 2 =
      (scalarPVMMeasure E x (s ⁻¹' {c})).toReal := by
    intro c
    rw [scalarPVMMeasure_apply E x _ (s.measurableSet_fiber c),
      ENNReal.toReal_ofReal (mul_self_nonneg _), sq]
  simp_rw [hμ]
  rw [← ENNReal.toReal_sum (fun c _ => measure_ne_top _ _)]
  have hdisj : PairwiseDisjoint (↑s.range : Set ℂ) (fun c => s ⁻¹' {c}) := by
    intro c _ d _ hcd
    refine Set.disjoint_left.2 fun t ht ht' => hcd ?_
    have h1 : s t = c := ht
    have h2 : s t = d := ht'
    exact h1.symm.trans h2
  rw [← measure_biUnion_finset hdisj (fun c _ => s.measurableSet_fiber c)]
  calc (scalarPVMMeasure E x (⋃ c ∈ s.range, s ⁻¹' {c})).toReal
      ≤ (scalarPVMMeasure E x univ).toReal :=
        ENNReal.toReal_mono (measure_ne_top _ _) (measure_mono (subset_univ _))
    _ = ‖x‖ ^ 2 := by
        rw [scalarPVMMeasure_univ, ENNReal.toReal_ofReal (mul_self_nonneg _), sq]

/-- **Sharp bound for a simple symbol.** If `‖s t‖ ≤ C` for all `t` then
  `‖∫ s dμ_{x,y}‖ ≤ C ‖x‖ ‖y‖`.
From the fibre-sum formula: each term is bounded by `C ‖E(A_c) x‖ ‖E(A_c) y‖`
(`inner_proj_collapse` moves the projection to both slots, then Cauchy-Schwarz in `H`),
the finite Cauchy-Schwarz `Real.sum_mul_le_sqrt_mul_sqrt` bounds the sum by
`C √(∑ ‖E(A_c) x‖²) √(∑ ‖E(A_c) y‖²)`, and `sum_norm_sq_proj_fiber_le` finishes. This
is the step that lands Reed-Simon's constant `‖f‖∞` rather than the `2 ‖f‖∞` the scaling
argument extracts from the quadratic bound. Charter Layer 1. -/
theorem norm_offDiagIntegral_simpleFunc_le (E : ProjectionValuedMeasure H)
    (s : SimpleFunc ℝ ℂ) {C : ℝ} (hs : ∀ t, ‖s t‖ ≤ C) (x y : H) :
    ‖offDiagIntegral E s x y‖ ≤ C * ‖x‖ * ‖y‖ := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hs 0)
  rw [offDiagIntegral_simpleFunc]
  calc ‖∑ c ∈ s.range, c * @inner ℂ H _ x ((E.proj (s ⁻¹' {c})).toClm y)‖
      ≤ ∑ c ∈ s.range, ‖c * @inner ℂ H _ x ((E.proj (s ⁻¹' {c})).toClm y)‖ :=
        norm_sum_le _ _
    _ ≤ ∑ c ∈ s.range,
          C * (‖(E.proj (s ⁻¹' {c})).toClm x‖ * ‖(E.proj (s ⁻¹' {c})).toClm y‖) := by
        refine Finset.sum_le_sum fun c hc => ?_
        rw [norm_mul, inner_proj_collapse]
        obtain ⟨t, ht⟩ := Set.mem_range.mp (SimpleFunc.mem_range.mp hc)
        have hc' : ‖c‖ ≤ C := by rw [← ht]; exact hs t
        exact mul_le_mul hc' (norm_inner_le_norm _ _) (norm_nonneg _) hC
    _ = C * ∑ c ∈ s.range,
          ‖(E.proj (s ⁻¹' {c})).toClm x‖ * ‖(E.proj (s ⁻¹' {c})).toClm y‖ := by
        rw [Finset.mul_sum]
    _ ≤ C * (Real.sqrt (∑ c ∈ s.range, ‖(E.proj (s ⁻¹' {c})).toClm x‖ ^ 2) *
          Real.sqrt (∑ c ∈ s.range, ‖(E.proj (s ⁻¹' {c})).toClm y‖ ^ 2)) := by
        refine mul_le_mul_of_nonneg_left ?_ hC
        exact Real.sum_mul_le_sqrt_mul_sqrt _ _ _
    _ ≤ C * (‖x‖ * ‖y‖) := by
        refine mul_le_mul_of_nonneg_left ?_ hC
        have hx : Real.sqrt (∑ c ∈ s.range, ‖(E.proj (s ⁻¹' {c})).toClm x‖ ^ 2) ≤ ‖x‖ := by
          calc Real.sqrt (∑ c ∈ s.range, ‖(E.proj (s ⁻¹' {c})).toClm x‖ ^ 2)
              ≤ Real.sqrt (‖x‖ ^ 2) := Real.sqrt_le_sqrt (sum_norm_sq_proj_fiber_le E s x)
            _ = ‖x‖ := Real.sqrt_sq (norm_nonneg _)
        have hy : Real.sqrt (∑ c ∈ s.range, ‖(E.proj (s ⁻¹' {c})).toClm y‖ ^ 2) ≤ ‖y‖ := by
          calc Real.sqrt (∑ c ∈ s.range, ‖(E.proj (s ⁻¹' {c})).toClm y‖ ^ 2)
              ≤ Real.sqrt (‖y‖ ^ 2) := Real.sqrt_le_sqrt (sum_norm_sq_proj_fiber_le E s y)
            _ = ‖y‖ := Real.sqrt_sq (norm_nonneg _)
        exact mul_le_mul hx hy (Real.sqrt_nonneg _) (norm_nonneg _)
    _ = C * ‖x‖ * ‖y‖ := by ring

/-! ### Bounded measurable symbols: the dominated-convergence transfer

A bounded measurable `f` with `‖f‖ ≤ C` is the pointwise limit of the simple functions
`hf.approxBounded C n`, each bounded by the same `C` (`norm_approxBounded_le`,
`tendsto_approxBounded_of_norm_le`). Against a finite measure the constant `C` is an
integrable dominant, so each of the four diagonal integrals converges, hence so does
the off-diagonal integral; uniqueness of limits then transfers every identity and every
inequality from the simple functions to `f`. -/

/-- **Dominated convergence for the diagonal integrals of the bounded approximants.**
`∫ (approxBounded C n) dμ_v → ∫ f dμ_v`. Charter Layer 1. -/
theorem tendsto_integral_approxBounded (E : ProjectionValuedMeasure H) (v : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    Tendsto (fun n => ∫ t, (hf_meas.stronglyMeasurable.approxBounded C n) t
        ∂(scalarPVMMeasure E v)) atTop
      (nhds (∫ t, f t ∂(scalarPVMMeasure E v))) := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hf_bdd 0)
  refine tendsto_integral_of_dominated_convergence (fun _ => C)
    (fun n => (SimpleFunc.stronglyMeasurable _).aestronglyMeasurable) (integrable_const C)
    (fun n => Filter.Eventually.of_forall fun t =>
      hf_meas.stronglyMeasurable.norm_approxBounded_le hC n t)
    (Filter.Eventually.of_forall fun t =>
      hf_meas.stronglyMeasurable.tendsto_approxBounded_of_norm_le (hf_bdd t))

/-- **The off-diagonal integrals of the bounded approximants converge.**
`∫ (approxBounded C n) dμ_{x,y} → ∫ f dμ_{x,y}`: the polarised combination of the four
diagonal limits (`Tendsto.sub/.add/.mul_const/.div_const`). Charter Layer 1. -/
theorem tendsto_offDiagIntegral_approxBounded (E : ProjectionValuedMeasure H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x y : H) :
    Tendsto (fun n => offDiagIntegral E (hf_meas.stronglyMeasurable.approxBounded C n) x y)
      atTop (nhds (offDiagIntegral E f x y)) := by
  unfold offDiagIntegral
  exact ((((tendsto_integral_approxBounded E (x + y) hf_meas hf_bdd).sub
    (tendsto_integral_approxBounded E (x - y) hf_meas hf_bdd)).add
    (((tendsto_integral_approxBounded E (x - Complex.I • y) hf_meas hf_bdd).sub
      (tendsto_integral_approxBounded E (x + Complex.I • y) hf_meas hf_bdd)).mul_const
        Complex.I)).div_const 4)

/-! ### Sesquilinearity for bounded measurable symbols — the general-`f` lift -/

/-- **Additivity in the right (linear) state**, general bounded measurable symbol:
  `∫ f dμ_{x, y₁ + y₂} = ∫ f dμ_{x, y₁} + ∫ f dμ_{x, y₂}`.
The named next brick of the `offDiagIntegral` docstring, in its first slot. Proof: both
sides are limits of the same sequence of simple-symbol integrals
(`offDiagIntegral_simpleFunc_add_right`), so they agree by `tendsto_nhds_unique`.
Charter Layer 1 (in-house spectral theory). -/
theorem offDiagIntegral_add_right (E : ProjectionValuedMeasure H) {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x y₁ y₂ : H) :
    offDiagIntegral E f x (y₁ + y₂) = offDiagIntegral E f x y₁ + offDiagIntegral E f x y₂ := by
  refine tendsto_nhds_unique
    (tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd x (y₁ + y₂)) ?_
  refine ((tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd x y₁).add
    (tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd x y₂)).congr fun n => ?_
  exact (offDiagIntegral_simpleFunc_add_right E _ x y₁ y₂).symm

/-- **ℂ-homogeneity in the right (linear) state**, general bounded measurable symbol:
  `∫ f dμ_{x, c • y} = c · ∫ f dμ_{x,y}`. Charter Layer 1. -/
theorem offDiagIntegral_smul_right (E : ProjectionValuedMeasure H) {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (c : ℂ) (x y : H) :
    offDiagIntegral E f x (c • y) = c • offDiagIntegral E f x y := by
  refine tendsto_nhds_unique
    (tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd x (c • y)) ?_
  refine ((tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd x y).const_smul c).congr
    fun n => ?_
  exact (offDiagIntegral_simpleFunc_smul_right E c _ x y).symm

/-- **Additivity in the left (antilinear) state**, general bounded measurable symbol:
  `∫ f dμ_{x₁ + x₂, y} = ∫ f dμ_{x₁, y} + ∫ f dμ_{x₂, y}`. Charter Layer 1. -/
theorem offDiagIntegral_add_left (E : ProjectionValuedMeasure H) {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x₁ x₂ y : H) :
    offDiagIntegral E f (x₁ + x₂) y = offDiagIntegral E f x₁ y + offDiagIntegral E f x₂ y := by
  refine tendsto_nhds_unique
    (tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd (x₁ + x₂) y) ?_
  refine ((tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd x₁ y).add
    (tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd x₂ y)).congr fun n => ?_
  exact (offDiagIntegral_simpleFunc_add_left E _ x₁ x₂ y).symm

/-- **Conjugate-homogeneity in the left (antilinear) state**, general bounded measurable
symbol: `∫ f dμ_{c • x, y} = conj c · ∫ f dμ_{x,y}`. With the three lemmas above this is the
full sesquilinearity of `(x, y) ↦ ∫ f dμ_{x,y}` — antilinear in `x`, linear in `y`, matching
Mathlib's `⟪·,·⟫` convention. Charter Layer 1. -/
theorem offDiagIntegral_smul_left (E : ProjectionValuedMeasure H) {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (c : ℂ) (x y : H) :
    offDiagIntegral E f (c • x) y = (starRingEnd ℂ) c • offDiagIntegral E f x y := by
  refine tendsto_nhds_unique
    (tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd (c • x) y) ?_
  refine ((tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd x y).const_smul
    ((starRingEnd ℂ) c)).congr fun n => ?_
  exact (offDiagIntegral_simpleFunc_smul_left E c _ x y).symm

/-- The scalar spectral measure is invariant under unit-modulus rescaling of the state:
`μ_{c • x} = μ_x` when `‖c‖ = 1`. The measure-level form of `scalarPVMMeasure_smul_measure`
at a unit scalar; used to route the Hermitian symmetry around the real scalar action on
`ℂ` (the s665 instance diamond) entirely at the level of measures. -/
theorem scalarPVMMeasure_unit_smul (E : ProjectionValuedMeasure H) {c : ℂ} (hc : ‖c‖ = 1)
    (x : H) : scalarPVMMeasure E (c • x) = scalarPVMMeasure E x := by
  rw [scalarPVMMeasure_smul_measure, hc, mul_one, ENNReal.ofReal_one, one_smul]

/-- **Hermitian symmetry of the off-diagonal integral**, every symbol (no boundedness or
measurability needed):
  `∫ f dμ_{y,x} = conj (∫ conj f dμ_{x,y})`.
Swapping the states conjugates the integral *and* conjugates the symbol; on the indicator
symbols of `offDiagIntegral_indicator_conj_symm` the two coincide because `conj 1_S = 1_S`.
Proof: the four shifted states of `(y, x)` are unit-modulus rescalings of those of `(x, y)`
(`y - x = (-1) • (x - y)`, `y - i x = (-i) • (x + i y)`, `y + i x = i • (x - i y)`), so
the four diagonal measures coincide (`scalarPVMMeasure_unit_smul`), and `integral_conj`
pulls the conjugation through each Bochner integral. This is the identity that lets the
Riesz representative be characterised in the textbook orientation `⟪x, T_f y⟫`.
Charter Layer 1 (in-house spectral theory). -/
theorem offDiagIntegral_conj_symm (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegral E f y x =
      (starRingEnd ℂ) (offDiagIntegral E (fun t => (starRingEnd ℂ) (f t)) x y) := by
  have h1 : scalarPVMMeasure E (y - x) = scalarPVMMeasure E (x - y) := by
    rw [show y - x = (-1 : ℂ) • (x - y) by rw [neg_one_smul, neg_sub]]
    exact scalarPVMMeasure_unit_smul E (by simp) _
  have h2 : scalarPVMMeasure E (y - Complex.I • x) =
      scalarPVMMeasure E (x + Complex.I • y) := by
    rw [show y - Complex.I • x = (-Complex.I) • (x + Complex.I • y) by
      rw [smul_add, smul_smul, neg_mul, Complex.I_mul_I, neg_neg, one_smul, neg_smul]; abel]
    exact scalarPVMMeasure_unit_smul E (by simp) _
  have h3 : scalarPVMMeasure E (y + Complex.I • x) =
      scalarPVMMeasure E (x - Complex.I • y) := by
    rw [show y + Complex.I • x = Complex.I • (x - Complex.I • y) by
      rw [smul_sub, smul_smul, Complex.I_mul_I, neg_one_smul, sub_neg_eq_add]; abel]
    exact scalarPVMMeasure_unit_smul E (by simp) _
  have hc : ∀ v : H, ∫ t, (starRingEnd ℂ) (f t) ∂(scalarPVMMeasure E v) =
      (starRingEnd ℂ) (∫ t, f t ∂(scalarPVMMeasure E v)) := fun v => integral_conj
  unfold offDiagIntegral
  rw [add_comm y x, h1, h2, h3, hc, hc, hc, hc]
  simp only [map_div₀, map_add, map_sub, map_mul, Complex.conj_conj, Complex.conj_I, map_ofNat]
  ring

/-! ### The bounds -/

/-- **Reed & Simon's bound for a bounded measurable symbol.** If `‖f t‖ ≤ C` for all `t`
then `‖∫ f dμ_{x,y}‖ ≤ C ‖x‖ ‖y‖`.
This is Reed & Simon's `|⟨x, f(A) y⟩| ≤ ‖f‖∞ ‖x‖ ‖y‖` with their constant `C` (not the `2C`
a scaling argument on the quadratic bound would give); optimality is not claimed. Each bounded
approximant satisfies the simple-symbol bound `norm_offDiagIntegral_simpleFunc_le` with the
same `C`, and the norm of the limit is at most the limit of the bounds (`le_of_tendsto'`).
Charter Layer 1 (in-house spectral theory). 

**Renamed at the s905 merge** (was `norm_offDiagIntegral_le` on the Mac seat line). The other
line had independently landed `SpectralMeasure.norm_offDiagIntegral_le` — the *quadratic* bound
`C (‖x‖² + ‖y‖²)`, with `norm_offDiagIntegral_le_mul` at `2 C ‖x‖ ‖y‖` — under the same name. This
theorem is strictly sharper than both (constant `C`, Reed & Simon's), so it keeps its content
and takes the `_sharp` suffix; the other line's consumers keep the name they use. -/
theorem norm_offDiagIntegral_le_sharp (E : ProjectionValuedMeasure H) {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x y : H) :
    ‖offDiagIntegral E f x y‖ ≤ C * ‖x‖ * ‖y‖ := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hf_bdd 0)
  refine le_of_tendsto' (tendsto_offDiagIntegral_approxBounded E hf_meas hf_bdd x y).norm
    fun n => ?_
  exact norm_offDiagIntegral_simpleFunc_le E _
    (fun t => hf_meas.stronglyMeasurable.norm_approxBounded_le hC n t) x y

/-- **Quadratic bound, directly from the definition.** If `‖f t‖ ≤ C` for all `t` then
  `‖∫ f dμ_{x,y}‖ ≤ C (‖x‖² + ‖y‖²)`.
No measurability is needed: `norm_integral_le_of_norm_le_const` bounds each diagonal
integral by `C μ_v(ℝ) = C ‖v‖²`, and the two parallelogram laws
`‖x ± y‖²` and `‖x ± i y‖²` sum the four shifted norms to `4 (‖x‖² + ‖y‖²)`. Weaker than
`norm_offDiagIntegral_le_sharp` (by AM-GM it only yields `2 C ‖x‖ ‖y‖` after scaling) but free
of the approximation machinery; recorded as the honest reference point for what the
polarisation alone gives. Charter Layer 1. -/
theorem norm_offDiagIntegral_le_quadratic (E : ProjectionValuedMeasure H) {f : ℝ → ℂ}
    {C : ℝ} (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x y : H) :
    ‖offDiagIntegral E f x y‖ ≤ C * (‖x‖ ^ 2 + ‖y‖ ^ 2) := by
  have hI : ∀ v : H, ‖∫ t, f t ∂(scalarPVMMeasure E v)‖ ≤ C * ‖v‖ ^ 2 := by
    intro v
    have := norm_integral_le_of_norm_le_const (μ := scalarPVMMeasure E v)
      (Filter.Eventually.of_forall hf_bdd)
    rwa [measureReal_def, scalarPVMMeasure_univ, ENNReal.toReal_ofReal (mul_self_nonneg _),
      ← sq] at this
  have hpar1 : ‖x + y‖ ^ 2 + ‖x - y‖ ^ 2 = 2 * (‖x‖ ^ 2 + ‖y‖ ^ 2) :=
    parallelogram_law_with_norm ℂ x y
  have hpar2 : ‖x - Complex.I • y‖ ^ 2 + ‖x + Complex.I • y‖ ^ 2 = 2 * (‖x‖ ^ 2 + ‖y‖ ^ 2) := by
    have := parallelogram_law_with_norm ℂ x (Complex.I • y)
    rw [norm_smul, Complex.norm_I, one_mul] at this
    linarith
  unfold offDiagIntegral
  set A := ∫ t, f t ∂(scalarPVMMeasure E (x + y)) with hA
  set B := ∫ t, f t ∂(scalarPVMMeasure E (x - y)) with hB
  set C' := ∫ t, f t ∂(scalarPVMMeasure E (x - Complex.I • y)) with hC'
  set D := ∫ t, f t ∂(scalarPVMMeasure E (x + Complex.I • y)) with hD
  calc ‖(A - B + (C' - D) * Complex.I) / 4‖
      = ‖A - B + (C' - D) * Complex.I‖ / 4 := by
        rw [norm_div, Complex.norm_ofNat]
    _ ≤ (‖A‖ + ‖B‖ + (‖C'‖ + ‖D‖)) / 4 := by
        gcongr
        calc ‖A - B + (C' - D) * Complex.I‖
            ≤ ‖A - B‖ + ‖(C' - D) * Complex.I‖ := norm_add_le _ _
          _ = ‖A - B‖ + ‖C' - D‖ := by rw [norm_mul, Complex.norm_I, mul_one]
          _ ≤ (‖A‖ + ‖B‖) + (‖C'‖ + ‖D‖) := add_le_add (norm_sub_le _ _) (norm_sub_le _ _)
    _ ≤ (C * ‖x + y‖ ^ 2 + C * ‖x - y‖ ^ 2 +
          (C * ‖x - Complex.I • y‖ ^ 2 + C * ‖x + Complex.I • y‖ ^ 2)) / 4 := by
        gcongr <;> exact hI _
    _ = C * (‖x‖ ^ 2 + ‖y‖ ^ 2) := by
        linear_combination (C / 4) * hpar1 + (C / 4) * hpar2

/-! ### The form as a continuous sesquilinear map -/

/-- Boundedness of a symbol passes to its complex conjugate. -/
theorem bdd_conj {f : ℝ → ℂ} (hf : ∃ C, ∀ t, ‖f t‖ ≤ C) :
    ∃ C, ∀ t, ‖(starRingEnd ℂ) (f t)‖ ≤ C :=
  hf.imp fun _ hC t => by rw [Complex.norm_conj]; exact hC t

/-- Measurability of a symbol passes to its complex conjugate. -/
theorem measurable_conj_comp {f : ℝ → ℂ} (hf : Measurable f) :
    Measurable fun t => (starRingEnd ℂ) (f t) :=
  Complex.continuous_conj.measurable.comp hf

/-- The indicator symbol `1_S` is bounded (by `1`). -/
theorem indicator_one_bdd (S : Set ℝ) :
    ∃ C, ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ C :=
  ⟨1, fun t => by
    calc ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ ‖(1 : ℂ)‖ :=
          norm_indicator_le_norm_self (fun _ => (1 : ℂ)) t
      _ = 1 := norm_one⟩

/-- The indicator symbol `1_S` of a measurable band is measurable. -/
theorem indicator_one_measurable {S : Set ℝ} (hS : MeasurableSet S) :
    Measurable (S.indicator fun _ => (1 : ℂ)) :=
  measurable_const.indicator hS

/-- The constant symbol `1` is bounded. -/
theorem bdd_const_one : ∃ C, ∀ t : ℝ, ‖(fun _ : ℝ => (1 : ℂ)) t‖ ≤ C :=
  ⟨1, fun _ => le_of_eq norm_one⟩

/-- **The off-diagonal form as a sesquilinear map** `H →ₗ⋆[ℂ] H →ₗ[ℂ] ℂ`
(conjugate-linear in the first slot, linear in the second), built from the four
general-symbol sesquilinearity lemmas by `LinearMap.mk₂'ₛₗ`. The boundedness hypothesis is
packaged existentially so the term depends on the symbol alone (proof irrelevance makes
any two witnesses interchangeable). Charter Layer 1. 

**Renamed at the s905 merge** (was `offDiagSesq` on the Mac seat line). The other line's
`SpectralMeasure.offDiagSesq` is the *continuous* bundled form `H →L⋆[ℂ] H →L[ℂ] ℂ` with norm
bound `2C`; this is the *algebraic* sesquilinear map it is built from here, and the continuous
form with the sharp bound `C` is `offDiagForm` below. -/
def offDiagSesqAlg (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) :
    H →ₗ⋆[ℂ] H →ₗ[ℂ] ℂ :=
  LinearMap.mk₂'ₛₗ (starRingEnd ℂ) (RingHom.id ℂ) (fun x y => offDiagIntegral E f x y)
    (fun x₁ x₂ y => offDiagIntegral_add_left E hf_meas hf_bdd.choose_spec x₁ x₂ y)
    (fun c x y => offDiagIntegral_smul_left E hf_meas hf_bdd.choose_spec c x y)
    (fun x y₁ y₂ => offDiagIntegral_add_right E hf_meas hf_bdd.choose_spec x y₁ y₂)
    (fun c x y => offDiagIntegral_smul_right E hf_meas hf_bdd.choose_spec c x y)

/-- **The off-diagonal form as a continuous sesquilinear map** `H →L⋆[ℂ] H →L[ℂ] ℂ`:
`offDiagForm E f _ _ x y = ∫ f dμ_{x,y}`, continuous by the sharp bound
`norm_offDiagIntegral_le_sharp` through `LinearMap.mkContinuous₂`. This is the bounded
sesquilinear form `B_f` of Reed & Simon Thm VII.2. Charter Layer 1. -/
def offDiagForm (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) :
    H →L⋆[ℂ] H →L[ℂ] ℂ :=
  LinearMap.mkContinuous₂ (offDiagSesqAlg E f hf_bdd hf_meas) hf_bdd.choose
    (fun x y => norm_offDiagIntegral_le_sharp E hf_meas hf_bdd.choose_spec x y)

/-- The continuous sesquilinear form evaluates to the off-diagonal integral (by `rfl`). -/
@[simp] theorem offDiagForm_apply (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) (x y : H) :
    offDiagForm E f hf_bdd hf_meas x y = offDiagIntegral E f x y := rfl

/-- `‖offDiagForm E f‖ ≤ C` for any `C` bounding the symbol (two `opNorm_le_bound`s over
the sharp bound). -/
theorem norm_offDiagForm_le (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) {C : ℝ} (hC : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagForm E f hf_bdd hf_meas‖ ≤ C := by
  have hC0 : 0 ≤ C := (norm_nonneg _).trans (hC 0)
  refine ContinuousLinearMap.opNorm_le_bound _ hC0 fun x => ?_
  refine ContinuousLinearMap.opNorm_le_bound _ (by positivity) fun y => ?_
  rw [offDiagForm_apply]
  exact norm_offDiagIntegral_le_sharp E hf_meas hC x y

/-! ### The operator: Riesz representation -/

/-- **The bounded spectral integral operator off the diagonal**: for a bounded measurable
symbol `f`, the unique bounded operator `T_f = offDiagOp E f` with
  `⟪x, T_f y⟫ = ∫ f dμ_{x,y}`   (`offDiagOp_inner`; uniqueness is `eq_offDiagOp_of_inner`).
Built by Mathlib's Riesz representation `InnerProductSpace.continuousLinearMapOfBilin`,
whose convention is `⟪B♯ v, w⟫ = B v w`; applying it to the form of the *conjugate*
symbol and using `offDiagIntegral_conj_symm` yields the characterisation in the textbook
orientation. Total on (bounded, measurable) — no sampling rule, no convergence hypothesis,
no axiom. This is the object `PVMIntegration.integralBounded` was meant to be; it does not
yet replace that definition's consumers (see the module header). Charter Layer 1. -/
def offDiagOp (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) : H →L[ℂ] H :=
  InnerProductSpace.continuousLinearMapOfBilin
    (offDiagForm E (fun t => (starRingEnd ℂ) (f t)) (bdd_conj hf_bdd)
      (measurable_conj_comp hf_meas))

/-- The Riesz convention, verbatim: `⟪T_f x, y⟫ = ∫ conj f dμ_{x,y}`. -/
theorem offDiagOp_inner_left (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) (x y : H) :
    @inner ℂ H _ (offDiagOp E f hf_bdd hf_meas x) y =
      offDiagIntegral E (fun t => (starRingEnd ℂ) (f t)) x y :=
  InnerProductSpace.continuousLinearMapOfBilin_apply _ x y

/-- **Characterisation of the operator (Reed & Simon Thm VII.2):**
  `⟪x, T_f y⟫ = ∫ f dμ_{x,y}`.
From `offDiagOp_inner_left` by conjugate symmetry of the inner product and the Hermitian
symmetry `offDiagIntegral_conj_symm` of the integral. Charter Layer 1. -/
theorem offDiagOp_inner (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) (x y : H) :
    @inner ℂ H _ x (offDiagOp E f hf_bdd hf_meas y) = offDiagIntegral E f x y := by
  rw [← inner_conj_symm, offDiagOp_inner_left, offDiagIntegral_conj_symm]
  simp only [Complex.conj_conj]

/-- **Uniqueness:** any bounded operator whose inner products are the off-diagonal
integrals of `f` is `offDiagOp E f`. Inner-product extensionality in both slots; this is
what makes the docstring's "the unique bounded operator" a theorem rather than a claim.
Charter Layer 1. -/
theorem eq_offDiagOp_of_inner (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) (T : H →L[ℂ] H)
    (hT : ∀ x y, @inner ℂ H _ x (T y) = offDiagIntegral E f x y) :
    T = offDiagOp E f hf_bdd hf_meas := by
  ext y
  refine ext_inner_left ℂ fun x => ?_
  rw [hT, offDiagOp_inner]

/-- **Operator-norm bound:** `‖T_f‖ ≤ C` for any `C` bounding the symbol.
`‖T_f y‖² = Re ⟪T_f y, T_f y⟫ ≤ ‖∫ f dμ_{T_f y, y}‖ ≤ C ‖T_f y‖ ‖y‖`, then divide.
Charter Layer 1. -/
theorem norm_offDiagOp_le (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) {C : ℝ} (hC : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagOp E f hf_bdd hf_meas‖ ≤ C := by
  have hC0 : 0 ≤ C := (norm_nonneg _).trans (hC 0)
  refine ContinuousLinearMap.opNorm_le_bound _ hC0 fun y => ?_
  set T := offDiagOp E f hf_bdd hf_meas with hT
  by_cases h : ‖T y‖ = 0
  · rw [h]; positivity
  · have hpos : 0 < ‖T y‖ := lt_of_le_of_ne (norm_nonneg _) (Ne.symm h)
    have key : ‖T y‖ * ‖T y‖ ≤ C * ‖y‖ * ‖T y‖ := by
      calc ‖T y‖ * ‖T y‖ = RCLike.re (@inner ℂ H _ (T y) (T y)) :=
            (inner_self_eq_norm_mul_norm (T y)).symm
        _ ≤ ‖@inner ℂ H _ (T y) (T y)‖ := RCLike.re_le_norm _
        _ = ‖offDiagIntegral E f (T y) y‖ := by rw [hT, offDiagOp_inner]
        _ ≤ C * ‖T y‖ * ‖y‖ := norm_offDiagIntegral_le_sharp E hf_meas hC _ _
        _ = C * ‖y‖ * ‖T y‖ := by ring
    exact le_of_mul_le_mul_right key hpos

/-! ### Sanity theorems: the operator is load-bearing -/

/-- **The operator of an indicator symbol is the spectral projection:** `T_{1_S} = E(S)`.
By inner-product extensionality from the keystone `offDiagIntegral_indicator`. This is the
`f(A) = E(S)` for `f = 1_S` that every functional calculus must return. Charter Layer 1. -/
theorem offDiagOp_indicator (E : ProjectionValuedMeasure H) {S : Set ℝ} (hS : MeasurableSet S)
    (hb : ∃ C, ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ C)
    (hm : Measurable (S.indicator fun _ => (1 : ℂ))) :
    offDiagOp E (S.indicator fun _ => (1 : ℂ)) hb hm = (E.proj S).toClm := by
  ext y
  refine ext_inner_left ℂ fun x => ?_
  rw [offDiagOp_inner]
  exact offDiagIntegral_indicator E x y hS

/-- **The operator of the constant symbol `1` is the identity:** `T_1 = 1`. The indicator
case at `S = ℝ` together with `E(ℝ) = 1`. Charter Layer 1. -/
theorem offDiagOp_one (E : ProjectionValuedMeasure H)
    (hb : ∃ C, ∀ t : ℝ, ‖(fun _ : ℝ => (1 : ℂ)) t‖ ≤ C) (hm : Measurable fun _ : ℝ => (1 : ℂ)) :
    offDiagOp E (fun _ => (1 : ℂ)) hb hm = 1 := by
  ext y
  refine ext_inner_left ℂ fun x => ?_
  rw [offDiagOp_inner]
  have h := offDiagIntegral_indicator E x y MeasurableSet.univ
  simp only [Set.indicator_univ] at h
  rw [h, E.proj_univ]
  rfl

/-- **Additivity in the symbol:** `T_{f + g} = T_f + T_g`. From
`offDiagIntegral_add_of_bounded` by inner-product extensionality. Charter Layer 1. -/
theorem offDiagOp_add (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f)
    (hg_bdd : ∃ C, ∀ t, ‖g t‖ ≤ C) (hg_meas : Measurable g)
    (hfg_bdd : ∃ C, ∀ t, ‖f t + g t‖ ≤ C) (hfg_meas : Measurable fun t => f t + g t) :
    offDiagOp E (fun t => f t + g t) hfg_bdd hfg_meas =
      offDiagOp E f hf_bdd hf_meas + offDiagOp E g hg_bdd hg_meas := by
  ext y
  refine ext_inner_left ℂ fun x => ?_
  rw [ContinuousLinearMap.add_apply, inner_add_right, offDiagOp_inner, offDiagOp_inner,
    offDiagOp_inner]
  exact offDiagIntegral_add_of_bounded E f g x y hf_meas hg_meas hf_bdd.choose_spec
    hg_bdd.choose_spec

/-- **ℂ-homogeneity in the symbol:** `T_{c • f} = c • T_f`. From `offDiagIntegral_smul`.
Charter Layer 1. -/
theorem offDiagOp_smul (E : ProjectionValuedMeasure H) (c : ℂ) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f)
    (hcf_bdd : ∃ C, ∀ t, ‖c • f t‖ ≤ C) (hcf_meas : Measurable fun t => c • f t) :
    offDiagOp E (fun t => c • f t) hcf_bdd hcf_meas = c • offDiagOp E f hf_bdd hf_meas := by
  ext y
  refine ext_inner_left ℂ fun x => ?_
  rw [ContinuousLinearMap.smul_apply, inner_smul_right, offDiagOp_inner, offDiagOp_inner,
    offDiagIntegral_smul, smul_eq_mul]

/-- **The adjoint is the operator of the conjugate symbol:** `T_f† = T_{conj f}`.
By `ContinuousLinearMap.eq_adjoint_iff` from `offDiagOp_inner_left` and `offDiagOp_inner`.
Charter Layer 1. -/
theorem offDiagOp_adjoint (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) :
    ContinuousLinearMap.adjoint (offDiagOp E f hf_bdd hf_meas) =
      offDiagOp E (fun t => (starRingEnd ℂ) (f t)) (bdd_conj hf_bdd)
        (measurable_conj_comp hf_meas) := by
  symm
  rw [ContinuousLinearMap.eq_adjoint_iff]
  intro x y
  rw [offDiagOp_inner_left, offDiagOp_inner]
  simp only [Complex.conj_conj]

/-- **Real symbols give self-adjoint operators.** If `conj (f t) = f t` for all `t` then
`T_f` is self-adjoint — the property that makes `f(A)` an observable when `f` is real.
Charter Layer 1. -/
theorem offDiagOp_isSelfAdjoint (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f)
    (hf_real : ∀ t, (starRingEnd ℂ) (f t) = f t) :
    IsSelfAdjoint (offDiagOp E f hf_bdd hf_meas) := by
  rw [ContinuousLinearMap.isSelfAdjoint_iff', offDiagOp_adjoint]
  ext y
  refine ext_inner_left ℂ fun x => ?_
  rw [offDiagOp_inner, offDiagOp_inner]
  simp only [hf_real]

/-! ### Inline probes -/

#check @offDiagIntegral_simpleFunc
#check @offDiagIntegral_add_right
#check @offDiagIntegral_smul_left
#check @norm_offDiagIntegral_le_sharp
#check @offDiagForm
#check @offDiagOp
#check @offDiagOp_inner

/-- The form of an indicator symbol, evaluated, is the off-diagonal projection form. -/
example (E : ProjectionValuedMeasure H) {S : Set ℝ} (hS : MeasurableSet S) (x y : H) :
    offDiagForm E (S.indicator fun _ => (1 : ℂ)) (indicator_one_bdd S)
      (indicator_one_measurable hS) x y = @inner ℂ H _ x ((E.proj S).toClm y) := by
  rw [offDiagForm_apply]
  exact offDiagIntegral_indicator E x y hS

/-- The operator of an indicator symbol is the projection, with the packaged hypotheses. -/
example (E : ProjectionValuedMeasure H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagOp E (S.indicator fun _ => (1 : ℂ)) (indicator_one_bdd S)
      (indicator_one_measurable hS) = (E.proj S).toClm :=
  offDiagOp_indicator E hS _ _

/-- The operator of an indicator symbol has norm at most `1`. -/
example (E : ProjectionValuedMeasure H) {S : Set ℝ} (hS : MeasurableSet S) :
    ‖offDiagOp E (S.indicator fun _ => (1 : ℂ)) (indicator_one_bdd S)
      (indicator_one_measurable hS)‖ ≤ 1 :=
  norm_offDiagOp_le E _ _ _ fun t => by
    calc ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ ‖(1 : ℂ)‖ :=
          norm_indicator_le_norm_self (fun _ => (1 : ℂ)) t
      _ = 1 := norm_one

/-- The constant-`1` operator is the identity, with the packaged hypotheses. -/
example (E : ProjectionValuedMeasure H) :
    offDiagOp E (fun _ => (1 : ℂ)) bdd_const_one measurable_const = 1 :=
  offDiagOp_one E _ _

end ProjectionValuedMeasure

end PhysProof

/-! ### Guards

Every public declaration is sorry-free and rests on nothing but Lean's three standard
axioms. In particular nothing here depends on `weighted_stepFun_L2_convergence` or on any
other PhysProof axiom: the construction is total on bounded measurable symbols by
Mathlib's dominated convergence alone. -/

assert_no_sorry PhysProof.ProjectionValuedMeasure.eq_offDiagOp_of_inner
assert_pure_kernel PhysProof.ProjectionValuedMeasure.eq_offDiagOp_of_inner
assert_no_sorry PhysProof.ProjectionValuedMeasure.integral_scalarPVMMeasure_simpleFunc
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagIntegral_simpleFunc
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagIntegral_simpleFunc_add_right
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagIntegral_simpleFunc_smul_right
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagIntegral_simpleFunc_add_left
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagIntegral_simpleFunc_smul_left
assert_no_sorry PhysProof.ProjectionValuedMeasure.sum_norm_sq_proj_fiber_le
assert_no_sorry PhysProof.ProjectionValuedMeasure.norm_offDiagIntegral_simpleFunc_le
assert_no_sorry PhysProof.ProjectionValuedMeasure.tendsto_integral_approxBounded
assert_no_sorry PhysProof.ProjectionValuedMeasure.tendsto_offDiagIntegral_approxBounded
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagIntegral_add_right
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagIntegral_smul_right
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagIntegral_add_left
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagIntegral_smul_left
assert_no_sorry PhysProof.ProjectionValuedMeasure.scalarPVMMeasure_unit_smul
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagIntegral_conj_symm
assert_no_sorry PhysProof.ProjectionValuedMeasure.norm_offDiagIntegral_le_sharp
assert_no_sorry PhysProof.ProjectionValuedMeasure.norm_offDiagIntegral_le_quadratic
assert_no_sorry PhysProof.ProjectionValuedMeasure.bdd_conj
assert_no_sorry PhysProof.ProjectionValuedMeasure.measurable_conj_comp
assert_no_sorry PhysProof.ProjectionValuedMeasure.indicator_one_bdd
assert_no_sorry PhysProof.ProjectionValuedMeasure.indicator_one_measurable
assert_no_sorry PhysProof.ProjectionValuedMeasure.bdd_const_one
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagSesqAlg
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagForm
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagForm_apply
assert_no_sorry PhysProof.ProjectionValuedMeasure.norm_offDiagForm_le
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp_inner_left
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp_inner
assert_no_sorry PhysProof.ProjectionValuedMeasure.norm_offDiagOp_le
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp_indicator
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp_one
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp_add
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp_smul
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp_adjoint
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp_isSelfAdjoint

assert_pure_kernel PhysProof.ProjectionValuedMeasure.integral_scalarPVMMeasure_simpleFunc
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_simpleFunc
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_simpleFunc_add_right
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_simpleFunc_smul_right
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_simpleFunc_add_left
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_simpleFunc_smul_left
assert_pure_kernel PhysProof.ProjectionValuedMeasure.sum_norm_sq_proj_fiber_le
assert_pure_kernel PhysProof.ProjectionValuedMeasure.norm_offDiagIntegral_simpleFunc_le
assert_pure_kernel PhysProof.ProjectionValuedMeasure.tendsto_integral_approxBounded
assert_pure_kernel PhysProof.ProjectionValuedMeasure.tendsto_offDiagIntegral_approxBounded
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_add_right
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_smul_right
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_add_left
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_smul_left
assert_pure_kernel PhysProof.ProjectionValuedMeasure.scalarPVMMeasure_unit_smul
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_conj_symm
assert_pure_kernel PhysProof.ProjectionValuedMeasure.norm_offDiagIntegral_le_sharp
assert_pure_kernel PhysProof.ProjectionValuedMeasure.norm_offDiagIntegral_le_quadratic
assert_pure_kernel PhysProof.ProjectionValuedMeasure.bdd_conj
assert_pure_kernel PhysProof.ProjectionValuedMeasure.measurable_conj_comp
assert_pure_kernel PhysProof.ProjectionValuedMeasure.indicator_one_bdd
assert_pure_kernel PhysProof.ProjectionValuedMeasure.indicator_one_measurable
assert_pure_kernel PhysProof.ProjectionValuedMeasure.bdd_const_one
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagSesqAlg
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagForm
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagForm_apply
assert_pure_kernel PhysProof.ProjectionValuedMeasure.norm_offDiagForm_le
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp_inner_left
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp_inner
assert_pure_kernel PhysProof.ProjectionValuedMeasure.norm_offDiagOp_le
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp_indicator
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp_one
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp_add
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp_smul
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp_adjoint
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp_isSelfAdjoint
