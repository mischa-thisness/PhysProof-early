/- @dashboard
id: starvation_bound
label: Starvation Bound (identification is counting)
phase: 10
difficulty: easy
blocks:
blockedBy: clock_representation, shannon_entropy, source_coding
witness_level: intended
domain: information_theory
desc: The counting content of Tegmark's "intelligence through starvation" (IPAM 2026 lecture, phase diagram at 5:08–7:16, description-length table at 7:47; Baek, Li & Tegmark arXiv:2410.08255v1; Baek, Liu & Tegmark, GenEFT, Phys. Rev. E 111, 035307). Three parts. (1) IDENTIFICATION IS PIGEONHOLE — identification_lower_bound: a learner that identifies every one of N hypotheses from k bits of training signal needs 2^k ≥ N, so identification_bits: log₂ N ≤ k; instantiated for function classes (function_identification_bits: d·⌊log₂ n⌋ ≤ k for maps Fin d → Fin n) and for n×n lookup tables (table_identification_bits: n²·⌊log₂ n⌋ ≤ k). (2) THE GOLDILOCKS WINDOW — the slide's description lengths as ℕ-valued definitions (genericRelationBits n², symmetricRelationBits n(n+1)/2, reflexiveRelationBits n(n−1), equivalenceBits n⌈log₂ k⌉, totalOrderBits ⌈log₂ n!⌉, completeBipartiteBits n, treeBits n⌈log₂ d⌉) plus the Cayley-table pair tableBits n²⌈log₂ n⌉ and circleBits n⌈log₂ n⌉; goldilocks_window: for n ≥ 2, circleBits n < tableBits n, and goldilocks_width: the band is exactly n(n−1)⌈log₂ n⌉ bits wide — a decoder whose capacity lies in [circleBits n, tableBits n) can hold the clock but not the table. (3) THE REVEALED FRACTION — GenEFT Eq. (3) f(m) = 1 − (1 − 1/b)^m as revealedFraction, with revealedFraction_zero, revealedFraction_lt_one, revealedFraction_mono, revealedFraction_tendsto_one and eureka_exists: for every target fraction α < 1 some sample count m reveals more than α. This is a counting model of what FITS, not a theorem about what gradient descent FINDS.
relevance: The lecture's central mechanism is that a model too small to memorise the lookup table is starved onto the structured solution, and that the number of training bits at which it "gets it" is predicted by the description length of the structure. Part (1) is the information-theoretic floor under that prediction — no learner, however clever, identifies N hypotheses from fewer than log₂ N bits; part (2) is the formal shadow of the phase diagram's Goldilocks zone, proved nonempty and measured; part (3) is the effective-theory curve GenEFT fits to real training runs, with its qualitative shape proved. The coding-theoretic reading of "b bits" is PhysProof.InformationTheory.entropy_le_expected_length and crossEntropy_coding_theorem in Foundations/InformationTheory/SourceCoding.lean.
diffRationale: Easy by design — Fintype.card_le_of_surjective plus Fintype.card_fun for the pigeonhole; Nat.clog_pos and Nat.mul_lt_mul_right for the window; Nat.mul_sub_one and Nat.add_sub_of_le for its width; pow_pos, pow_le_pow_of_le_one and tendsto_pow_atTop_nhds_zero_of_lt_one for the revealed fraction. The contribution is a precise statement of the counting claims the lecture's argument rests on. Zero sorrys, zero axioms, every theorem assert_pure_kernel-guarded.
ref: Baek, Li, Tegmark, "Generalization from Starvation: Hints of Universality in LLM Knowledge Graph Learning", arXiv:2410.08255v1 (2024); Baek, Liu, Tegmark, "GenEFT: Understanding Statics and Dynamics of Model Generalization via Effective Theory", Phys. Rev. E 111, 035307 (2025), arXiv:2402.05916, Eq. (3) and Table 2; Liu, Kitouni, Nolte, Michaud, Tegmark, Williams, "Towards Understanding Grokking", NeurIPS 2022 (arXiv:2205.10343), the phase diagram; Tegmark, IPAM 2026 lecture (YouTube nRrt7AczYV4, recorded 2026-09-01) at 5:08–7:16 and 7:47
url: https://physproof.thisness.us/extractable-fraction
links:
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
  - Tegmark, Neural network interpretability — symmetry, geometry and formal verification (IPAM 2026 lecture) | https://www.youtube.com/watch?v=nRrt7AczYV4 | video
  - Baek, Li & Tegmark 2024, Generalization from Starvation (v1) | https://arxiv.org/abs/2410.08255v1 | paper
  - Baek, Liu & Tegmark 2025, GenEFT (Phys. Rev. E 111, 035307) | https://arxiv.org/abs/2402.05916 | paper
  - Liu et al. 2022, Towards Understanding Grokking — the phase diagram | https://arxiv.org/abs/2205.10343 | paper
  - Shannon's source coding theorem (Wikipedia) | https://en.wikipedia.org/wiki/Shannon%27s_source_coding_theorem | wiki
