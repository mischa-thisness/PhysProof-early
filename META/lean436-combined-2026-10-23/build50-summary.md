# Geometry and downstream compatibility checkpoint

This remains an in-progress migration. It is not a full-project build or strict whole-project certificate.

`build50-geometry-followers` passed all three requested targets (18,209 jobs, exit 0, 131.121 seconds), with every recorded Lean source, pin, wrapper and HEAD unchanged. The targets are PathReparameterization, NormedBaseFrame and SOConnectivity.

PathReparameterization exposes function composition in its existing chain-rule proof. NormedBaseFrame discharges the explicit function equality before the original derivative algebra. SOConnectivity disambiguates matrix scalar application, supplies definitional conversions, and makes the preimage and derivative representations explicit. Its two previously impossible instance registrations, `instCompactSimpleLieGroupSU` and `SOSimple`, are now ordinary definitions with identical names, mathematical types and field bodies: Lean 4.36 rejects their non-inferable explicit proof arguments. Existing executable callers supply the bounds explicitly. This registration change is an intentional compatibility exception, not a weakened mathematical statement.

The preceding six-file batch retains its independent source review in `META/lean436-schrodinger-2026-10-23/root-six-source-review.json`. `build48-six-followers` remains a failed dependency build, due to WilsonFullPlaquetteSign's obsolete integration lemma; it is not recorded as a successful six-target batch. That separate worker port and the next broad/full build remain pending.

The broad build49 ran unchanged and exposed six direct failing modules. The three geometry modules pass in build50. WilsonFullPlaquetteSign/WilsonBlockL2 are assigned to the constructive worker, and WickRotation to the upgrade-surface worker. The broad target set deliberately excludes the expensive ScanChecks module and its dependents while the original private execution is still running.

`preservation-build50.json` compares 254 changed Lean files with the retained canonical source frontier d51a094084613af61f0ade24dea61fe793e8312c. Its lexical proof-header exceptions remain the previously reviewed private helper, upstream Schur/Hadamard lemmas and fundamental-group representation wrappers. There are no new sorry/axiom/native_decide tokens or removed no-sorry/pure-kernel guards; 49 proof-local compatibility options are recorded separately. This lexical check does not assess instance registration or prove semantic equivalence; independent review and compilation remain necessary.

The fresh selected source certificate is still running against e4036e68416bb19ebc35301af2ab526afba8c4c0. Its first attempt at 5f failed on a read-only ProofWidgets adjacent hash sidecar; the failed receipt is preserved, and the narrowly scoped reviewed sidecar fix is in the current runner. No checker acceptance is claimed before the new run completes.
