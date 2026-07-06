# Deriving the Physics Behind Every Validation Node in PhysProof

**A dependency-ordered roadmap from "asserted-literal" to "first-principles-derived"**

Date: 2026-06-18 · Method: 13-cluster + 6-keystone multi-agent analysis of all
70 `PhysProof/Validation/*.lean` files (224 experiments) + adversarial honesty
audit. Two clusters (SM-spectrum/EW, discrete-QG) were rate-limited in the first
pass and backfilled by dedicated agents; their findings are folded in below.
Tier arithmetic, the Bell file-path flag, and the muon g-2 framing were corrected
per the audit before this document was committed.

---

## 1. The reframe: what "derive the physics" actually means

Every validation node in PhysProof today — all 224 experiments across 70 files in
`PhysProof/Validation/` — proves the **same shape of theorem**:

> A hand-typed measured rational (with uncertainty) sits inside a **hand-typed
> theoretical interval**, closed by `norm_num`/`decide`/`linarith` over the shared
> `Measurement.consistentWith_Icc` scaffold in
> `PhysProof/Validation/TestablePrediction.lean`.

This is genuine and valuable — it is **consistency against an asserted bound**.
But the theoretical bound itself — the QED point value, the GR prediction, the
LHV ceiling, the Bekenstein coefficient — is **entered by hand**. Nothing computes
it from a Lagrangian, a metric, or an operator algebra.

**"Building the physics behind a node" means deriving that interval from first
principles.** In the language of `docs/WITNESS-DEPTH.md`, this is a
**witness-depth upgrade**: the node is proved today at the *stub* witness level
(the bound is asserted) and we want it at the *rich* witness level (the bound is a
theorem). **It adds no new nodes** — it changes what the existing node's
`theoreticalBound` field *is*: a literal versus a derived quantity the consistency
theorem then references.

Three concrete examples make the gap precise:

- **Muon g−2** (`Validation/ParticlePhysics/MuonGMinus2Test.lean`). Today:
  `muon_gminus2_tension` proves the Fermilab interval is **disjoint** from a
  Standard-Model interval — both literals. *Derived* would mean computing the
  Schwinger term `α/(2π)` as `F₂(0)` from a renormalized one-loop QED vertex,
  adding the 5-loop QED + electroweak + hadronic contributions, and *emitting* the
  SM interval. **Important caveat (audit):** the file's SM literal is the
  **2020 Theory White Paper data-driven value** (`a_μ = 116591810`), which the
  2024–25 lattice (BMW) and CMD-3 results, folded into the 2025 White Paper update,
  have moved substantially toward experiment — the "5σ anomaly" is *not* a stable
  fact and this node's bound is a candidate for a **data refresh**, not a
  first-principles derivation target. The genuinely open item here is the
  **lattice-vs-data-driven hadronic vacuum polarization** determination (§4).

- **Black-hole shadow** (`Validation/CosmologyGravity/BlackHoleShadowTest.lean`).
  Today: the photon-ring coefficient `√27 ≈ 5.196` is the literal `5196/1000`;
  the consistency theorem is `norm_num`. *Derived* would mean: from the
  Schwarzschild Lagrangian and its conserved `(E, L)`, extremize the photon
  effective potential `V(r) ∝ (1−r_s/r)/r²`, find `r_ph = 3GM/c²`, and prove
  `b_crit² = 27·(GM/c²)²`. See the K3 §3 note on whether this is reachable as a
  single-variable calculus theorem on an *explicit* metric or requires the abstract
  Lorentzian layer.

- **Bell / CHSH** (`Physics/Quantum/BellTheorem.lean` + the Bell validation node).
  Today is the **best case in the suite**: the classical LHV ceiling `S ≤ 2` is
  *already* a genuine sorry-free measure-theoretic theorem (`chsh_inequality`). The
  validation node still re-asserts `Set.Icc 0 2` as a free literal rather than
  citing the theorem. *Derived* here is mostly **wiring** (S-tier). The Tsirelson
  quantum ceiling `S ≤ 2√2` is *not* yet derived — `tsirelson_bound` proves only
  the arithmetic `2√2 = √8`; the operator sum-of-squares supremum argument is
  M-tier and is the single highest-value upgrade in quantum information.

The discipline this roadmap preserves: **a derived bound is earned by proving the
original claim, never by softening it.** Where the physics is genuinely open
(§4), the honest move stays a typed `sorry` — consistent with the project's
culture.

---

## 2. The leverage map: derivation families

Grouping the 224 nodes by **shared derivation chain** (not by physics domain)
reveals that the entire suite collapses onto a handful of keystones. Effort and
openness are properties of the *family*, because nodes in a family rise or fall
together with their keystone.

| # | Derivation family | Nodes (approx) | Current state | Shared derivation chain | Keystone (§3) | Effort | Phys. open? |
|---|---|---|---|---|---|---|---|
| **F1** | Bipartite Bell / LHV bounds | ~6 | 1 derived-but-unwired (`S≤2`), rest assert | measure-theoretic `chsh_inequality` already proven | K4 | **S** | No |
| **F2** | Operator-algebra QM ceilings (Tsirelson 2√2, Mermin/GHZ, Holevo χ≤log d, superdense, no-cloning, MT/Lloyd QSL) | ~14 | asserted (1 partial) | C\*-identity + SOS / vN-entropy ≤ log d / Robertson | K4 | **M** | No |
| **F3** | Info-thermo & speed limits (Landauer, Szilard, QSL, Ultimate Laptop, Solar rate, Page-Wootters) | ~25 | 3 partial | discrete Shannon (✓) + **stat-mech ensemble + fluctuation thm** (see caveat) | K4 + stat-mech | **L–XL** | No |
| **F4** | de Sitter / Gibbons-Hawking + cyclic universe | ~6 | **1 derived, 2 partial** | `S=3π/(GΛ)`, `T=H/2π` proven symbolically; needs units/log10 bridge | K6 (L1) | **S–M** | No |
| **F5** | Kinematic / group-theory relations (su(3) dim=8, CKM/PMNS unitarity, Jarlskog rephasing, N_ν, mass-shell, subluminality) | ~12 | mixed (some partial) | finite-dim linear algebra / unitary row norms | K1 (Casimir/PW) | **M** | No |
| **F6** | Quantum-optics single/two-mode (HBT g²(0), HOM visibility, BMV phase) | ~8 | asserted | CCR + number-op moments / beam-splitter unitary | K4 + FockSpace | **M–L** | No |
| **F7** | Perturbative running couplings (α_s, β₀, asymptotic freedom, sin²θ_W, EW ordering, GUT M_X) | ~10 | 3 partial | β-function from loops → RGE ODE → run | **K2** | **XL** | No |
| **F8** | Schwarzschild-geodesic GR bounds (√27 shadow, Mercury 43″, PPN γ=β=1, COW phase) | ~10 | asserted | Lorentzian metric → geodesics → effective potential | **K3** | **L–XL** | No |
| **F9** | GW radiation bounds (GW150914 masses/energy/area, Hulse-Taylor Ṗ, GW170817 chirp, c_g=c) | ~12 | asserted | quadrupole + PN two-body + (merger ⇒ numerical relativity) | **K3** | **XL** | No |
| **F10** | Atomic / bound-state spectra (Rydberg 1S-2S, Lamb shift, Bohr) | ~5 | 2 partial | Kato-Rellich Coulomb self-adjointness → −1/n² → radiative | **K2** | **XL** | No |
| **F11** | Renormalized-QED form factors (electron a_e, Lamb radiative) | ~3 | asserted | Dirac vertex → loop integral → dim-reg → F₂(0)=α/2π | **K2** | **XL** | No |
| **F12** | Early-universe stat-mech (CMB blackbody, BBN Yp/D/Li-7, H0 forward model) | ~8 | asserted | radiation Friedmann + Bose/Fermi integrals + nuclear network | **K3** + stat-mech | **L–XL** | partly (Li-7) |
| **F13** | Condensed-matter analytic constants (BCS 3.528, Casimir π²/240, Josephson 2e, flux quantum, Debye, Pippard) | ~12 | asserted | Euler-Mascheroni / zeta-reg / condensate-phase winding | **K5** (L1-2) | **L** (3.528 is M) | No |
| **F14** | Topological Hall quantization (IQHE, graphene half-integer, FQHE e/3, R_K) | ~10 | asserted | Berry curvature → integer Chern → Kubo/TKNN | **K5** (L3-4) | **XL** | No |
| **F15** | Holographic inequalities (Bekenstein S≤2πRE, Bousso S≤A/4) | ~4 | partial (algebra only) | Casini modular theory OR Hawking QFT-in-CS; Raychaudhuri | **K6** (L5-6)+K3 | **XL** | No |
| **F16** | **Free-parameter SM constants** (lepton/quark/top masses, m_H, λ, α, α_s, G, CKM/PMNS magnitudes, Jarlskog value, ν masses, Δm², generation count, Ω_Λ value) | **~38** | asserted | **none — these are SM inputs or the cc problem** | — | **OPEN** | **Yes** |
| **F17** | **Constructive-QCD mass-gap nodes** (proton/neutron/meson masses, 0++ glueball, muon-g2 hadronic) | ~8 | scaffold/conditional | constructive 4-D SU(3) YM + positive mass gap | **K1** (open core) | **OPEN** | **Yes** |
| **F18** | Metatheory / self-measurement (A1 closure, A3 classifier, mutation rejection, Planck-length def, Holometer null) | ~12 | mixed | *not physics* — computability / framework soundness | — | **S** | No |

**Correction vs first pass.** The SM-spectrum cluster was rate-limited in the
initial run; its backfill confirmed that **F16 is much larger than first
estimated** — `ParticleZooTest` alone carries ~13 mass values that are either free
Yukawa parameters (leptons) or QCD-bound-state values gated behind the mass gap
(hadrons), plus `QuarkMassTest` (5), the top mass, and α/α_s/G/m_p:m_e/r_p in
`FundamentalConstantsTest`. The genuinely-open bucket is therefore **~46 nodes
(~20%)**, not the ~10% the first synthesis reported. This revision lowers the
"reachable" fraction (§5) and is the single most important honesty correction in
this document.

---

## 3. Keystone infrastructure build queue (the actual "what would it take")

Six cross-cutting stacks gate essentially everything, in dependency order.

### K0 — Spectral / functional-analysis substrate *(already the most mature)*

`PhysProof/Analysis/UnboundedOperator/` (29 files) carries an **in-house Stone's
theorem** (Mathlib lacks it), PVM integration, the spectral-measure stack, the
diagonal/multiplication-operator spectrum arc, and `hilbertSchmidt_isCompact`.
**What's left:** close the unbounded spectral theorem `T = ∫λ dE(λ)` and the
C₀-semigroup generator step. **Effort: M.** This single task is a **shared
dependency** of K1 (OS Hamiltonian `H≥0`), K2 (Coulomb spectrum), and K4
(Margolus-Levitin axiom retirement) — it is counted **once** here, and the
"6-month outcomes" below are contingent on it landing first.

### K1 — Constructive 4-D QFT & the Yang-Mills mass-gap stack

**Unlocks:** F17 (open core), F5's su(N) content, the 2D-YM exact solution,
asymptotic-freedom monotonicity; feeds F7's β₀ and F11/F12's hadronic pieces.
**Mathlib gives:** Haar measure (but *no* SU(N) characters, Peter-Weyl, or
Casimir), bounded/compact spectral theory, ODE machinery.
**Repo already has:** the single most-built keystone — genuine
`asymptotic_freedom_SUN` (sorry-free, `g→0` via real `Tendsto`),
`transferMatrix_gap_eq_massGap` for 2D YM, the Kotecky-Preiss criterion
(`ClusterExpansion.lean`), the Gell-Mann linear-independence table, sorry-free
Wightman/OS structures, and the honest conditional `YangMillsMassGap` apex.
**The gap, four kinds:**
- (A) **Mathematically open:** 4-D SU(N) constructive existence + positive gap =
  the Clay problem. `uv_stability` is conditional on a `BalabanStructuralPackage`
  hypothesis **and** carries an open `sorry` in its body even under that
  hypothesis (the `assert_no_sorry` guard was disabled 2026-06-11 when it reopened)
  — doubly incomplete, and correctly so. **Stays a sorry.**
- (B) **Textbook-unbuilt, XL:** a perturbative loop engine (shared with K2) to
  derive `β₀ = 11N/(48π²)` rather than assert it.
- (C) **Textbook-unbuilt, L:** SU(N) Peter-Weyl + character orthogonality + the
  irrep quadratic Casimir (`C₂(adjoint)=N`) — de-asserts the 2D-YM defs.
- (D) **Textbook-unbuilt, L:** infinite-dim Gaussian/cylindrical measures + Minlos.

**Feasibility: open-problem (core) / hard-but-tractable (periphery).**
**First bricks:** (1) **su(3) dim = exactly 8** — add the *span* half to the
existing independence in `Curvature.lean` (S). (2) **Wire** `asymptotic_freedom_SUN`
+ `betaCoefficient_SUN_pos` into `ConstructiveQFTTest`/`QCDTest` (S–M, honesty
win). (3) **Close** the unbounded spectral theorem (= K0, M). (4) **`Casimir.lean`
+ `PeterWeyl.lean`** — the highest-leverage non-open module (L). **Do not** attack
`BalabanStructuralPackage`.

### K2 — Perturbative QED / electroweak loop machinery

**Unlocks:** F7, F11, F10, the QED/EW part of muon g−2, and (with the new
electroweak Higgs-mechanism module below) the SM mass *relations*. **This stack is
*off* the Yang-Mills charter road** — the charter is constructive/non-perturbative;
this is a parallel build.
**Mathlib gives** a strong analytic base: **Γ/Β with full pole structure** (the
1/ε poles *are* Γ poles), Schwartz/tempered distributions, CliffordAlgebra,
Picard-Lindelöf for the RGE ODE. **Absent:** Kato-Rellich, Laguerre polynomials,
polylogs, and *any* Feynman-integral / dim-reg machinery.
**Repo already has:** genuine one-loop RG running (`runningCouplingInverse`,
`weinbergAngle_at_GUT` deriving `sin²θ_W=3/8` by `ring`), but β-coefficients are
*recorded numerals*; `EpsteinGlaser.lean` is a witness-shallow stub;
`ScalarField.onShellEnergy_sq` (`ω²=p²+m²`) is a reusable seed; Coulomb
self-adjointness is a conditional-form sorry blocked on Kato-Rellich.

**New finding (SM-spectrum backfill): the electroweak Higgs-mechanism module.**
The whole electroweak sub-cluster (W, Z, Higgs-mass, top-Yukawa relation, VEV) is
missing one in-house module: an SU(2)_L×U(1)_Y doublet scalar Φ with covariant
derivative, potential `V = −μ²|Φ|² + λ|Φ|⁴`, minimization to `v² = μ²/λ`, and
extraction of the quadratic mass terms. From that **one L-tier module** all of
`m_W = gv/2`, `m_Z = v√(g²+g′²)/2`, `m_W = m_Z cos θ_W`, `m_H² = 2λv²`, and (with a
Yukawa term) `m_f = y_f v/√2` fall out as genuine theorems. The repo's only Higgs
VEV today is the **SU(5) adjoint** (`SymmetryBreaking.gutBreakingVEV`, 24-rep,
GUT-scale) — wrong field and wrong scale for electroweak masses.

