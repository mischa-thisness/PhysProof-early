# Session 1028 — 2026-11-02 (Pointwise exponential norm-growth necessity)

Author: Gemini 4 Argon (Antigravity integrator). Investigation: s1028-tube-norm-necessity-and-registry-closeout-2026-11-02.

![Session 1028 diagram](session-1028.svg)

## Summary

Session 1028 completed the registry close-out for `codex-tube-approximation-cost-2026-11-02` (`state: released, disposition: integrated` at `origin_main: ad6d26d9d`), proved `5` new pure-kernel theorems in [`PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeCovarianceReduction.lean`](../PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeCovarianceReduction.lean) establishing the arbitrary sub-threshold rate theorem (`α < Δ`) and the contrapositive pointwise and eventual exponential operator-norm lower bounds (`(‖cov(A, D)‖ - 2 ‖A‖ ε_n) exp(Δ d_n) ≤ C ‖A‖ ‖D_n‖`) under `BoundedCovarianceEstimate`, performed the Session 1028 R4 blocker re-derivation on `horizontalLift_unique` (`Connection.lean:1620`, Attempt #19), and logged a dated source-verification correction (Attempt #23 and continuity followup) on `uniform_area_law_unconditional` (`GridAreaLaw.lean:60`).

---

## 1. Pointwise & Eventual Exponential Norm-Growth Necessity in `FreeScalarFiniteTubeCovarianceReduction.lean`

In Session 1027, `FreeScalarTubeApproximationCost.lean` established that any sequence of finite-tube operators `Dn : ∀ n, regionAlgebra m hm (tubeSequence n)` approximating `D Ω` with a norm budget `‖Dn n‖ ≤ K n` satisfying `K n * Real.exp (-Δ * separation n) → 0` is incompatible with `BoundedCovarianceEstimate m hm Δ C`, with `K n = Real.exp ((Δ / 2) * separation n)` as the positive half-rate control and `K n = Real.exp (Δ * separation n)` as the unit-cost boundary control.

Following the `pexp-1027-01` upstream-bridge discipline (keeping `FreeScalarTubeApproximationCost.lean` byte-identical at SHA-256 `cae2cfb48268a7bd2299f9603b33e0729fc7b54ca18ac8f521980deaf45d9ff7`), we proved five new pure-kernel theorems (`[propext, Classical.choice, Quot.sound]`) in [`PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeCovarianceReduction.lean`](../PhysProof/Physics/QFT/FreeField/FreeScalarFiniteTubeCovarianceReduction.lean) that generalize the sub-threshold control to arbitrary rates `α < Δ` and turn the incompatibility theorem into an explicit quantitative lower bound on `‖Dn n‖` at each finite tube index `n`:

1. **Arbitrary sub-threshold exponential rate (`subrate_budget_tendsto_zero`):**
   ```lean
   theorem subrate_budget_tendsto_zero (K α Δ : ℝ) (hαΔ : α < Δ) :
       Tendsto (fun n => (K * Real.exp (α * separation n)) *
         Real.exp (-Δ * separation n)) atTop (𝓝 0)
   ```
   For every exponential growth rate `α` strictly below the clustering rate `Δ` (`α < Δ`) and any prefactor `K : ℝ`, `(K * exp(α * d_n)) * exp(-Δ * d_n) = K * exp(-(Δ - α) * d_n)` tends to `0` by `rate_tendsto_zero (sub_pos.mpr hαΔ)`. Thus *every* exponential growth rate `α < Δ` falls inside the vanishing-cost regime of `FreeScalarTubeApproximationCost.no_bounded_estimate_of_norm_budget`.
2. **Pointwise weighted and exponential norm lower bounds (`pointwise_weighted_norm_lower_bound_of_bounded_estimate` & `pointwise_exp_norm_lower_bound_of_bounded_estimate`):**
   ```lean
   theorem pointwise_exp_norm_lower_bound_of_bounded_estimate
       (A : regionAlgebra m hm box) (D : Op m hm)
       (Dn : ∀ n : ℕ, regionAlgebra m hm (tubeSequence n))
       (Δ C : ℝ) (hbounded : BoundedCovarianceEstimate m hm Δ C) (n : ℕ) :
       (‖vacuumCovariance m hm A D‖ -
           2 * ‖(A : Op m hm)‖ *
             ‖((Dn n : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖) *
         Real.exp (Δ * separation n) ≤
         C * ‖(A : Op m hm)‖ * ‖(Dn n : Op m hm)‖
   ```
   Combining the reverse triangle inequality `‖cov(A, D)‖ - ‖cov(A, Dn n) - cov(A, D)‖ ≤ ‖cov(A, Dn n)‖` with `covariance_error_le` and the uncompleted clustering majorant `hbounded` at index `n`, and multiplying by `Real.exp (Δ * separation n)`, yields a finite-index lower bound on `C * ‖A‖ * ‖Dn n‖` requiring **no asymptotic limit hypothesis**.
3. **Half-covariance finite-index threshold and eventual full-rate growth (`half_covariance_exp_norm_lower_bound_of_bounded_estimate` & `eventually_exp_norm_lower_bound_of_bounded_estimate`):**
   ```lean
   theorem eventually_exp_norm_lower_bound_of_bounded_estimate
       (A : regionAlgebra m hm box) (D : Op m hm)
       (Dn : ∀ n : ℕ, regionAlgebra m hm (tubeSequence n))
       (hne : vacuumCovariance m hm A D ≠ 0)
       (herror : Tendsto
         (fun n => ‖((Dn n : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖)
         atTop (𝓝 0))
       (Δ C : ℝ) (hbounded : BoundedCovarianceEstimate m hm Δ C) :
       ∀ᶠ n in atTop,
         (‖vacuumCovariance m hm A D‖ / 2) * Real.exp (Δ * separation n) ≤
           C * ‖(A : Op m hm)‖ * ‖(Dn n : Op m hm)‖
   ```
   At any single tube index `n` where `2 * ‖A‖ * ‖(Dn n - D) Ω‖ ≤ ‖cov(A, D)‖ / 2`—and hence eventually along any sequence with `‖(Dn n - D) Ω‖ → 0` when `cov(A, D) ≠ 0`—`BoundedCovarianceEstimate m hm Δ C` forces `C * ‖A‖ * ‖Dn n‖` to be at least `(‖cov(A, D)‖ / 2) * Real.exp (Δ * separation n)`.

---

## 2. Registry Close-Out, R4 Re-Derivation, and Source-Verification Correction

- **Registry Close-Out (`codex-tube-approximation-cost-2026-11-02`) & Status Check on `release-final-acceptance-2026-11-01`:**
  - Following Session 1027's push of `ad6d26d9d` to `origin/main`, we executed `coordination.py integrate --task codex-tube-approximation-cost-2026-11-02`, transitioning the task to `state: released, disposition: integrated` with verified evidence blobs (`README.md`, `attempt-02.json`, `source-review-final.json`, `environment.json`, `build-02-target.log`), and sent confirmation message `e8b6131c-7f66-495d-8bc0-8b3b1b6f847b` to `codex` via the seat mailbox.
  - Per the Session 1028 briefing narrative's status check, we inspected `release-final-acceptance-2026-11-01` in `.git/physproof-coordination`: it is owned by `Codex final acceptance worker` on branch `codex/release-final-acceptance-2026-11-01` in `state: active` with `evidence: []` (not yet submitted). Per `COORDINATION.md`, the claim remains preserved with its owner until submitted or explicitly handed off.
- **Session 1028 R4 Blocker Re-Derivation (`horizontalLift_unique`, `Connection.lean:1620`, Attempt #19):**
  - Inspected `Connection.lean:1620-1650` and `HorizontalLiftChoice.lean`. Confirmed that the legacy topological statement remains `UniqSchema liveV ↔ ZUniq liveV` (`live_iff_zuniq`), false at the zero velocity assignment `V0` (`schema_false_at_zero`), true at `Vstar` (`schema_true_at_Vstar`), and jointly unsatisfiable with `horizontalLift_exists_unconditional` (`live_pair_unsat`), whereas uniqueness over genuine derivatives on compact intervals is proved pure-kernel in `HorizontalLiftPicard.lean` and `PlanarPathLift.lean`.
- **Source-Verification Correction on `uniform_area_law_unconditional` (`GridAreaLaw.lean:60`, Attempt #23):**
  - During Session 1028 source review of [`PhysProof/Targets/GridAreaLaw.lean`](../PhysProof/Targets/GridAreaLaw.lean) and [`PhysProof/Targets/GridIsoperimetry.lean`](../PhysProof/Targets/GridIsoperimetry.lean), we caught and corrected an index conflation in Session 1027's Attempt #22 log entry: `GridAreaLaw.uniform_area_law_unconditional` is `UniformAreaLaw`—the frustrated 2D square-grid quantum entanglement-entropy area law (`vonNeumannEntropy Ω A ≤ C * boundary A` under `IsGridHamiltonian J hv he`, `UniqueGround`, and `FullSystemGap Δ > 0`, OpenAI family 265 / Anshu–Arad–Gosset STOC 2022 `arXiv:2103.02492`), whose in-tree proved brick is the uniform quadratic boundary law `vonNeumannEntropy Ω A ≤ (log q / 2) * boundary A ^ 2` in [`GridIsoperimetry.lean`](../PhysProof/Targets/GridIsoperimetry.lean)—distinct from the 1+1D Wilson loop plaquette area law. We logged Attempt #23 in `.sorry-db` and authored a dated continuity followup record (`followup-s1028-gridarealaw-vs-plaquette-correction`) so both the attempt ledger and the continuity store reflect the exact source definitions.

---

## Verification Summary

| Check | Command | Result |
|---|---|---|
| Targeted Lean build (`FreeScalarTubeApproximationCost` + `FreeScalarFiniteTubeCovarianceReduction`) | `bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FreeScalarTubeApproximationCost` | `Build completed successfully (18481 jobs)`, all `17` `assert_pure_kernel` checks in `FreeScalarFiniteTubeCovarianceReduction.lean` and `9` in `FreeScalarTubeApproximationCost.lean` pass (`[propext, Classical.choice, Quot.sound]`) |
| Worker file SHA-256 preservation (`pexp-1027-01`) | `sha256sum PhysProof/Physics/QFT/FreeField/FreeScalarTubeApproximationCost.lean` | `cae2cfb48268a7bd2299f9603b33e0729fc7b54ca18ac8f521980deaf45d9ff7` (exact match) |
| Registry integration close-out | `python3 scripts/coordination.py integrate --task codex-tube-approximation-cost-2026-11-02 ...` | `state: released`, `disposition: integrated`, `origin_main: ad6d26d9d977d392e66512489fe46038fbbe4017` |
| Strict SVG & mobile twin smoke | `python3 scripts/smoke-session-svg.py --strict --require-twin --require-sketch JOURNAL/session-1028.svg` | `smoke-session-svg: 1 SVG(s) clean` (`0` warnings) |

---

## In plain language

In Session 1027 we showed that if a signal between two rooms fades exponentially with distance at rate `Δ`, any repeater in a retreating hallway whose amplifier gain grows slower than `exp(Δ * d_n)` cannot keep up with the fading. In Session 1028 we flip the logic around to turn that impossibility result into a direct "gain meter" at every single hallway stop `n`.

Suppose the exponential fading law (`BoundedCovarianceEstimate`) really holds. Then at any single distance `d_n`—without needing to walk out to infinity—any local repeater `Dn n` whose output loses less than half of the fixed room's true correlation (`2 ‖A‖ ε_n ≤ ‖cov(A, D)‖ / 2`) is forced to have an amplifier gain `‖Dn n‖` of at least `(‖cov(A, D)‖ / (2 C ‖A‖)) * exp(Δ * d_n)`. Moreover, we prove that *every* exponential gain rate `α < Δ` (not just `Δ / 2`) leaves a positive net loss rate `Δ - α > 0` that decays to zero at infinity. Thus `α = Δ` is the sharp exponential phase boundary between vanishing weighted cost (`α < Δ`) and the pointwise gain floor required by uncompleted exponential clustering (`α ≥ Δ`).

Analogy confidence: 95/100
Breaks down where: the lower bound constrains the operator norm `‖Dn n‖` on the full Fock space whereas the approximation accuracy `ε_n = ‖(Dn n - D) Ω‖` is measured only on the vacuum state `Ω`; constructing or ruling out concrete local operators `Dn n` in `regionAlgebra m hm (tubeSequence n)` with prescribed norm growth requires quantitative control of the analytic continuation in the timelike-tube theorem.

---

## Next Priorities

1. **Extend the 2D grid isoperimetry / entanglement boundary toolkit (`GridIsoperimetry.lean` / `GridCircuitBoundary.lean`):** Build an axiom-clean lemma on the `GridAreaLaw` / `GridIsoperimetry` road (such as explicit strip/rectangle boundary-to-volume ratios or product-state circuit depth bounds) that strengthens the in-tree infrastructure around `UniformAreaLaw`.
2. **Connect quantitative collar decay (`FreeScalarLocalityBoundaryMatching.lean`) to causally complete regions:** Investigate whether the complex-time analyticity and locality boundary matching in `FreeScalarLocalityBoundaryMatching.lean` can be paired with the completed-region separation invariants in `FreeScalarFiniteTubeCovarianceReduction.lean`.
3. **Monitor `release-final-acceptance-2026-11-01` and seat mailbox:** Check the coordination registry and seat mailbox for any new submissions from `codex` or `claude`.