-/

/- NARRATIVE
Between 5:08 and 7:16 of the IPAM lecture Tegmark shows the phase diagram of
Liu et al. (arXiv:2205.10343): in the plane of weight decay against decoder
learning rate a small network trained on modular addition lands in one of four
phases — comprehension, grokking, memorisation, confusion — and the structured
"clock" solution appears only in a Goldilocks band where the decoder is starved
of the capacity it would need to memorise the lookup table. At 7:47 he puts up
a table of description lengths — a generic relation on n items costs n² bits, a
symmetric one n(n+1)/2, an equivalence relation about n log₂ k, a total order
log₂ n!, and so on — and predicts that the "Eureka moment" arrives once the
model has seen about that many bits. This module proves the counting that the
prediction rests on. It is careful about what it does not prove.

IDENTIFICATION IS PIGEONHOLE (`identification_lower_bound`, `identification_bits`,
`function_identification_bits`, `table_identification_bits`). A learner is a
map from k bits of training signal to a hypothesis. If it can output every one
of N hypotheses it is a surjection from a set of size 2ᵏ, so 2ᵏ ≥ N and
k ≥ log₂ N. Nothing about the learner enters — not its architecture, not its
optimiser. Specialised to the class of all maps `Fin d → Fin n` this reads
k ≥ d·⌊log₂ n⌋, and to n×n lookup tables k ≥ n²·⌊log₂ n⌋. Reading these bits
as code lengths is `PhysProof.InformationTheory.entropy_le_expected_length` and
`crossEntropy_coding_theorem` (`Foundations/InformationTheory/SourceCoding.lean`),
which say that b bits is what a source of entropy b costs to transmit.

THE GOLDILOCKS WINDOW (`goldilocks_window`, `goldilocks_width`, and the
description-length definitions). The slide's table becomes ℕ-valued
definitions; two more entries make the phase diagram's mechanism explicit.
`tableBits n = n²·⌈log₂ n⌉` is the cost of writing an n×n Cayley table of
n-valued entries, the memorisation solution; `circleBits n = n·⌈log₂ n⌉` is the
cost of writing one angle per residue, the clock. `goldilocks_window` proves
that for n ≥ 2 the clock is strictly cheaper, and `goldilocks_width` that the
gap is exactly n(n−1)·⌈log₂ n⌉ bits. A decoder whose capacity lies in the band
[circleBits n, tableBits n) can hold the clock and cannot hold the table — the
formal shadow of the starvation band in the phase diagram. Alongside sit the
slide's other rows and two orderings among them (`symmetricRelationBits_le`,
`reflexiveRelationBits_le`, `totalOrderBits_le_circleBits`): the structured
relations really are shorter than the generic one.

THE REVEALED FRACTION (`revealedFraction` and its five theorems). GenEFT's
Eq. (3) models each sample as revealing an independent 1/b of the structure, so
the fraction revealed after m samples is f(m) = 1 − (1 − 1/b)ᵐ. We prove the
curve starts at 0, stays below 1 for b > 1, is monotone for b ≥ 1, tends to 1,
and therefore crosses every target level α < 1 at some finite m
(`eureka_exists`). The sample count at which it crosses a chosen α is the
Eureka point the lecture predicts from the description length b.

