# Experimental validation expansion — implementation plan

Session 936; Codex; investigation `experimental-validation-expansion`.
Base: d558cd5f9. Isolated worktree; canonical checkout has concurrent edits.

1. Audit current benchmark, unified theorem, measured axiom closures, and existing research.
2. Run primary-source research across repo physics domains with explicit gaps and source grades.
3. Add source-verified observations with in-house derivation links, applicability limits, interval comparisons, and disjoint rival-band falsifiers.
4. Extend the existing unified certificate, preserving its previous claims; regenerate omnibus and reviewed trails.
5. Run targeted and full wrapper builds, pure-kernel guards, generator checks, catalogue tests and dashboard smoke.
6. Integrate only owned changes, regenerate all dashboard inputs, publish and read back fresh counts, append attributed evidence.

The current base already has `unified_validation_with_predictions`, incorporating all three registries and CHSH state predictions. Extend that construction instead of duplicating its aggregation. Counts describe registered rows and reviewed derivation trails, never all known physics or experimental proof of axioms.

## Scientific result and scope

The expansion adds the Erven and Hamel Mermin observations, Somaschi quantum-dot
antibunching, Williams superdense-coding capacity, and the Maisenbacher hydrogen
centroid. The proof work derives the finite local-model Mermin bound from signed
outcomes, the classical intensity floor from nonnegative weighted variance, and
the hydrogen transition ratio from the leading inverse-square spectrum. Concrete
inhabited models exercise the premises. The coding comparison uses exact
logarithm bounds; a general operational channel-capacity theorem remains open.

The hydrogen comparison is deliberately negative: no common real scale fits
both the stored 1S–2S and new 2S–6P intervals in the leading approximation. This
identifies a correction residual that future formal relativistic/QED calculations
must explain. It does not refute full QED or identify the individual corrections.
Interval exclusion assigns no additional joint confidence level.

Primary-source review found that the old Barreiro uncertainty 0.02 came from a
modeled estimate, while the measured result is 1.630(6). The prepared repair uses
0.006, preserves the existing theorem statements, adds an exact logarithmic
interval bridge, and qualifies earlier operational-capacity prose. It also
distinguishes the conventional analyzer's three outcome classes from three
unambiguously resolved Bell states and identifies hyperentanglement as an added
resource.

The deep-research corpus contains 64 freshly reviewed mappings across 12 topic
areas, with 472 earlier findings retained separately as not reverified. See
[the reviewed report](experimental-validation-2026-10-09/research/notes/final_report_physics-validation-expansion.md)
and [the mapping ledger](experimental-validation-2026-10-09/research/reviewed-ledger.jsonl).
This is a repository-wide research intake, not an enumeration of all experiments
in known physics. Outstanding bridges include an EHT emission-to-shadow model,
consistent lattice Yang–Mills scales, MICROSCOPE's observable, and precision
hydrogen corrections.

## Integration evidence boundary

The first wrapper build passed, but the dashboard freshness pipeline rejected
copied interfaces whose timestamps preceded the new checkout's sources. That
failure is preserved in `experimental-validation-build-936/initial-freshness-failure.log`.
The 561 stale own-project interfaces were removed for genuine recompilation; no timestamp was
artificially advanced. Completion of that rebuild, the Barreiro repair build,
the uncached closure audit, and live publication are recorded in the final
receipt below when available. Public Mathlib cache reuse is not independent
kernel replay or a clean public bootstrap.

## Source checkpoint: 2026-10-10 01:29 UTC

The prepared Barreiro repair is now applied. Its targeted wrapper build passed
(8,274 jobs), including the new exact logarithmic interval bridge and the stronger
coding certificate. `make omnibus-check` confirms 249 predictions, 86 refutations,
and 261/356 positively covered rows; the catalogue additionally records 60 bands
and 16 reviewed trails. All six catalogue tests pass. The changes are signed in
commit `3c499d9c7` on `codex/experimental-validation-2026-10-09`; normal hooks passed.

The first genuine full recompilation ended with signal 143 while the unchanged
`GapCorrectnessStructureScanChecks` module was still computing; 511 of the 561
removed interfaces had been rebuilt. No successful completion is inferred from
the truncated log. Recovery is waiting for that identical module's compilation
in a separate worktree. Its eight source dependencies, build configuration and
3,367 imported compiler artifacts have matching hashes. Any reused artifact will
retain its original timestamp and get a separate receipt; source freshness and
the final full wrapper build remain mandatory.

## Verified local completion: 2026-10-10 02:27 UTC

The proposed cache reuse was abandoned because the other compilation ended
without an artifact; no artifact was copied. The isolated checkout's own full
wrapper build completed successfully: 8,993 jobs, zero errors from six linters
over 18,665 declarations plus 20,525 generated declarations. All 561 stale
interfaces were genuinely rebuilt. The source fingerprint is
`23be0835182cfae70185b6e12b870b4d1453a037a6a4dd3c215373c5c311eb35`.

An independent implementation of the dependency walk, including declaration
types and cycle handling and avoiding the exported axiom cache, found no
nonstandard axioms in the expanded theorem or its six selected component roots.
Positive custom-axiom and pure controls passed. This is local evidence, not an
independent clean replay. See `experimental-validation-build-936/build.json` and
`experimental-validation-build-936/uncached-closures.json`.

All seven postbuild stages passed: uncached audit, complete metrics refresh,
source-backed Atlas, dashboard bundle, JavaScript gate, six catalogue tests and
23 browser checks. Desktop and phone screenshots were visually inspected.
`experimental-validation-build-936/postbuild-checks.json` records exit codes and
log hashes. The catalogue contains 356 benchmark rows, 261 positive registered
rows, 16 reviewed trails, 249 predictions, 60 bands and 86 refutations.

The refreshed matrix measures 395 registered witnesses, associated with 265
rows; 91 rows have no registered witness. No registered witness depends on any
of the 133 project axioms (0/133 coverage). This is a formal-dependency result,
not experimental confirmation of those axioms. The new model bounds derive
from explicit finite-model premises and mathematical definitions. The broader
physical bridge from foundational project axioms remains open.

Publication and exact live readback follow this source-and-evidence checkpoint.

## Concurrent dashboard integration

While compilation ran, another chat published the Honest Ledger UI. Its signed
commit `71e12bc44` is merged into this isolated branch to preserve the published
work. The merge changed no Lean source or build configuration. Both validation
changes merged automatically; the expanded theorem scope and new filtering
behavior coexist. Rebuilt bundle and JavaScript validation passed, all 23
validation browser checks passed, and dashboard smoke passed every hard
assertion (one soft external-D3 fallback warning). Evidence is in
`experimental-validation-build-936/dashboard-integration.json`.

## Verified publication: 2026-10-10

Signed integrated source commit `7637e3ece` was pushed to origin and sourcehut.
`make deploy` exited 0: valid served JavaScript, 16/16 production browser checks,
11/11 API routes, all 677 Lean source files synced, and the full freshness gate
green. Every measured header stat, the Progress line and Roadmap page matched
live versus shipped versus fresh; there were zero stale, fidelity, regression,
inconclusive or instrument failures. The live catalogue exactly matches local
JSON and points to `PhysProof.unified_validation_expanded` at Unified.lean:92.

See `experimental-validation-build-936/publication.json` for timestamped live
readbacks, hashes and the published revision, and `live-freshness.json` for the
complete comparison. SourceHut accepted the branch but declined CI submission
because that account requires a paid build plan. Local verification and live
publication do not establish an independent clean kernel replay. Main remains
untouched because its shared checkout contains concurrent work.
