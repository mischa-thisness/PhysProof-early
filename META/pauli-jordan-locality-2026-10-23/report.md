# Session 1013: Physics axiom coverage and Pauli–Jordan construction

Author: Codex Pauli-Jordan worker, delegated by the session coordinator.
Investigation/task: `pauli-jordan-locality-2026-10-23`.
Base: `dd3145b01284f9eedb8b447060609db2d50f29f5` (`origin/main` when created).
Branch: `codex/pauli-jordan-locality-2026-10-23`.
Owned paths: `PhysProof/Physics/QFT/FreeField/PauliJordan.lean` and this META directory.

## Scope and evidence level

The user requested a loop attacking all remaining axioms. The coordinator
delegated the Physics inventory and then a concrete analytic component toward
`freeScalarField_locality_axiom`. This worker does not run the global lifecycle,
edit canonical state, integrate, or publish. No existing theorem signature is
changed. The explicit pause on generic Schwartz OS quotient work is respected.

The new module constructs the actual positive-frequency mass-shell functional as
a continuous real-linear map, its twice-imaginary-part distribution, Lorentz
invariance, oddness under spacetime reflection, and an absolutely convergent
mass-shell integral for the antisymmetric one-particle pairing. It also
constructs a real Schwartz correlation from Mathlib's Schwartz convolution,
identifies its distribution pairing with twice the imaginary one-particle
inner product, and carries the original spacelike premise to its nonzero
points. These are
components of a causal-support proof. They do not establish causal support or
retire the locality axiom. The original axiom remains in `ScalarField.lean`.

Validation status and exact source hashes are recorded separately in
`validation.md` at handoff. The full project build and independent exact-commit
replay belong to integration; a targeted wrapper build is not either of those.

## Statement checks before construction

1. **Rejected complex-test obstruction.** The coordinator proposed testing
   locality against multiplication of one test by `i`, which would turn the
   imaginary covariance into its real part. Inspection rejected this candidate:
   `WightmanAxioms.lean:293` defines `SchwartzSpace4` as
   `SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℝ`. These tests are real-valued.
   `ScalarField.toComplexSchwartz` embeds them internally. Multiplication by
   `i` is not an operation on the quantified test space, and no new reality
   premise is added to the original statement.
2. **No algebraic redispatch.** `ScalarField.lean:2987–3111` already proves the
   Segal-field commutator, its equivalence with the vanishing imaginary inner
   product, and the locality equivalence on the finite-particle domain.
   These have pure-kernel guards. Repeating these reductions would not attack
   the analytic obstruction.
3. **Convergence is real evidence.** The new momentum integrals have explicit
   `Integrable` proofs from Schwartz temperate-measure integration and the
   existing `L²` bounds. They do not rely on the total Bochner integral's
   zero value for nonintegrable functions.
4. **Oddness is insufficient.** An odd distribution can have spacelike support.
   Lorentz invariance and oddness are prepared, but the localization/orbit
   argument or finite-propagation argument is still required. A pointwise
   argument cannot simply be applied to a distribution.
5. **Nonzero points versus closed support.** `correlation_spacelike` controls
   every nonzero point of the correlation. Its closed support can still meet
   the light cone. The pending annihilation theorem must address smooth
   flatness and cutoff approximation near that boundary, along with Schwartz
   tails at infinity; closed-support separation has not been established.

## Exhaustive Physics inventory at the base revision

`axioms.json` contains all 29 syntactic `axiom` declarations under
`PhysProof/Physics`, obtained after nested-comment and string stripping with
`scripts/_lean_comments.py`. Names are the declaration spellings in source;
private names are not rewritten into Lean's internal mangled names. The scope
excludes non-Physics modules, `sorry` declarations, and commented examples.

Classification: 16 opaque-proposition placeholders, six deliberately retained
degenerate statements, and seven construction obligations. The last group
includes the Baez–Huerta diagram, whose opaque inclusion data must be
constructed before its equality can be established honestly.

