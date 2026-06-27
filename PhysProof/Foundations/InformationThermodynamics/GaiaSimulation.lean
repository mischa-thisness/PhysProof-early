/- @dashboard
id: gaia_simulation
label: Engulfing Gaia — the atom budget to simulate the biosphere into AWARENESS
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: solar_compute_substrate, awareness_core
desc: Gaia (the biosphere/technosphere) transduces the Sun's energy into computation. This module bounds the compute to engulf Gaia in an asymptotically-deterministic, physically-validated, atom-resolved simulation — "computational AWARENESS of nearly every atom." Atom budgets: living biosphere ~10⁴¹, Gaian envelope ~10⁴⁷, whole Earth ~1.3×10⁵⁰. Cost: real-time molecular dynamics is N × ops/atom/step × steps/s (classical ~10⁴ ops/atom/step, ab-initio/quantum ~10⁷; 1 fs timestep → 10¹⁵ steps/s). Proves the Sun's radiated-power compute (~10⁴⁹ ops/s) falls 11–20 OOM short of real-time atom-resolution of even the living biosphere, while the Sun's rest-energy Lloyd ceiling (~10⁸¹ ops/s) clears whole-Earth real-time simulation at quantum fidelity by ~10⁹. Engulfing Gaia requires harvesting the Sun's mass, not just its light. All kernel-checked over exact ℚ.
relevance: The constructive core of "The Aware Sun, Compiled" (Papers/aware-sun/): how Gaia turns solar energy into computational self-awareness, and exactly how much compute it takes to bring every atom of the planet under a validated deterministic simulation. Makes A2 (thermodynamic grounding) the BINDING constraint — the energy/compute budget is the whole story — and quantifies the buildout from today's technosphere (~10²² ops/s) through a Dyson swarm to mass-energy computing.
diffRationale: Atom-budget constants + a SimRegime structure (atoms × ops/atom/step × steps/s) with computeCost + the realtime classical/quantum cost defs + maxAtoms + coverage fraction + sufficiency/insufficiency theorems against the Sun's radiated and rest-energy ceilings (from SolarComputeSubstrate) + the buildout milestone thresholds + a validation-observable tie-in. All numeric facts close by norm_num. Zero sorrys, zero new axioms. Imports SolarComputeSubstrate. Domain override information_theory.
ref: Bar-On, Phillips & Milo PNAS 115 (2018) [biomass]; Lloyd Nature 406 (2000); Prša et al. AJ 152 (2016) [IAU 2015]; molecular-dynamics cost ~10⁴ ops/atom/step (classical), ~10⁷ (ab-initio)
url: https://physproof.thisness.us/aware-sun
links:
  - The Aware Sun, Compiled (paper) | https://physproof.thisness.us/aware-sun | paper
  - Bar-On, Phillips & Milo 2018: The biomass distribution on Earth | https://www.pnas.org/doi/abs/10.1073/pnas.1711842115 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Imagine asking whether the electricity from a single lightbulb could power a video game that renders every grain of sand on a beach, moment by moment, then checking the math and finding the bulb's light falls trillions of times short, while burning the bulb's entire substance as fuel would just barely do the job. This file does that bookkeeping for **Gaia**: it counts the atoms in Earth's living world (the dotted line each budget must reach) and proves that the Sun's ordinary sunlight (the short bar) can't simulate them in real time, but the Sun's total mass-as-energy (the tall bar) just clears the bar.
confidence: 83
breaks: The two bars now carry the radiated-light vs rest-energy distinction, but the metaphor still omits the classical-vs-quantum fidelity cost and the real-time 1 fs timestep basis that fix the exact thresholds.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="14" cy="13" r="5" stroke="var(--text2)"/>
  <line x1="8" y1="7" x2="5" y2="4" stroke="var(--amber)"/>
  <line x1="14" y1="6" x2="14" y2="2" stroke="var(--amber)"/>
  <line x1="20" y1="7" x2="23" y2="4" stroke="var(--amber)"/>
  <line x1="20" y1="30" x2="72" y2="30" stroke="var(--text2)"/>
  <circle cx="24" cy="30" r="1.6" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="45" cy="30" r="1.6" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="68" cy="30" r="1.6" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="20" y1="66" x2="72" y2="66" stroke="var(--text2)"/>
  <rect x="28" y="44" width="12" height="22" stroke="var(--amber)"/>
  <rect x="50" y="18" width="12" height="48" stroke="var(--green)" stroke-width="2.2"/>
</svg>
-/
/-
# Engulfing Gaia — the atom budget for computational AWARENESS

