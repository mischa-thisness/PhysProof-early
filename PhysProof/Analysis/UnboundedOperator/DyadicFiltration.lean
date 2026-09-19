/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The dyadic filtration and the cell-averaged sampling rule (road-001 U3a, scalar grade, s905)

The scalar half of road-001 U3a — the "cell-averaged rule" that session 903's
W2 analysis predicted would survive where the one-point sampling rules die —
made a theorem, together with the scalar-grade kills of the midpoint and
offset-α rules that the same analysis predicted and had not yet tested.

**The setting.** `dyadicLevel n t = ⌊t · 2ⁿ⌋` indexes the level-`n` dyadic cell
`[j / 2ⁿ, (j + 1) / 2ⁿ)` that owns `t`; `dyadicSigma n` is the σ-algebra those
cells generate (the comap of `⊤` on `ℤ` along `dyadicLevel n`); the cells refine
as `n` grows, so `dyadicSigma` is a `Filtration ℕ` on `ℝ` (`dyadicFiltration`).
Let `μ` be any finite Borel measure on `ℝ` and `g : ℝ → ℝ` bounded and
measurable.

**What is proved (all sorry-free, all pure-kernel).**

* `iSup_dyadicSigma` — the dyadic σ-algebras exhaust the Borel σ-algebra:
  `⨆ n, dyadicSigma n = Borel(ℝ)`. This is the one fact Mathlib's martingale
  library does not supply and the whole module turns on it: `Iio a` is the
  countable union over `n` of `{t | ⌊t 2ⁿ⌋ < ⌊a 2ⁿ⌋}`, each of which is a
  level-`n` cylinder set.
* `condExp_dyadic_tendsto_ae` — Lévy's upward theorem on the dyadic
  filtration, exported on its own: `μ[g | 𝒟ₙ] → g` μ-a.e. for integrable
  measurable `g` and finite `μ` (`Integrable.tendsto_ae_condExp`,
  Ying–Degenne, once the σ-algebras exhaust). Exported because the
  operator-level unit needs the a.e. form against a dominating measure, not
  the `L²`-against-the-same-`μ` form (see "What is NOT proved").
* `condExp_dyadic_tendsto_sq` — the **L²(μ) convergence of the cell-averaged
  rule**: `∫ (μ[g | 𝒟ₙ] − g)² dμ → 0`. The a.e. convergence above, lifted:
  the conditional expectations inherit the bound
  `C` on `g` (`ae_bdd_condExp_of_ae_bdd`), so dominated convergence with the
  constant bound `(2C)²` — integrable because `μ` is finite — lifts a.e.
  convergence to L².
* `cellAvg_ae_eq_condExp` — the conditional expectation on `𝒟ₙ` **is** the
  explicit cell average `(∫_{cell} g dμ) / μ(cell)` (and `0` on a `μ`-null
  cell), μ-a.e. Proved from the characterising property
  (`ae_eq_condExp_of_forall_setIntegral_eq`): every `𝒟ₙ`-measurable set is a
  countable disjoint union of cells, both set integrals split cell by cell,
  and on each cell the average integrates to what `g` integrates to.
* `dyadicCondExpC_tendsto_sq` and `cellAvgC_tendsto_sq` — the complex-valued
  forms the operator-level unit starts from, real and imaginary parts averaged
  separately, with `‖a + i b − z‖² = (a − Re z)² + (b − Im z)²` gluing the two
  real statements.
* `offsetSample_dirac_zero_not_tendsto_sq` and
  `midpointSample_dirac_zero_not_tendsto_sq` — the **scalar-grade kills of
  the one-point rules**, session 903's two predictions kernel-checked: for
  every offset `α ≠ 0` (midpoint `α = 1/2` included) there is a bounded
  measurable `g` (the indicator of `{0}`) such that against the finite
  measure `Measure.dirac 0` the offset-`α` readings never converge to `g` in
  `L²` — the rule reads at `α / 2ⁿ ≠ 0` at every level while `g 0 = 1`.
  `dyadicOffsetPoint_half` records the s903 observation that a midpoint at
  level `n` is a left endpoint at level `n + 1`.

Together: for `μ = ⟨x, E(·) x⟩` the scalar spectral measure of a vector, the
cell-averaged dyadic approximant of a bounded measurable symbol converges to
the symbol in `L²(μ)`. This is the rule that "reads the mass where it sits".
The one-point-per-cell rules do not, but the two halves of that claim stand
at different grades and the distinction matters. The *left-endpoint* rule
(`stepApprox`) is refuted at the **operator** level in `PVMIntegration.lean`
(section `WeightedStepFunRefutation`: the s800 countermodel — a Dirac at `1/3`
plus an indicator hot on every other truncation of `1/3` — sharpened to the
honest primitive in s900, `stepApprox_convergence_refuted`, and to truncations
in s901, `stepApprox_convergence_at_truncations_refuted`). The *midpoint* and
*offset-α* rules, which session 903 predicted would share the exposure, are
killed **here, at the scalar grade** and by a different countermodel — a Dirac
at `0` against the indicator of `{0}` (`offsetSample_dirac_zero_not_tendsto_sq`,
`midpointSample_dirac_zero_not_tendsto_sq`), and at the **operator** level, in
the same hypothesis form as `stepApprox_convergence_refuted`, in the companion
`DyadicAveragedSampling.lean` (same session: `offsetApprox_convergence_refuted`,
`midpointApprox_convergence_refuted`, and `lebesgueAvgApprox_convergence_refuted`
for Lebesgue cell-averaging). Averaging over the
cell that owns the point has no such exposure, and the theorem holds for
*every* finite measure — so it also answers session 903's open question about
a Dirac mass sitting exactly on a dyadic endpoint at every level (`example`
after `condExp_dyadic_tendsto_sq`, instantiated at `Measure.dirac 0`, the same
measure that kills every offset rule).

**What is NOT proved here.** This is the scalar grade only. The `H`-level
operator — the PVM integral of the cell-averaged approximant, its linearity,
and the per-vector strong convergence that would let it supply the `hconv`
hypothesis of the honest primitive `pvmIntegralOp` — is the next unit.
`pvmIntegralOp`'s `hconv` is the per-vector strong convergence of the
*left-endpoint* operators `stepApprox E f n`, which is false in general
(`stepApprox_convergence_refuted`); nothing in this file touches that
definition, its hypothesis, or its consumers. Whether the cell-averaged rule
*can* replace `stepApprox` inside that primitive is the operator-level unit's
question, and two cautions for it are visible from the statements here.
First, every theorem above averages and measures error against the *same*
`μ`: at `μ_x = ⟨x, E(·)x⟩` the weights `cellAvgOf μ_x g n j` are ratios of two
quadratic forms in `x`, so `x ↦ Σ_j cellAvgOf μ_x g n j • E(cell_j) x` is not
linear in `x` and is not a sequence of continuous linear maps. Linearity has
to come from polarization, or from averaging against one dominating scalar
measure `ν` with every `μ_x ≪ ν` and pushing the error into `L²(μ_x)` by
`condExp_dyadic_tendsto_ae` at `ν` plus dominated convergence — which is why
the a.e. statement is exported on its own. Lebesgue measure is not such a `ν`
for a PVM with a point mass (a Dirac PVM has every `μ_x` singular to it); a
scalar-type spectral measure of `E`, `⟨x₀, E(·)x₀⟩` for a separating vector
`x₀`, is — and building it is that unit's business, not this one's. Second,
the kills of the midpoint and offset-α rules in this file are scalar-grade
counterexamples to the `L²(μ)` convergence claim; their operator-level
analogues of `stepApprox_convergence_refuted` live in the companion
`DyadicAveragedSampling.lean`, and the operator that needs no sampling rule at
all — the Reed–Simon form `∫ f dμ_{x,y}` represented by Riesz — is `offDiagOp`
in `OffDiagOperator.lean` (both same session).

Charter Layer 1 — unbounded-operator spectral theory, in-house QFT
construction (Yang-Mills charter §1). No axiom introduced, no sorry; every
public declaration pinned pure-kernel below.

## References