**Feasibility: hard-but-tractable** (electron/EW branches); the muon hadronic
VP/HLbL component is **open** (§4).
**First bricks:** (1) numeric constants in `PhysicalConstants.lean` (S). (2)
Derive β₀ color/Dynkin factors so the recorded SM `b_i` become *assembled*, and
certify `runningCouplingInverse` against Picard-Lindelöf (M). (3) **The electroweak
Higgs-mechanism module** → the m_W/m_Z/m_H *relations* (L). (4) `DiracGamma.lean`
+ the dim-reg master integral `∫dᵈk/(k²−Δ)ⁿ` on Mathlib's Γ (M–L, the analytic
heart of every one-loop amplitude).

### K3 — Lorentzian / GR strong-field geometry

**Unlocks:** F8, F9, F12 (Friedmann), F15 (Raychaudhuri) — the **highest-fan-out**
keystone, gating five clusters.
**Mathlib gives** a solid L0: `ContMDiff` manifolds, `TangentSpace`,
`VectorBundle`, **`IntegralCurve` + Picard-Lindelöf + Grönwall**, a 2025 abstract
`CovariantDerivative` scaffold, positive-definite `RiemannianMetric`. **Absent in
any prover:** an *indefinite* (Lorentzian) metric, Levi-Civita for it, Christoffel
symbols, Riemann/Ricci/scalar/Einstein tensors, the geodesic equation, the field
equations, and *any* named exact solution.
**Repo already has:** `JacobsonDerivation.lean` (genuine `SymBilinForm` calculus on
ℝ⁴, `minkowskiMetric`, `null_determines_tensor`, Einstein eqns *pointwise*),
`PoincareGroup.lean`, `DeSitterConstraints.lean` (the closest derived cosmology),
and `HorizontalLiftPicard.lean` (a proven ODE-on-bundle template the geodesic
equation should mirror).
**Feasibility: hard-but-tractable** — every layer is textbook geometry; the
obstruction is scale and the universal absence of Lorentzian geometry in provers.

**Audit-flagged tension to resolve before scheduling.** The √27 photon-ring node
is described both as "M-tier, reachable *without* the full Lorentzian-manifold
layer" (a single-variable calculus theorem on an *explicit* Schwarzschild line
element) and as the *output* of the K3 brick chain
`LorentzianMetric → LeviCivita → SchwarzschildChart → PhotonSphere`. **These are
two different routes.** Decide explicitly: either (a) prove √27 directly on a
hard-coded Schwarzschild metric component as a genuine fast win **decoupled** from
the abstract layer, or (b) route it through the abstract bundle/connection layer
for charter-compliance and reuse — in which case it inherits K3's full cost. The
cited external ~16K-line coordinate pipeline verifies `R_μν=0` *coordinate-wise
without* an abstract layer, which is evidence the abstract route is **larger**, not
smaller. Price the abstract Lorentzian-manifold layer as its own multi-month item.

**First bricks:** (1) `LorentzianMetric.lean` — signature `(−,+,+,+)`, inverse
metric, index raise/lower, causal-character predicate, reusing
`JacobsonDerivation`'s proven `minkowskiMetric`. (2) `LeviCivita.lean` — Koszul
uniqueness, Minkowski-flat first. (3) `SchwarzschildChart.lean` — Christoffels,
`R_μν=0`. (4) `PhotonSphere.lean` → `BlackHoleShadowTest` (per the route decision
above). (5) `FriedmannReduction.lean` — symbolic Friedmann from `G_μν` on FLRW +
the units bridge to `DeSitterConstraints` (ships independently of the strong-field
tower).

### K4 — Quantum-information / operator-algebra derivations

**Unlocks:** F1, F2, F6, and the QM root of F3 (MT/Lloyd). **Best
effort-to-payoff keystone** — Mathlib's base is unusually strong here.
**Mathlib gives:** `CStarAlgebra (E →L[ℂ] E)`, the **C\*-identity** `‖x⋆*x‖=‖x‖²`
and `IsSelfAdjoint.spectralRadius_eq_nnnorm` (the Tsirelson SOS engine),
`InnerProductSpace.TensorProduct`, Cauchy-Schwarz. **Absent:** concrete Pauli
matrices, Bell/GHZ vectors, the Tsirelson inequality, quantum Fisher information,
Haar/Bloch averaging.
**Repo already has:** the sorry-free `Robertson uncertainty_principle` (the MT
root), the sorry-free measure-theoretic `chsh_inequality` (`S≤2`), the genuine
`vonNeumannEntropy_le_log_finrank` (Holevo qubit ceiling), and the
`QuantumInfoBridge` importing the Lean-QuantumInfo dependency (which proves
`no_cloning` sorry-free but is **not yet wired** in). **Hygiene item:** that dep is
an *unpinned local path* with cornerstone sorrys (`fidelity_le_one`, HSW capacity).
**Feasibility: hard-but-tractable.** *No layer is open physics.*
**First bricks:** (1) **Tsirelson** `‖C‖≤2√2` via the SOS identity
`C²=4−[A₀,A₁][B₀,B₁]` + the spectral-radius chain (M, the cleanest assert→derive
upgrade in the suite). (2) **Wire `no_cloning`** (S). (3) `Pauli.lean` — X/Y/Z +
Bell singlet + GHZ over `TensorProduct` (M, reusable across Mermin, superdense,
HOM). (4) Holevo wrapper `χ≤log₂d` (S). (5) MT from Robertson (M).

### K5 — Condensed-matter many-body

**Unlocks:** F13 (analytic constants) and F14 (topological Hall) — splits sharply.
**Mathlib gives** the BCS analytic core (**`Real.eulerMascheroniConstant`**,
digamma, `tanh`) and the Casimir number-theory core
(`riemannZeta_neg_nat_eq_bernoulli` ⇒ ζ(−3)=1/120, Abel summation). **Absent:**
*all* of the topological layer — no Chern classes, no de Rham/Stokes for forms, no
winding-number module, no Landau-level spectrum, no index theorem.
**Repo already has:** the genuine spectral-gap substrate (`HasBandGap`,
`ssh_has_band_gap`), `BravaisLattice.reciprocalBasis_dual`, the Casimir seed
`HO_ground_state_energy`; `BlochTheory.lean` **explicitly flags** the Berry
connection/Chern number as future work.
**Feasibility: hard-but-tractable.**
**First bricks:** (1) **`BCSGapRatio.lean`** — `2Δ(0)/k_BT_c = 2e^{γ_E}/π ≈ 3.528`
on Mathlib's Euler-Mascheroni + tanh (M, the cleanest CM win). (2)
`CasimirModeSum.lean` — Dirichlet mode quantization + ζ/Abel-Plana →
`F/A=π²ħc/240d⁴` (L, Mathlib carries the hard part). (3) `JosephsonRelation.lean`
— condensate-phase ODE + winding → `Φ₀=h/2e` (M). (4) `BerryConnection.lean` —
define Berry connection/curvature on the existing `BandStructure`, Chern number
*stated and left sorry'd* (plants the flag without over-claiming the XL TKNN work).

### K6 — Holographic entropy bounds & discrete quantum gravity