WHAT IS NOT CLAIMED. This is a counting model of what fits, not a theorem
about what gradient descent finds. The phase boundaries in the diagram are
measured, not derived; the window here is a capacity band, not a training
outcome; the revealed-fraction curve is the effective theory GenEFT fits to
runs, and its independence assumption is theirs, not proved. The honest
reading of `goldilocks_window` is: starvation is at least consistent, because
the band a starved decoder must live in is nonempty and of known width.
-/

/- PLAIN
Picture a narrow gate between two walls, and a crowd of possible explanations
trying to get through. The gate lets through only as many as its width allows:
if you have answered k yes-or-no questions, at most 2ᵏ explanations can be told
apart, and no cleverness gets round that count. Now picture a student with a
small notebook. If the notebook is large enough to copy out the whole answer
key, the student memorises and understands nothing. If it is too small even for
the underlying rule, the student is confused. In between there is a window —
room for the clock rule, one angle per number, but not for the answer key —
where the only thing that fits is the pattern itself. That window is the
"Goldilocks zone"; this file proves it is never empty once there are at least
two numbers, and measures exactly how wide it is. The last part is a leak
model: if each worked example reveals a fixed fraction of the secret, the
fraction revealed after m examples starts at zero, only ever rises, never quite
reaches the whole, and gets as close to it as you like.
confidence: 80
breaks: the notebook analogy implies the student switches to the rule once the answer key stops fitting; the theorems are a counting model of what FITS, not a dynamics theorem about what gradient descent FINDS — the phase diagram's boundaries are measured, the window here is only the capacity band, and the leak model's independence assumption is GenEFT's, not proved.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="30" width="28" height="44" rx="1.5" stroke="var(--text2)"/>
  <rect x="46" y="30" width="28" height="44" rx="1.5" stroke="var(--text2)"/>
  <line x1="6" y1="41" x2="34" y2="41" stroke="var(--text3)"/>
  <line x1="46" y1="41" x2="74" y2="41" stroke="var(--text3)"/>
  <line x1="6" y1="52" x2="34" y2="52" stroke="var(--text3)"/>
  <line x1="46" y1="52" x2="74" y2="52" stroke="var(--text3)"/>
  <line x1="6" y1="63" x2="34" y2="63" stroke="var(--text3)"/>
  <line x1="46" y1="63" x2="74" y2="63" stroke="var(--text3)"/>
  <line x1="34" y1="30" x2="46" y2="30" stroke="var(--amber)" stroke-dasharray="2 2"/>
  <circle cx="14" cy="12" r="3" stroke="var(--red)"/>
  <circle cx="27" cy="12" r="3" stroke="var(--red)"/>
  <circle cx="53" cy="12" r="3" stroke="var(--red)"/>
  <circle cx="66" cy="12" r="3" stroke="var(--red)"/>
  <circle cx="40" cy="12" r="3" fill="var(--green)" stroke="var(--green)"/>
  <line x1="40" y1="17" x2="40" y2="70" stroke="var(--green)" stroke-width="2"/>
  <path d="M35 64 L40 70 L45 64" stroke="var(--green)" stroke-width="2"/>
  <text x="33" y="26" font-size="6" fill="var(--text3)" stroke="none">2^k</text>
</svg>
-/

/- REFERENCES
PAPER: Tegmark, "Neural network interpretability: symmetry, geometry and formal verification", IPAM lecture, YouTube nRrt7AczYV4 (2026)
  url: https://www.youtube.com/watch?v=nRrt7AczYV4
  "Recorded 2026-09-01. The phase diagram and 'intelligence through starvation' at 5:08–7:16; the description-length table at 7:47."

PAPER: Baek, Li, Tegmark, "Generalization from Starvation: Hints of Universality in LLM Knowledge Graph Learning", arXiv:2410.08255v1 (2024)
  url: https://arxiv.org/abs/2410.08255v1
  doi: 10.48550/arXiv.2410.08255
  "Version 1 is cited deliberately — v2 was retitled. The starvation thesis: a model too small to memorise is forced onto the structured solution."

