# The Executable Alphabet, Compiled

**Kean et al. on the language of thought — and which half of an alphabet
AWARENESS condition A1 actually needs**

Version 1.0 · 2026-07-29 · session 763
Published at <https://physproof.thisness.us/language-of-thought>

---

## What this paper is

A reply to **Kean, Fung, Jaggers, Chen, Rule, Benn, Tenenbaum, Piantadosi,
Varley & Fedorenko, "Evidence from formal logical reasoning reveals that the
language of thought is not natural language", PNAS 123(28) e2520095123
(2026-07-06)** — the strongest current neuroscientific evidence that human
logical reasoning does not run on natural language.

Preprint (CC-BY, v2 posted 2026-03-04): bioRxiv `10.1101/2025.07.26.666979`.
Materials and stimuli: <https://osf.io/jm9rd>.

The paper asks one question: what does that result do to the four-condition
AWARENESS predicate of *The Participatory Proof*, whose condition A1 asks that
a system's alphabetizer be a term of its own alphabet?

## The finding

**A1 carries an undeclared parameter.** `PhysicalAwareSystem` bundles the
alphabet `A` as a *field*, so `IsAware ε` has always been awareness *relative
to a chosen symbol system* — and nothing in the definition, the paper, or the
capstone says whether A1 survives changing it. The repository had already run
this exercise on a different field (`A4Invariance.lean` proves A4 is invariant
under compatible benchmark revision) and never asked it of A1.

Two theorems of opposite sign settle it:

- **Invariance** — `closure_iff_pushforward`. Given a symbol map with a
  retraction, the pushforward system is A1-closed *exactly when* the original
  is. Both directions proved. A faithful change of notation is free. This is
  the formal counterpart of Malik-Moraleda et al. 2025, where Esperanto,
  Klingon, Na'vi, High Valyrian and Dothraki all recruit the same language
  network as English.
- **Non-determination** — `isAware_not_determined_by_expressive_data`. Two
  systems agreeing on substrate, alphabet, encoder, self-description target,
  honest classifier *and* empirical benchmark — differing in the single field
  `interp` — split on `IsAware`. The split survives at the rich witness grade
  (`a1Rich_not_determined_by_expressive_data`), where the constant-map stub is
  already excluded.

**Moral: A1 is a claim about what the interpreter can EXECUTE, not about what
the encoder can EXPRESS.** Set that beside Malik-Moraleda's criterion — the
language network is characterised by *expressive* reach over open-ended
world-directed meanings — and closure cannot live there. That is what the
dissociation reports, from the other side.

## The headline about our own work

`Metatheory/GlobalWorkspace.lean` (session 713) carries
`a1_report_medium_is_thought_medium`, which reads A1-closure as report-medium =
self-description-medium and cites the LLM "thinking in words" conjecture.
**Humans are the counter-case**, so that reading is *architecture-specific*,
not universal. The theorem is not wrong — it never claimed universality — but
it now has a named empirical boundary. Its docstring records that boundary; the
theorem is unchanged.

## Verdict distribution

Fourteen claims, six verdicts, checked by `decide` (`lot_claims_audit`):

| Verdict | Count |
|---|---|
| `provenInHouse` | 2 |
| `empiricallyAnchored` | 4 |
| `scopeBoundary` | 2 |
| `selfApplied` | 2 |
| `permanentGap` | 3 |
| `outOfScope` | 1 |

The two self-applied entries both go against this project. The paper's own
explanation for the dissociation — natural language is too vague for formal
inference, so route it through logic and an external solver — is a one-sentence
description of this repository, and the verdict is **self-applied but
UNMEASURED**: the cited claim is that performance *improves*, and we have never
measured our own before and after.

`outOfScope` carries **no** permanent sorry, deliberately. The authors disclaim
the developmental question and so do we; minting a marker for someone else's
open empirical question would inflate the gap count.

## The three permanent sorrys — DO NOT DISCHARGE

Tagged `language-of-thought` / `permanent-by-design`. Each docstring names the
degenerate witness that would appear to close the literal proposition.

1. `single_channel_report_independence_gap` — in one forward pass, no
   first-person report is independent evidence about the reasoning that
   produced it. **Strictly sharper than `ChiangTest.first_person_voice_tension`,
   which has no mechanism.** Our honest answer splits: the Lean kernel is a
   genuinely separate verifier, so kernel-checked claims survive; journals,
   heartbeats and PLAIN blocks do not.
