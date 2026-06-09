# Compression Is Intelligence, Compiled

A PhysProof companion paper. A reply to 3Blue1Brown's *Reinventing Entropy |
Compression & Intelligence* (Grant Sanderson, 2026) that compiles the video's
information theory into kernel-checkable Lean 4 — and sorts its claims, honestly,
into what is *proved*, what is a *stated correspondence*, and what is a *permanent
gap*.

**Live:** <https://physproof.thisness.us/compression-intelligence>
**Video:** <https://www.youtube.com/watch?v=l6DKRf-fAAM>

## What this paper claims

The video builds, from first principles, to Shannon's noiseless source-coding
theorem and gestures at the thesis "compression is intelligence." We compile its
eight claims into a five-valued register-sort in
`PhysProof/Foundations/Metatheory/CompressionIntelligence.lean`, and the
distribution is the thesis:

- **4 provenInHouse** — entropy is expected surprisal, entropy is the compression
  limit (the source-coding theorem), Kraft bounds code lengths, and cross-entropy
  upper-bounds entropy (Gibbs) are **genuinely proved**, sorry-free and
  axiom-free, in the new `PhysProof/Foundations/InformationTheory/` subtree.
- **1 trueIdentityModelingClaim** — "cross-entropy is the LLM pre-training loss":
  the identity `H(p,q) = H(p) + D_KL(p‖q)` is a theorem; "is what trains a mind"
  is a modeling claim.
- **1 statedCorrespondence** — "compression is intelligence" is a tautology of
  construction; Grant himself hedges it.
- **1 empiricallyCorrelated** — scaling approaches the entropy floor (Delétang
  2023, Huang 2024); evidence, not theorem.
- **1 permanentGap** — the optimal (Kolmogorov) compressor is uncomputable.

Unlike the Chiang reply (mostly concessions), this companion is **high-proven-
content**: most of the video's hard claims become real theorems. The honest move
is the three permanent `sorry`s — `compression_is_not_understanding`,
`optimal_compressor_unrealizable`, `loss_minimization_is_not_agency` — which is
where the slogan's real philosophical weight lives.

## Files

| File | Role |
|------|------|
| `index.html` | **The published artifact.** Self-contained; the dashboard serves this. |
| `main.tex` | LaTeX twin → PDF (`./build.sh`). Not deployed. |
| `refs.bib` | BibTeX (20 verified citations). |
| `transcript.md` | The video's caption-track transcript + the claim-extraction spec for the Lean anchor. Provenance, not deployed. |
| `figures/` | Standalone SVGs (also embedded inline in `index.html`). |
| `build.sh`, `Makefile` | PDF build (tectonic / lualatex+biber / outline fallback). |

## Lean anchors

- **Genuine math (sorry-free, axiom-free):**
  `PhysProof/Foundations/InformationTheory/{ShannonEntropy,CrossEntropyKL,SourceCoding}.lean`
- **Compiled-prose register-sort + permanent gaps:**
  `PhysProof/Foundations/Metatheory/CompressionIntelligence.lean`

## Policy

The three `sorry`s in the anchor module are **permanent by design**. They are typed
`sorry` (not `axiom`) so they stay visible in `.sorry-db`; their statements are
non-vacuous so they survive the project's own honesty scanners. **DO NOT DISCHARGE**
one without a corresponding paper revision — the `sorry` *is* the content of the
admission.

## Reproducibility

```
bash scripts/lake-build.sh PhysProof.Foundations.InformationTheory.SourceCoding
bash scripts/lake-build.sh PhysProof.Foundations.Metatheory.CompressionIntelligence
```

Every count in §4 of the paper is reproducible against `compression_claims_audit`
(closed `by decide`).

## Citation

> Mischa & Claude Opus 4.8 (2026). *Compression Is Intelligence, Compiled.*
> PhysProof: Physics, Computation, and Information — Formalised.
> <https://physproof.thisness.us/compression-intelligence>
