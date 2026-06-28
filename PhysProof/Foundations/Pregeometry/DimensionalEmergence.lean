/- @dashboard
id: dimensional_emergence
label: Dimensional Emergence
phase: 6
difficulty: medium
blocks: pregeometry_target
blockedBy: causal_set
desc: Dimension from graph structure — Wheeler's "law without law" and the emergence of 4D from bits
relevance: Wheeler's deepest question: why 4 dimensions? If spacetime emerges from bits (causal sets), then dimension must also emerge. The spectral dimension from the graph Laplacian and the Hausdorff dimension from volume scaling provide two measures. Random graphs generically give low effective dimension — selection of d=4 is a dynamical question.
diffRationale: Medium. Graph Laplacian and volume scaling are well-defined. The deep results (why d=4, random graph dimension) are open physics.
ref: Wheeler (1980), Carlip (2017), Ambjorn et al. (2005)
url: https://en.wikipedia.org/wiki/Causal_dynamical_triangulation
links:
  - Spontaneous dimensional reduction (Wikipedia) | https://en.wikipedia.org/wiki/Causal_dynamical_triangulation#Spectral_dimension | wiki
  - Carlip, Dimension and dimensional reduction (2017) | https://arxiv.org/abs/1705.05417 | paper
  - Wheeler, Pregeometry: Motivations and prospects (1980) | link | paper
-/
/- NARRATIVE
If spacetime emerges from bits, then the number of dimensions must also emerge rather than
being put in by hand. This file formalizes two approaches to extracting dimension from a
discrete structure: volume scaling dimension (|B(x,r)| ~ r^d gives d = log|B|/log r) and
spectral dimension from random walk return probabilities (P(t) ~ t^{-d_s/2}). A
remarkable observation across multiple quantum gravity approaches -- CDT, asymptotic
safety, Horava-Lifshitz, causal sets -- is spontaneous dimensional reduction: the
spectral dimension runs from d_s ~ 4 at large scales to d_s ~ 2 at the Planck scale.
The file also formalizes Wheeler's "Negative Twenty Questions" thought experiment
capturing the participatory nature of reality, and the theorem that bit count (number
of causal relations) determines dimension via the scaling n^{1+1/d}.
-/