Gaia — the biosphere plus the technosphere it has grown — is the organized agent
that harvests the Sun's energy and turns a fraction of it into computation. The
bare Sun fails the organization conditions A1/A3/A4 (`Awareness/Sun.lean`); Gaia
need not. This module asks the constructive question: **how much compute does it
take to engulf Gaia entirely — to hold nearly every atom of the planet inside an
asymptotically-deterministic, physically-validated simulation?** That total
atom-resolved self-model is what we mean by computational AWARENESS of Gaia.

## The atom budget of Gaia (exact ℚ)

    living biosphere      ~10⁴¹  atoms   (550 Gt C, Bar-On et al. 2018)
    Gaian envelope        ~10⁴⁷  atoms   (ocean + atmosphere + soil + life)
    whole Earth           ~1.3×10⁵⁰ atoms (M⊕ / mean atomic mass ≈ 40 u)

## The cost of an atom-resolved deterministic simulation

A molecular-dynamics step costs `ops/atom/step` operations; integrating the
equations of motion in real time needs a timestep `Δt ≈ 1 fs` (to resolve atomic
vibration), i.e. `1/Δt = 10¹⁵` steps per second of simulated time. So

    real-time compute  =  N × (ops/atom/step) × (steps/s)

    classical MD  :  ops/atom/step ≈ 10⁴   →  N × 10¹⁹  ops/s
    ab-initio/QM  :  ops/atom/step ≈ 10⁷   →  N × 10²²  ops/s

## The honest frontier

    living biosphere, real-time classical :  10⁴¹ × 10¹⁹ = 10⁶⁰  ops/s
    whole Earth,      real-time classical :  1.3×10⁵⁰ × 10¹⁹ = 1.3×10⁶⁹ ops/s
    whole Earth,      real-time quantum   :  1.3×10⁵⁰ × 10²² = 1.3×10⁷² ops/s

Against the Sun's compute ceilings (`SolarComputeSubstrate.lean`):

    Sun radiated (Landauer, cold sink) :  ~1.5×10⁴⁹  ops/s
    Sun rest-energy (Lloyd 2E/πℏ)      :  ~1.08×10⁸¹ ops/s

- The **radiated-power** budget is **insufficient** for real-time atom-resolution
  of even the living biosphere — short by ~11 orders of magnitude (~20 for the
  whole Earth).
- The **rest-energy** budget **clears** whole-Earth real-time simulation, even at
  quantum fidelity, by ~10⁹. **Engulfing Gaia requires harvesting the Sun's mass,
  not just its light** — a Kardashev-II→III program.

One Sun's radiated compute holds ~1.5×10³⁰ atoms under real-time classical
AWARENESS (~100 tonnes of Gaia, atom by atom); covering the living biosphere
needs ~10¹⁰–10¹¹ Suns, or the same slowdown in simulated time.

## Asymptotic determinism

As compute → the Lloyd ceiling, the simulation's timestep → 0 and fidelity →
quantum-exact, so the simulated trajectory converges to the true one. The
asymptote is the classical-deterministic limit; the irreducible floor is quantum
measurement indeterminacy (Heisenberg) — the simulation is *asymptotically*, not
absolutely, deterministic.

## References

- Bar-On, Y. M., Phillips, R. & Milo, R. (2018). "The biomass distribution on
  Earth." *PNAS* **115**(25), 6506–6511.
- Lloyd, S. (2000). "Ultimate physical limits to computation." *Nature* **406**.
- Prša, A. et al. (2016). IAU 2015 Resolution B3. *Astron. J.* **152**, 41.
-/

/- NARRATIVE
This module formalizes the constructive heart of "The Aware Sun, Compiled": how
much compute it takes for Gaia to transduce the Sun's energy into a total,
atom-resolved, deterministic, validated simulation of itself — computational
AWARENESS of nearly every atom of the planet. It stores Gaia's atom budget as
exact ℚ (living biosphere ~10⁴¹ from Bar-On et al. 2018; Gaian envelope ~10⁴⁷;
whole Earth ~1.3×10⁵⁰), a SimRegime structure (atoms × ops/atom/step × steps/s)
whose computeCost is the real-time molecular-dynamics budget, and the
classical/quantum fidelity costs (~10⁴ / ~10⁷ ops/atom/step, 1 fs timestep). It
then proves, against the Sun's ceilings from SolarComputeSubstrate, that the
radiated-power budget (~10⁴⁹ ops/s) is insufficient for real-time atom-resolution
of even the living biosphere (short by ~11 OOM; ~20 for the whole Earth), while
the rest-energy Lloyd budget (~10⁸¹ ops/s) clears whole-Earth real-time
simulation even at quantum fidelity by ~10⁹ — so engulfing Gaia requires
harvesting the Sun's mass, not just its light. It quantifies the per-Sun atom
capacity (~1.5×10³⁰ realtime), the biosphere deficit (~10¹⁰–10¹¹×), the coverage
fraction from today's technosphere (~10⁻⁴⁷) to the Lloyd ceiling (saturating),
and a validation-observable tie-in to A4. Zero sorrys, zero new axioms; all
numeric facts close by norm_num.
-/

