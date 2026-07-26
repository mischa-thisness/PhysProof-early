/- @dashboard
id: goodhart_divergence
label: Goodhart Divergence (proxies and goals)
phase: 10
difficulty: medium
blocks: tao_icm_compiled
blockedBy: proof_pipeline
witness_level: intended
domain: metamathematics
desc: Goodhart's law and Tao's ICM 2026 goal-divergence slide, formalized. Four genuine theorems: (i) an IMMUNITY criterion — a proxy order-aligned with the goal on the whole strategy set has exactly the same maximizers, so Goodhart cannot bite; (ii) a DECOUPLING witness — an explicit pair (proxy, goal) identical on the natural regime [0,1] whose divergence off it is unbounded in BOTH directions simultaneously; (iii) the aligned-then-divergent pair, exhibiting Tao's slide-20-to-22 arc (goals share a maximizer on the historical regime and have none on the extended one); and (iv) NO FAITHFUL PROXY — if a family of goals has no common maximizer on a set, then no scalar metric that faithfully proxies all of them attains a maximum there at all.
relevance: Tao's argument that AI over-optimization makes the previously-aligned goals of mathematics diverge is Goodhart's law applied to a metric that was a good proxy inside the historical operating regime. Theorem (iv) is the sharp form: divergent goals do not merely make a proxy imperfect, they make a faithful proxy unattainable. The immunity criterion says exactly what would have to hold for a single metric to remain safe — global order-alignment, not correlation on the observed range.
diffRationale: AlignedOn / FaithfulProxy predicates over an arbitrary strategy type; immunity via isMaxOn_iff; explicit tent-function witness on ℝ with an if-then-else branch (noncomputable, Real.decidableLE); disjoint-argmax contradiction on Set.Icc. Zero sorrys, zero axioms.
ref: Goodhart (1975), "Problems of Monetary Management: The U.K. Experience"; Strathern (1997), European Review 5(3), 305–321 (the "when a measure becomes a target" phrasing); Tao, ICM 2026 public lecture, slides 20–22
url: https://en.wikipedia.org/wiki/Goodhart%27s_law
links:
  - Proof Indigestion, Compiled (paper) | https://physproof.thisness.us/proof-indigestion | paper
  - Tao, Mathematics in the age of AI (ICM 2026 slides) | https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf | paper
  - Strathern 1997, 'Improving ratings': audit in the British University system | https://doi.org/10.1017/S1062798700002660 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-26
-/

/- NARRATIVE
Tao's ICM 2026 lecture spends two slides on the shape of the danger. Slide 20:
the many goals of mathematical research "have been largely positively correlated
with each other", so "one could use one or two of these goals as proxies for the
others", and the rest could stay implicit. Slide 21: Goodhart's law. Slide 22:
"Excessive AI optimization may in fact cause the many (previously largely
aligned) goals of mathematics to diverge from each other."

This module makes that arc precise in four theorems.

IMMUNITY (`isMaxOn_iff_of_alignedOn`). If a proxy is order-aligned with the goal
across the *whole* strategy set — not merely correlated on the range you have
observed — then the proxy's maximizers are exactly the goal's. Goodhart's law
has no purchase. This is the positive result, and it names the condition that
actually matters: alignment must be global, because optimization is what takes
you outside the region where you measured the correlation.

DECOUPLING (`goodhart_decoupling`). The condition is not idle. The explicit pair
`proxy x = x` and `value x = if x ≤ 1 then x else 2 - x` is *identical* on the
natural regime `[0,1]` — a perfect proxy by any observational test run inside
it — and yet for every bound `B` there is a strategy on which the proxy exceeds
`B` while the true value falls below `−B`. Optimizing the proxy hard drives the
goal to arbitrarily bad values, and the historical data would never have shown
it.

THE DIVERGENCE ARC (`goals_share_max_on_regime`, `goals_have_no_common_max_on_extended`).
The same pair read as two *goals* reproduces Tao's slides directly: on the
historical regime they are the same function, share the maximizer `x = 1`, and
either can proxy the other; on the extended regime they have no common maximizer
at all. Nothing about the goals changed. The operating range did.

