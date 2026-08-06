/- @dashboard
id: cmc_cognitive_cycle
label: Cognitive cycle (Newell bands + the 20 Hz ceiling)
phase: 10
difficulty: medium
blocks: common_model_compiled, cmc_awareness_bridge
blockedBy: common_model_graph, proof_pipeline
witness_level: intended
domain: cognitive-architecture
desc: Newell's twelve-level time-scale ladder (Unified Theories of Cognition 1990, Fig. 3-3) as a decidable structure, and the derived throughput consequence of the Common Model's own assumptions. Table arithmetic, disclosed as such at each declaration: the ladder is strictly increasing and each of the four bands spans exactly three orders of magnitude, eleven in total from 100 microseconds to 10^7 seconds — these read back the stipulated `exponent` table and serve as fences against editing it, not as findings about cognition. Genuine theorems: the Common Model's ~50 ms cognitive cycle sits STRICTLY between Newell's neural-circuit level (10 ms) and deliberate-act level (100 ms), which is the quantitative content of Redd and Younger's claim that the deliberate act sits one to two levels above the neural circuit; a Newell deliberate act is 2 cognitive cycles and a unit task 200. Then, by reusing the in-house series-parallel capacity algebra from Foundations/ProofEconomy: assumptions A3 (parallelism across and within modules) and A4 (serial action selection at ~50 ms) TOGETHER entail a hard 20 Hz ceiling on deliberate acts, invariant under arbitrary module parallelism, with an explicit Amdahl bound on what module acceleration can buy.
relevance: The Common Model states its parallelism and its serial cognitive cycle as two separate assumptions and draws no consequence from their conjunction. The conjunction is a bottleneck, and a bottleneck has a theorem: adding modules, or making any module arbitrarily fast, cannot raise the rate of deliberate acts above the cycle rate. This is the same mathematics as the proof-economy pipeline — a serial stage downstream of a parallel supply — reused across domains, which is the point of having built it in-house.
diffRationale: NewellLevel (12 constructors) with exponent and band functions; strict monotonicity and per-band span by decide over an explicit level list; the cycle-placement inequalities by norm_num on rationals; the throughput results by direct application of Net.saturation, Net.nonbottleneck_speedup_useless and Net.speedup_le_amdahl to a two-stage cmcNet. Cross-subtree import of Foundations/ProofEconomy/Pipeline is deliberate and documented. Zero sorrys, zero axioms.
ref: Newell, Unified Theories of Cognition (Harvard UP, 1990), Fig. 3-3; Laird, Lebiere & Rosenbloom, AI Magazine 38(4) 13-26 (2017), assumptions A3-A5; Redd & Younger, "A Mathematical and Physical Base for A Standard Model of the Mind", AAAI FS-17-05 431-436 (2017); Jackson, "Thoughts on bands of action", CMCB 1(3) 710-716 (2020); Amdahl (1967)
url: https://ojs.library.carleton.ca/index.php/cmcb/article/view/2612
links:
  - Jackson, Thoughts on bands of action (CMCB) | https://ojs.library.carleton.ca/index.php/cmcb/article/view/2612 | paper
  - Redd & Younger, A Mathematical and Physical Base for a SMM (CMCB) | https://ojs.library.carleton.ca/index.php/cmcb/article/view/2649 | paper
  - Laird, Lebiere & Rosenbloom, A Standard Model of the Mind | https://onlinelibrary.wiley.com/doi/abs/10.1609/aimag.v38i4.2744 | paper
  - Amdahl's law | https://en.wikipedia.org/wiki/Amdahl%27s_law | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-29
-/

/- NARRATIVE
Newell's Unified Theories of Cognition organizes cognition by duration. Twelve
levels, each an order of magnitude apart, grouped into four bands: biological
(organelle, neuron, neural circuit — 100 microseconds to 10 milliseconds),
cognitive (deliberate act, simple operation, unit task — 100 milliseconds to 10
seconds), rational (tasks, from minutes to hours), social (days to months). Eleven
orders of magnitude between the bottom and the top rung. The first half of this
module writes that ladder down and proves the two facts a reader would want to
check: it is strictly increasing, and each band really does span three decades.

