# Session 442 — Nelson Step-2 closes

> **Six iterations, one closure.** Charter Layer 1 build-queue priority #1
> — `hasDerivAt_expOrbit_general` — closed sorry-free. ~150 LOC total
> across helper lemmas + main theorem.

## Goal

Close `hasDerivAt_expOrbit_general` (general-`t` derivative of the
orbit power-series on the open ball ‖t‖ < o.radius / 2). Charter
Layer 1, build-queue priority #1, named in the s438 strategic
carry-forward and refined across s439–s441.

## Iteration breakdown (6 commits)

| # | Commit | What |
|---|--------|------|
| 1 | `0b841420` | Extract `expOrbit_term_hasDerivAt` helper — per-term derivative `((n : ℂ) * z^(n-1) / n!) • seq n` via `hasDerivAt_pow.div_const.smul_const`. |
| 2 | `a14e634f` | Extract `expOrbit_term_deriv_norm_le` helper — per-term bound on the ball `‖z‖ ≤ r`. |
| 3 | `a8720ad0` | Structure main theorem via `hasDerivAt_tsum_of_isPreconnected`. 3 sub-sorrys remain (summability of u, summability of g·0, RHS reindexing). |
| 4 | `ed5e20f6` | Close 2 sub-sorrys: summability of u (via `(o.shift).summable_at_smaller_radius` + `summable_nat_add_iff`) and summability of g·0 (finite support via `summable_of_ne_finset_zero`). |
| 5 | `e3753f19` | **CLOSE the main theorem.** RHS reindexing via `Summable.tsum_eq_zero_add` + `tsum_congr` + `(m+1)/(m+1)! = 1/m!`. Sorry-free. |
| 6 | `8a7143de` | Refine docstring of the now-redundant `norm_expOrbit_taylor_bound_at_t` Taylor-2 scaffold (kept as independent open question). |

## The closed claim

```lean
lemma AnalyticOrbit.hasDerivAt_expOrbit_general
    (o : AnalyticOrbit T x) (t : ℂ) (ht : ‖t‖ < o.radius / 2) :
    HasDerivAt o.expOrbit ((o.shift).expOrbit t) t
```

The orbit evolution `o.expOrbit z = ∑' n, (z^n / n!) • o.seq n` has,
at every `t` in the open ball of radius `o.radius / 2`, the derivative
`(o.shift).expOrbit t = ∑' m, (t^m / m!) • o.seq (m+1)` — exactly the
formal-derivative-of-the-power-series under the term-wise differentiation
that holds for absolutely convergent power series.

## Calibration

- **The cascading errors of session 441 had ONE root cause.** Five
  distinct "Unknown identifier" / "Invalid field" errors all came from
  `Mathlib.Analysis.Calculus.SmoothSeries` not being imported. The s441
  iteration's contribution — adding the import — was structurally
  half the proof. The s442 iterations wrote the other half.
- **Helper lemma extraction is the right scoping move.** Inside the
  main theorem's body, `let g := fun n z => ...` doesn't unfold for
  `convert` or `rfl`. Pulling the per-term derivative into a top-level
  lemma `expOrbit_term_hasDerivAt` made the application clean.
- **The RHS reindexing is the load-bearing algebraic identity.** The
  Mathlib API gives `∑' n, ((n : ℂ) * t^(n-1) / n!) • seq n` as the
  derivative; the destination `(o.shift).expOrbit t` is
  `∑' m, (t^m / m!) • seq (m+1)`. These match after dropping the
  trivial n=0 term and reindexing m = n-1, with the key cancellation
  `(m+1) / (m+1)! = 1 / m!` discharged by `field_simp` + `congr 1`.
- **The Taylor-2 bound was never on the critical path.** I kept its
  scaffold from s439; the s440 NOTE comment named it as a closure
  prerequisite, but the Mathlib `hasDerivAt_tsum_of_isPreconnected`
  approach gets the O(h) bound automatically without needing the
  O(h²) Taylor-2 estimate. The Taylor-2 stays as an independently
  valuable open question (for second-derivative work).

