# Dashboard reading edition

The permanent dashboard route is `/compassionate-intelligence`; the paper is
listed in `/papers` and the shared navigation. Original manuscript, PDF,
bibliography and review archive retain their completed-artifact bytes, recorded
in `publication-inputs.json`. The archive remains the complete original review
package, including its formal overlay and verification evidence. Publishing this
paper does not merge that overlay into the dashboard's global proof population.
The frozen original `README.md` describes the paper's original proof worktree.
Its direct Lean-check commands apply after restoring the archive's formal
overlay at the recorded original base commit, following `PACKAGE-README.md`.
This dashboard checkout publishes that separately verified supplement without
importing its Lean module. The copied `META/compassionate-intelligence-paper/`
records preserve the original verification context; they do not reclassify it
as part of the dashboard checkout's integrated theorem population.

`build_web.py` is separate from the original PDF compiler `build.py`. Generate
the reading edition with `python3 build_web.py`; set `PAPER_PANDOC` when Pandoc
is outside PATH. It renders citations, preserves the manuscript's equations,
and embeds both original SVGs with distinct fragment identifiers. KaTeX 0.16.22
renders accessible mathematical HTML/MathML in the reader. No experiments or
proof checks run during this conversion.

Every dashboard build runs `python3 build_web.py --check`. This standard-library
check verifies the exact source and generated-HTML hashes in `web-receipt.json`;
it needs no Pandoc or TeX installation. Changed inputs require regeneration.
The original PDF and review archive are served directly as binary assets.

Run `node tests/compassionate-intelligence.mjs` from the repository after a
dashboard build. It checks four download hashes, all 27 reference anchors, both
figures, rendered mathematics, unique IDs, internal links, shared navigation,
and the searchable card at desktop, tablet and phone widths. An optional
`--url https://physproof.thisness.us` repeats those checks against production.

## Plain-language companion

`plain-language.json` contains an authored explanation for every manuscript
section and subsection, including the abstract, appendix and references. Each
entry includes an analogy, an integer fidelity rating, a justification and an
explicit limit. The rating is an editorial judgment about the analogy, not a
probability or a grade of scientific evidence. The renderer uses the project's
shared `scripts/plg_lib.py` confidence bands and rejects missing or reordered
sections. The explanatory layer is separate from the frozen manuscript assets.

`Papers/plain_language.py`, `plain-language.css` and `plain-language.js` render
the accessible disclosure boxes and generate `plain-language.md`, served at
`/compassionate-intelligence/plain-language.md`. All these inputs are included
in the web receipt. Explanations start expanded, survive disabled JavaScript,
and can be collapsed individually or together. `tests/papers-plain-language.mjs`
checks section coverage, exact text, downloads, keyboard use, print state and
desktop/mobile layout for both papers; it also accepts `--url` for live readback.
