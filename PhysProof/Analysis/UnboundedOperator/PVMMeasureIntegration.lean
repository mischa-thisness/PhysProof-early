/- @dashboard
id: pvm_measure_integration
label: PVM Measure Integration Bridge
phase: 1
difficulty: medium
blocks: spectral_measure_uniqueness
blockedBy: spectral_measure
desc: Bridge lemmas linking scalarPVMMeasure with Mathlib's lintegral; base cases for indicator and simple-function integration
relevance: The existing PVM integration machinery (integralBounded, stepApprox) is stated in terms of projection-valued norms. Mathlib's ext_of_forall_integral_eq_of_IsFiniteMeasure is the finishing step for measure uniqueness — but it needs the PVM side rewritten as ∫⁻ f d(scalarPVMMeasure). This file provides the base cases (indicator, simple functions) needed to bridge the two languages.
diffRationale: Direct application of Mathlib's lintegral_indicator_one and lintegral_finset_sum. The only subtlety is the (fun _ => 1) vs Pi.one_def reconciliation, handled by simp.
links:
  - Westra 2008: Spectral Theorem for self-adjoint operators via PVM integration | https://arxiv.org/abs/0807.3437 | paper
  - Colbrook-Horning-Townsend 2020: Computing spectral measures of self-adjoint operators | https://arxiv.org/abs/2006.01766 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-04-14
ref: Reed & Simon Vol. I, Thm VII.2
---
# PVM Measure Integration Bridge

Base-case bridge lemmas linking the PhysProof-side PVM integration
(`integralBounded`/`stepApprox`) with Mathlib's Lebesgue integration
(`∫⁻ f ∂μ`) applied to the scalar PVM measure `scalarPVMMeasure E x`.

## Purpose

The spectral theorem uniqueness (the former `scalarMeasure_eq_of_bounded_integrals_agree`,
deleted s839 with the warrant-empty legacy chain — `prop-2026-08-13-001`
in SpectralTheorem.lean) and the L² convergence of weighted step-function
sums (`weighted_stepFun_L2_convergence` in PVMIntegration.lean) both need a
bridge that rewrites PhysProof-side Pythagorean sums as Mathlib lintegrals
against `scalarPVMMeasure E x`.

The finishing step for uniqueness is Mathlib's
`MeasureTheory.ext_of_forall_integral_eq_of_IsFiniteMeasure`. This file
provides the base cases (indicators + finite linear combinations of
indicators = simple functions) that all downstream uses can compose.

## Base cases

1. `lintegral_indicator_scalarPVMMeasure` — the indicator of a half-open
   interval integrates to the measure of that interval.

2. `lintegral_simpleFun_scalarPVMMeasure` — a finite linear combination of
   indicators integrates to the linear combination of measures. This is the
   linearity step that connects to Pythagorean sums.
-/

/- NARRATIVE
This file bridges two independently-developed languages for spectral integration:
the PhysProof-side projection-valued integration built around `integralBounded`
and `stepApprox` (which produces Pythagorean sums of projection norms), and
Mathlib's Lebesgue integral `int f dmu` applied to the scalar spectral measure
`scalarPVMMeasure E x` derived from a projection-valued measure. The two base
cases proved here -- indicator integration on half-open intervals and linearity
over simple functions -- are precisely what is needed to invoke Mathlib's
`MeasureTheory.ext_of_forall_integral_eq_of_IsFiniteMeasure` and close the
uniqueness step of the spectral theorem. Physically, this bridge is what lets
us translate between the operator-theoretic language of quantum mechanics (where
observables are unbounded self-adjoint operators with PVM resolutions of the
identity) and the measure-theoretic language of probability (where measurement
outcomes are distributed according to the scalar measure <x, E(.)x>). Both base
cases are fully proved; the contribution is purely compositional, enabling the
downstream uniqueness theorem without re-deriving Mathlib's integration theory.
-/

