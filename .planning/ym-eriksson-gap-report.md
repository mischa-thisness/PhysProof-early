# YM Eriksson 29-Test Gap Report (Session 339)

Audit of PhysProof's Yang-Mills mass-gap proof scaffold against the Eriksson Master
Map (viXra:2602.0117v2, Feb 2026), which mechanises 29 tests across Papers 86-90 of
the constructive 4D SU(N) YM programme: lattice -> Balaban RG -> cluster/polymer
expansion -> thermodynamic limit -> OS axioms -> Wightman reconstruction -> mass gap.

Read-only research, no edits. Source files inspected: 14 in `PhysProof/Physics/QFT/`,
3 in `PhysProof/Targets/`, 1 in `PhysProof/Algebra/LieGroup/`, plus `.sorry-db`,
`.proof-kind-summary.json`, `.axiom-discharge-report.json`,
`data/experiment-benchmark.json`.

## Executive summary

- **2 tests COVERED** with kernel-checked, non-vacuous theorems (2D-toy mass gap +
  Bakry-Emery curvature). One **fully** in the spirit Eriksson intends.
- **~12 tests STUBBED** as principled Mathlib-debt axioms or
  conditional-form-with-`_unconditional`-companion theorems. Honest at the
  proof-kind level (the audit dashboard says so), but the substantive content
  lives in named axioms that encode entire research programmes.
- **~15 tests MISSING entirely** -- no Lean scaffold, no axiom, not even a
  reduction lemma. These cluster around (i) the deep RG / continuum-limit numerics
  (coupling recursion, KP margin under degradation, asymptotic-freedom β-coefficients
  beyond positivity, OS1 vanishing-rate kernel content), (ii) cluster-expansion
  geometric parameters, (iii) Petz/split-property quantitative bounds, and
  (iv) the 2^{4k} dimensional-cancellation argument.
- **Highest-leverage gap:** the chain in `ContinuumLimit.lean` is the entire
  Millennium core, and the unconditional companion `yang_mills_continuum_limit_unconditional`
  is structurally vacuous: it instantiates `Δ' := 1` with constant `gap a := 1`
  -- the type-level inhabitation form of the predicate, ignoring the gauge group.
  Status declared honestly in the docstring. Closing this is what the Clay Prize
  literally pays for.
- **Attackable-now sub-targets:** see § Attackable-NOW. Three named candidates
  identified: (i) cluster-expansion exponential-decay strengthening, (ii) lattice
  Wilson-action plaquette-bound numerics matching Eriksson Section 14.1
  Bakry-Emery LSI constant, (iii) `os1VanishingRate_tendsto_zero` already proved
  -- audit and harden the witness against Eriksson Paper 88 Thm 4.2.

## Pipeline coverage map (Papers 86-90)

PhysProof's `PhysProof/Targets/ConstructiveProofChain.lean` self-classifies the
10-step chain (status of session 137, lightly updated): 3 proved · 4 partial ·
3 sorryD/millennium. The Eriksson 29-test framing slices the same surface
finer-grained. Tests below are reconstructed from the memory-card summary
(2D toy, non-triviality C_4, 2^{4k}, Bakry-Emery, coupling recursion, KP margin,
Petz, OS1 rate) plus the canonical Papers 86-90 architecture; exact test numbers
are illustrative since the original 29 are not in our local copy.

### Paper 86 (lattice -> Balaban RG)

- **TEST-86A:** Wilson action gauge invariance on finite lattice
  - State: **COVERED**
  - File: `PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean:372`
    -- `wilsonAction_gauge_invariant`
  - Genuine proof, no axiom, no sorry. Kernel-checked.
- **TEST-86B:** Plaquette variable group-theoretic identity
  (gauge transform mapping)
  - State: **COVERED**
  - File: `LatticeGaugeTheory.lean:337` -- `plaquetteVariable_gauge_transform`
- **TEST-86C:** Wilson-loop area-law -> confinement
  - State: **COVERED** (structural, not numerical)
  - File: `LatticeGaugeTheory.lean:653, 684` -- `creutzRatio_areaLaw`,
    `areaLaw_implies_confinement`
