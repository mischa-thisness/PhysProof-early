# B_manybody summary: 12 families (090 261 262 263 265 267 268 269 271 275 278 373)

T1 ×4, T2 ×2, T3 ×5, T4 ×1. Evidence: `B_manybody.jsonl`.

## T1 items, most valuable first

**1. 265, the 2D gapped area law.** OAI's Lean covers only intermediate steps: a sorry-free 2D **subvolume** law, `PEPSSubvolume/Subvolume.lean:71 uniform_subvolume_square` (S(n×n box) ≤ C·n^{1+e} with e<1, under a full-system gap), plus matrix SSA and relative-entropy monotonicity. None of it is comparator-certified. The area law itself is a manuscript claim. `UniformAreaLaw` is defined at `PEPSFilters/Basic.lean:135` but nowhere proved.
- **The match is exact.** OAI's `boundaryCard A` is PhysProof's own `cut` (`Targets/HolographicEntropyCone.lean:420`; submodularity proved at :440, cut entropy vector at :473). So the theorem reads S_Ω(A) ≤ C·cut(grid, A).
- **What it fills.** It gives a precise, non-vacuous statement to the "gap ⇒ area law" folklore at `Bridge/QuantumInfoBridge.lean:103/198`. The s905 note at :239 admits that structure "is an exponential envelope, not an area law".
- **Actions.** (a) L1: a new Target with OAI's ~150 lines of definitions, using PhysProof's `cut` on the grid, plus a typed sorry carrying manuscript provenance. (b) L2: port the proved subvolume law (~24k lines; Lean v4.34.1 → v4.30).
- **Gap.** Square-lattice ground states are not MERA/HaPPY networks, so this does not discharge `TensorNetwork.lean:276-277 MeraEntanglementAreaLawHolds` (whose S~|∂A| docstring is also wrong for 1D MERA, where S~log|A|) or `DensityOperator.lean:1174 strongSubadditivity_axiom`.

**2. 275, QMA-hardness of continuum Coulomb energy.** LEAN-CERTIFIED at full manuscript strength.
- **Same foundation as PhysProof.** The challenge defines QMA (H/T/CNOT circuits, uniform generation via `Turing.TM2ComputableInPolyTime`), poly-time many-one reductions and `QMAHard`. That is the substrate PhysProof's `Foundations/Complexity/PolyTime.lean:277/296` already uses for InP/InNP. `grep QMA` over PhysProof finds nothing.
- **Proved source step.** `Reduction/SourceHardness.lean:14 publishedCMPHardness` is a proved theorem: QMA-hardness of the signed square-lattice Heisenberg model (Cubitt–Montanaro–Piddock Thm 48). It rests on a 940-file history-state "clock" library. The certified theorems use none of the in-tree conditional "Published…" hypotheses.
- **Ladder it completes.** Thermodynamic-limit gap undecidable (CPW, axiomatized); finite-volume decidable (axiom `SpectralGapUndecidability.lean:1208`) but QMA-hard (certified here); specific instances solved (268, 269).
- **Actions.**
  - L1: port the QMA definitions (~300 lines) to `Foundations/Complexity/QMA.lean` and prove NP ⊆ QMA.
  - L1: add typed-sorry targets with provenance.
  - L2: port the history-state library as groundwork toward the three `cubitt_perez_wolf_encoding` axioms (:737/:760/:840).
  - L1, docstring only: `GaiaSimulation.lean:798 quantum_exact_cost_open` (docstring :782-797) states "exponential in entanglement" as fact; the certified result is its rigorous form (worst case, conditional on complexity separations). The permanent sorry stays.
- **Gap.** The CMP model is not translation-invariant. Hardness of the energy is not hardness of the gap. Nothing is discharged. The full proof is ~168k lines.

**3. 263, the ionization asymptotics.** LEAN-CERTIFIED: I_m(Z)/m^{7/3} → a_TF, and the outer radii m^{1/3}R_m → (81π²/2)^{1/3}.
- **Infrastructure PhysProof says it lacks.** `SchrodingerEquation.lean:388-393` lists what it is missing. The solution tree contains, Mathlib-only and proved:
  - a 3D Hardy inequality, `CoulombIonization/Ionization/IntegratedStability.lean:61 nuclear_hardy` (∫|f|²/|x_i|² ≤ 4∫|∇_i f|²);
  - the Coulomb form lower bound `:131 formEnergy_uniform_lower_bound` (≥ −2Z²M);
  - a fermionic Lieb–Thirring kinetic inequality, `FormDomain/WeakDerivativeSmulL2.lean:95`.
- **Action (L1).** Replace the flagged `hydrogen_hamiltonian_selfadjoint` (`:402` "@audit false-signature", vacuous) with a real statement: the hydrogen quadratic form on a concrete H¹ structure is bounded below. Keep the operator-level Kato–Rellich claim as a typed sorry.
- **Gap.** This is a form-level result only. PhysProof has no Friedrichs/KLMN theorem (grep finds nothing). It yields no sharp numbers for HydrogenSpectrumTest.