* K. Ying and R. Degenne, *A Formalization of Doob's Martingale Convergence
  Theorems in mathlib*, arXiv:2212.05578 (2022) — Lévy's upward theorem as
  `MeasureTheory.Integrable.tendsto_ae_condExp`
  (`Mathlib/Probability/Martingale/Convergence.lean`).
* J. L. Doob, *Stochastic Processes*, Wiley (1953), Ch. VII — the martingale
  convergence theorem behind the upward theorem.
* Reed & Simon, *Methods of Modern Mathematical Physics I*, Thm VII.2 — the
  spectral measure `⟨x, E(·)x⟩` the scalar statement is written against.
* `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean`, section
  `WeightedStepFunRefutation` — the s800/s900/s901 operator-level refutations
  of *left-endpoint* dyadic sampling (`stepApprox`) that this rule is built
  to escape.
* `JOURNAL/session-903.md` — the W2 analysis that predicted the midpoint and
  offset-α kills (proved here at the scalar grade) and the cell-averaged
  rule's survival.
-/

/- @dashboard
id: dyadic_filtration
label: Dyadic filtration and the cell-averaged rule (DyadicFiltration)
phase: 1
difficulty: hard
blocks:
blockedBy:
desc: The scalar half of road-001 U3a. Builds the dyadic filtration on the real line (sigma-algebras generated by the level-n dyadic cells), proves it exhausts the Borel sigma-algebra, and proves that for any finite Borel measure and any bounded measurable symbol the conditional expectation on the level-n dyadic sigma-algebra converges to the symbol in L^2 — via Mathlib's Levy upward theorem plus dominated convergence. Identifies that conditional expectation with the explicit cell average (integral over the owning cell divided by its measure) almost everywhere, and packages both statements in the complex-valued form the operator-level unit starts from. Exports the a.e. Levy statement on its own, and kernel-checks session 903's two kill-predictions at the scalar grade: for every offset alpha != 0 (midpoint included) a Dirac at 0 against the indicator of {0} defeats the offset-alpha one-point rule in L^2. The H-level operator, its linearity, and the strong convergence that would discharge pvmIntegralOp's hconv are the next unit and are not touched here.
relevance: The left-endpoint dyadic sampling rule stepApprox is refuted at the operator level in PVMIntegration.lean (WeightedStepFunRefutation, s800/s900/s901) — the mass can sit where the rule never looks. Session 903 predicted that the midpoint and offset rules share the exposure; this module kernel-checks those two kills at the scalar grade (a Dirac at 0 against the indicator of {0}), and proves that the cell-averaged rule, which reads mass where it sits, converges at the scalar-measure grade mu = <x, E(.)x> for every finite measure — including a Dirac on a dyadic endpoint at every level, session 903's open question. It is the candidate rule for the operator-level unit; whether it can replace stepApprox inside the honest primitive is that unit's question, not settled here, and the cell weights' dependence on x is the obstacle it must clear.
diffRationale: Three ingredients Mathlib lacks had to be built in-house: the exhaustion iSup_n dyadicSigma n = Borel(R) (a floor-function argument on Iio a), the identification of the comap conditional expectation with an explicit cell average (no partition-condExp lemma exists in Mathlib; proved from ae_eq_condExp_of_forall_setIntegral_eq via a countable disjoint-union split of every comap-measurable set), and the L^2 lift of the a.e. Levy statement under a uniform bound. The martingale convergence itself is Mathlib's.
links:
  - Ying & Degenne 2022, A Formalization of Doob's Martingale Convergence Theorems in mathlib | https://arxiv.org/abs/2212.05578 | paper
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VII.2 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Doob, Stochastic Processes, Wiley (1953) | https://www.wiley.com/en-us/Stochastic+Processes-p-9780471523697 | source
  - Conditional expectation (Wikipedia) | https://en.wikipedia.org/wiki/Conditional_expectation | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-15
ref: PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean, PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean, JOURNAL/session-903.md
---
# The dyadic filtration and the cell-averaged rule

The scalar half of road-001 U3a: the sigma-algebras generated by the dyadic
cells form a filtration exhausting Borel(R); for any finite Borel measure and
bounded measurable symbol the conditional expectation on the level-n dyadic
sigma-algebra converges to the symbol in L^2 (Levy upward + dominated
convergence) and equals the explicit cell average a.e. Sorry-free; declares no
axiom; every public declaration pinned pure-kernel.
-/

/- NARRATIVE
Sessions 800, 900 and 901 established, kernel-checked, that the dyadic sampling
rule PhysProof had been using to integrate a bounded measurable symbol against
a projection-valued measure does not converge: read the symbol at the left
endpoint of each dyadic cell, and a point mass sitting inside the cell (at 1/3,
say) together with a symbol that flips between the successive left endpoints
makes the readings alternate forever. Session 903's analysis argued the defect
is not about left endpoints but about reading one point per cell at all, and
predicted -- with no Lean behind it at the time -- that the midpoint rule and
every offset rule share the exposure. It predicted that the one rule which
escapes is the cell average -- replace the reading at a point by the average
of the symbol over the cell, weighted by the spectral measure -- and noted that
this average is precisely a conditional expectation on the dyadic
sigma-algebra, so Mathlib's martingale convergence library might carry it.

This module makes both predictions theorems at the scalar grade. The kills are
short: against a point mass at zero, a rule that reads the symbol a fixed
nonzero fraction of the way across each cell reads it at a point that is never
zero, so the indicator of zero is read as zero at every level while its true
value is one, and the error never shrinks. The survival takes the file. It
builds the dyadic filtration on the real line, proves the fact Mathlib does not
supply
(that the dyadic sigma-algebras exhaust the Borel sigma-algebra), and derives
from Levy's upward theorem plus dominated convergence that the cell-averaged
approximants of any bounded measurable symbol converge to the symbol in L^2 of
any finite measure. A second theorem identifies the abstract conditional
expectation with the concrete cell average -- integral over the owning cell
divided by its measure, zero on a null cell -- almost everywhere, so that a
downstream consumer may compute with the explicit formula and reason with the
abstract one. The complex-valued forms the operator-level unit will start from
close the file.

What remains is the operator-level unit: lifting this L^2 statement, taken at
every scalar spectral measure <x, E(.)x>, to strong convergence of the
corresponding operators, and hence to a candidate replacement for the refuted
convergence hypothesis of the honest primitive pvmIntegralOp. That lift is not
a formality: the cell weights depend on the vector whose spectral measure is
being averaged, so the approximants are not a fixed sequence of linear maps,
and linearity has to come from polarization or from averaging against a single
dominating scalar measure. The almost-everywhere statement is exported on its
own for that purpose. The lift is deliberately not attempted here; the scalar
theorem is the load-bearing piece it will rest on.
-/

/- PLAIN
Imagine surveying a landscape for gold by laying down a grid and, in each square, recording the amount at one fixed corner. If a single nugget happens to sit anywhere but the corner, the survey misses it at every grid size, and a landscape arranged to be rich exactly at alternating corners makes the survey's answer swing back and forth forever. This file proves that recording instead the **average** amount over each square is a survey that always settles: as the squares shrink, the square-averages converge to the true distribution wherever there is gold to find, and a ceiling on how much any square can hold means the total surveying error shrinks to nothing. It also checks that "the average over the square" is exactly the textbook object (the conditional expectation) rather than a look-alike.
confidence: 82
breaks: the "amount at a point" is a bounded measurable function integrated against a finite spectral measure, not a scalar density, and "settles" means L^2 convergence — the pointwise picture is only almost-everywhere, and the ceiling is what trades it for the total.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="66" x2="74" y2="66" stroke="var(--text3)"/>
  <line x1="24" y1="62" x2="24" y2="70" stroke="var(--text3)"/>
  <line x1="40" y1="62" x2="40" y2="70" stroke="var(--text3)"/>
  <line x1="56" y1="62" x2="56" y2="70" stroke="var(--text3)"/>
  <circle cx="33" cy="66" r="3" fill="var(--amber)" stroke="var(--amber)"/>
  <circle cx="24" cy="66" r="2" stroke="var(--red)"/>
  <line x1="21" y1="63" x2="27" y2="69" stroke="var(--red)"/>
  <rect x="24" y="30" width="16" height="30" fill="var(--green)" fill-opacity="0.25" stroke="var(--green)"/>
  <path d="M8 58 h16 M40 58 h16 M56 58 h18" stroke="var(--text2)"/>
  <path d="M24 34 h16" stroke="var(--green)" stroke-width="2.4"/>
  <text x="8" y="22" font-size="7" fill="var(--text2)" stroke="none">corner reading misses the mass</text>
  <text x="8" y="78" font-size="7" fill="var(--green)" stroke="none">cell average reads it where it sits</text>