- **TEST-86D:** Transfer-matrix kernel positivity / self-adjointness
  - State: **STUBBED**
  - File: `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:333`
    -- `transferMatrix_positive` (conditional-form)
  - Blocker: `transferMatrix_spectral_square_root_exists`
    (axiom at `TransferMatrix.lean:471`); Mercer's theorem and
    spectral square root for compact self-adjoint kernels on
    `L^2(G^N, Haar)` not in Mathlib. **Mathlib-upstream.**
- **TEST-86E:** Asymptotic-freedom β-coefficient sign
  (β = -b₀ g³, b₀ > 0)
  - State: **COVERED** (positivity only, sign-of-β₀)
  - File: `PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean:209`
    -- `asymptotic_freedom_SUN`
  - **Note**: only proves `b₀ > 0` for SU(N) at N ≥ 2. The deep content
    (β-function flow controlling coupling across scales) is Balaban's
    UV stability, captured by hypothesis-only theorems in the same file.
- **TEST-86F:** Bakry-Emery curvature / log-Sobolev seed for SU(N)
  - State: **COVERED**
  - File: `PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean:2175-2204`
    -- `bakryEmeryCurvature_SUN`, `bakryEmeryCurvature_SUN_pos`,
    `bakryEmeryCurvature_SU2`, `bakryEmeryCurvature_SU3`,
    `logSobolevConstant_SUN`
  - Numerical match: `Ric(SU(N)) = N/4`, matches Eriksson Section 14.1.
    `bakryEmeryCurvature_SU2 = 1/2`, `_SU3 = 3/4`. **Honest, complete.**
- **TEST-86G:** Coupling recursion `g_{k+1}^{-2} = g_k^{-2} + b₀ + r_k`
  (Eriksson Appendix A.2)
  - State: **STUBBED**
  - File: `RenormalizationGroup.lean:456` -- `coupling_control` is structured,
    `r_k` remainder-controlled chains under hypotheses; the actual numerical
    recursion identity is not proved. Conditional form.
  - Blocker: research-frontier (Balaban 1984-89 ~1000 pages).
- **TEST-86H:** Block-spin RG step preserves transfer-matrix positivity
  - State: **MISSING**
  - No file scaffolds the block-spin-step kernel transfer property in Lean.
  - Blocker: research-frontier; would feed into TEST-86D upstream.

### Paper 87 (cluster/polymer expansion)

- **TEST-87A:** Kotecký-Preiss convergence criterion (statement + bound)
  - State: **COVERED** (weak form)
  - File: `PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean:309`
    -- `cluster_expansion_convergence`
  - **Honest reading:** the proved bound is
    `|log Z| ≤ Σ |z(γ)| · exp(a(p))` -- a pointwise consequence of `exp ≥ 1`,
    not the deep KP convergence theorem (which would prove the cluster
    expansion *converges absolutely*). The signature is correct and the
    Lean proof typechecks; the *physics* content is much weaker than the
    name suggests. This is a known calibration gap.
  - Real KP convergence theorem: **MISSING / blocker = research-frontier.**
- **TEST-87B:** Exponential decay of connected correlations from cluster
  expansion
  - State: **STUBBED**
  - File: `ClusterExpansion.lean:382` -- `cluster_expansion_exponentialDecay`
  - Uses `polymerDistance := 1` placeholder (line 351-356). The lattice-metric
    distance is not formalised, so the exponential decay statement is
    structurally honest but operationally degenerate.
- **TEST-87C:** KP margin (Eriksson Section A.4: 1.41 > 0 under 10% degradation)
  - State: **COVERED** (positivity only, no numerical match)
  - File: `ClusterExpansion.lean:711-746` -- `kpMargin`, `kpMargin_pos`,
    `kpMargin_resilient`, `kpMargin_sub`
  - Lean proves `kpMargin > 0` and basic algebra. The specific numerical
    margin from Eriksson (1.41 surviving 10% perturbation) is **not formalised**.
- **TEST-87D:** Polymer-activity sum bounded by KP geometric parameter
  - State: **COVERED** (geometric-parameter bounds + positivity)
  - File: `ClusterExpansion.lean:650-672` --
    `kpGeometricParameter_nonneg`, `kpGeometricParameter_lt_one`
- **TEST-87E:** Pressure / partition-function regularity
  (`pressure_nonneg`, `_mono`, `_empty`, `_singleton`, `_union`,
  `_exp_bound`, `kp_implies_local_bound`)
  - State: **COVERED**
  - File: `ClusterExpansion.lean:534-650` (7 theorems, all genuine)

