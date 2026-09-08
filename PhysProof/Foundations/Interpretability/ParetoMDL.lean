/- @dashboard
id: pareto_mdl
label: Pareto MDL (simplicity is a scalarization)
phase: 10
difficulty: easy
blocks:
blockedBy: goodhart_divergence
witness_level: intended
domain: information_theory
desc: The order theory under AI Feynman 2.0's "Pareto-optimal symbolic regression", proved. Total description length `mdl` (complexity bits + inaccuracy bits) is strictly monotone for the product order on ℝ × ℝ, so every `mdl`-minimizer over any candidate set is Pareto-minimal — no candidate is both simpler and more accurate (`mdl_strictMono`, `mdl_minimizer_pareto`, `pareto_of_minimal`, `no_strict_dominator`) — and every finite nonempty candidate set has one (`mdl_minimizer_exists`). The same holds for every positive exchange rate λ between the two kinds of bits (`weighted_mdl_minimizer_pareto`): the λ-family sweeps the supported points of the frontier, the slide's convex corners (`IsScalarizationMinimizer`, `scalarization_minimizer_pareto`). The description-length primitives of §2 — log₂ n, log₂(1+|m|), log₊(x) = ½ log₂(1+x²), ε = 2⁻³⁰, and complexity + Σ log₊(rᵢ/ε) as a literal `mdl` value — are defined with their basic properties, and the slide's four-point kinetic-energy frontier is a `Finset` on which the `mdl`-minimizer is Einstein's formula and mv²/2 is Pareto-minimal (approximate pixel-read coordinates, flagged as such).
relevance: At 35:00 of the IPAM lecture Tegmark reads formulas off the convex corners of a Pareto frontier of complexity against inaccuracy. Simplicity there is not a second criterion bolted onto accuracy; it is one axis of a two-dimensional order, and choosing a formula is choosing how to collapse that order to a scalar. This module proves what the collapse can and cannot do: any monotone scalarization — MDL at any exchange rate — lands on the frontier and never on a dominated point, which is the positive half of the story whose negative half is `PhysProof.ProofEconomy.no_faithful_proxy_of_no_common_optimum` in Goodhart.lean (when goals diverge, no single scalar has a maximizer). Between them: a Pareto frontier can be swept by scalarizations, but not collapsed into one.
diffRationale: StrictMono of a linear form on ℝ × ℝ via Prod.lt_iff; Minimal / MinimalFor from Mathlib.Order.Minimal with minimal_of_strictMonoOn and Finset.exists_minimalFor; logb inequalities for log₊; norm_num case analysis on a four-element Finset. Zero sorrys, zero axioms.
ref: Udrescu, Tan, Feng, Neto, Wu & Tegmark, "AI Feynman 2.0", NeurIPS 2020, arXiv:2006.10782, §2 (description lengths) and Fig. 1 caption ("Convex corners reveal particularly useful formulas"); Rissanen, "Modeling by shortest data description", Automatica 14 (1978) 465–471; Tegmark, IPAM lecture 2026-09-01 (YouTube nRrt7AczYV4), 35:00
url: https://physproof.thisness.us/extractable-fraction
links:
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
  - Udrescu et al., AI Feynman 2.0 (NeurIPS 2020, arXiv:2006.10782) | https://arxiv.org/abs/2006.10782 | paper
  - Rissanen 1978, Modeling by shortest data description | https://doi.org/10.1016/0005-1098(78)90005-5 | paper
  - Tegmark, Neural network interpretability (IPAM 2026 lecture) | https://www.youtube.com/watch?v=nRrt7AczYV4 | paper
-/

/- NARRATIVE
The slide at 35:00 shows a Pareto frontier for the relativistic kinetic energy:
the trivial function 0 at the simple, inaccurate end; the classical mv²/2; the
curiosity mc²(1/cos(v/c) − 1); and Einstein's mc²(1/√(1−v²/c²) − 1) at the
complex, exact end. "Pareto-optimal", AI Feynman 2.0 says, means no candidate is
both simpler and more accurate; "convex corners reveal particularly useful
formulas". Simplicity, in that picture, is not a second criterion added to
accuracy — it is one axis of a two-dimensional order, and the choice of a
formula is the choice of how to collapse the order to a scalar.

