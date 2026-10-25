# Actual free-scalar vacuum spectral projection

The same joint momentum PVM proved to generate the public free-scalar translations now has its zero-energy projection identified exactly with the rank-one projection onto the normalized vacuum. Its projection on `[2πm,∞)` is exactly the identity minus that rank-one operator. Both equalities hold on the full completed Fock space for every strictly positive mass; no finite-particle restriction or spectral-gap hypothesis is supplied to them.

The zero-sector proof first computes the norm-one empty tensor and uses the algebraic scalar-multiple theorem. Continuity of the actual inner-product projection extends the identity to the Hilbert completion. The zero-energy shell indicator equals one in sector zero. In each positive sector, the actual shell dispersion puts energy at least `2πm>0`, so the zero-energy indicator vanishes. Isometric compression and the direct sum then give the full-space identity. The complement formula uses the already earned above-threshold sector actions directly.

Controls retain normalized Ω fixed, an actual real spacetime test with nonzero mass-shell restriction, and its nonzero finite-particle one-particle vector. That vector is killed by the zero-energy projection and fixed by the above-threshold projection. Consequently the zero-energy projection is neither zero nor identity. A unit-mass example instantiates the main equality.

## Validation and attempts

The targeted wrapper passed 8,371 jobs; the new module compiled in 13 seconds and the wrapper took 18.067 seconds. Nine `assert_pure_kernel` guards pass. Five complete `#print axioms` outputs contain exactly `propext`, `Classical.choice`, and `Quot.sound`. The source has no warnings, added axioms, admissions, debug traces or elaboration-option changes. Four final source scans find no owned issue; six existing low-confidence unused-hypothesis findings elsewhere remain visible in `scans.json`.

All seven source snapshots and raw logs are retained locally with hashes in `attempts.json`. Attempts 1–4 exposed elaboration issues from completion/Fock wrappers and over-eager simplification of the empty-tensor inner product. The successful solution formulates completion continuity over the concrete completion type, uses its genuine linear inclusion, and explicitly applies the pure-tensor inner-product identity before simplification. Attempt 5 exposed a type-alias mismatch in subtraction of continuous linear maps; attempt 6 exposed the same kind of rewrite matching issue at an applied map. The final proof uses the identical underlying Fock type and explicit congruence. No theorem premise or conclusion was weakened.

The private writable `.lake` was reflink-copied from the fixed, validated translation-spectrum worktree before compilation. The final check replayed existing dependency diagnostics and compiled only this new leaf. Historical paths in replayed logs are cached diagnostics, not current compiler paths. This is targeted incremental compilation and dependency-closure validation, not an independent kernel replay, full integration build or publication.

## Ownership and preservation

Author: Codex GPT-6 proof worker `/root/triage_physics`. Explicit coordinator-assigned worker session: 1015. Base: `d8fc4d264799adb4edfe3423dbb51bf328aa178e`, dependency `free-scalar-translation-spectrum-2026-10-25`, because the exact reviewed predecessor identifies the public translations with the actual joint PVM. Branch: `codex/free-scalar-vacuum-spectral-projection-2026-10-25`. Worktree: `/home/mischa/.codex/worktrees/free-scalar-vacuum-spectral-projection/PhysProof`.

Exactly one managed creation was requested. Operation `70ad0797-8cb0-4cd0-b8d8-6dd9bce41302` returned pending revision 1 and completed at revision 75 with no registration error. We waited for final paths, then created the branch and atomic exact leaf/META claim before writes. No fallback, duplicate checkout or cleanup was attempted. Seats and claims were inspected; the integrator retains canonical publication. Private two-thread builds used explicit worker identity/session and `LAKE_NO_EMIT=1`.

Every existing source, root import, original axiom and protected foreign path is unchanged. The result concerns the actual public PVM and representation already identified by the predecessor. It does not identify the private historical ScalarField representation, prove generic reconstruction, fixed-vector uniqueness, threshold sharpness, local Reeh–Schlieder, or spatial clustering. Paused generic Schwartz OS specifications are untouched.

## Reflection

The gap alone did not determine the vacuum projection: it left the size of the zero-energy subspace unresolved. The decisive extra input was the completed zero-particle geometry, proved rather than inferred from the word “vacuum.” Once that was explicit, the complementary spectral projection followed by the same direct sector computation.

In plain language, the energy filter now demonstrably keeps exactly the single vacuum channel and removes every particle channel; the complementary filter does the reverse. Confidence: 95/100. The analogy omits complex superpositions and continuous momentum inside each particle sector; the proof includes both.