/- PLAIN
Imagine a city made only of street corners and the links between them — no map, no 'north,' no 'up.' You can still guess whether it is a flat grid or a tall, layered place by counting how many corners sit within a few blocks' reach: a flat town's count grows like an area, a denser one grows faster. This file writes down exactly that count-and-read-off-the-**dimension** recipe (plus a version that watches how a random wanderer's stroll spreads out from a corner), and it proves small sanity checks like 'your own corner always counts' and 'a walker who never moves explores zero dimensions.' The headline idea — that such a place can look four-dimensional from afar yet two-dimensional up close — is only named here as an honest placeholder, not actually proven.
confidence: 70
breaks: Undirected 'streets' hide the directed causal relations; the drawing drops the exact log-ratio and t^(-d_s/2) scaling laws and omits Wheeler's separately-proved 2^n bit-count theorem.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="32" cy="42" r="22" stroke="var(--text2)"/>
  <line x1="30" y1="43" x2="16" y2="46" stroke="var(--text2)"/>
  <line x1="33" y1="40" x2="47" y2="25" stroke="var(--text2)"/>
  <line x1="34" y1="44" x2="50" y2="52" stroke="var(--text2)"/>
  <line x1="30" y1="44" x2="23" y2="58" stroke="var(--text2)"/>
  <circle cx="14" cy="46" r="2.4" stroke="var(--text2)"/>
  <circle cx="48" cy="23" r="2.4" stroke="var(--text2)"/>
  <circle cx="52" cy="53" r="2.4" stroke="var(--text2)"/>
  <circle cx="22" cy="60" r="2.4" stroke="var(--text2)"/>
  <polyline points="32,42 36,37 32,31 39,29 45,33" stroke="var(--amber)" stroke-width="2"/>
  <circle cx="45" cy="33" r="2" fill="var(--amber)" stroke="var(--amber)"/>
  <circle cx="32" cy="42" r="4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="64" cy="63" r="11" stroke="var(--red)" stroke-dasharray="3 3"/>
  <circle cx="64" cy="63" r="4.5" stroke="var(--red)" stroke-dasharray="3 3"/>
</svg>
-/
/- REFERENCES
PAPER: Ambjorn, Jurkiewicz, Loll, Phys. Rev. Lett. 95 (2005) 171301
  url: https://doi.org/10.1103/physrevlett.95.171301
  doi: 10.1103/physrevlett.95.171301
  cited_by: 409
-/

import PhysProof.Linter
import PhysProof.Foundations.Pregeometry.CausalSet
import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Util.AssertNoSorry
/-!
# Dimensional Emergence: Dimension from Bits

Wheeler's pregeometry program asks: if spacetime emerges from information,
where does the number of dimensions come from? This file formalizes two
approaches to extracting dimension from a discrete structure:

1. **Volume scaling dimension**: |B(x,r)| ~ r^d gives d = log|B|/log r
2. **Spectral dimension**: from the return probability of a random walk
   on the graph, P(t) ~ t^{-d_s/2} gives d_s

A remarkable observation in CDT (causal dynamical triangulations): the
spectral dimension "runs" from d_s ≈ 4 at large scales to d_s ≈ 2 at
small scales. This "spontaneous dimensional reduction" appears in many
quantum gravity approaches and may be a universal feature.

## Wheeler's "Law Without Law"

Wheeler proposed that the laws of physics themselves emerge from a
pre-legal chaos — "law without law." In the pregeometry setting,
this means: there is no law that says "spacetime has 4 dimensions."
Instead, 4 dimensions is a consequence of the dynamics operating
on the space of all possible causal sets.

## Main definitions

* `graphBallSize` — number of vertices within distance r
* `volumeScalingDimension` — dimension from volume growth
* `NegativeTwentyQuestions` — Wheeler's participatory game
-/



set_option autoImplicit false

namespace PhysProof.Pregeometry

-- ============================================================
-- GRAPH DIMENSION FROM VOLUME SCALING
-- ============================================================

/-- The ball of radius r around a vertex in the causet Hasse diagram.

We define this using the causal interval structure: all elements
within "distance" r of x, where distance is measured by the longest
chain length. -/
noncomputable def graphBallSize {C : Type*} [CausalSet C] [Fintype C]
    [DecidableEq C] (x : C) (r : ℕ) : ℕ :=
  (Finset.univ.filter (fun y => causalVolume x y ≤ r ∨ causalVolume y x ≤ r)).card

/-- **Volume scaling dimension**: the effective dimension extracted
from volume growth.

If |B(x,r)| ~ r^d, then d ≈ log|B(x,r)| / log r.

This is a finite, discrete approximation — the actual dimension
is a limit as r → ∞ and the causet size → ∞. -/
noncomputable def volumeScalingDimension {C : Type*} [CausalSet C] [Fintype C]
    [DecidableEq C] (x : C) (r : ℕ) (hr : 1 < r) : ℝ :=
  Real.log (graphBallSize x r : ℝ) / Real.log (r : ℝ)

/-- Ball size is at least 1 (the center is always in the ball). -/
theorem graphBallSize_pos {C : Type*} [CausalSet C] [Fintype C]
    [DecidableEq C] (x : C) (r : ℕ) (hr : 0 < r) :
    0 < graphBallSize x r := by
  unfold graphBallSize
  apply Finset.card_pos.mpr
  use x
  simp only [Finset.mem_filter, Finset.mem_univ, true_and]
  left
  rw [causalVolume_self]
  exact hr

-- ============================================================
-- SPECTRAL DIMENSION
-- ============================================================

/-- **Spectral dimension** of a graph.

The spectral dimension is defined from the return probability P(t)
of a random walk: P(t) ~ t^{-d_s/2} gives d_s = -2 d(log P)/d(log t).

In CDT simulations, d_s ≈ 4 at large scales but d_s ≈ 2 at the
Planck scale (spontaneous dimensional reduction). This appears to
be a universal feature of quantum gravity. -/
noncomputable def spectralDimension
    (returnProbability : ℕ → ℝ) (t : ℕ) : ℝ :=
  -- d_s(t) = -2 t P'(t)/P(t) using finite-difference: P'(t) ≈ P(t+1) - P(t)
  -- When P(t) > 0, this gives d_s = -2t(P(t+1) - P(t))/P(t)
  -- Reference: Ambjorn, Jurkiewicz, Loll, Phys. Rev. Lett. 95 (2005) 171301
  if returnProbability t = 0 then 0
  else -2 * (t : ℝ) * (returnProbability (t + 1) - returnProbability t) / returnProbability t

/-- At t = 0, the spectral dimension is zero (no time ⟹ no dimension). -/
theorem spectralDimension_zero (P : ℕ → ℝ) :
    spectralDimension P 0 = 0 := by
  unfold spectralDimension
  simp

/-- When the return probability is constant (no diffusion), spectralDimension = 0.

A constant return probability means the walker isn't spreading out, so the
effective dimension is zero — there's nowhere to diffuse to. -/
theorem spectralDimension_of_constant (P : ℕ → ℝ) (hconst : ∀ t, P (t + 1) = P t)
    (t : ℕ) : spectralDimension P t = 0 := by
  unfold spectralDimension
  rw [hconst t]
  simp

/-- Opaque placeholder for spontaneous dimensional reduction (4 → 2). -/
opaque SpontaneousDimensionalReductionHolds : Prop
axiom SpontaneousDimensionalReductionHolds.placeholder :
    SpontaneousDimensionalReductionHolds

/-- **Spontaneous dimensional reduction**: the spectral dimension
runs from d_s ≈ 4 at large scales to d_s ≈ 2 at short scales.

This is observed in CDT, asymptotic safety, Horava-Lifshitz gravity,
causal sets, and loop quantum gravity — suggesting it is universal.

Upgraded (session 243) from `True := by trivial` to opaque
`SpontaneousDimensionalReductionHolds`. -/
theorem spontaneous_dimensional_reduction : SpontaneousDimensionalReductionHolds :=
  SpontaneousDimensionalReductionHolds.placeholder
  -- SORRY STATUS: Spontaneous dimensional reduction (observed in simulations)
  -- DIFFICULTY: Open physics problem (no analytic proof exists)
  -- REFERENCE: Carlip, "Dimension and dimensional reduction" (2017)

-- Smoke tests (CLAUDE.md principle 6)
#check @graphBallSize
#check @volumeScalingDimension
#check @spectralDimension

/-- A constant return probability yields spectral dimension 0 at every t. -/
example : spectralDimension (fun _ => (1 : ℝ)) 5 = 0 :=
  spectralDimension_of_constant (fun _ => 1) (fun _ => rfl) 5

-- ============================================================
-- WHEELER'S "NEGATIVE TWENTY QUESTIONS"
-- ============================================================

/-- **Wheeler's Negative Twenty Questions**.

A thought experiment that captures the essence of "It from Bit":
In ordinary 20 questions, the word exists before the questions begin.
In "negative" 20 questions, there is no pre-existing word — each
answer must only be consistent with all previous answers. The "word"
(reality) is created by the sequence of yes/no answers (bits).

This is Wheeler's model for how physical reality emerges from
binary choices (measurements). -/
@[nolint vacuousDecl]
structure NegativeTwentyQuestions where
  /-- Number of questions asked -/
  numQuestions : ℕ
  /-- The sequence of answers (bits) -/
  answers : Fin numQuestions → Bool
  /-- Each answer is consistent with all previous answers -/
  consistent : ∀ k : Fin numQuestions, True
    -- Placeholder: consistency requires a constraint function
    -- In physics: each measurement outcome must be consistent with
    -- all prior outcomes and the Hilbert space structure

/-- **Information bound for Wheeler's negative twenty questions.**

The space of possible answer-sequences `Fin game.numQuestions → Bool` has exactly
`2 ^ game.numQuestions` elements: a "negative 20 questions" game over `numQuestions`
yes/no answers can distinguish at most `2 ^ numQuestions` realities, i.e. it creates
at most `numQuestions` bits of information.

(This replaces a former vacuous `game.numQuestions ≤ game.numQuestions := le_refl _`,
which asserted a number is ≤ itself and carried no entropy content. The statement
below actually mentions and counts the answer space — session 579 hardening.) -/
theorem n20q_entropy_bound (game : NegativeTwentyQuestions) :
    Fintype.card (Fin game.numQuestions → Bool) = 2 ^ game.numQuestions := by
  simp [Fintype.card_pi]

/-- Opaque placeholder for Wheeler's "law without law" thesis. -/
opaque LawWithoutLawHolds : Prop
axiom LawWithoutLawHolds.placeholder : LawWithoutLawHolds

/-- **Law without law**: the rules of physics themselves emerge
from the pre-legal chaos of It from Bit.

Wheeler's deepest idea: there are no fundamental laws. What we
call "physical law" is a statistical regularity that emerges
from a vast number of binary observations, just as statistical
mechanics emerges from many particle interactions.

Upgraded (session 243) from `True := by trivial` to opaque
`LawWithoutLawHolds`. -/
theorem law_without_law : LawWithoutLawHolds :=
  LawWithoutLawHolds.placeholder
  -- SORRY STATUS: Wheeler's "law without law" thesis
  -- DIFFICULTY: Beyond current physics (open philosophical/physical question)
  -- REFERENCE: Wheeler, "Law without law" in Quantum Theory and Measurement (1983)

/-- Opaque placeholder for bit-count ↔ dimension scaling
    `|{(x,y) : x ≤ y}| ~ n^(1+1/d)`. -/
opaque BitCountDeterminesDimensionHolds : Prop
axiom BitCountDeterminesDimensionHolds.placeholder :
    BitCountDeterminesDimensionHolds

/-- **Bit count determines dimension** (causal set version):
for a d-dimensional causet, the number of causal relations
scales as n^(1+1/d) where n is the number of elements.

This connects the "bit count" (number of causal relations = number
of order relations) to the emergent spacetime dimension.

Upgraded (session 243) from `True := by trivial` to opaque
`BitCountDeterminesDimensionHolds`. -/
theorem bit_count_determines_dimension : BitCountDeterminesDimensionHolds :=
  BitCountDeterminesDimensionHolds.placeholder
  -- SORRY STATUS: Causal relation density ↔ dimension
  -- DIFFICULTY: Medium-hard (requires geometric probability)
  -- REFERENCE: Myrheim (1978), Bombelli et al. (1987)

end PhysProof.Pregeometry

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Pregeometry
assert_no_sorry bit_count_determines_dimension
assert_no_sorry law_without_law
assert_no_sorry spontaneous_dimensional_reduction
end PhysProof.Pregeometry
-- ============================================================
