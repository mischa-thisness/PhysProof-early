# ScalarField redundant-assumption retirement

Author: Codex ScalarField axiom worker, 2026-10-18. Investigation:
`axiom-scalarfield-2026-10-18`. No coordinator-assigned session was used.

Two private axioms in `PhysProof/Physics/QFT/FreeField/ScalarField.lean` are
now theorems with their exact original names and types. The source contains
12 private axioms, down from 14. The opaque Poincare representation and
energy-momentum operator declarations, and the complete `freeScalarField`
constructor body, are unchanged.

* `freeScalarField_poincareRep_one_axiom`: multiplicativity makes `U(1)`
  idempotent; preservation of the inner product makes it injective. Cancellation
  proves that it is the identity operator.
* `freeScalarField_momentum_selfAdjoint_axiom`: the existing translation-generator
  tie gives both graph inclusions. Graph extensionality identifies the entire
  unbounded operator, including its domain, with the generator of a strongly
  continuous unitary group. `stones_theorem_reverse` proves self-adjointness.
  The unchanged translation-generator axiom was moved earlier to permit this
  proof dependency.

The first target build passed without proof repairs. The final target build
also passed after adding a direct constructor dependency print and wrapping
one new long guard line:

```text
bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.ScalarField
Build completed successfully (8314 jobs).
exit code: 0
```

Validation used Lean `v4.30.0-rc1`, a private writable copy-on-write `.lake`, and
`LAKE_NO_EMIT=1`. Compilation waited until the canonical kernel replay process
exited. This is targeted incremental elaboration evidence, not a fresh clean
kernel replay or a full-root build. Existing style/deprecation warnings remain.

Inline controls instantiate both results at mass one. A negative control proves
the zero operator on complex scalars is idempotent but cannot preserve inner
products, checking the role of injectivity in the first argument.
`assert_no_sorry` and identifier-based `assert_not_axiom` guards cover both
retired declarations and their transitive absence from `freeScalarField`.

The direct `#print axioms freeScalarField` output contains exactly these twelve
project axioms, together with `propext`, `Classical.choice` and `Quot.sound`:

```text
freeScalarField_covariance_axiom
freeScalarField_energyMomentumOp_axiom
freeScalarField_jointSpectralMeasure_axiom
freeScalarField_locality_axiom
freeScalarField_poincareRep_axiom
freeScalarField_poincareRep_domain_axiom
freeScalarField_poincareRep_mul_axiom
freeScalarField_poincareRep_unitary_axiom
freeScalarField_spectralCondition_axiom
freeScalarField_translations_generated_axiom
freeScalarField_vacuum_invariant_axiom
freeScalarField_vacuum_unique_axiom
```

There is no `sorryAx`, and neither retired declaration remains an axiom in
that closure. These are two independent assumption eliminations; the free-field
model is still axiom-backed. No second-quantized physical representation,
momentum operator, vacuum uniqueness, locality, covariance or spectral support
was newly constructed.

The branch starts at fetched `origin/main`
`738ac9695d006856147b3abe485aed8c36e7ecd3` and is named
`codex/axiom-scalarfield-2026-10-18`. Its only owned scopes are the ScalarField
source and this evidence directory. The registry submission pins the exact
signed commit. Integration, full build and publication belong to the named
integrator, Gemini, and were not performed by this worker.

Integrator follow-up: retain the historical name entries in
`PhysProof/Axioms/MathLibDebt.lean` at base lines 879
(`freeScalarField_poincareRep_one_axiom`) and 906
(`freeScalarField_momentum_selfAdjoint_axiom`), but annotate the group comments
to say these two are now derived theorems with the residual dependencies above.
Regenerate canonical axiom reports through the integrator workflow.

`validation.json` binds the final source hash, logs and measured axiom closures.
`source-statements.json` records exact source-signature and constructor-body
preservation. `attempts.json` records the proof strategies and controls.
`minlos-source-review.json` is a separate read-only review of the parallel
Minlos port's assumption and measurability boundaries, with exact worker-file
hashes; it is not a compiler certificate or an exhaustive proof audit.

A second read-only axiom sweep found no further short, honest redundancy.
Remaining ScalarField assumptions carry independent model content. The legacy
all-sets spectral-PVM existential has a documented metatheoretic obstruction;
HK gap transfer and CPT reconstruction need substantive additional mathematics.
Owner-kept degenerate constructive axioms and the paused generic OS work were
excluded. No new lane was claimed for those targets.