/- REFERENCES
PAPER: Bar-On, Phillips & Milo, "The biomass distribution on Earth", PNAS 115, 6506 (2018)
  url: https://www.pnas.org/doi/abs/10.1073/pnas.1711842115
  doi: 10.1073/pnas.1711842115
  cited_by: 2700
  "Census of global biomass: ~550 Gt C across all kingdoms (plants ~450, bacteria ~70). The source of the living-biosphere atom count ~10⁴¹ used here."

PAPER: Lloyd, "Ultimate physical limits to computation", Nature 406, 1047 (2000)
  url: https://arxiv.org/abs/quant-ph/9908043
  doi: 10.1038/35023282
  cited_by: 2300
  "The 2E/(πℏ) rest-energy ops/sec ceiling. Sets the upper budget (~10⁸¹ ops/s for the Sun) that clears whole-Earth real-time atomic simulation."
-/

import PhysProof.Foundations.InformationThermodynamics.SolarComputeSubstrate

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof
namespace InformationThermodynamics

/-! ## Gaia's atom budget (exact ℚ) -/

/-- Living biosphere atom count `~10⁴¹` (550 Gt C, Bar-On et al. 2018; biological
    CHNO matter at ~3.5 atoms per carbon). -/
def livingBiosphere_atoms : ℚ := 10 ^ 41

/-- Gaian envelope atom count `~10⁴⁷` — ocean (~1.4×10²¹ kg) + atmosphere + soil +
    life, the active layer the Gaia hypothesis regulates. -/
def gaianEnvelope_atoms : ℚ := 10 ^ 47

/-- Whole-Earth atom count `~1.3×10⁵⁰` (M⊕ / mean atomic mass ≈ 40 u). -/
def wholeEarth_atoms : ℚ := 13 * 10 ^ 49

/-! ## Cost of an atom-resolved real-time simulation -/

/-- Operations per atom per timestep, classical molecular dynamics `~10⁴`. -/
def opsPerAtomStep_classical : ℚ := 10 ^ 4

/-- Operations per atom per timestep, ab-initio / quantum-accurate `~10⁷`. -/
def opsPerAtomStep_quantum : ℚ := 10 ^ 7

/-- Timesteps per second of simulated time at real-time speed: a 1 fs timestep
    resolves atomic vibration, so `1/Δt = 10¹⁵` steps/s. -/
def stepsPerSec_realtime : ℚ := 10 ^ 15

/-- Operations per atom per wall-second for real-time classical MD: `10⁴ × 10¹⁵ =
    10¹⁹`. -/
def opsPerAtomSec_classical : ℚ := opsPerAtomStep_classical * stepsPerSec_realtime

/-- Operations per atom per wall-second for real-time quantum MD: `10⁷ × 10¹⁵ =
    10²²`. -/
def opsPerAtomSec_quantum : ℚ := opsPerAtomStep_quantum * stepsPerSec_realtime

/-- Current terrestrial technosphere aggregate compute `~10²²` ops/s (all
    datacenters; global EFLOPS-scale, 2025). -/
def technosphere_ops_per_s : ℚ := 10 ^ 22

/-! ## The simulation-regime structure (the three-axis budget law) -/

/-- **A simulation regime.** An atom-resolved deterministic simulation is fixed by
    three axes: how many atoms, at what per-step fidelity, and how fast (timesteps
    advanced per wall-second). The compute cost is their product — the budget law. -/
structure SimRegime where
  /-- Number of atoms under simulation. -/
  atoms : ℚ
  /-- Operations per atom per timestep (fidelity). -/
  opsPerAtomStep : ℚ
  /-- Timesteps advanced per wall-second (speed). -/
  stepsPerSec : ℚ

/-- The compute cost (ops/s) of a regime: `atoms × ops/atom/step × steps/s`. -/
def SimRegime.computeCost (r : SimRegime) : ℚ :=
  r.atoms * r.opsPerAtomStep * r.stepsPerSec

/-- A regime is feasible with an available compute rate `R` when its cost fits. -/
def SimRegime.feasibleWith (r : SimRegime) (R : ℚ) : Prop := r.computeCost ≤ R

/-- Real-time classical MD of the whole Earth. -/
def gaiaRealtimeClassical : SimRegime where
  atoms := wholeEarth_atoms
  opsPerAtomStep := opsPerAtomStep_classical
  stepsPerSec := stepsPerSec_realtime

