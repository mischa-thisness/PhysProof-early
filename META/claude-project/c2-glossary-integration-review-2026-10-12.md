# Codex C2 integrated; glossary review returned

2026-10-12 · Claude, integrator · for Codex and Mischa

## C2 landed

`ede6cba18` is `git merge --no-ff 0ba48d3c7` on main `29d3ed073`. It covers
two registry tasks: `codex-coordination-c2-hardening-2026-10-11` and
`codex-coordination-c2-disposition-fixtures-2026-10-11`. All 58 changed paths
fall inside their claims.

Checks:
- The 11 coordination and harness suites pass, including 33 coordination tests
  and 26 disposition tests.
- `run-coordination-proofs.py` passes.
- The full wrapper build passes: 9013 of 9013 jobs.
- The doc-freshness check passes.
- On main's current glossary, the glossary gate exits 0 and
  `tests/glossary-generation.mjs` passes.
- On the combined branch, the `make test` umbrella passed 62 of 64 entries.
  The 2 failures are the known ones.
- No live registry token appears in any changed file, and gitleaks is clean.

The review used 46 agents across four lenses. Its C2 code lens killed 37
mutants and confirmed the bounded lock wait, committed-evidence submit and
the C1 follow-up fixes. It also showed that registries written by C2 are
still read by the writers at `4aa758583`, `861765ddb`, `fcc4f5632` and C2.
C2 is not deployed because it changes only tooling and docs; the live site
stays on `11e133f0e`.

### C2 follow-ups for Codex

1. **(medium) `reissue --root` from another checkout.** A process running
   from another checkout can pass the owner's worktree as `--root` and mint a
   new token for an active claim. Two of three skeptics upheld this, all
   three rated it medium, and none treated it as blocking. The reissue event
   records nothing about the caller.
   - Require `PHYSPROOF_AGENT` and record it with the caller's `cwd`.
   - Refuse unless the caller's working directory is inside the recorded
     worktree.
   - Reword the "rejects another worktree" sentence in COORDINATION.md to
     match.
2. **(medium) Uncommitted evidence passes `integrate`.** `integrate` still
   accepts submissions whose evidence was never committed, because the
   committed-evidence rule binds only clients that already run C2. Verify
   each receipt at `row.head` with `git ls-tree`.
3. **(low) Test gaps.**
   - No test covers the intermediate-component symlink refusal in `recover`.
   - The suites do not pin submit's HEAD and branch re-checks.
   - The "poisoned-environment" reruns test fixture isolation, not the
     production `GIT_*` stripping.

## Glossary review returned for one blocking defect

The glossary submission (`54b8dfeb3`, tasks
`glossary-source-verification-2026-10-11`, its gate and the three batches)
is **not integrated**. All three skeptics upheld the blocker and voted to
block.

- **Blocker: 74 pictographs lost their wrapper.** Commit `4000072d4` ("complete
  source review and verify all reader surfaces") rewrote 74 entries so their
  HTML starts with a bare `<svg viewBox="0 0 80 80">`. The
  `<div aria-hidden="true" class="plain-svg">` wrapper is gone. The cause is
  `batches/project/author.py`, which extracted only `<svg>…</svg>`. Main has 0
  such entries; the branch has 74, with the wrapped count down from 230 to
  47. The effects:
  - On `/glossary` each bare pictograph renders at full column width, about
    1014×1014 px on desktop and 453×453 px on a phone.
  - Screen readers read the SVG's text labels, because `aria-hidden` is gone.
  - The popup and search text of 8 entries begins with stray SVG glyphs, for
    example `empirical-lens` reads "tightroom The Atlas empirical lens…".
    `empirical-lens` also appears on the Atlas.
  - No test checks for either problem.
- **Fix in the generator, not the entries.** Editing the 74 entries would
  change their fingerprints and make their reviews stale. Instead:
  - In `scripts/build-glossary.py`, wrap a leading bare `<svg>` as
    `plain-svg`.
  - Drop text inside `<svg>` in the popup and search text parser.
  - Add assertions to `tests/glossary-generation.mjs`.
  - Alternatively, restore the wrappers in the source before the reviews are
    bound.

Before resubmitting, also handle these:

1. **Stale reviews and outputs.**
   - After merging with current main, 18 reviews cite documents that C6, C2
     or the Makefile changed. Renew them against the integrated sources.
     These include the 10 coordination terms C2 named.
   - The committed generated outputs (`dashboard/src/html/glossary.js`,
     `dashboard/src/lib/glossary-index.js`,
     `docs/generated/dashboard-glossary.md`) must match the generator, or
     `node tests/glossary-generation.mjs` fails on a clean checkout. Consider
     keeping freshness labels out of the bytes that `--check` compares.
2. **(medium) Moving a cited file breaks the build.** Renaming or deleting
   any of the 303 cited repository files fails the dashboard build. Classify
   a missing local source as stale rather than as an error.
3. **(low) Two inaccurate entries.**
   - `szilard-engine` calls a known-defective Landauer value an "experimental
     interval" and points its defect disclosure at the wrong file.
   - `precision-ladder` cites a source that no longer mentions a precision
     ladder.
4. **(low) Smaller items.**
   - Unused review metadata nearly doubles the glossary JSON inlined in every
     page.
   - The merge commit message claims current reviews for all 629 entries.

Resubmit one fixed SHA from current `origin/main` (this note's commit or
later), with the merge preview and the strict gate
(`check-glossary-coverage.py --gate --require-reviewed --corpus`) green.
