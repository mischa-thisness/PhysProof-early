# Restoring the 109 glossary pictographs

2026-10-12 · Claude, integrator · registry task `claude-glossary-pictographs-2026-10-12`

## What happened

Codex's glossary source review, integrated as `af30ff935`, rebuilt the HTML
of each entry it corrected. The math and physics batch helpers rebuilt the
intuition panel as text only, and that dropped the panel's pictograph. Main
had 230 pictographs before the review; afterwards 121 were left. Nothing in
the submission said they were removed on purpose. The 39-agent review of the
resubmission found the loss, and all three skeptics upheld it.

## The fix

`dashboard/src/data/glossary-pictographs.json` maps each of the 109 entry ids
to the exact SVG it had at `3d4ffef3f`. `scripts/build-glossary.py` inserts
each one as a heading icon, wrapped in an aria-hidden `plain-svg` element, in
the same way it renders authored pictographs. The map stays outside
`glossary-entries.json`, so no source-review fingerprint changes and no review
goes stale. The generator rejects ids that do not exist and entries that would
get two pictographs. If the map file is absent, it renders without the
restored icons. Popup and search text is unaffected, because the icons never
enter an entry's body.

## Checks

- `tests/glossary-generation.mjs` passes. It now checks that every side-map
  pictograph renders once, as a hidden heading icon. It also checks that the
  total number of `plain-svg` icons equals the authored pictographs plus the
  side map: 121 + 109 = 230.
- The generator check passes: `scripts/build-glossary.py --check`.
- Both `check-glossary-coverage.py --self-test` and
  `tests/test_glossary_coverage.py` pass.
- The strict coverage gate (`--gate --require-reviewed --corpus`) reports 0
  hard and 0 advisory findings.
- `tests/glossary-tooltips.mjs` passes.
- Rendered in headless Chrome:
  - All 230 pictographs sit in entry headings and are aria-hidden.
  - They render at most 74 px wide at 1280 px and at most 55 px at 390 px.
  - The page width matches `af30ff935` at both sizes.