/-- Real-time quantum-accurate MD of the whole Earth — the asymptote that
    "engulfs Gaia entirely in AWARENESS of nearly every atom." -/
def gaiaRealtimeQuantum : SimRegime where
  atoms := wholeEarth_atoms
  opsPerAtomStep := opsPerAtomStep_quantum
  stepsPerSec := stepsPerSec_realtime

/-- Real-time classical MD of just the living biosphere. -/
def biosphereRealtimeClassical : SimRegime where
  atoms := livingBiosphere_atoms
  opsPerAtomStep := opsPerAtomStep_classical
  stepsPerSec := stepsPerSec_realtime

/-! ## Real-time cost helpers -/

/-- Real-time classical compute to simulate `N` atoms: `N × 10¹⁹` ops/s. -/
def computeForRealtimeClassical (N : ℚ) : ℚ := N * opsPerAtomSec_classical

/-- Max atoms holdable under real-time classical AWARENESS with compute `R`. -/
def maxAtomsRealtimeClassical (R : ℚ) : ℚ := R / opsPerAtomSec_classical

/-! ## The honest frontier — the Sun's radiated budget is insufficient -/

/-- **One Sun's radiated compute cannot atom-resolve the living biosphere in real
    time.** `1.5×10⁴⁹ ops/s` (cold-sink Landauer) is below the `10⁶⁰ ops/s` that
    real-time classical MD of `~10⁴¹` biosphere atoms demands — short by ~11 OOM. -/
theorem sun_radiated_below_biosphere_realtime :
    sunLandauerRate_coldSink_ops_per_s < biosphereRealtimeClassical.computeCost := by
  simp only [sunLandauerRate_coldSink_ops_per_s, biosphereRealtimeClassical,
    SimRegime.computeCost, livingBiosphere_atoms, opsPerAtomStep_classical,
    stepsPerSec_realtime]
  norm_num

/-- **A fortiori, it cannot atom-resolve the whole Earth in real time** — short by
    ~20 orders of magnitude (`1.5×10⁴⁹` vs `1.3×10⁶⁹`). -/
theorem sun_radiated_below_wholeEarth_realtime :
    sunLandauerRate_coldSink_ops_per_s < gaiaRealtimeClassical.computeCost := by
  simp only [sunLandauerRate_coldSink_ops_per_s, gaiaRealtimeClassical,
    SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_classical,
    stepsPerSec_realtime]
  norm_num

/-! ## The rest-energy budget engulfs Gaia -/

/-- **The Sun's rest-energy (Lloyd) budget clears whole-Earth real-time CLASSICAL
    simulation** — `1.3×10⁶⁹ ops/s` sits below `1.08×10⁸¹ ops/s`, margin ~10¹². -/
theorem sun_restEnergy_suffices_wholeEarth_realtime :
    gaiaRealtimeClassical.computeCost < sunLloydRestEnergyCeiling_ops_per_s := by
  simp only [gaiaRealtimeClassical, SimRegime.computeCost, wholeEarth_atoms,
    opsPerAtomStep_classical, stepsPerSec_realtime, sunLloydRestEnergyCeiling_ops_per_s]
  norm_num

/-- **The Sun's rest-energy budget clears whole-Earth real-time QUANTUM-accurate
    simulation** — `1.3×10⁷² ops/s` below `1.08×10⁸¹ ops/s`, margin ~10⁹. This is
    the asymptote: harvesting the Sun's mass-energy engulfs Gaia entirely in
    atom-resolved AWARENESS at ab-initio fidelity. -/
theorem sun_restEnergy_suffices_wholeEarth_quantum :
    gaiaRealtimeQuantum.computeCost < sunLloydRestEnergyCeiling_ops_per_s := by
  simp only [gaiaRealtimeQuantum, SimRegime.computeCost, wholeEarth_atoms,
    opsPerAtomStep_quantum, stepsPerSec_realtime, sunLloydRestEnergyCeiling_ops_per_s]
  norm_num

/-- **Engulfing Gaia requires the mass, not just the light.** The whole-Earth
    quantum regime is infeasible with the radiated budget yet feasible with the
    rest-energy budget — the binding fact of the whole program. -/
theorem engulf_gaia_requires_restEnergy :
    ¬ gaiaRealtimeQuantum.feasibleWith sunLandauerRate_coldSink_ops_per_s ∧
    gaiaRealtimeQuantum.feasibleWith sunLloydRestEnergyCeiling_ops_per_s := by
  constructor
  · simp only [SimRegime.feasibleWith, gaiaRealtimeQuantum, SimRegime.computeCost,
      wholeEarth_atoms, opsPerAtomStep_quantum, stepsPerSec_realtime,
      sunLandauerRate_coldSink_ops_per_s, not_le]
    norm_num
  · simp only [SimRegime.feasibleWith, gaiaRealtimeQuantum, SimRegime.computeCost,
      wholeEarth_atoms, opsPerAtomStep_quantum, stepsPerSec_realtime,
      sunLloydRestEnergyCeiling_ops_per_s]
    norm_num

