/- @dashboard
id: proof_pipeline
label: Proof Pipeline (capacity algebra)
phase: 10
difficulty: medium
blocks: tao_icm_compiled, exposition_channel, goodhart_divergence
blockedBy:
witness_level: intended
domain: metamathematics
desc: Terence Tao's ICM 2026 problem-solving network (generation → verification → exposition → publication → canonicalization, with a dotted digestion bypass) as a series-parallel capacity algebra. Genuine theorems: min-cut for a chain (the throughput IS one stage's capacity and is below every stage's), saturation (no upstream acceleration lifts a series above its downstream capacity), non-bottleneck invariance (raising a non-binding stage changes nothing), an Amdahl ceiling on the speedup available from accelerating generation alone, the bottleneck-migration/regime-transition statement behind "proof scarcity → proof abundance", and a discrete backlog recurrence proving the queue at an over-fed stage grows at least linearly and is unbounded. That last one is Tao's "proof indigestion", as a theorem.
relevance: Tao states the problem-solving goal as an optimization over a flow network and then argues that AI acceleration of one stage produces "impedance mismatches" downstream. That argument is a theorem about series capacity, and it needs no AI-capability hypothesis at all — which is the companion paper's thesis. The capacities here are symbolic; PhysProof's own measured stage profile is instantiated in Validation/ProofEconomyTest.lean.
diffRationale: Inductive Net (stage/series/parallel) + noncomputable capacity + stageCaps + IsChain; min-cut by structural induction (capacity_mem_chain + capacity_le_of_mem_chain, packaged as IsLeast); saturation and invariance from min_le_right / min_eq_right; Amdahl by gcongr; backlog recurrence with an induction giving k·(λ−μ) ≤ q k and an Archimedean unboundedness argument. Zero sorrys, zero axioms.
ref: Tao, "Mathematics in the age of AI", ICM 2026 public lecture (2026-07-24), slides 24–44; Ford & Fulkerson (1956), max-flow min-cut; Amdahl (1967)
url: https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf
links:
  - Proof Indigestion, Compiled (paper) | https://physproof.thisness.us/proof-indigestion | paper
  - Tao, Mathematics in the age of AI (ICM 2026 slides) | https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf | paper
  - First Proof Second Batch (arXiv:2606.18119) | https://arxiv.org/abs/2606.18119 | paper
  - Leiden Declaration on AI and Mathematics | https://leidendeclaration.ai/ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-26
-/

/- NARRATIVE
Terence Tao's ICM 2026 public lecture builds its argument on a picture: open
problems flow through proof generation, verification, exposition, publication,
and canonicalization, with a dotted "proof digestion" arrow running alongside
from verified straight to definitive. Tao says explicitly that we are "trying to
optimize the flow in the following network". This module takes that literally
and builds the smallest algebra in which the slide's claims become theorems: a
series-parallel network whose leaves are stages with capacities, where series
composition takes the minimum (a chain runs at its bottleneck) and parallel
composition adds (a bypass contributes its own capacity).

Five results carry the argument. (1) MIN-CUT FOR A CHAIN: the capacity of a
pure chain is ≤ every stage capacity AND is itself one of them — packaged as
`IsLeast`, this says the throughput of the pipeline literally IS the capacity of
some single stage. (2) SATURATION: `(series a b).capacity ≤ b.capacity` for
EVERY `a`. No acceleration of proof generation, however extreme, lifts the
end-to-end rate above the capacity of canonicalization. (3) NON-BOTTLENECK
INVARIANCE: raising a stage that is not binding changes the throughput by
exactly zero. (4) AMDAHL CEILING: the best possible speedup from accelerating
generation alone is the ratio downstream/generation — a finite number, and a
small one once generation is already fast. (5) BACKLOG: if a stage is fed faster
than it serves, its queue after k rounds is at least k·(λ−μ) and is therefore
unbounded; if it is fed no faster than it serves, the queue is identically zero.
That dichotomy is Tao's "proof indigestion" — AI-generated proofs accumulating
waiting to be verified, verified proofs waiting for a readable writeup, and so
on down the chain — and it is a theorem, not a forecast.

