# Session 278 — 2026-04-23

## Goal

Session 277 closed with a self-flagged follow-up: the two
GW150914 initial-mass Measurements (36 + 29 M_sun) had been
placed in `Foundations/Holography/AreaTheorem.lean` because they
were first needed there for the area-theorem proofs. But this
violated an architectural invariant: `Validation/` is the
canonical home for experimental Measurements, and `Foundations/`
is for structural theorems only. The benchmark-extractor scans
`Validation/` only, so the two Measurements were invisible to
`data/experiment-benchmark.json`.

Session 278 at 48% budget was a clean refactor iteration:
move the two Measurements to their proper home, update imports,
regenerate the benchmark. No new theorems, no new structure — just
an architectural correctness fix.

## Outcome

One commit, clean refactor:

### Commit — `d7311186` — move GW150914 initial masses to Validation/

1. Moved `gw150914_primary_initial_mass` and
   `gw150914_secondary_initial_mass` `def`s from
   `AreaTheorem.lean` to `GravitationalWaveTest.lean`, with
   docstrings pointing to the downstream AreaTheorem use.
2. Added the two `@experiment` YAML entries to
   `GravitationalWaveTest.lean`'s dashboard block.
3. Removed the orphan `@experiment` block from `AreaTheorem.lean`
   (the file is now pure structural-theorem content).
4. Updated `AreaTheorem.lean`'s section header to reference the
   Validation home.

### Net deltas

- Open sorrys: 2 (unchanged).
- Done count: 765 (unchanged).
- Benchmark experiments: 167 → 169 (+2).
- `cosmology_gravity` domain: 18 → 20 (+2).
- Files: 49 (unchanged; both Measurements added to existing file).
- Build: clean (8516 jobs, 6 linters green).
- Commits: `d7311186`.

## What we proved

Nothing new mathematically; this was an architectural correctness
iteration. What changed:

- The two GW150914 initial-mass Measurements are now visible to
  `data/experiment-benchmark.json` — they're no longer "hidden
  in Foundations."
- The invariant "Validation/ is the sole Measurement home" is
  restored.
- The extractor-scope decision from session 277's journal is
  resolved: keep `Validation/`-only scope; move Measurements to
  their canonical home instead of extending the extractor.

## What worked

- **Recognizing the architectural cost of session 277.** The
  AreaTheorem.lean file was self-contained in session 277 but
  paid the cost of mixing Measurement definitions with structural
  theorems. Session 278 recognized this as a cost worth paying
  down rather than letting it accrete. The session-277 journal's
  explicit flag (item #1 under "What should happen next") was
  the direct trigger.

- **Thin refactor discipline.** Three files touched, one commit,
  0 theorem changes, build unchanged. Refactors should ideally
  be invisible to the proof state.

## Formalization insights

- **Benchmark-extractor scope as design signal.** The fact that
  `extract-experiment-benchmark.py` scans `Validation/` only —
  not `Foundations/` — is not just a tooling convenience, it's
  the material expression of a design invariant: "experimental
  Measurements live in Validation; structural theorems live in
  Foundations." When a Measurement is needed by a Foundations
  module, the right move is to add the Measurement to the
  appropriate Validation file, not to move it closer to its
  downstream use.

- **Docstrings can point downstream.** The moved
  `gw150914_primary_initial_mass` docstring now says "Used by
  Foundations/Holography/AreaTheorem.lean for the Hawking 1971
  area-theorem witness." This keeps the link visible without
  creating an import-direction inversion.

- **Pattern emitted.** Emitted `validation_vs_foundations_separation`
  as a reusable pattern event. Future sessions should surface this
  through the strategy index.

## In plain language
Picture a lab with a strict rule: every instrument reading goes in one labeled records cabinet, while the theory notebooks hold only reasoning. Two black-hole mass readings from the LIGO GW150914 detection (about 36 and 29 solar masses) had been taped inside a theory notebook, because that is where they were first needed, so the automatic inventory clerk who only counts the records cabinet never tallied them. This session moved those two readings into the cabinet, left a sticky note in the notebook pointing to their new home, and re-ran the inventory so the count rose by two. No new science was done, just the filing put right.
Analogy confidence: 90/100

## What should happen next

1. **Third Holography module.** Candidates from session 277:
   PageCurve.lean, CasiniHuerta.lean, RyuTakayanagi.lean. Each
   would add another face of the holographic-bounds arc. Smallest
   scope: PageCurve (Page 1993 entropy curve prediction).

2. **FockSpace refactor** — now 13 sessions deferred (266-278).
   Dominant carry-forward. Waits for Mischa-time.

3. **Dashboard denominator refinement** — still unresolved.

4. **Architecture review of Foundations/ more broadly.** This
   session exposed that the Validation/Foundations invariant is
   real and load-bearing. Worth checking the other Foundations/
   subdirectories (InformationThermodynamics, Awareness,
   ItFromBit, etc.) for any Measurement-like defs that should be
   in Validation/. Quick grep: `grep -n ": Measurement where"
   PhysProof/Foundations/**/*.lean`.

## Sorry status changes

- **Open sorrys:** 2 (unchanged).
- **Done count:** 765 (unchanged).
- **Benchmark experiments:** 167 → 169 (+2).
- **cosmology_gravity domain:** 18 → 20 (+2).
- **Build:** clean (8516 jobs).

## Reference

- Commit: `d7311186` (on main).
- Files modified:
  - `PhysProof/Validation/GravitationalWaveTest.lean` (+2
    Measurements + 2 @experiment entries)
  - `PhysProof/Foundations/Holography/AreaTheorem.lean` (−2
    Measurements + @experiment block removed)
  - `data/experiment-benchmark.json` (regenerated)
- Session 277 journal for the original mis-placement + self-flag.
