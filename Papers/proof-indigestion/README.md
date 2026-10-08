# Proof Indigestion, Compiled

**Terence Tao's ICM 2026 lecture as a theorem about series capacity — and what
the Working Hypothesis actually buys.**

Version 1.1 · 2026-07-26 · session 738
Published at <https://physproof.thisness.us/proof-indigestion>

---

## What this paper is

On 24 July 2026 Terence Tao gave the public lecture at the International
Congress of Mathematicians: *Mathematics in the age of AI*
([slides](https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf), 52
pages). Its central move is to set the AI-capability question aside as an
"orthogonal complement", assume a Working Hypothesis for the sake of argument,
and ask instead what mathematics is *for* — then illustrate the answer with a
flow network running open problems through generation, verification,
exposition, publication and canonicalization, with a dotted "proof digestion"
bypass alongside.

This paper takes the network literally. It builds the smallest capacity algebra
in which the lecture's structural claims are theorems, proves them, and sorts
all sixteen of the lecture's claims into five verdicts.

**Distribution — the thesis:** 9 provenInHouse · 1 partialAnalogy ·
1 empiricallyAnchored · 2 selfApplied · 3 permanentGap
(`TaoICM.tao_claims_audit`, checked by `decide`).

## V1.1 — the model, measured

§12 of V1.0 said building an instrument to estimate the difficulty profile `d`
"is not attempted here." V1.1 attempts it, on this corpus.
`scripts/exposition-channel.py` estimates `d` two independent ways — recorded
proof attempts (27 files / 161 declarations) and proof-body length (324 files /
7338 declarations) — and `a` from docstring characters, then permutes the
emphasis 400 times per file at a fixed seed to build a null.

**Both halves matter.** The docstrings beat the shuffled null by **29.0%** and
**30.2%** — two proxies sharing no input data, over corpora differing 45-fold,
agreeing to 1.2 points — so the emphasis genuinely tracks difficulty. And both
observed values sit **above** the flat baseline, so a reader who followed our
emphasis paid more than one told nothing. Informative and misallocated at once.

Caveat stated in the paper: the flat excess is small because `d` is itself
near-uniform, which makes a flat writeup near-optimal by construction. The
shuffled baseline is load-bearing; the flat one is context. Neither proxy has
been validated against a human judgement of where a proof is hard — that
remains the genuine research problem.

Recorded in `PhysProof/Validation/ExpositionChannelTest.lean` (six Measurements,
five theorems, falsifier). Re-run: `make exposition-channel`.

## The three findings

1. **The Working Hypothesis is the antecedent, not the implication.** Every
   implication in the network argument — min-cut for a chain, saturation,
   non-bottleneck invariance, the Amdahl ceiling, bottleneck migration, the
   backlog dichotomy — is a theorem about series capacity that holds whether or
   not AI capability advances. `indigestion_under_WH` genuinely consumes the
   hypothesis (it produces the time at which a stage becomes over-fed);
   `indigestion_unconditional` does not have it to consume.

2. **Friction is a channel with a measurable capacity.** Modelling a proof's
   difficulty profile as a distribution and a writeup's emphasis as an
   apparent-difficulty profile, the reader's attention cost is a cross-entropy.
   Faithful emphasis is the *unique* optimum; the excess is exactly
   `D_KL(d‖a)` nats; a flattened writeup costs `log n` **for every** difficulty
   profile and therefore carries no signal at all; inverted emphasis is
   **strictly worse than silence**; and suppressing the hard step is unbounded.
   Practical corollary: an exposition tool that cannot locate the hard step
   should flatten rather than guess.

3. **The three permanent gaps are one gap.** Community acceptance, the
   expert-talk publication gate, and the codification of values are the same
   is→ought step — a descriptive property failing to fix a normative one. It is
   the gap `Papers/in-verse-elephant/` §8 already declares permanently open.

Plus one self-application: PhysProof's own measured stage profile is 682
provenance-verified proofs, 13 published papers, **0** external referee reports
and **0** results incorporated into another library. By the paper's own
saturation theorem, this project's rate of contributing *definitive*
mathematics is exactly zero (`physproof_definitive_rate_eq_zero`). The falsifier
is stated: one external referee report refutes it.

## Lean anchors