The modelling choice worth naming: series-min and parallel-sum is the standard
steady-state capacity algebra, and it is an IDEALIZATION. It ignores latency,
variance, batching, and the fact that the real stages are staffed by volunteers
whose willingness is itself a function of the queue. It is also, deliberately,
elementary mathematics: the content of this module is in the modelling and in
what the theorems say about Tao's argument, not in their difficulty. The
capacities are symbolic throughout — no number in this file claims to measure
anything. The measurement lives in `Validation/ProofEconomyTest.lean`, where the
First Proof second-batch results and PhysProof's own stage profile are recorded
with sources.

The one structural fact worth stressing: NONE of these theorems takes an
AI-capability hypothesis. Tao's talk is explicitly a conditional analysis
("I will ask you to assume that the Working Hypothesis holds"), but the
conclusions about the network are unconditional. What the Working Hypothesis
supplies is not the implication but its antecedent — the claim that the
generation capacity is in fact rising. See `Metatheory/TaoICM.lean` for the
conditional/unconditional pair that makes this mechanical.
-/

/- PLAIN
Picture a factory line for finished mathematics: one machine writes proofs, the next checks them, the next rewrites them so people can read them, then a publisher, then the slow human work of turning a result into the version that ends up in textbooks. The whole line can only finish work as fast as its **slowest machine**. This file proves that in the small: the line's speed is exactly one machine's speed; making a fast machine faster changes nothing; and if you upgrade the first machine while the last one stays slow, the pile of half-finished work in front of the slow machine grows forever — it never settles, it just gets taller. There is also a side conveyor that skips a few steps, and it helps only by as much as it can itself carry.
confidence: 88
breaks: the factory picture makes the stages look independent and the capacities look fixed, but the real "machines" are volunteer referees and textbook authors whose throughput drops as the pile grows — a feedback the algebra does not model — and the numbers here are symbolic, not measured.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="4" y="20" width="13" height="11" rx="2" stroke="var(--green)"/>
  <rect x="24" y="20" width="13" height="11" rx="2" stroke="var(--green)"/>
  <rect x="44" y="20" width="13" height="11" rx="2" stroke="var(--amber)"/>
  <rect x="64" y="20" width="12" height="11" rx="2" stroke="var(--red)"/>
  <line x1="17" y1="25.5" x2="23" y2="25.5" stroke="var(--text2)"/>
  <line x1="37" y1="25.5" x2="43" y2="25.5" stroke="var(--text2)"/>
  <line x1="57" y1="25.5" x2="63" y2="25.5" stroke="var(--text2)"/>
  <path d="M24 33 C 34 46, 54 46, 64 33" stroke="var(--text2)" stroke-dasharray="2.5 2.5"/>
  <line x1="52" y1="56" x2="60" y2="56" stroke="var(--red)"/>
  <line x1="52" y1="61" x2="62" y2="61" stroke="var(--red)"/>
  <line x1="52" y1="66" x2="66" y2="66" stroke="var(--red)"/>
  <line x1="52" y1="71" x2="70" y2="71" stroke="var(--red)"/>
  <line x1="48" y1="53" x2="48" y2="74" stroke="var(--text2)"/>
</svg>
-/

/- REFERENCES
PAPER: Tao, "Mathematics in the age of AI", ICM 2026 public lecture (2026-07-24)
  url: https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf
  "The source. Slide 24: 'We are now trying to optimize the flow in the following network.' Slide 43: the five-stage chain plus the dotted digestion bypass this module models. Slide 44: 'impedance mismatches' and the transition from proof scarcity to proof abundance."

PAPER: Ford & Fulkerson, "Maximal Flow Through a Network", Canad. J. Math. 8 (1956), 399-404
  url: https://doi.org/10.4153/CJM-1956-045-5
  doi: 10.4153/CJM-1956-045-5
  "Max-flow min-cut. `Net.chain_capacity_isLeast` is the specialization to a chain, where every cut is a single stage — proved here directly by structural induction rather than derived from the general theorem."