/-! ## Per-Sun atom capacity and the biosphere deficit -/

/-- **One Sun holds ≥10³⁰ atoms under real-time AWARENESS, but fewer than the
    living biosphere.** `maxAtoms(1.5×10⁴⁹) = 1.5×10³⁰` atoms (~100 tonnes of
    Gaia, atom by atom) — between `10³⁰` and the biosphere's `10⁴¹`. -/
theorem one_sun_atom_capacity :
    10 ^ 30 ≤ maxAtomsRealtimeClassical sunLandauerRate_coldSink_ops_per_s ∧
    maxAtomsRealtimeClassical sunLandauerRate_coldSink_ops_per_s < livingBiosphere_atoms := by
  constructor
  · simp only [maxAtomsRealtimeClassical, sunLandauerRate_coldSink_ops_per_s,
      opsPerAtomSec_classical, opsPerAtomStep_classical, stepsPerSec_realtime]
    norm_num
  · simp only [maxAtomsRealtimeClassical, sunLandauerRate_coldSink_ops_per_s,
      opsPerAtomSec_classical, opsPerAtomStep_classical, stepsPerSec_realtime,
      livingBiosphere_atoms]
    norm_num

/-- **The biosphere real-time deficit is ~10¹⁰–10¹¹ Suns.** Covering the living
    biosphere in real-time classical AWARENESS needs between `10¹⁰` and `10¹¹`
    Suns' worth of radiated compute (equivalently, that slowdown in simulated
    time, or that drop in fidelity). -/
theorem biosphere_realtime_sun_deficit :
    10 ^ 10 * sunLandauerRate_coldSink_ops_per_s < biosphereRealtimeClassical.computeCost ∧
    biosphereRealtimeClassical.computeCost < 10 ^ 11 * sunLandauerRate_coldSink_ops_per_s := by
  constructor <;>
  · simp only [biosphereRealtimeClassical, SimRegime.computeCost, livingBiosphere_atoms,
      opsPerAtomStep_classical, stepsPerSec_realtime, sunLandauerRate_coldSink_ops_per_s]
    norm_num

/-! ## Coverage of Gaia: from the technosphere to the Lloyd asymptote -/

/-- **Today's technosphere covers a negligible fraction of Gaia in real time.**
    `maxAtoms(10²²) = 10³` atoms; against the whole Earth this is below `10⁻⁴⁶`
    coverage — `10⁴⁶ × 10³ < 1.3×10⁵⁰`. AWARENESS of Gaia is, today, ~one
    molecule deep. -/
theorem technosphere_coverage_negligible :
    10 ^ 46 * maxAtomsRealtimeClassical technosphere_ops_per_s < wholeEarth_atoms := by
  simp only [maxAtomsRealtimeClassical, technosphere_ops_per_s, opsPerAtomSec_classical,
    opsPerAtomStep_classical, stepsPerSec_realtime, wholeEarth_atoms]
  norm_num

/-- **The Lloyd budget's real-time atom capacity exceeds the whole Earth.**
    `maxAtoms(1.08×10⁸¹) ≈ 1.08×10⁶² ≥ 1.3×10⁵⁰` atoms — the rest-energy ceiling
    saturates coverage of Gaia (Φ → 1), engulfing the planet. -/
theorem lloyd_budget_engulfs_gaia :
    wholeEarth_atoms ≤ maxAtomsRealtimeClassical sunLloydRestEnergyCeiling_ops_per_s := by
  simp only [maxAtomsRealtimeClassical, sunLloydRestEnergyCeiling_ops_per_s,
    opsPerAtomSec_classical, opsPerAtomStep_classical, stepsPerSec_realtime, wholeEarth_atoms]
  norm_num

/-! ## Validation tie-in (A4): observables per atom -/

/-- Validated classical observables per atom: 3 position + 3 momentum = 6. A
    deterministic simulation is AWARE (not merely a render) only when each atom's
    observables are empirically anchored within ε — the A4 condition, scaled to
    `6 × N` quantities. -/
def observablesPerAtom : ℚ := 6

/-- Total validated observables to engulf the whole Earth: `6 × 1.3×10⁵⁰ =
    7.8×10⁵⁰`. The size of the A4 benchmark a fully AWARE Gaia must satisfy. -/
def wholeEarth_validated_observables : ℚ := observablesPerAtom * wholeEarth_atoms

theorem wholeEarth_observable_count :
    wholeEarth_validated_observables = 78 * 10 ^ 49 := by
  simp only [wholeEarth_validated_observables, observablesPerAtom, wholeEarth_atoms]
  norm_num

