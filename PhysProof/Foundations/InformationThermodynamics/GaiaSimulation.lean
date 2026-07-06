/- @dashboard
id: gaia_simulation
label: Engulfing Gaia — the atom budget to simulate the biosphere into AWARENESS
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: solar_compute_substrate, awareness_core
desc: Gaia (the biosphere/technosphere) transduces the Sun's energy into computation. This module bounds the compute to engulf Gaia in an asymptotically-deterministic, physically-validated, atom-resolved simulation — "computational AWARENESS of nearly every atom." Atom budgets: living biosphere ~10⁴¹, Gaian envelope ~10⁴⁷, whole Earth ~1.3×10⁵⁰. Cost model is an explicit SimCostModel parameter (V4): classical MD ~10⁴ ops/atom/step, ab-initio DFT ~10⁷ (polynomial electronic structure — NOT quantum-exact; the true quantum-exact cost has no fixed per-atom figure, marked by a permanent sorry); 1 fs timestep → 10¹⁵ steps/s. Omnibus verdicts robust across every sink × cost-model cell: radiated light insufficient for real-time atom-resolution of even the living biosphere (11–14 OOM short depending on cell), rest-energy Lloyd ceiling sufficient for the whole Earth even at ab-initio fidelity (~10⁹ margin). V4 ERRATUM: the V3.2 reversibility_headroom theorem misattributed the ~10³² radiated-vs-rest-energy gap to reversibility; it is RETIRED and replaced by lloyd_over_coldSink_decomposition — the gap factors as (M☉c²/L☉ ≈ 4.7×10²⁰ s stock-vs-flow) × (~1.6×10¹¹ s⁻¹ reversibility/temperature). All kernel-checked over exact ℚ.
relevance: The constructive core of "The Aware Sun, Compiled" (Papers/aware-sun/): how Gaia turns solar energy into computational self-awareness, and exactly how much compute it takes to bring every atom of the planet under a validated deterministic simulation. Makes A2 (thermodynamic grounding) the BINDING constraint — the energy/compute budget is the whole story — and quantifies the buildout from today's technosphere (~10²² ops/s) through a Dyson swarm to mass-energy computing.
diffRationale: Atom-budget constants + a SimRegime structure (atoms × ops/atom/step × steps/s) with computeCost + the realtime classical/ab-initio cost defs + an explicit SimCostModel catalogue (V4) + maxAtoms + coverage fraction + sufficiency/insufficiency theorems against the Sun's radiated and rest-energy ceilings (from SolarComputeSubstrate) + the corrected stock/flow decomposition (V4) + honest knife-edge brackets + omnibus all-cell verdicts + the buildout milestone thresholds + a validation-observable tie-in. All numeric facts close by norm_num. TWO permanent paper-revision sorrys (quantum_exact_cost_open, a1_selfmodel_regress_unpriced_open; tagged aware-sun/permanent-by-design/DO NOT DISCHARGE), zero new axioms. Imports SolarComputeSubstrate. Domain override information_theory.
ref: Bar-On, Phillips & Milo PNAS 115 (2018) [biomass]; Lloyd Nature 406 (2000); Margolus & Levitin Physica D 120 (1998) [speed limit]; Dyson Science 131 (1960) [swarm]; Fixsen ApJ 707 (2009) [T_CMB]; Pitjeva & Pitjev 2018 [belt mass range]; McDonough & Sun Chem. Geol. 120 (1995) [Earth bulk composition, mean ~40 u]; Prša et al. AJ 152 (2016) [IAU 2015]; MD cost ~10⁴ ops/atom/step (classical), ~10⁷ (ab-initio DFT, not quantum-exact)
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

    classical MD    :  ops/atom/step ≈ 10⁴   →  N × 10¹⁹  ops/s
    ab-initio DFT   :  ops/atom/step ≈ 10⁷   →  N × 10²²  ops/s
      (V4: NOT quantum-exact — that cost is exponential in entanglement and
       has no fixed per-atom figure; see `quantum_exact_cost_open`)

## The honest frontier

    living biosphere, real-time classical  :  10⁴¹ × 10¹⁹ = 10⁶⁰  ops/s
    whole Earth,      real-time classical  :  1.3×10⁵⁰ × 10¹⁹ = 1.3×10⁶⁹ ops/s
    whole Earth,      real-time ab-initio  :  1.3×10⁵⁰ × 10²² = 1.3×10⁷² ops/s

Against the Sun's compute ceilings (`SolarComputeSubstrate.lean`):

    Sun radiated (Landauer, cold sink) :  ~1.5×10⁴⁹  ops/s
    Sun rest-energy (Lloyd 2E/πℏ)      :  ~1.08×10⁸¹ ops/s

- The **radiated-power** budget is **insufficient** for real-time atom-resolution
  of even the living biosphere — short by ~11 orders of magnitude (~20 for the
  whole Earth).
- The **rest-energy** budget **clears** whole-Earth real-time simulation, even at
  ab-initio fidelity, by ~10⁹. **Engulfing Gaia requires harvesting the Sun's
  mass, not just its light** — a Kardashev-II→III program. (V4: both verdicts
  are proved robust across every sink × cost-model cell —
  `light_insufficient_all_models`, `mass_sufficient_all_models`.)

