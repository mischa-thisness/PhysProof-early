# Actual Wilson block dynamics and Dirichlet energy

Task `wilson-block-dynamics-2026-10-16`, authored by Codex GPT-6 as an unassigned worker.
Source commit: `96b260e44b3f029578bc8dda9bd5d7b3703f3bb5` (valid normal signature).
Branch: `codex/wilson-block-dynamics-2026-10-16`.
Base and reviewed dependency: `4f646059769e2f035f1bb4729152df32b18f257f`.
Dependency task: `wilson-block-operator-2026-10-16`.
The final evidence-only commit is pinned by the coordination registry on submission.

## Result and assumptions

`WilsonBlockDynamics.lean` constructs K as a finite sum of real weights times
actual Wilson `blockOperator` continuous linear maps. These maps act on the
real L2 space of `wilsonGibbs P β`, not an assumed transfer space. All results
allow every real β. Self-adjointness needs no positivity or normalization
assumption. Nonnegative weights give operator positivity. When their sum is
one, K fixes constants and preserves the Wilson mean; with both hypotheses,
K is a contraction with operator norm exactly one.

The generator is I-K. Its Dirichlet energy is

    energy(f) = inner(f, (I-K) f)
              = sum_i w_i * norm(f - P_i f)^2.

The residual identity assumes weights sum to one. For nonnegative normalized
weights, zero energy is equivalent to fixedness under every positive-weight
block, and to fixedness under K. No fixedness condition is imposed on a
zero-weight block. The generator is positive and self-adjoint. Subtracting
any constant leaves the energy unchanged, so it also applies after subtracting
the actual Wilson mean. Singleton mixtures recover a single block operator.

The energy is distinct from one-step squared-norm loss. The exact identity is

    norm(f)^2 - norm(K f)^2 = 2 * energy(f) - norm(f-K f)^2.

A concrete control uses weights 1/2, 1/2 on empty and whole blocks. Their
nonnegativity and normalization are proved. On the four-dimensional side-four
SU(2) torus, the existing nonzero mean-zero centered origin plaquette state f
satisfies K f = (1/2) f. This proves this actual mixture is not idempotent and
proves energy(f) differs from norm(f)^2 - norm(K f)^2. These controls hold for
every real β. The construction does not promote single-block projection
idempotence to arbitrary mixtures.

## Validation

Final source SHA-256:
`d862b337947d3f9d202818a71b68a2679510f468d4169b8a7414acd3200762b1`.
Imported predecessor source SHA-256:
`9eaac3be5ffff458d31476d28405e82cd3131d805ff006462a71eb18d1a1116e`.
Both are unchanged from the final successful build through the source commit.
The JSON receipt records their Git blobs, toolchain, manifest, every build log
hash and the exact source hash before each of six build attempts.

All builds used `scripts/lake-build.sh`, explicit worker/investigation identity
and `LAKE_NO_EMIT=1`. The new worktree started at the explicitly reviewed pushed
predecessor because it supplies the needed operator API. It has a private
writable CoW copy of that now-idle predecessor worktree's cache; no shared
writable `.lake` symlink was used. Builds were targeted to this new module.

Builds 01 and 02 retain core elaboration failures; 03 passes the initial core.
Build 04 retains the failed first non-idempotence proof after adding controls.
Build 05 passes with one unused-simp warning. Final build 06 passes 3479 jobs,
with no warning from this module. It checks all 27 new theorem axiom closures,
three explicit no-sorry checks, seven printed headline closures, and two
concrete examples. Only `propext`, `Classical.choice`, and `Quot.sound` occur in
these closures. There is no proof placeholder or added axiom in the source.
Normal Git hooks and signing ran; the source hook warned about global sorry
catalogue drift and restored that original file. No canonical store was edited.

This is local targeted elaboration and axiom-audit evidence. It is not a full
aggregate build, independent kernel replay, hosted CI, integration or publication.
No strict spectral gap, general strict contraction, mixing, continuum limit or
Yang-Mills mass-gap theorem is claimed. A variance theorem is not added; energy
invariance under subtracting constants is the proved centering counterpart.

## Integration

Owned paths are only the new source and this META directory. No existing type
signature was changed. Integrate the exact submitted operator predecessor
before or with this dependent branch. The designated integrator owns root-import
updates, canonical reports, full aggregate validation, registry disposition and
publication. Those steps remain separate from worker submission.