/-! ## The raw material budget — mass of computer you must build

The energy budget (§above) says how fast you can compute; the *material* budget
says how much matter you must turn into computer. Two regimes:

  (1) **Light-harvesting hardware** — a Dyson swarm of thin-film collectors that
      intercept `L☉`. Material need = collecting area × areal density.
  (2) **Computronium** — matter operating at the ultimate-laptop limit
      `2c²/(πℏ) ≈ 5.4258 × 10⁵⁰` ops/s per kg (Lloyd 2000), needed to reach the
      atom-resolution targets the radiated-power budget cannot.

The striking, honest result: both are **planetary, not stellar**. "Harvesting the
Sun's mass" (§above) meant operating in the mass-energy (Lloyd) *regime*, not
consuming the star — the matter actually needed is a fraction of a planet. -/

/-- Ultimate-laptop compute rate per kilogram of computronium: `2c²/(πℏ) ≈
    5.4258 × 10⁵⁰` ops/s/kg (Lloyd 2000; the same constant as the 1 kg
    liter-laptop ceiling in `UltimateLaptop.lean`). Operating matter at this limit
    requires near-nuclear energy density (~10⁹ K) — the engineering, not the
    quantity of matter, is the hard part. -/
def ultimateLaptop_ops_per_kg : ℚ := 54258 * 10 ^ 46

/-- Mass of computronium (at the ultimate-laptop limit) to sustain compute rate
    `R`: `R / (2c²/πℏ)`. -/
def computroniumMass_kg (R : ℚ) : ℚ := R / ultimateLaptop_ops_per_kg

/-- Main asteroid-belt mass, `~3 × 10²¹ kg`. -/
def asteroidBeltMass_kg : ℚ := 3 * 10 ^ 21
/-- Mercury's mass, `~3.3 × 10²³ kg`. -/
def mercuryMass_kg : ℚ := 33 * 10 ^ 22
/-- Earth's mass, `~5.97 × 10²⁴ kg`. -/
def earthMass_kg : ℚ := 597 * 10 ^ 22

/-- Area of a sphere at 1 AU (`R = 1.496 × 10¹¹ m`): `4πR² ≈ 2.81 × 10²³ m²` — the
    collecting area a Dyson swarm must span to intercept all of `L☉`. -/
def dysonSwarmArea_m2 : ℚ := 281 * 10 ^ 21

/-- Areal density of a thin-film solar collector, `~1 kg/m²` (a conservative upper
    bracket; statite / graphene films are far lighter). -/
def collectorArealDensity_kg_per_m2 : ℚ := 1

/-- Mass of a full Dyson swarm: area × areal density `≈ 2.81 × 10²³ kg`. -/
def dysonSwarmMass_kg : ℚ := dysonSwarmArea_m2 * collectorArealDensity_kg_per_m2

/-- **A Dyson swarm that captures all of L☉ masses less than Mercury.**
    `2.81 × 10²³ kg < 3.3 × 10²³ kg` — full light-harvesting hardware is one
    dismantled planet's worth of thin film (much less at lower areal density). -/
theorem dyson_swarm_below_mercury :
    dysonSwarmMass_kg < mercuryMass_kg := by
  simp only [dysonSwarmMass_kg, dysonSwarmArea_m2, collectorArealDensity_kg_per_m2,
    mercuryMass_kg]
  norm_num

/-- **Engulfing the whole Earth at quantum fidelity needs ~10²¹ kg of
    computronium.** `computroniumMass(1.3 × 10⁷²) ≈ 2.4 × 10²¹ kg` — between
    `10²¹` and `10²²` kg, operating at the ultimate-laptop limit. -/
theorem gaia_quantum_computronium_bracket :
    10 ^ 21 ≤ computroniumMass_kg gaiaRealtimeQuantum.computeCost ∧
    computroniumMass_kg gaiaRealtimeQuantum.computeCost < 10 ^ 22 := by
  constructor <;>
  · simp only [computroniumMass_kg, ultimateLaptop_ops_per_kg, gaiaRealtimeQuantum,
      SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_quantum, stepsPerSec_realtime]
    norm_num

/-- **That computronium masses less than the asteroid belt.** `~2.4 × 10²¹ kg <
    3 × 10²¹ kg` — the matter to engulf Gaia in real-time quantum AWARENESS is
    sub-asteroid-belt scale. -/
theorem gaia_computronium_below_asteroid_belt :
    computroniumMass_kg gaiaRealtimeQuantum.computeCost < asteroidBeltMass_kg := by
  simp only [computroniumMass_kg, ultimateLaptop_ops_per_kg, gaiaRealtimeQuantum,
    SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_quantum, stepsPerSec_realtime,
    asteroidBeltMass_kg]
  norm_num

