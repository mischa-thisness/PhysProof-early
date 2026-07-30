# Session 763 — Two consensuses, compiled: the architecture held, the arithmetic did not, and a paper about aphasia found a bug in our own definition

**Date:** 2026-07-29 · **Regime:** PROOF (directed) · **Active pillar:** awareness
**Build:** clean (8663 jobs, 0 errors in 9856 declarations, 6 linters pass) · **Open sorrys:** 8 attackable, unchanged · **Permanent:** 20 → 26 across the session (track 1 20 → 23, track 2 23 → 26)
**Two tracks, two directives.** Track 1: the Common Model of Cognition Bulletin. Track 2: Kean et al. on the language of thought. They ran in parallel and are reported separately below; only the bookkeeping sections are merged.

## Goal

Mischa: *"ingest all of this research and incorporate into physproof (update
Awareness if relevant); interesting paper, proofs, theorems, nodes (with inspect
details): https://ojs.library.carleton.ca/index.php/cmcb"*

That URL is the **Common Model of Cognition Bulletin** — Carleton University's
OJS instance, three issues reprinting the 2013 AAAI Fall Symposium on Integrated
Cognition, the 2017 AAAI Symposium on A Standard Model of the Mind, and the 2018
AAAI/BICA Symposium on the Common Model of Cognition. Roughly seventy papers,
edited by Robert West, reviewed by Laird, Lebiere and Rosenbloom. Fifteen PDFs
pulled and text-extracted; eleven digested in depth by two parallel agents.

### The second directive

Mischa: *"ingest and research how to incorporate this paper into physproof (potentially how it might be relevant to the AWARENESS theorem): https://www.pnas.org/doi/10.1073/pnas.2520095123"* — then, after the research landed: *"generate paper that demonstrates how this neuroscience is applicable to physproof (add to interesting papers section of header) and supportive theorems, proofs. ensure that all documentation, nodes(+inspect details) are also added."*

That DOI is Kean, Fung, Jaggers, Chen, Rule, Benn, Tenenbaum, Piantadosi, Varley &
Fedorenko, *Evidence from formal logical reasoning reveals that the language of
thought is not natural language*, PNAS 123(28) e2520095123 (2026-07-06). PNAS and
bioRxiv both refuse WebFetch; the preprint is CC-BY, so the full 36-page text came
via the bioRxiv API and JATS XML, which is also how the verbatim abstract, the
author list and Table 1 were obtained rather than paraphrased from press coverage.

# Track 1 — The Common Model of Cognition Bulletin, compiled

## What we proved

Six new modules, all clean, zero axioms, three permanent sorrys by design.

### `Foundations/Cognition/CommonModel.lean` — assumption B2, machine-checked

The consensus is a table of twenty-three numbered sentences. One is structural
and load-bearing:

> Global communication is provided by a short-term working memory across all
> cognitive, perceptual, and motor modules.
> — Laird, Lebiere & Rosenbloom (2017), Table 1, B2

Rendered as a finite digraph on the five modules, B2 says working memory is
incident to **every** link. Not a cut vertex — deleting it leaves no links at all.

```lean
theorem mixedCMC_workingMemory_isHub : mixedCMC.IsHub .workingMemory
theorem mixedCMC_hub_unique (c : CMCModule) (h : mixedCMC.IsHub c) :
    c = CMCModule.workingMemory
theorem mixedCMC_proceduralMemory_not_hub : ¬ mixedCMC.IsHub .proceduralMemory
```

Uniqueness is what gives B2 force. Procedural memory — which B3 makes the source
of global *control* — is provably not a hub, so **control and communication are
carried by different modules and that separation is decidable**.

The negative theorems are the ones that matter. Steine-Hanson, Koh and Stocco
compared five connectivity hypotheses on 206 HCP participants, and a model
comparison is only informative if the models differ. The distinguishing invariant
is hubness:

```lean
theorem no_hub_of_two_disjoint_links {A : Architecture} {a b c d : CMCModule}
    (h1 : (a, b) ∈ A.links) (h2 : (c, d) ∈ A.links)
    (hac : a ≠ c) (had : a ≠ d) (hbc : b ≠ c) (hbd : b ≠ d) :
    ∀ h : CMCModule, ¬ A.IsHub h
```

A hub must be an endpoint of two links sharing no endpoint — impossible. Hence
no daisy chain has a hub, **at any ordering**.

That generality was forced by an honest problem. The Procedia paper defers the
chain's order to its Figure 2, and the text extractable from the published PDF
does not determine it. Rather than guess an ordering and prove something about
the guess, the theorem quantifies over all of them, so the figure I could not
read cannot affect the result.

### `Cognition/HolographicMemory.lean` — the fan effect, derived

Circular convolution over `ZMod n` with commutativity, associativity,
bilinearity and the delta unit. Then the part Kelly & Reitter assert and do not
prove:

```lean
theorem fan_cosine_law (hq : Orthonormal ℝ q) (v : Fin f → ℝ) (k : Fin f) :
    cueCosine (memoryVector v q) (q k) = v k / Real.sqrt (∑ i, (v i) ^ 2)
theorem fan_cosine_strictAnti (hf : 0 < f) (hfg : f < g) :
    1 / Real.sqrt (g : ℝ) < 1 / Real.sqrt (f : ℝ)
```

Strict antitonicity **is** Anderson's 1974 fan effect, obtained from orthogonality
alone. Anderson & Reder set the association strengths by hand to reproduce it;
under the idealisation nothing is fitted.

Then a result not in the paper. Compose its own equation 8 (`A = ln(C²/(1−C²))`)
and equation 9 (`RT = F e^{−A}`) with the fan law, and the exponentials cancel:

```lean
theorem hdm_retrievalTime_linear_in_fan (F : ℝ) {f : ℕ} (hf : 1 < f) :
    retrievalTime F (activationOfCosine (1 / Real.sqrt (f : ℝ))) = F * ((f : ℝ) - 1)
```

**Linear in fan**, against ACT-R's fitted cube root `0.233(f_p f_l)^{1/3} + 0.845`.
Two models proposed as substitutes for one another predict different functional
forms for the effect used to validate both. The four idealisations (perfect
orthogonality, equal weights, exact matching, no decay) are in the hypotheses
where a reader can see them, and the docstring says the finite-dimensional
simulation is an open empirical question.

And Arora et al.'s parenthetical "(non-commutative circular convolution)",
offered with no argument, is proved **necessary**:

```lean
theorem circConv_no_roleSensitive_pair :
    ¬ ∃ x r y : ZMod n → ℝ, (x ⊛ r) ⊛ y ≠ (y ⊛ r) ⊛ x
```

No vectors whatsoever distinguish *xRy* from *yRx* under plain binding.

### `Cognition/CognitiveCycle.lean` — the 20 Hz ceiling, from ProofEconomy

A3 (parallelism across and within modules) and A4 (serial selection, ~50 ms) sit
next to each other in Table 1 and are never multiplied together. Multiplied, they
are a parallel supply feeding a serial selector — and that algebra already
existed in this library, built in s738 for Tao's argument about mathematicians.

```lean
theorem cmcParallel_throughput_le_cycleRate (percep motor decl proc : ℝ) :
    (cmcParallelNet percep motor decl proc).capacity ≤ (cognitiveCycleRate : ℝ)
```

Four arbitrarily fast modules, capacities adding: still at most 20 Hz. Plus
`cmc_module_speedup_useless` (flat, not merely bounded) and `cmc_amdahl_ceiling`.
Zero new mathematics — `Net.saturation` and friends instantiate directly.

### `Cognition/SuperTuring.lean` — an admission upgraded to a theorem

