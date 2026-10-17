# Finite-trial confidence with calibration tolerance

The new result derives a conservative confidence guarantee from the actual finite independent trial law. It starts with the predecessor's exact count second moment, bounds the probability that empirical frequency differs from the actual event probability by more than epsilon, and then widens a fixed nominal-curve confidence set by a declared calibration tolerance delta. The proof assumes neither a Gaussian approximation nor the desired coverage conclusion.

For n positive, epsilon positive and actual event probability p in [0,1], the failure probability is at most 1/(4 n epsilon²). If the true phase lies in the declared domain and the absolute mismatch between p and the fixed nominal curve at that phase is at most delta, the confidence set has coverage at least 1 minus this bound. The calibration assumption implies a nonnegative tolerance; it must come from evidence external to the inference theorem. Confidence sets may be empty on some samples or contain multiple phase values.

The bridge preserves the prior detector curve q(phi) = 3/16 + (123/800) sin(4 phi). The inherited intrinsic efficiency 3/4 and central visibility 41/50 remain distinct from synthetic registration 1/2. At 500 trials with epsilon 1/10 and synthetic absolute probability tolerance 1/100, the proved lower coverage is 19/20. This tolerance is not a measured visibility uncertainty and does not modify any historical data. Phase zero is an explicit inhabited instantiation of the guarantee.

On [-pi/8,pi/8], arcsin((q-3/16)/(123/800))/4 is a proved left inverse, so the curve is injective there. This is a domain restriction, not a global phase estimator or a uniform inverse sensitivity claim. Without that restriction, phases zero and pi/2 have identical confidence-set membership for every outcome. The alias lies outside the chosen branch.

A concrete three-success/thirteen-failure sample has positive probability under the exact model and gives a set that contains zero while excluding pi/8. Two falsifying controls retain actual inhabited laws: a single fair bit copied 500 times always misses the empirical-frequency tolerance, and an erroneous nominal calibration excludes a truth whose all-success outcome has probability one. They identify the independence and calibration assumptions that the coverage theorem needs.

## Validation and evidence boundaries

Build-01 retained a successful theory check and a bridge failure caused by redundant no-progress dsimp tactics. Strict guards rejected the resulting error-recovery admission. Build-02 passed both modules, 8,282 jobs, with no warnings in the new modules. Final target and normal full-root invocation, frozen hashes and archived raw logs are bound in validation.json and the associated receipts. The no-build preflight is distinct from the normal full invocation.

Twenty-one strict guards cover the mathematical chain and controls. Preservation binds twelve predecessor/data/root/toolchain files to dependency 120fe955dbc9d5f239b7ddcaf9535d327f135714; Git scope inspection also checks that changes are confined to the owned new files. Independent source-bound review assesses the statements, non-vacuity, source use and failure controls. Scholarly self-tests passed6/6 and enrichment20/20. The existing CLI lookup help-format failure and successful unchanged-resolver API fallback remain separate retained evidence.

These are local incremental private-cache compilation and axiom-closure checks. They are not a new clean-environment replay, a physical calibration certificate, evidence of iid laboratory trials, hosted CI, combined integration or publication. The named integrator retains canonical sessions, root imports, generated stores and publication.
