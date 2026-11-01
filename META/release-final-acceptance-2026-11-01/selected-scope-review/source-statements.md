# Source-only review of 18 selected statements

No execution acceptance or release approval is issued by this document.

## PhysProof.TheoPhysEvalGPT6.a3a_exact_answer

PhysProof/Validation/TheoPhysEvalGPT6Test.lean:125

```lean
theorem a3a_exact_answer : analyticAlpha (3 / 4) (1 / 4) 2 = 7 / 19
```

The target evaluates the explicitly defined analyticAlpha at the rational parameters 3/4, 1/4 and 2. Its norm_num proof unfolds analyticAlpha, thermostatDenominator and initialBeta; the claimed 7/19 equality is the recorded proposition, without a supplied equality premise.

Scope limit: Exact evaluation of this defined trajectory does not itself establish the trajectory's uniqueness as an ODE solution or agreement with an experiment. Historical compiled hashes must be checked against the new report.

## PhysProof.Quantum.MargolusLevitinFinite.action_bound

PhysProof/Physics/Quantum/MargolusLevitinFinite.lean:139

```lean
theorem action_bound {ι : Type*} [Fintype ι] (p E : ι → ℝ)
    (hp : ∀ i, 0 ≤ p i) (hE : ∀ i, 0 ≤ E i) (hn : ∑ i, p i = 1)
    {hbar t : ℝ} (hhbar : 0 < hbar) (ht : 0 ≤ t)
    (horth : overlap p E hbar t = 0) :
    Real.pi * hbar / 2 ≤ meanEnergy p E * t
```

The explicit binders require a finite index type, nonnegative populations and energies, populations summing to one, positive hbar, nonnegative time, and vanishing actual complex spectral overlap. The proof obtains cosine and sine identities from overlap=0 and applies the earned mean-phase inequality; it does not assume the final action bound.

Scope limit: This is a finite fixed-spectrum model with the stated normalization and evolution. It does not cover an arbitrary infinite-dimensional Hamiltonian, general QFT dynamics or empirical calibration.

## PhysProof.Quantum.IdentityChannel.capacity_eq_one

PhysProof/Physics/Quantum/IdentityChannelCapacity.lean:209

```lean
theorem capacity_eq_one : capacity = 1
```

Capacity is the supremum of rates achieved by block codes of density matrices and collective POVMs with vanishing average decoding error. The theorem combines an earned upper bound with an explicit achievable rate of one; its theorem statement has no supplied capacity-equality premise.

Scope limit: The interpretation is unassisted classical capacity for the ideal identity qubit channel. Entanglement assistance, noisy channels and apparatus performance are outside the proposition.

## PhysProof.SpecialUnitarySphere.firstColumn_surjective

PhysProof/Algebra/LieGroup/UnitarySphereSection.lean:345

```lean
theorem firstColumn_surjective (n : ℕ) : Function.Surjective (firstColumn (n + 1))
```

firstColumn n is defined on SU(n+1) with codomain Sphere(n+1), so the target firstColumn(n+1) concerns complex dimension n+2. Its proof constructs a preimage using the north or south chart and their proved first-column identities.

Scope limit: Surjectivity in dimensions at least two does not give the SU(1) case or a globally continuous section. This is finite-dimensional mathematics without a physical or empirical identification.

## PhysProof.WilsonTransferL2.transfer_isPositive

PhysProof/Physics/QFT/Constructive/WilsonTransferL2.lean:279

```lean
theorem transfer_isPositive {β : ℝ} (hβ : 0 ≤ β) :
    (transfer (N
```

The target is positivity of the constructed bounded L2 transfer operator, proved by its symmetry and the earned nonnegative real inner-product self-pairing. The nonnegative coupling hypothesis is explicit; positivity is not a caller-supplied hypothesis.

Scope limit: The model uses normalized product Haar measure on half-link configurations of the four-dimensional side-four finite torus. No thermodynamic or continuum limit, physical time-evolution identification, uniform spectral gap or Yang-Mills mass-gap theorem follows.

## PhysProof.WilsonTransferSquareRoot.doubledWeightEven_scalarPairing_eq_tsum_sq

PhysProof/Physics/QFT/Constructive/WilsonTransferSquareRoot.lean:803

```lean
theorem doubledWeightEven_scalarPairing_eq_tsum_sq (ν : Fin d) {β : ℝ} (hβ : 0 ≤ β)
    {F : HalfConfigEven N (d
```

The selected theorem is exactly a finite even-torus Gram identity: the doubled-weight scalar self-pairing equals the displayed convergent sum of squared feature coefficients. Nonnegative coupling, nonzero half-size and bounded measurable real observable are the stated model conditions. The proof uses the preceding HasSum theorem.

Scope limit: Despite the filename, this target is not a square root of WilsonTransferL2.transfer or of a coupled temporal transfer operator. It proves neither continuum reconstruction nor a spectral gap. The historical source line 799 is now 803 because comments changed.