PAPER: Baek, Liu, Tegmark, "GenEFT: Understanding Statics and Dynamics of Model Generalization via Effective Theory", Phys. Rev. E 111, 035307 (2025)
  url: https://arxiv.org/abs/2402.05916
  doi: 10.1103/PhysRevE.111.035307
  "Eq. (3): f(m) = 1 − (1 − 1/b)^m, the revealed fraction after m samples; Table 2: b = n log₂ k for an equivalence relation with k classes, log₂ n! for a total order — `revealedFraction`, `equivalenceBits`, `totalOrderBits`."

PAPER: Liu, Kitouni, Nolte, Michaud, Tegmark, Williams, "Towards Understanding Grokking: An Effective Theory of Representation Learning", NeurIPS 2022 (2022)
  url: https://arxiv.org/abs/2205.10343
  doi: 10.48550/arXiv.2205.10343
  "The phase diagram in weight decay × decoder learning rate — comprehension / grokking / memorisation / confusion — and its Goldilocks zone: `goldilocks_window`."

PAPER: Shannon, "A Mathematical Theory of Communication", Bell System Technical Journal 27 (1948)
  url: https://doi.org/10.1002/j.1538-7305.1948.tb01338.x
  doi: 10.1002/j.1538-7305.1948.tb01338.x
  "The coding-theoretic reading of 'b bits' — already in-house as entropy_le_expected_length in Foundations/InformationTheory/SourceCoding.lean."
-/

import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-! # PhysProof.Foundations.Interpretability.StarvationBound
One-line answer: identifying N hypotheses from k bits needs 2ᵏ ≥ N (pigeonhole,
no learner escapes it); the clock costs n⌈log₂ n⌉ bits and the lookup table
n²⌈log₂ n⌉, so the starvation band between them is nonempty for n ≥ 2 and
exactly n(n−1)⌈log₂ n⌉ wide; and GenEFT's revealed fraction 1 − (1 − 1/b)ᵐ is
monotone, below 1, and tends to 1.
## Main definitions  `genericRelationBits`, `symmetricRelationBits`,
`reflexiveRelationBits`, `equivalenceBits`, `totalOrderBits`,
`completeBipartiteBits`, `treeBits`, `tableBits`, `circleBits`, `revealedFraction`
## Main results      `identification_lower_bound`, `identification_bits` — 2ᵏ ≥ N and log₂ N ≤ k;
`function_identification_bits`, `table_identification_bits` — d⌊log₂ n⌋ ≤ k and n²⌊log₂ n⌋ ≤ k;
`goldilocks_window` — circleBits n < tableBits n for n ≥ 2;
`goldilocks_width` — tableBits n = circleBits n + n(n−1)⌈log₂ n⌉;
`revealedFraction_mono`, `revealedFraction_lt_one`, `revealedFraction_tendsto_one`, `eureka_exists`.
## Why this matters  Tegmark's IPAM 2026 lecture (5:08–7:16, 7:47) argues that a
starved decoder is forced from the table onto the clock and that the Eureka
point is set by description length. These are the counting facts under that
argument, stated so the kernel checks them.
## Where it breaks   A counting model of what fits, not a dynamics theorem
about what gradient descent finds; phase boundaries are measured, not derived;
GenEFT's independence assumption is theirs, not proved here.
Provenance: s902, directed paper track "The Extractable Fraction, Compiled". -/

namespace PhysProof.Interpretability

/-! ## Part 1 — identification is pigeonhole -/

/-- **Identification lower bound.** A learner that reads `k` bits of training
    signal and can output every one of the hypotheses in `H` is a surjection
    from `Fin k → Bool` onto `H`, so `|H| ≤ 2ᵏ`. This is the pigeonhole content
    of Tegmark's "you need to train on about b bits before the Eureka moment"
    (IPAM 2026, 7:47): identifying N hypotheses needs 2ᵏ ≥ N whatever the
    learner's architecture or optimiser. -/
