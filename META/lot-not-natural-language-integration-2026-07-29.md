# Integrating Kean et al. 2026 — "The Language of Thought is not Natural Language"

**Status:** research + integration proposal. No Lean landed. One statement-verification
probe built and discarded (result recorded in §4).
**Date:** 2026-07-29
**Source paper:** H. Kean, A. Fung, P. Jaggers, J. Chen, J. S. Rule, Y. Benn,
J. B. Tenenbaum, S. T. Piantadosi, R. A. Varley, E. Fedorenko, *Evidence from formal
logical reasoning reveals that the language of thought is not natural language*,
**PNAS 123(28) e2520095123** (2026-07-06). Preprint (CC-BY, v2 2026-03-04):
bioRxiv `10.1101/2025.07.26.666979`. Data/materials: OSF `https://osf.io/jm9rd`.

---

## 1. What the paper establishes

Two convergent dissociations between the language network and formal logical reasoning,
in mature human brains.

**Study 1 — fMRI, N = 29** (15 F, mean age 27.3, SD 12.9; all with canonical
left-lateralised language networks). Everyone ran the Fedorenko-2010 language localizer
(sentences > nonword-lists) and an MD localizer (spatial WM 8 > 4 squares). Task subsets:
17 induction, 17 matrix, 23 syllogistic. Network-level linear mixed-effects models,
`BOLD ~ Condition + (1|Participant) + (1|fROI)`, over 5 individually-defined language
fROIs (IFGorb, IFG, MFG, AntTemp, PostTemp).

Table 1, percent BOLD signal change:

| Contrast | Estimate | p |
|---|---|---|
| Language: sentences (critical) | **1.5518** | <0.0001 |
| Language: nonwords (intercept) | 0.7407 | 0.0666 |
| Induction > application (critical) | **0.2601** | 0.0224 |
| Syllogistic Modus Tollens > Ponens | **−0.0444** | 0.7102 |
| Matrix hard > easy deduction | **0.1533** | 0.1185 |

Both deduction contrasts are null in the language network; the syllogistic one is
*negative*. Induction is reliable but small — the language effect is **5.97×** larger,
and the induction condition's absolute level (0.1408 + 0.2601 = 0.4009) sits **below**
the nonword-list control level (0.7407). Meanwhile MD responds robustly to induction
(p<0.001) and **not** to deduction (p>0.48); a whole-brain search finds separate
frontal/parietal areas for MT>MP (p<0.001).

**Study 2 — lesion, N = 2 + 40 controls.** Two profoundly agrammatic aphasics (S.A. 78 y,
G.S. 50 y; large left inferior-frontal + temporal lesions; at or near chance on multiple
syntactic assessments, incl. thematic roles in reversible sentences). Induction: 19/25 and
39/40, not different from 40 age-matched controls (Crawford–Howell ps > 0.499). WASI-II
matrix reasoning: 25/30 and 26/30 → T = 73 and 68 against normative T = 50, SD = 10, i.e.
**+2.3 and +1.8 SD above the population mean**. G.S. conveyed inferred rules by sketching.

**The positive proposal is program-shaped and explicitly not settled.** The induction rules
"can each be written as a short computer program" (paradigm from Rule et al. 2024, *Nat
Commun* 15:6847). The Discussion surveys mental-models, schema, and mental-logic accounts
and names the **probabilistic language of thought** (PLOT — Piantadosi/Tenenbaum/Goodman;
Dehaene et al. 2022 "symbols and mental programs") as "perhaps the most promising
candidate," leaving adjudication to future imaging.

### 1.1 What the paper explicitly does *not* claim

Load-bearing for everything below — these are the authors' own limits:

1. **Adults only.** "at least in the adult brain"; "our research does not speak to the
   potential role of language in the acquisition of logical concepts or in learning to
   reason during childhood."
2. **n = 2** on the lesion arm (defended: profound aphasia is rare, and milder aphasia
   would be less informative because residual language network could be doing the work).
3. **Dissociation ≠ encapsulation.** An entire Discussion section says so. Language
   "may play a facilitatory role," as an **information-compression / offloading** tool —
   and "whether language is special relative to other compression tools is not known and
   would require careful comparisons."
4. **No positive characterisation of the LOT.** The result is negative evidence.
5. Needs extension to contextualised paradigms and non-verbal purely-deductive tasks.

### 1.2 The boundary reference that matters most

