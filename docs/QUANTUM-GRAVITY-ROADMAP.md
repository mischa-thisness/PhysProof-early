# Quantum Gravity in PhysProof — Honest Roadmap

> **Reference-only** (load when topical). Companion to
> `docs/YANG-MILLS-CONSTRUCTION.md` and `docs/FRONTIER-RESEARCH.md`.
> Established session 613. Answers the standing question: *"Did we solve
> quantum gravity yet? What theorems and experimental validation are needed?
> What novel evidence can be generated?"*

## 0. The one-line answer

**No.** Quantum gravity is not solved — not in PhysProof, and not anywhere in
physics. There is no agreed theory, and **no quantum-gravity-scale effect has
ever been measured** by anyone. Every gravity validation in this repository is
an *indirect, classical-GR* test (the GW area theorem, EHT black-hole shadows,
the GW170817 speed of gravity). What PhysProof has is strong, honestly-marked
**scaffolding** plus a small, growing set of **frontier-experiment formalizations**
that say exactly what each proposed test would and would not establish.

This document is the map: what is solid, what is a named axiom, what theorems
would retire those axioms, and which laboratory/observational channels could
generate genuinely new evidence.

---

## 1. Where we stand (per pillar)

PhysProof attacks quantum gravity along three "It from Bit"–flavored pillars.
None is a Clay-style closed result; each is honestly labelled.

| Pillar | Repo anchors | Proof depth | Verdict |
|---|---|---|---|
| **Holography** — entropy bounds & the area theorem | `Foundations/Holography/{BekensteinBousso,AreaTheorem,AreaTheoremGW250114}.lean` | **zero sorry, zero axiom**; witnessed by GW150914 (62.2² > 36² + 29²) and GW250114 (400 000 km² > 240 000 km²) | **SOLID** |
| **Pregeometry** — space is discrete | `Foundations/Pregeometry/*` (causal sets, spin networks, LQC, Regge, CDT, tensor networks) | `Triangle.lean` genuine (zero sorry/axiom); ~40 % of the *frontier* theorems (spinfoam partition function, continuum limits, Hauptvermutung) are honest named axioms | **SCAFFOLD** |
| **Emergent gravity** — gravity as equation of state | `Physics/Quantum/JacobsonDerivation.lean` | core proved sorry-free (`null_determines_tensor`, `jacobson_einstein_from_thermodynamics`); `GravityIsEquationOfStateHolds` **retired to a genuine theorem in s613**; one honest axiom remains (`VerlindeEntropicGravityHolds`) | **STRUCTURALLY COMPLETE** |