One Sun's radiated compute holds ~1.5×10³⁰ atoms under real-time classical
AWARENESS (~100 tonnes of Gaia, atom by atom); covering the living biosphere
needs ~10¹⁰–10¹¹ Suns, or the same slowdown in simulated time.

## Asymptotic determinism (V4-qualified)

As compute grows toward the Lloyd ceiling, the affordable timestep shrinks and
the affordable fidelity climbs the COSTED ladder (classical MD → ab-initio
DFT). The V3.2 phrasing "fidelity → quantum-exact" overreached: quantum-exact
cost is exponential in entanglement and is NOT reachable by scaling a fixed
per-atom budget (`quantum_exact_cost_open`). The irreducible floors are quantum
measurement indeterminacy (Heisenberg) and the no-cloning theorem — the
simulation is *asymptotically*, never absolutely, deterministic, and its
asymptote is the best COSTED fidelity, not quantum exactness.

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
whose computeCost is the real-time molecular-dynamics budget, and — since V4 —
an explicit SimCostModel catalogue (classical MD ~10⁴ ops/atom/step; ab-initio
DFT ~10⁷, honestly relabeled from V3.2's "quantum": DFT is polynomial electronic
structure, and quantum-exact cost is exponential in entanglement with no fixed
per-atom figure, marked by the permanent sorry quantum_exact_cost_open). It
proves, against the Sun's ceilings from SolarComputeSubstrate, that the
radiated-power budget is insufficient for real-time atom-resolution of even the
living biosphere and the rest-energy Lloyd budget clears whole-Earth real-time
simulation at ab-initio fidelity — with both verdicts proved ROBUST across every
sink × cost-model cell (light_insufficient_all_models,
mass_sufficient_all_models). V4 also carries the corrected §8.1: the V3.2
reversibility_headroom theorem, which attributed the ~10³² radiated-vs-rest-
energy gap entirely to reversibility, is retired and replaced by
lloyd_over_coldSink_decomposition — the gap factors as the stock/flow horizon
M☉c²/L☉ ≈ 4.7×10²⁰ s times the genuine reversibility/temperature factor
~1.6×10¹¹ s⁻¹, so reversibility is the smaller factor
(reversibility_is_the_smaller_factor). Knife-edges were rebuilt honestly: the
swarm-vs-Mercury comparison now exhibits its 1.17/1.2 kg/m² flip point, the
asteroid-belt claim is withdrawn (literature straddles it) in favour of a
same-scale bracket plus a robust 3-OOM below-Earth bound, and the one-Sun atom
capacity is a two-sided [10³⁰, 2×10³⁰] bracket. The A1 self-model regress is
surfaced as an explicit selfModelCompression = 1 constant plus the permanent
sorry a1_selfmodel_regress_unpriced_open. Status: zero new axioms; two
paper-revision permanent sorrys (tagged aware-sun, permanent-by-design, DO NOT
DISCHARGE); all numeric facts close by norm_num.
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

