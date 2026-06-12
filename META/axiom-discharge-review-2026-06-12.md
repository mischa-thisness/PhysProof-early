# Axiom-Discharge Adversarial Review — Session 649 (2026-06-12)

Independent 10-agent parallel verification of the 73 axiom-discharge
findings (`.axiom-discharge-report.json`, s648-recalibrated regex),
run AFTER and independently of the first-pass triage in
`META/honest-count-triage-2026-06-12.md`. Each finding's theorem and
axiom were read at source; verdicts assigned adversarially against the
SUSPICIOUS-circular bucket (axiom invented-to-close, no citation, no
retirement plan, unregistered).

**Result: the two reviews agree — zero SUSPICIOUS-circular findings.**

| Verdict | Count |
|---|---|
| placeholder-pattern-ok | 51 |
| mathlib-debt-ok | 19 |
| principled-physics-ok | 2 |
| genuine-reduction | 1 |

## Hygiene recommendations surfaced (non-blocking)

1. **DONE (s649): `son_simple` docstring drift** — said "via block
   embedding of SO(3)" while the body is `son_simple_axiom n hn`.
   Corrected in `SOConnectivity.lean`.
2. **Registry gaps** — these axioms self-describe as Mathlib-debt but are
   not in `mathlibDebtItems` (`PhysProof/Axioms/MathLibDebt.lean`);
   registering each (with its already-pinned citation + retirement route)
   makes the debt machine-trackable:
   - `KillingFormNegativeDefinite.placeholder` (theorem `killingForm_negative_definite`)
   - `su_n_simply_connected_axiom` (theorem `simply_connected`)
   - `cameron_martin_withDensity_axiom` (theorem `cameron_martin_withDensity`)
   - `integralBounded_indicatorBdd_tendsto_axiom` (theorem `integralBounded_indicatorBdd_tendsto`)
   - `spectral_theorem_axiom` (theorem `spectral_theorem`)
3. **Substantive retirement lead — `creation_adjoint_axiom`**: its s239
   docstring blockers (sorry'd `BosonNParticleSpaceAlg.instInnerProductSpace`,
   partial-sorry `annihilationComponent_adjoint`) appear RESOLVED since
   s328-329; the lp inner-product tsum identity may now be provable.
   Candidate axiom retirement for a future session.
4. `regge_parallels_wilson`: copy the registry citation into an in-file
   `-- REFERENCE:` comment for consistency with siblings.

## Per-finding verdicts

### placeholder-pattern-ok (51)

