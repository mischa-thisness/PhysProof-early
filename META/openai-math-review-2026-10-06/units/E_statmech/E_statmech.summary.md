# E_statmech: summary (29 families)

**Tiers.**
- T1: 214, 235, 227.
- T2: 213, 218.
- T3: 211, 212, 093, 228, 236, 229, 231, 221, 230, 223, 225, 237.
- T4: 101, 217, 222, 234, 226, 232, 233, 224, 238, 239, 219, 220.

The evidence is in `E_statmech.jsonl`. I read the Lean but did not build it.

**Corrections to the brief.**
- "Ising ≈367 files" does not reproduce. Exactly one PhysProof Lean file mentions Ising: `Validation/CondensedMatter/FQHEFractionalChargeTest.lean:196`, in an anyon-braiding string. Repo-wide the count is about 11, mostly META and paper prose.
- PhysProof has no percolation, FKG, BK, Peierls, Dobrushin, random-cluster, SLE, critical-exponent or Onsager content.

## T1 / T2, ranked

### 1. Family 214: graph-general percolation bricks for M2 (T1, L1 port)

Source: OAI `Probability/UnimodularPercolation`.

**What is there.**
- `Graph/Basic.lean:14`: `BondGraph V E := E → Sym2 V`, with `law p := setBernoulli univ p`.
- `ProductMeasure/Association.lean:35/47/158`: Harris–FKG, built on Mathlib's `fkg`.
- `Association.lean:1051`: a full van den Berg–Kesten inequality,
  `bk : (law p).real (DisjointOccurrence A B) ≤ (law p).real A * (law p).real B`, for increasing events with finite witnesses.
- `Graph/Paths.lean:163`: `trailLength_probability_le`. For a degree bound D it gives `P(open self-avoiding trail of length n from x) ≤ (D·p)^n` on any locally finite graph.

**Why this one.** Unlike ClassicalON (ℤ²-only, coarse-graining), it is graph-general; import closure ≈1,957 lines (Association) / 2,870 (Paths), no other OAI trees.

**Interface to borrow from family 213.** `CriticalZ3/Peierls.lean:21` `blocked_bound` assumes only `μ(all v∈s bad) ≤ f^{|s|}`, for arbitrarily dependent events.

**Proposed M2 route.** This is my own sketch, not something OAI proves.
1. Write e^{−βs_p} = e^{−2β}(1+f_p), with f_p ∈ [0, e^{2β}−1].
2. Take the joint (U, X) weight ∏_{p∈X} f_p(U). Its U-marginal is Wilson–Gibbs. So P(s⊆X) ≤ (1−e^{−2β})^{|s|}.
3. Duplicate the system. Swap (U|_L, X∩cl) between the two copies on the X∪X′-cluster of supp A. This gives |cov(A,B)| ≤ 2‖A‖‖B‖·P(supp A ↔ supp B in X∪X′).
4. Bound that by a union over plaquette paths, ≤ Σ_n (2D(1−e^{−2β}))^n.

Under this route BK and Harris are optional. What M2 needs is:
- the path count, from `Paths.lean` or HardSphere's `rootedAnimals_card_le`;
- a measure-preserving data-dependent coordinate swap, i.e. Measure.pi factorization (ClassicalON `integral_grouped_product`);
- a bounded-degree plaquette graph on a finite ℤ⁴ box. PhysProof does not have one: `wilsonGibbsAction` (`WilsonGibbsMeasure.lean:183`) takes an abstract plaquette Finset.

This also supplies the real distance dependence that `ClusterExpansion.lean:457` `polymerDistance := 1` lacks.

**Gaps.**
- Nothing in OAI touches SU(N) or gauge invariance.
- Toolchain: OAI is on v4.34.1, PhysProof on v4.30.0-rc1.
- PhysProof's Mathlib has `fkg`, `holley`, `setBernoulli` and `Measure.infinitePi`, but not the `setBernoulli_real_singleton` that Association uses.

### 2. Family 235: "k = 3 threshold is open" is stale (T1)

**What is certified.** `FixedClauseThreshold.main` (Lean-certified): for every k≥3 there is a limiting satisfiability threshold α_k. The model is distinct-variable clauses with fair signs, sampled with replacement. `SATComputability` adds that α₃ is a computable real. Carenini (ECCC TR26-229) has priority on existence.

**Stale text in PhysProof.**
- `RandomSAT.lean:37,156,181`
- `PvsNPCompiled.lean:93-95, 718-736`, claims row 17 (`:241`) and C17 (`:395` → `openProblem`)
- `Papers/p-vs-np/index.html` ("k = 3 is open")

**Actions.**
- **L1:** refresh the prose.
- **L2/L3:** revise the paper. The module's own policy says a resolution "is a paper revision". Split C17 into:
  - **C17a**, threshold exists for model D: `citedTheorem`, or `provenInHouse` after porting `RandomSAT`. That tree is 15 files, 4.8k LOC, Mathlib-only.
  - **C17b**, the same for model W: stays open.

**Do not discharge `three_sat_threshold_constant_open` (`:738`).** It is stated for model W, where literals are independent and clauses can repeat a variable. The W↔D bridge is non-trivial, and the sorry's own CANDOR (`:731-736`) names it. 4.2667 is still a prediction: no value is proved.