theorem identification_lower_bound {H : Type} [Fintype H] (k : ℕ)
    (learn : (Fin k → Bool) → H) (hs : Function.Surjective learn) :
    Fintype.card H ≤ 2 ^ k := by
  have h := Fintype.card_le_of_surjective learn hs
  simpa [Fintype.card_fun, Fintype.card_bool, Fintype.card_fin] using h

/-- **Identification in bits.** The logarithmic form of
    `identification_lower_bound`: the training signal must carry at least
    `⌊log₂ |H|⌋` bits. -/
theorem identification_bits {H : Type} [Fintype H] (k : ℕ)
    (learn : (Fin k → Bool) → H) (hs : Function.Surjective learn) :
    Nat.log 2 (Fintype.card H) ≤ k :=
  (Nat.log_mono_right (identification_lower_bound k learn hs)).trans_eq
    (Nat.log_pow one_lt_two k)

/-- **Identifying a function class.** For the class of all maps
    `Fin d → Fin n` (there are `n ^ d` of them) the bound reads
    `d · ⌊log₂ n⌋ ≤ k`: each of the `d` outputs costs `⌊log₂ n⌋` bits.
    With `d = n` this is the floor version of `circleBits`. -/
theorem function_identification_bits (n d k : ℕ) (hn : n ≠ 0)
    (learn : (Fin k → Bool) → (Fin d → Fin n)) (hs : Function.Surjective learn) :
    d * Nat.log 2 n ≤ k := by
  have h : n ^ d ≤ 2 ^ k := by
    have := identification_lower_bound k learn hs
    simpa [Fintype.card_fun, Fintype.card_fin] using this
  have h2 : 2 ^ (d * Nat.log 2 n) ≤ n ^ d := by
    rw [mul_comm d, pow_mul]
    exact Nat.pow_le_pow_left (Nat.pow_log_le_self 2 hn) d
  exact (Nat.pow_le_pow_iff_right one_lt_two).mp (h2.trans h)

/-- **Identifying a lookup table.** For the class of all `n × n` tables with
    `n`-valued entries (the memorisation solution for a binary operation on
    `n` symbols; there are `n ^ (n·n)` of them) the training signal must carry
    `n² · ⌊log₂ n⌋` bits. `tableBits` below is the ceiling version, the cost of
    *writing* such a table; the two agree when `n` is a power of two. -/
theorem table_identification_bits (n k : ℕ) (hn : n ≠ 0)
    (learn : (Fin k → Bool) → (Fin n → Fin n → Fin n)) (hs : Function.Surjective learn) :
    n * n * Nat.log 2 n ≤ k := by
  have h : n ^ (n * n) ≤ 2 ^ k := by
    have := identification_lower_bound k learn hs
    simpa [Fintype.card_fun, Fintype.card_fin, ← pow_mul] using this
  have h2 : 2 ^ (n * n * Nat.log 2 n) ≤ n ^ (n * n) := by
    rw [mul_comm (n * n), pow_mul]
    exact Nat.pow_le_pow_left (Nat.pow_log_le_self 2 hn) (n * n)
  exact (Nat.pow_le_pow_iff_right one_lt_two).mp (h2.trans h)

/-! ## Part 2 — description lengths from the 7:47 slide, and the Goldilocks window -/

/-- Description length of a generic binary relation on `n` items: one bit per
    ordered pair, `n²` (lecture 7:47, first row). -/
def genericRelationBits (n : ℕ) : ℕ := n * n

/-- Description length of a symmetric relation on `n` items: one bit per
    unordered pair including the diagonal, `n(n+1)/2` (lecture 7:47). -/
def symmetricRelationBits (n : ℕ) : ℕ := n * (n + 1) / 2

/-- Description length of a reflexive relation on `n` items: the diagonal is
    forced, leaving `n(n−1)` free off-diagonal bits (lecture 7:47). -/
def reflexiveRelationBits (n : ℕ) : ℕ := n * (n - 1)

/-- Description length of an equivalence relation on `n` items with `k`
    classes: a class label of `⌈log₂ k⌉` bits per item, `n⌈log₂ k⌉` (lecture
    7:47; GenEFT Table 2, `b = n log₂ k`). -/
def equivalenceBits (n k : ℕ) : ℕ := n * Nat.clog 2 k

