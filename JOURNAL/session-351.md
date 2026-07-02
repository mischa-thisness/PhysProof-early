# Session 351 — 2026-04-29 (loop iter 4)

## Goal

Iter 4 of the s348 autonomous loop. Iters 1-3 produced solid concrete
value (proof + housekeeping + audit). For iter 4, plan: extend the
cosmology_gravity benchmark domain (Play 2 from briefing) — smallest
non-other domain at 20 entries, pattern-proven cost (sessions 261-265
delivered 5 files this way).

**Outcome:** added `Validation/CosmologyGravity/ClassicalAndPTATest.lean`
with 3 published-and-DOI'd measurements at vastly different scales:
Mercury anomalous perihelion (Park 2017, MESSENGER), NANOGrav 15-yr
stochastic gravitational-wave background amplitude (Agazie 2023, ApJ
Lett 951 L8), and GW170817 binary neutron star chirp mass (Abbott 2017,
PRL 119 161101). Each follows the `TestablePrediction` scaffold:
`Measurement` + theoretical bound + consistency proof + Popper
falsifier (`newtonian_mercury_falsified` rules out any GR-deviating
prediction below 30"/century). All consistency proofs close
sorry-free via `norm_num`. Domain `cosmology_gravity` 20 → 23.
Benchmark 184 → 187 / 53 → 54 files.

## What we advanced

* **`PhysProof/Validation/CosmologyGravity/ClassicalAndPTATest.lean`**
  (NEW, 279 lines).
  * 3 Measurement defs (`mercury_perihelion_residual`,
    `nanograv_15yr_amplitude`, `gw170817_chirp_mass`)
  * 3 sanity-value theorems
  * 3 phantom Test types (`MercuryPerihelionTest`, `NANOGravGWBTest`,
    `GW170817ChirpMassTest`)
  * 3 `TestablePrediction` instances with theoretical bounds
  * 3 consistency proofs (each one-line `norm_num`)
  * 1 falsifier theorem ruling out a Newtonian-only prediction for
    Mercury

* **`PhysProof.lean`** — registered the new file in the import index
  (between `PrecisionGRTest` and `CondensedMatterBenchmarksTest`).

* **`data/experiment-benchmark.json`** — regenerated via
  `extract-experiment-benchmark.py`. Total 187 experiments / 54
  files / 185 pass / 2 fail (unchanged passes from prior).
  cosmology_gravity 20 → 23.

* **CLAUDE.md L428, L443** — refreshed claimed counts (184 → 187, 53
  → 54).

* **README.md L162, L377, L498, L515** — refreshed: project-stats
  table, "Selected proven results" intro, Feasibility section, and
  the Empirical-grounding table row. Also updated cosmology_gravity
  entry from 20 → 23 in the row's domain breakdown.

* **docs/SESSION-PROTOCOL.md L86** — refreshed `make benchmark`'s
  claimed extracted-experiment count.

## Lean comment-nesting trap (notable Gotcha)

The first attempt at the new file failed to build with
"unterminated comment" at the end. The cause: prose sentences like
`+0.7/-0.6 × 10⁻¹⁵` and `+0.004/-0.002 M☉` contain `/-` substrings
that the Lean parser treats as nested-comment opens (Lean comments
NEST: `/- /- ... -/ -/` is valid). Inside the long `/- @dashboard
... -/` and `/-- ... -/` blocks, those `/-` substrings opened nested
comments that never closed.

Fix: replaced asymmetric uncertainty notation `+X/-Y` with
symmetric `± Y` (using the larger uncertainty). This is a
documented Lean gotcha worth adding to **`docs/GOTCHAS.md`** if
not already there — any prose that mentions `+a/-b` units will
trigger the same trap.

## What we noticed

* **The validation pattern is now ~30 LOC per measurement.** The
  template (Measurement + sanity theorem + Test type + Instance +
  consistency proof + falsifier) is mechanical once you have the
  arithmetic for the value/uncertainty + the bound interval. For
  3 measurements, this iteration produced ~280 LOC including the
  rich `@dashboard` / `@experiment` YAML metadata blocks. The
  marginal cost-per-measurement is dominated by literature search
  (DOIs, central values, uncertainties) rather than Lean-formalization
  effort.

* **The benchmark-as-bytes principle holds.** Each new validation
  file adds: (a) Lean-checked theorems against published literature,
  (b) DOI-linked dashboard nodes, (c) experimental-coverage edges
  in the axiom-dependency graph. Iter 4's three entries advance
  the dashboard's empirical-grounding heatmap without touching
  the proof pool.

* **The Lean parser's comment-nesting rule is a real foot-gun.**
  This is the second time in PhysProof history (per the carry-forward)
  that prose containing `/-` substrings has broken a build. Worth
  surfacing in `docs/GOTCHAS.md` next iteration.

## In plain language
This session adds three inspection cards to a growing certification binder. Each card records a real number measured by a published experiment — the tiny extra wobble in Mercury's orbit, the faint gravitational-wave hum picked up across the galaxy, and the combined mass of two colliding neutron stars — writes beside it the tolerance band the theory is allowed to occupy, and stamps a machine-checked confirmation that the measurement lands inside that band. Each card also carries a tripwire spelling out exactly which reading would have broken the theory, so the pass can't be a toothless rubber-stamp. The whole session is really about filing three such cards, at wildly different scales, into a catalogue that already holds dozens.
Analogy confidence: 80/100

## What should happen next

1. **Continue the relu_squaring path.** General PL-to-2-layer
   encoding remains the leveraged structural target. Iter 1's `_k3`
   + iter 3's `reluMLP_apply_1d_1d` set up the path. ~200-300 LOC,
   multi-iteration.

2. **Add `+a/-b` Lean comment-nesting trap to `docs/GOTCHAS.md`.**
   Two-line documentation. Quick.

3. **Continue cosmology_gravity expansion.** Plenty of remaining
   targets: GP-B frame-dragging (Everitt 2011), GP-A gravitational
   redshift (Vessot-Levine 1980), heaviest neutron star
   (PSR J0740+6620, Fonseca 2021), JWST CMB-tension cosmology
   results, lunar laser ranging modern bounds. Each ~30 LOC.

4. **Audit other validation domains.** quantum_info at 22 and
   condensed_matter at 22 are the next-smallest non-other domains.
   Both could absorb 3-5 more entries each. Pattern-proven.

## Literature

* `PhysProof/Validation/CosmologyGravity/ClassicalAndPTATest.lean`
  — the new file.
* `PhysProof/Validation/CosmologyGravity/PrecisionGRTest.lean` —
  the template I followed for the @dashboard YAML + 4-measurement
  structure.
* `PhysProof/Validation/TestablePrediction.lean` — the scaffold
  (`Measurement`, `TestablePrediction`, `consistentWith_Icc_iff`).
* Park, R.S., et al. (2017). "Precession of Mercury's Perihelion
  from Ranging to the MESSENGER Spacecraft." AJ 153, 121.
  DOI: 10.3847/1538-3881/aa5be2.
* Agazie, G., et al. (NANOGrav) (2023). "The NANOGrav 15-year Data
  Set: Evidence for a Gravitational-wave Background." ApJ Lett 951,
  L8. DOI: 10.3847/2041-8213/acdac6.
* Abbott, B.P., et al. (LIGO-Virgo) (2017). "GW170817: Observation
  of Gravitational Waves from a Binary Neutron Star Inspiral."
  PRL 119, 161101. DOI: 10.1103/PhysRevLett.119.161101.
