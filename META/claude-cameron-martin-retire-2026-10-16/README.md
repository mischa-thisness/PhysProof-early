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
and are now `assert_pure_kernel`. Builds: GaussianMeasure, MathLibDebt and the
consumers ReflectionPositivity and Cylindrical all exit 0 (gzipped logs and
SHA256SUMS in this directory). `scratch-record-CM1.lean.txt` is the green
scouting probe copied out of tmpfs.

Not claimed: anything on non-separable H (the s919 countermodel stands and
`[SecondCountableTopology H]` is consumed by `Measure.ext_of_charFun`), the
singularity converse, Feldman-Hajek, or Gaussian existence. See
validation.json for the receipt and the integrator requests (shared-ledger
entry in MathLibDebt.lean; dotfile census regeneration; docs prose).
