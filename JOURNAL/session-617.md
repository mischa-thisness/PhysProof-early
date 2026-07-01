# Session 617 — 2026-06-04

> **Autonomous 24h loop, iteration 4.** With the continuum multiplication-operator
> arc complete, this iteration diversifies toward the project's empirical-
> certification north star: a new `Validation/` benchmark formalizing the
> Colella-Overhauser-Werner neutron-interferometry gravitational phase shift — a
> weak-equivalence-principle test in the quantum regime.

**Act 1 — What happened**

## Goal

Land a genuine (non-vacuous) empirical benchmark in an uncovered area, diversifying
off operator theory. Target: the COW gravitationally-induced quantum interference
phase, certified as a `TestablePrediction` with a real physics bound and a falsifier.

## What we proved

In `PhysProof/Validation/CosmologyGravity/NeutronInterferometryTest.lean` (wired into
`PhysProof.lean`, full build 8269 jobs green):

- **`cow_neutron_phase_ratio`** — the measured/predicted gravitational phase ratio
  `0.992 ± 0.001` (Littrell-Allman-Werner, PRA 56, 1767, 1997).
- **`cowNeutronPhaseTest_consistent`** — the ratio lies in the equivalence-principle
  envelope `[0.98, 1.02]` (EP holds at the ~1% dynamical-diffraction systematic level).
- **`cow_neutron_phase_ep_deficit_falsified`** — a theory predicting a `≥5%` EP deficit
  (ratio `≤ 0.95`) is ruled out by the measurement: a genuine falsifier, not a vacuous range.

Both theorems axiom-clean `[propext, Classical.choice, Quot.sound]`. Benchmark total
211→212, cosmology_gravity domain 28→29, 61 files.

## What we advanced but didn't complete

The operator-theory carry-forwards (σ-finite `essRange ⊆ σ`, `eLpNormEssSup`-phrased
norm corollary, basis-free `D_max`) remain — deferred to keep this iteration diversified.

## What worked / what didn't

- **Worked: mirroring the genuine `TestablePrediction` scaffold.** Read
  `ClassicalAndPTATest.lean` as a template; the Measurement + instance + consistency
  (`consistentWith_Icc_iff` + `norm_num`) + falsifier pattern transferred directly.
- **Worked: WebSearch for accurate values** (directive). Pinned the Littrell 1997
  ~0.8% discrepancy + ~1-part-in-1000 precision + the dynamical-diffraction explanation
  before writing numbers — avoiding fabrication.
- **Honesty guard:** chose the bound to be the real EP envelope and the falsifier to
  exclude a real alternative (≥5% deficit), so the benchmark is a genuine test, not a
  trivially-satisfiable range.

## Proof patterns discovered (reusable)

- **Genuine vs vacuous Validation benchmark.** The consistency theorem is honest only
  if the `theoreticalBound` is a real physics prediction AND the falsifier excludes a
  real alternative. Here: bound `[0.98,1.02]` = EP-at-1%; falsifier rules out ratio
  `≤0.95`. A bound like `[0,2]` would pass trivially and carry no content.

## Difficulty calibration

- `cowNeutronPhaseTest_consistent`: rated EASY, actually EASY — reason: the scaffold
  closes by `consistentWith_Icc_iff` + `norm_num` once the rational literals are set.
- `cow_neutron_phase_ep_deficit_falsified`: rated EASY, actually EASY — reason: the
  falsifier is `consistentWith_Icc_iff` + `norm_num` on a disjoint interval.
- The benchmark *values*: rated MEDIUM, actually MEDIUM — reason: the real work was
  WebSearch + judgment to get accurate, non-fabricated numbers and an honest bound.

## Literature

- Colella, Overhauser, Werner, *Observation of Gravitationally Induced Quantum
  Interference*, Phys. Rev. Lett. **34**, 1472 (1975) — https://doi.org/10.1103/PhysRevLett.34.1472.
- Littrell, Allman, Werner, *Two-wavelength-difference measurement of gravitationally
  induced quantum interference phases*, Phys. Rev. A **56**, 1767 (1997) —
  https://doi.org/10.1103/PhysRevA.56.1767. ~1-part-in-1000 precision; ~0.8% theory-experiment gap.

## Formalization insights

- A dimensionless measured/predicted ratio is the cleanest face of an equivalence-
  principle test: it removes the messy `2π m²gAλsinθ/h²` prefactor and reduces the
  physics claim to "ratio = 1 within systematics", which `consistentWith_Icc_iff` checks.

## In plain language
This is like checking a kitchen scale against a known reference weight, except the thing being weighed is how hard gravity tugs on a single neutron travelling as a quantum wave. Theory predicts one amount of gravitational nudge; the experiment reads off another, and the session records their reading-to-true ratio (0.992) and confirms it sits inside a stamped tolerance window [0.98, 1.02] — the band within which gravity treats the quantum particle exactly as Newton says it should. It also pins a fail mark: any scale off by 5% or more (ratio at or below 0.95) would have been caught and rejected, so passing the test is a real verdict, not a gimme.
Analogy confidence: 76/100

## How this connects to the mass gap

Indirectly but on-theme: the COW phase is the one standard observable where Newton's `G`
(via `g`) and Planck's `h` appear together — gravity acting on a single quantum
wavefunction. It anchors the physics-computation-information triangle on the empirical
side, the same `Validation`-as-proof discipline that surfaced the s269–273 Triangle
structures.

## What should happen next

- Continue diversifying or return to operator carry-forwards (σ-finite `essRange ⊆ σ`).
- More frontier empirical channels remain (CMB B-mode primordial GW specifics, atom-
  interferometry EP tests).

## Open questions

- Is the dimensionless-ratio framing the most reusable, or should COW also carry the
  absolute phase `Δφ` (radians) as a second benchmark with the full prefactor?

## Sorry status changes

None — both theorems are net-new genuine declarations (new Validation file), not sorry
closures. Open count steady at 13.

## Session audit

- Build: full green (8269 jobs); both theorems axiom-clean.
- Honesty: genuine bound + genuine falsifier; values WebSearch-sourced, not fabricated;
  the ~0.8% discrepancy is disclosed and correctly attributed (systematic, not EP violation).
- Loop: prior cycle's `loop_publish` pushed + deployed (verified live).

## Files modified

- `PhysProof/Validation/CosmologyGravity/NeutronInterferometryTest.lean` (new)
- `PhysProof.lean` (+1 import)
- `data/experiment-benchmark.json` (regenerated: 212 experiments)

## Activity log highlights

COW benchmark committed + pushed (610baa8ea). Benchmark 211→212, cosmology_gravity 28→29.
~7 live-feed events emitted (proved×2, explain, connection, discovery, strategy, insight).
