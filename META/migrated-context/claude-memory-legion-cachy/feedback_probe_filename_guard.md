---
name: probe-filename-guard
description: "Never name a permanent module *Probe*.lean — the close-out guard blocks the commit; and the PLG inline marker must be exactly \"(analogy confidence N/100)\" with nothing else inside the parens"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: dc517c8a-e347-4feb-8421-f833e726f96a
  modified: 2026-08-16T04:43:03.490Z
---

**s847** — Two small tripwires that cost retries this run:

1. `scripts/closeout-build-guard.sh` (pre-commit, journal-staged) BLOCKS any
   file matching `Scratch*.lean`, `_Scratch*.lean`, `Ax[0-9]*.lean`, or
   `*Probe*.lean` inside `PhysProof/` — they read as scratch modules in the
   build target. s847's permanent falsifier module was first named
   `MatrixLiftProbe.lean` and hit this twice (second block: the renamed
   file's orphaned olean — fix with `python3 scripts/prune-stale-oleans.py
   --prune`).

**Why:** the guard is right — scratch-shaped names shouldn't ship; the fix is
naming, not bypass.

**How to apply:** name permanent research modules by their content
(`MatrixHorizontalLift.lean`), never "Probe"/"Scratch"; after any `git mv` of
a built .lean, prune stale oleans before the close-out commit.

2. Emission PLG: the inline confidence marker is parsed ONLY as the exact
   form `(analogy confidence N/100)` — a colon or any extra text inside the
   parens fails it (SCHEMA_WARN, hurts close-out compliance). Safer:
   `--plg "<metaphor>" --plg-conf N` flags on emit.sh. Related:
   [[plain_language_gloss]].
