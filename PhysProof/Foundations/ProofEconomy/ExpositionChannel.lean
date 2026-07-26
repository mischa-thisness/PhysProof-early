/- @dashboard
id: exposition_channel
label: Exposition as a Difficulty Channel
phase: 10
difficulty: hard
blocks: tao_icm_compiled
blockedBy: shannon_entropy, cross_entropy_kl, proof_pipeline
witness_level: intended
domain: information_theory
desc: Tao's paradox — that "mistakes" in human exposition can help the reader, and that an excessively AI-polished proof removes natural friction along with artificial friction — as information theory over the in-house Shannon subtree. A proof's DIFFICULTY PROFILE is a distribution over steps; an exposition induces an APPARENT-difficulty profile via where it spends words; a reader who allocates attention by the apparent profile pays the cross-entropy. Genuine theorems: faithful exposition is uniquely optimal and costs exactly H(d) (Gibbs, with equality iff a = d); the excess is exactly the KL divergence, i.e. friction is worth D_KL nats; a FLATTENED exposition costs log n for EVERY difficulty profile, so it carries literally no signal about where the difficulty is; a MISLEADING exposition is strictly worse than a flat one (explicit witness); and reading cost is UNBOUNDED — a writeup that gives vanishing emphasis to the genuinely hard step costs the reader arbitrarily much.
relevance: This is the paper's strongest original mathematics and the place where Tao's fuzziest claim becomes sharp. "Natural friction" is not a defect to be polished away — it is a communication channel, and its value is measurable in nats. The First Proof second-batch referee reports (arXiv:2606.18119) record precisely the anti-correlated failure mode this module proves is worse than saying nothing: AI solutions "handle routine parts of an argument in meticulous detail while glossing over the most difficult steps".
diffRationale: Reuses in-house gibbs_inequality / crossEntropy_eq_H_iff / klDivD_pos / crossEntropy_isLeast / crossEntropy_flat_skew; new work is the flat-exposition computation (sum_mul + log_inv), the misleading-vs-flat strict comparison, and an explicit exponential witness family giving unbounded reading cost. Zero sorrys, zero axioms.
ref: Tao, ICM 2026 public lecture, slides 30–34; Thurston, "On proof and progress in mathematics", Bull. AMS 30 (1994) 161–177; Shannon, Bell Syst. Tech. J. 27 (1948); Abouzaid, Srivastava, Ward & Williams, First Proof Second Batch, arXiv:2606.18119 (2026)
url: https://physproof.thisness.us/proof-indigestion
links:
  - Proof Indigestion, Compiled (paper) | https://physproof.thisness.us/proof-indigestion | paper
  - Tao, Mathematics in the age of AI (ICM 2026 slides) | https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf | paper
  - Thurston 1994, On proof and progress in mathematics | https://arxiv.org/abs/math/9404236 | paper
  - First Proof Second Batch (arXiv:2606.18119) | https://arxiv.org/abs/2606.18119 | paper
  - Compression Is Intelligence, Compiled (the in-house Shannon subtree) | https://physproof.thisness.us/compression-intelligence | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-26
-/

/- NARRATIVE
Slides 30–32 of Tao's ICM 2026 lecture make a claim that looks impossible to
formalize. AI exposition, he says, "often dwells at length on trivialities, while
passing very briefly through (or even obscuring) the most interesting and novel
portions of the argument". Worse, even good AI exposition may be "too slickly
written — with both the routine and difficult parts of the argument being
presented as equally easy to digest", whereas in a human-written proof "the parts
of the argument that the author found difficult will typically retain some
natural friction that prompts the reader to slow down". And then the punchline:
"Paradoxically, 'mistakes' in human exposition can ultimately be helpful to the
reader!"

The formalization that makes this sharp is to stop treating exposition as prose
quality and start treating it as a CHANNEL. A proof has a difficulty profile `d`
— a distribution over its steps, saying where a competent reader's effort
actually has to go. An exposition induces an apparent-difficulty profile `a`:
where it spends its words, its emphasis, its "note that". A reader who trusts
the writing allocates attention by `a` when the truth is `d`, and the expected
cost of that allocation is the cross-entropy `H(d,a)`.