THE SCALARIZATION. `mdl` is the paper's total description length, complexity
bits plus inaccuracy bits, and it is strictly monotone for the product order on
ℝ × ℝ (`mdl_strictMono`). Consequently every `mdl`-minimizer over any candidate
set is Pareto-minimal (`mdl_minimizer_pareto`): nothing in the set weakly
dominates it without being dominated back (`pareto_of_minimal`), and nothing
strictly dominates it (`no_strict_dominator`). Every finite nonempty candidate
set has an `mdl`-minimizer (`mdl_minimizer_exists`), hence a Pareto-minimal
point (`pareto_point_exists`). The same holds for every positive exchange rate
λ between the two kinds of bits (`weighted_mdl_minimizer_pareto`): the family of
scalarizations λ·complexity + inaccuracy sweeps the supported points of the
frontier — the convex corners of the slide, `IsScalarizationMinimizer` — and
never lands off it (`scalarization_minimizer_pareto`). MDL itself is the
exchange rate λ = 1 (`mdl_minimizer_isScalarizationMinimizer`).

THE BITS. The description-length primitives of §2 are here as definitions with
their basic properties: `dlNat` (log₂ n), `dlInt` (log₂(1+|m|)), `logPlus`
(½ log₂(1+x²)), `dlReal` (log₊(r/ε)) with the paper's ε = 2⁻³⁰ as `mdlEpsilon`,
and `fitDescriptionLength` (complexity + Σ log₊(rᵢ/ε) over the residuals),
which is definitionally an `mdl` value (`fitDescriptionLength_eq_mdl`).
`logPlus` is nonnegative, even, zero at zero, ½ at one, and monotone on [0, ∞);
`dlInt` is nonnegative, even, and zero at zero; the inaccuracy term is
nonnegative.

THE SLIDE. `kineticEnergyFrontier` carries the slide's four labelled points as
(complexity, inaccuracy) pairs read off at pixel resolution — approximate
readings, flagged as such in the docstring, not the paper's numbers. On those
readings the `mdl`-minimizer is Einstein's formula
(`kineticEnergyFrontier_mdl_minimizer`), and both the classical mv²/2
(`kineticEnergyFrontier_classical_pareto`) and the zero function are
Pareto-minimal.

THE OTHER HALF. `PhysProof.ProofEconomy.no_faithful_proxy_of_no_common_optimum`
(Foundations/ProofEconomy/Goodhart.lean; not imported) is the negative
statement this module brackets: when a family of goals has no common maximizer,
no scalar metric faithful to all of them attains a maximum. Here the goals are
two — simplicity and accuracy — and they genuinely conflict. What makes MDL
work is not that it reconciles them but that it is monotone in both, so it can
never be fooled into a dominated point. What it cannot do is pick out an
unsupported Pareto point: a frontier point sitting in a concave dent is minimal
for no λ, and no theorem here says otherwise — the converse of
`scalarization_minimizer_pareto` is false in general and is not claimed.

Honest scope: the order theory is proved; the arithmetic on the slide's numbers
is proved for the numbers as read; the claim that any symbolic-regression run
found the right formula is not made; and the description-length primitives are
stated as the paper states them, not derived from a coding theorem.
-/

/- PLAIN
Think of packing for a trip where every gram costs money. A formula's weight is
how many bits it takes to write down (its complexity); the weight of using it is
how many bits you still need to describe the data it gets wrong (its
inaccuracy). Minimum description length says: pay the sum. This file proves that
whoever pays the least total can never be beaten on both counts at once — no
rival formula is both shorter *and* more accurate — and that this stays true for
any positive exchange rate between the two kinds of bits. In the language of the
slide: each convex corner of the frontier is where some exchange rate makes the
total smallest, and the total-smallest point always sits on the frontier. The
reverse is deliberately not claimed: a point on the frontier need not be a
corner.
confidence: 85
breaks: the packing picture makes the frontier sound like a smooth curve every point of which some exchange rate would pick; a frontier point can sit in a concave dent that no exchange rate ever selects, and the theorem here runs only one way. The slide's four coordinates are pixel readings, not the paper's numbers, and "bits" for a real-valued residual is a convention (log₊ at a fixed precision), not a coding theorem.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="70" x2="74" y2="70" stroke="var(--text2)"/>
  <line x1="10" y1="70" x2="10" y2="8" stroke="var(--text2)"/>
  <polyline points="12,14 30,14 30,34 46,34 46,52 66,52 66,64" stroke="var(--text2)" stroke-width="1.8"/>
  <circle cx="12" cy="14" r="2.6" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="30" cy="34" r="2.6" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="46" cy="52" r="2.6" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="66" cy="64" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="44" y1="42" x2="78" y2="76" stroke="var(--amber)" stroke-width="2" stroke-dasharray="4 2"/>
  <circle cx="56" cy="28" r="2.4" stroke="var(--red)"/>
  <text x="14" y="78" font-size="7" fill="var(--text3)" stroke="none">bits</text>
