# Session 625 — 2026-06-05

> **Autonomous 24h loop, iteration 12 — committing to the hard one.** Heartbeat 321 warned
> against always choosing the reachable lemma over the one that matters. So this iteration took the
> density assembly head-on and landed its analytic core: `eLpNorm (Tₙ.indicator g) 2 μ → 0`, the
> `L²`-convergence half of `D_φ` density — a genuine `ℝ≥0∞` dominated-convergence proof,
> axiom-clean, in 5 build cycles.

**Act 1 — What happened**

## Goal

Prove the convergence half of `D_φ` density (deferred across s623–s624 as a hard build) rather
than pivot to another small lemma — the charter-#1 "one that matters".

## What we proved

In `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean`:

- **`eLpNorm_indicator_normGt_tendsto_zero`** — for `g ∈ L²(μ)` and tails `Tₙ = {x | n < ‖φ x‖}`
  (decreasing to the `φ = ∞` null set), `eLpNorm (Tₙ.indicator g) 2 μ → 0`. Proof chain:
  `eLpNorm ↔ lintegral` (`eLpNorm_eq_lintegral_rpow_enorm_toReal`, `p.toReal = 2`) →
  `ℝ≥0∞` dominated convergence (`tendsto_lintegral_of_dominated_convergence'`: the integrands
  `Tₙ.indicator ‖g‖ₑ² → 0` pointwise, dominated by `‖g‖ₑ² ∈ L¹`) → `rpow` continuity at `0`
  (`ENNReal.continuous_rpow_const`, `0^(1/2) = 0`). Axiom-clean `[propext, Classical.choice, Quot.sound]`.

With `truncIndicator_tendsto` (`g·1_{‖φ‖≤n} → g`) and `mem_unbdMulDomain_of_ae_le_mul`, this is
`D_φ` dense modulo the `.toLp` witness assembly.

## What we advanced but didn't complete

The final `Dense (D_φ)` wrapper — it needs the concrete truncation Lp witnesses (`.toLp`), which
hit a `whnf` timeout in s624; the fix (per the s624 POSTMORTEM) is `set`-opaque elements with
pre-proved `coeFn`. The hard *analysis* (this convergence) is now done; the wrapper is plumbing.

## What worked / what didn't

- **Worked: committing to the hard proof.** Last iteration I pivoted away four times; this time I
  wrote the full ~40-line `ℝ≥0∞` proof and let the build pin the exact forms. It landed.
- **Worked: recon-via-build over recon-via-grep.** For intricate `ℝ≥0∞` proofs the build errors are
  the better recon: each of the 5 cycles was a precise small fix (missing `open scoped ENNReal`; an
  `ℕ` binder annotation Lean had inferred as `ℝ`; explicit `rw` instead of `simp` where a lemma
  hypothesis carried a metavar exponent).

## Proof patterns discovered (reusable)

- **`L²`-tail → 0 via `ℝ≥0∞` DCT.** To show `eLpNorm (sₙ.indicator g) → 0` for `sₙ ↓` null:
  rewrite `eLpNorm` to `(∫⁻ ‖·‖ₑ^{p.toReal})^{1/p.toReal}`, push the indicator through the enorm
  and rpow (mem/notMem case split, `enorm_zero` + `zero_rpow_of_pos`), apply
  `tendsto_lintegral_of_dominated_convergence'` (pointwise eventually-const limit + `indicator ≤
  self` domination + `MemLp`-finiteness), then compose with `rpow`-continuity at 0.

## Difficulty calibration

- `eLpNorm_indicator_normGt_tendsto_zero` (overall): rated HARD, actually HARD-but-tractable —
  reason: ~40 lines across four `ℝ≥0∞` sub-steps; once the lemma names were known (from the s624
  POSTMORTEM) the residual difficulty was exact forms, all fixable via build errors.
- `eLpNorm_indicator_normGt_tendsto_zero` (the 5 build cycles): rated should-be-first-try, actually
  5 cycles — reason: a missing `open scoped ENNReal` (parse error), an `ℕ` binder Lean inferred as
  `ℝ`, and a metavar-carrying `simp` arg each cost one cycle despite being one-token fixes.
- `eLpNorm_indicator_normGt_tendsto_zero` (the DCT' + rpow assembly): rated risky, actually clean —
  reason: `tendsto_lintegral_of_dominated_convergence'` + `ENNReal.continuous_rpow_const` composed
  exactly as planned; `enorm.pow_const` and the `MemLp`-finiteness lemma type-checked first try.

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), §VIII.3 — the maximal
  multiplication operator's domain is dense; this is the analytic core of that density.

## Formalization insights

- A hard target deferred with a *precise* POSTMORTEM (every lemma name identified in s624) becomes
  tractable: the next attempt is "transcribe the recipe + fix exact forms via the build", not
  "discover the proof". The s624 POSTMORTEM is what made this iteration's commit succeed quickly.

## In plain language
Picture a bucket holding a fixed amount of sand — that fixed amount is the function's total energy. Spread it along a workbench so that the stretch where the operator's multiplier grows huge holds only the thinnest scatterings. Now sweep away every grain sitting past a threshold on how big the multiplier is allowed to get; as you push that threshold higher and higher, the amount you sweep away dwindles to nothing. So the trimmed-down piles (functions cut off below each threshold) creep arbitrarily close to the whole bucket — which is exactly why the well-behaved truncations fill in, or are dense among, all functions.
Analogy confidence: 80/100

## How this connects to the mass gap

Charter Layer 1 (the unbounded-operator spectral theorem) needs the unbounded self-adjoint operator
the Yang-Mills Hamiltonian is; that operator is densely defined on `D_φ`, and density rests on this
`L²`-convergence of truncations. The hard analytic step of the in-house construction is now done.

## What should happen next

- The `Dense (D_φ)` wrapper (set-opaque `.toLp` witnesses + this convergence + `truncIndicator_tendsto`).
  Then the operator as a `LinearPMap`, closability, self-adjointness, spectrum.

## Open questions

- Does assembling `Dense (D_φ)` from the witnesses still hit the `whnf` cost, or does building the
  truncation via `set`-opaque elements with a pre-proved `coeFn` fully dodge it?

## Sorry status changes

None — net-new genuine theorem, not a sorry closure. Open count steady at 13.

## Session audit

- Build: green, warning-clean; the theorem axiom-clean, `assert_no_sorry`.
- Honesty: committed to the hard headline (HB321) rather than a reachable substitute; the `Dense`
  wrapper gap is named precisely, not stubbed.
- Loop: prior cycle's `loop_publish` pushed + deployed (verified live).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean` (+1 theorem, +`open scoped ENNReal`, +guard)

## Activity log highlights

Density convergence half committed + pushed (945ac11e3) — the hard charter-#1 headline, landed in
5 recon-via-build cycles after the s624 POSTMORTEM mapped it precisely. ~6 live-feed events
(proved, connection, pattern, strategy). Next: the `Dense (D_φ)` wrapper.