/-- Living biosphere atom count `~10⁴¹` (550 Gt C, Bar-On et al. 2018). The
    "~3.5 atoms per carbon" multiplier is CHON biomass stoichiometry: dry
    biomass is roughly CH₁.₈O₀.₅N₀.₂ (Roels' composition), ≈ 3.5 atoms per C;
    550 Gt C / 12 u × 3.5 ≈ 10⁴¹. Order-of-magnitude estimate, stated as such. -/
def livingBiosphere_atoms : ℚ := 10 ^ 41

/-- Gaian envelope atom count `~10⁴⁷` — ocean (~1.4×10²¹ kg) + atmosphere + soil +
    life, the active layer the Gaia hypothesis regulates. Placed in the atom
    ladder by `gaia_atom_ladder` (V4 — previously defined but unused). -/
def gaianEnvelope_atoms : ℚ := 10 ^ 47

/-- Whole-Earth atom count `~1.3×10⁵⁰`: M⊕ = 5.97×10²⁴ kg over a mean atomic
    mass ≈ 40 u from Earth bulk composition (O/Mg/Si/Fe dominate; McDonough &
    Sun 1995) — Fe-heavy core pulls the mean above silicate ~21 u. OOM estimate. -/
def wholeEarth_atoms : ℚ := 13 * 10 ^ 49

/-- **The atom ladder (V4).** Biosphere ⊂ Gaian envelope ⊂ whole Earth, each
    step 3–6 OOM — the three regimes the buildout roadmap climbs. Gives
    `gaianEnvelope_atoms` its consumer (it was defined-but-unused in V3.2). -/
theorem gaia_atom_ladder :
    livingBiosphere_atoms < gaianEnvelope_atoms ∧
    gaianEnvelope_atoms < wholeEarth_atoms := by
  constructor <;>
  · simp only [livingBiosphere_atoms, gaianEnvelope_atoms, wholeEarth_atoms]
    norm_num

/-! ## Cost of an atom-resolved real-time simulation -/

/-- Operations per atom per timestep, classical molecular dynamics `~10⁴`. -/
def opsPerAtomStep_classical : ℚ := 10 ^ 4

/-- Operations per atom per timestep, **ab-initio DFT** `~10⁷` (Jia et al. 2020
    machine-learning-DFT scale). **V4 relabel (was "quantum-accurate"):** DFT is
    polynomial-cost electronic structure, NOT quantum-exact simulation — the
    true quantum-exact cost is exponential in entanglement and admits no fixed
    per-atom figure (`quantum_exact_cost_open`, permanent sorry below). -/
def opsPerAtomStep_abInitio : ℚ := 10 ^ 7

/-- Timesteps per second of simulated time at real-time speed: a 1 fs timestep
    resolves atomic vibration, so `1/Δt = 10¹⁵` steps/s. -/
def stepsPerSec_realtime : ℚ := 10 ^ 15

/-- Operations per atom per wall-second for real-time classical MD: `10⁴ × 10¹⁵ =
    10¹⁹`. -/
def opsPerAtomSec_classical : ℚ := opsPerAtomStep_classical * stepsPerSec_realtime

/-- Operations per atom per wall-second for real-time ab-initio-DFT MD:
    `10⁷ × 10¹⁵ = 10²²`. -/
def opsPerAtomSec_abInitio : ℚ := opsPerAtomStep_abInitio * stepsPerSec_realtime

/-! ## The cost-model catalogue (V4)

The V3.2 cost model was a smuggled assumption; V4 makes it an explicit
parameter. Verdict theorems are stated per instance, and the load-bearing
results are the omnibus `light_insufficient_all_models` /
`mass_sufficient_all_models` — the invariants that survive EVERY cell of the
sink × cost-model matrix. -/

/-- An explicit simulation cost model: per-atom-step fidelity cost × stepping
    rate, with an honest name. `cost N = N × opsPerAtomStep × stepsPerSec`. -/
structure SimCostModel where
  /-- Honest description of the fidelity class. -/
  name : String
  /-- Operations per atom per timestep. -/
  opsPerAtomStep : ℚ
  /-- Timesteps per wall-second. -/
  stepsPerSec : ℚ

/-- Classical molecular dynamics (force-field class), real-time 1 fs. -/
def classicalMD : SimCostModel :=
  ⟨"classical MD (force fields), 1 fs real-time", opsPerAtomStep_classical,
    stepsPerSec_realtime⟩

/-- Ab-initio DFT (polynomial electronic structure — NOT quantum-exact),
    real-time 1 fs. -/
def abInitioDFT : SimCostModel :=
  ⟨"ab-initio DFT (polynomial; NOT quantum-exact), 1 fs real-time",
    opsPerAtomStep_abInitio, stepsPerSec_realtime⟩

/-- The compute cost (ops/s) of holding `atoms` under model `m` in real time. -/
def SimCostModel.cost (m : SimCostModel) (atoms : ℚ) : ℚ :=
  atoms * m.opsPerAtomStep * m.stepsPerSec

/-- **Self-model compression (V4, the A1-regress dial).** The factor by which a
    validated coarse-grained self-model reduces the atom count the simulator
    must resolve OF ITSELF. At `1` (the value used throughout this module) the
    regress is UNPRICED: the atom bookkeeping counts Gaia's atoms but not the
    simulator's own, and a complete self-simulation at compression 1 would be
    a non-terminating regress. Any finite closure needs `> 1`. Kept as an
    explicit named constant so the assumption is visible, not smuggled — see
    `a1_selfmodel_regress_unpriced_open`. -/
def selfModelCompression : ℚ := 1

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

/-- Real-time ab-initio-DFT MD of the whole Earth — the highest-fidelity
    COSTED regime (V4 relabel: was "quantum-accurate"; DFT is not
    quantum-exact, and quantum-exact has no fixed per-atom cost — see
    `quantum_exact_cost_open`). -/
def gaiaRealtimeAbInitio : SimRegime where
  atoms := wholeEarth_atoms
  opsPerAtomStep := opsPerAtomStep_abInitio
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

/-- **The Sun's rest-energy budget clears whole-Earth real-time ab-initio-DFT
    simulation** — `1.3×10⁷² ops/s` below `1.08×10⁸¹ ops/s`, margin ~10⁹.
    Harvesting the Sun's mass-energy engulfs Gaia in atom-resolved AWARENESS
    at the highest costed fidelity (V4: ab-initio DFT, not "quantum"). -/
theorem sun_restEnergy_suffices_wholeEarth_abInitio :
    gaiaRealtimeAbInitio.computeCost < sunLloydRestEnergyCeiling_ops_per_s := by
  simp only [gaiaRealtimeAbInitio, SimRegime.computeCost, wholeEarth_atoms,
    opsPerAtomStep_abInitio, stepsPerSec_realtime, sunLloydRestEnergyCeiling_ops_per_s]
  norm_num

/-- **Engulfing Gaia requires the mass, not just the light.** The whole-Earth
    ab-initio regime is infeasible with the radiated budget (even at the
    generous cold-sink rate) yet feasible with the rest-energy budget — the
    binding fact of the whole program. -/
theorem engulf_gaia_requires_restEnergy :
    ¬ gaiaRealtimeAbInitio.feasibleWith sunLandauerRate_coldSink_ops_per_s ∧
    gaiaRealtimeAbInitio.feasibleWith sunLloydRestEnergyCeiling_ops_per_s := by
  constructor
  · simp only [SimRegime.feasibleWith, gaiaRealtimeAbInitio, SimRegime.computeCost,
      wholeEarth_atoms, opsPerAtomStep_abInitio, stepsPerSec_realtime,
      sunLandauerRate_coldSink_ops_per_s, not_le]
    norm_num
  · simp only [SimRegime.feasibleWith, gaiaRealtimeAbInitio, SimRegime.computeCost,
      wholeEarth_atoms, opsPerAtomStep_abInitio, stepsPerSec_realtime,
      sunLloydRestEnergyCeiling_ops_per_s]
    norm_num

/-! ## Per-Sun atom capacity and the biosphere deficit -/

/-- **One Sun's real-time atom capacity is exactly bracketed:**
    `maxAtoms(1.5×10⁴⁹) = 1.5×10³⁰ ∈ [10³⁰, 2×10³⁰]` atoms (~100 tonnes of
    Gaia, atom by atom) — and far below the biosphere's `10⁴¹` (11 OOM).
    **V4 restatement:** the V3.2 form asserted only the one-sided `10³⁰ ≤`
    with 0.18 OOM of headroom, reading as a robust bound when it was a
    near-exact value; the two-sided bracket states what is actually true. -/
theorem one_sun_atom_capacity :
    (10 ^ 30 ≤ maxAtomsRealtimeClassical sunLandauerRate_coldSink_ops_per_s ∧
      maxAtomsRealtimeClassical sunLandauerRate_coldSink_ops_per_s ≤ 2 * 10 ^ 30) ∧
    maxAtomsRealtimeClassical sunLandauerRate_coldSink_ops_per_s < livingBiosphere_atoms := by
  refine ⟨⟨?_, ?_⟩, ?_⟩ <;>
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

/-- Ultimate-laptop compute rate per kilogram of computronium:
    `5.4258 × 10⁵⁰` ops/s/kg — **Lloyd's printed Nature 406 value**, kept
    verbatim (the same constant as the 1 kg liter-laptop ceiling in
    `UltimateLaptop.lean`; the SI-2019 exact `2c²/(πℏ) = 4c²/h` is
    `5.42557×10⁵⁰`, `2.3×10⁴⁶` below — see
    `Validation/UltimateLaptopTest.lean` `lloyd_printed_si_gap_in_band`
    and the s708 co-locks). Operating matter at this limit
    requires near-nuclear energy density (~10⁹ K) — the engineering, not the
    quantity of matter, is the hard part. -/
def ultimateLaptop_ops_per_kg : ℚ := 54258 * 10 ^ 46

/-- Mass of computronium (at the ultimate-laptop limit) to sustain compute rate
    `R`: `R / (2c²/πℏ)`. -/
def computroniumMass_kg (R : ℚ) : ℚ := R / ultimateLaptop_ops_per_kg

/-- Main asteroid-belt mass, `~3 × 10²¹ kg`. **V4 honesty note:** the
    literature range is ~2.4×10²¹ (Pitjeva & Pitjev 2018, from planetary
    ephemerides) to ~3.2×10²¹ kg — a range that STRADDLES the Gaia
    computronium figure (~2.4×10²¹ kg). The V3.2 theorem
    `gaia_computronium_below_asteroid_belt` (25% margin against the upper
    edge) is therefore WITHDRAWN; the honest statement is the same-scale
    bracket `computronium_near_belt_scale` + the robust
    `computronium_below_earth_mass`. -/
def asteroidBeltMass_kg : ℚ := 3 * 10 ^ 21
/-- Mercury's mass, `~3.3 × 10²³ kg`. -/
def mercuryMass_kg : ℚ := 33 * 10 ^ 22
/-- Earth's mass, `~5.97 × 10²⁴ kg`. -/
def earthMass_kg : ℚ := 597 * 10 ^ 22

/-- Area of a sphere at 1 AU (`R = 1.496 × 10¹¹ m`): `4πR² ≈ 2.81 × 10²³ m²` — the
    collecting area a Dyson swarm must span to intercept all of `L☉`. -/
def dysonSwarmArea_m2 : ℚ := 281 * 10 ^ 21

/-- Areal density of a thin-film solar collector, `~1 kg/m²` (a conservative
    upper bracket; statite / graphene films are ~0.01 kg/m² or lighter).
    **V4 note:** at exactly 1 kg/m² the swarm-vs-Mercury comparison is a 17%
    knife-edge, so the point claim is DEMOTED to the density-parametric
    `dyson_swarm_mercury_flip_point` — which exhibits the flip. -/
def collectorArealDensity_kg_per_m2 : ℚ := 1

/-- Mass of a full Dyson swarm at areal density `d` kg/m²: area × `d`. -/
def dysonSwarmMass_at (d : ℚ) : ℚ := dysonSwarmArea_m2 * d

/-- Mass of a full Dyson swarm at the 1 kg/m² bracket `≈ 2.81 × 10²³ kg`. -/
def dysonSwarmMass_kg : ℚ := dysonSwarmArea_m2 * collectorArealDensity_kg_per_m2

/-- **The swarm-vs-Mercury comparison, with its flip point EXHIBITED (V4).**
    Below areal density 1.17 kg/m² the full swarm masses less than Mercury;
    at 1.2 kg/m² and above it masses more. The V3.2 point theorem (density
    exactly 1, margin 17%) presented a knife-edge as a robust fact; this
    two-sided form is what the arithmetic actually supports. -/
theorem dyson_swarm_mercury_flip_point :
    (∀ d : ℚ, 0 ≤ d → d ≤ 117 / 100 → dysonSwarmMass_at d < mercuryMass_kg) ∧
    (∀ d : ℚ, 12 / 10 ≤ d → mercuryMass_kg < dysonSwarmMass_at d) := by
  constructor
  · intro d _h0 h117
    simp only [dysonSwarmMass_at, dysonSwarmArea_m2, mercuryMass_kg]
    linarith
  · intro d h12
    simp only [dysonSwarmMass_at, dysonSwarmArea_m2, mercuryMass_kg]
    linarith

/-- **At statite-class film density (0.01 kg/m²) the swarm is 2 OOM below
    Mercury** — the robust version of the swarm-mass claim. -/
theorem dyson_swarm_below_mercury_at_statite_density :
    100 * dysonSwarmMass_at (1 / 100) < mercuryMass_kg := by
  simp only [dysonSwarmMass_at, dysonSwarmArea_m2, mercuryMass_kg]
  norm_num

/-- **Engulfing the whole Earth at ab-initio fidelity needs ~10²¹ kg of
    computronium.** `computroniumMass(1.3 × 10⁷²) ≈ 2.4 × 10²¹ kg` — between
    `10²¹` and `10²²` kg, operating at the ultimate-laptop limit. (V4 relabel
    of `gaia_quantum_computronium_bracket`; already an honest OOM bracket.) -/
theorem gaia_abInitio_computronium_bracket :
    10 ^ 21 ≤ computroniumMass_kg gaiaRealtimeAbInitio.computeCost ∧
    computroniumMass_kg gaiaRealtimeAbInitio.computeCost < 10 ^ 22 := by
  constructor <;>
  · simp only [computroniumMass_kg, ultimateLaptop_ops_per_kg, gaiaRealtimeAbInitio,
      SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_abInitio, stepsPerSec_realtime]
    norm_num

/-- **The computronium is asteroid-belt–SCALE (not provably below the belt).**
    V4 replacement for the withdrawn `gaia_computronium_below_asteroid_belt`:
    the belt-mass literature (2.4–3.2 × 10²¹ kg) straddles the ~2.4 × 10²¹ kg
    figure, so the honest kernel-checked statement is the same-order bracket
    `belt/2 < computronium < 2 × belt`, with the robust mass comparison
    carried by `computronium_below_earth_mass`. -/
theorem computronium_near_belt_scale :
    asteroidBeltMass_kg / 2 < computroniumMass_kg gaiaRealtimeAbInitio.computeCost ∧
    computroniumMass_kg gaiaRealtimeAbInitio.computeCost < 2 * asteroidBeltMass_kg := by
  constructor <;>
  · simp only [computroniumMass_kg, ultimateLaptop_ops_per_kg, gaiaRealtimeAbInitio,
      SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_abInitio, stepsPerSec_realtime,
      asteroidBeltMass_kg]
    norm_num

/-- **The computronium masses 3+ OOM below the Earth** — the robust direction
    of the material claim (2.4 × 10²¹ vs 5.97 × 10²⁴ kg). -/
theorem computronium_below_earth_mass :
    10 ^ 3 * computroniumMass_kg gaiaRealtimeAbInitio.computeCost < earthMass_kg := by
  simp only [computroniumMass_kg, ultimateLaptop_ops_per_kg, gaiaRealtimeAbInitio,
    SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_abInitio, stepsPerSec_realtime,
    earthMass_kg]
  norm_num

/-- **The whole material program is planetary, not stellar.** The Dyson swarm
    (1 kg/m² bracket) and the computronium both mass below the Earth — and the
    computronium is below `10⁻⁸` of the Sun's mass. The matter needed to
    engulf Gaia is a fraction of a planet; the star is the energy source, not
    the raw material. -/
theorem material_program_is_planetary :
    dysonSwarmMass_kg < earthMass_kg ∧
    computroniumMass_kg gaiaRealtimeAbInitio.computeCost < earthMass_kg ∧
    10 ^ 8 * computroniumMass_kg gaiaRealtimeAbInitio.computeCost < solarMass_kg := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [dysonSwarmMass_kg, dysonSwarmArea_m2, collectorArealDensity_kg_per_m2,
      earthMass_kg]
    norm_num
  · simp only [computroniumMass_kg, ultimateLaptop_ops_per_kg, gaiaRealtimeAbInitio,
      SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_abInitio, stepsPerSec_realtime,
      earthMass_kg]
    norm_num
  · simp only [computroniumMass_kg, ultimateLaptop_ops_per_kg, gaiaRealtimeAbInitio,
      SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_abInitio, stepsPerSec_realtime,
      solarMass_kg]
    norm_num

/-- **The raw material budget, in one theorem (V4 restatement).** Light-
    harvesting hardware stays below Mercury for every areal density up to the
    1.17 kg/m² flip point; the computronium to engulf Gaia at ab-initio
    fidelity is asteroid-belt–scale and 3 OOM below the Earth; the whole
    program stays below `10⁻⁸` of the Sun's mass. (V3.2's belt conjunct is
    withdrawn — see `asteroidBeltMass_kg` and `computronium_near_belt_scale`.) -/