- `killingForm_negative_definite` ← `KillingFormNegativeDefinite.placeholder` [cited; retirement-plan]
- `bdAction_continuum_limit` ← `BDActionContinuumLimitHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `cdtPhaseStructure` ← `CdtPhaseStructureHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `cdtSpectralDimensionReduction` ← `CdtSpectralDimensionReductionHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `rideoutSorkinClassification` ← `RideoutSorkinClassificationHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `spontaneous_dimensional_reduction` ← `SpontaneousDimensionalReductionHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `law_without_law` ← `LawWithoutLawHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `bit_count_determines_dimension` ← `BitCountDeterminesDimensionHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `hauptvermutung` ← `HauptvermutungHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `malament_theorem` ← `MalamentTheoremHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `kleitman_rothschild_statement` ← `KleitmanRothschildHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `cheeger_muller_schrader` ← `CheegerMullerSchraderHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `regge_parallels_wilson` ← `ReggeParallelsWilsonHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `volumeOperator_selfAdjoint` ← `VolumeOperatorSelfAdjointHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `spinNetwork_from_triangulation` ← `SpinNetworkFromTriangulationHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `spinNetwork_holonomy` ← `SpinNetworkHolonomyHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `spinfoamBoundary` ← `SpinfoamBoundaryHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `barrettCraneAmplitude` ← `BarrettCraneAmplitudeHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `EPRLAmplitude` ← `EPRLAmplitudeHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `spinfoamReggeLimit` ← `SpinfoamReggeLimitHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `spinfoamPartitionFunction_exists` ← `SpinfoamPartitionFunctionHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `spinfoam_cosmological_constant` ← `SpinfoamCosmologicalConstantHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `spinfoamComposition` ← `SpinfoamCompositionHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `sprinklingExpectedCount` ← `SprinklingExpectedCountHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `myrheimMeyerDimension` ← `MyrheimMeyerDimensionHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `myrheimMeyer_2d` ← `MyrheimMeyer2dHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `mera_entanglement_area_law` ← `MeraEntanglementAreaLawHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `bond_dimension_is_bekenstein` ← `BondIsBekenstein.placeholder` [cited; NO-RETIREMENT-PLAN]
- `anomaly_cancels_spin10_spinor` ← `Spin10SpinorAnomalyFreeHolds.placeholder` [cited; retirement-plan]
- `patiSalam_spin_isomorphism` ← `PatiSalamSpinIsomorphismHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `elitzur_theorem_statement` ← `ElitzurTheoremHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `fms_mechanism_statement` ← `FmsMechanismHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `wilsonAction_classical_limit` ← `WilsonActionClassicalLimitHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `continuum_limit_implies_poincare` ← `ContinuumLimitImpliesPoincareHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `it_from_bit_handles_continuous_symmetries` ← `ItFromBitHandlesContinuousSymmetriesHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `verlinde_entropic_gravity` ← `VerlindeEntropicGravityHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `wdw_vs_stone` ← `WdwVsStoneHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `page_wootters_mechanism` ← `PageWoottersMechanismHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `hartle_hawking_no_boundary` ← `HartleHawkingNoBoundaryHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `bousso_covariant_entropy_bound` ← `BoussoBoundHolds.placeholder` [cited; retirement-plan]
- `casini_bekenstein_from_relative_entropy` ← `CasiniBoundHolds.placeholder` [cited; retirement-plan]
- `holographic_principle` ← `HolographicPrincipleHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `entanglement_is_geometry` ← `EntanglementIsGeometryHolds.placeholder` [cited; NO-RETIREMENT-PLAN]
- `pregeometry_thesis` ← `PregeometryThesisHolds.placeholder` [cited; retirement-plan]
- `bits_to_geometry (PhysProof/Targets/PregeometryTarget.lean:183)` ← `BitsToGeometryHolds.placeholder (PregeometryTarget.lean:121)` [cited; retirement-plan]
- `geometry_to_gravity (PhysProof/Targets/PregeometryTarget.lean:194)` ← `GeometryToGravityHolds.placeholder (PregeometryTarget.lean:126)` [cited; retirement-plan]
- `gravity_to_matter (PhysProof/Targets/PregeometryTarget.lean:205)` ← `GravityToMatterHolds.placeholder (PregeometryTarget.lean:131)` [cited; retirement-plan]
- `the_bootstrap (PhysProof/Targets/PregeometryTarget.lean:222)` ← `BootstrapHolds.placeholder (PregeometryTarget.lean:137)` [cited; NO-RETIREMENT-PLAN]
- `universe_bit_count_bound (PhysProof/Targets/PregeometryTarget.lean:242)` ← `UniverseBitCountBoundHolds.placeholder (PregeometryTarget.lean:142)` [cited; retirement-plan]
- `montgomeryPairCorrelation (PhysProof/Targets/RiemannHypothesis.lean:670)` ← `MontgomeryPairCorrelationHolds.placeholder (RiemannHypothesis.lean:668)` [cited; NO-RETIREMENT-PLAN]
- `connesTraceFormula (PhysProof/Targets/RiemannHypothesis.lean:698)` ← `ConnesTraceFormulaHolds.placeholder (RiemannHypothesis.lean:696)` [cited; NO-RETIREMENT-PLAN]

### mathlib-debt-ok (19)

- `simply_connected` ← `su_n_simply_connected_axiom` [cited; retirement-plan]
- `psu_simple` ← `psu_simple_axiom` [cited; retirement-plan]
- `son_simple` ← `son_simple_axiom` [cited; retirement-plan]
- `clebschGordanDecomp_unconditional` ← `clebschGordan_equivariant_iso_inhabited_axiom` [cited; retirement-plan]
- `cameron_martin_withDensity` ← `cameron_martin_withDensity_axiom` [cited; retirement-plan]
- `spectralPVM_exists` ← `spectralPVM_exists_axiom` [cited; retirement-plan]
- `diagOp_isEssSelfAdjoint` ← `nelson_analytic_vector_ess_self_adjoint_axiom` [cited; retirement-plan]
- `integralBounded_indicatorBdd_tendsto` ← `integralBounded_indicatorBdd_tendsto_axiom` [cited; retirement-plan]
- `constructSpectralPVM_domain_scalarMeasure` ← `constructSpectralPVM_domain_scalarMeasure_axiom` [cited; retirement-plan]
- `spectral_theorem` ← `spectral_theorem_axiom` [cited; retirement-plan]
- `tendsto_product_tfc` ← `tendsto_product_tfc_axiom` [cited; NO-RETIREMENT-PLAN]
- `bisectLimit_is_eigenvalue` ← `bisectLimit_is_eigenvalue_axiom` [cited; retirement-plan]
- `bisectNth_converges_to_ith` ← `bisectNth_converges_to_ith_axiom` [cited; retirement-plan]
- `margolus_levitin_action_lower_bound` ← `margolus_levitin_action_lower_bound_axiom` [cited; retirement-plan]
- `strongSubadditivity` ← `strongSubadditivity_axiom` [cited; retirement-plan]
- `horizontalLift_unique` ← `horizontalLift_ode_uniqueness` [cited; retirement-plan]
- `creation_adjoint` ← `creation_adjoint_axiom` [cited; retirement-plan]
- `berryKeatingOperatorExistenceProperty (PhysProof/Targets/RiemannHypothesis.lean:394)` ← `berry_keating_operator_existence_axiom (RiemannHypothesis.lean:372)` [cited; retirement-plan]
- `finite_lattice_gap_decidable` ← `finite_lattice_gap_decidable_axiom` [cited; retirement-plan]

### principled-physics-ok (2)

- `gribov_no_global_gauge` ← `gribov_no_global_gauge_axiom` [cited; NO-RETIREMENT-PLAN]
- `baez_huerta_commutative` ← `baez_huerta_commutative_axiom` [cited; NO-RETIREMENT-PLAN]

### genuine-reduction (1)

- `BargmannHallWightmanProperty.feeds_wightman_reconstruction` ← `wightman_reconstruction_antiunitary_axiom` [cited; retirement-plan]

Full per-finding evidence quotes preserved in the workflow transcript
(session 649, run wf_cb3df95e-a93).