**Family 221 does not make C16 stale:** the certified Mézard–Parisi formula needs even arity and soft constraints.

### 3. Family 227: discharge the assumed Var ≤ Ent step (T1, L1, ~50–100 lines)

**The assumption.** `CorrelationDecay.lean:1350` `lsi_implies_poincare` assumes `hvar : variance f ≤ entropy f`. Its honesty note at `:1337` calls this "the analytically hard step".

**The OAI lemmas.**
- `CriticalSK/EntropyBounds.lean:67` `variance_le_entropy_square`: Var f ≤ Ent(f²) for f≥0.
- `:172` `relaxationTime_le_logSobolevConstant`.

Together they prove exactly that step, with the same factor. The proof uses only linearity, monotonicity and positivity of the average.

**Action.** Add a `LogSobInequality` instance tied to a probability measure and prove `hvar` there. This retires the "abstraction caveat" (`:1304`) for that instance.

**Gap.** This gives no LSI for Haar on SU(N). Bakry–Émery stays a named constant (`SpecialOrthogonalGroup.lean:2211`).

### 4. Family 213: more percolation infrastructure (T2)

From `CriticalPercolation/ProductMeasure`:
- `harris_finiteWitness` with inhomogeneous parameters (q : E → unitInterval);
- the monotone coupling `markLaw`/`atParameter`;
- a finite product calculus with `pin` and a Russo-type `hasDerivAt_expect`.

`CriticalZ3` contributes the dependent-events Peierls interface described under item 1. The theorems themselves, θ(p_c)=0 on quasi-transitive graphs and on ℤ³, have no PhysProof target.

### 5. Family 218: finite Ising and Edwards–Sokal (T2)

`Probability/Ising` is 3.1k LOC and self-contained. It has:
- a finite Edwards–Sokal coupling (`qZero_eq_color_correlation`);
- the Ding–Song–Sun inequality (`Influence.lean:221/261`).

**Optional action (L2).** A "Z₂ warm-up" rung: instantiate PhysProof's `gibbsMeasure` at finite Ising, then use FK plus the family 214 path count. That gives a volume-uniform, high-temperature decay theorem for an interacting lattice measure. Gap: FK's corr = connection identity does not transfer to SU(N).

## Other findings

- **(Question 4) 211 ↔ CDT/pregeometry.** Genuine, citation-level. FK maps with q>4 → Brownian CRT is Lean-certified (`FKCRT`). That is a rigorous 2-D "branched-polymer phase", Hausdorff dimension 2, spectral dimension 4/3. The q≤4 maps → LQG surfaces.
  - `CausalDynamicalTriangulations.lean:296-326` placeholders are opaque 4-D Props, so nothing is discharged.
  - **Check sideways (L1):** the phase labels at `:104-106` and `:284-290` look swapped against the CDT literature. There, phase A at large κ₀ is branched-polymer-like and phase B at small Δ is crumpled (arXiv hep-th/0505154, 1111.6938). I only did a quick check, so verify before editing.
- **230.** Chordal SLE_κ is now defined in Lean, via the Loewner chain with a Brownian driver, and dim ≥ 1+κ/8 is certified. Two consequences:
  - FRONTIER-RESEARCH's 2D-CFT "MISSING" line (`:249`) can cite this, alongside reviewer A's family 280.
  - OAI's Mathlib (rev d13f23b) has `IsBrownianReal`, so `GaussianMeasure.lean:10,797-801` ("Brownian motion not yet in Mathlib") goes stale if the pin is bumped (L3).
- **Validation (s676, L2 ideas).**
  - 237: 2-D polymer exponent ν=3/4. Lean certifies strip mass ≍N^{-1/4} and moment ≍N^{3/4} at fugacity 1/√(2+√2). An experimental comparison is e.g. Maier–Rädler PRL 1999, ν≈0.79; re-verify that number.
  - 223/230: SLE κ(q) values.
  - 218: universality behind a 2-D Ising β=1/8 node.

## T3 / T4, one line each

- **T3** 211 FK maps→LQG/CRT (2-D DT/CDT phases); 212 FPP norm ≈ "metric from iid randomness" (analogy only); 093 dimension-free LSI on ℝⁿ (wrong state space); 228 first kernel-checked continuum first-order transition (engineered potentials); 236 tree-Ising factor-of-IID iff tanh β ≤ (d−1)^{-1/2} (It-from-Bit boundary); 229 Kesten–Stigum = noisy `ClassicalBroadcast`; 231 DPPs (0≤K≤1) ≈ quasi-free fermions; 221 confirms 3-SAT cavity value stays non-rigorous; 230 SLE in Lean; 223 κ(q) FK interfaces; 225 lattice→GFF, constant 1/arcsin(c/2); 237 ν=3/4 Validation candidate.
- **T4** 101 (no differential entropy in PhysProof); 217, 222, 234 (mean-field spin glasses/perceptrons); 226, 232, 233, 224 (2-D CLE/GFF/Cardy); 238 Thorp shuffle; 239 sign-matrix singularity; 219 GOE regular graphs (≠ GUE/zeta placeholder); 220 RWRE.