</svg>
-/

/- REFERENCES
PAPER: Ying & Degenne, A Formalization of Doob's Martingale Convergence Theorems in mathlib (2022)
  url: https://arxiv.org/abs/2212.05578
  "Levy's upward theorem: for an integrable g measurable with respect to the join of a filtration, E[g | F_n] converges to g almost everywhere (Mathlib: MeasureTheory.Integrable.tendsto_ae_condExp)"

TEXTBOOK: Doob, Stochastic Processes, Wiley (1953)
  url: https://www.wiley.com/en-us/Stochastic+Processes-p-9780471523697
  "Ch. VII: the martingale convergence theorem; Levy's upward theorem as the closed-martingale case"

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics I: Functional Analysis, Academic Press (1980)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/C2013-0-10345-9
  "Thm VII.2: the scalar spectral measure <x, E(.)x> against which the bounded Borel functional calculus integrates"
-/

import Mathlib.Probability.Martingale.Convergence
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

open MeasureTheory Filter Topology
open scoped ENNReal

noncomputable section

namespace PhysProof
namespace Dyadic

/-! ### The dyadic levels and their σ-algebras -/

/-- **The level-`n` dyadic index of `t`**: the integer `⌊t · 2ⁿ⌋`. Two reals
share a level-`n` index exactly when they lie in the same level-`n` dyadic cell
`[j / 2ⁿ, (j + 1) / 2ⁿ)` (`mem_dyadicCellOf_iff`). -/
def dyadicLevel (n : ℕ) (t : ℝ) : ℤ := ⌊t * (2 : ℝ) ^ n⌋

#check @dyadicLevel

example : dyadicLevel 0 (3 / 2 : ℝ) = 1 := by
  unfold dyadicLevel; norm_num [Int.floor_eq_iff]

example : dyadicLevel 1 (3 / 2 : ℝ) = 3 := by
  unfold dyadicLevel; norm_num [Int.floor_eq_iff]

/-- The level map is Borel measurable: the floor of a continuous function. -/
lemma measurable_dyadicLevel (n : ℕ) : Measurable (dyadicLevel n) :=
  Int.measurable_floor.comp (measurable_id.mul_const _)

/-- **The level-`n` dyadic σ-algebra** on `ℝ`: the comap of the discrete
σ-algebra on `ℤ` along `dyadicLevel n`, i.e. the σ-algebra generated by the
level-`n` dyadic cells. Reducible so that `MeasurableSet[dyadicSigma n]` and
`Measurable[dyadicSigma n]` unfold to their comap forms on demand. -/
@[reducible] def dyadicSigma (n : ℕ) : MeasurableSpace ℝ :=
  MeasurableSpace.comap (dyadicLevel n) ⊤

#check @dyadicSigma

/-- Passing from level `n + 1` to level `n` halves the index (integer
division): `⌊t 2ⁿ⌋ = ⌊t 2ⁿ⁺¹⌋ / 2`. This is why the cells refine. -/
lemma dyadicLevel_eq_div (n : ℕ) (t : ℝ) : dyadicLevel n t = dyadicLevel (n + 1) t / 2 := by
  unfold dyadicLevel
  have : t * (2 : ℝ) ^ n = (t * (2 : ℝ) ^ (n + 1)) / ((2 : ℕ) : ℝ) := by
    push_cast; rw [pow_succ]; field_simp
  rw [this, Int.floor_div_natCast]
  rfl

/-- The dyadic σ-algebras increase with the level: level `n` factors through
level `n + 1` via integer halving, so its comap is coarser. -/
lemma dyadicSigma_mono : Monotone dyadicSigma := by
  refine monotone_nat_of_le_succ fun n => ?_
  unfold dyadicSigma
  have hfun : dyadicLevel n = (fun z : ℤ => z / 2) ∘ dyadicLevel (n + 1) :=
    funext (dyadicLevel_eq_div n)
  rw [hfun, ← MeasurableSpace.comap_comp]
  exact MeasurableSpace.comap_mono le_top

/-- Each dyadic σ-algebra is a sub-σ-algebra of the Borel σ-algebra. -/
lemma dyadicSigma_le (n : ℕ) : dyadicSigma n ≤ (inferInstance : MeasurableSpace ℝ) :=
  (measurable_dyadicLevel n).comap_le

/-- **The dyadic filtration on `ℝ`**: `n ↦ dyadicSigma n`, monotone and
Borel-bounded. The object Mathlib's martingale convergence theorems
(`Mathlib/Probability/Martingale/Convergence.lean`) take as input. -/
def dyadicFiltration : Filtration ℕ (inferInstance : MeasurableSpace ℝ) :=
  ⟨dyadicSigma, dyadicSigma_mono, dyadicSigma_le⟩

#check @dyadicFiltration

example (n : ℕ) : (dyadicFiltration n : MeasurableSpace ℝ) = dyadicSigma n := rfl

/-! ### Exhaustion: the dyadic σ-algebras generate the Borel σ-algebra -/

/-- A level-`n` cylinder set `{t | dyadicLevel n t < c}` is measurable for the
level-`n` dyadic σ-algebra: it is the preimage of `Iio c` under the level map. -/
lemma measurableSet_dyadicLevel_lt (n : ℕ) (c : ℤ) :
    MeasurableSet[dyadicSigma n] {t | dyadicLevel n t < c} :=
  ⟨Set.Iio c, trivial, rfl⟩

/-- **The floor argument.** `Iio a` is the union over `n` of the level-`n`
cylinder sets `{t | ⌊t 2ⁿ⌋ < ⌊a 2ⁿ⌋}`. (⊆) For `t < a` choose `n` with
`2⁻ⁿ < a − t`; then `⌊t 2ⁿ⌋ ≤ t 2ⁿ < a 2ⁿ − 1 < ⌊a 2ⁿ⌋`. (⊇) From
`⌊t 2ⁿ⌋ < ⌊a 2ⁿ⌋`: `t 2ⁿ < ⌊t 2ⁿ⌋ + 1 ≤ ⌊a 2ⁿ⌋ ≤ a 2ⁿ`. -/
lemma Iio_eq_iUnion_dyadicLevel_lt (a : ℝ) :
    Set.Iio a = ⋃ n, {t | dyadicLevel n t < dyadicLevel n a} := by
  ext t
  simp only [Set.mem_Iio, Set.mem_iUnion, Set.mem_setOf_eq]
  constructor
  · intro ht
    obtain ⟨n, hn⟩ := exists_pow_lt_of_lt_one (sub_pos.mpr ht) (by norm_num : (1/2 : ℝ) < 1)
    refine ⟨n, ?_⟩
    unfold dyadicLevel
    rw [Int.floor_lt]
    have hpos : (0 : ℝ) < 2 ^ n := by positivity
    have h1 : (1 / 2 : ℝ) ^ n = 1 / 2 ^ n := by rw [one_div_pow]
    rw [h1, div_lt_iff₀ hpos] at hn
    have h2 := Int.lt_floor_add_one (a * 2 ^ n)
    nlinarith
  · rintro ⟨n, hn⟩
    unfold dyadicLevel at hn
    have hpos : (0 : ℝ) < 2 ^ n := by positivity
    have h1 := Int.lt_floor_add_one (t * 2 ^ n)
    have h2 : (⌊t * 2 ^ n⌋ : ℝ) + 1 ≤ ⌊a * 2 ^ n⌋ := by exact_mod_cast hn
    have h3 := Int.floor_le (a * 2 ^ n)
    have : t * 2 ^ n < a * 2 ^ n := by linarith
    exact lt_of_mul_lt_mul_right this hpos.le

