# F_opalg_funcanal: operator algebras, functional analysis and Banach spaces (33 families)

Result: no T1 item in this cluster came from OpenAI's work. There are 2 T2 items, 5 T3 items and 26 T4 items. While answering the KEY question I also found one stale PhysProof doc, which you should fix whatever you decide about OpenAI's results (see §0).

## 0. KEY T1 question: does OAI ship infrastructure that retires Layer-1 debt? No.

**PHYSPROOF-FACT corrections (please re-check the brief against these):**
- **`tendsto_product_tfc_axiom` no longer exists.** It was deleted at s905. Evidence: `PhysProof/Axioms/MathLibDebt.lean:1096-1099` says the entry was removed at road-001 step B, the private axiom was deleted, and its only consumer `tendsto_product_tfc` had already been deleted at s902 (successor `pvmBorelOp_mul`). Grep finds it only in those comments. `.axiom-stratification.json` and `.axiom-closure-census.json` have 0 hits.
  - `docs/AXIOM-LEDGER.md:102` still lists it as a live 46-node Layer-1 axiom. The rows around it are annotated "deleted/retired"; this one is not.
  - **Action (L1, doc fix):** annotate that row as deleted at s905. CONTEXT.md repeats the stale row too.
- **`spectralPVM_exists_axiom` (`PhysProof/Analysis/SpectralTheory/PVMBridge.lean:565`) cannot be discharged by any outside result.**
  - Its docstring (`PVMBridge.lean:499-526`) records that the axiom quantifies over **all** subsets of ℝ. In that form it is ZFC-unprovable and false under CH.
  - The Borel-grade analogue is already a PhysProof theorem: `boundedBorelPVM_tie` (`RMKSpectralConstruction.lean:3397`). The unbounded spectral theorem is `spectral_theoremB` (`SpectralUniqueness.lean:1810`).
  - What remains is a deletion/migration decision (L2), not mathematics.

**What OAI's library (`lean/OAI`, about 122k files) actually contains** (searched with `rg -g '*.lean'`):
- **Spectral theorem as a PVM (bounded or unbounded): not present.** There are only per-vector scalar spectral measures built through Riesz–Markov–Kakutani:
  - `KadisonSimilarity/Representation/VectorSpectralMeasure.lean:49`
  - `Pureness/Comparison/SpectralMeasure.lean:34` (per tracial state)
  - These use the same technique as PhysProof's `RMKSpectralConstruction` `diagMeasure`, and PhysProof already goes further, to a full Borel PVM.
- **Stone's theorem: not proved.** `KadisonKastler/PublishedRegularDiagonal.lean:8-13` takes a consequence of Stone's theorem as a hypothesis Prop. PhysProof has `stonesEquivB` (`StonesTheorem.lean:3678`).
- **Borel functional calculus: not present.** There are only ad hoc range-support spectral projections (`SpectralRoundingDischarge.lean:20`).
- **Von Neumann algebra and factor infrastructure: present but fragmented, all on Mathlib's concrete `VonNeumannAlgebra H`.**
  - `IsFactor` is defined independently at least 4 times (for example `CharacterCriterion/FactorIndependence.lean:15`, `Commutator/FactorCorner.lean:74`).
  - Factor types: `IsTypeIFactor` (`KadisonKastler/PublishedTypeIInjectivity.lean:38`), `TypeIIIFactor` and `TypeIII1Factor` (`PublishedTypeIIIProjection.lean:39`, `PublishedModularCoreType.lean:34`), `IsII1Factor` (`FactorGeneration/Target.lean:56`).
- **Trace on II₁ factors: yes.** `FactorGeneration/NormalTrace.lean:76,285` builds the faithful tracial state from bare finite-plus-diffuse factor predicates.
- **Tomita–Takesaki: yes. This is the most significant find.** It lives in `ModularRecovery` (see §1).
- **Hygiene:**
  - Grep finds 0 `sorry` and 0 `axiom` declarations anywhere in OAI.
  - There are 69 `Published*` hypothesis Props (35 of them in KadisonKastler). These carry literature results as hypotheses in side lemmas; the certified challenges I read do not take them.
  - OAI is per-family code, not a unified library. Any reuse would be a cherry-pick port from v4.34.1 to v4.30.0-rc1.

## 1. T2 items, ranked

**(1) 290: Connes bicentralizer / modular spectral recovery. Value is in the infrastructure, not the theorem.**
- **What is certified:** LEAN-CERTIFIED `bounded_recovery` takes the modular data as **input** (the `StandardModularData` structure).
- **What the library builds underneath, axiom-free** (in the library, not itself a comparator-certified statement):
  - the construction from a cyclic separating vector to modular data: `CyclicSeparatingData → StandardModularData` (J plus the modular calculus), `CanonicalTomita.lean:252`
  - the modular group preserves the algebra, σ_t(M)=M: `ModularCovariance.lean:110,132`
  - J M′ J ⊆ M and J M J ⊆ M′: `jConjugate_mem`, `jConjugate_mem_commutant`
- **Why it matters to PhysProof:** `Targets/HolographicEntropy.lean:218-244` names "modular theory of von Neumann algebras" as the missing infrastructure behind `axiom CasiniBoundHolds.placeholder`.
  - PhysProof has 0 hits for Tomita or modular operators.
  - The theorem itself adds no physics, because AQFT local algebras are hyperfinite type III₁, where bicentralizer triviality has been known since 1987.