**4. 269, the Laughlin gap.** LEAN-CERTIFIED. On the lowest-Landau-level sphere at flux 3(N−1), for all large N and every antisymmetric ψ: energy(ψ) ≥ (1/100)·dist²(ψ, Laughlin line). LaughlinGap proves the same with 1/25; there are also Fock-space and planar versions. The proof tree is self-contained, Mathlib-only, and uses no `native_decide`. Stability under disorder is a manuscript claim only.
- **Actions.** (a) L1, doc: `Validation/CondensedMatter/FQHEFractionalChargeTest.lean:541-556` says microscopic plateau physics is open. Add that V1-model incompressibility (the "incompressible fluid" half of Laughlin 1983) is now kernel-checked, while the Coulomb gap and the Chern layer stay open. (b) The ~70-line pure-Mathlib challenge could be transcribed as a target. A full port would be PhysProof's first proved uniform many-body gap (~77k lines, ~4.4k `decide` calls).
- **Gap.** Model Hamiltonian; derives neither e*/e = 1/3 nor σ_xy quantization.

## T2 items

**5. 268, the Haldane gap.** No Lean; the proof is analytic plus Python interval certificates. Manuscript claim: on even rings with L≥60 the ground state is unique and the gap γ_L > (4/105)·log(80/79) ≈ 4.8×10⁻⁴ J; for L≥2304, γ_L > log20/784 ≈ 0.0038 J (DMRG gives 0.41050 J).
- **Why it matters.** It is the cleanest resolved-instance counterpart to Cubitt. PhysProof has **no** positive instance of `hasSpectralGap` anywhere, and SpectralGapHierarchy rests on unproved silicon/QCD examples. AKLT is not mentioned anywhere in PhysProof.
- **Mismatches.** `LatticeHamiltonianDesc` (:290) is 2D, one bond for both axes (Haldane is 1D); the theorem is even-L only, while `hasSpectralGap` (:565) needs all L ≥ L₀; `finiteVolumeGap` (:522) counts multiplicity, so degenerate ground states read as gap 0.
- **Options.** L1: a REFERENCES refresh (AKLT 1987, plus this manuscript). A HaldaneGapTest (0.0038 J bound vs ~0.41 J) would be consistent, but the bound would be asserted, so it does not satisfy s676.

**6. 271, spontaneous magnetization / Bloch's law.** LEAN-CERTIFIED: for d≥3 and every spin, at low T there is a translation-invariant KMS state with ⟨S^z⟩ ≥ S/4, and the infinite-volume dynamics exist. Bloch's T^{3/2} law with exact coefficient ζ(3/2)/(8π^{3/2}√det D) is a manuscript claim only.
- **Value: infrastructure.** OAI built a quantum lattice C*-dynamical system: quasi-local algebra, disjoint-region locality (`LocalAlgebra.lean:246`), `dynamics_converges` (`ThermodynamicDynamics.lean:98`), `exists_KMS` (`GibbsLimits.lean:119`). PhysProof has zero KMS content, and `ThermodynamicLimit.lean:215` admits its signature is weaker than intended.
- **Value: benchmark.** Bloch coefficient vs EuO low-T magnetization (theory side a manuscript claim).
- **Gap.** The YM summit (Osterwalder–Seiler) is classical, high-temperature; the method does not transfer.

## Answers to the four key questions

1. **Decidable-side counterparts.** Conceptually yes (268, 269 resolved; 275 hard but decidable); formally none instantiates `hasSpectralGap`. `Validation/CondensedMatter/*` has no Haldane, Laughlin-gap or magnon entry; FQHE's 1/3 is already derived kinematically (`:527`), not by the gap.
2. **Stale "open" claims.** Only the verbatim 2015 CPW abstract at `Foundations/ItFromBit/ItFromBit.lean:107` ("open problems, such as the Haldane conjecture"): a quotation, and OAI claims only the even-periodic spin-1 case. Nothing else.
3. **Reusable OAI Lean:**
   - `MathematicalPhysics/PEPSFilters/Basic.lean` (grid Hamiltonians, gap, entropy), `PEPSSubvolume/*`
   - `MathematicalPhysics/Heisenberg/{LocalAlgebra,LocalDynamics,ThermodynamicDynamics,StateCompactness,GibbsLimits}.lean`
   - `Analysis/CoulombIonization/{Ionization/IntegratedStability,FormDomain/WeakDerivativeSmulL2,Variational/BindingBase}.lean`
   - `MathematicalPhysics/ContinuumCoulomb/{Quantum/*,Reduction/*}` plus the QMA block of `ComparatorChallenges/ContinuumCoulombHardness.lean`
   - `Analysis/Laughlin*` (fermionic Fock space as Finset occupations or `ExteriorAlgebra`)
   - `MathematicalPhysics/PlanarAnderson/Spectrum.lean` (spectrum of a lattice operator on ℓ²(ℤ²))
   - Out of cluster, unreviewed: `MathematicalPhysics/Fock/Operators.lean` (bosonic ladder operators).
4. **Area law.** It connects exactly to the HolographicEntropyCone cut function and the Bridge folklore. It does not connect to the MERA/HaPPY pregeometry placeholders.

## T3 / T4

- 261 Anderson, T3: Lean covers only the a.s. spectrum [−4−h, 4+h]; no disorder content in PhysProof.
- 262 1D Lieb–Thirring, T3: no consumer; the 3D fermionic LT in 263 is the useful piece.
- 267 hard-sphere BEC, T3: certified c₀>0 is non-explicit; depletion benchmark would rest on a manuscript claim.
- 278 Kohn–Sham non-representability, T3: optional caveat on GaiaSimulation's `abInitioDFT` cost label (:247).
- 090 triangular-lattice optimality, T3: a certified 2D crystallization theorem; context for `atoms_form_crystals` (:198), which is a placeholder.
- 373 three-marginal Coulomb transport, T4: PhysProof has no optimal-transport or DFT module.
