# The finite Wilson link/activation probability law

The new module constructs the finite SU(N) link/activation joint measure and proves that its first marginal is exactly the existing `WilsonGibbs.wilsonGibbs P β` for `β ≥ 0`. Its probability normalization follows by summing the nonnegative fiber densities and cancelling the already proved positive Wilson partition function. A full rectangle formula and exact-mark fiber formula identify the activation distribution itself.

Author: Codex joint-measure proof worker, assigned session 939, investigation `m2-u3-joint-measure-s939`. Task `s939-u3-joint-measure`, branch `codex/s939-activated-measure`, base `5f93a5bf596dff5ba82ecede73d8fe2a150632f4`. The signed source commit is `b71b6adc222b469269041479694e5b1b7aa77dac`. The later evidence-only commit is the fixed submission tip recorded by `coordination.py`; it changes no Lean input.

Owned paths are `PhysProof/Physics/QFT/Constructive/WilsonActivatedMeasure.lean` and this evidence directory. Every pre-existing Lean statement is preserved. The source adds a module, without changing `PhysProof.lean`, canonical reports, journals, or other workers' files.

## Construction and verified interfaces

`Activation P` is the finite subtype `{A // A ∈ P.powerset}`, with the discrete measurable space and the explicit `emptyActivation P` inhabitant. `activationWeight P β A U` is the actual scalar `exp(-2β)^|P| * ∏ p ∈ A, activity β (plaqAction p U)`. Each fiber is a `withDensity` weighting of product Haar, mapped by `U ↦ (U,A)`. `activatedJointUnnormalized` sums these finitely many fibers; `activatedJoint` scales by the inverse of `ENNReal.ofReal` of the existing Wilson partition function.

The key exported theorems, all in `PhysProof.WilsonGibbs`, are:

- `activationWeight_nonneg`: for `β ≥ 0`, every actual fiber weight is nonnegative.
- `continuous_activationWeight` and `measurable_activationDensity`: the actual link-dependent density is continuous and measurable.
- `sum_activationWeight` and `sum_activationDensity`: summing the subset expansion recovers the original Wilson density, with nonnegativity required for the ENNReal passage.
- `activatedJoint_fst`: `(activatedJoint P β).map Prod.fst = wilsonGibbs P β`, for `β ≥ 0` and finite `E`.
- `activatedJointUnnormalized_univ`: the raw joint mass is `ENNReal.ofReal (partitionZ (configMeasure N E) (wilsonGibbsAction P) β)`.
- `activatedJoint_isProbability`: `IsProbabilityMeasure (activatedJoint P β)`, for `β ≥ 0`; the proof uses `wilsonPartitionZ_pos`, not an assumed positivity field.
- `activatedJoint_rectangle` and `activatedJoint_fiber`: exact activity-weighted Haar integrals on `S × T` and `S × {A}` for measurable link sets `S`.

At `β=0`, `activatedJoint_zero` gives equality of measures with product Haar embedded at the empty mark. `activatedJoint_empty` gives the same equality for `P=∅` at every real coupling. On the actual SU(2), Fin8 anchor, `anchor_activationWeight_extremes` gives active density `exp(-2β)*(exp(2β)-1)` at the identity and zero at `centerFlip 0`. `anchor_activationWeight_pos` proves the former strictly positive when `β>0`. Inline instances check probability, exact marginal, and density positivity at `β=1/32`.

These controls rule out an accidentally constant mark construction at the pointwise-density level. They do not say that a single configuration has positive Haar measure.

## Validation evidence

[validation.json](validation.json) records the exact command, toolchain, source and log hashes, signed source commit, and limits. The final checked source SHA-256 is `eacea49f9469fe144325c58aeaa7b3387fc29c346c7764e6047fcc99de4e30a5`.

The final command was:

```sh
PHYSPROOF_AGENT='Codex joint-measure proof worker' \
PHYSPROOF_SESSION_ID=939 \
PHYSPROOF_INVESTIGATION_ID=m2-u3-joint-measure-s939 \
LAKE_QUIET=1 LAKE_NO_EMIT=1 \
LAKE_BUILD_LOG=META/s939-u3-joint-measure/build-final.log \
bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonActivatedMeasure
```

[build-final.log](build-final.log) ends `Build completed successfully (3296 jobs).` The new module elaborated in 1.7 seconds with no new-module warnings. Existing imported-module warnings remain visible in the retained full output. All 18 `assert_pure_kernel` and 6 `assert_no_sorry` guards passed. The explicitly printed closures for the marginal, probability, and rectangle theorems are exactly `[propext, Classical.choice, Quot.sound]`.

The first two elaborations failed on Lean API and statement-elaboration details: the exponential continuity API, identity-map lambda simplification, rewriting the pushforward at `univ`, explicit classical decidability for `if` in statements, and constant-density normalization. Their [first](build-01.log) and [second](build-02.log) logs are retained as failed attempts, not proof evidence. [build-03.log](build-03.log) was the first successful build; the final pass replaced an unnecessary `Fintype` interface by `Finite` in the measurable-density helper and added guards. All exit and target sidecars are retained.

The private `.lake` was seeded only after the parent reported its old-root kernel replay complete and assigned the compiler slot. It was verified to be a directory, not a shared writable symlink. No worker compiler overlapped that replay. This receipt establishes a local targeted build and axiom checks; the parent owns full integration and replay of the newly imported module.

Normal Git hooks and signing were used. The source signature verifies as `G`. The source commit's normal `.sorry-db` guard warned that the canonical catalogue needs regeneration and explicitly left it unchanged; this is assigned to the integrator. The [source commit log](source-commit.log) preserves that output. No hook or signing bypass was used.

## Integration request and remaining work

Import `PhysProof.Physics.QFT.Constructive.WilsonActivatedMeasure` from `PhysProof.lean`, run the full combined build and relevant honesty/smoke checks, and regenerate canonical reports through the integrator. This worker submission does not establish integration, publication, or live readback.

U3 is the finite auxiliary-measure construction. Conditional domination, the duplicated-system covariance comparison, actual lattice geometry/degree estimates, correlation decay, and a mass gap remain separate road obligations. The scalar `β=1/32` example supplies no lattice-degree claim. The all-real-β definitions and fiber formulas remain meaningful as ENNReal-truncated weighted measures, but the exact marginal and probability theorems retain the required `β≥0` premise.

Reflection: the first marginal alone would admit an uninformative fixed mark. Writing the exact fiber formula made the intended auxiliary distribution inspectable and let the zero-coupling and SU(2) controls test that it carries the actual activities.

In plain language: a weighted collection of labeled trays partitions the weight assigned to each link configuration. Adding all tray weights restores the original Wilson weight exactly; dividing by the same total makes the collection a probability law. Analogy confidence: 94/100. The trays are auxiliary subsets of plaquettes, not additional physical objects, and this bookkeeping identity does not yet limit long-distance correlations.
