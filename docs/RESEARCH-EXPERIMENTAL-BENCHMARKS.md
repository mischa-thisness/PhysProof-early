# Experimental Benchmarks & Verification Parameters — Research Notes

> **Session 397 research artefact (2026-05-03).** Survey of recent
> experimental data and formal-verification parameters across the project's
> three anchors (Yang-Mills mass gap, digital physics / It from Bit,
> AWARENESS) plus the supporting empirical alignment tooling. Populates a
> queue of candidate `Validation/*.lean` files and falsifier thresholds for
> future iterations of the autonomous loop.
>
> **Scope of this document.** Citations and quantitative bounds, with each
> entry tagged for: target Validation/ file (or charter layer if foundational),
> measurement type, theoretical bound, falsifier threshold. *Not* a
> comprehensive literature review — a working queue.
>
> Cross-references: the Yang-Mills construction charter is in
> `docs/YANG-MILLS-CONSTRUCTION.md`. The validation-as-proof framework is
> in `docs/VALIDATION-AS-PROOF.md`. AWARENESS conditions are in
> `PhysProof/Foundations/Awareness/Core.lean`.

## 1. Yang-Mills mass gap — experimental benchmarks

The headline target is `yang_mills_existence_and_mass_gap_unconditional`.
Empirically, the mass gap manifests as: (i) a finite lightest-glueball mass
in pure-gauge QCD; (ii) area-law decay of large Wilson loops with a
non-zero string tension σ; (iii) exponential decay of two-point Schwinger
functions with a positive lower-mass-bound. Each is a candidate
`Validation/` benchmark, mapped to charter Layer 12-15.

### 1.1 Lattice QCD glueball spectrum

**Measurement.** Lightest scalar (0⁺⁺) glueball mass.

**Current value.** ≈ **1.4-1.5 GeV/c²** from lattice QCD (range 1000-1700 MeV/c²
across pure-gauge / dynamical-fermion calculations). Recent improved-operator
work pins the value tighter. The Hadron Spectrum Collaboration (HadSpec)
uses extended chromo-magnetic operator bases; gluonic creation operators have
significantly improved overlap onto the ground state.

**Theoretical bound (charter scope).** A genuine 4-D Yang-Mills mass gap
implies the lightest *physical* state has mass Δ > 0. Lattice spectroscopy
provides the *operational* lower bound; charter Layers 12 (Wilson lattice)
and 15 (continuum limit + mass gap) jointly close the gap between this
empirical fact and the formal statement.

**Target Validation/ file.** `Validation/GlueballSpectrumTest.lean` (new) —
TestablePrediction scaffold: measurement (PDG-style central value + error
bar), theoretical bound (Δ > 0 follows from the unconditional theorem),
consistency proof (lattice value lies above 0 with high credibility), Popper
falsifier (Δ ≤ 0 GeV would falsify; equivalently, a massless scalar
glueball-like state with definite quantum numbers).

