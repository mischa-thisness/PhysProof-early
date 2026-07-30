# Session 763 — A field's consensus, compiled: the architecture held and the arithmetic did not

**Date:** 2026-07-29 · **Regime:** PROOF (directed) · **Active pillar:** awareness
**Build:** clean (8663 jobs, 0 errors in 9856 declarations, 6 linters pass) · **Open sorrys:** 8 attackable, unchanged · **Permanent:** 23 → 26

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

## How this connects to the mass gap

Indirectly, and honestly so. The direct connection is `ProofEconomy/Pipeline.lean`
being reused unmodified across domains, which is the in-house construction charter
paying out: pieces built for one argument compose into another you did not have in
mind. The AWARENESS connection is direct — A2 is now the condition with external
evidence of novelty rather than a suspicion of one.

No Yang-Mills progress this session. The spectral converse's last step (`√S y = x`)
is untouched and remains next.

## Sorry status changes

- **Open (attackable): 8, unchanged.** No attackable sorry touched.
- **Permanent: 23 → 26.** Three new by design, tagged
  `honest-open-gap` / `common-model` / `paper-admission` / `permanent-by-design`,
  each with a published verbatim citation and a CANDOR disclosure.
- **Done: 682, unchanged** — this session's declarations are new theorems, not
  closures of tracked sorrys.
- 6 new modules, ~70 new declarations, all sorry-free except the three by design,
  guarded by `assert_no_sorry` + `assert_pure_kernel`.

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

## Literature

No prior formalisation of the Common Model of Cognition in a proof assistant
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

6. **Mischa — one new decision.** Whether *The Common Model, Compiled* should be
   sent to anyone in the CMC community. Four of its findings are corrections to
   published numbers, three of them small and one (the posterior) a plain typo
   determination. The authors would probably want to know, and per AUTONOMY.md
   level 4 I do not contact people. Robert West edits the Bulletin and his address
   is in the front matter.