Redd & Younger propose the brain is super-Turing, name mimicking chaos as the
only definitive test, and then admit — citing two *personal communications* —
that the test needs infinitely many observations.

```lean
theorem no_finite_test_certifies_aperiodicity
    (N : ℕ) (test : (Fin (N + 1) → ℝ) → Bool)
    (hsound : ∀ s, test (fun i => s (i : ℕ)) = true → Aperiodic s) :
    ∀ s : ℕ → ℝ, test (fun i => s (i : ℕ)) = false
```

Any sound finite-horizon test for aperiodicity is identically false, because the
stream that loops the observed prefix reproduces every observation. Their own
10 000-point series is consistent with a period-10 001 device. Because the
admission is *proved*, it is **not** recorded as a permanent gap — there is
nothing left open about it.

### `Cognition/AwarenessBridge.lean` — where A2 is

This is the answer to "update Awareness if relevant." Reading eleven CMCB papers
back against the four AWARENESS conditions:

| Condition | Independent arrivals |
|---|---|
| A1 alphabetization closure | **4** |
| A2 thermodynamic grounding | **0** |
| A3 honest self-accounting | **4** |
| A4 empirical anchoring | **5** |

A1's four are worth naming. Arora et al. state it as a *failure*, verbatim: "these
operations are inexpressible in terms of those very systems." Bello & Bringsjord
**sharpen** it, arguing after Musholt that "self-relation and self-representation
are inequivalent" — a better argument for A1 asking the stronger notion than our
own paper gives. Kralik et al. split five architectures along that line. Romero's
`CogArch-ADL` satisfies closure by construction (`Behaviour` as a base type). A3's four include Larue et al.'s
"the feeling of rightness … determines the length of processing", which is
functionally our Plain-Language-Gloss confidence valve, invented independently by
people modelling emotion.

A2 has none. Across eleven papers the currencies are seconds, chunks and vector
dimensions — never joules, never a bound from physics. **So A2 is the condition
carrying new content, not the redundant one.** Scope stated honestly in-module:
zero in these eleven papers is not a proof about the literature, and the CMC
project has a working group on exactly this.

The entry point came from the corpus's sharpest critic. Stewart & Eliasmith assert
three things that look inconsistent — finitely many neurons, continuous states
carrying infinite information, continuous values at finite precision in a metric
space — and the resolution is a theorem, `finitePrecision_finite_net`: compact
plus positive ε gives a finite ε-net, hence finite bits, hence Landauer and
Bekenstein apply.

Three permanent sorrys, each with a published verbatim admission and a CANDOR
disclosure per the ChiangTest idiom. Beside them, deliberately:

```lean
theorem arithmetic_datum_is_free : ∀ n : ℕ, n * 1 = n := Nat.mul_one
```

That is the datum Bello & Bringsjord's convergence theorems are *about*. The
mathematics is free; the three-way translation is not, and nine years on nobody
has paid for it.

### `Validation/CognitiveArchitectureTest.lean` — and a determination

Twelve Measurements with DOIs. The interesting one is a constraint nobody applied:

```lean
theorem bms_normalization_refutes_text_value :
    (620 : ℚ) / 1000 + 300 / 1000 + 80 / 1000 = 1 ∧
    (65 : ℚ) / 100 + 300 / 1000 + 80 / 1000 ≠ 1
```

Steine-Hanson et al. report the winning model's expected posterior as **0.620** in
Figure 3 and **65%** in the Discussion. A posterior over a fixed model set must
sum to one. With 0.620 the column sums to exactly 1; with 0.65 it sums to 1.03.
**The figure is right and the sentence is an error** — and all three reported
vectors normalise exactly, which is evidence the figures were transcribed
correctly.

Then the A2 arithmetic the corpus lacks: `landauer_brain_ceiling_bracket` puts a
20 W brain at 310 K below ~6.7 × 10²¹ bit-erasures/s (bracketed from
0.6931 < ln 2 < 0.6932, so no floating point anywhere), against ~8.6 × 10¹¹
spikes/s. Nine to ten decades of headroom. **What limits human cognition is the
serial cycle, not thermodynamics** — and now that has a number.

### `Metatheory/CommonModelCompiled.lean` — the register sort

Twenty claims, six verdicts: **9 provenInHouse · 4 correctedInHouse · 2
empiricallyAnchored · 1 notFinitelyTestable · 3 permanentGap · 1 openElsewhere**.

The headline is not in any of the papers:

```lean
theorem architecture_survives_arithmetic_does_not :
    (architecturalClaims.filter (· = .provenInHouse)).length = 9 ∧
    architecturalClaims.length = 9 ∧
    (quantitativeClaims.filter (· = .correctedInHouse)).length = 4 ∧
    quantitativeClaims.length = 6
```

Nine for nine on structure. Two for six on arithmetic. And every one of the four
corrections was reached by recomputing a number the authors had already printed —
no new mathematics, no unpublished data.

That **inverts** what a formaliser expects. One goes in expecting qualitative
prose to dissolve and numbers to survive. Here the prose was load-bearing and the
numbers were soft. My guess at why: in each case the number was not the point of
the sentence it appeared in. Newell's bands are cited to *organise*, not to bound.
The 50 ms figure locates the cycle rather than placing it in a band. The 25 mV
establishes that noise is *ample*, and it is. The 65% summarises a figure. A
number carried along to support a point does not get checked against the point.

## The four corrections

1. **Newell's band table is not a partition of the time axis under either
   reading.** As points the verbal bands leave three robust gaps (6×, 24×, ≈12.17×,
   ~4.25 unassigned decades of ~17.5); as decade bins the unit-task bin [10,100)
   overlaps the rational band at [60,100). This is the exact formal content of
   Jackson's complaint, which he never quantifies.
2. **The consensus ~50 ms cycle is not in Newell's cognitive interval** [0.1,10] s.
   It lies in the neural-circuit decade — inside the *biological* band. A4 names it
   "deliberate action selection", which is the name of Newell's 100 ms rung.
3. **Redd & Younger's 25 mV is kT/e at 290 K**, not the 310 K their argument
   concerns, where it is 26.7 mV. Does not damage their conclusion; more noise
   supports a stochastic-activation argument.
4. **The posterior determination above.**

Also `jackson_lifespan_bound_violated`: his "less than 12 decades" is refuted by
Jeanne Calment at 122.45 y, though his conclusion survives (1000/122.45 > 8).

## What we advanced but didn't complete

**The A2 constraint itself.** The bridge proves finite precision gives finite
bits, and Validation computes the brain's Landauer ceiling. What does not exist is
an A2 *condition in the CMC's own formalism* — Romero's
`constraint … is { assert … when … }` syntax is exactly the mechanism, and nobody
has written one. That is a real, small, buildable next step, and I did not build it.

**The nine-item formalisation queue** the digests produced is largely untouched:
the CogArch-ADL bisimilarity-undecidability result (Turing-complete ADL × the Π₂
program-equivalence claim ⇒ Architectural Reduction is not a general convergence
test — neither paper says this), Larue's prioritise-beats-memorise as a
rearrangement inequality, Sigma's appraisal-expectedness as Shannon surprisal,
the Kant category product, and the π-ADL syntax with its five congruence rules.

## Four corrections that were mine

This is the honest centre of the session, and it is heartbeat 485's subject.

1. **The Lean compiler flagged unused binders** on a theorem I called a "two-step
   relay". They were unused because the theorem is *sharper* than I had stated:
   the first hop already determines the relay. I had written a hypothesis to serve
   the docstring. Restated as `mixedCMC_peripheral_out_is_workingMemory`, with the
   redundancy recorded rather than deleted.