2. `lot_positive_format_open` — the paper is negative evidence. That Lean or
   Brainfuck *is* the human language of thought is unearned; PLOT is a
   candidate, and no one has imaged a proof-assistant task.
3. `language_as_compression_tool_uncompared` — the paper's own open question,
   verbatim. We have the machinery to ask it and have not asked it.

## Numbers proved from Table 1

- **Sharp bracket:** `5 * 0.2601 < 1.5518 < 6 * 0.2601`. The paper says "over
  four times stronger"; the true ratio is 5.966, so five is the sharp integer
  lower bound. Both halves recorded.
- **Reasoning below nonsense:** the induction condition's absolute level
  (0.1408 + 0.2601 = 0.4009) is **below** the nonword-list control (0.7407).
- **Wrong sign:** the syllogistic Modus Tollens > Ponens estimate is
  **−0.0444** — harder deduction, *less* language response.
- **Not an idle network:** the Modus Ponens intercept is 1.9361, larger than
  the language effect itself. The network was working; it was indifferent to
  the *inference*.
- **Aphasia:** 19/25 and 39/40 induction rules (Crawford–Howell ps > 0.499
  against 40 controls); WASI-II matrix T-scores 73 and 68 against normative
  50 ± 10, i.e. **+2.3 and +1.8 SD above the population mean**.

The four fMRI estimates are recorded as ℚ constants, **not** `Measurement`
records: Table 1 prints point estimates and p-values with no standard errors,
so `uncertainty := 0` would assert an exactness the source does not offer. The
Study 2 counts are exact integers and are `Measurement` records.

## Lean anchors

| Module | Role |
|---|---|
| `PhysProof/Foundations/Awareness/AlphabetRelativity.lean` | the two theorems; zero axioms, no `native_decide`, fully pure-kernel |
| `PhysProof/Validation/LanguageOfThoughtTest.lean` | Table 1 + aphasia measurements, `TestablePrediction`, named falsifier |
| `PhysProof/Foundations/Metatheory/LanguageOfThought.lean` | the 14-claim sort + 3 permanent sorrys |
| `PhysProof/Foundations/Metatheory/GlobalWorkspace.lean` | docstring amendment recording the empirical boundary |

## Honest scope

- The formal theorems are about a Lean structure, **not** about brains. No
  measurement here could refute them, and no proof here could refute Kean et al.
  They are two independent halves of one argument. `anchoringScope` in the
  validation module records the non-implication as a first-class artefact.
- The lesion arm is **n = 2**, recorded as a measurement so the number is
  visible rather than buried.
- The induction contrast was **not** a clean null (p = 0.0224). We proved that
  it is small and below control rather than reporting "no response," which is
  not what Table 1 says.
- The claim-sort classifier is a **tautology of construction** and says so
  in-module, per heartbeat 85.
- This paper takes **no** position that any machine thinks, and none on what the
  human language of thought positively is.

## Files

| File | What it is |
|---|---|
| `index.html` | **the served artifact** — hand-authored, standalone |
| `main.tex` | LaTeX source; produces `main.pdf` only |
| `refs.bib` | BibTeX for the LaTeX build |
| `figures/fig1-dissociation-bars.svg` | Table 1 responses vs the nonword control |
| `figures/fig2-a1-anatomy.svg` | A1 split into encoder and interpreter halves |
| `figures/fig3-separating-pair.svg` | the two systems differing only in `interp` |
| `figures/fig4-relabelling-square.svg` | the commuting square for invariance |
| `figures/fig5-verdict-sort.svg` | fourteen claims, six verdicts |
| `figures/fig6-channels.svg` | human vs transformer vs this repository |
| `build.sh`, `Makefile` | PDF build (tectonic → lualatex+biber → outline) |

## Build

```bash
./build.sh          # or: make pdf
```

Lean side:

```bash
bash scripts/lake-build.sh PhysProof.Foundations.Awareness.AlphabetRelativity
bash scripts/lake-build.sh PhysProof.Validation.LanguageOfThoughtTest
bash scripts/lake-build.sh PhysProof.Foundations.Metatheory.LanguageOfThought
```
