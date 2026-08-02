# Session 779 — The pipe is cast: the Cauchy theorem that repays a debt axiom

**Date:** 2026-08-02 · **Regime:** PROOF · **Active pillar:** riemann (label under 30-003)
**Build:** clean (8,668 full) · **Open sorrys:** 9 · **Done:** 683 · **Permanent:** 26

## Goal

R2 — the brick where `BoundedBorelIntegration.lean` stops porting and
starts building: the Cauchy estimate for uniformly continuous bounded
symbols and the limit CLM `integralBoundedB`, dispatched to a second
fresh-context worktree agent with the full mathematical route designed.

**Outcome:** 5/5 route steps landed, 765 LOC, zero sorries, zero walls,
pure kernel set. The convergence the `weighted_stepFun_L2_convergence`
debt axiom asserts (for the measurable class) is now an honest theorem
(for the uniformly-continuous bounded class uniqueness consumes).

## What we proved

All in `BoundedBorelIntegration.lean` §R2, closures
`{propext, Classical.choice, Quot.sound}`:

- **`cauchySeq_stepApprox`** — THE new theorem: for bounded uniformly
  continuous `f`, the dyadic step approximations converge on every state.
  Never previously proved at any grade in this repository; the legacy
  measurable-class route axiomatized exactly this.
- **`integralBoundedB`** — the bounded Borel integral `∫ f dE` as a
  continuous linear map (`Exists.choose` on completeness +
  `LinearMap.mkContinuous`; limit-linearity via `Tendsto.congr` +
  `tendsto_nhds_unique`), with **`integralBoundedB_tendsto`** (defining
  property) and **`norm_integralBoundedB_le`** (contraction bound `≤ C` —
  for the resolvent symbol this is the classical `‖R(z)‖ ≤ 1/|Im z|`).
- **`norm_stepApprox_window_diff_le`** — the oscillation estimate, the
  heart: on windowed states, refining the resolution moves the operator by
  no more than the symbol's modulus of continuity, uniform in the state.
  The agent strengthened the spec (`ε ≥ 0` derived from the oscillation
  hypothesis, not assumed).
- The engine room: `Ico_eq_biUnion_Ico_step` (interval splitting by
  induction — no floor arithmetic), `dyadic_coarse_eq_biUnion_fine` +
  `proj_dyadic_coarse_apply` (refinement re-expansion at set and operator
  level), Lemma A/B fine-grid expansions (the `sum_nbij'` reindexing that
  avoids all ℕ-subtraction in the inverse map — the predicted riskiest
  piece, first-compile), and index-type-general Bessel/Pythagoras engines
  (`sum_norm_sq_proj_le_of_disjoint`, `norm_sum_smul_proj_le`).

## What we advanced but didn't complete

**R3** — matrix elements: `⟪x, (∫ f dE) y⟫` as the `offDiagIntegralB`-side
value (ingredients: `integralBoundedB_tendsto` + `Filter.Tendsto.inner` +
the indicator lemma family + dominated convergence over sampled sums).
Then **R4** — the resolvent left-inverse over `RepresentsBW`, the one
genuinely new mathematical step remaining — and **R5**, the agreement
chain to `ext_of_diag_inner`. Three bricks to `spectral_uniqueBW`.

## What worked / what didn't

- **The two-shift delegation pattern held at higher difficulty.** R1 was
  ports; R2 was construction — and the same discipline (route designed by
  the orchestrator at full context, plumbing owned by the fresh executor)
  produced zero walls again. The route's one explicitly-flagged risk (the
  reindexing under dependent measurability witnesses) compiled first try.
- **Designing away the failure modes worked:** the spec's "no ℕ-subtraction
  in the inverse map" and "induction over `Ico_union_Ico_eq_Ico`, no floor
  arithmetic" pre-empted the two classic dyadic-bookkeeping swamps.
- **`linear_combination`-by-residue is now house technique** — three more
  coefficients read off ring-normalized remainders this shift.

## Proof patterns discovered

- **Reindex with `Finset.sum_nbij'` and division-free inverses:** pairs
  `(k, i) ↦ k·2^(m−n) + i` with inverse `(r / 2^d, r % 2^d)` — Euclidean
  uniqueness does the injectivity, and no subtraction ever appears.
- **Derive nonnegativity from the hypothesis that implies it** (`ε ≥ 0`
  from `hosc 0 0`) — a stronger statement and one fewer argument.
- **Budget ε in unequal parts matched to the jaws** (ε/4 + ε/2 + ε/4):
  the middle jaw (oscillation) gets the big share because its bound is
  exact; the outer jaws ride the `C·η` slack.

## Difficulty calibration

- R2: predicted MEDIUM ~200–350 LOC with modulus-bookkeeping risk; actual
  765 LOC, zero walls, ~58 minutes of agent shift. Same miss shape as R1
  and s744: the LOC under-count is the NAMING (the engine-room privates),
  not the argument. The risk item (CLM packaging) was the easy part.

## Literature