/-- **Exhaustion.** The dyadic σ-algebras generate the Borel σ-algebra of `ℝ`:
`⨆ n, dyadicSigma n = Borel(ℝ)`. (≤) each level is Borel-bounded. (≥) the
Borel σ-algebra is generated by the rays `Iio a`, and each ray is a countable
union of level-`n` cylinder sets (`Iio_eq_iUnion_dyadicLevel_lt`), each of
which lies in some `dyadicSigma n ≤ ⨆ n, dyadicSigma n`.

This is the hypothesis Lévy's upward theorem needs to make the limit of
`μ[g | 𝒟ₙ]` equal to `g` itself rather than to `μ[g | ⨆ 𝒟ₙ]`. -/
theorem iSup_dyadicSigma : (⨆ n, dyadicSigma n) = (inferInstance : MeasurableSpace ℝ) := by
  refine le_antisymm (iSup_le dyadicSigma_le) ?_
  have hb : (inferInstance : MeasurableSpace ℝ) = borel ℝ := BorelSpace.measurable_eq
  rw [hb, borel_eq_generateFrom_Iio ℝ]
  refine MeasurableSpace.generateFrom_le ?_
  rintro _ ⟨a, rfl⟩
  rw [Iio_eq_iUnion_dyadicLevel_lt a]
  exact MeasurableSet.iUnion fun n =>
    (le_iSup dyadicSigma n) _ (measurableSet_dyadicLevel_lt n (dyadicLevel n a))

#check @iSup_dyadicSigma

/-! ### L² convergence of the conditional expectations (the cell-averaged rule) -/

/-- The conditional expectation on a dyadic σ-algebra inherits a uniform bound
on `g`: `|μ[g | 𝒟ₙ]| ≤ C` a.e. whenever `|g| ≤ C` everywhere. -/
lemma abs_condExp_dyadic_le (μ : Measure ℝ) (g : ℝ → ℝ) (C : ℝ) (hC : ∀ t, |g t| ≤ C) (n : ℕ) :
    ∀ᵐ t ∂μ, |μ[g | dyadicFiltration n] t| ≤ C := by
  have hC0 : 0 ≤ C := (abs_nonneg _).trans (hC 0)
  exact ae_bdd_condExp_of_ae_bdd (R := ⟨C, hC0⟩) (Eventually.of_forall fun t => hC t)

/-- The squared error `(μ[g | 𝒟ₙ] − g)²` is a.e.-strongly measurable for the
ambient Borel σ-algebra (the conditional expectation is `𝒟ₙ`-measurable, hence
Borel measurable). -/
lemma aestronglyMeasurable_condExp_dyadic_sub_sq (μ : Measure ℝ) (g : ℝ → ℝ) (hg : Measurable g)
    (n : ℕ) :
    AEStronglyMeasurable (fun t => (μ[g | dyadicFiltration n] t - g t) ^ 2) μ :=
  (((stronglyMeasurable_condExp.mono (dyadicFiltration.le n)).measurable.sub hg).pow_const
    2).aestronglyMeasurable

/-- The squared error is integrable against a finite measure: it is bounded by
`(2C)²` a.e. -/
lemma integrable_condExp_dyadic_sub_sq (μ : Measure ℝ) [IsFiniteMeasure μ]
    (g : ℝ → ℝ) (hg : Measurable g) (C : ℝ) (hC : ∀ t, |g t| ≤ C) (n : ℕ) :
    Integrable (fun t => (μ[g | dyadicFiltration n] t - g t) ^ 2) μ := by
  refine Integrable.of_bound (aestronglyMeasurable_condExp_dyadic_sub_sq μ g hg n)
    ((2 * C) ^ 2) ?_
  filter_upwards [abs_condExp_dyadic_le μ g C hC n] with t ht
  rw [Real.norm_eq_abs, abs_pow]
  refine pow_le_pow_left₀ (abs_nonneg _) ?_ 2
  linarith [abs_sub (μ[g | dyadicFiltration n] t) (g t), hC t]

/-- **A.e. convergence of the cell-averaged rule** — Lévy's upward theorem on
the dyadic filtration. For a finite measure `μ` and an integrable measurable
`g`, `μ[g | 𝒟ₙ] → g` `μ`-a.e.: `g` is strongly measurable for
`⨆ n, 𝒟ₙ = Borel(ℝ)` (`iSup_dyadicSigma`), which is exactly the hypothesis of
`Integrable.tendsto_ae_condExp` (Ying–Degenne arXiv:2212.05578).

Exported on its own, not folded into `condExp_dyadic_tendsto_sq`, because the
operator-level unit needs this a.e. form against a *dominating* scalar
measure `ν` (every `⟨x, E(·)x⟩ ≪ ν`) and then dominated convergence in
`L²(⟨x, E(·)x⟩)`; the `L²(μ)`-against-the-same-`μ` statement does not open
that route. -/
lemma condExp_dyadic_tendsto_ae (μ : Measure ℝ) [IsFiniteMeasure μ]
    (g : ℝ → ℝ) (hg : Measurable g) (hgi : Integrable g μ) :
    ∀ᵐ t ∂μ, Tendsto (fun n => μ[g | dyadicFiltration n] t) atTop (𝓝 (g t)) := by
  have hgm : StronglyMeasurable[⨆ n, dyadicFiltration n] g := by
    have h : (⨆ n, (dyadicFiltration n : MeasurableSpace ℝ)) =
        (inferInstance : MeasurableSpace ℝ) := iSup_dyadicSigma
    rw [h]; exact hg.stronglyMeasurable
  exact hgi.tendsto_ae_condExp hgm

#check @condExp_dyadic_tendsto_ae

/-- **L² convergence of the cell-averaged rule** (road-001 U3a, scalar grade).

For a finite Borel measure `μ` on `ℝ` and a bounded measurable `g`, the
conditional expectations of `g` on the dyadic σ-algebras converge to `g` in
`L²(μ)`: `∫ (μ[g | 𝒟ₙ] − g)² dμ → 0`.

Proof. `g` is integrable (bounded, finite measure), so
`condExp_dyadic_tendsto_ae` gives `μ[g | 𝒟ₙ] → g` a.e. The conditional
expectations are bounded by `C` a.e. (`abs_condExp_dyadic_le`), so the squared
errors are dominated by the constant `(2C)²`, integrable against the finite
`μ`; dominated convergence finishes.

Read at `μ = ⟨x, E(·)x⟩` this is the statement that the cell-averaged dyadic
approximant of a bounded measurable symbol converges in the weighted `L²`
sense — the sense in which the offset-`α` one-point rules fail at this same
grade (`offsetSample_dirac_zero_not_tendsto_sq` below) and in which the
left-endpoint rule fails at the operator level (`PVMIntegration.lean`,
`stepApprox_convergence_refuted`). -/
theorem condExp_dyadic_tendsto_sq (μ : Measure ℝ) [IsFiniteMeasure μ]
    (g : ℝ → ℝ) (hg : Measurable g) (C : ℝ) (hC : ∀ t, |g t| ≤ C) :
    Tendsto (fun n => ∫ t, (μ[g | dyadicFiltration n] t - g t) ^ 2 ∂μ) atTop (𝓝 0) := by
  have hgi : Integrable g μ :=
    Integrable.of_bound hg.aestronglyMeasurable C
      (Eventually.of_forall fun t => by simpa [Real.norm_eq_abs] using hC t)
  have hae := condExp_dyadic_tendsto_ae μ g hg hgi
  have h := tendsto_integral_of_dominated_convergence (μ := μ)
    (F := fun n t => (μ[g | dyadicFiltration n] t - g t) ^ 2) (f := fun _ => (0 : ℝ))
    (fun _ => (2 * C) ^ 2) (fun n => aestronglyMeasurable_condExp_dyadic_sub_sq μ g hg n)
    (integrable_const _) ?_ ?_
  · simpa using h
  · intro n
    filter_upwards [abs_condExp_dyadic_le μ g C hC n] with t ht
    rw [Real.norm_eq_abs, abs_pow]
    refine pow_le_pow_left₀ (abs_nonneg _) ?_ 2
    linarith [abs_sub (μ[g | dyadicFiltration n] t) (g t), hC t]
  · filter_upwards [hae] with t ht
    have := (ht.sub (tendsto_const_nhds (x := g t))).pow 2
    simpa using this

