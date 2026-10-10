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
