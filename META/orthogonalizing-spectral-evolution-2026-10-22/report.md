# Positive-energy spectral evolution construction

Source checkpoint `524c825f5568cb518372d772aa4509da0cacd816` was signed and pushed for dependent proof work. Final documentation-only correction changes “vacuum overlap” to “survival overlap” for the normalized spectral state, preserving every executable token.

The independent support module constructs a genuine strongly continuous unitary group on complex L² for arbitrary real spectral probability measures. It introduces no project axioms or sorry admissions. It supplies the actual-model interpretation and sharp witness needed by the separate Margolus–Levitin retirement; this leaf alone does not remove an old axiom.

## Scope and ownership

- Base: `17f197c73417a9710c358e8d4728b5e81f939bfa`.
- Branch: `codex/orthogonalizing-spectral-evolution-2026-10-22`.
- Exact claims: `PhysProof/Analysis/OrthogonalizingSpectralEvolution.lean` and this META directory.
- Unassigned investigation; session environment unset and `LAKE_NO_EMIT=1` for builds. No lifecycle, canonical reports, Validation edits, integration or deployment.
- Private writable COW `.lake` copied from the completed `axiom-main-release` worktree, then normal setup-worktree script. This is local targeted build evidence, not an independent clean kernel replay.

## Model and statement strength

`Witness hbar E τ` is existence of a probability measure μ on real energy, nonnegative almost everywhere, with finite first moment E and zero characteristic amplitude at τ. No energy-time inequality is in the definition. Continuous and unbounded spectra are admitted. The finite first moment is sufficient; the stronger second moment required for membership in the energy multiplication operator domain is not imposed.

The constructed constant L² state has norm one. Multiplication by exp(-i t ε / hbar) is a bounded complex-linear surjective isometry at every time, satisfies the group law and is strongly continuous. The Hilbert inner product equals the spectral amplitude and its spectral quadratic-form expectation equals the mean energy. The real and imaginary overlap equations give the exact cosine and sine integral vanishing interfaces.

The measure with equal mass at 0 and 2E produces a witness at τ = π hbar/(2E) for every positive E and hbar. The actual normalized L² state moves to an orthogonal state at this positive time; its energy-time action equals π hbar/2. Zero-time orthogonalization is disproved from the actual model independently of any speed bound.

No claim is made here to reconstruct an arbitrary preexisting self-adjoint operator from its spectral measure, or to prove a spectral theorem for all Hilbert spaces. The supplied canonical spectral realization is explicit and suffices for the intended existential energy-time premise.

## Validation

`bash scripts/lake-build.sh PhysProof.Analysis.OrthogonalizingSpectralEvolution` passed in build07: 2673 jobs, exit 0, 893 exact source/configuration inputs unchanged throughout. Final source SHA256: `33b0710b94fe09c869c96fbf70debcaeaa1ba27fdbe2c3916be892d0e73ccb08`; full log SHA256: `7b02611da5108db941e00b3d5ee05096d66783dcbe526ea792edef8b616180aa`.

All 12 strict `assert_pure_kernel` checks passed. Printed closures of the unitary construction, sharp witness and state movement contain only `propext`, `Classical.choice`, and `Quot.sound`. There are no owned-source warnings. Imported ContinuousMultiplicationOnL2 style warnings are replayed and preserved in logs.

All four scoped honesty scans have zero findings: conditional form, vacuous exfalso, axiom discharge and unused hypotheses. They operated only on an exact copy of the owned source, with output beneath this META directory, without regenerating canonical reports. Failed build01/build02 logs and earlier successful iteration evidence are retained. The separate independent whole-source review is recorded in `independent-review.md`.

The dependency closure is independent of MathLibDebt, so the latter can import this module without a cycle. Parent owns the actual predicate interpretation, bound theorem, dimensionful SI identity, consumer guards and full integration checks. Submission is not integration or publication.
