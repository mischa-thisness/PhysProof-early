# Validation and integration handoff

This leaf constructs an actual nonnegative smooth compact spacetime weight and
proves that the actual Pauli–Jordan energy localized by it is nonincreasing on
`[0,T]`. For `T >= 0`, `epsilon > 0` and center `x0`, write psi for
`Real.smoothTransition`. The construction is explicit:

```text
beta_T(t) = psi(t+2) * psi(T+2-t)
q(t,x) = (T-t+epsilon)^2 - norm(x-x0)^2
phi(t,x) = beta_T(t) * psi(q(t,x)).
```

The temporal cutoff is nonnegative and compactly supported, and equals one on
an open neighborhood of every point in `[0,T]`. The full weight is smooth and
has support in the compact rectangle
`[-2,T+2] x closedBall(x0,T+epsilon+2)`. Its initial spatial topological support
is contained in `closedBall(x0,T+epsilon)`. The weight is strictly positive at
the cone tip `(T,x0)` and at the initial center.

## Actual derivative and energy estimates

The proof computes the actual joint directional derivative of q and uses the
cutoff's local equality to one to remove its derivative on `[0,T]`. On that
interval, with `r = T-t+epsilon`,

```text
phi_t = -2*r*psi'(q)
grad_x phi = (-2*psi'(q)) * (x-x0)
phi_t + norm(grad_x phi) <= 0.
```

The boundary is handled explicitly: for every `q <= 0`, including zero,
`psi'(q)=0`, proved by Fermat's theorem at the actual global minimum of psi.
For `q > 0`, the quadratic argument bounds `norm(x-x0)` by r, and the actual
transition derivative is nonnegative by monotonicity. Thus no support-edge
case is dropped.

Cauchy–Schwarz and the predecessor's actual norm-flux bound yield
`localizedEnergyRate <= (phi_t + norm(grad phi))*e`. The previously earned
compact-weight integral identity gives a nonpositive ordinary derivative of
the localized energy on `[0,T]`. Its actual differentiability supplies the
continuity hypotheses of the interval mean-value theorem, proving
`coneLocalizedEnergy_antitoneOn`. There is no supplied conservation, PDE,
weight-existence or monotonicity premise and no unweighted total-energy
finiteness assumption. No assertion is made about monotonicity outside `[0,T]`.

A compact real spatial Schwartz test has strictly positive initial localized
energy for this very cone weight, for every allowed T and epsilon (center zero).
This uses the predecessor's actual positive-energy bump, the actual positive
initial-center weight and continuity of their product. An inline `T=epsilon=1`
example also checks positive weight at the tip.

## Ownership and evidence

Author/task: Codex Pauli-Jordan worker / `pauli-jordan-cone-weight-2026-10-23`.
Assigned session: **1014**.
Branch: `codex/pauli-jordan-cone-weight-2026-10-23`.
Exact reviewed dependency/base: `7b292e7f21adc73441b90dc7ae5661c14ac0e7c0`.
Registry dependency: `pauli-jordan-localized-energy-2026-10-23`.
Only this new source leaf and matching META directory changed. All predecessor
sources, original statements, axioms, Fourier conventions and mass
normalization remain unchanged. Scalar scope remains the existing real field.

Final source SHA-256:
`2c8a9dd2eb989177ef2335fc90edc11e564dcbbd737421caaa1b957bdcd385c9`.
`validation.json` binds the source to the command, configuration/dependency
hashes, raw log, resulting olean and private-cache reuse description.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper build | Exit 0; 8351 jobs; new leaf 7.8 s; Lean 4.30.0-rc1 | `validation.json`, `build-success.log` |
| Eleven pure-kernel guards | Passed | Checked source |
| Three printed closures | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Four honesty detectors | Zero findings in this leaf on final scan | `honesty-checks.json` |
| Earlier iterations | Three failures and a successful style checkpoint retained | `attempts.json`, `attempt-01.log` through `attempt-04.log` |
| Source and scope review | All predecessors and original statements preserved | Fixed base and Git diff |

The final new leaf has no warnings. The six remaining directory-wide unused-
hypothesis findings are elsewhere. Earlier low-confidence findings in this
leaf missed arithmetic tactic context use; the final proof names those inputs
explicitly, preserving every statement. Three local elaboration options
normalize inherited scalar/inner-product instances without changing kernel
checking. The private writable cache was reflinked from the validated
predecessor; only this leaf compiled. Checks used two threads and
`LAKE_NO_EMIT=1`. Verbose logs remain at hashed local paths.

## Integration and remaining work

Hold the fixed submission for the next reviewed batch. The requested root
import is `import PhysProof.Physics.QFT.FreeField.PauliJordanConeWeight`, after
`PauliJordanLocalizedEnergy`. Combined validation, canonical reports, lifecycle,
main and publication belong to the named integrator.

This is targeted incremental evidence, not a full-project build, independent
kernel replay, integration receipt or public readback. No original axiom is
retired. Computing zero initial localized energy from the actual initial data,
then deriving pointwise vanishing at the cone tip, remains successor work.
The closed-cone boundary, negative times and final time-slicing/correlation
application also remain open. See `next-step.md` for the bounded continuation.