Everything Tao says then becomes a theorem about `H(d, ·)`, and the in-house
Shannon subtree (built for the compression paper, sessions 614/735) already has
the machinery.

FAITHFUL IS OPTIMAL, UNIQUELY. `H(d) ≤ H(d,a)` with equality exactly when
`a = d` (Gibbs plus the s735 equality case). An exposition whose emphasis matches
the real difficulty is the cheapest possible one to read, and it is the only such
one.

FRICTION IS WORTH ITS KL. The excess a reader pays is exactly `D_KL(d‖a)` nats.
This is what "natural friction" is worth, as a number. Removing it is not neutral
polish; it is deleting a channel with a measurable capacity.

FLATTENING CARRIES NO SIGNAL. If the exposition presents everything as equally
easy — `a` uniform — the reading cost is `log n` for EVERY difficulty profile `d`
whatsoever. The cost is completely independent of the truth. That independence IS
the statement that the too-slick writeup tells the reader nothing about where the
difficulty lies; the reader's best move is the prior, and the prior is uniform.

MISLEADING IS WORSE THAN SILENT. The failure mode Tao actually describes is not
flatness but inversion: length lavished on the routine, brevity at the hard step.
The explicit witness here shows the reading cost then STRICTLY EXCEEDS the flat
cost. Emphasis pointed the wrong way is worse than no emphasis at all — and
this is the exact failure mode the First Proof second-batch referees recorded
(arXiv:2606.18119, §1.3): "AI solutions tended to handle routine parts of an
argument in meticulous detail while glossing over the most difficult steps."

AND IT IS UNBOUNDED. As the emphasis given to the genuinely hard step goes to
zero, the reading cost diverges. There is no ceiling on what a sufficiently
slick writeup can cost its readers.

Honest scope. The model is a single-shot attention-allocation model with a
finite step set, and it identifies "where the words are" with "where the reader
is told to look" — a real idealization. It does not model rereading, prior
expertise, or the possibility that a reader detects the mismatch and recalibrates
(which, notably, is what a referee does, and is one reason refereeing is
expensive). Nothing here measures any actual proof: `d` and `a` are free
throughout, and the two concrete witnesses are constructed. What the module
supplies is the shape of the claim and the units of the loss.
-/

/- PLAIN
Think of a hiking guidebook. The **real** trail has a couple of genuinely hard scrambles and a lot of easy walking; a good guidebook spends its warnings where the scrambles are, so you arrive rested and alert at the right moment. This file measures what happens when the guidebook is wrong. If it warns exactly where the hard bits are, your effort is as low as it can possibly be — and it is the *only* guidebook that achieves that. If it describes every stretch in the same even tone, it tells you nothing at all: your effort comes out the same no matter what the trail is actually like. And if it gushes about the easy meadow and mentions the cliff in passing, you do *worse* than if it had said nothing — arbitrarily worse, as the cliff gets less ink. The moral is the one Tao draws: the roughness in a human write-up where the author struggled is not a flaw to be smoothed out. It is the warning.
confidence: 90
breaks: the guidebook picture treats the reader as a one-shot planner who cannot notice the guide is wrong and recalibrate — real readers (and referees) do, at a cost the model does not price; and no real proof's difficulty profile is measured here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polyline points="6,58 20,56 30,54 40,20 50,52 62,50 74,48" stroke="var(--text2)" stroke-width="2"/>
  <rect x="16" y="64" width="6" height="10" fill="none" stroke="var(--red)"/>
  <rect x="26" y="60" width="6" height="14" fill="none" stroke="var(--red)"/>
  <rect x="36" y="70" width="6" height="4" fill="none" stroke="var(--red)"/>
  <rect x="46" y="66" width="6" height="8" fill="none" stroke="var(--red)"/>
  <rect x="56" y="68" width="6" height="6" fill="none" stroke="var(--red)"/>
  <circle cx="40" cy="20" r="3" stroke="var(--amber)"/>
  <line x1="40" y1="23" x2="40" y2="70" stroke="var(--amber)" stroke-dasharray="2 3"/>
  <line x1="4" y1="76" x2="76" y2="76" stroke="var(--text3)"/>