**Unlocks:** F4 (cheaply), F15 (with K3), the Solar Bekenstein capacity, A2's
non-vacuity, and the pregeometry dimension/area nodes.
**Mathlib gives** the order theory for causal sets, full Γ/Β for Myrheim-Meyer, a
genuine KL divergence (`mul_log_le_klDiv`, the seed of Casini's argument), and
`VonNeumannAlgebra.Basic` + `StandardSubspace` (a modular precursor — but no
modular operator/flow/relative entropy).
**Repo already has** the **crown jewel** `DeSitterConstraints.lean`
(`S=3π/(GΛ)`, `T=H/2π`, `S=A/4G` all derived sorry-free by `field_simp+ring`), and
— per the discrete-QG backfill — three more **genuinely-derived** discrete
quantities the validation layer merely re-asserts: the **Benincasa-Dowker 2-chain
action = 6** (`bdAction_2d_chain_example`, a real kernel computation), the
**spin-½ Casimir = 3/4** (`casimirEigenvalue 1`, genuine def `j(j+2)/4`), and the
**LQG area gap** (`area_gap`, `areaSpectrum_discrete`, all sorry-free). The
Myrheim-Meyer/Malament/BD-continuum content is honest opaque-Prop axioms (correctly
*not* discharged).
**The gap, three depths:** spatial Poisson point process (L4); the
Lorentzian-geometry + Raychaudhuri stack (L5 = K3); and Tomita-Takesaki modular
theory + relative entropy + the Hawking-temperature derivation (L6 — what stands
between the *asserted* 2π/(1/4) coefficients and Casini/Hawking *derivations*; the
Barbero-Immirzi γ is downstream of this black-hole-entropy match).
**Feasibility: hard-but-tractable.** *No core entropy-bound derivation is open
physics.*
**First bricks:** (1) **The units/log10 bridge** wiring `DeSitterConstraints` to
the `BoussoBoundTest`/`CMBTest` log10 literals at measured Λ/H0 (**S, the single
best effort-to-payoff move in the keystone**). (2) **Wire** the BD-2-chain,
Casimir, and area-gap values to their existing theorems (S, harvest). (3)
Myrheim-Meyer 2D fraction + `f(d)` closed form on Mathlib's Γ (M). Defer the
modular layer until Mathlib's `StandardSubspace` matures.

---

## 4. The physically-open set (cannot be "built" on any timeline)

These are **open problems of physics or mathematics**, not unformalized textbook
results. The honest move is a typed `sorry` with the type signature preserved —
exactly as the project already does for `BalabanStructuralPackage`,
`HonestGaps.lean`, and `ChiangTest.lean`.

**Clay-hard / constructive-QCD (F17):**
- **4-D SU(N) Yang-Mills constructive existence + positive mass gap** — the Clay
  problem. `ContinuumMassGap` + `yang_mills_continuum_limit` carry it
  conditionally; `uv_stability` is conditional on `BalabanStructuralPackage` *and*
  open in its body (§3, K1).
- **Proton / neutron / meson masses from first principles** (`ParticleZooTest`,
  `QCDTest.proton_mass_supports_gap`) — QCD spectrum eigenvalues; the GeV *numbers*
  exist only via lattice Monte Carlo.
- **0++ glueball mass = the SU(3) gap** (`GlueballTest`) — `m(0++)>0` in 4-D is
  unsolved.
- **Muon g−2 hadronic vacuum polarization / light-by-light** — no closed-form
  first-principles route; the SM number rests on measured e⁺e⁻ data or lattice
  numerics. **The live open problem is the lattice-vs-data-driven HVP
  determination** (BMW vs CMD-3 vs the 2025 White Paper), *not* a stable 5σ
  anomaly (§1).

**Free parameters of the Standard Model (F16) — no theory predicts these (~38
nodes, the largest open bucket):**
- **All lepton and quark mass values** (electron/muon/tau, u/d/s/c/b/top) — free
  Yukawa couplings; `m_f = y_f v/√2` is the textbook *relation* (derivable, L), the
  *values* are not. The chiral-PT mass *ratios* (m_d/m_u, m_s/m̂ via GMOR/Leutwyler)
  are genuinely derivable but need an entire in-house χPT layer (XL).
- **Higgs mass m_H and self-coupling λ** — free; `m_H²=2λv²` is the relation.
- **α, α_s, Newton's G, proton charge radius r_p** — measured inputs / QCD-emergent.
- **CKM/PMNS mixing-angle magnitudes** and the **Jarlskog value** J≈3×10⁻⁵ —
  products of free Yukawas. *The unitarity row-sums and rephasing-invariance
  structure ARE derivable (F5, M); only the magnitudes are open.*
- **Absolute neutrino mass scale, solar splitting Δm²₂₁, the 3-generation count**
  — free inputs; the oscillation formula and the `N_ν` extraction are derivable.

**Other genuine open problems:**
- **Cosmological-constant VALUE** `Ω_Λ≈0.68` — the "worst prediction in physics."
  *The flatness sum rule is S-derivable; the value is open.*
- **Cosmological lithium-7 problem** (`BBNDeuteriumTest`) — unresolved factor-3
  discrepancy, honestly encoded today as a disjointness theorem with `pass:false`.
- **He-4 λ-point T_λ=2.1768 K** (`CondensedMatterClassicsTest`) — a 3D
  strongly-interacting superfluid critical temperature; QMC-only.

**Adjacent caveats (formalization-open, not closed-form):** the full CMB **H0
forward model** is a CAMB/CLASS-class Boltzmann code + MCMC fit; **nonperturbative
hadronic matrix elements** are lattice-dependent.

---

## 5. Tiered effort totals and the fast wins

Bucketing all 224 nodes by the effort of their *family* (a node inherits its
keystone's tier). **Counts are approximate** — several files carry mixed-tier
nodes — and are reconciled here to sum to 224 / 100 %.

| Tier | Meaning | ~Nodes | ~Frac | What's in it |
|---|---|---|---|---|
| **S** | Days; wiring or one analytic identity | ~30 | 13% | F1 (Bell wiring), F4 (de Sitter units bridge), F18 metatheory, Holevo wrapper, su(3) span, **BD-2-chain/Casimir/area-gap wiring**, no-cloning wiring |
| **M** | Weeks; one focused module, keystone exists | ~40 | 18% | F2 (Tsirelson, Mermin, MT), F5 (kinematic/group), F6 (HBT, BMV), BCS 3.528, Weinberg-angle running, Higgs VEV from G_F, Rydberg from α, graviton/LIV |
| **L** | Months; one keystone module first | ~50 | 22% | F3 (stat-mech — see caveat), F8 (Schwarzschild bounds), F12 (Yp, CMB blackbody), F13 (Casimir, Josephson), **electroweak Higgs-mechanism module → m_W/m_Z/m_H relations** |
| **XL** | Many months–years; large unbuilt stack | ~58 | 26% | F7 (loop engine), F9 (GW radiation), F10/F11 (renormalized QED), F14 (topological Hall), F15 (modular/Raychaudhuri), abstract Lorentzian layer |
| **OPEN** | Unbounded — no known timeline | ~46 | 21% | F16 (~38: SM free parameters + cc value) + F17 (~8: proton/glueball/muon-hadronic) + Li-7, T_λ, H0 forward model |

Totals: ~224 nodes, ~100 %. **Reachable (S/M/L) ≈ 120 nodes ≈ 54 %** — roughly
**half** the suite, *not* two-thirds. The XL tier (~26 %) is textbook physics behind
three large unbuilt stacks; the OPEN tier (~21 %) cannot be derived on any known
timeline and must stay honest sorrys.

**F3/stat-mech caveat (audit):** Mathlib has **essentially no statistical-mechanics
infrastructure** — no partition function / Gibbs measure for physical ensembles, no
fluctuation theorem, no thermodynamic-limit machinery. Landauer's `kT ln 2` from
first principles needs the canonical ensemble + a free-energy argument, *not just*
the in-repo Shannon entropy. A rigorous Jarzynski/Crooks fluctuation theorem is
itself research-grade-to-formalize (no prior art). So F3's "L" label is optimistic:
it is an L-keystone build **plus** a possibly-XL fluctuation-theorem sub-brick.
Landauer does **not** close "for free" once Shannon is in hand.

**The fast wins — S/M nodes genuinely derivable now, in leverage order:**

1. **Wire `chsh_inequality` into the Bell node** (S) — `S≤2` is *already proven*;
   the node just needs to cite it. Pure honesty upgrade, zero new math.
2. **de Sitter units/log10 bridge** (S) — `S=3π/(GΛ)`, `T=H/2π` *already derived
   symbolically* in `DeSitterConstraints`; plug in measured Λ/H0. **The single best
   effort-to-payoff move in the entire suite.**
3. **Wire the discrete-QG trio** (S) — BD-2-chain action = 6, spin-½ Casimir = 3/4,
   LQG area gap are *already real theorems* in `Pregeometry/`; shrink the validation
   `Set.Icc` to the exact proved value.
4. **Tsirelson `S≤2√2`** (M) — all Mathlib pieces present; one-page SOS argument.
   *Highest-value derivation in quantum information.*
5. **su(3) dim = exactly 8** (S); **Holevo `χ≤log₂d`** (S, wrap the genuine
   vN-entropy theorem); **wire `no_cloning`** (S).
6. **BCS gap ratio 3.528** (M) — collapses to `2e^{γ_E}/π` on Mathlib's
   Euler-Mascheroni constant.
7. **Higgs VEV from G_F** (M) and **Rydberg R∞ from α, m_e** (M) — closed-form
   chains from already-encoded measurements.
8. **√27 photon ring** (M, *if* decoupled from the abstract Lorentzian layer per
   §3) and **MT from Robertson** (M).

These convert **~15–20 nodes** from asserted to derived in the first weeks, no
keystone older than K0 required.

---

## 6. Recommended sequencing

This harvests existing genuine theorems and the strong-Mathlib keystones (K4, K6)
**before** opening any XL stack. It extends, not replaces, the
`docs/YANG-MILLS-CONSTRUCTION.md` charter: every brick is an in-house build, Mathlib
treated as a peer.

**Month 1 — Pure wiring + the units bridge (S-tier harvest).** de Sitter units
bridge; wire `chsh_inequality` into Bell; wire the discrete-QG trio
(BD/Casimir/area-gap); wire `no_cloning` + Holevo wrapper; su(3) dim = 8; wire
`asymptotic_freedom_SUN` into validation. *Outcome: ~14–16 nodes promoted, zero new
mathematics — pure honesty consolidation.*

**Months 2–3 — High-Mathlib keystones (K4, then K5 brick 1).** Tsirelson `2√2`;
`Pauli.lean` (unlocks Mermin/GHZ, superdense); MT from Robertson; BCS gap ratio
3.528; Josephson `Φ₀=h/2e`; Higgs VEV from G_F; Rydberg from α; close the Weinberg
running. *Outcome: ~12 more nodes; the operator-algebra cluster and CM analytic
constants go derived.*

**Months 3–4 — Close K0, open K3 with a demonstrator.** Finish the unbounded
spectral theorem (K0) — retires the ML axiom, unblocks the OS Hamiltonian. Decide
the √27 route (§3) and build it; if decoupled, ship it as a fast win, else begin
`LorentzianMetric → LeviCivita → SchwarzschildChart`. COW neutron phase in parallel.

**Months 4–6 — Stat-mech keystone + Casimir/Myrheim wins.** Build the
canonical-ensemble layer (gates Landauer + Szilard + Solar rate together — but see
the F3 caveat: the fluctuation-theorem sub-brick may push past the window).
`CasimirModeSum.lean`; Myrheim-Meyer 2D + `f(d)`; `FriedmannReduction.lean`
symbolic; begin the electroweak Higgs-mechanism module.

**First half-year, honestly bounded:** the months-1–3 wiring + M-tier harvest
reliably derives **~25–30 nodes**. The months-4–6 total depends on the stat-mech
and Casimir **L-builds landing inside the window** — best case adds ~10–15 more, so
a traceable first-half-year figure is **~35–45 nodes**, with the back-loaded
L-builds as the variance source (not ~50–70).

**Long-horizon (XL and open):** K2 perturbative loops (dim-reg master integral →
Dirac vertex → `F₂(0)=α/2π`); K3 full radiation layer (quadrupole/Peters-Mathews +
PN two-body — the merger phase stays numerical-relativity territory; honest target
is inspiral chirp + ringdown QNMs); the abstract Lorentzian-manifold layer as its
own multi-month item; K5 topological layer (Berry → Chern → TKNN, FQHE at the
research frontier); K6 modular layer (Tomita-Takesaki, pending Mathlib's
`StandardSubspace`). **The OPEN set (F16/F17) is never scheduled** — permanent
typed sorrys, same discipline as `HonestGaps`/`ChiangTest`.

---

## 7. Bottom line — what it would take, quantified

- **~13 % (~30 nodes) are days of work** — almost pure wiring of theorems the repo
  *already proves* (the Bell LHV ceiling, the de Sitter entropy/temperature laws,
  the BD-2-chain/Casimir/area-gap discrete quantities, the Holevo ceiling). This is
  consolidation, not research: it makes already-genuine mathematics *load-bearing*
  in the validation layer.

- **~18 % (~40) are weeks each** — one focused module apiece on an *existing* or
  *strong-Mathlib* keystone: Tsirelson, the Pauli/Bell/GHZ algebra, BCS 3.528, the
  Higgs VEV, the kinematic/group-theory relations. No XL stack required.

- **~22 % (~50) are months each** — gated on *one* keystone module built first but
  textbook-tractable: the stat-mech ensemble (with the fluctuation-theorem caveat),
  the Casimir mode sum, the Schwarzschild-geodesic bounds, the electroweak
  Higgs-mechanism module.

- **~26 % (~58) are the genuine multi-month-to-years frontier** — gated on three
  large unbuilt stacks: the perturbative loop engine (K2), the Lorentzian-geometry
  + radiation layer (K3, highest fan-out, **no precedent in any proof assistant**),
  and the topological/modular theory (K5/K6). Textbook physics throughout — nobody
  doubts the answers — but each is comparable in scale to the AWARENESS or
  constructive-QFT arcs.

- **~21 % (~46) are unbounded** — the SM free parameters (all mass values, mixing
  angles, neutrino masses, generation count, α, G), the cosmological-constant value,
  the proton/glueball mass gap (= the Clay problem), the muon hadronic contribution,
  and Li-7/T_λ. **These cannot be built on any known timeline.** Their honest
  representation is a typed `sorry` that preserves the strength of the statement —
  and the project already does exactly this.

**In one sentence:** roughly **half of the 224 nodes (~54 %, the S/M/L tiers) is
reachable with a disciplined in-house build campaign — the first half-year
realistically derives ~35–45 of them by harvesting existing theorems and the
high-Mathlib keystones (K0, K4, K5, K6)** — about **a quarter is genuine multi-year
frontier formalization** behind three large stacks the charter already commits to
building, and about **a fifth is genuinely open physics that must remain an honest
`sorry`.** The single most strategic investment is **K3 (Lorentzian geometry)** —
it gates five clusters and exists nowhere in the proof-assistant world — while the
single best *first* move is the **de Sitter units bridge**, which costs an afternoon
and promotes several nodes by wiring mathematics PhysProof has already proven.

---

## Execution pass 1 (2026-06-19) — first derivations landed

The first build-verified pass through the fast-win tier. Everything below
typechecks in the full `lake build` (0 errors, 7212 declarations, all linters
pass), adds **0 new sorrys and 0 new axioms**, and was emitted to the live feed
as it landed.

| Target | Tier | What landed | Status |
|---|---|---|---|
| **Myrheim-Meyer closed form** | S | Defined the canonical `mmRatio d = d!·(d-2)!/(4·(2d-2)!)` and **derived all five published values** `f(2)=1/4, f(4)=1/60, f(5)=1/224, f(6)=1/840, f(7)=1/3168` from it (`mmRatio_two…seven` + `mm_ratio_dim{2,4,5,6,7}_eq_closed_form`, 11 theorems across `MyrheimMeyerTest.lean` + `MyrheimMeyerHighDimTest.lean`). The values are no longer asserted literals — they are one closed form instantiated. | ✅ built |
| **Data-hygiene fix (MM estimator)** | — | Fixed the silent two-estimator conflation: the d=2 docstring derived f(2) via the **causal-fraction** formula `Γ(d+1)Γ(d/2)/(4Γ(3d/2))` while d=4..7 used **chain-abundance**; they agree at d=2 (1/4) but diverge at d=4 (1/20 vs 1/60). Now one canonical `mmRatio` (chain-abundance) with an explicit distinguishing NOTE. | ✅ |
| **BCS gap ratio** | M | New module `Physics/CondensedMatter/BCSGapRatio.lean`: defines `bcsGapRatio := 2π·e^{−γ_E}` and proves `bcsGapRatio ∈ [11/5, 252/65]` from Mathlib's `γ_E ∈ (1/2,2/3)` + `quadratic_le_exp` + `exp_one_lt_d9` + π bounds. Band is wide by necessity (Mathlib's loose γ), honestly documented. Wired into `SuperconductorTest` (`bcs_gap_ratio_matches_derived`): the measured window `[3.50,3.56]` is contained in the derived band. The theoretical bound is now a theorem, not a hand-entered 3.528. | ✅ built + wired |
| **Tsirelson operator core** | M (partial) | New module `Physics/Quantum/TsirelsonBound.lean`: `norm_le_two_sqrt_two_of_normSq_le_eight` proves any self-adjoint `C` with `‖C·C‖ ≤ 8` has `‖C‖ ≤ 2√2`, via the C\*-identity `IsSelfAdjoint.norm_mul_self`. This is the genuine operator content the existing `BellTheorem.tsirelson_bound` lacked (it had only the arithmetic `2√2=√8`). Remaining brick: the SOS identity `C²=4−[A₀,A₁][B₀,B₁]` (the algebra is verified correct by hand; the noncommutative tactic closure is the next step). | ✅ core built; SOS identity queued |

**Realized this pass:** ~7 node-bounds moved from *asserted* toward *derived*
(the 5 Myrheim-Meyer ratios + the BCS ratio + the Tsirelson operator step), 2 new
dashboard nodes (`bcs_gap_ratio`, `tsirelson_operator_bound`; node count
290 → 292), and 1 correctness/data-hygiene fix. Node graph (`.sorry-db`,
`.module-import-graph.json`) and audit DB regenerated; graph-audit clean (0
errors).

**Methodology note (honesty).** A research agent's BCS lower-bound derivation had
a direction error (the quadratic bound gives the *upper* bound on `e^{−γ}`, not
the lower); it was caught and corrected before building — the lower edge is routed
through `e^{γ} < e^1 < 2.7182818286`. Two of the originally-listed "fast wins"
turned out to be **already done** in the repo (`wire-chsh`: the Bell node already
composes `chsh_inequality` via `hensen2015_chsh_long_chain`), confirming the
"verify wiring status before editing" discipline.

**Queued for the next pass (researched, plans grep-verified, not yet built):**
the full Tsirelson SOS identity; the de Sitter units/log10 bridge; the Holevo
`χ ≤ log₂ d` wrapper; the `no_cloning` wiring; su(3) `dim = 8` (span half); the
Higgs VEV `v = (√2 G_F)^{−1/2}` chain; the Rydberg `R∞ = α²m_e c/2h` relation.
These remain S/M-tier and reachable; they are the content of execution pass 2.

---

## Execution pass 2 (2026-06-19, s675) — the queued S/M tier landed

All seven pass-2 items above shipped in commit `f7de44cc2`, build-verified
(full `lake build`, 8614 jobs, 0 new sorrys, 0 new axioms): the **full Tsirelson
`‖C‖≤2√2` via the SOS identity** (`Physics/Quantum/TsirelsonBound.lean`,
`chsh_tsirelson_ceiling`), the **de Sitter entropy band**
(`CyclicUniverseTest.lean`), the **Higgs VEV from G_F** (`HiggsTest.lean`,
`higgs_long_chain_electroweak_hierarchy_via_quartic`), the **Rydberg energy from
α·m_e** (`FundamentalConstantsTest.lean`), the **Holevo qubit ceiling = log₂ d**
(`InformationTheoryBenchmarksTest.lean`), the **structural no-cloning**
(`QuantumCloningTest.lean`), and the **su(3) dim = 8 span** (`Curvature.lean`).
(The "not yet built" note above is the pre-s675 state; pass 2 is complete.)

## Execution pass 3 (2026-06-19) — three M-tier fast wins (CM, QM, GUT)

A second harvest pass, build-verified (full `lake build`, **8616 jobs**, all
linters pass, **0 new sorrys, 0 new axioms** — all new declarations depend only
on `[propext, Classical.choice, Quot.sound]`). A 3-investigator read-only recon
workflow produced executable derivation plans, each then implemented and
build-gated inline.

| Target | Tier | What landed | Status |
|---|---|---|---|
| **Josephson flux quantum Φ₀ = h/(2e)** | M | New module `Physics/CondensedMatter/JosephsonRelation.lean`: `condensate_singlevalued_iff` — the genuine winding `iff` (`exp(i·(q/ℏ)Φ)=1 ↔ (q/ℏ)Φ=2πn`) proved from Mathlib's `Complex.exp_eq_one_iff`; `flux_quantized` (Φ = n·2π/(q/ℏ)); `flux_quantum_cooper_pair` (the `2e` fixes `h/2e`); and `fluxQuantumFemtoWeber_mem_band` (CODATA-exact `h/(2e) ≈ 2.0678 fWb ∈ [2.06,2.08]`). Wired into `JosephsonTest` via `flux_quantum_matches_derived`. The Cooper-pair charge `2e` and quantization *structure* are now theorems, not a docstring literal. | ✅ built + wired |
| **Mandelstam–Tamm / Lloyd QSL coefficients** | M (constant) | New module `Physics/Quantum/MandelstamTammConstant.lean`: closed forms `mtSaturationCoefficient := π/2` and `lloydCeilingCoefficient := 2/π`, each proved into a kernel-checked band from `Real.pi_gt_d4`/`pi_lt_d4`; exact inverse identity `mt_lloyd_product_eq_one : (π/2)·(2/π)=1`. Wired into `QuantumSpeedLimitTest` (MT, ML, Lloyd all `*_matches_derived`). **Honest scope:** derives the *constant* π/2, NOT the physical inequality `τ·ΔE ≥ πℏ/2` (needs a general Ehrenfest bridge — the in-repo `ehrenfest` is degenerate — + a fidelity ODE; left open). | ✅ built + wired |
| **Weinberg-angle running band** | M (partial) | Promoted the anonymous `example` in `Physics/GUT/CouplingUnification.lean` to the named `weinbergAngle_running_MZ_band` (`weinbergAngle_running 59.0 29.6 ∈ [0.231,0.2315]`), the output of the in-house running formula whose GUT limit `3/8` is derived (`weinbergAngle_at_GUT`). Wired into `GUTTest` via `weak_mixing_angle_matches_derived`. **Honest scope:** PARTIAL — the input couplings (59.0, 29.6) and β-coefficients are recorded experimental numerals, so this is the formula's value at measured inputs, NOT an end-to-end running of 3/8 down to M_Z (K2 loop stack, open). | ✅ built + wired |

**Realized this pass:** ~7 node-bounds moved from *asserted* toward *derived*
(flux quantum + winding structure; MT, ML, Lloyd QSL coefficients; the Weinberg
band), 3 new dashboard modules (`josephson_relation`, `mandelstam_tamm_constant`,
plus the promoted Weinberg theorem). One genuine gotcha recorded: `ring` cannot
divide by `Complex.I` (it treats `I` as an opaque atom, unaware of `I²=-1`), so
`linear_combination -I·hn` fails — cancel `I` explicitly via
`mul_left_cancel₀ Complex.I_ne_zero` after rewriting the RHS to `I·(2π·n)`.

**Methodology note (honesty).** Two of the three landings carry explicit
in-module scope boundaries (MT derives the *constant* not the *inequality*;
Weinberg is a *partial* upgrade at recorded inputs). These are not defects —
they are the witness-depth ladder applied honestly: a derived bound is earned by
proving the original claim and naming exactly how far the derivation reaches.

---

## Dashboard accuracy pass (2026-06-20) — counting the campaign without gaming it

A live `⊢ N derived` header chip now counts the campaign's derived node-bounds —
the `*_matches_derived` cross-reference theorems, greppable from source by
`push-dashboard.sh` (nested in `sorry_db` to survive the `/api/sync` whitelist),
so it self-updates each pass. Making it *accurate for the whole campaign* (not
just the conveniently-named subset) ran through an 8-candidate adversarial recon
that asked, for each non-band-named derivation, "would a `*_matches_derived` here
be genuine, or metric-gaming?" The result is the honest part:

**Added / normalized to the convention (genuine measured-value-in-derived-band):**
- **de Sitter entropy** — added `de_sitter_entropy_log10_matches_derived`
  (`CyclicUniverseTest`): Gibbons-Hawking `S_dS = 3π/(GΛ)` at measured Λ derives
  `log₁₀ S_dS ∈ [120,125]` ⊆ node window `[118,126]`, measured 122±1 consistent.
- **Higgs VEV** — renamed the existing genuine `higgs_vev_matches_fermi_derivation`
  → `higgs_vev_matches_derived` (it was real all along, just off the naming
  convention, so the grep had missed it).

Count: **6 → 8** (BCS, flux-quantum, MT, ML, Lloyd, Weinberg, + de Sitter, Higgs),
all build-verified (full `lake build`, 8617 jobs).

**Honestly EXCLUDED (the recon flagged each as gaming if forced):**
- **Myrheim-Meyer** (5 dimension ratios), **Rydberg**, **su(3) dim = 8** — derived,
  but **no empirical measurement node** (theoretical self-diagnostics, or a
  different-observable measurement with no shared band). MM already has the
  *stronger* exact-equality wiring `mm_ratio_dimN_eq_closed_form`; a band would
  restate one rational twice.
- **no-cloning** — the `5/6` optimal-cloning ceiling is still an **asserted**
  literal; only the *structural* `no_cloning` (a falsifier ruling out `F = 1`) is
  derived, which is not a measured-value-vs-band.
- **Holevo** (`χ ≤ log₂ d`) and **Tsirelson** (`‖C‖ ≤ 2√2`) — genuine derivations,
  but a **ceiling / exact-equality**, not a measured value inside a derived band
  (Holevo's only number is the trivial `log₂2 = 1`; measured CHSH sits strictly
  *below* Tsirelson, sharing no tight band). Their honest witness-depth wirings
  already exist under their own idiom-appropriate names.

The principle: the chip **undercounts the campaign rather than overstate it**. A
derivation is counted only when it is genuinely "a measured value inside a
first-principles-derived band"; the other-idiom derivations are real witness-depth
work but are tracked under their own names, not folded in to inflate a headline.
The chip's explainer modal states this scope in full.

---

## Execution pass 4 (2026-06-20, s676) — the Pauli substrate (F2 keystone, part 1)

Pass 4's first landing is the **single-qubit Pauli algebra** — the concrete
operator substrate that the F2 quantum-ceilings cluster (Mermin/GHZ, CHSH/
Tsirelson, superdense) needs before any of *their* constants can move from
asserted to derived. New module **`PhysProof/Physics/Quantum/Pauli.lean`**
(sorry-free, axiom-clean — every declaration depends only on `[propext,
Classical.choice, Quot.sound]`; full `lake build` **8617 jobs**, all linters
pass).

| Target | Tier | What landed | Status |
|---|---|---|---|
| **Pauli matrix algebra** | M (part 1 of Mermin/CHSH) | `σI/σX/σY/σZ` as concrete `Matrix (Fin 2) (Fin 2) ℂ` (`!![…]` literals), with 23 theorems proved from Mathlib matrix multiplication: involutions `σi*σi = 1` (eigenvalues `±1`); the cyclic law `σxσy = i·σz`, `σyσz = i·σx`, `σzσx = i·σy` (the `ε_{ijk}` structure constant made concrete) + reversed `σyσx = −i·σz`; the `su(2)` commutator `[σx,σy] = 2i·σz`; the Clifford anticommutators `{σi,σj} = 0` (i≠j); Hermiticity `σiᴴ = σi` (genuine observables); tracelessness `tr σi = 0`, `tr 1 = 2`; and the spin-½ Casimir `σx²+σy²+σz² = 3·1` (`S² = (3/4)·1 = s(s+1)` for `s=½`, derived from the three involution laws). | ✅ built (substrate; not yet a wired `*_matches_derived`) |

**Honest scope (the part that matters).** This pass lands the **substrate, not
a wired node-bound** — the `⊢ N derived` chip does **not** tick this pass. The
F2 ceilings it unlocks (Mermin quantum value `4` vs LHV `2`; CHSH `2√2`) are
still **asserted `Measurement` literals** in `MerminGHZTest.lean` / `BellTest.lean`,
because deriving them needs the *next* brick: the 2-/3-qubit tensor
(`⊗ₖ`/Kronecker) construction — concrete `X⊗Y⊗Y`-style operators, the Bell
singlet / GHZ state vectors, and an expectation `⟨ψ|M̂|ψ⟩`. The single-qubit
algebra here is the precondition for all of them, and for instantiating the
already-proved **abstract** C\*-algebra ceiling `PhysProof.Tsirelson.chsh_tsirelson_ceiling`
at a concrete Pauli-built CHSH operator. Recorded as part 1 so the campaign
ledger shows the substrate landing distinctly from the constant-wiring it
enables — a derived bound is earned by proving the original claim, and the
original claim here (the Pauli multiplication table) is fully proved; the
*constants* it feeds are honestly still open.

**Pass 4 part 2 (carry-forward).** Build `Physics/Quantum/PauliTensor.lean` (or
extend this file): two-qubit `⊗ₖ` observables + cross-subsystem `Commute (A⊗1)
(1⊗B)` + involution lift `(A⊗1)² = 1`; the Bell singlet `|ψ⁻⟩` and `⟨ψ⁻|Z⊗Z|ψ⁻⟩
= −1` (derives `BellTheorem.quantumCorrelation_singlet` at θ=0); then instantiate
`chsh_tsirelson_ceiling` concretely and/or compute `⟨GHZ|M̂|GHZ⟩ = 4` to wire
`mermin_quantum_value_matches_derived`. The Mermin 8-dim computation is the
heaviest; the 4×4 singlet correlation is the tractable next step.

**Recon note.** A 2-investigator read-only workflow (in-house consumers +
Mathlib 2×2-matrix cookbook) confirmed: nothing qubit/Pauli/Bell/GHZ exists in
`Physics/Quantum/` (this is genuinely first); an unrelated `pauliMatrix : Fin 4 →
Matrix …` lives in `QFT/Axioms/PoincareGroup.lean` for the SL(2,ℂ)↔Minkowski iso,
deliberately **not** imported (it would invert the dependency — Quantum/ is more
foundational than QFT-axioms). Mathlib's `!![…]` `fin_two` lemmas (`mul_fin_two`,
`one_fin_two`) are default-`simp`, so every proof reduces to `ext i j; fin_cases
i <;> fin_cases j <;> simp [σ-defs]` (+ `Complex.I_mul_I` for `σy²`, `Complex.conj_I`
for `σy` Hermiticity).

