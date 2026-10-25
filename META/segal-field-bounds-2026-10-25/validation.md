# Actual Segal-field particle-cutoff bounds

The completed creation and annihilation components now have explicit bounds
`sqrt(n+1) * norm(f)`. For an actual Fock vector whose sectors vanish for
`n >= N`, creation and annihilation each have norm at most
`sqrt(N) * norm(f) * norm(Psi)`. Their actual sum, the Segal field, is bounded
by twice that quantity on this cutoff. Its output vanishes for `n >= N+1`.
The `N=0` case is proved separately by showing the input is zero.

The zero-sector identity is extracted from the existing Fock CCR on the
single-sector embedding. The general diagonal norm identity extends from
the algebraic sector by completion induction. Adjointness transfers each
explicit creation estimate to annihilation; induction then earns the sharp
square-root dependence. Summable squared sector norms and the genuine
finite-particle branch formulas earn the final Fock estimates. No conditional
definition is replaced, and no boundedness on the entire Fock space is asserted.

For every nonzero f and every sector, the existing repeated-creation vector
DomainEscaper.esc f n is nonzero and attains the creation bound exactly. The
complex-scalar f=1 case supplies such a witness in every sector. Separate
vacuum controls give a nonzero vacuum and nonzero excitation of norm norm(f);
inline examples check f=1, f=i, and the zero cutoff.

## Source-bound validation

Author: Codex GPT-6 proof worker /root/triage_physics. Assigned session: 1015.
Task: segal-field-bounds-2026-10-25.
Branch: codex/segal-field-bounds-2026-10-25.
Managed worktree: /home/mischa/.codex/worktrees/segal-field-bounds/PhysProof.
Exact reviewed base: efd9936b3a6334ebefee86af5fc8753548d17bd8.
Registry dependency: free-scalar-cpt-witness-2026-10-25.
The parent explicitly approved this dependent continuation at the fixed CPT
submission. Only SegalFieldBounds.lean and this META directory are owned.

Source: PhysProof/Physics/QFT/FreeField/SegalFieldBounds.lean, 291 lines.
SHA-256: a1989d09b30830a6046dcc515886cd72a5a9e27108f2f26f8f662ee1750fdb97.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper | Exit 0, 8281 jobs, leaf 5.5 seconds | validation.json, build-success.log |
| Standard-only guards | All 18 passed | Checked source |
| Printed closures | All three exactly propext, Classical.choice, Quot.sound | build-success.log |
| Four honesty detectors | Zero findings in the owned leaf | honesty-checks.json |
| Attempts | Two failures retained, then two successful checks | attempts.json, compact diagnostics |

The first two attempts exposed elaboration details: completion coercions,
real-part conversion of a complex adjoint identity, composition reduction,
zero-norm rewrites and multiplication-power normalization. They did not change
the target statements. The third check proved the complete scope; the fourth
checked removal of one unnecessarySimpa style warning. No new-leaf warnings,
admissions, axioms or elaboration-limit changes remain.

The private writable .lake was reflinked from the validated fixed CPT witness
worktree. Existing dependencies replayed; only this leaf compiled. Raw verbose
logs and source snapshots remain locally in
/home/mischa/.codex/segal-field-bounds-attempts, with hashes recorded here.
This is a targeted incremental two-thread wrapper check with LAKE_NO_EMIT=1,
not a full-project build or independent kernel replay. Protected ScalarField,
HaagKastler and every predecessor are unchanged.

## Reflection and integration boundary

The useful change of belief was that the missing step was not sector
continuity: that was already available. It was quantitative control of the
constants as particle number grows. The public CCR, adjoint and completion
interfaces were enough to earn this control without reopening FockSpace.

In plain language, adding or removing a particle grows a state's size at most
like the square root of its particle ceiling. An explicit nonzero state hits
the creation ceiling exactly. Analogy fidelity: 95/100; the ceiling refers to
sector cutoff, not a measured particle count of a general state.

No existing axiom is retired. Analytic-vector summability, essential
self-adjointness, strong commutation, Weyl operators and local-net construction
remain separate obligations. The named integrator owns root imports, combined
builds, canonical records, main integration and publication. Requested import:

    import PhysProof.Physics.QFT.FreeField.SegalFieldBounds

