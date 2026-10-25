# Yang–Mills paper: dated correction on axiom #6; atlas spot-check name

Worker task `claude-yangmills-axiom-note-2026-10-25` (Claude Fable worker loop, worktree
`.worktrees/claude-updates-2026-10-25`, base `d57552c64`).

## What changes

- `Papers/yang-mills/index.html`: under the axiom table's entry #6 (`margolus_levitin_action_lower_bound_axiom`),
  one dated paragraph states that since 2026-10-22 the declaration is a theorem of the same name and statement
  (proved from a nonnegative spectral probability measure, `PhysProof/Analysis/MargolusLevitinBound.lean`,
  realized in `OrthogonalizingSpectralEvolution.lean`), that `ArisesFromOrthogonalizingEvolution` became a
  definition, that this entry therefore no longer names an axiom (the spotlight's printed count is left as it
  stood at the pin: the review found entry #8 was retired earlier too, so "one lower" would have been false), and
  that the retirement plan beneath is superseded. The label carries the authoring date 2026-10-25; the retirement
  date 2026-10-22 is stated inside. The paper remains the pinned historical snapshot it declares itself to be;
  nothing else in it changes.
- `dashboard/src/assets/yang-mills-paper.js`: re-bundled from the paper with `node scripts/bundle-yang-mills-paper.js`
  (357,418 bytes, 2 figures), so the served copy carries the same paragraph.
- `scripts/build-proof-atlas.py`: the print-only spot-check list names a live axiom
  (`PhysProof.ReflPos.OSHamiltonian_axiom`, present in `.axiom-closure-census.json`) instead of the retired
  `ArisesFromOrthogonalizingEvolution`.

## Verification

Bundler exit 0; the correction string is present once in the asset; `python3 -m py_compile` on the atlas
builder; `npm run build` and dashboard validation pass with the regenerated asset (see the sibling receipts).