PAPER: Amdahl, "Validity of the Single Processor Approach to Achieving Large Scale Computing Capabilities", AFIPS Conf. Proc. 30 (1967), 483-485
  url: https://doi.org/10.1145/1465482.1465560
  doi: 10.1145/1465482.1465560
  "The speedup ceiling from accelerating one part of a serial process. `Net.speedup_le_amdahl` is the two-stage capacity form: the best available gain from accelerating generation alone is downstream/generation."

PAPER: Abouzaid, Srivastava, Ward & Williams, "First Proof Second Batch", arXiv:2606.18119 (2026)
  url: https://arxiv.org/abs/2606.18119
  "The one capability data point Tao's slide 14 leans on. Recorded with sources in PhysProof/Validation/ProofEconomyTest.lean; not used as a hypothesis anywhere in this module."
-/

import Mathlib.Order.MinMax
import Mathlib.Data.Real.Archimedean
import Mathlib.Tactic.GCongr
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.ProofEconomy.Pipeline

Terence Tao's ICM 2026 problem-solving network as a series-parallel capacity
algebra. Companion paper: *Proof Indigestion, Compiled*
(`Papers/proof-indigestion/`).

## The network Tao draws (slide 43)

```
Open problems ──generation──▶ Unverified ──verification──▶ Verified
                                                              │
     ┌────────────────── exposition ◀──────────────────────────┘
     ▼                                        ⋱ (digestion, dotted)
Well-written ──publication──▶ Accepted ──canonicalization──▶ Definitive
```

## Main definitions

- `Net`               : series-parallel networks with named, capacitated stages
- `Net.capacity`      : series takes `min` (the bottleneck), parallel takes `+`
- `Net.stageCaps`     : the leaf capacities, in order
- `Net.IsChain`       : the parallel-free (pure series) fragment
- `backlog λ μ k`     : the discrete queue after `k` rounds at arrival `λ`, service `μ`
- `taoChain`, `taoNet`: the slide-43 topology, with symbolic capacities

## Main results

| Theorem | Reading |
|---|---|
| `Net.chain_capacity_isLeast` | the chain's throughput **is** one stage's capacity, and is below all |
| `Net.saturation` | no upstream acceleration lifts a series above its downstream capacity |
| `Net.nonbottleneck_speedup_useless` | raising a non-binding stage changes throughput by exactly zero |
| `Net.speedup_le_amdahl` | the best speedup from accelerating one stage is `downstream / that stage` |
| `bottleneck_migrates` | scarcity → abundance: the binding constraint moves downstream |
| `backlog_ge_linear`, `backlog_unbounded` | over-fed stage ⇒ queue grows at least linearly, without bound |
| `backlog_eq_zero_of_le` | adequately-fed stage ⇒ queue stays empty (the sharp dichotomy) |

## Honest scope

The algebra is a steady-state idealization (no latency, no variance, no
queue-dependent volunteer effort) and the theorems are elementary. The content
is the modelling, not the difficulty. **Every capacity in this file is
symbolic**; no number here measures anything. Measurements live in
`PhysProof/Validation/ProofEconomyTest.lean`.

None of these results takes an AI-capability hypothesis — see
`Metatheory/TaoICM.lean` for the conditional/unconditional pair.
-/

namespace PhysProof.ProofEconomy

/-! ## The capacity algebra -/

/-- A series-parallel network of capacitated, named stages.

`stage n c` is a single processing stage called `n` with throughput capacity
`c` (work units per unit time). `series` composes stages end to end;
`parallel` runs two sub-networks side by side. -/
inductive Net where
  /-- A single named stage with a throughput capacity. -/
  | stage : String → ℝ → Net
  /-- Run `a`, then `b` (a chain: throughput is the bottleneck). -/
  | series : Net → Net → Net
  /-- Run `a` and `b` side by side (a bypass: capacities add). -/
  | parallel : Net → Net → Net

instance : Inhabited Net := ⟨.stage "" 0⟩