/- PLAIN
Imagine a stained-glass window where each pane catches a fraction of the incoming light; this file proves that the brightness each pane lets through behaves like an ordinary, well-defined **measure** — you can add the panes up region by region, and the running totals always come out consistent and finite. That lets you rebuild the whole window's effect by summing the brightness piece by piece, the way you'd add up areas on a map.
confidence: 70
breaks: The panes are really non-commuting orthogonal projections and the brightness is the squared norm ‖E(S)x‖² (a Born-rule quantum probability), not literal light; finiteness and uniqueness of the measure are asserted by the framing, not depicted.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="30" y1="3" x2="35" y2="10" stroke="var(--amber)"/>
  <line x1="50" y1="3" x2="45" y2="10" stroke="var(--amber)"/>
  <rect x="12" y="12" width="56" height="40" stroke="var(--text2)"/>
  <line x1="26" y1="12" x2="26" y2="52" stroke="var(--text2)"/>
  <line x1="40" y1="12" x2="40" y2="52" stroke="var(--text2)"/>
  <line x1="54" y1="12" x2="54" y2="52" stroke="var(--text2)"/>
  <rect x="14" y="38" width="10" height="14" fill="var(--green)" stroke="var(--green)"/>
  <rect x="28" y="22" width="10" height="30" fill="var(--green)" stroke="var(--green)"/>
  <rect x="42" y="42" width="10" height="10" fill="var(--green)" stroke="var(--green)"/>
  <rect x="56" y="30" width="10" height="22" fill="var(--green)" stroke="var(--green)"/>
  <polyline points="12,72 12,70 26,70 26,64 40,64 40,62 54,62 54,57 68,57" stroke="var(--green)"/>
  <circle cx="68" cy="57" r="2" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics I: Functional Analysis, Academic Press (1980)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/C2013-0-10345-9
  "Section VII.2: the scalar spectral measure is the unique finite Borel measure whose indicator integral equals the squared norm of E(S)x"

TEXTBOOK: Folland, Real Analysis: Modern Techniques and Their Applications, 2nd ed., Wiley (1999)
  url: https://www.wiley.com/en-us/Real+Analysis%3A+Modern+Techniques+and+Their+Applications%2C+2nd+Edition-p-9780471317166
  "Ch. 2-3: Lebesgue integral and its extension via simple functions"

TEXTBOOK: Conway, A Course in Functional Analysis, 2nd ed., Springer (1990)
  url: https://doi.org/10.1007/978-1-4757-4383-8
  doi: 10.1007/978-1-4757-4383-8
  "Ch. IX section 2: projection-valued measures and spectral integration"
-/


import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.MeasureTheory.Integral.Lebesgue.Basic
import Mathlib.MeasureTheory.Integral.Lebesgue.Add
import Mathlib.MeasureTheory.Constructions.BorelSpace.Order
import Mathlib.MeasureTheory.Function.L1Space.Integrable
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof
namespace ProjectionValuedMeasure

open MeasureTheory Set Function
open scoped ENNReal

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **Indicator integration for `scalarPVMMeasure`.**

The Lebesgue integral of the indicator of a half-open interval `[a, b)` against
the scalar PVM measure `scalarPVMMeasure E x` equals the measure of that interval:
$$\int_{\mathbb{R}} \mathbf{1}_{[a,b)}(t)\, d\mu_x(t) = \mu_x([a, b)) = \|E([a,b))x\|^2.$$

This is the base case of the bridge between PhysProof's PVM integration machinery
(built from `stepApprox` and Pythagorean sums) and Mathlib's Lebesgue integration
theory. Downstream uses include `weighted_stepFun_L2_convergence` and
`scalarMeasure_eq_of_bounded_integrals_agree`.

## Reference
Reed & Simon Vol. I, §VII.2 — the scalar spectral measure is the unique
finite Borel measure whose indicator integral equals $\|E(S)x\|^2$. -/
theorem lintegral_indicator_scalarPVMMeasure
    (E : ProjectionValuedMeasure H) (x : H) (a b : ℝ) :
    lintegral (scalarPVMMeasure E x)
      (fun t => Set.indicator (Set.Ico a b) (fun _ => (1 : ℝ≥0∞)) t) =
      scalarPVMMeasure E x (Set.Ico a b) := by
  -- `lintegral_indicator_one` gives `∫⁻ t, s.indicator 1 t ∂μ = μ s`
  -- where `1 : ℝ → ℝ≥0∞` is `fun _ => (1 : ℝ≥0∞)` definitionally.
  have hIco : MeasurableSet (Set.Ico a b) := measurableSet_Ico
  -- Rewrite `(fun _ => (1 : ℝ≥0∞))` as `(1 : ℝ → ℝ≥0∞)` and apply the Mathlib lemma.
  have hone : (fun _ : ℝ => (1 : ℝ≥0∞)) = (1 : ℝ → ℝ≥0∞) := by
    funext _; rfl
  change (∫⁻ t, (Set.Ico a b).indicator (fun _ => (1 : ℝ≥0∞)) t
    ∂(scalarPVMMeasure E x)) = _
  rw [hone]
  exact lintegral_indicator_one hIco