</svg>
-/

/- REFERENCES
PAPER: Udrescu, Tan, Feng, Neto, Wu & Tegmark, "AI Feynman 2.0: Pareto-optimal symbolic regression exploiting graph modularity", NeurIPS 2020
  url: https://arxiv.org/abs/2006.10782
  doi: 10.48550/arXiv.2006.10782
  "§2 defines the description lengths: a natural number n costs log₂ n bits, an integer m costs log₂(1+|m|), a real r costs log₊(r/ε) with log₊(x) = ½ log₂(1+x²) and ε = 2⁻³⁰; a fit's total description length is its complexity plus the bits needed to describe its residuals. Pareto-optimal means no function is both simpler and more accurate. Fig. 1 caption: 'Convex corners reveal particularly useful formulas, in this case Einstein's formula and the classical approximation mv²/2.'"

PAPER: Rissanen, "Modeling by shortest data description", Automatica 14 (1978) 465–471
  url: https://doi.org/10.1016/0005-1098(78)90005-5
  doi: 10.1016/0005-1098(78)90005-5
  "The minimum-description-length principle: choose the model that minimizes the total code length of model plus data-given-model. AI Feynman 2.0's complexity + inaccuracy is this sum; `mdl` here is the sum as a function of the pair."

PAPER: Tegmark, "Neural network interpretability: symmetry, geometry and formal verification", IPAM lecture, recorded 2026-09-01
  url: https://www.youtube.com/watch?v=nRrt7AczYV4
  "At 35:00 the kinetic-energy Pareto frontier is shown with the points 0, mv²/2, mc²(1/cos(v/c) − 1) and mc²(1/√(1−v²/c²) − 1), and formulas are read off its convex corners. `kineticEnergyFrontier` encodes the four points at pixel-read resolution."
-/

import Mathlib.Order.Minimal
import Mathlib.Order.Preorder.Finite
import Mathlib.Data.Real.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Interpretability.ParetoMDL

Pareto-optimal symbolic regression as order theory: minimum description length
is a monotone scalarization of the (complexity, inaccuracy) order, so its
minimizers are Pareto-minimal. Companion paper: *The Extractable Fraction,
Compiled* (`Papers/extractable-fraction/`), reading Tegmark's IPAM 2026 lecture.

## Main definitions

- `mdl`                       : total description length, `q.1 + q.2`
- `IsScalarizationMinimizer`  : minimizes `λ·complexity + inaccuracy` for some `λ > 0`
- `dlNat`, `dlInt`, `logPlus`, `dlReal`, `mdlEpsilon`, `fitDescriptionLength` : the §2 primitives
- `kineticEnergyFrontier`     : the slide's four points, at pixel-read resolution

## Main results

| Theorem | Reading |
|---|---|
| `mdl_strictMono` | `mdl` is strictly monotone for the product order |
| `mdl_minimizer_pareto` | every `mdl`-minimizer is Pareto-minimal |
| `mdl_minimizer_exists` | every finite nonempty candidate set has one |
| `weighted_mdl_minimizer_pareto` | …and so for every exchange rate `λ > 0` |
| `scalarization_minimizer_pareto` | supported points (convex corners) lie on the frontier |
| `pareto_of_minimal`, `no_strict_dominator` | what "Pareto-minimal" unfolds to |
| `kineticEnergyFrontier_mdl_minimizer` | on the slide's numbers, MDL picks Einstein's formula |
| `kineticEnergyFrontier_classical_pareto` | …and mv²/2 is on the frontier |