/-- Description length of a total order on `n` items: one of `n!`
    permutations, `⌈log₂ n!⌉` bits (lecture 7:47; GenEFT Table 2). -/
def totalOrderBits (n : ℕ) : ℕ := Nat.clog 2 (Nat.factorial n)

/-- Description length of a complete bipartite relation on `n` items: one
    side bit per item, `n` (lecture 7:47). -/
def completeBipartiteBits (n : ℕ) : ℕ := n

/-- Description length of a tree on `n` items with (integer) mean degree `d`:
    a parent choice of about `⌈log₂ d⌉` bits per item, `n⌈log₂ d⌉`. The slide
    writes this with the average degree ⟨d⟩ and an "≈"; here `d` is taken as
    an integer parameter, so this is the slide's approximation, not a
    sharpened count. -/
def treeBits (n d : ℕ) : ℕ := n * Nat.clog 2 d

/-- Description length of an `n × n` Cayley table of `n`-valued outputs — the
    memorisation solution for a binary operation on `n` symbols: `n²` entries
    of `⌈log₂ n⌉` bits each. -/
def tableBits (n : ℕ) : ℕ := n * n * Nat.clog 2 n

/-- Description length of the clock — one angle per residue on an `n`-point
    clock, i.e. `n` residues of `⌈log₂ n⌉` bits each (the structured solution;
    see `ClockRepresentation`). -/
def circleBits (n : ℕ) : ℕ := n * Nat.clog 2 n

/-- **The Goldilocks window is nonempty.** For `n ≥ 2` the clock is strictly
    cheaper than the lookup table, so the capacity band
    `[circleBits n, tableBits n)` is nonempty: a decoder whose capacity lies in
    it can realise the structured solution but not the memorised one. This is
    the formal shadow of the phase diagram's Goldilocks zone and of
    "intelligence through starvation" (IPAM 2026, 5:08–7:16; Liu et al.
    arXiv:2205.10343; Baek, Li & Tegmark arXiv:2410.08255v1).

    Stated plainly: this is a counting model of what fits in a given number of
    bits, not a theorem about training dynamics or about which solution
    gradient descent selects. -/
theorem goldilocks_window (n : ℕ) (hn : 2 ≤ n) : circleBits n < tableBits n := by
  unfold circleBits tableBits
  have hc : 0 < Nat.clog 2 n := Nat.clog_pos one_lt_two (by omega)
  have hnn : n < n * n := by nlinarith
  exact (Nat.mul_lt_mul_right hc).mpr hnn

/-- **The width of the Goldilocks window.** The table costs exactly
    `n(n−1)⌈log₂ n⌉` bits more than the clock: `tableBits n = circleBits n +
    n(n−1)⌈log₂ n⌉` as natural numbers, for every `n`. -/
theorem goldilocks_width (n : ℕ) :
    tableBits n = circleBits n + n * (n - 1) * Nat.clog 2 n := by
  unfold tableBits circleBits
  rw [Nat.mul_sub_one, ← add_mul, Nat.add_sub_of_le (Nat.le_mul_self n)]

/-- The width as a truncated subtraction: `tableBits n − circleBits n =
    n(n−1)⌈log₂ n⌉`. -/
theorem goldilocks_width_sub (n : ℕ) :
    tableBits n - circleBits n = n * (n - 1) * Nat.clog 2 n := by
  rw [goldilocks_width]
  exact Nat.add_sub_cancel_left _ _

/-- The clock never costs more than the table, for any `n` (the non-strict
    form of `goldilocks_window`, which needs no hypothesis). -/
theorem circleBits_le_tableBits (n : ℕ) : circleBits n ≤ tableBits n := by
  rw [goldilocks_width]
  exact Nat.le_add_right _ _

/-- A symmetric relation is never longer to describe than a generic one:
    `n(n+1)/2 ≤ n²` (lecture 7:47, rows one and two). -/
theorem symmetricRelationBits_le (n : ℕ) : symmetricRelationBits n ≤ genericRelationBits n := by
  unfold symmetricRelationBits genericRelationBits
  apply Nat.div_le_of_le_mul
  have := Nat.le_mul_self n
  nlinarith