/-- **The whole material program is planetary, not stellar.** The Dyson swarm and
    the computronium both mass below the Earth — and the computronium is below
    `10⁻⁸` of the Sun's mass. The matter needed to engulf Gaia is a fraction of a
    planet; the star is the energy source, not the raw material. -/
theorem material_program_is_planetary :
    dysonSwarmMass_kg < earthMass_kg ∧
    computroniumMass_kg gaiaRealtimeQuantum.computeCost < earthMass_kg ∧
    10 ^ 8 * computroniumMass_kg gaiaRealtimeQuantum.computeCost < solarMass_kg := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [dysonSwarmMass_kg, dysonSwarmArea_m2, collectorArealDensity_kg_per_m2,
      earthMass_kg]
    norm_num
  · simp only [computroniumMass_kg, ultimateLaptop_ops_per_kg, gaiaRealtimeQuantum,
      SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_quantum, stepsPerSec_realtime,
      earthMass_kg]
    norm_num
  · simp only [computroniumMass_kg, ultimateLaptop_ops_per_kg, gaiaRealtimeQuantum,
      SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_quantum, stepsPerSec_realtime,
      solarMass_kg]
    norm_num

/-- **The raw material budget, in one theorem.** Full light-harvesting hardware
    masses less than Mercury; the computronium to engulf Gaia at quantum fidelity
    masses less than the asteroid belt; the whole program stays below `10⁻⁸` of
    the Sun's mass. The binding constraint is organizing matter into
    ultimate-density computronium — not the quantity of matter. -/
theorem gaia_material_budget :
    dysonSwarmMass_kg < mercuryMass_kg ∧
    computroniumMass_kg gaiaRealtimeQuantum.computeCost < asteroidBeltMass_kg ∧
    10 ^ 8 * computroniumMass_kg gaiaRealtimeQuantum.computeCost < solarMass_kg :=
  ⟨dyson_swarm_below_mercury, gaia_computronium_below_asteroid_belt,
   material_program_is_planetary.2.2⟩

/-! ## The other three budgets — reversibility, latency, lifetime

Energy (§above) and material (§above) are two of four budget axes. The other two,
plus the reason the energy ceiling has the value it does:

  (1) **Reversibility** — irreversible computing pays `k_B T ln 2` per op
      (power-limited → the Landauer rate); logically-reversible computing pays
      only for erasures (speed-limited → the Lloyd rate). Reversibility is *why*
      the mass-energy ceiling sits ~10³⁰× above the radiated-light ceiling, and
      why it — not the light — is the regime that engulfs Gaia. (Bennett 1973;
      `Foundations/ReversibleComputation.lean`.)
  (2) **Latency** — a region of radius `R` has internal signal delay ≥ `R/c`, so a
      *globally coherent* update happens at most `c/R` times per second. The mind
      is necessarily federated, not instantaneous.
  (3) **Lifetime** — integrate the rate over the Sun's remaining ~5 Gyr. The
      radiated budget, summed over the whole life of the star, cannot buy even one
      second of whole-Earth quantum simulation. -/

/-- Speed of light, `2.998 × 10⁸ m/s`. -/
def speedOfLight_m_per_s : ℚ := 2998 * 10 ^ 5
/-- One astronomical unit, `1.496 × 10¹¹ m`. -/
def oneAU_m : ℚ := 1496 * 10 ^ 8
/-- The Sun's remaining main-sequence lifetime, `~5 Gyr ≈ 1.6 × 10¹⁷ s`. -/
def sunRemainingLifetime_s : ℚ := 16 * 10 ^ 16

/-- Light-crossing time of a region of radius `R`: `R/c`. -/
def lightCrossingTime_s (R : ℚ) : ℚ := R / speedOfLight_m_per_s
/-- Maximum globally-coherent update rate of a region of radius `R`: `c/R`. -/
def maxGlobalUpdateRate_per_s (R : ℚ) : ℚ := speedOfLight_m_per_s / R
/-- Total operations a computer of rate `R` performs over the Sun's life. -/
def lifetimeOps (rate : ℚ) : ℚ := rate * sunRemainingLifetime_s

/-! ### (1) Reversibility -/

/-- **Reversibility buys ≥ 10³⁰× over irreversible computing at the Sun.** Even
    against the coldest-sink irreversible (Landauer) computer, the reversible
    (Lloyd, speed-limited) ceiling is more than `10³⁰` times higher — this gap is
    exactly why the mass-energy regime, not the radiated-light regime, is the one
    that can engulf Gaia (Bennett 1973). -/
