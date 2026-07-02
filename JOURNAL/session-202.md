# Session 202 — 2026-04-14 — Iteration 3: Bridge Helper, False Statement, Transitive Blocker

## Goal
Iteration 3. Three more parallel agents on three different files: top-ranked
`ib_resolvent_left_inverse` (SUSPICIOUS, 99% sketch),
`spectralGenerator_extends` (rank 13, 91% sketch, in StonesTheorem.lean —
different file from any iteration 1-2 work), and a deliberate infrastructure
play: build the next concrete helper `lintegral_stepFun_eq_sum_scalarPVM`
that session 201's agent F flagged as the "right architectural unit of work".

**Outcome:** **One new theorem landed** (the helper; 75 lines, sorry-free,
includes two supporting definitions), **one false statement uncovered**
(an inner sorry inside `ib_resolvent_left_inverse` claims an identity
that session 117's dyadic refactor invalidated 85 sessions ago), **one
transitive-blocker myth busted** (the 91% sketch on
`spectralGenerator_extends` is misleading — its remaining 9% is a
single sorry that depends on `stepApprox_convergence`, the project's
biggest bottleneck). The worktree build optimization from session 201
got a critical patch: symlink at the package level, not per-package.

## What we proved

- **`lintegral_stepFun_eq_sum_scalarPVM`** (PVMMeasureIntegration.lean,
  +75 lines — agent J, commit `328e8b5e`). Together with two new public
  definitions:
  - **`dyadicLeft (n k : ℕ) : ℝ`** — the left endpoint of the k-th
    dyadic interval at level n: `(-(n : ℤ)·2ⁿ + k) / 2ⁿ`.
  - **`stepFunTrunc (f : ℝ → ℝ) (n : ℕ) (t : ℝ) : ℝ≥0∞`** — the
    truncated dyadic step approximation of f, expressed directly as a
    sum of `ENNReal.ofReal (f (dyadicLeft n k)) · indicator (Ico …) t`
    over `Finset.range (2 · n · 2ⁿ)`. ℝ-valued (vs the existing
    `private` ℂ-valued `stepFun` in `PVMIntegration.lean`), bounded
    range (vs the existing `⌊t·2ⁿ⌋` over all of ℝ), and PUBLIC.
  - The theorem itself is one line after `unfold`:
    `exact lintegral_simpleFun_scalarPVMMeasure E y (2*n*2^n) (dyadicLeft n)
        (fun k => ENNReal.ofReal (f (dyadicLeft n k))) (dyadicLeft_mono n)`
  - Reduces directly to session 200's bridge lemma. No new infrastructure
    needed beyond a `dyadicLeft_mono` proof of `Monotone (dyadicLeft n)`.
  - Whole-build green. Lake build passes in main with 2459 jobs.

This is the third sorry-free theorem in the bridge chain. The
composition `lintegral_indicator → lintegral_simpleFun → lintegral_stepFun`
is now complete from indicators all the way to truncated dyadic step
approximations.

## What we advanced

- **`ib_resolvent_left_inverse`** (SpectralTheorem.lean, line 1468) —
  outer proof body is already complete. The actual sorry is an inner
  helper `h_ib_decomp_direct` at line 1795. **Session 200's "99% sketch"
  rating turned out to be misleading**: the remaining 1% is a *false*
  mathematical claim. Agent H found that the claim
  `ib(fn)(x) = stepApprox(h, n)(x) + h(n)·P_n(x)` was written for the
  pre-session-117 *integer-grid* `stepApprox`. After the dyadic refactor,
  `stepApprox(h,1)` samples at `{-1, -1/2, 0, 1/2}` with width `1/2` —
  a coarse Riemann sum, not the exact integral that `ib(fn)` is. Concrete
  counterexample at n=1 with `fn = h · 1_{[-1,1]}`. Sessions 097 → 117 →
  201 all worked around or near this identity without spotting that the
  refactor invalidated it. Agent H outlined a norm-difference restructure
  but the restructure still routes through `weighted_stepFun_L2_convergence`
  (the same root blocker iterations 1-2 surfaced). 42-line annotation
  documenting the false-statement finding committed as `4e3fe21d`.

- **`spectralGenerator_extends`** (StonesTheorem.lean, line 1330) —
  agent I returned in 85 seconds. Verdict: the 91% sketch score is a
  read of the *outer* proof body, but the remaining 9% is **one inner
  sorry whose proof depends on `stepApprox_convergence`** in
  `PVMIntegration.lean:2068`, which is explicitly documented in the
  source as "THE bottleneck for the spectral integration pipeline,
  blocks 10+ downstream sorrys." Sessions 164 and 194 already exhausted
  six elementary approaches. Resolution requires `~200-300 lines` of
  PVM dominated-convergence infrastructure (`scalarPVMMeasure →
  IsLocallyFiniteMeasure → VitaliFamily → tendsto_integral_of_dominated_convergence`).
  Not Mathlib-blocked — a missing bridge we have to build ourselves.
  Logged failed attempt #1 in `.sorry-db`. No commit — the sorry needed
  no annotation, just an attempt log entry.

## What worked

- **Worktree symlink optimization, fixed.** Iteration 2's agent E
  proposed symlinking `.lake/packages/{name}/.lake/build` per-package.
  That failed in fresh worktrees because the package subdirectories
  don't exist yet. Agent J discovered the cleaner version: symlink
  the top-level `.lake/packages` directory itself (`rm -rf
  $WT/.lake/packages && ln -s $M/.lake/packages $WT/.lake/packages`).
  Whole-project incremental build then took 1.1 seconds. **This single
  fix unlocked agent J's helper proof** — a cold worktree build would
  have eaten the entire 15-min budget and the lemma never would have
  been built tonight.
- **Public `stepFunTrunc` rather than touching `private stepFun`.**
  When a downstream lemma needs an architectural variant of an existing
  private definition, introducing a fresh public helper is cleaner
  than de-privatising. Agent J's `stepFunTrunc` lives next to the
  bridge lemmas it composes with, doesn't perturb existing files, and
  doesn't compete with the existing `stepFun` for use sites.
- **Single-line proof via composition.** The proof of
  `lintegral_stepFun_eq_sum_scalarPVM` is *literally* one tactic:
  `exact lintegral_simpleFun_scalarPVMMeasure …`. The 75 lines are
  almost entirely definitions and supporting `dyadicLeft_mono`. When
  the bridge is built right, downstream proofs collapse to function
  applications.

## What didn't work

- **The "almost-complete sketch" assumption.** Both `ib_resolvent_left_inverse`
  (99% sketch) and `spectralGenerator_extends` (91% sketch) topped the
  priority list precisely because their sketches looked nearly done.
  In both cases the remaining 1-9% was either *false* or *transitively
  blocked*. The sketch extractor counts visible tactic structure but
  has no concept of "claims something that's actually true." The triage
  ranker has the right `SUSPICIOUS` flag for `ib_resolvent_left_inverse`,
  but the ranker still gives it score 63 because the sketch boost
  dominates. Recommendation, recorded in agent H's report: when
  `triage_verdict = SUSPICIOUS`, the sketch component should be
  downweighted, not boosted.
- **Cold worktrees still need a `git merge main` step.** Agent H's
  worktree was 3 commits behind main (didn't see session 200's
  `PVMMeasureIntegration.lean`). Agent H had to manually
  `git merge main` before any of session 200's work was reachable.
  This protocol gap should be wired into `setup-worktree.sh` — after
  worktree creation, immediately `git pull --ff` or `git merge main`.
  Otherwise iteration N+1 agents can't see iteration N's commits.

## Formalization insights

- **Statement bugs from refactors are silent and long-lived.** Session
  117's dyadic refactor of `stepApprox` was the *right* refactor —
  it's why session 200 was even able to revise the
  `scalarMeasure_eq_of_bounded_integrals_agree` docstring. But the
  same refactor invalidated an identity inside
  `ib_resolvent_left_inverse`'s sorry, and that invalidation went
  undetected for 85 sessions because (a) the identity is inside a
  sorry, so the type checker doesn't evaluate it, and (b) the docstring
  was written *for the old definition* and reads as if it's still
  true. The lesson: when refactoring a definition that's referenced
  in identity-style claims, *all* downstream sorrys that mention the
  old definition need a fresh look, not just the ones that fail to
  typecheck.
- **`stepFun` vs `stepApprox` vs `stepFunTrunc`.** PhysProof now has
  *three* dyadic step approximation definitions, each typed differently
  (ℂ-valued unbounded, ℝ-valued via PVM functional calculus, ℝ-valued
  ENNReal sum-form). Agent J's choice to introduce a third rather than
  rework the existing two is the right call for tonight's scope, but
  the architectural cost is real: future proofs that want to relate
  the three will need conversion lemmas. A consolidation pass might
  be worth a future session.
- **Transitive blockers are invisible to per-target metrics.** The
  contagion priority ranker, statement triage, and sketch extractor
  all look at one target at a time. None of them say "this target's
  remaining gap is a sorry that's stuck on `stepApprox_convergence`,
  which has been stuck for 8 sessions." A dependency-aware ranker
  pass that walks `.contagion-db` to penalize sorrys whose remaining
  gap is itself a known-stuck bottleneck would have moved
  `spectralGenerator_extends` from rank 13 to "skip — same blocker
  as 6 other targets." Worth a future dashboard / intelligence-layer
  iteration.

## Literature

- **Reed & Simon, Vol. I** (1972), **Thm VIII.6** (Stone's theorem) — the canonical
  statement that one-parameter unitary groups correspond to self-adjoint
  generators. PhysProof's `spectralGenerator_extends` is one direction
  of this theorem at the level of generators. The remaining 9% gap is
  the same dominated-convergence step Reed-Simon handles in 4 lines
  using "Lemma 2: domination by `‖f‖_∞ · 1`". Lean wants the lemma
  spelled out as a `tendsto_integral_of_dominated_convergence` invocation
  on `scalarPVMMeasure`, which doesn't yet have the locally-finite
  Borel-measure infrastructure.
- **Folland, Real Analysis, §8.3** (Lebesgue differentiation theorem)
  — the route that would unlock `stepApprox_convergence` directly.
  Mathlib has `MeasureTheory.tendsto_average_zero_of_lebesgue_differentiation`
  for ℝⁿ, but instantiating it on `scalarPVMMeasure` requires the
  `VitaliFamily` instance.
- **Mathlib lemmas used / referenced this session:**
  `lintegral_simpleFun_scalarPVMMeasure` (project-local, session 200),
  `lintegral_indicator_scalarPVMMeasure` (project-local, session 200),
  `Set.indicator`, `Finset.range`, `ENNReal.ofReal`,
  `MeasureTheory.tendsto_integral_of_dominated_convergence` (referenced
  for future use).

## Sorry status changes

- Open sorrys: 81 → 81 (no closure)
- New theorems added: 3 (dyadicLeft, stepFunTrunc, lintegral_stepFun_eq_sum_scalarPVM)
- `ib_resolvent_left_inverse`: documented as having a *false* inner
  identity. Triage notes now explicit. Need a restructure or a
  root-blocker fix before any closure.
- `spectralGenerator_extends`: failed attempt #1 logged in `.sorry-db`,
  classification `architectural blocker (transitive on stepApprox_convergence)`.

## Commits (in order)

1. `4e3fe21d` — session 202: document ib_resolvent_left_inverse
   false-statement finding. Agent H. 42-line NOTE.
2. `328e8b5e` — session 202: prove lintegral_stepFun_eq_sum_scalarPVM
   helper. Agent J. 75 new lines (definitions + theorem), all sorry-free.

## In plain language
Picture measuring the area under a hill by tiling it with a row of rectangular blocks — a staircase — whose widths you keep halving so the steps hug the curve ever more tightly. This session added a clean, reusable recipe for those staircase tiles and proved that summing them gives exactly the value the official measuring rule assigns. It also caught an old margin note claiming a different staircase "equals the exact area": that note was written before the tiles were re-cut onto a new grid, and on the new grid the staircase is only a rough over/under-estimate, not the exact value — an error that sat unnoticed for 85 sessions because it lived inside an unfinished section nobody re-measured.
Analogy confidence: 77/100

## What should happen next

1. **Fix `setup-worktree.sh`** to (a) symlink `.lake/packages` from
   main and (b) run `git merge main` after creation. These two changes
   would have saved cumulative ~30 minutes across iterations 2-3.
2. **Try a new sorry cluster.** PVM, Lie-group, and SpectralTheorem
   are all entangled with the same root blockers. What about
   `Reconstruction.lean` (OS↔Wightman)? `NeuralVerification.lean`?
   `EpsteinGlaser.lean`?
3. **Build `weighted_sum_eq_norm_sq` ↔ `lintegral_stepFun_eq_sum_scalarPVM`
   as a one-line corollary** — the sum form on the right-hand side of
   tonight's helper is pixel-identical to the sum that
   `weighted_stepFun_L2_convergence` is trying to massage. The
   conversion may be a 5-line `simp` + `rfl` exercise. If so, that
   unlocks the 4th attempt on `weighted_stepFun_L2_convergence`.

## Reference

```
Session: 202 (iteration 3 of overnight loop)
Duration: ~10 min
Budget: 46% used, 104m remaining in 5h window
Agents spawned: 3 (H, I, J)
Proofs: 1 new theorem (lintegral_stepFun_eq_sum_scalarPVM, 75 lines, 3 declarations)
Commits: 2 (1 false-statement annotation, 1 new helper)
Discoveries:
  - ib_resolvent_left_inverse contains a FALSE inner identity from session 117 refactor
  - spectralGenerator_extends sketch score is misleading (transitively blocked)
  - worktree symlink trick works at top-level packages dir, not per-package
```