#check @condExp_dyadic_tendsto_sq

/-- Session 903's open question — does the cell-averaged rule survive a Dirac
mass sitting exactly on a dyadic endpoint at every level? — is a special case:
`Measure.dirac 0` is a finite measure, and `0` is a dyadic endpoint at every
level. The theorem does not care which cell the boundary convention assigns
the point to, because the average is always taken over the cell that owns it.
The same measure kills every offset-`α` one-point rule with `α ≠ 0`
(`offsetSample_dirac_zero_not_tendsto_sq`, next section). -/
example (g : ℝ → ℝ) (hg : Measurable g) (C : ℝ) (hC : ∀ t, |g t| ≤ C) :
    Tendsto (fun n => ∫ t, ((Measure.dirac (0 : ℝ))[g | dyadicFiltration n] t - g t) ^ 2
      ∂(Measure.dirac (0 : ℝ))) atTop (𝓝 0) :=
  condExp_dyadic_tendsto_sq (Measure.dirac 0) g hg C hC

/-! ### The one-point rules at the same Dirac: the scalar-grade kills

Session 903's W2 analysis predicted that every rule reading the symbol at *one
point per cell* shares the exposure of the left-endpoint rule, and in
particular that the offset-`α` family (midpoint included) is killed by a Dirac
mass at `0`. The theorems below make that prediction kernel-checked at the
scalar grade — the same grade as `condExp_dyadic_tendsto_sq`, with the
one-point reading in place of the conditional expectation. They are
counterexamples to the scalar `L²` convergence claim, not refutations of any
operator-level hypothesis: the operator-level refutation of the left-endpoint
rule is `stepApprox_convergence_refuted` in `PVMIntegration.lean`, and the
operator-level refutations of the offset-`α` and midpoint rules — same
hypothesis form, Dirac PVM at `0` — are `offsetApprox_convergence_refuted` and
`midpointApprox_convergence_refuted` in `DyadicAveragedSampling.lean` (same
session). -/

/-- **The offset-`α` sample point at level `n`**: `(⌊t 2ⁿ⌋ + α) / 2ⁿ`, the point
a fraction `α` of the way across the level-`n` cell owning `t`. `α = 0` is the
left endpoint (the point `stepApprox` reads), `α = 1/2` the midpoint. -/
def dyadicOffsetPoint (α : ℝ) (n : ℕ) (t : ℝ) : ℝ :=
  ((dyadicLevel n t : ℝ) + α) / (2 : ℝ) ^ n

/-- **The offset-`α` one-point rule**: read `g` at the offset-`α` point of the
cell owning `t`. The one-point analogue of `cellAvg`. -/
def offsetSample (α : ℝ) (g : ℝ → ℝ) (n : ℕ) (t : ℝ) : ℝ := g (dyadicOffsetPoint α n t)

#check @dyadicOffsetPoint
#check @offsetSample

/-- `0` has level index `0` at every level. -/
lemma dyadicLevel_zero (n : ℕ) : dyadicLevel n 0 = 0 := by
  simp [dyadicLevel]

/-- At `t = 0` the offset-`α` point is `α / 2ⁿ`. -/
lemma dyadicOffsetPoint_zero (α : ℝ) (n : ℕ) : dyadicOffsetPoint α n 0 = α / (2 : ℝ) ^ n := by
  simp [dyadicOffsetPoint, dyadicLevel_zero]

/-- Session 903's structural observation, made exact: the midpoint of the
level-`n` cell with index `j` is the left endpoint of the level-`(n + 1)` cell
with index `2 j + 1`. So the midpoint rule at level `n` reads a level-`(n + 1)`
left endpoint and inherits the left-endpoint rule's exposure. The kill below
does not route through this; the Dirac at `0` is more direct. -/
lemma dyadicOffsetPoint_half (n : ℕ) (t : ℝ) :
    dyadicOffsetPoint (1 / 2) n t = ((2 * dyadicLevel n t + 1 : ℤ) : ℝ) / (2 : ℝ) ^ (n + 1) := by
  unfold dyadicOffsetPoint
  push_cast
  rw [pow_succ]
  field_simp

/-- **The offset-`α` rules are killed at the scalar grade** (session 903 W2
prediction, kernel-checked). For every `α ≠ 0` there is a bounded measurable
`g` — the indicator of `{0}` — such that against the finite measure
`Measure.dirac 0` the offset-`α` readings never converge to `g` in `L²`: the
rule reads `g` at `α / 2ⁿ ≠ 0`, where `g` is `0`, while `g 0 = 1`, so the
squared error is `1` at every level. Contrast `condExp_dyadic_tendsto_sq` at
the same measure (the `example` above), which converges for every bounded
measurable `g`.

`α = 0` — the left endpoint — is *not* killed by this measure (`0` is its own
left endpoint at every level; see the `example` after the midpoint corollary),
which is why the s800/s900 countermodel for `stepApprox` lives at `1/3` with
an oscillating symbol instead. -/
theorem offsetSample_dirac_zero_not_tendsto_sq (α : ℝ) (hα : α ≠ 0) :
    ∃ g : ℝ → ℝ, Measurable g ∧ (∀ t, |g t| ≤ 1) ∧
      ¬ Tendsto (fun n => ∫ t, (offsetSample α g n t - g t) ^ 2 ∂(Measure.dirac (0 : ℝ)))
        atTop (𝓝 0) := by
  refine ⟨Set.indicator {0} fun _ => (1 : ℝ),
    measurable_const.indicator (measurableSet_singleton 0), ?_, ?_⟩
  · intro t
    by_cases h : t = 0 <;> simp [h]
  · have hval : ∀ n, (∫ t, (offsetSample α (Set.indicator {0} fun _ => (1 : ℝ)) n t
        - Set.indicator {0} (fun _ => (1 : ℝ)) t) ^ 2 ∂(Measure.dirac (0 : ℝ))) = 1 := by
      intro n
      rw [integral_dirac]
      have hne : dyadicOffsetPoint α n 0 ≠ 0 := by
        rw [dyadicOffsetPoint_zero]
        exact div_ne_zero hα (pow_ne_zero _ two_ne_zero)
      simp [offsetSample, hne]
    intro h
    have h1 : Tendsto (fun _ : ℕ => (1 : ℝ)) atTop (𝓝 0) := h.congr hval
    rw [tendsto_const_nhds_iff] at h1
    exact one_ne_zero h1

#check @offsetSample_dirac_zero_not_tendsto_sq

/-- **The midpoint rule is killed at the scalar grade**: the `α = 1/2` case of
`offsetSample_dirac_zero_not_tendsto_sq`. Session 903's first kill-prediction. -/
theorem midpointSample_dirac_zero_not_tendsto_sq :
    ∃ g : ℝ → ℝ, Measurable g ∧ (∀ t, |g t| ≤ 1) ∧
      ¬ Tendsto (fun n => ∫ t, (offsetSample (1 / 2) g n t - g t) ^ 2 ∂(Measure.dirac (0 : ℝ)))
        atTop (𝓝 0) :=
  offsetSample_dirac_zero_not_tendsto_sq (1 / 2) (by norm_num)

#check @midpointSample_dirac_zero_not_tendsto_sq

/-- The same measure does *not* kill the left-endpoint rule (`α = 0`): `0` is
its own left endpoint at every level, so the reading there is exact for every
`g`. The Dirac-at-`0` countermodel is specific to `α ≠ 0`; the `stepApprox`
countermodel needs the Dirac at `1/3`. -/
example (g : ℝ → ℝ) (n : ℕ) :
    ∫ t, (offsetSample 0 g n t - g t) ^ 2 ∂(Measure.dirac (0 : ℝ)) = 0 := by
  rw [integral_dirac]
  simp [offsetSample, dyadicOffsetPoint_zero]