theorem gaia_material_budget :
    (∀ d : ℚ, 0 ≤ d → d ≤ 117 / 100 → dysonSwarmMass_at d < mercuryMass_kg) ∧
    computroniumMass_kg gaiaRealtimeAbInitio.computeCost < earthMass_kg ∧
    10 ^ 8 * computroniumMass_kg gaiaRealtimeAbInitio.computeCost < solarMass_kg :=
  ⟨dyson_swarm_mercury_flip_point.1, material_program_is_planetary.2.1,
   material_program_is_planetary.2.2⟩

/-! ## The other three budgets — the corrected decomposition, latency, lifetime

Energy (§above) and material (§above) are two of four budget axes. The other
two, plus the CORRECTED account of why the energy ceilings differ:

  (1) **The stock/flow decomposition (V4 ERRATUM).** V3.2's
      `reversibility_headroom` attributed the ~10³² gap between the cold-sink
      Landauer rate and the Lloyd rest-energy rate entirely to reversibility.
      That was WRONG. The two ceilings are fed by different RESOURCES: the
      Landauer rate by one second of radiated *power* (`L☉`), the Lloyd rate
      by the entire rest-energy *stock* (`M☉c²`). The gap factors as
      (M☉c²/L☉ ≈ 4.7 × 10²⁰ s, the stock-vs-flow horizon —
      `restEnergy_is_radiated_over_1e20_seconds`) × (≈ 1.6 × 10¹¹ s⁻¹, the
      genuine reversibility/temperature factor `2 k_B T_CMB ln 2/(πℏ)`:
      Margolus–Levitin ops per joule over Landauer erasures per joule).
      Reversibility is the SMALLER factor. (Bennett 1973; Margolus & Levitin
      1998; `lloyd_over_coldSink_decomposition` below.)
  (2) **Latency** — a region of radius `R` has internal signal delay ≥ `R/c`, so a
      *globally coherent* update happens at most `c/R` times per second. The mind
      is necessarily federated, not instantaneous.
  (3) **Lifetime** — integrate the rate over the Sun's remaining ~5 Gyr. The
      radiated budget, summed over the whole life of the star, cannot buy even one
      second of whole-Earth ab-initio simulation. -/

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