---

## Execution pass 5 (2026-06-22, s686 cont.) — the Mermin quantum value goes asserted→derived

Pass 4 (s676) landed the Pauli **substrate** but explicitly **did not** tick the
`⊢ N derived` chip: the F2 ceiling `M = 4` was still an asserted `Measurement`
literal in `MerminGHZTest.lean`, because deriving it needed the 3-qubit tensor
construction. Sessions 680–686 built exactly that — concrete `XYY/YXY/YYX/XXX`
Kronecker operators (`Physics/Quantum/MerminGHZ.lean`), the all-versus-nothing
identity (s682), joint measurability (s683), the operator GHZ theorem (s684), and
finally the **state value** `merminOp *ᵥ ghzState = 4 • ghzState` (`mermin_ghz_value`,
s686). Pass 5 closes the loop: it **wires** that derivation into the validation node.

| Target | Tier | What landed | Status |
|---|---|---|---|
| **Mermin quantum value `M = 4` asserted→derived** | M (F2 part 2, the wiring) | Three theorems added to `Validation/QuantumInfo/MerminGHZTest.lean` (axiom-clean — `[propext, Classical.choice, Quot.sound]`): `ghzState_ne_zero` (the GHZ state is a genuine nonzero vector — its `\|000⟩` component is `1`); `mermin_ghz_eigenvalue_unique` (`4` is **the** eigenvalue — any `c` with `M\|GHZ⟩ = c\|GHZ⟩` equals `4`, read off the nonzero `\|000⟩` component); `mermin_quantum_value_matches_derived` (the benchmark literal `mermin_ghz_qm_ideal.value = 4`, cast to ℂ, **is** that unique kernel-derived eigenvalue). This is the missing **part 5** (cross-reference theorem) of the `TestablePrediction` scaffold for this file. | ✅ built + wired |

**Falsifiability — empirically confirmed.** The honesty claim "the dashboard `4`
is derived, not asserted" was tested by flipping `value := 4` → `value := 3`: the
build **fails** (`mermin_quantum_value_matches_derived` can no longer prove its
`hval : (3 : ℂ) = 4` step, and `mermin_quantum_classical_gap` breaks). The literal
is genuinely locked to the operator computation, not a citation. This is the
`TestablePrediction` Popper-falsifier property realized at the *derivation* level.

**Second landing (same session) — the Bell singlet's operator-level correlation.**
A 4-agent read-only recon ranked three pass-5 candidates; the Bell singlet was the
on-theme continuation (reuses the s686 `vKron`/`kron_mulVec_vKron` bridge directly).

| Target | Tier | What landed | Status |
|---|---|---|---|
| **Bell singlet `⟨σZ⊗σZ⟩ = −1` (operator ↦ formula)** | M (F2, the singlet operator) | σZ basis actions (`σZ_mulVec_e0/e1`) + the singlet `singletState = \|01⟩−\|10⟩` + `ZZ_mulVec_singlet` (`(σZ⊗σZ) *ᵥ \|ψ⁻⟩ = −\|ψ⁻⟩`) added to `MerminGHZ.lean`; cross-reference trio in `BellTest.lean` (`singletState_ne_zero`, `singlet_ZZ_eigenvalue_unique`, `singlet_correlation_matches_derived`) tying the σZ⊗σZ eigenvalue to `quantumCorrelation_singlet 0 0 = −cos 0 = −1`. All axiom-clean. This is the **first operator-level singlet correlation** in the repo — `BellTheorem.quantumCorrelation_singlet` was only the `−cos` *formula*. | ✅ built + wired |

**Honest scope of the Bell landing.** The wire target is a theoretical *formula*
value (`quantumCorrelation_singlet 0 0`), **not** a measured `Measurement` literal,
so it is a genuine consistency cross-check (operator algebra ↔ trig formula agree at
the anticorrelation point), not a benchmark derivation — and only the `θ = 0` point;
the full `−cos(θ_a−θ_b)` curve needs rotated bases (multi-session, **not** claimed).

**Third landing (same session) — the AC Josephson relation.** The recon's
condensed-matter candidate, landed to complete the DC+AC Josephson pair.

| Target | Tier | What landed | Status |
|---|---|---|---|
| **AC Josephson relation `V = (ℏ/2e)·dφ/dt`** | M (F13, the AC structure) | `josephsonPhase φ₀ k V t = φ₀ + (k·V)·t` + `josephsonPhase_hasDerivAt` (`dφ/dt = (2e/ℏ)·V`) + `josephson_ac_voltage` (`V = (ℏ/2e)·dφ/dt`) added to `JosephsonRelation.lean` Part A′; wired into `JosephsonTest.lean` via `shapiro_step_matches_ac_relation` (conjoins the derived AC relation with the Shapiro-step consistency), mirroring `flux_quantum_matches_derived`. All axiom-clean. The AC *structure* `dφ/dt = (2e/ℏ)V` is now a theorem (was a docstring claim). | ✅ built + wired |

**Honest scope of the AC landing.** This is the **kinematic** AC relation (voltage ↔
phase-winding rate), not a derivation from the microscopic Josephson Hamiltonian; and
the dimensionful Shapiro value `20.68 µV` stays a band literal (same honest scope as
the DC flux-quantum number / Part B). Only the relation *structure* is derived.

**Honest scope (overall).** Session landed three F2/F13 nodes asserted→derived (Mermin
`M = 4`; Bell singlet `⟨σZ⊗σZ⟩ = −1`; AC Josephson `V = (ℏ/2e)dφ/dt`), 10 new
axiom-clean theorems, full build 8620 clean. The CHSH `2√2` ceiling remains asserted
(scoped C\*-matrix-norm, multi-session). **MT-from-Robertson** is the remaining
NEEDS-MULTI-SESSION pass-5 candidate (general Ehrenfest + fidelity ODE unbuilt).

## Execution pass 6 (2026-06-22, s687) — superdense coding 2 bits/qubit asserted→derived

The fourth F2 node, harvested from the same s686 substrate (the Bell singlet
`singletState` IS one of the four Bell states). Reuses `kron_mulVec_vKron` once more.

| Target | Tier | What landed | Status |
|---|---|---|---|
| **Superdense `2 bits/qubit` asserted→derived** | M (F2, the SDC maximum) | In `MerminGHZ.lean`: the Bell basis `bellPhiPlus/PsiPlus/PhiMinus` (+ `singletState=\|Ψ⁻⟩`), the four Pauli corrections `sdc_correction_{I,X,Y,Z}` (`{I,X,Y,Z}⊗1 \|Φ⁺⟩` → the four Bell states), and `bell_basis_pairwise_orthogonal` (6 Hermitian inner products `(star u) ⬝ᵥ v = 0`). In `SuperDenseCodingTest.lean`: `log2_four_eq_two` + `sdc_quantum_max_matches_derived` locking the benchmark literal `sdc_quantum_theoretical_maximum.value = 2` to `log₂ 4`, the `4` backed by the orthogonality. All axiom-clean; falsifiability confirmed (`value:=3` breaks the build). | ✅ built + wired |

**Honest scope.** The `2`-bit *maximum* is now derived as `log₂(4 distinguishable
Bell states)`, with the `4` realized by four pairwise-orthogonal states reachable via
local Pauli corrections. The Barreiro experimental value `1.63` and the linear-optics
`log₂ 3` bound stay rational-literal benchmarks (correctly — they are measured /
no-go numbers, not the operator maximum). The F2 quantum-ceilings cluster (Mermin,
Bell singlet, superdense) is now substantially derived; the CHSH `2√2` ceiling remains
the one asserted holdout (scoped C\*-matrix-norm, multi-session).