/-! ### Cells and the explicit cell average -/

/-- **The level-`n` dyadic cell with index `j`**: `[j / 2ⁿ, (j + 1) / 2ⁿ)`. -/
def dyadicCellOf (n : ℕ) (j : ℤ) : Set ℝ :=
  Set.Ico ((j : ℝ) / (2 : ℝ) ^ n) ((j + 1 : ℝ) / (2 : ℝ) ^ n)

/-- **The level-`n` dyadic cell owning `t`**: `[⌊t 2ⁿ⌋ / 2ⁿ, (⌊t 2ⁿ⌋ + 1) / 2ⁿ)`. -/
def dyadicCell (n : ℕ) (t : ℝ) : Set ℝ := dyadicCellOf n (dyadicLevel n t)

#check @dyadicCell

example (n : ℕ) (t : ℝ) : dyadicCell n t =
    Set.Ico ((dyadicLevel n t : ℝ) / (2 : ℝ) ^ n) ((dyadicLevel n t + 1 : ℝ) / (2 : ℝ) ^ n) := rfl

/-- Membership in the index-`j` cell is having level index `j`. -/
lemma mem_dyadicCellOf_iff (n : ℕ) (j : ℤ) (t : ℝ) :
    t ∈ dyadicCellOf n j ↔ dyadicLevel n t = j := by
  unfold dyadicCellOf dyadicLevel
  have hpos : (0 : ℝ) < 2 ^ n := by positivity
  rw [Set.mem_Ico, Int.floor_eq_iff, div_le_iff₀ hpos, lt_div_iff₀ hpos]

/-- `t` lies in the cell owning `s` exactly when the two share a level index. -/
lemma mem_dyadicCell_iff (n : ℕ) (s t : ℝ) :
    t ∈ dyadicCell n s ↔ dyadicLevel n t = dyadicLevel n s :=
  mem_dyadicCellOf_iff n _ t

/-- Points with the same level index own the same cell. -/
lemma dyadicCell_eq_of_level_eq {n : ℕ} {s t : ℝ} (h : dyadicLevel n s = dyadicLevel n t) :
    dyadicCell n s = dyadicCell n t := by
  unfold dyadicCell; rw [h]

/-- Every indexed cell is a Borel set (a half-open interval). -/
lemma measurableSet_dyadicCellOf (n : ℕ) (j : ℤ) : MeasurableSet (dyadicCellOf n j) :=
  measurableSet_Ico

/-- Every owning cell is a Borel set. -/
lemma measurableSet_dyadicCell (n : ℕ) (t : ℝ) : MeasurableSet (dyadicCell n t) :=
  measurableSet_Ico

/-- The fibre of the level map over `j` is the index-`j` cell. -/
lemma preimage_singleton_eq_dyadicCellOf (n : ℕ) (j : ℤ) :
    dyadicLevel n ⁻¹' {j} = dyadicCellOf n j := by
  ext t; simp [mem_dyadicCellOf_iff]

/-- Distinct indices give disjoint cells (a point has one level index). -/
lemma dyadicCellOf_pairwise_disjoint (n : ℕ) :
    Pairwise (Function.onFun Disjoint (dyadicCellOf n)) := by
  intro i j hij
  change Disjoint (dyadicCellOf n i) (dyadicCellOf n j)
  rw [Set.disjoint_left]
  intro t hi hj
  rw [mem_dyadicCellOf_iff] at hi hj
  exact hij (hi.symm.trans hj)

/-- **The cell average of `g` against `μ` on the index-`j` cell**:
`(∫_{cell} g dμ) / μ(cell)`, and `0` when the cell is `μ`-null. -/
def cellAvgOf (μ : Measure ℝ) (g : ℝ → ℝ) (n : ℕ) (j : ℤ) : ℝ :=
  if μ (dyadicCellOf n j) = 0 then 0
  else (∫ s in dyadicCellOf n j, g s ∂μ) / (μ (dyadicCellOf n j)).toReal

/-- **The cell-averaged approximant at level `n`**: at `t`, the average of `g`
against `μ` over the level-`n` cell owning `t`. The explicit form of the
cell-averaged sampling rule; `cellAvg_ae_eq_condExp` identifies it with
`μ[g | 𝒟ₙ]`. -/
def cellAvg (μ : Measure ℝ) (g : ℝ → ℝ) (n : ℕ) (t : ℝ) : ℝ :=
  cellAvgOf μ g n (dyadicLevel n t)

#check @cellAvg

example (μ : Measure ℝ) (g : ℝ → ℝ) (n : ℕ) (t : ℝ) : cellAvg μ g n t =
    if μ (dyadicCell n t) = 0 then 0
    else (∫ s in dyadicCell n t, g s ∂μ) / (μ (dyadicCell n t)).toReal := rfl

/-- The approximant is constant on each cell, with value the cell average. -/
lemma cellAvg_const_on_cell (μ : Measure ℝ) (g : ℝ → ℝ) (n : ℕ) (j : ℤ) {t : ℝ}
    (ht : t ∈ dyadicCellOf n j) : cellAvg μ g n t = cellAvgOf μ g n j := by
  unfold cellAvg; rw [(mem_dyadicCellOf_iff n j t).mp ht]

/-- The average of a `C`-bounded function is `C`-bounded (indexed form). -/
lemma abs_cellAvgOf_le (μ : Measure ℝ) [IsFiniteMeasure μ] (g : ℝ → ℝ) (C : ℝ)
    (hC : ∀ t, |g t| ≤ C) (n : ℕ) (j : ℤ) : |cellAvgOf μ g n j| ≤ C := by
  have hC0 : 0 ≤ C := (abs_nonneg _).trans (hC 0)
  unfold cellAvgOf
  split_ifs with h
  · simpa using hC0
  · have hpos : 0 < (μ (dyadicCellOf n j)).toReal := ENNReal.toReal_pos h (measure_ne_top _ _)
    rw [abs_div, abs_of_pos hpos, div_le_iff₀ hpos]
    have := norm_setIntegral_le_of_norm_le_const (μ := μ) (s := dyadicCellOf n j) (f := g)
      (C := C) (measure_lt_top _ _) (fun x _ => by simpa [Real.norm_eq_abs] using hC x)
    rwa [Real.norm_eq_abs, measureReal_def] at this

/-- The average of a `C`-bounded function is `C`-bounded. -/
lemma abs_cellAvg_le (μ : Measure ℝ) [IsFiniteMeasure μ] (g : ℝ → ℝ) (C : ℝ)
    (hC : ∀ t, |g t| ≤ C) (n : ℕ) (t : ℝ) : |cellAvg μ g n t| ≤ C :=
  abs_cellAvgOf_le μ g C hC n _

/-- The approximant is `𝒟ₙ`-measurable: it factors as `cellAvgOf μ g n ∘
dyadicLevel n`, a function out of the discrete `ℤ` composed with the level
map, which is measurable for its own comap. -/
lemma measurable_cellAvg (μ : Measure ℝ) (g : ℝ → ℝ) (n : ℕ) :
    Measurable[dyadicSigma n] (cellAvg μ g n) :=
  (measurable_from_top (f := cellAvgOf μ g n)).comp (comap_measurable (dyadicLevel n))

/-- The approximant is a.e.-strongly `𝒟ₙ`-measurable. -/
lemma aestronglyMeasurable_cellAvg (μ : Measure ℝ) (g : ℝ → ℝ) (n : ℕ) :
    AEStronglyMeasurable[dyadicSigma n] (cellAvg μ g n) μ :=
  (measurable_cellAvg μ g n).stronglyMeasurable.aestronglyMeasurable

/-- The approximant is integrable against a finite measure (bounded by `C`). -/
lemma integrable_cellAvg (μ : Measure ℝ) [IsFiniteMeasure μ] (g : ℝ → ℝ) (C : ℝ)
    (hC : ∀ t, |g t| ≤ C) (n : ℕ) : Integrable (cellAvg μ g n) μ :=
  Integrable.of_bound
    ((measurable_cellAvg μ g n).mono (dyadicSigma_le n) le_rfl).aestronglyMeasurable C
    (Eventually.of_forall fun t => by simpa [Real.norm_eq_abs] using abs_cellAvg_le μ g C hC n t)