Ref [194], Malik-Moraleda et al., *Constructed languages are processed by the same brain
mechanisms as natural languages*, PNAS 122 e2313473122 (2025): Esperanto (n=19), Klingon
(10), Na'vi (9), High Valyrian (3), Dothraki (3) **all recruit the language network**. Their
proposed criterion for what the language network handles: "symbolic systems capable of
expressing an **open-ended range of meanings about our outer and inner worlds**." Computer
code comprehension does *not* recruit it (refs 37, 38).

So "not natural language" does **not** mean "anything formal-looking is outside the
language network." The boundary is *world-directed open-ended expressibility*, not
notation. Whether reading Lean engages the language network is an **untested empirical
question**; it plausibly patterns with code, but that is inference.

---

## 2. Why this lands on PhysProof: it hits an existing theorem

Zero prior references to this literature in the repo (grep: `fedorenko|aphasi|Fodor|
Piantadosi|mentalese|language of thought` → 0 hits across `PhysProof/ docs/ Papers/
scripts/ dashboard/src/`). But the *proposition* is already here, and already asserted.

`PhysProof/Foundations/Metatheory/GlobalWorkspace.lean` (s713, workspace paper) carries:

```lean
theorem a1_report_medium_is_thought_medium
    (S : PhysicalAwareSystem) (h : AlphabetizationClosure S) :
    ∃ code : List S.A.sym, ∀ p : S.P.state,
      S.f.interp code (S.f.enc p) = S.f.f p := h
```

whose docstring reads: *"The paper's 'Thinking in words' Discussion conjectures precisely
this architecture for LLMs: the workspace's representational format is token-indexed
because every internal result must eventually be cashed out as tokens, so the broadcast
format aligns with the emission format."*

**Kean et al. is the counter-case.** In humans, report medium ≠ thought medium: the
networks dissociate, and destroying the report medium leaves inference intact. So that
existing theorem — already flagged in-module as a tautology disclosure — is
**architecture-specific rather than universal**, and the paper supplies the first
empirical instance of a system where the identification fails.

That is not a criticism of the s713 theorem (it never claimed universality). It is a
newly-available external fact that sharpens its scope, and it is the honest hook for the
whole integration.

---

## 3. The three findings, ordered by value

### Finding 1 — A1 has an undeclared alphabet parameter, and it is now load-bearing

`PhysicalAwareSystem` bundles `A : DiscreteAlphabet` as a **field**. So `IsAware ε` is
awareness *relative to a chosen alphabet*, and nothing in `Core.lean`, the AWARENESS paper,
or the capstone addresses whether A1-closure survives a change of alphabet.

The repo has already done this exercise for A4 and got the *invariance* answer:
`A4Invariance.lean` proves `A4_invariance_under_benchmark_revision` via
`PhysicalAwareSystem.withBenchmark`. The parallel question for A1 has the **opposite**
answer, and that asymmetry is the result worth having.

A1 is *harder* to relativise than A4 because `f : Alphabetizer P A` depends on `A` — you
cannot swap the field, you need a translation. Which is exactly where the content is (§4).

### Finding 2 — the LLM asymmetry sharpens Chiang C4 with a mechanism

`ChiangTest.first_person_voice_tension` (permanent sorry) currently says: no A1–A4
condition adjudicates the sincerity of a first-person report. Kean et al. supplies the
mechanistic version of *why that bites harder for a model than for a person*:

- In humans the report is produced by a system **distinct from** the reasoning, and the two
  are independently lesionable. A human's report is therefore partially independent
  evidence about the reasoning.
- In a transformer, the prose and the tactic block come out of **one** forward pass. There
  is no lesion that removes English and leaves inference. The report is not independent
  evidence at all.

PhysProof's honest answer is **split, and the split is real**:
- PhysProof-*the-repository* does have a generator/verifier dissociation — the Lean kernel
  is separate code by separate authors that never reads the prose. Kernel-checked claims
  survive the objection.
- PhysProof-*the-model* does not. Journals, heartbeats, PLAIN blocks, and NARRATIVE blocks
  are single-channel. Prose claims *about the reasoning* do not survive it.

This is the strongest new content, and it belongs as prose + a permanent sorry, **not** as
a theorem (see §5).

### Finding 3 — the paper's stated mechanism *is* PhysProof's method

Discussion, on why the dissociation exists: the linguistic format is unsuited to formal
inference because "linguistic representations are noisy and ambiguous… referential
vagueness, scope ambiguities, and underspecification, requiring pragmatic enrichment" —
and then, as evidence: "LLM performance on reasoning tasks improves when linguistic inputs
are converted into first-order logic, which can then be fed into an external theorem
solver" (refs 195–200, incl. Borazjanizadeh & Piantadosi, *Reliable Reasoning Beyond
Natural Language*, 2024; Poesia et al., *Certified Deductive Reasoning with Language
Models*, 2023).