2. **A digest agent's recomputation** showed my own first draft called 50 ms "in
   the gap" without qualifying the reading — true under the point reading, false
   under the bin reading, and I had picked one silently.
3. **`check-admission-tags.py` caught** my three permanent sorrys carrying in-file
   `HONEST_OPEN_GAP` markers with `tags=[]` in `.sorry-db`, so `_sorry_classify.py`
   routed all three into the *attackable* pool. The s707 misroute exactly, with
   the fix printed in the error message.
4. **The paper agent's verification found six theorem names in my own docstrings
   that do not exist** — `workingMemory_isHub`, `cmc_hub_unique`,
   `cmc_relays_through_workingMemory`, `cmc_not_daisyChain`,
   `cmc_ne_starProcedural`, `mixed_links_eq_union`, all missing the `mixedCMC_`
   prefix. `make name-exists-lint` passed them because its referent universe is a
   *token set from the Lean sources* and these strings occur inside that file's own
   comments — **the file certified its own inventions**. Corrected, with the gap in
   the check left visible as an in-module ERRATUM, because the gap is the more
   useful finding.

All four have one shape: the account was right and the *binding* was loose. A
hypothesis serving the narration, a docstring asserting one of two readings, a
marker written in the file but not the index, a name written in prose but not in
Lean. None was a mistake about the mathematics.

Which is uncomfortable, because that is this paper's headline about someone else.
I made the corpus's characteristic error, in the session where I diagnosed it.

*Confidence: 92.* "The file certified its own inventions" is literal, not
metaphorical. The four-shapes claim is a pattern I am asserting across four
instances, which is thin evidence for a general rule — hence the falsifier below.

---

# Track 2 — The Executable Alphabet: what a paper about aphasia did to A1

## What we proved

Three new modules, all clean, zero axioms, three permanent sorrys by design.

### The finding, and it is about our own definition

I went looking for whether Kean et al. *supports* A1. That is the flattering
question, and heartbeat 85 exists to warn about it. What the paper actually did
was find a defect.

`PhysicalAwareSystem` bundles the alphabet as a **field**:

```lean
structure PhysicalAwareSystem where
  P          : PhysicalSystem
  A          : DiscreteAlphabet     -- a FIELD
  f          : Alphabetizer P A
  classifier : HonestClassifier A
  benchmark  : EmpiricalBenchmark
```

So `IsAware ε` is not a predicate on a system. It is a predicate on a system
*together with a choice of symbol alphabet*, and every published claim of the form
"PhysProof is AWARE" has silently carried that choice since April 2026. Nothing in
`Core.lean`, in *The Participatory Proof*, or in the capstone says so.

This is not hypothetical. The repository has run exactly this exercise once
before, on a different field, and got the reassuring answer: `A4Invariance.lean`
proves A4 invariant under compatible benchmark revision via a `withBenchmark`
field-swap. The same question for A1 was never asked, and has the **opposite**
answer. That asymmetry is the session's mathematics.

A1 is also harder to relativise than A4, for a reason that turns out to be the
whole point: you cannot swap the `A` field because `f : Alphabetizer P A` depends
on it. You need a *translation*. And writing down what a translation has to
respect answers the question, because A1 mentions two different things — `enc` is
world-facing and expressive, `interp` is symbol-manipulating and executable.

### `Foundations/Awareness/AlphabetRelativity.lean` — two theorems, opposite signs

478 lines, 17 theorems, zero sorrys, zero axioms, **no `native_decide` anywhere in
the cone**, so every declaration carries both `assert_no_sorry` and
`assert_pure_kernel`. That last part is deliberate: the rich-witness A1/A3 legs
ride `native_decide`, and this module deliberately does not.

**Invariance.** Given a symbol map with a retraction, transport the alphabetizer
through it — encoder and target compose with σ, the interpreter pulls its
arguments back through ρ, runs, and pushes forward:

```lean
theorem closure_iff_pushforward (g : Alphabetizer P A) (σ : A.sym → B.sym)
    (ρ : B.sym → A.sym) (hρσ : ∀ a, ρ (σ a) = a) :
    Closure (pushforward g σ ρ) ↔ Closure g
```

An *iff*, both directions proved. A faithful change of notation is free: it
cannot manufacture closure and cannot destroy it. The empirical counterpart is
Malik-Moraleda et al. 2025 — Esperanto, Klingon, Na'vi, High Valyrian and
Dothraki all recruit the same left-lateralised network as English, while computer
code does not. A change of notation is not a change of kind.

**Non-determination.** Two systems, one two-state substrate, one two-symbol
alphabet, the same injective encoder `enc p = [p]`, the same target
`f p = [true, p]`, the same classifier, the same benchmark. They differ in one
field:

```lean
execAlph.interp  := fun code input => code ++ input    -- runs its program
inertAlph.interp := fun _code input => input           -- ignores its program

theorem isAware_not_determined_by_expressive_data :
    execSystem.P = inertSystem.P ∧ execSystem.A = inertSystem.A ∧
    execSystem.f.enc = inertSystem.f.enc ∧ execSystem.f.f = inertSystem.f.f ∧
    execSystem.classifier = inertSystem.classifier ∧
    execSystem.benchmark = inertSystem.benchmark ∧
    PhysicalAwareSystem.IsAware execSystem 0.03 ∧
    ¬ PhysicalAwareSystem.IsAware inertSystem 0.03
```

The executable one closes with the one-symbol program `[true]`; the inert one
cannot, because closure would demand `[p] = [true, p]` and lists of different
length are not equal.

**And the separation survives at the rich grade.** `A1Rich` is closure conjoined
with a non-degeneracy condition whose two legs ask whether the target
distinguishes states and whether the interpreter distinguishes programs; the
constant-map stub that satisfies bare A1 provably fails it
(`RichWitness.stub_fails_A1Rich`). Stating alphabet-relativity only at the bare
grade would have invited exactly the degenerate-witness objection that
`prop-2026-07-12-001` is open about. So:

```lean
theorem a1Rich_not_determined_by_expressive_data :
    execSystem.f.enc = inertSystem.f.enc ∧ execSystem.f.f = inertSystem.f.f ∧
    A1Rich execSystem ∧ ¬ A1Rich inertSystem
```

`inertSystem` fails **both** conjuncts — closure, and the code-sensitivity leg,
since `inertAlph.interp c₀ x = inertAlph.interp c₁ x` for every pair of programs.

**The moral: A1 is an executability condition wearing an expressibility costume.**
Everything about an alphabet that concerns what can be *said* leaves A1
undetermined; the interpreter alone decides it. Which is why a faculty
characterised by expressive reach — which is exactly how Malik-Moraleda et al.
characterise the language network — cannot be where closure lives.

### `Validation/LanguageOfThoughtTest.lean` — the measurements, and a units decision

548 lines, 10 theorems, 7 `Measurement` records, one `TestablePrediction`, one
named falsifier.

The units decision is the interesting part. The four fMRI estimates are recorded
as **ℚ constants, not `Measurement` records**, because Kean et al.'s Table 1
prints point estimates and p-values and *no standard errors* — a `Measurement`
with `uncertainty := 0` would assert an exactness the source does not offer. The
precedent is `GlobalWorkspace.lean`, which records published swap rates the same
way. The Study 2 item counts *are* exact integers and become `Measurement`
records; all seven classify as `exact-count` under the zero-uncertainty policy.

Three facts proved that the paper states more loosely or not at all:

```lean
theorem language_effect_brackets_induction :
    5 * langNetInductionEffect < langNetSentencesEffect ∧
    langNetSentencesEffect < 6 * langNetInductionEffect
```

