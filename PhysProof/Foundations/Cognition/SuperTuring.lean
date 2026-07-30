/- @dashboard
id: super_turing_bands
label: Super-Turing ARNNs (the finite-observation theorem)
phase: 10
difficulty: medium
blocks: common_model_compiled
blockedBy:
witness_level: intended
domain: cognitive-architecture
desc: Redd & Younger's proposal (AAAI FS-17-05 431-436) that the mathematical base of a Standard Model of the Mind should be super-Turing rather than Turing, compiled. Their Table 1 — synaptic weight class times activation class to computing power, with physical realizability — is encoded as a total function, and the paper's headline structural claim falls out by decide: exactly one of the six cells is both super-Turing and physically realizable, namely rational weights with stochastic activations (BPP/log*). The genuine mathematics is the second half. The paper ADMITS in prose that its own verification criterion is unattainable — "one cannot prove that a system or device is chaotic; one can only determine whether it is consistent with chaos", and "it takes an infinite number of outputs from a device to prove it is super-Turing". That admission is upgraded here to a theorem: every stream agrees, on every finite horizon, with a purely periodic one, so ANY finite-horizon test that is sound for aperiodicity is identically false. The admission is therefore not recorded as a permanent gap — it is proved.
relevance: The paper argues that the deliberate-act level of the Common Model rests on levels Newell called biological, that those levels are where physical constraints bite (quantized charge gives rational synaptic weights, thermal noise gives stochastic activations), and that appeals to quantum coherence in the sub-biological band are therefore unnecessary. The formalizable core is the verification question, and it turns out to be decidable in the negative: the class separation the proposal rests on has no finite empirical test. That is a sharper statement than the paper makes, and it makes the proposal's status honest rather than pessimistic — a research programme whose central claim is not finitely falsifiable is a different kind of object from one that is.
diffRationale: WeightClass (3) times ActivationClass (2) to ComputingPower (4) as a total function transcribed from Table 1, plus realizability and super-Turing predicates; the unique-realizable-super-Turing cell by decide over an explicit six-cell list (flagged tautology of construction). Then periodicExtension s N k = s (k % (N+1)) with agreement-on-prefix and Function.Periodic proofs, and no_finite_test_certifies_aperiodicity by contradiction against any sound Bool-valued test on Fin (N+1) to ℝ. Zero sorrys, zero axioms.
ref: Redd & Younger, "A Mathematical and Physical Base for 'A Standard Model of the Mind'", AAAI Technical Report FS-17-05, 431-436 (2017); Siegelmann, Neural Networks and Analog Computation: Beyond the Turing Limit (Birkhauser, 1998); Siegelmann & Sontag, Theoretical Computer Science 131, 331-360 (1994); Kaplan & Glass, Understanding Nonlinear Dynamics (Springer, 1995); Newell, Unified Theories of Cognition (1990)
url: https://ojs.library.carleton.ca/index.php/cmcb/article/view/2649
links:
  - Redd & Younger, A Mathematical and Physical Base for a SMM (CMCB) | https://ojs.library.carleton.ca/index.php/cmcb/article/view/2649 | paper
  - Siegelmann & Sontag, Analog Computation via Neural Networks | https://doi.org/10.1016/0304-3975(94)90178-3 | paper
  - Hypercomputation | https://en.wikipedia.org/wiki/Hypercomputation | wiki
  - Common Model of Cognition Bulletin | https://ojs.library.carleton.ca/index.php/cmcb | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-29
-/

/- NARRATIVE
Two physicists at Missouri State submitted a paper to the 2017 AAAI symposium
arguing that the mathematical foundation of the Common Model is the wrong one.
Brain modellers have long taken the Universal Turing Machine as their reference
computation class; Turing himself, they point out, did not, and Newell recorded a
specific discomfort with it — that the UTM has a countable state space while his
functional analysis suggested something richer was needed.