## Cross-reference

`PhysProof.ProofEconomy.no_faithful_proxy_of_no_common_optimum`
(`Foundations/ProofEconomy/Goodhart.lean`, not imported) is the negative half:
when goals diverge, no faithful scalar metric attains a maximum. The positive
half here: a monotone scalarization always lands on the frontier. Together they
say what a Pareto frontier can be collapsed into (a sweep) and cannot (a point).
-/

namespace PhysProof.Interpretability

/-! ## The scalarization -/

/-- **Total description length** of a candidate fit, in bits: complexity bits
    (`q.1`) plus inaccuracy bits (`q.2`). AI Feynman 2.0 (arXiv:2006.10782, §2)
    ranks candidate formulas by this sum; Rissanen's MDL principle is the same sum
    with the two terms read as model cost and data-given-model cost. -/
def mdl (q : ℝ × ℝ) : ℝ := q.1 + q.2

/-- `mdl` is strictly monotone for the product order on `ℝ × ℝ`: if `x < y`
    (weakly dominated in both coordinates, strictly in one) then `mdl x < mdl y`.
    This single fact is why MDL minimization respects Pareto optimality. -/
theorem mdl_strictMono : StrictMono mdl := by
  intro x y h
  dsimp only [mdl]
  rcases Prod.lt_iff.mp h with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · exact add_lt_add_of_lt_of_le h1 h2
  · exact add_lt_add_of_le_of_lt h1 h2

/-- Predicate form: an `mdl`-minimizer for any predicate `P` on candidates is
    `Minimal P` — the `Set`-membership form `mdl_minimizer_pareto` is the special
    case `P = (· ∈ S)`, and `Finset` membership is another. -/
theorem minimalFor_mdl_minimal (P : ℝ × ℝ → Prop) (x : ℝ × ℝ) (h : MinimalFor P mdl x) :
    Minimal P x :=
  MinimalFor.minimal_of_strictMonoOn (mdl_strictMono.strictMonoOn _) h

/-- **Every MDL minimizer is Pareto-optimal.** If `x` minimizes `mdl` over the
    candidate set `S`, then no candidate in `S` is both simpler and more accurate
    than `x` — `x` is `Minimal (· ∈ S)` for the product order. This is the
    "Pareto-optimal" of the title of arXiv:2006.10782, derived from the strict
    monotonicity of the scalarization. -/
theorem mdl_minimizer_pareto (S : Set (ℝ × ℝ)) (x : ℝ × ℝ) (h : MinimalFor (· ∈ S) mdl x) :
    Minimal (· ∈ S) x :=
  minimalFor_mdl_minimal _ x h

/-- **An MDL minimizer exists** for every finite nonempty candidate set — a
    symbolic-regression search over finitely many candidate formulas always has a
    best total description length. -/
theorem mdl_minimizer_exists (s : Finset (ℝ × ℝ)) (hs : s.Nonempty) :
    ∃ x, MinimalFor (· ∈ s) mdl x :=
  Finset.exists_minimalFor mdl s hs

/-- **A Pareto-optimal candidate exists** for every finite nonempty candidate set:
    take an `mdl`-minimizer (`mdl_minimizer_exists`) and apply
    `minimalFor_mdl_minimal`. -/
theorem pareto_point_exists (s : Finset (ℝ × ℝ)) (hs : s.Nonempty) :
    ∃ x, Minimal (· ∈ s) x := by
  obtain ⟨x, hx⟩ := mdl_minimizer_exists s hs
  exact ⟨x, minimalFor_mdl_minimal _ x hx⟩

/-- **Weighted version: every exchange rate lands on the frontier.** For every
    `λ > 0`, a minimizer of `λ·complexity + inaccuracy` over `S` is Pareto-minimal.
    The scalarization `mdl` is the case `λ = 1`; the family over all `λ` is what
    sweeps out the convex corners of the slide at 35:00. -/