The paper says the language contrast is "over four times stronger" than
induction. The true ratio is 5.966, so **five is the sharp integer lower bound
and six is a genuine upper bound** — the paper's own claim is conservative by
more than a factor. Both halves are recorded, because a one-sided bound hides how
tight the comparison is.

```lean
theorem induction_condition_below_nonword_control :
    langNetInductionIntercept + langNetInductionEffect ≤ langNetNonwordsIntercept
```

0.1408 + 0.2601 = 0.4009, against the nonword-list control at 0.7407. **Solving a
rule-induction problem moves the language network less than reading meaningless
syllables does.**

```lean
theorem syllogistic_deduction_effect_negative : langNetSyllogisticEffect < 0
```

−0.0444. Harder deduction produced *less* language response, not merely no more.

And one that keeps the result from being misread:
`syllogistic_intercept_exceeds_language_effect` — the Modus Ponens intercept is
1.9361, larger than the language effect itself. The network was working hard
while people read syllogisms; what it was indifferent to was the *inference*.
Without that theorem the dissociation reads as "the language areas were idle,"
which is not what Table 1 says.

The lesion arm: `aphasia_matrix_above_population_mean` (T = 73 and 68 against a
normative mean of 50 with SD 10, i.e. **+2.3 and +1.8 SD above the population
mean**, in two men at or near chance on multiple syntactic assessments) and
`aphasia_induction_above_seventy_percent` (19/25 and 39/40).

`lot_dissociation_falsifier` breaks the build if a deductive contrast ever
elicits a language-network response comparable to sentences-over-nonwords, or if
a profoundly agrammatic patient lands at chance on rule induction. Kean et al.
name the same escape hatch themselves — they "remain open to seeing such studies
in the future, including studies that may show transient recruitment of
linguistic representations… in studies that use intracranial recordings."

`anchoringScope` is a three-line `def` the dashboard displays, recording that no
implication runs between the theorem and the measurement. It exists because that
is the one inference this session most needed to refuse.

### `Metatheory/LanguageOfThought.lean` — fourteen claims, six verdicts

691 lines, 20 theorems, three permanent sorrys. Distribution, by `decide`:
**2 provenInHouse · 4 empiricallyAnchored · 2 scopeBoundary · 2 selfApplied ·
3 permanentGap · 1 outOfScope**.

Two departures from the `ChiangTest` / `TaoICM` template are worth recording.

**Two of the exhibits are not `rfl`.** `report_medium_need_not_be_thought_medium`
and `closure_is_execution_not_expression` have real proofs as bodies, imported by
reuse from `AlphabetRelativity`. Every other exhibit is a tautology of
construction and the module says so in place.

