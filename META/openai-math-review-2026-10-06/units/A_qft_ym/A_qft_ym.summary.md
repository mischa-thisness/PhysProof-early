# A_qft_ym: summary (16 families)

Tiers: **T1** 215, 280. **T2** 216. **T3** 069, 204, 270, 282, 304, 365. **T4** 014, 041, 043, 044, 055, 062, 065. Per-family evidence is in `A_qft_ym.jsonl`. Lean code was read, never built.

## Correction to the shared brief (verified)

CONTEXT.md says "PhysProof currently has NO genuine Wilson–Gibbs measure", and `docs/STRATEGY.md:51-53` says the same. Both are **stale**. Road-003 M1 was mostly landed in s888 and s895 (`.roads.json`):

- `WilsonConfiguration.lean:61` defines `suHaar`, normalized Haar on SU(N).
- `WilsonConfiguration.lean:97` defines `configMeasure` (`Measure.pi`).
- `WilsonGibbsMeasure.lean:199/206` define `wilsonGibbs` and prove `wilsonGibbs_isProbability`, with Z>0 proved.
- `PlaquettePositivity.lean` proves ⟨W_p⟩>0 for β>0.

All of these are assert_pure_kernel. Only U4b-iii is still open: the `WilsonLoopExpectation` instance shape, prop-2026-08-31-001, an L3 decision. **No M2 road exists yet.**

## T1/T2, ranked by value to PhysProof

### 1. Family 215: ClassicalON as the template for M2 (T1)

**What is certified (LEAN-CERTIFIED).** `OAI.ClassicalON.main`: for every n≥3 and β>0 there are A and m>0 such that, for every finite free-boundary subgraph of ℤ² and every coupling array b∈[0,β]^E,

  0 ≤ ⟨σ_x·σ_y⟩ ≤ A e^{−m|x−y|}.

The bound is uniform in volume. It is finite-volume only: no transfer gap, no infinite-volume state.

**What is only claimed (MANUSCRIPT-CLAIM).** The 2D O(3) continuum limit with OS axioms, unique vacuum, mass gap and non-Gaussianity. An isolated one-particle pole. The exact O(4) lattice mass, 32e^{π/4−1/2}√β e^{−πβ}. A full O(4) transfer gap at every β.

**Why the setup carries over.** ClassicalON's formal setup lines up almost one-to-one with PhysProof's M1:
- `Measure.pi` of a normalized invariant measure on a compact space.
- An exp Gibbs weight.
- Z>0 by compactness.
- Haar on a compact matrix group: `OrthogonalAverage.lean:24` `orthogonalLaw` matches `suHaar`.

The statement shape of `ExponentialDecay` is the right shape for M2. It is also exactly the volume-uniform-constant condition that `OsterwalderSchrader.lean:690`'s docstring asks for.

**Action (L1, in-house port with Apache-2.0 attribution).** Draft M2 as a small-β random-cluster proof:
1. Write exp(βf_p) = e^{−β}(1+w_p).
2. Factorize the Haar integrals over link clusters.
3. Bound the covariance by a connection probability.
4. Compare with Bernoulli(1−e^{−2β}) percolation.
5. Sum over paths.

ClassicalON already certifies each combinatorial and measure step of this pattern for its bond model:
- `BondLaw` (`bondProduct_holley`)
- `bondConnected`
- `integral_grouped_product` and `weightedMean_grouped_product` (Measure.pi factorization over blocks)
- `integral_pi_reindex`
- `LatticeRestriction`
- `card_simpleCoarseCode` (≤9^L)
- `connection_le_codeSum`, `connection_geometric_tail`, `connection_exponential`
- `hasDerivAt_integral_compact`

Two more uses:
- `FiniteVolume.lean`'s `SpinSystem.gauge` and `Z_gauge` are a worked proof that a lattice partition function is invariant under site-wise group action.
- The path-counting lemmas would give `ClusterExpansion.lean:498` the real lattice-distance dependence its docstring says is missing; today `polymerDistance` is the constant 1.

**Gaps.**
- *Method.* ClassicalON's smallness comes from n≥3 Ward identities plus an Ising-sign embedding. None of that transfers to SU(N) links, and none is needed at strong coupling. ClassicalON contains no Dobrushin, polymer-expansion or transfer-operator lemma.
- *Geometry.* `Site := ℤ×ℤ` is hard-coded. M2 needs ℤ^4 and plaquette adjacency. PhysProof's `wilsonGibbsAction` takes plaquettes as an abstract Finset, and `LatticeRectangle`'s lattice is periodic.
- *Observables.* M2 needs covariances of gauge-invariant functions of link sets, not a single spin two-point function.
- *Toolchain.* OpenAI is on v4.34.1, PhysProof on v4.30.0-rc1, so this is a port, not an import.

