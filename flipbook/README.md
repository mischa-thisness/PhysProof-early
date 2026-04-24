# Flipbook

A polysemous visual compendium — twelve illustrated readings of a single slogan, *physics is computation*, rendered as a generative flipbook.

## What's here

- `index.html` — public-facing version, "Possible Meanings of Computational-Information-Physics." Designed to be served standalone at `flipbook.page` or embedded.
- `meta.html` — PhysProof-specific internal variant, "Possible Meanings of PhysProof." Hyperlinks into the Lean library where each page's reading has a formal witness.
- `png/` — rendered frame images (~3.7 MB). Used by both HTML entry points.
- `svg/` — vector source for the frames (~176 KB).

## Why it exists

The slogan *"physics is computation, computation is information, information is physical"* is used polysemously across the project. Each page of the flipbook picks one reading — useful and misleading, intuitively understood, at once relevant and irrelevant — and renders it as a standalone composition paired with a text prompt. Together the twelve readings carry more meaning than any single definition could.

The flipbook is a companion artifact to the two papers in `Papers/` and the live dashboard at [physproof.thisness.us](https://physproof.thisness.us/). It is not on the build-verification path; it lives as a cultural/philosophical surface around the formal core.

## Regenerating

Frame assets are currently hand-composed (SVG) and rendered to PNG via a one-off pipeline. The flipbook is intentionally *not* wired into the session lifecycle — it changes at the cadence of creative work, not formal-proof work.