/-- A reflexive relation is never longer to describe than a generic one:
    `n(n−1) ≤ n²` (lecture 7:47, rows one and three). -/
theorem reflexiveRelationBits_le (n : ℕ) : reflexiveRelationBits n ≤ genericRelationBits n :=
  Nat.mul_le_mul_left n (Nat.sub_le n 1)

/-- A total order is never longer to describe than a clock: `⌈log₂ n!⌉ ≤
    n⌈log₂ n⌉`, because `n! ≤ nⁿ ≤ (2^⌈log₂ n⌉)ⁿ` (lecture 7:47; GenEFT
    Table 2). -/
theorem totalOrderBits_le_circleBits (n : ℕ) : totalOrderBits n ≤ circleBits n := by
  unfold totalOrderBits circleBits
  rw [Nat.clog_le_iff_le_pow one_lt_two, mul_comm n, pow_mul]
  exact (Nat.factorial_le_pow n).trans (Nat.pow_le_pow_left (Nat.le_pow_clog one_lt_two n) n)

/-! ## Part 3 — GenEFT's revealed fraction -/

/-- **The revealed fraction** (GenEFT, Baek, Liu & Tegmark, Phys. Rev. E 111,
    035307, Eq. (3)). If a structure has description length `b` bits and each
    training sample independently reveals a fraction `1/b` of it, the fraction
    revealed after `m` samples is `f(m) = 1 − (1 − 1/b)^m`. The sample count at
    which `f` crosses a chosen level `α` is the Eureka point the lecture
    predicts from the description length (IPAM 2026, 7:47). -/
noncomputable def revealedFraction (b : ℝ) (m : ℕ) : ℝ := 1 - (1 - 1 / b) ^ m

/-- Before any sample nothing is revealed. -/
theorem revealedFraction_zero (b : ℝ) : revealedFraction b 0 = 0 := by
  simp [revealedFraction]

/-- One sample reveals exactly `1/b`. -/
theorem revealedFraction_one (b : ℝ) : revealedFraction b 1 = 1 / b := by
  unfold revealedFraction
  ring

/-- For `b > 1` no finite number of samples reveals everything: the curve
    stays strictly below `1`. -/
theorem revealedFraction_lt_one (b : ℝ) (hb : 1 < b) (m : ℕ) : revealedFraction b m < 1 := by
  unfold revealedFraction
  have h0 : 0 < 1 - 1 / b := by
    have : 1 / b < 1 := by rw [div_lt_one (by linarith)]; exact hb
    linarith
  have := pow_pos h0 m
  linarith

/-- For `b ≥ 1` the revealed fraction never decreases with more samples. -/
theorem revealedFraction_mono (b : ℝ) (hb : 1 ≤ b) : Monotone (revealedFraction b) := by
  intro m n hmn
  unfold revealedFraction
  have hb0 : 0 < b := by linarith
  have h0 : 0 ≤ 1 - 1 / b := by
    have : 1 / b ≤ 1 := by rw [div_le_one hb0]; exact hb
    linarith
  have h1 : 1 - 1 / b ≤ 1 := by
    have : 0 ≤ 1 / b := by positivity
    linarith
  have := pow_le_pow_of_le_one h0 h1 hmn
  linarith

/-- For `b > 1` the revealed fraction tends to `1`: with enough samples the
    whole structure is revealed in the limit. -/
theorem revealedFraction_tendsto_one (b : ℝ) (hb : 1 < b) :
    Filter.Tendsto (revealedFraction b) Filter.atTop (nhds 1) := by
  have hb0 : 0 < b := by linarith
  have h0 : 0 ≤ 1 - 1 / b := by
    have : 1 / b ≤ 1 := by rw [div_le_one hb0]; exact hb.le
    linarith
  have h1 : 1 - 1 / b < 1 := by
    have : 0 < 1 / b := by positivity
    linarith
  have := (tendsto_pow_atTop_nhds_zero_of_lt_one h0 h1).const_sub 1
  rw [sub_zero] at this
  exact this