/-- Steady-state throughput capacity: **a chain runs at its bottleneck**
    (`min`), **parallel paths add** (`+`). -/
noncomputable def Net.capacity : Net → ℝ
  | .stage _ c => c
  | .series a b => min a.capacity b.capacity
  | .parallel a b => a.capacity + b.capacity

/-- The leaf capacities of a network, in left-to-right order. -/
def Net.stageCaps : Net → List ℝ
  | .stage _ c => [c]
  | .series a b => a.stageCaps ++ b.stageCaps
  | .parallel a b => a.stageCaps ++ b.stageCaps

/-- The parallel-free fragment: a pure chain, which is what Tao's solid
    arrows draw. -/
def Net.IsChain : Net → Prop
  | .stage _ _ => True
  | .series a b => a.IsChain ∧ b.IsChain
  | .parallel _ _ => False

/-! ## Min-cut for a chain

The two lemmas below say, together, that a chain's capacity is the *minimum*
of its stage capacities — it is below every stage, and it is attained at one.
For a chain, every cut is a single stage, so this is the max-flow/min-cut
theorem specialized to the shape Tao draws. -/

/-- A network containing a parallel node is not a chain (`IsChain` returns
    `False` there, so the negation is the identity). -/
theorem Net.not_isChain_parallel (a b : Net) : ¬ (Net.parallel a b).IsChain := id

/-- A chain's capacity is at most every one of its stage capacities. -/
theorem Net.capacity_le_of_mem_chain :
    ∀ {n : Net}, n.IsChain → ∀ c ∈ n.stageCaps, n.capacity ≤ c := by
  intro n
  induction n with
  | stage s c =>
      intro _ x hx
      have hxc : x = c := by simpa [Net.stageCaps] using hx
      rw [hxc]
      exact le_rfl
  | series a b iha ihb =>
      intro h x hx
      obtain ⟨ha, hb⟩ := h
      simp only [Net.stageCaps, List.mem_append] at hx
      rcases hx with hx | hx
      · exact le_trans (min_le_left _ _) (iha ha x hx)
      · exact le_trans (min_le_right _ _) (ihb hb x hx)
  | parallel a b _ _ =>
      intro h
      exact absurd h (Net.not_isChain_parallel a b)

/-- A chain's capacity **is** one of its stage capacities: the bottleneck is a
    real stage, not an average. -/
theorem Net.capacity_mem_chain :
    ∀ {n : Net}, n.IsChain → n.capacity ∈ n.stageCaps := by
  intro n
  induction n with
  | stage s c => intro _; simp [Net.capacity, Net.stageCaps]
  | series a b iha ihb =>
      intro h
      obtain ⟨ha, hb⟩ := h
      simp only [Net.capacity, Net.stageCaps, List.mem_append]
      rcases min_choice a.capacity b.capacity with hm | hm
      · rw [hm]; exact Or.inl (iha ha)
      · rw [hm]; exact Or.inr (ihb hb)
  | parallel a b _ _ =>
      intro h
      exact absurd h (Net.not_isChain_parallel a b)

/-- **Min-cut for a chain.** The throughput of a pure chain is the least of its
    stage capacities: it is attained at some stage and no stage lies below it.

    This is the formal content of "the pipeline runs at the speed of its slowest
    step" — and the reason Tao's argument about impedance mismatches is a
    theorem rather than an intuition. -/
theorem Net.chain_capacity_isLeast {n : Net} (h : n.IsChain) :
    IsLeast {c : ℝ | c ∈ n.stageCaps} n.capacity :=
  ⟨capacity_mem_chain h, fun _ hc => capacity_le_of_mem_chain h _ hc⟩

/-! ## Saturation, invariance, and the Amdahl ceiling -/

/-- `min_le_left`, named for what it says here. -/
theorem Net.series_le_left (a b : Net) : (Net.series a b).capacity ≤ a.capacity :=
  min_le_left _ _

/-- **Saturation.** For *every* upstream network `a`, the series capacity is at
    most the downstream capacity. No acceleration of proof generation, however
    extreme, lifts end-to-end output above the capacity of canonicalization. -/