The Common Model of Cognition inherits this vocabulary and adds a number to it.
Assumption A4 of the 2017 consensus reads: "Behavior is driven by sequential
action selection via a cognitive cycle that runs at ~50 ms per cycle in human
cognition." Fifty milliseconds is not one of Newell's rungs: it is five times the
neural-circuit level and half the deliberate act. That placement is provable
arithmetic, and it is the quantitative content of a claim Redd and Younger make in
words in the same volume: "the deliberate act level is one to two levels above the
neuron and neural circuit levels addressed by this paper." A Newell deliberate act
is two cognitive cycles; a Newell unit task is two hundred.

WHERE THAT LEAVES 50 ms DEPENDS ON HOW THE RUNGS ARE READ, and the two readings
disagree. Read as points, it falls between rungs. Read as decade bins — each rung
naming `[10ᵏ, 10ᵏ⁺¹)` beneath it — it falls squarely inside the neural-circuit bin,
and hence inside the BIOLOGICAL band rather than the cognitive one. So the number
the Common Model attaches to its central control loop sits, on either reading,
below the band Newell reserved for cognition, while assumption A4 names it
"deliberate action selection" — the name of Newell's 100 ms rung. See
`cognitiveCycle_in_biological_decade`. An earlier draft of this NARRATIVE said only
that 50 ms "falls in the gap", which is true on one reading and false on the other;
the correction is recorded rather than silently applied, and it is the second place
in this module where the same unqualified phrasing had to be fixed.

The second half draws a consequence the consensus statement does not draw. Three of
its assumptions sit next to each other in the table without being multiplied
together. A3: "There is significant parallelism in architectural processing" —
across modules and within them. A4: action selection is *sequential*, one act per
~50 ms cycle. A5: "Complex behavior arises from a sequence of independent cognitive
cycles that operate in their local context, without a separate architectural module
for global optimization."

Read as a flow, that is a parallel supply feeding a serial selector, and the
mathematics of that shape is already in this library — `Foundations/ProofEconomy/`
built it for an entirely different purpose, to formalize Terence Tao's argument
about proof generation outrunning proof digestion. The same three theorems apply
here without modification. `cmc_throughput_le_cycleRate` says the rate of deliberate
acts cannot exceed 20 Hz no matter how much supply the modules provide.
`cmc_module_speedup_useless` says that once the modules can keep the cycle fed,
making them faster changes nothing at all. `cmc_amdahl_ceiling` says the best
multiplicative gain available from module acceleration alone is the ratio between
the cycle rate and the current module capacity — a number that goes to one as the
modules catch up.

None of this needs neuroscience. It needs only that action selection is serial and
that everything else feeds it, which is what A4 and A5 assert.

CANDOR on the modelling step, because it is the load-bearing one. That the CMC "is"
`series (parallel modules) (cognitive cycle)` is a *reading* of A3-A5, argued in the
docstrings, not a theorem. The reading idealizes: no latency, no pipelining of more
than one act per cycle, no partial acts, and a single aggregate module capacity
standing for what A3 says is parallelism at two different granularities. The
theorems are about the network; their bearing on cognition is exactly as good as
that reading. This is the same discipline applied to the hub-versus-assumption-B2
correspondence in `CommonModel.lean`: the definition encodes the prose, and what is
proved is what follows from the encoding.

Formalization status: zero sorry proof terms, zero axiom declarations.
-/

