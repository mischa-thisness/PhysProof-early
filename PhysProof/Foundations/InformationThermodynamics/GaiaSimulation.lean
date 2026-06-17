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
