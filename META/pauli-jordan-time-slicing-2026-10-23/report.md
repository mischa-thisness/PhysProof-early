# Actual Pauli–Jordan time-slicing bridge

Author: Codex Pauli-Jordan worker. Task/investigation:
`pauli-jordan-time-slicing-2026-10-23`; assigned session: **1014**.
Branch: `codex/pauli-jordan-time-slicing-2026-10-23`.
Exact reviewed dependency base: `54ab5693169c5868210f6b4f1359f63f7a483995`.
Registry dependency: `pauli-jordan-initial-data-2026-10-23`.
This dependency is necessary because it constructs the actual spatial kernel
being identified with the four-dimensional distribution. Its fixed source,
receipts, and unassigned historical session record remain unchanged.

Only `PhysProof/Physics/QFT/FreeField/PauliJordanTimeSlicing.lean` and this META
directory are claimed. The canonical integrator owns the aggregator, main,
canonical records, global lifecycle, and publication.

## Preflight and route review

Live seats and coordination were observed before writing. The main checkout
was in canonical startup for session 1014, with generated dirty records owned
by that lifecycle. The initial-data predecessor was submitted at its reviewed
exact commit; the earlier distribution and KG tasks were released after
integration. No live claim overlaps this new source or META path.

The path-specific proof manuals are the same unchanged manuals read during
the initial-data investigation: AGENTS, DIRECTIVES, AUTONOMY,
SESSION-CONTINUITY, PROTOCOLS, EFFORT-PROTOCOL, GOTCHAS, AUDIT-PROTOCOL,
WITNESS-DEPTH, COORDINATION, ARCHITECTURE, and YANG-MILLS-CONSTRUCTION.
The prior Physics inventory and locality/KG/initial-data attempt receipts were
reviewed. The locality axiom still has no matching sorry attempt-log record;
this task records its own attempts without modifying canonical history.

The parent reviewed and accepted the direct arbitrary-test route before this
claim. A fresh managed worktree was created at the exact dependency, with
its own writable `.lake` reflink copy from the validated initial-data cache.
Compiler work was initially held during canonical startup. The parent then
released one targeted slot with two Lean threads while the independent replay
continued; resource-slot decisions remained coordinated with the parent.

## Mathematical target

For every actual real spacetime Schwartz test `f` and positive mass `m`, prove

```text
distribution m hm f = ∫ t, timeKernel m hm t (spatialSlice f t).
```

The coordinate split is `massShellCoordinates.symm (t,x)`. The partial
spatial inverse Fourier transform is `Q(t,p)`. All phases retain the positive
`2π` exponent and all momentum integrals retain the actual shell density
`d³p/(2ω(p))`. No support/PDE premise or replacement field is introduced.

The main new estimate is

```text
(1+t²) p_(k,n)(F_t) ≤ p_(k,n)(F) + p_(k+2,n)(F),
```

for the product-coordinate Schwartz function `F`. Continuous linear mapping
into the actual mass-shell L¹ space then supplies
`∫ |Q(t,p)| dμ_m(p) ≤ C_F/(1+t²)`. Joint measurability follows from the
spatial Fourier integral. Since `1/(1+t²)` is integrable, joint absolute
integrability is established before the time/momentum Fubini step.
The separate fixed-momentum Fourier decomposition uses ordinary
four-dimensional Schwartz integrability and the volume-preserving coordinate
split. No raw three-variable integral lacking momentum decay is exchanged.

A tensor-only identity was considered, but extending it would require a
Schwartz-topology tensor-density theorem. The direct weighted slice estimate
avoids that extra obligation while retaining arbitrary tests.

## Scope boundary

This bridge identifies the two actual constructions. It does not establish
finite propagation, causal support, or the light-cone boundary/Schwartz-tail
approximation needed to retire locality. Existing theorem and axiom statements
are preserved. The final targeted check passed, with its exact source hashes and actual
printed axiom closures in `validation.json` and `build-success.log`. Four failed
iterations remain preserved in the attempt receipts. This worker result is
submitted separately from integration and publication.