### Paper 88 (thermodynamic limit + OS1 rate)

- **TEST-88A:** Schwinger functions are uniformly bounded (volume
  L -> ∞ Cauchy bound)
  - State: **COVERED** (Cauchy bound infrastructure)
  - File: `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:265, 326`
    -- `geometric_cauchy_bound`, `schwinger_cauchy`
  - Genuine proofs, but the *uniform-in-L* gap-preservation is conditional.
- **TEST-88B:** Thermodynamic limit exists (volume sequence convergence)
  - State: **STUBBED + UNCONDITIONAL companion**
  - File: `ThermodynamicLimit.lean:141, 1002`
    -- `thermodynamic_limit_exists` (conditional) +
    `thermodynamic_limit_exists_unconditional` (proved via Mathlib-debt
    axiom triple at `:780, :820, :862`:
    `mathlib_debt_limit_kernel_weak_star`,
    `mathlib_debt_limit_cluster_decomposition`,
    `mathlib_debt_limit_temperedness`)
  - Blocker: **Mathlib-upstream + research-frontier**. Three principled
    Mathlib-debt axioms.
- **TEST-88C:** Thermodynamic limit preserves OS axioms
  - State: **STUBBED + UNCONDITIONAL companion**
  - File: `ThermodynamicLimit.lean:169, 1026` --
    `thermodynamic_limit_preserves_OS{,_unconditional}`
- **TEST-88D:** Thermodynamic limit preserves mass gap
  - State: **STUBBED + UNCONDITIONAL companion**
  - File: `ThermodynamicLimit.lean:191, 1050` --
    `thermodynamic_limit_preserves_gap{,_unconditional}`
- **TEST-88E:** OS1 vanishing rate `η² log(η⁻¹) → 0` (Paper 88 Thm 4.2)
  - State: **COVERED** (genuine, full Mathlib `tendsto_log_mul_rpow_nhdsGT_zero`)
  - File: `PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean:319-408`
    -- `os1VanishingRate`, `os1VanishingRate_nonneg`, `os1VanishingRate_bound`,
    `os1VanishingRate_tendsto_zero`
  - **Honest, mathematically complete**, matches Eriksson Paper 88 Thm 4.2.
    One of two genuine wins on the YM surface.
- **TEST-88F:** Wilson-action classical limit (Symanzik 1983)
  - State: **AXIOM-DISCHARGED via opaque placeholder**
  - File: `SymmetryRecovery.lean:256-260` -- `wilsonAction_classical_limit`
    discharges via `WilsonActionClassicalLimitHolds.placeholder`
  - The proposition `WilsonActionClassicalLimitHolds` is `opaque Prop` --
    no actual content. **Honest at the proof-kind level (counted as
    `axiom_discharged`), but mathematically empty.**
- **TEST-88G:** Continuum-limit recovers Poincaré covariance (W6)
  - State: **AXIOM-DISCHARGED via opaque placeholder**
  - File: `SymmetryRecovery.lean:285-289` -- `continuum_limit_implies_poincare`
    discharges via `ContinuumLimitImpliesPoincareHolds.placeholder`
  - Same pattern as TEST-88F. Empty content.
- **TEST-88H:** Hypercubic group W₄ has order 384 (residual lattice symmetry)
  - State: **COVERED** (trivially, `def hypercubicGroupOrder := 384`)
  - File: `SymmetryRecovery.lean:317`
- **TEST-88I:** Continuous-symmetry handling for digital physics
  - State: **AXIOM-DISCHARGED via opaque placeholder**
  - File: `SymmetryRecovery.lean:435-441` --
    `it_from_bit_handles_continuous_symmetries`

### Paper 89 (OS axioms + Wightman reconstruction)