/-! ### (1) The stock/flow decomposition (V4 — replaces `reversibility_headroom`) -/

/-- The stock-vs-flow horizon `M☉c²/L☉`, bracketed `[4.6, 4.7] × 10²⁰ s`
    (≈ 15 trillion years). Sourced from IAU 2015 `M☉`, `L☉` + exact `c`;
    the bracket theorem is `restEnergy_is_radiated_over_1e20_seconds`
    (SolarComputeSubstrate.lean). -/
def massEnergyToRadiatedTime_s : PhysicalBracket :=
  ⟨46 * 10 ^ 19, 47 * 10 ^ 19,
    "M☉c²/L☉ from IAU 2015 M☉ and L☉, c exact (SI)", by norm_num⟩

/-- The genuine reversibility/temperature factor at the CMB sink:
    `(2 k_B T_CMB ln 2)/(π ℏ) ≈ 1.57 × 10¹¹ s⁻¹` — Margolus–Levitin ops per
    joule over Landauer erasures per joule. Bracketed `[10¹¹, 2 × 10¹¹]`. -/
def reversibilityTempFactor_CMB_per_s : PhysicalBracket :=
  ⟨10 ^ 11, 2 * 10 ^ 11,
    "2 k_B T_CMB ln2 / (π ℏ); Margolus & Levitin 1998, Landauer 1961, Fixsen 2009 T_CMB",
    by norm_num⟩