#check @lintegral_indicator_scalarPVMMeasure

/-- **Finite simple-function integration for `scalarPVMMeasure`.**

A finite linear combination of indicator functions of half-open intervals
integrates termwise against `scalarPVMMeasure E x`:
$$\int_{\mathbb{R}} \sum_{k < n} c_k\, \mathbf{1}_{[a_k, a_{k+1})}(t)\, d\mu_x(t)
  = \sum_{k < n} c_k \cdot \mu_x([a_k, a_{k+1})).$$

This is the linearity step that extends the indicator base case
(`lintegral_indicator_scalarPVMMeasure`) to finite simple functions. The proof
is direct: apply `lintegral_finset_sum` to pull the sum outside the integral,
then `lintegral_const_mul` to pull each constant outside, then the indicator
base case on each term.

The hypothesis `h_mono : Monotone a` is not actually required for the proof
of this identity — it is kept in the signature to document the intended use
case of a monotone partition of `ℝ` into half-open intervals. -/
theorem lintegral_simpleFun_scalarPVMMeasure
    (E : ProjectionValuedMeasure H) (x : H) (n : ℕ)
    (a : ℕ → ℝ) (c : ℕ → ℝ≥0∞) (_h_mono : Monotone a) :
    (∫⁻ t, (Finset.range n).sum (fun k =>
      c k * Set.indicator (Set.Ico (a k) (a (k+1))) (fun _ => (1 : ℝ≥0∞)) t)
      ∂(scalarPVMMeasure E x)) =
    (Finset.range n).sum (fun k => c k * scalarPVMMeasure E x (Set.Ico (a k) (a (k+1)))) := by
  -- Step 1: Interchange ∫⁻ and the finite sum via `lintegral_finset_sum`.
  -- We need each summand `fun t => c k * indicator _ _ t` measurable.
  have hmeas : ∀ k ∈ Finset.range n,
      Measurable (fun t => c k * Set.indicator (Set.Ico (a k) (a (k+1)))
        (fun _ => (1 : ℝ≥0∞)) t) := by
    intro k _
    refine Measurable.const_mul ?_ (c k)
    exact (measurable_indicator_const_iff (1 : ℝ≥0∞)).mpr measurableSet_Ico
  rw [lintegral_finset_sum (Finset.range n) hmeas]
  -- Step 2: For each k, pull `c k` outside via `lintegral_const_mul`.
  refine Finset.sum_congr rfl (fun k _ => ?_)
  have hind_meas : Measurable fun t =>
      Set.indicator (Set.Ico (a k) (a (k+1))) (fun _ => (1 : ℝ≥0∞)) t :=
    (measurable_indicator_const_iff (1 : ℝ≥0∞)).mpr measurableSet_Ico
  rw [lintegral_const_mul (c k) hind_meas]
  -- Step 3: Apply the indicator base case.
  rw [lintegral_indicator_scalarPVMMeasure E x (a k) (a (k+1))]

#check @lintegral_simpleFun_scalarPVMMeasure

-- Sanity check: on the empty range, both sides are zero.
example (E : ProjectionValuedMeasure H) (x : H)
    (a : ℕ → ℝ) (c : ℕ → ℝ≥0∞) (h_mono : Monotone a) :
    (∫⁻ t, (Finset.range 0).sum (fun k =>
      c k * Set.indicator (Set.Ico (a k) (a (k+1))) (fun _ => (1 : ℝ≥0∞)) t)
      ∂(scalarPVMMeasure E x)) = 0 := by
  rw [lintegral_simpleFun_scalarPVMMeasure E x 0 a c h_mono]
  simp

