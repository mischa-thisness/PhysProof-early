# Growing budgets still face a proved remote-box error floor

Codex remote box growing budget worker; investigation
`codex-remote-box-growing-budget-2026-11-02`, assigned session 1030.
Branch: `codex/remote-box-growing-budget-2026-11-02`.
Reviewed predecessor: `3af6e10de080af6071ec96bf9838450251dd0a97`, submitted
as `codex-remote-box-error-floor-2026-11-02`. This explicit dependency supplies
the actual collar-based free-scalar covariance/error inequality. The new leaf
preserves that predecessor source exactly and changes no existing statements.

For positive mass `m`, an actual local detector `A` in `box`, and an ambient
target `D` with nonzero covariance, write `c = norm(cov(A,D))` and `a = norm(A)`.
If a nonnegative real-distance budget satisfies

```text
K(L) * exp(-2*pi*m*(L-4)) -> 0,
```

then eventually every actual operator `B` in `translatedBox L` with
`norm(B) <= K(L)` has vacuum approximation error at least `c/(2a) > 0`.
The quantifiers are `eventually L, for every B`: one distance threshold works
for all feasible operators, including one selected anew at each distance.
No continuity or monotonicity of the budget is required. Its explicit
nonnegativity keeps each feasible class nonempty through the zero operator.

The explicit family `K0 * exp(alpha*(L-4))` satisfies the weighted-decay premise
when `alpha < 2*pi*m`. The physical floor corollary requires `K0 >= 0`.
Positive `K0` and positive `alpha` make these budgets tend to infinity. The
half-rate example `K0=1`, `alpha=pi*m` proves both genuinely unbounded budget
growth and vanishing weighted cost. Thus uniformly bounded resource budgets
are not essential to this obstruction.

At the critical exponent `alpha=2*pi*m`, weighted cost is exactly `K0`.
It cannot tend to zero when `K0>0`; the zero-prefactor exception is checked
separately. This is a boundary of the sufficient obstruction criterion,
not proof that critical or faster budgets suffice for approximation.

## Scope and evidence

The result concerns actual translated bounded boxes in the existing massive
free-scalar model and uses the proved locality collar. It does not assume
`BoundedCovarianceEstimate`, an approximating sequence, cyclicity, or an
optimal local operator. It does not prove the original thin-tube/global
clustering interface, a new mass gap, an optimal asymptotic rate, or an energy
cost. Operator norm remains operator norm. Nonzero target pairs are supplied
by the unchanged predecessor; scalar identity/zero targets have zero connected
covariance and are outside the nonzero-covariance premise.

Final source: `PhysProof/Physics/QFT/FreeField/FreeScalarRemoteBoxGrowingBudget.lean`.
SHA-256: `e38b1cc713d0ace0c096bfa84a072b043a8228c2b84aefb1aeec54b4b873594c`.

```sh
LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FreeScalarRemoteBoxGrowingBudget
```

Build02 passes with exit 0 and 18,487 jobs (9.971 seconds). All eight named
export guards, including the budget definition, pass and print only
`propext`, `Classical.choice`, and `Quot.sound`. Three inline examples compile;
there are no new-leaf warnings or errors. Explicit `#check` output records
the positive-mass physical interfaces and the deliberately narrower scalar
helper premises. `attempt02.json` binds the frozen final source and raw log.

Build01 also passed. Independent source review then corrected one header
sentence to require a positive prefactor as well as a positive exponent for
unbounded growth. Build02 validates that final source; theorem and proof
bodies are unchanged. The original snapshot and log remain preserved.

Independent review checks the source, quantifiers, zero/critical controls,
predecessor identity, and receipt hashes; it is not an independent rebuild.
`source-review-final.json` records its verdict. `environment.json` records
Lean/toolchain/dependency identities and the private reflinked cache. Authored
source and records pass scoped whitespace checks; raw compiler logs retain
their original whitespace.

This is targeted local wrapper validation, not a clean replay, full project
build, external-kernel acceptance, canonical integration, or deployment.

## Handoff

Review the fixed worker SHA and these two owned paths: the new Lean leaf and
this META directory. Integrate dependency `3af6e10de080af6071ec96bf9838450251dd0a97`
first, add the umbrella import through the named integrator, and run canonical
integration gates. Record landing and publication separately. No global
lifecycle, shared catalogue regeneration, or deployment ran in this worker.