/-- **The corrected §8.1 (V4 ERRATUM).** The gap between the cold-sink
    Landauer rate and the Lloyd rest-energy rate factors as
    (stock/flow horizon) × (reversibility/temperature): the product bracket
    `[4.6 × 10³¹, 9.4 × 10³¹]` encloses the true ratio ≈ 7.2 × 10³¹.
    Reversibility contributes only ~10¹¹ of it; the dominant ~10²⁰ is that
    the two ceilings are fed by different resources (one second of radiated
    power vs the whole rest-energy stock). V3.2's `reversibility_headroom`
    (`10³⁰ × coldSink < lloyd`, attributed wholly to reversibility) is
    RETIRED by this theorem. -/
theorem lloyd_over_coldSink_decomposition :
    massEnergyToRadiatedTime_s.lo * reversibilityTempFactor_CMB_per_s.lo
        * sunLandauerRate_coldSink_ops_per_s ≤ sunLloydRestEnergyCeiling_ops_per_s ∧
    sunLloydRestEnergyCeiling_ops_per_s ≤
      massEnergyToRadiatedTime_s.hi * reversibilityTempFactor_CMB_per_s.hi
        * sunLandauerRate_coldSink_ops_per_s := by
  constructor <;>
  · simp only [massEnergyToRadiatedTime_s, reversibilityTempFactor_CMB_per_s,
      sunLandauerRate_coldSink_ops_per_s, sunLloydRestEnergyCeiling_ops_per_s]
    norm_num