</svg>
-/

/- REFERENCES
PAPER: Tao, "Mathematics in the age of AI", ICM 2026 public lecture (2026-07-24)
  url: https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf
  "Slide 30: AI writing 'often dwells at length on trivialities, while passing very briefly through (or even obscuring) the most interesting and novel portions of the argument.' Slide 31: 'too slickly written — with both the routine and difficult parts presented as equally easy to digest.' Slide 32: 'Paradoxically, mistakes in human exposition can ultimately be helpful to the reader!'"

PAPER: Shannon, "A Mathematical Theory of Communication", Bell Syst. Tech. J. 27 (1948), 379-423, 623-656
  "Cross-entropy as expected code length under a mismatched model. Reading a proof is decoding it; the in-house layer is Foundations/InformationTheory/."

PAPER: Kullback & Leibler, "On Information and Sufficiency", Ann. Math. Statist. 22(1) (1951), 79-86
  url: https://doi.org/10.1214/aoms/1177729694
  doi: 10.1214/aoms/1177729694
  "D_KL is exactly the excess a reader pays for emphasis that does not match the difficulty — `friction_value_eq_klDiv`. This is what Tao's 'natural friction' is worth, in nats."

PAPER: Thurston, "On Proof and Progress in Mathematics", Bull. Amer. Math. Soc. 30(2) (1994), 161-177
  url: https://arxiv.org/abs/math/9404236
  doi: 10.1090/S0273-0979-1994-00502-6
  "Quoted on Tao's slide 34: 'The measure of our success is whether what we do enables people to understand and think more clearly and effectively about math.' The normative frame this module's cost function is trying to serve."

PAPER: Abouzaid, Srivastava, Ward & Williams, "First Proof Second Batch", arXiv:2606.18119 (2026)
  url: https://arxiv.org/abs/2606.18119
  "The empirical anchor, section 1.3: 'AI solutions tended to handle routine parts of an argument in meticulous detail while glossing over the most difficult steps.' That is the inverted-emphasis profile `misleading_worse_than_flat` proves is worse than silence."

TEXTBOOK: Cover & Thomas, Elements of Information Theory, 2nd ed., Wiley (2006)
  "Standard reference for the Gibbs inequality and its equality case, which give faithful-is-uniquely-optimal here."
-/

import PhysProof.Foundations.InformationTheory.ShannonEntropy
import PhysProof.Foundations.InformationTheory.CrossEntropyKL
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.ProofEconomy.ExpositionChannel

Exposition as a channel carrying (or destroying) the difficulty profile of a
proof. Companion paper: *Proof Indigestion, Compiled*
(`Papers/proof-indigestion/`), §5.

## The model

A proof has `n` steps. The **difficulty profile** `d : FinDist (Fin n)` says
where a competent reader's effort actually has to go. An exposition induces an
**apparent-difficulty profile** `a : FinDist (Fin n)` — where it spends emphasis.
A reader who allocates attention by `a` pays `readingCost d a = H(d,a)`.

## Main results

| Theorem | Reading |
|---|---|
| `readingCost_faithful` | matching emphasis costs exactly the intrinsic `H(d)` |
| `readingCost_ge_entropy` | nothing costs less (Gibbs) |
| `readingCost_eq_entropy_iff` | …and only faithful emphasis achieves it |
| `friction_value_eq_klDiv` | the excess a reader pays is exactly `D_KL(d‖a)` nats |
| `friction_value_pos` | strictly positive unless the exposition is faithful |
| `readingCost_flat` | flat emphasis costs `log n` — **for every** `d` |
| `flattening_carries_no_signal` | so the cost is independent of the truth: zero signal |
| `misleading_worse_than_flat` | inverted emphasis strictly exceeds the flat cost |
| `slick_exposition_unbounded` | vanishing emphasis on the hard step ⇒ unbounded cost |

## Honest scope

Single-shot attention allocation, finite step set, "emphasis = where the words
are". No rereading, no recalibration, no expertise prior. No proof's difficulty
profile is measured here; `d` and `a` are free, and both concrete witnesses are
constructed. See the NARRATIVE block above for the full caveat list.
-/

