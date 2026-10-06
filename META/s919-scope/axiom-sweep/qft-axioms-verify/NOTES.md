# s919 adversarial verification — qft-axioms

## wightman_forward_tube_analyticity_axiom — scout verdict DEGENERATE_TRUE: CONFIRMED
- Site: PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:781; property def `WightmanForwardTubeProperty` :538.
- Scout probe recompiled verbatim as META/s919-scope/axiom-sweep/qft-axioms-verify/ForwardTubeScoutCopy.lean:
  compiles, `#print axioms wightman_forward_tube_analyticity_provable` = [propext, Classical.choice, Quot.sound].
- Independent probe META/s919-scope/axiom-sweep/qft-axioms-verify/ForwardTubeVerify.lean (compiles, no errors,
  no sorry/admit/native_decide):
  (b) `example : type_of% @PhysProof.wightman_forward_tube_analyticity_axiom.{u, v} := @fwd_tube_provable.{u, v}`
      with explicit universes (axiom level params [u_1, u_2] = FieldIndex, H, confirmed by pp.universes #check);
  (c) verbatim unfolded copy of the def body proved (`fwd_tube_unfolded`), and the same verbatim copy
      inhabited by `PhysProof.wightman_forward_tube_analyticity_axiom qft` (copy checked against original);
  (d) meta #eval: axiom type and proof type, instantiated at the same level params, are `==` (syntactic) and defeq;
  (e) stronger degeneracy: the origin `fun _ => 0` is NOT in the tube (`origin_not_in_tube`), so the
      "value at 0" clause does not constrain F on the tube at all; `fwd_tube_with_zero_on_tube` exhibits an F
      that is identically 0 on the tube and still satisfies the property.
  All #print axioms closures: kernel three only. No project axiom appears.
- Attempts to refute the scout: universe mismatch (none: `==` after level instantiation), instance mismatch
  (none: same binders, syntactic equality), weaker conclusion (none: verbatim unfolded body proved),
  hidden sorry/native_decide (none), degeneracy wrong (no: `qft` enters only via ‖qft.vacuum‖², F is never
  tied to `qft.smearedWightmanFunction`, and the anchor point lies outside the tube's open domain).
- The axiom's own docstring (CPTTheorem.lean ~:762) names the constant witness and declines it; the
  defect is the statement, not a missing proof.

## Verify: PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition — DEGENERATE_TRUE CONFIRMED
- Site: PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:1301 (source clean in git; oleans newer than source).
- Probe: META/s919-scope/axiom-sweep/qft-axioms-verify/ThermoClusterRecheck.lean (copy of the scout's
  ThermoLimitCollapse.lean with namespace S919QFTV, plus independent checks). Compiled via probe.sh, no errors,
  no sorry/admit/native_decide in the file.
- `#print axioms`: S919QFTV.cluster_decomposition_provable, S919QFTV.cluster_verbatim,
  S919QFTV.hyps_force_constant_family (and temperedness_provable) all = [propext, Classical.choice, Quot.sound].
  The axiom under test is NOT in any closure.
- Exact-statement checks (both directions):
  `example : type_of% @…mathlib_debt_limit_cluster_decomposition := @S919QFTV.cluster_verbatim` and
  `example : <statement copied verbatim from :1301-1324> := @…mathlib_debt_limit_cluster_decomposition`.
  cluster_verbatim uses a different closing route than the scout (explicit `rw [key n, key k, key (n-k)]`
  after destructuring os1.cluster_decomposition, no `simp only`).
- Degeneracy exhibited as a theorem: `hyps_force_constant_family` — hdec (uniform in f) + _hrep (each S_L,
  L ≥ 1, is an OSTheory.schwingerFn, hence homogeneous by schwinger_linear) force S_L = S_1 for all L ≥ 1.
  So schwinger_limit = os_1.schwingerFn and the conclusion is os_1.cluster_decomposition; the Glimm–Jaffe
  18.4 uniform-cluster-radius issue named in the docstring never arises. Non-vacuity (constant trivialOSTheory
  family) re-checked in the same file.
- Refutation attempts that failed: instance/universe/implicit mismatch (ruled out by the two-way exact check);
  hidden axiom/sorry (closure is kernel three); degeneracy claim wrong (it is a compiled theorem).
- Prior art: META/batch1-soundness-2026-09-08/probes/S6-schwingerfamily-3.lean (s903 S6); defect queued as
  prop-2026-08-10-001 per scout notes.

## Verify: PhysProof.ReflPos.OSHamiltonian_axiom (ReflectionPositivity.lean:548) -- scout DEGENERATE_TRUE: CONFIRMED
- Recopy of scout probe: META/s919-scope/axiom-sweep/qft-axioms-verify/OSHamiltonianDegenerateRecopy.lean
  (compiles, rc 0; `osHamiltonian_model` closure = [propext, Classical.choice, Quot.sound]; no sorry/admit/native_decide).
- Independent check: META/s919-scope/axiom-sweep/qft-axioms-verify/OSHamiltonianExactCheck.lean (compiles clean).
  * Verbatim copy `(rp : ReflectionPositive) -> OSHilbertSpace rp -> OSHilbertSpace rp`, checked against the original
    both ways (`noncomputable example : Stmt := @OSHamiltonian_axiom` and `type_of% @... = Stmt := rfl`).
  * `fun _ x => x` typed at the verbatim copy and at `type_of%`; closure = kernel three (they come from the
    Mathlib completion/separation-quotient instances in `OSHilbertSpace`, not from any project axiom).
  * Meta: the constant is an axiomInfo, levelParams = [] (no universe slack), not unsafe.
  * Env scan (ReflectionPositivity + Reconstruction): NO constant's TYPE mentions OSHamiltonian_axiom /
    OSHamiltonian / OS_Hamiltonian; only the VALUES of `ReflPos.OSHamiltonian` and `PhysProof.OS_Hamiltonian`
    use it. Source grep: the only other mention (DensityOperator.lean:1123,1201) is docstring prose.
    So no axiom or theorem constrains the marker: the identity model extends to the whole library.
- Degeneracy confirmed: the name/docstring say "generator of Euclidean time translations, H >= 0, self-adjoint";
  the type is a bare endofunction. The axiom's own honesty note admits this. Consumer docstring
  Reconstruction.lean:1470-1478 (`OS_Hamiltonian`) still claims "densely-defined, non-negative, self-adjoint,
  e^{-tH} = T_t" -- properties the type does not carry (docstring defect, not soundness).
- Classification nuance: CONSISTENT_BY_CONSTRUCTION (model: identity map) fits equally; DEGENERATE_TRUE is the
  sharper label because the content gap vs. the name is the finding.

## Adversarial verification: mathlib_debt_limit_temperedness (ThermodynamicLimit.lean:1343) — scout verdict DEGENERATE_TRUE CONFIRMED
- Scout probe recompiled as META/s919-scope/axiom-sweep/qft-axioms-verify/ThermoTemperednessScoutCopy.lean
  (namespace renamed S919QFTTempCopy): compiles with no errors; `#print axioms S919QFTTempCopy.temperedness_provable`
  = [propext, Classical.choice, Quot.sound]. No sorry/admit/native_decide in the file.
- Independent probe META/s919-scope/axiom-sweep/qft-axioms-verify/ThermoTemperednessVerify.lean (compiles):
  * `#print` confirms the declaration is a live `axiom` with the expected elaborated type.
  * VERBATIM copy `S919QFTVerify.temperedness_verbatim` (binders copied from source), anchored three ways:
    axiom : copy (example := @axiom), copy-proof : type_of% @axiom, and `type_of% @axiom = type_of% @copy := rfl`.
  * SECOND proof route, no homogeneity collapse: `limit_close_to_one` shows
    |S_1(φ) − S_∞(φ)| ≤ C/(1−e^{−m}) uniformly in φ (geometric_cauchy_bound at L=0 + le_of_tendsto');
    `temperedness_route2 : type_of% @…mathlib_debt_limit_temperedness` then takes M := M₁ + C/(1−e^{−m}) with
    M₁ from os_1.temperedness (hrep used only at L = 1). All closures kernel three.
- Degeneracy claim checked: the f-uniform constant C in `hdec` makes the "limit" within a uniform bounded distance
  of S_1 (route 2) and, with OSTheory.schwinger_linear via hrep, equal to S_1 (scout route). The docstring's
  "uniform Schwartz-seminorm bound / Reed–Simon I §V.3" content is never exercised. Non-vacuity: constant
  trivialOSTheory family satisfies hdec and hrep (example in the probe).
- Could not refute: no universe/implicit/instance mismatch (rfl type equality holds), no extra axioms.