/-- **Reversibility is the smaller factor — the retraction, in the type.**
    The reversibility/temperature bracket tops out below `10¹²`, while the
    stock/flow horizon alone exceeds `10²⁰`: attributing the ~10³² gap to
    reversibility misassigned nine-plus orders of magnitude. -/
theorem reversibility_is_the_smaller_factor :
    reversibilityTempFactor_CMB_per_s.hi < 10 ^ 12 ∧
    10 ^ 20 < massEnergyToRadiatedTime_s.hi := by
  constructor <;>
  · simp only [reversibilityTempFactor_CMB_per_s, massEnergyToRadiatedTime_s]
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

/-- **The Sun's entire radiated life cannot buy one second of whole-Earth
    ab-initio simulation.** Summed over ~5 Gyr at the cold-sink Landauer rate,
    the total is `~2.4 × 10⁶⁶` ops — below the `1.3 × 10⁷²` ops a single second
    of whole-Earth ab-initio simulation demands. "Light is insufficient" holds
    even integrated over the age of the star. -/
theorem radiated_lifetime_below_one_second_of_gaia :
    lifetimeOps sunLandauerRate_coldSink_ops_per_s < gaiaRealtimeAbInitio.computeCost := by
  simp only [lifetimeOps, sunLandauerRate_coldSink_ops_per_s, sunRemainingLifetime_s,
    gaiaRealtimeAbInitio, SimRegime.computeCost, wholeEarth_atoms, opsPerAtomStep_abInitio,
    stepsPerSec_realtime]
  norm_num

/-- **The other three budgets, in one theorem (V4 restatement).** The
    radiated-vs-rest-energy gap factors as stock/flow × reversibility (the
    corrected decomposition — reversibility is the smaller factor); a 1 AU
    mind cannot think globally faster than once per second (latency); and the
    Sun's whole radiated life cannot buy one second of whole-Earth ab-initio
    simulation (lifetime). -/
theorem the_other_three_budgets :
    (massEnergyToRadiatedTime_s.lo * reversibilityTempFactor_CMB_per_s.lo
        * sunLandauerRate_coldSink_ops_per_s ≤ sunLloydRestEnergyCeiling_ops_per_s) ∧
    maxGlobalUpdateRate_per_s oneAU_m < 1 ∧
    lifetimeOps sunLandauerRate_coldSink_ops_per_s < gaiaRealtimeAbInitio.computeCost :=
  ⟨lloyd_over_coldSink_decomposition.1, swarm_no_subsecond_global_thought,
   radiated_lifetime_below_one_second_of_gaia⟩

/-! ## The verdict matrix (V4): omnibus invariants across every sink × cost cell

The V3.2 "11–20 OOM" headline silently depended on which sink and which cost
model a theorem happened to pick. The load-bearing V4 results are the two
invariants that survive EVERY cell of the (photospheric | cold-CMB) ×
(classicalMD | abInitioDFT) matrix. -/

/-- **Radiated light is insufficient in EVERY cell.** Even the most generous
    sink (cold CMB) with the cheapest cost model (classical MD) falls short of
    real-time atom-resolution of just the living biosphere — and a fortiori
    every other cell fails. The per-cell shortfalls span 11–14 OOM. -/
theorem light_insufficient_all_models :
    sunLandauerRate_coldSink_ops_per_s < classicalMD.cost livingBiosphere_atoms ∧
    sunLandauerRate_coldSink_ops_per_s < abInitioDFT.cost livingBiosphere_atoms ∧
    sunLandauerRate_ops_per_s < classicalMD.cost livingBiosphere_atoms ∧
    sunLandauerRate_ops_per_s < abInitioDFT.cost livingBiosphere_atoms := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
  · simp only [classicalMD, abInitioDFT, SimCostModel.cost, livingBiosphere_atoms,
      opsPerAtomStep_classical, opsPerAtomStep_abInitio, stepsPerSec_realtime,
      sunLandauerRate_coldSink_ops_per_s, sunLandauerRate_ops_per_s]
    norm_num

/-- **The rest-energy budget is sufficient in EVERY costed cell** — the whole
    Earth clears the Lloyd ceiling under both cost models (margins 10⁹–10¹²).
    Together with `light_insufficient_all_models`, this is the paper's honest
    verdict: the conclusion does not depend on the sink or cost-model choice. -/
theorem mass_sufficient_all_models :
    classicalMD.cost wholeEarth_atoms < sunLloydRestEnergyCeiling_ops_per_s ∧
    abInitioDFT.cost wholeEarth_atoms < sunLloydRestEnergyCeiling_ops_per_s := by
  constructor <;>
  · simp only [classicalMD, abInitioDFT, SimCostModel.cost, wholeEarth_atoms,
      opsPerAtomStep_classical, opsPerAtomStep_abInitio, stepsPerSec_realtime,
      sunLloydRestEnergyCeiling_ops_per_s]
    norm_num