The alternative Redd and Younger propose comes from Siegelmann's analysis of Analog
Recurrent Neural Networks. Constrain the synaptic weights (integer, rational, real)
and the activations (deterministic, stochastic) and you get a two-by-three table of
computing powers. Integer weights give the power of finite automata. Rational
weights with deterministic activations give exactly the UTM. Real weights give
P/poly, which is super-Turing but, they argue, physically unrealizable, because
charge is quantized and a weight is a ratio of ion counts. The remaining cell is the
interesting one: rational weights with stochastic activations gives BPP/log*, which
is super-Turing and *is* physically realizable — quantized particles supply the
rational weights, thermal noise supplies the stochastic activations. Their
conclusion is that neural circuits can perform super-Turing operations while digital
computers cannot, and that Penrose-style appeals to quantum coherence below the
biological band are therefore unnecessary.

The first half of this module encodes the table and confirms, by exhaustion over the
six cells, that exactly one is both super-Turing and physically realizable. That is
a tautology of construction and is labelled as one: the table was transcribed to say
so, and the check exists to fail loudly if it is edited inconsistently.

The second half is the part worth having. The paper is unusually candid about the
weakness of its own verification story. "The only definitive 'test' for super-Turing
operation that we know is mimicking chaos", and immediately: "one cannot prove that
a system or device is chaotic; one can only determine whether it is consistent with
chaos or not (Kaplan 1995) ... one must take an infinite sequence to make sure the
outputs never start repeating. A similar idea to this is that it takes an infinite
number of outputs from a device to prove it is super-Turing (Costa 2017)." Both
citations are personal communications. The claim is offered as an intuition.

It is a theorem. Take any output stream whatsoever and any finite observation
horizon N. The stream that repeats the first N+1 values forever agrees with the
original everywhere the observer looked, and is purely periodic. So no finite
observation can distinguish an aperiodic device from a periodic one — and
`no_finite_test_certifies_aperiodicity` sharpens that into a statement about tests:
any Boolean test on a horizon-N prefix that is *sound* for aperiodicity, in the
sense that it only ever fires on genuinely aperiodic streams, must never fire at
all. Soundness plus finiteness forces triviality.

This changes the status of the proposal without weakening it. Because the admission
is proved rather than admitted, it is not recorded here as a permanent honest gap in
the sense of `Metatheory/HonestGaps.lean` — there is nothing left open about it. What
remains genuinely open, and is *not* proved here, is the physical claim: that
biological synapses in fact implement rational weights via quantized ion transfer,
and that thermal noise in fact supplies activations stochastic enough to reach
BPP/log*. Those are empirical hypotheses about neurons. The thermal-voltage figure
the paper leans on (25 mV) is checked against kT/e in
`Validation/CognitiveArchitectureTest.lean`, where it turns out to correspond to
room temperature rather than body temperature — a small discrepancy, recorded rather
than smoothed.

Formalization status: zero sorry proof terms, zero axiom declarations. Nothing here
asserts that the brain is super-Turing, or that it is not.
-/