NO FAITHFUL PROXY (`no_faithful_proxy_of_no_common_optimum`). The sharp form.
Call a scalar metric *faithful* for a family of goals on a set when every
maximizer of the metric maximizes every goal. Then: if the goals have no common
maximizer on that set, no faithful metric attains a maximum there. Divergent
goals do not merely degrade a summary statistic; they make the very idea of
"optimize this one number" unrealizable. That is a stronger statement than
Goodhart's, and it is the one that bears on Tao's Goals and Values Question:
once the goals genuinely come apart, no amount of care in choosing the metric
recovers a single target, and the community has to hold several.

Honest scope: the divergence witnesses are constructed, not discovered. They
show the phenomenon is possible and unbounded, not that mathematics is in fact
in this regime — that is an empirical question the lecture also declines to
settle. The alignment notion here is ordinal (order-isomorphism of the induced
preorders), which is the right invariant for maximization and deliberately
weaker than any correlation coefficient.
-/

/- PLAIN
Suppose a school decides that **exam scores** are a good stand-in for **learning**, because for years the two rose together. This file proves three things about that move. First, the stand-in is safe only if it tracks the real thing *everywhere*, not just over the range you have watched — because pushing hard on a number is exactly what carries you outside that range. Second, it builds a concrete pair of quantities that agree perfectly on the observed range and then come apart without limit: you can drive the score as high as you like while the learning goes as low as you like. Third, and most sharply: if a community really has several goals that cannot all be best-served by the same choice, then there is no single number to optimize at all — not a bad one, none. Somebody has to keep holding all of them.
confidence: 91
breaks: the school analogy suggests the divergence is a fact about mathematics that has been measured; it has not — the witnesses here are constructed to show the phenomenon is possible and unbounded, not that we are currently in it.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="66" x2="74" y2="66" stroke="var(--text2)"/>
  <line x1="10" y1="66" x2="10" y2="10" stroke="var(--text2)"/>
  <line x1="10" y1="62" x2="38" y2="26" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="38" y1="26" x2="70" y2="14" stroke="var(--amber)" stroke-width="2.2"/>
  <line x1="38" y1="26" x2="70" y2="62" stroke="var(--red)" stroke-width="2.2" stroke-dasharray="3 2"/>
  <circle cx="38" cy="26" r="2.6" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="38" y1="26" x2="38" y2="66" stroke="var(--text3)" stroke-dasharray="2 3"/>
  <text x="12" y="76" font-size="7" fill="var(--text3)" stroke="none">regime</text>
</svg>
-/

/- REFERENCES
PAPER: Tao, "Mathematics in the age of AI", ICM 2026 public lecture (2026-07-24)
  url: https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf
  "Slide 20: the goals of mathematics 'have been largely positively correlated', so 'one could use one or two of these goals as proxies for the others'. Slide 21: Goodhart. Slide 22: 'Excessive AI optimization may in fact cause the many (previously largely aligned) goals of mathematics to diverge from each other.'"

PAPER: Goodhart, "Problems of Monetary Management: The U.K. Experience", in Papers in Monetary Economics I, Reserve Bank of Australia (1975)
  "The original statement: 'any observed statistical regularity will tend to collapse once pressure is placed upon it for control purposes.' NOT the phrasing Tao's slide quotes — see the Strathern entry."

PAPER: Strathern, "'Improving ratings': audit in the British University system", European Review 5(3) (1997), 305-321
  url: https://doi.org/10.1017/S1062798700002660
  doi: 10.1017/S1062798700002660
  "Source of the popular slogan 'when a measure becomes a target, it ceases to be a good measure', which Tao's slide 21 attributes to Goodhart. This module formalizes the Strathern form, which is the one about maximization."

PAPER: Manheim & Garrabrant, "Categorizing Variants of Goodhart's Law", arXiv:1803.04585 (2018, rev. 2019)
  url: https://arxiv.org/abs/1803.04585
  "Four distinct mechanisms behind metric overoptimization. The witness here is the regressional/extremal family: proxy and goal agree on the observed range and come apart outside it."
-/

import Mathlib.Order.Filter.Extr
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.Linarith
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.ProofEconomy.Goodhart

Goodhart's law and Tao's goal-divergence slide, as theorems. Companion paper:
*Proof Indigestion, Compiled* (`Papers/proof-indigestion/`).