theorem weighted_mdl_minimizer_pareto (lam : ℝ) (hl : 0 < lam) (S : Set (ℝ × ℝ)) (x : ℝ × ℝ)
    (h : MinimalFor (· ∈ S) (fun q => lam * q.1 + q.2) x) : Minimal (· ∈ S) x := by
  have hsm : StrictMono (fun q : ℝ × ℝ => lam * q.1 + q.2) := by
    intro a b hab
    dsimp only
    rcases Prod.lt_iff.mp hab with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · exact add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left h1 hl) h2
    · exact add_lt_add_of_le_of_lt (mul_le_mul_of_nonneg_left h1 hl.le) h2
  exact MinimalFor.minimal_of_strictMonoOn (hsm.strictMonoOn _) h

/-- A **supported** Pareto point: one that minimizes some positive-rate
    scalarization `λ·complexity + inaccuracy` over `S`. This is the formal
    counterpart of a "convex corner" in the Fig. 1 caption of arXiv:2006.10782 —
    the frontier points a line of slope `−λ` can touch from below. -/
def IsScalarizationMinimizer (S : Set (ℝ × ℝ)) (x : ℝ × ℝ) : Prop :=
  ∃ lam : ℝ, 0 < lam ∧ MinimalFor (· ∈ S) (fun q => lam * q.1 + q.2) x

/-- **Convex corners lie on the frontier.** Every supported point is
    Pareto-minimal. The converse — every Pareto-minimal point is supported — is
    FALSE for non-convex frontiers (a point in a concave dent is minimal for no
    `λ`) and is not claimed here. -/
theorem scalarization_minimizer_pareto (S : Set (ℝ × ℝ)) (x : ℝ × ℝ)
    (h : IsScalarizationMinimizer S x) : Minimal (· ∈ S) x := by
  obtain ⟨lam, hl, hmin⟩ := h
  exact weighted_mdl_minimizer_pareto lam hl S x hmin

/-- MDL is the exchange rate `λ = 1`: an `mdl`-minimizer is a supported point. -/
theorem mdl_minimizer_isScalarizationMinimizer (S : Set (ℝ × ℝ)) (x : ℝ × ℝ)
    (h : MinimalFor (· ∈ S) mdl x) : IsScalarizationMinimizer S x :=
  ⟨1, one_pos, by
    rw [show (fun q : ℝ × ℝ => (1 : ℝ) * q.1 + q.2) = mdl from funext fun q => by simp [mdl]]
    exact h⟩

/-! ## What "Pareto-minimal" unfolds to -/

/-- `Minimal` unfolds to Pareto minimality: if `y ∈ S` weakly dominates a minimal
    `x` in both coordinates, then `x` weakly dominates `y` back — the two are
    tied, not ordered. -/
theorem pareto_of_minimal (S : Set (ℝ × ℝ)) (x : ℝ × ℝ) (h : Minimal (· ∈ S) x) (y : ℝ × ℝ)
    (hy : y ∈ S) (h1 : y.1 ≤ x.1) (h2 : y.2 ≤ x.2) : x.1 ≤ y.1 ∧ x.2 ≤ y.2 :=
  Prod.le_def.mp (h.2 hy (Prod.le_def.mpr ⟨h1, h2⟩))

/-- **No candidate is both simpler and more accurate**, in the paper's words:
    nothing in `S` strictly dominates a minimal point — neither strictly simpler
    and at least as accurate, nor at least as simple and strictly more accurate. -/
theorem no_strict_dominator (S : Set (ℝ × ℝ)) (x y : ℝ × ℝ) (h : Minimal (· ∈ S) x)
    (hy : y ∈ S) : ¬ (y.1 < x.1 ∧ y.2 ≤ x.2 ∨ y.1 ≤ x.1 ∧ y.2 < x.2) :=
  fun hdom => h.not_lt hy (Prod.lt_iff.mpr hdom)

/-! ## Description lengths (arXiv:2006.10782, §2) -/

/-- Description length of a natural number: `log₂ n` bits (arXiv:2006.10782, §2). -/
noncomputable def dlNat (n : ℕ) : ℝ := Real.logb 2 n

/-- Description length of an integer: `log₂(1 + |m|)` bits (arXiv:2006.10782, §2). -/
noncomputable def dlInt (m : ℤ) : ℝ := Real.logb 2 (1 + |(m : ℝ)|)

/-- The paper's `log₊(x) = ½ log₂(1 + x²)`: a smooth, even, nonnegative surrogate
    for `log₂ |x|` that is finite at zero (arXiv:2006.10782, §2). -/
