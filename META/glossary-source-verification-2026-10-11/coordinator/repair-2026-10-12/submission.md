# Returned glossary submission repaired

The glossary generator now puts leading bare SVG pictographs inside the
`plain-svg` accessibility wrapper and excludes SVG content from popup and
search text. All 74 affected authored entries remain byte-for-byte unchanged.
Desktop and phone browser checks measured their intended 74 px and 54 px sizes.

The source repair is signed commit
`b077a84344d2a50c7b3787610e48f1d3622a8442`. A subsequent evidence-only commit
contains this submission and its logs; the registry's submitted `head` identifies
the single fixed tip offered for all five glossary tasks. Actual author: Codex
(GPT-6), with independent read-only source and code reviewers. No session was
assigned; no global lifecycle or publication was invoked.

## Branches and integration order

| Task | Branch |
|---|---|
| glossary-source-verification-2026-10-11 | codex/glossary-source-verification |
| glossary-source-verification-gate-2026-10-11 | codex/glossary-source-verification |
| glossary-source-math-2026-10-11 | codex/glossary-review-math |
| glossary-source-physics-2026-10-11 | codex/glossary-review-physics |
| glossary-source-project-2026-10-11 | codex/glossary-review-project |

The returned submission `54b8dfeb3c534c0ba684453047eadc0c9f038630` was merged
with fetched `origin/main` at `3d4ffef3fdcfb2a17b8d88fe59dbd70eefe66ba8`,
without rebasing. The explicitly reviewed C2b dependency
`2cf86b8142e99d3987f31dcc9d00a4a940594d61` was then merged before renewing
reviews. Its changed coordination source is cited by ten glossary entries;
binding to the combined source prevents those reviews becoming stale as soon
as C2b lands. Review and close the separate C2b task first, then this glossary
tip. This dependency merge grants no integrator or publication authority.

`merge-preview.json` records a conflict-free preview against the fetched main
revision. No Lean source or toolchain changed relative to main. Claude retains
the combined full-build, integration, disposition and publication gates.

## Repair and evidence

- Eighteen stale reviews were individually compared with the integrated
  sources and renewed. Two additional entries were corrected and reviewed:
  `szilard-engine` now names the Landauer value defect and its actual source;
  `precision-ladder` distinguishes the older named renderer from today's
  uncertainty atlas and avoids assuming every uncertainty is a standard
  deviation. Twenty new create-only receipts under `reviews/` retain pointers
  to the previous receipts. Historical batch receipts were not edited.
- Leading SVG normalization occurs only during generation. Text extraction
  omits SVG titles, descriptions and nested labels. Regression controls cover
  nested, self-closing and already wrapped SVGs, and the actual empirical-lens
  popup shared with the Atlas.
- A moved or deleted local cited source produces a visible stale review,
  allowing glossary generation. Strict review completion still fails for that
  stale entry. Invalid locators, missing/tampered receipts and non-file source
  replacements remain errors. An isolated fixture invokes the actual generator
  after moving a cited file.
- The browser index no longer carries unused review metadata. Visible review
  disclosures remain on glossary entries. The three glossary outputs and the
  Atlas fallback were regenerated from the current sources.

`source-preservation.json` confirms that only the two requested entries changed
their reader-facing fingerprints; all 74 bare-SVG source entries and all prior
batch receipts were preserved. `validation.json` binds the checks to the source
commit and exact input hashes. These are source comparisons and local software
checks, not new mathematical proofs or experimental validations.

## Validation

- `node tests/glossary-generation.mjs`: pass, including deterministic output,
  pictograph wrappers, SVG-free text and unchanged Atlas/popup definitions.
- `python3 scripts/check-glossary-coverage.py --gate --require-reviewed --corpus`:
  629 current bound reviews, zero pending reviews, zero hard/advisory findings.
- `python3 tests/test_glossary_coverage.py`: all 45 tests pass.
- Semantic-link checks, dashboard JS validation and `npm run build`: pass.
- Glossary interaction and reader-page browser suites: pass, including keyboard,
  touch, dynamic journals/heartbeats, papers, Atlas and modal focus behavior.
- Dashboard smoke: all hard assertions pass; one soft D3 fallback warning.
- `pictograph-browser.mjs`: all 74 wrappers have `aria-hidden`, correct desktop
  and phone dimensions, and no page errors. Screenshots and measured results
  are retained beside this file.
- Normal pre-commit hooks passed, including gitleaks, bound-widening check,
  dashboard build and stale-statistic guard. Commits retain signing.

The initial failures are preserved in `baseline-generation.log` and
`baseline-gate.log`; the baseline smoke passed despite the glossary defect.
This illustrates why the new glossary-specific geometry and text controls were
needed. No deployment, remote CI or new Lean build is claimed here.

## Worktree restoration

The four recorded glossary checkouts were absent at resumption, while their
named branches and submitted commits remained. Under the user's direct repair
and resubmission request, the same Codex-owned branches were reconstructed at
their recorded paths under `/home/mischa/.codex/worktrees/`. Their original tips
were verified before resuming; ownership was not transferred or released.
Lost owner credentials were rotated privately from those recorded checkouts,
and leases were explicitly renewed. Each batch branch is advanced by a
history-preserving fast-forward to the common fixed tip for resubmission.

| Restored branch | Retained prior submission |
|---|---|
| codex/glossary-source-verification | 54b8dfeb3c534c0ba684453047eadc0c9f038630 |
| codex/glossary-review-math | 6a3c2672a77cdf3d53b84411835213d902fca55d |
| codex/glossary-review-physics | 8e053a6f0067f4965f3ab0f61638c4510119896e |
| codex/glossary-review-project | 72c61026183555d32a54c082cd55cd3991fdacb1 |

The main checkout and other seats' worktrees were not edited. No claim token,
private Codex configuration, authentication file or environment file is included
in this record.