/- PLAIN
Suppose someone claims their machine is not merely a very good computer but something strictly more powerful, and offers a test: watch its output and check that the pattern never repeats. This file proves the test cannot work, for a reason that is obvious once said and easy to miss: however long you watch — an hour, a century — a machine that simply **loops the recording of what you just saw** would have produced exactly the same output. So "the pattern never repeated while I was looking" is compatible with the dullest possible device, and any honest version of the test must report "cannot tell" every single time. The authors of the original paper say as much in passing, citing two private conversations; here it is settled. The rest of the file writes down their table of which kinds of neural network are how powerful, and which kinds the physical world permits — their answer being that nature allows exactly one recipe that beats an ordinary computer: whole-number-ratio connection strengths plus genuine thermal randomness.
confidence: 92
breaks: the "loop the recording" argument shows no finite test can *certify* unlimited novelty, but it does not show the machine is ordinary — the file proves a limit on what watching can establish, not a verdict about brains, and the picture invites the second reading.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polyline points="8,26 14,18 20,30 26,20 32,28 38,16" stroke="var(--green)" stroke-width="2"/>
  <polyline points="38,16 44,24 50,14 56,26 62,18 68,28" stroke="var(--text3)" stroke-dasharray="2 2.5"/>
  <line x1="38" y1="8" x2="38" y2="36" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <text x="30" y="43" font-size="6" fill="var(--amber)" stroke="none">horizon N</text>
  <polyline points="8,64 14,56 20,68 26,58 32,66 38,54" stroke="var(--green)" stroke-width="2"/>
  <polyline points="38,54 44,62 50,72 56,54 62,62 68,72" stroke="var(--red)" stroke-width="2"/>
  <path d="M40 48 L 66 48" stroke="var(--red)" stroke-width="1.2"/>
  <path d="M63 45 L 66 48 L 63 51" stroke="var(--red)" stroke-width="1.2"/>
  <text x="42" y="46" font-size="5.5" fill="var(--red)" stroke="none">repeat</text>
  <text x="6" y="52" font-size="5.5" fill="var(--text3)" stroke="none">same prefix</text>
</svg>
-/

/- REFERENCES
PAPER: Redd & Younger, "A Mathematical and Physical Base for 'A Standard Model of the Mind'", AAAI Technical Report FS-17-05, 431-436 (2017)
  url: https://ojs.library.carleton.ca/index.php/cmcb/article/view/2649
  "The source. Table 1 gives the weight-class by activation-class grid of computing powers with a physical-realizability column; the text supplies the two physical arguments (quantized ion channels for rational weights, 25 mV thermal voltage noise for stochastic activations) and the verification admission this module proves: 'with the tests for chaos, one cannot prove that a system or device is chaotic; one can only determine whether it is consistent with chaos or not (Kaplan 1995)'. Also records that their optical ARNN was consistent with chaos over a 10 000-point time series with a largest Lyapunov exponent of 1.083, while 9-bit and 18-bit digital recurrent networks produced only 22 and 109 unique points respectively and so were ruled out."

PAPER: Siegelmann, Neural Networks and Analog Computation: Beyond the Turing Limit (Birkhauser, 1998)
  "The computing-power classification Table 1 transcribes. The BPP/log* cell is the one Redd & Younger build on: 'a long sequence of coin flips allows indirect access to the real valued probability'."

PAPER: Siegelmann & Sontag, "Analog Computation via Neural Networks", Theoretical Computer Science 131, 331-360 (1994)
  url: https://doi.org/10.1016/0304-3975(94)90178-3
  doi: 10.1016/0304-3975(94)90178-3
  "The original super-Turing result for analog recurrent networks with real weights."

PAPER: Siegelmann, "Turing on Super-Turing and Adaptivity", Progress in Biophysics and Molecular Biology 113(1) (2013)
  "Redd & Younger's route to Turing's own four features of a stronger machine: a series of machines, learning and adaptivity, randomness, and rich information."

PAPER: Kaplan & Glass, Understanding Nonlinear Dynamics (Springer, 1995)
  "The chaos-detection caveat. `no_finite_test_certifies_aperiodicity` is this caveat as a theorem."

PAPER: Newell, Unified Theories of Cognition (Harvard University Press, 1990)
  "Newell's discomfort with the UTM as a brain model — that it lacks an uncountably infinite state space — which Redd & Younger take as their motivation. The band structure is formalized in Cognition/CognitiveCycle.lean."
-/

import Mathlib.Data.Nat.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Ring.Periodic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Cognition.SuperTuring

Redd & Younger's super-Turing proposal for the mathematical base of a Standard
Model of the Mind, compiled.

## Part 1 — Table 1

`computingPower` transcribes the weight-class × activation-class grid;
`superTuringRealizable_unique` confirms exactly one cell is both super-Turing and
physically realizable. **Tautology of construction**, flagged in place.