**None of the four open sorrys is touched.**
- `Wightman_massGap_implies_OS_massGap`: wrong direction (the O(3) paper does OS→Wightman), and `OSTheory` is hard-coded to 4D (`OsterwalderSchrader.lean:178`).
- `latticeGapSurvivesContinuumLimit_unconditional`: 4D gauge theory, and the statement is a registered gameable form.
- `uv_stability`: 4D Balaban. The O(3) β_N = H + (log L/2π)N + O(log N) trajectory is only a 2D instance of the `CouplingRecursion` shape.
- `haagKastler_is_lcqft…`: no bearing.

**Doc fixes (L1).**
- `STRATEGY.md:51-53`: stale, as above.
- `STRATEGY.md:65`, "Nobody in any proof assistant appears to be working this lane": add a qualifier. It is still true for gauge theory, but a machine-checked, volume-uniform decay theorem for a lattice Gibbs measure now exists.
- `ClusterExpansion.lean:9,42,299,583`: these place convergence at "weak coupling (large β)". That contradicts the declared Osterwalder–Seiler summit, where the expansion converges at strong coupling (small β).

### 2. Family 280: VOAs to conformal nets (T1)

**What is certified (LEAN-CERTIFIED).** `OAI.MinimalVertex.main`: a simple, unitary, strongly rational VOA has polynomial energy bounds and strong locality, and generates an `IrreducibleConformalNetStructure`. That structure carries:
- `VonNeumannAlgebra H` per arc, with locality as `N I ≤ (N J).commutant`;
- PSL(2,ℝ) and Diff(S¹) covariance;
- a unique cyclic vacuum;
- a positive-energy Hamiltonian;
- irreducibility.

**Actions.**
- (L1) `docs/FRONTIER-RESEARCH.md:249` lists "Virasoro algebra, vertex operator algebras, 2D CFT" as missing from Lean. That is now stale.
- (L2) Use the concrete-net encoding as a design template. Local algebras are subalgebras of one B(H), so locality is just "≤ commutant". That encoding removes, by construction, the "algebra carries no multiplication" blocker. That blocker is why `LCQFT.lean:403-411` `einsteinCausality` is a placeholder, and why `haagKastler_is_lcqft_on_minkowski_unconditional` (`LCQFT.lean:587`) cannot even be stated. It is also a non-degenerate inhabitant of AQFT-style axioms, whereas `HaagKastler.lean:736` inhabits HKTheory only by axiom.

**Gaps.** These are nets on S¹, not on Minkowski space. The tree is about 36k LOC, so take the structure shape only. Restating published structures is L2/L3. It discharges nothing.

### 3. Family 216: XY/BKT (T2)

**What is claimed (MANUSCRIPT-CLAIM).** The critical exponent 1/4 and its log correction. The BKT essential singularity. The critical spin field is a GFF exponential with stiffness K* = 2/π. Height models have universal effective temperature 8π.

**PhysProof anchor.** `Validation/CondensedMatter/CondensedMatterClassicsTest.lean:507` tests T_BKT against a non-universal [1.0, 1.5] K window, while its prose at :173-193 states the universal Nelson–Kosterlitz ratio.

**Optional action under s676.** Retarget the node to the dimensionless universal jump (theory value 2/π), citing 216 as the lattice-model derivation. Keep "applied to ⁴He films by universality" explicit. No Lean.

## T3 / T4, one line each

- **069 (T3):** Quantum geometric Langlands at irrational level is the shadow of Kapustin–Witten S-duality of 4D N=4 SYM. Citation only; PhysProof's anchor is non-SUSY.
- **282 (T3):** Scale ⇒ local conformal in 4D operational QFT. It assumes the Wightman-field/bounded-net compatibility that PhysProof axiomatizes (`borchers_wightman_hk_net`), so no discharge.
- **270 (T3):** BFSS threshold bound state and positive eigenvalues. The Lean tree (74 files) has no comparator, so nothing is certified. Its Rellich and form-closure bricks are a possible later port source.
- **304 (T3):** Hilbert–Smith. It sharpens the NSS Lie-ness proxy in `CompactSimple.lean:265`. It is irrelevant to `compact_simple_classification` (a G-independence statement defect), `su_n_simply_connected_axiom`, and the s919 gauge-inverse refutation (whose counter-model's total space is not a manifold).
- **204 (T3):** Spin(2n) saturation. PhysProof's `Spin10` is an axiomatized opaque type (`Spin10Model.lean:130`), so nothing can consume it.
- **365 (T3):** Metric plus U(2) connection from one boundary patch. Lean certifies only the 3D scalar nonuniqueness, which includes a usable H¹/trace encoding. No bearing on `horizontalLift_*`, which are blocked by a type gap.
- **014 (T4):** Function-field Langlands and Ramanujan. Not the RH pillar's object.
- **043 (T4):** P=W for Higgs moduli. No Higgs-bundle layer.
- **044 (T4):** Hikita for quivers. No SUSY gauge theory or quiver varieties.
- **041 (T4):** Hyperkähler SYZ. No Kähler or mirror-symmetry layer.
- **055 (T4):** Bridgeland stability on CY3. No derived categories.
- **065 (T4):** Gromov–Witten Virasoro constraints. Enumerative geometry, not 2D CFT.
- **062 (T4):** LeBrun–Salamon. No special-holonomy content.
