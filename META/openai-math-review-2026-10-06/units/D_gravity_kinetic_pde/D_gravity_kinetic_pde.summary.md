# D_gravity_kinetic_pde — summary (58 families)

Tiers: 3 T1, 2 T2, 8 T3, 45 T4. One row per family in `D_gravity_kinetic_pde.jsonl`; every PhysProof claim there carries a file:line.

## T1-ACTIONABLE (ranked)

**1. 260 Spacetime Penrose inequalities.** Lean `CKSBondiPenrose`; `OAI/Geometry/Relativity/CKS` is 336 files, ~59k lines, grep finds 0 sorry / 0 axiom.
- LEAN-CERTIFIED: (a) `area_controlled_end_replacement`: 3-D initial data (g,K) with DEC, a Cha–Khuri–Sakovich hyperboloidal end and strictly future-timelike Bondi 4-vector admit AF replacements that agree on compacts, keep DEC, lose at most a factor (1−ε)→1 of enclosing area, with ADM energy → Bondi mass √(E²−|P|²), momentum → 0. (b) `schwarzschild_equality_examples`: for every m>0 the Schwarzschild exterior meets all hypotheses with Bondi mass m, minimum enclosing area 16πm², m = √(A/16π). The spacetime metric is a genuinely indefinite field on ℝ×ℝ³ (advanced coordinates), proved smooth, symmetric, nondegenerate, unit normal of norm −1.
- The general Penrose inequality is NOT certified: `MainProof.lean:56` assumes `WeakAFExteriorInequality`.
- **Action 1 (L1 doc edit):** stale — `docs/FRONTIER-RESEARCH.md:30` ("No proof assistant supports indefinite metrics"), `:31-33` (curvature/Ricci/Einstein "exist nowhere"), `:42-47` (timeline), `:216`, `:279`; `docs/QUANTUM-GRAVITY-ROADMAP.md:43-45` ("frontier diagnosis stands"). OAI now has Minkowski + Schwarzschild metrics, initial-data GR (constraint densities, DEC, ADM mass/momentum), null expansions θ±/MOTS, Bondi 4-vector, minimum enclosing area. Still missing: general Lorentzian manifolds, null hypersurfaces, Raychaudhuri, Einstein evolution, PMT/Penrose themselves — so QG-ROADMAP item 1 is NOT supplied.
- **Action 2 (s676 derivation, L2 port into a new `Geometry/Relativity`):** `schwarzschildHorizonArea M := 4π(2M)²` is a definition (`Validation/QuantumGravity/BekensteinTest.lean:201`); OAI proves 16πm² from the metric. PhysProof's Mathlib already has `ContMDiffRiemannianMetric`.
- **Action 3 (L1 Validation, no port):** Penrose-type mass–area vertex. Kerr A_f ≤ 16πM_f² plus the landed area theorem (`AreaTheorem.lean:305`) gives Hawking's bound E_rad ≤ M₁+M₂−√(M₁²+M₂²); GW150914: 3.0 ≤ 18.8 M☉, norm_num-checkable from existing Measurements; role distinct from the four holographic vertices.
- Gaps: toolchain v4.34.1 vs v4.30.0-rc1; no Kerr in the Lean.

**2. 376 Universal computation in forced Navier–Stokes.**
- LEAN-CERTIFIED (`ForcedNavierStokesComputation.lean:206`): for every one-tape Turing machine M and input w there are computable smooth compactly supported U, f₀, f₁; U starts from rest and, with zero pressure, solves NS with force f₀+νf₁ for EVERY ν>0 (unique in the comparison class); the particle from (4,0,0) enters (−1,2)³ iff M halts.
- The zero-sorry tree also proves `exists_fixed_universal_machine` (`FixedInterpreter.lean:83`, on Mathlib TM0) and `*_particle_undecidable_unconditional` (no computable decider, via `ComputablePred.halting_problem`) — PhysProof's `spectral_gap_undecidable` idiom (`Targets/SpectralGapUndecidability.lean:588`).
- Caveat explicit in the Lean: f₀, f₁ are DEFINED from U; universality lives in controlled incompressible transport, not autonomous fluid dynamics.
- **Action (L1):** cite as the first kernel-checked end-to-end "physical system computes ⇒ halting undecidable" reduction in `SpectralGapUndecidability.lean` (physics side = 3 axioms, `:737,:760,:840`), `Papers/bootstrap/drafts/07-boundary.tex:160-168`, and `DigitalPhysicsBootstrap.lean:520-543` ("computation is physical" rests only on Landauer positivity). Optional port of the small computability kit. Does NOT discharge the CPW axioms (quantum lattice gap).