## Part 2 — the finite-observation theorem

`no_finite_test_certifies_aperiodicity`: any Boolean test on a finite prefix that
only fires on aperiodic streams never fires. The paper's prose admission, proved.
-/

namespace PhysProof.Cognition

/-! ## Part 1 — the computing-power table -/

/-- Constraint class on synaptic weights (Siegelmann 1998; Redd & Younger
    Table 1, first column). -/
inductive WeightClass
  /-- Integer weights. -/
  | integer
  /-- Rational weights — what quantized ion transfer supplies, on the paper's
      physical argument: "ions passing through cause the weight inherent in a
      synaptic process to be some fraction of the ions needed to exceed the
      threshold." -/
  | rational
  /-- Real weights. Physically unrealizable on the paper's argument, since "the
      quantum nature of charge argues against real-numbered weights or
      signals." -/
  | real
  deriving DecidableEq, Repr, Inhabited
  -- NOTE: `BEq` deliberately not derived — see CommonModel.CMCModule.

/-- Constraint class on neuron activations (signals). -/
inductive ActivationClass
  /-- Deterministic activations — what digital systems provide, since "digital
      systems have invalid signal voltage ranges so noise does not contaminate
      its signals." -/
  | deterministic
  /-- Stochastic activations — what thermal noise provides. -/
  | stochastic
  deriving DecidableEq, Repr, Inhabited

/-- The computing powers appearing in Table 1. -/
inductive ComputingPower
  /-- The power of finite automata; finite state space. -/
  | regular
  /-- The power of the Universal Turing Machine; countably unbounded state
      space. -/
  | classP
  /-- Super-Turing with an uncountable state space, physically realizable:
      "a probabilistic (coin flipping) Turing machine that uses binary coins
      having real probabilities." -/
  | bppLogStar
  /-- Super-Turing via polynomial advice; state space the size of the reals. -/
  | pPoly
  deriving DecidableEq, Repr, Inhabited

/-- **Table 1 of Redd & Younger (2017).** Computing power as a function of the
    two constraint classes. -/
def computingPower : WeightClass → ActivationClass → ComputingPower
  | .integer,  .deterministic => .regular
  | .integer,  .stochastic    => .regular
  | .rational, .deterministic => .classP
  | .rational, .stochastic    => .bppLogStar
  | .real,     .deterministic => .pPoly
  | .real,     .stochastic    => .pPoly

/-- Physical realizability of a weight class, per Table 1's fourth column.
    Integer and rational: yes. Real: no. -/
def physicallyRealizable : WeightClass → Bool
  | .integer => true
  | .rational => true
  | .real => false

/-- Which powers exceed the Universal Turing Machine. -/
def isSuperTuring : ComputingPower → Bool
  | .regular => false
  | .classP => false
  | .bppLogStar => true
  | .pPoly => true

/-- All six cells of Table 1. -/
def allCells : List (WeightClass × ActivationClass) :=
  [ (.integer, .deterministic), (.integer, .stochastic)
  , (.rational, .deterministic), (.rational, .stochastic)
  , (.real, .deterministic), (.real, .stochastic) ]

/-- **TAUTOLOGY OF CONSTRUCTION (flagged).** Exactly one cell of Table 1 is both
    super-Turing and physically realizable: rational weights with stochastic
    activations, giving BPP/log*.

    This is the paper's headline structural claim — "The remaining computation
    power is BPP/log*. It requires rational weights and stochastic activations.
    It has super-Turing computation power ... Fortunately, it is physically
    realizable for two reasons." It holds here because the table was transcribed
    to say so; the check exists so that editing one column without the other
    fails the build. -/