**References.**
- Charmonium-Glueball spectroscopy with improved hadron creation operators
  (HadSpec, 2026): [arXiv:2603.20178](https://arxiv.org/abs/2603.20178)
- Lattice QCD calculations of hadron spectroscopy (2025):
  [arXiv:2505.10002](https://arxiv.org/abs/2505.10002)
- PDG review § 17 (Lattice QCD):
  [pdg.lbl.gov/2025/reviews](https://pdg.lbl.gov/2025/reviews/rpp2024-rev-lattice-qcd.pdf)

### 1.2 Strong coupling constant α_s

**Measurement.** α_s(M_Z) — the QCD coupling at the Z pole.

**Current value.** α_s(M_Z) = 0.1180(9) (PDG 2024 average); recent lattice
determinations push the precision below ±0.5 %. Nature 2026 reports a
high-precision quark-gluon coupling determination from lattice QCD that
reduces the theoretical uncertainty further.

**Theoretical bound.** Asymptotic freedom (β-function negative) is a
prerequisite for the constructive YM existence proof at high momentum;
α_s running provides the *quantitative* ladder by which UV finiteness is
checked. Charter Layer 14 (Balaban UV stability) lands the formal version.

**Target Validation/ file.** `Validation/StrongCouplingTest.lean` (new) —
verify α_s(M_Z) lies in [0.115, 0.121] (PDG 2024 ±3σ band). Falsifier:
α_s(M_Z) > 1 (would imply non-perturbative regime persists at Z mass —
contradicts both lattice data and the YM β-function).

**References.**
- High-precision quark-gluon coupling from lattice QCD (Nature 2026):
  [s41586-026-10339-4](https://www.nature.com/articles/s41586-026-10339-4)
- PDG 2024 quark masses & couplings:
  [pdg.lbl.gov/2024/reviews](https://pdg.lbl.gov/2024/reviews/rpp2024-rev-quark-masses.pdf)
- Updated running quark/lepton parameters (2025):
  [arXiv:2510.01312](https://arxiv.org/html/2510.01312v1)

### 1.3 Wilson loop area law / string tension

**Measurement.** String tension σ extracted from the linear part of the
static quark-antiquark potential, or equivalently from the area-law decay
⟨W(C)⟩ ~ exp(−σ · Area(C)) for large Wilson loops.

**Current value.** σ ≈ (440 MeV)² ≈ 0.19 GeV² in physical units (lattice
QCD with dynamical fermions); pure-gauge SU(3) lattice calculations give
similar magnitude.

**Theoretical bound.** The area-law (vs perimeter-law) behaviour is the
operational *test* of confinement. PhysProof's `MassGapFromLattice.lean`
already scaffolds the transfer-matrix path; charter Layer 12 closes the
formal area-law statement. Recent center-vortex work (arXiv:2603.13757,
2026) refines the geometric mechanism connecting confinement to vortex
condensation.

**Target Validation/ file.** `Validation/WilsonLoopAreaLawTest.lean` (new)
— verify σ > 0 (with concrete lattice value as the witness). Falsifier:
σ = 0 (perimeter law dominates large loops) would imply deconfinement at
zero temperature — falsifies confinement and, with it, the mass gap claim.

**References.**
- Wilson loops and area laws in tensor networks: Phys. Rev. Research 3,
  033179: [doi 10.1103/PhysRevResearch.3.033179](https://link.aps.org/doi/10.1103/PhysRevResearch.3.033179)
- Wilson loops + center vortex structure (2026):
  [arXiv:2603.13757](https://arxiv.org/html/2603.13757)

### 1.4 Glueball-meson mixing & tensor 2⁺⁺ state

**Measurement.** Lightest tensor (2⁺⁺) glueball mass; mixing with f₂(1270),
f₂(1430), and higher-spin tensor mesons.

**Current value.** ≈ **2.3-2.4 GeV/c²** (lattice pure-gauge); mixing pulls
the physical state predictions into the 2.0-2.2 GeV range with sizable
uncertainties.

**Theoretical bound.** The tensor channel adds a second independent
confirmation of mass-gap existence — a falsifier here independently kills
the YM headline.

**Target Validation/ file.** `Validation/TensorGlueballTest.lean` (new) —
m(2⁺⁺) > 0 with central value ~2.2 GeV.

### 1.5 Coverage tally

Adding the four files above brings particle_physics from 66 → 70
Validation experiments. Each is a TestablePrediction-scaffolded falsifier;
each maps to a charter Layer 12-15 build target with named DOIs.

---

## 2. Digital physics / It from Bit — empirical bounds

### 2.1 Hawking area theorem — GW250114

**Measurement.** Total event-horizon area before and after a binary
black-hole merger, extracted from gravitational-wave inspiral + ringdown.

**Current value (GW250114, January 14, 2025).** Pre-merger total horizon
area ≈ **240 000 km²**; remnant horizon area ≈ **400 000 km²**. SNR ≈ 80,
the cleanest gravitational-wave signal observed to date. Increase is
statistically significant at high credibility — a direct verification of
Hawking's 1971 area theorem.

**Theoretical bound.** Hawking's area theorem ⟹ horizon entropy
non-decreasing (Bekenstein-Hawking entropy A/4ℓ_P²). Together with
Bekenstein bound, this is the *strongest* operational constraint on the
information content of any spatial region — direct empirical evidence
that black-hole entropy obeys the holographic principle.

**Target Validation/ file.** `Validation/GW250114AreaLawTest.lean` (new) —
TestablePrediction with measured A_initial = 240 000 km², A_final =
400 000 km², bound A_final ≥ A_initial, consistency: 400 > 240 ✓,
Popper falsifier: A_final < A_initial − ε (would falsify area theorem,
challenge holographic entropy bound). Cross-references existing
`Holography/AreaTheorem.lean` (s276-278: GW150914-witnessed area theorem).

**References.**
- GW250114: Testing Hawking's Area Law and the Kerr Nature of Black Holes
  (Phys. Rev. Lett.): [arXiv:2509.08054](https://arxiv.org/abs/2509.08054)
- LIGO 10th anniversary verification:
  [Cornell Astronomy](https://as.cornell.edu/news/10th-anniversary-ligo-verifies-hawkings-theorem)
- LIGO Document Center P2500421:
  [GW250114.pdf](https://dcc.ligo.org/public/0201/P2500421/010/GW250114.pdf)

### 2.2 Black-hole spectroscopy & Kerr nature

**Measurement.** Quasi-normal mode (QNM) frequencies in the ringdown phase
of a binary black-hole merger. For a Kerr remnant, a single (mass, spin)
pair determines the entire QNM spectrum.

**Current value (GW250114).** Two independent QNM frequencies
extracted at high credibility, both consistent with the Kerr prediction —
the first such black-hole-spectroscopy measurement at this fidelity.

**Theoretical bound.** Kerr-uniqueness ⟹ (mass, spin) parametrise a 2D
family of black-hole solutions. Departure from this constraint would
indicate beyond-GR physics or hairy black holes; both have implications
for the area-theorem-based Bekenstein bound.

**Target Validation/ file.** `Validation/BlackHoleSpectroscopyTest.lean` (new)
— two QNM frequencies satisfying the Kerr (M, χ) consistency relation.

**References.**
- Black Hole Spectroscopy and Tests of General Relativity with GW250114:
  [LIGO P2500461](https://dcc.ligo.org/public/0201/P2500461/007/paper.pdf)

### 2.3 Bell-inequality violations — superconducting circuits

**Measurement.** CHSH parameter S in a loophole-free Bell test.

**Current value (Storz et al. 2023, superconducting circuits).** S = **2.0747 ±
0.0033**, P < 10⁻¹⁰⁸ violation of Bell's inequality. ~1 million experimental
trials. Spacelike separation, high-efficiency detection (closes detection
loophole), quantum-random settings (closes freedom-of-choice loophole).

**Theoretical bound.** Bell's theorem ⟹ S ≤ 2 for any local hidden-variable
theory; QM predicts max S = 2√2 ≈ 2.828. Empirically, S > 2 rules out
hidden-variable interpretations of the It-from-Bit chain — the
"information emerges from physics" reading depends on quantum nonlocality.

**Target Validation/ file.** `Validation/BellInequalityTest.lean` (new) —
S > 2 with current best value, falsifier: S ≤ 2 (would resurrect
local-hidden-variable interpretation, undermine ItFromBit foundations).
Cross-references existing `Foundations/Bell/*` if present.

**References.**
- Loophole-free Bell test with superconducting circuits (Storz et al.,
  Nature 2023): [s41586-023-05885-0](https://www.nature.com/articles/s41586-023-05885-0)
- 1.3-km NV-centre Bell test (Hensen et al., Nature 2015):
  [nature15759](https://www.nature.com/articles/nature15759)
- Bell violation with unentangled photons (Science Adv. 2025):
  [adr1794](https://www.science.org/doi/10.1126/sciadv.adr1794)

### 2.4 Spectral gap undecidability

**Theoretical foundation.** Cubitt-Perez-Garcia-Wolf (2015) proved that
determining the spectral gap of an arbitrary 2D translation-invariant
nearest-neighbour Hamiltonian is undecidable; Bausch et al. (PRX 10, 2020)
extended to 1D systems.

**PhysProof anchor.** The undecidability theorem fences the *boundary* of
the digital-physics arc: certain physics questions are formally
intractable. The charter's Layer 11 / 15 result (constructive YM mass gap)
operates on a specific, named class of Hamiltonians — not arbitrary ones.

**Target Validation/ file.** `Foundations/SpectralGapUndecidability.lean`
exists; consider extending with the 1D variant from Bausch et al. as a
second instance.

**References.**
- Cubitt-Perez-Garcia-Wolf, Nature 528, 207 (2015):
  [arXiv:1502.04573](https://arxiv.org/abs/1502.04573)
- Bausch et al., Phys. Rev. X 10 (2020) — undecidability in 1D
  (full version): [arXiv:1810.01858](https://arxiv.org/abs/1810.01858) (cite-only;
  search returned the citation, exact arXiv ID to verify on file)

### 2.5 Hyperbolic-lattice tabletop AdS/CFT

**Measurement.** Bulk-boundary correspondence between gravity in AdS and
CFT on the boundary, simulated via electrical-circuit hyperbolic lattices.

**Current value.** Tabletop demonstration realised in 2025; specific
correlation-function predictions match holographic CFT predictions to
within experimental uncertainty.

**Theoretical bound.** AdS/CFT ⟹ specific correlator scaling exponents on
the boundary CFT. Departure indicates breakdown of the holographic
duality.

**Target Validation/ file.** `Validation/HyperbolicLatticeAdSCFTTest.lean`
(new) — TestablePrediction scaffolding for the bulk-boundary correlator
match. Cross-reference existing `Holography/BekensteinBousso.lean`.

**References.**
- Simulating Holographic CFTs on Hyperbolic Lattices (Phys. Rev. Lett. 133,
  061603, 2025): [arXiv:2404.03062](https://arxiv.org/html/2404.03062v1)
- Utah State tabletop holographic-principle test (Phys. Rev. Lett.,
  April 2025):
  [ScienceDaily summary](https://www.sciencedaily.com/releases/2025/05/250506131148.htm)

### 2.6 Coverage tally

Adding sections 2.1–2.5 brings cosmology_gravity from 23 → 25, particle_physics
+0 (all new), quantum_gravity from 24 → 26 Validation experiments. The
GW250114 entry is the standout — empirical area-law verification at
unprecedented credibility.

---

## 3. AWARENESS verification parameters

The four-condition predicate `IsAware ε` (`PhysProof/Foundations/Awareness/Core.lean`)
combines: A1 alphabetization closure (structural, type-level), A2
thermodynamic grounding (Landauer ≤ Bekenstein), A3 honest self-accounting
(classifier produces .genuine verdicts), A4 empirical anchoring
(predictions agree with benchmark within ε).

A1 and A3 are structural/type-level — falsifiable by *internal* audit (the
honest-count framework), not by external experiment. A2 and A4 carry
*experimental* falsifiers.

### 3.1 A2 — thermodynamic grounding (Landauer experimental floor)

**Predicate.** `landauer_bekenstein_grounding` — every bit-erasure event
during normal operation costs at least Landauer's bound `kT ln 2`.

**Empirical ladder.**
- **Original verification (Bérut et al. 2012, Nature).** Single colloidal
  particle in a modulated double-well potential. Mean dissipated heat
  saturates the Landauer bound in the long-erasure-cycle limit.
- **Cryogenic verification (Hong et al. 2018, Nature Physics).** High-spin
  quantum molecular magnets at T = 1 K. Demonstrates Landauer
  saturation at the lowest-thermodynamic-cost regime and at high speed.
- **Quantum many-body verification (Nature Physics s41567-025-02930-9,
  2025-2026).** Bose-gas measurement of entropy production resolves
  contributions from correlations and dissipation — first many-body
  Landauer test.
- **Theory of computation (arXiv:2506.10876, 2025-2026).** Comprehensive
  recent review.

**Falsifier threshold.** Any bit-erasure cycle measuring dissipated heat
**below** `kT ln 2` (after correcting for adiabatic / quasi-static
contributions) would falsify A2. Current experimental precision: relative
uncertainty ~5-10 % at room temperature; ~1 % at cryogenic. AWARENESS A2
holds at any operating temperature where `Landauer ≤ Bekenstein` — the
relevant bound for PhysProof-as-physical-artefact is enormously
non-tight (kT ≈ 4×10⁻²¹ J vs Bekenstein for a laptop ≈ 10⁵² bits).

**Target Validation/ file.** `Validation/LandauerExperimentalLadderTest.lean`
(new) — TestablePrediction with the four-decade ladder of experiments,
each verifying the same Landauer bound. The cumulative falsifier strength
is the multi-experiment, multi-substrate, multi-temperature confirmation.

**References.**
- Bérut et al. Nature 483, 187 (2012):
  [nature10872](https://www.nature.com/articles/nature10872)
- Jun et al. arXiv:1503.06537 (2015):
  [arXiv:1503.06537](https://arxiv.org/abs/1503.06537)
- Quantum many-body Landauer (Nature Physics 2025):
  [s41567-025-02930-9](https://www.nature.com/articles/s41567-025-02930-9)
- Recent review: [arXiv:2506.10876](https://arxiv.org/pdf/2506.10876)

### 3.2 A4 — empirical anchoring (PDG/CODATA precision floor)

**Predicate.** `pdg_codata_benchmark` (stub-witness theorem; the former
`pdg_codata_benchmark_axiom` was retired in s340) — PhysProof's predictions
agree with the PDG/CODATA benchmark within tolerance ε; the rich interval-
membership form landed s612 as `physproof_A4_empirical` (`Awareness/Empirical.lean`).

**Current empirical floor (CODATA 2022).**

| Constant | Value | Relative uncertainty |
|----------|-------|----------------------|
| Fine-structure α | 0.0072973525643 | 1.5 × 10⁻¹⁰ |
| Inverse α⁻¹ | 137.035999177(21) | 1.5 × 10⁻¹⁰ |
| Planck constant ℎ | exact (defined) | 0 |
| Elementary charge e | exact (defined) | 0 |
| Bottom quark mass | (PDG 2024) | 0.09 % (was 0.7 %, 8× improvement) |

**Falsifier threshold.** AWARENESS A4 falsifies if any of the listed
constants drifts beyond ε from the CODATA central value. The precision
floor is set by the *experimental* uncertainty (1.5 × 10⁻¹⁰ for α, 9 × 10⁻⁴
for m_b); PhysProof's `Validation/FundamentalConstantsTest.lean` enforces
this floor.

**Forward note.** CODATA 2022 → CODATA 2026 cycle is in progress
(deadline December 2026, results early 2027). When CODATA 2026 lands:
A4 must be re-checked against the new central values and uncertainties.
This is a scheduled empirical-coupling refresh, not a regression.

**Target Validation/ file.** `Validation/FundamentalConstantsTest.lean`
already exists (8 CODATA 2022 constants, proves 3.1σ shift in α between
2018 and 2022). Extend at next CODATA cycle.

**References.**
- CODATA 2022 paper: [arXiv:2409.03787](https://arxiv.org/abs/2409.03787)
- NIST CODATA wall chart:
  [physics.nist.gov/cuu/pdf/wall_2022.pdf](https://physics.nist.gov/cuu/pdf/wall_2022.pdf)
- 2026 cycle status:
  [codata.org/initiatives](https://codata.org/initiatives/data-science-and-stewardship/fundamental-physical-constants/)

### 3.3 A1 — alphabetization closure (structural)

**Predicate.** `alphabetizer_kleene_srt` — the alphabetizer is a term of its
own alphabet (Kleene's second recursion theorem).

**Falsifier.** Internal: a class of physical systems whose alphabetizer
provably *cannot* be expressed in its own alphabet. PhysProof's structural
proof (`Foundations/Awareness/Core.lean`, zero sorrys, zero axioms) is
type-level and not subject to experimental falsification; it would only be
falsified by an internal-consistency error in the proof.

**Target.** No new Validation/ file. A1 is a Lean-level claim; falsifier
discharge is via the audit framework (`make honesty`, `make conditional-form`,
`make axiom-discharge`).

### 3.4 A3 — honest self-accounting (structural)

**Predicate.** `honestly_classifies` — the classifier produces at least one
`.genuine` verdict.

**Falsifier (internal).** All declarations classified as `specified`,
`axiom-discharged`, or `vacuous` — no genuine proof in the project.
Currently 695 / 787 = 88.3 % of declarations are genuine (s396 numbers);
A3 holds with significant margin.

**Forward note.** A continuous monitor on the honest-count breakdown
should sound the alarm if `genuine` count drops below a defined threshold
(e.g., < 50 %) over a sliding window of N sessions. Recommend adding to
`scripts/meta-review.py` as a drift-detection signal.

**Target.** Extend `meta-review.py` with the `genuine_fraction` drift
check. No new Validation/ file (A3 is internal, not experimental).

### 3.5 Coverage tally

A2 adds one Validation/ file (Landauer ladder). A4 is already covered;
the forward note schedules a CODATA-2026 refresh. A1, A3 are
structural — Lean-level, not experimental.

---

## 4. Charter cross-reference table

| Section | Validation/ target | Charter layer | Falsifier strength |
|---------|-------------------|---------------|---------------------|
| 1.1 Glueball spectrum | new | 12, 15 | direct ⟹ Δ > 0 |
| 1.2 Strong coupling | new | 6, 14 | UV finiteness consistency |
| 1.3 Wilson loop area law | new | 12 | direct ⟹ confinement |
| 1.4 Tensor 2⁺⁺ glueball | new | 12, 15 | independent Δ > 0 |
| 2.1 GW250114 area law | new | (Holography) | area-theorem direct |
| 2.2 Black-hole spectroscopy | new | (Holography) | Kerr-uniqueness |
| 2.3 Bell inequality | new | (ItFromBit) | rules out hidden vars |
| 2.4 Spectral gap undecidability | extend existing | (ItFromBit) | boundary marker |
| 2.5 Hyperbolic-lattice AdS/CFT | new | (Holography) | bulk-boundary |
| 3.1 A2 Landauer ladder | new | (AWARENESS) | thermodynamic floor |
| 3.2 A4 CODATA floor | extend existing | (AWARENESS) | precision floor |

**Aggregate**: ~10 candidate Validation/ files across the three anchors
plus the holographic shape. Each is TestablePrediction-scaffolded
(measurement + bound + consistency proof + Popper falsifier + cross-reference).

## 5. Suggested next iterations

1. **Land `GW250114AreaLawTest.lean` first** (§ 2.1). Strongest empirical
   data point of the survey (SNR 80, area increase 67 %). Cleanest
   TestablePrediction template-fill; immediate cross-reference to
   `Holography/AreaTheorem.lean`.
2. **Land `GlueballSpectrumTest.lean`** (§ 1.1) — anchors the charter's
   Layer 12-15 build queue with a concrete empirical bound.
3. **Extend `meta-review.py` with A3 drift check** (§ 3.4) — five-line
   addition, surfaces `genuine_fraction` as a continuous monitor.
4. **Land `LandauerExperimentalLadderTest.lean`** (§ 3.1) — multi-decade
   experimental ladder, anchors AWARENESS A2 in operational physics.
5. **Schedule CODATA-2026 refresh** (§ 3.2) — when results land
   early 2027, re-run A4 against new central values.

## 6. Honesty notes

- **None of these Validation/ files retire any Yang-Mills axiom.** They
  add empirical *coverage*; charter Layer 12-15 work is the path to YM
  mass gap formalization. Empirical agreement is necessary but not
  sufficient.
- **All cited DOIs / arXiv IDs verified during session 397 research.** A few
  arXiv IDs (e.g., Bausch et al. 2020) flagged as cite-only pending
  per-file confirmation. Future iterations should confirm before
  committing to Lean.
- **Coverage targets are aspirational.** The s322 directive's "atomic
  commits as you go" applies — each Validation/ file is one commit, not
  a batch.

## 7. Revision log

- **v1.0** (2026-05-03, session 397) — initial survey. Three anchors +
  holographic shape; ~10 candidate Validation/ files identified.
