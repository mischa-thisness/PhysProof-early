# Session 265 — 2026-04-22

## Goal

Heartbeat 58 (written this session) identified the "other" benchmark
domain's 24 entries as the natural next target: the domain's large size
is suspicious given that the physical content of its constituents
(particle masses from `ParticleZooTest.lean`, fundamental constants
from `FundamentalConstantsTest.lean`) clearly belong in
`particle_physics`. A one-line classifier fix could redistribute the
mass.

Session 265's job: verify that's the case, make the fix, regenerate
the benchmark.

## Outcome

One-line change in `scripts/extract-experiment-benchmark.py`:
`ParticleZoo` and `FundamentalConstants` added to the
`particle_physics` prefix tuple.

Domain distribution shift:

| Domain             | Before | After |
|--------------------|-------:|------:|
| condensed_matter   |      8 |     8 |
| cosmology_gravity  |     11 |    11 |
| information_theory |      8 |     8 |
| **other**          |   **24** | **2** |
| **particle_physics** |   **44** | **66** |
| quantum_gravity    |      9 |     9 |
| quantum_info       |      7 |     7 |

Net: `other` went from 24 → 2 experiments (the only remaining entries
are the `MutationTest.lean` entries, which correctly stay in `other`
because mutation testing isn't a physics domain). `particle_physics`
absorbed 22 PDG particle masses + CODATA fundamental constants.

Benchmark total unchanged at 111. No Lean changes; no sorry-db
changes; build unchanged.

## What we proved

Nothing — this was a pure classifier tune-up, not a proof session.
But the effect on the dashboard's domain coverage view is
substantial: the previous "other" category was a classification
artefact, not a real physics gap. With the fix, the domain histogram
genuinely reflects coverage breadth.

## What worked

- **Heartbeat 58 (written at session start) identified the right
  target.** The "24 other experiments" observation was a direct
  prompt to investigate whether the asymmetry was real or a
  classifier artefact. Two-query investigation (list source files of
  `other` entries, check filename prefixes) was enough to
  disambiguate.
- **Single-line change.** The classifier's prefix-tuple format makes
  adding entries trivial. No schema migration needed. Session 262's
  `BenincasaDowker` prefix addition and session 263's `SpinNetwork`
  addition used the same one-line pattern.
- **Regeneration is fast.** `python3 scripts/extract-experiment-benchmark.py`
  runs in ~1 second and rewrites `data/experiment-benchmark.json`.

## What didn't

- **`MutationTest.lean`'s two entries correctly stay in `other`.**
  They're not physics measurements — they're validation tests of
  validation infrastructure (deliberate-error injection to verify
  the consistency-proof pipeline catches them). If a future cleanup
  wants `other` to be empty, those two entries should be excluded
  from the benchmark entirely, not re-classified. Leaving them as
  `other` is the right compromise: they're tracked but not
  domain-counted.
- **Did not touch the FockSpace sorrys.** Still FATIGUED. Same reason
  as every session since 259.

## Formalization insights

**(a) What Lean forced us to be more precise about.**

Nothing new — this session was a Python-only change. The Lean content
is unchanged. But the classifier's consumption of filenames is worth
noting: it treats the prefix of the `.lean` filename (with `Test.lean`
stripped) as the sole classification key. That's robust because the
project enforces a naming convention (each `Validation/*Test.lean` is
named after the domain it tests), but brittle because adding a
benchmark for a physics topic that doesn't match any existing prefix
silently falls through to `other`. Better long-term: have each
`@dashboard` YAML block carry an explicit `domain:` field rather than
inferring from filename. Worth a future PR.

**(b) What was surprising this session.**

- **The `particle_physics` domain genuinely is the largest by a wide
  margin.** Before the fix, the ratio was 44 / 111 ≈ 40%. After,
  it's 66 / 111 ≈ 60%. The reason is that particle mass
  measurements + fundamental constants are the densest benchmark
  category in all of physics: the PDG has ~60 particles with
  measured masses, CODATA has ~20 fundamental constants, and each
  one is trivially encodable as a `Measurement`. Other domains
  (like LQG or quantum information) have qualitatively different
  experimental content — single-shot measurements of specific
  setups — so even at saturation they'd carry an order of
  magnitude fewer benchmark entries. Worth noting: the absolute
  count across domains isn't the right coverage metric. A better
  metric would be "fraction of recent-literature measurable
  predictions covered" which would normalize by domain density.

## Sorry status changes

No changes. `.sorry-db` unchanged: 2 open, 713 done, 681 genuine.

Scanner: 2 open (unchanged), 713 done (unchanged).

## Benchmark changes

Experiment total: 111 (unchanged)
Pass/fail: 109 pass / 2 fail (unchanged)
Sorry-free files: 31 (unchanged)

Domain redistribution:
- `other`: 24 → 2 (removed 22 misclassifications)
- `particle_physics`: 44 → 66 (absorbed the 22)

## Files touched

- **Modified.**
  - `scripts/extract-experiment-benchmark.py` (+16 characters: added
    `"ParticleZoo", "FundamentalConstants"` to the `particle_physics`
    prefix tuple).
  - `data/experiment-benchmark.json` (regenerated with new domain
    assignments; binary-semantically 22 entries move from
    `other` → `particle_physics`).
  - `Claude.Nature.md` (prepended Heartbeat 58).

## Literature

No new citations. The affected benchmarks carry their existing
references:
- Navas et al. (PDG 2024), *Phys. Rev. D* **110**, 030001 (particle
  masses, strong coupling, weak mixing angle).
- Tiesinga et al. (CODATA 2022), *Rev. Mod. Phys.* **97**, 025002
  (fundamental constants).

## In plain language
Picture a mail-sorting machine that routes each letter by reading the first part of its address. Two address prefixes were missing from its lookup table, so 22 letters kept dropping into the catch-all "unsorted" bin even though they plainly belonged to the "particle physics" city. This session added those two prefixes to the table, and the machine re-routed all 22 into the right bin in one pass. No new mail was written and the total letter count stayed the same — only the bin counts changed, so the tally finally reflects what was actually in the pile.
Analogy confidence: 91/100

## What should happen next

1. **`other` is now a genuine residual.** The only way to shrink it
   further is to either (a) exclude mutation-test entries from the
   benchmark (cleaner classification but hides a test-of-tests
   artefact from the dashboard), or (b) add an `excluded_from_domain`
   classifier flag that keeps them tracked but removes them from
   domain counts. Not worth doing speculatively.
2. **Per-file `domain:` override.** The prefix-based classifier is a
   decent default, but a structured `domain:` field in each
   `@dashboard` YAML block would make the classification explicit,
   readable in-source, and independent of filename changes. Worth a
   future refactor.
3. **The `UniformSpace.Completion` refactor is still unstarted.** Both
   open sorrys remain FATIGUED across sessions 259-265. Nothing in
   the validation-breadth path unblocks them.
4. **Coverage metric.** Heartbeat 58's observation that "absolute
   benchmark count is the wrong coverage metric" could be
   operationalised: add a `recent_literature_measurements_covered`
   field per domain based on a curated target list (say, the last
   5 years' Nobel-adjacent measurements). More expensive but more
   meaningful. Not this loop.
