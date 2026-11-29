---
name: project_aware_sun_v4_erratum
description: "s706 — Aware Sun V4: reversibility_headroom was a PUBLISHED physics error; corrected as a public erratum"
metadata: 
  node_type: memory
  type: project
  originSessionId: f8735aa2-3302-43df-b197-44506f40fbdc
---

**s706 (2026-07-05)** — *The Aware Sun, Compiled* had a genuine published physics
error. V3.2's §8.1 + `reversibility_headroom` (GaiaSimulation.lean) attributed
the ~10³² gap between the cold-sink Landauer rate (1.5×10⁴⁹) and the Lloyd
rest-energy rate (1.08×10⁸¹) *entirely to reversibility*. It actually factors as
`(M☉c²/L☉ ≈ 4.67×10²⁰ s)` — the stock/flow horizon, mass-energy STOCK vs one
second of radiated-power FLOW — times `(≈1.57×10¹¹ s⁻¹)`, the genuine
reversibility/temperature factor. Reversibility is the SMALLER factor by ~9 OOM.

**The paper is LIVE** (dashboard/src/index.js:291 serves /aware-sun; the
diagnosis's "held pending review" was stale) → the fix is a PUBLIC ERRATUM
(chiang-reply V1.2 idiom), not a silent edit. Landed:
- `reversibility_headroom` RETIRED → `lloyd_over_coldSink_decomposition` +
  `reversibility_is_the_smaller_factor`. Typed `PowerBudget`(W) vs
  `EnergyBudget`(J) bridged only by `overHorizon` make the old bare comparison
  UNSTATEABLE.
- Knife-edges: Dyson-vs-Mercury → `dyson_swarm_mercury_flip_point` (1.17/1.2
  kg/m² flip exhibited) + statite version; `gaia_computronium_below_asteroid_belt`
  **WITHDRAWN** (belt-mass literature 2.4–3.2×10²¹ straddles the 2.4×10²¹ figure)
  → `computronium_near_belt_scale` + robust `computronium_below_earth_mass`;
  `one_sun_atom_capacity` → two-sided `[10³⁰,2×10³⁰]` bracket.
- `SimCostModel` parameterizes fidelity; "quantum" relabeled **ab-initio DFT**
  (`gaiaRealtimeQuantum`→`gaiaRealtimeAbInitio`); permanent sorrys
  `quantum_exact_cost_open` + `a1_selfmodel_regress_unpriced_open`.
- `light_insufficient_all_models` / `mass_sufficient_all_models` (sink×cost
  matrix) are the robust verdicts. Real falsifier
  `sun_margin_falsifiable_on_source` + s704 drift-locks. `Dimension.frequency`/
  `power` tags. Sources: Herculano-Houzel, Casini 2008, Margolus–Levitin,
  Dyson 1960. Paper V4.0 deployed live (verified 200).

Part of [[project_validation_physics_derivation_2026_06_19]] validation family.
