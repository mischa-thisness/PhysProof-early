# The Heritable Whole

**A causal framework for computational life** · Version 1.0 · 9 October 2026

A PhysProof research synthesis and proposed experimental framework, prepared
with Codex. The paper separates discovery, establishment, functional dependence
and hereditary persistence. Four elementary propositions have complete prose
proofs. They are not new kernel-checked results. No BFF simulation or biological
experiment was performed for this paper.

The reading edition is published at
[physproof.thisness.us/heritable-whole](https://physproof.thisness.us/heritable-whole).
The permanent catalog entry is on the papers page. The dismissible dashboard
header feature runs through 23 October 2026 in America/Denver and expires at
`2026-10-24T06:00:00Z`; expiry does not remove the paper or catalog entry.

## Sources and build

- `paper.md` is the manuscript source, including references and figure placement.
- `bibliography.json` records 21 references and what was actually inspected.
- `claim-audit.json` distinguishes reported evidence, prose proofs, proposals
  and limitations; it maps every claim in the original thirteen-claim intake.
- `media.html`, `media.css`, `media.js` and `figures/` supply four explanatory
  figures, with desktop/mobile vector originals and static print fallbacks.
- `build.py` combines local inputs into the self-contained `index.html`.
- `paper.css` supplies the reading and print layouts. All fonts have local
  fallbacks; the reading edition needs no CDN to display its own content.

From the repository root, with Python 3 and the dependency in `requirements.txt`:

```sh
node Papers/heritable-whole/render-pdf.mjs
python3 Papers/heritable-whole/build.py --check
node tests/heritable-whole.mjs
node tests/paper-feature.mjs
```

The first command regenerates the HTML and creates `output/pdf/heritable-whole.pdf` and a source-hash
receipt, also saved as the publication assets `paper.pdf` and `pdf-receipt.json`.
Standard builds reject a stale print edition. The PDF has static figures and numbered pages. Its browser metadata
includes the generation time, so byte identity is not claimed across renders.

The interactive curves and controls are **illustrative mathematical models**,
not newly measured data. The copier is an externally supplied, abstract
state machine, not a BFF emulator. See `MEDIA.md` for the model contracts,
accessibility behavior and validation details. The integration panel's
threshold comparisons illustrate assumptions; a checked assumption box is
not experimental evidence.

The YouTube player is requested only after a reader clicks its load button.
It uses the privacy-enhanced embed origin; the original interview and publisher
transcript are linked alongside it. The research did not independently verify
audio or retrieve synchronized captions.

## Intake and formalization boundary

The paper grows out of
[`docs/LIFE-COMPUTATION-SYMBIOGENESIS.md`](../../docs/LIFE-COMPUTATION-SYMBIOGENESIS.md)
and the signed intake commit `52efde1cba679441babfec1de1eb181d41dcdd0e`.
[`META/life-computation-2026-10-09/`](../../META/life-computation-2026-10-09/)
preserves source receipts, versions, claims and declaration mappings.

Existing BF semantics do not establish mutable BFF semantics; fixed-point
behavior does not establish byte reproduction; a compression statistic is not
exact Kolmogorov complexity. The manuscript identifies these boundaries and
specifies the executable and causal evidence needed to cross them.

This edition is a research synthesis and proposal, not peer reviewed. It makes
no priority, prize, biological universality or AI-consciousness claim.

## Plain-language companion

`plain-language.json` supplies an explanation for each of the 26 manuscript
sections and subsections. Every analogy includes a fidelity score, justification
and limit. Scores are editorial judgments about the comparison, not measured
probabilities or ratings of the evidence. The shared `Papers/plain_language.py`
renderer validates complete heading coverage and uses `scripts/plg_lib.py` for
the confidence scale. The scientific manuscript remains unchanged.

Explanations are present in the reading and refreshed print editions; the
standalone guide `plain-language.md` is served at
`/heritable-whole/plain-language.md`. They start expanded, work without
JavaScript, and have individual and collective expand/collapse controls.
Run `node tests/papers-plain-language.mjs` after a dashboard build to check
coverage, exact text, downloads and accessible reading behavior for both papers.
