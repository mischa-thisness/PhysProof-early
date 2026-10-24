# Validation and integration handoff

For the actual real Pauli–Jordan field, any positive mass, any real spatial
Schwartz test, and any smooth compactly supported real spacetime weight phi,
the new leaf proves the actual identity

```text
E_phi(t) = integral_x phi(t,x)*e(t,x)
E_phi'(t) = integral_x (phi_t(t,x)*e(t,x) + sum_i phi_i(t,x)*J_i(t,x)).
```

Here e and J are exactly the predecessor's energy and flux; phi_t and phi_i are
actual joint directional derivatives. Both `HasDerivAt` and ordinary `deriv`
forms are supplied. The only auxiliary hypotheses concern smoothness and
compact support of the chosen weight. The solution's smoothness and local
conservation are earned from the existing construction. There is no premise
of global finite unweighted energy, a PDE, or energy conservation.

## Convergence before integral operations

Every time slice of a continuous compact spacetime function is integrable:
its support is contained in the compact spatial projection of the spacetime
support. A continuous compact function also has a global norm bound C. The
indicator of that compact spatial projection times C is therefore an actual
integrable majorant, uniform in time. Applying this to the time derivative
of the compact product phi*e gives a common compact spatial majorant on every
local time interval, in fact uniformly for all times. Smoothness gives the
actual pointwise derivative and required measurability. The dominated
parametric-integral theorem is applied only after these facts are established.

For each spatial coordinate, the three integration-by-parts products are
proved integrable individually: derivative(phi)*J, phi*derivative(J), and
phi*J. The derivative of a compact smooth weight is compactly supported;
the actual flux and its derivative are smooth. Spatial slice derivatives are
explicitly identified with joint coordinate derivatives. Only then does the
whole-space integration-by-parts theorem move the flux derivative to phi.
All finite-sum and subtraction integral rewrites have integrability proofs.

An actual compact real Schwartz test and a nonnegative smooth compact weight
with phi(0)=1 give **strictly positive initial localized energy**. The weight
comes from the finite-dimensional smooth compact bump construction. The
predecessor's positive-energy witness supplies the nonzero field value, and
continuity plus positivity of Lebesgue measure on open sets make the integral
strictly positive. No global compact-time monotonicity assumption is used.

## Ownership and evidence

Author/task: Codex Pauli-Jordan worker /
`pauli-jordan-localized-energy-2026-10-23`. Assigned session: **1014**.
Branch: `codex/pauli-jordan-localized-energy-2026-10-23`.
Exact reviewed dependency/base: `03f70888abf5c881c3c94108a11ddd549e09954f`.
Registry dependency: `pauli-jordan-local-energy-2026-10-23`.
Only this new source leaf and matching META directory changed. All predecessor
sources, original statements, physical conventions and original axioms remain
unchanged. Scalar scope is explicitly real, matching the existing field.

Final source SHA-256:
`174689bb9499868e67b2251f2f965597cdf160e717fdca82b1f9cfa8d84606c7`.
`validation.json` binds the source to the command, configuration/dependency
hashes, raw log, resulting olean and private-cache reuse description.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper build | Exit 0; 8350 jobs; new leaf 22 s; Lean 4.30.0-rc1 | `validation.json`, `build-success.log` |
| Eight pure-kernel guards | Passed | Checked source |
| Three printed closures | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Four honesty detectors | Zero findings in this leaf | `honesty-checks.json` |
| Earlier iterations | Two failed checks retained | `attempts.json`, `attempt-01.log`, `attempt-02.log` |
| Source and scope review | All predecessors and axioms preserved | Fixed base and Git diff |

The new leaf has no warnings. Six directory-wide unused-hypothesis findings
are preexisting, low-confidence and elsewhere. Private writable caches were
reflinked from the validated predecessor; only this leaf compiled. All checks
used two threads and `LAKE_NO_EMIT=1`. Verbose raw logs remain at hashed local
paths; tracked diagnostics retain relevant failures and actual axiom output.

## Integration and remaining work

Hold the fixed submission for the named integrator's next batch. After review,
the requested root import is
`import PhysProof.Physics.QFT.FreeField.PauliJordanLocalizedEnergy`, following
`PauliJordanLocalEnergy`. Combined validation, canonical reports, lifecycle,
main and publication belong to the integrator.

This is targeted incremental evidence, not a full-project build, independent
kernel replay, integration receipt or public readback. No original axiom is
retired. A genuine shrinking-cone weight, interval energy monotonicity and the
finite-propagation argument remain successor work. The pointwise classical
field and the arbitrary-Schwartz weighted identity may allow this route without
first asserting a closed-support separation theorem; that inference still
requires the actual finite-propagation and time-slicing proofs.
