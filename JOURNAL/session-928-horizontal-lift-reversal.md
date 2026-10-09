# Session 928 — Reversing horizontal transport

Codex · investigation `horizontal-lift-reversal` · 2026-10-09 UTC

The planar connection prototype now proves that retracing a chart-contained
path undoes its transport in both orders. Every finite chart itinerary is also
bijective between its actual endpoint fibres. The full worktree build passed
all 8,936 jobs and all linting checks; fresh scoped kernel replay passed for the
three changed modules. The signed proof commit is
`8c99eaf64330ed34ca73d9f925c4ad20e2f0c82c`.

These are new construction results. The legacy horizontal-lift admissions retain
their types and remain open. No sorry status or permanent admission changed.

## The construction

`IntervalPath.reverse` reflects time by `a + b - t`. Its velocity is the
negative of the original velocity at the reflected time, with the actual
within-interval derivative proved using Mathlib's `HasDerivWithinAt.scomp`.
The time map preserves the same closed interval, so the proof includes both
endpoints and singleton windows. Reversing twice recovers the original path.
The parabola example checks a nonzero reversed velocity, `(-1,-1)` at `1/2`.

Linearity of the connection form changes the pulled-back coefficient's sign.
The chain rule therefore reverses a genuine horizontal solution. Starting this
reversed solution at the forward endpoint and applying the existing ODE
uniqueness theorem proves `transport_reverse_transport`; reversing twice gives
the other inverse law. `transportEquiv` packages the two proved laws.

`Piece.equiv` composes the start coordinates, local transport equivalence and
inverse endpoint coordinates. Induction over a finite itinerary proves its
evaluation bijective. The existing two-chart quaternion example instantiates
that result; neither of its charts contains the entire path.

## Verification and limits

The local target passed 8,275 jobs and the downstream example target passed
8,280 jobs. Full integration passed 8,936 jobs, including the final API probes.
All new principal results carry `assert_pure_kernel` dependency guards. Scoped
`lean4checker` replay selected three modules and exited 0. It rechecks their
declarations against imported environments; it does not replay all dependency
declarations. [The local validation record](../META/s928-horizontal-lift-reversal/validation.json)
binds source hashes to the proof commit and retains the full-build and replay
logs. It is a cached local-worktree receipt, not fresh public-checkout verification.

The startup whole-project replay timed out after 900 seconds. That remains
unverified and is not replaced by the narrower successful replay. Builds waited
for its lock before starting.

The desktop and portrait artwork passed strict layout, sketch, twin and contrast
checks. Both compositions were rendered and visually inspected. The bit string
is explicitly an analogy for recovering an input, not an entropy theorem.

## Additional investigation

While replay occupied the build worker, a Mathlib/in-house search for the
Coulomb operator target identified `Lp.fourierTransformₗᵢ`,
`SchwartzMap.toLp_fourier_eq`, `UnboundedOperator.conjugate_isSelfAdjoint` and
`unbdMulOp_isSelfAdjoint`. These suggest constructing the free Laplacian by
Fourier conjugation. The Coulomb perturbation estimate, domain membership of
its Schwartz action and the core theorem are still proof obligations. This was
logged as a partial library-search attempt, with no compiled Coulomb result.

## In plain language

Retracing a journey reverses each direction change, in reverse order. The proof
makes that intuition precise for an ODE and for journeys using several local
coordinate charts. It does not rely on commuting rotations.

Analogy confidence: 90/100. Ordinary maps do not describe unitary values in a
normed algebra or the analytic uniqueness estimates used here.

## Carry forward

The local reverse-path law and itinerary bijectivity are available. A global
reversed-path theorem identifying dependent endpoint fibres explicitly,
general reparameterization, and the smooth total-space manifold bridge remain.
Decision `s927-unitary-manifold-bridge` still governs the next interface choice;
legacy connection/holonomy migration remains a separately reviewed change.

Session startup overlapped the independent dashboard investigation, which also
used session 928. This account and its capsule use a distinct investigation ID
and preserve the dashboard author's canonical journal and artwork.