## PhysProof.WilsonReflectionBounds.wilsonW_dyadic_box_pos

PhysProof/Physics/QFT/Constructive/WilsonReflectionBounds.lean:150

```lean
theorem wilsonW_dyadic_box_pos {β : ℝ} (hβ : 0 < β)
    (x : Site 4 4) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (I J : ℕ) (hI : DyadicExtent I) (hJ : DyadicExtent J) :
    0 < wilsonW (N
```

The target uses strictly positive beta, distinct directions, SU(2), the side-four four-dimensional torus, and DyadicExtent for both sides. That predicate is the finite set {0,1,2,4}; the proof combines an earned positive one-by-one expectation with the finite-box lower bound.

Scope limit: The word dyadic must not be extended to arbitrary powers of two or arbitrary lattice sizes. The theorem is not an infinite-volume, confinement, continuum-limit or mass-gap result.

## PhysProof.Constructive.transferMatrix_kernel_real_pos

PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:251

```lean
theorem transferMatrix_kernel_real_pos (L : ℕ) (β : ℝ)
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (U V : Fin ((d - 1) * L ^ (d - 1)) → G) :
    0 < Real.exp (-β * temporalAction U V)
```

The displayed proposition is simply strict positivity of Real.exp(-beta*temporalAction U V) for a real temporal action and the stated finite configurations. Its proof is Real.exp_pos, with no positive-beta requirement.

Scope limit: This is an elementary pointwise sanity check. It does not prove positivity or self-adjointness of an integral operator, existence of a semigroup or any spectral gap; the adjacent conditional transfer-matrix theorem is not this selected target.

## PhysProof.E8CartanGeometry.positive_definite

PhysProof/Algebra/LieGroup/E8CartanGeometry.lean:84

```lean
theorem positive_definite : cartan.PosDef
```

The target is Matrix.PosDef for the fixed real cast of the actual integer Bourbaki E8 Cartan matrix. Its proof uses the explicit factorization, positive diagonal pivots and invertibility of the lower factor; positive definiteness is not assumed.

Scope limit: This finite matrix theorem alone constructs neither a 248-dimensional Lie algebra nor a compact group, and supplies no physical gauge-symmetry or empirical claim.

## PhysProof.E8GeckKillingForm.isSemisimple

PhysProof/Algebra/LieGroup/E8GeckKillingForm.lean:38

```lean
theorem isSemisimple : LieAlgebra.IsSemisimple ℝ Algebra
```

The target concerns the concrete Geck matrix Lie algebra over the reals. The proof applies the established positive-adjoint matrix criterion to the proved Gram positivity, adjoint stability and zero center; none is an added caller assumption of the theorem.

Scope limit: Mathlib's IsSemisimple assertion concerns this constructed split real algebra. It is not, by itself, a dimension theorem, construction of a compact real form or group, or a physical E8 identification.

## PhysProof.E8GeckSimplicity.isSimple

PhysProof/Algebra/LieGroup/E8GeckSimplicity.lean:83

```lean
theorem isSimple : LieAlgebra.IsSimple ℝ Algebra
```

The target proves IsSimple for the concrete split real Geck algebra from its earned Killing-algebra/Cartan infrastructure and actual-root irreducibility. Its source statement contains no simplicity premise.

Scope limit: The result is Lie-algebra simplicity of the named construction, including nonabelianness. It does not identify an arbitrary object called E8, a compact group or a physical unification model.

## PhysProof.E8GeckCompactSimple.normal_control

PhysProof/Algebra/LieGroup/E8GeckCompactSimple.lean:45

```lean
theorem normal_control (N : Subgroup Carrier) [N.Normal] : N = ⊥ ∨ N = ⊤
```

Carrier is the constructed IdentityAut, and the theorem takes exactly a subgroup N and its normality instance. The conclusion N=bottom or N=top follows from normal_subgroup_dichotomy; neither closedness nor connectedness of N is required.

Scope limit: This is subgroup simplicity for the identity component of the constructed compact real E8 algebra's bracket-preserving continuous-linear automorphism group. It does not identify the older opaque E8/LieAlgebraOf placeholders or a physical gauge group.

## PhysProof.Pregeometry.PoissonSpatial.countingMeasureLaw_laplace

PhysProof/Foundations/Pregeometry/PoissonSpatialLaplace.lean:197

```lean
theorem countingMeasureLaw_laplace (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ]
    (f : X → ℝ) (hf : Measurable f) (hpos : ∀ x, 0 ≤ f x) :
    (∫ ν : FiniteMeasure X, Real.exp (-(∫ x, f x ∂(ν : Measure X)))
      ∂countingMeasureLaw r μ) =
      Real.exp ((r : ℝ) * ((∫ x, Real.exp (-f x) ∂μ) - 1))
```

The source matches the contract's finite-count Poisson Laplace functional: nonnegative finite intensity, a probability placement measure and a measurable nonnegative real function. There is no extra boundedness or integrability premise on f under the placement measure; the finite-sample construction supports the integral calculation.