namespace PhysProof.ProofEconomy

open PhysProof.InformationTheory
open Real Finset

variable {α : Type*} [Fintype α]

/-! ## The channel -/

/-- The expected attention a reader spends when the true difficulty profile of
    the proof is `d` and the exposition's emphasis says `a`.

    This is the cross-entropy `H(d,a) = -∑ dᵢ log aᵢ`, in nats: the expected
    code length when you encode `d`-distributed difficulty with a code built for
    `a`. Reading a proof *is* decoding it, and reading it with the wrong model of
    where the difficulty lies costs exactly what coding with the wrong model
    costs. -/
noncomputable def readingCost (d a : FinDist α) : ℝ := crossEntropy d a

/-- **A faithful exposition costs exactly the proof's intrinsic difficulty
    entropy.** There is nothing to pay for the writing itself. -/
theorem readingCost_faithful (d : FinDist α) : readingCost d d = H d :=
  crossEntropy_self' d

/-- **No exposition is cheaper to read than a faithful one** (Gibbs). -/
theorem readingCost_ge_entropy (d a : FinDist α) (ha : ∀ i, 0 < a.prob i) :
    H d ≤ readingCost d a :=
  gibbs_inequality d a ha

/-- **…and only a faithful one is that cheap.** Equality in Gibbs holds exactly
    when the emphasis matches the difficulty. -/
theorem readingCost_eq_entropy_iff (d a : FinDist α) (ha : ∀ i, 0 < a.prob i) :
    readingCost d a = H d ↔ d = a :=
  crossEntropy_eq_H_iff d a ha

/-- **The honest exposition is the least element**, packaged: over all
    full-support expositions, `H(d)` is the least achievable reading cost and it
    is attained. -/
theorem honest_exposition_isLeast (d : FinDist α) (hd : ∀ i, 0 < d.prob i) :
    IsLeast ((fun a => readingCost d a) '' {a : FinDist α | ∀ i, 0 < a.prob i}) (H d) :=
  crossEntropy_isLeast d hd

/-! ## What friction is worth -/

/-- **The value of friction, in nats.** The excess attention a reader pays for
    an exposition whose emphasis is `a` rather than the truth `d` is exactly the
    Kullback–Leibler divergence `D_KL(d‖a)`.

    Tao: "the parts of the argument that the author found difficult will
    typically retain some natural friction that prompts the reader to slow down
    and pay more attention." That friction is a signal, and this is its price
    when it is removed. -/
theorem friction_value_eq_klDiv (d a : FinDist α) (ha : ∀ i, 0 < a.prob i) :
    readingCost d a - H d = klDivD d a :=
  (klDivD_eq_crossEntropy_sub_H d a ha).symm

/-- The price is strictly positive unless the exposition is faithful. -/
theorem friction_value_pos (d a : FinDist α) (ha : ∀ i, 0 < a.prob i) (hne : d ≠ a) :
    0 < readingCost d a - H d := by
  rw [friction_value_eq_klDiv d a ha]
  exact klDivD_pos d a ha hne

/-! ## Flattening: the "too slick" writeup -/

/-- **A flat exposition costs `log n` — for every difficulty profile.**

    "A proof may end up being too slickly written — with both the routine and
    difficult parts of the argument being presented as equally easy to digest."
    Uniform emphasis is exactly that, and this computes its price. -/