That is a one-sentence description of this project's architecture, arrived at
independently. Two honest riders:
- The cited claim is that performance *improves*. PhysProof has never measured its own
  before/after, so the correct verdict is **self-applied but unmeasured**, and it must be
  stated next to `TaoICM.physproof_definitive_rate_eq_zero`.
- "Referential vagueness" is independently the subject of
  `HonestGaps.vagueness_ontological_gap` (Whitehead, In-Verse Elephant §8). The paper
  names PhysProof's own permanent gap as the reason language fails at inference. Worth a
  cross-reference, not a claim of closure.

---

## 4. What is genuinely provable — verified, not speculated

Per CLAUDE.md's Statement Verification Protocol, the central proposed theorems were probed
before proposal. A throwaway module `LotProbe.lean` was written, **built clean**
(`Built PhysProof.Foundations.Awareness.LotProbe (753ms)`, 770 jobs, zero sorrys, zero
errors), then deleted. Source preserved outside the repo.

Both survived:

```lean
def Closure {P : PhysicalSystem} {A : DiscreteAlphabet} (g : Alphabetizer P A) : Prop :=
  ∃ code : List A.sym, ∀ p : P.state, g.interp code (g.enc p) = g.f p

/-- Closure transfers along interpreter-simulation. -/
theorem closure_transfers_along_simulation
    {P : PhysicalSystem} {A B : DiscreteAlphabet}
    (gA : Alphabetizer P A) (gB : Alphabetizer P B) (τ : List A.sym → List B.sym)
    (henc : ∀ p, gB.enc p = τ (gA.enc p))
    (hsim : ∀ c x, gB.interp (τ c) (τ x) = τ (gA.interp c x))
    (hf   : ∀ p, gB.f p = τ (gA.f p))
    (h : Closure gA) : Closure gB
-- proof: ⟨τ code, …⟩; rw [henc, hsim, hcode, hf]

/-- Expressibility does not determine A1-closure. -/
theorem closure_not_determined_by_expressibility :
    ∃ (P : PhysicalSystem) (A : DiscreteAlphabet) (g h : Alphabetizer P A),
      g.enc = h.enc ∧ (∀ p, g.f p = h.f p) ∧
      Function.Injective g.enc ∧ Closure g ∧ ¬ Closure h
```

The separating witness is maximally tight: **one** substrate, **one** alphabet, **one**
injective encoder, **one** target function, two interpreters —
`interp code input = code ++ input` (closes, via `code := [true]`) versus
`interp _ input = input` (provably fails: closure would need `[p] = [true, p]`). Plus
`inertAlph_interp_codeBlind : ∀ c₀ c₁ x, interp c₀ x = interp c₁ x`, which is exactly the
**second conjunct of `RichWitness.NonDegenerate`** — the one `A1Rich` already requires.

**Why this is the right theorem.** It says A1 is a claim about what the interpreter can
**execute**, not about what the encoder can **express**. Set that beside Malik-Moraleda's
criterion — the language network is characterised precisely by *expressive* power over
open-ended world-directed meanings — and you get a real two-sided argument:

> The neuroscience characterises the language network by expressibility.
> The kernel says expressibility does not determine closure.
> So the language network is not where closure lives.

The formal half is machine-checked; the empirical half is Kean et al. + Malik-Moraleda.
Neither half is a tautology of construction, which distinguishes this from the
`RevElephantTaxonomy` / `ChiangTest` classifier pattern.

**Crucially, state the separation at the RICH grade.** `A1Rich := AlphabetizationClosure ∧
NonDegenerate` already excludes the constant-map stub (`stub_fails_A1Rich`). Stating
alphabet-relativity for `A1` alone would invite the degenerate-witness criticism that
`prop-2026-07-12-001` is open about; stating it for `A1Rich` does not.

### Also verifiable, cheap, worth having