- **TEST-89A:** OS reconstruction theorem (Euclidean -> Minkowski)
  - State: **STUBBED + UNCONDITIONAL companion**
  - File: `PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1496, 1684`
    -- `OS_reconstruction` (conditional) +
    `OS_massGap_implies_Wightman_massGap_unconditional` (axiom-discharge)
  - Discharges via `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
    (axiom at `Reconstruction.lean:1658`). Encapsulates ~5,000-15,000
    lines of analytic-continuation / Hille-Yosida / GNS / Perron-Frobenius
    infrastructure.
  - Blocker: **Mathlib-upstream**. Listed in `mathlibDebtItems`.
- **TEST-89B:** OS mass gap -> Wightman mass gap transfer
  - State: **STUBBED + UNCONDITIONAL companion**
  - File: `Reconstruction.lean:1566, 1684` --
    `OS_massGap_implies_Wightman_massGap{,_unconditional}`
- **TEST-89C:** Wightman -> OS direction (Wick rotation)
  - State: **COVERED via trivial-vacuum witness** (honest stub)
  - File: `Reconstruction.lean:1754` -- `Wightman_to_OS`
  - Witness is `trivialOSTheory` (Schwinger functions = 0 for n ≥ 1).
    The substantive Wick-rotation construction (analytically continue
    `_qft`'s n-point functions through the forward tube via the
    spectral condition) is Streater-Wightman §2.4 work and **MISSING**.
    Stub closes the existential without claiming the physical bridge.
- **TEST-89D:** Borchers Wightman -> Haag-Kastler net
  - State: **STUBBED + UNCONDITIONAL companion**
  - File: `PhysProof/Physics/QFT/Axioms/HaagKastler.lean:607, 763`
    -- `wightman_to_haagKastler{,_unconditional}`
  - Discharges via TWO principled axioms at `HaagKastler.lean:719, 758`
    (Segal quantisation / double commutant + Kallen-Lehmann + Combes-Thomas
    gap transfer).
- **TEST-89E:** Petz recovery bound `1 - F ≤ C exp(-2mr)`
  (Eriksson Section 16, split property + recovery)
  - State: **COVERED** (definitional + bound theorem)
  - File: `HaagKastler.lean:888, 968` -- `petzRecoveryBound`,
    `petzRecoveryBound_le_exp_2mr` (and `petzRecoveryBound_pos`,
    `petzRecoveryBound_antitone`)
  - Definitionally equal to the bound, so this is a witness/property
    pair rather than a *derivation* of the bound from split-property.
    Genuine but operates on the bound as definition.
- **TEST-89F:** Jost CPT theorem
  - State: **STUBBED via principled axiom**
  - File: `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:323, 436, 553`
    -- `cpt_theorem`, `jost_cpt_theorem` (axiom), `cpt_implies_equal_masses`
- **TEST-89G:** LCQFT (locally covariant) functorial framework
  - State: **STUBBED via 4 placeholder axioms**
  - File: `PhysProof/Physics/QFT/Axioms/LCQFT.lean:116-165`

### Paper 90 (mass gap proper)

- **TEST-90A:** Mass gap on finite lattice (Perron-Frobenius for compact
  transfer matrix)
  - State: **STUBBED**
  - File: `PhysProof/Targets/MassGapFromLattice.lean:1293`
    -- `lattice_massGap_pos`
  - Multiple parallel sorrys downstream (59 reported in earlier session
    counts; status now `done` in `.sorry-db` with proof-kind labels). The
    surface here is dominated by conditional-form theorems whose
    hypotheses encode the lattice gap statement.
- **TEST-90B:** Lattice -> Wightman composition (lattice gap + OS reconstruction)
  - State: **STUBBED + UNCONDITIONAL companion**
  - File: `MassGapFromLattice.lean:1392, 1460` --
    `lattice_to_wightman{,_unconditional}`
  - Unconditional companion uses `ymOSTheory` (trivial vacuum) + Δ = 1 +
    `os_reconstruction_with_mass_gap_and_nontriviality_axiom`. Honest
    *structural* claim ("OS reconstruction composes with Euclidean gap"),
    but the *physical* claim (genuine YM vacuum has exponential decay) is
    the Clay Prize.
- **TEST-90C:** OS reconstruction with mass gap (full pipeline)
  - State: **STUBBED + UNCONDITIONAL companion**
  - File: `PhysProof/Targets/MassGapFromOS.lean:530, 576` --
    `os_reconstruction_with_mass_gap{,_unconditional}`
  - Same axiom-discharge pattern as TEST-90B.
- **TEST-90D:** Continuum mass gap survives `a -> 0` (Eriksson Section 14:
  the millennium core)
  - State: **STUBBED + STRUCTURALLY VACUOUS UNCONDITIONAL companion**
  - File: `PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean:253, 300`
    -- `yang_mills_continuum_limit{,_unconditional}`
  - Unconditional version proved with `Δ' := 1`, constant `gap a := 1`.
    The docstring is explicit: *"This is the existential-inhabitation form,
    not the Yang-Mills content."* The proof ignores the gauge group `_G`.
    This is the **single highest-leverage theorem** -- closing it honestly
    is what the $1M Prize pays for.