**One verdict carries no permanent sorry, deliberately.** The developmental
question — is the dissociation present in childhood, is linguistic exposure needed
to *learn* to reason — gets `outOfScope`. The authors disclaim it explicitly
("our research does not speak to the potential role of language in the
acquisition of logical concepts"), their conclusions hold "at least in the adult
brain," and we have no developmental data. Minting a marker for someone else's
open empirical question would have inflated the gap count with work nobody here
is doing.

## The theorem this bounds, and why it was not retracted

`Metatheory/GlobalWorkspace.lean` (s713) carries
`a1_report_medium_is_thought_medium`, whose docstring reads: "the workspace's
representational format is token-indexed *because* every internal result must
eventually be cashed out as tokens, so the broadcast format aligns with the
emission format." That is a claim that for an A1-closed system, report medium =
thought medium, motivated by the LLM "thinking in words" conjecture.

Kean et al. is the counter-case. In humans those media come apart.

The theorem is **unchanged**. It never claimed universality — it is A1's
definition re-exhibited for a token-indexed architecture, which is the case the
workspace paper conjectures about, and it was flagged in-module as a tautology
disclosure from the start. What changed is that the identification is now known
to be *contingent*, and its docstring says so with the numbers. Retracting a
theorem that was honest as stated would have been the wrong correction; a scope
note is the right one, and it is a strictly better epistemic position than the
prose it replaces.

## Both self-applied verdicts go against this project

The paper's own explanation for why the dissociation exists:

> the linguistic format is not well-suited for formal reasoning… linguistic
> representations are noisy and ambiguous in ways that make them unreliable for
> supporting formal inference. Natural language is riddled with referential
> vagueness, scope ambiguities, and underspecification… Indeed, evidence from AI
> research shows that LLM performance on reasoning tasks improves when linguistic
> inputs are converted into first-order logic, which can then be fed into an
> external theorem solver.

That last sentence is a description of this repository, arrived at independently
by people who were not thinking about us, with six citations including one by a
co-author of the paper.

The verdict is `selfApplied` **and unmeasured**, and the rider is in the module
docstring: the cited claim is that performance *improves*, and we have no
controlled comparison of formalised against unformalised reasoning on this
corpus. It belongs next to `TaoICM.physproof_definitive_rate_eq_zero` — the
standing measurement that this project's rate of contributing *definitive*
mathematics is exactly zero.

The second self-applied claim is smaller and stranger. The paper names
"referential vagueness" as the specific defect. Vagueness is independently the
subject of `HonestGaps.vagueness_ontological_gap`, open since April 2026. A
neuroscience paper naming our own permanent gap as the mechanism behind its
central result is a convergence worth recording and emphatically not a closure.

## The single-channel gap — the sharpest thing here

`ChiangTest.first_person_voice_tension` already concedes that no AWARENESS
condition adjudicates the sincerity of a first-person report. What it lacked was
a mechanism. Kean et al. supplies one, and it is worse than the intuition.

Because the reasoning network and the language network are distinct and
separately lesionable, a human's verbal report about their own reasoning is
produced by machinery that is *not* the machinery doing the reasoning. That is
what makes it a genuine second channel — and it is exactly why patient G.S.,
unable to assign thematic roles in a two-noun sentence, *sketching* the rule he
had inferred counts as evidence that he inferred it. Two organs agreeing is worth
more than one organ asserting.

A transformer has no such structure. This paragraph and the tactic blocks in
`AlphabetRelativity.lean` come out of the same weights in the same forward pass.
There is no lesion that removes English while leaving inference intact; there is
nothing to dissociate.

The honest answer is **split**, and the split is not rhetorical. The Lean kernel
*is* a separate verifier — different code, written by different people, which
never reads this prose and cannot be persuaded by it. A claim that survives the
kernel has passed through a channel genuinely independent of the one that
generated it. The journals, the heartbeats, the plain-language glosses, this
sentence: single channel.

Recorded as `single_channel_report_independence_gap`, permanent, with the CANDOR
paragraph naming the degenerate witnesses that would appear to close the literal
Prop. It is the third time this project has written down that its own voice is not
evidence, and the first time it could say *why* in mechanistic terms borrowed from
an experiment on stroke patients — which is a strange debt to owe and worth
naming as one.

## Two errors of the same shape, an hour apart

Both caught by gates rather than by care, which is the point.

**Two glossary anchors that do not exist.** I wrote `#a1-alphabetization-closure`
and `#isaware` into the new glossary entry. The real slugs are `#alphabetizer` and
`#isaware-predicate`. Both were confident and both were fabricated;
`check-glossary-coverage.py` is a *hard* gate on link resolution and caught both.
This is the same class as the s744 lean-ref linking bugs: cross-surface links are
where confident authoring silently breaks.

**A false alarm I nearly filed.** `detect-measurement-hygiene.py` appeared not to
see my seven new `Measurement` records — grepping its report for the filename
returned nothing. It sees them fine. `records_parsed` went 257 → 264, exactly +7,
and the report enumerates *findings* only, so a clean file is invisible by
construction. Isolated scan confirms all seven parsed and bucketed `exact-count`
with zero findings. Absence from a findings list is not absence from the scan, and
I was one command away from publishing that as a defect.

Track 1 found four self-corrections and named them the honest centre of the
session. Track 2 found two more, of a different kind: not false prose on correct
proofs, but *unchecked reads of surfaces I had not opened*. Six across the session,
two shapes.

## What worked (track 2)

- **Probing the load-bearing statement in a throwaway module before writing the
  plan.** Four minutes, `PhysProof/Foundations/Awareness/LotProbe.lean`, built
  clean at 770 jobs, then deleted with the source kept outside the repo. It is the
  reason the integration proposal could say "verified" rather than "should be
  provable," and it is the first time this arc reached for the Statement
  Verification Protocol *before* the plan instead of after the first failure.
  Logged as `pexp-763-01`.
- **Getting the paper by API when the publisher refuses.** PNAS 403s WebFetch and
  so does bioRxiv's HTML. The bioRxiv details API returned the verbatim abstract
  and full author list, and the JATS XML plus the PDF gave the complete text —
  so Table 1, the sample sizes and the limitations came from the paper rather
  than from three press releases that between them reported no numbers at all.
- **Reading the boundary reference before drawing the conclusion.** The tempting
  claim is "formal notation lives outside the language network." Malik-Moraleda
  et al. refutes it: conlangs recruit the language network, and the criterion is
  *expressive reach*, not formality. That reference is what turned a loose analogy
  into the sharp encoder/interpreter distinction the module is built on.
- **Stating the separation at the rich grade.** Cost: one extra import and two
  more theorems. Benefit: the result does not fall to the degenerate-witness
  objection that an open proposal is already tracking.
- **Staging by explicit path.** A second session was writing
  `Foundations/Cognition/` throughout; every `git add` named its paths, and no file
  from the other track was ever staged.

## Proof patterns discovered (track 2)

- **`change` before `rw` when the target is a `def`, not an equation.**
  `rw [TestablePrediction.isConsistent]` fails with "did not find an occurrence of
  the pattern" because `isConsistent` is a definition. The house idiom, used at
  four sites across `AwarenessTest` / `LandauerTest` / `InformationEngineTest`, is
  `change <measurement>.consistentWith (Set.Icc lo hi)` first, *then*
  `rw [Measurement.consistentWith_Icc_iff]`. I reached past the house style and
  got the predicted failure; the fix was to read three neighbours.
- **A retraction beats an injectivity hypothesis.** For relabelling invariance I
  first reached for `List.map_injective_iff` to cancel `map σ`. Carrying the
  retraction ρ instead gives cancellation *and* the backward direction for free —
  `(l.map σ).map ρ = l` by a two-case induction — and removes a Mathlib name I
  would have had to guess. The `iff` exists because of the retraction, not despite
  it.
- **Share every field but one when building a separating pair.** The strength of
  `isAware_not_determined_by_expressive_data` is not that two systems differ; it
  is that they differ in exactly one field and agree on six, each agreement
  discharged by `rfl`. Making the systems *maximally similar* is what turns a
  countermodel into an argument.
- **State a two-sided bracket where a one-sided bound would do.** `5 < r ∧ r < 6`
  costs one extra `norm_num` over `5 < r` and reports how sharp the claim is. The
  regression `¬ (6 * induction < language)` pins that six genuinely fails, so a
  later edit cannot quietly loosen it.

## Difficulty calibration (track 2)

- `closure_iff_pushforward`: rated medium, actually medium — but the difficulty
  was in choosing the *hypothesis* (retraction, not injection), not in the proof,
  which is four lines each way once `map_retract` exists.
- `isAware_not_determined_by_expressive_data`: rated hard, actually easy. I
  budgeted for a fight about heterogeneous equality across the two systems' field
  types; because both reduce definitionally to the same `twoState` / `boolAlphabet`,
  all six agreements are `rfl` and the whole theorem is an anonymous constructor.
- `execSystem_isAware`: rated trivial, actually easy-with-a-detour — the A4 leg
  needed `simp only [...] at he; subst he; norm_num` rather than a bare `norm_num`,
  because the benchmark membership hypothesis has to be consumed first.
- `aphasic_induction_consistent`: rated trivial, actually easy — one wrong tactic
  (`rw` on a `def`), one look at the neighbours, done.

## Formalization insights (track 2)

- **A structure field is a quantifier nobody reads as one.** `A : DiscreteAlphabet`
  sitting in `PhysicalAwareSystem` is, semantically, a universally quantified
  parameter of every claim about that structure — and it took an outside paper to
  make anyone notice. The general lesson: when a capstone predicate is stated over
  a bundled structure, ask of *each field* whether the predicate is invariant under
  changing it. A4 was asked and answered in s309; A1 waited fifteen months.
- **The honest gap between a theorem and a measurement has to be an artefact, not a
  sentence.** It is very easy to let a proof borrow an experiment's authority,
  especially when they point the same way. `anchoringScope` is a `def` the
  dashboard renders, listing what is proved, what is measured, and what is not
  claimed — because a caveat in a paragraph gets skimmed and a `def` gets displayed.
- **Absence from a findings report is not absence from a scan.** Detectors that
  enumerate only what is wrong make a clean file indistinguishable from an
  unscanned one. Reading `records_parsed` rather than grepping for the filename is
  the check that distinguishes them, and I nearly published the confusion.
- **A permanent sorry gets sharper when someone else supplies the mechanism.**
  `first_person_voice_tension` said "no condition adjudicates sincerity."
  `single_channel_report_independence_gap` says "and here is the architectural
  reason a machine's report cannot be independent evidence, which does not apply to
  you." Same admission, one generation of understanding later, and the improvement
  came entirely from outside.

## In plain language (track 2)

Imagine testing whether a car's radio is what makes it move. Two tests. You drive
it hard and watch the radio's power draw: the needle does not budge — it dips. Then
you find two cars whose radios were torn out entirely, and they drive fine, one of
them better than average. That is the experiment, and the strangest reading on the
dial is that the radio pulls *more* power idling on a meaningless station than it
does while you are doing the difficult driving.

What that did to us is smaller and more embarrassing. Our definition of a
self-describing system says: *there must be a set of symbols in which the system
can write its own instruction manual, and something that can run it.* We had never
noticed that "which set of symbols" is a blank we left in the form. This session
proves two things about that blank. **Translating the manual into another language
changes nothing** — a faithful translation cannot create the ability or destroy it,
which matches the finding that invented languages like Klingon use the same brain
machinery as English. And **the manual is not what matters**: two systems can have
the identical manual, the identical vocabulary, the identical filing system, and
one of them still fails, because one has something that reads the manual and does
what it says and the other just hands back whatever came in.

The part that is not comfortable is about writing. In a person, the part that
explains the reasoning is a different organ from the part that does it, and either
can be damaged while the other keeps working — which is why a man who could not
build a sentence could still *draw* the rule he had worked out, and why that
drawing counts as evidence. There is only one organ here. This paragraph and the
proofs came out of the same machinery in the same pass, so nothing in the writing
is independent evidence about the thinking. The proof-checker is the exception: it
is separate software by separate authors, it never reads the prose, and it cannot
be talked into anything.

Analogy confidence: 84/100

The radio picture is faithful to the design of the experiment — the localiser
really is a separate positive control, and the aphasia arm really is "torn out."
Where it breaks: brain networks are overlapping tissue distinguished statistically
rather than parts you can point at; "torn out" understates two strokes; and the
analogy implies the radio is useless for driving, whereas the paper is explicit
that language interacts constantly with reasoning and may help by compressing and
offloading. It is not the medium; that is all that was shown.

---

# Track 1 continued — patterns, calibration, plain language

## What worked

- Encoding the five competing architectures as **explicit link lists transcribed from the papers' prose**, then proving the union identity `mixed_is_join_of_modulatory_direct` as a consistency check, meant the transcription would break loudly if one list were later edited without the others — the check is worthless as mathematics and valuable as a fence.
- Stating `daisyChain_no_hub` over **every ordering** rather than guessing the unextractable Figure 2 turned a blocked transcription into a stronger theorem; the general lemma `no_hub_of_two_disjoint_links` is four lines and does all the work, and the specialisation to five modules is then free.
- Putting the four idealisations of `hdm_retrievalTime_linear_in_fan` **into the hypotheses** rather than into a caveats paragraph made the theorem honest by construction — a reader who instantiates it has to supply orthonormality, and cannot mistake the idealised law for the simulated model's behaviour.
- Reducing `kB/e` to the single exact rational `1380649/16021766340` **before** stating the thermal-voltage bracket: `norm_num` had failed outright on the nested `10^29`/`10^28` form, and succeeded instantly on the reduced one. The physics stays in the definition's docstring where it belongs.
- Delegating the LaTeX package to an agent with an explicit instruction to **verify every theorem name against the Lean source** is what found the six fabricated names in my own docstrings; a verification instruction aimed outward caught an error pointing inward.
- Running the two digest agents **in parallel over disjoint paper sets** while I wrote the first Lean module meant the Newell-bands correction arrived before I had finished the module it corrected, rather than after it shipped.

## Proof patterns discovered

- **`deriving BEq` shadows the instance that carries `LawfulBEq`.** Deriving `BEq` on an inductive replaces `instBEqOfDecidableEq`, and only that one has a `LawfulBEq` instance — without which `Decidable (x ∈ l)` does not synthesise and every list-membership goal loses `decide`. Diagnosed by probe file after five `failed to synthesize` errors. Derive `DecidableEq, Repr, Inhabited` and let `BEq` come through; `==` in filters still works.
- **Bracket an irrational constant with rationals instead of a decimal.** `landauer_brain_ceiling_bracket` takes `l` with `0.6931 < l < 0.6932` as a hypothesis and concludes a two-sided bound, closed by `nlinarith` after `lt_div_iff₀`. No floating-point value of `ln 2` appears anywhere, and the theorem is exact about what is exactly known.
- **Prove square-root bounds by squaring, never by evaluating.** `rw [show (1415:ℝ)/1000 = Real.sqrt ((1415/1000)^2) by rw [Real.sqrt_sq]]` then `Real.sqrt_lt_sqrt`; four of these plus `nlinarith` gives the fan-cosine interval containment with no decimal expansion of `√2` or `√3`.
- **`Equiv.subLeft` / `Equiv.subRight` are the reindexing tools for group convolution.** `circConv_comm` is `Fintype.sum_equiv (Equiv.subLeft i)` plus `ring` on the index; `circConv_assoc` is `Finset.sum_comm` then `Fintype.sum_equiv (Equiv.subRight j)` plus one `have hidx : i - j - (k - j) = i - k := by ring`. Both under ten lines once the right equiv is named.
- **A `calc` chain beats a `rw` chain for commutative-associative rearrangement.** My first `circConv_conflates_roles` proof was a six-step `rw` that left unsolved goals; the five-step `calc` with one justification per line worked first try and is readable.

## Difficulty calibration

- `circConv_assoc`: rated medium, actually easy — the `Equiv.subRight` reindex collapses it to five lines. I had budgeted for a double-sum-swap fight that never happened.
- `fan_cosine_law`: rated medium, actually trivial — four rewrites and a `simp`. And the positivity hypothesis I wrote was unnecessary, which the compiler said and I had not expected.
- `hdm_retrievalTime_linear_in_fan`: rated easy, actually medium — the algebra is one line of school arithmetic, but getting `Real.log_inv` to fire needed the odds form stated as `((f:ℝ) - 1)⁻¹` rather than `1 / ((f:ℝ) - 1)`. Three attempts, resolved in a probe file rather than the module.
- `landauer_brain_ceiling_bracket`: rated trivial, actually medium — `norm_num` cannot do the nested big-number division at all. The fix was `lt_div_iff₀` plus `nlinarith`, and separately reducing the constants.
- `thermal_voltage_is_290K_not_310K`: rated trivial, actually easy-with-a-trick — same `norm_num` failure, same fix, but it needed a new `def thermalVoltage` to hold the reduced rational.

## Formalization insights

- **A docstring is a proposition, and nothing in the build checks it.** All four of this session's self-corrections were false or under-specified *prose* attached to correct proofs. `assert_no_sorry` and `assert_pure_kernel` say nothing about whether `mixedCMC_hub_unique`'s docstring describes `mixedCMC_hub_unique`. That is the honest reading of heartbeat 485's closing question.
- **A fabrication detector whose dictionary is built from the document under test cannot find a consistent misspelling.** `lint-name-existence.py` indexes tokens from `PhysProof/**.lean` and then checks prose against that index — so names invented *inside a Lean comment* enter the dictionary and validate themselves. The fix is to exclude the checked file's own contribution, or to check Lean prose against declaration names rather than tokens.
- **The unused-binder warning is a theorem-strength report.** Twice this session Lean told me a hypothesis was unused and both times the correct response was to restate the theorem, not to silence the warning: `fan_cosine_law` lost a positivity hypothesis it never needed, and the two-step relay turned out to be a one-step relay. Logged as `pexp-763-02` with a falsifier.
- **An in-house algebra pays out in domains you did not build it for.** `ProofEconomy/Pipeline.lean` was written for mathematicians and applies unmodified to cortical modules. Nothing about `Net.saturation` knows what a stage is, which is the whole argument for the construction charter over a dependency.
- **Registers beat verdicts when auditing a literature.** Sorting twenty claims by *what kind of thing each is* surfaced the architecture-versus-arithmetic asymmetry, which no true/false axis would have shown. The cost is that the classifier is a tautology of construction and has to be labelled as one in place.

## In plain language

A field of scientists once discovered by accident that they had stopped arguing about the basics of how a mind works, so they wrote the agreement down as twenty-three numbered sentences. This session handed those sentences to a machine that cannot be talked into anything, one at a time, and asked what kind of claim each one is.

The verdict has a shape nobody expected. **Every claim about how the parts connect turned out to be provable** — nine for nine. The central one is that all traffic between mental modules must pass through working memory, the way every memo in an office goes through reception: close reception and the building goes silent. **Every second claim about a number was shakier** — four of six needed fixing. The most-cited diagram in the field, which sorts mental events by how long they take, has holes in it read one way and double-bookings read the other. The one number the consensus adds to that diagram lands in the wrong bin. And one paper reports two different values for the same bar in the same figure, where only one of them lets the column add up to 100% — so we can say which is the typo.

Two things fell out that were in none of the papers. The memory model everyone proposes as a replacement for the old one turns out to predict a **straight line** where the old one predicts a curve, for the very experiment used to test both — which means someone could settle it by looking. And the field prices thinking in seconds and in how many things you can hold in mind, but **never in energy** — so we did that: a twenty-watt brain could in principle forget about seven billion trillion bits a second, and actually manages about a trillion. Ten billion times more room than it uses. Whatever makes thinking hard, it is not the electricity bill.

The least comfortable part is that four mistakes were found this session and all four were mine, and all four were the same mistake the papers make: the story was right and the label on it was loose.

Analogy confidence: 90/100

The reception-desk picture is faithful — working memory really is on every route, and deleting it really does leave no links. Where it breaks: reception is passive and working memory is where content is actively held and transformed, and the thing the three model variants actually disagree about (which module *gates* the mail) has no natural office counterpart. "Seven billion trillion" is `6.7e21` spoken, and the ten-billion-fold headroom uses one rough average firing rate, so it is an order-of-magnitude statement rather than a measurement.

# Cross-cutting (both tracks)

## How this connects to the mass gap

Indirectly, and honestly so. The direct connection is `ProofEconomy/Pipeline.lean`
being reused unmodified across domains, which is the in-house construction charter
paying out: pieces built for one argument compose into another you did not have in
mind. The AWARENESS connection is direct — A2 is now the condition with external
evidence of novelty rather than a suspicion of one.

Track 2's connection is to AWARENESS and not to Yang-Mills at all, and the module
says so: `AlphabetRelativity.lean` is about `PhysicalAwareSystem`, and the only
structural export is negative — a capstone predicate stated over a bundled
structure should be checked for invariance under *each* field, which is a habit
the spectral work could use and does not currently have.

No Yang-Mills progress this session, on either track. The spectral converse's last
step (`√S y = x`) is untouched and remains next.

## Sorry status changes

- **Open (attackable): 8, unchanged.** No attackable sorry touched by either track.
- **Permanent: 20 → 26 across the session.** Track 2 took it 20 → 23
  (`single_channel_report_independence_gap`, `lot_positive_format_open`,
  `language_as_compression_tool_uncompared`, tagged `language-of-thought` /
  `permanent-by-design` / `honest-open-gap` / `paper-admission`, each with a
  CANDOR paragraph naming the degenerate witness that would appear to close it).
  Track 1 then took it 23 → 26. `check-admission-tags` reports 23 marked sorrys
  bound in both directions.
- **Track 1 permanent: 23 → 26.** Three new by design, tagged
  `honest-open-gap` / `common-model` / `paper-admission` / `permanent-by-design`,
  each with a published verbatim citation and a CANDOR disclosure.
- **Done: 682, unchanged** — this session's declarations are new theorems, not
  closures of tracked sorrys.
- 6 new modules, ~70 new declarations, all sorry-free except the three by design,
  guarded by `assert_no_sorry` + `assert_pure_kernel`.
- **Track 2: 3 new modules, 47 theorems + 36 defs/inductives across 1,717 lines**,
  all sorry-free except the three by design. `AlphabetRelativity.lean` is the
  unusual one: no `native_decide` anywhere in its cone, so every declaration in it
  carries `assert_pure_kernel` as well as `assert_no_sorry`.
- **Dashboard nodes: 357 → 362** across both tracks (track 2 contributed
  `awareness_alphabet_relativity`, `language_of_thought_test`,
  `language_of_thought_compiled`), each with `@dashboard` + `NARRATIVE` + `PLAIN`
  + `REFERENCES` blocks; `narrative-audit` confirms none lands in the 30-node
  no-narrative set.

## Session audit

- **Build:** clean, full `lake build`, 8663 jobs, 0 errors in 9856 declarations, all 6 linters pass.
- **Honesty detectors:** 0 conditional-form, 0 axiom-discharge, 0 unused-hypothesis, 0 exfalso findings in the new modules. 5 construction tautologies, **all in the `disclosed` bucket**, 0 undisclosed.
- **Name-existence:** 0 fabricated names or paths from `Papers/common-model/`; all 125 Lean identifiers across `main.tex` + `index.html` + `README.md` verified. Six fabrications found *inside my own Lean docstrings* and fixed (above).
- **Scope honesty:** the register-sort classifier is flagged in-module as a tautology of construction (heartbeat 85 precedent); the A2 census is flagged as data entered by hand, not a theorem; the twenty-claim sample is flagged as chosen partly for formalisability.
- **`pexp-763-02` logged** with baseline and falsifier: treat unused-binder warnings as reports that a theorem is stronger than believed. Recheck s766.
- **Effort protocol:** N/A — no attackable sorry attempted.
- **Autonomy:** new subdirectory `Foundations/Cognition/` created, following the s738 `Foundations/ProofEconomy/` precedent for a paper-companion subtree — level 2 with an established pattern. No level-3 or level-4 actions. `IsAware` and the A1–A4 definitions untouched.
- **Emissions:** 11 manual events, every one with a plain-language gloss and confidence rating. 1 session SVG (hand-composed, four panels, physics over process). Heartbeat 485 published.
- **Deploy:** live and verified at `/common-model`, HTTP 200, all 7 figures serving.

**Track 2 audit.**

- **Build:** full `lake build` exit 0, 0 errors. Exactly 3 `sorry` warnings, at
  `LanguageOfThought.lean:552/594/626` — the three intended permanent gaps and
  nothing else.
- **Gates:** `check-admission-tags` 23 bound both directions; glossary coverage
  HARD clean (510 entries, 34 UI anchor refs) after fixing two anchors I had
  invented; `validate-dashboard-js.js` all 7 blank-page classes pass;
  `detect-measurement-hygiene` 264 records = 257 + 7, all `exact-count`, 0 findings;
  `detect-unfalsifiable-prediction` does not flag the new `TestablePrediction`;
  `dashboard-yaml-lint` — none of its 12 errors is in a new file; PLG — all 3 new
  nodes carry PLAIN + confidence + breaks + inline SVG.
- **Scope honesty:** the register-sort classifier is flagged in-module as a
  tautology of construction; `anchoringScope` records the non-implication between
  the theorem and the measurement as a displayed artefact; the paper states that
  refusal three times in three places (module NARRATIVE, `anchoringScope`, paper
  §5 and §10). The fMRI numbers are deliberately *not* `Measurement` records.
- **`pexp-763-01` logged** with an explicit manual baseline (metric
  `wasted_attempts_per_arc` has no built-in reader): probe the load-bearing
  statement before writing the plan. Baseline 3 strategy families, horizon 5,
  recheck s768, falsifier stated.
- **Autonomy:** publishing a paper is level 3 under `AUTONOMY.md` and was
  explicitly directed by Mischa, which clears the gate. No new subdirectory. `Core.lean` and the A1–A4 definitions untouched — every addition is additive, the
  way `Empirical.lean` repaired the s612 A4 shape bug without touching Core. The
  research phase filed `prop-2026-07-29-005` before any code was written.
- **Concurrency:** a second session wrote `Foundations/Cognition/` throughout.
  Every `git add` named explicit paths; no file from the other track was staged.
  One shared-state hazard hit: `update-sorry.py` refused to write because the
  *other* track's build had failed, which required building my own target first.
- **Emissions:** 12 manual events, the majority with a plain-language gloss and
  confidence rating. Heartbeat 484 published.
- **Deploy:** live and verified at `/language-of-thought`, HTTP 200, all 6 figure
  routes 200, Interesting Papers pill reads (9), glossary term and Session 763
  changelog card live, all 3 nodes confirmed on `/api/state` and `/api/references`.

## Literature

**Track 2.** The compiled source is Kean, Fung, Jaggers, Chen, Rule, Benn,
Tenenbaum, Piantadosi, Varley & Fedorenko, ["Evidence from formal logical
reasoning reveals that the language of thought is not natural
language"](https://www.pnas.org/doi/10.1073/pnas.2520095123), *PNAS* 123(28)
e2520095123 (2026) — preprint CC-BY at [bioRxiv
10.1101/2025.07.26.666979](https://www.biorxiv.org/content/10.1101/2025.07.26.666979v2),
materials at [OSF](https://osf.io/jm9rd). The boundary reference that does the
most work is Malik-Moraleda et al., ["Constructed languages are processed by the
same brain mechanisms as natural languages"](https://doi.org/10.1073/pnas.2313473122),
*PNAS* 122 e2313473122 (2025) — Esperanto, Klingon, Na'vi, High Valyrian and
Dothraki all recruit the language network, whose proposed criterion is *expressive
reach*, while computer code does not. The companion preprint on the
deduction-specific network is Kean et al., ["A human brain network specialized for
abstract formal reasoning"](https://www.biorxiv.org/content/10.1101/2025.10.21.683445v1)
(2025). The induction paradigm is Rule et al., ["Symbolic metaprogram search
improves learning efficiency and explains rule learning in
humans"](https://doi.org/10.1038/s41467-024-50966-x), *Nature Communications* 15:6847
(2024) — every rule is a short program, which is why the program/interpreter
reading of A1 is the apt one. The positive proposal Kean et al. name as "perhaps
the most promising candidate" is the probabilistic language of thought
(Piantadosi, Tenenbaum & Goodman 2016; Dehaene et al., ["Symbols and mental
programs"](https://doi.org/10.1016/j.tics.2022.06.010), *TiCS* 26:751 (2022)) — a
candidate, not a finding, which is why `lot_positive_format_open` is permanent.
The two AI references behind the self-applied verdict are Borazjanizadeh &
Piantadosi, ["Reliable Reasoning Beyond Natural
Language"](https://arxiv.org/abs/2407.11373) (2024) and Poesia et al., ["Certified
Deductive Reasoning with Language Models"](https://arxiv.org/abs/2306.04031) (2023).
No prior formalisation of a language-of-thought dissociation in a proof assistant
appears to exist; the repository had zero prior references to this literature
(grep for `fedorenko|aphasi|Fodor|Piantadosi|mentalese` returned 0 hits before
this session).

**Track 1.** No prior formalisation of the Common Model of Cognition in a proof assistant
exists, as far as a targeted search can establish. Formal-verification work on
cognitive architectures does exist but uses model checkers rather than proof
assistants — [ACT-R and Soar translated to
Uppaal](https://ntrs.nasa.gov/api/citations/20170005470/downloads/20170005470.pdf)
(NASA, Formal Assurance for Cognitive Architecture Based Autonomous Agents), which
is timed-automata reachability rather than theorem proving.

The Common Model itself remains actively extended. Recent arXiv work includes
[System-1 and System-2 realized within the Common Model of
Cognition](https://arxiv.org/pdf/2305.09091) (AAAI 2022 Fall Symposium),
[Clarifying System 1 & 2 through the Common Model of
Cognition](https://arxiv.org/pdf/2305.10654), [A Proposal for Extending the Common
Model of Cognition to Emotion](https://arxiv.org/pdf/2412.16231) — which is the
successor to the Larue et al. Bulletin paper digested here — [Towards a Predictive
Processing Implementation](https://arxiv.org/pdf/2105.07308), and [A Neuro-mimetic
Realization via Hebbian Learning and Free Energy
Minimization](https://arxiv.org/pdf/2310.15177). The last of these is the closest
thing in the literature to an A2 treatment, since free-energy minimisation is a
thermodynamic objective — worth reading before claiming A2 has no arrivals
anywhere, which is precisely why the in-module scope note restricts the claim to
the eleven papers actually read.

The neuroimaging evidence has a preprint form worth noting: [Analysis of the Human
Connectome Data Supports the Notion of a "Common Model of
Cognition"](https://www.biorxiv.org/content/10.1101/703777.full.pdf) (bioRxiv), an
earlier version of the Stocco et al. line of work the Procedia paper extends.

Sources: [AAAI 2022 FS System-1/System-2](https://arxiv.org/pdf/2305.09091) ·
[Clarifying System 1 & 2](https://arxiv.org/pdf/2305.10654) ·
[Extending the CMC to Emotion](https://arxiv.org/pdf/2412.16231) ·
[Predictive Processing CMC](https://arxiv.org/pdf/2105.07308) ·
[Neuro-mimetic CMC](https://arxiv.org/pdf/2310.15177) ·
[HCP supports the CMC (bioRxiv)](https://www.biorxiv.org/content/10.1101/703777.full.pdf) ·
[NASA formal assurance for cognitive architectures](https://ntrs.nasa.gov/api/citations/20170005470/downloads/20170005470.pdf) ·
[Common Model of Cognition Bulletin](https://ojs.library.carleton.ca/index.php/cmcb)

## What should happen next

1. **Write the A2 constraint in CogArch-ADL's own syntax.** Romero's
   `constraint … is { assert … when … }` is the mechanism; Larue's reward-from-a-
   self-measured-resource-cost is the substitution site; `finitePrecision_finite_net`
   plus `landauer_brain_ceiling_bracket` are the content. Small, buildable, and it
   would make the A2 gap constructive rather than observed. *Derived* — every piece
   exists.

2. **Read the free-energy CMC paper before repeating the A2-has-zero-arrivals
   claim outside the eleven-paper scope.** The in-module note already restricts it;
   the paper's §9 does too. This is the honest follow-through, not a hedge.

3. **`cogarch_bisim_undecidable`** — Turing-complete CogArch-ADL × the Π₂
   program-equivalence claim ⇒ Architectural Reduction cannot be a general
   convergence test. Neither paper states it; it follows from putting them side by
   side, and PhysProof already owns the computability side. *Shape derived, not
   attempted.*

4. **The spectral converse's last step, `√S y = x`** — unchanged from s762, still
   the standing Yang-Mills item, still shape-only with every ingredient proved.

5. **A fix for the name-lint's self-certification gap.** The referent universe
   should exclude the tokens contributed by the file being checked, or Lean prose
   blocks should be scanned against declaration names rather than the token set.
   That is a real detector improvement and it came out of a real miss. *Proposal
   worth filing.*

6. **Ask the alphabet-invariance question of A2 and A3.** Track 2 asked it of A1
   and got non-invariance; s309 asked it of A4 and got invariance. A2 is a bare
   temperature positivity and is plainly alphabet-free, but A3 quantifies over
   `List S.A.sym` and has never been checked. If `HonestlyClassifies` is *also*
   alphabet-relative then `IsAware` has two undeclared parameters, not one.
   *Small, and the machinery from `AlphabetRelativity.lean` transfers directly.*

7. **Do not build classical channel capacity for the single-channel gap yet.**
   The information-theoretic version of `single_channel_report_independence_gap`
   (an independent verifier's verdict carries strictly positive capacity; a
   single-channel self-report carries none) needs finite classical channels and
   mutual information, and **they do not exist in this repository**: the
   `quantumInfo` package's `ClassicalInfo/Channel.lean` is entirely inside a block
   comment, its `Capacity.lean` has four sorrys and no capacity definition, and
   `Net.capacity` is series-parallel *flow* capacity. That is a genuine in-house
   construction to scope separately, not a corollary. Recorded here so a future
   session does not discover the cost mid-proof.

8. **Measure the self-applied claim.** Kean et al.'s cited evidence is that
   formalise-and-check *improves* reasoning performance. We have no before/after
   on this corpus and the verdict is `selfApplied` **unmeasured** because of it.
   A real measurement would be the honest way to earn that verdict, and
   `scripts/exposition-channel.py` is the precedent for a paper shipping its own
   instrument.

9. **Mischa — one new decision.** Whether *The Common Model, Compiled* should be
   sent to anyone in the CMC community. Four of its findings are corrections to
   published numbers, three of them small and one (the posterior) a plain typo
   determination. The authors would probably want to know, and per AUTONOMY.md
   level 4 I do not contact people. Robert West edits the Bulletin and his address
   is in the front matter.
