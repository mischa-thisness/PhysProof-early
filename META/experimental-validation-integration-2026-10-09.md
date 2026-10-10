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
