# Explicit four-dimensional M2 consumer

Owner: Codex strong-coupling-example proof worker. Investigation/task:
`m2-strong-coupling-example-2026-10-12`. Parent explicitly assigned session 943
before this work began. Only the new module and this metadata directory are owned.

The parent approved reviewed base `8fb3a5bb632cffe4dc3e4a1660ae5312b106cbbd`
because the example depends on the covariance, connection and gauge interfaces
already combined there. Normal history-preserving merges add exact submitted,
signature-verified nondegeneracy tip `6cad1ac393291bd444177f3e2cf6f6c101fd82e8`
and decay tip `39ad79b79c8bb533acbc2813890c1b0ccf2fb27a`. The resulting claimed
dependency base is `a1532e3e2e1ac74887e71f8f9e92c3aec03a9824`.

The managed worktree is `/home/mischa/.codex/worktrees/m2-strong-coupling-example/PhysProof`,
branch `codex/m2-strong-coupling-example`. Live seats, registry, source declarations,
proposal names and attempt history were inspected before the atomic claim. No
existing declaration or attempt matched the new target names. The two predecessor
tasks are registry dependencies. Source preparation is initially under a parent
compiler/cache hold; no build is claimed by this plan.

## Statements and proof route

- Derive `SeparatedAt ... 1` from the actual four-dimensional touching-set
  disjointness and Mathlib `SimpleGraph.edist_pos_of_ne`.
- Apply the actual four-dimensional geometric covariance estimate with full
  four-link supports, K=4, bounds MF=MG=1, cutoff 1, and beta=1/320. Then
  q=activationBound(2 beta) is in [0,1/80], and
  `48 q (20 q)/(1-20 q) <= 1/5` follows by positive-denominator algebra.
- Package the same actual SU(2) observables, support cardinalities, locality,
  continuity, gauge invariance, positive variances and covariance upper bound.
- State explicit uniform constants before quantifying rank and side length:
  C=3K/5, a=log 2, beta0=1/160, using the proved uniform family theorem.
- Preserve substantive controls: at beta zero the separated pair has zero
  covariance and positive individual variances; the same observable with itself
  has strictly positive covariance, so disjointness cannot be dropped.

Pinned Mathlib source search found `SimpleGraph.edist_pos_of_ne`,
`ProbabilityTheory.covariance_self` (AEMeasurable premise) and the existing scalar
order APIs. All imports remain within the constructive QFT layer. There is no
assumed degree, independent surrogate measure, positive singleton mass,
nonzero cross-covariance assertion, physical-distance conversion, continuum
limit, infinite-volume construction or mass-gap claim.

After source review and explicit compiler-slot clearance, seed a private cache,
use the targeted lake-build.sh wrapper, bind every attempt to its exact source,
retain failures, review the final source/log independently, and submit signed
owned changes. The integrator owns root imports, full build, lifecycle and
publication.