theorem Net.saturation (b : Net) : ∀ a : Net, (Net.series a b).capacity ≤ b.capacity :=
  fun _ => min_le_right _ _

/-- **Non-bottleneck invariance.** If the downstream stage is already the
    binding constraint (`b ≤ a`), then replacing `a` by anything at least as
    fast leaves the throughput *exactly* unchanged — not improved a little,
    unchanged. -/
theorem Net.nonbottleneck_speedup_useless {a a' b : Net}
    (hb : b.capacity ≤ a.capacity) (ha : a.capacity ≤ a'.capacity) :
    (Net.series a' b).capacity = (Net.series a b).capacity := by
  simp only [Net.capacity]
  rw [min_eq_right (le_trans hb ha), min_eq_right hb]

/-- **The Amdahl ceiling for a two-stage chain.** If the upstream stage is
    currently binding (`0 < a ≤ b`), the *best possible* multiplicative speedup
    obtainable by accelerating it alone is `b / a` — finite, and small once `a`
    is already close to `b`. -/
theorem Net.speedup_le_amdahl {a b : Net} (a' : Net)
    (hpos : 0 < a.capacity) (hle : a.capacity ≤ b.capacity) :
    (Net.series a' b).capacity / (Net.series a b).capacity
      ≤ b.capacity / a.capacity := by
  have hden : (Net.series a b).capacity = a.capacity := by
    simp only [Net.capacity]; exact min_eq_left hle
  rw [hden]
  gcongr
  exact Net.saturation b a'

/-- **A bypass contributes exactly its own capacity.** Tao draws proof digestion
    as a dotted arrow running from verified solutions straight to definitive
    ones, alongside the explicit exposition → publication → canonicalization
    chain. In the algebra it is a parallel edge, and parallel edges add. -/
theorem Net.parallel_capacity (a b : Net) :
    (Net.parallel a b).capacity = a.capacity + b.capacity := rfl

/-- A bypass helps, but only by as much as it can itself carry. -/
theorem Net.bypass_gain (main bypass : Net) :
    (Net.parallel main bypass).capacity - main.capacity = bypass.capacity := by
  simp [Net.capacity]

/-! ## The regime transition: proof scarcity → proof abundance -/

/-- **Bottleneck migration.** With a downstream capacity `d` held fixed, the
    two-stage throughput equals the upstream capacity while the upstream is
    slower, and equals the downstream capacity from the crossing point onward —
    after which every further upstream gain is absorbed with no effect.

    This is Tao's "we will transition from an era of proof scarcity to an era of
    proof abundance": the binding constraint does not disappear when generation
    gets fast, it *moves downstream*, where it is much harder to relieve. -/
theorem bottleneck_migrates (g d : ℝ) :
    (g ≤ d → (Net.series (.stage "generation" g) (.stage "downstream" d)).capacity = g) ∧
    (d ≤ g → (Net.series (.stage "generation" g) (.stage "downstream" d)).capacity = d) ∧
    (∀ g' : ℝ, d ≤ g' →
      (Net.series (.stage "generation" g') (.stage "downstream" d)).capacity = d) := by
  refine ⟨fun h => ?_, fun h => ?_, fun g' h => ?_⟩ <;>
    simp only [Net.capacity] <;>
    [exact min_eq_left h; exact min_eq_right h; exact min_eq_right h]

/-! ## Backlog: "proof indigestion" as a theorem

A stage fed at rate `arrival` and serving at rate `service`, in discrete
rounds, with work that cannot be un-queued. -/

/-- The queue in front of a stage after `k` rounds: each round adds `arrival`
    and removes up to `service`, and the queue never goes negative. -/
noncomputable def backlog (arrival service : ℝ) : ℕ → ℝ
  | 0 => 0
  | k + 1 => max 0 (backlog arrival service k + arrival - service)

/-- Queues are nonnegative. -/
theorem backlog_nonneg (arrival service : ℝ) : ∀ k, 0 ≤ backlog arrival service k
  | 0 => le_rfl
  | _ + 1 => le_max_left _ _

/-- **The adequate half of the dichotomy.** A stage fed no faster than it serves
    never accumulates anything: the queue is identically zero. -/
theorem backlog_eq_zero_of_le {arrival service : ℝ} (h : arrival ≤ service) :
    ∀ k, backlog arrival service k = 0
  | 0 => rfl
  | k + 1 => by
      rw [backlog, backlog_eq_zero_of_le h k]
      exact max_eq_left (by linarith)

/-- **The over-fed half.** If the arrival rate exceeds the service rate, the
    queue after `k` rounds is at least `k · (arrival − service)`. -/
theorem backlog_ge_linear {arrival service : ℝ} (h : service ≤ arrival) :
    ∀ k : ℕ, (k : ℝ) * (arrival - service) ≤ backlog arrival service k
  | 0 => by simp [backlog]
  | k + 1 => by
      have ih := backlog_ge_linear h k
      have : ((k : ℝ) + 1) * (arrival - service)
          ≤ backlog arrival service k + arrival - service := by
        have : (k : ℝ) * (arrival - service) + (arrival - service)
            ≤ backlog arrival service k + (arrival - service) := by linarith
        nlinarith [ih]
      rw [backlog]
      refine le_trans ?_ (le_max_right _ _)
      push_cast
      linarith [this]

/-- **Proof indigestion.** If a stage is fed strictly faster than it serves, its
    queue is unbounded: for every bound `B` there is a round at which the
    backlog exceeds it.

    Tao: "AI-generated proofs will accumulate waiting to be verified. Many
    verified AI-generated proofs will await a readable writeup." That is this
    theorem, applied at whichever stage is first over-fed. -/
theorem backlog_unbounded {arrival service : ℝ} (h : service < arrival) (B : ℝ) :
    ∃ k : ℕ, B < backlog arrival service k := by
  have hpos : 0 < arrival - service := by linarith
  obtain ⟨k, hk⟩ := exists_nat_gt (B / (arrival - service))
  refine ⟨k, lt_of_lt_of_le ?_ (backlog_ge_linear h.le k)⟩
  have := (div_lt_iff₀ hpos).mp hk
  linarith

/-! ## The slide-43 topology, with symbolic capacities

Every capacity below is a free variable. Nothing in this section claims to
measure anything; the measurements are in `Validation/ProofEconomyTest.lean`. -/

/-- Tao's solid-arrow chain: generation → verification → exposition →
    publication → canonicalization. -/
noncomputable def taoChain (gen ver expo pub canon : ℝ) : Net :=
  .series (.stage "proof generation" gen)
    (.series (.stage "proof verification" ver)
      (.series (.stage "proof exposition" expo)
        (.series (.stage "proof publication" pub)
          (.stage "proof canonicalization" canon))))

/-- The full slide-43 network: the solid chain, plus the dotted "proof
    digestion" arrow running in parallel from verified solutions to definitive
    ones. -/
noncomputable def taoNet (gen ver expo pub canon dig : ℝ) : Net :=
  .series (.series (.stage "proof generation" gen) (.stage "proof verification" ver))
    (.parallel
      (.series (.stage "proof exposition" expo)
        (.series (.stage "proof publication" pub)
          (.stage "proof canonicalization" canon)))
      (.stage "proof digestion" dig))

/-- The solid chain is parallel-free, so min-cut applies to it. -/
theorem taoChain_isChain (gen ver expo pub canon : ℝ) :
    (taoChain gen ver expo pub canon).IsChain := by
  refine ⟨trivial, ⟨trivial, ⟨trivial, ⟨trivial, trivial⟩⟩⟩⟩

/-- The chain's capacity, computed. -/
theorem taoChain_capacity (gen ver expo pub canon : ℝ) :
    (taoChain gen ver expo pub canon).capacity
      = min gen (min ver (min expo (min pub canon))) := rfl

/-- **The end-to-end rate of definitive mathematics is at most the
    canonicalization rate** — for any generation, verification, exposition and
    publication capacities whatsoever.

    Tao: canonicalization "is the slowest stage of all … the stage least
    amenable to optimization by AI tools. But it is the most valuable part of
    the entire process." -/
theorem taoChain_le_canonicalization (gen ver expo pub canon : ℝ) :
    (taoChain gen ver expo pub canon).capacity ≤ canon := by
  rw [taoChain_capacity]
  exact le_trans (min_le_right _ _) (le_trans (min_le_right _ _)
    (le_trans (min_le_right _ _) (min_le_right _ _)))

/-- **Accelerating generation alone saturates.** However large `gen'` grows, the
    chain's capacity stays below every downstream capacity. -/
theorem taoChain_generation_saturates (ver expo pub canon : ℝ) :
    ∀ gen' : ℝ, (taoChain gen' ver expo pub canon).capacity
      ≤ min ver (min expo (min pub canon)) := by
  intro gen'
  rw [taoChain_capacity]
  exact min_le_right _ _

/-- **The digestion bypass, computed.** The dotted arrow adds its own capacity
    to the explicit exposition→publication→canonicalization path, and the whole
    thing is still capped by generation-and-verification upstream. -/
theorem taoNet_capacity (gen ver expo pub canon dig : ℝ) :
    (taoNet gen ver expo pub canon dig).capacity
      = min (min gen ver) (min expo (min pub canon) + dig) := rfl

/-- The bypass cannot rescue a starved upstream: the full network is still
    capped by verification. -/
theorem taoNet_le_verification (gen ver expo pub canon dig : ℝ) :
    (taoNet gen ver expo pub canon dig).capacity ≤ ver := by
  rw [taoNet_capacity]
  exact le_trans (min_le_left _ _) (min_le_right _ _)

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (Net.chain_capacity_isLeast)
#check (backlog_unbounded)
#check (bottleneck_migrates)

/-- Concrete instance: a chain whose slowest stage is the last one runs at that
    stage's capacity, exactly. -/
example : (taoChain 100 50 20 10 1).capacity = 1 := by norm_num [taoChain_capacity]

/-- Concrete instance: multiplying the generation capacity by one thousand
    changes the end-to-end rate by nothing at all. -/
example : (taoChain 100000 50 20 10 1).capacity = (taoChain 100 50 20 10 1).capacity := by
  norm_num [taoChain_capacity]

/-- Concrete instance: a digestion bypass of capacity `3` alongside a
    downstream path of capacity `1` triples the delivery of definitive
    solutions — up to the upstream cap of `50`. -/
example : (taoNet 100 50 20 10 1 3).capacity = 4 := by norm_num [taoNet_capacity]

/-- Concrete instance: a stage fed at 10 and serving at 1 has a backlog of at
    least 90 after ten rounds. -/
example : (90 : ℝ) ≤ backlog 10 1 10 := by
  have h := backlog_ge_linear (arrival := (10 : ℝ)) (service := 1) (by norm_num) 10
  norm_num at h
  linarith

/-- Regression: the adequate/over-fed dichotomy is sharp at equality. -/
example : ∀ k, backlog 7 7 k = 0 := backlog_eq_zero_of_le le_rfl

end PhysProof.ProofEconomy

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.ProofEconomy
assert_no_sorry Net.chain_capacity_isLeast
assert_no_sorry Net.saturation
assert_no_sorry Net.nonbottleneck_speedup_useless
assert_no_sorry Net.speedup_le_amdahl
assert_no_sorry bottleneck_migrates
assert_no_sorry backlog_ge_linear
assert_no_sorry backlog_unbounded
assert_no_sorry backlog_eq_zero_of_le
assert_no_sorry taoChain_le_canonicalization
assert_no_sorry taoChain_generation_saturates
assert_no_sorry taoNet_le_verification
assert_pure_kernel Net.chain_capacity_isLeast
assert_pure_kernel bottleneck_migrates
assert_pure_kernel backlog_unbounded
assert_pure_kernel taoChain_le_canonicalization
end PhysProof.ProofEconomy
-- ============================================================
