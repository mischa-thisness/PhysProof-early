# Remaining experimental-validation derivations

Investigation: experimental-derivations-2026-10-13. Author: Codex validation inventory reviewer, assembled by Codex experimental derivations coordinator. Verified base: `f965fdf8438e21d9178a0a6d2ea298c49b904fdf`. This is a focused scientific ledger, not an exhaustive completion audit. Worker submissions remain separate from canonical integration and publication.

| Work | Source anchors at the base | Required advance |
|---|---|---|
| Casimir force | `PhysProof/Validation/CondensedMatter/CasimirQHETest.lean`, `casimir_matches_qft`, `casimirEffectTest_consistent` | Derive the mode spectrum and regularized energy, then the force with explicit boundary and geometry assumptions. Connect conductivity, temperature, calibration and apparatus geometry. Current results compare recorded ratios with literal bands. `CasimirModeSum.lean` is absent. |
| Hydrogen corrections and remainder | `PhysProof/Physics/Quantum/CoulombFiniteMass.lean`, `displayedEnergy`; `PhysProof/Validation/ParticlePhysics/HydrogenRecoilTest.lean`, `hydrogen_finite_mass_remainder_required`, `hydrogen_omitted_terms_must_meet_budget` | Derive the specified displayed finite-mass law and the higher recoil, radiative and nuclear-size contributions with controlled remainder. The existing result constrains a combination of transition corrections to `[1.067167, 1.067171] GHz`; it does not prove a Lamb shift or complete QED prediction. Preserve the inhabited first-line fit and exclusion certificates. |
| M87 emission and estimator | `PhysProof/Validation/CosmologyGravity/BlackHoleShadowTest.lean`, `m87_theta_g`, `m87_ring_bands_backed_by_kerr_thetag` | Use independent mass/distance inputs and a justified emission calibration and image-estimator model. Current geometric checks use a ring-inferred theta_g, establishing self-consistency. Shadow diameter and emission-ring diameter are different observables. |
| MICROSCOPE forward model | `META/experimental-validation-2026-10-09/research/bridge-priority-queue.json`; `PhysProof/Physics/Quantum/JacobsonDerivation.lean`, `ClausiusOnAllHorizons` is only a nearby research lead | Define the Eotvos observable with nonzero acceleration denominator; derive composition-independent motion from explicit physical premises and connect it to the accelerometer estimator and nuisance model. Keep statistical and systematic uncertainties separate. Assuming equal accelerations and calculating zero is not a physical derivation, and WEP agreement does not prove the Clausius premise. |
| Glueball scale comparison | `PhysProof/Validation/ParticlePhysics/GlueballTest.lean`, `string_tension`, `glueball_string_ratio_consistent` | Replace mixed-source normalization with a source-specific dimensionless m(0++)/sqrt(sigma), with action, quark content, continuum extrapolation, scale setting and correlated errors. Existing provenance notes report 3.405(21) outside the inherited [3.5,4.3] band. Lattice computation, apparatus spectra and constructive continuum existence are distinct. |
| Microscopic BCS | `PhysProof/Physics/CondensedMatter/BCSGapRatio.lean`, `bcsGapRatio`; `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean`, `bcs_gap_ratio` | The submitted enclosure certifies the specified 2*pi*exp(-gamma) formula. Deriving the formula from the gap equation and justified weak-coupling limit, and validating material applicability, remain open. |
| General ML carrier | `PhysProof/Axioms/MathLibDebt.lean`, `ArisesFromOrthogonalizingEvolution`, `OrthogonalizingEvolution`, `margolus_levitin_action_lower_bound_axiom` | Connect or replace the uninterpreted carrier with concrete dynamics and migrate consumers. The finite-state theorem does not establish infinite-spectrum/operator-domain results. Such an extension needs adequate spectral and energy hypotheses. |

## Source and encoding debt

These are current repository provenance flags, not newly performed external source audits. Numerical record changes need direct source evidence, not convenient replacement values.

- `SuperconductorTest.lean`: the stored BCS 3.53 +/- 0.02 remains unverified against the cited Townsend-Sutton table.
- `LandauerTest.lean`: possible Berut/Jun cross-attribution and an unsupported legacy Jun value; a separate corrected Jun row already exists.
- `GlueballTest.lean`: the cited source does not establish the stored 440 +/- 10 MeV string-tension scale.
- `LorentzViolationGRBTest.lean`: stored/source lower-limit mismatch plus photon attribution and lag-encoding flags.
- `GravitonDispersionTest.lean`: source/erratum mismatch; the analog-Hawking ratio also lacks the claimed source uncertainty.
- `FundamentalConstantsTest.lean`: dimension-tag flags for the Rydberg constant, scaled gravitational constant and proton charge radius.

## Inputs that are not unfinished proofs

Alpha, G, particle masses, Yukawa couplings, mixing parameters and the cosmological-constant value remain empirical inputs unless a stronger predictive physical model is supplied. Deriving relations, propagating uncertainty and checking held-out observables are legitimate progress. A fitted input or a literal's membership in a band does not independently predict that value.

## Closure criteria

For each future claim, record the actual physical model and its hypotheses, the derivation to the measured observable, numerical error/remainder bounds, independent source provenance, the held-out comparison and a falsifier. Keep theorem validity, model applicability, empirical agreement and public deployment as separate claims. No existing experiment count is increased by this three-part derivation batch.

In plain language: several gaps are missing links between a model and the instrument's ruler, while others are labels on that ruler whose source still needs checking. Tightening a mathematical link cannot repair a mislabeled ruler. Analogy confidence: 85/100; this omits the statistical dependence and calibration details that each forward model must carry.