Scope limit: This is a transform identity for the constructed finite random counting measure. It is not uniqueness of arbitrary laws, an infinite-volume construction, a geometric volume adapter or experimental validation.

## PhysProof.Pregeometry.PoissonSpatial.spatialLaw_ae_simple

PhysProof/Foundations/Pregeometry/PoissonSpatialNoncollision.lean:113

```lean
theorem spatialLaw_ae_simple (r : ℝ≥0) (μ : Measure X)
    [IsProbabilityMeasure μ] [NullSingletonClass μ] :
    ∀ᵐ ω ∂spatialLaw r μ, ∀ x, sampleCountingMeasure ω {x} ≤ 1
```

With MeasurableEq and zero singleton masses for a probability placement measure, the source puts forall x inside the almost-everywhere sample assertion. The proof uses the earned almost-sure no-collisions result to bound every sample singleton count by one.

Scope limit: This sample-space assertion does not prove measurability of the uncountable simplicity predicate over an entire Giry measure space, an arbitrary infinite-spacetime process or curved-spacetime reconstruction.

## PhysProof.PoissonMinkowskiPoincareLaw.countingMeasureLaw_poincare

PhysProof/Physics/QFT/FreeField/PoissonMinkowskiPoincareLaw.lean:212

```lean
theorem countingMeasureLaw_poincare (ρ : ℝ≥0) (g : PoincareGroup) :
    (countingMeasureLaw ρ).map (fun ν : Measure Spacetime => ν.map (poincarePoint g)) =
      countingMeasureLaw ρ
```

The selected statement pushes each random measure forward by the actual affine poincarePoint action and proves that the whole-space counting law is invariant. The source supplies volume preservation for elements of the defined proper orthochronous Poincare group; invariance is not supplied as a theorem premise.

Scope limit: The construction lives on flat four-dimensional spacetime and the specified restricted Lorentz group. It does not include parity/time reversal, prove a causal-order embedding, identify the legacy opaque sprinkling interface or establish a physical ontology.

## PhysProof.PoissonMinkowskiDensityStrongLaw.samplingLaw_ae_cube_density_limit

PhysProof/Physics/QFT/FreeField/PoissonMinkowskiDensityStrongLaw.lean:140

```lean
theorem samplingLaw_ae_cube_density_limit (ρ : ℝ≥0) :
    ∀ᵐ ω ∂samplingLaw ρ,
      Tendsto (fun n => (sampleMeasure ω).real (growingCube n) /
        volume.real (growingCube n)) atTop (𝓝 (ρ : ℝ)) ∧
      Tendsto (fun n => (distinctCount (growingCube n) ω : ℝ) /
        volume.real (growingCube n)) atTop (𝓝 (ρ : ℝ))
```

For every nonnegative intensity, the source gives the joint almost-sure limit of multiplicity count/volume and distinct count/volume along the fixed growingCube sequence. The proof uses the earned simultaneous tail bound; independence of overlapping windows is not an added premise.

Scope limit: The windows are the deterministic closed cubes [-(n+1),n+1]^4 of volume 16*(n+1)^4. No claim is made for adaptive or random windows, arbitrary exhaustions, curved manifolds or a measured physical density.

## PhysProof.Bridge.InformationMassGap.ofGap_correlationBound

PhysProof/Bridge/QuantumInfoBridge.lean:254

```lean
theorem InformationMassGap.ofGap_correlationBound (Δ : ℝ) (hΔ : 0 < Δ) (r : ℝ) :
    (InformationMassGap.ofGap Δ hΔ).correlationBound r = Real.exp (-Δ * r)
```

The source explicitly supplies Delta>0, chooses prefactor one in ofGap, and unfolds the numerical correlationBound to exp(-Delta*r). r is any real number. The structure has numerical fields but no Hamiltonian, Hilbert space, regional observable or QFT field; this exact identity does not earn a physical gap.

Scope limit: The gap positivity is an assumption. The result is an exponential-envelope identity, not a physical correlation estimate, exponential-clustering proof, area law or Yang-Mills mass-gap result. No unconditional physical conclusion should be inferred from its name.

## PhysProof.it_from_bit

PhysProof/Foundations/ItFromBit/ItFromBit.lean:322

```lean
theorem it_from_bit (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
    bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
      some [1]
```

The target is a correctness equivalence for the concrete unary Brainfuck gap detector on spec : List Nat with sufficient fuel. FiniteSpectrumHasGap requires a ground level zero, a natural Delta at least two, all energies zero or at least Delta, and an excited level. The proof composes the Boolean/propositional equivalence and interpreter correctness rather than assuming the output equivalence.

Scope limit: This is a finite-list computation theorem, not a gap theorem for a Hamiltonian or quantum field theory, a decision procedure for infinite spectra, or a general claim that physical reality derives from information. Narrative wording elsewhere must not enlarge this selected proposition.