| Module | Contents |
|---|---|
| `PhysProof/Foundations/ProofEconomy/Pipeline.lean` | `Net` capacity algebra; min-cut for a chain; saturation; non-bottleneck invariance; Amdahl ceiling; bottleneck migration; the backlog recurrence and its sharp dichotomy; the slide-43 topology as `taoChain` / `taoNet` |
| `PhysProof/Foundations/ProofEconomy/Goodhart.lean` | `AlignedOn` / `FaithfulProxy`; Goodhart immunity; the unbounded decoupling witness; the slide 20 → 22 divergence arc; no faithful proxy for divergent goals |
| `PhysProof/Foundations/ProofEconomy/ExpositionChannel.lean` | `readingCost` as cross-entropy; faithful-is-uniquely-optimal; `friction_value_eq_klDiv`; `flattening_carries_no_signal`; `misleading_worse_than_flat`; `slick_exposition_unbounded` |
| `PhysProof/Foundations/Metatheory/TaoICM.lean` | The sixteen claims, five verdicts, sixteen exhibits, omnibus distribution; `CapabilitySpec` partial order + non-totality; the conditional/unconditional pair; **three permanent sorrys** |
| `PhysProof/Validation/ProofEconomyTest.lean` | First Proof second-batch Measurements with sources; PhysProof's own stage profile; `physproof_definitive_rate_eq_zero`; the falsifier |
| `PhysProof/Combinatorics/MoserSpindle.lean` | **(V1.1)** a machine-checked entry for constant C27a of the optimization-constants database Tao lists on slide 52: `moser_spindle_not_3_colorable` (decide, 2187 cases), `moser_edges_are_unit_distance` (eleven exact surd identities), `chromatic_number_of_plane_ge_four`, and `recorded_bounds_are_not_tight` — historical arithmetic 4 < 5 < 7, not itself a geometric bound; see the 2026-10-07 addendum |
| `PhysProof/Validation/ExpositionChannelTest.lean` | **(V1.1)** the §7.1 measurement: six Measurements, `docstrings_beat_chance`, `docstrings_worse_than_flat`, `proxies_agree_on_both_signs`, `signal_fraction_bracket`, `exposition_measurement_falsifier` |

All seven modules are sorry-free and axiom-free except for the three permanent
`sorry`s in `TaoICM.lean`, which are permanent **by design**:

- `community_acceptance_not_author_optimizable` (slides 38–39)
- `expert_talk_gate_has_no_verifier` (slide 48)
- `values_codification_meets_is_ought` (slide 5)

Tagged `tao-icm-2026` / `permanent-by-design` / **DO NOT DISCHARGE**. Each
carries a CANDOR paragraph disclosing that its literal Prop is true and
provable with a degenerate witness; the `sorry` marks the *intended* claim as
open, not the literal one. This is the `HonestGaps.lean` idiom.

## Figures

Eight hand-authored SVGs in `figures/`:

1. `fig1-pipeline-network.svg` — the slide-43 topology as a capacity graph
2. `fig2-saturation.svg` — throughput vs generation capacity; the flat segment
3. `fig3-backlog-dichotomy.svg` — the sharp λ ≤ μ / λ > μ split
4. `fig4-goodhart-tent.svg` — proxy identical on the regime, unbounded divergence off it
5. `fig5-exposition-ladder.svg` — the four-rung reading-cost ladder
6. `fig6-verdict-sort.svg` — sixteen claims fanning into five verdicts
7. `fig7-physproof-profile.svg` — the self-measurement, ending in two zeros
8. `fig8-measured-channel.svg` — the exposition channel measured, both proxies (V1.1)

## Sources verified

- Tao's slides: all 52 pages read; every quotation checked against the deck;
  the slide-43 diagram (including the dotted digestion bypass) read from a
  220 dpi render rather than the text layer, because the text layer loses the
  arrow topology.
- First Proof second batch (arXiv:2606.18119): full report read; §1.3 and
  Tables 1, 3, 4 are the sources for every number in §8.
- Leiden Declaration: the four recommendations Tao reproduces (1 "Disclose tool
  use", 2 "Support the needs of reviewing", 4 "Retain the responsibility for
  correctness", 6 "Put effort into proper attribution", and 7 "Participate in
  public discourse" on the trailing slide) read from the slide renders and the
  declaration site.
- Goodhart / Strathern: the attribution split is deliberate and is stated in
  the paper — the 1975 statement and the 1997 slogan are different claims by
  different authors, and Tao's slide quotes the latter under the former's name.

## Build

```
make          # index.html is the canonical artifact; main.tex is the LaTeX rendition
node ../../scripts/bundle-proof-indigestion-paper.js   # bundle for the dashboard Worker
```

## What the paper does not claim

Six disclaimers are stated in §12. The short version: the network model is an
idealization; the pipeline theorems are elementary; no real exposition is
measured; the register-sort is defined rather than discovered; the paper takes
no position on AI capability; and PhysProof is offered as an *instance* of the
phenomenon, not a counterexample to it.

## Source reconciliation — 2026-10-07, Codex

The seven-color upper bound is now ported with measurable boundary assignment.
`PlaneColoring/Bounds.lean` connects it to the existing spindle under one
Euclidean distance definition. Local kernel-checked scope: three colors fail,
seven suffice. OpenAI family 158 reports the stronger six-color lower bound;
that source was inspected but its proof was not locally rebuilt or replayed.