- **Gaps:**
  - Casini's argument also needs Araki relative entropy and Bisognano–Wichmann.
  - Δ is encoded as a bounded-continuous functional calculus, so it needs glue to PhysProof's `UnboundedOperator` and Stone's theorem.
  - `HKTheory` has no GNS-represented von Neumann net to apply it to.
  - The port is about 8k lines.
- **Action:** L2 proposal, gated on a charter decision to add a modular-theory layer.

**(2) 325: complete Crouzeix (certified on arbitrary Hilbert spaces).**
- **What is certified:** LEAN-CERTIFIED `CrouzeixHilbert.hilbert` gives ‖P[A]‖ ≤ 2·sup over the numerical range W(A) of ‖P‖ for matrix polynomials, holomorphic functions (Riesz–Dunford contour calculus) and rational functions. The constant 2 is sharp. It also proves that the closure of W(A) is compact and convex, and that it contains the spectrum.
- **Why it discharges nothing:** PhysProof's calculus is normal/self-adjoint, where constant 1 already holds. PhysProof closed its own 2C→C gap by multiplicativity (`SpectralMeasure.lean:3565ff`; PROOF-PATTERNS §9 is the same numerical-radius-versus-norm gap).
- **Real value:** non-normal infrastructure that PhysProof and its Mathlib both lack:
  - Toeplitz–Hausdorff convexity (`HilbertCrouzeix/NumericalRange.lean:182`)
  - spectrum ⊆ closure of W(A) (`HilbertCrouzeix/Spectrum.lean:69`)
  - the contour calculus
- **Action:** port only when a non-normal consumer appears (for example a numerical-range form of Lumer–Phillips in `HilleYosida.lean`). L1/L2.

## 2. T3 items
- **251 (Dixmier):**
  - LEAN-CERTIFIED: for discrete groups, amenable ⇔ unitarizable.
  - Its Day–Dixmier averaging step (`Unitarizability/Amenable.lean:12`) is the discrete twin of the compact-group invariant inner product. PhysProof assumes that as an extra hypothesis in `Algebra/LieGroup/Representations.lean:1331-1340`.
  - Usable only as a template: SU(N) with the discrete topology is **not** amenable. Strong Ulam stability is not formalized.
- **197 (Kaplansky/Gottschalk):**
  - LEAN-CERTIFIED: an injective but non-surjective linear cellular automaton on K^G (`OddKaplansky`).
  - PhysProof's `Foundations/CellularAutomata.lean:41,213-218` claims a reversible automaton is "bijective on configs" and justifies it by pigeonhole. That argument does not apply to the infinite type ℤ→S. The claim is still true on ℤ by Hedlund / Garden of Eden.
  - Optional L1 docstring precision fix.
- **289 (Kadison–Kastler):**
  - The theorem has no consumer.
  - OAI's few-line `IsTypeIFactor` (scalar centre plus a minimal projection) is a ready definition if PhysProof restates the admittedly vacuous `SplitProperty` (`HaagKastler.lean:1088-1146` honesty note). That restatement is L2 on PhysProof's side.
- **296 (generator problem):** no consumer. Its II₁ trace construction is noted in §0.
- **323 (separable quotient):**
  - LEAN-CERTIFIED: CH ⇒ ¬SQ.
  - It has the same set-theoretic signature as PhysProof's spectralPVM independence finding.
  - OAI's `RealValuedMeasurableContinuum` (`SeparableQuotients/Model.lean:29`) is close to, but stronger than, the object in PhysProof's docstring.
  - OAI has **no** Banach–Kuratowski or Ulam theorem, so it cannot supply a CH-refutation of the axiom.

## 3. T4, one line each
No PhysProof consumer unless noted:
- 207: group-ring K-theory traces.
- 285: Baum–Connes / Kadison–Kaplansky; unformalized.
- 286: W*-rigidity of lattice factors; unformalized.
- 287: L(F₂) ≅ L(F₃) is certified; no free probability in PhysProof.
- 288: Kadison similarity; PhysProof uses only *-representations (GNS).
- 291: Toms–Winter.
- 292: Kirchberg ultrapower.
- 293: hyperinvariant counterexample; non-normal, PhysProof's operators are normal.
- 294: quasitraces.
- 295: Hochschild vanishing; PhysProof's only cohomology is set-level Čech.
- 297: Naimark in ZFC.
- 298: free entropy; overlaps PhysProof entropies in name only.
- 299: Kirchberg–Rørdam.
- 300: Popa–Vaes paving; unformalized.
- 301: trace-cone classification; unformalized.
- 302: Phillips–Toms; unformalized.
- 303: pure infiniteness.
- 322: Tingley; not Wigner's theorem.
- 324: Lipschitz versus linear isomorphism.
- 326: cotype–cotype.
- 327: Markov type.
- 328: Kirk fixed points; PhysProof's only fixed-point needs (horizontal-lift sorrys, `Connection.lean:1586,1608`) are Picard–Lindelöf contractions, already in Mathlib.
- 329: metric-entropy duality.
- 330: Lipschitz-free spaces.
- 331: midpoint convexity.
- 332: ℓ₁ Markov cotype; unformalized.

Cross-pointer for cluster A: `lean/OAI/RepresentationTheory/VertexAlgebra` (family 280, VOA → conformal net) uses `LinearPMap` unbounded operators with locality and positive energy. It is the most AQFT-relevant Lean in the release and is not mine to judge.