/-- **Dyadic left endpoint at level n.**
For `n : ℕ` and `k : ℕ`, this is `((-n·2^n + k : ℤ) : ℝ) / 2^n`, the left endpoint
of the k-th level-n dyadic sub-interval of `[-n, n)`. -/
noncomputable def dyadicLeft (n : ℕ) (k : ℕ) : ℝ :=
  ((-(n : ℤ) * 2^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n

lemma dyadicLeft_succ (n k : ℕ) :
    dyadicLeft n (k + 1) =
      (((-(n : ℤ) * 2^n + (k : ℤ)) + 1 : ℤ) : ℝ) / (2 : ℝ)^n := by
  unfold dyadicLeft
  congr 1
  push_cast
  ring

lemma dyadicLeft_mono (n : ℕ) : Monotone (dyadicLeft n) := by
  intro i j hij
  unfold dyadicLeft
  have h2n : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
  rw [div_le_div_iff_of_pos_right h2n]
  have : ((-(n : ℤ) * 2^n + (i : ℤ) : ℤ) : ℝ) ≤ ((-(n : ℤ) * 2^n + (j : ℤ) : ℤ) : ℝ) := by
    exact_mod_cast by omega
  exact this

/-- **Truncated dyadic step function as `ℝ≥0∞`-valued indicator sum.**

Given `f : ℝ → ℝ` and a level `n : ℕ`, this is the value of the level-n dyadic step
approximation of `f`, truncated to the interval `[-n, n)`. On the k-th level-n
dyadic interval `[dyadicLeft n k, dyadicLeft n (k+1))`, the value is
`ENNReal.ofReal (f (dyadicLeft n k))`. Outside `[-n, n)`, the value is `0`.

Definitionally, this is the **finite sum over `Finset.range (2 · n · 2^n)`** of
scaled indicators. The disjointness of the level-n dyadic intervals ensures that
at each point `t`, at most one summand is nonzero, so the sum evaluates pointwise
to the step function. -/
noncomputable def stepFunTrunc (f : ℝ → ℝ) (n : ℕ) (t : ℝ) : ℝ≥0∞ :=
  (Finset.range (2 * n * 2^n)).sum (fun k =>
    ENNReal.ofReal (f (dyadicLeft n k)) *
      Set.indicator (Set.Ico (dyadicLeft n k) (dyadicLeft n (k+1)))
        (fun _ => (1 : ℝ≥0∞)) t)

/-- **Lintegral of the truncated dyadic step function against `scalarPVMMeasure`.**

The Lebesgue integral of `stepFunTrunc f n` (the level-n dyadic step approximation of
`f` truncated to `[-n, n)`) against the scalar PVM measure `scalarPVMMeasure E y`
equals the explicit weighted sum over level-n dyadic intervals:
$$\int_{\mathbb{R}} \mathrm{stepFunTrunc}(f, n)(t)\, d\mu_y(t)
  = \sum_{k < 2n \cdot 2^n}\ f(\ell_k)\ \mu_y([\ell_k, \ell_{k+1})),$$
where `ℓ_k = dyadicLeft n k = (-(n) * 2^n + k) / 2^n` is the left endpoint of
the k-th level-n dyadic interval.

This is the next concrete piece of the bridge between PhysProof's PVM integration
machinery (dyadic Riemann sums in `PVMIntegration.lean`) and Mathlib's Lebesgue
integration theory. It composes the base case `lintegral_indicator_scalarPVMMeasure`
via the linearity lemma `lintegral_simpleFun_scalarPVMMeasure` applied to the
dyadic partition with `c k = ENNReal.ofReal (f (dyadicLeft n k))` and `a = dyadicLeft n`.

## Reference
Reed & Simon Vol. I, Thm VII.2 — the spectral decomposition of a bounded operator
in terms of its PVM expresses all integrals in terms of the scalar measure
$\mu_y(S) = \|E(S)y\|^2$. -/
theorem lintegral_stepFun_eq_sum_scalarPVM
    (E : ProjectionValuedMeasure H) (y : H) (f : ℝ → ℝ) (n : ℕ) :
    (∫⁻ t, stepFunTrunc f n t ∂(scalarPVMMeasure E y)) =
    (Finset.range (2 * n * 2^n)).sum (fun k =>
      ENNReal.ofReal (f (dyadicLeft n k)) *
        scalarPVMMeasure E y (Set.Ico (dyadicLeft n k) (dyadicLeft n (k+1)))) := by
  -- Unfold `stepFunTrunc` and apply the linearity lemma directly: the shape matches
  -- `lintegral_simpleFun_scalarPVMMeasure` with
  --   `a = dyadicLeft n`  and  `c k = ENNReal.ofReal (f (dyadicLeft n k))`.
  unfold stepFunTrunc
  exact lintegral_simpleFun_scalarPVMMeasure E y (2 * n * 2^n)
    (dyadicLeft n) (fun k => ENNReal.ofReal (f (dyadicLeft n k))) (dyadicLeft_mono n)

#check @lintegral_stepFun_eq_sum_scalarPVM

end ProjectionValuedMeasure
end PhysProof
