# K_infrastructure — what OAI's Lean library offers the Yang–Mills charter

I covered 19 topics in K_infrastructure.jsonl. Everything was read-only. Nothing in the OAI tree was run.

## Corrections to the shared brief (checked in PhysProof)

- **`tendsto_product_tfc_axiom` no longer exists.** It was deleted in s905 (note at `PhysProof/Axioms/MathLibDebt.lean:1096`). The row in AXIOM-LEDGER §2a that still lists it at 46 nodes is out of date.
- **PhysProof already has a Wilson–Gibbs measure:** `WilsonGibbsMeasure.lean:206` `wilsonGibbs_isProbability` (`assert_no_sorry`); road-003 has 7/8 units landed (only U4b-iii open). M1 is essentially done, so ClassicalON is an M2 template.
- **No OAI "mass gap" file is a QFT mass gap.** All 15 hits are GR collar fields, spin-glass, percolation or edit-distance variables.
- **Wightman and Osterwalder–Schrader are absent.** Both names, and reflection positivity under other names, return 0 hits.

## Opportunities ranked by value to the build queue

**1. T1: Kolmogorov extension, for Layer 3 and step 1 of `minlos_extension_axiom`.**
- Files: `OAI/Probability/StrongRayleigh/BinaryProjective.lean` (84 lines) and `CantorProjective.lean` (190 lines). Both import only Mathlib.
- Main result: `real_projective_exists`. For any index type I, a projective family of probability measures on S → ℝ has a projective-limit probability measure on I → ℝ.
- This is exactly the `Kolmogorov.lean` (~0.6k lines) that the docstring at `PhysProof/Analysis/Measure/Cylindrical.lean:425` plans to build.
- Every Mathlib name it uses exists in PhysProof's v4.30 Mathlib (checked one by one).
- Action: port it as an in-house build (L1/L2) with Apache-2.0 attribution. The nuclear-concentration step and the projection to WeakDual (~3k lines) are still needed afterwards.

**2. T1: π₁(Sᵏ) = 0 for k ≥ 2, for `su_n_simply_connected_axiom` (49 nodes, the top-leverage axiom).**
- Files: `OAI/GroupTheory/FiniteType/SphereCover.lean:99`, theorem `simplyConnected`, proved by van Kampen on two caps. It needs PresentationVanKampen and PresentationGeometry. The three files total about 1.5k lines and import only Mathlib.
- This supplies piece (2) of the four pieces the axiom's docstring lists as missing.
- Adding an in-house homeomorphism SU(2) ≃ S³ would make the n = 2 case provable.
- For n ≥ 3 the gap remains. OAI's `exists_path_lift` (`NilpotentCharts/QuotientTopology.lean`) only lifts paths through group homomorphisms. What is needed is homotopy lifting along SU(n) → S^{2n−1}.

**3. T1: doc refreshes (L1).**
- **FRONTIER-RESEARCH §RH (lines 78–86 and 281) is out of date.** These now exist in Lean, though several only in specialised form:
  - Hadamard factorization: `hadamard_factorization_of_growth`, in a PNT+ snapshot that OAI's patch adds (Kebekus/Cipollina).
  - Residue calculus and Perron's formula on rectangles: PNT+.
  - A zero-free region: StrongPNT.
  - The argument principle and Rouché, but only for one family of rectangles: `OAI/.../DefocusingNLS/Certificates/RectangleRouche.lean`.
  - Zero-density estimates for Dirichlet L-functions: `OAI/NumberTheory/Ostmann/ZeroDensity`.
  - Jensen's formula, Borel–Carathéodory and Phragmén–Lindelöf were already in PhysProof's own Mathlib.
- **FRONTIER-RESEARCH §GR.**
  - Keep "no proof assistant supports indefinite metrics": it still holds.
  - Amend "does not exist anywhere": EinsteinFour (family 348) defines Riemann and Ricci curvature, the Einstein condition and Jacobi-field ODEs in charts of real Mathlib manifolds. CKS (family 260) does GR with the constraint equations, the dominant energy condition and ADM/Bondi mass.
  - CKS gets there in the 3+1 initial-data form, which is Riemannian. That is a route around the Lorentzian blocker.

**4. T2: a way to restate Haag–Kastler, for the open sorry at `LCQFT.lean:587`.**
- That sorry's own docstring says it cannot be stated until there is a multiplicative algebra layer.
- `IrreducibleConformalNetStructure` (`ComparatorChallenges/VertexAlgebraNet.lean:783`, family 280, Lean-certified) does exactly this. It is a net of Mathlib `VonNeumannAlgebra H` with locality written as `N I ≤ (N J).commutant`, plus Möbius covariance, a vacuum, and a positive self-adjoint generator.
- Supporting theorems: the double-commutant density theorem (`OAI/Analysis/TraceCone/StrongDensity.lean`, about 1.25k lines including its dependencies, Mathlib-only). PhysProof's Mathlib defines `VonNeumannAlgebra` but does not prove this theorem.
- Caveat: circle/chiral, not Minkowski — a template, not a proof.