/-! ## Permanent honest gaps (V4 — paper-revision admissions)

Two admissions land with the V4 paper revision, in the `Sun.lean` /
`ChiangTest.lean` permanent-sorry idiom: the literal Props are provable with
degenerate witnesses (named in each docstring); the sorrys are symbolic
markers for questions the typed vocabulary cannot express. -/

/-- **Quantum-exact simulation has no fixed per-atom cost. PERMANENT honest-gap
    sorry.**

    The shape: is there an honest `SimCostModel` beyond the two costed ones?
    The REAL question this marks: quantum-exact simulation of `N` atoms costs
    exponentially in entanglement entropy, so NO `SimCostModel` (whose `cost`
    is linear in atoms at fixed ops/atom/step) can represent it — the V3.2
    "quantum" label on the 10⁷ figure was a category error, corrected by the
    V4 relabel to ab-initio DFT.

    CANDOR: the literal Prop closes with the degenerate witness
    `⟨"x", 0, 0⟩`. The typed vocabulary cannot express "exponential in
    entanglement"; the question lives in this prose and paper §6.1. The
    `sorry` is its symbolic permanent marker.

    DO NOT DISCHARGE — this sorry marks the fidelity boundary, not a TODO. -/
theorem quantum_exact_cost_open :
    ∃ m : SimCostModel, m.name ≠ classicalMD.name ∧ m.name ≠ abInitioDFT.name := by
  sorry
  -- HONEST_OPEN_GAP (aware-sun V4, quantum-exact cost). Permanent sorry. Do not discharge.
  -- No fixed ops/atom/step exists for quantum-exact simulation (exponential in
  -- entanglement); SimCostModel's linear cost law cannot carry it.
  -- NOTE: literal Prop provable with a degenerate witness; the sorry is symbolic.

/-- **The A1 self-model regress is unpriced. PERMANENT honest-gap sorry.**

    The shape: does a compression factor `> 1` exist? The REAL question this
    marks: the atom bookkeeping throughout this module counts Gaia's atoms but
    NOT the simulator's own atoms. A complete self-simulation at
    `selfModelCompression = 1` (the value used everywhere here) is a
    non-terminating regress; termination requires a validated coarse-grained
    self-model with compression `> 1`, which no theorem in this module prices.

    CANDOR: the literal Prop closes with `⟨2, by norm_num⟩`. The typed
    vocabulary cannot express "the simulator's own atoms"; the question lives
    in this prose and paper §5/§6.1. The `sorry` is its symbolic marker.

    DO NOT DISCHARGE — this sorry marks the regress, not arithmetic. -/
theorem a1_selfmodel_regress_unpriced_open :
    ∃ compression : ℚ, 1 < compression := by
  sorry
  -- HONEST_OPEN_GAP (aware-sun V4, A1 regress). Permanent sorry. Do not discharge.
  -- The atom budget excludes the simulator's own atoms; closure needs
  -- compression > 1 that nothing here prices.
  -- NOTE: literal Prop provable with a degenerate witness; the sorry is symbolic.

/-! ## Synthesis -/

/-- **The Gaia-AWARENESS budget, in one theorem.** Real-time atom-resolution of
    Gaia is (1) impossible with the Sun's radiated light — even for the living
    biosphere; (2) possible with the Sun's rest-energy, even at ab-initio
    fidelity for the whole Earth; and (3) negligibly covered by today's
    technosphere. The program is a climb from light-harvesting to
    mass-harvesting. -/
theorem gaia_awareness_budget :
    sunLandauerRate_coldSink_ops_per_s < biosphereRealtimeClassical.computeCost ∧
    gaiaRealtimeAbInitio.computeCost < sunLloydRestEnergyCeiling_ops_per_s ∧
    wholeEarth_atoms ≤ maxAtomsRealtimeClassical sunLloydRestEnergyCeiling_ops_per_s :=
  ⟨sun_radiated_below_biosphere_realtime,
   sun_restEnergy_suffices_wholeEarth_abInitio,
   lloyd_budget_engulfs_gaia⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check gaiaRealtimeAbInitio
#check sun_radiated_below_biosphere_realtime
#check sun_restEnergy_suffices_wholeEarth_abInitio
#check engulf_gaia_requires_restEnergy
#check one_sun_atom_capacity
#check biosphere_realtime_sun_deficit
#check lloyd_budget_engulfs_gaia
#check gaia_awareness_budget
#check lloyd_over_coldSink_decomposition
#check light_insufficient_all_models
#check mass_sufficient_all_models
example : classicalMD.cost livingBiosphere_atoms = 10 ^ 60 := by
  simp only [classicalMD, SimCostModel.cost, livingBiosphere_atoms,
    opsPerAtomStep_classical, stepsPerSec_realtime]
  norm_num
example : gaia_atom_ladder.1 = gaia_atom_ladder.1 := rfl

end InformationThermodynamics
end PhysProof
