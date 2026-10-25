# Actual free scalar analytic gluing

The two new leaves earn an analytic continuation through the actual locality interval. The general lemma proves the missing one-variable gluing step by rectangle cancellation and Morera. Its free-field application joins the existing actual upper spectral coefficient and reversed lower spectral coefficient, whose boundary equality was proved from the actual net covariance and locality.

## Scope and ownership

Author: Codex GPT-6 analytic proof worker, `/root/physics_analytic`, assigned worker session 1015. Exact dependency base: `d2261a190c6d29a19b25af9e075931dc01698409`, the reviewed compact-local-mode and locality-boundary package. Sole ordinary worktree: `/home/mischa/projects/PhysProof-worktrees/free-scalar-analytic-gluing-2026-10-25`; branch and task match this directory name with the `codex/` branch prefix. Both new leaves and this META directory were claimed before writing. Coordinator approval explicitly covered this exact dependency and two-leaf construction. Observation found no conflicting claim, branch, or worktree. No managed creation request or duplicate was made for this task.

The generic Analysis leaf imports Mathlib and the strict kernel guard. The FreeField leaf imports it and the reviewed locality leaf. This preserves the Analysis-to-physics import direction. All 2254 previously tracked Lean sources and four build/configuration files remain unchanged.

## Mathematical content

`RealAxisGluing.lean` proves that a function continuous on an open complex domain and differentiable away from the real axis is differentiable everywhere on the domain. The real axis is uncountable: no off-countable exceptional-set theorem is used to erase it. Instead, each rectangle entirely within the domain is handled as follows. A rectangle lying on one side has differentiable open interior, so Mathlib's Cauchy--Goursat boundary integral vanishes. A rectangle crossing the real axis is split at height zero. Continuity supplies integrability of the vertical segments; their integrals concatenate, and the common horizontal edge cancels. Orientation reversal covers descending heights. Mathlib's conservative-plus-continuous Morera theorem then earns complex differentiability.

The piecewise function chooses the upper branch for nonnegative imaginary part. Closed-half-plane continuity and equality on the real interval give continuity on `collarDomain r = {z | Im z != 0 or |Re z| < r}`. The preceding theorem earns analyticity on this open cut-plane domain. The branches' analyticity alone is insufficient: the negative control joins the entire constants one and zero and proves failure of continuity at zero. The positive control joins the identity to itself, is nonconstant, and is bounded on the closed unit disk.

`FreeScalarAnalyticGluing.lean` applies this construction to actual bounded observables in the existing free scalar net, with the existing Poincare action and vacuum state. The real boundary is exactly the original vacuum-subtracted ordered coefficient. A geometric coordinate-time collar earns analyticity, and continuity now holds at every real point of that interval from all complex directions, rather than only from a half-plane.

For arbitrary actual global observables A and B, the explicit bound is

    |F(z)| <= max(C(A,B), C(B,A)) exp(-2 pi m |Im z|),

where `C(A,B)` is the product of the norms of the actual centered vectors `A.adjoint vacuum` and `B vacuum`. The positive mass fixes the normalization and sign. This also gives a finite uniform bound by the same maximum.

The concrete box pair uses the already earned real compact Schwartz mode and actual spatial translate by eight units. The locality interval has radius one. The existential application includes zero vacuum means, strictly positive self-variances, operator nonscalarity of both observables, their exact spatial-action relation, analyticity on the nonempty cut-plane collar, and a strictly positive finite exponential-bound constant. Both boxes are the predecessor's actual open bounded nonempty regions. Positive self-variances do not prove that their separated cross coefficient is nonzero; no such assertion is made.

## Validation and limits

The final targeted wrapper build is attempt 05: 8385 jobs, exit zero. The generic helper passed in attempt 04 and its unchanged private artifact was reused by attempt 05; source snapshots of both leaves are retained for the final attempt. Every new declaration has an active strict kernel guard, 27 in total. Eight complete printed closures contain only propext, Classical.choice, and Quot.sound. Both leaves have zero own warnings, errors, or PANIC diagnostics. Full raw output, including inherited warnings and the inherited Reconstruction admission, is preserved unchanged. Named exports do not depend on that admission.

All attempts, source hashes, raw-log hashes, dependency inputs, compiled artifacts, configuration pins, source-preservation baseline, and eight scoped heuristic scans are bound in validation.json. Scans are advisory evidence and do not replace the source review or strict guards. Private reflink cache files have distinct inodes from the exact reviewed predecessor; this is an incremental targeted build, not an independent clean or multi-kernel replay. Existing canonical session 1015 continuity is not recreated in this historical dependency checkout; the owned outcome capsule attributes this worker result.

No existing axiom is removed, original statement weakened, generic OS quotient work resumed, or uniform spacelike Haag--Kastler bound claimed. The predecessor's rational Lorentz counterexample remains relevant: invariant distance alone does not supply a coordinate-time collar of the same radius. Root owns combined integration, canonical lifecycle, deployment, and public readback. Submission and publication are distinct.
