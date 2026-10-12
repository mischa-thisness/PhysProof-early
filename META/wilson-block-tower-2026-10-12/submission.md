# Nested actual Wilson block averages

Task: `wilson-block-tower-2026-10-12`.
Owner: Codex block-tower proof worker.
Branch: `codex/wilson-block-tower`.

For finite link blocks `B ⊆ C`, the actual normalized Wilson block operator
now satisfies both tower identities. Writing `K_B F = heatBath P B β F`
and `μ = wilsonGibbs P β`, the proved statements are:

- `outsideSigma C ≤ outsideSigma B`, from the actual retained-coordinate
  projections, rather than an assumed information-order field.
- `K_B (K_C F) U = K_C F U` at every configuration. This follows from actual
  constancy along each smaller-block fiber and its probability normalization.
- `K_C (K_B F) =ᵐ[μ] K_C F` for bounded measurable real observables. This
  consumes the previously proved identification with Mathlib conditional
  expectation and the genuine sigma inclusion.
- `Var(K_B F) = Var(K_C F) + integral ((K_B F - K_C F)^2)`, with the
  squared residual separately proved integrable under the actual Wilson law.
- `Var(K_C F) ≤ Var(K_B F)`, with equality exactly when the two averages
  agree μ-almost everywhere.

The variance and a.e. tower results retain every real beta, arbitrary finite
action family, arbitrary finite link type, actual SU(N) configurations,
measurable F, nonnegative bound M and the pointwise bound `|F U| ≤ M`.
The pointwise first tower is valid for any real function, as is the preceding
same-block idempotence; the bounded measurable consumer has genuine
integrability and does not rely on Bochner's nonintegrable default.

Controls instantiate equal blocks, the empty smaller block and the whole
larger block. Two strict inclusions give different actual outcomes under the
full four-dimensional side-four Wilson action. Empty-to-displaced-block
averaging retains the origin plaquette's positive variance, at every real
beta. Displaced-block-to-whole-lattice averaging strictly loses that variance,
since the whole-block mean is constant. The smaller displaced block is proved
nonempty and proper in the inherited construction. These controls rule out
both universal strict contraction and equality of every pair of nested levels.

An actual open-path observable at beta 1/320 has positive Wilson variance.
It witnesses failure of the asserted reverse tower when B is the whole
lattice and C is empty. Thus the nesting hypothesis is material. This does
not assert arbitrary-block noncommutation: nested averages have the proved
two-order identities in their stated pointwise/a.e. senses.

The statements concern averaged observables. Random stationary sample
updates preserve the equilibrium law; no sample-variance reduction is
claimed. The module does not assert kernel-valued a.e. equality, a uniform
strict factor, mixing, convergence, spectral gap, continuum or infinite-volume
results. A family of a.e. observable identities has not been promoted to a
common-null-set equality of kernels.

The explicitly approved reviewed predecessor is
`8ce6eb6462b66543fe14f3b815257672a3f7c9c8`, the fixed kernel submission.
Registry dependency: `wilson-block-kernel-2026-10-12`. It supplies the actual
block, conditional-expectation and L2 proofs. Only the new source module and
this META folder were authored; existing statements, root imports, journals,
roads and canonical lifecycle state were preserved. The integrator should add:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonBlockTower
```

Signed source commit: `9659f93fd775c495d2aec55549064735253a40e0`.
Source SHA256:
`81d4095929f70bce4de404b7205d14761c8edc6d46a332c575fe765d5571a633`.
The final source is byte-identical to the signed source blob and final
compilation snapshot. Normal hooks and signing passed. The catalogue hook
warned without modifying .sorry-db; canonical regeneration stays with the
integrator. The author is mischa <github+mischa@thisness.us>.

All task actions and both build attempts are explicitly assigned session
947. Both command records set `PHYSPROOF_SESSION_ID=947`, leave `SESSION_ID`
unset, and set `LAKE_NO_EMIT=1`. The live canonical session was also observed
as 947 immediately before each pass, as a scheduler check rather than the
source of authorization. Parent first authorized private cache copying,
then released the compiler after its replay CLEAN713 and canonical block
full build9031. The private reflink cache came from the stable submitted
kernel tree; toolchain, manifest, Lake configuration and wrapper matched.

Validation command:

```sh
bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonBlockTower
```

Attempt 01 exited 1. The core sigma, towers and variance budget elaborated;
two endpoint proof bodies required explicit functional rewrites. Whole-block
simplification under function equality hit the heartbeat limit, and empty
rewriting under a.e. equality made no progress. Explicit a.e. transitivity and
pointwise rewriting repaired those proofs. No statement changed and no
heartbeat or recursion limit was increased.

Attempt 02 exited 0: 3387 jobs, actual new module 1.6 seconds, no own warnings
or errors. Six no-sorry and fourteen pure-kernel guards pass. Three printed
axiom closures use only propext, Classical.choice and Quot.sound. Both exact
snapshots, commands, environments, targets, exits, complete logs and console
outputs are hash-bound in validation.json. Complete lossless gzip copies are
committed; redundant raw copies are retained in private Git administration.

Final raw log SHA256:
`587aba773e43d4a28a5e03d9e528a6e1516a5adc21b989a29c5ef3edea6699c0`.
Final gzip log SHA256:
`9fac1a20fcb3c162c4afaf9147fb9d0fc2ab93e6738ec3982ccd4e37c7077dd2`.

Two independent source-only reviews passed. The final source and raw-attempt
review by Codex /root/startup_review also passed; the final metadata
cross-reference review follows. The compiler/cache slot was released after
the successful target. Full integration and publication remain separate
integrator stages. No further writing unit will start while the existing
publication queue catches up.

Reflection: increasing the block removes information, so the sigma order
runs opposite the block order. Stating that order through actual coordinate
projections makes the tower direction checkable. The exact squared-residual
budget then distinguishes preserved fluctuations from fluctuations removed
by averaging, with actual full-action examples of both possibilities.

Final review followup: Codex /root/startup_review completed the full source,
evidence and submission audit with PASS. All 40 cross-reference checks and
the expected signature verified; no mathematical, statement, receipt or prose
blocker remains. Reviewer performed no edits, compiler or cache operations.
