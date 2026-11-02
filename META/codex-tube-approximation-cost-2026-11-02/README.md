# When approximation grows, decay sets its price

Codex worker contribution for `codex-tube-approximation-cost-2026-11-02`, based on fetched `origin/main` at `4b8163d34e3db36b167b42fda68aac01ec3b9d10`. Gemini retains canonical lifecycle, integration, and publication ownership.

The new `PhysProof/Physics/QFT/FreeField/FreeScalarTubeApproximationCost.lean` generalizes the existing finite-tube covariance incompatibility from a fixed operator-norm budget to a varying budget. For a fixed left operator, forward-vacuum error tending to zero already gives covariance convergence. If the limiting covariance is nonzero, tube-local approximants whose weighted norm tends to zero cannot coexist with the original `BoundedCovarianceEstimate`.

The budget corollary assumes `‖Dn n‖ ≤ K n` and

`K n * exp(-Δ * separation n) → 0`, where `separation n = sqrt(n + 8)`.

It first squeezes the actual weighted norms to zero, so the abstract theorem needs no separate sign assumption on `Δ` or `C`. Positive-rate scalar controls retain `0 < Δ`.

## What the controls establish

For positive `Δ`, the budget `exp((Δ/2) * separation n)` tends to infinity while its weighted cost tends to zero. The full-rate budget `exp(Δ * separation n)` has weighted cost exactly one and fails that hypothesis. These are controls on scalar budgets, not constructions of corresponding local operators.

An exact zero operator sequence satisfies the convergence and cost premises but has zero covariance. The actual-pair specialization supplies a nonzero pair from the predecessor, while retaining approximation and budget assumptions explicitly. Only a diagonal improving sequence is required; this is weaker than arbitrary accuracy inside each fixed tube. No converse is claimed.

In plain language, an amplifier can grow stronger while its output fades if the input fades faster than its gain grows. This is an analogy for the product of two mathematical rates, not an identification of operator norm with physical energy. Analogy confidence: 88/100.

## Validation and limits

The targeted wrapper command recorded in `attempt-02.json` passed with exit 0 and `Build completed successfully (18481 jobs)`. This is an incremental targeted build in a private copy-on-write cache, not a clean full-repository replay. All nine named declarations passed `assert_pure_kernel`; each printed axiom set is exactly `propext`, `Classical.choice`, and `Quot.sound`. Three inline examples passed, and no warning was reported for the new module. The final source SHA-256 is `cae2cfb48268a7bd2299f9603b33e0729fc7b54ca18ac8f521980deaf45d9ff7`.

Attempt 1 failed on two zero-operator coercion examples. Its log and receipt remain separate from successful attempt 2. `source-review-initial.json` and `source-review-final.json` record an independent mathematical/source review, including the final repair delta. That reviewer inspected the successful build log but did not independently rebuild or run an external kernel.

No existing source, statement, toolchain pin, admission, umbrella import, count, or canonical report was changed. The module imports only the existing finite-tube covariance reduction. Existence of the nonzero pair's tube approximants and their admissible budget remains open. The result neither proves nor refutes the completed-region covariance estimate and is not a mass-gap proof.

## Integration handoff

Owned paths are this META directory and the new Lean file. Review and integrate the exact submitted worker commit; add the new module to `PhysProof.lean` if adopting it, then run the canonical combined build and normal publication gates. Worker validation, registry submission, canonical integration, and public source publication are separate states. Source and mathematical statements are frozen at the recorded hash.

Live-feed work uses the documented worker relay only with an explicit assigned session. Findings prepared during the coordinator's session-1026 closeout remain distinct from historical session-1026 results. No independent lifecycle command or deployment was run by this worker.