## Main definitions

- `AlignedOn p v A`      : `p` and `v` induce the same order on `A`
- `FaithfulProxy p G A`  : every `p`-maximizer in `A` maximizes every goal `G i`
- `regimeValue`          : the tent `x ↦ if x ≤ 1 then x else 2 − x`
- `naturalRegime`, `extendedRegime` : `[0,1]` and `[0,2]`

## Main results

| Theorem | Reading |
|---|---|
| `isMaxOn_iff_of_alignedOn` | globally aligned proxy ⇒ identical maximizers (immunity) |
| `alignedOn_naturalRegime` | the witness pair is a *perfect* proxy on the historical regime |
| `goodhart_decoupling` | …and diverges without bound in both directions off it |
| `goals_share_max_on_regime` | Tao slide 20: on the old regime the goals share a maximizer |
| `goals_have_no_common_max_on_extended` | Tao slide 22: on the new one they have none |
| `no_faithful_proxy_of_no_common_optimum` | divergent goals ⇒ no faithful scalar metric is attained |

## Attribution note

Goodhart's 1975 statement is "any observed statistical regularity will tend to
collapse once pressure is placed upon it for control purposes." The slogan Tao
quotes — "when a measure becomes a target, it ceases to be a good measure" — is
Marilyn Strathern's 1997 generalization (*European Review* 5(3), 305–321). Both
are cited above; the theorems below formalize the Strathern form, which is the
one about maximization.
-/

namespace PhysProof.ProofEconomy

open Set

variable {S : Type*}

/-! ## Alignment and faithfulness -/

/-- `p` and `v` are **order-aligned on `A`**: they induce the same preorder on
    `A`. This is the ordinal notion of "the proxy tracks the goal", and it is
    the right one for maximization — a correlation coefficient is neither
    necessary nor sufficient. -/
def AlignedOn (p v : S → ℝ) (A : Set S) : Prop :=
  ∀ x ∈ A, ∀ y ∈ A, (p x ≤ p y ↔ v x ≤ v y)

/-- A scalar metric `p` is a **faithful proxy** for a family of goals `G` on
    `A` when every `p`-maximizer in `A` maximizes every goal. -/
def FaithfulProxy {ι : Type*} (p : S → ℝ) (G : ι → S → ℝ) (A : Set S) : Prop :=
  ∀ x ∈ A, IsMaxOn p A x → ∀ i, IsMaxOn (G i) A x

/-- **Goodhart immunity.** If the proxy is order-aligned with the goal across
    the whole set under consideration, then optimizing the proxy is optimizing
    the goal: the two have exactly the same maximizers.

    The hypothesis is the demanding part. Alignment observed on the range where
    the system has historically operated says nothing here, because optimization
    is precisely what leaves that range. -/
theorem isMaxOn_iff_of_alignedOn {p v : S → ℝ} {A : Set S}
    (h : AlignedOn p v A) {x : S} (hx : x ∈ A) :
    IsMaxOn p A x ↔ IsMaxOn v A x := by
  rw [isMaxOn_iff, isMaxOn_iff]
  constructor
  · intro hp y hy; exact (h y hy x hx).mp (hp y hy)
  · intro hv y hy; exact (h y hy x hx).mpr (hv y hy)

/-- **No faithful proxy for divergent goals.** If the goals have no common
    maximizer on `A`, then any faithful scalar metric fails to attain a maximum
    on `A` at all.

    Contrapositive reading, which is the one that bites: once a community's
    goals genuinely come apart, "optimize this single number" has no solution.
    Not a poor solution — none. -/
theorem no_faithful_proxy_of_no_common_optimum {ι : Type*} {G : ι → S → ℝ} {A : Set S}
    (hno : ¬ ∃ z ∈ A, ∀ i, IsMaxOn (G i) A z)
    (p : S → ℝ) (hf : FaithfulProxy p G A) :
    ¬ ∃ x ∈ A, IsMaxOn p A x := by
  rintro ⟨x, hx, hmax⟩
  exact hno ⟨x, hx, hf x hx hmax⟩

