# Validation and integration handoff

The new leaf constructs a jointly smooth classical field from the actual
Pauli–Jordan time kernel and identifies it with reflected translation:

```text
h_x(y) = h(x-y)
u_h(t,x) = D_t(h_x).
```

For every positive mass and every real spatial Schwartz test it proves
joint `ContDiff ℝ ∞`, zero displacement at time zero, initial velocity
`2π h(x)`, and the ordinary pointwise equation

```text
∂t² u_h(t,x) − Δx u_h(t,x) + (2πm)² u_h(t,x) = 0.
```

No classical solution, PDE, support, or finite-propagation premise is assumed.
The reflection is explicit; its two signs cancel for the spatial Laplacian.
The phase remains positive `2π`, and the measure remains the original density
`d³p/(2ωp)`, pushed forward by `p ↦ (ω(p),p)` only to apply the general Fourier API.

Convergence is proved before applying Fourier regularity. The amplitude on
parameter space is `q ↦ (fourierInv h)(-q.2)`; it is not asserted to be a
four-dimensional Schwartz function. The product norm on the shell equals
`ω(p)` exactly. Every norm-weighted moment therefore follows from the actual
Schwartz multiplier `ω(p)^n` and the existing mass-shell measure's integrability.
The zero moment explicitly proves amplitude integrability. Mathlib's
`contDiff_fourierIntegral` and `iteratedFDeriv_fourierIntegral` then give joint
smoothness and coordinate second derivatives. The multilinear Fourier integral
is explicitly integrable before evaluating the derivative on coordinates.
The time derivative uses the predecessor's actual evolution and the proved
commutation of the spatial generator with reflected translation.

A concrete smooth compact bump with value one at the origin gives time
derivative `2π` there. Thus the construction has a nonzero initial-velocity
instance independently of the homogeneous equation.

Author/task: Codex Pauli-Jordan worker /
`pauli-jordan-classical-solution-2026-10-23`. Assigned session: **1014**.
Branch: `codex/pauli-jordan-classical-solution-2026-10-23`.
Exact reviewed dependency/base: `8f69c207178541394bc60b98ba3f64e620066156`.
Registry dependency: `pauli-jordan-time-evolution-2026-10-23`.
Only this new source leaf and META directory changed. All predecessor sources,
existing theorem signatures, physical conventions, and axioms are unchanged.

Final source SHA-256:
`90f12f74861aed31b7638d9c928d2bddd8f8a6a514f2740bbd59ad3346b94173`.
`validation.json` binds the source to the command, configuration/dependency
hashes, raw log, resulting olean, and honest private-cache reuse description.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper build | Exit 0; 8348 jobs; new leaf 12 s; Lean 4.30.0-rc1 | `validation.json`, `build-success.log` |
| Twelve pure-kernel guards | Passed | Checked source |
| Three printed headline closures | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Four honesty detectors | Zero findings in this leaf | `honesty-checks.json` |
| Earlier iterations | Five failures and one narrower successful checkpoint | `attempts.json`, `attempt-01.log` through `attempt-06.log` |
| Source and scope review | Every predecessor source and axiom preserved | Fixed base and Git diff |

No warnings occur in the new leaf; existing dependency warnings replayed
unchanged. The six directory-wide unused-hypothesis findings occur elsewhere.
Two local elaboration-transparency options resolve real scalar-action and
Laplacian instance normalization; they do not alter kernel checking or trust.
The result is smooth (`∞`), not analytic (`⊤` in the current `WithTop ℕ∞` API).
The private writable cache was reflinked from the validated predecessor; only
this leaf compiled. Builds used `LEAN_NUM_THREADS=2` and `LAKE_NO_EMIT=1`.
Verbose raw logs remain at hashed local paths; tracked diagnostics are compact.

## Integration request

Review the fixed submitted SHA, then add
`import PhysProof.Physics.QFT.FreeField.PauliJordanClassicalSolution` to the
integrator-owned root after `PauliJordanTimeEvolution`. The named integrator
owns combined validation, reports, lifecycle, main, and publication.

This receipt is targeted incremental evidence, not a full-project build,
independent exact-commit kernel replay, integration receipt, or public readback.
No original axiom is retired. The remaining locality route needs a speed-one
finite-propagation/causal-support proof and the precise light-cone boundary and
noncompact Schwartz-test argument. A useful next bounded ingredient is the
actual field's local energy conservation and flux bound; no such result is
assumed or claimed by this submission.