| Declaration | File and line | Missing construction or statement issue |
|---|---|---|
| `Spin10SpinorAnomalyFreeHolds.placeholder` | `GUT/AnomalyCancellation.lean:362` | Opaque proposition; needs an explicit chiral spin representation and anomaly invariant before a physically meaningful proof. |
| `PatiSalamSpinIsomorphismHolds.placeholder` | `GUT/PatiSalam.lean:642` | Opaque proposition; needs actual Spin(6)/SU(4), Spin(4)/SU(2)×SU(2) maps with inverses. |
| `Spin10.instCompactSimpleLieGroup` | `GUT/Spin10Model.lean:182` | Actual Clifford Spin(10) carrier and topological group now exist. Compactness, connectedness, nonabelianness, connected-normal-subgroup simplicity and no small subgroups remain. |
| `inclSU5_Spin10` | `GUT/Spin10Model.lean:268` | Owner-retained degenerate bare homomorphism type; trivial homomorphism is not the intended embedding. Needs the real SU(5) lift and injectivity specification. |
| `inclPS_Spin10` | `GUT/Spin10Model.lean:291` | Owner-retained degenerate bare homomorphism; genuine map from unquotiented PS has diagonal Z₂ kernel, not injectivity. |
| `baez_huerta_commutative_axiom` | `GUT/Spin10Model.lean:349` | Equality of composites through the two opaque inclusion constants. Construct compatible concrete inclusions before proving the diagram. |
| `ElitzurTheoremHolds.placeholder` | `GUT/SymmetryBreaking.lean:687` | Opaque proposition; needs gauge-invariant measure, local gauge action and expectation statement. |
| `FmsMechanismHolds.placeholder` | `GUT/SymmetryBreaking.lean:712` | Opaque proposition; needs explicit gauge-invariant composite operators and controlled expansion. |
| `wightman_forward_tube_analyticity_axiom` | `QFT/Axioms/CPTTheorem.lean:795` | Owner-retained degenerate property permits a constant extension. Actual distribution-valued holomorphy and spectral-boundary connection are missing. |
| `wightman_reconstruction_antiunitary_axiom` | `QFT/Axioms/CPTTheorem.lean:1284` | Construct conjugate-linear isometry on the cyclic field domain, prove well-definedness from reflected inner products, extend and verify the operator law. |
| `borchers_wightman_hk_net` | `QFT/Axioms/HaagKastler.lean:732` | Construct local bounded observable algebras tied to the given Wightman fields, locality, covariance and cyclicity. A detached trivial net would not be the intended construction. |
| `borchers_wightman_hk_gap_transfer` | `QFT/Axioms/HaagKastler.lean:805` | Transfer the actual representation/spectral gap to the constructed net; currently tied to the preceding opaque net constant. |
| `IsGloballyHyperbolicP.placeholder` | `QFT/Axioms/LCQFT.lean:130` | Opaque proposition; needs Lorentzian geometry and the explicit global hyperbolicity predicate. |
| `HasCauchySurfaceP.placeholder` | `QFT/Axioms/LCQFT.lean:139` | Opaque proposition; needs causal curves and Cauchy-surface definition. |
| `CausallyConvexM.placeholder` | `QFT/Axioms/LCQFT.lean:170` | Opaque proposition; needs causal convexity of the actual morphism image. |
| `PreservesOrientationM.placeholder` | `QFT/Axioms/LCQFT.lean:179` | Opaque proposition; needs actual spacetime/time-orientation data and preservation. |
| `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | `QFT/Axioms/Reconstruction.lean:1849` | Needs physical OS positive-time quotient, translation semigroup, field reconstruction and gap transport. Current all-function kernel collapse is not an honest reconstruction. Generic Schwartz quotient work is paused. |
| `WilsonActionClassicalLimitHolds.placeholder` | `QFT/Constructive/SymmetryRecovery.lean:275` | Opaque proposition; needs a quantified lattice-spacing limit tied to concrete Wilson action/curvature. |
| `ContinuumLimitImpliesPoincareHolds.placeholder` | `QFT/Constructive/SymmetryRecovery.lean:303` | Opaque proposition; needs recovered spacetime symmetry of the actual limiting correlations. |
| `ItFromBitHandlesContinuousSymmetriesHolds.placeholder` | `QFT/Constructive/SymmetryRecovery.lean:528` | Opaque proposition; needs an explicit approximation/recovery statement connecting finite data to continuous actions. |
| `mathlib_debt_limit_cluster_decomposition` | `QFT/Constructive/ThermodynamicLimit.lean:1311` | Owner-retained degeneracy: the uniform all-test bound collapses the family under scaling. Need correctly normalized quantitative assumptions. |
| `mathlib_debt_limit_temperedness` | `QFT/Constructive/ThermodynamicLimit.lean:1364` | Same uniform all-test hypothesis collapse; actual uniform Schwartz seminorm estimate must survive the thermodynamic limit. |
| `transferMatrix_spectral_square_root_exists` | `QFT/Constructive/TransferMatrix.lean:582` | Owner-retained degenerate bare group/existence formulation lacks the operator square-root tie. Concrete Wilson/L² functional-calculus work is the meaningful replacement route. |
| `WickTwoPointCompatible.placeholder` | `QFT/Constructive/WickRotation.lean:197` | Opaque proposition; needs explicit common analytic continuation and boundary-value compatibility. |
| `freeScalarField_locality_axiom` | `QFT/FreeField/ScalarField.lean:2282` | Target of this task: causal-support annihilation of the Pauli–Jordan distribution. The module constructs the real Schwartz correlation and its identification with the mass-shell imaginary inner product. |
| `VerlindeEntropicGravityHolds.placeholder` | `Quantum/JacobsonDerivation.lean:732` | Opaque proposition; requires a concrete force/entropy relation with its physical assumptions. |
| `WdwVsStoneHolds.placeholder` | `Quantum/WheelerDeWitt.lean:229` | Opaque proposition; needs actual constraint and evolution operators with the asserted comparison. |
| `PageWoottersMechanismHolds.placeholder` | `Quantum/WheelerDeWitt.lean:239` | Opaque proposition; needs clock-system tensor decomposition, constraint and conditional evolution. |
| `HartleHawkingNoBoundaryHolds.placeholder` | `Quantum/WheelerDeWitt.lean:272` | Opaque proposition; needs an actual boundary-value/path-integral construction and its claimed property. |

## Earlier attempts and next locality step

The source-level `DEGENERATE STATEMENT (s919)` comments are binding context for
the six retained declarations. The earlier probes in
`META/s919-scope/axiom-sweep/qft-axioms/NOTES.md` explain why a constant tube,
trivial HK net, and collapsing all-function OS kernel are not honest axiom
retirements. Earlier free-scalar counts are stale: at this base locality is the
only actual `axiom` left in `FreeField/ScalarField.lean`.

`python3 scripts/attempt-log.py freeScalarField_locality_axiom --show` returned
no matching sorry record. The existing locality plan in `MathLibDebt.lean`
already names a Pauli–Jordan module; the current task begins its analytic
construction rather than adding a second CCR reduction.

The next substantive obligation is the following exact support statement for
the concrete distribution (recorded here as a target, not admitted in Lean):

```lean
theorem distribution_eq_zero_of_spacelike (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4)
    (hf : ∀ x, f x ≠ 0 →
      lorentzInner (WithLp.ofLp x) (WithLp.ofLp x) > 0) :
    distribution m hm f = 0
```

Lorentz invariance plus oddness requires a rigorous distribution-localization
argument, or alternatively a Klein–Gordon finite-propagation theorem with the
mass-shell Cauchy data. The statement includes functions whose closed support
touches the light cone; it must not be silently replaced by compact support
strictly separated from the cone. In this module, `correlation_spacelike`
supplies exactly `hf` for the constructed real correlation and
`distribution_correlation` supplies its exact imaginary-pairing formula. The
existing finite-particle commutator equivalence then consumes the resulting
vanishing imaginary inner product.

No independent counterexample to the current real-test locality statement was
found. No same-statement honest quick retirement was identified among the other
28 declarations. This is an account of remaining constructions, not a claim
that the physical results are false or that these tasks should await Mathlib.