/-- The trivial converse direction, recorded for symmetry: a faithful proxy that
    *is* attained hands you a common optimum.

    **CONDITIONAL FORM — deliberately, and it is the whole point.** The body is
    `⟨x, hx, hf x hx hmax⟩`, an anonymous constructor projecting the hypotheses
    into the conclusion; `detect-conditional-form.py` flags it and this
    docstring is the self-annotation. There is no content to add: the lemma
    exists only so that its contrapositive,
    `no_faithful_proxy_of_no_common_optimum`, reads as the sharp statement it
    is. The theorem with content is that one, whose hypothesis (`no common
    maximizer`) is *not* its conclusion. -/
theorem common_optimum_of_faithfulProxy {ι : Type*} {p : S → ℝ} {G : ι → S → ℝ} {A : Set S}
    (hf : FaithfulProxy p G A) {x : S} (hx : x ∈ A) (hmax : IsMaxOn p A x) :
    ∃ z ∈ A, ∀ i, IsMaxOn (G i) A z :=
  ⟨x, hx, hf x hx hmax⟩

/-! ## The explicit witness: perfect inside the regime, unbounded divergence outside -/

/-- The proxy: pure quantity. (Tao's "solve as many unsolved problems as
    possible", before any of the later refinements.) -/
def countProxy (x : ℝ) : ℝ := x

/-- The true value: rises with the proxy up to `x = 1`, then falls away.

    Read as: more output helps until the downstream stages saturate, after which
    additional output subtracts from the goal (unverified claims to sift,
    unrefereed submissions, unread proofs). -/
noncomputable def regimeValue (x : ℝ) : ℝ := if x ≤ 1 then x else 2 - x

/-- The historical operating regime. -/
def naturalRegime : Set ℝ := Icc 0 1

/-- The regime optimization pushes you into. -/
def extendedRegime : Set ℝ := Icc 0 2

/-- Inside the natural regime the two functions are *literally equal*: no
    observation confined to `[0,1]` can distinguish proxy from goal. -/
theorem regimeValue_eq_on_natural {x : ℝ} (hx : x ∈ naturalRegime) :
    regimeValue x = countProxy x := by
  simp only [regimeValue, countProxy, if_pos hx.2]

/-- Hence the proxy is perfectly aligned with the goal on the natural regime. -/
theorem alignedOn_naturalRegime : AlignedOn countProxy regimeValue naturalRegime := by
  intro x hx y hy
  rw [regimeValue_eq_on_natural hx, regimeValue_eq_on_natural hy]

/-- Value of the tent beyond the peak. -/
theorem regimeValue_of_one_lt {x : ℝ} (hx : 1 < x) : regimeValue x = 2 - x := by
  simp only [regimeValue, if_neg (not_le.mpr hx)]

/-- **Goodhart decoupling, unbounded in both directions at once.** For every
    bound `B` there is a strategy whose proxy score exceeds `B` while its true
    value falls below `−B` — even though the proxy and the goal agree exactly on
    the whole natural regime (`alignedOn_naturalRegime`).

    "When a measure becomes a target, it ceases to be a good measure": here the
    measure was not merely good, it was the goal itself, on everything anyone
    had seen. -/
theorem goodhart_decoupling (B : ℝ) :
    ∃ x : ℝ, B < countProxy x ∧ regimeValue x < -B := by
  refine ⟨max (B + 3) 3, ?_, ?_⟩
  · have : B + 3 ≤ max (B + 3) 3 := le_max_left _ _
    simp only [countProxy]; linarith
  · have h3 : (3 : ℝ) ≤ max (B + 3) 3 := le_max_right _ _
    have hgt : (1 : ℝ) < max (B + 3) 3 := by linarith
    have hB : B + 3 ≤ max (B + 3) 3 := le_max_left _ _
    rw [regimeValue_of_one_lt hgt]
    linarith

/-! ## Tao's slides 20 → 22: the same pair read as two goals -/

/-- The two goals: raw count, and the value that saturates. On the historical
    regime they are the same function. -/
noncomputable def twoGoals : Bool → ℝ → ℝ
  | true => countProxy
  | false => regimeValue

/-- **Slide 20.** On the natural regime the two goals share a maximizer, so
    either can be used as a proxy for the other and the second may be left
    implicit. -/
theorem goals_share_max_on_regime :
    ∀ i, IsMaxOn (twoGoals i) naturalRegime 1 := by
  intro i
  rw [isMaxOn_iff]
  intro x hx
  cases i with
  | true => exact hx.2
  | false =>
      simp only [twoGoals]
      rw [regimeValue_eq_on_natural hx,
        regimeValue_eq_on_natural (by constructor <;> norm_num : (1:ℝ) ∈ naturalRegime)]
      exact hx.2

/-- **Slide 22.** On the extended regime — the one hard optimization takes you
    into — the two goals have *no* common maximizer. Nothing about the goals
    changed; the operating range did. -/
theorem goals_have_no_common_max_on_extended :
    ¬ ∃ z ∈ extendedRegime, ∀ i, IsMaxOn (twoGoals i) extendedRegime z := by
  rintro ⟨z, _hz, hmax⟩
  -- The count goal forces `z = 2`.
  have h2 : (2 : ℝ) ≤ z := by
    have := (isMaxOn_iff.mp (hmax true)) 2 (by constructor <;> norm_num)
    simpa [twoGoals, countProxy] using this
  -- The saturating goal, evaluated at `z = 2`, gives `0`; but `x = 1` gives `1`.
  have hz1 : (1 : ℝ) < z := by linarith
  have hval : regimeValue z = 2 - z := regimeValue_of_one_lt hz1
  have h1 := (isMaxOn_iff.mp (hmax false)) 1 (by constructor <;> norm_num)
  simp only [twoGoals] at h1
  rw [regimeValue_eq_on_natural (by constructor <;> norm_num : (1:ℝ) ∈ naturalRegime),
    hval] at h1
  simp only [countProxy] at h1
  linarith

/-- **The composite statement.** The two goals are perfectly aligned and share a
    maximizer on the historical regime; on the extended regime they have no
    common maximizer, and therefore — by `no_faithful_proxy_of_no_common_optimum` —
    no faithful scalar proxy for them attains a maximum there. -/
theorem tao_divergence :
    (∀ i, IsMaxOn (twoGoals i) naturalRegime 1) ∧
    (∀ p : ℝ → ℝ, FaithfulProxy p twoGoals extendedRegime →
      ¬ ∃ x ∈ extendedRegime, IsMaxOn p extendedRegime x) :=
  ⟨goals_share_max_on_regime,
   fun p hf => no_faithful_proxy_of_no_common_optimum goals_have_no_common_max_on_extended p hf⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (isMaxOn_iff_of_alignedOn)
#check (goodhart_decoupling)
#check (tao_divergence)

/-- Concrete instance: to push the proxy above 100 you must accept a true value
    below −100. -/
example : ∃ x : ℝ, 100 < countProxy x ∧ regimeValue x < -100 := goodhart_decoupling 100

/-- Concrete instance: the tent peaks at 1 and has fallen to 0 by `x = 2`. -/
example : regimeValue 1 = 1 ∧ regimeValue 2 = 0 := by
  constructor
  · simp [regimeValue]
  · rw [regimeValue_of_one_lt (by norm_num)]; norm_num

/-- Regression: alignment on the natural regime really is an iff in both
    directions, not a one-way bound. -/
example : ∀ x ∈ naturalRegime, ∀ y ∈ naturalRegime,
    (countProxy x ≤ countProxy y ↔ regimeValue x ≤ regimeValue y) :=
  alignedOn_naturalRegime

end PhysProof.ProofEconomy

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.ProofEconomy
assert_no_sorry isMaxOn_iff_of_alignedOn
assert_no_sorry no_faithful_proxy_of_no_common_optimum
assert_no_sorry alignedOn_naturalRegime
assert_no_sorry goodhart_decoupling
assert_no_sorry goals_share_max_on_regime
assert_no_sorry goals_have_no_common_max_on_extended
assert_no_sorry tao_divergence
assert_pure_kernel isMaxOn_iff_of_alignedOn
assert_pure_kernel no_faithful_proxy_of_no_common_optimum
assert_pure_kernel goodhart_decoupling
assert_pure_kernel tao_divergence
end PhysProof.ProofEconomy
-- ============================================================
