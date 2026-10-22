# Derive vacuum uniqueness from actual spatial translations

This continuation retires exactly `freeScalarField_vacuum_unique_axiom`, replacing it by a theorem with its original type: every Fock vector invariant under every Poincaré transformation is a complex multiple of the actual vacuum. The completed predecessor `20abf76337bca805e7407e46373c8bab4753df62`, including the two constructed translation-generator declarations, remains intact in history.

## Mathematical route

The new pure adapter identifies a translated real-test restriction with the norm-one multiplier `phaseL2` in the actual completed mass-shell L² space. For every spatial index `i : Fin 3`, its frequency is exactly `2π * inner p (single i 1)`. This direction is nonzero. The actual density `ofReal (1/(2ω_p))` is measurable and finite everywhere. The weighted weak-mixing theorem absorbs that density into a genuinely L¹ amplitude, then applies Riemann-Lebesgue. Neither a totalized nonintegrable integral nor an assumed spectral measure is used.

The uniqueness proof chooses spatial coordinate `μ=1`, constructs the isometric one-particle covariance action from the actual representation and inverse test action, and supplies the proved label-level coefficient decay to `FockWeakMixing.eq_smul_vacuum_of_indexed_weakMixing_covariance`. Its contraction recursion treats all particle degrees, and density plus a uniform norm bound reaches completed Fock vectors. Full Poincaré invariance implies invariance under this spatial subgroup. The conjugate-first inner-product convention gives the correct vacuum projection coefficient.

The old uniqueness declaration is relocated after covariance and the coordinate helper, before the constructed translation group and all generator/spectral data. Every original source byte is recovered after reversing only the new pure adapter, theorem replacement/relocation, imports, regression guards, inline type checks, control and scope paragraph. Constructor, density, previous five retirement proof bodies, group, generators and graph tie are unchanged.

## Reviewed fixed prerequisites

- `a07bbbaf14d8318c4d9dfb9841e20041c2efdc16`: FockWeakMixing, source checkpoint `a12a86417fa4c8e0662d9b06837ee024cbdf7554`; frozen source `b4ea0da0153e39179ac90e7164c5617c96208e76f2a8ffeffa5feeac6e4fe522`.
- `00ffa31e8cff0927ff6f2bb0b625f9b57547a5a1`: WeightedPhaseWeakMixing, source checkpoint `b8864094c8bfeaa20549fbfacb5d9c2c2ad7c65e`; frozen source `f8079162680a53f56ecf16806cb887f573e70ffb67bbed085d84eab22bad51e1`.

Both were merged by ordinary signed local merges, with independent mathematical reviews and their successful source-bound wrapper receipts retained. No dependency source was edited. Same renewed owner claim, explicit worker identity, private cache, no assigned session, and `LAKE_NO_EMIT=1` throughout.

## Validation

Final command: `python3 META/axiom-mass-shell-density-2026-10-21/build.py 33 PhysProof.Physics.QFT.FreeField.ScalarField`, which invokes the required wrapper.

- PASS **8325 jobs**, exit0, all **885** nested Lean/config inputs unchanged.
- Scalar source SHA256 `637fcc2374ac53376403e06e30ffbbf68e6773ea13dc6f66d78ded8e90d6d32c`.
- Log SHA256 `56e9b44de88eda0e1f3233636fbf85b8c36996997456d79347ff4e794ddc008f`.
- Exact-type and whole-source reversal audit: `verify-vacuum-preservation.py` / `vacuum-preservation.json`.
- Code/comment/string-aware census **7→6**, exactly uniqueness removed, zero additions.
- Pure-kernel guards cover coordinate frequency measurability, exact spatial frequency, the completed L² phase relation and actual spatial coefficient decay. The original uniqueness theorem has no-sorry, self-axiom exclusion and explicit dependency guards; the whole-constructor guard excludes the retired uniqueness axiom.
- Inline mass1 specialization preserves the original full invariance premise. Helper controls verify an actual norm-one non-vacuum one-particle vector fixed by identity dynamics, which fails mixing; the vacuum coefficient cannot decay on a nontrivial filter; an actual nonzero interval packet decays at nonzero frequency and fails at zero frequency.
- Four scoped honesty scans report zero findings, including all six surviving axiom signatures in the direct-discharge scan. No canonical reports were generated.
- Independent analysis-agent review confirms the actual spatial direction, phase sign, weighted measure, completed Fock argument, exact signature, whole-source preservation, census and transitive closure.
- No warnings in the new source; unchanged inherited warnings remain.

Failed builds26,28,29 are preserved as failed source-bound evidence (noncomputable annotation, notation scope and dependent rewriting). Build27 checked the phase adapter, build30 checked the pure mixing bridge before changing uniqueness, and build31 checked the replacement. Builds32–33 only finish guard formatting and inline API checks.

## Remaining scope

The uniqueness theorem depends on exactly the standard three logical axioms plus the opaque representation data, covariance and vacuum invariance. It does not assume the former uniqueness axiom, spectral condition, joint measure, or constructed generators. This is an earned model consequence, not a pure construction of the opaque representation.

The complete free-field constructor now retains exactly six model axioms: representation data, vacuum invariance, covariance, locality, joint spectral measure and spectral condition. No further Scalar edits are planned for this batch. Combined full build, catalogue update, integration, dashboard and publication remain the parent's/designated integrator's responsibilities; this receipt is a standalone worker target build, not public integration or independent clean-kernel replay.
