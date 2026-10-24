# Validation and integration handoff

For every positive mass and every **real-valued** spatial Schwartz test, this
leaf proves local energy conservation for the actual Pauli–Jordan classical
solution constructed in the reviewed predecessor. Write `u = classicalSolution`
and `mu = 2*pi*m`. The definitions and resulting theorems are:

```text
e(t,x) = (u_t(t,x)^2 + norm(grad_x u(t,x))^2 + mu^2*u(t,x)^2)/2
J(t,x) = -u_t(t,x) * grad_x u(t,x)
e(t,x) >= 0
norm(J(t,x)) <= e(t,x)
partial_t e(t,x) + sum_i partial_i J_i(t,x) = 0.
```

All derivatives are derivatives of the actual jointly smooth field. The
joint Hessian is identified with ordinary time derivatives and the spatial
Laplacian by affine restriction. Symmetry of mixed derivatives follows from
that field's earned smoothness. Differentiating the actual energy and flux
then reduces conservation to the already proved Klein–Gordon equation with
mass `2*pi*m`. No PDE, conservation, or finite-propagation premise is supplied
by the caller. The ordinary time/spatial conservation theorem is explicitly
bridged from joint derivatives by the chain rule.

The compact bump from the predecessor has actual initial time derivative
`2*pi` at the origin. Its initial energy is strictly positive. An inline
mass-one instance also checks the norm-flux inequality.

## Scalar scope and ownership

The initial parent task mentioned complex Schwartz tests. Read-only inspection
showed that `SpatialSchwartz` and the existing `classicalSolution` are real.
The parent explicitly corrected that assumption and authorized the smallest
real-field energy leaf before source writing. Complexification was deferred;
no complex test is silently treated as real and no existing signature changed.

Author/task: Codex Pauli-Jordan worker /
`pauli-jordan-local-energy-2026-10-23`. Assigned session: **1014**.
Branch: `codex/pauli-jordan-local-energy-2026-10-23`.
Exact reviewed dependency/base: `f8c257231834a930f699f2344ab8ba0028fb9507`.
Registry dependency: `pauli-jordan-classical-solution-2026-10-23`.
Only this new source leaf and matching META directory changed. Every
predecessor source, existing theorem statement, and original axiom is preserved.
The actual positive Fourier sign, shell measure and mass normalization remain
those of the predecessor.

Final source SHA-256:
`02415a6985c143e92a93f09c3c8a7e2be382fe0279e6123c1e08e626045943b5`.
`validation.json` binds that source to the command, configuration/dependency
hashes, raw log, resulting olean, and private-cache reuse description.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper build | Exit 0; 8349 jobs; new leaf 13 s; Lean 4.30.0-rc1 | `validation.json`, `build-success.log` |
| Eight pure-kernel guards | Passed | Checked source |
| Three printed headline closures | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Four honesty detectors | Zero findings in this leaf | `honesty-checks.json` |
| Earlier iterations | Four failures, then a successful check with one style warning | `attempts.json`, `attempt-01.log` through `attempt-05.log` |
| Source and scope review | All predecessors and axioms preserved | Fixed base and Git diff |

The final leaf has no warnings. Six directory-wide unused-hypothesis findings
are preexisting, low-confidence, and elsewhere. One local elaboration option
normalizes inherited Laplacian instances; it does not change kernel checking
or the trust boundary. The private writable cache was reflinked from the
validated predecessor, with only this leaf compiled. All checks used two
threads and `LAKE_NO_EMIT=1`. Verbose logs remain at hashed local paths;
tracked diagnostics retain the relevant failures and actual axiom output.

## Integration and remaining work

Hold this fixed submission for the named integrator's next batch. After review,
the requested root import is
`import PhysProof.Physics.QFT.FreeField.PauliJordanLocalEnergy`, following
`PauliJordanClassicalSolution`. Combined validation, canonical reports,
lifecycle, main, and publication belong to the integrator.

This is targeted incremental evidence, not a full-project build, independent
kernel replay, integration receipt, or public readback. No original axiom is
retired. Actual localized energy estimates, finite propagation and the causal
support/Schwartz boundary argument remain open. `next-step.md` records a
read-only API audit for the next bounded localized-energy ingredient.
