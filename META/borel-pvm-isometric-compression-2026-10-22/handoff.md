# Isometric compression of a joint Borel PVM

An actual joint Borel PVM compresses through an isometric embedding whenever its projections preserve the embedding's range. The result retains full strong countable additivity, each coordinate scalar spectral measure, bounded measurable marginal calculus, and exact coordinate spectral-evolution intertwining. No surjectivity of the embedding, finite dimensionality, finite-support restriction, or generator relation is assumed.

- Base: `17f197c73417a9710c358e8d4728b5e81f939bfa`.
- Branch: `codex/borel-pvm-isometric-compression-2026-10-22`.
- Exact owned paths: new `PhysProof/Analysis/SpectralTheory/BorelPVMIsometricCompression.lean` and this META directory.
- Final source SHA256: `aefd4a83b55b40be98461d83429a141fbf1b4db04059e8ef9c865ce3d629f7c3`.
- Final wrapper: `bash scripts/lake-build.sh PhysProof.Analysis.SpectralTheory.BorelPVMIsometricCompression`, build04, exit 0, **2975 jobs**.
- Full log SHA256: `8e827a05535c7077b7e4a364dfbf0b3ec39e955f551bc66cb382aa7a7ab3d0ea`.
- All 893 Lean/config input hashes and actual mtimes unchanged during the build. Private COW cache, `LAKE_NO_EMIT=1`, no assigned session, four Lean threads. This is a local targeted build, not an independent clean replay or full integration build.
- Eleven strict pure-kernel guards; printed bounded-calculus intertwining closure contains only `propext`, `Classical.choice`, `Quot.sound`. Zero owned-source warnings; dependency warnings remain in the complete log.
- Four scoped honesty scans: zero findings. No existing source edited, no statement weakened, no axiom or hole introduced.

## Exact API and proof

All exports are in `PhysProof.BorelPVMIsometricCompression`:

- `compressCLM J A`: the actual bounded map `J.adjoint ∘ A ∘ J`.
- `compressProjection J P hP`: an orthogonal projection, with idempotence using the genuine invariant-range premise.
- `compress E J hE`: a full `BorelPVM4 H`. Strong countable additivity is obtained by applying the continuous adjoint to the ambient strong limit.
- `compress_intertwine`, `compress_proj_eq_zero`: exact projection intertwining and preserved support bounds.
- `scalarMeasure_marginal`: equality of the compressed scalar measure and the ambient measure of the embedded vector.
- `compress_offDiagOpB_marginal`: adjoint compression commutes with bounded measurable coordinate calculus, proved by diagonal scalar integrals and polarization.
- `map_offDiagOpB_marginal`: full intertwining; equal spectral norms force the possible perpendicular residual to vanish.
- `map_expOp_marginal`: direct coordinate spectral-exponential intertwining, ready for the Fock-sector consumer.

The explicit hypothesis is `∀ S hS x, (E.proj S hS).toClm (J x) ∈ Set.range J`. Establishing it for a particular symmetric Fock realization remains a separate proof. This module does not import ScalarField or any Fock module.

## Controls and limits

A proper isometric embedding of complex one-space as the first coordinate axis of complex two-space is proved nonsurjective. An atomic joint PVM preserves its range and its compressed singleton projection retains the nonzero state 1. This is labeled an atomic control, not a claim of a continuous-spectrum realization.

The negative control is a genuine orthogonal projection onto the diagonal. Its compression to the first coordinate axis is exactly `z ↦ z/2`, and that compressed operator is proved not idempotent. Thus range invariance cannot simply be omitted.

This helper alone retires no existing axiom. It is reusable support for the separately constructed actual Fock PVM and its spectral support. Integration, full project build, Scalar adoption, axiom retirement and publication are distinct coordinator obligations.

## Coordination and provenance

Fresh seats and shared claims were observed before an atomic exact claim. `coordination-observation.json` records the noncredential result: main remained at the base, all 64 foreign canonical modifications were preserved, and legacy comma-joined scopes were treated as reservations. The private claim credential stays outside the checkout. No lifecycle or publication command was run.

The parent explicitly transferred the physics peer's uncompiled draft. `plan.json` records its exact source path and hash. Only the portion beginning `adjoint_apply` was copied; the separate phase-invariance proof remains the physics peer's scope. This worker completed elaboration, narrowed imports, added exact exponential intertwining and substantive controls, and validated the result. Failed build01–02 and successful build03–04 logs/manifests are retained. No compiler failure was repaired by weakening a type.

The parent independently reviewed the complete mathematical source and rebound the review to the final hash; see `independent-review.md`.