noncomputable def logPlus (x : ℝ) : ℝ := (1 / 2) * Real.logb 2 (1 + x ^ 2)

/-- The paper's precision floor `ε = 2⁻³⁰` (arXiv:2006.10782, §2). -/
noncomputable def mdlEpsilon : ℝ := (2 : ℝ) ^ (-30 : ℤ)

/-- Description length of a real number at precision `ε`: `log₊(r / ε)` bits
    (arXiv:2006.10782, §2). -/
noncomputable def dlReal (ε r : ℝ) : ℝ := logPlus (r / ε)

/-- **Total description length of a fit**: the complexity of the formula plus
    the bits needed to describe its residuals, `Σᵢ log₊(rᵢ / ε)`
    (arXiv:2006.10782, §2). -/
noncomputable def fitDescriptionLength (complexity ε : ℝ) (residuals : List ℝ) : ℝ :=
  complexity + (residuals.map (dlReal ε)).sum

/-- A fit's total description length is literally an `mdl` value of the pair
    (complexity, inaccuracy): the paper's ranking criterion is the scalarization
    studied above. -/
theorem fitDescriptionLength_eq_mdl (complexity ε : ℝ) (residuals : List ℝ) :
    fitDescriptionLength complexity ε residuals =
      mdl (complexity, (residuals.map (dlReal ε)).sum) := rfl

/-- `log₊` is nonnegative: `1 + x² ≥ 1` and `log₂` is nonnegative on `[1, ∞)`. -/
theorem logPlus_nonneg (x : ℝ) : 0 ≤ logPlus x := by
  unfold logPlus
  exact mul_nonneg (by norm_num) (Real.logb_nonneg one_lt_two (by nlinarith [sq_nonneg x]))

/-- `log₊ 0 = 0`: a zero residual costs nothing. -/
theorem logPlus_zero : logPlus 0 = 0 := by simp [logPlus]

/-- `log₊` is even: the sign of a residual is free. -/
theorem logPlus_neg (x : ℝ) : logPlus (-x) = logPlus x := by
  unfold logPlus
  rw [neg_sq]

/-- `log₊ 1 = ½`: half a bit at unit residual (`log₂ 2 = 1`). -/
theorem logPlus_one : logPlus 1 = 1 / 2 := by
  unfold logPlus
  rw [one_pow, show (1 : ℝ) + 1 = 2 by norm_num, Real.logb_self_eq_one one_lt_two, mul_one]

/-- `log₊` is monotone on `[0, ∞)`: larger residuals cost more bits. -/
theorem logPlus_monotoneOn : MonotoneOn logPlus (Set.Ici 0) := by
  intro a ha b _ hab
  have ha' : (0 : ℝ) ≤ a := ha
  unfold logPlus
  refine mul_le_mul_of_nonneg_left ?_ (by norm_num)
  rw [Real.logb_le_logb one_lt_two (by positivity) (by positivity)]
  have := pow_le_pow_left₀ ha' hab 2
  linarith

/-- Real description lengths are nonnegative. -/
theorem dlReal_nonneg (ε r : ℝ) : 0 ≤ dlReal ε r := logPlus_nonneg _

/-- Real description lengths are even in the residual. -/
theorem dlReal_neg (ε r : ℝ) : dlReal ε (-r) = dlReal ε r := by
  unfold dlReal
  rw [neg_div, logPlus_neg]

/-- The inaccuracy term of a fit is nonnegative: a sum of nonnegative bit costs. -/
theorem inaccuracy_nonneg (ε : ℝ) : ∀ residuals : List ℝ, 0 ≤ (residuals.map (dlReal ε)).sum
  | [] => by simp
  | r :: rs => by
      rw [List.map_cons, List.sum_cons]
      exact add_nonneg (dlReal_nonneg ε r) (inaccuracy_nonneg ε rs)

/-- `dlInt 0 = 0`: the integer zero is free. -/
theorem dlInt_zero : dlInt 0 = 0 := by simp [dlInt]

/-- Integer description lengths are nonnegative. -/
theorem dlInt_nonneg (m : ℤ) : 0 ≤ dlInt m := by
  unfold dlInt
  exact Real.logb_nonneg one_lt_two (by linarith [abs_nonneg (m : ℝ)])