## Execution pass 7 (2026-06-22, s688) — asymptotic freedom, off the Pauli substrate

Deliberate **diversification** away from the F2 quantum-info cluster (heartbeat
396: the difficulty signal is dead on the Pauli substrate, so target via the
roadmap, not the ranker). This pass moves to the **Yang–Mills pillar**.

| Target | Tier | What landed | Status |
|---|---|---|---|
| **Asymptotic freedom — measured running ↦ negative SU(3) β-function** | M (F-running, YM pillar) | `asymptotic_freedom_matches_derived` in `AsymptoticFreedomTest.lean`: conjoins the measured 3-scale `α_s` decrease (`asymptotic_freedom_full`, τ→M_Z→1 TeV) with the **proved** `0 < Constructive.betaCoefficient_SUN 3` (`= 11·3/(48π²)`, `RenormalizationGroup.lean`, axiom-clean) — the experimental fingerprint wired to the negative one-loop beta function `β(g)=−β₀g³`. Axiom-clean (the `uv_stability` sorry in RG does **not** leak — verified by `#print axioms`). | ✅ built + wired |

**Honesty finding (fixed in passing).** The pre-existing
`asymptotic_freedom_long_chain_qcd_running_with_gut_ordering` bundle's docstring
claims it covers "β₀(SU(3)) < 0", but its *body* never references
`betaCoefficient_SUN` — a docstring overclaim. `asymptotic_freedom_matches_derived`
supplies the genuine link the long-chain claimed.

**Vein status.** The clean single-session validation-derivation wins are now
largely harvested: F2 (Mermin/Bell-singlet/superdense), CM (Josephson DC+AC), and
the YM running. The remaining named candidates are multi-session — CHSH `2√2`
(scoped C\*-matrix-norm), MT-from-Robertson (Ehrenfest + fidelity ODE), Casimir
`π²/240` (ζ-regularization, L-tier). The honest next step is one of those builds,
not another one-session wiring.

## Execution pass 8 (2026-06-23, s691) — CHSH `2√2` ceiling asserted→derived (the F2 holdout falls)

The one named F2 holdout — CHSH `2√2`, carried for ten sessions as "scoped
C\*-matrix-norm, multi-session, do not one-shot" — **landed in a single session.**
The "multi-session" estimate had gone stale: pass 4 (s676) already built the
concrete Pauli substrate (`PauliCHSH.lean` — the observables `σZ⊗I, σX⊗I, I⊗σZ,
I⊗σX`, their involutions `A0_sq..B1_sq`, the four cross-commutes, and the Landau
SOS identity `C² = 4 + 4·(σY⊗σY)`). What remained was narrow: the C\*-norm itself.