**5. T2: ClassicalON (family 215) as a template for M2.**
- What is Lean-certified: for 2D O(n) with n ≥ 3, every β, and every finite free-boundary subgraph, ⟨σx·σy⟩ ≤ A·e^{−m|x−y|}, with constants uniform over all such graphs.
- Worth copying: the shape of that statement, and the generic lemmas `GibbsCovariance.lean` and `GibbsDerivative.lean` (about 100 lines).
- Not transferable: FKG and Ginibre need an abelian or spin setting. OAI has no cluster expansion, Dobrushin criterion, lattice gauge theory, Perron–Frobenius or transfer-matrix theory.

**6. T2: the coercive-form representation theorem.**
- File: `OAI/Analysis/CoulombIonization/FormDomain/CoerciveOperator.lean` (204 lines, Mathlib-only), theorem `representedOperator_selfAdjoint`.
- It turns a coercive form into a self-adjoint unbounded operator. PhysProof has nothing like it, and it is the standard way to define −Δ+m².

**7. T2: the `rellich-kondrachov` dependency, for Layer 5.**
- Contents: H¹(ℝⁿ) as a graph closure, and `isCompactOperator_h1OnToL2` (Rellich compactness for p = 2, first order). Several more H¹ copies sit inside individual OAI problems.
- Dependency = L2; port = in-house build.

**8. T2, later: the Weingarten formula on U(d).**
- File: `OAI/Analysis/FreeWords/HaarMoment.lean`, with Schur–Weyl and `weingarten_decay`; about 870 lines.
- Use: moment/character integrals in a strong-coupling expansion; U(d) only, so SU(N) needs a transfer lemma.

**9. T2: a template for quantum spin systems and KMS states.**
- `ComparatorChallenges/Heisenberg.lean` (family 271, certified spontaneous magnetization of the d ≥ 3 quantum Heisenberg ferromagnet) defines a quasi-local algebra on ℤᵈ, dynamics as a box limit, and `IsKMS`. PhysProof has no KMS formalization.

Checked, no help:
- `spectralPVM_exists_axiom`: blocked by PhysProof's all-sets definition.
- `KillingFormNegativeDefinite.placeholder`: needs a tangent-space Lie algebra on `CompactSimpleLieGroup` first; only then would OAI's `specialLinear_isSimple` and `GroupLieAlgebra` exponential map help.
- `compact_simple_classification`: nothing in OAI.
- `transferMatrix_spectral_square_root_exists`: stated as a set-theoretic square root on the raw function type; run PhysProof's statement-verification protocol first.
- Horizontal-lift sorrys: their notes name a type gap, not ODE mathematics.

## Toolchain and porting cost

- **Versions.**
  - PhysProof: Lean v4.30.0-rc1, Mathlib 0c154d67 (April 2026).
  - OAI: Lean v4.34.1, Mathlib d13f23b7, plus 23 dependency patches totalling 7.6 MB.
- **Importing OAI as a Lake package is not viable:** its `lakefile.lean` runs `git clone`/`git apply` during configuration and pulls 30 dependencies.
- **A toolchain bump is already approved but has not been done.** prop-2026-08-02-006 and D6(i) of prop-2026-08-26-001 target v4.32.2. The s787 fork measured 62 breakages. Even after that bump, PhysProof would be two minor versions behind OAI, so moving to 4.34 would be a new L3 proposal.
- **Recommended: hand-port the individual Mathlib-only files listed in items 1, 2, 4 and 6 at the current toolchain.**
  - None of the items above needs a toolchain change.
  - Expect name and tactic drift. Examples: `push Not` becomes `push_neg`, `WithLp.toLp`, and the Path.Homotopic API.
  - Check each port with PhysProof's own build.
- Sizes: Kolmogorov 274, spheres 1.5k, double commutant 1.25k, form theorem 204, Weingarten ~870 — about 4k lines vs ~100k for the charter.

## Topics with no reusable content (T3/T4)

- Distributions / BHW (T3): shared Mathlib `TemperedDistribution`; no BHW or edge-of-the-wedge.
- GFF / Wick (T4), cluster / polymer / Dobrushin (T4), RG (T4): none.
- Principal bundles (T4) and Fock space (T3): PhysProof is ahead.
- Continuum limit / mass gap (T3): none in QFT; ClassicalON is the only gauge-free analogue.
- Quantum information (T3): no shared library; EPnI (273) and PEPSSubvolume's sub-volume law are citable.
- MathematicalPhysics subprojects (T3): 14 of 24 reach a comparator result. BFSS (270), PEPS* (265) and Transonic (510k lines; unimported, not in CONTENTS.md) have none.