/-- **The Eureka point exists.** For every target level `α < 1` there is a
    finite sample count `m` after which more than `α` of the structure is
    revealed. Existence only: the theorem does not compute `m`, which GenEFT
    reads off as `m ≈ b · ln(1/(1−α))`. -/
theorem eureka_exists (b : ℝ) (hb : 1 < b) (α : ℝ) (hα : α < 1) :
    ∃ m : ℕ, α < revealedFraction b m :=
  ((revealedFraction_tendsto_one b hb).eventually (lt_mem_nhds hα)).exists

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (identification_lower_bound)
#check (identification_bits)
#check (goldilocks_window)
#check (goldilocks_width)
#check (revealedFraction_tendsto_one)
#check (eureka_exists)

/-- Concrete instance: two bits cannot identify five hypotheses. -/
example (learn : (Fin 2 → Bool) → Fin 5) : ¬ Function.Surjective learn := fun hs => by
  have h := identification_lower_bound 2 learn hs
  simp at h

/-- Concrete instance: identifying an `8 × 8` table needs at least
    `8 · 8 · 3 = 192` bits. -/
example (k : ℕ) (learn : (Fin k → Bool) → (Fin 8 → Fin 8 → Fin 8))
    (hs : Function.Surjective learn) : 192 ≤ k := by
  have h := table_identification_bits 8 k (by norm_num) learn hs
  have h8 : Nat.log 2 8 = 3 := by decide
  rw [h8] at h
  exact h

/-- Concrete instances on the `59`-point clock: `⌈log₂ 59⌉ = 6`, so the clock
    costs `354` bits, the table `20886`, and the window is `20532` bits wide. -/
example : circleBits 59 < tableBits 59 := goldilocks_window 59 (by norm_num)
example : Nat.clog 2 59 = 6 := by decide
example : circleBits 59 = 354 := by decide
example : tableBits 59 = 59 * 59 * 6 := by decide
example : tableBits 59 - circleBits 59 = 20532 := by decide
example : tableBits 59 = circleBits 59 + 59 * 58 * 6 := goldilocks_width 59

/-- Concrete instances of the revealed fraction with `b = 2`. -/
example : revealedFraction 2 1 = 1 / 2 := by norm_num [revealedFraction]
example : revealedFraction 2 3 = 7 / 8 := by norm_num [revealedFraction]
example : revealedFraction 2 3 < 1 := revealedFraction_lt_one 2 (by norm_num) 3

end PhysProof.Interpretability

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Interpretability
assert_no_sorry identification_lower_bound
assert_no_sorry identification_bits
assert_no_sorry function_identification_bits
assert_no_sorry table_identification_bits
assert_no_sorry goldilocks_window
assert_no_sorry goldilocks_width
assert_no_sorry goldilocks_width_sub
assert_no_sorry circleBits_le_tableBits
assert_no_sorry symmetricRelationBits_le
assert_no_sorry reflexiveRelationBits_le
assert_no_sorry totalOrderBits_le_circleBits
assert_no_sorry revealedFraction_zero
assert_no_sorry revealedFraction_one
assert_no_sorry revealedFraction_lt_one
assert_no_sorry revealedFraction_mono
assert_no_sorry revealedFraction_tendsto_one
assert_no_sorry eureka_exists
assert_pure_kernel identification_lower_bound
assert_pure_kernel identification_bits
assert_pure_kernel function_identification_bits
assert_pure_kernel table_identification_bits
assert_pure_kernel goldilocks_window
assert_pure_kernel goldilocks_width
assert_pure_kernel goldilocks_width_sub
assert_pure_kernel circleBits_le_tableBits
assert_pure_kernel symmetricRelationBits_le
assert_pure_kernel reflexiveRelationBits_le
assert_pure_kernel totalOrderBits_le_circleBits
assert_pure_kernel revealedFraction_zero
assert_pure_kernel revealedFraction_one
assert_pure_kernel revealedFraction_lt_one
assert_pure_kernel revealedFraction_mono
assert_pure_kernel revealedFraction_tendsto_one
assert_pure_kernel eureka_exists
end PhysProof.Interpretability
-- ============================================================