| Target | Tier | What landed | Status |
|---|---|---|---|
| **CHSH `‖C‖ ≤ 2√2` ceiling asserted→derived** | M (F2, the holdout) | In `PauliCHSH.lean`: `open scoped Matrix.Norms.L2Operator` (Mathlib's L2-operator-norm C\*-structure on `Matrix n n ℂ` — the only norm under which `‖C‖` is the operator norm); the four `A0/A1/B0/B1_isSelfAdjoint` (via `conjTranspose_kronecker` + Pauli Hermiticity); `chshOp` + **`chsh_pauli_ceiling : ‖chshOp‖ ≤ 2 * Real.sqrt 2`**, a one-line instantiation of the abstract `Tsirelson.chsh_tsirelson_ceiling` (s675) at the four observables. In `BellTest.lean`: `chsh_tsirelson_matches_derived` (`‖chshOp‖ ≤ 2√2 ∧ hensen2015.consistentWith [0,2√2]`), the part-5 cross-reference. All axiom-clean (`[propext, Classical.choice, Quot.sound]`, `#print axioms` confirmed); full build 8620 clean, 0 new sorrys/axioms. | ✅ built + wired |

**The key insight (carry-forward).** The recommended route was **scope-the-norm-onto-the-existing-type**, not transport-through-a-StarAlgEquiv: `open scoped Matrix.Norms.L2Operator` puts a genuine C\*-operator-norm directly on the same `Op2 := Matrix (Fin 2 × Fin 2) … ℂ` the substrate already lived on, so every existing `PauliCHSH` fact (involutions, commutes) reuses **verbatim** — no `toEuclideanCLM`/`ofMatrixStarAlgEquiv` transport. The L2Operator instances fire on `Op2` because they are stated for arbitrary `[Fintype n] [DecidableEq n]`; `Nontrivial Op2` resolves via `Matrix.nonempty`.

**Honest scope.** This is the *upper* bound `‖C‖ ≤ 2√2` (the ceiling). The matching *lower* bound `‖C‖ = 2√2` (saturation — which holds: `C²` has eigenvalue `8`, so the un-rotated `{Z,X}/{Z,X}` operator already attains `2√2` without needing Bob's 45°-rotated `(σZ±σX)/√2`) needs an explicit maximal eigenvector and is **not** claimed. The node's `[0, 2√2]` interval encodes the ceiling, and the ceiling is what is now derived (was: an asserted endpoint, consistency by the arithmetic `2√2 = √8` only — no operator content).

**Vein status (updated).** F2 is now **fully harvested at the ceiling level**:
Mermin `M=4` (state value, s686), Bell singlet `⟨ZZ⟩=−1` (s686), superdense
`2 bits` (s687), and now CHSH `2√2` (operator-norm ceiling, s691). The sibling
**`Mermin ‖M‖ ≤ 4` operator-norm ceiling** is the natural next application of the
same scope-the-norm pattern (recon: is the abstract Mermin ceiling built, or only
the eigenvalue?). The other named multi-session targets — **MT-from-Robertson**,
**Casimir `π²/240`** — should be **re-priced** against the current substrate before
being re-quoted as multi-session; CHSH shows a "multi-session" label can be stale.

## Appendix: data-hygiene flags surfaced during analysis

1. **Bell file path.** Verified on disk: the live Bell node is
   `PhysProof/Validation/ParticlePhysics/BellTest.lean` (18,704 bytes) +
   `Physics/Quantum/BellTheorem.lean`. There is **no** `QuantumInfo/BellTest.lean`.
   (The first-pass synthesis stated this inverted; corrected here.)

2. **Myrheim-Meyer estimator conflation.** `Pregeometry/Sprinkling.lean:224`
   documents the **causal-fraction** estimator `f(d)=Γ(d+1)Γ(d/2)/(4Γ(3d/2))` with
   `f(2)=1/2`, while `MyrheimMeyerTest.lean` / `MyrheimMeyerHighDimTest.lean`
   publish the **chain-abundance** estimator `f(d)=d!(d−2)!/(4(2d−2)!)` with
   `f(2)=1/4`. Two distinct estimators conflated under one name; neither is derived,
   so nothing currently contradicts, but a future derivation must pick one (the
   validation literals assume chain-abundance).

3. **`uv_stability` double-incompleteness.** Conditional on a
   `BalabanStructuralPackage` hypothesis **and** carrying an open `sorry` in its body
   even under that hypothesis (the `assert_no_sorry` guard was disabled 2026-06-11).
   Correctly open; flagged so it isn't mistaken for a complete conditional proof.

4. **Muon g−2 SM literal is stale.** `MuonGMinus2Test.lean` compares against the
   2020 Theory White Paper data-driven SM value; the 2024–25 BMW lattice + CMD-3 +
   2025 White Paper update have narrowed the discrepancy. This node's bound is a
   **data-refresh** candidate, and the genuinely open target is the
   lattice-vs-data-driven HVP determination — not a stable 5σ anomaly.

---

## Execution pass 9 (2026-06-23, s692) — Mermin ceiling lands; MT + Casimir re-priced

**Landed: the Mermin operator-norm ceiling `‖M‖ = 4` (F2), axiom-clean, full build 8620.**
The s691 CHSH win had carried `Mermin ‖M‖ ≤ 4` as the "sibling holdout" with a
recon flag (is the abstract Mermin ceiling built, or only the `M|GHZ⟩=4` eigenvalue?).
Recon answer: **the abstract ceiling was NOT built** (no `mermin_*` analogue of
`chsh_tsirelson_ceiling` in `TsirelsonBound.lean`) — but it did not need to be. Unlike
CHSH (where the SOS identity beats the trivial `4` bound down to `2√2`), the Mermin
quantum ceiling **is** `4`, i.e. exactly the triangle-inequality bound on four norm-1
self-adjoint involutions. Added to `Physics/Quantum/MerminGHZ.lean`: `open scoped
Matrix.Norms.L2Operator` + 4 `*_isHermitian`/`*_isSelfAdjoint` helpers (two
`conjTranspose_kronecker` rewrites each, since `⊗ₖ` is left-assoc) + `norm_merminOp_le_four`
(triangle + `Tsirelson.norm_selfAdjoint_involution_le_one`) + `four_le_norm_merminOp`
(**saturation**) + `norm_merminOp_eq_four := le_antisymm …`. Wired
`mermin_ceiling_matches_derived` into `MerminGHZTest.lean` (`‖M‖ = mermin_ghz_qm_ideal.value`).
Falsifiability confirmed (value 4→3 breaks the lock).

**The result is STRICTLY STRONGER than the CHSH sibling.** CHSH landed only the upper
bound `‖C‖ ≤ 2√2` (saturation left open — the `+8` eigenvector of `C²` was unbuilt).
Mermin reaches `‖M‖ = 4` *exactly*, because the maximal eigenvector — the GHZ state —
was **already built** (`mermin_ghz_value`, s686). The saturation lower bound is
`Matrix.l2_opNorm_mulVec` applied at `WithLp.toLp 2 ghzState`, cancelling `‖GHZ‖ > 0`.
**LESSON (saturation pattern):** an operator-norm lower bound `λ ≤ ‖A‖` from an eigenpair
`A *ᵥ v = λ • v`, `v ≠ 0` is `l2_opNorm_mulVec` + `norm_smul`/`Complex.norm_ofNat` +
`le_of_mul_le_mul_right`; the coercion gotcha is that `EuclideanSpace ℂ ι` is a `WithLp`
**structure** (not a type synonym) so you must feed `WithLp.toLp 2 v` and let
`PiLp.coe_symm_continuousLinearEquiv` (rfl-simp) normalize the lemma's
`(EuclideanSpace.equiv _ _).symm`-wrapped LHS — `simp only [mermin_ghz_value, map_smul,
norm_smul, Complex.norm_ofNat, PiLp.coe_symm_continuousLinearEquiv]` does it in one step.

**Re-pricing the two remaining "multi-session" labels (s691 carry-forward) — both
CONFIRMED multi-session, NOT stale.** CHSH's "multi-session" label *was* stale (substrate
silently pre-built in s676); these two are not:

- **MT-from-Robertson (τ·ΔE ≥ πℏ/2): genuinely multi-session.** The Robertson root is
  built (`HilbertSpaceQM.uncertainty_principle`, sorry-free, axiom-clean) and the π/2
  *constant* is derived (pass-3), but the *inequality* needs (i) general Ehrenfest with
  **nonzero** RHS `d⟨A⟩/dt = (i/ℏ)⟨[H,A]⟩` (the in-repo `ehrenfest` is degenerate —
  forces `[A,H]=0`), (ii) a survival-probability cos-lower-bound, (iii) arcsin
  integration. One dependency (Stone group law `U(s+t)=U(s)U(t)`) is itself in-progress
  in `AnalyticVector.lean`. **First brick** (one focused session, does NOT close the
  node): the general bounded-operator Ehrenfest lemma in `HilbertSpaceQM.lean`. The
  asserted node is the single axiom `margolus_levitin_action_lower_bound_axiom`
  (`MathLibDebt.lean`) — keep it.

- **Casimir π²/240: genuinely multi-session — but with one RE-LABEL.** Mathlib carries
  the analytic seed (`riemannZeta_neg_nat_eq_bernoulli` ⟹ `ζ(-3) = B₄/4 = -1/120`;
  `riemannZeta_four = π⁴/90`). The physics bridge is unbuilt: no mode-sum
  (`k_n = nπ/d`), no vacuum-energy functional, no `F/A = -dE/dd`, no in-repo
  ζ-regularization / Abel-Plana remainder. **RE-LABEL:** the ζ-value *seed*
  `ζ(-3) = -1/120` is now an **S-tier Mathlib wire** (the F13 "L-tier" label on *that
  piece* is stale), but the full F/A = π²ℏc/(240 d⁴) coefficient stays multi-session
  because the mode-sum module (`CasimirModeSum.lean`) is genuinely unbuilt. The asserted
  240 lives only in the `casimir_force_lamoreaux` docstring; the `Measurement` defs are
  dimensionless force *ratios* validated against `[0.9,1.1]`. First concrete theorem of
  a real arc: `casimir_regularized_sum : riemannZeta (-3) = -1/120` (1-session,
  axiom-clean) — but that is only the seed, not the force coefficient.

**Net:** F2 is now fully harvested at ceiling level for both CHSH (`≤`) and Mermin (`=`).
The next honest validation-derivation steps are genuine *builds* (general Ehrenfest brick;
Casimir ζ-seed then mode-sum), not one-session wirings. The re-pricing discipline
(grep-before-trusting a "multi-session" label) paid off again: it correctly *kept* two
labels and refined one.

---

## Execution pass 12 (2026-06-23, s695) — the constant-in-band sweep (5 nodes, off the F2 cluster)

With the F2 quantum-info cluster exhausted at the ceiling level (passes 5–11), this
pass diversified to a **7-bucket fail-closed recon** over all 70 `Validation/*.lean`
files (read-only survey + adversarial per-candidate verification). It surfaced — and
the verify phase *confirmed by live grep* — five genuinely-derivable-this-session
node bounds, every one the **closed-form-constant-in-asserted-band** idiom
(`bcs_gap_ratio_matches_derived` / Mandelstam–Tamm precedent): the asserted theoretical
interval is upgraded from a free literal to a theorem stating it **provably contains the
governing mathematical constant**, while the underlying physics stays the cited premise.
All axiom-clean (`[propext, Classical.choice, Quot.sound]`); full build **8620 jobs**, 0
new sorrys/axioms; every bound checked **load-bearing** (a deliberately-tightened false
band fails to typecheck).

| Target | Node / file | What landed | Honest scope |
|---|---|---|---|
| **BD 2-chain action = 6** | `bd_2d_chain_action` (BenincasaDowkerTest) | `bd_2d_chain_action_matches_derived` — the benchmark `6` is the value *computed* by `bdAction_2d_chain_example` (`∃ C, benincasaDowkerAction C 2 2 = value`), upgrading the prior `6 = 6` self-restatement. The coefficient nodes were already wired; this links the **action value itself**. | the minimal 2-element chain in d=2; the continuum limit is a separate axiom-backed statement |
| **Graphene Berry phase = π** | `graphene_berry_phase` (GrapheneQHETest) | `graphene_berry_phase_matches_derived` — `π ∈ [3.14, 3.145]` via `Real.pi_gt_d2`/`pi_lt_d4`. | the constant π in band; NOT the Bloch-bundle Berry holonomy (Berry-connection geometry layer unbuilt) |
| **Shadow coefficient = √27** | `kerr_shadow_diameter_coefficient` (BlackHoleShadowTest) | `kerr_shadow_coefficient_matches_derived` — `√27 ∈ [5.18, 5.21]` via `Real.le_sqrt_of_sq_le` + `Real.sqrt_lt'` (`5.18² = 26.8324 ≤ 27 ≤ 27.1441 = 5.21²`). | the closed-form constant √27 in band; NOT the Schwarzschild geodesic derivation (no Lorentzian layer); Kerr spin-dependence absorbed by band width |
| **Szilard ceiling = ln 2** | `szilard_theoretical_ceiling` (InformationEngineTest) | `szilard_ceiling_matches_derived` — `ln 2 ∈ [0.692, 0.694]` via `Real.log_two_gt_d9`/`lt_d9`. First theorem to wire the literal to `Real.log 2` (the pre-existing `szilard_ceiling_in_kt_ln2_units` was only `0.693/0.693 = 1`). | the constant ln 2; NOT the Szilard / Sagawa–Ueda inequality `W_ext ≤ kT ln 2` (needs canonical-ensemble + fluctuation-theorem layer) |
| **Heisenberg/SQL ratio = 1/√N** | `heisenberg_to_sql_ratio_n{4,3}` (HeisenbergMetrologyTest) | Introduced the named GLM law `glmHeisenbergSqlRatio N := 1/√N`; `_n4_matches_derived` proves `1/√4 = 1/2` **exactly** and `_n3_matches_derived` brackets `1/√3 ∈ [0.5773, 0.5775]` (hand-rolled √3 bounds). The √N law is now a Lean object, not a docstring. | the ratio *value* from the law; NOT the GLM Heisenberg-limit inequality `Δφ_HL ≥ 1/N` |

**Methodology note (honesty).** The recon's adversarial verify phase **rejected** a sixth
candidate (a proposed BD-action wiring) precisely because it detected the live
`bd_2d_chain_action_matches_derived` edit landed mid-run — confirming the verification
reads live tree state, not its own proposal. One stale roadmap value was also caught and
**not** propagated: `ζ(-3) = +1/120` (the pass-9 note wrote `-1/120`; the standard value
and `riemannZeta_neg_nat_eq_bernoulli` both give `(-1)³·bernoulli(4)/4 = -(-1/30)/4 = +1/120`).
The Casimir ζ-seed was therefore left for a future build — alone it backs no node (the
Casimir node validates a force *ratio* ~1.0), so it is a substrate brick, not a node win.

**Vein status (updated).** The single-session validation-derivation pool is now harvested
across **two** veins: F2 operator-ceilings (exhausted at passes 5–11) **and** the
constant-in-band idiom (this pass — graphene/shadow/Szilard/Heisenberg/BD). The remaining
named targets stay genuine multi-session **builds**: the general bounded-operator Ehrenfest
brick (toward MT-from-Robertson) and the Casimir mode-sum (the ζ-seed is a 1-session brick,
the force coefficient is not). Next honest step is one of those builds, not another wiring.

---

## Execution pass 13 (2026-06-26, s696) — the general Ehrenfest brick (first brick toward MT-from-Robertson)

The s692/s695 carry-forward said: *pick one multi-session brick and commit to it as a
build; do not one-shot.* This pass committed to the **general bounded-operator Ehrenfest
brick** — the first concrete brick toward deriving the Mandelstam–Tamm quantum-speed-limit
inequality `τ·ΔE ≥ πℏ/2` from the (already-proven) Robertson uncertainty relation. Four new
axiom-clean theorems landed in `Physics/Quantum/HilbertSpaceQM.lean` (full build **8264 jobs**,
0 new sorrys; `#print axioms` = `[propext, Classical.choice, Quot.sound]` for all four):

| Theorem | What it states | Status |
|---|---|---|
| `timeEvolution_hasDerivAt` | **Propagator Schrödinger equation** `dU/dt = -i·U(t)·H` (operator-valued ODE), via the real-scalar operator-exponential derivative `hasDerivAt_exp_smul_const` on the reparametrisation `exp((-i·s)•H) = exp(s•((-i)•H))`. | ✅ built |
| `timeEvolution_hasDerivAt_apply` | `d/dt(U(t)ψ) = -i·H·(U(t)ψ)` — the Schrödinger equation `iℏ∂ₜψ = Hψ` for the evolved state. | ✅ built |
| `ehrenfest_general` | **Ehrenfest's theorem (general, non-degenerate)** `d/dt⟪ψ(t),A ψ(t)⟫ = i·⟪ψ(t),[H,A]ψ(t)⟫`, **no** assumption on `[A,H]` — the genuinely nonzero RHS the degenerate `ehrenfest` could not carry. | ✅ built |
| `ehrenfest_general_expectation` | Real expectation form `d/dt⟨A⟩_{ψ(t)} = Re(i⟪ψ(t),[H,A]ψ(t)⟫)`, connecting to the project's `expectationValue`. | ✅ built |

**Why the old `ehrenfest` was degenerate (verified, not assumed).** Its hypothesis
`IsSelfAdjoint (commutator A.op H_op.op)` provably **forces `[A,H] = 0`** (the commutator of
two bounded self-adjoint operators is skew-adjoint; self-adjoint ∧ skew-adjoint ⟹ zero, via the
file's own `eq_zero_of_selfAdj_and_skewAdj`). So it only ever stated `d⟨A⟩/dt = 0`. The new
`ehrenfest_general` is the live derivative law.

**The real blocker was instances, not calculus (carry-forward lesson).** The product-rule /
chain-rule calculus (`HasDerivAt.inner`, `hasDerivAt_exp_smul_const`, `clm_apply`) was routine.
The genuine obstruction: this **abstract** `[InnerProductSpace ℂ H]` carries `NormedSpace ℝ H`
globally (`NormedSpace.complexToReal`, priority 900) **but not** the compatibility
`IsScalarTower ℝ ℂ H` — so `restrictScalars ℝ` of a ℂ-linear operator (needed to feed
`HasDerivAt.clm_apply`, which requires the operator over the *derivative* field ℝ) silently
fails to synthesize. Fixed by hand-supplying two towers (`IsScalarTower ℝ ℂ H` and
`IsScalarTower ℝ ℂ (H →L[ℂ] H)`) via `IsScalarTower.of_algebraMap_smul (fun _ _ => rfl)`
(true by construction: `r •_ℝ x = (algebraMap ℝ ℂ r) •_ℂ x`). Mirrors the file's existing
hand-added `NormedAlgebra ℚ (H →L[ℂ] H)`. **Lesson:** on an abstract ℂ-space, differentiating
a real-parametrised curve through a ℂ-linear operator needs the ℝ-over-ℂ scalar-tower instances
supplied locally; `clm_apply`/`scomp`/`comp_hasDerivAt` also mis-place args under higher-order
point unification — pass them positionally / pin the point (`hasDerivAt_exp_smul_const` over ℝ
sidesteps `scomp` entirely).

**Honest scope (the part that matters).** This is the **first brick, NOT the node.** It does
**not** tick the `⊢ N derived` chip: the QSL validation node's bound is still the asserted axiom
`margolus_levitin_action_lower_bound_axiom` (`MathLibDebt.lean`) — **keep it.** The MT inequality
`τ·ΔE ≥ πℏ/2` additionally needs (i) a survival-probability cos-lower-bound and (ii) an arcsin
integration over `d⟨A⟩/dt` — the *next* bricks, not claimed here. What is genuinely done is the
**evolution law** the MT proof differentiates; `ehrenfest_general` is exactly the
`d⟨A⟩/dt = (i/ℏ)⟨[H,A]⟩` bridge that the pass-3 `MandelstamTammConstant` docstring named as the
missing piece ("the in-repo `ehrenfest` is degenerate").

**Re-pricing MT-from-Robertson (s692 carry-forward).** The s692 note priced this as needing
"general Ehrenfest **+** a fidelity ODE." The general-Ehrenfest half is now **done**. The
remaining half is the survival-probability / arcsin chain (still multi-session). The Casimir
ζ-seed (`riemannZeta(-3) = +1/120`, sign reconfirmed this session) stays the alternative
1-session substrate brick (backs no node) for a future pass.

---

## Execution pass 14 (2026-06-26, s697) — the survival-amplitude bricks (MT second half, substrate)

s696 landed the general Ehrenfest half of MT-from-Robertson; this pass lands the
**survival amplitude** `A(t) = ⟪ψ, U(t)ψ⟫` — the object the Mandelstam–Tamm proof
differentiates — and the constant-evolution-speed identity. Six new axiom-clean theorems
in `Physics/Quantum/HilbertSpaceQM.lean` (`#print axioms` = `[propext, Classical.choice,
Quot.sound]` for all six; full build **8620 jobs**):

| Theorem | What it states | Status |
|---|---|---|
| `survivalAmplitude` (def) + `survivalAmplitude_zero` | `A(t) = ⟪ψ, U(t)ψ⟫`; `A(0) = 1`. | ✅ built |
| `survivalAmplitude_hasDerivAt` | **Evolution law** `A'(t) = -i⟪ψ, H U(t)ψ⟫` — the derivative the MT bound integrates (the survival-amplitude companion of `ehrenfest_general`, fixed state frozen in the conjugate-linear first slot). | ✅ built |
| `survivalAmplitude_hasDerivAt_zero` | **Initial slope** `A'(0) = -i⟨H⟩`. | ✅ built |
| `timeEvolution_inner_map` / `timeEvolution_isometry` | `U(t)` preserves inner products / norms (genuine unitarity on arbitrary vectors). | ✅ built |
| `timeEvolution_speed` | **Constant evolution speed** `‖d/dt(U(t)x)‖ = ‖Hx‖ = √⟨H²⟩` (arbitrary `x`). The projective Anandan–Aharonov speed `ΔE = ‖(H−⟨H⟩)x‖` is the same identity on the mean-shifted `H` — the *next* brick. | ✅ built |

**Honest scope (unchanged from s696): bricks, NOT the node.** Does not tick the `⊢ N
derived` chip; the QSL node bound stays the asserted axiom
`margolus_levitin_action_lower_bound_axiom` (`MathLibDebt.lean`). **Re-pricing MT-from-Robertson:**
three of the four conceptual pieces are now in-repo (Robertson root `uncertainty_principle`,
`ehrenfest_general`, the survival-amplitude + speed substrate). The remaining piece is (iii)
the cos² survival bound `|A(t)|² ≥ cos²(ΔE·t)` for `ΔE·t ≤ π/2` and (iv) its `Real.arcsin_one
= π/2` integration. Two routes now have substrate: integrate `A'(t)` using `timeEvolution_speed`
to bound the Fubini–Study angle's rate by `ΔE` (geometric), or write `A(t)` as the energy
distribution's characteristic function via a spectral measure + Bhattacharyya (analytic).
Still multi-session — **do not one-shot.**

**Carrier-cost migration (hb 403, opposite direction).** s696 spent its whole session on a
missing `IsScalarTower ℝ ℂ H` instance and ~none on calculus; s697 spent **none** on instances
(priced last session) and all of its modest cost on the mathematics. Once a carrier is priced,
the *next* brick on it is cheap — the calibration unit was right.

**Reusable patterns.** (a) *Frozen-leg product rule*: `(hasDerivAt_const t c).inner ℂ hg` +
`inner_zero_left` + `inner_smul_right` differentiates `t ↦ ⟪c, g(t)⟫` (the const-leg derivative
drops for free in the conjugate-linear first slot). (b) *Reality coercion* `⟪ψ,Hψ⟫ = (⟨H⟩:ℂ)`
via `Complex.ext` (`.re` by `simp [expectationValue]`, `.im` by `simp [expectationValue_real]`).
(c) *Velocity-as-named-vector*: state the speed identity on the literal velocity vector
`timeEvolution_hasDerivAt_apply` produces, not an abstract `‖A'(t)‖`.

**Adversarial verify (ultracode, hb 401).** 3 perspective-diverse critics on the green diff:
physics (re-derive, sign-trap), honesty/scope, Lean-statement. Verdicts: 2 clean + 1
minor-issues, **zero blocking**. The physics critic confirmed the `-i` sign of `A'(t)` is
correct (and noted `HasDerivAt` pins the derivative uniquely, so the green build can't hide a
wrong sign). The honesty critic caught three narrative fixes — **all applied**: a stale
cross-ref claim, the `timeEvolution_speed` "Anandan–Aharonov" mis-label (un-shifted `‖Hψ‖` ≠
projective ΔE), and the unused `ψ.2` (generalised to `x : H`); it also flagged that
`MandelstamTammConstant`'s docstring had gone **stale** ("needs a general Ehrenfest bridge" —
now `ehrenfest_general`), which was **updated** to record s696/s697 progress. hb 401's falsifier:
the verify pass earned its cost on the *narrative* axis (cross-module staleness), not the proof
axis — consistent with the hypothesis.

---

## Execution pass 18 (2026-06-28, s702) — the pool was NOT dry: two fresh single-session nodes after a full-suite recon

After the MT-from-Robertson arc closed (s700), the carry-forward read the
single-session pool as "genuinely dry since s695 across both veins." This pass
**re-tested that label** with a 7-cluster + adversarial-verify recon workflow over
all 70 `Validation/*.lean` files (the s691-CHSH lesson: a "dry"/"multi-session"
label can be stale). It surfaced **two** genuinely-derivable nodes that the prior
veins had simply not reached — both landed, axiom-clean (`[propext,
Classical.choice, Quot.sound]`), full build **8620 jobs**, 0 new sorrys/axioms.

| Target | Tier | What landed | Honest scope |
|---|---|---|---|
| **Grover optimal-iteration count = ⌊(π/4)√8⌋ = 2** | S (constant-in-band) | `grover_3qubit_iterations_matches_derived` in `QuantumAlgorithmBenchmarksTest.lean`: the node's prose-cited YAML formula `floor((π/4)√(N/M)) = 2` (Figgatt 2017, N=8 M=1) is now machine-checked — `⌊(π/4)·√8⌋ = ⌊π/√2⌋ = 2`, a genuine floor over transcendental π and √2 (`Int.floor_eq_iff` + `Real.sq_sqrt` + `Real.pi_gt_three`/`Real.pi_lt_d2` + nlinarith). Falsifiability is **discriminating**: `⌊(π/4)√16⌋ = 3 ≠ 2`, so the bound genuinely tracks N. | derives the optimal-count VALUE of the cited Grover (1996)/BBBV (1997) formula; NOT algorithm correctness, success-probability saturation, or the Ω(√N) lower bound |
| **CKM first-row unitarity = 1** | M (F5 kinematic structure) | `unitary_row1_normsq_sum` + `ckm_unitarity_row1_matches_derived` in `CPViolationTest.lean`: for **every** `U ∈ unitaryGroup (Fin 3) ℂ`, `∑ⱼ‖U₀ⱼ‖² = 1` — read off `(U·Uᴴ)₀₀ = 1` (`Matrix.mem_unitaryGroup_iff` + `Matrix.star_apply` + `Complex.mul_conj'` cast-through-`Finset.sum_congr`). The node's `[0.99,1.01]` band now contains a DERIVED unitarity fixed-point, not a free literal; the measured two-term sum `0.99998` sits in-band (gap = omitted `|V_ub|²≈1.5e-5`). | derives the unitarity STRUCTURE (3-generation CKM ⇒ row-norm² = 1); the magnitudes `|V_ud|,|V_us|,|V_ub|` and the Jarlskog VALUE stay OPEN free Yukawa parameters |

**The `⊢ N derived` chip** auto-increments by 2 (`*_matches_derived` greppable from
source).

**Method / lessons.** (1) **The recon was the value.** A read-only Workflow (7 cluster
scouts → 6 adversarial verifiers → synthesizer) priced the whole suite: two scouts
independently converged on Grover (strong signal); the verify stage re-derived each
number and grep-confirmed every cited lemma. The recon also **caught traps**: the
Barbero-Immirzi `0.2375` is a *transcendental Meissner* value (the closed form
`ln2/(π√3)≈0.127 ≠ 0.2375`), so it is correctly NOT derivable — left as an external
literal. (2) **"Dry pool" was a stale label**, like CHSH's "multi-session" before it —
the F5 kinematic and quantum-algorithm veins had never been swept. (3) **De-risk by
scratch-first:** the CKM structural lemma's `star`/`conj` cast juggling was developed in
a `lake env lean` scratch file before touching the real module (the `Complex.mul_conj'`
closer, not `RCLike.mul_conj`, matches the StarRing `star`). (4) **Honest scope named
in-module** on both: Grover derives the count not the algorithm; CKM derives the
structure not the magnitudes.

**Vein status (updated).** Three veins now harvested: F2 operator-ceilings (passes
5–11), the constant-in-band idiom (pass 12 + Grover here), and the F5 kinematic-structure
idiom (CKM here, first of its kind). Remaining single-session candidates from the recon
(fallbacks, not built): Schwarzschild Bousso saturation `S_BH = A/4` (needs a 2nd-file
`schwarzschildHorizonArea` def). Genuine multi-session builds unchanged (Casimir mode-sum;
the ML mean-energy QSL; the stat-mech/Lorentzian/loop-engine keystones).

---

## Execution pass 19 (2026-06-29, s703) — the Bousso/Bekenstein-Hawking holographic 1/4, derived

The s702 recon's named runner-up (confidence 72) landed: the **Schwarzschild
Bousso saturation ratio `S_BH / (A/4) = 1`** in `BoussoBoundTest.lean` is now a
derivation from the Schwarzschild geometry, not the prior `simp`-on-a-literal
(`schwarzschild_exactly_saturates_bousso`). Axiom-clean, full build **8620 jobs**,
0 new sorrys/axioms.

| Target | Tier | What landed | Honest scope |
|---|---|---|---|
| **Schwarzschild Bousso saturation `S_BH/(A/4) = 1`** | M (F15 holographic, the 1/4) | New `schwarzschildHorizonArea M := 4π(R_s)² = 16πM²` + `bekensteinHawking_eq_area_div_four` (`S_BH = A/4` by `unfold; ring`) in `BekensteinTest.lean`; `schwarzschild_bousso_saturation_ratio_matches_derived (M)(hM : M ≠ 0)` in `BoussoBoundTest.lean` proving `value = bekensteinHawkingEntropy M / (schwarzschildHorizonArea M / 4)` — the RHS collapses to `1` via the area law (`div_self` of `4πM² ≠ 0`, the nonzero from `mul_ne_zero … (pow_ne_zero 2 hM)`). The `1` is now the quotient of two *independent* Schwarzschild quantities (entropy `4πM²` vs sphere-area-at-`R_s` `16πM²`), collapsing only through the `1/4`. | derives the structural saturation identity `S_BH = A/4` (the holographic `1/4`); NOT the Egan–Lineweaver cosmic-entropy / horizon-bound `log10` numbers (the file's other 3 nodes — ΛCDM forward model stays OPEN) |

**Method / lessons.** (1) **Recon-runner-up harvest**: no fresh full recon needed —
the s702 sweep had already adversarially verified this candidate; this pass just
built it. Confirmed first that `N_ν = 3` (NeutrinoTest) is a genuinely OPEN free
parameter (generation count, F16) and that no PMNS-unitarity node exists to reuse
the s702 CKM lemma. (2) **Scratch-first** again: the area-law collapse +
`div_self` + `mul_ne_zero` chain was validated in a `lake env lean` scratch with
mock defs before the cross-module edit. (3) **2-file edit, acyclic**: `BoussoBoundTest`
now imports its sibling `BekensteinTest` (no cycle — Bekenstein imports only
`BekensteinBound` + `TestablePrediction`); the area def lives with the entropy def
so the `S_BH = A/4` identity is one `ring`. (4) **`M ≠ 0` is the genuine domain**
(a zero-mass "black hole" has no horizon), so the theorem is non-vacuous (witnessed
at `M = 1`), not a softening.

**Vein status.** Three idioms remain the harvested set (F2 ceilings, constant-in-band,
F5-kinematic-structure) plus this holographic-saturation node. The s702 recon's
candidate list is now fully built (Grover, CKM, Bousso). The next single-session
node would need a fresh recon pass; the genuine multi-session builds (Casimir
mode-sum, ML mean-energy QSL, the stat-mech/Lorentzian/loop-engine keystones) are
unchanged.

---

*Generated by a 21-agent analysis workflow (13 cluster analysts + 6 keystone
deep-dives + synthesis + adversarial audit) with 2 rate-limited clusters backfilled.
Key repo anchors verified present: `PhysProof/Analysis/UnboundedOperator/` (29
files), `Physics/Cosmology/CyclicUniverse/DeSitterConstraints.lean`,
`Physics/Quantum/BellTheorem.lean`, `Physics/QFT/Constructive/RenormalizationGroup.lean`,
`Physics/QFT/TwoDimensional/YangMills2D.lean`, `Geometry/FiberBundle/Curvature.lean`,
`Foundations/Pregeometry/{BenincasaDowkerAction,SpinNetwork,SU2Irreps,Sprinkling}.lean`,
`Foundations/InformationTheory/ShannonEntropy.lean`, `docs/YANG-MILLS-CONSTRUCTION.md`,
`docs/WITNESS-DEPTH.md`.*

## Execution pass 20 (2026-07-01→03, s704) — the bulk-lock pass: 13 locks + 6 audit fixes from a per-file recon+audit fleet

The s703 carry-forward said a fresh recon was needed; s704 ran it as a **combined
recon+audit** over all 70 `Validation/*.lean` — and redesigned the fleet mid-session
after two total-loss rate-limit deaths (~2.2M tokens, zero salvage: no agent had
*completed*, and the resume cache banks only completions). The fix: **one scout per
file** (70 small agents, medium effort) instead of 8 cluster scouts — completions
bank incrementally, and three rate-limit deaths later the run salvaged everything
each time via `resumeFromRunId`. Verify stages unchanged (adversarial
BUILD/REJECT per candidate at high effort, refute-first per issue, fail-closed).
The fleet also demonstrated race-safety: verifiers returned REJECT-as-duplicate on
candidates the main loop had already landed mid-flight, discovering them by reading
the live tree.

**13 locks landed (all axiom-clean `[propext, Classical.choice, Quot.sound]`, all
flip-tested or shape-inherited, full build 8620):**

| # | Theorem | File | What it locks |
|---|---------|------|---------------|
| 1 | `berut_encoding_matches_derived` | LandauerTest | the 0.71 kT → 1.02 kT·ln2 conversion (site of the s647 slip) vs `Real.log_two_gt/lt_d9`, half-ulp 1/200; flip = 5 break sites |
| 2 | `awareness_A2_matches_witness` | AwarenessTest | 295 K literal = `siliconSubstrate.temperature` (capstone A2 witness field); flip = 1 break site (the lock IS the missing constraint) |
| 3 | `von_klitzing_1980_matches_si_exact` | CondensedMatterClassicsTest | 1980 discovery (25812.8±0.2 Ω) contains SI-exact `R_K = h/e² = 662607015×10¹⁴/1602176634²` (theory side has ZERO uncertainty since 2019); dev 0.0075 Ω |
| 4 | `sub_mandelstam_tamm_evolution_falsified_tight` (+`_rational`) | QuantumSpeedLimitTest | the falsifier at the ADVERTISED π/2 threshold (`Set.Iio mtSaturationCoefficient`) — the coarse Iic-1 version kept + relabeled |
| 5 | `alpha_codata_shift_is_3_1_sigma` | FundamentalConstantsTest | the headline 3.1σ: `3.1²·(σ₁²+σ₂²) ≤ Δ² < 3.2²·(σ₁²+σ₂²)` (Δ/σ=3.131), squared form = pure rational arithmetic |
| 6 | `alpha_s_1tev_tau_disjoint` | CrossValidation | the extremal α_s pair (0.0923 < 0.316) completing the "pairwise" claim |
| 7 | `glueball_0pp_0mp_disjoint` | CrossValidation | the extremal glueball pair (1.760 < 2.525) completing "no pair overlaps" |
| 8 | `Measurement.overlap_iff_not_disjointFrom` + `overlap_iff_bounds` | CrossValidation | overlap/disjoint exact dichotomy (upgrades the sufficient condition to iff) |
| 9 | `awareness_A3_range_eq` + `awareness_A3_matches_derived` | AwarenessTest | bucket count 2 DERIVED from the stub classifier's range (both inclusions, witnesses `[]`/`['a']`, `Set.ncard_pair`) |
| 10 | `awareness_A4_matches_capstone` | AwarenessTest | 3% budget = capstone ε (bare equality — the un-defeatable drift-lock form, per the fleet's monotone-defeat warning) |
| 11 | `awareness_isAware_at_measured_budget` | AwarenessTest | `IsAware physproofSystem (value/100)` — the Measurement literal load-bearing in the ε slot |
| 12 | `toyabe_koski_exact_szilard_band_matches_derived` | InformationEngineTest | both demon experiments inside EXACT `[0, ln 2]` (closing the `(ln 2, 0.7]` crack); committed band exhibited as proved outer relaxation |
| 13 | `kerr_shadow_coefficient_in_measured_sigma_band` | BlackHoleShadowTest | √27 bracketed at the measurement's own 1σ width [5.191, 5.201] (coverage tightening, NOT a new derivation) |

Also strengthened (not counted as locks): `alpha_s_running_fully_resolved`,
`glueball_spectrum_resolved`, and the 4-domain meta-witness to genuine 3-conjunct
pairwise statements — their docstrings were made TRUE by strengthening.

**6 fleet-confirmed audit fixes:** MutationTest's undisclosed passing mutant is now
DISCLOSED (`alpha_transposed_passes_canonical_band`: the digit-swap α mutant passes
the canonical wide band [137,137.04]; only the test file's own tight 1σ band catches
it — table now carries both rows) + the value-shift strategy prose matched to its
actual ~4400σ implementation; Measurement.lean's zero-uncertainty example now PROVES
its singleton-interval claim + honest `noncomputable` attribution; Consistency.lean's
mathematically-false docstring sentence corrected + stale "25+" count de-numerized.

**Also this session (ops):** the 16 stale `.narratives-db` entries cleared
(evict-then-regen — the cache key hashes `.sorry-db` counts, not live tokens, so
plain regeneration is a no-op for improved files) + 4 honest-prose matcher
exclusions in `narrative-audit.py` (resolved-phrasing→claims-0-open, sorry-free
suffix, OS axiom system, rules-out meta-verbs) with a 10-case adversarial spot-check
keeping the OVERCLAIM direction firing. Deploy gate now passes without override.

**Pass 21+ queue — ~70 adversarially-verified BUILD candidates remain un-built**
(full verdicts with substrate/traps/re-derivations preserved in
`.work/s704/recon-audit-run2-result.json`). Top of queue by verify-confidence:
`bell_test/chsh_tsirelson_matches_derived` cross-wiring (95), NeutrinoTest declared
bands with NO Lean consistency proofs — a scaffold-violation repair (93),
`storz_chsh` model-level LHV falsification (93), BCS lower-edge sharpening via
`2/3 < ln 2 ⟹ e^{2/3} < 2` (92, spans BCSGapRatio.lean + SuperconductorTest in
sync; band tightening 11/5→3 is ratchet-legal), muon g-2 ~5σ significance (92),
Hubble-tension >4σ quantification (92), `bousso_falsifier_universe_entropy` (92),
Shapiro step `h·f/(2e)` wire (90 — MUST land with the confirmed citation fix:
Shapiro 1963 drove 9.3/24.85 GHz, not 10 GHz), graphene plateau bands + falsifier
(90), Josephson/von-Klitzing SI-2019 bands (90/82), hydrogen 1S-2S reduced-mass
residual (90), higgs_vev tightening (90), gw150914 area-theorem geometric upgrade
(90). CAUTION ITEMS: `sun_bekenstein_capacity` verify-confidence was reported on a
0–1 scale (0.62) — re-verify before building; `casimir π²/240` (80) is a SUBSTRATE
seed next to the node (the Measurements are force ratios; the coefficient lives in
prose — s692's "backs no node" stays true in the strict lock sense).

**Fleet-design lessons (load-bearing):** (a) completion is the unit of salvage —
per-item agents bank, cluster agents lose everything; (b) fail-closed verification
composes with concurrent building — the file tree is the coordination layer;
(c) the verifiers did DESIGN work, not just gatekeeping (the A4 monotone-defeat
vector + bare-equality mitigation came from a verify note).

## Execution pass 21 (2026-07-05, s705) — the verified-queue drain: 24 locks + 2 bug fixes + 1 citation fix across 16 files

Worked straight from the s704 adversarially-verified queue
(`.work/s704/recon-audit-run2-result.json`), reconciled against the live tree
first (11 of 76 items were already landed by s704 — the name-grep check gave
one false OPEN: the Kerr √27 1σ tightening landed under a different name;
per-file reads are the reliable stale-check). Build-serial in main; flip
tests on the literal locks (all multi-site breaks); ratchet respected
throughout (the bound-widening hook verified the BCS tightening legal).

**The 24 locks.**
1. `chsh_tsirelson_matches_derived` upgraded `≤` → `=` (BellTest): the
   Tsirelson interval endpoint is now EXACTLY `‖chshOp‖` via s694's
   `chsh_pauli_norm`; the stale "not saturated" disclaimer retired.
2-3. NeutrinoTest scaffold repair: `katrin_seesaw_band_consistent` ([0,2] eV)
   + `delta_m21_solar_band_consistent` ([6,9]×10⁻⁵ eV²) + two
   TestablePrediction instances — the file's two YAML-only `pass: true`
   flags are now kernel-backed (band edges honestly scoped as underived, F16).
4-6. `storz/shalm/giustina_chsh_long_chain`: the LHV bound `2` in the
   falsifiers changes provenance from asserted literal to DERIVED
   (measure-theoretic `chsh_inequality`), per the hensen template.
7. `muon_gminus2_five_sigma_derived`: 5.1 ≤ Δ/σ_c < 5.2 (squared-quadrature
   idiom; exceeds the 5σ discovery convention; prose updated).
8. `hubble_tension_ge_four_sigma`: 4.8 ≤ Δ/σ_c < 4.9 — implies the ">4σ"
   docstring AND certifies "5σ" would be false (two-sided honesty).
9-10. Shapiro step derived + K_J derived (JosephsonRelation +
   JosephsonTest): `shapiroStepMicroVolt = 10·Φ₀[fWb]` proved in
   [20.6,20.8] ⊆ [20.2,21.2]; `josephsonConstantGHzPerVolt =
   2·1602176634·10⁵/662607015` in the SI nominal band + CGPM window; PLUS
   the exact reciprocal `K_J·Φ₀ = 10⁶` — flip test showed a 9th-digit
   drift in `h` passes every band but breaks the exactness (the strongest
   lock class found this session). **Shipped WITH the citation fix**:
   `shapiro_step_10ghz` no longer attributes the 20.7 µV / 10 GHz point to
   Shapiro 1963 (actual drives ≈9.3/24.85 GHz); reworded as an idealized
   standard drive with the 1963 paper cited for step discovery.
11. BCS band tightened `[11/5, 252/65]` → `[3, 252/65]` (3-file sync):
   new bricks `exp_two_thirds_lt_two` ((e^{2/3})³ = e² < 8) +
   `exp_eulerMascheroni_upper_sharp` (e^γ < 2) in BCSGapRatio;
   SuperconductorTest lock synced; `bcs_weak_coupling_band_matches_derived`
   in CondensedMatterBenchmarksTest — the [3,4] band now provably contains
   2π·e^{−γ_E} and the cuprate falsifier excludes the derived constant.
12-13. `josephson_KJ_band_matches_derived` + `von_klitzing_RK_band_matches_derived`
   (CondensedMatterBenchmarksTest): both SI-exact bands now contain the
   derived 2e/h and h/e²; both Measurement literals shown to be truncations.
14. `landauer_band_lower_edge_matches_derived`: the 93/100 edge IS the
   documented rule "1 − the larger σ" (plus σ_Jun ≤ σ_Bérut conjunct).
15. `landauer_unit_matches_derived` (DigitalPhysicsBootstrap, Targets-side
   to respect layer ordering): the node's "1" is the one-bit landauerBound
   in kT·ln2 units, for every T.
16-18. GrapheneQHE: `graphene_half_integer_below` (generic R/(4N+2) < R) +
   `graphene_no_integer_nu1_derived` (ν=1 excluded for EVERY Landau index,
   the header's actual claim) + `graphene_plateau_family_antitone`.
19-23. PrecisionGR interval family: `gr_prediction_mem_{ppn_gamma,ppn_beta,
   gw_speed}_interval` + **the honest negation**
   `gr_prediction_not_mem_hulse_taylor_1sigma` + `_mem_hulse_taylor_2sigma`.
   Kernel-checking the prose PROVED IT FALSE for Hulse-Taylor
   (|0.9983−1| = 0.0017 > 0.0016 = σ, a ~1.06σ miss); prose corrected in
   all three surfaces. The falsifiability apparatus caught our own
   overclaim — validation-as-proof working as designed.
24. `gw150914_horizon_area_theorem_matches_derived` (AreaTheorem): the
   Hawking inequality on DERIVED areas 16πM² (s703 substrate), not
   hand-squared masses; Schwarzschild-vs-Kerr caveat named.
   Plus: `chsh_four_experiment_bands_below_tsirelson` — caught + fixed the
   long-chain docstring overclaim (the 2.83 rational cap is ABOVE 2√2, so
   "≤ 2.83" never established sub-Tsirelson; the four edges are now proved
   ≤ 2√2 itself). Plus graviton strict-subluminality dichotomy + the
   v=c-with-mass falsifier (structure riders, labeled as such).

**The 2 bug fixes.** (a) ElectronGMinus2Test carried a 1000× uncertainty
bug — denominators 10¹⁷ vs the values' 10¹⁴ (YAML was right, Lean wasn't);
fixed, then the honest significance landed: `electron_ae_tension_exceeds_3sigma`
(3.86σ; a "4σ" claim is FALSE: 10404 < 11168) + 2σ disjointness; "~4σ"
prose corrected. (b) BoussoBoundTest falsifier crack closed:
`bousso_falsifier_universe_entropy_tight` moves the threshold from the free
literal 123 to the bound Measurement's own 1σ lower edge (122.31), proved
via contrapositive of the consistency theorem.

**Flip-test log:** NeutrinoTest 7.53→9.53 (3 sites), muon σ 22→62 (bracket
site), Hubble 73.04→70.04 (4 sites), JosephsonRelation h 9th digit (exact
reciprocal only — the band-transparent flip), PrecisionGR 0.9983→0.9985
(4 sites). All reverted clean. Lesson: VERIFY the sed applied before
trusting a 0-error flip result (one silent no-op sed nearly passed as a
"flip test passed").

**Remaining queue (pass 22):** ~30 verified BUILD items below conf 85 —
increasingly single-site value locks (hb 417's lock-collecting zone; apply
the flip-test taxonomy filter hard). Named holdouts: UltimateLaptopTest
Lloyd ceiling (verify found the exact-SI value sits OUTSIDE the committed
band's lower edge by 1.3e46 — the Measurement is fine, the derived-lock
plan needs redesign; do NOT force it), Heisenberg ratio ordering (85),
QuantumCloning pair (85), Jarlskog/CKM structure (85), WBoson sin²θ_W
on-shell (85), SpectralTest Rydberg wire (85), CyclicUniverse coherence
(85), GUT non-unification locks (85/80), muon TestablePrediction band
(82), FQHE (80), BMV phase (80), electron Schwinger leading order (80).
The M-tier γ_E n=16 harmonic enclosure (BCS band → [3.40,3.70]) stays the
named next-level BCS build.

## Execution pass 22 (2026-07-05, s707) — the filtered drain: 12 locks + 1 classification repair + 3 caught falsehoods

Session opened on a misrouted objective: the briefing's #1 and fallback-1
(`quantum_exact_cost_open`, `a1_selfmodel_regress_unpriced_open`) turned out
to be s706's V4 paper-revision PERMANENT admissions whose `.sorry-db` tags
were never applied — the exact GOTCHAS PhysProof-5 classifier regression.
Statement verification caught it before any attack; both tagged
permanent-by-design; attackable pool restored to 12. Then pass 22 proper,
filtered hard by the flip-test taxonomy (exact identities, structure
derivations, constraint repairs; single-site value locks skipped):

1. **The quantum-metrology exact triangle closes** (JosephsonRelation):
   `vonKlitzingConstantOhm` named + `K_J²·R_K = 4·10²⁴/662607015` EXACT +
   `R_K` provably determined by `K_J`. With s705's `K_J·Φ₀ = 10⁶`: three
   constants, two SI literals, three exact identities — flip test: a
   9th-digit `e` drift breaks 4 sites while every band passes. The hb-419
   shared-literal sweep's first delivery.
2. **Kobayashi–Maskawa three-generation necessity, kinematic core**
   (CPViolationTest): `two_generation_jarlskog_vanishes` — for EVERY
   `U ∈ U(2)` the rephasing-invariant quartet has zero imaginary part
   (row-orthogonality collapse to `−|U₀₁|²|U₁₁|²`); conjoined with the
   measured `J > 0` in `three_generations_required_matches_derived`. The
   1973 argument the file had cited as prose for 60+ sessions.
3. **Werner universal-cloning law priced** (QuantumCloningTest):
   `wernerUniversalFidelity (N) = (2N+1)/(3N)` + exact instances (5/6,
   7/9) + strict antitonicity for all pairs + the derived lock; **caught
   falsehood #1**: the REFERENCES excerpt quoted the formula as
   `(N+1)/(2N+1)` (gives 3/5 at N=2, not 5/6) — fixed. Optimality
   honestly open (multi-session symmetric-subspace build).
4. **Tensor-product no-cloning** (same file): `no_perfect_cloning_tensor`
   — the genuine Wootters–Zurek linearity-vs-quadratic argument on the
   vKron substrate; the existing direct-sum obstruction re-scoped from
   "the kernel of no-cloning" to the honest sibling it is.
5. **On-shell weak mixing angle derived** (WBosonTest):
   `sin_sq_thetaW_onshell = 1 − (m_W/m_Z)² ∈ [0.22337, 0.22339]` exact;
   **caught falsehood #2**: the ratio-band docstring justified [0.87,0.89]
   from the MS-BAR 0.23121 — a scheme conflation (√(1−0.23121)=0.8768 vs
   measured 0.88126); the ~0.008 MS-bar/on-shell gap is now a bracketed
   THEOREM (`thetaW_scheme_gap_in_band`, [0.007, 0.009]) instead of a
   silent confusion; two docstring sites corrected.
6. **Schwinger term derived** (ElectronGMinus2Test): `α/(2π)` at
   CODATA-2022 α ∈ (0.0011614, 0.0011615) via d4 π-bounds +
   `|a_e^{Fan2023} − α/2π| < 2×10⁻⁶` — one-loop QED reproduces the most
   precise measurement in physics to 0.16%, residual honestly priced as
   the unformalized 2–5-loop content. The file's first derived lock.
7. **Rydberg frequency wired** (SpectralTest): the 16-digit free literal
   now bracketed by the derived `Ry = α²m_ec²/2` (FCT) through the
   SI-exact `e/h`; direct product reproduces it to ~3×10⁸ Hz (10⁻⁷
   relative); honest scope: the chain pins 5–6 digits of 16.
8. **GLM √N law antitonicity** (HeisenbergMetrologyTest): strict for every
   photon-number pair; the file's literal-vs-literal comparison is now a
   law-instance shadow.

**Never-give-up gate:** genuine constructor attempt on
`H0_global_sections_unconditional` (rotation pickup, honest fail at the
opaque axiom-schema, logged, reverted).

**Ops note:** bare `scripts/sorry-scan.sh` fail-closes on the published-done
813→679 baseline (the provenance-recount guard) — the lifecycle invocation
handles it; the pre-commit hook's warn is cosmetic. Worth a one-line baseline
handling fix in a housekeeping session.

**Remaining queue (pass 23):** the sub-filter tail — FQHE (80), BMV phase
(80), GUT non-unification pair (85/80), CyclicUniverse coherence (85), muon
TestablePrediction band (82), Buzek–Hillery achievability (72, M-tier, the
one genuinely new derivation left), UltimateLaptop Lloyd lock (REDESIGN
required — do not build as specified). Most are single-site value locks;
apply hb 417's stopping question honestly before building any.

## Execution pass 23 (session 708, 2026-07-05) — the tail drained under the hb 417 filter; the queue is now EMPTY

**8 landings, 12 files, 6 commits** (945f7a689 → 096137a3d), all
flip-tested, all adversarially verified (4-lane recon fleet + 2 verify
agents + 3-critic close fleet). One honest SKIP.

1. **Bužek–Hillery achievability (the M-tier centerpiece)** — NEW module
   `Physics/Quantum/BuzekHillery.lean` (14 decls, axiom-clean): the
   explicit 1996 cloner as an integer-amplitude 3-qubit table (√6-scaled,
   disclosed); both clone marginals hand-rolled-partial-traced to
   `(2/3)|ψ⟩⟨ψ| + (1/6)·1`; fidelity EXACTLY 5/6 for EVERY unit input —
   the underlying identity is homogeneous (`⟨ψ|ρ|ψ⟩ = (5/6)‖ψ‖⁴`, pure
   `ring`); ×6 isometry witness; trace/Hermitian sanity. Wired via
   `buzek_hillery_achievability_matches_derived`. Optimality stays cited
   (Werner 1998/BEM 1998, multi-session symmetric-subspace build).
   Verify fleet REFUTED the recon's fidelity coefficient
   ((2/3)S²+(1/6)S is wrong — (5/6)S² is right) and a fabricated page
   number (4446→1844); the implemented route confirmed numerically.
2. **Six exact-identity locks (hb 419's falsifier ANSWERED — five more
   shared-literal pairs existed):** Rydberg m⁻¹↔Hz exact epoch gap
   (818.440094 Hz = the 2018→2022 R_∞ shift, exact rational, SpectralTest
   × FundamentalConstantsTest); proton-mass CODATA chain
   (ratio×m_e−m_p = 3789027/10¹⁶ exact, FCT × ParticleZoo); PDG proton
   2-file truncation delta (exactly 1/6250000, QCD × ParticleZoo — the
   suite's only cross-file duplicate of a MEASURED constant);
   eOverH×2 = K_J×10⁹ (the exact triangle → quadrilateral);
   graphene plateaus = exact R_K fractions (flip test proved the
   DEFEAT-VECTOR value: drifting both in-file sites "consistently"
   rebuilds clean and only the cross-file lock breaks); R_K/K_J
   floor-bracket pins (the last digit the pass-21 bands leave free).
3. **BMV phase derivation** — `bmvNewtonianPhase_derived` =
   533944000/1054571817 ≈ 0.5063 rad through the four design-literal
   projections (previously inert: flipping mass/separation/time broke
   NOTHING; now 4 sites break). **Fixed a dimensionally-wrong published
   formula** (`G m²t/(ħd³)` carries m⁻²; corrected to `1/d` per Bose et
   al. 2017) on 2 surfaces.
4. **GUT non-unification pair** — `unification_condition` had zero
   theorems repo-wide. Four landed: SM couplings PROVABLY never meet
   (∀M; rational contradiction), SM crossings disagree >25%, MSSM
   crossings agree <0.5% (1/211), exact MSSM coincidence refuted
   (5.25≠5.275). Three "converge PRECISELY" prose surfaces updated.
5. **FQHE Laughlin pumping** — `σ_xy·Φ₀ = νe` for all ν,e,h + the ν=1/3
   quasiparticle charge + floor-of-value lock. Local Φ₀=h/e (NOT the
   superconducting h/2e — 1/6 trap named by the recon).
6. **Muon Schwinger anchor** — the electron file's pass-22 bracket
   transfers by lepton universality; the band's "QED scale" name gets
   its formula-side witness (~10 lines, as re-priced).
7. **Lloyd HONEST REDESIGN** (original spec correctly NOT built — s704
   verifier proved it impossible): `lloydCeilingDerived = 4c²/h` exact
   (π cancels); **`lloyd_printed_si_gap_in_band`** — Lloyd's printed
   5.4258e50 exceeds SI-exact by [2,3]×10⁴⁶ (exact: 2.30041×10⁴⁶ — MORE
   than the stated 1×10⁴⁶ σ), the θ_W scheme-gap idiom; 4-digit
   agreement lock; falsifier outer-bound; ~37-OOM headline priced
   against the derived value; Foundations siblings co-locked. Band
   re-labeled NOT widened; literal untouched (source-faithful).
8. **SKIP_DECORATIVE (honest):** CyclicUniverse coherence S·T²=1/(4π) —
   Λ cancels exactly, the instantiation is not load-bearing (its own
   s704 verifier note); fails hb 417. Not built, on the record.

**Prose-vs-source catches this pass (hb 420 series, #5 and #6):**
the Rydberg docstring was DOUBLY false (product claim off by 818 Hz
with its own inputs; 2400 Hz uncertainty matches NO CODATA epoch — true
concise form 6400, fixed on 3 surfaces) and the Lloyd 5-digit
justification was false (corrected in-docstring). Both found by
adversarial read-back, neither by any scanner.

**QUEUE STATE: the pass-20 verified queue is EMPTY.** Every BUILD item
is landed or honestly skipped; the Lloyd redesign was the last. The
campaign's next move is NOT a pass 24 from this queue — it is either a
fresh full-suite recon (the s702 lesson: re-run the recon when the pool
reads dry) or the genuinely multi-session builds (Casimir mode-sum, ML
mean-energy QSL, BCS n=16 γ-enclosure, symmetric-subspace cloning
OPTIMALITY — now adjacent to the new BuzekHillery substrate).