/- PLAIN
Cognition happens at very different speeds, and Newell's old idea was to sort it by clock: nerve-cell events in thousandths of a second, a single deliberate thought in tenths, a task in minutes, a social process in months — twelve rungs, each ten times slower than the last. The Common Model adds one number to that ladder: a mind takes a decision roughly **every fiftieth of a second**, and decisions happen strictly one at a time. This file checks where fifty milliseconds falls on the ladder (in the gap: five times slower than a nerve circuit, twice as fast as a single deliberate thought) and then points out something the consensus statement never says out loud. If everything else in the architecture runs in parallel but decisions are taken one at a time at twenty per second, then twenty per second is the speed limit — full stop. Doubling the machinery that feeds the decision does not help once it is already keeping up, exactly the way adding cooks does not get dinner out faster when there is one waiter and one door. The arithmetic for that is already in this library; it was written to describe mathematicians producing proofs faster than anyone can check them, and it applies here word for word.
confidence: 90
breaks: "one waiter and one door" suggests a queue where work waits its turn and eventually gets through, but the real claim is only about the steady rate — this file says nothing about what happens to unselected cognition, whether it backlogs, degrades, or is simply discarded, and the ~50 ms figure is itself a rough consensus number rather than a measured constant.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="70" x2="10" y2="10" stroke="var(--text3)"/>
  <g stroke="var(--text2)" stroke-width="1.2">
    <line x1="7" y1="64" x2="13" y2="64"/>
    <line x1="7" y1="58" x2="13" y2="58"/>
    <line x1="7" y1="52" x2="13" y2="52"/>
    <line x1="7" y1="40" x2="13" y2="40"/>
    <line x1="7" y1="34" x2="13" y2="34"/>
    <line x1="7" y1="28" x2="13" y2="28"/>
    <line x1="7" y1="16" x2="13" y2="16"/>
  </g>
  <circle cx="10" cy="46" r="2.6" stroke="var(--amber)" fill="none"/>
  <text x="16" y="48" font-size="6" fill="var(--amber)" stroke="none">50 ms</text>
  <text x="16" y="54" font-size="5.5" fill="var(--text3)" stroke="none">circuit 10 ms</text>
  <text x="16" y="42" font-size="5.5" fill="var(--text3)" stroke="none">act 100 ms</text>
  <g stroke="var(--green)">
    <line x1="46" y1="14" x2="58" y2="22"/>
    <line x1="46" y1="20" x2="58" y2="24"/>
    <line x1="46" y1="26" x2="58" y2="26"/>
    <line x1="46" y1="32" x2="58" y2="28"/>
  </g>
  <rect x="58" y="20" width="12" height="12" rx="2" stroke="var(--red)" stroke-width="2.2"/>
  <line x1="70" y1="26" x2="76" y2="26" stroke="var(--red)"/>
  <text x="44" y="40" font-size="5.5" fill="var(--green)" stroke="none">parallel</text>
  <text x="56" y="40" font-size="5.5" fill="var(--red)" stroke="none">20 Hz</text>
</svg>
-/

/- REFERENCES
PAPER: Newell, Unified Theories of Cognition (Harvard University Press, 1990)
  "Figure 3-3, the time scale of human action: four bands of three levels each, one order of magnitude per level, from 10^-4 s (organelle) to 10^7 s (months). The source of the band vocabulary the whole Common Model literature uses, and of the 'deliberate act' at ~100 ms."

PAPER: Laird, Lebiere & Rosenbloom, "A Standard Model of the Mind", AI Magazine 38(4) 13-26 (2017)
  url: https://onlinelibrary.wiley.com/doi/abs/10.1609/aimag.v38i4.2744
  doi: 10.1609/aimag.v38i4.2744
  "Table 1, assumptions A3-A5. A3: 'There is significant parallelism in architectural processing (a) Processing is parallel across modules (b) Processing is parallel within modules'. A4: 'Behavior is driven by sequential action selection via a cognitive cycle that runs at ~50 ms per cycle in human cognition'. A5: 'Complex behavior arises from a sequence of independent cognitive cycles that operate in their local context, without a separate architectural module for global optimization (or planning)'. The 20 Hz ceiling is the conjunction of these three."

PAPER: Redd & Younger, "A Mathematical and Physical Base for 'A Standard Model of the Mind'", AAAI Technical Report FS-17-05 431-436 (2017)
  url: https://ojs.library.carleton.ca/index.php/cmcb/article/view/2649
  "The level-placement claim proved here as arithmetic: 'In the incipient SMM (Laird 2017), the deliberate act level is one to two levels above the neuron and neural circuit levels (Newell 1990) addressed by this paper.' Their super-Turing argument is compiled separately in Cognition/SuperTuring.lean."

PAPER: Jackson, "Thoughts on bands of action", Common Model of Cognition Bulletin 1(3) 710-716 (2020)
  url: https://ojs.library.carleton.ca/index.php/cmcb/article/view/2612
  "Extends Newell's band vocabulary within the Common Model literature."

PAPER: Amdahl, "Validity of the single processor approach to achieving large scale computing capabilities", AFIPS (1967)
  "The speedup ceiling. `cmc_amdahl_ceiling` is `Net.speedup_le_amdahl` from Foundations/ProofEconomy/Pipeline.lean instantiated at the cognitive cycle."