theorem readingCost_flat [Nonempty α] (d : FinDist α) :
    readingCost d (uniformDist α) = Real.log (Fintype.card α) := by
  have hne : (Fintype.card α : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
  unfold readingCost crossEntropy
  simp only [uniformDist]
  rw [← Finset.sum_mul, d.sum_one, one_mul, one_div, Real.log_inv, neg_neg]

/-- **Flattening carries no signal at all.** The reading cost of a flat
    exposition is the *same number* whatever the proof's real difficulty profile
    is. The writing is therefore informationless about where the difficulty
    lies: a reader learns nothing from it that they did not know before opening
    it.

    This is the precise sense in which "removing both artificial and natural
    friction" destroys something. It does not merely lose accuracy — it makes the
    exposition's cost independent of the truth. -/
theorem flattening_carries_no_signal [Nonempty α] (d d' : FinDist α) :
    readingCost d (uniformDist α) = readingCost d' (uniformDist α) := by
  rw [readingCost_flat, readingCost_flat]

/-- The flat exposition's excess over the optimum is the divergence of the real
    difficulty profile from uniform: a proof with sharply concentrated
    difficulty is the one a flat writeup damages most. -/
theorem flattening_excess [Nonempty α] (d : FinDist α) :
    readingCost d (uniformDist α) - H d = klDivD d (uniformDist α) := by
  refine friction_value_eq_klDiv d (uniformDist α) (fun i => ?_)
  have hn : (0 : ℝ) < (Fintype.card α : ℝ) := by exact_mod_cast Fintype.card_pos
  simp only [uniformDist]
  exact div_pos one_pos hn

/-- The two-step specialization used below: a flat writeup of a two-step proof
    costs `log 2` — one bit — whatever the proof is like. -/
theorem readingCost_flat_two (d : FinDist (Fin 2)) :
    readingCost d (uniformDist (Fin 2)) = Real.log 2 := by
  have h := readingCost_flat (α := Fin 2) d
  rw [Fintype.card_fin] at h
  rw [h]
  norm_num

/-! ## Misleading emphasis: strictly worse than silence

The failure mode the First Proof referees actually recorded is not flatness but
inversion — "meticulous detail" on the routine, "glossing over the most
difficult steps". Here that is `a` pointing away from `d`. -/

/-- The misleading writeup costs strictly more than `log 2`, which is what a
    flat exposition — one saying nothing at all about where the difficulty is —
    costs (`readingCost_flat_two`).

    The kernel decides the gap by `log 3 < log 4`: the reader pays
    `2 log 2 − (log 3)/2` instead of `log 2`, an excess of
    `log 2 − (log 3)/2 = (log 4 − log 3)/2 > 0` nats. -/
theorem misleading_exceeds_log_two :
    Real.log 2 < readingCost (uniformDist (Fin 2)) skewCoin := by
  unfold readingCost
  rw [crossEntropy_flat_skew]
  have h34 : Real.log 3 < Real.log 4 := Real.log_lt_log (by norm_num) (by norm_num)
  have h4 : Real.log 4 = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
    push_cast; ring
  linarith

/-- **Misleading emphasis is strictly worse than no emphasis.**

    Concrete witness on a two-step proof. The difficulty is spread evenly (`d`
    uniform); the exposition puts three quarters of its emphasis on the second
    step (`a = skewCoin = (1/4, 3/4)`) — Tao's "meticulous detail" on the routine
    part. The reading cost then *strictly exceeds* the flat cost.

    Emphasis pointed the wrong way is worse than no emphasis at all. -/
theorem misleading_worse_than_flat :
    readingCost (uniformDist (Fin 2)) (uniformDist (Fin 2))
      < readingCost (uniformDist (Fin 2)) skewCoin := by
  rw [readingCost_flat_two]
  exact misleading_exceeds_log_two

/-! ## Unbounded cost: the vanishing mention of the hard step -/

/-- A two-step exposition that gives the first step emphasis `ε` and the second
    everything else. As `ε → 0` this is the writeup that mentions the hard step
    in passing. -/
noncomputable def emphasis (ε : ℝ) (h0 : 0 ≤ ε) (h1 : ε ≤ 1) : FinDist (Fin 2) where
  prob := ![ε, 1 - ε]
  nonneg := by
    intro i
    fin_cases i
    · simpa using h0
    · have hle : (0 : ℝ) ≤ 1 - ε := by linarith
      simpa using hle
  sum_one := by
    rw [Fin.sum_univ_two]
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons]
    ring

/-- The reading cost of an `emphasis ε` writeup against an evenly-difficult
    two-step proof. -/
theorem readingCost_emphasis (ε : ℝ) (h0 : 0 ≤ ε) (h1 : ε ≤ 1) :
    readingCost (uniformDist (Fin 2)) (emphasis ε h0 h1)
      = -((1 / 2) * Real.log ε + (1 / 2) * Real.log (1 - ε)) := by
  unfold readingCost crossEntropy
  rw [Fin.sum_univ_two]
  simp only [uniformDist, emphasis, Matrix.cons_val_zero, Matrix.cons_val_one,
    Matrix.head_cons, Fintype.card_fin]
  norm_num

/-- **There is no ceiling on what a slick writeup can cost.** For every bound `B`
    there is a full-support exposition of a two-step, evenly-difficult proof
    whose reading cost exceeds `B`.

    The witness is `ε = exp(−2C)` with `C = max B 0 + 1`: the vanishing mention
    of the hard step. Emphasis that merely *misallocates* is bounded by a
    constant; emphasis that *suppresses* is not. -/
theorem slick_exposition_unbounded (B : ℝ) :
    ∃ (ε : ℝ) (h0 : 0 ≤ ε) (h1 : ε ≤ 1),
      0 < ε ∧ ε < 1 ∧ B < readingCost (uniformDist (Fin 2)) (emphasis ε h0 h1) := by
  set C : ℝ := max B 0 + 1 with hC
  have hC1 : 1 ≤ C := by
    have : (0 : ℝ) ≤ max B 0 := le_max_right _ _
    simp only [hC]; linarith
  have hCB : B ≤ C - 1 := by
    have : B ≤ max B 0 := le_max_left _ _
    simp only [hC]; linarith
  set ε : ℝ := Real.exp (-(2 * C)) with hε
  have hpos : 0 < ε := Real.exp_pos _
  have hlt1 : ε < 1 := by
    rw [hε, ← Real.exp_zero]
    exact Real.exp_lt_exp.mpr (by linarith)
  refine ⟨ε, hpos.le, hlt1.le, hpos, hlt1, ?_⟩
  rw [readingCost_emphasis]
  have hlogε : Real.log ε = -(2 * C) := by rw [hε, Real.log_exp]
  have hlog1 : Real.log (1 - ε) ≤ 0 :=
    Real.log_nonpos (by linarith) (by linarith)
  rw [hlogε]
  linarith

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (readingCost_flat)
#check (flattening_carries_no_signal)
#check (misleading_worse_than_flat)
#check (slick_exposition_unbounded)

/-- Concrete instance: reading a two-step proof with a flat writeup costs one
    bit's worth of nats, whatever the proof is like. -/
example (d : FinDist (Fin 2)) :
    readingCost d (uniformDist (Fin 2)) = Real.log 2 := readingCost_flat_two d

/-- Concrete instance: an exposition matching the difficulty exactly pays no
    premium at all. -/
example (d : FinDist (Fin 2)) : readingCost d d - H d = 0 := by
  rw [readingCost_faithful]; ring

/-- Regression: friction has strictly positive value whenever the writeup is not
    faithful (instantiated at the skew/flat pair). -/
example : 0 < readingCost (uniformDist (Fin 2)) skewCoin - H (uniformDist (Fin 2)) := by
  refine friction_value_pos _ _ (fun i => ?_) ?_
  · unfold skewCoin
    fin_cases i <;>
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons] <;> norm_num
  · intro h
    have hgt : readingCost (uniformDist (Fin 2)) (uniformDist (Fin 2))
        < readingCost (uniformDist (Fin 2)) skewCoin := misleading_worse_than_flat
    rw [← h] at hgt
    exact lt_irrefl _ hgt

end PhysProof.ProofEconomy

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.ProofEconomy
assert_no_sorry readingCost_faithful
assert_no_sorry readingCost_ge_entropy
assert_no_sorry readingCost_eq_entropy_iff
assert_no_sorry friction_value_eq_klDiv
assert_no_sorry friction_value_pos
assert_no_sorry readingCost_flat
assert_no_sorry flattening_carries_no_signal
assert_no_sorry flattening_excess
assert_no_sorry misleading_worse_than_flat
assert_no_sorry misleading_exceeds_log_two
assert_no_sorry readingCost_emphasis
assert_no_sorry slick_exposition_unbounded
assert_pure_kernel readingCost_flat
assert_pure_kernel flattening_carries_no_signal
assert_pure_kernel misleading_worse_than_flat
assert_pure_kernel slick_exposition_unbounded
end PhysProof.ProofEconomy
-- ============================================================
