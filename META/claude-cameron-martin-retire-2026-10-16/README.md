# claude-cameron-martin-retire-2026-10-16

Retires the private Mathlib-debt axiom `cameron_martin_withDensity_axiom`
(PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean, session 239) by a
private **theorem** of the same name and byte-identical statement.

Route (all inside GaussianMeasure.lean, between `cameronMartinDensity_integral_one`
and the Cameron-Martin section):

1. `cameronMartinDensity_toReal`, `cameronMartinDensity_lt_top`,
   `cameronMartinDensity_toReal_mul_exp` - the density read back as a real,
   its finiteness, and the exponential-tilting identity
   rho_k(x) exp(t<xi,x>) = const * exp(<k + t xi, x>).
2. `isProbabilityMeasure_withDensity_cameronMartinDensity` - from the existing
   `cameronMartinDensity_integral_one`.
3. `GaussianMeasure.mgf_inner_withDensity`,
   `GaussianMeasure.integrableExpSet_inner_withDensity` - the real mgf of
   <xi,.> under mu.withDensity(rho_k) is that of gaussianReal <xi, m + Ck> <xi, C xi>,
   computed from the structure's `mgf` field at k + t xi; every exponential
   moment is finite.
4. `GaussianMeasure.charFun_withDensity` - Mathlib `eqOn_complexMGF_of_mgf'`
   continues the mgf equality to the complex plane; evaluating at i gives
   charFun = exp(i<xi, m + Ck> - <xi, C xi>/2).
5. `GaussianMeasure.charFun_map_translate` - `charFun_map_add_const` plus the
   `charFunction` field give the same closed form for the translate.
6. `cameron_martin_withDensity_axiom` := `Measure.ext_of_charFun` on 4 and 5.

`cameron_martin_withDensity` and `cameron_martin` are untouched in statement
and are now `assert_pure_kernel`. Builds: GaussianMeasure, MathLibDebt, the
direct importer ReflectionPositivity, and Cylindrical all exit 0 (gzipped
logs and SHA256SUMS in this directory). ReflectionPositivity.lean is the only
PhysProof module that imports GaussianMeasure; Cylindrical.lean does not (it
only cites the file in its frontmatter `ref:` line), so its build is a
control that exercises nothing downstream of the change - the log is kept
because it was archived, not because it tests the retirement. The
`assert_pure_kernel` pins are elaborators that throw on failure and print
nothing on success, so there are no "info lines" to collect from the logs:
the gate is the exit-0 build. `scratch-record-CM1.lean.txt` is the green
scouting probe copied out of tmpfs.

Not claimed: anything on non-separable H (the s919 countermodel stands and
`[SecondCountableTopology H]` is consumed by `Measure.ext_of_charFun`), the
singularity converse, Feldman-Hajek, or Gaussian existence. See
validation.json for the receipt and the integrator requests (shared-ledger
entry in MathLibDebt.lean; dotfile census regeneration; docs prose).

## Left for the integrator

Two nits in `PhysProof/Axioms/MathLibDebt.lean` were deliberately not fixed
in the polish pass, because any byte change to that file forces a
repository-wide rebuild:

* the dated RETIRED comment under the `cameron_martin_withDensity_axiom`
  entry cites its precedent as `freeScalarField_spectralMeasureH above`; the
  registry string is `freeScalarField_spectralMeasureH_axiom` (prose only);
* that RETIRED comment sits between the registry string and the entry's
  pre-existing description comment, so the old description now reads below
  the retirement note (ordering only).

Also unchanged, as before: the dotfile census stores and
docs/YANG-MILLS-CONSTRUCTION.md still classify the name as an axiom until
regenerated, and the module frontmatter numbers (integrity / findings /
contagion / auditDate) were not edited.

## Polish pass (2026-10-17)

Docstring- and receipt-only changes after the verifier's accept; no
statement, proof term, pin, `example` or import changed:

* GaussianMeasure.lean module header: `Main definitions` now lists the
  density and the new mgf / charFun bricks, and a `What is and is not
  claimed` section states the non-claims explicitly.
* GaussianMeasure.lean: docstring added to the previously undocumented
  public `gaussianMeasure_nonempty`.
* GaussianMeasure.lean: the stale commented-out guard
  `-- assert_no_sorry cameron_martin -- skip: transitive sorry ...` (a
  pre-existing duplicate of the live guard directly below it) removed.
* README / validation.json: Cylindrical no longer called a consumer; note
  that `assert_pure_kernel` prints nothing on success; MathLibDebt nits
  recorded above for the integrator; validation.json trailing newline.
* Fresh GaussianMeasure rebuild after the polish archived as
  `build-GaussianMeasure-polish.log.gz` (sha256 in SHA256SUMS and
  validation.json).