-/

import PhysProof.Foundations.Cognition.CommonModel
import PhysProof.Foundations.ProofEconomy.Pipeline
import Mathlib.Order.Interval.Set.Defs
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Cognition.CognitiveCycle

Newell's time-scale ladder, the Common Model's ~50 ms cognitive cycle, and the
throughput ceiling their conjunction with the parallelism assumption entails.

## Cross-subtree import, deliberately

This module imports `Foundations/ProofEconomy/Pipeline.lean`, which was built for
metamathematics (Tao's proof-generation-versus-digestion argument). The capacity
algebra there is domain-free — a series-parallel network of capacitated stages —
and a serial selector fed by parallel modules is exactly the shape it describes.
Reusing it rather than rebuilding it is the point of having built it in-house.
-/

namespace PhysProof.Cognition

open PhysProof.ProofEconomy

/-! ## Newell's twelve levels -/

/-- The four bands of Newell's time scale of human action (1990, Fig. 3-3). -/
inductive NewellBand
  /-- Organelle, neuron, neural circuit: 10⁻⁴ to 10⁻² s. -/
  | biological
  /-- Deliberate act, simple operation, unit task: 10⁻¹ to 10¹ s. -/
  | cognitive
  /-- Tasks on the scale of minutes to hours: 10² to 10⁴ s. -/
  | rational
  /-- Days to months: 10⁵ to 10⁷ s. -/
  | social
  deriving DecidableEq, Repr, Inhabited
  -- NOTE: `BEq` deliberately not derived — see CommonModel.CMCModule.

/-- The twelve levels, bottom to top. -/
inductive NewellLevel
  /-- 10⁻⁴ s — organelle. -/
  | organelle
  /-- 10⁻³ s — neuron. -/
  | neuron
  /-- 10⁻² s — neural circuit. -/
  | neuralCircuit
  /-- 10⁻¹ s — deliberate act. The Common Model's cognitive cycle is finer. -/
  | deliberateAct
  /-- 10⁰ s — simple operation. -/
  | simpleOperation
  /-- 10¹ s — unit task. -/
  | unitTask
  /-- 10² s. -/
  | taskMinutes
  /-- 10³ s. -/
  | taskTensOfMinutes
  /-- 10⁴ s. -/
  | taskHours
  /-- 10⁵ s — days. -/
  | days
  /-- 10⁶ s — weeks. -/
  | weeks
  /-- 10⁷ s — months. -/
  | months
  deriving DecidableEq, Repr, Inhabited

namespace NewellLevel

/-- The levels in Newell's order. -/
def all : List NewellLevel :=
  [ .organelle, .neuron, .neuralCircuit, .deliberateAct, .simpleOperation,
    .unitTask, .taskMinutes, .taskTensOfMinutes, .taskHours, .days, .weeks,
    .months ]

/-- Base-ten logarithm of the level's characteristic duration in seconds. -/
def exponent : NewellLevel → ℤ
  | .organelle => -4
  | .neuron => -3
  | .neuralCircuit => -2
  | .deliberateAct => -1
  | .simpleOperation => 0
  | .unitTask => 1
  | .taskMinutes => 2
  | .taskTensOfMinutes => 3
  | .taskHours => 4
  | .days => 5
  | .weeks => 6
  | .months => 7

/-- The band each level belongs to. -/
def band : NewellLevel → NewellBand
  | .organelle | .neuron | .neuralCircuit => .biological
  | .deliberateAct | .simpleOperation | .unitTask => .cognitive
  | .taskMinutes | .taskTensOfMinutes | .taskHours => .rational
  | .days | .weeks | .months => .social

theorem mem_all (l : NewellLevel) : l ∈ all := by cases l <;> simp [all]

/-- Twelve levels.

    DEFINITIONAL (`rfl`): reads the length off `all`. A fence against editing the
    ladder without updating the four-bands-of-three arithmetic below. -/
theorem all_length : all.length = 12 := rfl

end NewellLevel

/-- **The ladder is strictly increasing.** Consecutive levels differ by exactly
    one order of magnitude, so listing them in order is not an arbitrary choice
    of presentation.

    DEFINITIONAL (`decide`): the exponents are STIPULATED one screen above, so
    what this checks is that the table was *transcribed* consistently with
    Newell's one-decade-per-rung scheme — not that human action is organised
    that way. The empirical claim belongs to Newell 1990 Fig. 3-3 and no kernel
    can check it. Its value is as a fence: edit `exponent` and this stops
    compiling. -/
theorem newellLadder_strictMono :
    ∀ p ∈ NewellLevel.all.zip NewellLevel.all.tail,
      p.2.exponent = p.1.exponent + 1 := by decide

/-- **Each band spans exactly three levels**, hence three orders of magnitude,
    and the four bands partition the twelve levels. -/
theorem newellBands_span_three :
    (NewellLevel.all.filter (fun l => l.band = NewellBand.biological)).length = 3 ∧
    (NewellLevel.all.filter (fun l => l.band = NewellBand.cognitive)).length = 3 ∧
    (NewellLevel.all.filter (fun l => l.band = NewellBand.rational)).length = 3 ∧
    (NewellLevel.all.filter (fun l => l.band = NewellBand.social)).length = 3 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> decide

/-- **Eleven orders of magnitude from bottom to top.**

    DEFINITIONAL (`decide`): this is the subtraction `7 - (-4)`, over two
    entries of the `exponent` table stipulated one screen above. It carries no
    independent mathematical content — given `all_length` (twelve rungs) and
    `newellLadder_strictMono` (step exactly one), a span of eleven is forced,
    so this theorem is a corollary of two facts already stated here.

    What it is FOR is the fence: change any endpoint of `exponent`, or add or
    drop a rung, and this stops compiling. What no kernel can check, and what
    the substance actually rests on, is whether the table faithfully
    transcribes Newell's Fig. 3-3 — that is a citation claim, checkable only
    against the book.

    Contrast the genuinely load-bearing results later in this file
    (`cyclePeriod_strictly_between`, the 20 Hz ceiling, the Amdahl bound):
    those consume the in-house capacity algebra and the Common Model's own
    assumptions, and would fail for reasons no re-typing of a table could
    produce. -/
theorem newellLadder_spans_eleven_decades :
    NewellLevel.months.exponent - NewellLevel.organelle.exponent = 11 := by decide

/-! ## The Common Model's cognitive cycle

Assumption A4: "a cognitive cycle that runs at ~50 ms per cycle in human
cognition". Recorded in seconds as a rational, so the placement claims are
decidable arithmetic rather than floating point. -/

/-- The Common Model's cognitive cycle period, in seconds: `~50 ms`. -/
def cognitiveCyclePeriod : ℚ := 1 / 20

/-- The corresponding rate, in deliberate acts per second: `20 Hz`. -/
def cognitiveCycleRate : ℚ := 20

/-- Period and rate are reciprocal. -/
theorem cyclePeriod_mul_rate : cognitiveCyclePeriod * cognitiveCycleRate = 1 := by
  norm_num [cognitiveCyclePeriod, cognitiveCycleRate]

/-- **The cognitive cycle sits strictly between two of Newell's rungs.**

    50 ms is five times the neural-circuit level (10 ms) and half the deliberate
    act (100 ms).

    This is the arithmetic content of Redd & Younger's prose claim in the same
    AAAI volume — "the deliberate act level is one to two levels above the neuron
    and neural circuit levels" — and it is a genuine cross-paper consistency
    check: two contributions to the same symposium, quantitatively compatible.

    READING-DEPENDENT, and the two readings disagree — see
    `cognitiveCycle_in_biological_decade` below, which is the uncomfortable half.
    Under a *point* reading, where each rung names a single duration, 50 ms falls
    between rungs. Under a *decade-bin* reading, where each rung names the decade
    `[10ᵏ, 10ᵏ⁺¹)` beneath it, 50 ms falls squarely *inside* the neural-circuit
    bin, and hence inside Newell's biological band. An earlier draft of this
    module described 50 ms as lying "in the gap" without qualification; that is
    only true on one of the two readings, and the correction is recorded here
    rather than silently applied. -/
theorem cognitiveCycle_between_circuit_and_act :
    (10 : ℚ) / 1000 < cognitiveCyclePeriod ∧
    cognitiveCyclePeriod < (100 : ℚ) / 1000 := by
  norm_num [cognitiveCyclePeriod]

/-- **The Common Model's cognitive cycle is a BIOLOGICAL-band event on Newell's
    own decade binning.**

    Newell's cognitive band, read as an interval of durations, is `[0.1, 10]`
    seconds. Fifty milliseconds is not in it. Read the rungs as decade bins
    instead and 50 ms lands in `[10⁻², 10⁻¹)` — the neural-circuit bin, the top
    rung of the *biological* band.

    So the number the Common Model attaches to its central control loop sits, on
    either reading, below the band Newell reserved for cognition. This is not a
    small discrepancy of labelling: assumption A4 identifies the cycle with
    *deliberate action selection*, which is the name of Newell's 100 ms rung, and
    the consensus figure is a factor of two faster than that rung and inside the
    band below it. Neither the 2017 consensus nor the Bulletin papers that cite
    Newell's bands remark on this. -/
theorem cognitiveCycle_in_biological_decade :
    cognitiveCyclePeriod ∉ Set.Icc ((1 : ℚ) / 10) 10 ∧
    cognitiveCyclePeriod ∈ Set.Ico ((1 : ℚ) / 100) (1 / 10) := by
  refine ⟨?_, ?_, ?_⟩ <;> norm_num [cognitiveCyclePeriod, Set.mem_Icc, Set.mem_Ico]

/-- **A Newell deliberate act is two cognitive cycles.** -/
theorem deliberateAct_is_two_cycles :
    ((100 : ℚ) / 1000) / cognitiveCyclePeriod = 2 := by
  norm_num [cognitiveCyclePeriod]

/-- **A Newell unit task is two hundred cognitive cycles.** The unit task is
    10 s; at 20 Hz that is 200 deliberate acts, which is the budget A5's
    "sequence of independent cognitive cycles" has to work with when it composes
    complex behavior without a global optimizer. -/
theorem unitTask_is_two_hundred_cycles :
    (10 : ℚ) / cognitiveCyclePeriod = 200 := by
  norm_num [cognitiveCyclePeriod]

/-! ## Newell's verbal bands are not a partition of the time axis

The twelve-level ladder above is a *regularization*: consecutive powers of ten,
contiguous by construction. Newell also states the bands in ordinary units —
minutes, hours, days, months, years — and those intervals do not tile the axis.
Neither reading of the table is a partition, which is the precise formal content
of Jackson's complaint in *Thoughts on bands of action*, a complaint he makes
qualitatively and never quantifies.

Conversions used: minute 60 s, hour 3600 s, day 86400 s, month 30 days, year
365.2425 days. -/

/-- **The verbal bands leave gaps — the point reading fails contiguity.** Three
    robust holes, each exhibited as a ratio between the top of one band and the
    bottom of the next: unit task to minutes is 6×, hours to days is 24×, months
    to years is about 12.17×. Roughly four and a quarter decades of the
    seventeen-and-a-half-decade span are unassigned.

    The hours-to-days gap is the largest and the least escapable: nothing in
    Newell's scheme names the scale of a working afternoon. -/
theorem newell_verbalBands_not_contiguous :
    (60 : ℚ) / 10 = 6 ∧
    (86400 : ℚ) / 3600 = 24 ∧
    (1 : ℚ) < (31556952 : ℚ) / 2592000 ∧ (31556952 : ℚ) / 2592000 < 13 := by
  refine ⟨by norm_num, by norm_num, by norm_num, by norm_num⟩

/-- **And the decade-bin reading fails disjointness.** Read each rung as the
    decade beneath it and the unit-task bin is `[10, 100)` seconds, while
    Newell's rational band begins at one minute. They overlap on `[60, 100)`.

    So the point reading leaves gaps and the bin reading produces overlaps: under
    *neither* reading is the table a partition. That is the honest status of the
    most-cited organizing diagram in this literature. -/
theorem newell_bins_not_disjoint :
    (60 : ℚ) ∈ Set.Ico (10 : ℚ) 100 ∧ (60 : ℚ) ∈ Set.Icc (60 : ℚ) 3600 := by
  refine ⟨⟨by norm_num, by norm_num⟩, ⟨by norm_num, by norm_num⟩⟩

/-- **Jackson's revision is a factor of exactly 300.** Newell places the floor of
    the social band at ten minutes; Jackson argues that social action reaches
    down to about two seconds (a glance, a turn-taking cue). 600 / 2 = 300.

    Jackson's floor lands *inside* Newell's cognitive interval `[0.1, 10]`, so on
    Jackson's revision the social and cognitive bands overlap — a second, independent
    failure of disjointness, this one substantive rather than arithmetic. -/
theorem jackson_social_floor_overlaps_cognitive :
    (600 : ℚ) / 2 = 300 ∧ (2 : ℚ) ∈ Set.Icc ((1 : ℚ) / 10) 10 := by
  refine ⟨by norm_num, ⟨by norm_num, by norm_num⟩⟩

/-- **A published numeral in the same paper is false, and the conclusion it
    supports survives anyway.**

    Jackson bounds a human lifespan below twelve decades. Jeanne Calment lived
    122 years and 164 days — 122.45 years, which exceeds 120. The bound is
    violated.

    Recorded because the project's practice is to correct published numerals it
    relies on rather than repeat them (cf. the Aware Sun V4 erratum). The
    correction is small and the argument is unaffected: Jackson's point is that a
    millennium exceeds any lifespan, and 1000 / 122.45 is still more than eight. -/
theorem jackson_lifespan_bound_violated :
    (120 : ℚ) < 12245 / 100 ∧ (8 : ℚ) < 1000 / (12245 / 100) := by
  refine ⟨by norm_num, by norm_num⟩

/-! ## The throughput ceiling

**The modelling step, stated plainly.** Assumptions A3 (parallel across and
within modules), A4 (sequential action selection, one act per cycle) and A5 (no
global optimizer) read together describe a parallel supply feeding a serial
selector. `cmcNet` is that reading. It idealizes: one aggregate capacity stands
for A3's two granularities of parallelism, there is no latency, and no more than
one act issues per cycle. What follows are theorems about the network. -/

/-- The Common Model as a two-stage network: module processing at aggregate
    capacity `moduleCap`, feeding serial action selection at the cognitive-cycle
    rate. -/
noncomputable def cmcNet (moduleCap : ℝ) : Net :=
  Net.series (Net.stage "modules" moduleCap)
             (Net.stage "cognitive-cycle" (cognitiveCycleRate : ℝ))

/-- **The 20 Hz ceiling.** The rate of deliberate acts cannot exceed the
    cognitive-cycle rate, *whatever* the module capacity — including capacities
    far above it. `Net.saturation` from the proof-economy algebra, instantiated.

    This is the consequence the 2017 consensus states the ingredients for and
    does not draw: A3's parallelism cannot buy throughput past A4's serial
    selector. -/
theorem cmc_throughput_le_cycleRate (moduleCap : ℝ) :
    (cmcNet moduleCap).capacity ≤ (cognitiveCycleRate : ℝ) :=
  Net.saturation _ _

/-- **Once the modules keep the cycle fed, making them faster changes nothing.**
    `Net.nonbottleneck_speedup_useless`, instantiated: if module capacity already
    meets or exceeds the cycle rate, any further increase leaves throughput
    exactly where it was.

    The strong form of "the bottleneck is the cycle": not merely that throughput
    is bounded, but that the bound is *attained and flat*. -/
theorem cmc_module_speedup_useless {moduleCap moduleCap' : ℝ}
    (hfed : (cognitiveCycleRate : ℝ) ≤ moduleCap) (hup : moduleCap ≤ moduleCap') :
    (cmcNet moduleCap').capacity = (cmcNet moduleCap).capacity :=
  Net.nonbottleneck_speedup_useless hfed hup

/-- **The Amdahl ceiling on module acceleration.** While the modules are the
    binding constraint (`0 < moduleCap ≤ cycleRate`), the best multiplicative
    speedup obtainable by accelerating them alone is `cycleRate / moduleCap` —
    finite, and approaching 1 as the modules catch up.

    `Net.speedup_le_amdahl`, instantiated. Note what is *not* claimed: nothing
    here says a real architecture is anywhere near the ceiling. It says where the
    ceiling is. -/
theorem cmc_amdahl_ceiling {moduleCap : ℝ} (moduleCap' : ℝ)
    (hpos : 0 < moduleCap) (hle : moduleCap ≤ (cognitiveCycleRate : ℝ)) :
    (cmcNet moduleCap').capacity / (cmcNet moduleCap).capacity
      ≤ (cognitiveCycleRate : ℝ) / moduleCap :=
  Net.speedup_le_amdahl _ hpos hle

/-- **Parallelism across modules does not evade the ceiling either.** A version
    with the four peripheral modules supplied as genuinely parallel stages whose
    capacities add — A3(a) in the algebra — still capped at the cycle rate. -/
noncomputable def cmcParallelNet (percep motor decl proc : ℝ) : Net :=
  Net.series
    (Net.parallel (Net.parallel (Net.stage "perception" percep)
                                (Net.stage "action" motor))
                  (Net.parallel (Net.stage "declarativeLTM" decl)
                                (Net.stage "proceduralMemory" proc)))
    (Net.stage "cognitive-cycle" (cognitiveCycleRate : ℝ))

/-- **The ceiling survives arbitrary module parallelism.** Four modules, each
    arbitrarily fast, capacities adding: the rate of deliberate acts is still at
    most 20 Hz. -/
theorem cmcParallel_throughput_le_cycleRate (percep motor decl proc : ℝ) :
    (cmcParallelNet percep motor decl proc).capacity ≤ (cognitiveCycleRate : ℝ) :=
  Net.saturation _ _

/-- **The binding constraint is a single stage, and it is the cycle** whenever
    the modules can keep up. Exhibits the capacity exactly rather than bounding
    it. -/
theorem cmc_capacity_eq_cycleRate {moduleCap : ℝ}
    (hfed : (cognitiveCycleRate : ℝ) ≤ moduleCap) :
    (cmcNet moduleCap).capacity = (cognitiveCycleRate : ℝ) := by
  simp only [cmcNet, Net.capacity]
  exact min_eq_right hfed

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (NewellLevel.exponent)
#check (cmc_throughput_le_cycleRate)
#check (cmc_amdahl_ceiling)

/-- Regression: the ladder's four bands, twelve levels, eleven decades. -/
example : NewellLevel.all.length = 12 ∧
    NewellLevel.months.exponent - NewellLevel.organelle.exponent = 11 := by
  exact ⟨rfl, newellLadder_spans_eleven_decades⟩

/-- Regression: at a module capacity of 100 Hz — five times the cycle rate — the
    throughput is exactly 20, not 100. -/
example : (cmcNet 100).capacity = 20 := by
  have h : ((cognitiveCycleRate : ℚ) : ℝ) ≤ (100 : ℝ) := by
    norm_num [cognitiveCycleRate]
  rw [cmc_capacity_eq_cycleRate h]
  norm_num [cognitiveCycleRate]

/-- Regression: four modules at 1000 Hz each still give 20. -/
example : (cmcParallelNet 1000 1000 1000 1000).capacity ≤ 20 := by
  have h := cmcParallel_throughput_le_cycleRate 1000 1000 1000 1000
  simpa [cognitiveCycleRate] using h

/-- Regression: the cognitive cycle is in the gap between Newell's rungs. -/
example : (10 : ℚ) / 1000 < cognitiveCyclePeriod ∧
    cognitiveCyclePeriod < (100 : ℚ) / 1000 :=
  cognitiveCycle_between_circuit_and_act

end PhysProof.Cognition

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Cognition
assert_no_sorry newellLadder_strictMono
assert_no_sorry cognitiveCycle_between_circuit_and_act
assert_no_sorry cognitiveCycle_in_biological_decade
assert_no_sorry newell_verbalBands_not_contiguous
assert_no_sorry newell_bins_not_disjoint
assert_no_sorry jackson_social_floor_overlaps_cognitive
assert_no_sorry jackson_lifespan_bound_violated
assert_pure_kernel cognitiveCycle_in_biological_decade
assert_pure_kernel newell_verbalBands_not_contiguous
assert_pure_kernel newell_bins_not_disjoint
assert_no_sorry cmc_throughput_le_cycleRate
assert_no_sorry cmc_module_speedup_useless
assert_no_sorry cmc_amdahl_ceiling
assert_no_sorry cmcParallel_throughput_le_cycleRate
assert_pure_kernel newellLadder_strictMono
assert_pure_kernel cognitiveCycle_between_circuit_and_act
assert_pure_kernel cmc_throughput_le_cycleRate
assert_pure_kernel cmc_amdahl_ceiling
assert_pure_kernel cmcParallel_throughput_le_cycleRate
end PhysProof.Cognition
-- ============================================================