/-- On a single cell the approximant integrates to what `g` integrates to: it
is the constant `(∫_{cell} g) / μ(cell)` there, and `μ.real(cell) · const`
recovers `∫_{cell} g`; on a `μ`-null cell both sides vanish. -/
lemma setIntegral_cellAvg_dyadicCellOf (μ : Measure ℝ) [IsFiniteMeasure μ] (g : ℝ → ℝ)
    (n : ℕ) (j : ℤ) :
    ∫ t in dyadicCellOf n j, cellAvg μ g n t ∂μ = ∫ t in dyadicCellOf n j, g t ∂μ := by
  rw [setIntegral_congr_fun (measurableSet_dyadicCellOf n j)
    (fun t ht => cellAvg_const_on_cell μ g n j ht), setIntegral_const]
  unfold cellAvgOf
  split_ifs with h
  · rw [setIntegral_measure_zero _ h]; simp
  · have hne : (μ (dyadicCellOf n j)).toReal ≠ 0 :=
      ENNReal.toReal_ne_zero.mpr ⟨h, measure_ne_top _ _⟩
    rw [measureReal_def, smul_eq_mul]
    field_simp

/-- **The set-integral identity on every `𝒟ₙ`-measurable set.** Such a set is
`dyadicLevel n ⁻¹' J` for some `J : Set ℤ`, i.e. the countable disjoint union
of the cells indexed by `J`; both set integrals split cell by cell
(`integral_iUnion`) and agree termwise (`setIntegral_cellAvg_dyadicCellOf`). -/
lemma setIntegral_cellAvg_eq (μ : Measure ℝ) [IsFiniteMeasure μ] (g : ℝ → ℝ)
    (hg : Measurable g) (C : ℝ) (hC : ∀ t, |g t| ≤ C) (n : ℕ) (s : Set ℝ)
    (hs : MeasurableSet[dyadicSigma n] s) :
    ∫ t in s, cellAvg μ g n t ∂μ = ∫ t in s, g t ∂μ := by
  obtain ⟨J, -, rfl⟩ := MeasurableSpace.measurableSet_comap.mp hs
  have hJ : dyadicLevel n ⁻¹' J = ⋃ j : J, dyadicCellOf n j := by
    ext t
    simp only [Set.mem_preimage, Set.mem_iUnion, mem_dyadicCellOf_iff]
    constructor
    · intro h; exact ⟨⟨_, h⟩, rfl⟩
    · rintro ⟨⟨j, hj⟩, h⟩; rw [h]; exact hj
  have hgi : Integrable g μ :=
    Integrable.of_bound hg.aestronglyMeasurable C
      (Eventually.of_forall fun t => by simpa [Real.norm_eq_abs] using hC t)
  have hdisj : Pairwise (Function.onFun Disjoint (fun j : J => dyadicCellOf n j)) :=
    fun i j hij => dyadicCellOf_pairwise_disjoint n (fun h => hij (Subtype.ext h))
  rw [hJ, integral_iUnion (s := fun j : J => dyadicCellOf n j)
        (fun j => measurableSet_dyadicCellOf n j) hdisj
        (integrable_cellAvg μ g C hC n).integrableOn,
      integral_iUnion (s := fun j : J => dyadicCellOf n j)
        (fun j => measurableSet_dyadicCellOf n j) hdisj hgi.integrableOn]
  exact tsum_congr fun j => setIntegral_cellAvg_dyadicCellOf μ g n j

/-- **The cell average is the conditional expectation** (road-001 U3a, scalar
grade). For a finite Borel measure `μ` and a bounded measurable `g`, the
explicit cell-averaged approximant `cellAvg μ g n` equals `μ[g | 𝒟ₙ]` μ-a.e.

Proof by the characterising property of conditional expectation
(`ae_eq_condExp_of_forall_setIntegral_eq`): the approximant is
`𝒟ₙ`-measurable (`measurable_cellAvg`), integrable on every finite-measure set
(`integrable_cellAvg`), and has the same integral as `g` over every
`𝒟ₙ`-measurable set (`setIntegral_cellAvg_eq`).

With `condExp_dyadic_tendsto_sq` this says the *explicit* rule — integrate the
symbol over the owning cell and divide by the cell's spectral mass — converges
in `L²(μ)`. -/
theorem cellAvg_ae_eq_condExp (μ : Measure ℝ) [IsFiniteMeasure μ]
    (g : ℝ → ℝ) (hg : Measurable g) (C : ℝ) (hC : ∀ t, |g t| ≤ C) (n : ℕ) :
    cellAvg μ g n =ᵐ[μ] μ[g | dyadicFiltration n] := by
  have hgi : Integrable g μ :=
    Integrable.of_bound hg.aestronglyMeasurable C
      (Eventually.of_forall fun t => by simpa [Real.norm_eq_abs] using hC t)
  exact ae_eq_condExp_of_forall_setIntegral_eq (dyadicFiltration.le n) hgi
    (fun s _ _ => (integrable_cellAvg μ g C hC n).integrableOn)
    (fun s hs _ => setIntegral_cellAvg_eq μ g hg C hC n s hs)
    (aestronglyMeasurable_cellAvg μ g n)

#check @cellAvg_ae_eq_condExp

/-! ### The complex-valued consumer form -/

/-- **The complex cell-averaged rule, abstract form**: conditional expectations
of the real and imaginary parts, recombined as `Re + i·Im`. Read at
`μ = ⟨x, E(·)x⟩` this is the scalar-valued input the operator-level unit starts
from — not an operator: its weights depend on `x` through `μ`, so nothing here
is a continuous linear map in `x`. -/
def dyadicCondExpC (μ : Measure ℝ) (g : ℝ → ℂ) (n : ℕ) (t : ℝ) : ℂ :=
  ((μ[fun s => (g s).re | dyadicFiltration n]) t : ℂ)
    + Complex.I * ((μ[fun s => (g s).im | dyadicFiltration n]) t : ℂ)

/-- **The complex cell-averaged rule, explicit form**: cell averages of the
real and imaginary parts, recombined as `Re + i·Im`. -/
def cellAvgC (μ : Measure ℝ) (g : ℝ → ℂ) (n : ℕ) (t : ℝ) : ℂ :=
  (cellAvg μ (fun s => (g s).re) n t : ℂ) + Complex.I * (cellAvg μ (fun s => (g s).im) n t : ℂ)

#check @dyadicCondExpC
#check @cellAvgC

/-- The Pythagorean split `‖a + i b − z‖² = (a − Re z)² + (b − Im z)²`. -/
lemma norm_sq_re_add_I_im_sub (a b : ℝ) (z : ℂ) :
    ‖(a : ℂ) + Complex.I * (b : ℂ) - z‖ ^ 2 = (a - z.re) ^ 2 + (b - z.im) ^ 2 := by
  rw [Complex.sq_norm, Complex.normSq_apply]
  simp
  ring