Two structural unifications sit across these (see `docs/TRIANGLE-PATTERN.md`):
the **Holographic Triangle** (shared constant `1/4` across Bekenstein / Hawking /
Bousso) and the **Pregeometric Triangle** (shared principle "minimum discrete
quantum ≥ 1" across causal-set / spin-network / LQC). These *demonstrate
structural unity across approaches*; they do not *prove* any approach from
scratch. That is the honest scope of PhysProof's QG output so far.

**Landscape update (2026-10-06, Codex).** The April frontier survey is a
historical snapshot. Alongside PhysProof's holography and Jacobson work,
OpenAI family 260 now contains a concrete Schwarzschild spacetime metric
and 3+1 initial-data constructions (source-inspected, not rebuilt here).
These do not provide a general Lorentzian library or a quantum-gravity
theory. The reusable Lorentzian and evolution layers remain construction
tasks; the blanket "nothing formalized" wording no longer describes the
landscape. See `META/openai-math-review-2026-10-06/INTEGRATION-LEDGER.md`.

---

## 2. Theorems needed (grouped by what unblocks them)

Per the in-house construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`), these
are **build-queue items, not external Mathlib blockers** — PhysProof commits to
building the mathematics itself.

1. **Lorentzian differential geometry** — geodesic/null congruences, the
   Raychaudhuri equation, null hypersurfaces, the focusing theorem. *Unblocks:*
   the full Jacobson chain beyond the algebraic core (the Clausius→Einstein step
   currently relies on the bilinear-form abstraction), AdS/CFT, GR perturbation
   theory, the covariant Bousso bound as a theorem rather than a benchmark.
2. **SU(2) representation theory + Ashtekar–Lewandowski measure** — *Unblocks:*
   self-adjointness of the LQG area/volume operators (`SpinNetwork.lean`, 3
   axioms, 6 sorry) and the discrete-area-spectrum result at full rigor.
3. **Spinfoam partition-function convergence** — gauge-invariance + summability
   of the Barrett–Crane / EPRL amplitudes (`SpinfoamModel.lean`, 7 axioms).
4. **The Hauptvermutung / faithful embedding** — does a causal set embed in a
   continuum Lorentzian manifold? (`FaithfulEmbedding.lean`, 3 axioms).
5. **Continuum limits** — Benincasa–Dowker action → Einstein–Cartan; CDT phase
   structure; spectral-dimension reduction.
6. **Holographic-screen surface integrals** — *Unblocks:* `VerlindeEntropicGravityHolds`
   (the last honest axiom in `JacobsonDerivation.lean`).

The one *internal* theorem milestone reached this session: the Jacobson
"equation of state" proposition was converted from an axiom to a genuine theorem
(`gravity_is_equation_of_state`, verified `#print axioms = [propext,
Classical.choice, Quot.sound]`).

---

## 3. Experimental validation needed

### 3.1 What is already empirically anchored (indirectly)

| Phenomenon | Repo module | What it constrains |
|---|---|---|
| Hawking area theorem | `GravitationalWaveTest`, `Holography/AreaTheorem*` | horizon area non-decrease (GW150914, GW250114) |
| Bekenstein-bound saturation | `QuantumGravity/BekensteinTest` | black holes are maximal-entropy (EHT Sgr A*, M87*) |
| Kerr black-hole geometry | `CosmologyGravity/BlackHoleTest` | GR shadow size (EHT) |
| Speed of gravity `c_g = c` | `GravitationalWaveTest` (GW170817) | Lorentz invariance in the gravity sector |
| Covariant entropy bound | `QuantumGravity/BoussoBoundTest` | universe entropy ≪ cosmic-horizon bound |
| LQG discrete area | `QuantumGravity/SpinNetworkTest` | area-gap coefficient (self-measurement) |

**None of these is a direct quantum-gravity measurement.** They are classical-GR
or kinematic tests that *constrain but do not select* a quantum theory.

### 3.2 Why direct QG measurement is hard

- **Planck energy** `E_P ~ 1.2 × 10^19 GeV` is ~15 orders of magnitude above
  collider reach.
- **Hawking temperature** for a stellar-mass black hole is `~10^-7 K` — far
  colder than the CMB; the radiation has never been observed astrophysically.
- **Quantum-geometric discreteness** (LQG area gap, causal-set spacing) sits at
  `ℓ_P ~ 1.6 × 10^-35 m`, unreachable by any probe.

So the honest experimental program is **indirect**: amplify a Planck-suppressed
effect (tabletop entanglement), accumulate it over cosmological distance (photon
time-of-flight), or reproduce the *kinematics* in a lab analog.

---

## 4. Novel evidence that can be generated (the frontier channels)

Four channels are now formalized in `Validation/QuantumGravity/` as honest
`TestablePrediction` modules (session 613). Each labels its epistemic status in
the dashboard `witness_level:` field and pins any contested inference *in the
type signatures of theorems*, never in prose.

### 4.1 Gravitationally-induced entanglement — BMV (`GravEntanglementTest.lean`)
- **Idea:** two ~10⁻¹⁴ kg masses, each in a ~250 µm spatial superposition for
  ~2 s, accumulate a gravitational phase ~1 rad. If that phase *entangles* them,
  a classical (LOCC) channel cannot have mediated it ⇒ gravity is non-classical.
- **Status (2026):** a *proposal*; not performed. At the frontier of
  nanomechanical control (nanodiamond NV / Stern-Gerlach interferometry); a Feb
  2026 Saldanha–Marletto–Vedral variant uses weak-value amplification with a
  single superposed mass.
- **The honest caveat (load-bearing):** GIE is a **contested witness**. The 2025
  *Nature* result *"Classical theories of gravity produce entanglement"*
  (`s41586-025-09595-7`) exhibits semiclassical models that *also* entangle —
  breaking the LOCC premise. Encoded as `naive_gie_witness_refuted_by_semiclassical`
  (the naive inference is false given the counterexample) and
  `bmv_witness_requires_locc` (the valid inference needs the disputed premise).

### 4.2 Lorentz-invariance violation — GRB 221009A (`LorentzViolationGRBTest.lean`)
- **Idea:** many QG models modify the photon dispersion to `v(E) = c(1 − E/E_QG)`;
  high-energy photons from distant transients arrive late, bounding `E_QG`.
- **Status:** GRB 221009A (the "BOAT", z = 0.151, LHAASO photons to ~13 TeV, a
  contested ~251 TeV Carpet event) shows no resolved energy-dependent lag,
  giving `E_QG ≳ 1.2 × 10¹⁹ GeV` (~Planck scale). Any *positive* LIV claim is
  contested; encoded as a **constraint, not a detection**.
- **Formalized:** the dispersion relation, its subluminal bound, the
  Lorentz-recovery limit (`E_QG → ∞ ⇒ v → c`), and a falsifier (a superluminal
  advance would refute the subluminal form).

### 4.3 Massive-graviton dispersion (`GravitonDispersionTest.lean`, Entry A)
- **Idea:** a graviton mass modifies GW dispersion, `v(E)/c ≈ 1 − m_g²/(2E²)`.
- **Status:** LIGO-Virgo caps `m_g ≲ 1.3 × 10⁻²³ eV/c²` (Compton wavelength
  ≳ 10¹³ km), consistent with the massless GR graviton. Companion to GW170817's
  `c_g = c`.

### 4.4 Analog Hawking radiation (`GravitonDispersionTest.lean`, Entry B)
- **Idea:** Hawking emission is *kinematic*, so it can be reproduced in a lab
  analog. Steinhauer (2016) saw thermal, entangled Hawking-like radiation from a
  sonic horizon in a BEC.
- **The honest caveat:** this validates the **kinematic mechanism in a fluid
  analog**, *not* radiation from a gravitational horizon. The analog→spacetime
  bridge is an explicit, unestablished premise
  (`analog_hawking_requires_bridge_to_spacetime`); the unbridged inference is
  proved invalid (`analog_does_not_prove_spacetime_hawking`).

### 4.5 Other channels not yet formalized
Pulsar-timing-array stochastic GW background (NANOGrav 2023), CMB B-mode
primordial gravitational waves, and neutron-interferometry tests of the
gravitational equivalence principle are credible future `Validation/` additions.

---

## 5. What this is NOT (disclaimer)

Mirroring the AWARENESS §4 discipline:

- **Formalizing a proposed test is not performing it.** The BMV module encodes a
  *proposal's design*, not an observed entanglement.
- **A contested witness is not a proof.** GIE and astrophysical LIV are both
  encoded as conditional or constraint statements precisely because the field
  has not settled whether they select quantum gravity.
- **A benchmark is not a theorem about the world.** `TestablePrediction`
  consistency proves *the library's stated bound contains the measured interval*
  — a real, kernel-checked statement — but the physics content lives in the
  measured numbers and their published sources, not in the `norm_num`.
- **Structural unification is not derivation.** The Triangle modules prove that
  three QG approaches share a mathematical role; they do not derive any approach
  from first principles.

Honesty about the gap is the result. PhysProof's contribution to quantum gravity
is a machine-checkable, honestly-labelled map of *what would count as evidence*
and *what each piece of evidence does and does not establish* — not a claim to
have solved it.