**3. 348 Einstein 4-manifolds.** LEAN-CERTIFIED (`EinsteinFour`): Christoffel, Riemann, Ricci, sectional curvature and Ric = λg defined in charts on arbitrary smooth manifolds; positively curved closed Einstein 4-manifolds are S⁴, CP², RP⁴. **Action:** bundle with the 260 doc refresh as independent evidence against `FRONTIER-RESEARCH.md:31-33/:42-44`. Riemannian only.

## T2-SUBSTANTIVE (ranked)

**1. 371 Defocusing NLS blowup.** The theorem is irrelevant; the ~350-line Mathlib-only template is not (`Nonlinear/GaussianFourier.lean:51,93`, `GaussianRealization.lean:64`, `GaussianFullSupport.lean:138`): an infinite-dimensional torus Gaussian measure as a random Fourier series in weighted ℓ² (`Measure.infinitePi` → a.s. ℓ² → full support). Axiom-free finite-volume route into charter Layer 4 (torus GFF), alternative to `minlos_extension_axiom` (`Analysis/Measure/Cylindrical.lean:425`); PhysProof's Mathlib has `infinitePi`, `gaussianReal`. Gap: d=12 Sobolev weights, redo for d=4 GFF weights (L1/L2).

**2. 362 Relativistic Vlasov–Maxwell.** Full Lean, ~90k lines, 0 sorry: large-data global classical existence, smoothness, uniqueness; energy conservation proved. PhysProof has no kinetic theory (`Physics/Classical/Maxwell.lean` is 4-potential only). Value: scale calibration — one global-regularity theorem ≈ 90k lines vs the charter's ~100k LOC for all 15 layers (`docs/YANG-MILLS-CONSTRUCTION.md:605`), worth a sentence (L1); possible port of an E/B Maxwell Cauchy layer (L2).

## Cross-cutting

- `Targets/HolographicEntropyCone.lean:10` ("minimal-surface infrastructure absent from both Mathlib and the project") is still literally true, but Apache-2.0 Lean now has metric integral currents with sharp CAT(0) fillings (337, valid in hyperbolic space) and minimum-enclosing-area machinery (260) — worth a pointer.
- OAI depends on `abenenson/rellich-kondrachov` (Sobolev compact embedding) — possibly relevant to Layer 5; not inspected.

## T3-CONTEXT

- **087:** Mahler (symmetric, general) and Gromov width(K×K°)=4 certified; the upper bound uses a kernel-checked Gromov NONSQUEEZING theorem (`PolarProducts/Nonsqueezing.lean:111`) — the "symplectic camel" reading of uncertainty; cite beside `HilbertSpaceQM.lean:321`. Sign convention opposite to `Hamiltonian.lean:820`.
- **146:** positive KS entropy of the Chirikov standard map for all k≥k₀ (KS entropy defined from scratch); It-from-Bit context (chaos produces information; Brudno not formalized).
- **363:** Boltzmann nonuniqueness among renormalized solutions with momentum conservation, energy inequality and H-theorem-type entropy dissipation: thermodynamic admissibility does not select a unique evolution.
- **364:** Boltzmann–Grad limit over the whole lifespan (manuscript).
- **264:** strong cosmic censorship near Kerr (manuscript).
- **335:** PSC ⇒ rational inessentiality ⇒ no PSC on Tⁿ#M ⇔ Riemannian PMT (manuscript).
- **337:** integral currents + sharp CAT(0) fillings certified; GMT substrate for a continuum RT statement.
- **375:** De Giorgi in ℝ⁸ = stable φ⁴ domain walls are planar (manuscript).

## T4-NONE (no PhysProof module or target)

Dynamics: 143 limit cycles; 144 Koopman spectrum; 145 qualitative ℤ-mixing ≠ the ℤ^d Wilson–Gibbs decay M2 needs; 147 billiards; 148 self-similar dimension; 149 reaction networks; 150 ergodic triangle billiards; 151, 152 entropy/smooth models; 153 Bernoulli convolutions; 154 multiple ergodic averages. Geometry: 333, 334 isometric immersions; 336 scalar-curvature width; 338, 359 Kähler; 339 entropy rigidity; 340–343, 347 symplectic topology; 344 Blaschke; 345 closed geodesics; 346, 349 minimal varieties; 351 Ricci flow; 352 Calabi flow; 353 affine Bernstein; 354 torus isoperimetry; 355 MCF; 356, 357 RCD; 358 conjugate points; 361 harmonic dimension. PDE/OT: 350 nodal sets; 360, 374 optimal transport; 366 Mumford–Shah; 367 Bernoulli free boundary; 368 Ball–Evans; 369 hot spots; 370 Lane–Emden Liouville (no stellar structure in PhysProof); 372 elasticity; 377 infinity-harmonic.