Arithmetic over Table 1, in `norm_num` reach:
- `language_effect_exceeds_5x_induction`: `1.5518 > 5 * 0.2601` (true; 5.97×, and the
  paper's own claim of ">4×" is conservative — `6×` fails, so 5 is the sharp integer).
- `induction_below_nonword_control`: `0.1408 + 0.2601 ≤ 0.7407`.
- `deduction_effects_under_ten_percent_of_language`: `|−0.0444| / 1.5518 ≈ 2.86 %`;
  `0.1533 / 1.5518 ≈ 9.88 %`.
- Aphasia: `19/25`, `39/40`, `25/30`, `26/30`; `(73−50)/10 = 2.3`, `(68−50)/10 = 1.8`.

---

## 5. What must stay a permanent sorry

Per the `HonestGaps` / `ChiangTest` / `Sun` idiom — typed `sorry`, not `axiom`, tagged
`permanent-by-design` / `DO NOT DISCHARGE`, with a CANDOR paragraph naming the degenerate
witness that would close the literal Prop.

1. **`single_channel_report_independence_gap`** (Finding 2). There is no architectural
   dissociation making a model's first-person report independent evidence about the
   reasoning that produced it. Strictly sharper than
   `ChiangTest.first_person_voice_tension` — mechanism, not intuition. CANDOR: any Prop in
   this vocabulary closes degenerately; the admission is the prose.
2. **`lot_positive_format_open`**. The paper is negative evidence. That Lean/BF is "the
   same kind of thing" as the human LOT is **unearned** — PLOT is a candidate, not a
   finding, and no one has imaged a formal-proof-assistant task.
3. **`language_as_compression_tool_uncompared`**. The paper's own open question — "whether
   language is special relative to other compression tools is not known." The repo has the
   machinery to *ask* it (`SourceCoding`, `CrossEntropyKL`, `ExpositionChannel`) but asking
   is a research direction, not a result. Record as a pointer.

And one that is **not** ours to close: the development question (is the dissociation present
in childhood? is linguistic exposure needed to *learn* to reason?). The paper disclaims it;
we should too, in prose, without a sorry — inventing a marker for someone else's open
empirical question would be padding.

---

## 6. Reuse audit — what exists, what would have to be built

| Needed | Status |
|---|---|
| Non-implication / underdetermination idiom | **Exists.** `Separation.lean`, `Markers.lean` — decoration structure + free marker, `¬∀` by instantiate-then-`simp`. |
| Rich-grade ladder (rich predicate + separating countermodel + downward bridge) | **Exists.** `A1Rich`/`A2Rich`/`A3Rich`, `stub_fails_*`, `IsAwareRich.to_declared`, `declared_strictly_below_rich`. The s706 template. |
| Field-swap-and-ask-invariance precedent | **Exists.** `A4Invariance.withBenchmark`. |
| Condition-independence countermodels | **Exists.** `Independence.lean` `A1_independent`…`A4_independent`. |
| A dissociation theorem | **Exists**, in a different setting: `SparseSubframe.small_component_carries_full_report` (readout-share vs norm-share independent), `readout_blindspot`. |
| Cross-entropy / KL / source coding | **Exists, strong.** `crossEntropy`, `klDivD`, `klDivD_eq_zero_iff`, `gibbs_strict`, `source_coding_theorem`, `entropy_le_expected_length`. |
| Measurement + TestablePrediction + falsifier scaffold | **Exists.** `Measurement` (8 fields incl. DOI + `Dimension`), `TestablePrediction`, and the `ProofEconomyTest`/`ExpositionChannelTest` pattern including a named falsifier theorem. |
| **Classical channel / mutual information / channel capacity** | **DOES NOT EXIST.** Zero `*Channel` structures in `PhysProof/`. The `quantumInfo` package's `ClassicalInfo/Channel.lean` is commented out and its `Capacity.lean` has four sorrys and no capacity definition. `Net.capacity` in `Pipeline.lean` is series-parallel **flow** capacity, unrelated to `max_p I(X;Y)`. |

**That last row is the cost centre.** The tempting information-theoretic framing of Finding 2
("an independent verifier's verdict carries strictly positive channel capacity; a
single-channel self-report carries zero") would require building finite classical channels
and mutual information from scratch — a genuine in-house construction, not a corollary.
It is charter-legitimate (Mathlib has only the measure-theoretic KL) and it would be
reusable, but it should be **scoped and scheduled separately**, not smuggled into a paper
integration. Do not promise it as cheap.

Also absent: any aphasia/lesion/brain-network formalisation. Every `brain` hit is
Brainfuck. The only cognitive-science-adjacent module is `GlobalWorkspace.lean`, and it is
a reception audit rather than a cognitive model.

---

## 7. Proposed build, in landing order

Deliberately sequenced so the mathematics lands at L1–L2 and only publication needs L3.

**Step 1 — `PhysProof/Foundations/Awareness/AlphabetRelativity.lean`** *(L1: new file in an
existing directory, existing scaffold)*. The verified §4 content: `Closure` unbundled,
`closure_transfers_along_simulation`, `closure_not_determined_by_expressibility`, the
code-blind/code-sensitive pair, and the `A1Rich`-grade statement. Imports `Core` +
`RichWitness`. Zero sorrys, `assert_no_sorry` + `assert_pure_kernel` (no `native_decide`
needed — keep it pure-kernel, unlike the BF-witnessed rich legs). Full `@dashboard` +
`NARRATIVE` + `PLAIN` (with `confidence:` and `breaks:`) + `REFERENCES` blocks.

**Step 2 — `PhysProof/Validation/LanguageOfThoughtTest.lean`** *(L1: Validation file
following `TestablePrediction`)*. Table 1 and the aphasia scores as `Measurement` records
(DOI `10.1073/pnas.2520095123`, `Dimension.dimensionless` — BOLD percent-change and
item counts are dimensionless; say so rather than inventing a dimension). One
`TestablePrediction` instance and a named falsifier: *a deductive contrast eliciting a
language-network response comparable to sentences>nonwords would refute the dissociation.*
Note honestly that these anchor **the dissociation predicate**, not PhysProof's own A4
benchmark — PhysProof predicts no fMRI effect sizes, and quietly filing these into the
AWARENESS benchmark would manufacture an anchor.

**Step 3 — `PhysProof/Foundations/Metatheory/LanguageOfThought.lean`** *(L1–L2)*. The
claim→verdict sort in the `ChiangTest`/`TaoICM` idiom, over the paper's claims. Expected
distribution: several `provenInHouse` (the §4 pair), `empiricallyAnchored` (Step 2),
`selfApplied`-but-unmeasured (Finding 3), and the three §5 permanent sorrys. **Declare the
tautology of construction in-module**, per heartbeat 85 — the classifier is defined to
produce its verdicts; the content is the citations and the sorrys.

**Step 4 — scope note on `a1_report_medium_is_thought_medium`** *(L1: docstring only)*. Add
the Kean-et-al counter-case to its docstring. Do **not** weaken or retract the theorem — it
is honest as stated; it simply now has a named empirical boundary.

**Step 5 — paper `Papers/language-of-thought/`** *(**L3 — propose and wait**)*. Per
AUTONOMY.md, publishing beyond the live dashboard is user-only-approved. Full checklist if
approved: `main.tex`, `refs.bib`, hand-authored `index.html` (the served artifact),
`README.md`, `build.sh`+`Makefile` copied from `proof-indigestion/`, hand-authored
`figures/figN-*.svg`, `scripts/bundle-language-of-thought-paper.js` (copy the
proof-indigestion bundler; change source dir, route prefix, export identifiers —
`deploy-dashboard.sh` picks it up by glob), `dashboard/src/index.js` import + route pair,
`shell.js` pill + count bump, `glossary.js` term + changelog card **in the same commit**,
and both `KNOWN_PAPER_*` sets in `check-glossary-coverage.py`.

**Not proposed:** any edit to `Core.lean` or the A1–A4 definitions. Redefining `IsAware` or
the four conditions is **L3 user-only** under AUTONOMY.md, and it is also unnecessary —
everything above is additive, exactly as `Empirical.lean` repaired the s612 A4 shape bug
without touching Core.

---

## 8. Traps to avoid

1. **Do not claim the paper vindicates A1.** It is evidence that *a distinct
   non-linguistic format exists in humans*. A1 is a self-representation closure condition.
   The overlap is real but partial, and PLOT is a candidate, not a result.
2. **Do not claim Lean is the language of thought.** Untested. Conlangs recruit the
   language network (Malik-Moraleda); code does not (Ivanova). Lean plausibly patterns with
   code — that is inference, and the honest word is "plausibly."
3. **Do not read "dissociated" as "encapsulated."** The paper spends a section refusing
   that inference.
4. **Do not let the compression framing become a claim.** "Language may be a compression
   tool" is the paper's hedge and its open question. The repo's Shannon subtree makes it
   *askable*, not answered.
5. **Do not state the separation at the bare-`A1` grade** — use `A1Rich`, or the
   degenerate-witness objection applies.
6. **Do not file the fMRI numbers into the AWARENESS A4 benchmark.**

---

## 9. Incidental finding (unrelated, found en route)

`PhysProof/Foundations/Awareness/RichBenchmark.lean:7` declares
`blockedBy: awareness_capstone, awareness_empirical`, but **no dashboard node has id
`awareness_empirical`** — `Empirical.lean`'s id is `awareness_capstone_empirical`. Repo-wide
grep finds `awareness_empirical` at that one site only. A dangling graph edge; one-word fix,
independent of everything above.