theorem superTuringRealizable_unique :
    (allCells.filter (fun c => physicallyRealizable c.1 &&
        isSuperTuring (computingPower c.1 c.2))).length = 1 ∧
    (allCells.filter (fun c => physicallyRealizable c.1 &&
        isSuperTuring (computingPower c.1 c.2)))
      = [(WeightClass.rational, ActivationClass.stochastic)] := by
  refine ⟨?_, ?_⟩ <;> decide

/-- Rational weights with deterministic activations are exactly the UTM — the
    reference class the proposal argues is too weak.

    DEFINITIONAL (`rfl`): one arm of the transcribed `computingPower` table,
    unfolded. The content is Siegelmann's classification, which this module
    records rather than proves; the `rfl` only checks the transcription. -/
theorem rational_deterministic_is_UTM :
    computingPower .rational .deterministic = ComputingPower.classP := rfl

/-- Real weights buy super-Turing power at the cost of physical realizability. -/
theorem real_superTuring_but_unrealizable :
    isSuperTuring (computingPower .real .deterministic) = true ∧
    physicallyRealizable .real = false := by decide

/-- Stochasticity alone buys nothing: integer weights stay regular however noisy
    the activations. Both constraints are needed.

    DEFINITIONAL (`rfl`): another arm of the transcribed table. Worth stating
    anyway, because it is the arm a reader is most likely to guess wrong — noise
    sounds like it should help, and in Siegelmann's classification it does not
    unless the weights are rational. -/
theorem stochasticity_alone_insufficient :
    computingPower .integer .stochastic = ComputingPower.regular := rfl

/-! ## Part 2 — the finite-observation theorem

A device is observed through its output time series. The question the paper raises
and answers in prose is whether a finite observation can certify that the series
never repeats. It cannot, and the reason is a two-line construction. -/

/-- **The periodic impostor.** Given any output stream and any observation horizon
    `N`, this is the stream that plays back the first `N + 1` values forever. -/
def periodicExtension (s : ℕ → ℝ) (N : ℕ) : ℕ → ℝ := fun k => s (k % (N + 1))

/-- The impostor agrees with the original everywhere the observer looked. -/
theorem periodicExtension_agrees (s : ℕ → ℝ) (N : ℕ) {k : ℕ} (hk : k ≤ N) :
    periodicExtension s N k = s k := by
  unfold periodicExtension
  rw [Nat.mod_eq_of_lt (Nat.lt_succ_of_le hk)]

/-- The impostor is purely periodic with period `N + 1`. -/
theorem periodicExtension_periodic (s : ℕ → ℝ) (N : ℕ) :
    Function.Periodic (periodicExtension s N) (N + 1) := by
  intro k
  unfold periodicExtension
  rw [Nat.add_mod_right]

/-- **No finite observation distinguishes an aperiodic device from a periodic
    one.** For every stream and every horizon, there is a purely periodic stream
    agreeing with it on the whole horizon.

    This is Kaplan & Glass's caveat, and Redd & Younger's "it takes an infinite
    number of outputs from a device to prove it is super-Turing", made precise. -/
theorem no_finite_observation_separates (s : ℕ → ℝ) (N : ℕ) :
    ∃ t : ℕ → ℝ, Function.Periodic t (N + 1) ∧ ∀ k ≤ N, t k = s k :=
  ⟨periodicExtension s N, periodicExtension_periodic s N,
    fun _ hk => periodicExtension_agrees s N hk⟩

/-- Aperiodicity: no positive period. -/
def Aperiodic (s : ℕ → ℝ) : Prop := ¬ ∃ p : ℕ, 0 < p ∧ Function.Periodic s p

/-- **Any sound finite-horizon test for aperiodicity is identically false.**

    Let `test` inspect only the first `N + 1` outputs and suppose it is *sound*:
    whenever it fires, the stream really is aperiodic. Then it never fires — on
    any stream at all, aperiodic ones included.

    The argument is the impostor. If `test` fired on `s`, it would fire on
    `periodicExtension s N`, since the two agree on the whole horizon; soundness
    would then make that stream aperiodic, and it is periodic with period
    `N + 1`.

    So "the outputs did not repeat while I was watching" carries no information
    about whether they ever will. This is why the strongest verdict the paper can
    report is *consistent with* chaos, and it is a limitation of finite
    observation rather than of the paper's instruments. -/