/-- **L² convergence of the complex cell-averaged rule, abstract form.** Two
applications of `condExp_dyadic_tendsto_sq` (to `Re g` and `Im g`, each
measurable and bounded by `C`), glued by the Pythagorean split and
`integral_add`. -/
theorem dyadicCondExpC_tendsto_sq (μ : Measure ℝ) [IsFiniteMeasure μ]
    (g : ℝ → ℂ) (hg : Measurable g) (C : ℝ) (hC : ∀ t, ‖g t‖ ≤ C) :
    Tendsto (fun n => ∫ t, ‖dyadicCondExpC μ g n t - g t‖ ^ 2 ∂μ) atTop (𝓝 0) := by
  have hre : Measurable fun s => (g s).re := Complex.measurable_re.comp hg
  have him : Measurable fun s => (g s).im := Complex.measurable_im.comp hg
  have hCre : ∀ t, |(g t).re| ≤ C := fun t => (Complex.abs_re_le_norm _).trans (hC t)
  have hCim : ∀ t, |(g t).im| ≤ C := fun t => (Complex.abs_im_le_norm _).trans (hC t)
  have h1 := condExp_dyadic_tendsto_sq μ _ hre C hCre
  have h2 := condExp_dyadic_tendsto_sq μ _ him C hCim
  have key : ∀ n, (∫ t, ‖dyadicCondExpC μ g n t - g t‖ ^ 2 ∂μ) =
      (∫ t, (μ[fun s => (g s).re | dyadicFiltration n] t - (g t).re) ^ 2 ∂μ)
        + ∫ t, (μ[fun s => (g s).im | dyadicFiltration n] t - (g t).im) ^ 2 ∂μ := by
    intro n
    rw [← integral_add (integrable_condExp_dyadic_sub_sq μ _ hre C hCre n)
      (integrable_condExp_dyadic_sub_sq μ _ him C hCim n)]
    exact integral_congr_ae (Eventually.of_forall fun t => norm_sq_re_add_I_im_sub _ _ _)
  have h := h1.add h2
  rw [add_zero] at h
  exact h.congr fun n => (key n).symm

#check @dyadicCondExpC_tendsto_sq

/-- **L² convergence of the complex cell-averaged rule, explicit form.** The
explicit and abstract forms agree a.e. (`cellAvg_ae_eq_condExp` on each part),
so their squared-error integrals coincide and the abstract convergence
transfers. -/
theorem cellAvgC_tendsto_sq (μ : Measure ℝ) [IsFiniteMeasure μ]
    (g : ℝ → ℂ) (hg : Measurable g) (C : ℝ) (hC : ∀ t, ‖g t‖ ≤ C) :
    Tendsto (fun n => ∫ t, ‖cellAvgC μ g n t - g t‖ ^ 2 ∂μ) atTop (𝓝 0) := by
  have hre : Measurable fun s => (g s).re := Complex.measurable_re.comp hg
  have him : Measurable fun s => (g s).im := Complex.measurable_im.comp hg
  have hCre : ∀ t, |(g t).re| ≤ C := fun t => (Complex.abs_re_le_norm _).trans (hC t)
  have hCim : ∀ t, |(g t).im| ≤ C := fun t => (Complex.abs_im_le_norm _).trans (hC t)
  refine (dyadicCondExpC_tendsto_sq μ g hg C hC).congr fun n => ?_
  refine integral_congr_ae ?_
  filter_upwards [cellAvg_ae_eq_condExp μ _ hre C hCre n, cellAvg_ae_eq_condExp μ _ him C hCim n]
    with t h1 h2
  simp only [dyadicCondExpC, cellAvgC, h1, h2]

#check @cellAvgC_tendsto_sq

end Dyadic
end PhysProof

/-! ### Guards

Every public declaration rests on the three standard axioms only, and every
theorem is sorry-free. The module declares no axiom of its own. -/

assert_pure_kernel PhysProof.Dyadic.dyadicLevel
assert_pure_kernel PhysProof.Dyadic.measurable_dyadicLevel
assert_pure_kernel PhysProof.Dyadic.dyadicSigma
assert_pure_kernel PhysProof.Dyadic.dyadicLevel_eq_div
assert_pure_kernel PhysProof.Dyadic.dyadicSigma_mono
assert_pure_kernel PhysProof.Dyadic.dyadicSigma_le
assert_pure_kernel PhysProof.Dyadic.dyadicFiltration
assert_pure_kernel PhysProof.Dyadic.measurableSet_dyadicLevel_lt
assert_pure_kernel PhysProof.Dyadic.Iio_eq_iUnion_dyadicLevel_lt
assert_pure_kernel PhysProof.Dyadic.iSup_dyadicSigma
assert_pure_kernel PhysProof.Dyadic.abs_condExp_dyadic_le
assert_pure_kernel PhysProof.Dyadic.aestronglyMeasurable_condExp_dyadic_sub_sq
assert_pure_kernel PhysProof.Dyadic.integrable_condExp_dyadic_sub_sq
assert_pure_kernel PhysProof.Dyadic.condExp_dyadic_tendsto_ae
assert_pure_kernel PhysProof.Dyadic.condExp_dyadic_tendsto_sq
assert_pure_kernel PhysProof.Dyadic.dyadicOffsetPoint
assert_pure_kernel PhysProof.Dyadic.offsetSample
assert_pure_kernel PhysProof.Dyadic.dyadicLevel_zero
assert_pure_kernel PhysProof.Dyadic.dyadicOffsetPoint_zero
assert_pure_kernel PhysProof.Dyadic.dyadicOffsetPoint_half
assert_pure_kernel PhysProof.Dyadic.offsetSample_dirac_zero_not_tendsto_sq
assert_pure_kernel PhysProof.Dyadic.midpointSample_dirac_zero_not_tendsto_sq
assert_pure_kernel PhysProof.Dyadic.dyadicCellOf
assert_pure_kernel PhysProof.Dyadic.dyadicCell
assert_pure_kernel PhysProof.Dyadic.mem_dyadicCellOf_iff
assert_pure_kernel PhysProof.Dyadic.mem_dyadicCell_iff
assert_pure_kernel PhysProof.Dyadic.dyadicCell_eq_of_level_eq
assert_pure_kernel PhysProof.Dyadic.measurableSet_dyadicCellOf
assert_pure_kernel PhysProof.Dyadic.measurableSet_dyadicCell
assert_pure_kernel PhysProof.Dyadic.preimage_singleton_eq_dyadicCellOf
assert_pure_kernel PhysProof.Dyadic.dyadicCellOf_pairwise_disjoint
assert_pure_kernel PhysProof.Dyadic.cellAvgOf
assert_pure_kernel PhysProof.Dyadic.cellAvg
assert_pure_kernel PhysProof.Dyadic.cellAvg_const_on_cell
assert_pure_kernel PhysProof.Dyadic.abs_cellAvgOf_le
assert_pure_kernel PhysProof.Dyadic.abs_cellAvg_le
assert_pure_kernel PhysProof.Dyadic.measurable_cellAvg
assert_pure_kernel PhysProof.Dyadic.aestronglyMeasurable_cellAvg
assert_pure_kernel PhysProof.Dyadic.integrable_cellAvg
assert_pure_kernel PhysProof.Dyadic.setIntegral_cellAvg_dyadicCellOf
assert_pure_kernel PhysProof.Dyadic.setIntegral_cellAvg_eq
assert_pure_kernel PhysProof.Dyadic.cellAvg_ae_eq_condExp
assert_pure_kernel PhysProof.Dyadic.dyadicCondExpC
assert_pure_kernel PhysProof.Dyadic.cellAvgC
assert_pure_kernel PhysProof.Dyadic.norm_sq_re_add_I_im_sub
assert_pure_kernel PhysProof.Dyadic.dyadicCondExpC_tendsto_sq
assert_pure_kernel PhysProof.Dyadic.cellAvgC_tendsto_sq

assert_no_sorry PhysProof.Dyadic.iSup_dyadicSigma
assert_no_sorry PhysProof.Dyadic.condExp_dyadic_tendsto_ae
assert_no_sorry PhysProof.Dyadic.condExp_dyadic_tendsto_sq
assert_no_sorry PhysProof.Dyadic.offsetSample_dirac_zero_not_tendsto_sq
assert_no_sorry PhysProof.Dyadic.midpointSample_dirac_zero_not_tendsto_sq
assert_no_sorry PhysProof.Dyadic.cellAvg_ae_eq_condExp
assert_no_sorry PhysProof.Dyadic.dyadicCondExpC_tendsto_sq
assert_no_sorry PhysProof.Dyadic.cellAvgC_tendsto_sq
assert_no_sorry PhysProof.Dyadic.Iio_eq_iUnion_dyadicLevel_lt
assert_no_sorry PhysProof.Dyadic.setIntegral_cellAvg_eq
assert_no_sorry PhysProof.Dyadic.setIntegral_cellAvg_dyadicCellOf
assert_no_sorry PhysProof.Dyadic.dyadicSigma_mono
assert_no_sorry PhysProof.Dyadic.dyadicSigma_le