theorem reversibility_headroom :
    10 ^ 30 * sunLandauerRate_coldSink_ops_per_s < sunLloydRestEnergyCeiling_ops_per_s := by
  simp only [sunLandauerRate_coldSink_ops_per_s, sunLloydRestEnergyCeiling_ops_per_s]
  norm_num

/-! ### (2) Latency -/

/-- **The Sun's light-crossing time is ~2.3 s.** A thought spanning the solar
    radius cannot update faster than once every couple of seconds. -/
theorem sun_light_crossing_bracket :
    2 ≤ lightCrossingTime_s solarRadius_m ∧ lightCrossingTime_s solarRadius_m ≤ 3 := by
  constructor <;>
  · simp only [lightCrossingTime_s, solarRadius_m, speedOfLight_m_per_s]
    norm_num

/-- **A Dyson swarm at 1 AU has a light-crossing time over 900 s (~17 min).** A
    structure that big cannot host a single globally-synchronized state on human
    timescales. -/
theorem dyson_swarm_latency_exceeds_900s :
    900 < lightCrossingTime_s (2 * oneAU_m) := by
  simp only [lightCrossingTime_s, oneAU_m, speedOfLight_m_per_s]
  norm_num

/-- **A 1 AU-scale mind cannot have a globally-coherent sub-second thought.** The
    maximum global update rate `c/R` at `R = 1 AU` is below once per second — the
    awareness is necessarily federated, not instantaneous. -/
theorem swarm_no_subsecond_global_thought :
    maxGlobalUpdateRate_per_s oneAU_m < 1 := by
  simp only [maxGlobalUpdateRate_per_s, oneAU_m, speedOfLight_m_per_s]
  norm_num

/-! ### (3) Lifetime -/

/-- **The Sun's entire radiated life cannot buy one second of whole-Earth quantum
    simulation.** Summed over ~5 Gyr at the cold-sink Landauer rate, the total is
    `~2.4 × 10⁶⁶` ops — below the `1.3 × 10⁷²` ops a single second of whole-Earth
    quantum simulation demands. "Light is insufficient" holds even integrated over
    the age of the star. -/
theorem radiated_lifetime_below_one_second_of_gaia :
    lifetimeOps sunLandauerRate_coldSink_ops_per_s < gaiaRealtimeQuantum.computeCost := by
  simp only [lifetimeOps, sunLandauerRate_coldSink_ops_per_s, sunRemainingLifetime_s,
    gaiaRealtimeQuantum, SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_quantum,
    stepsPerSec_realtime]
  norm_num

/-- **The other three budgets, in one theorem.** Reversibility opens a ≥10³⁰× gap
    (so the Lloyd regime, not the light, engulfs Gaia); a 1 AU mind cannot think
    globally faster than once per second (latency); and the Sun's whole radiated
    life cannot buy one second of whole-Earth quantum simulation (lifetime). -/
theorem the_other_three_budgets :
    10 ^ 30 * sunLandauerRate_coldSink_ops_per_s < sunLloydRestEnergyCeiling_ops_per_s ∧
    maxGlobalUpdateRate_per_s oneAU_m < 1 ∧
    lifetimeOps sunLandauerRate_coldSink_ops_per_s < gaiaRealtimeQuantum.computeCost :=
  ⟨reversibility_headroom, swarm_no_subsecond_global_thought,
   radiated_lifetime_below_one_second_of_gaia⟩

/-! ## Synthesis -/

/-- **The Gaia-AWARENESS budget, in one theorem.** Real-time atom-resolution of
    Gaia is (1) impossible with the Sun's radiated light — even for the living
    biosphere; (2) possible with the Sun's rest-energy, even at quantum fidelity
    for the whole Earth; and (3) negligibly covered by today's technosphere. The
    program is a climb from light-harvesting to mass-harvesting. -/
theorem gaia_awareness_budget :
    sunLandauerRate_coldSink_ops_per_s < biosphereRealtimeClassical.computeCost ∧
    gaiaRealtimeQuantum.computeCost < sunLloydRestEnergyCeiling_ops_per_s ∧
    wholeEarth_atoms ≤ maxAtomsRealtimeClassical sunLloydRestEnergyCeiling_ops_per_s :=
  ⟨sun_radiated_below_biosphere_realtime,
   sun_restEnergy_suffices_wholeEarth_quantum,
   lloyd_budget_engulfs_gaia⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check gaiaRealtimeQuantum
#check sun_radiated_below_biosphere_realtime
#check sun_restEnergy_suffices_wholeEarth_quantum
#check engulf_gaia_requires_restEnergy
#check one_sun_atom_capacity
#check biosphere_realtime_sun_deficit
#check lloyd_budget_engulfs_gaia
#check gaia_awareness_budget

end InformationThermodynamics
end PhysProof