/-- Integer description lengths are even. -/
theorem dlInt_neg (m : ℤ) : dlInt (-m) = dlInt m := by simp [dlInt]

/-- `dlNat 1 = 0`: the natural number one is free. -/
theorem dlNat_one : dlNat 1 = 0 := by simp [dlNat]

/-- `dlNat 2 = 1`: one bit. -/
theorem dlNat_two : dlNat 2 = 1 := by
  unfold dlNat
  rw [Nat.cast_ofNat]
  exact Real.logb_self_eq_one one_lt_two

/-- The precision floor is positive. -/
theorem mdlEpsilon_pos : 0 < mdlEpsilon := by
  unfold mdlEpsilon
  positivity

/-! ## The slide at 35:00 -/

/-- **The kinetic-energy frontier of the slide at 35:00** (AI Feynman 2.0, Fig. 1),
    as (complexity bits, inaccuracy bits) pairs for the four labelled candidates:
    the zero function `(0, 30)`, the classical `mv²/2` at `(15, 22)`, the
    curiosity `mc²(1/cos(v/c) − 1)` at `(27, 43/2)`, and Einstein's
    `mc²(1/√(1−v²/c²) − 1)` at `(27, 0)`.

    **These coordinates are approximate.** They were read off the projected
    slide at pixel resolution and are NOT the paper's numbers. In particular the
    two rightmost points share an abscissa at this resolution (the slide places
    the cos-formula slightly to the left of Einstein's), and the ordinate of the
    `mv²/2` point is the least reliable of the four. The theorems below use only
    what survives the reading: the sums, for the `mdl`-minimizer, and the
    coordinatewise comparisons, for Pareto-minimality of the `mv²/2` and zero
    points. Nothing below asserts anything about the cos-formula point. -/
noncomputable def kineticEnergyFrontier : Finset (ℝ × ℝ) :=
  {(0, 30), (15, 22), (27, 43 / 2), (27, 0)}

/-- On the slide's numbers as read, the `mdl`-minimizer is Einstein's formula:
    total description length `27`, against `30` for the zero function, `37` for
    `mv²/2`, and `48.5` for the cos-formula. -/
theorem kineticEnergyFrontier_mdl_minimizer :
    MinimalFor (· ∈ kineticEnergyFrontier) mdl (27, 0) := by
  refine ⟨by simp [kineticEnergyFrontier], ?_⟩
  intro y hy
  simp only [kineticEnergyFrontier, Finset.mem_insert, Finset.mem_singleton] at hy
  rcases hy with rfl | rfl | rfl | rfl <;> norm_num [mdl]

/-- On the slide's numbers as read, the classical `mv²/2` is Pareto-minimal: no
    other labelled candidate is at least as simple AND at least as accurate. -/
theorem kineticEnergyFrontier_classical_pareto :
    Minimal (· ∈ kineticEnergyFrontier) (15, 22) := by
  refine ⟨by simp [kineticEnergyFrontier], ?_⟩
  intro y hy
  simp only [kineticEnergyFrontier, Finset.mem_insert, Finset.mem_singleton] at hy
  rcases hy with rfl | rfl | rfl | rfl <;> norm_num [Prod.le_def]

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (mdl_strictMono)
#check (mdl_minimizer_pareto)
#check (mdl_minimizer_exists)
#check (weighted_mdl_minimizer_pareto)
#check (scalarization_minimizer_pareto)
#check (pareto_of_minimal)
#check (no_strict_dominator)
#check (fitDescriptionLength_eq_mdl)
#check (logPlus_monotoneOn)
#check (kineticEnergyFrontier_mdl_minimizer)
#check (kineticEnergyFrontier_classical_pareto)

/-- The four totals on the slide's numbers. -/
example : mdl (0, 30) = 30 ∧ mdl (15, 22) = 37 ∧ mdl (27, 43 / 2) = 97 / 2 ∧ mdl (27, 0) = 27 := by
  norm_num [mdl]

/-- Einstein's formula is therefore Pareto-minimal too, through the general theorem. -/
example : Minimal (· ∈ kineticEnergyFrontier) (27, 0) :=
  minimalFor_mdl_minimal _ _ kineticEnergyFrontier_mdl_minimizer

/-- Nothing is simpler than the zero function: it is on the frontier as well. -/
example : Minimal (· ∈ kineticEnergyFrontier) (0, 30) := by
  refine ⟨by simp [kineticEnergyFrontier], ?_⟩
  intro y hy
  simp only [kineticEnergyFrontier, Finset.mem_insert, Finset.mem_singleton] at hy
  rcases hy with rfl | rfl | rfl | rfl <;> norm_num [Prod.le_def]

/-- Existence on the slide's set, through the general theorem. -/
example : ∃ x, Minimal (· ∈ kineticEnergyFrontier) x :=
  pareto_point_exists _ ⟨(27, 0), by simp [kineticEnergyFrontier]⟩

/-- `no_strict_dominator` on the slide: the zero function does not strictly
    dominate `mv²/2` (it is simpler but less accurate). -/
example : ¬ ((0 : ℝ) < 15 ∧ (30 : ℝ) ≤ 22 ∨ (0 : ℝ) ≤ 15 ∧ (30 : ℝ) < 22) :=
  no_strict_dominator (kineticEnergyFrontier : Set (ℝ × ℝ)) (15, 22) (0, 30)
    kineticEnergyFrontier_classical_pareto (by simp [kineticEnergyFrontier])

/-- A strictly monotone scalarization is not a coincidence of `λ = 1`: the same
    conclusion for `λ = 3`. -/
example (S : Set (ℝ × ℝ)) (x : ℝ × ℝ) (h : MinimalFor (· ∈ S) (fun q => 3 * q.1 + q.2) x) :
    Minimal (· ∈ S) x :=
  weighted_mdl_minimizer_pareto 3 (by norm_num) S x h

/-- Description-length sanity: `dlNat 2 = 1`, `logPlus 1 = ½`, and signs are free. -/
example : dlNat 2 = 1 ∧ logPlus 1 = 1 / 2 ∧ dlReal 1 (-3) = dlReal 1 3 :=
  ⟨dlNat_two, logPlus_one, dlReal_neg 1 3⟩

end PhysProof.Interpretability

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Interpretability
assert_no_sorry mdl_strictMono
assert_no_sorry minimalFor_mdl_minimal
assert_no_sorry mdl_minimizer_pareto
assert_no_sorry mdl_minimizer_exists
assert_no_sorry pareto_point_exists
assert_no_sorry weighted_mdl_minimizer_pareto
assert_no_sorry scalarization_minimizer_pareto
assert_no_sorry mdl_minimizer_isScalarizationMinimizer
assert_no_sorry pareto_of_minimal
assert_no_sorry no_strict_dominator
assert_no_sorry fitDescriptionLength_eq_mdl
assert_no_sorry logPlus_nonneg
assert_no_sorry logPlus_neg
assert_no_sorry logPlus_monotoneOn
assert_no_sorry inaccuracy_nonneg
assert_no_sorry dlInt_nonneg
assert_no_sorry kineticEnergyFrontier_mdl_minimizer
assert_no_sorry kineticEnergyFrontier_classical_pareto
assert_pure_kernel mdl_strictMono
assert_pure_kernel minimalFor_mdl_minimal
assert_pure_kernel mdl_minimizer_pareto
assert_pure_kernel mdl_minimizer_exists
assert_pure_kernel pareto_point_exists
assert_pure_kernel weighted_mdl_minimizer_pareto
assert_pure_kernel scalarization_minimizer_pareto
assert_pure_kernel mdl_minimizer_isScalarizationMinimizer
assert_pure_kernel pareto_of_minimal
assert_pure_kernel no_strict_dominator
assert_pure_kernel fitDescriptionLength_eq_mdl
assert_pure_kernel logPlus_nonneg
assert_pure_kernel logPlus_neg
assert_pure_kernel logPlus_monotoneOn
assert_pure_kernel inaccuracy_nonneg
assert_pure_kernel dlInt_nonneg
assert_pure_kernel kineticEnergyFrontier_mdl_minimizer
assert_pure_kernel kineticEnergyFrontier_classical_pareto
end PhysProof.Interpretability
-- ============================================================
