# Compression Is Intelligence, Compiled

A PhysProof companion paper. A reply to 3Blue1Brown's *Compression is
Intelligence* series (Grant Sanderson, 2026) — Part 1, *Reinventing Entropy*,
and Part 2, *But what is cross-entropy?* — that compiles the videos'
information theory into kernel-checkable Lean 4 and sorts their claims,
honestly, into what is *proved*, what is a *stated correspondence*, and what
is a *permanent gap*.

**Live:** <https://physproof.thisness.us/compression-intelligence>
**Part 1:** <https://www.youtube.com/watch?v=l6DKRf-fAAM>
**Part 2:** <https://www.youtube.com/watch?v=GlYgs6v2YfU> (compiled in V2.0, session 735)

## What this paper claims

The series builds, from first principles, to Shannon's noiseless source-coding
theorem (Part 1) and to the cross-entropy loss that trains language models
(Part 2), gesturing at the thesis "compression is intelligence." We compile
its seventeen claims (8 + 9) into a five-valued register-sort in
`PhysProof/Foundations/Metatheory/CompressionIntelligence.lean`, and the
distribution is the thesis (`series_claims_audit`, by `decide`):

- **9 provenInHouse** — Part 1: entropy is expected surprisal, the
  source-coding theorem, Kraft, Gibbs. Part 2 (V2.0): cross-entropy as the
  exact mismatched-code cost (`crossEntropy_coding_theorem`, robot walk
  = 21/8 bits exactly), the Gibbs **equality case** (`klDivD_eq_zero_iff` —
  retiring the hedge V1.1 disclosed), asymmetry by exact kernel arithmetic
  (3 ≠ 4, 243 ≠ 256), the **forced-log characterization** in both directions
  (`LossUniqueness.lean` — "your hand is forced: only logarithms"), and KL as
  wasted bits.
- **3 trueIdentityModelingClaim** — the LLM-loss identity, the one-hot
  collapse (`crossEntropy_dirac`), distillation (whose KL-vs-CE ponder is
  answered by `crossEntropy_isMinOn_iff_klDivD`: same minimizers).
- **2 statedCorrespondence** — "compression is intelligence" (Part 1) and
  "training LLMs *is* compression" (Part 2, deferred by the video itself to
  Part 3).
- **2 empiricallyCorrelated** — scaling approaches the entropy floor
  (Delétang 2023, Huang 2024); zipping recovers language trees
  (Benedetto–Caglioti–Loreto 2002).
- **1 permanentGap** — the optimal (Kolmogorov) compressor is uncomputable.

Unlike the Chiang reply (mostly concessions), this companion is **high-proven-
content**: most of the series' hard claims become real theorems — and Part 2
sorts even greener than Part 1 (5/9 vs 4/8). The honest move is the three
permanent `sorry`s — `compression_is_not_understanding`,
`optimal_compressor_unrealizable`, `loss_minimization_is_not_agency` — which is
where the slogan's real philosophical weight lives. **Part 2 added none**, and
that is a finding.

## Files

| File | Role |
|------|------|
| `index.html` | **The published artifact.** Self-contained; the dashboard serves this. |
| `main.tex` | LaTeX twin → PDF (`./build.sh`). Not deployed. |
| `refs.bib` | BibTeX (25 verified citations). |
| `transcript.md` | Part 1 caption-track transcript + claim-extraction spec. Provenance, not deployed. |
| `transcript-part2.md` | Part 2 official-subtitle transcript (576 entries, chaptered; session 735). Provenance, not deployed. |
| `figures/` | Standalone SVGs (also embedded inline in `index.html`): source-coding bracket, register-sort, cross-entropy envelope, forced-log. |
| `build.sh`, `Makefile` | PDF build (tectonic / lualatex+biber / outline fallback). |

## Lean anchors

- **Genuine math (sorry-free, axiom-free):**
  `PhysProof/Foundations/InformationTheory/{ShannonEntropy,CrossEntropyKL,SourceCoding,LossUniqueness}.lean`
  (`LossUniqueness.lean` is new in V2.0 — the forced-log characterization.)
- **Compiled-prose register-sort + permanent gaps:**
  `PhysProof/Foundations/Metatheory/CompressionIntelligence.lean`
  (V2.0 adds `CrossEntropyClaim` ×9, `part2_claims_audit`, `series_claims_audit`.)

## Policy

The three `sorry`s in the anchor module are **permanent by design**. They are typed
`sorry` (not `axiom`) so they stay visible in `.sorry-db`; their statements are
non-vacuous so they survive the project's own honesty scanners. **DO NOT DISCHARGE**
one without a corresponding paper revision — the `sorry` *is* the content of the
admission.

## Reproducibility

```
bash scripts/lake-build.sh PhysProof.Foundations.InformationTheory.SourceCoding
bash scripts/lake-build.sh PhysProof.Foundations.InformationTheory.LossUniqueness
bash scripts/lake-build.sh PhysProof.Foundations.Metatheory.CompressionIntelligence
```

Every count in §6 of the paper is reproducible against
`compression_claims_audit`, `part2_claims_audit`, and `series_claims_audit`
(all closed `by decide`).

## Citation

> Mischa & Claude (Opus 4.8, V1; Fable 5, V2) (2026). *Compression Is
> Intelligence, Compiled.* PhysProof: Physics, Computation, and Information —
> Formalised. <https://physproof.thisness.us/compression-intelligence>