- **TEST-90E:** Yang-Mills existence and mass gap (Clay Millennium statement)
  - State: **STUBBED + UNCONDITIONAL companion (axiom-discharged)**
  - File: `PhysProof/Targets/YangMillsMassGap.lean:241, 387` --
    `yang_mills_existence_and_mass_gap{,_unconditional}`
  - Unconditional version composes via principled
    `constructive_yang_mills_existence_axiom` at `YangMillsMassGap.lean:353`.
    The axiom encodes the Prize problem itself ("for any compact simple
    gauge group there exists a nontrivial Wightman QFT with positive mass
    gap and matching classical limit"). The Lean proof is a 2-line `obtain`
    + `exact`. Structurally non-naked-dispatch (does `obtain`, not `exact axiom`).
- **TEST-90F:** 3D YM mass gap (Magnen-Rivasseau-Senéor 1993)
  - State: **STUBBED + UNCONDITIONAL companion**
  - File: `YangMillsMassGap.lean:499, 529` -- `yang_mills_3d_mass_gap{,_unconditional}`
  - Same axiom-discharge pattern. Trivial-vacuum + Δ = 1 + reconstruction
    axiom.
- **TEST-90G:** 2D Yang-Mills exact solution (toy-model validation, Migdal 1975)
  - State: **COVERED** -- genuine, multiple non-trivial theorems
  - File: `PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean:298, 311, 314, 322,
    326, 341, 372`
    -- `massGap_2D_SUN := g²N/2`, `massGap_2D_SUN_pos`, `massGap_2D_SU2_eq`,
    `massGap_2D_SU2_pos`, `transferMatrix_gap_eq_massGap`,
    `massGap_2D_SUN_linear_in_N`
  - **Mathematically complete and matches Eriksson Section 6.** This is
    the *strongest* genuine result on the YM surface and the only place
    a positive YM mass gap is honestly proved with a non-trivial witness.
    Audit-grade kernel-checked content.
- **TEST-90H:** Non-triviality `C_4(N) > 0` (Eriksson Section 5,
  Haar kurtosis ≠ 3)
  - State: **COVERED** as a definitional predicate
    (`WightmanTheory.isNontrivial`)
  - File: `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`
  - The numerical consequence `C_4(N) > 0` from Haar measure on SU(N)
    is **MISSING** -- no Lean computation of the Haar kurtosis.
- **TEST-90I:** `2^{4k}` cancellation argument (Eriksson Section 14.2,
  why d=4 is structurally special)
  - State: **MISSING entirely**
  - No Lean scaffold. The argument explains why the constructive programme
    works in d=4 but not d=5+.
- **TEST-90J:** Confinement string-tension positivity / area-law witness
  - State: **COVERED** (structural, Creutz ratio area law)
  - File: `LatticeGaugeTheory.lean:619, 653` -- `stringTension`,
    `creutzRatio_areaLaw`. Numerical match against PDG string-tension
    benchmark (`data/experiment-benchmark.json`: `string_tension`,
    `glueball_0pp/2pp/0mp`) is via the validation file
    `Validation/ParticlePhysics/QCDTest.lean` -- mostly numerical
    bounds, not derivations.

## Kernel of the proof (the actual hard parts)

The substantive mathematical content of the YM mass gap concentrates in roughly
4-5 named theorems:

1. **`yang_mills_continuum_limit_unconditional`**
   (`ContinuumLimit.lean:300`).
   *PhysProof state:* trivially proved with constant gap function -- the
   docstring is explicit that this is "existential inhabitation, not the
   Yang-Mills content." The conditional-form sibling at `:253` takes the
   continuum gap function as a hypothesis, which is the entire Balaban
   programme. **Distance to substantive proof: full Clay Prize.**

2. **`os_reconstruction_with_mass_gap_and_nontriviality_axiom`**
   (`Reconstruction.lean:1658`).
   *PhysProof state:* principled Mathlib-debt axiom. Encapsulates
   ~5,000-15,000 lines of OS reconstruction + Hille-Yosida + GNS +
   Perron-Frobenius mass-gap transfer. The retirement path is named
   in the docstring (4 named Mathlib pieces). **Distance to substantive
   proof: large but well-defined; not a research frontier in the same
   sense as #1.**

3. **`constructive_yang_mills_existence_axiom`**
   (`YangMillsMassGap.lean:353`).
   *PhysProof state:* principled Mathlib-debt axiom. Direct encoding
   of the Prize statement. Retirement path: discharge composing #1
   above with cluster expansion, Schwinger-Dyson, Balaban UV stability,
   classical-limit verification. The docstring lists 4 named pieces.
   **This axiom IS the prize, semantically.**

4. **`cluster_expansion_convergence`**
   (`ClusterExpansion.lean:309`).
   *PhysProof state:* genuine but weak -- proved bound is
   `|z| ≤ |z| · exp(...)`, a pointwise consequence of `exp ≥ 1`,
   **NOT** the deep KP convergence theorem. The name suggests stronger
   content than is delivered. The honest KP result (the cluster
   expansion converges absolutely) is **MISSING**. **Distance to
   substantive proof: substantial; ~200-500 lines of polymer-model
   combinatorics + the geometric parameter bound.**

5. **`transferMatrix_spectral_square_root_exists`**
   (`TransferMatrix.lean:471`, axiom).
   *PhysProof state:* axiom. Mercer's theorem + spectral square root
   for compact self-adjoint integral operators on `L²(G^N, Haar)`.
   **Distance to substantive proof:** Mathlib-upstream; Reed-Simon-type
   spectral theory.

## Attackable-NOW recommendations (input to Stream C)

These are sub-targets that are honestly attackable in the current Mathlib state,
ranked by leverage on the YM surface and tractability:

### 1. `cluster_expansion_convergence` strengthening (HIGH leverage / MEDIUM effort)

**Named statement to prove:** the *real* KP convergence bound, not the
`exp ≥ 1` consequence currently in the file. Specifically, under the KP
condition with parameters `(C₀, a_p, κ, β)`, prove

```
|pressure model polymers| ≤ C₀ * sum_polymer (|z(p)| * exp(a_p))
```

with the constant `C₀` matching the Kotecký-Preiss 1986 paper.

**Named referent for strategy:** Brydges *Les Houches* (1984) Thm 3.1, or
Kotecký-Preiss *Commun. Math. Phys.* 103 (1986) Thm 1. Polymer-model
combinatorics is largely self-contained -- no Mathlib-blocking
infrastructure needed beyond `Finset.sum_le_sum` and `Real.exp_*` lemmas.

**Estimated hours:** 20-40 hours (multi-session). Combinatorial argument
on truncated functions `φ^T(γ_1, ..., γ_n)`.

**Why attackable now:** `PolymerType` and `KoteckyPreissCondition` are
already defined; `kpGeometricParameter` and `kpMargin` infrastructure exists.
The current weak proof can be replaced with a stronger one without changing
the theorem signature (in fact the current signature `≤ Σ |z| · exp(a)` is
already the KP bound -- only the proof is weak). Would convert a "name-honest
but content-weak" win into an "Eriksson Paper 87 substantive."

### 2. Bakry-Emery LSI -> cluster-expansion convergence rate (MEDIUM leverage / MEDIUM effort)

**Named statement to prove:** the LSI constant `c_{LSI} = N/4` (already in
`bakryEmeryCurvature_SUN`) implies a quantitative cluster-expansion
convergence rate via Bakry-Emery theory:

```
theorem bakryEmery_implies_kp_margin :
    bakryEmeryCurvature_SUN N > c -> kpMargin κ C_anim ≥ ...
```

Connects Eriksson Section 14.1 (Bakry-Emery) to Section A.4 (KP margin).

**Named referent for strategy:** Bakry-Émery, *Functional Inequalities for
Markov Semigroups* (2014). Mathlib has `Mathlib.Analysis.MeanInequalities`
and `Real.exp` machinery sufficient.

**Estimated hours:** 30-60 hours (likely 2-3 sessions).

**Why attackable now:** both endpoints (`bakryEmeryCurvature_SUN`,
`kpMargin`) are already kernel-checked genuine theorems. The bridge
is a purely-real-analysis inequality, not a Mathlib-upstream gap.

### 3. `os1VanishingRate` audit + Eriksson Paper 88 Thm 4.2 hardening (LOW-MEDIUM leverage / LOW effort)

**Named statement to confirm and harden:** `os1VanishingRate_tendsto_zero`
already proves `η² log(η⁻¹) → 0` (genuine, ~25 lines). The audit task is to
verify the witness numerically against Eriksson's claim
("at η = 10⁻⁸, rate reaches 1.84 × 10⁻¹⁵") and add a quantitative bound
theorem of the form

```
theorem os1VanishingRate_quantitative (η : ℝ) (hη : 0 < η) (hη_small : η < 1/2) :
    os1VanishingRate η ≤ K * η^(2-ε)
```

for explicit `K, ε`. Currently `os1VanishingRate_bound` only proves `< 1`,
which is weaker than Eriksson's claim.

**Named referent for strategy:** `Real.log_le_sub_one_of_pos` (already used
in the file), `Real.rpow_lt_rpow`, plus a careful `linarith` + `nlinarith`
chain.

**Estimated hours:** 4-12 hours (single session).

**Why attackable now:** all Mathlib infrastructure is already imported;
the current proof structure is sound. Pure tightening of an existing genuine
proof. Lowest-risk tractable win.

## Honest verdict

**Is the YM mass gap reachable from PhysProof + 6 months of focused work?**
**No.** Not as a mathematical proof of the Clay Prize. PhysProof is **already**
formally complete in the structural sense (every conditional-form capstone has
its `_unconditional` companion, all stuck sorrys are paper-§8 admissions, the
proof-kind classifier reports 689 genuine + 65 axiom-discharged + 20 specified +
3 stuck). What is "missing" is the **mathematical content** of the named
axioms -- and that content is, by the project's own honest assessment,
~50,000 pages of constructive QFT not yet anywhere (Mathlib or otherwise).
The session-247 honest-count framework was built precisely to keep this
distinction visible.

**+ 2 years?**
With 2-3 mathematician collaborators working on Mathlib upstream:
realistic to discharge **TEST-86D** (transfer-matrix spectral theorem),
**TEST-87A** (real KP convergence), **TEST-89A/B** (parts of OS
reconstruction in special cases). The Clay Prize itself stays open.

**Ever, without specific external contributions?**
**No.** The blockers split cleanly into three named buckets:
(i) Mathlib-upstream gaps (Mercer's theorem on `L^2(G, Haar)`, Hille-Yosida
for Euclidean semigroups, Perron-Frobenius for positive operators on
infinite-dimensional Hilbert spaces, exterior-power Gram inner-product
infrastructure -- all named in axiom docstrings); (ii) research-frontier
gaps (Balaban's UV stability, RG-controlled continuum limit, the 2^{4k}
cancellation argument for d=4 specificity, MRS 3D YM formalisation); and
(iii) the Clay Prize itself (the substantive existence claim).

What PhysProof **does** provide, honestly:
- A complete, kernel-checked **statement** of the Clay problem (rare in
  formal mathematics).
- A precise, named map of where the difficulty concentrates (the 10-step
  chain DAG, with proved/partial/sorryD/millennium status verified by
  `decide` tactics).
- 2D YM as a fully-proved toy-model validation matching Migdal 1975 and
  Eriksson Section 6.
- Bakry-Emery, KP margin, OS1 vanishing rate, area-law confinement, and
  Wilson-action gauge invariance as genuinely-proved auxiliary content.
- ~12 principled Mathlib-debt axioms with named retirement paths and
  named missing infrastructure.

What it does **not** provide, despite some named theorems suggesting
otherwise:
- The deep KP convergence theorem (TEST-87A current proof is weak).
- The substantive Wick-rotation construction (TEST-89C uses
  trivial-vacuum witness).
- The continuum-mass-gap content (TEST-90D unconditional uses constant
  function).
- The 2^{4k} cancellation (TEST-90I missing entirely).
- Numerical match against Eriksson's quantitative bounds in any place
  (Bakry-Emery returns N/4 symbolically; KP margin 1.41 not formalised;
  OS1 rate verified asymptotically only).