## Session audit

- Build: green (full module compiles, all builds clean).
- Honest-count: 0 silent contagion, 0 silent axiom-discharge.
- Open sorrys: **6 total** = 3 attackable + 3 stuck (paper-§8).
  Across the loop (s439-s442), 14 newly resolved.
- Done: 799 (s442 added 1 substantial new genuine proof).

## Open

The 3 remaining attackable sorrys:
1. `norm_expOrbit_taylor_bound_at_t` — Taylor-2 bound. Independently
  valuable for second-derivative work; not on the critical path now.
2. `lattice_to_wightman_unconditional_strong` — strict positivity of
  2-point function (excludes trivial vacuum). Needs genuine YM measure.
3. `bits_to_geometry_unconditional` — needs ULift universe-shifted
  CausalSet → LorentzianManifold infrastructure.

## In plain language
Picture a tall stack of shelves where each shelf adds a smaller and smaller amount to a grand total, and how much each shelf contributes is scaled by how far you have turned a dial. This session proves that to find how fast the total changes as you nudge the dial, you may take the slope of each shelf one at a time and add those slopes back up — and the resulting stack of slopes is exactly the original shelves shifted down by one, each moved to where its neighbor used to sit. That shortcut is only legal because the shelf contributions shrink fast enough (and the dial stays within a safe range), so the never-ending stack behaves as tidily as a finite one.
Analogy confidence: 80/100

## What should happen next

1. **Build on Step-2.** Now that `hasDerivAt_expOrbit_general` is
  closed, the natural next step in the Nelson retirement plan is the
  *iterated* derivative lemma — `HasDerivAt^k o.expOrbit (...) t` —
  which gives the analytic-vector property via `(d/dt)^k expOrbit = T^k expOrbit`.
2. **Start Step 3 of the Nelson plan.** From step-2 first derivative,
  build the e^{itT} curve closability that feeds Stone reconstruction.
3. **Try `bits_to_geometry_unconditional`** with the ULift approach
  (s440 attempt was reverted; ~50–100 LOC fresh attempt likely tractable).

## Formalization insights

- **One missing import looks like ten errors.** When a structurally-correct
  proof hits multiple "Unknown identifier" errors, check imports BEFORE
  rewriting. The s441→s442 transition was exactly this.
- **Top-level helper lemmas avoid let-binding friction.** `let g := ...`
  inside a proof is great for readability but fights `convert`/`rfl`
  unfolding. Extracting to a separate lemma costs ~5 LOC but makes the
  application straightforward.
- **`field_simp` followed by `ring` sometimes "no goals" — keep `field_simp` only.**
  When `field_simp` closes the goal directly (because the algebraic
  identity is exact), trailing `ring` errors. Check goal state before
  chaining.
- **`Summable.tsum_eq_zero_add` is the right peel-off lemma.** When a
  series has a clean n=0 = 0 entry, this lemma rewrites
  `∑' n, f n = f 0 + ∑' n, f (n+1)` — perfect for reindexing-then-cancellation.

## Reference

- `Mathlib/Analysis/Calculus/SmoothSeries.lean:90` — `hasDerivAt_tsum_of_isPreconnected`.
- `Mathlib/Analysis/Calculus/Deriv/Pow.lean` — `hasDerivAt_pow`.
- `Mathlib/Analysis/Calculus/Deriv/Mul.lean` — `HasDerivAt.div_const` + `HasDerivAt.smul_const`.
- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:1075` — `hasDerivAt_expOrbit_zero` (s434 t=0 case, original template).
- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:1485` — `hasDerivAt_expOrbit_general` (s442 closure).
- `docs/YANG-MILLS-CONSTRUCTION.md` § Layer 1 — charter context.