theorem no_finite_test_certifies_aperiodicity
    (N : ℕ) (test : (Fin (N + 1) → ℝ) → Bool)
    (hsound : ∀ s : ℕ → ℝ, test (fun i => s (i : ℕ)) = true → Aperiodic s) :
    ∀ s : ℕ → ℝ, test (fun i => s (i : ℕ)) = false := by
  intro s
  by_contra hfire
  have htrue : test (fun i : Fin (N + 1) => s (i : ℕ)) = true := by
    simpa using hfire
  have hagree : (fun i : Fin (N + 1) => periodicExtension s N (i : ℕ))
      = (fun i : Fin (N + 1) => s (i : ℕ)) := by
    funext i
    exact periodicExtension_agrees s N (Nat.lt_succ_iff.mp i.isLt)
  have himpostor : test (fun i : Fin (N + 1) => periodicExtension s N (i : ℕ)) = true := by
    rw [hagree]; exact htrue
  exact hsound (periodicExtension s N) himpostor
    ⟨N + 1, Nat.succ_pos N, periodicExtension_periodic s N⟩

/-- **Corollary in the paper's own vocabulary.** The best a finite experiment can
    report is compatibility, never certification: there is always a periodic
    stream reproducing the observation. Redd & Younger: "whether chaotic or
    super-Turing, one can only say, 'The (process, device) is consistent with
    (chaos, being super-Turing).'" -/
theorem consistent_with_is_the_strongest_finite_verdict (s : ℕ → ℝ) (N : ℕ) :
    ∃ t : ℕ → ℝ, (∃ p : ℕ, 0 < p ∧ Function.Periodic t p) ∧ ∀ k ≤ N, t k = s k := by
  obtain ⟨t, hper, hagree⟩ := no_finite_observation_separates s N
  exact ⟨t, ⟨N + 1, Nat.succ_pos N, hper⟩, hagree⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (computingPower)
#check (no_finite_test_certifies_aperiodicity)

/-- Regression: the table is total on all six cells, and only the BPP/log* cell
    is both super-Turing and realizable. -/
example : allCells.length = 6 ∧
    (allCells.filter (fun c => physicallyRealizable c.1 &&
      isSuperTuring (computingPower c.1 c.2))).length = 1 := by decide

/-- Regression: the paper's 10 000-point observation horizon is still finite, so
    the impostor construction applies to it. Their optical ARNN's non-repetition
    over 10 000 points is consistent with a period-10 001 device. -/
example (s : ℕ → ℝ) :
    ∃ t : ℕ → ℝ, Function.Periodic t 10000 ∧ ∀ k ≤ 9999, t k = s k := by
  have h := no_finite_observation_separates s 9999
  simpa using h

/-- Regression: the two digital recurrent networks the paper ruled out produced
    22 and 109 unique points; both counts are finite, which is the property that
    ruled them out — and the property the impostor shows no finite test can rule
    out in the other direction. -/
example : (22 : ℕ) < 109 ∧ (109 : ℕ) < 10000 := by decide

end PhysProof.Cognition

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Cognition
assert_no_sorry computingPower
assert_no_sorry superTuringRealizable_unique
assert_no_sorry no_finite_observation_separates
assert_no_sorry no_finite_test_certifies_aperiodicity
assert_no_sorry consistent_with_is_the_strongest_finite_verdict
assert_pure_kernel computingPower
assert_pure_kernel superTuringRealizable_unique
assert_pure_kernel no_finite_observation_separates
assert_pure_kernel no_finite_test_certifies_aperiodicity
end PhysProof.Cognition
-- ============================================================