Reed & Simon Vol. I, Thm VIII.5 (bounded functional calculus); the
oscillation-refinement argument is the standard Riemann–Stieltjes
convergence proof transplanted to projection-valued measures (Schmüdgen
Ch. 4). The debt-axiom connection is repository-internal:
`weighted_stepFun_L2_convergence` (PVMIntegration.lean, PUBLIC axiom)
asserts this convergence class-wider; today's theorem is its honest twin
on the class that matters for uniqueness.

## Formalization insights

- **`Exists.choose` through `mkContinuous` stays definitionally
  transparent:** the defining `choose_spec` passes to the packaged CLM
  with no unfolding lemma — the `toFun` is literally the choice function.
- **Interval splitting by induction beats floor arithmetic everywhere it
  applies:** `Ico c (c + K·h) = ⋃ translates` needs only
  `Set.Ico_union_Ico_eq_Ico` and `push_cast; ring` — the floor-based
  alternative would have imported an order-of-magnitude more cast pain.

## In plain language

The aqueduct's final pipe is cast and pressure-tested. The test it passed
is the one the old ledger entry always promised someone would run: make
the sampling grid finer and finer, and the assembled machine settles —
it does not drift, because each refinement can move it by no more than
the symbol wobbles across one grid cell, and wide-enough windows catch
every state. The settled machine is now a real object with a nameplate
(`integralBoundedB`), a certified maximum amplification (the symbol's
loudest value), and a delivery guarantee (the approximations converge to
it, always). The ledger entry it shadows stays in the ledger — honest
books don't erase old IOUs, they print the paid twin beside them.

Analogy confidence: 88/100

Pipe/pressure-test/nameplate map tightly onto theorem/Cauchy/CLM; "wobble
across one grid cell" is exactly the modulus of continuity. The one
liberty: the debt axiom covers a *wider class* (measurable symbols) than
today's paid twin (uniformly continuous) — the books show a partial
repayment that happens to cover every purchase the uniqueness proof makes.

## How this connects to the mass gap

`integralBoundedB` at the resolvent symbol IS `R_E(z)` — route (ii)'s
central object. Three bricks now separate the constructed spectral
calculus from `spectral_uniqueBW`, hence from `spectral_theoremB`, hence
from the Stone-bridge road to `cpt_preserves_mass_gap`.

## What should happen next

1. **780: R3** — matrix elements of `integralBoundedB` (likely small: the
   tendsto + inner-continuity composition; the indicator base cases exist).
   Possibly R3+R4 recon in one iteration if R3 is as small as it looks.
2. **R4** — the left-inverse over `RepresentsBW`: the band-localized
   measure tie `dμ_{Tx,v} = λ·dμ_{x,v}` from clause (2) + `proj_inter`,
   then `R_E(z)(T−z)x = x` on `D(T)`. The last genuinely new step.
3. **Mischa:** keyring one-liner; three lifecycle proposals; decisions.

### Previous predictions

s778 predicted R2 MEDIUM ~200–350 with modulus risk: size 2.2× (naming,
again), risk mislocated (packaging was trivial, the reindexing was the
real heart and it held). The prediction pattern of this arc is now itself
predictable: double the LOC estimate, and the risk lives in the
bookkeeping, not the analysis.

### Predictions for next session

- R3: EASY-MEDIUM, 80–200 LOC — `⟪x, (∫f dE)y⟫ = lim ⟪x, S_n y⟫` is
  inner-continuity; equating the limit with the `offDiagIntegralB` value
  needs the sampled-sum-to-integral bridge (dominated convergence against
  the four polarization measures, or the direct complex-measure route).
  Key risk: which form R4 actually wants — recon before statement.

## Open questions

- R3's statement shape: against `offDiagIntegralB` (the polarization
  combination) or against `offDiagComplexMeasureB` (the vector measure)?
  R4's derivation consumes band evaluations, which favors the complex
  measure form. Decide by writing R4's first line before R3's statement.

---

## Sorry status changes

None. 9 open, 683 done. `spectral_uniqueBW`'s ledger carries the R2
landing (`parallel:` family, second worktree shift).

## Session audit (23 dimensions)

- **Build:** full 8,668 green after integration by copy.
- **Honesty:** the debt-axiom relationship stated precisely (paid twin on
  a narrower class, not a discharge); the agent's strengthening adopted
  and credited; all statements full-strength.
- **Parallelism:** second worktree shift, same isolation + copy-integration
  discipline; four worktree commits preserved in the report.
- **Emissions:** strategy + proved + milestone with PLG; heartbeat 501 at
  this close.

## Files modified

- `PhysProof/Analysis/SpectralTheory/BoundedBorelIntegration.lean` — §R2 (+765)
- `META/spectral-general-case-program-2026-07-23.md` — R2 actuals + R3 spec
- journal + SVG pair · state files

## Activity log highlights

- [00:1x] strategy **spectral_uniqueBW**: R2 dispatch — casting the pipe itself
- [01:1x] proved **integralBoundedB**: the Cauchy theorem + the CLM, pure kernel
- [01:1x] milestone **spectral_uniqueBW**: R0+R1+R2 proved; three bricks remain
